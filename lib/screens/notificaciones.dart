import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Avisos')),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [Store.tareas, Store.clases, Store.recordatorios]),
        builder: (context, _) {
          final avisos = Store.avisos();
          if (!Store.recordatorios.value) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const EmptyState(
                      icono: Icons.notifications_off_rounded,
                      texto: 'Los recordatorios están desactivados.'),
                  FilledButton(
                    onPressed: () => Store.recordatorios.value = true,
                    child: const Text('Activar recordatorios'),
                  ),
                ],
              ),
            );
          }
          if (avisos.isEmpty) {
            return const Center(
              child: EmptyState(
                  icono: Icons.notifications_none_rounded,
                  texto: 'Todo al día.\nNo tienes avisos por ahora.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              for (final a in avisos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.pushNamed(context, a.ruta),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: a.color,
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(a.icono, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.titulo,
                                  style: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(a.detalle,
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
