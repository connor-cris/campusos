import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../data.dart';
import 'cloud.dart';

class ArchivoGuardado {
  final String id, nombre, ruta, sigla, tipo;
  final DateTime fecha;
  final int bytes;
  final bool subido, favorito;
  const ArchivoGuardado({
    required this.id,
    required this.nombre,
    required this.ruta,
    required this.sigla,
    required this.tipo,
    required this.fecha,
    required this.bytes,
    this.subido = false,
    this.favorito = false,
  });

  ArchivoGuardado copyWith(
          {String? ruta, String? sigla, bool? subido, bool? favorito}) =>
      ArchivoGuardado(
        id: id,
        nombre: nombre,
        ruta: ruta ?? this.ruta,
        sigla: sigla ?? this.sigla,
        tipo: tipo,
        fecha: fecha,
        bytes: bytes,
        subido: subido ?? this.subido,
        favorito: favorito ?? this.favorito,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'ruta': ruta,
        'sigla': sigla,
        'tipo': tipo,
        'fecha': fecha.toIso8601String(),
        'bytes': bytes,
        'subido': subido,
        'favorito': favorito,
      };

  factory ArchivoGuardado.fromJson(Map<String, dynamic> j) => ArchivoGuardado(
        id: j['id'] as String,
        nombre: j['nombre'] as String,
        ruta: j['ruta'] as String,
        sigla: j['sigla'] as String,
        tipo: j['tipo'] as String,
        fecha: DateTime.parse(j['fecha'] as String),
        bytes: (j['bytes'] as num).toInt(),
        subido: (j['subido'] as bool?) ?? false,
        favorito: (j['favorito'] as bool?) ?? false,
      );
}

/// Guarda archivos en carpetas por curso dentro del almacenamiento de la app,
/// los clasifica automáticamente y los respalda en la nube si está configurada.
class FileService {
  FileService._();
  static final FileService i = FileService._();

  final ValueNotifier<List<ArchivoGuardado>> archivos = ValueNotifier([]);
  late Directory _raiz;
  bool _sincronizando = false;

  File get _indice => File('${_raiz.path}/indice.json');

  Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    _raiz = Directory('${docs.path}/CampusOS');
    if (!await _raiz.exists()) await _raiz.create(recursive: true);
    if (await _indice.exists()) {
      try {
        final data = jsonDecode(await _indice.readAsString()) as List;
        archivos.value = data
            .map((e) => ArchivoGuardado.fromJson(e as Map<String, dynamic>))
            .where((a) => File(a.ruta).existsSync())
            .toList();
      } catch (_) {
        archivos.value = [];
      }
    }
    sincronizar();
  }

  // ------------------------------------------------------------ consultas
  List<ArchivoGuardado> deCurso(String sigla) =>
      archivos.value.where((a) => a.sigla == sigla).toList();

  int contar(String sigla) => deCurso(sigla).length;
  int get pendientesNube => archivos.value.where((a) => !a.subido).length;
  int get enNube => archivos.value.where((a) => a.subido).length;

  // -------------------------------------------------------- clasificación
  /// 1) por palabras del nombre del archivo, 2) por la clase que hay en este
  /// momento según el horario, 3) "Sin clasificar".
  String clasificar(String nombre, {DateTime? ahora}) {
    final n = _norm(nombre);
    String? mejor;
    var top = 0;
    for (final c in Store.cursosActuales) {
      var s = 0;
      final nc = _norm(c.nombre);
      if (n.contains(nc)) s += 5;
      if (RegExp('(^| )${RegExp.escape(c.sigla.toLowerCase())}( |\$)').hasMatch(n)) {
        s += 4;
      }
      for (final p in nc.split(' ')) {
        if (p.length > 3 && n.contains(p)) s += 2;
      }
      if (s > top) {
        top = s;
        mejor = c.sigla;
      }
    }
    return mejor ?? _claseActual(ahora ?? DateTime.now()) ?? kSinClasificar;
  }

  String? _claseActual(DateTime t) {
    final min = t.hour * 60 + t.minute;
    for (final c in Store.clasesDelDia(t.weekday - 1)) {
      if (min >= c.ini - 10 && min < c.fn) return c.sigla;
    }
    return null;
  }

  // -------------------------------------------------------------- acciones
  Future<ArchivoGuardado> guardar(
    String origen, {
    String? nombreOriginal,
    bool esCaptura = false,
    String? sigla,
  }) async {
    final ahora = DateTime.now();
    var nombre = nombreOriginal ?? origen.split(Platform.pathSeparator).last;
    final ext = nombre.contains('.') ? nombre.split('.').last.toLowerCase() : '';
    if (esCaptura) {
      nombre = 'Foto_pizarra_${_fecha(ahora)}${ext.isEmpty ? '.jpg' : '.$ext'}';
    }
    final destinoSigla = sigla ?? clasificar(nombre, ahora: ahora);
    final destino = await _rutaLibre(destinoSigla, nombre);
    final copia = await File(origen).copy(destino);
    final a = ArchivoGuardado(
      id: ahora.microsecondsSinceEpoch.toString(),
      nombre: destino.split(Platform.pathSeparator).last,
      ruta: copia.path,
      sigla: destinoSigla,
      tipo: _tipo(ext.isEmpty ? 'jpg' : ext),
      fecha: ahora,
      bytes: await copia.length(),
    );
    archivos.value = [a, ...archivos.value];
    await _persistir();
    sincronizar();
    return a;
  }

  Future<void> mover(String id, String sigla) async {
    final lista = [...archivos.value];
    final i = lista.indexWhere((a) => a.id == id);
    if (i < 0) return;
    final a = lista[i];
    final nueva = await _rutaLibre(sigla, a.nombre);
    final f = File(a.ruta);
    try {
      await f.rename(nueva);
    } catch (_) {
      await f.copy(nueva);
      await f.delete();
    }
    lista[i] = a.copyWith(ruta: nueva, sigla: sigla, subido: false);
    archivos.value = lista;
    await _persistir();
    sincronizar();
  }

  /// Pasa todos los archivos de un curso a otro (p. ej. al borrar un curso).
  Future<void> reasignar(String de, String a) async {
    for (final f in deCurso(de)) {
      await mover(f.id, a);
    }
  }

  Future<void> alternarFavorito(String id) async {
    archivos.value = [
      for (final a in archivos.value)
        a.id == id ? a.copyWith(favorito: !a.favorito) : a
    ];
    await _persistir();
  }

  Future<void> eliminar(String id) async {
    final i = archivos.value.indexWhere((a) => a.id == id);
    if (i < 0) return;
    try {
      await File(archivos.value[i].ruta).delete();
    } catch (_) {}
    archivos.value = archivos.value.where((x) => x.id != id).toList();
    await _persistir();
  }

  Future<void> borrarTodo() async {
    for (final a in archivos.value) {
      try {
        await File(a.ruta).delete();
      } catch (_) {}
    }
    archivos.value = [];
    await _persistir();
  }

  /// Sube a la nube lo que aún no se respaldó. Devuelve cuántos subió.
  Future<int> sincronizar() async {
    if (!CloudBackup.configurado || _sincronizando) return 0;
    _sincronizando = true;
    var n = 0;
    try {
      final usuario = _seguro(Store.usuario.value?.correo ?? 'estudiante');
      for (final a in [...archivos.value]) {
        if (a.subido) continue;
        final remota =
            '$usuario/${_carpeta(a.sigla)}/${a.id}_${_seguro(a.nombre)}';
        final ok = await CloudBackup.subir(File(a.ruta), remota);
        if (ok) {
          final l = [...archivos.value];
          final j = l.indexWhere((x) => x.id == a.id);
          if (j >= 0) {
            l[j] = l[j].copyWith(subido: true);
            archivos.value = l;
            n++;
          }
        }
      }
      await _persistir();
    } finally {
      _sincronizando = false;
    }
    return n;
  }

  // ---------------------------------------------------------------- ayudas
  Future<void> _persistir() async {
    await _indice.writeAsString(
        jsonEncode(archivos.value.map((a) => a.toJson()).toList()));
  }

  String _carpeta(String sigla) {
    if (sigla == kSinClasificar) return 'Sin_clasificar';
    return _seguro(Store.nombreCurso(sigla));
  }

  Future<String> _rutaLibre(String sigla, String nombre) async {
    final dir = Directory('${_raiz.path}/${_carpeta(sigla)}');
    if (!await dir.exists()) await dir.create(recursive: true);
    var ruta = '${dir.path}/${_seguro(nombre)}';
    if (await File(ruta).exists()) {
      final p = ruta.lastIndexOf('.');
      final marca = DateTime.now().millisecondsSinceEpoch;
      ruta = p > dir.path.length
          ? '${ruta.substring(0, p)}_$marca${ruta.substring(p)}'
          : '${ruta}_$marca';
    }
    return ruta;
  }

  String _tipo(String ext) {
    if (['jpg', 'jpeg', 'png', 'heic', 'webp'].contains(ext)) return 'foto';
    if (ext == 'pdf') return 'pdf';
    if (['ppt', 'pptx'].contains(ext)) return 'ppt';
    if (['doc', 'docx', 'txt'].contains(ext)) return 'doc';
    if (['xls', 'xlsx', 'csv'].contains(ext)) return 'xls';
    if (['mp4', 'mov', 'mkv', 'avi', '3gp'].contains(ext)) return 'video';
    return 'otro';
  }

  String _fecha(DateTime d) =>
      '${d.year}${dos(d.month)}${dos(d.day)}_${dos(d.hour)}${dos(d.minute)}${dos(d.second)}';

  String _sinAcentos(String s) {
    const a = 'áéíóúüñÁÉÍÓÚÜÑ';
    const b = 'aeiouunAEIOUUN';
    var r = s;
    for (var i = 0; i < a.length; i++) {
      r = r.replaceAll(a[i], b[i]);
    }
    return r;
  }

  String _norm(String s) => _sinAcentos(s)
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();

  String _seguro(String s) =>
      _sinAcentos(s).replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
}
