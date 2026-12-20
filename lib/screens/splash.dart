import 'dart:async';
import 'package:flutter/material.dart';
import '../data.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
          context, Store.usuario.value != null ? '/app' : '/bienvenida');
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E3A6E), Color(0xFF051B38)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.hexagon_outlined, size: 140, color: Colors.white),
                Icon(Icons.school_rounded, size: 54, color: Colors.white),
              ],
            ),
            SizedBox(height: 18),
            Text('CampusOS',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w700)),
            SizedBox(height: 14),
            Text('Tu vida académica,\norganizada.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color(0xFFD6E4F5), fontSize: 16, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
