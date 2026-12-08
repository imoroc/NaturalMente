import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abre los mundos y el principio de cada nivel en un móvil de 320 px, en
/// español y en inglés, y comprueba que nada se sale de la pantalla.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  Future<List<String>> recorrer(
    WidgetTester tester,
    String idioma,
    List<Key> toques, {
    bool comprobarMuestra = false,
  }) async {
    final errores = <String>[];
    final anterior = FlutterError.onError;
    FlutterError.onError = (d) => errores.add(d.exceptionAsString());
    addTearDown(() => FlutterError.onError = anterior);
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'idioma': idioma,
    });
    await tester.pumpWidget(
      const NaturalmenteApp(conBienvenida: false, usarNube: false),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    for (final clave in toques) {
      final destino = find.byKey(clave);
      expect(destino, findsOneWidget, reason: '$clave');
      if (comprobarMuestra && clave == toques.last) {
        expect(
          find.descendant(
            of: destino,
            matching: find.byType(MuestraNivelLugar),
          ),
          findsWidgets,
        );
      }
      await tester.ensureVisible(destino);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(destino, warnIfMissed: false);
      // Sin pumpAndSettle: algunos juegos tienen animaciones sin fin.
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
    }
    FlutterError.onError = anterior;
    return errores;
  }

  for (final idioma in ['es', 'en']) {
    for (final zona in catalogo.zonas) {
      testWidgets('${zona.id}: jugar y explorar ($idioma)', (tester) async {
        final errores = await recorrer(tester, idioma, [
          Key('zona-${zona.id}'),
          const Key('mundo-explorar'),
        ]);
        expect(errores, isEmpty);
      });
    }

    for (final actividad in catalogo.actividades) {
      for (final nivel in ['facil', 'medio', 'dificil']) {
        testWidgets('${actividad.id} $nivel ($idioma)', (tester) async {
          final errores = await recorrer(
            tester,
            idioma,
            [
              Key('zona-${actividad.zona}'),
              Key('juego-${actividad.id}'),
              Key('nivel-$nivel'),
            ],
            comprobarMuestra: const [
              'lugar',
              'orden',
              'herbario',
            ].contains(actividad.tipo),
          );
          expect(errores, isEmpty);
        });
      }
    }
  }
}
