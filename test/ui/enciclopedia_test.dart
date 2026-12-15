import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/armario_natu/sobre_enciclopedia.dart';
import 'package:naturalmente/ui/cromos_zona.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final ids = [for (final ficha in catalogo.enciclopedia) ficha.id];

  Future<Progreso> montar(
    WidgetTester tester,
    Widget pantalla, {
    Future<void> Function(Progreso progreso)? preparar,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'sonido': false});
    final prefs = await SharedPreferences.getInstance();
    final progreso = await Progreso.abrir();
    await preparar?.call(progreso);
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(prefs, const {}),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(body: SingleChildScrollView(child: pantalla)),
          ),
        ),
      ),
    );
    return progreso;
  }

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('el álbum lleva a la enciclopedia y abre el sobre ganado', (
    tester,
  ) async {
    final progreso = await montar(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const AlbumPage())),
          child: const Text('Abrir álbum'),
        ),
      ),
      preparar: (progreso) async {
        for (var dia = 1; dia <= 3; dia++) {
          await progreso.completarExpedicionDiaria(
            fecha: DateTime(2026, 3, dia),
          );
        }
      },
    );
    await tester.tap(find.text('Abrir álbum'));
    await esperar(tester);

    final entrada = find.byKey(const Key('album-enciclopedia'));
    await tester.ensureVisible(entrada);
    expect(
      find.descendant(
        of: entrada,
        matching: find.text('¡Tienes 1 sobre por abrir!'),
      ),
      findsOneWidget,
    );
    await tester.tap(entrada);
    await esperar(tester);

    expect(find.text('Tienes 1 sobre por abrir.'), findsOneWidget);
    expect(find.byKey(Key('cromo-${ids.first}')), findsOneWidget);
    await tester.tap(find.byKey(const Key('abrir-sobre-enciclopedia')));
    await esperar(tester);

    final conseguidos = ids.where(progreso.fichaDesbloqueada).toList();
    expect(conseguidos, hasLength(1));
    expect(find.byKey(const Key('abrir-sobre-cromos')), findsOneWidget);
    await tester.tap(find.byKey(const Key('abrir-sobre-cromos')));
    await esperar(tester);
    await tester.ensureVisible(
      find.byKey(const Key('celebracion-recoger-cromos')),
    );
    await tester.tap(find.byKey(const Key('celebracion-recoger-cromos')));
    await esperar(tester);
    await tester.tap(find.text('Continuar'));
    await esperar(tester);

    expect(find.text('No tienes sobres por abrir.'), findsOneWidget);
    final boton = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('abrir-sobre-enciclopedia')),
    );
    expect(boton.onPressed, isNull);
    expect(find.text('1 de ${ids.length} descubiertos'), findsOneWidget);
  });

  testWidgets('la tienda vende un sobre por semana', (tester) async {
    final progreso = await montar(
      tester,
      const TarjetaSobreEnciclopedia(),
      preparar: (progreso) => progreso.sumarSemillas(100),
    );

    await tester.tap(find.byKey(const Key('comprar-sobre-enciclopedia')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('confirmar-sobre-enciclopedia')));
    await esperar(tester);

    expect(ids.where(progreso.fichaDesbloqueada), hasLength(1));
    expect(progreso.semillas, 100 - Progreso.precioSobreEnciclopedia);
    await tester.tap(find.byKey(const Key('abrir-sobre-cromos')));
    await esperar(tester);
    await tester.ensureVisible(
      find.byKey(const Key('celebracion-recoger-cromos')),
    );
    await tester.tap(find.byKey(const Key('celebracion-recoger-cromos')));
    await esperar(tester);
    await tester.tap(find.text('Continuar'));
    await esperar(tester);

    expect(
      find.text('Ya lo has comprado esta semana. Vuelve el lunes a por otro.'),
      findsOneWidget,
    );
    final boton = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('comprar-sobre-enciclopedia')),
    );
    expect(boton.onPressed, isNull);
  });
}
