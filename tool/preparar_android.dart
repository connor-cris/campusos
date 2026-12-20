// Ajusta android/app/src/main/AndroidManifest.xml:
//  - permiso de INTERNET (respaldo en la nube y enlaces)
//  - consulta para abrir enlaces https (url_launcher en Android 11+)
//  - nombre visible "CampusOS"
// Uso: dart run tool/preparar_android.dart
import 'dart:io';

void main() {
  final f = File('android/app/src/main/AndroidManifest.xml');
  if (!f.existsSync()) {
    stderr.writeln('No existe android/. Ejecuta primero:\n'
        '  flutter create --platforms=android --project-name campusos --org com.campusos .');
    exit(1);
  }
  var s = f.readAsStringSync();

  if (!s.contains('android.permission.INTERNET')) {
    s = s.replaceFirst('<application',
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
  }

  const intentHttps = '''
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="https"/>
        </intent>''';
  if (!s.contains('android:scheme="https"')) {
    if (s.contains('<queries>')) {
      s = s.replaceFirst('<queries>', '<queries>\n$intentHttps');
    } else {
      s = s.replaceFirst('<application',
          '<queries>\n$intentHttps\n    </queries>\n    <application');
    }
  }

  s = s.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="CampusOS"');

  f.writeAsStringSync(s);
  stdout.writeln('AndroidManifest.xml listo.');

  // El lint de release de Android falla por dentro (NoSuchMethodError) y
  // tumba la compilacion; lo desactivamos solo para la compilacion release.
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  if (kts.existsSync()) {
    var g = kts.readAsStringSync();
    if (!g.contains('checkReleaseBuilds')) {
      g += '\nandroid {\n    lint {\n        checkReleaseBuilds = false\n        abortOnError = false\n    }\n}\n';
      kts.writeAsStringSync(g);
      stdout.writeln('build.gradle.kts: lint de release desactivado.');
    }
  } else if (groovy.existsSync()) {
    var g = groovy.readAsStringSync();
    if (!g.contains('checkReleaseBuilds')) {
      g += '\nandroid {\n    lint {\n        checkReleaseBuilds false\n        abortOnError false\n    }\n}\n';
      groovy.writeAsStringSync(g);
      stdout.writeln('build.gradle: lint de release desactivado.');
    }
  }
}
