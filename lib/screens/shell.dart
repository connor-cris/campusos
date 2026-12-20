import 'package:flutter/material.dart';
import '../theme.dart';
import 'home.dart';
import 'cursos.dart';
import 'campus.dart';
import 'perfil.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  void _go(int i) => setState(() => _i = i);

  void _menuRapido() {
    final items = [
      (Icons.check_rounded, 'Tareas', '/tareas', AppColors.blue),
      (Icons.calendar_month_rounded, 'Horario', '/horario', AppColors.green),
      (Icons.description_rounded, 'Materiales', '/materiales', AppColors.orange),
      (Icons.smart_toy_rounded, 'Asistente', '/asistente', AppColors.purple),
      (Icons.folder_rounded, 'Archivos', '/archivos', AppColors.teal),
      (Icons.notifications_rounded, 'Avisos', '/notificaciones', AppColors.red),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        final w = (MediaQuery.of(ctx).size.width - 48 - 12) / 2;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(3))),
                ),
                const SizedBox(height: 18),
                const Text('Accesos rápidos',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final it in items)
                      SizedBox(
                        width: w,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.pushNamed(context, it.$3);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.bg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                      color: it.$4,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Icon(it.$1, color: Colors.white),
                                ),
                                const SizedBox(height: 12),
                                Text(it.$2,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(int idx, IconData icon, String label) {
    final on = _i == idx;
    final col = on ? AppColors.navy : const Color(0xFF94A3B8);
    return Expanded(
      child: InkWell(
        onTap: () => _go(idx),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: col, size: 24),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: col,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _i,
        children: [
          HomeScreen(onTab: _go),
          const CursosScreen(),
          const CampusScreen(),
          const PerfilScreen(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: _menuRapido,
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, 'Inicio'),
              _navItem(1, Icons.menu_book_rounded, 'Cursos'),
              const Expanded(child: SizedBox()),
              _navItem(2, Icons.location_on_rounded, 'Campus'),
              _navItem(3, Icons.person_rounded, 'Perfil'),
            ],
          ),
        ),
      ),
    );
  }
}
