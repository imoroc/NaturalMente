// El centro de los juegos no puede cambiar de tamaño fotograma a fotograma:
// en el móvil se ve como un parpadeo que marea. Esta prueba juega
// «Monta el ecosistema», donde pasaba con el conejo saltando, en los tamaños
// en los que se veía, y mira después de cada toque si la escala del centro
// vuelve a un valor que ya tenía.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';

/// La escala y el alto del contenido de cada `CentroAjustable` en pantalla.
String _estadoCentros(WidgetTester tester) => [
  for (final ro in tester.allRenderObjects)
    if (ro.runtimeType.toString() == '_RenderAjuste' &&
        ro is RenderProxyBox &&
        ro.child != null &&
        ro.child!.hasSize)
      '${(ro.child!.getTransformTo(null).getMaxScaleOnAxis() * 1000).round()}'
          ':${ro.child!.size.height.round()}',
].join('/');

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere(
    (a) => a.id == 'ecosistemas',
  );
  for (final nivel in ['facil', 'medio', 'dificil']) {
    for (final tam in const [Size(390, 677), Size(412, 700)]) {
      testWidgets(
        'ecosistemas $nivel ${tam.width.toInt()}x${tam.height.toInt()}',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            'sonido': false,
            'vibracion': false,
          });
          final progreso = await Progreso.abrir();
          final idioma = Idioma(
            await SharedPreferences.getInstance(),
            const {},
          );
          await tester.binding.setSurfaceSize(tam);
          addTearDown(() => tester.binding.setSurfaceSize(null));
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
          final parpadeos = <String>[];
          trasTocar = (tester, clave) async {
            final historia = <String>[];
            for (var f = 0; f < 70; f++) {
              await tester.pump(const Duration(milliseconds: 16));
              historia.add(_estadoCentros(tester));
            }
            for (var i = 2; i < historia.length; i++) {
              if (historia[i] == historia[i - 2] &&
                  historia[i] != historia[i - 1]) {
                parpadeos.add('$clave: ${historia.sublist(i - 2, i + 1)}');
                break;
              }
            }
          };
          addTearDown(() => trasTocar = null);
          await tocarClave(tester, 'nivel-$nivel');
          await jugarNivel(tester, actividad, nivel);
          expect(parpadeos, isEmpty);
        },
      );
    }
  }
}
