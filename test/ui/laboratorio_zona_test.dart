import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/laboratorio_zona.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  Future<void> abrir(
    WidgetTester tester,
    String zonaId, {
    String idioma = 'es',
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
      'idioma': idioma,
    });
    final progreso = await Progreso.abrir();
    final traducciones = idioma == 'en'
        ? (jsonDecode(File('content/en.json').readAsStringSync()) as Map)
              .cast<String, String>()
        : const <String, String>{};
    final zona = catalogo.zonas.firstWhere((z) => z.id == zonaId);
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(await SharedPreferences.getInstance(), traducciones),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: LaboratorioZonaPage(zona: zona),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String clave) async {
    await tester.ensureVisible(find.byKey(Key(clave)));
    await tester.tap(find.byKey(Key(clave)), warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('expedición: observar a las cuatro horas descubre el horario', (
    tester,
  ) async {
    await abrir(tester, 'reserva');
    expect(find.textContaining('0/44'), findsOneWidget);
    await tocar(tester, 'cuaderno-zorro');
    expect(find.byKey(const Key('ficha-animal-reserva')), findsOneWidget);
    // De noche el zorro está despierto.
    expect(
      find.descendant(
        of: find.byKey(const Key('ficha-animal-reserva')),
        matching: find.text('Despierto'),
      ),
      findsOneWidget,
    );
    for (var m = 0; m < 3; m++) {
      await tocar(tester, 'momento-reserva-$m');
    }
    expect(find.textContaining('4/44'), findsOneWidget);
    // Visto a las cuatro horas: el cuaderno dice que es nocturno.
    expect(
      find.descendant(
        of: find.byKey(const Key('cuaderno-zorro')),
        matching: find.text('Nocturno'),
      ),
      findsOneWidget,
    );
    // A mediodía duerme.
    await tocar(tester, 'momento-reserva-1');
    expect(
      find.descendant(
        of: find.byKey(const Key('ficha-animal-reserva')),
        matching: find.text('Durmiendo'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fotosíntesis: el ingrediente que falta frena la fábrica', (
    tester,
  ) async {
    await abrir(tester, 'invernadero');
    String burbujas() => tester
        .widget<Text>(find.byKey(const Key('burbujas-fotosintesis')))
        .data!;
    await tocar(tester, 'co2-invernadero-mucho');
    expect(burbujas(), '30');
    await tocar(tester, 'luz-invernadero-apagada');
    expect(burbujas(), '0');
    await tocar(tester, 'luz-invernadero-media');
    final conLuzMedia = int.parse(burbujas());
    expect(conLuzMedia, inInclusiveRange(1, 29));
    expect(
      find.descendant(
        of: find.byKey(const Key('limitante-fotosintesis')),
        matching: find.text('Falta luz'),
      ),
      findsOneWidget,
    );
    await tocar(tester, 'luz-invernadero-intensa');
    await tocar(tester, 'riego-invernadero-seco');
    expect(int.parse(burbujas()), lessThan(conLuzMedia));
    // Anotar deja una barra por resultado.
    await tocar(tester, 'anotar-fotosintesis');
    await tocar(tester, 'riego-invernadero-optimo');
    await tocar(tester, 'anotar-fotosintesis');
    expect(find.byKey(const Key('anotacion-0')), findsOneWidget);
    expect(find.byKey(const Key('anotacion-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rayos X: cada actividad cambia lo que trabaja cada órgano', (
    tester,
  ) async {
    await abrir(tester, 'cuerpo');
    Finder en(String clave, String texto) => find.descendant(
      of: find.byKey(Key(clave)),
      matching: find.textContaining(texto),
    );
    // Empieza en reposo, con el corazón elegido.
    expect(en('medidor-latidos', '85'), findsOneWidget);
    expect(en('ficha-organo-escaner', 'como siempre'), findsOneWidget);
    await tocar(tester, 'accion-cuerpo-correr');
    expect(en('medidor-latidos', '150'), findsOneWidget);
    expect(en('ficha-organo-escaner', 'trabaja mucho'), findsOneWidget);
    // Al correr, la digestión espera.
    await tocar(tester, 'organo-escaner-estomago');
    expect(en('ficha-organo-escaner', 'trabaja poco'), findsOneWidget);
    // Tras dormir y correr, el cuaderno saca la conclusión.
    await tocar(tester, 'accion-cuerpo-dormir');
    expect(en('anotacion-cuerpo-correr', '150'), findsOneWidget);
    expect(en('anotacion-cuerpo-dormir', '70'), findsOneWidget);
    expect(en('cuaderno-cuerpo', 'más del doble'), findsOneWidget);
    // Un aparato entero, con sus partes numeradas.
    await tocar(tester, 'capa-rayos-digestivo');
    expect(find.byKey(const Key('ficha-organo-escaner')), findsNothing);
    expect(en('panel-aparato', 'Esófago'), findsOneWidget);
    await tocar(tester, 'capa-rayos-todos');
    expect(find.byKey(const Key('ficha-organo-escaner')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final zona in ['reserva', 'invernadero', 'cuerpo']) {
    testWidgets('en inglés no desborda ($zona)', (tester) async {
      await abrir(tester, zona, idioma: 'en');
      expect(tester.takeException(), isNull);
    });
  }
}
