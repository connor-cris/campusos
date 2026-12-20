import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correo = TextEditingController();
  final _pass = TextEditingController();
  bool _ver = false;

  @override
  void dispose() {
    _correo.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _entrar() {
    final err = Store.iniciar(_correo.text, _pass.text);
    if (err != null) {
      showMsg(context, err);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/app', (r) => false);
  }

  void _invitado() {
    Store.invitado();
    Navigator.pushNamedAndRemoveUntil(context, '/app', (r) => false);
  }

  Future<void> _olvide() async {
    final c = TextEditingController(text: _correo.text);
    final n = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restablecer contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Tu cuenta se guarda solo en este teléfono. Ingresa tu correo y una nueva contraseña.',
                style: TextStyle(fontSize: 12.5, color: AppColors.mute)),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: 'Correo'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: n,
              obscureText: true,
              decoration:
                  const InputDecoration(hintText: 'Nueva contraseña (mín. 6)'),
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
    if (ok != true || !mounted) return;
    final err = Store.restablecer(c.text, n.text);
    showMsg(context, err ?? 'Contraseña actualizada. Ya puedes iniciar sesión');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hexagon_outlined, color: AppColors.navy, size: 30),
                  SizedBox(width: 8),
                  Text('CampusOS',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 36),
            const Text('Bienvenido a CampusOS',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Ingresa para acceder a tu información académica.',
                style: TextStyle(fontSize: 13, color: AppColors.mute)),
            const SizedBox(height: 26),
            const Text('Correo institucional',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'nombre@instituto.edu',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Contraseña',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _pass,
              obscureText: !_ver,
              onSubmitted: (_) => _entrar(),
              decoration: InputDecoration(
                hintText: '••••••••',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(_ver
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _ver = !_ver),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _olvide,
                child: const Text('¿Olvidaste tu contraseña?',
                    style: TextStyle(fontSize: 12, color: AppColors.blue)),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'Iniciar sesión', onPressed: _entrar),
            const SizedBox(height: 18),
            Row(children: const [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('o', style: TextStyle(color: AppColors.mute)),
              ),
              Expanded(child: Divider()),
            ]),
            const SizedBox(height: 18),
            OutlineBtn(
              onPressed: _invitado,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.person_outline_rounded, size: 22),
                  SizedBox(width: 10),
                  Text('Entrar como invitado',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta? ',
                      style: TextStyle(fontSize: 13, color: AppColors.mute)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/registro'),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Text('Crear cuenta',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blue)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
