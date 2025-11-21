// lib/models/partitura.dart
class Partitura {
  final int? id;
  final String titulo;
  final String compositor;
  final String instrumento;
  final String genero;
  final String? dificultad; // nuevo campo opcional
  final String? archivoUrl; // URL para descargar/visualizar el PDF
  final int contadorDescargas;
  final String? albumArtUrl; // enriquecimiento cliente
  final String? albumName;   // enriquecimiento cliente

  Partitura({
    this.id,
    required this.titulo,
    required this.compositor,
    required this.instrumento,
    required this.genero,
    this.dificultad,
    this.archivoUrl,
    this.contadorDescargas = 0,
    this.albumArtUrl,
    this.albumName,
  });

  factory Partitura.fromJson(Map<String, dynamic> json) {
    String? parseDificultad(dynamic raw) {
      if (raw == null) return null;
      if (raw is String) return raw;
      if (raw is Map) {
        // intenta campos comunes en APIs
        final cand = raw['name'] ?? raw['valor'] ?? raw['value'] ?? raw['descripcion'] ?? raw['descripcionCorta'];
        if (cand is String) return cand;
      }
      return raw.toString();
    }

    // admitir nombres alternativos del backend
    final dif = parseDificultad(
      json['dificultad'] ??
      json['nivelDificultad'] ??
      json['nivel_dificultad'] ??
      json['nivel'] ??
      json['difficulty'] ??
      json['difficultyLevel'],
    );

    return Partitura(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      titulo: json['titulo'] ?? '',
      compositor: json['compositor'] ?? '',
      instrumento: json['instrumento'] ?? '',
      genero: json['genero'] ?? '',
      dificultad: dif,
      archivoUrl: json['archivoUrl'] ?? json['archivo'],
      contadorDescargas: json['contadorDescargas'] ?? json['downloads'] ?? 0,
      albumArtUrl: json['albumArtUrl'] as String?,
      albumName: json['albumName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'titulo': titulo,
      'compositor': compositor,
      'instrumento': instrumento,
      'genero': genero,
      if (dificultad != null) 'dificultad': dificultad,
      if (albumArtUrl != null) 'albumArtUrl': albumArtUrl,
      if (albumName != null) 'albumName': albumName,
      // archivo se maneja aparte (multipart)
    };
  }
}