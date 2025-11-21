package com.bibliotecaPartituras.Partituras_app.controller;

import com.bibliotecaPartituras.Partituras_app.dto.PartituraRequest;
import com.bibliotecaPartituras.Partituras_app.dto.PartituraResponse;
import com.bibliotecaPartituras.Partituras_app.entity.Partitura;
import com.bibliotecaPartituras.Partituras_app.service.PartituraService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.Resource;
import org.springframework.data.domain.Page;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.nio.file.Files;
import java.util.Optional;

@RestController
@RequestMapping("/api/partituras")
public class PartituraController {

    @Autowired
    private PartituraService service;

    @PostMapping
    public ResponseEntity<?> create(@Valid @ModelAttribute PartituraRequest req, @RequestParam("file") MultipartFile file) {
        // Validar archivo
        if (file.isEmpty()) {
            return ResponseEntity.badRequest().body("Debe seleccionar un archivo PDF.");
        }
        // Validar extensión PDF
        String filename = file.getOriginalFilename();
        if (filename == null || !filename.toLowerCase().endsWith(".pdf")) {
            return ResponseEntity.badRequest().body("El archivo debe tener extensión .pdf");
        }
        // Tamaño max 10MB
        if (file.getSize() > 10 * 1024 * 1024) {
            return ResponseEntity.badRequest().body("El archivo supera el tamaño máximo permitido (10MB).");
        }

        try {
            Partitura p = service.createPartitura(req, file);
            PartituraResponse res = mapToResponse(p);
            return ResponseEntity.ok(res);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Error al guardar la partitura: " + e.getMessage());
        }
    }

    @GetMapping
    public ResponseEntity<Page<PartituraResponse>> list(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String instrumento,
            @RequestParam(required = false) String genero,
            @RequestParam(required = false) String sortBy,
            @RequestParam(required = false) String dir,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        Page<Partitura> partituras = service.list(search, instrumento, genero, sortBy, dir, page, size);
        Page<PartituraResponse> responses = partituras.map(this::mapToResponse);
        return ResponseEntity.ok(responses);
    }

    @GetMapping("/{id}")
    public ResponseEntity<PartituraResponse> getById(@PathVariable Long id) {
        Optional<Partitura> opt = service.findById(id);
        if (opt.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        PartituraResponse res = mapToResponse(opt.get());
        return ResponseEntity.ok(res);
    }

    @PutMapping("/{id}")
    public ResponseEntity<PartituraResponse> update(@PathVariable Long id, @Valid @ModelAttribute PartituraRequest req, @RequestParam(value = "file", required = false) MultipartFile file) {
        Partitura p = service.update(id, req, file);
        PartituraResponse res = mapToResponse(p);
        return ResponseEntity.ok(res);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{id}/download")
    public ResponseEntity<Resource> download(@PathVariable Long id, HttpServletRequest request) {
        Optional<Partitura> opt = service.findById(id);
        if (opt.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        Partitura p = opt.get();

        Resource resource = service.getResourceWithFallback(p.getFilename());
        if (resource == null || !resource.exists()) {
            return ResponseEntity.notFound().build();
        }

        String contentType;
        try {
            contentType = Files.probeContentType(resource.getFile().toPath());
        } catch (Exception e) {
            contentType = "application/octet-stream";
        }

        // Incrementar contador solo cuando el archivo está disponible
        service.incrementDownload(id);

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(contentType))
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + p.getFilename() + "\"")
                .body(resource);
    }

    private PartituraResponse mapToResponse(Partitura p) {
        PartituraResponse res = new PartituraResponse();
        res.setId(p.getId());
        res.setTitulo(p.getTitulo());
        res.setCompositor(p.getCompositor());
        res.setInstrumento(p.getInstrumento());
        res.setGenero(p.getGenero());
        // usar valor almacenado o "Media" si viniera nulo en filas antiguas
        res.setDificultad(p.getDificultad() != null ? p.getDificultad() : "Media");
        res.setFilename(p.getFilename());
        res.setFileSize(p.getFileSize());
        res.setUploadedAt(p.getUploadedAt());
        res.setDownloadCount(p.getDownloadCount());
        return res;
    }
}
