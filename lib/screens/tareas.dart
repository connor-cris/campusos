import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class TareasScreen extends StatefulWidget {
  const TareasScreen({super.key});

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tareas')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => editarTarea(context),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ValueListenableBuilder<List<Tarea>>(
        valueListenable: Store.tareas,
        builder: (_, todas, __) {
          final lista = todas.where((t) => t.hecha == (_tab == 1)).toList()
            ..sort((a, b) {
              if (a.vence == null && b.vence == null) return 0;
              if (a.vence == null) return 1;
              if (b.vence == null) return -1;
              return a.vence!.compareTo(b.vence!);
            });
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
            children: [
              SegTabs(
                  labels: [
                    'Pendientes (${todas.where((t) => !t.hecha).length})',
                    'Completadas (${todas.where((t) => t.hecha).length})'
                  ],
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i)),
              const SizedBox(height: 16),
              if (lista.isEmpty)
                EmptyState(
                    icono: Icons.task_alt_rounded,
                    texto: _tab == 0
                        ? 'No tienes tareas pendientes.\nToca + para agregar una.'
                        : 'Aún no completaste ninguna tarea.'),
              for (final t in lista)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey(t.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.delete_rounded, color: Colors.white),
                    ),
                    onDismissed: (_) {
                      Store.eliminarTarea(t.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          content: const Text('Tarea eliminada'),
                          action: SnackBarAction(
                              label: 'Deshacer',
                              onPressed: () => Store.guardarTarea(t)),
                        ));
                    },
                    child: TareaTile(
                      tarea: t,
                      onTap: () => editarTarea(context, tarea: t),
                      onToggle: () => Store.alternarTarea(t.id),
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

/// Diálogo para crear o editar una tarea.
Future<void> editarTarea(BuildContext context,
    {Tarea? tarea, String? sigla}) async {
  if (Store.cursos.value.isEmpty) {
    showMsg(context, 'Primero agrega un curso en la pestaña Cursos');
    return;
  }
  final titulo = TextEditingController(text: tarea?.titulo ?? '');
  var curso = tarea?.sigla ?? sigla ?? Store.cursos.value.first.sigla;
  if (!Store.cursos.value.any((c) => c.sigla == curso)) {
    curso = Store.cursos.value.first.sigla;
  }
  DateTime? fecha = tarea?.vence;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(tarea == null ? 'Nueva tarea' : 'Editar tarea'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titulo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Título'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: curso,
                isExpanded: true,
                items: [
                  for (final c in Store.cursos.value)
                    DropdownMenuItem(
                        value: c.sigla,
                        child: Text(c.nombre, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setD(() => curso = v ?? curso),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final base = fecha ?? DateTime.now();
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: base,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                  );
                  if (d == null || !ctx.mounted) return;
                  final h = await showTimePicker(
                    context: ctx,
                    initialTime: fecha != null
                        ? TimeOfDay.fromDateTime(fecha!)
                        : const TimeOfDay(hour: 23, minute: 59),
                  );
                  setD(() => fecha = DateTime(d.year, d.month, d.day,
                      h?.hour ?? 23, h?.minute ?? 59));
                },
                icon: const Icon(Icons.event_rounded),
                label: Text(fecha == null ? 'Elegir fecha límite' : fechaLarga(fecha!)),
              ),
              if (fecha != null)
                TextButton(
                    onPressed: () => setD(() => fecha = null),
                    child: const Text('Quitar fecha')),
            ],
          ),
        ),
        actions: [
          if (tarea != null)
            TextButton(
              onPressed: () {
                Store.eliminarTarea(tarea.id);
                Navigator.pop(ctx, false);
              },
              child: const Text('Eliminar',
                  style: TextStyle(color: AppColors.red)),
            ),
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
  if (titulo.text.trim().isEmpty) {
    if (context.mounted) showMsg(context, 'Escribe un título');
    return;
  }
  Store.guardarTarea(Tarea(
    id: tarea?.id ?? nuevoId(),
    titulo: titulo.text.trim(),
    sigla: curso,
    vence: fecha,
    hecha: tarea?.hecha ?? false,
  ));
}
