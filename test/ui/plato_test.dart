import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/plato.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';
import 'soporte_cierre.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'plato');
  final juego = actividad.plato!;
  late Progreso progreso;

  Future<void> abrir(
    WidgetTester tester, {
    Size tamano = const Size(400, 760),
    String idioma = 'es',
    double escala = 1,
  }) async {
    await tester.binding.setSurfaceSize(tamano);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'idioma': idioma,
    });
    progreso = await Progreso.abrir();
    // Una página nueva en cada apertura, sin la partida anterior.
    await tester.pumpWidget(const SizedBox());
    final traducciones = (jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map).cast<String, String>();
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(await SharedPreferences.getInstance(), traducciones),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(escala)),
              child: child!,
            ),
            home: PlatoPage(actividad: actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// El paso que está en pantalla.
  String pasoActual() => [
    for (final n in juego.niveles)
      for (final p in n.pasos)
        if (find.byKey(ValueKey('plato-paso-${p.id}')).evaluate().isNotEmpty)
          p.id,
  ].first;

  /// Juega bien los pasos hasta llegar al paso [id].
  Future<void> llegarA(WidgetTester tester, String nivel, String id) async {
    final pasos = juego.niveles.firstWhere((n) => n.id == nivel).pasos;
    while (pasoActual() != id) {
      final paso = pasos.firstWhere((p) => p.id == pasoActual());
      await jugarPasoPlato(tester, actividad, paso);
    }
  }

  testWidgets('Fácil: lo que se arrastra a su sitio se queda guardado allí', (
    tester,
  ) async {
    await abrir(tester);
    await tocarClave(tester, 'nivel-facil');
    await llegarA(tester, 'facil', 'bollo');

    // En la fiambrera de cada día no se queda.
    await tocarClave(tester, 'destino-cada-dia');
    expect(find.byKey(const ValueKey('guardado-bollo')), findsNothing);

    // Arrastrado al tarro de los caprichos, sí.
    final alimento = find.byKey(const ValueKey('alimento-bollo'));
    await tester.ensureVisible(alimento);
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(tester.getCenter(alimento));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(0, 20));
    await tester.pump();
    await gesto.moveTo(
      tester.getCenter(find.byKey(const Key('destino-de-vez-en-cuando'))),
    );
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guardado-bollo')), findsOneWidget);
    expect(pasoActual(), isNot('bollo'), reason: 'Sigue solo tras acertar');
    expect(find.byKey(const Key('plato-aprendido')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Difícil: tocar una fila que no está en rojo explica por qué, '
      'con los números del idioma', (tester) async {
    for (final (idioma, texto) in const [
      ('es', '0,7\u00A0g de sal en 100\u00A0g no pasa de 1,5\u00A0g'),
      ('en', '0.7\u00A0g of salt per 100\u00A0g is not over 1.5\u00A0g'),
    ]) {
      await abrir(tester, idioma: idioma);
      await tocarClave(tester, 'nivel-dificil');
      // Los cuatro primeros pasos son las etiquetas, barajadas.
      while (pasoActual() != 'semaforo-galletas') {
        final paso = juego.niveles.last.pasos.firstWhere(
          (p) => p.id == pasoActual(),
        );
        await jugarPasoPlato(tester, actividad, paso);
      }
      await tocarClave(tester, 'fila-sal');
      expect(find.textContaining(texto), findsOneWidget);
      await tocarClave(tester, 'fila-grasas');
      expect(find.byKey(const Key('fila-grasas')), findsOneWidget);
      await tocarClave(tester, 'fila-saturadas');
      await tocarClave(tester, 'fila-azucares');
      expect(pasoActual(), isNot('semaforo-galletas'));
      expect(tester.takeException(), isNull);
    }
  });

  for (final (tamano, idioma, escala) in const [
    (Size(360, 640), 'es', 1.0),
    (Size(1024, 768), 'en', 1.3),
  ]) {
    testWidgets('se juegan los tres niveles en $tamano ($idioma, x$escala)', (
      tester,
    ) async {
      await abrir(tester, tamano: tamano, idioma: idioma, escala: escala);
      for (final nivel in juego.niveles) {
        await tocarClave(tester, 'nivel-${nivel.id}');
        await jugarNivel(tester, actividad, nivel.id);
        await seguirExplorando(tester);
        expect(progreso.nivelJuegoHecho(actividad, nivel.id), isTrue);
        await tocarClave(tester, 'plato-cambiar-nivel');
      }
      expect(progreso.fichaDesbloqueada('merienda'), isTrue);
      expect(progreso.fichaDesbloqueada('plato-equilibrado'), isTrue);
      expect(progreso.fichaDesbloqueada('etiqueta'), isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
