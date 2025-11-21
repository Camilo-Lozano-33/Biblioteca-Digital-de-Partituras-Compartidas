package com.bibliotecaPartituras.Partituras_app;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import com.bibliotecaPartituras.Partituras_app.config.FileStorageProperties;

@SpringBootApplication
@EnableConfigurationProperties(FileStorageProperties.class)
public class PartiturasAppApplication {
    public static void main(String[] args) {
        SpringApplication.run(PartiturasAppApplication.class, args);
    }
}