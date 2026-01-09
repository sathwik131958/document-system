package com.educhain.document_system.controller;

import com.educhain.document_system.service.BlockchainService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.sql.Connection;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class HealthController {
    
    @Autowired
    private BlockchainService blockchainService;
    
    @Autowired
    private DataSource dataSource;
    
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        Map<String, Object> response = new HashMap<>();
        String overallStatus = "UP";
        
        response.put("service", "EduChain Document System");
        response.put("timestamp", System.currentTimeMillis());
        
        Map<String, Object> database = new HashMap<>();
        try (Connection conn = dataSource.getConnection()) {
            boolean valid = conn.isValid(2);
            database.put("status", valid ? "UP" : "DOWN");
            database.put("connected", valid);
            if (!valid) overallStatus = "DEGRADED";
        } catch (Exception e) {
            database.put("status", "DOWN");
            database.put("error", e.getMessage());
            overallStatus = "DEGRADED";
        }
        response.put("database", database);
        
        Map<String, Object> blockchain = new HashMap<>();
        try {
            boolean blockchainConnected = blockchainService.isBlockchainConnected();
            String networkVersion = blockchainService.getNetworkVersion();
            blockchain.put("status", blockchainConnected ? "UP" : "DOWN");
            blockchain.put("connected", blockchainConnected);
            blockchain.put("network", networkVersion);
            if (!blockchainConnected) overallStatus = "DEGRADED";
        } catch (Exception e) {
            blockchain.put("status", "DOWN");
            blockchain.put("connected", false);
            blockchain.put("error", e.getMessage());
            overallStatus = "DEGRADED";
        }
        response.put("blockchain", blockchain);
        
        response.put("status", overallStatus);
        
        if ("UP".equals(overallStatus)) {
            return ResponseEntity.ok(response);
        } else {
            return ResponseEntity.status(503).body(response);
        }
    }
    
    @GetMapping("/ready")
    public ResponseEntity<Map<String, Object>> readiness() {
        Map<String, Object> response = new HashMap<>();
        try (Connection conn = dataSource.getConnection()) {
            boolean valid = conn.isValid(2);
            response.put("ready", valid);
            if (valid) {
                return ResponseEntity.ok(response);
            } else {
                return ResponseEntity.status(503).body(response);
            }
        } catch (Exception e) {
            response.put("ready", false);
            response.put("error", e.getMessage());
            return ResponseEntity.status(503).body(response);
        }
    }
}
