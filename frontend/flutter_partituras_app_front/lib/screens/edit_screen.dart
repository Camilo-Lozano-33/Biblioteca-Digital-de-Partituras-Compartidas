// lib/screens/edit_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/partitura.dart';
import '../providers/partitura_provider.dart';
import '../widgets/gradient_scaffold.dart';

class EditScreen extends StatefulWidget {
  final Partitura partitura;
  const EditScreen({super.key, required this.partitura});
  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController tituloCtrl;
  late TextEditingController compositorCtrl;
  late TextEditingController instrumentoCtrl;
  late TextEditingController generoCtrl;
  String? dificultad;

  File? selectedFile;
  double progress = 0;

  @override
  void initState() {
    super.initState();
    tituloCtrl = TextEditingController(text: widget.partitura.titulo);
    compositorCtrl = TextEditingController(text: widget.partitura.compositor);
    instrumentoCtrl = TextEditingController(text: widget.partitura.instrumento);
    generoCtrl = TextEditingController(text: widget.partitura.genero);
    dificultad = widget.partitura.dificultad;
  }

  Future<void> pickPdf() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null && res.files.single.path != null) {
      setState(() {
        selectedFile = File(res.files.single.path!);
      });
    }
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = Provider.of<PartituraProvider>(context, listen: false);
    try {
      await prov.update(
        id: widget.partitura.id!,
        titulo: tituloCtrl.text.trim(),
        compositor: compositorCtrl.text.trim(),
        instrumento: instrumentoCtrl.text.trim(),
        genero: generoCtrl.text.trim(),
        dificultad: (dificultad != null && dificultad!.trim().isNotEmpty) ? dificultad!.trim() : null,
        pdfFile: selectedFile,
        onProgress: (s, t) {
          setState(() {
            progress = t > 0 ? s / t : 0;
          });
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Actualizado')));
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Editar partitura')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: tituloCtrl,
                        decoration: const InputDecoration(labelText: 'Título', prefixIcon: Icon(Icons.title)),
                        validator: (v) => (v == null || v.trim().length < 2) ? 'Título mínimo 2 caracteres' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: compositorCtrl,
                        decoration: const InputDecoration(labelText: 'Compositor', prefixIcon: Icon(Icons.person)),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese compositor' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: instrumentoCtrl,
                        decoration: const InputDecoration(labelText: 'Instrumento', prefixIcon: Icon(Icons.piano)),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese instrumento' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: generoCtrl,
                        decoration: const InputDecoration(labelText: 'Género', prefixIcon: Icon(Icons.category)),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingrese género' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: dificultad,
                        decoration: const InputDecoration(labelText: 'Dificultad (opcional)', prefixIcon: Icon(Icons.speed)),
                        items: const [
                          DropdownMenuItem(value: 'Fácil', child: Text('Fácil')),
                          DropdownMenuItem(value: 'Media', child: Text('Media')),
                          DropdownMenuItem(value: 'Difícil', child: Text('Difícil')),
                          DropdownMenuItem(value: 'Extrema', child: Text('Extrema')),
                        ],
                        onChanged: (v) => setState(() => dificultad = v),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.attach_file),
                        label: Text(selectedFile == null ? 'Reemplazar PDF (opcional)' : 'PDF: ${selectedFile!.path.split('/').last}'),
                        onPressed: pickPdf,
                      ),
                      const SizedBox(height: 10),
                      if (progress > 0 && progress < 1) LinearProgressIndicator(value: progress),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: save, child: const Text('Guardar cambios')),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}