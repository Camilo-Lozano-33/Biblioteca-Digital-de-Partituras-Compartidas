import 'package:flutter/material.dart';

/// App-wide gradient background used behind all screens.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Base gradient varies slightly per theme
    final Gradient base = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [
              Color(0xFF0F0C1F), // near-black with purple hint
              Color(0xFF1A1430),
              Color(0xFF2B2446),
            ]
          : const [
              Color(0xFFF4F0FF),
              Color(0xFFEDE8FF),
              Color(0xFFE5E1FB),
            ],
    );

    // Vignette overlay to gently darken the edges (stronger on dark theme)
    final vignette = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        Colors.transparent,
        (isDark ? Colors.black : Colors.black87).withOpacity(isDark ? 0.24 : 0.14),
      ],
      stops: const [0.70, 1.0],
    );

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: base),
          ),
        ),
        // Vignette on top
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: vignette),
          ),
        ),
      ],
    );
  }
}

/// A Scaffold wrapper that places the app gradient background underneath.
class GradientScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final Widget? bottomSheet;
  final bool? resizeToAvoidBottomInset;
  // Optional: override the default gradient background with a custom widget
  // (e.g., an image). If null, the app gradient is used.
  final Widget? background;

  const GradientScaffold({
    super.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.bottomSheet,
    this.resizeToAvoidBottomInset,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: background ?? const AppGradientBackground()),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: appBar,
          body: body,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          bottomNavigationBar: bottomNavigationBar,
          bottomSheet: bottomSheet,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        ),
      ],
    );
  }
}
