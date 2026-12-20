import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';
import 'theme.dart';

const String kSinClasificar = 'OTROS';
const mesesCorto = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
];
const mesesLargo = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto',
  'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
];
const diasLargo = [
  'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'
];
const diasCorto = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const paletaCursos = [
  0xFF1D5FD0, 0xFF0B6B5C, 0xFF22A06B, 0xFFEF4444, 0xFF7C3AED, 0xFFF97316, 0xFF0E9F8E
];

String dos(int n) => n.toString().padLeft(2, '0');
String horaDe(DateTime d) => '${dos(d.hour)}:${dos(d.minute)}';
String nuevoId() => DateTime.now().microsecondsSinceEpoch.toString();
int _min(String s) {
  final x = s.split(':');
  return int.parse(x[0]) * 60 + int.parse(x[1]);
}

// ======================================================================
class Curso {
  final String sigla, nombre;
  final int creditos, colorValue;
  final bool actual;
  const Curso({
    required this.sigla,
    required this.nombre,
    required this.creditos,
    required this.colorValue,
    this.actual = true,
  });

  Color get color => Color(colorValue);

  Curso copyWith({String? nombre, int? creditos, bool? actual}) => Curso(
        sigla: sigla,
        nombre: nombre ?? this.nombre,
        creditos: creditos ?? this.creditos,
        colorValue: colorValue,
        actual: actual ?? this.actual,
      );

  Map<String, dynamic> toJson() => {
        'sigla': sigla,
        'nombre': nombre,
        'creditos': creditos,
        'color': colorValue,
        'actual': actual,
      };

  factory Curso.fromJson(Map<String, dynamic> j) => Curso(
        sigla: j['sigla'] as String,
        nombre: j['nombre'] as String,
        creditos: (j['creditos'] as num).toInt(),
        colorValue: (j['color'] as num).toInt(),
        actual: (j['actual'] as bool?) ?? true,
      );
}

class Tarea {
  final String id, titulo, sigla;
  final DateTime? vence;
  final bool hecha;
  const Tarea({
    required this.id,
    required this.titulo,
    required this.sigla,
    this.vence,
    this.hecha = false,
  });

  Tarea copyWith({String? titulo, String? sigla, DateTime? vence, bool quitarFecha = false, bool? hecha}) =>
      Tarea(
        id: id,
        titulo: titulo ?? this.titulo,
        sigla: sigla ?? this.sigla,
        vence: quitarFecha ? null : (vence ?? this.vence),
        hecha: hecha ?? this.hecha,
      );

  /// Vence hoy o ya venció y sigue pendiente.
  bool get urgente {
    final v = vence;
    if (hecha || v == null) return false;
    final n = DateTime.now();
    return !v.isAfter(DateTime(n.year, n.month, n.day, 23, 59, 59));
  }

  String get venceTexto {
    final v = vence;
    if (v == null) return 'Sin fecha';
    final n = DateTime.now();
    final hoy = DateTime(n.year, n.month, n.day);
    final d = DateTime(v.year, v.month, v.day);
    final dif = d.difference(hoy).inDays;
    if (dif < 0) return 'Vencida · ${v.day} ${mesesCorto[v.month - 1]}';
    if (dif == 0) return 'Hoy · ${horaDe(v)}';
    if (dif == 1) return 'Mañana · ${horaDe(v)}';
    return '${v.day} ${mesesCorto[v.month - 1]} · ${horaDe(v)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'sigla': sigla,
        'vence': vence?.toIso8601String(),
        'hecha': hecha,
      };

  factory Tarea.fromJson(Map<String, dynamic> j) => Tarea(
        id: j['id'] as String,
        titulo: j['titulo'] as String,
        sigla: j['sigla'] as String,
        vence: j['vence'] == null ? null : DateTime.parse(j['vence'] as String),
        hecha: (j['hecha'] as bool?) ?? false,
      );
}

class Clase {
  final String id, sigla, inicio, fin, aula;
  final int dia; // 0 = lunes ... 6 = domingo
  const Clase({
    required this.id,
    required this.sigla,
    required this.dia,
    required this.inicio,
    required this.fin,
    required this.aula,
  });

  int get ini => _min(inicio);
  int get fn => _min(fin);
  String get hora => '$inicio - $fin';

  Map<String, dynamic> toJson() => {
        'id': id,
        'sigla': sigla,
        'dia': dia,
        'inicio': inicio,
        'fin': fin,
        'aula': aula,
      };

  factory Clase.fromJson(Map<String, dynamic> j) => Clase(
        id: j['id'] as String,
        sigla: j['sigla'] as String,
        dia: (j['dia'] as num).toInt(),
        inicio: j['inicio'] as String,
        fin: j['fin'] as String,
        aula: j['aula'] as String,
      );
}

class Enlace {
  final String id, titulo, url;
  const Enlace({required this.id, required this.titulo, required this.url});

  Map<String, dynamic> toJson() => {'id': id, 'titulo': titulo, 'url': url};
  factory Enlace.fromJson(Map<String, dynamic> j) => Enlace(
      id: j['id'] as String,
      titulo: j['titulo'] as String,
      url: j['url'] as String);
}

class Usuario {
  final String nombre, correo, hash, institucion, programa, periodo;
  const Usuario({
    required this.nombre,
    required this.correo,
    required this.hash,
    required this.institucion,
    required this.programa,
    required this.periodo,
  });

  String get iniciales {
    final p = nombre.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    if (p.length == 1) return p[0][0].toUpperCase();
    return (p[0][0] + p[1][0]).toUpperCase();
  }

  String get primerNombre {
    final p = nombre.trim().split(RegExp(r'\s+'));
    return p.isEmpty || p[0].isEmpty ? 'estudiante' : p[0];
  }

  Usuario copyWith(
          {String? nombre, String? institucion, String? programa, String? periodo, String? hash}) =>
      Usuario(
        nombre: nombre ?? this.nombre,
        correo: correo,
        hash: hash ?? this.hash,
        institucion: institucion ?? this.institucion,
        programa: programa ?? this.programa,
        periodo: periodo ?? this.periodo,
      );

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'correo': correo,
        'hash': hash,
        'institucion': institucion,
        'programa': programa,
        'periodo': periodo,
      };

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
        nombre: j['nombre'] as String,
        correo: j['correo'] as String,
        hash: j['hash'] as String,
        institucion: (j['institucion'] as String?) ?? '',
        programa: (j['programa'] as String?) ?? '',
        periodo: (j['periodo'] as String?) ?? '',
      );
}

class Lugar {
  final String nombre, detalle, tipo;
  final int minutos;
  final double fx, fy; // posición en el mapa (0 a 1)
  const Lugar(this.nombre, this.detalle, this.tipo, this.minutos, this.fx, this.fy);
}

class Aviso {
  final IconData icono;
  final Color color;
  final String titulo, detalle, ruta;
  const Aviso(this.icono, this.color, this.titulo, this.detalle, this.ruta);
}

// ======================================================================
/// Datos de la app guardados en el teléfono (SharedPreferences).
class Store {
  static SharedPreferences? _p;
  static List<Usuario> _cuentas = [];

  static final cursos = ValueNotifier<List<Curso>>([]);
  static final tareas = ValueNotifier<List<Tarea>>([]);
  static final clases = ValueNotifier<List<Clase>>([]);
  static final enlaces = ValueNotifier<List<Enlace>>([]);
  static final usuario = ValueNotifier<Usuario?>(null);
  static final recordatorios = ValueNotifier<bool>(true);

  static const lugares = <String, List<Lugar>>{
    'Pabellones': [
      Lugar('Pabellón A', 'Aulas: 101 - 120', 'Pabellón', 3, 0.28, 0.30),
      Lugar('Pabellón B', 'Aulas: 201 - 220', 'Pabellón', 5, 0.74, 0.28),
      Lugar('Pabellón C', 'Laboratorios 1 - 4', 'Pabellón', 6, 0.74, 0.74),
    ],
    'Aulas': [
      Lugar('Aula 101', 'Pabellón A · 1er piso', 'Aula', 3, 0.22, 0.24),
      Lugar('Aula 201', 'Pabellón B · 2do piso', 'Aula', 5, 0.70, 0.22),
      Lugar('Aula 203', 'Pabellón B · 2do piso', 'Aula', 5, 0.80, 0.34),
    ],
    'Laboratorios': [
      Lugar('Laboratorio 1', 'Pabellón C · 1er piso', 'Laboratorio', 6, 0.68, 0.70),
      Lugar('Laboratorio 2', 'Pabellón C · 1er piso', 'Laboratorio', 6, 0.80, 0.80),
    ],
  };

  // ------------------------------------------------------------ arranque
  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _p = p;

    List<T> leer<T>(String k, T Function(Map<String, dynamic>) f) {
      final s = p.getString(k);
      if (s == null) return [];
      try {
        return (jsonDecode(s) as List)
            .map((e) => f(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        return [];
      }
    }

    final primeraVez = p.getBool('seed') != true;
    if (primeraVez) {
      _sembrar();
    } else {
      cursos.value = leer('cursos', Curso.fromJson);
      tareas.value = leer('tareas', Tarea.fromJson);
      clases.value = leer('clases', Clase.fromJson);
      enlaces.value = leer('enlaces', Enlace.fromJson);
    }
    _cuentas = leer('cuentas', Usuario.fromJson);
    recordatorios.value = p.getBool('recordatorios') ?? true;
    Config.supabaseUrl = p.getString('sb_url') ?? '';
    Config.supabaseAnonKey = p.getString('sb_key') ?? '';
    Config.bucket = p.getString('sb_bucket') ?? 'campusos';

    final ses = p.getString('sesion');
    if (ses != null) {
      usuario.value = _cuentas.where((u) => u.correo == ses).firstOrNull;
    }

    _enlazar<Curso>(cursos, 'cursos', (e) => e.toJson());
    _enlazar<Tarea>(tareas, 'tareas', (e) => e.toJson());
    _enlazar<Clase>(clases, 'clases', (e) => e.toJson());
    _enlazar<Enlace>(enlaces, 'enlaces', (e) => e.toJson());
    recordatorios.addListener(
        () => p.setBool('recordatorios', recordatorios.value));

    if (primeraVez) {
      // guarda los datos de ejemplo
      cursos.value = [...cursos.value];
      tareas.value = [...tareas.value];
      clases.value = [...clases.value];
      enlaces.value = [...enlaces.value];
      await p.setBool('seed', true);
    }
  }

  static void _enlazar<T>(ValueNotifier<List<T>> n, String clave,
      Map<String, dynamic> Function(T) f) {
    n.addListener(() {
      _p?.setString(clave, jsonEncode(n.value.map(f).toList()));
    });
  }

  static void _sembrar() {
    final n = DateTime.now();
    DateTime en(int dias, int h, int m) =>
        DateTime(n.year, n.month, n.day + dias, h, m);
    cursos.value = const [
      Curso(sigla: 'PW', nombre: 'Programación Web', creditos: 3, colorValue: 0xFF1D5FD0),
      Curso(sigla: 'BD', nombre: 'Base de Datos', creditos: 4, colorValue: 0xFF0B6B5C),
      Curso(sigla: 'MA', nombre: 'Matemática Aplicada', creditos: 4, colorValue: 0xFF22A06B),
      Curso(sigla: 'RC', nombre: 'Redes y Comunicaciones', creditos: 3, colorValue: 0xFFEF4444),
      Curso(sigla: 'LP', nombre: 'Lenguaje de Programación', creditos: 4, colorValue: 0xFF7C3AED),
      Curso(sigla: 'IN', nombre: 'Inglés Técnico', creditos: 2, colorValue: 0xFFF97316, actual: false),
    ];
    tareas.value = [
      Tarea(id: 't1', titulo: 'Informe de laboratorio', sigla: 'BD', vence: en(0, 23, 59)),
      Tarea(id: 't2', titulo: 'Tarea semanal', sigla: 'RC', vence: en(1, 23, 59)),
      Tarea(id: 't3', titulo: 'Práctica calificada', sigla: 'PW', vence: en(-3, 23, 59), hecha: true),
      Tarea(id: 't4', titulo: 'Lectura de artículo', sigla: 'MA', vence: en(5, 23, 59)),
    ];
    clases.value = const [
      Clase(id: 'c1', sigla: 'BD', dia: 0, inicio: '08:00', fin: '10:00', aula: 'Aula 201'),
      Clase(id: 'c2', sigla: 'PW', dia: 0, inicio: '10:00', fin: '12:00', aula: 'Aula 101'),
      Clase(id: 'c3', sigla: 'MA', dia: 1, inicio: '14:00', fin: '16:00', aula: 'Aula 203'),
      Clase(id: 'c4', sigla: 'RC', dia: 1, inicio: '16:00', fin: '18:00', aula: 'Laboratorio 1'),
      Clase(id: 'c5', sigla: 'PW', dia: 2, inicio: '10:00', fin: '12:00', aula: 'Aula 101'),
      Clase(id: 'c6', sigla: 'BD', dia: 2, inicio: '14:00', fin: '16:00', aula: 'Aula 201'),
      Clase(id: 'c7', sigla: 'BD', dia: 3, inicio: '08:00', fin: '10:00', aula: 'Aula 201'),
      Clase(id: 'c8', sigla: 'PW', dia: 3, inicio: '10:00', fin: '12:00', aula: 'Aula 101'),
      Clase(id: 'c9', sigla: 'MA', dia: 3, inicio: '14:00', fin: '16:00', aula: 'Aula 203'),
      Clase(id: 'c10', sigla: 'RC', dia: 3, inicio: '16:00', fin: '18:00', aula: 'Laboratorio 1'),
      Clase(id: 'c11', sigla: 'RC', dia: 4, inicio: '08:00', fin: '10:00', aula: 'Laboratorio 1'),
      Clase(id: 'c12', sigla: 'MA', dia: 4, inicio: '10:00', fin: '12:00', aula: 'Aula 203'),
    ];
    enlaces.value = const [
      Enlace(id: 'e1', titulo: 'Documentación de Flutter', url: 'https://docs.flutter.dev'),
      Enlace(id: 'e2', titulo: 'MDN Web Docs', url: 'https://developer.mozilla.org/es/'),
    ];
  }

  /// Vuelve a los datos de ejemplo (no toca cuentas ni archivos).
  static void restablecerEjemplo() => _sembrar();

  // -------------------------------------------------------------- consultas
  static List<Curso> get cursosActuales =>
      cursos.value.where((c) => c.actual).toList();

  static Curso? curso(String sigla) =>
      cursos.value.where((c) => c.sigla == sigla).firstOrNull;

  static String nombreCurso(String sigla) {
    if (sigla == kSinClasificar) return 'Sin clasificar';
    return curso(sigla)?.nombre ?? sigla;
  }

  static Color colorCurso(String sigla) =>
      curso(sigla)?.color ?? AppColors.mute;

  static int get pendientes => tareas.value.where((t) => !t.hecha).length;

  static List<Clase> clasesDelDia(int dia) =>
      clases.value.where((c) => c.dia == dia).toList()
        ..sort((a, b) => a.ini.compareTo(b.ini));

  static ({Clase clase, String cuando})? proximaClase([DateTime? ahora]) {
    final n = ahora ?? DateTime.now();
    final min = n.hour * 60 + n.minute;
    for (var off = 0; off < 7; off++) {
      final dia = (n.weekday - 1 + off) % 7;
      final del = clases.value
          .where((c) => c.dia == dia && (off > 0 || c.fn > min))
          .toList()
        ..sort((a, b) => a.ini.compareTo(b.ini));
      if (del.isNotEmpty) {
        final cuando = off == 0 ? 'Hoy' : (off == 1 ? 'Mañana' : diasLargo[dia]);
        return (clase: del.first, cuando: cuando);
      }
    }
    return null;
  }

  static List<Aviso> avisos() {
    if (!recordatorios.value) return [];
    final out = <Aviso>[];
    final n = DateTime.now();
    final hoy = DateTime(n.year, n.month, n.day);
    for (final t in tareas.value) {
      final v = t.vence;
      if (t.hecha || v == null) continue;
      final dif = DateTime(v.year, v.month, v.day).difference(hoy).inDays;
      final det = '${t.titulo} · ${nombreCurso(t.sigla)}';
      if (dif < 0) {
        out.add(Aviso(Icons.error_outline_rounded, AppColors.red, 'Tarea vencida', det, '/tareas'));
      } else if (dif == 0) {
        out.add(Aviso(Icons.alarm_rounded, AppColors.red, 'Vence hoy a las ${horaDe(v)}', det, '/tareas'));
      } else if (dif == 1) {
        out.add(Aviso(Icons.event_rounded, AppColors.amber, 'Vence mañana', det, '/tareas'));
      }
    }
    final p = proximaClase();
    if (p != null && p.cuando == 'Hoy') {
      out.add(Aviso(Icons.schedule_rounded, AppColors.blue,
          'Clase hoy a las ${p.clase.inicio}',
          '${nombreCurso(p.clase.sigla)} · ${p.clase.aula}', '/horario'));
    }
    return out;
  }

  // ---------------------------------------------------------------- tareas
  static void guardarTarea(Tarea t) {
    final l = [...tareas.value];
    final i = l.indexWhere((x) => x.id == t.id);
    if (i >= 0) {
      l[i] = t;
    } else {
      l.insert(0, t);
    }
    tareas.value = l;
  }

  static void alternarTarea(String id) {
    tareas.value = [
      for (final t in tareas.value) t.id == id ? t.copyWith(hecha: !t.hecha) : t
    ];
  }

  static void eliminarTarea(String id) =>
      tareas.value = tareas.value.where((t) => t.id != id).toList();

  // ---------------------------------------------------------------- clases
  static void guardarClase(Clase c) {
    final l = [...clases.value];
    final i = l.indexWhere((x) => x.id == c.id);
    if (i >= 0) {
      l[i] = c;
    } else {
      l.add(c);
    }
    clases.value = l;
  }

  static void eliminarClase(String id) =>
      clases.value = clases.value.where((c) => c.id != id).toList();

  // ---------------------------------------------------------------- cursos
  static String? agregarCurso(String nombre, String sigla, int creditos) {
    final s = sigla.trim().toUpperCase();
    if (nombre.trim().isEmpty || s.isEmpty) return 'Completa nombre y sigla';
    if (s == kSinClasificar || cursos.value.any((c) => c.sigla == s)) {
      return 'Ya existe un curso con la sigla $s';
    }
    final color = paletaCursos[cursos.value.length % paletaCursos.length];
    cursos.value = [
      ...cursos.value,
      Curso(sigla: s, nombre: nombre.trim(), creditos: creditos, colorValue: color)
    ];
    return null;
  }

  static void actualizarCurso(Curso c) {
    cursos.value = [for (final x in cursos.value) x.sigla == c.sigla ? c : x];
  }

  static void eliminarCurso(String sigla) {
    cursos.value = cursos.value.where((c) => c.sigla != sigla).toList();
    tareas.value = tareas.value.where((t) => t.sigla != sigla).toList();
    clases.value = clases.value.where((c) => c.sigla != sigla).toList();
  }

  // --------------------------------------------------------------- enlaces
  static void agregarEnlace(String titulo, String url) {
    var u = url.trim();
    if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'https://$u';
    enlaces.value = [
      Enlace(id: nuevoId(), titulo: titulo.trim().isEmpty ? u : titulo.trim(), url: u),
      ...enlaces.value
    ];
  }

  static void eliminarEnlace(String id) =>
      enlaces.value = enlaces.value.where((e) => e.id != id).toList();

  // ---------------------------------------------------------------- cuentas
  static String _hash(String correo, String pass) =>
      sha256.convert(utf8.encode('${correo.toLowerCase().trim()}|$pass')).toString();

  static Future<void> _guardarCuentas() async {
    await _p?.setString(
        'cuentas', jsonEncode(_cuentas.map((u) => u.toJson()).toList()));
  }

  static bool _correoValido(String c) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(c.trim());

  static String? registrar({
    required String nombre,
    required String correo,
    required String pass,
    String institucion = '',
    String programa = '',
    String periodo = '',
  }) {
    final c = correo.trim().toLowerCase();
    if (nombre.trim().isEmpty) return 'Escribe tu nombre';
    if (!_correoValido(c)) return 'Correo no válido';
    if (pass.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
    if (_cuentas.any((u) => u.correo == c)) return 'Ese correo ya tiene una cuenta';
    final u = Usuario(
      nombre: nombre.trim(),
      correo: c,
      hash: _hash(c, pass),
      institucion: institucion.trim(),
      programa: programa.trim(),
      periodo: periodo.trim(),
    );
    _cuentas = [..._cuentas, u];
    _guardarCuentas();
    _abrirSesion(u);
    return null;
  }

  static String? iniciar(String correo, String pass) {
    final c = correo.trim().toLowerCase();
    if (!_correoValido(c)) return 'Correo no válido';
    final u = _cuentas.where((x) => x.correo == c).firstOrNull;
    if (u == null) return 'No existe una cuenta con ese correo';
    if (u.hash != _hash(c, pass)) return 'Contraseña incorrecta';
    _abrirSesion(u);
    return null;
  }

  static void invitado() {
    const c = 'invitado@campusos.local';
    var u = _cuentas.where((x) => x.correo == c).firstOrNull;
    if (u == null) {
      u = Usuario(
          nombre: 'Invitado',
          correo: c,
          hash: _hash(c, ''),
          institucion: '',
          programa: '',
          periodo: '');
      _cuentas = [..._cuentas, u];
      _guardarCuentas();
    }
    _abrirSesion(u);
  }

  static String? restablecer(String correo, String nueva) {
    final c = correo.trim().toLowerCase();
    final i = _cuentas.indexWhere((x) => x.correo == c);
    if (i < 0) return 'No existe una cuenta con ese correo';
    if (nueva.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
    _cuentas[i] = _cuentas[i].copyWith(hash: _hash(c, nueva));
    _guardarCuentas();
    return null;
  }

  static void actualizarUsuario(Usuario u) {
    final i = _cuentas.indexWhere((x) => x.correo == u.correo);
    if (i >= 0) _cuentas[i] = u;
    _guardarCuentas();
    usuario.value = u;
  }

  static void _abrirSesion(Usuario u) {
    usuario.value = u;
    _p?.setString('sesion', u.correo);
  }

  static void cerrarSesion() {
    usuario.value = null;
    _p?.remove('sesion');
  }

  // ------------------------------------------------------------------ nube
  static Future<void> guardarNube(String url, String key, String bucket) async {
    var u = url.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    Config.supabaseUrl = u;
    Config.supabaseAnonKey = key.trim();
    Config.bucket = bucket.trim().isEmpty ? 'campusos' : bucket.trim();
    await _p?.setString('sb_url', Config.supabaseUrl);
    await _p?.setString('sb_key', Config.supabaseAnonKey);
    await _p?.setString('sb_bucket', Config.bucket);
  }
}
