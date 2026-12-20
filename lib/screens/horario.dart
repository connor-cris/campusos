import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'archivos.dart';

class HorarioScreen extends StatefulWidget {
  const HorarioScreen({super.key});

  @override
  State<HorarioScreen> createState() => _HorarioScreenState();
}

class _HorarioScreenState extends State<HorarioScreen> {
  late DateTime _semana; // lunes de la semana mostrada
  late DateTime _sel;

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    _sel = DateTime(hoy.year, hoy.month, hoy.day);
    _semana = _sel.subtract(Duration(days: _sel.weekday - 1));
  }

  void _mover(int dias) => setState(() {
        _semana = _semana.add(Duration(days: dias));
        _sel = _sel.add(Duration(days: dias));
      });

  void _irAHoy() {
    final hoy = DateTime.now();
    setState(() {
      _sel = DateTime(hoy.year, hoy.month, hoy.day);
      _semana = _sel.subtract(Duration(days: _sel.weekday - 1));
    });
  }

  Future<void> _detalle(Clase c) async {
    final r = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Store.nombreCurso(c.sigla),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('${diasLargo[c.dia]} · ${c.hora}',
                  style: const TextStyle(color: AppColors.mute)),
              Text(c.aula, style: const TextStyle(color: AppColors.mute)),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_rounded),
                title: const Text('Ver archivos del curso'),
                onTap: () => Navigator.pop(ctx, 'archivos'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_rounded),
                title: const Text('Editar clase'),
                onTap: () => Navigator.pop(ctx, 'editar'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_rounded, color: AppColors.red),
                title: const Text('Eliminar clase',
                    style: TextStyle(color: AppColors.red)),
                onTap: () => Navigator.pop(ctx, 'borrar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || r == null) return;
    if (r == 'editar') {
      await editarClase(context, clase: c);
    } else if (r == 'borrar') {
      Store.eliminarClase(c.id);
    } else if (r == 'archivos') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArchivosListaScreen(
            titulo: Store.nombreCurso(c.sigla),
            filtro: (a) => a.sigla == c.sigla,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Horario'),
        actions: [
          TextButton(onPressed: _irAHoy, child: const Text('Hoy')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => editarClase(context, dia: _sel.weekday - 1),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([Store.clases, Store.cursos]),
        builder: (context, _) {
          final clases = Store.clasesDelDia(_sel.weekday - 1);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => _mover(-7)),
                  Text('${mesesLargo[_sel.month - 1]} ${_sel.year}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => _mover(7)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (int i = 0; i < 7; i++)
                    Builder(builder: (_) {
                      final d = _semana.add(Duration(days: i));
                      final on = d.year == _sel.year &&
                          d.month == _sel.month &&
                          d.day == _sel.day;
                      return GestureDetector(
                        onTap: () => setState(() => _sel = d),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          children: [
                            Text(diasCorto[i],
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.mute)),
                            const SizedBox(height: 6),
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: on ? AppColors.navy : Colors.transparent,
                                  shape: BoxShape.circle),
                              child: Text('${d.day}',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: on ? Colors.white : AppColors.ink)),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                  color: Store.clasesDelDia(i).isNotEmpty
                                      ? AppColors.teal
                                      : Colors.transparent,
                                  shape: BoxShape.circle),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 16),
              if (clases.isEmpty)
                const EmptyState(
                    icono: Icons.celebration_rounded,
                    texto: 'Sin clases este día.\nToca + para agregar una.'),
              for (final c in clases)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    onTap: () => _detalle(c),
                    child: Row(
                      children: [
                        Badge48(color: Store.colorCurso(c.sigla), text: c.sigla),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.hora,
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.mute)),
                              const SizedBox(height: 2),
                              Text(Store.nombreCurso(c.sigla),
                                  style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(c.aula,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.mute)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: Color(0xFF94A3B8)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Diálogo para crear o editar una clase del horario.
Future<void> editarClase(BuildContext context,
    {Clase? clase, String? sigla, int? dia}) async {
  final cursos = Store.cursosActuales;
  if (cursos.isEmpty && clase == null) {
    showMsg(context, 'Primero agrega un curso en la pestaña Cursos');
    return;
  }
  var curso = clase?.sigla ?? sigla ?? cursos.first.sigla;
  var d = clase?.dia ?? dia ?? 0;
  var inicio = clase?.inicio ?? '08:00';
  var fin = clase?.fin ?? '10:00';
  final aula = TextEditingController(text: clase?.aula ?? '');
  final items = Store.cursos.value;

  TimeOfDay parse(String s) {
    final p = s.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  String fmt(TimeOfDay t) => '${dos(t.hour)}:${dos(t.minute)}';

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(clase == null ? 'Nueva clase' : 'Editar clase'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: items.any((c) => c.sigla == curso) ? curso : null,
                isExpanded: true,
                items: [
                  for (final c in items)
                    DropdownMenuItem(
                        value: c.sigla,
                        child: Text(c.nombre, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setD(() => curso = v ?? curso),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: d,
                items: [
                  for (int i = 0; i < 7; i++)
                    DropdownMenuItem(value: i, child: Text(diasLargo[i])),
                ],
                onChanged: (v) => setD(() => d = v ?? d),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                            context: ctx, initialTime: parse(inicio));
                        if (t != null) setD(() => inicio = fmt(t));
                      },
                      child: Text('Inicio $inicio'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                            context: ctx, initialTime: parse(fin));
                        if (t != null) setD(() => fin = fmt(t));
                      },
                      child: Text('Fin $fin'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: aula,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Aula (ej: Aula 101)'),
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
  final a = parse(inicio);
  final b = parse(fin);
  if (b.hour * 60 + b.minute <= a.hour * 60 + a.minute) {
    if (context.mounted) showMsg(context, 'La hora de fin debe ser después del inicio');
    return;
  }
  Store.guardarClase(Clase(
    id: clase?.id ?? nuevoId(),
    sigla: curso,
    dia: d,
    inicio: inicio,
    fin: fin,
    aula: aula.text.trim().isEmpty ? 'Por definir' : aula.text.trim(),
  ));
}
