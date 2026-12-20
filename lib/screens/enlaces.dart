import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class EnlacesScreen extends StatelessWidget {
  const EnlacesScreen({super.key});

  Future<void> _abrir(BuildContext context, Enlace e) async {
    try {
      final ok = await launchUrl(Uri.parse(e.url),
          mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) showMsg(context, 'No se pudo abrir el enlace');
    } catch (_) {
      if (context.mounted) showMsg(context, 'Enlace no válido');
    }
  }

  Future<void> _nuevo(BuildContext context) async {
    final titulo = TextEditingController();
    final url = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo enlace'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Título'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://...'),
            ),
          ],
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
    if (url.text.trim().isEmpty) {
      if (context.mounted) showMsg(context, 'Escribe la dirección del enlace');
      return;
    }
    Store.agregarEnlace(titulo.text, url.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enlaces útiles')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => _nuevo(context),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ValueListenableBuilder<List<Enlace>>(
        valueListenable: Store.enlaces,
        builder: (_, lista, __) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
            children: [
              if (lista.isEmpty)
                const EmptyState(
                    icono: Icons.link_off_rounded,
                    texto: 'No hay enlaces. Toca + para guardar uno.'),
              for (final e in lista)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey(e.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.delete_rounded, color: Colors.white),
                    ),
                    onDismissed: (_) => Store.eliminarEnlace(e.id),
                    child: ListRow(
                      leading: const Badge48(
                          color: AppColors.blue, icon: Icons.link_rounded),
                      title: e.titulo,
                      subtitle: e.url,
                      onTap: () => _abrir(context, e),
                    ),
                  ),
                ),
              if (lista.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Center(
                    child: Text('Desliza a la izquierda para eliminar',
                        style: TextStyle(fontSize: 12, color: AppColors.mute)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
