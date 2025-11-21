import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../constants/api.dart';
// lib/screens/upload_screen.dart
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../widgets/gradient_scaffold.dart';
import 'package:file_picker/file_picker.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  Future<void> uploadPartitura({
    required String titulo,
    required String compositor,
    required String instrumento,
    required String genero,
    required String dificultad,
    required File? selectedFile,
    required Uint8List? selectedFileBytes,
    required String selectedFileName,
  }) async {
    var uri = Uri.parse(ApiConfig.partituras);
    var request = http.MultipartRequest('POST', uri);

    // Campos del formulario
    request.fields['titulo'] = titulo;
    request.fields['compositor'] = compositor;
    request.fields['instrumento'] = instrumento;
    request.fields['genero'] = genero;
    request.fields['dificultad'] = dificultad;

    // Archivo PDF
    if (selectedFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', selectedFile.path, contentType: MediaType('application', 'pdf')));
    } else if (selectedFileBytes != null) {
      request.files.add(http.MultipartFile.fromBytes('file', selectedFileBytes, filename: selectedFileName, contentType: MediaType('application', 'pdf')));
    }

    // Enviar
    final response = await request.send();
    if (response.statusCode == 200 || response.statusCode == 201) {
      // Éxito
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF subido con éxito.')));
    } else {
      // Error: intentar leer mensaje del backend
      String? msg;
      try {
        final body = await http.Response.fromStream(response);
        if (body.body.isNotEmpty) {
          try {
            final map = jsonDecode(body.body);
            if (map is Map && map['message'] is String) {
              msg = map['message'] as String;
            } else {
              msg = body.body;
            }
          } catch (_) {
            msg = body.body;
          }
        }
      } catch (_) {}
      if (!mounted) return;
      if (response.statusCode == 400 || response.statusCode == 409) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg ?? 'Solicitud inválida')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error interno, inténtalo de nuevo')));
      }
    }
  }
  final _formKey = GlobalKey<FormState>();
  final TextEditingController tituloCtrl = TextEditingController();
  final TextEditingController compositorCtrl = TextEditingController();
  final TextEditingController instrumentoCtrl = TextEditingController();
  final TextEditingController generoCtrl = TextEditingController();
  String? dificultad;
  File? selectedFile;
  Uint8List? selectedFileBytes;
  String? selectedFileName;
  double progress = 0;

  Future<void> pickPdf() async {
  final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null) {
      setState(() {
        selectedFileName = res.files.single.name;
        if (res.files.single.bytes != null) {
          // Web: usar bytes
          selectedFileBytes = res.files.single.bytes;
          selectedFile = null;
        } else if (res.files.single.path != null) {
          // Móvil: usar File
          selectedFile = File(res.files.single.path!);
          selectedFileBytes = null;
        }
      });
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (dificultad == null || dificultad!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una dificultad')));
      return;
    }
    if (selectedFile == null && selectedFileBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un archivo PDF (máx 10MB)')));
      return;
    }
    int fileLen = 0;
    if (selectedFile != null) {
      fileLen = await selectedFile!.length();
    } else if (selectedFileBytes != null) {
      fileLen = selectedFileBytes!.length;
    }
    if (fileLen > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El archivo supera 10 MB')));
      return;
    }
    // Validar extensión
    final name = (selectedFileName ?? '').toLowerCase();
    if (!name.endsWith('.pdf')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El archivo debe ser .pdf')));
      return;
    }
    // ...continúa el envío usando selectedFileBytes para web y selectedFile para móvil

    try {
      await uploadPartitura(
        titulo: tituloCtrl.text.trim(),
        compositor: compositorCtrl.text.trim(),
        instrumento: instrumentoCtrl.text.trim(),
        genero: generoCtrl.text.trim(),
        dificultad: dificultad!,
        selectedFile: selectedFile,
        selectedFileBytes: selectedFileBytes,
        selectedFileName: selectedFileName ?? 'file.pdf',
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Subir partitura')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.trim().length < 2) ? 'Ingrese título (mín. 2 caracteres)' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: compositorCtrl,
                decoration: const InputDecoration(labelText: 'Compositor'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese compositor' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: instrumentoCtrl,
                decoration: const InputDecoration(labelText: 'Instrumento'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese instrumento' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: generoCtrl,
                decoration: const InputDecoration(labelText: 'Género'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese género' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: dificultad,
                decoration: const InputDecoration(labelText: 'Dificultad'),
                items: const [
                  DropdownMenuItem(value: 'Fácil', child: Text('Fácil')),
                  DropdownMenuItem(value: 'Media', child: Text('Media')),
                  DropdownMenuItem(value: 'Difícil', child: Text('Difícil')),
                  DropdownMenuItem(value: 'Extrema', child: Text('Extrema')),
                ],
                validator: (v) => (v == null || v.isEmpty) ? 'Seleccione una dificultad' : null,
                onChanged: (v) => setState(() => dificultad = v),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: Text(
                  selectedFileName == null
                      ? 'Seleccionar PDF'
                      : 'PDF: ${selectedFileName!}',
                ),
                onPressed: pickPdf,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
              const SizedBox(height: 16),
              if (progress > 0 && progress < 1) LinearProgressIndicator(value: progress),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: submit,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: const Text('Subir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}