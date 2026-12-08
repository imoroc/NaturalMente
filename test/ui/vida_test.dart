import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/vida.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/vida.dart';
import 'package:naturalmente/ui/dibujos_vida.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';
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

  LaboratorioVida lab() => actividad.vida!;
  NivelVida nivel(String id) => lab().niveles.firstWhere((n) => n.id == id);
  PartidaVida partida(String id) =>
      PartidaVida(nivel: nivel(id), meses: lab().meses);

  /// Juega el reto actual con las respuestas buenas.
  void resolverReto(PartidaVida p) {
    final reto = p.reto;
    switch (reto.tipo) {
      case 'linea':
        for (final e in reto.etapas) {
          expect(p.colocar(e.id), isTrue);
        }
      case 'meses':
        for (var i = 0; i < reto.preguntas.length; i++) {
          p.mirarMes(p.preguntaMes.respuesta);
          expect(p.responderMes(), isTrue);
        }
      case 'elegir':
        for (final o in reto.opciones.where((o) => o.correcta)) {
          expect(p.elegir(o.id), isTrue);
        }
      case 'clasificar':
        for (var i = 0; i < reto.elementos.length; i++) {
          expect(p.clasificar(p.elemento!.grupo), isTrue);
        }
      case 'dividir':
        expect(p.predecir(p.celulas * 2), isTrue);
        while (p.faseDivision == FaseDivision.mirar) {
          p.pasarDia();
        }
        expect(p.predecir(p.celulas * 2), isTrue);
        if (reto.preguntaFinal.isNotEmpty) {
          expect(p.responderDivision(reto.respuesta), isTrue);
        }
      case 'pregunta':
        expect(p.responder(reto.respuesta), isTrue);
    }
    expect(p.retoCompleto, isTrue);
  }

  group('reglas', () {
    test('cada nivel es una ruta variada de retos con dibujos conocidos', () {
      for (final n in lab().niveles) {
        final tipos = {for (final r in n.retos) r.tipo};
        expect(tipos.length, greaterThanOrEqualTo(3), reason: n.id);
        expect(n.retos.length, greaterThanOrEqualTo(5), reason: n.id);
        for (final r in n.retos) {
          final dibujos = [
            if (r.dibujo.isNotEmpty) r.dibujo,
            for (final e in r.etapas) e.dibujo,
            for (final o in r.opciones)
              if (o.dibujo.isNotEmpty) o.dibujo,
            for (final g in r.grupos)
              if (g.dibujo.isNotEmpty) g.dibujo,
            for (final e in r.elementos)
              if (e.dibujo.isNotEmpty) e.dibujo,
          ];
          for (final d in dibujos) {
            expect(idsDibujoVida, contains(d), reason: '${r.id}: $d');
          }
        }
      }
      for (final m in lab().meses) {
        expect(idsDibujoVida, contains(m.dibujo));
      }
    });

    test('los tres niveles se completan reto a reto', () {
      for (final n in lab().niveles) {
        final p = partida(n.id);
        while (true) {
          expect(p.completa, isFalse);
          resolverReto(p);
          if (p.esUltimo) break;
          p.avanzar();
          expect(p.buenas, 0);
        }
        expect(p.completa, isTrue);
        expect(p.progreso, 1);
      }
    });

    test('un fallo da la pista sin avanzar', () {
      final p = partida('facil');
      final etapas = p.reto.etapas;
      expect(p.colocar(etapas[1].id), isFalse);
      expect(p.colocados, isEmpty);
      expect(p.resultado!.frase, etapas.first.pista);
      expect(p.fallo, etapas[1].id);
      expect(p.colocar(etapas.first.id), isTrue);
      expect(p.resultado!.frase, etapas.first.bien);
      expect(p.fallo, isNull);
    });

    test('el último acierto de un reto añade su explicación', () {
      final p = partida('medio');
      while (p.reto.tipo != 'clasificar') {
        resolverReto(p);
        p.avanzar();
      }
      final reto = p.reto;
      for (final e in reto.elementos) {
        p.clasificar(e.grupo);
      }
      expect(p.resultado!.frase, endsWith(reto.bien));
    });

    test('elegir cuenta las que faltan y no deja avanzar sin todas', () {
      final p = partida('facil');
      while (p.reto.tipo != 'elegir') {
        resolverReto(p);
        p.avanzar();
      }
      final buenas = p.reto.opciones.where((o) => o.correcta).toList();
      final mala = p.reto.opciones.firstWhere((o) => !o.correcta);
      expect(p.elegir(mala.id), isFalse);
      expect(p.descartadas, {mala.id});
      expect(p.elegir(buenas.first.id), isTrue);
      expect(p.resultado!.frase, contains('Te faltan ${buenas.length - 1}.'));
      p.avanzar();
      expect(p.reto.tipo, 'elegir');
    });

    test('la división: se predice, se mira y se termina con una pregunta', () {
      expect(celulasTras(0), 1);
      expect(celulasTras(3), 8);
      expect(prediccionesDivision(1), [2, 3, 4]);
      expect(prediccionesDivision(8), [12, 16, 24]);
      final p = partida('dificil');
      while (p.reto.tipo != 'dividir') {
        resolverReto(p);
        p.avanzar();
      }
      final reto = p.reto;
      expect(p.faseDivision, FaseDivision.predecir);
      expect(() => p.pasarDia(), throwsStateError);
      expect(p.predecir(3), isFalse);
      expect(p.resultado!.frase, reto.pista);
      expect(p.predecir(2), isTrue);
      expect(p.celulas, 2);
      // Los días de en medio se miran sin evaluarse.
      expect(p.faseDivision, FaseDivision.mirar);
      expect(() => p.predecir(4), throwsStateError);
      p.pasarDia();
      expect(p.buenas, 1);
      expect(p.resultado!.frase, reto.pasos[1]);
      while (p.faseDivision == FaseDivision.mirar) {
        p.pasarDia();
      }
      expect(p.celulas, celulasTras(reto.pasos.length - 1));
      expect(p.predecir(p.celulas * 2), isTrue);
      expect(p.faseDivision, FaseDivision.pregunta);
      final mala = reto.opciones.firstWhere((o) => o.id != reto.respuesta);
      expect(p.responderDivision(mala.id), isFalse);
      expect(p.responderDivision(reto.respuesta), isTrue);
      expect(p.retoCompleto, isTrue);
    });

    test('lo que se ordena se baraja en cada partida, pero no se mueve '
        'mientras se juega', () {
      BarajadorOpciones.barajarPreguntas = true;
      addTearDown(() => BarajadorOpciones.barajarPreguntas = false);
      BarajadorOpciones.fijarSemilla(7);
      for (final n in lab().niveles) {
        final p = partida(n.id);
        while (true) {
          final reto = p.reto;
          final orden = List.of(p.ordenTarjetas);
          if (reto.tipo == 'linea') {
            expect(orden, isNot([for (final e in reto.etapas) e.id]));
          }
          resolverReto(p);
          expect(p.ordenTarjetas, orden);
          if (p.esUltimo) break;
          p.avanzar();
        }
      }
      // Los logros del primer año no salen siempre en el orden de la edad.
      final ordenes = <String>{};
      for (var i = 0; i < 6; i++) {
        final p = partida('medio');
        while (p.reto.id != 'primer-ano') {
          resolverReto(p);
          p.avanzar();
        }
        final ids = <String>[];
        while (!p.retoCompleto) {
          ids.add(p.elemento!.id);
          p.clasificar(p.elemento!.grupo);
        }
        ordenes.add(ids.join(','));
      }
      expect(ordenes.length, greaterThan(1));
    });

    test('los meses dicen cuándo pasa cada cosa', () {
      final p = partida('medio');
      while (p.reto.tipo != 'meses') {
        resolverReto(p);
        p.avanzar();
      }
      final pregunta = p.preguntaMes;
      p.mirarMes(pregunta.respuesta == 9 ? 1 : 9);
      expect(p.responderMes(), isFalse);
      expect(p.resultado!.frase, pregunta.pista);
      expect(() => p.mirarMes(10), throwsRangeError);
    });

    test('en Medio y Difícil lo que pasa cada mes se descubre al acertar', () {
      final facil = partida('facil');
      while (facil.reto.tipo != 'meses') {
        resolverReto(facil);
        facil.avanzar();
      }
      expect(facil.datoVisible(3), isTrue);
      for (final id in ['medio', 'dificil']) {
        final p = partida(id);
        while (p.reto.tipo != 'meses') {
          resolverReto(p);
          p.avanzar();
        }
        final pregunta = p.preguntaMes;
        expect(p.datoVisible(pregunta.respuesta), isFalse, reason: id);
        // La pregunta da la pista para deducirlo: no se lee del mes.
        p.mirarMes(pregunta.respuesta);
        expect(p.responderMes(), isTrue);
        expect(p.datoVisible(pregunta.respuesta), isTrue);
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

  testWidgets('Fácil: un fallo da pista, cada reto pasa solo al siguiente y '
      'al terminar se gana el cromo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final retos = nivel('facil').retos;
    final etapas = retos.first.etapas;
    expect(find.text('Reto 1 de ${retos.length}'), findsOneWidget);

    await tocar(tester, 'paso-${etapas[2].id}');
    expect(find.text(etapas.first.pista), findsOneWidget);
    // La tarjeta sigue abajo para volver a intentarlo.
    expect(find.byKey(Key('paso-${etapas[2].id}')), findsOneWidget);

    await tocar(tester, 'paso-${etapas.first.id}');
    expect(find.byKey(Key('paso-${etapas.first.id}')), findsNothing);
    expect(find.text(etapas.first.cuando), findsOneWidget);
    for (final e in etapas.skip(1)) {
      await tocar(tester, 'paso-${e.id}');
    }
    // Sin pulsar nada más, llega el reto de los meses.
    expect(find.text('Reto 2 de ${retos.length}'), findsOneWidget);
    expect(find.byKey(const Key('vida-utero')), findsOneWidget);
    await tocar(tester, 'mes-4');
    expect(find.text('Mes 4'), findsOneWidget);

    await jugarNivelDesde(tester, nivel('facil'), 1);
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(progreso.nivelJuegoHecho(actividad, 'facil'), isTrue);
    expect(progreso.fichaDesbloqueada('una-vida'), isTrue);
    expect(progreso.fichaDesbloqueada('etapas-vida'), isFalse);
  });

  testWidgets('se puede arrastrar una etapa a la línea', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final primera = nivel('facil').retos.first.etapas.first;
    final tarjeta = find.byKey(Key('paso-${primera.id}'));
    final inicio = tester.getCenter(tarjeta);
    final linea = tester.getCenter(find.byKey(const Key('linea-vida')));
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(linea);
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(tarjeta, findsNothing);
    expect(find.text(primera.bien), findsOneWidget);
  });

  testWidgets('Difícil: se clasifica arrastrando y la división se predice', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final retos = nivel('dificil').retos;
    final gametos = retos.first;
    expect(gametos.tipo, 'clasificar');
    final e = gametos.elementos.first;
    final inicio = tester.getCenter(find.byKey(Key('elemento-${e.id}')));
    final destino = tester.getCenter(find.byKey(Key('grupo-${e.grupo}')));
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, 20));
    await tester.pump();
    await gesto.moveTo(destino);
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(Key('clasificado-${e.id}')), findsOneWidget);

    final division = retos.indexWhere((r) => r.tipo == 'dividir');
    await jugarNivelDesde(
      tester,
      nivel('dificil'),
      0,
      hasta: division,
      primeros: 1,
    );
    expect(find.byKey(const Key('vida-division')), findsOneWidget);
    expect(find.text('Día 0: hay 1 célula, el cigoto.'), findsOneWidget);
    await tocar(tester, 'dividir-3');
    expect(find.text(retos[division].pista), findsOneWidget);
    await tocar(tester, 'dividir-2');
    expect(find.text('Día 1: hay 2 células.'), findsOneWidget);
    // El día siguiente se mira sin responder nada.
    expect(find.byKey(const Key('dividir-4')), findsNothing);
    await tocar(tester, 'dividir-dia');
    expect(find.text('Día 2: hay 4 células.'), findsOneWidget);
    expect(find.text(retos[division].pasos[1]), findsOneWidget);
  });

  testWidgets('Medio: el dato de un mes se lee solo después de acertarlo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final retos = nivel('medio').retos;
    final meses = retos.indexWhere((r) => r.tipo == 'meses');
    await jugarNivelDesde(tester, nivel('medio'), 0, hasta: meses);
    final primera = retos[meses].preguntas.first;
    await tocar(tester, 'mes-${primera.respuesta}');
    expect(
      find.byKey(Key('vida-dato-oculto-${primera.respuesta}')),
      findsOneWidget,
    );
    await tocar(tester, 'mes-responder');
    expect(find.byKey(Key('vida-dato-${primera.respuesta}')), findsOneWidget);
  });

  testWidgets('se juega en inglés', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester, idioma: 'en');
    await tocar(tester, 'nivel-medio');
    expect(
      find.text('Challenge 1 of ${nivel('medio').retos.length}'),
      findsOneWidget,
    );
    await jugarNivelDesde(tester, nivel('medio'), 0, hasta: 1);
    expect(find.text('Month 1'), findsOneWidget);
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
      for (final n in lab().niveles) {
        await tocar(tester, 'nivel-${n.id}');
        await jugarNivelDesde(tester, n, 0, comprobar: true);
        await omitirSobreSiAparece(tester);
        expect(find.byType(FinJuego), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tocar(tester, 'fin-nivel');
      }
    });
  }
}

/// Juega los retos de [nivel] desde [desde] hasta antes de [hasta], con las
/// respuestas buenas. Con [primeros], se saltan esas jugadas del primer
/// reto, que ya están hechas.
Future<void> jugarNivelDesde(
  WidgetTester tester,
  NivelVida nivel,
  int desde, {
  int? hasta,
  int primeros = 0,
  bool comprobar = false,
}) async {
  for (var i = desde; i < (hasta ?? nivel.retos.length); i++) {
    final reto = nivel.retos[i];
    final jugadas = switch (reto.tipo) {
      'linea' => [
        for (final e in reto.etapas) ['paso-${e.id}'],
      ],
      'meses' => [
        for (final p in reto.preguntas) ['mes-${p.respuesta}', 'mes-responder'],
      ],
      'elegir' => [
        for (final o in reto.opciones.where((o) => o.correcta))
          ['elegir-${o.id}'],
      ],
      'clasificar' => [
        for (final e in reto.elementos) ['grupo-${e.grupo}'],
      ],
      'dividir' => [
        ['dividir-${celulasTras(1)}'],
        for (var k = 2; k < reto.pasos.length; k++) ['dividir-dia'],
        ['dividir-${celulasTras(reto.pasos.length)}'],
        if (reto.preguntaFinal.isNotEmpty)
          ['pregunta-${reto.id}-${reto.respuesta}'],
      ],
      _ => [
        ['pregunta-${reto.id}-${reto.respuesta}'],
      ],
    };
    for (final jugada in jugadas.skip(i == desde ? primeros : 0)) {
      for (final clave in jugada) {
        await tocarClave(tester, clave);
        if (comprobar) expect(tester.takeException(), isNull);
      }
    }
  }
}
