import 'package:flutter/material.dart';
import '../data.dart';
import '../services/file_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'archivos.dart';
import 'enlaces.dart';

class MaterialesScreen extends StatefulWidget {
  const MaterialesScreen({super.key});

  @override
  State<MaterialesScreen> createState() => _MaterialesScreenState();
}

class _MaterialesScreenState extends State<MaterialesScreen> {
  int _tab = 0;

  void _abrirLista(String titulo, bool Function(ArchivoGuardado) f) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => ArchivosListaScreen(titulo: titulo, filtro: f)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materiales')),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [FileService.i.archivos, Store.enlaces, Store.cursos]),
        builder: (context, _) {
          final todos = FileService.i.archivos.value;
          int n(bool Function(ArchivoGuardado) f) => todos.where(f).length;

          final categorias = <(IconData, String, Color, bool Function(ArchivoGuardado))>[
            (Icons.description_rounded, 'Documentos', AppColors.red,
                (ArchivoGuardado a) => ['pdf', 'doc', 'xls', 'otro'].contains(a.tipo)),
            (Icons.slideshow_rounded, 'Presentaciones', AppColors.orange,
                (ArchivoGuardado a) => a.tipo == 'ppt'),
            (Icons.photo_camera_rounded, 'Fotos de pizarra', AppColors.teal,
                (ArchivoGuardado a) => a.tipo == 'foto'),
            (Icons.videocam_rounded, 'Videos', AppColors.purple,
                (ArchivoGuardado a) => a.tipo == 'video'),
          ];
          final favoritos = todos.where((a) => a.favorito).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SegTabs(
                  labels: const ['Todos', 'Por curso', 'Favoritos'],
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i)),
              const SizedBox(height: 16),
              if (_tab == 0) ...[
                for (final c in categorias)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ListRow(
                      leading: Badge48(color: c.$3, icon: c.$1),
                      title: c.$2,
                      subtitle: '${n(c.$4)} archivos',
                      onTap: () => _abrirLista(c.$2, c.$4),
                    ),
                  ),
                ListRow(
                  leading: const Badge48(color: AppColors.blue, icon: Icons.link_rounded),
                  title: 'Enlaces útiles',
                  subtitle: '${Store.enlaces.value.length} enlaces',
                  onTap: () => Navigator.pushNamed(context, '/enlaces'),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/archivos'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Agregar foto o archivo'),
                ),
              ] else if (_tab == 1) ...[
                if (Store.cursosActuales.isEmpty)
                  const EmptyState(
                      icono: Icons.menu_book_rounded,
                      texto: 'Agrega cursos para ver sus materiales.'),
                for (final c in Store.cursosActuales)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ListRow(
                      leading: Badge48(color: c.color, text: c.sigla),
                      title: c.nombre,
                      subtitle: '${FileService.i.contar(c.sigla)} archivos',
                      onTap: () =>
                          _abrirLista(c.nombre, (a) => a.sigla == c.sigla),
                    ),
                  ),
              ] else ...[
                if (favoritos.isEmpty)
                  const EmptyState(
                      icono: Icons.star_border_rounded,
                      texto: 'Marca archivos con la estrella para verlos aquí.'),
                for (final a in favoritos)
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
