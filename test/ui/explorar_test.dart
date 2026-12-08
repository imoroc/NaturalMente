import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/ui/explorar/lugares_explorar.dart';
import 'package:naturalmente/ui/explorar/paisaje_explorar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  test('los cromos de cada juego van de Fácil a Difícil', () {
    // El paisaje enseña el último cromo conseguido como el más avanzado y la
    // silueta del primero: el orden del catálogo tiene que ser el de los
    // niveles.
    final cursos = <String, List<String>>{};
    for (final f in catalogo.fichas) {
      (cursos[f.juego] ??= []).add(f.curso);
    }
    for (final MapEntry(key: juego, value: lista) in cursos.entries) {
      expect(lista, [...lista]..sort(), reason: juego);
    }
  });

  group('sitios del paisaje', () {
    for (final zona in catalogo.zonas) {
      test('todos los juegos de ${zona.id} con cromos tienen sitio', () {
        final fichas = catalogo.fichas.where((f) => f.zona == zona.id).toList();
        final (:habitantes, :sinSitio) = resolverHabitantes(
          zonaId: zona.id,
          actividades: catalogo.actividadesDe(zona.id),
          fichasZona: fichas,
          conseguida: (_) => false,
        );
        expect(sinSitio.map((h) => h.actividad.id), isEmpty);
        expect(
          habitantes.length,
          lugaresExplorar[zona.id]!.length,
          reason: 'cada sitio apunta a un juego o cromo que existe en el mundo',
        );
        final juegos = habitantes.map((h) => h.actividad.id).toSet();
        final conCromos = catalogo
            .actividadesDe(zona.id)
            .where((a) => fichas.any((f) => f.juego == a.titulo))
            .map((a) => a.id)
            .toSet();
        expect(juegos, conCromos);
      });

      test('los sitios de ${zona.id} no se pisan', () {
        // El paisaje más pequeño: 260 px de alto en un móvil estrecho.
        const ancho = 330.0;
        final alto = zona.id == 'cuerpo' ? 323.0 : 264.0;
        const lado = 38.0;
        final lugares = lugaresExplorar[zona.id]!;
        for (final l in lugares) {
          expect(l.x, inInclusiveRange(.05, .95), reason: l.lugar);
          expect(l.y, inInclusiveRange(.05, .95), reason: l.lugar);
        }
        for (var i = 0; i < lugares.length; i++) {
          for (var j = i + 1; j < lugares.length; j++) {
            final a = lugares[i], b = lugares[j];
            final distancia = math.sqrt(
              math.pow((a.x - b.x) * ancho, 2) +
                  math.pow((a.y - b.y) * alto, 2),
            );
            expect(
              distancia,
              greaterThan(lado),
              reason: '${a.juego ?? a.cromo} y ${b.juego ?? b.cromo}',
            );
          }
        }
      });
    }
  });

  Future<void> abrirExplorar(
    WidgetTester tester,
    String zona, {
    List<String> hechos = const [],
    String idioma = 'es',
    Size tamano = const Size(420, 1400),
  }) async {
    await tester.binding.setSurfaceSize(tamano);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'idioma': idioma,
      'hechos': hechos,
    });
    await tester.pumpWidget(
      const NaturalmenteApp(conBienvenida: false, usarNube: false),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(Key('zona-$zona')).evaluate().isNotEmpty) break;
    }
    await tester.ensureVisible(find.byKey(Key('zona-$zona')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('zona-$zona')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mundo-explorar')));
    await tester.pumpAndSettle();
    final fondo = AssetImage('assets/ilustraciones/explorar/$zona.webp');
    final contexto = tester.element(find.byKey(Key('explorar-$zona')));
    await tester.runAsync(() => precacheImage(fondo, contexto));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == fondo.assetName,
      ),
      findsOneWidget,
    );
  }

  Future<void> tocar(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('un cromo conseguido se ve y lleva a su juego', (tester) async {
    await abrirExplorar(tester, 'reserva', hechos: ['ficha/pico-garra']);
    expect(find.byKey(const Key('explorar-reserva')), findsOneWidget);
    expect(find.text('1/34 cromos'), findsOneWidget);

    await tocar(tester, find.byKey(const Key('habitante-dieta')));
    final detalle = find.byKey(const Key('detalle-habitante'));
    expect(detalle, findsOneWidget);
    expect(
      find.descendant(of: detalle, matching: find.text('Picos, dientes y garras')),
      findsOneWidget,
    );
    // Los demás cromos del juego se pueden mirar: el que falta da la pista.
    await tocar(tester, find.byKey(const Key('explorar-cromo-herbivoro')));
    expect(
      find.descendant(of: detalle, matching: find.text('¿Quién será?')),
      findsOneWidget,
    );

    await tocar(tester, find.byKey(const Key('explorar-jugar')));
    expect(find.byKey(const Key('explorar-reserva')).hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final zona in ['reserva', 'invernadero', 'cuerpo']) {
    testWidgets('$zona con todo descubierto no desborda', (tester) async {
      await abrirExplorar(
        tester,
        zona,
        hechos: [for (final f in catalogo.fichas) 'ficha/${f.id}'],
      );
      final lugares = lugaresExplorar[zona]!;
      for (final l in lugares) {
        expect(find.byKey(Key('habitante-${l.juego ?? l.cromo}')), findsOneWidget);
      }
      await tocar(tester, find.byKey(Key('habitante-${lugares.first.juego ?? lugares.first.cromo}')));
      expect(find.byKey(const Key('detalle-habitante')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final idioma in ['es', 'en']) {
    testWidgets('en un móvil estrecho no desborda ($idioma)', (tester) async {
      for (final zona in ['reserva', 'invernadero', 'cuerpo']) {
        await tester.pumpWidget(const SizedBox());
        await abrirExplorar(
          tester,
          zona,
          idioma: idioma,
          tamano: const Size(360, 1200),
        );
        expect(find.byKey(Key('explorar-$zona')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: zona);
      }
    });
  }

  testWidgets('en inglés el paisaje está traducido', (tester) async {
    await abrirExplorar(tester, 'cuerpo', idioma: 'en');
    expect(find.text('Inside the body'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('habitante-corazon')));
    expect(find.text('Who could it be?'), findsOneWidget);
    expect(find.textContaining('Chest ·'), findsOneWidget);
  });
}
