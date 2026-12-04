import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/germinacion.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere(
    (a) => a.id == 'germinacion',
  );
  final niveles = actividad.germinacion!.niveles;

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
            home: GerminacionPage(actividad: actividad),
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

  Finder dice(String frase) => find.textContaining(frase.substring(0, 40));

  testWidgets('Medio: la lámpara no arregla la maceta; la herramienta buena, '
      'arrastrada hasta ella, sí', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = niveles[1];
    final reto = medio.retos.first;
    expect(dice(reto.pregunta), findsOneWidget);

    await tocar(tester, 'herramienta-luz');
    final luz = medio.herramientas.firstWhere((h) => h.id == 'luz');
    expect(dice(luz.frase), findsOneWidget, reason: 'Pasan los días y nada');
    expect(dice(reto.pregunta), findsNothing);

    await tocar(tester, 'lupa');
    expect(find.byIcon(Icons.zoom_out_rounded), findsOneWidget);

    final herramienta = find.byKey(Key('herramienta-${reto.respuesta}'));
    final maceta = find.byKey(const Key('maceta-huerto'));
    await tester.ensureVisible(herramienta);
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(tester.getCenter(herramienta));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(tester.getCenter(maceta));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(dice(medio.retos[1].pregunta), findsOneWidget);
    expect(
      find.byIcon(Icons.search_rounded),
      findsOneWidget,
      reason: 'Cada maceta empieza sin la lupa',
    );
  });

  testWidgets('Difícil: la raíz se predice arrastrando, también hacia abajo '
      'dentro de una página que se desplaza', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final dificil = niveles[2];
    final germinador = find.byKey(const Key('germinador-cristal'));
    await tester.ensureVisible(germinador);
    await tester.pumpAndSettle();

    await tester.drag(germinador, const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(
      dice(dificil.retos[0].recta),
      findsOneWidget,
      reason: 'Tumbado, seguir recta es ir a la izquierda',
    );

    await tester.drag(germinador, const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(dice(dificil.retos[1].pregunta), findsOneWidget);
  });

  testWidgets('Difícil: las marcas de los cotiledones no pueden ir igualadas', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final dificil = niveles[2];
    await tocar(tester, 'raiz-abajo');
    await tocar(tester, 'raiz-abajo');
    final surco = dificil.retos[2];
    await tocar(tester, 'opcion-${surco.respuesta}');
    final reto = dificil.retos[3];
    expect(reto.tipo, 'cotiledones');

    await tocar(tester, 'germinador-dias');
    expect(dice(reto.igual), findsOneWidget);
    await tocar(tester, 'altura-cero-mas');
    await tocar(tester, 'altura-cero-mas');
    await tocar(tester, 'altura-uno-mas');
    await tocar(tester, 'germinador-dias');
    expect(dice(reto.mal), findsOneWidget);
    await tocar(tester, 'altura-cero-menos');
    await tocar(tester, 'altura-cero-menos');
    await tocar(tester, 'altura-dos-mas');
    await tocar(tester, 'altura-dos-mas');
    await tocar(tester, 'germinador-dias');
    expect(dice(dificil.retos[4].pregunta), findsOneWidget);
  });
}
