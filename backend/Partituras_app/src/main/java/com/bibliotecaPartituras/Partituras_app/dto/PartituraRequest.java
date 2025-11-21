package com.bibliotecaPartituras.Partituras_app.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class PartituraRequest {

    @NotBlank
    @Size(min = 2, max = 200)
    private String titulo;

    @NotBlank
    @Size(min = 2, max = 200)
    private String compositor;

    @NotBlank
    private String instrumento;

    @NotBlank
    private String genero;

    // Opcional: si no llega, se usa "Media"
    private String dificultad;

    // getters y setters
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
}