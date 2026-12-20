import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data.dart';
import 'theme.dart';
import 'services/file_service.dart';
import 'screens/splash.dart';
import 'screens/bienvenida.dart';
import 'screens/login.dart';
import 'screens/registro.dart';
import 'screens/shell.dart';
import 'screens/tareas.dart';
import 'screens/horario.dart';
import 'screens/materiales.dart';
import 'screens/asistente.dart';
import 'screens/archivos.dart';
import 'screens/enlaces.dart';
import 'screens/notificaciones.dart';
import 'screens/ajustes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  await FileService.i.init();
  runApp(const CampusOSApp());
}

class CampusOSApp extends StatelessWidget {
  const CampusOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusOS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/bienvenida': (_) => const BienvenidaScreen(),
        '/login': (_) => const LoginScreen(),
        '/registro': (_) => const RegistroScreen(),
        '/app': (_) => const MainShell(),
        '/tareas': (_) => const TareasScreen(),
        '/horario': (_) => const HorarioScreen(),
        '/materiales': (_) => const MaterialesScreen(),
        '/asistente': (_) => const AsistenteScreen(),
        '/archivos': (_) => const ArchivosScreen(),
        '/enlaces': (_) => const EnlacesScreen(),
        '/notificaciones': (_) => const NotificacionesScreen(),
        '/ajustes': (_) => const AjustesScreen(),
      },
    );
  }
}
