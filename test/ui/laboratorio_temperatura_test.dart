import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/laboratorio_temperatura.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'grupos');

  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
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
            home: paginaJuego(actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tocarClave(tester, 'nivel-dificil');
  }

  String nota(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('nota-temperatura'))).data!;

  testWidgets('Difícil: el día pasa solo y deja la gráfica completa', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.byType(LaboratorioTemperatura), findsOneWidget);
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/ilustraciones/temperatura/lagartija-sol.webp'),
        tester.element(find.byType(LaboratorioTemperatura)),
      ),
    );
    // No hay que medir a mano: al elegir el animal pasa el día entero.
    expect(find.byKey(const Key('medir-temperatura')), findsNothing);
    expect(nota(tester), contains('Mira la gráfica'));
    expect(find.byKey(const Key('termometro-medio')), findsOneWidget);
    expect(find.byKey(const Key('termometro-animal')), findsOneWidget);

    // Cualquier hora se puede volver a mirar: al mediodía la lagartija está
    // muy caliente, pero al amanecer está fría como el aire.
    await tocarClave(tester, 'hora-14');
    expect(nota(tester), contains('34 °C'));
    final fondo = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName ==
              'assets/ilustraciones/temperatura/lagartija-sol.webp',
    );
    expect(fondo, findsOneWidget);
    await tocarClave(tester, 'hora-22');
    expect(fondo, findsOneWidget);
    expect(tester.widget<Image>(fondo).color, isNotNull);
    await tocarClave(tester, 'hora-6');
    expect(nota(tester), contains('8 °C'));
    await tocarClave(tester, 'sitio-temp-variable');
    expect(find.textContaining('«Sangre fría» no quiere decir'), findsWidgets);
  });

  testWidgets('«Ver el día» vuelve a pasar el día entero', (tester) async {
    await abrir(tester);
    expect(nota(tester), contains('Mira la gráfica'));
    await tocarClave(tester, 'ver-dia');
    expect(nota(tester), contains('Mira la gráfica'));
  });
}
