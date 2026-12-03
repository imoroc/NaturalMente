import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/respiracion.dart';
import 'package:naturalmente/reglas/respiracion.dart';

void main() {
  late Respiracion respiracion;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    respiracion = catalogo.actividades
        .firstWhere((a) => a.id == 'respiracion')
        .respiracion!;
  });

  NivelRespira nivel(String id) =>
      respiracion.niveles.firstWhere((n) => n.id == id);

  test('2, 4 y 6 cajas, con 8 animales por nivel', () {
    expect(respiracion.niveles.map((n) => n.formas.length), [2, 4, 6]);
    for (final n in respiracion.niveles) {
      expect(n.animales, hasLength(8));
    }
  });

  test('ciencia: los insectos van a tráqueas y los cetáceos a pulmones', () {
    for (final n in respiracion.niveles) {
      for (final a in n.animales) {
        if (const {
          'saltamontes-prado',
          'abeja-colmena',
          'mariposa-flor',
        }.contains(a.id)) {
          expect(a.forma, 'traqueas', reason: a.id);
        }
        if (const {'delfin', 'ballena', 'tortuga-marina'}.contains(a.id)) {
          expect(a.forma, 'pulmones', reason: a.id);
        }
      }
    }
    final dificil = nivel('dificil');
    String forma(String id) =>
        dificil.animales.firstWhere((a) => a.id == id).forma;
    expect(forma('rana-charca'), 'piel-pulmones');
    expect(forma('lombriz-tierra'), 'piel');
    expect(forma('medusa-mar'), 'todo-cuerpo');
  });

  test('fallar da una pista y no avanza; acertar coloca y avanza', () {
    final partida = PartidaRespira(nivel: nivel('facil'));
    final delfin = partida.animalActual!;
    expect(delfin.id, 'delfin');

    partida.responder('branquias');
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, delfin.mal);
    expect(partida.resuelto, isFalse);
    expect(partida.progreso, 0);
    partida.responder('branquias');
    expect(partida.resultado!.gesto, 'pista');

    partida.responder('pulmones');
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.colocados('pulmones'), ['delfin']);
    // Mientras se ve la explicación, no se puede volver a responder.
    partida.responder('branquias');
    expect(partida.resultado!.acierto, isTrue);

    partida.siguiente();
    expect(partida.animalActual!.id, isNot('delfin'));
    expect(partida.resultado, isNull);
  });

  test('el nivel se completa al colocar el último animal', () {
    final n = nivel('dificil');
    final partida = PartidaRespira(nivel: n);
    for (final animal in n.animales) {
      expect(partida.completa, isFalse);
      partida.responder(animal.forma);
      partida.siguiente();
    }
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
    expect(partida.resultado!.frase, endsWith(n.despedida));
  });
}
