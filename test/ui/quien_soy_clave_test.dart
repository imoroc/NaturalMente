import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/adivinanza.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'quien-soy');
  final nivel = actividad.adivinanza!.niveles.last;

  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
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
            home: AdivinanzaPage(actividad: actividad),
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

  testWidgets('Difícil: el murciélago se clasifica con la clave, pareja a '
      'pareja, y se pasa solo al animal siguiente', (tester) async {
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    final murcielago = nivel.rondas.first;
    expect(find.text('Murciélago'), findsOneWidget);
    expect(find.byKey(const Key('pareja-1')), findsOneWidget);

    // Sin columna vertebral: no es verdad, y se explica sin avanzar.
    await tocar(tester, 'rama-b');
    expect(find.text(murcielago.avisos['1']!), findsOneWidget);
    expect(find.byKey(const Key('pareja-1')), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsNothing);

    await tocar(tester, 'rama-a');
    expect(find.byKey(const Key('pareja-2')), findsOneWidget);
    expect(find.text('Bien. Sigue con la pareja 2.'), findsOneWidget);
    // La frase elegida queda en el camino hecho.
    expect(find.text('1a'), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsNothing);

    final rama = find.byKey(const Key('rama-a'));
    await tester.ensureVisible(rama);
    await tester.pumpAndSettle();
    await tester.tap(rama);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Grupo: Mamífero'), findsOneWidget);
    expect(find.byKey(const Key('check-acierto')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('continuar-paso')), findsNothing);
    expect(find.text('Salamandra'), findsOneWidget);
    expect(find.byKey(const Key('pareja-1')), findsOneWidget);
  });
}
