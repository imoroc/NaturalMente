import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

const _respaldo = ColoredBox(
  key: ValueKey('respaldo'),
  color: Color(0xFF00FF00),
  child: SizedBox(width: 120, height: 120),
);

Widget _caja(String id) => Center(
  child: SizedBox.square(
    dimension: 120,
    child: IlustracionEstatica(grupo: 'retos', id: id, respaldo: _respaldo),
  ),
);

/// Si el respaldo está dentro de un `Opacity` a 0, ocupa sitio pero no se ve.
bool _respaldoVisible(WidgetTester tester) {
  final respaldo = find.byKey(const ValueKey('respaldo'));
  if (respaldo.evaluate().isEmpty) return false;
  final opacidades = tester.widgetList<Opacity>(
    find.ancestor(of: respaldo, matching: find.byType(Opacity)),
  );
  return opacidades.every((o) => o.opacity > 0);
}

void main() {
  testWidgets('sin WebP se ve el dibujo de respaldo', (tester) async {
    await tester.runAsync(IlustracionEstatica.precargar);
    await tester.pumpWidget(_caja('no-existe'));
    expect(_respaldoVisible(tester), isTrue);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('con WebP nunca se enseña el respaldo mientras carga', (
    tester,
  ) async {
    await tester.runAsync(IlustracionEstatica.precargar);
    await tester.pumpWidget(_caja('abeja-colmena'));
    // Ya se sabe que hay WebP: no se pinta el dibujo en código, solo se
    // reserva su sitio hasta que la imagen esté lista.
    expect(find.byType(Image), findsOneWidget);
    expect(_respaldoVisible(tester), isFalse);
    expect(
      tester.getSize(find.byType(IlustracionEstatica)),
      const Size(120, 120),
    );
  });
}
