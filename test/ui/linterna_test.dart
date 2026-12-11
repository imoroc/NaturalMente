import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/linterna.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'linterna');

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
            home: LinternaPage(actividad: actividad),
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

  testWidgets('el dibujo se ve entero y tocar donde no hay nada no evalúa', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final escena = find.byKey(const Key('linterna-escena'));
    await tester.ensureVisible(escena);
    await tester.pumpAndSettle();
    final rect = tester.getRect(escena);

    await tester.tapAt(rect.topLeft + const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ahí no hay nada de la lista. Prueba en otra parte del dibujo.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('check-acierto')), findsNothing);
  });

  testWidgets('tocar otra cosa explica qué es; lo buscado se enciende', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final objetivos = actividad.linterna!.niveles.first.escenas.first.objetivos;
    final cabeza = objetivos.first;
    final tronco = objetivos[1];

    await tocar(tester, 'zona-${tronco.id}-0');
    expect(find.text(tronco.aviso), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsNothing);

    final zona = find.byKey(Key('zona-${cabeza.id}-0'));
    await tester.tap(zona);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('check-acierto')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text(cabeza.como), findsOneWidget);
    expect(find.byType(FinJuego), findsNothing);
  });

  testWidgets('al terminar una escena se pasa sola a la siguiente', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final escena = actividad.linterna!.niveles.last.escenas.first;
    for (final objetivo in escena.objetivos) {
      await tocar(tester, 'zona-${objetivo.id}-0');
    }
    expect(find.byKey(const Key('continuar-paso')), findsNothing);
    expect(find.text('Escenas: 1 de 3'), findsOneWidget);
    expect(
      find.byKey(
        Key(
          'objetivo-${actividad.linterna!.niveles.last.escenas[1].objetivos.first.id}',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('el visor se arrastra sin evaluar y «Señalar aquí» evalúa', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final escena = find.byKey(const Key('linterna-escena'));
    await tester.ensureVisible(escena);
    await tester.pumpAndSettle();
    final rect = tester.getRect(escena);
    final cabeza =
        actividad.linterna!.niveles.first.escenas.first.objetivos.first;
    final destino = Offset(
      rect.left + cabeza.zonas.first.x * rect.width,
      rect.top + cabeza.zonas.first.y * rect.height,
    );
    // Arrastrar el visor desde el centro hasta la cabeza: no se evalúa.
    final gesto = await tester.startGesture(rect.center);
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(destino);
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    expect(tester.getCenter(find.byKey(const Key('linterna-visor'))), destino);
    expect(find.text(cabeza.como), findsNothing);

    await tocar(tester, 'linterna-senalar');
    expect(find.text(cabeza.como), findsOneWidget);
  });

  testWidgets('los rayos X conservan el encuadre del visor y de la ventana', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final escena = find.byKey(const Key('linterna-escena'));
    final visor = find.byKey(const Key('linterna-visor'));
    final rayos = find.byWidgetPredicate(
      (widget) => widget is IlustracionLinterna && widget.dentro,
    );
    final objetivo =
        actividad.linterna!.niveles[1].escenas.first.objetivos.first;
    final zona = objetivo.zonas.first;
    await tocar(tester, 'zona-${objetivo.id}-0');
    // La imagen ampliada lleva el mismo punto al centro del visor.
    final ampliada = tester.getRect(rayos);
    final puntoAmpliado =
        ampliada.topLeft +
        Offset(zona.x * ampliada.width, zona.y * ampliada.height);
    expect((puntoAmpliado - tester.getCenter(visor)).distance, lessThan(.01));

    final ventana = find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is IlustracionLinterna && !widget.dentro,
      ),
      matching: find.byType(ClipPath),
    );
    final cuerpo = tester.getRect(escena);
    final rect = tester.getRect(ventana);
    expect(rect.size, cuerpo.size);
    final recorte = tester
        .widget<ClipPath>(ventana)
        .clipper!
        .getClip(rect.size);
    expect(
      recorte.contains(Offset(zona.x * rect.width, zona.y * rect.height)),
      isTrue,
    );
    expect(recorte.contains(const Offset(2, 2)), isFalse);
  });

  testWidgets(
    'al acertar se ve la explicación y lo siguiente que hay que señalar',
    (tester) async {
      await abrir(tester);
      await tocar(tester, 'nivel-medio');
      final objetivos = actividad.linterna!.niveles[1].escenas.first.objetivos;
      String mision() =>
          tester.widget<Texto>(find.byKey(const Key('linterna-pregunta'))).data;
      // Se pregunta para qué sirve y la lista no dice el nombre.
      expect(mision(), objetivos.first.pregunta);
      expect(find.text(objetivos.first.nombre), findsNothing);
      await tocar(tester, 'zona-${objetivos.first.id}-0');
      // Natu explica lo encontrado, la lista ya lo nombra y la tarjeta pide
      // lo siguiente.
      expect(find.text(objetivos.first.como), findsOneWidget);
      expect(find.text(objetivos.first.nombre), findsWidgets);
      expect(mision(), objetivos[1].pregunta);
    },
  );

  testWidgets('Medio: el brazo se dobla arrastrando y el músculo se señala '
      'después', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    final medio = actividad.linterna!.niveles[1];
    for (final escena in medio.escenas.take(2)) {
      for (final objetivo in escena.objetivos) {
        await tocar(tester, 'zona-${objetivo.id}-0');
      }
      await tocar(tester, 'opcion-${escena.pregunta!.respuesta}');
    }
    expect(
      find.text('Primero dobla el brazo. Arrastra la mano hacia el hombro.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('linterna-senalar')), findsNothing);

    // Tocar el bíceps con el brazo estirado no se evalúa: se dice qué hacer.
    await tocar(tester, 'zona-biceps-0');
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    expect(
      find.text('Primero dobla el brazo. Arrastra la mano hacia el hombro.'),
      findsNWidgets(2),
    );

    // Se arrastra la mano hacia el hombro.
    final escena = find.byKey(const Key('linterna-escena'));
    await tester.ensureVisible(escena);
    await tester.pumpAndSettle();
    final rect = tester.getRect(escena);
    Offset punto(double x, double y) =>
        rect.topLeft + Offset(x / 300 * rect.width, y / 400 * rect.height);
    final gesto = await tester.startGesture(punto(100, 380));
    await gesto.moveTo(punto(180, 300));
    await tester.pump();
    await gesto.moveTo(punto(240, 60));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('check-acierto')), findsNothing);
    expect(
      find.text('¿Qué músculo se ha encogido para doblar el brazo?'),
      findsOneWidget,
    );
    await tocar(tester, 'zona-biceps-0');
    expect(find.byKey(const Key('objetivo-biceps')), findsOneWidget);
    expect(
      find.text('Primero estira el brazo. Arrastra la mano hacia abajo.'),
      findsOneWidget,
    );
  });

  test('la membrana es solo el borde: el interior es citoplasma', () {
    final membrana = formaObjetivoLinterna('celula-animal', 'membrana')!;
    final citoplasma = formaObjetivoLinterna('celula-animal', 'citoplasma')!;
    // El centro de la célula y un punto entre el núcleo y el borde.
    for (final punto in const [
      Offset(150, 200),
      Offset(95, 140),
      Offset(90, 265),
    ]) {
      expect(membrana.contains(punto), isFalse, reason: '$punto');
      expect(citoplasma.contains(punto), isTrue, reason: '$punto');
    }
    // El borde sí es membrana; fuera de la célula, nada.
    expect(membrana.contains(const Offset(150, 52)), isTrue);
    expect(membrana.contains(const Offset(150, 5)), isFalse);
    final pared = formaObjetivoLinterna('celula-vegetal', 'pared')!;
    expect(pared.contains(const Offset(150, 200)), isFalse);
    expect(pared.contains(const Offset(150, 58)), isTrue);
  });

  test('cada parte se detecta por su forma y no por la de otra', () {
    // Los puntos de las zonas del catálogo caen dentro de la forma de su
    // parte, y la primera forma que contiene el punto es la suya.
    for (final nivel in actividad.linterna!.niveles) {
      for (final escena in nivel.escenas) {
        int prioridad(String id) {
          final i = prioridadObjetivosLinterna.indexOf(id);
          return i < 0 ? prioridadObjetivosLinterna.length : i;
        }

        final ordenados = [...escena.objetivos]
          ..sort((a, b) => prioridad(a.id).compareTo(prioridad(b.id)));
        for (final objetivo in escena.objetivos) {
          // En el brazo, cada parte se mira con el brazo como se pide.
          final codo = objetivo.postura == 'doblado' ? 1.0 : 0.0;
          for (final zona in objetivo.zonas) {
            final punto = Offset(zona.x * 300, zona.y * 400);
            final primero = ordenados.firstWhere(
              (o) =>
                  formaObjetivoLinterna(
                    escena.dibujo,
                    o.id,
                    codo: codo,
                  )?.contains(punto) ??
                  false,
              orElse: () => objetivo,
            );
            expect(
              formaObjetivoLinterna(escena.dibujo, objetivo.id, codo: codo),
              isNotNull,
              reason: '${escena.id}: ${objetivo.id} sin forma',
            );
            expect(primero.id, objetivo.id, reason: '${escena.id}: $punto');
          }
        }
      }
    }
  });
}
