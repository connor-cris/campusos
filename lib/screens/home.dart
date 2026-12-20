import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onTab;
  const HomeScreen({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            Store.tareas,
            Store.clases,
            Store.cursos,
            Store.usuario,
            Store.recordatorios,
          ]),
          builder: (context, _) {
            final u = Store.usuario.value;
            final avisos = Store.avisos().length;
            final prox = Store.proximaClase();
            final pend = Store.tareas.value.where((t) => !t.hecha).toList()
              ..sort((a, b) {
                if (a.vence == null && b.vence == null) return 0;
                if (a.vence == null) return 1;
                if (b.vence == null) return -1;
                return a.vence!.compareTo(b.vence!);
              });
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hola, ${u?.primerNombre ?? 'estudiante'} 👋',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 27, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          const Text('¿Qué tal va tu día?',
                              style: TextStyle(
                                  fontSize: 13, color: AppColors.mute)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/notificaciones'),
                      icon: Badge(
                        isLabelVisible: avisos > 0,
                        label: Text('$avisos'),
                        child: const Icon(Icons.notifications_none_rounded,
                            size: 26),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onTab(3),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFFCBD5E1),
                        child: Text(u?.iniciales ?? '?',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (u != null && u.institucion.isNotEmpty)
                  AppCard(
                    color: const Color(0xFFEAF2FC),
                    onTap: () => onTab(3),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.school_rounded,
                              color: AppColors.navy, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(u.institucion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 22),
                SectionTitle('Próxima clase',
                    action: 'Ver horario',
                    onAction: () => Navigator.pushNamed(context, '/horario')),
                const SizedBox(height: 10),
                if (prox == null)
                  AppCard(
                    onTap: () => Navigator.pushNamed(context, '/horario'),
                    child: Row(
                      children: const [
                        Icon(Icons.add_circle_outline_rounded,
                            color: AppColors.blue),
                        SizedBox(width: 12),
                        Expanded(
                            child: Text(
                                'Aún no tienes clases. Toca para armar tu horario.',
                                style: TextStyle(color: AppColors.mute))),
                      ],
                    ),
                  )
                else
                  AppCard(
                    onTap: () => Navigator.pushNamed(context, '/horario'),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          Container(
                              width: 4,
                              decoration: BoxDecoration(
                                  color: AppColors.teal,
                                  borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(Store.nombreCurso(prox.clase.sigla),
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text(
                                    '${prox.cuando} · ${prox.clase.inicio} — ${prox.clase.fin}',
                                    style: const TextStyle(
                                        fontSize: 12.5, color: AppColors.mute)),
                                const SizedBox(height: 4),
                                Row(children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 14, color: AppColors.mute),
                                  const SizedBox(width: 4),
                                  Text(prox.clase.aula,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.mute)),
                                ]),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: Color(0xFF94A3B8)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 22),
                SectionTitle('Tareas pendientes',
                    action: 'Ver todas',
                    onAction: () => Navigator.pushNamed(context, '/tareas')),
                const SizedBox(height: 10),
                if (pend.isEmpty)
                  const AppCard(
                    child: Text('¡Todo al día! No tienes tareas pendientes.',
                        style: TextStyle(color: AppColors.mute)),
                  ),
                for (final t in pend.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TareaTile(
                      tarea: t,
                      onTap: () => Navigator.pushNamed(context, '/tareas'),
                      onToggle: () => Store.alternarTarea(t.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
