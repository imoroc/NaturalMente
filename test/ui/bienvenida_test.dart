import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/ui/boton_con_relieve.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'musica': false,
    }),
  );

  test('el curso recomienda el nivel de su ciclo', () {
    expect(Progreso.nivelParaCurso(null), isNull);
    expect(Progreso.nivelParaCurso(1), 'facil');
    expect(Progreso.nivelParaCurso(2), 'facil');
    expect(Progreso.nivelParaCurso(3), 'medio');
    expect(Progreso.nivelParaCurso(4), 'medio');
    expect(Progreso.nivelParaCurso(5), 'dificil');
    expect(Progreso.nivelParaCurso(6), 'dificil');
    expect(Progreso.nivelParaCurso(7), isNull);
  });

  testWidgets('el saludo cae en dos tiempos sin desplazar el contenido', (
    tester,
  ) async {
    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('bienvenida')));
    final hola = find.text('¡Hola!');
    final natu = find.text('Soy Natu');
    final cuerpo = find.textContaining('Vamos a explorar');
    final origen = tester.getTopLeft(cuerpo);
    double altura(Finder texto) => tester.getTopLeft(texto).dy;
    double opacidad(Finder texto) => tester
        .widget<Opacity>(
          find.ancestor(of: texto, matching: find.byType(Opacity)).first,
        )
        .opacity;
    double anchoHola() =>
        tester.getTopRight(hola).dx - tester.getTopLeft(hola).dx;
    final anchoFinal = tester.getSize(hola).width;
    expect(anchoHola(), lessThan(anchoFinal));
    final inicio = altura(hola);
    final inicioNatu = altura(natu);
    await tester.pump(const Duration(milliseconds: 180));
    final aterrizaje = altura(hola);
    expect(anchoHola(), closeTo(anchoFinal * 1.15, .01));
    expect(aterrizaje, greaterThan(inicio));
    expect(opacidad(hola), 1);
    await tester.pump(const Duration(milliseconds: 90));
    expect(altura(hola), lessThan(aterrizaje));
    await tester.pump(const Duration(milliseconds: 230));
    expect(anchoHola(), closeTo(anchoFinal, .01));
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacidad(natu), 0);
    expect(altura(natu), inicioNatu);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacidad(natu), greaterThan(0));
    expect(altura(natu), greaterThan(inicioNatu));
    await tester.pump(const Duration(milliseconds: 300));
    expect(altura(hola), altura(natu));
    expect(opacidad(natu), 1);
    expect(tester.getTopLeft(cuerpo), origen);
  });

  testWidgets('los mundos se pueden explorar sin mover las tarjetas', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('bienvenida')));
    await tester.pumpAndSettle();
    final origen = tester.getCenter(find.text('La reserva'));
    for (final (id, texto) in [
      ('animales', 'Conoce a los animales'),
      ('plantas', 'Mira cómo crecen'),
      ('cuerpo', 'Descubre tu cuerpo'),
    ]) {
      final boton = find.byKey(Key('bienvenida-$id'));
      final dibujo = find.descendant(of: boton, matching: find.byType(Image));
      final reposo = tester.getTopLeft(dibujo);
      await tester.tap(boton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.text(texto), findsOneWidget);
      expect(tester.getTopLeft(dibujo), isNot(reposo));
      expect(tester.getCenter(find.text('La reserva')), origen);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(dibujo).dx, closeTo(reposo.dx, .01));
      expect(tester.getTopLeft(dibujo).dy, closeTo(reposo.dy, .01));
    }
  });

  testWidgets('Natu se queda quieto al elegir curso y luego viaja al mapa', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    const siguiente = Key('bienvenida-siguiente');
    await _hasta(tester, find.byKey(siguiente));
    await _tocar(tester, siguiente);
    await _tocar(tester, siguiente);
    await tester.pumpAndSettle();
    final natu = find.byType(DibujoMascota);
    final origen = tester.getCenter(natu);
    final gesto = tester.widget<DibujoMascota>(natu).gesto;
    await tester.tap(find.byKey(const Key('bienvenida-curso-3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(tester.getCenter(natu), origen);
    expect(tester.widget<DibujoMascota>(natu).gesto, gesto);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(siguiente));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    await tester.pump(const Duration(milliseconds: 280));
    final visita = find.byKey(const Key('visita-bocadillo'));
    expect(visita, findsNothing);
    final vuelo = tester.getCenter(natu);
    await tester.pumpAndSettle();
    expect(visita, findsOneWidget);
    await _tocar(tester, const Key('visita-saltar'));
    final destino = tester.getCenter(natu);
    expect(vuelo.dx, inExclusiveRange(destino.dx, origen.dx));
    expect(vuelo.dy, inExclusiveRange(destino.dy, origen.dy));
    expect(find.byKey(const Key('bienvenida')), findsNothing);
    expect(
      find.byKey(const Key('abrir-quien-juega')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('los títulos entran al llegar y el curso rebota en cada toque', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    final siguiente = find.byKey(const Key('bienvenida-siguiente'));
    await _hasta(tester, siguiente);
    await tester.pumpAndSettle();
    await tester.tap(siguiente);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 330));
    final premios = find.text('Gana cromos y semillas');
    final inicio = tester.getTopLeft(premios);
    await tester.pump(const Duration(milliseconds: 650));
    final intermedio = tester.getTopLeft(premios);
    expect(intermedio.dx, greaterThan(inicio.dx));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(premios).dx, greaterThan(intermedio.dx));
    await tester.drag(find.byType(PageView), const Offset(-320, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final pregunta = find.text('¿En qué curso estás?');
    final fundido = tester.widget<FadeTransition>(
      find.ancestor(of: pregunta, matching: find.byType(FadeTransition)).first,
    );
    expect(fundido.opacity.value, inExclusiveRange(0, 1));
    final parcial = fundido.opacity.value;
    await tester.pump(const Duration(milliseconds: 500));
    expect(fundido.opacity.value, inExclusiveRange(parcial, 1));
    await tester.pumpAndSettle();
    expect(fundido.opacity.value, 1);
    expect(tester.getCenter(pregunta).dx, closeTo(195, .1));
    final curso = find.byKey(const Key('bienvenida-curso-3'));
    final vecino = find.byKey(const Key('bienvenida-curso-2'));
    final origen = tester.getTopLeft(curso).dx;
    final fijo = tester.getTopLeft(vecino);
    expect(tester.widget<InkWell>(curso).enableFeedback, isFalse);
    for (var toque = 0; toque < 2; toque++) {
      await tester.tap(curso);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(tester.getTopLeft(curso).dx, lessThan(origen));
      expect(tester.getTopLeft(vecino), fijo);
      await tester.pump(const Duration(milliseconds: 160));
      expect(tester.getTopLeft(curso).dx, origen);
    }
  });

  testWidgets('la primera vez Natu da la bienvenida y se elige el curso', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('bienvenida')));
    expect(find.bySemanticsLabel('¡Hola! Soy Natu'), findsOneWidget);
    expect(
      find.text(
        'Vamos a explorar la naturaleza, el cuerpo humano y los animales jugando.',
      ),
      findsOneWidget,
    );

    await _tocar(tester, const Key('bienvenida-siguiente'));
    expect(find.text('Gana cromos y semillas'), findsOneWidget);
    await _tocar(tester, const Key('bienvenida-siguiente'));
    expect(find.text('¿En qué curso estás?'), findsOneWidget);

    // Sin curso no se puede empezar, pero sí saltar.
    final empezar = tester.widget<BotonConRelieve>(
      find.byKey(const Key('bienvenida-siguiente')),
    );
    expect(empezar.onTap, isNull);

    await _tocar(tester, const Key('bienvenida-curso-4'));
    expect(
      find.text('Te recomendaremos el nivel Medio. Puedes jugar todos.'),
      findsOneWidget,
    );
    await _tocar(tester, const Key('bienvenida-atras'));
    expect(find.text('Gana cromos y semillas'), findsOneWidget);
    await _tocar(tester, const Key('bienvenida-siguiente'));
    expect(
      find.text('Te recomendaremos el nivel Medio. Puedes jugar todos.'),
      findsOneWidget,
    );
    await _tocar(tester, const Key('bienvenida-siguiente'));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));

    // Al acabar la bienvenida, Natu enseña la app. Aquí se salta.
    await _hasta(tester, find.byKey(const Key('visita-bocadillo')));
    expect(find.text('¡Te enseño la app!'), findsOneWidget);
    await _tocar(tester, const Key('visita-saltar'));
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('perfil/curso'), 4);
    expect(prefs.getBool('perfil/bienvenida-vista'), isTrue);

    // El nivel Medio aparece recomendado, y los demás siguen abiertos.
    await _tocar(tester, const Key('zona-reserva'));
    await _tocar(tester, const Key('juego-hogar'));
    expect(find.byKey(const Key('recomendado-medio')), findsOneWidget);
    expect(find.byKey(const Key('recomendado-facil')), findsNothing);
    expect(find.byKey(const Key('nivel-facil')), findsOneWidget);
    expect(find.byKey(const Key('nivel-dificil')), findsOneWidget);
  });

  testWidgets('el botón se hunde al pulsar y vuelve al cancelar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp());
    final boton = find.byKey(const Key('bienvenida-siguiente'));
    await _hasta(tester, boton);

    final etiqueta = find.text('Siguiente');
    final origen = tester.getTopLeft(etiqueta).dy;
    final pulsacion = await tester.startGesture(tester.getCenter(boton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(etiqueta).dy, origen + 4);

    await pulsacion.cancel();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    expect(tester.getTopLeft(etiqueta).dy, origen);
    expect(find.bySemanticsLabel('¡Hola! Soy Natu'), findsOneWidget);
  });

  testWidgets('bienvenida en inglés, oscura y con accesibilidad ampliada', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'musica': false,
      'idioma': 'en',
    });
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher
      ..platformBrightnessTestValue = Brightness.dark
      ..textScaleFactorTestValue = 2
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(const NaturalmenteApp());
    const siguiente = Key('bienvenida-siguiente');
    final boton = find.byKey(siguiente);
    await _hasta(tester, boton);
    expect(
      find.text("Let's play and explore nature, the human body, and animals."),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel("Hi! I'm Natu"), findsOneWidget);
    for (final parte in ["Hi!", "I'm Natu"]) {
      expect(
        tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.text(parte),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        1,
      );
    }
    expect(Theme.of(tester.element(boton)).brightness, Brightness.dark);

    final etiqueta = find.text('Next');
    final origen = tester.getTopLeft(etiqueta).dy;
    final pulsacion = await tester.startGesture(tester.getCenter(boton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(etiqueta).dy, origen);
    await pulsacion.up();
    await tester.pump();
    expect(find.text('Win stickers and seeds'), findsOneWidget);
    await _tocar(tester, siguiente);
    expect(find.text('What grade are you in?'), findsOneWidget);
    await _tocar(tester, const Key('bienvenida-curso-6'));
    await _tocar(tester, siguiente);
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    await _hasta(tester, find.text('Let me show you the app!'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('saltar la bienvenida entra al mapa sin curso y no vuelve', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('bienvenida')));
    await _tocar(tester, const Key('bienvenida-saltar'));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    // Quien salta la bienvenida tampoco recibe la visita.
    expect(find.byKey(const Key('visita-bocadillo')), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('perfil/curso'), isNull);
    expect(prefs.getBool('perfil/bienvenida-vista'), isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(NaturalmenteApp(key: UniqueKey()));
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    expect(find.byKey(const Key('bienvenida')), findsNothing);
  });

  testWidgets('el curso se cambia desde Ajustes de Natu', (tester) async {
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'musica': false,
      'perfil/bienvenida-vista': true,
      'perfil/curso': 1,
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const NaturalmenteApp());
    await _hasta(tester, find.byKey(const Key('zona-reserva')));
    await _tocar(tester, const Key('selector-idioma'));
    expect(
      find.text('Te recomendaremos el nivel Fácil. Puedes jugar todos.'),
      findsOneWidget,
    );

    await _tocar(tester, const Key('curso-6'));
    expect(
      find.text('Te recomendaremos el nivel Difícil. Puedes jugar todos.'),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('perfil/curso'), 6);
  });
}

Future<void> _tocar(WidgetTester tester, Key key) async {
  final finder = find.byKey(key, skipOffstage: false);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _hasta(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('No apareció $finder.');
}
