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

  testWidgets('Fácil: el tiempo cambia el parque y se toca lo vivo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-facil');
    final nivel = actividad.vivo!.niveles.first;
    expect(find.text('Hoy'), findsOneWidget);
    // Mover el tiempo no es una respuesta.
    await tester.drag(find.byKey(const Key('vivo-tiempo')), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 mes'), findsOneWidget);
    expect(find.text('Seres vivos encontrados: 0 de 5'), findsOneWidget);

    final noVivo = nivel.elementos.firstWhere((e) => !e.vivo);
    await tocarClave(tester, 'parque-${noVivo.id}');
    expect(find.text(noVivo.frase), findsOneWidget);
    final vivo = nivel.elementos.firstWhere((e) => e.vivo);
    await tocarClave(tester, 'parque-${vivo.id}');
    expect(find.text(vivo.frase), findsOneWidget);
    expect(find.text('Seres vivos encontrados: 1 de 5'), findsOneWidget);
  });

  testWidgets('Medio: cuantas menos pistas, más estrellas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-medio');
    final nivel = actividad.vivo!.niveles[1];
    final caso = nivel.casos.first;
    int estrellasEnJuego() => tester
        .widgetList<Icon>(
          find.descendant(
            of: find.byKey(const Key('vivo-en-juego')),
            matching: find.byType(Icon),
          ),
        )
        .where((i) => i.color == const Color(0xFFFACC15))
        .length;
    expect(find.text(caso.pistas.first), findsOneWidget);
    expect(find.text(caso.pistas[1]), findsNothing);
    expect(estrellasEnJuego(), 3);
    // Ver otra pista no es una respuesta, pero cuesta una estrella.
    await tocarClave(tester, 'ver-pista');
    expect(find.text(caso.pistas[1]), findsOneWidget);
    expect(estrellasEnJuego(), 2);
    // Un fallo explica y destapa otra pista; el caso sigue tapado.
    await tocarClave(tester, caso.vivo ? 'veredicto-no-vivo' : 'veredicto-vivo');
    expect(find.text(caso.mal), findsOneWidget);
    expect(find.text(caso.pistas[2]), findsOneWidget);
    expect(find.text(caso.nombre), findsNothing);
    await tocarClave(tester, caso.vivo ? 'veredicto-vivo' : 'veredicto-no-vivo');
    expect(
      find.descendant(
        of: find.byKey(const Key('vivo-estrellas')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('mesa-${nivel.casos[1].id}')), findsOneWidget);
  });

  testWidgets('Difícil: hay que enfocar para ver y el núcleo solo a ×100', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-dificil');
    final muestra = actividad.vivo!.niveles[2].muestras.first;
    expect(find.text('Mueve el enfoque hasta que se vea nítido.'), findsOneWidget);
    final slider = find.byKey(const Key('vivo-enfoque'));
    final rect = tester.getRect(slider);
    // El recorrido útil del deslizador deja un margen a cada lado.
    const margen = 24.0;
    await tester.tapAt(
      Offset(
        rect.left + margen + (rect.width - 2 * margen) * muestra.enfoque,
        rect.center.dy,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mueve el enfoque hasta que se vea nítido.'), findsNothing);
    expect(find.textContaining('Núcleo'), findsNothing);
    await tester.tap(find.text('×100'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Núcleo'), findsOneWidget);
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
