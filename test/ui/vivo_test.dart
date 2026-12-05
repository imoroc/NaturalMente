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
import 'package:naturalmente/ui/texto.dart';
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
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(escala)),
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
    await tester.drag(
      find.byKey(const Key('vivo-tiempo')),
      const Offset(400, 0),
    );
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

  testWidgets('Medio: se arrastra la cosa o se toca la respuesta', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-medio');
    final casos = actividad.vivo!.niveles[1].casos;
    // Los casos salen barajados: el primero es el que está en la mesa.
    final primero = casos.firstWhere(
      (c) => find.byKey(ValueKey('mesa-${c.id}')).evaluate().isNotEmpty,
    );
    // Un fallo explica y la cosa no cambia.
    await tocarClave(
      tester,
      primero.vivo ? 'veredicto-no-vivo' : 'veredicto-vivo',
    );
    expect(find.text(primero.mal), findsOneWidget);
    expect(find.byKey(ValueKey('mesa-${primero.id}')), findsOneWidget);

    // Arrastrar la tarjeta a su zona es lo mismo que tocarla.
    final tarjeta = find.byKey(ValueKey('mesa-${primero.id}'));
    final zona = find.byKey(
      Key(primero.vivo ? 'veredicto-vivo' : 'veredicto-no-vivo'),
    );
    await tester.ensureVisible(zona);
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(tester.getCenter(tarjeta));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(tester.getCenter(zona));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('mesa-${primero.id}')), findsNothing);
    expect(
      casos.where(
        (c) => find.byKey(ValueKey('mesa-${c.id}')).evaluate().isNotEmpty,
      ),
      hasLength(1),
    );
  });

  testWidgets('Difícil: hay que enfocar para ver y el núcleo solo a ×100', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocarClave(tester, 'nivel-dificil');
    final muestra = actividad.vivo!.niveles[2].muestras.first;
    expect(
      find.text('Mueve el enfoque hasta que se vea nítido.'),
      findsOneWidget,
    );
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
    expect(
      find.text('Mueve el enfoque hasta que se vea nítido.'),
      findsNothing,
    );
    // La clave se rellena al observar: las células ya se ven, el núcleo
    // solo a ×100.
    String clave(String id) =>
        tester.widget<Texto>(find.byKey(Key('clave-$id'))).data;
    expect(clave('celulas'), 'Sí');
    expect(clave('nucleo'), '?');
    await tester.tap(find.text('×100'));
    await tester.pumpAndSettle();
    expect(clave('nucleo'), muestra.nucleo ? 'Sí' : 'No');
    expect(clave('absorbe'), '?');
    await tocarClave(tester, 'observar-alimento');
    expect(clave('absorbe'), muestra.alimento == 'absorbe' ? 'Sí' : 'No');
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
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
