package com.bibliotecaPartituras.Partituras_app.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "partitura",
       uniqueConstraints = @UniqueConstraint(columnNames = {"titulo", "compositor", "instrumento"}))
public class Partitura {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String titulo;

    @Column(nullable = false)
    private String compositor;

    @Column(nullable = false)
    private String instrumento;

    @Column(nullable = false)
    private String genero;

    // dificultad de interpretación (Fácil/Media/Difícil/Extrema)
    @Column
    private String dificultad; // nullable para no romper filas existentes; default en @PrePersist

    // info del archivo
    @Column(nullable = false)
    private String filename; // nombre del archivo guardado en server

    @Column(nullable = false)
    private Long fileSize; // bytes

    @Column(nullable = false)
    private LocalDateTime uploadedAt;

    @Column(nullable = false)
    private Long downloadCount = 0L;

    // getters y setters (omitir por espacio; genera con IDE o Lombok)
    // ... (ponerlos)
    // Para brevedad, se recomienda usar Lombok en proyectos reales.
    public Partitura() {}

    @PrePersist
    public void prePersist() {
        if (this.dificultad == null || this.dificultad.isBlank()) {
            this.dificultad = "Media";
        }
    }

    // getters y setters a continuación
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }

    public String getCompositor() { return compositor; }
    public void setCompositor(String compositor) { this.compositor = compositor; }

    public String getInstrumento() { return instrumento; }
    public void setInstrumento(String instrumento) { this.instrumento = instrumento; }

    public String getGenero() { return genero; }
    public void setGenero(String genero) { this.genero = genero; }

    public String getDificultad() { return dificultad; }
    public void setDificultad(String dificultad) { this.dificultad = dificultad; }

    public String getFilename() { return filename; }
    public void setFilename(String filename) { this.filename = filename; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public LocalDateTime getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(LocalDateTime uploadedAt) { this.uploadedAt = uploadedAt; }

    public Long getDownloadCount() { return downloadCount; }
    public void setDownloadCount(Long downloadCount) { this.downloadCount = downloadCount; }
}