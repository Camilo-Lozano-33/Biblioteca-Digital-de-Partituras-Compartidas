// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
// import 'package:dio/src/form_data.dart' show MediaType;
import 'package:http/http.dart' as http;
import '../constants/api.dart';
import '../models/partitura.dart';
import '../models/page_result.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<PageResult<Partitura>> fetchPartituras({
    String? search,
    String? instrument,
    String? genre,
    String? difficulty,
    String? sortBy,
    String? dir,
    int page = 0,
    int size = 10,
  }) async {
    final uri = Uri.parse(ApiConfig.partituras).replace(queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (instrument != null && instrument.isNotEmpty) 'instrument': instrument,
      if (genre != null && genre.isNotEmpty) 'genre': genre,
      if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
      if (sortBy != null && sortBy.isNotEmpty) 'sortBy': sortBy,
      if (dir != null && dir.isNotEmpty) 'dir': dir,
      'page': '$page',
      'size': '$size',
    });
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final responseJson = json.decode(res.body);
      final List data = responseJson['content'] ?? [];
      final items = data.map((e) => Partitura.fromJson(e)).toList();
      return PageResult(
        content: items,
        totalElements: responseJson['totalElements'] ?? items.length,
        totalPages: responseJson['totalPages'] ?? 1,
        number: responseJson['number'] ?? page,
        size: responseJson['size'] ?? size,
      );
    } else {
      throw Exception('Error al cargar partituras: ${res.statusCode}');
    }
  }

  Future<Partitura> getPartitura(int id) async {
  final res = await http.get(Uri.parse("${ApiConfig.partituras}/$id"));
    if (res.statusCode == 200) {
      return Partitura.fromJson(json.decode(res.body));
    } else {
      throw Exception('Error al obtener detalle: ${res.statusCode}');
    }
  }

  Future<bool> deletePartitura(int id) async {
  final res = await http.delete(Uri.parse("${ApiConfig.partituras}/$id"));
    return res.statusCode == 200 || res.statusCode == 204;
  }

  /// Subir una partitura con archivo PDF
  /// [onSendProgress] recibe (sent, total)
  Future<Partitura> uploadPartitura({
    required String titulo,
    required String compositor,
    required String instrumento,
    required String genero,
    String? dificultad,
    File? pdfFile,
    Uint8List? pdfBytes,
    String? pdfFileName,
    void Function(int, int)? onSendProgress,
  }) async {
    MultipartFile filePart;
    String fileName = pdfFileName ?? (pdfFile != null ? pdfFile.path.split('/').last : 'file.pdf');
    if (pdfFile != null) {
      filePart = await MultipartFile.fromFile(pdfFile.path, filename: fileName);
    } else if (pdfBytes != null) {
  filePart = MultipartFile.fromBytes(pdfBytes, filename: fileName);
    } else {
      throw Exception('No se proporcionó archivo PDF');
    }
    final formData = FormData.fromMap({
      'titulo': titulo,
      'compositor': compositor,
      'instrumento': instrumento,
      'genero': genero,
      if (dificultad != null && dificultad.isNotEmpty) 'dificultad': dificultad,
      'file': filePart,
    });
    try {
      final resp = await _dio.post(ApiConfig.partituras, data: formData, onSendProgress: onSendProgress);
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return Partitura.fromJson(resp.data);
      } else {
        throw Exception('Error al subir: ${resp.statusCode}');
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode ?? 0;
      final data = e.response?.data;
      final message = (data is Map && data['message'] is String) ? data['message'] as String : null;
      if (code == 400 || code == 409) {
        throw Exception(message ?? 'Solicitud inválida');
      }
      throw Exception('Error interno, inténtalo de nuevo');
    }
  }

  Future<Partitura> updatePartitura({
    required int id,
    required String titulo,
    required String compositor,
    required String instrumento,
    required String genero,
    String? dificultad,
    File? pdfFile,
    void Function(int, int)? onSendProgress,
  }) async {
    Map<String, dynamic> map = {
      'titulo': titulo,
      'compositor': compositor,
      'instrumento': instrumento,
      'genero': genero,
    };

    if (dificultad != null && dificultad.isNotEmpty) {
      map['dificultad'] = dificultad;
    }

    if (pdfFile != null) {
      final fileName = pdfFile.path.split('/').last;
  map['file'] = await MultipartFile.fromFile(pdfFile.path, filename: fileName);
    }

    final formData = FormData.fromMap(map);
  final resp = await _dio.put("${ApiConfig.partituras}/$id", data: formData, onSendProgress: onSendProgress);
    if (resp.statusCode == 200) {
      return Partitura.fromJson(resp.data);
    } else {
      throw Exception('Error al actualizar: ${resp.statusCode}');
    }
  }

  /// Abrir la URL del archivo: usualmente no se necesita especial; backend debe devolver Location o URL.
  String downloadUrl(Partitura p) {
    if (p.archivoUrl != null && p.archivoUrl!.isNotEmpty) return p.archivoUrl!;
    // fallback: si el backend sirve en ruta /api/partituras/{id}/download
    if (p.id != null) {
      return "${ApiConfig.partituras}/${p.id}/download";
    }
    throw Exception('No hay URL de descarga disponible');
  }
}

/// pequeña util para content-type (Dio no trae MediaType simple)
class MediaTypeParser {
  static MediaType parse(String value) {
    final parts = value.split('/');
    if (parts.length == 2) {
      return MediaType(parts[0], parts[1]);
    } else {
      return MediaType('application', 'octet-stream');
    }
  }
}

class MediaType {
  final String type;
  final String subtype;
  MediaType(this.type, this.subtype);
  @override
  String toString() => '$type/$subtype';
}