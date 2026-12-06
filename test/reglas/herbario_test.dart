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

  /// Juega bien todo lo que queda antes de la pregunta final.
  void jugarFases(PartidaHerbario partida) {
    while (partida.fase != null) {
      switch (partida.fase!) {
        case FaseMontar():
          for (final pieza in partida.planta!.piezas) {
            partida.colocar(pieza.id, pieza.lugar);
          }
        case FaseComparar():
          partida.clasificar(partida.muestra!.grupo);
        case FaseRecoger(:final plantas):
          for (final planta in plantas.where((p) => p.recoger)) {
            partida.recoger(planta.id);
          }
        case FasePrensar(:final pasosPrensa):
          for (final paso in pasosPrensa) {
            partida.prensar(paso.id);
          }
        case FaseEtiquetar(:final datos):
          while (partida.campo != null) {
            partida.etiquetar(
              datos.firstWhere((d) => d.lugar == partida.campo!.id).id,
            );
          }
      }
      partida.avanzar();
    }
  }

  test('los tres niveles tienen fases distintas y una pregunta final', () {
    expect(herbario.niveles.map((n) => n.fases.map((f) => f.runtimeType)), [
      [FaseMontar],
      [FaseComparar],
      [FaseRecoger, FasePrensar, FaseEtiquetar],
    ]);
    final montar = nivel('facil').fases.single as FaseMontar;
    expect(montar.plantas.map((p) => p.id), ['pino', 'amapola', 'cactus']);
    final comparar = nivel('medio').fases.single as FaseComparar;
    expect(comparar.rondas.map((r) => r.id), ['raiz', 'nervios', 'flor']);
  });

  test('Fácil: la bandeja mezcla piezas de otras plantas', () {
    final partida = PartidaHerbario(nivel: nivel('facil'));
    final planta = partida.planta!;
    expect(partida.bandeja, hasLength(5));
    expect(
      partida.bandeja.where((p) => !planta.piezas.contains(p)),
      hasLength(2),
    );
  });

  test('Fácil: un fallo explica por qué y el segundo añade la pista', () {
    final partida = PartidaHerbario(nivel: nivel('facil'));
    final ajena = partida.bandeja.firstWhere(
      (p) => !partida.planta!.piezas.contains(p),
    );
    partida.colocar(ajena.id, ajena.lugar);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, fraseOtraPlanta);
    expect(partida.seleccionada, ajena.id);

    final raiz = partida.planta!.pieza('raiz');
    partida.colocar(raiz.id, 'hoja');
    expect(partida.resultado!.frase, '$fraseOtroHueco $pistaMontar');
    expect(partida.resultado!.gesto, 'pista');
    expect(partida.colocadas, isEmpty);
    expect(partida.progreso, 0);

    partida.colocar(raiz.id, 'raiz');
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.colocadas, {raiz.id});
    expect(partida.pendiente, isFalse);
  });

  test('Fácil: al completar una planta se cuenta su dato y se pasa a la '
      'siguiente', () {
    final partida = PartidaHerbario(nivel: nivel('facil'));
    final pino = partida.planta!;
    for (final pieza in pino.piezas) {
      partida.colocar(pieza.id, pieza.lugar);
    }
    expect(partida.plantaTerminada, isTrue);
    expect(partida.pendiente, isTrue);
    expect(partida.resultado!.frase, endsWith(pino.dato));
    // Mientras se ve el acierto no se puede seguir colocando.
    partida.colocar(pino.piezas.first.id, pino.piezas.first.lugar);
    expect(partida.colocadas, hasLength(3));
    partida.avanzar();
    expect(partida.planta!.id, 'amapola');
    expect(partida.indicePlanta, 1);
    expect(partida.colocadas, isEmpty);
  });

  test('Medio: cada acierto se apunta en la tabla de la ronda', () {
    final partida = PartidaHerbario(nivel: nivel('medio'));
    final ronda = partida.ronda!;
    final muestra = partida.muestra!;
    final otro = ronda.grupos.firstWhere((g) => g.id != muestra.grupo).id;
    partida.clasificar(otro);
    expect(partida.resultado!.frase, fraseOtroGrupo);
    partida.clasificar(otro);
    expect(partida.resultado!.frase, '$fraseOtroGrupo ${ronda.pista}');
    expect(partida.tabla, isEmpty);

    partida.clasificar(muestra.grupo);
    expect(partida.resultado!.frase, muestra.frase);
    expect(partida.tabla[ronda.id], {muestra.id: muestra.grupo});
    expect(partida.pendiente, isTrue);
    partida.avanzar();
    expect(partida.muestra!.id, isNot(muestra.id));
  });

  test('Medio: la tabla completa enseña qué rasgos van juntos', () {
    final partida = PartidaHerbario(nivel: nivel('medio'));
    jugarFases(partida);
    expect(partida.enPregunta, isTrue);
    final tabla = partida.tabla;
    for (final planta in ['tulipan', 'lirio']) {
      expect(tabla['raiz']![planta], 'cabellera');
      expect(tabla['nervios']![planta], 'paralelos');
      expect(tabla['flor']![planta], 'tres');
    }
    for (final planta in ['amapola', 'geranio']) {
      expect(tabla['raiz']![planta], 'pivotante');
      expect(tabla['nervios']![planta], 'red');
      expect(tabla['flor']![planta], 'cinco');
    }
  });

  test('Difícil: no se recoge lo protegido ni lo que es único', () {
    final partida = PartidaHerbario(nivel: nivel('dificil'));
    final fase = partida.fase! as FaseRecoger;
    for (final planta in fase.plantas.where((p) => !p.recoger)) {
      partida.recoger(planta.id);
      expect(partida.resultado!.acierto, isFalse);
      expect(partida.resultado!.frase, startsWith(planta.frase));
    }
    expect(partida.descartadas, hasLength(2));
    expect(partida.recogidas, isEmpty);
    final buenas = fase.plantas.where((p) => p.recoger).toList();
    partida.recoger(buenas.first.id);
    expect(partida.pendiente, isFalse);
    partida.recoger(buenas.last.id);
    expect(partida.pendiente, isTrue);
    partida.avanzar();
    expect(partida.fase, isA<FasePrensar>());
  });

  test('Difícil: los pasos de la prensa van en orden', () {
    final partida = PartidaHerbario(nivel: nivel('dificil'));
    jugarFasesHasta(partida, FasePrensar);
    final pasos = (partida.fase! as FasePrensar).pasosPrensa;
    partida.prensar(pasos.last.id);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, pasos.last.mal);
    expect(partida.prensados, 0);
    for (final paso in pasos) {
      partida.prensar(paso.id);
      expect(partida.resultado!.acierto, isTrue);
    }
    expect(partida.prensados, pasos.length);
    // Un paso ya hecho no cuenta otra vez.
    final antes = partida.resultado;
    partida.prensar(pasos.first.id);
    expect(identical(partida.resultado, antes), isTrue);
  });

  test('Difícil: en la etiqueta no van opiniones y cada dato tiene su '
      'campo', () {
    final partida = PartidaHerbario(nivel: nivel('dificil'));
    jugarFasesHasta(partida, FaseEtiquetar);
    final fase = partida.fase! as FaseEtiquetar;
    final opinion = fase.datos.firstWhere((d) => d.lugar.isEmpty);
    partida.etiquetar(opinion.id);
    expect(partida.resultado!.frase, opinion.frase);
    final ajeno = fase.datos.firstWhere(
      (d) => d.lugar.isNotEmpty && d.lugar != partida.campo!.id,
    );
    partida.etiquetar(ajeno.id);
    expect(partida.resultado!.frase, '$fraseOtroCampo ${partida.campo!.pista}');
    expect(partida.etiqueta, isEmpty);
    final bueno = fase.datos.firstWhere((d) => d.lugar == partida.campo!.id);
    partida.etiquetar(bueno.id);
    expect(partida.etiqueta, {bueno.lugar: bueno.id});
    expect(partida.campo!.id, isNot(bueno.lugar));
  });

  test('cada nivel termina solo al acertar la pregunta final', () {
    for (final n in herbario.niveles) {
      final partida = PartidaHerbario(nivel: n);
      jugarFases(partida);
      expect(partida.enPregunta, isTrue, reason: n.id);
      expect(partida.completa, isFalse);
      final mal = n.pregunta.opciones.firstWhere(
        (o) => o.id != n.pregunta.respuesta,
      );
      partida.responder(mal.id);
      expect(partida.completa, isFalse);
      expect(partida.resultado!.frase, n.pregunta.frases[mal.id]);
      partida.responder(n.pregunta.respuesta);
      expect(partida.completa, isTrue);
      expect(partida.progreso, 1, reason: n.id);
    }
  });

  test('una partida nueva empieza desde cero', () {
    final primera = PartidaHerbario(nivel: nivel('facil'));
    final pieza = primera.planta!.piezas.first;
    primera.colocar(pieza.id, pieza.lugar);
    final segunda = PartidaHerbario(nivel: nivel('facil'));
    expect(segunda.colocadas, isEmpty);
    expect(segunda.progreso, 0);
    expect(segunda.resultado, isNull);
  });
}

/// Juega bien hasta llegar a una fase del tipo [tipo].
void jugarFasesHasta(PartidaHerbario partida, Type tipo) {
  while (partida.fase != null && partida.fase.runtimeType != tipo) {
    switch (partida.fase!) {
      case FaseRecoger(:final plantas):
        for (final planta in plantas.where((p) => p.recoger)) {
          partida.recoger(planta.id);
        }
      case FasePrensar(:final pasosPrensa):
        for (final paso in pasosPrensa) {
          partida.prensar(paso.id);
        }
      default:
        throw StateError('Fase no prevista');
    }
    partida.avanzar();
  }
}
