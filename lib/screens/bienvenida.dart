import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const chips = [
      (Icons.menu_book_rounded, 'Cursos', AppColors.blue),
      (Icons.check_circle_outline_rounded, 'Tareas', AppColors.teal),
      (Icons.calendar_month_rounded, 'Horarios', AppColors.blue),
      (Icons.location_on_outlined, 'Campus', AppColors.teal),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.hexagon_outlined,
                      color: AppColors.navy, size: 26),
                  const SizedBox(width: 8),
                  const Text('CampusOS',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Omitir',
                        style: TextStyle(color: AppColors.mute)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 210,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0FB),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                        right: 30,
                        bottom: 30,
                        child: Icon(Icons.apartment_rounded,
                            size: 120, color: Color(0xFFB7CDE8))),
                    Positioned(
                        left: 40,
                        bottom: 24,
                        child: Icon(Icons.backpack_rounded,
                            size: 110, color: AppColors.blue)),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text('Todo tu campus,\nen un solo lugar.',
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w700, height: 1.2)),
              const SizedBox(height: 12),
              const Text(
                'Cursos, tareas, horarios, materiales y ubicaciones, organizados para que puedas concentrarte en estudiar.',
                style: TextStyle(
                    fontSize: 13.5, color: AppColors.mute, height: 1.5),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final c in chips)
                    Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Icon(c.$1, color: c.$3),
                        ),
                        const SizedBox(height: 6),
                        Text(c.$2,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w500)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                  label: 'Empezar',
                  onPressed: () => Navigator.pushNamed(context, '/registro')),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('Ya tengo una cuenta',
                      style: TextStyle(color: AppColors.ink)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
