// lib/providers/partitura_provider.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/partitura.dart';
import '../services/api_service.dart';

class PartituraProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Partitura> _items = [];
  bool loading = false;
  String? error;

  List<Partitura> get items => _items;

  int page = 0;
  int size = 10;
  int totalPages = 1;
  int totalElements = 0;

  Future<void> loadPartituras({String? search, String? instrument, String? genre, String? difficulty, String? sortBy, String? dir, int? pageParam, int? sizeParam}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await api.fetchPartituras(
        search: search,
        instrument: instrument,
        genre: genre,
        difficulty: difficulty,
        sortBy: sortBy,
        dir: dir,
        page: pageParam ?? page,
        size: sizeParam ?? size,
      );
      page = result.number;
      size = result.size;
      totalPages = result.totalPages;
      totalElements = result.totalElements;
      // Filtro adicional en cliente por si el backend no filtra por contains/insensible a mayúsculas
      Iterable<Partitura> filtered = result.content;
      if (instrument != null && instrument.trim().isNotEmpty) {
        final q = instrument.trim().toLowerCase();
        filtered = filtered.where((p) => (p.instrumento).toLowerCase().contains(q));
      }
      if (genre != null && genre.trim().isNotEmpty) {
        final q = genre.trim().toLowerCase();
        filtered = filtered.where((p) => (p.genero).toLowerCase().contains(q));
      }
      if (difficulty != null && difficulty.trim().isNotEmpty) {
        final q = difficulty.trim().toLowerCase();
        filtered = filtered.where((p) => (p.dificultad ?? '').toLowerCase().contains(q));
      }
      _items = filtered.toList();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> deletePartitura(int id) async {
    final ok = await api.deletePartitura(id);
    if (ok) {
      _items.removeWhere((p) => p.id == id);
      notifyListeners();
    }
    return ok;
  }

  Future<Partitura?> upload({
    required String titulo,
    required String compositor,
    required String instrumento,
    required String genero,
    String? dificultad,
    required File pdfFile,
    void Function(int, int)? onProgress,
  }) async {
    try {
      final p = await api.uploadPartitura(
          titulo: titulo,
          compositor: compositor,
          instrumento: instrumento,
          genero: genero,
          dificultad: dificultad,
          pdfFile: pdfFile,
          onSendProgress: onProgress);
      _items.add(p);
      notifyListeners();
      return p;
    } catch (e) {
      rethrow;
    }
  }

  Future<Partitura?> update({
    required int id,
    required String titulo,
    required String compositor,
    required String instrumento,
    required String genero,
    String? dificultad,
    File? pdfFile,
    void Function(int, int)? onProgress,
  }) async {
    try {
      final p = await api.updatePartitura(
        id: id,
        titulo: titulo,
        compositor: compositor,
        instrumento: instrumento,
        genero: genero,
        dificultad: dificultad,
        pdfFile: pdfFile,
        onSendProgress: onProgress,
      );
      final idx = _items.indexWhere((x) => x.id == id);
      if (idx >= 0) {
        _items[idx] = p;
      }
      notifyListeners();
      return p;
    } catch (e) {
      rethrow;
    }
  }
}