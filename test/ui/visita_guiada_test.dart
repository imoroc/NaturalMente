import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/ui/aula/aula_page.dart';
import 'package:naturalmente/ui/cromos_zona.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/visita_guiada.dart';
import 'package:naturalmente/ui/zona.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'musica': false,
      'perfil/bienvenida-vista': true,
      'perfil/curso': 3,
    }),
  );

  Future<void> abrirVisita(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    await _tocar(tester, find.byKey(const Key('selector-idioma')));
    await _tocar(tester, find.byKey(const Key('repetir-visita')));
    expect(find.byKey(const Key('panel-ajustes')), findsNothing);
    expect(find.text('¡Te enseño la app!'), findsOneWidget);
  }

  String tituloActual(WidgetTester tester) {
    final bocadillo = find.byKey(const Key('visita-bocadillo'));
    return tester
        .widgetList<Texto>(
          find.descendant(of: bocadillo, matching: find.byType(Texto)),
        )
        .first
        .data;
  }

  Future<void> avanzarHasta(WidgetTester tester, String titulo) async {
    for (var i = 0; i < pasosVisita.length; i++) {
      if (tituloActual(tester) == titulo) return;
      await _tocar(tester, find.byKey(const Key('visita-siguiente')));
    }
    fail('La visita no llegó a «$titulo».');
  }

  testWidgets('la visita recorre el mapa, un mundo, un juego y el álbum', (
    tester,
  ) async {
    await abrirVisita(tester);
    final vistos = <String>[];
    for (var i = 0; i < pasosVisita.length + 2; i++) {
      if (find.byKey(const Key('visita-bocadillo')).evaluate().isEmpty) break;
      final titulo = tituloActual(tester);
      vistos.add(titulo);
      switch (titulo) {
        case 'Tu curso':
          expect(find.byKey(const Key('abrir-curso-inicio')), findsOneWidget);
        case 'Jugar y Explorar' || 'Los juegos' || 'Las estrellas':
          expect(find.byType(ZonaPage), findsOneWidget);
        case 'Elige el nivel':
          expect(find.byKey(const Key('recomendado-medio')), findsOneWidget);
        case 'La Enciclopedia':
          expect(find.byType(AlbumPage), findsOneWidget);
          expect(find.byType(ZonaPage), findsNothing);
        case 'Reto de hoy':
          // Al volver del juego, se cierran el juego y el mundo.
          expect(find.byType(ZonaPage), findsNothing);
      }
      await _tocar(tester, find.byKey(const Key('visita-siguiente')));
    }

    expect(vistos, [for (final paso in pasosVisita) paso.titulo]);
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);
    expect(find.byType(ZonaPage), findsNothing);
    expect(find.byType(AlbumPage), findsNothing);
    expect(find.byKey(const Key('zona-reserva')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('durante la visita no se puede tocar la app', (tester) async {
    await abrirVisita(tester);
    await avanzarHasta(tester, 'Aula');
    final aula = find.byKey(const Key('abrir-aula'));
    await tester.tapAt(tester.getCenter(aula));
    await _esperar(tester);
    expect(find.byType(AulaPage), findsNothing);
    expect(tituloActual(tester), 'Aula');
  });

  testWidgets('atrás vuelve al paso anterior y a su pantalla', (tester) async {
    await abrirVisita(tester);
    await avanzarHasta(tester, 'Elige el nivel');
    expect(find.byKey(const Key('recomendado-medio')), findsOneWidget);

    await _tocar(tester, find.byKey(const Key('visita-atras')));
    expect(tituloActual(tester), 'Las estrellas');
    expect(find.byKey(const Key('recomendado-medio')), findsNothing);
    expect(find.byType(ZonaPage), findsOneWidget);
  });

  testWidgets('saltar a mitad de la visita vuelve al mapa', (tester) async {
    await abrirVisita(tester);
    await avanzarHasta(tester, 'Elige el nivel');
    await _tocar(tester, find.byKey(const Key('visita-saltar')));
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);
    expect(find.byType(ZonaPage), findsNothing);
    expect(find.byKey(const Key('recomendado-medio')), findsNothing);
    expect(find.byKey(const Key('zona-reserva')), findsOneWidget);

    // Después se juega con normalidad.
    await _tocar(tester, find.byKey(const Key('zona-reserva')));
    expect(find.byType(ZonaPage), findsOneWidget);
  });

  testWidgets('el botón atrás del sistema termina la visita', (tester) async {
    await abrirVisita(tester);
    await avanzarHasta(tester, 'Los juegos');
    await tester.binding.handlePopRoute();
    await _esperar(tester);
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);
    expect(find.byType(ZonaPage), findsNothing);
    expect(find.byKey(const Key('zona-reserva')), findsOneWidget);
  });

  testWidgets('la visita se ve en inglés y con movimiento reducido', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'musica': false,
      'perfil/bienvenida-vista': true,
      'idioma': 'en',
    });
    tester.platformDispatcher
      ..textScaleFactorTestValue = 1.6
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    await _tocar(tester, find.byKey(const Key('selector-idioma')));
    await _tocar(tester, find.text("Repeat Natu's tour"));
    expect(find.text('Let me show you the app!'), findsOneWidget);
    for (var i = 0; i < pasosVisita.length + 2; i++) {
      if (find.byKey(const Key('visita-bocadillo')).evaluate().isEmpty) break;
      await _tocar(tester, find.byKey(const Key('visita-siguiente')));
    }
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _esperar(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tocar(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _esperar(tester);
}

Future<void> _hasta(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('No apareció $finder.');
}
