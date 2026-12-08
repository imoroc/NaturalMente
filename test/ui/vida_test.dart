import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/vida.dart';
import 'package:naturalmente/ui/dibujos_vida.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_cierre.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalogo catalogo;
  late Progreso progreso;
  late Actividad actividad;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    progreso = await Progreso.abrir();
    actividad = catalogo.actividades.firstWhere((a) => a.id == 'vida');
  });

  NivelLugar nivel(String id) =>
      actividad.nivelesLugar.firstWhere((n) => n.id == id);
  List<String> respuesta(String id) => nivel(id).respuesta.isNotEmpty
      ? nivel(id).respuesta
      : actividad.respuesta;

  group('reglas', () {
    PartidaVida partida(String id) => PartidaVida(
      nivel: id,
      pasos: nivel(id).pasos.isNotEmpty ? nivel(id).pasos : actividad.pasos,
      respuesta: respuesta(id),
      frases: {...actividad.frases, ...nivel(id).frases},
      preguntaFinal: nivel(id).preguntaFinal,
    );

    test('cada etapa se comprueba al colocarla y la mala da la pista', () {
      final p = partida('medio');
      final orden = respuesta('medio');
      expect(p.colocar(orden[1]), isFalse);
      expect(p.colocados, isEmpty);
      expect(p.fallo, orden[1]);
      expect(p.resultado!.frase, p.frases['mal0']);
      expect(p.colocar(orden[0]), isTrue);
      expect(p.fallo, isNull);
      expect(p.colocar(orden[3]), isFalse);
      expect(p.resultado!.frase, p.frases['mal1']);
      for (final etapa in orden.skip(1)) {
        expect(p.colocar(etapa), isTrue);
      }
      expect(p.lineaCompleta, isTrue);
      // Falta la pregunta final.
      expect(p.completa, isFalse);
      final pregunta = p.preguntaFinal!;
      final mala = pregunta.opciones.firstWhere(
        (o) => o.id != pregunta.respuesta,
      );
      expect(p.responderFinal(mala.id), isFalse);
      expect(p.completa, isFalse);
      expect(p.responderFinal(pregunta.respuesta), isTrue);
      expect(p.completa, isTrue);
      expect(p.progreso, 1);
    });

    test('Fácil termina al completar la línea', () {
      final p = partida('facil');
      for (final etapa in respuesta('facil')) {
        p.colocar(etapa);
      }
      expect(p.completa, isTrue);
      expect(() => p.responderFinal('x'), throwsStateError);
    });

    test('cada etapa tiene título, cuándo, explicación y dibujo', () {
      for (final n in actividad.nivelesLugar) {
        for (final etapa in respuesta(n.id)) {
          expect(
            titulosVida.containsKey('${n.id}/$etapa') ||
                titulosVida.containsKey(etapa),
            isTrue,
            reason: etapa,
          );
          expect(cuandoEtapaVida(n.id, etapa), isNotEmpty, reason: etapa);
          expect(explicacionVida(n.id, etapa), isNotEmpty, reason: etapa);
          expect(
            etapasVidaDibujadas,
            contains(dibujoEtapaVida(n.id, etapa)),
            reason: etapa,
          );
        }
      }
    });
  });

  Future<void> abrir(
    WidgetTester tester, {
    double escala = 1,
    String idioma = 'es',
  }) async {
    final traducciones = (jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map).cast<String, String>();
    SharedPreferences.setMockInitialValues({'idioma': idioma});
    final preferencias = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(preferencias, traducciones),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(escala)),
              child: child!,
            ),
            home: VidaPage(actividad: actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    // Con el texto ampliado una tarjeta de nivel puede ser más alta que la
    // pantalla: se toca su parte visible, como haría el niño.
    final rect = tester.getRect(finder);
    final alto = tester.getSize(find.byType(Scaffold).first).height;
    if (rect.center.dy > alto) {
      await tester.tapAt(rect.topLeft + const Offset(24, 24));
    } else {
      await tester.tap(finder);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('Fácil: una etapa fuera de sitio da pista; la línea completa '
      'cierra el nivel y da el cromo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final orden = respuesta('facil');
    expect(find.text('Etapas colocadas: 0 de 4'), findsOneWidget);

    await tocar(tester, 'paso-${orden[2]}');
    expect(find.text('Etapas colocadas: 0 de 4'), findsOneWidget);
    expect(find.text(actividad.frases['mal0']!), findsOneWidget);
    // La tarjeta sigue abajo para volver a intentarlo.
    expect(find.byKey(Key('paso-${orden[2]}')), findsOneWidget);

    await tocar(tester, 'paso-${orden[0]}');
    expect(find.text('Etapas colocadas: 1 de 4'), findsOneWidget);
    expect(find.byKey(Key('paso-${orden[0]}')), findsNothing);
    expect(find.text(cuandoEtapaVida('facil', orden[0])), findsOneWidget);

    for (final etapa in orden.skip(1)) {
      await tocar(tester, 'paso-$etapa');
    }
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(progreso.nivelJuegoHecho(actividad, 'facil'), isTrue);
    expect(progreso.fichaDesbloqueada('una-vida'), isTrue);
    expect(progreso.fichaDesbloqueada('etapas-vida'), isFalse);
  });

  testWidgets('se puede arrastrar una tarjeta a la línea', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final primera = respuesta('facil').first;
    final tarjeta = find.byKey(Key('paso-$primera'));
    final inicio = tester.getCenter(tarjeta);
    final linea = tester.getCenter(find.byKey(const Key('linea-vida')));
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(linea);
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.text('Etapas colocadas: 1 de 4'), findsOneWidget);
  });

  testWidgets('Medio: la pregunta final sale con la línea debajo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    for (final etapa in respuesta('medio')) {
      await tocar(tester, 'paso-$etapa');
    }
    final pregunta = nivel('medio').preguntaFinal!;
    expect(find.byKey(Key('final-vida-${pregunta.respuesta}')), findsOneWidget);
    expect(find.byKey(const Key('linea-vida')), findsOneWidget);
    expect(find.byType(FinJuego), findsNothing);
    final mala = pregunta.opciones.firstWhere(
      (o) => o.id != pregunta.respuesta,
    );
    await tocar(tester, 'final-vida-${mala.id}');
    expect(find.text(pregunta.frases[mala.id]!), findsOneWidget);
    await tocar(tester, 'final-vida-${pregunta.respuesta}');
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(progreso.fichaDesbloqueada('etapas-vida'), isTrue);
  });

  testWidgets('se juega en inglés', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester, idioma: 'en');
    await tocar(tester, 'nivel-dificil');
    expect(find.text('The line of life'), findsOneWidget);
    await tocar(tester, 'paso-${respuesta('dificil').first}');
    expect(find.text('Day 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
      for (final n in ['facil', 'dificil']) {
        await tocar(tester, 'nivel-$n');
        for (final etapa in respuesta(n)) {
          await tocar(tester, 'paso-$etapa');
          expect(tester.takeException(), isNull);
        }
        final pregunta = nivel(n).preguntaFinal;
        if (pregunta != null) {
          await tocar(tester, 'final-vida-${pregunta.respuesta}');
        }
        await omitirSobreSiAparece(tester);
        expect(find.byType(FinJuego), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tocar(tester, 'fin-nivel');
      }
    });
  }
}
