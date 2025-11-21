package com.bibliotecaPartituras.Partituras_app.service;

import com.bibliotecaPartituras.Partituras_app.config.FileStorageProperties;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import jakarta.annotation.PostConstruct;
import java.io.IOException;
import java.nio.file.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
public class FileStorageService {

    private final Path fileStorageLocation;
    private final List<Path> fallbackDirectories = new ArrayList<>();

    @Value("${file.fallback-dirs:}")
    private String fallbackDirsRaw;

    public FileStorageService(FileStorageProperties properties) {
        this.fileStorageLocation = Paths.get(properties.getUploadDir()).toAbsolutePath().normalize();
    }

    @PostConstruct
    public void init() {
        try {
            Files.createDirectories(fileStorageLocation);
        } catch (Exception ex) {
            throw new RuntimeException("Could not create upload directory.", ex);
        }

        // Parse fallback directories, separated by ';' or ','
        if (fallbackDirsRaw != null && !fallbackDirsRaw.isBlank()) {
            for (String dir : fallbackDirsRaw.split(";|,")) {
                String trimmed = dir.trim();
                if (!trimmed.isEmpty()) {
                    fallbackDirectories.add(Paths.get(trimmed).toAbsolutePath().normalize());
                }
            }
        }
    }

    public String storeFile(MultipartFile file) {
        // Validar extensión y tamaño antes de llamar aquí (controller)
        String originalFilename = file.getOriginalFilename();
        String original = StringUtils.cleanPath(originalFilename != null ? originalFilename : "");
        String ext = "";
        int i = original.lastIndexOf('.');
        if (i > 0) ext = original.substring(i);
        String storedFileName = UUID.randomUUID().toString() + ext;
        try {
            Path target = this.fileStorageLocation.resolve(storedFileName);
            Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
            return storedFileName;
        } catch (IOException ex) {
            throw new RuntimeException("Could not store file " + original, ex);
        }
    }

    public Path load(String filename) {
        return this.fileStorageLocation.resolve(filename).normalize();
    }

    /**
     * Try to resolve file as Resource. If not found in primary directory, search
     * in optional fallback directories. When found in fallback, copy it to the
     * primary directory to avoid future 404s (self-healing).
     */
    public Resource resolveResourceWithFallback(String filename) {
        Path primary = load(filename);
        try {
            if (Files.exists(primary)) {
                return new UrlResource(primary.toUri());
            }

            // direct path under each fallback dir
            for (Path base : fallbackDirectories) {
                Path candidate = base.resolve(filename).normalize();
                if (Files.exists(candidate)) {
                    Files.createDirectories(primary.getParent());
                    Files.copy(candidate, primary, StandardCopyOption.REPLACE_EXISTING);
                    return new UrlResource(primary.toUri());
                }
            }

            // recursive search by file name (limit depth)
            for (Path base : fallbackDirectories) {
                if (Files.exists(base)) {
                    try (var stream = Files.walk(base, 5)) {
                        var match = stream
                                .filter(Files::isRegularFile)
                                .filter(p -> p.getFileName().toString().equalsIgnoreCase(filename))
                                .findFirst();
                        if (match.isPresent()) {
                            Files.createDirectories(primary.getParent());
                            Files.copy(match.get(), primary, StandardCopyOption.REPLACE_EXISTING);
                            return new UrlResource(primary.toUri());
                        }
                    }
                }
            }
        } catch (IOException ex) {
            throw new RuntimeException("Error resolving file for download", ex);
        }
        return null;
    }

    public boolean delete(String filename) {
        try {
            Path f = load(filename);
            return Files.deleteIfExists(f);
        } catch (IOException ex) {
            return false;
        }
    }
}