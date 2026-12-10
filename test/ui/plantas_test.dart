import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> tocar(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key), skipOffstage: false);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Árbol, arbusto o hierba explica, da pista y avanza', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('zona-invernadero')).evaluate().isNotEmpty) {
        break;
      }
    }
    await tocar(tester, 'zona-invernadero');
    expect(find.text('Árbol, arbusto o hierba'), findsOneWidget);
    await tocar(tester, 'juego-plantas');
    expect(find.text('Cromo: Encina'), findsOneWidget);

    await tocar(tester, 'nivel-facil');
    expect(
      find.byKey(const Key('sitio-arbusto'), skipOffstage: false),
      findsNothing,
    );
    // El pino: fallo explicado, pista al segundo y después el porqué.
    await tocar(tester, 'sitio-hierba');
    expect(find.textContaining('Su tronco no se dobla'), findsOneWidget);
    await tocar(tester, 'sitio-hierba');
    expect(find.textContaining('Mira su tallo con la lupa'), findsOneWidget);
    await tocar(tester, 'sitio-arbol');
    expect(
      find.byKey(const Key('pregunta-adaptacion-pino'), skipOffstage: false),
      findsOneWidget,
    );
    // La planta y sus herramientas siguen a la vista mientras se contesta.
    expect(
      find.byKey(const Key('herramienta-lupa'), skipOffstage: false),
      findsOneWidget,
    );
    await tocar(tester, 'adaptacion-pino-flores');
    expect(find.textContaining('ni siquiera tiene flores'), findsWidgets);
    await tocar(tester, 'adaptacion-pino-madera');
    expect(find.text('Siguiente', skipOffstage: false), findsNothing);
    expect(find.textContaining('Espécimen 2 de '), findsOneWidget);

    // Difícil: después del porqué llega cuánto vive.
    await tocar(tester, 'cambiar-nivel');
    await tocar(tester, 'nivel-dificil');
    expect(
      find.byKey(const Key('sitio-arbusto'), skipOffstage: false),
      findsOneWidget,
    );
    await tocar(tester, 'sitio-hierba');
    await tocar(tester, 'adaptacion-girasol-altura');
    expect(find.textContaining('eso no lo hace árbol'), findsWidgets);
    await tocar(tester, 'adaptacion-girasol-verdes');
    expect(
      find.byKey(
        const Key('pregunta-adaptacion2-girasol'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(find.text('Pregunta 2 de 2', skipOffstage: false), findsOneWidget);
    expect(
      find.byKey(const Key('herramienta-corte'), skipOffstage: false),
      findsOneWidget,
    );
    await tocar(tester, 'adaptacion2-girasol-anillos');
    expect(find.textContaining('solo una médula blanda'), findsWidgets);
    await tocar(tester, 'adaptacion2-girasol-anual');
    expect(find.text('Siguiente', skipOffstage: false), findsNothing);
    expect(find.textContaining('Espécimen 2 de '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
