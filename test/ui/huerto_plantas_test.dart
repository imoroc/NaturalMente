import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/huerto_plantas.dart';
import 'package:naturalmente/ui/tema.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final huerta = catalogo.actividades.firstWhere((a) => a.id == 'huerta');

  test('cada planta del juego se sabe dibujar y la parte buena se puede '
      'tocar', () {
    for (final nivel in huerta.nivelesLugar) {
      for (final reto in nivel.retos) {
        expect(plantasHuerto, contains(reto.id), reason: reto.id);
        final buena = parteHuertoDeId(reto.respuesta);
        expect(buena, isNotNull, reason: reto.respuesta);
        final anclas = anclasPlantaHuerto(reto.id);
        expect(anclas.keys, contains(buena), reason: reto.id);
        // El punto de cada parte cae de verdad en esa parte.
        for (final MapEntry(key: parte, value: punto) in anclas.entries) {
          expect(parteHuertoEn(reto.id, punto), parte, reason: reto.id);
        }
      }
    }
  });

  test('cada nivel pregunta por partes distintas, no siempre las mismas', () {
    for (final nivel in huerta.nivelesLugar) {
      final respuestas = {for (final r in nivel.retos) r.respuesta};
      expect(respuestas.length, greaterThanOrEqualTo(5), reason: nivel.id);
    }
    final plantas = [
      for (final n in huerta.nivelesLugar) ...n.retos.map((r) => r.id),
    ];
    expect(plantas.toSet().length, plantas.length);
  });

  test('las plantas para elegir incluyen la buena y no se repiten', () {
    final retos = huerta.nivelesLugar.last.retos;
    for (final r in retos) {
      final tres = plantasParaElegir(retos, r.id);
      expect(tres, hasLength(3));
      expect(tres, contains(r.id));
      expect(tres.toSet(), hasLength(3));
    }
  });

  Future<List<(String, String)>> abrir(
    WidgetTester tester,
    NivelLugar nivel,
  ) async {
    final asignados = <(String, String)>[];
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: TemaNatural.crear(Brightness.light),
        home: Scaffold(
          body: HuertoPlantas(
            nivel: nivel.id,
            opciones: nivel.opciones,
            retos: nivel.retos,
            respuestas: const {},
            seleccionado: nivel.retos.first.id,
            lugarAcertado: false,
            alSeleccionar: (_) {},
            alAsignar: (r, s) => asignados.add((r, s)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return asignados;
  }

  test('lo que se cosecha es de la parte que se pregunta', () {
    for (final nivel in huerta.nivelesLugar) {
      for (final reto in nivel.retos) {
        final buena = formasPlantaHuerto(
          reto.id,
        )[parteHuertoDeId(reto.respuesta)!]!;
        final cosecha = formaCosechaHuerto(reto.id);
        expect(cosecha.getBounds().isEmpty, isFalse, reason: reto.id);
        // Todos los puntos de la cosecha caen dentro de la parte buena.
        final caja = cosecha.getBounds();
        for (var i = 0; i <= 20; i++) {
          for (var j = 0; j <= 20; j++) {
            final p = Offset(
              caja.left + caja.width * i / 20,
              caja.top + caja.height * j / 20,
            );
            if (cosecha.contains(p)) {
              expect(buena.contains(p), isTrue, reason: '${reto.id} $p');
            }
          }
        }
      }
    }
  });

  testWidgets('Fácil: el nombre se arrastra hasta la planta o se toca', (
    tester,
  ) async {
    final nivel = huerta.nivelesLugar.first;
    final asignados = await abrir(tester, nivel);
    final reto = nivel.retos.first;
    final gesto = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('sitio-huerta-hoja'))),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(
      tester.getCenter(find.byKey(Key('planta-huerto-${reto.id}'))),
    );
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(asignados, [(reto.id, 'huerta-hoja')]);
    await tester.tap(find.byKey(Key('sitio-${reto.respuesta}')));
    expect(asignados.last, (reto.id, reto.respuesta));
  });

  testWidgets('Medio: hasta abrir el alimento no se puede contestar', (
    tester,
  ) async {
    final nivel = huerta.nivelesLugar[1];
    final asignados = await abrir(tester, nivel);
    final reto = nivel.retos.first;
    await tester.tap(find.byKey(Key('sitio-${reto.respuesta}')));
    await tester.pumpAndSettle();
    expect(asignados, isEmpty);
    expect(
      find.text('Primero ábrelo y mira cómo es por dentro.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('abrir-alimento')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('por-dentro')), findsOneWidget);
    await tester.tap(find.byKey(Key('sitio-${reto.respuesta}')));
    expect(asignados, [(reto.id, reto.respuesta)]);
  });

  testWidgets('Difícil: hasta encontrar la planta no se puede tocar la '
      'parte', (tester) async {
    final nivel = huerta.nivelesLugar.last;
    final asignados = await abrir(tester, nivel);
    final reto = nivel.retos.first;
    expect(find.byKey(Key('sitio-${reto.respuesta}')), findsNothing);
    final otra = plantasParaElegir(
      nivel.retos,
      reto.id,
    ).firstWhere((p) => p != reto.id);
    await tester.tap(find.byKey(Key('planta-$otra')));
    await tester.pumpAndSettle();
    expect(find.text('Con esa planta no se hace. Piensa en otra.'), findsOne);
    expect(find.byKey(Key('sitio-${reto.respuesta}')), findsNothing);
    await tester.tap(find.byKey(Key('planta-${reto.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('sitio-${reto.respuesta}')));
    expect(asignados, [(reto.id, reto.respuesta)]);
  });
}
