import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos_laboratorio_sentidos.dart';
import 'package:naturalmente/ui/sentidos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'sentidos');
  final niveles = actividad.sentidos!.niveles;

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
            home: SentidosPage(actividad: actividad),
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

  testWidgets('Fácil: lo que se nota se arrastra a la parte del cuerpo, en '
      'el dibujo o en su tarjeta', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final facil = niveles[0];
    final tambor = facil.pasos[0];

    await arrastrar(
      tester,
      find.byKey(const ValueKey('estimulo')),
      find.byKey(const Key('sentido-vista')),
    );
    expect(dice(tambor.frases['vista']!), findsOneWidget);

    // Se puede soltar en el propio dibujo: en una oreja.
    await arrastrar(
      tester,
      find.byKey(const ValueKey('estimulo')),
      find.byKey(const Key('sentido-oido-zona-1')),
    );
    expect(dice(facil.pasos[1].pregunta), findsOneWidget);

    // O tocar la parte en el dibujo.
    await tocar(tester, 'sentido-olfato-zona');
    expect(dice(facil.pasos[2].pregunta), findsOneWidget);
  });

  testWidgets('Medio: la prueba de la nariz tapada pide comparar con y sin '
      'pinza antes de contestar', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = niveles[1];
    for (final paso in medio.pasos.take(3)) {
      await tocar(tester, 'sentido-${paso.respuesta}');
    }
    expect(dice(medio.pasos[3].pregunta), findsOneWidget);
    expect(find.byKey(const Key('opcion-olfato')), findsNothing);

    await tocar(tester, 'trozo-1');
    expect(find.text('¡Dulce y con olor a fruta! Es manzana.'), findsOneWidget);
    await tocar(tester, 'trozo-2');
    expect(
      find.byKey(const Key('opcion-olfato')),
      findsNothing,
      reason: 'Todavía no ha probado con la pinza',
    );
    await tocar(tester, 'pinza');
    await tocar(tester, 'trozo-1');
    expect(find.text('Crujiente y fresquito… ¡no sé qué es!'), findsOneWidget);
    expect(dice(medio.pasos[3].pregunta), findsOneWidget);
    await tocar(tester, 'opcion-olfato');

    // El compás, con las puntas a 1 cm: se lleva a la yema del dedo (dos
    // puntas) y se toca la espalda (una). Comparar deja contestar.
    await arrastrar(
      tester,
      find.byKey(const ValueKey('compas')),
      find.byKey(const Key('zona-yema')),
    );
    expect(find.text('Notas dos puntas'), findsOneWidget);
    expect(find.byKey(const Key('opcion-sensores')), findsNothing);
    await tocar(tester, 'zona-brazo');
    expect(
      find.byKey(const Key('opcion-sensores')),
      findsOneWidget,
      reason: 'Ya hay un sitio con dos puntas y otro con una',
    );
    expect(find.text('Notas una punta'), findsOneWidget);
  });

  testWidgets('Difícil: la regla se atrapa al apoyar el dedo y mide el '
      'tiempo de reacción', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    // El botón grande está dentro de la zona que atrapa la regla.
    final regla = find.text('¡Atrápala!');
    final soltar = find.byKey(const Key('regla-soltar'));

    // Antes de que caiga, atraparla es adelantarse y no cuenta.
    await tocar(tester, 'regla-soltar');
    expect(find.byKey(const Key('opcion-camino')), findsOneWidget);
    expect(find.text('Se te ha escapado y ha caído entera.'), findsOneWidget);

    await tester.ensureVisible(soltar);
    await tester.pumpAndSettle();
    await tester.tap(soltar);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(regla, warnIfMissed: false);
    await tester.pump();
    expect(
      find.text('¡Te has adelantado! Espera a ver caer la regla.'),
      findsOneWidget,
    );

    await tester.ensureVisible(soltar);
    await tester.pumpAndSettle();
    await tester.tap(soltar);
    await tester.pump();
    // La espera es de 1 a 3 segundos: se atrapa en cuanto empieza a caer.
    double caida() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<PintorRegla>()
        .single
        .caida;
    for (var i = 0; i < 200 && caida() == 0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(caida(), greaterThan(0));
    await tester.tap(regla, warnIfMissed: false);
    await tester.pump();
    expect(find.textContaining('La has atrapado a'), findsOneWidget);
    // La que se escapó es el intento 1; adelantarse no cuenta.
    expect(find.textContaining('Intento 2'), findsOneWidget);
    expect(find.textContaining('Intento 3'), findsNothing);
  });
}
