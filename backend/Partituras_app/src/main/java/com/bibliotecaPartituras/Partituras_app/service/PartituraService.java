package com.bibliotecaPartituras.Partituras_app.service;

import com.bibliotecaPartituras.Partituras_app.dto.PartituraRequest;
import com.bibliotecaPartituras.Partituras_app.entity.Partitura;
import com.bibliotecaPartituras.Partituras_app.repository.PartituraRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.*;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.core.io.Resource;

import java.time.LocalDateTime;
import java.util.Optional;

@Service
public class PartituraService {

    @Autowired
    private PartituraRepository repository;

    @Autowired
    private FileStorageService fileStorageService;

    // ✅ Crear una nueva partitura (validando duplicados)
    public Partitura createPartitura(PartituraRequest req, MultipartFile file) {
        if (repository.existsByTituloIgnoreCaseAndCompositorIgnoreCaseAndInstrumentoIgnoreCase(
                req.getTitulo(), req.getCompositor(), req.getInstrumento())) {
            throw new IllegalArgumentException("Ya existe una partitura con el mismo título, compositor e instrumento.");
        }

        String storedName = fileStorageService.storeFile(file);

        Partitura p = new Partitura();
        p.setTitulo(req.getTitulo());
        p.setCompositor(req.getCompositor());
        p.setInstrumento(req.getInstrumento());
        p.setGenero(req.getGenero());
        p.setDificultad(normalizeDificultadOrDefault(req.getDificultad()));
        p.setFilename(storedName);
        p.setFileSize(file.getSize());
        p.setUploadedAt(LocalDateTime.now());
        p.setDownloadCount(0L);

        return repository.save(p);
    }

    // ✅ Listar partituras con búsqueda y filtros sin usar @Query (no genera errores)
    public Page<Partitura> list(String search, String instrumento, String genero,
                                String sortBy, String dir, int page, int size) {

        // Configuración del orden
        Sort sort = Sort.unsorted();
        if (sortBy != null && !sortBy.isBlank()) {
            Sort.Direction direction = "desc".equalsIgnoreCase(dir) ? Sort.Direction.DESC : Sort.Direction.ASC;
            switch (sortBy.toLowerCase()) {
                case "titulo" -> sort = Sort.by(direction, "titulo");
                case "compositor" -> sort = Sort.by(direction, "compositor");
                case "descargas", "downloads" -> sort = Sort.by(direction, "downloadCount");
            }
        }

        Pageable pageable = PageRequest.of(page, size, sort);

        // ✅ Selección del método correcto según los filtros
        boolean hasSearch = search != null && !search.isBlank();
        boolean hasInstrumento = instrumento != null && !instrumento.isBlank();
        boolean hasGenero = genero != null && !genero.isBlank();

        if (hasSearch && hasInstrumento && hasGenero) {
            return repository.findByTituloContainingIgnoreCaseOrCompositorContainingIgnoreCaseAndInstrumentoIgnoreCaseAndGeneroIgnoreCase(
                    search, search, instrumento, genero, pageable);
        } else if (hasSearch && !hasInstrumento && !hasGenero) {
            return repository.findByTituloContainingIgnoreCaseOrCompositorContainingIgnoreCase(search, search, pageable);
        } else if (!hasSearch && hasInstrumento && hasGenero) {
            return repository.findByInstrumentoIgnoreCaseAndGeneroIgnoreCase(instrumento, genero, pageable);
        } else if (hasSearch && hasInstrumento && !hasGenero) {
            // Si quieres, puedes agregar otro método con solo instrumento
            return repository.findByTituloContainingIgnoreCaseOrCompositorContainingIgnoreCase(search, search, pageable);
        } else {
            // Sin filtros: devolver todo paginado
            return repository.findAll(pageable);
        }
    }

    public Optional<Partitura> findById(Long id) {
        return repository.findById(id);
    }

    public Partitura update(Long id, PartituraRequest req, MultipartFile file) {
        Partitura p = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Partitura no encontrada"));

        // Validar duplicados si cambian los campos principales
        if (!p.getTitulo().equalsIgnoreCase(req.getTitulo()) ||
                !p.getCompositor().equalsIgnoreCase(req.getCompositor()) ||
                !p.getInstrumento().equalsIgnoreCase(req.getInstrumento())) {

            if (repository.existsByTituloIgnoreCaseAndCompositorIgnoreCaseAndInstrumentoIgnoreCase(
                    req.getTitulo(), req.getCompositor(), req.getInstrumento())) {
                throw new IllegalArgumentException("Ya existe una partitura con el mismo título, compositor e instrumento.");
            }
        }

        p.setTitulo(req.getTitulo());
        p.setCompositor(req.getCompositor());
        p.setInstrumento(req.getInstrumento());
        p.setGenero(req.getGenero());
        // Actualizar dificultad solo si llega un valor (permite editar sin tocar otros campos)
        if (req.getDificultad() != null && !req.getDificultad().isBlank()) {
            p.setDificultad(normalizeDificultadOrDefault(req.getDificultad()));
        }

        // Si se sube un nuevo archivo, reemplazarlo
        if (file != null && !file.isEmpty()) {
            fileStorageService.delete(p.getFilename());
            String stored = fileStorageService.storeFile(file);
            p.setFilename(stored);
            p.setFileSize(file.getSize());
            p.setUploadedAt(LocalDateTime.now());
        }

        return repository.save(p);
    }

    public void delete(Long id) {
        Partitura p = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Partitura no encontrada"));
        fileStorageService.delete(p.getFilename());
        repository.delete(p);
    }

    public java.nio.file.Path getFilePath(String filename) {
        return fileStorageService.load(filename);
    }

    public Resource getResourceWithFallback(String filename) {
        return fileStorageService.resolveResourceWithFallback(filename);
    }

    public Partitura incrementDownload(Long id) {
        Partitura p = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Partitura no encontrada"));
        p.setDownloadCount(p.getDownloadCount() + 1);
        return repository.save(p);
    }

    private static String normalizeDificultadOrDefault(String d) {
        if (d == null || d.isBlank()) return "Media";
        String s = d.trim().toLowerCase();
        // aceptar con o sin tilde
        return switch (s) {
            case "facil", "fácil" -> "Fácil";
            case "media" -> "Media";
            case "dificil", "difícil" -> "Difícil";
            case "extrema" -> "Extrema";
            default -> throw new IllegalArgumentException("Dificultad inválida. Use: Fácil, Media, Difícil o Extrema.");
        };
    }
}
