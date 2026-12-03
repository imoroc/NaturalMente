import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/ui/fin_juego.dart';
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

  testWidgets('las dos macetas en el mismo sitio no sirven para comparar', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final nivel = actividad.oscuras!.niveles.first;
    final colocar = nivel.retos.first;

    final empezar = find.byKey(const Key('luz-empezar'));
    expect(tester.widget<FilledButton>(empezar).onPressed, isNull);
    await tocar(tester, 'maceta-a-ventana');
    await tocar(tester, 'maceta-b-ventana');
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    await tocar(tester, 'luz-empezar');
    expect(find.text(colocar.frases['ventana']!), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsNothing);

    await tocar(tester, 'maceta-b-armario');
    await tester.tap(empezar);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('check-acierto')), findsOneWidget);
    await tester.pumpAndSettle();
    // Avanza solo, sin «Continuar».
    expect(find.byKey(const Key('continuar-paso')), findsNothing);
    expect(find.text(nivel.retos[1].pregunta), findsOneWidget);

    // No se puede medir hasta el último día.
    final alta = find.byKey(const Key('alta-b'));
    expect(tester.widget<OutlinedButton>(alta).onPressed, isNull);
    for (var d = 0; d < nivel.retos[1].dias; d++) {
      await tocar(tester, 'dia-mas');
    }
    expect(tester.widget<OutlinedButton>(alta).onPressed, isNotNull);
    await tocar(tester, 'alta-a');
    expect(find.text(nivel.retos[1].mal), findsOneWidget);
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

  testWidgets('la elodea pide medir antes de responder y la hoja avisa', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final nivel = actividad.oscuras!.niveles.last;
    final elodea = nivel.retos.first;
    await tocar(tester, 'opcion-${elodea.respuesta}');
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    expect(find.text(elodea.pregunta), findsOneWidget);
    for (final d in const [10, 30, 50]) {
      await tocar(tester, 'lampara-$d');
      await tocar(tester, 'contar');
    }
    expect(
      find.text('A 50 cm: ${elodea.burbujas[50]} burbujas en un minuto'),
      findsOneWidget,
    );
    await tocar(tester, 'opcion-${elodea.respuesta}');
    for (final reto in nivel.retos.skip(1).take(2)) {
      await tocar(tester, 'opcion-${reto.respuesta}');
    }
    final hoja = nivel.retos[3];
    for (final id in ['luz', 'agua', 'co2', 'azucar']) {
      await tocar(tester, 'ingrediente-$id');
    }
    await tocar(tester, 'fabricar');
    expect(
      find.text(hoja.ingredientes.firstWhere((i) => i.id == 'azucar').aviso),
      findsOneWidget,
    );
    await tocar(tester, 'ingrediente-azucar');
    await tocar(tester, 'fabricar');
    for (final id in ['azucar', 'oxigeno']) {
      await tocar(tester, 'producto-$id');
    }
    await tocar(tester, 'comprobar-productos');
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
  });
}
