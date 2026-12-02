import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/vivo.dart';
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
    actividad = catalogo.actividades.firstWhere((a) => a.id == 'vivo');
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
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(escala),
              ),
              child: child!,
            ),
            home: VivoPage(actividad: actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no se puede decidir sin hacer las pruebas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-facil');
    final cosa = actividad.vivo!.niveles.first.cosas.first;
    FilledButton decision() => tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('decision-vivo')),
        matching: find.byType(FilledButton),
        matchRoot: true,
      ),
    );
    expect(decision().onPressed, isNull);
    await tocarClave(tester, 'prueba-comer');
    // Hacer una prueba muestra lo que pasa, pero no es una respuesta.
    expect(find.text(cosa.resultados['comer']!.frase), findsOneWidget);
    expect(decision().onPressed, isNull);
    await tocarClave(tester, 'prueba-reaccionar');
    await tocarClave(tester, 'prueba-crecer');
    expect(decision().onPressed, isNotNull);

    // Una decisión equivocada explica y no pasa a la siguiente cosa.
    await tocarClave(tester, cosa.vivo ? 'decision-no-vivo' : 'decision-vivo');
    expect(find.text(cosa.mal), findsOneWidget);
    expect(find.byKey(ValueKey('mesa-${cosa.id}')), findsOneWidget);
  });

  testWidgets('Medio: después de decidir, el porqué', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-medio');
    final cosa = actividad.vivo!.niveles[1].cosas.first;
    for (final prueba in actividad.vivo!.niveles[1].pruebas) {
      await tocarClave(tester, 'prueba-$prueba');
    }
    await tocarClave(tester, cosa.vivo ? 'decision-vivo' : 'decision-no-vivo');
    expect(find.byKey(ValueKey('porque-${cosa.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('mesa-${cosa.id}')), findsOneWidget);
    await tocarClave(tester, 'porque-${cosa.porque!.respuesta}');
    expect(
      find.byKey(ValueKey('mesa-${actividad.vivo!.niveles[1].cosas[1].id}')),
      findsOneWidget,
    );
  });

  testWidgets('Difícil: el microscopio enseña las pistas para clasificar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-dificil');
    expect(find.byKey(const Key('vivo-microscopio')), findsNothing);
    await tocarClave(tester, 'observar-microscopio');
    expect(find.byKey(const Key('vivo-microscopio')), findsOneWidget);
    await tocarClave(tester, 'observar-alimento');
    expect(find.byKey(const Key('vivo-alimento')), findsOneWidget);
    expect(find.byKey(const Key('reino-no-vivo')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('reino-'),
      ),
      findsNWidgets(6),
    );
  });

  for (final (size, idioma, escala) in [
    (const Size(360, 640), 'es', 1.0),
    (const Size(320, 640), 'en', 1.3),
    (const Size(1024, 768), 'en', 1.3),
  ]) {
    testWidgets('se juegan los tres niveles en $size ($idioma, x$escala)', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await abrir(tester, escala: escala, idioma: idioma);
      for (final nivel in actividad.vivo!.niveles) {
        await tocarClave(tester, 'nivel-${nivel.id}');
        await jugarNivel(tester, actividad, nivel.id);
        await omitirSobreSiAparece(tester);
        expect(find.byType(FinJuego), findsOneWidget, reason: nivel.id);
        expect(progreso.nivelJuegoHecho(actividad, nivel.id), isTrue);
        expect(tester.takeException(), isNull);
        if (nivel.id != 'dificil') await tocarClave(tester, 'fin-nivel');
      }
    });
  }
}
