import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> contenido() =>
      jsonDecode(File('content/catalog.json').readAsStringSync())
          as Map<String, dynamic>;

  test('carga herbario y conserva las cuatro actividades anteriores', () {
    final catalogo = Catalogo.desdeTexto(jsonEncode(contenido()));
    expect(
      catalogo.actividades.map((a) => a.id),
      containsAll(['hogar', 'germinacion', 'piezas', 'vida', 'herbario']),
    );
    final herbario = catalogo.actividades.firstWhere((a) => a.id == 'herbario');
    expect(herbario.medalla, isFalse);
    expect(herbario.herbario!.niveles.map((n) => n.retos.length), [3, 3, 3]);
    expect(herbario.herbario!.piezas, hasLength(14));
    expect(herbario.herbario!.habitats, hasLength(9));
  });

  test('rechaza niveles, piezas, sitios, retos y preguntas mal hechos', () {
    for (final defecto in [
      'nivel',
      'pieza',
      'sitio',
      'prueba-opciones',
      'diseno-sin-hojas',
      'buena-se-estropea',
      'mala-no-se-estropea',
      'cambio-inventado',
      'misterio-respuesta',
      'misterio-frase',
      'misterio-observa',
      'truco',
      'pregunta',
      'tipo',
    ]) {
      final mapa = contenido();
      final actividad = (mapa['actividades'] as List).firstWhere(
        (a) => a['id'] == 'herbario',
      );
      final datos = actividad['herbario'] as Map<String, dynamic>;
      final niveles = datos['niveles'] as List;
      final prueba = niveles[0]['retos'][0] as Map<String, dynamic>;
      final diseno = niveles[1]['retos'][0] as Map<String, dynamic>;
      final misterio = niveles[2]['retos'][0] as Map<String, dynamic>;
      final opciones = prueba['opciones'] as List;
      final buena = opciones.firstWhere((o) => o['id'] == prueba['respuesta']);
      final mala = opciones.firstWhere((o) => o['id'] != prueba['respuesta']);
      switch (defecto) {
        case 'nivel':
          niveles[2]['id'] = 'medio';
        case 'pieza':
          (datos['piezas'] as List).first['lugar'] = 'tallo';
        case 'sitio':
          prueba['habitat'] = 'luna';
        case 'prueba-opciones':
          opciones.add(diseno['elige'][0]['opciones'][2]);
        case 'diseno-sin-hojas':
          (diseno['elige'] as List).removeLast();
        case 'buena-se-estropea':
          buena['cambio'] = 'seca';
        case 'mala-no-se-estropea':
          mala.remove('cambio');
        case 'cambio-inventado':
          mala['cambio'] = 'explota';
        case 'misterio-respuesta':
          misterio['respuesta'] = 'viento';
        case 'misterio-frase':
          (misterio['frases'] as Map).remove(misterio['candidatos'][0]);
        case 'misterio-observa':
          (misterio['observa'] as Map).remove('tallo');
        case 'truco':
          misterio['truco']['respuesta'] = 'flor';
        case 'pregunta':
          niveles[0]['pregunta']['respuesta'] = 'inexistente';
        case 'tipo':
          prueba['tipo'] = 'inventado';
      }
      expect(
        () => Catalogo.desdeTexto(jsonEncode(mapa)),
        throwsArgumentError,
        reason: defecto,
      );
    }
  });

  test('guardar niveles conserva el progreso anterior y la medalla', () async {
    SharedPreferences.setMockInitialValues({
      'hechos': ['hogar/camello', 'vida'],
    });
    final catalogo = Catalogo.desdeTexto(jsonEncode(contenido()));
    final herbario = catalogo.actividades.firstWhere((a) => a.id == 'herbario');
    final progreso = await Progreso.abrir();
    await progreso.marcarNivelHerbario(herbario, 'facil');
    final reabierto = await Progreso.abrir();
    expect(reabierto.hecho('hogar/camello'), isTrue);
    expect(reabierto.hecho('vida'), isTrue);
    expect(reabierto.nivelHerbarioHecho(herbario, 'facil'), isTrue);
    expect(reabierto.nivelHerbarioHecho(herbario, 'medio'), isFalse);
    expect(reabierto.actividadHecha(herbario), isTrue);
    expect(reabierto.medallaConseguida(catalogo.actividades), isFalse);
    await expectLater(
      reabierto.marcarNivelHerbario(herbario, 'inventado'),
      throwsArgumentError,
    );
    for (final actividad in catalogo.actividades.where((a) => a.medalla)) {
      if (actividad.tipo == 'lugar') {
        for (final reto in actividad.retos) {
          await reabierto.marcarReto(actividad, reto);
        }
      } else {
        await reabierto.marcarActividad(actividad);
      }
    }
    expect(reabierto.medallaConseguida(catalogo.actividades), isTrue);
    expect(reabierto.nivelHerbarioHecho(herbario, 'dificil'), isFalse);
  });
}
