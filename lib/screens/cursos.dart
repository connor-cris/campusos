import 'package:flutter/material.dart';
import '../data.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'curso_detalle.dart';

class CursosScreen extends StatefulWidget {
  const CursosScreen({super.key});

  @override
  State<CursosScreen> createState() => _CursosScreenState();
}

class _CursosScreenState extends State<CursosScreen> {
  int _tab = 0;
  String _q = '';
  String _orden = 'nombre';

  Future<void> _filtro() async {
    final r = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text('Ordenar por',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            for (final o in const [
              ('nombre', 'Nombre (A-Z)'),
              ('creditos', 'Créditos (mayor a menor)'),
              ('sigla', 'Sigla'),
            ])
              ListTile(
                leading: Icon(_orden == o.$1
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded),
                title: Text(o.$2),
                onTap: () => Navigator.pop(ctx, o.$1),
              ),
          ],
        ),
      ),
    );
    if (r != null) setState(() => _orden = r);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        onPressed: () => editarCurso(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Curso'),
      ),
      body: ListenableBuilder(
        listenable:
            Listenable.merge([Store.cursos, FileService.i.archivos]),
        builder: (context, _) {
          final lista = Store.cursos.value
              .where((c) => c.actual == (_tab == 0))
              .where((c) => c.nombre.toLowerCase().contains(_q.toLowerCase()) ||
                  c.sigla.toLowerCase().contains(_q.toLowerCase()))
              .toList();
          lista.sort((a, b) {
            switch (_orden) {
              case 'creditos':
                return b.creditos.compareTo(a.creditos);
              case 'sigla':
                return a.sigla.compareTo(b.sigla);
              default:
                return a.nombre.compareTo(b.nombre);
            }
          });
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
            children: [
              Row(
                children: [
                  Expanded(
                      child: SearchBox(
                          hint: 'Buscar cursos...',
                          onChanged: (v) => setState(() => _q = v))),
                  const SizedBox(width: 10),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD5DFEC)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune_rounded, color: AppColors.navy),
                      onPressed: _filtro,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SegTabs(
                  labels: const ['Actuales', 'Finalizados'],
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i)),
              const SizedBox(height: 16),
              if (lista.isEmpty)
                EmptyState(
                    icono: Icons.menu_book_rounded,
                    texto: _tab == 0
                        ? 'No hay cursos. Toca "Curso" para agregar el primero.'
                        : 'No tienes cursos finalizados.'),
              for (final c in lista)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ListRow(
                    leading: Badge48(color: c.color, text: c.sigla),
                    title: c.nombre,
                    subtitle:
                        '${c.sigla}  |  ${c.creditos} créditos  |  ${FileService.i.contar(c.sigla)} archivos',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CursoDetalleScreen(sigla: c.sigla))),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Diálogo para crear o editar un curso.
Future<void> editarCurso(BuildContext context, {Curso? curso}) async {
  final nombre = TextEditingController(text: curso?.nombre ?? '');
  final sigla = TextEditingController(text: curso?.sigla ?? '');
  var creditos = curso?.creditos ?? 3;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(curso == null ? 'Nuevo curso' : 'Editar curso'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombre,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Nombre del curso'),
                onChanged: (v) {
                  if (curso == null) {
                    final ini = v
                        .split(RegExp(r'\s+'))
                        .where((p) => p.length > 2)
                        .map((p) => p[0])
                        .join()
                        .toUpperCase();
                    sigla.text = ini.length > 3 ? ini.substring(0, 3) : ini;
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sigla,
                enabled: curso == null,
                textCapitalization: TextCapitalization.characters,
                maxLength: 4,
                decoration: const InputDecoration(hintText: 'Sigla (ej: PW)'),
              ),
              Row(
                children: [
                  const Text('Créditos'),
                  const Spacer(),
                  IconButton(
                      onPressed: creditos > 1 ? () => setD(() => creditos--) : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded)),
                  Text('$creditos',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  IconButton(
                      onPressed: creditos < 10 ? () => setD(() => creditos++) : null,
                      icon: const Icon(Icons.add_circle_outline_rounded)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  if (curso == null) {
    final err = Store.agregarCurso(nombre.text, sigla.text, creditos);
    if (err != null && context.mounted) showMsg(context, err);
  } else {
    if (nombre.text.trim().isEmpty) return;
    Store.actualizarCurso(
        curso.copyWith(nombre: nombre.text.trim(), creditos: creditos));
  }
}
