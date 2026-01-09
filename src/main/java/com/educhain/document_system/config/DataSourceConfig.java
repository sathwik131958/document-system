package com.educhain.document_system.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.jdbc.DataSourceBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

import javax.sql.DataSource;
import java.net.URI;

@Configuration
public class DataSourceConfig {

    @Value("${DATABASE_URL:}")
    private String databaseUrl;

    @Value("${spring.datasource.url:}")
    private String springDataSourceUrl;

    @Value("${spring.datasource.username:}")
    private String username;

    @Value("${spring.datasource.password:}")
    private String password;

    @Bean
    @Primary
    public DataSource dataSource() {
        if (databaseUrl != null && !databaseUrl.isEmpty() && databaseUrl.startsWith("mysql://")) {
            return createDataSourceFromRailwayUrl(databaseUrl);
        }
        
        return DataSourceBuilder.create()
                .url(springDataSourceUrl.isEmpty() ? "jdbc:mysql://localhost:3306/educhain_db?createDatabaseIfNotExist=true" : springDataSourceUrl)
                .username(username.isEmpty() ? "root" : username)
                .password(password.isEmpty() ? "" : password)
                .driverClassName("com.mysql.cj.jdbc.Driver")
                .build();
    }

    private DataSource createDataSourceFromRailwayUrl(String url) {
        try {
            URI uri = new URI(url.replace("mysql://", "http://"));
            String host = uri.getHost();
            int port = uri.getPort() == -1 ? 3306 : uri.getPort();
            String path = uri.getPath();
            String dbName = path.startsWith("/") ? path.substring(1) : path;
            
            String userInfo = uri.getUserInfo();
            String[] userPass = userInfo != null ? userInfo.split(":") : new String[]{"root", ""};
            String dbUsername = userPass[0];
            String dbPassword = userPass.length > 1 ? userPass[1] : "";

            String jdbcUrl = String.format("jdbc:mysql://%s:%d/%s?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", 
                    host, port, dbName);

            return DataSourceBuilder.create()
                    .url(jdbcUrl)
                    .username(dbUsername)
                    .password(dbPassword)
                    .driverClassName("com.mysql.cj.jdbc.Driver")
                    .build();
        } catch (Exception e) {
            throw new RuntimeException("Failed to parse DATABASE_URL: " + url, e);
        }
    }
}
