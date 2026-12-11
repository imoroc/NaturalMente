import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_cierre.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere(
    (a) => a.id == 'ecosistemas',
  );
  final ecosistema = actividad.ecosistema!;

  testWidgets('se llega desde La reserva y se guarda el nivel', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('zona-reserva')).evaluate().isNotEmpty) break;
    }
    await tocar(t, 'zona-reserva');
    await tocar(t, 'juego-ecosistemas');
    await tocar(t, 'nivel-facil');
    for (final visita in ecosistema.niveles.first.visitas) {
      for (final n in visita.necesidades) {
        await tocar(t, 'recurso-${n.recurso}');
      }
    }
    await omitirSobreSiAparece(t);
    expect(find.byType(FinJuego), findsOneWidget);
    final progreso = Alcance.of(t.element(find.byType(FinJuego))).progreso;
    expect(progreso.nivelEcosistemaHecho(actividad, 'facil'), isTrue);
    expect(progreso.fichaDesbloqueada('necesidades-seres-vivos'), isTrue);

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('juego-ecosistemas')), findsOneWidget);
    expect(find.byType(EcosistemaPage, skipOffstage: false), findsNothing);
  });

  testWidgets('Fácil: arrastrar al claro es lo mismo que tocar', (t) async {
    await abrir(t, actividad);
    await tocar(t, 'nivel-facil');
    final sol = find.byKey(const Key('recurso-sol'));
    await t.ensureVisible(sol);
    await t.pumpAndSettle();
    final gesto = await t.startGesture(t.getCenter(sol));
    await t.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(t.getCenter(find.byKey(const Key('eco-claro'))));
    await t.pump();
    await gesto.up();
    await t.pumpAndSettle();
    expect(
      find.text(ecosistema.niveles.first.visitas.first.necesidades.first.bien),
      findsOneWidget,
    );
  });

  testWidgets('Medio: la flecha se dibuja arrastrando de un ser a otro', (
    t,
  ) async {
    await abrir(t, actividad, alto: 1100);
    await tocar(t, 'nivel-medio');
    final relacion = ecosistema.niveles[1].relaciones.first;
    expect(find.text('Flechas: 0 de 7'), findsOneWidget);
    final de = find.byKey(Key('nodo-${relacion.de}'));
    final a = find.byKey(Key('nodo-${relacion.a}'));
    final gesto = await t.startGesture(t.getCenter(de));
    await t.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(t.getCenter(a));
    await t.pump();
    await gesto.up();
    await t.pumpAndSettle();
    expect(find.text(relacion.bien), findsOneWidget);
    expect(find.text('Flechas: 1 de 7'), findsOneWidget);

    // Tocar dos veces el mismo ser solo lo deja de elegir.
    await tocar(t, 'nodo-zorro');
    await tocar(t, 'nodo-zorro');
    expect(find.text('Flechas: 1 de 7'), findsOneWidget);
  });

  testWidgets('Medio: una flecha cierta pero no necesaria también se cuenta', (
    t,
  ) async {
    await abrir(t, actividad, alto: 1100);
    await tocar(t, 'nivel-medio');
    final extra = ecosistema.niveles[1].relaciones.firstWhere(
      (r) => !r.necesaria,
    );
    expect(find.byKey(const Key('eco-extras')), findsNothing);
    await tocar(t, 'nodo-${extra.de}');
    await tocar(t, 'nodo-${extra.a}');
    expect(find.text(extra.bien), findsOneWidget);
    expect(find.text('Flechas: 0 de 7'), findsOneWidget);
    expect(find.text('+1 extra'), findsOneWidget);
  });

  testWidgets('Difícil: tras predecir se ve la gráfica y luego se sigue', (
    t,
  ) async {
    await abrir(t, actividad, alto: 1300);
    await tocar(t, 'nivel-dificil');
    final suceso = ecosistema.niveles[2].sucesos.first;
    expect(find.text(suceso.nombre), findsOneWidget);
    expect(find.byKey(const Key('eco-grafica')), findsNothing);
    for (final p in suceso.predicciones) {
      await tocar(t, 'tendencia-${p.respuesta}');
    }
    expect(find.byKey(const Key('eco-grafica')), findsOneWidget);
    expect(find.text(suceso.conclusion), findsOneWidget);
    // El claro se ve como está y el tiempo se puede mover a mano.
    expect(find.byKey(const Key('eco-escena')), findsOneWidget);
    await t.drag(find.byKey(const Key('eco-tiempo')), const Offset(-2000, 0));
    await t.pumpAndSettle();
    expect(find.text('Año 1 · Primavera'), findsOneWidget);
    await t.drag(find.byKey(const Key('eco-tiempo')), const Offset(2000, 0));
    await t.pumpAndSettle();
    expect(find.text('Año 2 · Invierno'), findsOneWidget);
    await tocar(t, 'eco-siguiente-suceso');
    expect(find.text(ecosistema.niveles[2].sucesos[1].nombre), findsOneWidget);
    expect(find.byKey(const Key('eco-grafica')), findsNothing);
  });

  for (final size in [const Size(320, 568), const Size(1024, 768)]) {
    testWidgets('$size: inglés, texto doble y movimiento reducido', (t) async {
      SharedPreferences.setMockInitialValues({'idioma': 'en'});
      await abrir(
        t,
        actividad,
        ancho: size.width,
        alto: size.height,
        reducido: true,
        escala: 2,
      );
      for (final nivel in ecosistema.niveles) {
        await tocar(t, 'nivel-${nivel.id}');
        expect(t.takeException(), isNull, reason: nivel.id);
        await tocar(t, 'eco-cambiar-nivel');
      }
      await tocar(t, 'nivel-dificil');
      final suceso = ecosistema.niveles[2].sucesos.first;
      for (final p in suceso.predicciones) {
        await tocar(t, 'tendencia-${p.respuesta}');
      }
      // Sin movimiento la simulación se ve entera al momento.
      final boton = t.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('eco-siguiente-suceso')),
          matching: find.byType(FilledButton),
          matchRoot: true,
        ),
      );
      expect(boton.onPressed, isNotNull);
      expect(t.takeException(), isNull);
    });
  }
}

Future<void> abrir(
  WidgetTester t,
  Actividad actividad, {
  double ancho = 390,
  double alto = 900,
  bool reducido = false,
  double escala = 1,
}) async {
  await t.binding.setSurfaceSize(Size(ancho, alto));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final progreso = await Progreso.abrir();
  final idioma = await Idioma.abrir();
  await t.pumpWidget(
    IdiomaScope(
      idioma: idioma,
      child: Alcance(
        catalogo: catalogo,
        progreso: progreso,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(escala),
              disableAnimations: reducido,
            ),
            child: child!,
          ),
          home: EcosistemaPage(
            actividad: catalogo.actividades.firstWhere(
              (a) => a.id == actividad.id,
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> tocar(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  // Con letra doble en un móvil pequeño, una tarjeta de nivel puede ser más
  // alta que la pantalla: se toca su parte visible, como haría un niño.
  final caja = t.getRect(f);
  final alto = t.view.physicalSize.height / t.view.devicePixelRatio;
  if (caja.height > alto) {
    await t.tapAt(Offset(caja.center.dx, caja.top + 24));
  } else {
    await t.tap(f);
  }
  await t.pumpAndSettle();
}
