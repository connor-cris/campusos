import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import '../data.dart';
import '../services/cloud.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';

IconData iconoTipo(String tipo) {
  switch (tipo) {
    case 'foto':
      return Icons.photo_camera_rounded;
    case 'pdf':
      return Icons.picture_as_pdf_rounded;
    case 'ppt':
      return Icons.slideshow_rounded;
    case 'xls':
      return Icons.table_chart_rounded;
    case 'video':
      return Icons.videocam_rounded;
    case 'doc':
      return Icons.description_rounded;
    default:
      return Icons.insert_drive_file_rounded;
  }
}

Color colorTipo(String tipo) {
  switch (tipo) {
    case 'foto':
      return AppColors.teal;
    case 'pdf':
      return AppColors.red;
    case 'ppt':
      return AppColors.orange;
    case 'xls':
      return AppColors.green;
    case 'video':
      return AppColors.purple;
    default:
      return AppColors.blue;
  }
}

String fechaCorta(DateTime d) {
  final hoy = DateTime.now();
  if (d.year == hoy.year && d.month == hoy.month && d.day == hoy.day) {
    return 'Hoy ${horaDe(d)}';
  }
  return '${dos(d.day)}/${dos(d.month)} ${horaDe(d)}';
}

String tamano(int b) {
  if (b < 1024) return '$b B';
  if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
  return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
}

Future<void> cambiarCurso(BuildContext context, ArchivoGuardado a) async {
  final sel = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('Mover a...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          for (final c in Store.cursos.value)
            ListTile(
              leading: Icon(Icons.folder_rounded, color: c.color),
              title: Text(c.nombre),
              selected: a.sigla == c.sigla,
              onTap: () => Navigator.pop(ctx, c.sigla),
            ),
          ListTile(
            leading: const Icon(Icons.folder_off_rounded, color: AppColors.mute),
            title: const Text('Sin clasificar'),
            selected: a.sigla == kSinClasificar,
            onTap: () => Navigator.pop(ctx, kSinClasificar),
          ),
        ],
      ),
    ),
  );
  if (sel != null && sel != a.sigla) {
    await FileService.i.mover(a.id, sel);
  }
}

Future<void> abrirArchivo(BuildContext context, ArchivoGuardado a) async {
  final r = await OpenFilex.open(a.ruta);
  if (r.type != ResultType.done && context.mounted) {
    showMsg(context, 'No hay una app para abrir este archivo');
  }
}

// =================================================================
class ArchivosScreen extends StatefulWidget {
  const ArchivosScreen({super.key});

  @override
  State<ArchivosScreen> createState() => _ArchivosScreenState();
}

class _ArchivosScreenState extends State<ArchivosScreen> {
  bool _subiendo = false;
  String _q = '';

  void _avisar(ArchivoGuardado a) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Guardado en ${Store.nombreCurso(a.sigla)}'),
        action: SnackBarAction(
            label: 'Cambiar', onPressed: () => cambiarCurso(context, a)),
      ));
  }

  Future<void> _capturar() async {
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origen == null) return;
    try {
      final x = await ImagePicker().pickImage(source: origen, imageQuality: 85);
      if (x == null) return;
      final a = await FileService.i
          .guardar(x.path, nombreOriginal: x.name, esCaptura: true);
      _avisar(a);
    } catch (_) {
      if (mounted) {
        showMsg(context, 'No se pudo abrir la cámara en este dispositivo');
      }
    }
  }

  Future<void> _subir() async {
    try {
      final r = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (r == null) return;
      ArchivoGuardado? ultimo;
      var n = 0;
      for (final f in r.files) {
        if (f.path == null) continue;
        ultimo = await FileService.i.guardar(f.path!, nombreOriginal: f.name);
        n++;
      }
      if (ultimo != null) {
        if (n == 1) {
          _avisar(ultimo);
        } else if (mounted) {
          showMsg(context, '$n archivos guardados y clasificados');
        }
      }
    } catch (_) {
      if (mounted) showMsg(context, 'No se pudo leer el archivo');
    }
  }

  Future<void> _respaldar() async {
    setState(() => _subiendo = true);
    final n = await FileService.i.sincronizar();
    if (!mounted) return;
    setState(() => _subiendo = false);
    showMsg(context,
        n > 0 ? '$n archivos respaldados' : 'Nada pendiente o sin conexión');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis archivos')),
      body: ListenableBuilder(
        listenable: Listenable.merge([FileService.i.archivos, Store.cursos]),
        builder: (context, _) {
          final lista = FileService.i.archivos.value;
          final cursos = Store.cursosActuales;
          final sinClas = FileService.i.contar(kSinClasificar);
          final busqueda = _q.trim().toLowerCase();
          final resultados = busqueda.isEmpty
              ? <ArchivoGuardado>[]
              : lista
                  .where((a) =>
                      a.nombre.toLowerCase().contains(busqueda) ||
                      Store.nombreCurso(a.sigla).toLowerCase().contains(busqueda))
                  .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SearchBox(
                  hint: 'Buscar archivos...',
                  onChanged: (v) => setState(() => _q = v)),
              const SizedBox(height: 14),
              if (busqueda.isNotEmpty) ...[
                if (resultados.isEmpty)
                  const EmptyState(
                      icono: Icons.search_off_rounded, texto: 'Sin resultados'),
                for (final a in resultados)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilaArchivo(archivo: a),
                  ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                        child: _Accion(
                            icono: Icons.camera_alt_rounded,
                            texto: 'Foto / pizarra',
                            onTap: _capturar)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _Accion(
                            icono: Icons.upload_file_rounded,
                            texto: 'Subir archivo',
                            onTap: _subir)),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  color: const Color(0xFFEAF2FC),
                  onTap: CloudBackup.configurado
                      ? null
                      : () => Navigator.pushNamed(context, '/ajustes'),
                  child: Row(
                    children: [
                      Icon(
                          CloudBackup.configurado
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_off_rounded,
                          color: AppColors.navy),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          CloudBackup.configurado
                              ? '${FileService.i.enNube} respaldados · ${FileService.i.pendientesNube} pendientes'
                              : 'Nube sin configurar. Toca para configurarla en Ajustes.',
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.navy),
                        ),
                      ),
                      if (CloudBackup.configurado)
                        _subiendo
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : TextButton(
                                onPressed: _respaldar,
                                child: const Text('Respaldar')),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const SectionTitle('Carpetas por curso'),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    for (final c in cursos)
                      _Carpeta(
                          color: c.color,
                          nombre: c.nombre,
                          sigla: c.sigla,
                          cantidad: FileService.i.contar(c.sigla)),
                    if (sinClas > 0)
                      _Carpeta(
                          color: AppColors.mute,
                          nombre: 'Sin clasificar',
                          sigla: kSinClasificar,
                          cantidad: sinClas),
                  ],
                ),
                const SizedBox(height: 22),
                const SectionTitle('Guardados recientemente'),
                const SizedBox(height: 10),
                if (lista.isEmpty)
                  const AppCard(
                    child: Text(
                        'Aún no hay archivos. Toma una foto de la pizarra o sube un PDF y se ordenará solo por curso.',
                        style: TextStyle(fontSize: 13, color: AppColors.mute)),
                  ),
                for (final a in lista.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilaArchivo(archivo: a),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// =================================================================
/// Lista de archivos filtrada (por curso, por tipo, favoritos...).
class ArchivosListaScreen extends StatelessWidget {
  final String titulo;
  final bool Function(ArchivoGuardado) filtro;
  const ArchivosListaScreen(
      {super.key, required this.titulo, required this.filtro});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: ValueListenableBuilder<List<ArchivoGuardado>>(
        valueListenable: FileService.i.archivos,
        builder: (_, todos, __) {
          final lista = todos.where(filtro).toList();
          if (lista.isEmpty) {
            return const Center(
              child: EmptyState(
                  icono: Icons.folder_open_rounded,
                  texto:
                      'Aquí no hay archivos todavía.\nLos que guardes aparecerán en esta lista.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              for (final a in lista)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FilaArchivo(archivo: a),
                ),
            ],
          );
        },
      ),
    );
  }
}

// =================================================================
class FilaArchivo extends StatelessWidget {
  final ArchivoGuardado archivo;
  const FilaArchivo({super.key, required this.archivo});

  @override
  Widget build(BuildContext context) {
    final a = archivo;
    final esFoto = a.tipo == 'foto' && File(a.ruta).existsSync();
    return AppCard(
      onTap: () => abrirArchivo(context, a),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      child: Row(
        children: [
          if (esFoto)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(a.ruta),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  cacheWidth: 120,
                  errorBuilder: (_, __, ___) =>
                      Badge48(color: colorTipo(a.tipo), icon: iconoTipo(a.tipo))),
            )
          else
            Badge48(color: colorTipo(a.tipo), icon: iconoTipo(a.tipo)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                    '${Store.nombreCurso(a.sigla)} · ${fechaCorta(a.fecha)} · ${tamano(a.bytes)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 11.5, color: AppColors.mute)),
              ],
            ),
          ),
          if (CloudBackup.configurado)
            Icon(a.subido ? Icons.cloud_done_rounded : Icons.cloud_upload_outlined,
                size: 18, color: a.subido ? AppColors.green : AppColors.mute),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
                a.favorito ? Icons.star_rounded : Icons.star_border_rounded,
                color: a.favorito ? AppColors.amber : const Color(0xFF94A3B8)),
            onPressed: () => FileService.i.alternarFavorito(a.id),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.mute),
            onSelected: (v) async {
              if (v == 'mover') {
                await cambiarCurso(context, a);
              } else if (v == 'borrar') {
                final ok = await confirmar(context, 'Eliminar archivo',
                    '¿Eliminar "${a.nombre}" de tu teléfono?',
                    boton: 'Eliminar');
                if (ok) await FileService.i.eliminar(a.id);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'mover', child: Text('Cambiar de curso')),
              PopupMenuItem(value: 'borrar', child: Text('Eliminar')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Carpeta extends StatelessWidget {
  final Color color;
  final String nombre, sigla;
  final int cantidad;
  const _Carpeta(
      {required this.color,
      required this.nombre,
      required this.cantidad,
      required this.sigla});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArchivosListaScreen(
              titulo: nombre, filtro: (a) => a.sigla == sigla),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.folder_rounded, color: color, size: 30),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              Text('$cantidad archivos',
                  style:
                      const TextStyle(fontSize: 11.5, color: AppColors.mute)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Accion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  const _Accion({required this.icono, required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icono, color: AppColors.teal, size: 28),
          const SizedBox(height: 8),
          Text(texto,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
