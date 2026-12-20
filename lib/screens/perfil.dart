import 'package:flutter/material.dart';
import '../data.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, '/ajustes'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          Store.usuario,
          Store.cursos,
          Store.tareas,
          FileService.i.archivos,
        ]),
        builder: (context, _) {
          final u = Store.usuario.value;
          if (u == null) return const SizedBox();
          final filas = [
            (Icons.apartment_rounded, 'Institución', u.institucion),
            (Icons.school_rounded, 'Programa de estudios', u.programa),
            (Icons.calendar_month_rounded, 'Periodo académico', u.periodo),
            (Icons.mail_outline_rounded, 'Correo', u.correo),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.navy,
                  child: Text(u.iniciales,
                      style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(u.nombre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text('Estudiante',
                    style: TextStyle(fontSize: 13, color: AppColors.mute)),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _Dato('${Store.cursosActuales.length}', 'Cursos'),
                  const SizedBox(width: 10),
                  _Dato('${Store.pendientes}', 'Pendientes'),
                  const SizedBox(width: 10),
                  _Dato('${FileService.i.archivos.value.length}', 'Archivos'),
                ],
              ),
              const SizedBox(height: 18),
              for (final f in filas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    onTap: () => Navigator.pushNamed(context, '/ajustes'),
                    child: Row(
                      children: [
                        Icon(f.$1, color: AppColors.navy),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.$2,
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.mute)),
                              const SizedBox(height: 3),
                              Text(f.$3.isEmpty ? 'Sin completar' : f.$3,
                                  style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: f.$3.isEmpty
                                          ? AppColors.mute
                                          : AppColors.ink)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              OutlineBtn(
                onPressed: () async {
                  final ok = await confirmar(context, 'Cerrar sesión',
                      '¿Quieres salir de tu cuenta? Tus datos quedan guardados en este teléfono.',
                      boton: 'Salir');
                  if (!ok || !context.mounted) return;
                  Store.cerrarSesion();
                  Navigator.of(context, rootNavigator: true)
                      .pushNamedAndRemoveUntil('/login', (r) => false);
                },
                child: const Text('Cerrar sesión',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String valor, etiqueta;
  const _Dato(this.valor, this.etiqueta);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(valor,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            Text(etiqueta,
                style: const TextStyle(fontSize: 11.5, color: AppColors.mute)),
          ],
        ),
      ),
    );
  }
}
