import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/zona.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final reducido in [false, true]) {
    testWidgets('entrada de los títulos con movimiento reducido $reducido', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reducido);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
      final tarjeta = find.byKey(const Key('zona-reserva'));
      await _hasta(tester, tarjeta);
      final posicion = tester.getRect(tarjeta);
      final marca = find.text('NaturalMente');
      final pregunta = find.text('¿A qué jugamos?');
      final inicioMarca = tester.getCenter(marca);
      final inicioPregunta = tester.getCenter(pregunta);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getCenter(pregunta), inicioPregunta);
      if (reducido) {
        expect(tester.getCenter(marca), inicioMarca);
      } else {
        expect(tester.getCenter(marca).dy, lessThan(inicioMarca.dy));
      }
      await tester.pump(const Duration(milliseconds: 300));
      final rebote = tester.getCenter(pregunta);
      expect(tester.getRect(tarjeta), posicion);
      await tester.pump(const Duration(milliseconds: 300));
      final reposo = tester.getCenter(pregunta);
      if (reducido) {
        expect(reposo, inicioPregunta);
        expect(rebote, reposo);
      } else {
        expect(rebote.dy, lessThan(reposo.dy));
        expect(reposo.dy, lessThan(inicioPregunta.dy));
      }
      expect(tester.getRect(tarjeta), posicion);
    });
  }

  testWidgets('el libro viaja a la cabecera y vuelve a su botón', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    final boton = find.byKey(const Key('tarjeta-album-principal'));
    await _hasta(tester, boton);
    await tester.ensureVisible(boton);
    await tester.pumpAndSettle();
    final libro = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image == const AssetImage('assets/inicio/cromos.webp'),
    );
    final origen = tester.getCenter(libro);
    await tester.tap(boton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 190));
    final ida = tester.getCenter(libro);
    await tester.pumpAndSettle();
    final arriba = tester.getCenter(libro);
    expect(ida.dy, inExclusiveRange(arriba.dy, origen.dy));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getCenter(libro).dy, inExclusiveRange(arriba.dy, origen.dy));
    await tester.pumpAndSettle();
    expect(tester.getCenter(libro), origen);
  });

  for (final idioma in ['es', 'en']) {
    testWidgets('los tres mundos se abren sin desplazar ($idioma)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'idioma': idioma});
      await tester.binding.setSurfaceSize(const Size(360, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.view.resetPadding);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
      await _hasta(tester, find.byKey(const Key('zona-reserva')));

      for (final id in ['reserva', 'invernadero', 'cuerpo']) {
        final tarjeta = find.byKey(Key('zona-$id'));
        final rect = tester.getRect(tarjeta);
        expect(rect.top, greaterThanOrEqualTo(24));
        expect(rect.bottom, lessThanOrEqualTo(676));
        expect(tarjeta.hitTestable(), findsOneWidget);
        await tester.tap(tarjeta);
        await _esperar(tester);
        expect(tester.widget<ZonaPage>(find.byType(ZonaPage)).zona.id, id);
        await _atras(tester);
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final escala in [1.0, 1.6]) {
    testWidgets(
      'los juegos entran por filas solo en la primera visita (escala $escala)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
        final mundo = find.byKey(const Key('zona-reserva'));
        await _hasta(tester, mundo);
        await tester.tap(mundo);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));

        final contexto = tester.element(find.byType(ZonaPage));
        final juegos = Alcance.of(contexto).catalogo.actividadesDe('reserva');
        final entradas = <FadeTransition>[
          for (final juego in juegos)
            tester.widget<FadeTransition>(
              find.byKey(Key('entrada-juego-${juego.id}')),
            ),
        ];
        // El orden visual incluye los destacados de la reserva.
        entradas.sort((a, b) {
          final pa = tester.getTopLeft(find.byKey(a.key!));
          final pb = tester.getTopLeft(find.byKey(b.key!));
          return pa.dy == pb.dy
              ? pa.dx.compareTo(pb.dx)
              : pa.dy.compareTo(pb.dy);
        });
        await tester.pump(const Duration(milliseconds: 45));
        for (var i = 0; i < entradas.length; i++) {
          expect(entradas[i].opacity.value, inExclusiveRange(0, 1));
          for (final siguiente in entradas.skip(i + 1)) {
            expect(siguiente.opacity.value, 0);
          }
          await tester.pump(const Duration(milliseconds: 90));
        }
        await tester.pumpAndSettle();
        expect(entradas.map((e) => e.opacity.value), everyElement(1));
        await _tocar(tester, const Key('mundo-explorar'));
        await _tocar(tester, const Key('mundo-jugar'));
        final primera = find.byKey(const Key('entrada-juego-hogar'));
        expect(primera, findsNothing);
        await _atras(tester);
        await tester.tap(mundo);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byKey(const Key('juego-hogar')), findsOneWidget);
        expect(primera, findsNothing);
      },
    );
  }

  testWidgets(
    'con movimiento reducido todos los juegos se muestran al entrar',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
      final mundo = find.byKey(const Key('zona-reserva'));
      await _hasta(tester, mundo);
      await tester.tap(mundo);
      await tester.pump();
      expect(
        find.byKey(const Key('juego-hogar')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byKey(const Key('entrada-juego-hogar')), findsNothing);
      expect(find.byKey(const Key('entrada-juego-carrera')), findsNothing);
    },
  );

  testWidgets('se puede abrir un juego a los 180 ms de entrar al mundo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));

    for (final (mundo, juego) in [
      ('reserva', 'hogar'),
      ('invernadero', 'germinacion'),
      ('cuerpo', 'piezas'),
    ]) {
      await tester.tap(find.byKey(Key('zona-$mundo')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final tarjeta = find.byKey(Key('juego-$juego'));
      expect(tarjeta, findsOneWidget);
      expect(
        find.ancestor(
          of: tarjeta,
          matching: find.byWidgetPredicate(
            (widget) => widget is Opacity && widget.opacity < 1,
          ),
        ),
        findsNothing,
      );

      await tester.pump(const Duration(milliseconds: 164));
      final contexto = tester.element(find.byType(ZonaPage));
      expect(ModalRoute.of(contexto)!.animation!.isCompleted, isTrue);
      expect(tarjeta.hitTestable(), findsOneWidget);
      await tester.tap(tarjeta);
      await _esperar(tester);
      expect(find.byKey(const Key('nivel-facil')), findsOneWidget);
      await _atras(tester);
      await _atras(tester);
    }
  });

  testWidgets('la tarjeta se hunde y vuelve al cancelar el toque', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    final tarjeta = find.byKey(const Key('zona-reserva'));
    await _hasta(tester, tarjeta);
    final titulo = find.text('Animales');
    final reposo = tester.getTopLeft(titulo);

    final gesto = await tester.startGesture(tester.getCenter(tarjeta));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(titulo).dy, reposo.dy + 4);
    await gesto.cancel();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(titulo), reposo);
    expect(find.byType(ZonaPage), findsNothing);
  });

  testWidgets('se puede recorrer el inicio con texto grande', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 590));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 2;

    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    for (final id in [
      'zona-cuerpo',
      'abrir-expedicion-diaria',
      'tarjeta-album-principal',
      'abrir-armario-natu',
      'selector-idioma',
    ]) {
      final acceso = find.byKey(Key(id));
      await tester.ensureVisible(acceso);
      await tester.pump();
      expect(acceso.hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('el reto de hoy y el armario muestran el progreso guardado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    final mundo = find.byKey(const Key('zona-cuerpo'));
    await _hasta(tester, mundo);
    final progreso = Alcance.of(tester.element(mundo)).progreso;
    expect(find.text('Completado por hoy'), findsNothing);
    expect(find.byTooltip('Racha: 0 días'), findsOneWidget);
    await _tocar(tester, const Key('abrir-racha-inicio'));
    expect(find.byKey(const Key('dificultad-reto-facil')), findsOneWidget);
    await _atras(tester);

    await tester.runAsync(progreso.completarExpedicionDiaria);
    await tester.pump();
    expect(find.text('Completado por hoy'), findsOneWidget);
    expect(find.byTooltip('Racha: 1 día'), findsOneWidget);
    await _tocar(tester, const Key('abrir-expedicion-diaria'));
    expect(find.byKey(const Key('expedicion-completada')), findsOneWidget);
    expect(find.byKey(const Key('dificultad-reto-facil')), findsNothing);
    await _atras(tester);

    await _tocar(tester, const Key('abrir-armario-natu'));
    expect(find.byKey(const Key('cerrar-armario-natu')), findsOneWidget);
    await _atras(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el botón del curso cambia el mismo curso que los ajustes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    final mundo = find.byKey(const Key('zona-cuerpo'));
    await _hasta(tester, mundo);
    final progreso = Alcance.of(tester.element(mundo)).progreso;
    final boton = find.byKey(const Key('abrir-curso-inicio'));
    expect(find.byTooltip('Elige tu curso'), findsOneWidget);
    expect(
      find.descendant(of: boton, matching: find.text('?')),
      findsOneWidget,
    );

    await _tocar(tester, const Key('abrir-curso-inicio'));
    expect(find.byKey(const Key('hoja-curso')), findsOneWidget);
    await _tocar(tester, const Key('curso-3'));
    await tester.pumpAndSettle();
    expect(progreso.curso, 3);
    expect(find.byKey(const Key('hoja-curso')), findsNothing);
    expect(
      find.descendant(of: boton, matching: find.text('3º')),
      findsOneWidget,
    );

    await _tocar(tester, const Key('selector-idioma'));
    final enAjustes = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byKey(const Key('curso-3')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(enAjustes.properties.selected, isTrue);
    await _tocar(tester, const Key('curso-5'));
    await tester.pumpAndSettle();
    expect(progreso.curso, 5);
    await _tocar(tester, const Key('cerrar-ajustes'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: boton, matching: find.text('5º')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('se puede fallar, seguir y no quedarse atascado', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));

    await _tocar(tester, const Key('zona-reserva'));
    await _tocar(tester, const Key('juego-hogar'));
    await _tocar(tester, const Key('nivel-facil'));

    await _tocar(tester, const Key('sitio-polo'));
    expect(find.textContaining('frío'), findsOneWidget);

    await _tocar(tester, const Key('sitio-polo'));
    expect(find.textContaining('poca agua'), findsOneWidget);

    await _tocar(tester, const Key('sitio-desierto'));
    expect(find.text('Siguiente', skipOffstage: false), findsNothing);
    expect(find.textContaining('Reto 2 de '), findsOneWidget);

    await _atras(tester);
    await _atras(tester);
    await _tocar(tester, const Key('tarjeta-album-principal'));
    expect(find.textContaining('Cromos conseguidos: 1 de '), findsOneWidget);
    await _atras(tester);

    await _tocar(tester, const Key('zona-invernadero'));
    await _tocar(tester, const Key('juego-germinacion'));
    await _tocar(tester, const Key('nivel-facil'));
    // La judía seca se lleva a un sitio; al sol no se ablanda.
    await _tocar(tester, const Key('sitio-sol'));
    expect(find.textContaining('sigue igual de dura'), findsOneWidget);
    await _tocar(tester, const Key('sitio-agua'));
    // Pelar y abrir no se evalúan: se hacen con el dedo.
    await _tocar(tester, const Key('semilla-pelar'));
    await _tocar(tester, const Key('semilla-pelar'));
    await _tocar(tester, const Key('semilla-pelar'));
    expect(find.byKey(const Key('semilla-abrir')), findsOneWidget);
    await _tocar(tester, const Key('semilla-cambiar-nivel'));
    expect(find.byKey(const Key('nivel-medio')), findsOneWidget);

    await _atras(tester);
    await _atras(tester);

    await _tocar(tester, const Key('zona-cuerpo'));
    await _tocar(tester, const Key('juego-vida'));
    await _tocar(tester, const Key('nivel-facil'));

    // Una etapa fuera de sitio da la pista y se puede seguir.
    await _tocar(tester, const Key('paso-nace'));
    expect(
      find.textContaining('solo se ve con un microscopio'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('paso-nace'), skipOffstage: false),
      findsOneWidget,
    );

    await _tocar(tester, const Key('paso-celulas'));
    expect(find.text('Al principio'), findsOneWidget);
    await _tocar(tester, const Key('paso-utero'));
    await _tocar(tester, const Key('paso-nace'));
    await _tocar(tester, const Key('paso-cuidados'));
    // Con la línea completa, pasa solo al reto siguiente.
    expect(find.textContaining('Reto 2 de'), findsOneWidget);
  });

  testWidgets(
    'la dificultad se elige antes de empezar y se puede cambiar de nivel',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
      await _hasta(tester, find.byKey(const Key('zona-reserva')));

      await _tocar(tester, const Key('tarjeta-album-principal'));
      expect(find.byKey(const Key('album-reserva')), findsOneWidget);
      expect(find.byKey(const Key('album-invernadero')), findsOneWidget);
      expect(find.byKey(const Key('album-cuerpo')), findsOneWidget);
      await _atras(tester);

      await _tocar(tester, const Key('zona-reserva'));
      await _tocar(tester, const Key('juego-hogar'));

      expect(find.byKey(const Key('nivel-facil')), findsOneWidget);
      expect(find.byKey(const Key('nivel-medio')), findsOneWidget);
      expect(find.byKey(const Key('nivel-dificil')), findsOneWidget);
      expect(find.byKey(const Key('sitio-desierto')), findsNothing);

      await _tocar(tester, const Key('nivel-facil'));

      await _tocar(tester, const Key('sitio-desierto'));
      expect(find.text('Siguiente', skipOffstage: false), findsNothing);
      expect(find.textContaining('Reto 2 de '), findsOneWidget);

      await _tocar(tester, const Key('cambiar-nivel'));
      expect(find.byKey(const Key('nivel-medio')), findsOneWidget);

      await _tocar(tester, const Key('nivel-medio'));
      expect(
        find.byKey(const Key('sitio-selva'), skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('sitio-rio'), skipOffstage: false),
        findsOneWidget,
      );

      await _tocar(tester, const Key('sitio-desierto'));
      expect(
        find.byKey(
          const Key('pregunta-adaptacion-escorpion-desierto'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      // La curiosidad ya no sale en el juego: se lee en el álbum.
      expect(
        find.byKey(
          const Key('curiosidad-escorpion-desierto'),
          skipOffstage: false,
        ),
        findsNothing,
      );

      await _tocar(
        tester,
        const Key('adaptacion-escorpion-desierto-caparazon'),
      );
      expect(find.text('Siguiente', skipOffstage: false), findsNothing);
      expect(find.textContaining('Reto 2 de '), findsOneWidget);
    },
  );
}

Future<void> _tocar(WidgetTester tester, Key key) async {
  final finder = find.byKey(key, skipOffstage: false);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _esperar(tester);
}

Future<void> _esperar(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  // El recorrido espera la confirmación y su transición, sin asumir que
  // la siguiente pregunta aparece debajo de un check todavía abierto.
  if (find.byType(AnimacionAcierto).evaluate().isNotEmpty) {
    await tester.pumpAndSettle();
  }
}

Future<void> _hasta(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('No apareció el mapa.');
}

Future<void> _atras(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await _esperar(tester);
}
