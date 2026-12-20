import 'package:flutter/material.dart';
import '../data.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'archivos.dart';
import 'cursos.dart' show editarCurso;
import 'horario.dart' show editarClase;
import 'tareas.dart' show editarTarea;

class CursoDetalleScreen extends StatelessWidget {
  final String sigla;
  const CursoDetalleScreen({super.key, required this.sigla});

  Future<void> _menu(BuildContext context, Curso c, String v) async {
    if (v == 'editar') {
      await editarCurso(context, curso: c);
    } else if (v == 'estado') {
      Store.actualizarCurso(c.copyWith(actual: !c.actual));
      if (context.mounted) {
        showMsg(context, c.actual ? 'Curso marcado como finalizado' : 'Curso marcado como actual');
      }
    } else if (v == 'borrar') {
      final ok = await confirmar(context, 'Eliminar curso',
          'Se borrarán también sus tareas y clases. Sus archivos pasarán a "Sin clasificar".',
          boton: 'Eliminar');
      if (!ok) return;
      await FileService.i.reasignar(c.sigla, kSinClasificar);
      Store.eliminarCurso(c.sigla);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(
          [Store.cursos, Store.tareas, Store.clases, FileService.i.archivos]),
      builder: (context, _) {
        final c = Store.curso(sigla);
        if (c == null) {
          return Scaffold(
              appBar: AppBar(), body: const Center(child: Text('Curso eliminado')));
        }
        final clases = Store.clases.value.where((x) => x.sigla == sigla).toList()
          ..sort((a, b) =>
              a.dia != b.dia ? a.dia.compareTo(b.dia) : a.ini.compareTo(b.ini));
        final tareas =
            Store.tareas.value.where((t) => t.sigla == sigla && !t.hecha).toList();
        final nArch = FileService.i.contar(sigla);
        return Scaffold(
          appBar: AppBar(
            title: Text(c.nombre),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) => _menu(context, c, v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'editar', child: Text('Editar')),
                  PopupMenuItem(
                      value: 'estado',
                      child: Text(c.actual
                          ? 'Marcar como finalizado'
                          : 'Marcar como actual')),
                  const PopupMenuItem(value: 'borrar', child: Text('Eliminar')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              AppCard(
                child: Row(
                  children: [
                    Badge48(color: c.color, text: c.sigla),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.nombre,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(
                              '${c.creditos} créditos · ${c.actual ? 'Actual' : 'Finalizado'}',
                              style: const TextStyle(
                                  fontSize: 12.5, color: AppColors.mute)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArchivosListaScreen(
                            titulo: c.nombre,
                            filtro: (a) => a.sigla == sigla,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.folder_rounded),
                      label: Text('Archivos ($nArch)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                      onPressed: () => editarTarea(context, sigla: sigla),
                      icon: const Icon(Icons.add_task_rounded),
                      label: const Text('Nueva tarea'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle('Clases',
                  action: 'Agregar',
                  onAction: () => editarClase(context, sigla: sigla)),
              const SizedBox(height: 10),
              if (clases.isEmpty)
                const AppCard(
                    child: Text('Sin clases en el horario.',
                        style: TextStyle(color: AppColors.mute))),
              for (final k in clases)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    onTap: () => editarClase(context, clase: k),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 20, color: AppColors.navy),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text('${diasLargo[k.dia]} · ${k.hora}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13.5))),
                        Text(k.aula,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.mute)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              const SectionTitle('Tareas pendientes'),
              const SizedBox(height: 10),
              if (tareas.isEmpty)
                const AppCard(
                    child: Text('Sin tareas pendientes en este curso.',
                        style: TextStyle(color: AppColors.mute))),
              for (final t in tareas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TareaTile(
                    tarea: t,
                    onTap: () => editarTarea(context, tarea: t),
                    onToggle: () => Store.alternarTarea(t.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
