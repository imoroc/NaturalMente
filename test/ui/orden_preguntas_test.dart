import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';
import 'soporte_cierre.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  // El resto de pruebas juega en el orden del catálogo
  // (test/flutter_test_config.dart); aquí se enciende el barajado.
  setUp(() {
    BarajadorOpciones.barajarPreguntas = true;
    BarajadorOpciones.fijarSemilla(3);
  });
  tearDown(() => BarajadorOpciones.barajarPreguntas = false);

  group('orden de las preguntas', () {
    const preguntas = ['a', 'b', 'c', 'd', 'e'];

    test('cada partida sale en otro orden, sin perder ninguna pregunta', () {
      final primera = BarajadorOpciones.ordenPreguntas(
        clave: 'prueba',
        preguntas: preguntas,
      );
      final segunda = BarajadorOpciones.ordenPreguntas(
        clave: 'prueba',
        preguntas: preguntas,
      );
      expect(primera.toSet(), preguntas.toSet());
      expect(primera, isNot(preguntas));
      expect(segunda, isNot(primera));
    });

    test('apagado, se respeta el orden del catálogo', () {
      BarajadorOpciones.barajarPreguntas = false;
      expect(
        BarajadorOpciones.ordenPreguntas(clave: 'prueba', preguntas: preguntas),
        preguntas,
      );
    });
  });

  testWidgets('clasificar: las piezas cambian de orden y los grupos no se '
      'mueven', (tester) async {
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
    final progreso = await Progreso.abrir();
    final actividad = catalogo.actividades.firstWhere(
      (a) => a.id == 'polinizacion',
    );
    final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == 'medio');
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Alcance(
        catalogo: catalogo,
        progreso: progreso,
        child: MaterialApp(home: JuegoPage(actividad: actividad)),
      ),
    );
    await tester.pumpAndSettle();
    await tocarClave(tester, 'nivel-medio');

    final opciones = [for (final o in nivel.opciones) o.id];
    // El orden en que se ven los grupos, de arriba abajo y de izquierda a
    // derecha (redondeado: la tarjeta elegida se mueve un poco al pulsarla).
    List<String> orden() {
      Offset sitio(String id) => tester.getCenter(find.byKey(Key('sitio-$id')));
      return [...opciones]..sort((a, b) {
        final fila = (sitio(a).dy / 20).round() - (sitio(b).dy / 20).round();
        return fila != 0 ? fila : sitio(a).dx.compareTo(sitio(b).dx);
      });
    }

    final iniciales = orden();

    final vistas = <String>[];
    for (var i = 0; i < nivel.retos.length; i++) {
      final reto = nivel.retos.firstWhere(
        (r) =>
            !vistas.contains(r.id) &&
            find.byKey(Key('reto-actual-${r.id}')).evaluate().isNotEmpty,
      );
      vistas.add(reto.id);
      // Los grupos siguen en el mismo sitio en cada pieza.
      expect(orden(), iniciales);
      await tocarClave(tester, 'sitio-${reto.respuesta}');
    }

    expect(vistas.toSet(), {for (final r in nivel.retos) r.id});
    expect(vistas, isNot([for (final r in nivel.retos) r.id]));
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
  });
}
