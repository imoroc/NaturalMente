import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/dibujos_porte.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  Future<void> abrir(WidgetTester tester, String actividadId) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
    final progreso = await Progreso.abrir();
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(await SharedPreferences.getInstance(), const {}),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(Brightness.light),
            home: JuegoPage(
              actividad: catalogo.actividades.firstWhere(
                (a) => a.id == actividadId,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String clave) async {
    final finder = find.byKey(Key(clave), skipOffstage: false);
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Lo que se pinta dentro de la hoja de la curiosidad.
  Iterable<CustomPainter?> pintoresCuriosidad() => find
      .descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(CustomPaint),
      )
      .evaluate()
      .map((e) => (e.widget as CustomPaint).painter);

  // Niveles con pregunta después de colocar: el botón se queda a la vista.
  for (final (actividad, nivel, previo, sitio, reto, esperado) in [
    (
      'huerta',
      'dificil',
      'planta-trigo',
      'huerta-semilla',
      'trigo',
      PintorAlimentoHuerto,
    ),
    ('plantas', 'facil', null, 'arbol', 'pino', PintorPortePlanta),
  ]) {
    testWidgets('la curiosidad de $reto enseña su dibujo, no un animal', (
      tester,
    ) async {
      await abrir(tester, actividad);
      await tocar(tester, 'nivel-$nivel');
      await tester.pumpAndSettle();
      if (previo != null) await tocar(tester, previo);
      await tocar(tester, 'sitio-$sitio');
      // Termina la animación del acierto.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      await tocar(tester, 'curiosidad-$reto');
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('CUADERNO DE NATU'), findsOneWidget);
      final pintores = pintoresCuriosidad();
      expect(pintores.any((p) => p.runtimeType == esperado), isTrue);
      expect(pintores.whereType<PintorAnimalDetallado>(), isEmpty);
    });
  }
}
