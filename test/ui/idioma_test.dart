import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('cambia toda la app y conserva la partida y los cromos', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _abrir(tester);
    expect(find.text('Animales'), findsOneWidget);
    final selector = find.byKey(const Key('selector-idioma'));
    expect(selector, findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);
    expect(
      tester.getTopLeft(selector).dy,
      greaterThan(tester.getBottomLeft(find.text('Vestir a Natu')).dy),
    );
    await _tocar(tester, 'selector-idioma');
    expect(find.text('Efectos de sonido'), findsOneWidget);
    await _tocar(tester, 'ajuste-sonido');
    await _idioma(tester, 'en');
    expect(find.text('Animals'), findsOneWidget);
    expect(find.text('What shall we play?'), findsOneWidget);
    expect(find.byTooltip('Natu settings'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );

    await _tocar(tester, 'zona-reserva');
    expect(
      find.text('Play and learn with nature reserve challenges.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('selector-idioma')), findsNothing);
    await _tocar(tester, 'juego-hogar');
    expect(find.text('Easy'), findsOneWidget);
    await _tocar(tester, 'nivel-facil');
    await _tocar(tester, 'sitio-polo');
    expect(find.textContaining('Polar ice is too cold'), findsOneWidget);
    await _tocar(tester, 'sitio-polo');
    expect(find.textContaining('Think of a dry place'), findsOneWidget);
    await _tocar(tester, 'sitio-desierto');
    expect(find.text('Next', skipOffstage: false), findsNothing);
    expect(find.textContaining('2 of '), findsWidgets);
    await _idiomaEnPartida(tester, 'es');
    expect(find.text('Siguiente', skipOffstage: false), findsNothing);
    expect(find.textContaining('Reto 2 de '), findsOneWidget);
    await _idiomaEnPartida(tester, 'en');
    expect(find.textContaining('2 of '), findsWidgets);
    await _atras(tester);
    await _atras(tester);
    await _tocar(tester, 'tarjeta-album-principal');
    expect(find.text('My stickers'), findsOneWidget);
    expect(find.byKey(const Key('selector-idioma')), findsNothing);
    await _tocar(tester, 'album-reserva');
    expect(find.text('Camel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inglés al reabrir, germinación, cuerpo y herbario', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'idioma': 'en'});
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _abrir(tester);
    expect(find.text('Plants'), findsOneWidget);
    await _tocar(tester, 'zona-invernadero');
    await _tocar(tester, 'juego-germinacion');
    await _tocar(tester, 'nivel-facil');
    expect(find.text('Glass of water'), findsOneWidget);
    await _tocar(tester, 'sitio-sol');
    expect(find.textContaining("it's still just as hard"), findsOneWidget);
    await _idiomaEnPartida(tester, 'es');
    expect(find.textContaining('sigue igual de dura'), findsOneWidget);
    expect(find.text('Vaso de agua'), findsOneWidget);
    await _idiomaEnPartida(tester, 'en');
    expect(find.text('Glass of water'), findsOneWidget);
    await _atras(tester);
    await _tocar(tester, 'juego-herbario');
    await _tocar(tester, 'nivel-facil');
    expect(find.text('Challenge 1 of 3'), findsOneWidget);
    expect(
      find.text(
        'Each part of a plant does a job. Give it a piece and put it to the test.',
      ),
      findsOneWidget,
    );
    await _idiomaEnPartida(tester, 'es');
    expect(find.text('Reto 1 de 3'), findsOneWidget);
    expect(
      find.text(
        'Cada parte de la planta hace un trabajo. Ponle una pieza y ponla a prueba.',
      ),
      findsOneWidget,
    );
    await _idiomaEnPartida(tester, 'en');
    expect(find.text('Challenge 1 of 3'), findsOneWidget);
    await _atras(tester);
    await _atras(tester);
    await _tocar(tester, 'zona-cuerpo');
    await _tocar(tester, 'juego-piezas');
    await _tocar(tester, 'nivel-facil');
    expect(find.text('Head', skipOffstage: false), findsWidgets);
    await _atras(tester);
    await _tocar(tester, 'juego-vida');
    await _tocar(tester, 'nivel-facil');
    expect(find.text('The line of life'), findsOneWidget);
    await _tocar(tester, 'paso-cuidados');
    expect(
      find.text(
        'Look at the first step: everything begins with two cells too small to see with your eyes alone.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _abrir(WidgetTester tester) async {
  await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(const Key('zona-reserva')).evaluate().isNotEmpty) return;
  }
  fail('No apareció el mapa.');
}

Future<void> _tocar(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key), skipOffstage: key == 'selector-idioma');
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _idioma(WidgetTester tester, String codigo) async {
  if (find.byKey(const Key('panel-ajustes')).evaluate().isEmpty) {
    await _tocar(tester, 'selector-idioma');
  }
  await _tocar(tester, 'idioma-$codigo');
  await _tocar(tester, 'listo-ajustes');
}

Future<void> _atras(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
}

Future<void> _idiomaEnPartida(WidgetTester tester, String codigo) async {
  expect(find.byKey(const Key('selector-idioma')), findsNothing);
  final context = tester.element(find.byType(Scaffold).last);
  await IdiomaScope.of(context)!.elegir(codigo);
  await tester.pumpAndSettle();
}
