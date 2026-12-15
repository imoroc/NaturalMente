import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/ui/dibujos_herbario.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/herbario.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_cierre.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalogo catalogo;
  late Progreso progreso;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    progreso = await Progreso.abrir();
  });

  Future<void> abrir(
    WidgetTester tester, {
    double escala = 1,
    bool sinMovimiento = false,
  }) async {
    final actividad = catalogo.actividades.firstWhere(
      (a) => a.id == 'herbario',
    );
    await tester.pumpWidget(
      Alcance(
        catalogo: catalogo,
        progreso: progreso,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(escala),
              disableAnimations: sinMovimiento,
            ),
            child: child!,
          ),
          home: HerbarioPage(actividad: actividad),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    // Con el texto ampliado, una tarjeta puede ser más alta que la pantalla:
    // se toca cerca de su borde de arriba.
    final caja = tester.getRect(finder);
    final pantalla = tester.getRect(find.byType(MaterialApp));
    if (caja.center.dy > pantalla.bottom - 8) {
      await tester.tapAt(caja.topLeft + const Offset(24, 24));
    } else {
      await tester.tap(finder);
    }
    await tester.pumpAndSettle();
  }

  Actividad actividad() =>
      catalogo.actividades.firstWhere((a) => a.id == 'herbario');

  NivelHerbario nivel(String id) =>
      actividad().herbario!.niveles.firstWhere((n) => n.id == id);

  double avance(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(
        find.byKey(const Key('herbario-progreso')),
      )
      .value!;

  /// El reto que hay en pantalla (salen barajados).
  T visible<T extends RetoHerbario>(NivelHerbario nivel) => nivel.retos
      .whereType<T>()
      .firstWhere((r) => find.byKey(Key('reto-${r.id}')).evaluate().isNotEmpty);

  bool sePuedeProbar(WidgetTester tester) =>
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('probar')))
          .onPressed !=
      null;

  /// Juega bien los retos que quedan, hasta la pregunta final.
  Future<void> jugarRetos(WidgetTester tester, NivelHerbario nivel) async {
    while (true) {
      final reto = nivel.retos
          .where((r) => find.byKey(Key('reto-${r.id}')).evaluate().isNotEmpty)
          .firstOrNull;
      if (reto == null) return;
      switch (reto) {
        case RetoPrueba(:final eleccion):
          await tocar(tester, 'pieza-${eleccion.respuesta}');
          await tocar(tester, 'probar');
        case RetoDiseno(:final elecciones):
          for (final e in elecciones) {
            if (find.byKey(Key('pieza-${e.respuesta}')).evaluate().isEmpty) {
              continue;
            }
            await tocar(tester, 'pieza-${e.respuesta}');
          }
          await tocar(tester, 'probar');
        case RetoMisterio(:final truco):
          if (find.byKey(const Key('parte-raiz')).evaluate().isEmpty) {
            await tocar(tester, 'habitat-${reto.habitat}');
          }
          await tocar(tester, 'parte-${truco.respuesta}');
      }
    }
  }

  testWidgets('el herbario se abre desde El invernadero', (tester) async {
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('zona-invernadero')).evaluate().isNotEmpty) {
        break;
      }
    }
    await tocar(tester, 'zona-invernadero');
    await tocar(tester, 'juego-herbario');
    expect(find.byKey(const Key('nivel-facil')), findsOneWidget);
    expect(find.byKey(const Key('nivel-medio')), findsOneWidget);
    expect(find.byKey(const Key('nivel-dificil')), findsOneWidget);
    expect(find.text('Cada parte, un trabajo'), findsOneWidget);
    expect(find.text('Plantas con truco'), findsOneWidget);
  });

  testWidgets('el selector de tarjetas se puede usar con teclado', (
    tester,
  ) async {
    await abrir(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Reto 1 de 3'), findsOneWidget);
  });

  testWidgets('Fácil: prueba la pieza que no sirve, la cambia, responde y '
      'guarda', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final n = nivel('facil');
    final reto = visible<RetoPrueba>(n);
    final mala = reto.eleccion.opciones.firstWhere(
      (o) => o.id != reto.eleccion.respuesta,
    );
    final buena = reto.eleccion.opcion(reto.eleccion.respuesta);
    // Sin pieza no hay nada que probar.
    expect(sePuedeProbar(tester), isFalse);

    await tocar(tester, 'pieza-${mala.id}');
    expect(sePuedeProbar(tester), isTrue);
    await tocar(tester, 'probar');
    expect(find.textContaining(mala.frase), findsOneWidget);
    expect(find.byType(AnimacionAcierto), findsNothing);
    expect(avance(tester), 0);
    // La misma prueba no se repite: hay que cambiar de pieza.
    expect(sePuedeProbar(tester), isFalse);

    await tocar(tester, 'pieza-${buena.id}');
    await tester.tap(find.byKey(const Key('probar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    // Mientras se prueba, Natu todavía no lo cuenta.
    expect(find.textContaining(buena.frase), findsNothing);
    expect(find.byType(AnimacionAcierto), findsNothing);
    await tester.pump(const Duration(milliseconds: 3000));
    expect(find.textContaining(buena.frase), findsOneWidget);
    expect(
      tester
          .widget<AnimacionAcierto>(find.byType(AnimacionAcierto))
          .finalDeNivel,
      isFalse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Reto 2 de 3'), findsOneWidget);

    await jugarRetos(tester, n);
    expect(find.byType(FinJuego), findsNothing);
    expect(find.text('Pregunta final'), findsWidgets);
    final respuesta = find.byKey(Key('final-herbario-${n.pregunta.respuesta}'));
    await tester.ensureVisible(respuesta);
    await tester.pumpAndSettle();
    await tester.tap(respuesta);
    await tester.pump();
    expect(
      tester
          .widget<AnimacionAcierto>(find.byType(AnimacionAcierto))
          .finalDeNivel,
      isTrue,
    );
    await tester.pump(AnimacionAcierto.duracionFinal);
    await tester.pumpAndSettle();
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(progreso.nivelHerbarioHecho(actividad(), 'facil'), isTrue);
    expect(progreso.fichaDesbloqueada('raiz'), isTrue);
    expect(progreso.fichaDesbloqueada('planta-adaptada'), isFalse);
    expect(progreso.medallaConseguida(catalogo.actividades), isFalse);
  });

  testWidgets('Fácil: una pieza se pone también arrastrándola a la planta', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final reto = visible<RetoPrueba>(nivel('facil'));
    final pieza = find.byKey(Key('pieza-${reto.eleccion.respuesta}'));
    final escena = find.byKey(Key('escena-${reto.id}'));
    await tester.ensureVisible(pieza);
    await tester.pumpAndSettle();
    final inicio = tester.getCenter(pieza);
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(tester.getCenter(escena));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(sePuedeProbar(tester), isTrue);
  });

  testWidgets('con movimiento reducido la prueba se ve al momento', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester, sinMovimiento: true);
    await tocar(tester, 'nivel-facil');
    final reto = visible<RetoPrueba>(nivel('facil'));
    final mala = reto.eleccion.opciones.firstWhere(
      (o) => o.id != reto.eleccion.respuesta,
    );
    await tocar(tester, 'pieza-${mala.id}');
    await tester.ensureVisible(find.byKey(const Key('probar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('probar')));
    await tester.pump();
    expect(find.textContaining(mala.frase), findsOneWidget);
  });

  testWidgets('Medio: las piezas que aguantan se quedan puestas', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final reto = visible<RetoDiseno>(nivel('medio'));
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    // Primero la raíz buena y un tallo y unas hojas que no sirven aquí.
    await tocar(tester, 'pieza-${reto.eleccion('raiz').respuesta}');
    expect(sePuedeProbar(tester), isFalse);
    for (final lugar in ['tallo', 'hojas']) {
      final e = reto.eleccion(lugar);
      await tocar(
        tester,
        'pieza-${e.opciones.firstWhere((o) => o.id != e.respuesta).id}',
      );
    }
    await tocar(tester, 'probar');
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
    expect(avance(tester), greaterThan(0));
    expect(find.byType(AnimacionAcierto), findsNothing);
    expect(sePuedeProbar(tester), isFalse);

    for (final lugar in ['tallo', 'hojas']) {
      await tocar(tester, 'pieza-${reto.eleccion(lugar).respuesta}');
    }
    await tester.ensureVisible(find.byKey(const Key('probar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('probar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 4400));
    expect(find.textContaining(reto.descubre), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Reto 2 de 3'), findsOneWidget);
  });

  testWidgets('Difícil: mira sus partes, dice dónde vive y busca su truco', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final n = nivel('dificil');
    final reto = visible<RetoMisterio>(n);
    expect(find.text(reto.nombre), findsNothing);
    PintorEjemplar pintor() =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(Key('ejemplar-${reto.id}')),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PintorEjemplar;
    Finder nota(String lugar) =>
        find.textContaining(reto.observa[lugar]!, findRichText: true);

    // Mirar de cerca es voluntario y no cuenta como respuesta. Se ve la nota
    // de la parte que se mira, junto a la planta.
    expect(nota('raiz'), findsNothing);
    await tocar(tester, 'observar-raiz');
    expect(pintor().observando, 'raiz');
    expect(nota('raiz'), findsOneWidget);
    await tocar(tester, 'observar-hojas');
    expect(pintor().observando, 'hojas');
    expect(nota('hojas'), findsOneWidget);
    expect(nota('raiz'), findsNothing);
    await tocar(tester, 'observar-hojas');
    expect(
      find.descendant(
        of: find.byKey(Key('ejemplar-${reto.id}')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is IlustracionEstatica && widget.grupo == 'herbario',
        ),
      ),
      findsOneWidget,
    );
    expect(nota('hojas'), findsNothing);
    await tocar(tester, 'observar-raiz');
    expect(avance(tester), 0);
    expect(find.byType(AnimacionAcierto), findsNothing);

    final otro = reto.candidatos.firstWhere((c) => c != reto.habitat);
    await tocar(tester, 'habitat-$otro');
    expect(find.textContaining(reto.frases[otro]!), findsOneWidget);
    expect(avance(tester), 0);
    await tocar(tester, 'habitat-${reto.habitat}');
    expect(find.text(reto.truco.enunciado), findsOneWidget);
    expect(find.byKey(Key('habitat-${reto.habitat}')), findsNothing);
    // Lo que se está mirando sigue a la vista para buscar el truco.
    expect(nota('raiz'), findsOneWidget);

    final parte = Herbario.lugares.firstWhere((l) => l != reto.truco.respuesta);
    await tocar(tester, 'parte-$parte');
    expect(find.textContaining(reto.truco.frases[parte]!), findsOneWidget);
    await tocar(tester, 'parte-${reto.truco.respuesta}');

    await jugarRetos(tester, n);
    expect(progreso.nivelHerbarioHecho(actividad(), 'dificil'), isFalse);
    await tocar(tester, 'final-herbario-${n.pregunta.respuesta}');
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(progreso.nivelHerbarioHecho(actividad(), 'dificil'), isTrue);
    expect(progreso.fichaDesbloqueada('plantas-con-truco'), isTrue);
    expect(progreso.fichaDesbloqueada('planta-adaptada'), isTrue);
  });

  testWidgets('permite salir de una partida sin registrar un nivel completo', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final reto = visible<RetoPrueba>(nivel('facil'));
    await tocar(tester, 'pieza-${reto.eleccion.respuesta}');
    await tocar(tester, 'probar');
    await tocar(tester, 'herbario-cambiar-nivel');
    expect(progreso.nivelHerbarioHecho(actividad(), 'facil'), isFalse);
    expect(progreso.actividadHecha(actividad()), isFalse);
    await tocar(tester, 'nivel-facil');
    expect(avance(tester), 0);
  });

  for (final size in [
    const Size(320, 568),
    const Size(700, 360),
    const Size(1024, 768),
  ]) {
    testWidgets('sin desbordamientos en $size con texto ampliado', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await abrir(tester, escala: 2);
      expect(tester.takeException(), isNull);
      for (final id in ['facil', 'medio', 'dificil']) {
        await tocar(tester, 'nivel-$id');
        expect(tester.takeException(), isNull, reason: id);
        await jugarRetos(tester, nivel(id));
        expect(tester.takeException(), isNull, reason: id);
        await tocar(tester, 'final-herbario-${nivel(id).pregunta.respuesta}');
        expect(tester.takeException(), isNull, reason: id);
        await omitirSobreSiAparece(tester);
        await tocar(tester, 'fin-opciones');
        await tocar(tester, 'fin-nivel');
      }
    });
  }
}
