import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _inst = TextEditingController(
      text: 'Instituto Superior Tecnológico Público Pedro Vilcapaza');
  final _prog = TextEditingController();
  final _per = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _ver = false;

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _inst, _prog, _per, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  void _crear() {
    if (_pass.text != _pass2.text) {
      showMsg(context, 'Las contraseñas no coinciden');
      return;
    }
    final err = Store.registrar(
      nombre: _nombre.text,
      correo: _correo.text,
      pass: _pass.text,
      institucion: _inst.text,
      programa: _prog.text,
      periodo: _per.text,
    );
    if (err != null) {
      showMsg(context, err);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/app', (r) => false);
  }

  Widget _campo(String etiqueta, TextEditingController c,
      {String? hint,
      TextInputType? tipo,
      bool oculto = false,
      Widget? sufijo,
      TextCapitalization cap = TextCapitalization.none}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta,
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            keyboardType: tipo,
            obscureText: oculto,
            textCapitalization: cap,
            decoration: InputDecoration(hintText: hint, suffixIcon: sufijo),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Tu cuenta se guarda en este teléfono. Podrás cambiar estos datos después en Ajustes.',
                style: TextStyle(fontSize: 13, color: AppColors.mute)),
            const SizedBox(height: 18),
            _campo('Nombre completo', _nombre,
                hint: 'Jhan Cristhian Luque Ccuno',
                cap: TextCapitalization.words),
            _campo('Correo', _correo,
                hint: 'nombre@instituto.edu', tipo: TextInputType.emailAddress),
            _campo('Institución', _inst, cap: TextCapitalization.words),
            _campo('Programa de estudios', _prog,
                hint: 'Ej: Arquitectura de Plataformas y Servicios de TI',
                cap: TextCapitalization.words),
            _campo('Periodo académico', _per, hint: 'Ej: VI'),
            _campo('Contraseña (mín. 6)', _pass,
                oculto: !_ver,
                sufijo: IconButton(
                  icon: Icon(_ver
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _ver = !_ver),
                )),
            _campo('Repetir contraseña', _pass2, oculto: !_ver),
            const SizedBox(height: 6),
            PrimaryButton(label: 'Crear cuenta', onPressed: _crear),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Ya tengo una cuenta',
                    style: TextStyle(color: AppColors.ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
