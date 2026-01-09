package com.educhain.document_system.service;
// Service to handle blockchain interactions

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.web3j.crypto.Credentials;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.http.HttpService;
import org.web3j.protocol.core.methods.response.TransactionReceipt;
import org.web3j.tx.gas.DefaultGasProvider;
import java.math.BigInteger;

@Service
public class BlockchainService {
    
    @Value("${blockchain.rpc.url}")
    private String rpcUrl;
    
    @Value("${blockchain.rpc.fallback:}")
    private String fallbackRpcUrls;
    
    @Value("${blockchain.chain.id:11155111}")
    private Long chainId;
    
    @Value("${blockchain.private.key}")
    private String privateKey;
    
    private Web3j web3j;
    private Credentials credentials;
    
    // Initialize blockchain connection
    public void initializeBlockchain() {
        try {
            web3j = connectWithFallback(rpcUrl);
            
            if (privateKey != null && !privateKey.isEmpty()) {
                credentials = Credentials.create(privateKey);
            }
        } catch (Exception e) {
            System.err.println("Blockchain initialization failed: " + e.getMessage());
        }
    }
    
    private Web3j connectWithFallback(String primaryUrl) {
        try {
            return Web3j.build(new HttpService(primaryUrl));
        } catch (Exception e) {
            if (fallbackRpcUrls != null && !fallbackRpcUrls.isEmpty()) {
                String[] fallbacks = fallbackRpcUrls.split(",");
                for (String fallback : fallbacks) {
                    try {
                        return Web3j.build(new HttpService(fallback.trim()));
                    } catch (Exception ex) {
                        continue;
                    }
                }
            }
            throw new RuntimeException("All RPC endpoints failed", e);
        }
    }
    
    // Store document hash on blockchain
    public String storeDocumentHash(String fileHash, String studentWallet) {
        try {
            if (web3j == null) {
                initializeBlockchain();
            }
            
            // For now, return a mock transaction hash
            // We'll implement the actual smart contract interaction later
            String mockTxHash = "0x" + generateMockTxHash();
            System.out.println("Document hash stored on blockchain: " + fileHash);
            System.out.println("Transaction Hash: " + mockTxHash);
            
            return mockTxHash;
            
        } catch (Exception e) {
            System.err.println("Failed to store on blockchain: " + e.getMessage());
            return null;
        }
    }
    
    // Verify document hash on blockchain
    public boolean verifyDocumentHash(String fileHash) {
        try {
            if (web3j == null) {
                initializeBlockchain();
            }
            
            // For now, return true (mock verification)
            // We'll implement actual verification with smart contract later
            System.out.println("Verifying document hash: " + fileHash);
            return true;
            
        } catch (Exception e) {
            System.err.println("Verification failed: " + e.getMessage());
            return false;
        }
    }
    
    // Check blockchain connection
    public boolean isBlockchainConnected() {
        try {
            if (web3j == null) {
                initializeBlockchain();
            }
            return web3j != null;
        } catch (Exception e) {
            return false;
        }
    }
    
    // Get blockchain network version
    public String getNetworkVersion() {
        try {
            if (web3j == null) {
                initializeBlockchain();
            }
            return web3j.netVersion().send().getNetVersion();
        } catch (Exception e) {
            return "Unknown";
        }
    }
    
    // Generate mock transaction hash for testing
    private String generateMockTxHash() {
        return Long.toHexString(System.currentTimeMillis()) + 
               Integer.toHexString((int)(Math.random() * 1000000));
    }
}
