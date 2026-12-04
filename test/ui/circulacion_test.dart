import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/circulacion.dart';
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

  /// Desliza [clave] en vertical, como un dedo que la empuja.
  Future<void> deslizar(WidgetTester tester, String clave, double dy) async {
    final finder = find.byKey(Key(clave));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.drag(finder, Offset(0, dy));
    await tester.pumpAndSettle();
  }

  /// Toca lo que resuelve [paso].
  Future<void> resolver(WidgetTester tester, PasoSangre paso) async {
    if (paso.tipo == 'parada') {
      for (final s in [...paso.salen, ...paso.entran]) {
        await tocar(tester, 'carga-$s');
      }
      return;
    }
    await tocar(tester, switch (paso.tipo) {
      'ruta' => 'ruta-${paso.respuesta}',
      'aparato' => 'aparato-${paso.respuesta}',
      'diafragma' => 'diafragma-${paso.respuesta}',
      _ => 'opcion-${paso.respuesta}',
    });
  }

  testWidgets(
    'Medio: el glóbulo rojo se arrastra por el mapa hasta su destino y el '
    'oxígeno y el CO₂ cruzan la pared',
    (tester) async {
      await abrir(tester);
      await tocar(tester, 'nivel-medio');
      final medio = niveles[1];
      expect(dice(medio.pasos[0].pregunta), findsOneWidget);

      await arrastrar(
        tester,
        find.byKey(const ValueKey('globulo')),
        find.byKey(const Key('mapa-musculo')),
      );
      expect(
        dice(medio.pasos[0].mal),
        findsOneWidget,
        reason: 'Va sin oxígeno',
      );

      await arrastrar(
        tester,
        find.byKey(const ValueKey('globulo')),
        find.byKey(const Key('mapa-pulmones')),
      );
      final parada = medio.pasos[1];
      expect(dice(parada.pregunta), findsOneWidget);
      expect(find.byKey(const ValueKey('pared-intercambio')), findsOneWidget);

      final o2 = find.byKey(const Key('carga-o2'));
      final antes = tester.getCenter(o2).dy;
      await deslizar(tester, 'carga-o2', 120);
      expect(dice(parada.parcial), findsOneWidget);
      expect(
        tester.getCenter(o2).dy,
        greaterThan(antes),
        reason: 'El oxígeno baja a la sangre',
      );

      await deslizar(tester, 'carga-co2', -120);
      expect(dice(medio.pasos[2].pregunta), findsOneWidget);

      // También se puede tocar el sitio en el propio mapa.
      await tocar(tester, 'mapa-corazon');
      expect(dice(medio.pasos[3].pregunta), findsOneWidget);
    },
  );

  testWidgets('Medio: el diafragma se desliza hacia abajo para coger aire', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = niveles[1];
    for (final paso in medio.pasos.where((p) => p.tipo != 'diafragma')) {
      await resolver(tester, paso);
    }
    final pecho = find.byKey(const ValueKey('pecho-diafragma'));
    await tester.ensureVisible(pecho);
    await tester.pumpAndSettle();
    await tester.drag(pecho, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(dice(medio.pasos.last.pregunta), findsOneWidget);
  });

  testWidgets('Difícil: el riñón se queda con los desechos, y en el músculo '
      'cruzan cuatro cosas', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final dificil = niveles[2];
    var i = 0;
    while (dificil.pasos[i].lugar != 'rinon' ||
        dificil.pasos[i].tipo != 'parada') {
      await resolver(tester, dificil.pasos[i]);
      i++;
    }
    final rinon = dificil.pasos[i];
    expect(
      find.byKey(const Key('carga-co2')),
      findsNothing,
      reason: 'El CO₂ ya salió en los pulmones',
    );
    final nutrientes = find.byKey(const Key('carga-nutrientes'));
    final antes = tester.getCenter(nutrientes);
    await tocar(tester, 'carga-nutrientes');
    expect(dice(rinon.frases['nutrientes']!), findsOneWidget);
    expect(tester.getCenter(nutrientes), antes, reason: 'Un fallo no la mueve');

    await deslizar(tester, 'carga-desechos', -120);
    expect(dice(dificil.pasos[i + 1].pregunta), findsOneWidget);
    await tocar(tester, 'aparato-excretor');

    final musculo = dificil.pasos[i + 2];
    expect(musculo.lugar, 'musculo');
    expect(musculo.cruces, 4);
    final orden = [...musculo.salen, ...musculo.entran];
    for (final s in orden.take(3)) {
      await tocar(tester, 'carga-$s');
      expect(dice(musculo.parcial), findsOneWidget);
    }
    await tocar(tester, 'carga-${orden.last}');
    expect(dice(dificil.pasos[i + 3].pregunta), findsOneWidget);
  });
}
