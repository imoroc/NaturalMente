import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/circulacion.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'organos');
  final niveles = actividad.circulacion!.niveles;

  /// Abre el juego en una pantalla baja, para que la página se desplace.
  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 700));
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
            home: CirculacionPage(actividad: actividad),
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

  /// Arrastra [desde] hasta [hasta] con un gesto lento, como un dedo.
  Future<void> arrastrar(
    WidgetTester tester,
    Finder desde,
    Finder hasta,
  ) async {
    await tester.ensureVisible(desde);
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(tester.getCenter(desde));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(0, 20));
    await tester.pump();
    await gesto.moveTo(tester.getCenter(hasta));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
  }

  Finder dice(String frase) =>
      find.textContaining(frase.length > 40 ? frase.substring(0, 40) : frase);

  testWidgets('Medio: el glóbulo rojo se arrastra hasta su destino y la '
      'carga, hasta la sangre', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = niveles[1];
    expect(dice(medio.pasos[0].pregunta), findsOneWidget);

    await arrastrar(
      tester,
      find.byKey(const ValueKey('globulo')),
      find.byKey(const Key('ruta-musculo')),
    );
    expect(dice(medio.pasos[0].mal), findsOneWidget, reason: 'Va sin oxígeno');

    await arrastrar(
      tester,
      find.byKey(const ValueKey('globulo')),
      find.byKey(const Key('ruta-pulmones')),
    );
    final parada = medio.pasos[1];
    expect(dice(parada.pregunta), findsOneWidget);

    await arrastrar(
      tester,
      find.byKey(const Key('carga-o2')),
      find.byKey(const ValueKey('sangre-vaso')),
    );
    expect(dice(medio.pasos[2].pregunta), findsOneWidget);
  });

  testWidgets('Medio: el diafragma se desliza hacia abajo para coger aire', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = niveles[1];
    for (final paso in medio.pasos.where((p) => p.tipo != 'diafragma')) {
      await tocar(
        tester,
        paso.tipo == 'parada'
            ? 'carga-${paso.respuestas.single}'
            : 'ruta-${paso.respuesta}',
      );
    }
    final pecho = find.byKey(const ValueKey('pecho-natu'));
    await tester.ensureVisible(pecho);
    await tester.pumpAndSettle();
    await tester.fling(pecho, const Offset(0, 120), 800);
    await tester.pumpAndSettle();
    expect(dice(medio.pasos.last.pregunta), findsOneWidget);
  });

  testWidgets('Difícil: en el riñón se suelta en el órgano, y en el músculo '
      'hace falta recoger las dos cosas', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final dificil = niveles[2];
    var i = 0;
    while (dificil.pasos[i].lugar != 'rinon' ||
        dificil.pasos[i].tipo != 'parada') {
      final paso = dificil.pasos[i];
      await tocar(tester, switch (paso.tipo) {
        'parada' => 'carga-${paso.respuestas.single}',
        'aparato' => 'aparato-${paso.respuesta}',
        _ => 'opcion-${paso.respuesta}',
      });
      i++;
    }
    expect(
      find.byKey(const Key('carga-co2')),
      findsNothing,
      reason: 'Solo se puede dejar lo que lleva la sangre',
    );
    await arrastrar(
      tester,
      find.byKey(const Key('carga-desechos')),
      find.byKey(const ValueKey('organo-rinon')),
    );
    expect(dice(dificil.pasos[i + 1].pregunta), findsOneWidget);
    await tocar(tester, 'aparato-excretor');

    final musculo = dificil.pasos[i + 2];
    expect(musculo.respuestas, hasLength(2));
    await tocar(tester, 'carga-${musculo.respuestas.first}');
    expect(dice(musculo.parcial), findsOneWidget);
    expect(
      find.byKey(Key('carga-${musculo.respuestas.first}')),
      findsNothing,
      reason: 'Lo ya recogido sale de la bandeja',
    );
    await tocar(tester, 'carga-${musculo.respuestas.last}');
    expect(dice(dificil.pasos[i + 3].pregunta), findsOneWidget);
  });
}
