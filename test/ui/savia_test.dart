import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/savia.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'savia');
  final niveles = actividad.savia!.niveles;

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
            home: SaviaPage(actividad: actividad),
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

  testWidgets('Fácil: la regadera se lleva a la tierra y el agua se sigue '
      'tocando la planta en orden', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final facil = niveles[0];
    final regar = facil.pasos[0];

    await arrastrar(
      tester,
      find.byKey(const ValueKey('regadera')),
      find.byKey(const Key('riego-hojas')),
    );
    expect(dice(regar.frases['hojas']!), findsOneWidget);

    await arrastrar(
      tester,
      find.byKey(const ValueKey('regadera')),
      // Vale soltarla sobre el dibujo, no solo sobre el rótulo.
      find.byKey(const Key('riego-tierra-zona')),
    );
    final camino = facil.pasos[1];
    expect(dice(camino.pregunta), findsOneWidget);

    await tocar(tester, 'parte-tallo');
    expect(dice(camino.frases['tallo']!), findsOneWidget);
    await tocar(tester, 'parte-raiz');
    expect(dice(camino.parcial), findsOneWidget);
    // El tallo se puede tocar en el dibujo aunque las hojas lo rodeen.
    await tocar(tester, 'parte-tallo-zona');
    expect(dice(camino.parcial), findsOneWidget);
    await tocar(tester, 'parte-hojas');
    expect(dice(facil.pasos[2].pregunta), findsOneWidget);

    // Elegir el colorante no es responder.
    await tocar(tester, 'colorante-rojo');
    expect(dice(facil.pasos[2].pregunta), findsOneWidget);
    await tocar(tester, 'prediccion-tenido');
    expect(dice(facil.pasos[3].pregunta), findsOneWidget);
  });

  testWidgets('Medio: el apio se corta deslizando el dedo y entonces '
      'aparecen las respuestas', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final apio = niveles[1].pasos[0];
    expect(find.byKey(const Key('opcion-tubos')), findsNothing);

    final tallo = find.byKey(const ValueKey('apio'));
    await tester.ensureVisible(tallo);
    await tester.pumpAndSettle();
    await tester.drag(tallo, const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cortar')), findsNothing);
    expect(dice(apio.pregunta), findsOneWidget, reason: 'Cortar no se evalúa');

    await tocar(tester, 'opcion-tubos');
    expect(dice(niveles[1].pasos[1].pregunta), findsOneWidget);
  });

  testWidgets('Difícil: la gota de agua se arrastra a los vasos del tallo', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final dificil = niveles[2];

    await arrastrar(
      tester,
      find.byKey(const ValueKey('gota-savia')),
      find.byKey(const Key('vaso-floema')),
    );
    expect(dice(dificil.pasos[0].frases['floema']!), findsOneWidget);
    await arrastrar(
      tester,
      find.byKey(const ValueKey('gota-savia')),
      find.byKey(const Key('vaso-xilema')),
    );
    expect(dice(dificil.pasos[1].pregunta), findsOneWidget);
  });
}
