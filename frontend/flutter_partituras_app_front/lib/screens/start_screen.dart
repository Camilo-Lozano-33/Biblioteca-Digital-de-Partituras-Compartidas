import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../widgets/gradient_scaffold.dart';
import 'home_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GradientScaffold(
      background: Stack(
        children: [
          // Background image with graceful fallback if missing.
          Positioned.fill(
            child: _InfiniteParallaxBackground(assetPath: 'assets/images/band_logos.jpg'),
          ),
          // Darken overlay to ensure foreground readability.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                // Oscurecido sutil para mejorar contraste del contenido.
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          // Subtle vignette for focus (without covering the image).
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    Colors.transparent,
                    Colors.black,
                  ],
                  stops: [0.70, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 700),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 20),
                  child: child,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: cs.primary.withValues(alpha: 0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary.withValues(alpha: 0.18),
                            border: Border.all(color: cs.primary.withValues(alpha: 0.25), width: 1),
                          ),
                          child: Icon(Icons.library_music, size: 72, color: cs.primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.18),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: BackdropFilter(
                          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.18), // morado translúcido
                              border: Border.all(color: cs.primary.withValues(alpha: 0.25), width: 1),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Biblioteca de Partituras',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Organiza, busca y descarga tus partituras en un solo lugar.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 60),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      child: const Text('Comenzar'),
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 300),
                          pageBuilder: (_, a1, a2) => const HomeScreen(),
                          transitionsBuilder: (_, anim, __, child) => SlideTransition(
                            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(anim),
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Note: The old background-with-image fallback was removed in favor of a
// global gradient background applied via GradientScaffold.

/// A horizontally scrolling, infinitely looping background using two copies
/// of the same image. Creates a subtle parallax motion.
class _InfiniteParallaxBackground extends StatefulWidget {
  const _InfiniteParallaxBackground({required this.assetPath});
  final String assetPath;

  @override
  State<_InfiniteParallaxBackground> createState() => _InfiniteParallaxBackgroundState();
}

class _InfiniteParallaxBackgroundState extends State<_InfiniteParallaxBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress; // 0..1 ciclo continuo

  @override
  void initState() {
    super.initState();
    // Ping-pong movement across the full image from izquierda (-1)
    // a derecha (1). Así se recorre toda la imagen sin "costura" ni repetición.
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..repeat();
    _progress = CurvedAnimation(parent: _controller, curve: Curves.linear);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final p = _progress.value; // 0..1
        // Capa 1: recorre -1 -> 1
        final a1x = -1.0 + 2.0 * p;
        // Capa 2: desfasada medio ciclo para iniciar desde la izquierda cuando la 1 termina
        final p2 = (p + 0.5) % 1.0;
        final a2x = -1.0 + 2.0 * p2;

        // Cross-fade sólo cerca del final del ciclo para evitar costuras.
        const fadeWidth = 0.10; // 10% del ciclo
        double o1 = 1.0;
        double o2 = 0.0;
        if (p > 1 - fadeWidth) {
          final t = (p - (1 - fadeWidth)) / fadeWidth; // 0..1
          o1 = 1 - t;
          o2 = t;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            _buildImageLayer(a1x, o1),
            _buildImageLayer(a2x, o2),
          ],
        );
      },
    );
  }

  Widget _buildImageLayer(double alignX, double opacity) {
    return Opacity(
      opacity: opacity,
      child: SizedBox.expand(
        child: Image.asset(
          widget.assetPath,
          fit: BoxFit.cover,
          alignment: Alignment(alignX, 0),
          filterQuality: FilterQuality.low,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const AppGradientBackground(),
        ),
      ),
    );
  }
}
