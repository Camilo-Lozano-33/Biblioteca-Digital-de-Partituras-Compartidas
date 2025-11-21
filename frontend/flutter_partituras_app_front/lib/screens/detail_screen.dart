// lib/screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/partitura.dart';
import '../providers/partitura_provider.dart';
import 'edit_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../widgets/gradient_scaffold.dart';
import '../services/music_lookup_service.dart';

class DetailScreen extends StatefulWidget {
  final int partituraId;
  const DetailScreen({super.key, required this.partituraId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Partitura? p;
  bool loading = true;
  String? error;
  Uri? _albumArt; // obtenido en cliente
  String? _albumName;

  final ApiService api = ApiService();

  Widget _difficultyChip(String? d) {
    if (d == null || d.trim().isEmpty) return const SizedBox.shrink();
    final v = d.toLowerCase();
    Color bg;
    Color fg = Colors.white;
    IconData icon;
    if (v.contains('fácil') || v.contains('facil') || v.contains('baja') || v.contains('easy')) {
      bg = Colors.green.shade600;
      icon = Icons.speed; // mismo ícono que "extrema"
    } else if (v.contains('media') || v.contains('medio') || v.contains('moderad') || v.contains('medium')) {
      bg = Colors.amber.shade700;
      fg = Colors.white;
      icon = Icons.speed; // mismo ícono que "extrema"
    } else if (v.contains('difícil') || v.contains('dificil') || v.contains('alta') || v.contains('hard')) {
      bg = Colors.red.shade700;
      icon = Icons.speed; // mismo ícono que "extrema"
    } else if (v.contains('extrema') || v.contains('extreme') || v.contains('muy alta')) {
      bg = Colors.black;
      fg = Colors.redAccent.shade200;
      icon = Icons.warning_rounded; // icono de dificultad "Difícil" anterior
    } else {
      bg = Colors.deepPurple.shade400;
      icon = Icons.speed;
    }
    return Chip(
      avatar: Icon(icon, size: 16, color: fg),
      label: Text(d, style: TextStyle(color: fg)),
      backgroundColor: bg,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final part = await api.getPartitura(widget.partituraId);
      setState(() {
        p = part;
      });
      // Intentar enriquecer con carátula si hay título y compositor
      if (p != null && (p!.titulo).trim().isNotEmpty && (p!.compositor).trim().isNotEmpty) {
        final res = await MusicLookupService.fetchByTitleArtist(
          title: p!.titulo,
          artist: p!.compositor,
        );
        if (res != null && mounted) {
          setState(() {
            _albumArt = res.artworkUrl;
            _albumName = res.albumName;
          });
        }
      }
    } catch (e) {
      error = e.toString();
    }
    setState(() {
      loading = false;
    });
  }

  Future<void> download() async {
    if (p == null) return;
    final url = api.downloadUrl(p!);
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      // backend debe incrementar contador al acceder a /download
      await load(); // recargar para ver contadores
    } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se puede abrir la URL')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<PartituraProvider>(context, listen: false);
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Detalles de la partitura'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: p == null
                ? null
                : () async {
                    final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditScreen(partitura: p!)));
                    if (res == true) {
                      await prov.loadPartituras();
                      await load();
                    }
                  },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: p == null
                ? null
                : () async {
                    final ok = await prov.deletePartitura(p!.id!);
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Eliminado')));
                      if (!mounted) return;
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo eliminar')));
                    }
                  },
          ),
        ],
      ),
    body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Error: $error'))
              : p == null
                  ? const Center(child: Text('No encontrado'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Hero(
                            tag: 'title-${p!.id}',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                p!.titulo,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Column(
                                children: [
                                  if (_albumArt != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.network(
                                              _albumArt!.toString(),
                                              width: 84,
                                              height: 84,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => Container(
                                                width: 84,
                                                height: 84,
                                                alignment: Alignment.center,
                                                color: Colors.black12,
                                                child: const Icon(Icons.broken_image),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                if (_albumName != null && _albumName!.isNotEmpty)
                                                  Text(
                                                    _albumName!,
                                                    style: Theme.of(context).textTheme.titleSmall,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                Text(
                                                  p!.compositor,
                                                  style: Theme.of(context).textTheme.bodySmall,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ListTile(
                                    leading: const Icon(Icons.person),
                                    title: const Text('Compositor'),
                                    subtitle: Text(p!.compositor),
                                  ),
                                  const Divider(height: 0),
                                  ListTile(
                                    leading: const Icon(Icons.piano),
                                    title: const Text('Instrumento'),
                                    subtitle: Text(p!.instrumento),
                                  ),
                                  const Divider(height: 0),
                                  ListTile(
                                    leading: const Icon(Icons.category),
                                    title: const Text('Género'),
                                    subtitle: Text(p!.genero),
                                  ),
                                  const Divider(height: 0),
                                  if ((p!.dificultad ?? '').isNotEmpty)
                                    ListTile(
                                      leading: const Icon(Icons.speed),
                                      title: const Text('Dificultad'),
                                      subtitle: Text(p!.dificultad!),
                                      trailing: _difficultyChip(p!.dificultad),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                icon: const Icon(Icons.download),
                                label: const Text('Descargar / Abrir PDF'),
                                onPressed: download,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (p!.archivoUrl != null && p!.archivoUrl!.isNotEmpty)
                            SizedBox(
                              height: 420,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: _PdfPreview(url: api.downloadUrl(p!)),
                              ),
                            ),
                        ],
                      ),
                    ),
    );
  }
}

class _PdfPreview extends StatelessWidget {
  final String url;
  const _PdfPreview({required this.url});

  @override
  Widget build(BuildContext context) {
    // El visor de Syncfusion maneja errores internos (por CORS o URL no válida)
    return SfPdfViewer.network(
      url,
      canShowScrollHead: true,
      canShowScrollStatus: true,
    );
  }
}