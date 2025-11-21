// lib/widgets/partitura_tile.dart
import 'package:flutter/material.dart';

import '../models/partitura.dart';
import '../screens/detail_screen.dart';
import '../services/music_lookup_service.dart';

class PartituraTile extends StatefulWidget {
  final Partitura partitura;
  final VoidCallback? onUpdated;
  final VoidCallback? onDeleted;

  const PartituraTile({
    super.key,
    required this.partitura,
    this.onUpdated,
    this.onDeleted,
  });

  @override
  State<PartituraTile> createState() => _PartituraTileState();
}

class _PartituraTileState extends State<PartituraTile> {
  bool _hover = false;
  Uri? _albumArt;

  // Cache simple en memoria para evitar repetir consultas por el mismo par Título/Compositor
  static final Map<String, Uri> _artCache = {};

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  Future<void> _loadArtwork() async {
    final t = widget.partitura.titulo.trim();
    final c = widget.partitura.compositor.trim();
    if (t.isEmpty || c.isEmpty) return;
    final key = '$c|$t';
    if (_artCache.containsKey(key)) {
      setState(() => _albumArt = _artCache[key]);
      return;
    }
    final res = await MusicLookupService.fetchByTitleArtist(title: t, artist: c);
    if (!mounted) return;
    if (res != null) {
      _artCache[key] = res.artworkUrl;
      setState(() => _albumArt = res.artworkUrl);
    }
  }

  Widget _difficultyChip(String? d) {
    if (d == null || d.trim().isEmpty) return const SizedBox.shrink();
    final v = d.toLowerCase();
    Color bg;
    Color fg = Colors.white;
    IconData icon;
    // Nuevo mapeo solicitado:
    // - Fácil/Media/Difícil: mismo ícono que tenía Extrema (usábamos speed/bolt)
    // - Extrema: ícono de advertencia (el que tenía Difícil)
    if (v.contains('fácil') || v.contains('facil') || v.contains('baja') || v.contains('easy')) {
      bg = Colors.green.shade600;
      icon = Icons.speed; // mismo ícono que "extrema" tenía
    } else if (v.contains('media') || v.contains('medio') || v.contains('moderad') || v.contains('medium')) {
      bg = Colors.amber.shade700; // amarillo
      icon = Icons.speed; // mismo ícono de extrema
      fg = Colors.white; // letras blancas
    } else if (v.contains('difícil') || v.contains('dificil') || v.contains('alta') || v.contains('hard')) {
      bg = Colors.red.shade700; // rojo
      icon = Icons.speed; // mismo ícono de extrema
    } else if (v.contains('extrema') || v.contains('extreme') || v.contains('muy alta')) {
      bg = Colors.black; // negro
      fg = Colors.redAccent.shade200; // letras rojas
      icon = Icons.warning_rounded; // icono de la dificultad "Difícil" anterior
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
  Widget build(BuildContext context) {
    final partitura = widget.partitura;
    final theme = Theme.of(context);
  // Using explicit white text/icons over the gradient for maximum contrast.
    final isDark = theme.brightness == Brightness.dark;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF3C2E5D), Color(0xFF2A2143)]
          : const [Color(0xFFEDE8FF), Color(0xFFE1DBFF)],
    );

    final card = Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: ListTile(
          textColor: Colors.white,
          iconColor: Colors.white,
        title: Hero(
          tag: 'title-${partitura.id}',
          child: Material(
            color: Colors.transparent,
            child: Text(
              partitura.titulo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              partitura.compositor,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                  ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: -8,
              children: [
                Chip(label: Text(partitura.instrumento)),
                Chip(label: Text(partitura.genero)),
                _difficultyChip(partitura.dificultad),
              ],
            ),
          ],
        ),
        trailing: SizedBox(
          width: 56,
          height: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _albumArt == null
                ? Container(
                    color: Colors.white.withValues(alpha: 0.06),
                    alignment: Alignment.center,
                    child: const Icon(Icons.album, color: Colors.white70, size: 24),
                  )
                : Image.network(
                    _albumArt!.toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.white.withValues(alpha: 0.06),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image, color: Colors.white70, size: 22),
                    ),
                  ),
          ),
        ),
        onTap: () async {
          // Abrir detalle con transición suave y refrescar luego
          await Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 250),
              pageBuilder: (_, a1, a2) => DetailScreen(partituraId: partitura.id!),
              transitionsBuilder: (_, anim, __, child) => SlideTransition(
                position: Tween(begin: const Offset(0.02, 0), end: Offset.zero).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
            ),
          );
          widget.onUpdated?.call();
        },
        onLongPress: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Eliminar partitura'),
              content: const Text('¿Confirma eliminar esta partitura?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Eliminar'),
                ),
              ],
            ),
          );
          if (confirmed == true) {
            widget.onDeleted?.call();
          }
        },
      ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.01 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: card,
      ),
    );
  }
}