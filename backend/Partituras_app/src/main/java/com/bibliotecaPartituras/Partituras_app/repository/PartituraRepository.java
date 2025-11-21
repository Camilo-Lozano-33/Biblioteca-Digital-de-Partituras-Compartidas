package com.bibliotecaPartituras.Partituras_app.repository;

import com.bibliotecaPartituras.Partituras_app.entity.Partitura;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PartituraRepository extends JpaRepository<Partitura, Long> {

    // Verifica si ya existe una partitura con mismo título, compositor e instrumento
    boolean existsByTituloIgnoreCaseAndCompositorIgnoreCaseAndInstrumentoIgnoreCase(
            String titulo, String compositor, String instrumento);

    // Buscar por coincidencia parcial en título o compositor
    Page<Partitura> findByTituloContainingIgnoreCaseOrCompositorContainingIgnoreCase(
            String titulo, String compositor, Pageable pageable);

    // Filtrar por instrumento
    Page<Partitura> findByInstrumentoIgnoreCase(String instrumento, Pageable pageable);

    // Filtrar por género
    Page<Partitura> findByGeneroIgnoreCase(String genero, Pageable pageable);

    // Filtrar por instrumento y género al mismo tiempo
    Page<Partitura> findByInstrumentoIgnoreCaseAndGeneroIgnoreCase(
            String instrumento, String genero, Pageable pageable);

    // Buscar con coincidencia parcial + filtros combinados
    Page<Partitura> findByTituloContainingIgnoreCaseOrCompositorContainingIgnoreCaseAndInstrumentoIgnoreCaseAndGeneroIgnoreCase(
            String titulo, String compositor, String instrumento, String genero, Pageable pageable);
}