import 'dart:io';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Sube archivos a Supabase Storage mediante su API REST.
class CloudBackup {
  static bool get configurado =>
      Config.supabaseUrl.isNotEmpty && Config.supabaseAnonKey.isNotEmpty;

  static Future<bool> subir(File archivo, String rutaRemota) async {
    if (!configurado) return false;
    try {
      final uri = Uri.parse(
          '${Config.supabaseUrl}/storage/v1/object/${Config.bucket}/$rutaRemota');
      final res = await http
          .post(
            uri,
            headers: {
              'apikey': Config.supabaseAnonKey,
              'Authorization': 'Bearer ${Config.supabaseAnonKey}',
              'x-upsert': 'true',
              'Content-Type': 'application/octet-stream',
            },
            body: await archivo.readAsBytes(),
          )
          .timeout(const Duration(seconds: 60));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
