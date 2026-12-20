import 'package:flutter/material.dart';
import '../data.dart';
import '../services/file_service.dart';
import '../theme.dart';

class AsistenteScreen extends StatefulWidget {
  const AsistenteScreen({super.key});

  @override
  State<AsistenteScreen> createState() => _AsistenteScreenState();
}

class _Msg {
  final bool mio;
  final String texto;
  const _Msg(this.mio, this.texto);
}

class _AsistenteScreenState extends State<AsistenteScreen> {
  static const _sugerencias = [
    '¿Cuándo es mi próxima clase?',
    '¿Qué tareas tengo pendientes?',
    '¿Qué clases tengo hoy?',
    '¿Cuántos archivos tengo?',
    '¿Cómo llego al laboratorio?',
  ];
  static const _saludo =
      'Hola, soy tu asistente académico. Pregúntame por tus clases, tareas, archivos o ubicaciones del campus.';

  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [const _Msg(false, _saludo)];

  String _norm(String s) {
    const a = 'áéíóúüñ';
    const b = 'aeiouun';
    var r = s.toLowerCase();
    for (var i = 0; i < a.length; i++) {
      r = r.replaceAll(a[i], b[i]);
    }
    return r;
  }

  String _responder(String q) {
    final s = _norm(q);

    if (s.contains('proxima') || (s.contains('cuando') && s.contains('clase'))) {
      final p = Store.proximaClase();
      if (p == null) return 'No tienes clases registradas. Agrégalas en Horario.';
      return 'Tu próxima clase es ${Store.nombreCurso(p.clase.sigla)}: '
          '${p.cuando.toLowerCase()} de ${p.clase.inicio} a ${p.clase.fin} en ${p.clase.aula}.';
    }
    if (s.contains('hoy') && s.contains('clase') || s.contains('horario')) {
      final hoy = Store.clasesDelDia(DateTime.now().weekday - 1);
      if (hoy.isEmpty) return 'Hoy no tienes clases. 🎉';
      return 'Hoy tienes:\n${hoy.map((c) => '• ${c.hora} ${Store.nombreCurso(c.sigla)} (${c.aula})').join('\n')}';
    }
    if (s.contains('tarea') || s.contains('pendiente')) {
      final p = Store.tareas.value.where((t) => !t.hecha).toList();
      if (p.isEmpty) return '¡No tienes tareas pendientes!';
      final urg = p.where((t) => t.urgente).length;
      final top = p.take(3).map((t) => '• ${t.titulo} (${Store.nombreCurso(t.sigla)}) · ${t.venceTexto}').join('\n');
      return 'Tienes ${p.length} tarea(s) pendiente(s)${urg > 0 ? ', $urg urgente(s)' : ''}:\n$top';
    }
    if (s.contains('archivo') || s.contains('foto') || s.contains('material')) {
      final t = FileService.i.archivos.value;
      if (t.isEmpty) {
        return 'Aún no has guardado archivos. Entra a Archivos desde el botón + y sube una foto o un PDF.';
      }
      final porCurso = <String, int>{};
      for (final a in t) {
        porCurso[a.sigla] = (porCurso[a.sigla] ?? 0) + 1;
      }
      final det = porCurso.entries
          .map((e) => '• ${Store.nombreCurso(e.key)}: ${e.value}')
          .join('\n');
      return 'Tienes ${t.length} archivos organizados por curso:\n$det';
    }
    if (s.contains('curso') || s.contains('credito')) {
      final c = Store.cursosActuales;
      if (c.isEmpty) return 'No tienes cursos actuales registrados.';
      final cred = c.fold<int>(0, (a, x) => a + x.creditos);
      return 'Llevas ${c.length} cursos (${cred} créditos): ${c.map((x) => x.nombre).join(', ')}.';
    }
    // ubicaciones: busca un lugar por nombre o por palabra clave
    Lugar? lugar;
    for (final l in Store.lugares.values.expand((x) => x)) {
      if (s.contains(_norm(l.nombre))) lugar = l;
    }
    lugar ??= () {
      if (s.contains('laboratorio')) return Store.lugares['Laboratorios']!.first;
      if (s.contains('pabellon')) return Store.lugares['Pabellones']!.first;
      if (s.contains('aula')) return Store.lugares['Aulas']!.first;
      return null;
    }();
    if (lugar != null || s.contains('llego') || s.contains('donde')) {
      if (lugar == null) {
        return 'Dime qué lugar buscas (por ejemplo "Aula 203" o "laboratorio") o mira la pestaña Campus.';
      }
      return '${lugar.nombre} (${lugar.detalle}) está a unos ${lugar.minutos} minutos a pie desde la entrada. '
          'En la pestaña Campus puedes abrir la ruta en el mapa.';
    }
    return 'Aún estoy aprendiendo. Prueba preguntando por tus clases, tareas, cursos, archivos o ubicaciones del campus.';
  }

  void _enviar(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return;
    setState(() {
      _msgs.add(_Msg(true, t));
      _msgs.add(_Msg(false, _responder(t)));
    });
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente Académico'),
        actions: [
          IconButton(
            tooltip: 'Limpiar chat',
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: () => setState(() {
              _msgs
                ..clear()
                ..add(const _Msg(false, _saludo));
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              children: [
                for (final m in _msgs)
                  Align(
                    alignment:
                        m.mio ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78),
                      decoration: BoxDecoration(
                        color: m.mio ? AppColors.navy : const Color(0xFFE7EEF6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m.texto,
                          style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: m.mio ? Colors.white : AppColors.ink)),
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _sugerencias)
                      ActionChip(
                        label: Text(s,
                            style: const TextStyle(
                                color: AppColors.blue,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.blue),
                        shape: const StadiumBorder(),
                        onPressed: () => _enviar(s),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _enviar,
                      decoration: InputDecoration(
                        hintText: 'Escribe tu pregunta...',
                        hintStyle: const TextStyle(
                            fontSize: 13.5, color: Color(0xFF94A3B8)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(color: AppColors.line)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: const BorderSide(color: AppColors.line)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.teal,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 22),
                      onPressed: () => _enviar(_ctrl.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
