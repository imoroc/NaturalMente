import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/laboratorio_vivo.dart';
import 'package:naturalmente/ui/oscuras.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_cierre.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'oscuras');

  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
    final progreso = await Progreso.abrir();
    final idioma = Idioma(await SharedPreferences.getInstance(), const {});
    await tester.pumpWidget(
      IdiomaScope(
        idioma: idioma,
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(Brightness.light),
            home: OscurasPage(actividad: actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String clave) async {
    final finder = find.byKey(Key(clave));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('montar un experimento justo, regar y observar', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final nivel = actividad.oscuras!.niveles.first;
    final colocar = nivel.retos[0];
    final crecer = nivel.retos[1];
    expect(colocar.tipo, 'colocar', reason: 'Se empieza montando, sin test');
    expect(find.text(colocar.pregunta), findsOneWidget);

    final empezar = find.byKey(const Key('luz-empezar'));
    expect(tester.widget<FilledButton>(empezar).onPressed, isNull);

    // Se arrastra una maceta a su hueco.
    Future<void> arrastrar(String desde, String hasta) async {
      await tester.ensureVisible(find.byKey(Key(desde)));
      await tester.pumpAndSettle();
      final gesto = await tester.startGesture(
        tester.getCenter(find.byKey(Key(desde))),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await gesto.moveTo(tester.getCenter(find.byKey(Key(hasta))));
      await tester.pump();
      await gesto.up();
      await tester.pumpAndSettle();
    }

    await arrastrar('maceta-a', 'sitio-ventana');
    // Y la otra, tocándola y tocando la primera: van juntas.
    await tocar(tester, 'maceta-b');
    await tocar(tester, 'maceta-a');
    await tocar(tester, 'luz-empezar');
    expect(find.text(colocar.frases['ventana']!), findsOneWidget);
    await tocar(tester, 'maceta-b');
    await tocar(tester, 'sitio-armario');
    await tocar(tester, 'luz-empezar');
    expect(find.textContaining(colocar.frases['seca']!), findsOneWidget);

    // Se coge la regadera y se lleva sobre la maceta de la ventana: se
    // inclina sola y el agua cae gota a gota hasta mojar la tierra.
    final escena = tester.getRect(find.byKey(const Key('sitio-ventana')));
    final s = escena.width / 48;
    await tester.ensureVisible(find.byKey(const Key('regadera')));
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('regadera'))),
    );
    for (var i = 0; i < 4; i++) {
      await gesto.moveBy(const Offset(-14.6, 4.5) * s / 4);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Agua: 0 de 2'), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(
      find.text('Agua: 0 de 2'),
      findsOneWidget,
      reason: 'Hace falta que caiga bastante agua',
    );
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Agua: 1 de 2'), findsOneWidget);
    await gesto.up();
    await tester.pumpAndSettle();
    await tocar(tester, 'luz-empezar');
    expect(
      find.textContaining(colocar.frases['agua']!),
      findsOneWidget,
      reason: 'Solo una regada: no sería justo',
    );
    await tocar(tester, 'regadera');
    await tocar(tester, 'maceta-b');
    await tester.tap(empezar);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('check-acierto')), findsOneWidget);
    await tester.pumpAndSettle();
    // Avanza solo, sin «Continuar».
    expect(find.byKey(const Key('continuar-paso')), findsNothing);
    expect(find.text(crecer.pregunta), findsOneWidget);

    // Observar no se evalúa: al acabar los días Natu invita a mirar y se
    // sigue.
    final seguir = find.byKey(const Key('luz-seguir'));
    expect(tester.widget<FilledButton>(seguir).onPressed, isNull);
    for (var d = 0; d < crecer.dias; d++) {
      await tocar(tester, 'dia-mas');
    }
    expect(find.text(crecer.bien), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    await tocar(tester, 'luz-seguir');
    expect(find.text(nivel.retos[2].pregunta), findsOneWidget);
    expect(find.byType(FinJuego), findsNothing);
  });

  testWidgets('en la caja, si falla, el tallo crece por su camino real', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final reto = actividad.oscuras!.niveles[1].retos.first;
    final tabique = reto.caja!.tabiques.single;
    final malo = tabique.huecos.firstWhere(
      (c) => c != huecosDelTallo(reto.caja!)[tabique.fila],
    );
    await tocar(tester, 'hueco-${tabique.fila}-$malo');
    await tocar(tester, 'luz-probar');
    expect(find.text(reto.mal), findsOneWidget);
    final probar = find.byKey(const Key('luz-probar'));
    expect(
      tester.widget<FilledButton>(probar).onPressed,
      isNull,
      reason: 'Hay que cambiar algún hueco antes de volver a probar',
    );
    final bueno = huecosDelTallo(reto.caja!)[tabique.fila];
    await tocar(tester, 'hueco-${tabique.fila}-$bueno');
    await tocar(tester, 'luz-probar');
    expect(
      find.text(actividad.oscuras!.niveles[1].retos[1].pregunta),
      findsOneWidget,
    );
  });

  testWidgets('el camino también se dibuja con el dedo', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final reto = actividad.oscuras!.niveles[1].retos.first;
    final tabique = reto.caja!.tabiques.single;
    final bueno = huecosDelTallo(reto.caja!)[tabique.fila]!;
    final hueco = find.byKey(Key('hueco-${tabique.fila}-$bueno'));
    await tester.ensureVisible(hueco);
    await tester.pumpAndSettle();
    final centro = tester.getCenter(hueco);
    final alto = tester.getSize(hueco).height;
    // Del piso de abajo, por el hueco, al de arriba.
    await tester.dragFrom(
      centro.translate(0, alto * 1.6),
      Offset(0, -alto * 3.2),
    );
    await tester.pumpAndSettle();
    final probar = find.byKey(const Key('luz-probar'));
    expect(tester.widget<FilledButton>(probar).onPressed, isNotNull);
    await tocar(tester, 'luz-probar');
    expect(
      find.text(actividad.oscuras!.niveles[1].retos[1].pregunta),
      findsOneWidget,
    );
  });

  testWidgets('las burbujas cambian al mover la lámpara y la hoja avisa', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final nivel = actividad.oscuras!.niveles.last;
    final elodea = nivel.retos.first;
    await tocar(tester, 'opcion-${elodea.respuesta}');
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    expect(find.text(elodea.pregunta), findsOneWidget);
    // La lámpara se arrastra con el dedo hasta el otro extremo.
    final escena = find.byType(ElodeaViva);
    await tester.ensureVisible(escena);
    await tester.pumpAndSettle();
    final caja = tester.getRect(escena);
    await tester.dragFrom(
      caja.topLeft + Offset(caja.width * .35, caja.height * .4),
      Offset(caja.width * .3, 0),
    );
    await tester.pumpAndSettle();
    final cerca = elodea.medibles.reduce(math.min);
    expect(
      tester.widget<ElodeaViva>(escena).distancia,
      cerca,
      reason: 'La lámpara ha quedado junto al vaso',
    );
    expect(tester.widget<ElodeaViva>(escena).porMinuto, elodea.burbujas[cerca]);
    await tocar(tester, 'lampara-${elodea.medibles.reduce(math.max)}');
    await tocar(tester, 'opcion-${elodea.respuesta}');
    expect(find.text(nivel.retos[1].pregunta), findsOneWidget);
    final hoja = nivel.retos.last;
    for (final reto in nivel.retos.skip(1).take(nivel.retos.length - 2)) {
      await tocar(tester, 'opcion-${reto.respuesta}');
    }
    expect(find.text(hoja.pregunta), findsOneWidget);
    await tocar(tester, 'ficha-tierra');
    await tocar(tester, 'ranura-raices');
    expect(
      find.text(hoja.ingredientes.firstWhere((i) => i.id == 'tierra').aviso),
      findsOneWidget,
    );
    for (final ranura in hoja.ranuras) {
      await tocar(tester, 'ficha-${ranura.respuesta}');
      await tocar(tester, 'ranura-${ranura.id}');
    }
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
  });
}
