/// Configuración del respaldo en la nube (Supabase Storage).
/// Se llena desde la app: Perfil → Ajustes → Nube. Queda guardada en el teléfono.
/// Vacío = solo almacenamiento local.
class Config {
  static String supabaseUrl = ''; // ej: https://abcdxyz.supabase.co
  static String supabaseAnonKey = ''; // clave "anon public"
  static String bucket = 'campusos';
}
