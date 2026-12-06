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
    expect(herbario.herbario!.niveles.map((n) => n.fases.length), [1, 1, 3]);
  });

  test('rechaza niveles, piezas, grupos, campos y preguntas mal hechos', () {
    for (final defecto in [
      'nivel',
      'pieza',
      'grupo',
      'muestras',
      'campo',
      'opinion',
      'pregunta',
      'fase',
    ]) {
      final mapa = contenido();
      final actividad = (mapa['actividades'] as List).firstWhere(
        (a) => a['id'] == 'herbario',
      );
      final niveles = actividad['herbario']['niveles'] as List;
      final montar = niveles[0]['fases'][0];
      final comparar = niveles[1]['fases'][0];
      final etiquetar = niveles[2]['fases'][2];
      switch (defecto) {
        case 'nivel':
          niveles[2]['id'] = 'medio';
        case 'pieza':
          montar['plantas'][0]['piezas'][1]['lugar'] = 'raiz';
        case 'grupo':
          comparar['rondas'][0]['muestras'][0]['grupo'] = 'inventado';
        case 'muestras':
          (comparar['rondas'][1]['muestras'] as List).removeLast();
        case 'campo':
          etiquetar['datos'][1]['lugar'] = 'nombre';
        case 'opinion':
          for (final dato in etiquetar['datos'] as List) {
            if (dato['lugar'] == '') dato['lugar'] = 'inventado';
          }
        case 'pregunta':
          niveles[0]['pregunta']['respuesta'] = 'inexistente';
        case 'fase':
          niveles[1]['fases'][0]['tipo'] = 'inventada';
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
