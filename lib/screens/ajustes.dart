import 'package:flutter/material.dart';
import '../config.dart';
import '../data.dart';
import '../services/cloud.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  bool _subiendo = false;

  Future<void> _editarPerfil() async {
    final u = Store.usuario.value;
    if (u == null) return;
    final nombre = TextEditingController(text: u.nombre);
    final inst = TextEditingController(text: u.institucion);
    final prog = TextEditingController(text: u.programa);
    final per = TextEditingController(text: u.periodo);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Datos personales'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nombre,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Nombre completo')),
              const SizedBox(height: 10),
              TextField(
                  controller: inst,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Institución')),
              const SizedBox(height: 10),
              TextField(
                  controller: prog,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Programa de estudios')),
              const SizedBox(height: 10),
              TextField(
                  controller: per,
                  decoration: const InputDecoration(hintText: 'Periodo académico')),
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
    );
    if (ok != true) return;
    if (nombre.text.trim().isEmpty) {
      if (mounted) showMsg(context, 'El nombre no puede estar vacío');
      return;
    }
    Store.actualizarUsuario(u.copyWith(
      nombre: nombre.text.trim(),
      institucion: inst.text.trim(),
      programa: prog.text.trim(),
      periodo: per.text.trim(),
    ));
    if (mounted) showMsg(context, 'Datos actualizados');
  }

  Future<void> _configurarNube() async {
    final url = TextEditingController(text: Config.supabaseUrl);
    final key = TextEditingController(text: Config.supabaseAnonKey);
    final bucket = TextEditingController(text: Config.bucket);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Respaldo en la nube'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'Usa un proyecto de Supabase (gratis). Deja vacío para desactivar.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.mute)),
              const SizedBox(height: 12),
              TextField(
                  controller: url,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(hintText: 'https://xxxx.supabase.co')),
              const SizedBox(height: 10),
              TextField(
                  controller: key,
                  decoration: const InputDecoration(hintText: 'Clave anon public')),
              const SizedBox(height: 10),
              TextField(
                  controller: bucket,
                  decoration: const InputDecoration(hintText: 'Bucket (campusos)')),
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
    );
    if (ok != true) return;
    await Store.guardarNube(url.text, key.text, bucket.text);
    if (!mounted) return;
    setState(() {});
    showMsg(context, CloudBackup.configurado ? 'Nube configurada' : 'Nube desactivada');
    FileService.i.sincronizar();
  }

  Future<void> _respaldar() async {
    setState(() => _subiendo = true);
    final n = await FileService.i.sincronizar();
    if (!mounted) return;
    setState(() => _subiendo = false);
    showMsg(context, n > 0 ? '$n archivos respaldados' : 'Nada pendiente o sin conexión');
  }

  Widget _seccion(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(t,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.mute)),
      );

  Widget _item(IconData ic, String titulo, String sub, VoidCallback onTap,
      {Color? color, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(ic, color: color ?? AppColors.navy),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color ?? AppColors.ink)),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mute)),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [Store.usuario, Store.recordatorios, FileService.i.archivos]),
        builder: (context, _) {
          final u = Store.usuario.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            children: [
              _seccion('CUENTA'),
              _item(Icons.person_rounded, u?.nombre ?? 'Perfil',
                  'Editar nombre, institución, programa y periodo', _editarPerfil),
              _seccion('AVISOS'),
              _item(
                Icons.notifications_active_rounded,
                'Recordatorios',
                'Avisos de tareas por vencer y clases del día',
                () => Store.recordatorios.value = !Store.recordatorios.value,
                trailing: Switch(
                  value: Store.recordatorios.value,
                  activeColor: AppColors.teal,
                  onChanged: (v) => Store.recordatorios.value = v,
                ),
              ),
              _seccion('ARCHIVOS Y NUBE'),
              _item(
                CloudBackup.configurado
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_off_rounded,
                'Respaldo en la nube',
                CloudBackup.configurado
                    ? '${FileService.i.enNube} respaldados · ${FileService.i.pendientesNube} pendientes'
                    : 'Sin configurar (Supabase)',
                _configurarNube,
              ),
              if (CloudBackup.configurado)
                _item(
                  Icons.cloud_upload_rounded,
                  'Respaldar ahora',
                  'Sube los archivos pendientes',
                  _subiendo ? () {} : _respaldar,
                  trailing: _subiendo
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : null,
                ),
              _item(Icons.delete_sweep_rounded, 'Borrar todos mis archivos',
                  'Elimina las fotos y archivos guardados en este teléfono',
                  () async {
                final ok = await confirmar(context, 'Borrar archivos',
                    'Se eliminarán todos los archivos guardados en CampusOS. No se puede deshacer.',
                    boton: 'Borrar');
                if (!ok) return;
                await FileService.i.borrarTodo();
                if (context.mounted) showMsg(context, 'Archivos eliminados');
              }, color: AppColors.red),
              _seccion('DATOS'),
              _item(Icons.restore_rounded, 'Restablecer datos de ejemplo',
                  'Vuelve a cargar los cursos, tareas y horario de demostración',
                  () async {
                final ok = await confirmar(context, 'Restablecer datos',
                    'Se reemplazarán tus cursos, tareas, clases y enlaces por los de ejemplo.',
                    boton: 'Restablecer');
                if (!ok) return;
                Store.restablecerEjemplo();
                if (context.mounted) showMsg(context, 'Datos de ejemplo cargados');
              }),
              _seccion('GENERAL'),
              _item(Icons.info_outline_rounded, 'Acerca de CampusOS',
                  'Versión 1.0.0', () {
                showAboutDialog(
                  context: context,
                  applicationName: 'CampusOS',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(Icons.school_rounded,
                      color: AppColors.navy, size: 36),
                  children: const [
                    SizedBox(height: 8),
                    Text(
                        'Cursos, tareas, horarios, materiales y campus en un solo lugar, con organización automática de archivos por curso.'),
                  ],
                );
              }),
              _item(Icons.logout_rounded, 'Cerrar sesión', '', () async {
                final ok = await confirmar(context, 'Cerrar sesión',
                    '¿Quieres salir de tu cuenta?',
                    boton: 'Salir');
                if (!ok || !context.mounted) return;
                Store.cerrarSesion();
                Navigator.of(context, rootNavigator: true)
                    .pushNamedAndRemoveUntil('/login', (r) => false);
              }, color: AppColors.red),
            ],
          );
        },
      ),
    );
  }
}
