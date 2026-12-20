import 'package:campusos/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tarea sin fecha', () {
    final t = Tarea(id: '1', titulo: 'Prueba', sigla: 'PW');
    expect(t.venceTexto, 'Sin fecha');
    expect(t.urgente, false);
  });

  test('tarea que vence hoy es urgente', () {
    final n = DateTime.now();
    final t = Tarea(
        id: '2',
        titulo: 'Hoy',
        sigla: 'PW',
        vence: DateTime(n.year, n.month, n.day, 23, 59));
    expect(t.urgente, true);
  });
}
