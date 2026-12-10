import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/herbario.dart';

void main() {
  final herbario = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  ).actividades.firstWhere((a) => a.id == 'herbario').herbario!;

  NivelHerbario nivel(String id) =>
      herbario.niveles.firstWhere((n) => n.id == id);

  /// Juega bien todos los retos, hasta la pregunta final.
  void jugarRetos(PartidaHerbario partida) {
    while (partida.reto != null) {
      switch (partida.reto!) {
        case RetoPrueba(:final eleccion):
          partida.poner(eleccion.respuesta);
          partida.probar();
        case RetoDiseno(:final elecciones):
          for (final e in elecciones) {
            partida.poner(e.respuesta);
          }
          partida.probar();
        case final RetoMisterio reto:
          partida.elegirHabitat(reto.habitat);
          partida.avanzar();
          partida.elegirParte(reto.truco.respuesta);
      }
      expect(partida.resultado!.acierto, isTrue);
      partida.avanzar();
    }
  }

  OpcionPieza mala(EleccionPieza e) =>
      e.opciones.firstWhere((o) => o.id != e.respuesta);

  test('cada nivel tiene su forma de jugar y una pregunta final', () {
    expect(nivel('facil').retos, everyElement(isA<RetoPrueba>()));
    expect(nivel('medio').retos, everyElement(isA<RetoDiseno>()));
    expect(nivel('dificil').retos, everyElement(isA<RetoMisterio>()));
    for (final n in herbario.niveles) {
      expect(n.retos.length, 3, reason: n.id);
      expect(n.pregunta.opciones.length, 3, reason: n.id);
    }
  });

  test('Fácil: la planta trae dos partes y se prueba la tercera', () {
    final partida = PartidaHerbario(nivel: nivel('facil'));
    final reto = partida.reto! as RetoPrueba;
    expect(partida.puestas.length, 2);
    expect(partida.puestas.containsKey(reto.lugar), isFalse);
    expect(partida.bandeja(reto.lugar), hasLength(2));
    // Sin la tercera pieza no hay nada que probar.
    expect(partida.puedeProbar, isFalse);
    partida.probar();
    expect(partida.resultado, isNull);

    final pieza = mala(reto.eleccion);
    expect(partida.poner(pieza.id), isTrue);
    partida.probar();
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, pieza.frase);
    expect(partida.cambios, {reto.lugar: pieza.cambio});
    expect(partida.progreso, 0);
    // Repetir la misma prueba no enseña nada nuevo.
    expect(partida.puedeProbar, isFalse);

    partida.poner(reto.eleccion.respuesta);
    expect(partida.cambios, isEmpty);
    partida.probar();
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.superada, isTrue);
    expect(partida.pendiente, isTrue);
    // Hasta pasar al siguiente reto no se cambia nada.
    expect(partida.poner(pieza.id), isFalse);
    partida.avanzar();
    expect(partida.indiceReto, 1);
    expect(partida.resultado, isNull);
  });

  test('Fácil: el segundo fallo añade la pista', () {
    final partida = PartidaHerbario(nivel: nivel('facil'));
    final reto = partida.reto! as RetoPrueba;
    final pieza = mala(reto.eleccion);
    partida.poner(pieza.id);
    partida.probar();
    expect(partida.resultado!.frase, isNot(contains(reto.pista)));
    // Se cambia de pieza y se vuelve a poner la mala.
    partida.poner(reto.eleccion.respuesta);
    partida.poner(pieza.id);
    partida.probar();
    expect(partida.resultado!.frase, '${pieza.frase} ${reto.pista}');
    expect(partida.resultado!.gesto, 'pista');
  });

  test('Medio: lo que aguanta se queda puesto y lo demás se cambia', () {
    final partida = PartidaHerbario(nivel: nivel('medio'));
    final reto = partida.reto! as RetoDiseno;
    final raiz = reto.eleccion('raiz');
    final tallo = reto.eleccion('tallo');
    final hojas = reto.eleccion('hojas');
    expect(partida.bandeja('raiz'), hasLength(3));
    expect(partida.puestas, isEmpty);

    partida
      ..poner(raiz.respuesta)
      ..poner(mala(tallo).id)
      ..poner(mala(hojas).id);
    partida.probar();
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, mala(tallo).frase);
    expect(partida.fijos, {'raiz'});
    expect(partida.cambios.keys, unorderedEquals(['tallo', 'hojas']));
    expect(partida.progreso, 1 / partida.nivel.pasos);
    // La raíz que aguanta ya no se puede cambiar.
    expect(partida.poner(mala(raiz).id), isFalse);
    expect(partida.puedeProbar, isFalse);

    partida.poner(tallo.respuesta);
    expect(partida.puedeProbar, isTrue);
    partida.probar();
    expect(partida.fijos, {'raiz', 'tallo'});
    expect(partida.resultado!.frase, startsWith(mala(hojas).frase));

    partida.poner(hojas.respuesta);
    partida.probar();
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.resultado!.frase, reto.descubre);
    expect(partida.progreso, 3 / partida.nivel.pasos);
  });

  test('Difícil: primero dónde vive y después cuál es su truco', () {
    final partida = PartidaHerbario(nivel: nivel('dificil'));
    final reto = partida.reto! as RetoMisterio;
    final otro = reto.candidatos.firstWhere((c) => c != reto.habitat);
    // El truco no se puede elegir antes que el sitio.
    partida.elegirParte(reto.truco.respuesta);
    expect(partida.resultado, isNull);

    partida.elegirHabitat(otro);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, reto.frases[otro]);
    expect(partida.descartados, {otro});
    final antes = partida.resultado;
    partida.elegirHabitat(otro);
    expect(partida.resultado, same(antes));

    partida.elegirHabitat(reto.habitat);
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.enTruco, isFalse);
    partida.avanzar();
    expect(partida.enTruco, isTrue);
    expect(partida.resultado, isNull);

    final parte = Herbario.lugares.firstWhere((l) => l != reto.truco.respuesta);
    partida.elegirParte(parte);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, reto.truco.frases[parte]);
    partida.elegirParte(reto.truco.respuesta);
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.progreso, 2 / partida.nivel.pasos);
    partida.avanzar();
    expect(partida.indiceReto, 1);
    expect(partida.enTruco, isFalse);
  });

  test('cada nivel termina solo al acertar la pregunta final', () {
    for (final n in herbario.niveles) {
      final partida = PartidaHerbario(nivel: n);
      jugarRetos(partida);
      expect(partida.enPregunta, isTrue, reason: n.id);
      expect(partida.completa, isFalse, reason: n.id);
      final otra = n.pregunta.opciones.firstWhere(
        (o) => o.id != n.pregunta.respuesta,
      );
      partida.responder(otra.id);
      expect(partida.completa, isFalse, reason: n.id);
      partida.responder(n.pregunta.respuesta);
      expect(partida.completa, isTrue, reason: n.id);
      expect(partida.progreso, 1, reason: n.id);
    }
  });

  test('los retos y las piezas se barajan con el barajador', () {
    final claves = <String>[];
    final partida = PartidaHerbario(
      nivel: nivel('medio'),
      barajar: (clave, ids) {
        claves.add(clave);
        return ids.reversed.toList();
      },
    );
    expect(partida.reto!.id, nivel('medio').retos.last.id);
    expect(claves, contains('herbario-retos-medio'));
    final reto = partida.reto! as RetoDiseno;
    expect(partida.bandeja('raiz'), [
      for (final o in reto.eleccion('raiz').opciones.reversed) o.id,
    ]);
  });
}
