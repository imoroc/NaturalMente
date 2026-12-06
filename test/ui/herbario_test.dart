import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/herbario.dart';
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

  Future<void> abrir(WidgetTester tester, {double escala = 1}) async {
    final actividad = catalogo.actividades.firstWhere(
      (a) => a.id == 'herbario',
    );
    await tester.pumpWidget(
      Alcance(
        catalogo: catalogo,
        progreso: progreso,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(escala)),
            child: child!,
          ),
          home: HerbarioPage(actividad: actividad),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String key) async {
    await seguirExplorando(tester);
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

  Future<void> colocar(WidgetTester tester, PiezaHerbario pieza) async {
    await tocar(tester, 'pieza-${pieza.id}');
    await tocar(tester, 'hueco-${pieza.lugar}');
  }

  /// Juega bien el resto de fases del nivel, hasta la pregunta final.
  Future<void> jugarFases(WidgetTester tester, NivelHerbario nivel) async {
    for (final fase in nivel.fases) {
      switch (fase) {
        case FaseMontar(:final plantas):
          for (final planta in plantas) {
            for (final pieza in planta.piezas) {
              if (find.byKey(Key('pieza-${pieza.id}')).evaluate().isEmpty) {
                continue;
              }
              await colocar(tester, pieza);
            }
          }
        case FaseComparar(:final rondas):
          for (final ronda in rondas) {
            for (var i = 0; i < ronda.muestras.length; i++) {
              final muestra = ronda.muestras.firstWhere(
                (m) => find
                    .byKey(Key('muestra-${ronda.id}-${m.id}'))
                    .evaluate()
                    .isNotEmpty,
              );
              await tocar(tester, 'grupo-${muestra.grupo}');
            }
          }
        case FaseRecoger(:final plantas):
          for (final planta in plantas.where((p) => p.recoger)) {
            await tocar(tester, 'planta-${planta.id}');
          }
        case FasePrensar(:final pasosPrensa):
          for (final paso in pasosPrensa) {
            await tocar(tester, 'paso-${paso.id}');
          }
        case FaseEtiquetar(:final campos, :final datos):
          for (final campo in campos) {
            await tocar(
              tester,
              'dato-${datos.firstWhere((d) => d.lugar == campo.id).id}',
            );
          }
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
    expect(find.text('Arma cada planta'), findsOneWidget);
    expect(find.text('Prepara el pliego'), findsOneWidget);
  });

  testWidgets('el selector de tarjetas se puede usar con teclado', (
    tester,
  ) async {
    await abrir(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Planta 1 de 3'), findsOneWidget);
    expect(find.text('El pino'), findsOneWidget);
  });

  testWidgets('Fácil: falla, monta las tres plantas, responde y guarda', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final pino = (nivel('facil').fases.single as FaseMontar).plantas.first;
    // Una pieza de otra planta no encaja.
    final ajena = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('pieza-') &&
          !(w.key! as ValueKey<String>).value.startsWith('pieza-pino'),
    );
    expect(ajena, findsNWidgets(2));
    await tocar(
      tester,
      (tester.widget(ajena.first).key! as ValueKey<String>).value,
    );
    await tocar(tester, 'hueco-raiz');
    expect(find.textContaining('es de otra planta'), findsOneWidget);
    expect(find.byType(AnimacionAcierto), findsNothing);
    expect(avance(tester), 0);

    await tocar(tester, 'pieza-pino-raiz');
    await tester.tap(find.byKey(const Key('hueco-raiz')));
    await tester.pump();
    expect(
      tester
          .widget<AnimacionAcierto>(find.byType(AnimacionAcierto))
          .finalDeNivel,
      isFalse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Raíz'), findsOneWidget);
    expect(find.byKey(const Key('hueco-raiz')), findsNothing);
    await colocar(tester, pino.pieza('tallo'));
    await colocar(tester, pino.pieza('hoja'));
    expect(find.textContaining(pino.dato), findsOneWidget);
    expect(find.text('Planta 2 de 3'), findsOneWidget);

    await jugarFases(tester, nivel('facil'));
    expect(find.byType(FinJuego), findsNothing);
    expect(find.text('Pregunta final'), findsWidgets);
    final pregunta = nivel('facil').pregunta;
    final respuesta = find.byKey(Key('final-herbario-${pregunta.respuesta}'));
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
    expect(progreso.fichaDesbloqueada('flor'), isFalse);
    expect(progreso.medallaConseguida(catalogo.actividades), isFalse);
  });

  testWidgets('Fácil: una pieza se coloca también arrastrándola', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final pieza = find.byKey(const Key('pieza-pino-tallo'));
    final hueco = find.byKey(const Key('hueco-tallo'));
    final inicio = tester.getCenter(pieza);
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(tester.getCenter(hueco));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pieza-pino-tallo')), findsNothing);
    expect(find.text('Tallo'), findsOneWidget);
  });

  testWidgets('Fácil: los huecos caben en el móvil y miden al menos un dedo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final pino = (nivel('facil').fases.single as FaseMontar).plantas;
    for (final planta in pino) {
      final zonas = [
        for (final lugar in Herbario.lugares)
          tester.getRect(find.byKey(Key('hueco-$lugar'))),
      ];
      for (var i = 0; i < zonas.length; i++) {
        expect(zonas[i].width, greaterThanOrEqualTo(44), reason: planta.id);
        expect(zonas[i].height, greaterThanOrEqualTo(44), reason: planta.id);
        for (var j = i + 1; j < zonas.length; j++) {
          expect(zonas[i].overlaps(zonas[j]), isFalse, reason: planta.id);
        }
      }
      for (final pieza in planta.piezas) {
        await colocar(tester, pieza);
      }
    }
  });

  testWidgets('Medio: la lupa acerca la muestra y la tabla se rellena', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final ronda = (nivel('medio').fases.single as FaseComparar).rondas.first;
    expect(find.text(ronda.enunciado), findsOneWidget);
    await tocar(tester, 'lupa');
    expect(find.byTooltip('Quitar la lupa'), findsOneWidget);
    final muestra = ronda.muestras.firstWhere(
      (m) =>
          find.byKey(Key('muestra-${ronda.id}-${m.id}')).evaluate().isNotEmpty,
    );
    final otro = ronda.grupos.firstWhere((g) => g.id != muestra.grupo);
    await tocar(tester, 'grupo-${otro.id}');
    expect(find.text('Mírala otra vez: no es de ese grupo.'), findsOneWidget);
    expect(avance(tester), 0);
    await tocar(tester, 'grupo-${muestra.grupo}');
    expect(find.textContaining(muestra.frase), findsOneWidget);
    expect(avance(tester), greaterThan(0));
    // La lupa se quita al pasar a la siguiente muestra.
    expect(find.byTooltip('Mirar con la lupa'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('herbario-tabla')),
        matching: find.bySemanticsLabel(
          ronda.grupos.firstWhere((g) => g.id == muestra.grupo).nombre,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Difícil: recoge, prensa, etiqueta y cierra con la pregunta', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final n = nivel('dificil');
    final recoger = n.fases[0] as FaseRecoger;
    final protegida = recoger.plantas.firstWhere((p) => !p.recoger);
    await tocar(tester, 'planta-${protegida.id}');
    expect(find.textContaining(protegida.frase), findsOneWidget);
    expect(avance(tester), 0);
    await jugarFases(tester, n);
    expect(find.byKey(const Key('herbario-etiqueta')), findsOneWidget);
    expect(find.text('Natu y tú'), findsOneWidget);
    expect(find.byType(FinJuego), findsNothing);
    expect(progreso.nivelHerbarioHecho(actividad(), 'dificil'), isFalse);
    await tocar(tester, 'final-herbario-${n.pregunta.respuesta}');
    await seguirExplorando(tester);
    expect(avance(tester), 1);
    expect(progreso.nivelHerbarioHecho(actividad(), 'dificil'), isTrue);
    expect(progreso.fichaDesbloqueada('fruto'), isTrue);
    expect(progreso.fichaDesbloqueada('flor'), isTrue);
  });

  testWidgets('permite salir de una partida sin registrar un nivel completo', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final pino = (nivel('facil').fases.single as FaseMontar).plantas.first;
    await colocar(tester, pino.pieza('raiz'));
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
        await jugarFases(tester, nivel(id));
        expect(tester.takeException(), isNull, reason: id);
        await tocar(tester, 'final-herbario-${nivel(id).pregunta.respuesta}');
        await seguirExplorando(tester);
        expect(tester.takeException(), isNull, reason: id);
        await tocar(tester, 'herbario-cambiar-nivel');
      }
    });
  }
}
