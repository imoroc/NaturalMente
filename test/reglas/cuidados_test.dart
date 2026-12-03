import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/reglas/cuidados.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';

void main() {
  late CuidadosCuerpo cuidados;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    cuidados = catalogo.actividades
        .firstWhere((a) => a.id == 'cuidados')
        .cuidados!;
  });

  NivelCuidados nivel(String id) =>
      cuidados.niveles.firstWhere((n) => n.id == id);

  test('cada nivel mira el cuerpo de una forma', () {
    expect(nivel('facil').vistas, ['nino']);
    expect(nivel('medio').vistas, ['por-dentro']);
    expect(nivel('dificil').vistas, ['por-dentro', 'esqueleto']);
  });

  test('todas las partes tienen su forma dibujada', () {
    for (final n in cuidados.niveles) {
      for (final zona in n.zonas) {
        for (final parte in zona.partes) {
          expect(
            formaObjetivoLinterna(zona.dibujo, parte),
            isNotNull,
            reason: '${zona.dibujo}/$parte',
          );
        }
      }
    }
  });

  test('la situación no nombra la parte que se cuida', () {
    for (final n in cuidados.niveles) {
      for (final h in n.habitos) {
        for (final id in h.zonas) {
          final nombre = n.zona(id).nombre.toLowerCase();
          expect(
            h.situacion.toLowerCase().contains(nombre),
            isFalse,
            reason: '${h.id} nombra «$nombre»',
          );
        }
      }
    }
  });

  test('fallar da una pista y no avanza; acertar cuida la parte', () {
    final partida = PartidaCuidados(nivel: nivel('facil'));
    final habito = partida.habitoActual!;
    final otra = partida.nivel.zonas.firstWhere(
      (z) => !habito.zonas.contains(z.id),
    );

    partida.elegirZona(otra.id);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, habito.mal);
    expect(partida.progreso, 0);

    partida.elegirZona(habito.zonas.first);
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.cuidadas(habito.zonas.first), [habito.id]);
    partida.siguiente();
    expect(partida.habitoActual!.id, isNot(habito.id));
  });

  test('vale cualquiera de las partes que la ciencia acepta', () {
    final n = nivel('medio');
    final moverse = n.habitos.firstWhere((h) => h.id == 'moverse-cada-dia');
    expect(moverse.zonas, containsAll(['corazon', 'pulmones']));
    final partida = PartidaCuidados(nivel: n);
    while (partida.habitoActual!.id != 'moverse-cada-dia') {
      partida.elegirZona(partida.habitoActual!.zonas.first);
      partida.siguiente();
    }
    partida.elegirZona('pulmones');
    expect(partida.resultado!.acierto, isTrue);
  });

  test('el nivel se completa con el último hábito', () {
    final n = nivel('dificil');
    final partida = PartidaCuidados(nivel: n);
    for (final h in n.habitos) {
      expect(partida.completa, isFalse);
      partida.elegirZona(h.zonas.last);
      partida.siguiente();
    }
    expect(partida.completa, isTrue);
    expect(partida.resultado!.frase, endsWith(n.despedida));
  });
}
