import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key});

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  static const _tabs = ['Pabellones', 'Aulas', 'Laboratorios'];
  int _tab = 0;
  String _q = '';
  String? _sel;

  Future<void> _abrirMapa(Lugar l) async {
    final u = Store.usuario.value;
    final inst = (u != null && u.institucion.isNotEmpty)
        ? u.institucion
        : 'Instituto Pedro Vilcapaza';
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('$inst ${l.nombre}')}');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) showMsg(context, 'No se pudo abrir el mapa');
    } catch (_) {
      if (mounted) showMsg(context, 'No se pudo abrir el mapa');
    }
  }

  @override
  Widget build(BuildContext context) {
    final todos = Store.lugares[_tabs[_tab]] ?? const <Lugar>[];
    final lista = todos
        .where((l) => l.nombre.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    Lugar? elegido;
    for (final l in lista) {
      if (l.nombre == _sel) elegido = l;
    }
    elegido ??= lista.isEmpty ? null : lista.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Campus')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SearchBox(
              hint: 'Buscar pabellón, aula o laboratorio...',
              onChanged: (v) => setState(() => _q = v)),
          const SizedBox(height: 12),
          SegTabs(
              labels: _tabs,
              index: _tab,
              onChanged: (i) => setState(() {
                    _tab = i;
                    _sel = null;
                  })),
          const SizedBox(height: 14),
          _MapaCampus(
            lugares: lista,
            elegido: elegido?.nombre,
            onPick: (l) => setState(() => _sel = l.nombre),
          ),
          const SizedBox(height: 14),
          if (lista.isEmpty)
            const EmptyState(
                icono: Icons.search_off_rounded, texto: 'Sin resultados'),
          for (final l in lista)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                color: l.nombre == elegido?.nombre
                    ? const Color(0xFFEAF2FC)
                    : Colors.white,
                onTap: () => setState(() => _sel = l.nombre),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.apartment_rounded,
                          color: AppColors.navy, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.nombre,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(l.detalle,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.mute)),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(Icons.directions_walk_rounded,
                            color: AppColors.navy, size: 20),
                        Text('${l.minutos} min',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.mute)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (elegido != null) ...[
            const SizedBox(height: 4),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(50)),
              onPressed: () => _abrirMapa(elegido!),
              icon: const Icon(Icons.directions_rounded),
              label: Text('Cómo llegar a ${elegido.nombre}'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Plano ilustrativo del campus con los pines tocables.
class _MapaCampus extends StatelessWidget {
  final List<Lugar> lugares;
  final String? elegido;
  final ValueChanged<Lugar> onPick;
  const _MapaCampus(
      {required this.lugares, required this.elegido, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 250,
        color: const Color(0xFFE6EFE3),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          Widget bloque(double fx, double fy, double fw, double fh, Color col) =>
              Positioned(
                left: w * fx,
                top: h * fy,
                width: w * fw,
                height: h * fh,
                child: Container(
                    decoration: BoxDecoration(
                        color: col, borderRadius: BorderRadius.circular(8))),
              );
          return Stack(
            children: [
              bloque(0.06, 0.08, 0.30, 0.32, const Color(0xFFD4DFD0)),
              bloque(0.58, 0.08, 0.34, 0.34, const Color(0xFFC9DBEF)),
              bloque(0.06, 0.58, 0.30, 0.34, const Color(0xFFD4DFD0)),
              bloque(0.58, 0.58, 0.34, 0.34, const Color(0xFFD4DFD0)),
              Positioned(
                  left: 0,
                  right: 0,
                  top: h * 0.48,
                  height: 12,
                  child: Container(color: Colors.white)),
              Positioned(
                  left: w * 0.46,
                  top: 0,
                  bottom: 0,
                  width: 12,
                  child: Container(color: Colors.white)),
              for (final l in lugares)
                Positioned(
                  left: (w * l.fx - 46).clamp(0.0, w - 92.0).toDouble(),
                  top: (h * l.fy - 16).clamp(0.0, h - 34.0).toDouble(),
                  child: GestureDetector(
                    onTap: () => onPick(l),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: l.nombre == elegido ? AppColors.teal : AppColors.navy,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4)
                        ],
                      ),
                      child: Text(l.nombre,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              Positioned(
                left: w * 0.46 - 4,
                top: h * 0.48 - 2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                      color: AppColors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3)),
                ),
              ),
              const Positioned(
                left: 10,
                bottom: 8,
                child: Text('Plano ilustrativo · azul = entrada',
                    style: TextStyle(fontSize: 10, color: AppColors.mute)),
              ),
            ],
          );
        }),
      ),
    );
  }
}
