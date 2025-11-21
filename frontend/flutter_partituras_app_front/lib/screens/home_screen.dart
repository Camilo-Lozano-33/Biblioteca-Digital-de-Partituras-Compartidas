// lib/screens/home_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/partitura_provider.dart';
import '../widgets/partitura_tile.dart';
import 'upload_screen.dart';
import '../models/partitura.dart';
import '../widgets/gradient_scaffold.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String selectedInstrument = '';
  String selectedGenre = '';
  String selectedDifficulty = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PartituraProvider>(context, listen: false).loadPartituras();
    });
  }

  void _doSearch() {
    Provider.of<PartituraProvider>(context, listen: false).loadPartituras(
      search: _searchCtrl.text,
      instrument: selectedInstrument.isEmpty ? null : selectedInstrument,
      genre: selectedGenre.isEmpty ? null : selectedGenre,
      difficulty: selectedDifficulty.isEmpty ? null : selectedDifficulty,
    );
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _doSearch);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<PartituraProvider>(context);
    ButtonStyle addButtonStyle() {
      // Mapea dificultad seleccionada a estilo del botón
      final v = selectedDifficulty.toLowerCase();
      if (v.isEmpty) return ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(60), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600), padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)));
      Color bg = Theme.of(context).colorScheme.primary;
      Color fg = Colors.white;
      if (v.contains('fácil') || v.contains('facil')) {
        bg = Colors.green.shade600; fg = Colors.white;
      } else if (v.contains('media') || v.contains('medio')) {
        bg = Colors.amber.shade700; fg = Colors.white;
      } else if (v.contains('difícil') || v.contains('dificil')) {
        bg = Colors.red.shade700; fg = Colors.white;
      } else if (v.contains('extrema')) {
        bg = Colors.black; fg = Colors.redAccent.shade200;
      }
      return ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: bg,
        foregroundColor: fg,
      );
    }
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Biblioteca de Partituras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => prov.loadPartituras(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadScreen()));
          if (res == true) {
            prov.loadPartituras();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('PDF subido con éxito.')),
              );
            }
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add, size: 24),
                    label: const Text('Agregar partitura'),
                    style: addButtonStyle(),
                    onPressed: () async {
                      final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadScreen()));
                      if (res == true) {
                        prov.loadPartituras();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('PDF subido con éxito.')),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por título o compositor'),
                  onChanged: (_) => _scheduleSearch(),
                  onSubmitted: (_) => _doSearch(),
                ),
              ),
              IconButton(icon: const Icon(Icons.search), onPressed: _doSearch),
            ]),
          ),
          // filtros simples (instrumento, género)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(children: [
              Expanded(
                  child: TextFormField(
                    initialValue: selectedInstrument,
                    decoration: const InputDecoration(labelText: 'Instrumento'),
                    onChanged: (v) {
                      setState(() {
                        selectedInstrument = v;
                      });
                      _scheduleSearch();
                    },
                  ),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: TextFormField(
                    initialValue: selectedGenre,
                    decoration: const InputDecoration(labelText: 'Género'),
                    onChanged: (v) {
                      setState(() {
                        selectedGenre = v;
                      });
                      _scheduleSearch();
                    },
                  ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedDifficulty.isEmpty ? '' : selectedDifficulty,
                  decoration: const InputDecoration(labelText: 'Dificultad'),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Cualquiera')),
                    DropdownMenuItem(value: 'Fácil', child: Text('Fácil')),
                    DropdownMenuItem(value: 'Media', child: Text('Media')),
                    DropdownMenuItem(value: 'Difícil', child: Text('Difícil')),
                    DropdownMenuItem(value: 'Extrema', child: Text('Extrema')),
                  ],
                  onChanged: (v) {
                    setState(() => selectedDifficulty = (v ?? ''));
                    _doSearch();
                  },
                ),
              ),
            ]),
          ),
          Expanded(
            child: prov.loading
                ? const _HomeSkeletonList()
                : prov.error != null
                    ? Center(child: Text('Error: ${prov.error}'))
                    : prov.items.isEmpty
                        ? const Center(child: Text('No hay partituras registradas'))
                        : RefreshIndicator(
                            onRefresh: () => prov.loadPartituras(),
                            child: ListView.builder(
                              itemCount: prov.items.length,
                              itemBuilder: (context, i) {
                                final Partitura p = prov.items[i];
                                return PartituraTile(partitura: p, onDeleted: () async {
                                  final ok = await prov.deletePartitura(p.id!);
                                  final snack = ok ? 'Eliminado' : 'No se pudo eliminar';
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(snack)));
                                }, onUpdated: () {
                                  prov.loadPartituras();
                                });
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeletonList extends StatelessWidget {
  const _HomeSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (_, i) => const _SkeletonTile(),
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: 6,
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).cardTheme.color ?? Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: const Padding(
          padding: EdgeInsets.all(12.0),
          child: _Shimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBox(width: 180, height: 16),
                SizedBox(height: 10),
                _SkeletonBox(width: 120, height: 12),
                SizedBox(height: 12),
                Row(
                  children: [
                    _SkeletonBox(width: 70, height: 28, radius: 10),
                    SizedBox(width: 8),
                    _SkeletonBox(width: 70, height: 28, radius: 10),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  const _SkeletonBox({required this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFEDEAF6),
      ),
    );
  }
}

class _Shimmer extends StatefulWidget {
  final Widget child;
  const _Shimmer({required this.child});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (rect) {
            final gradient = LinearGradient(
              begin: Alignment(-1 - 1.5 + _c.value * 3, 0),
              end: Alignment(1 + 1.5 + _c.value * 3, 0),
              colors: const [Color(0xFFEDEAF6), Color(0xFFF6F3FF), Color(0xFFEDEAF6)],
              stops: const [0.25, 0.5, 0.75],
            );
            return gradient.createShader(rect);
          },
          blendMode: BlendMode.srcATop,
          child: widget.child,
        );
      },
    );
  }
}