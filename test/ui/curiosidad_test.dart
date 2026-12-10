import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/curiosidades.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/zona.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  Future<void> abrirCromo(WidgetTester tester, String fichaId) async {
    await tester.binding.setSurfaceSize(const Size(390, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
    final progreso = await Progreso.abrir();
    final ficha = catalogo.fichas.firstWhere((f) => f.id == fichaId);
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(await SharedPreferences.getInstance(), const {}),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(Brightness.light),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    key: const Key('abrir-cromo'),
                    onPressed: () =>
                        mostrarDetalleFicha(context, ficha, desbloqueada: true),
                    child: const Text('Cromo'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('abrir-cromo')));
    await tester.pumpAndSettle();
  }

  testWidgets('el álbum enseña las curiosidades del juego del cromo', (
    tester,
  ) async {
    await abrirCromo(tester, 'camello');
    final seccion = find.byKey(const Key('curiosidades-jugando'));
    expect(seccion, findsOneWidget);
    final curiosidades = curiosidadesDeFicha(catalogo, 'camello');
    expect(curiosidades, isNotEmpty);
    for (final curiosidad in curiosidades) {
      expect(
        find.descendant(of: seccion, matching: find.text(curiosidad.texto)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('un cromo sin curiosidades de juego no enseña el apartado', (
    tester,
  ) async {
    final sinCuriosidades = catalogo.fichas.firstWhere(
      (f) => curiosidadesDeFicha(catalogo, f.id).isEmpty,
    );
    await abrirCromo(tester, sinCuriosidades.id);
    expect(find.byKey(const Key('curiosidades-jugando')), findsNothing);
  });
}
