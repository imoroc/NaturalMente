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

  testWidgets('Difícil: con una medida no se puede decidir; con dos horas '
      'bien distintas, sí', (tester) async {
    await abrir(tester);
    expect(find.byType(LaboratorioTemperatura), findsOneWidget);

    // La lagartija al mediodía está caliente: una sola medida despista.
    await tocarClave(tester, 'hora-14');
    await tocarClave(tester, 'medir-temperatura');
    expect(nota(tester), contains('34 °C'));
    await tocarClave(tester, 'sitio-temp-constante');
    expect(nota(tester), contains('Todavía no se puede saber'));
    expect(find.text('¡Exacto!'), findsNothing);

    // Al amanecer está fría como el aire: ya se puede decidir.
    await tocarClave(tester, 'hora-6');
    await tocarClave(tester, 'medir-temperatura');
    expect(nota(tester), contains('Mira la gráfica'));
    await tocarClave(tester, 'sitio-temp-variable');
    expect(find.textContaining('«Sangre fría» no quiere decir'), findsWidgets);
  });

  testWidgets('el termómetro se puede llevar arrastrando hasta el animal', (
    tester,
  ) async {
    await abrir(tester);
    await tester.ensureVisible(find.byKey(const Key('termometro')));
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('termometro'))),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(-10, 10));
    await tester.pump();
    final escena = tester.getRect(find.byType(DragTarget<String>).first);
    await gesto.moveTo(escena.center);
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(nota(tester), contains('6 h'));
  });
}
