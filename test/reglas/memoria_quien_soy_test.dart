import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/adivinanza.dart';
import 'package:naturalmente/reglas/adivinanza.dart';
import 'package:naturalmente/reglas/memoria.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final memoria = catalogo.actividades
      .firstWhere((a) => a.id == 'memoria-plantas')
      .memoria!;
  final adivinanza = catalogo.actividades
      .firstWhere((a) => a.id == 'quien-soy')
      .adivinanza!;

  test('Memoria: dos cartas que no van juntas se tapan al tocar otra', () {
    final nivel = memoria.niveles.first;
    final partida = PartidaMemoria(nivel: nivel);
    final [p1, p2, ...] = nivel.parejas;

    expect(
      partida.tocar('${p1.id}-a'),
      isFalse,
      reason: 'una carta sola no se evalúa',
    );
    expect(
      partida.tocar('${p2.id}-b'),
      isFalse,
      reason: 'sin haber visto la pareja de la primera, es explorar',
    );
    expect(partida.resultado!.estado, 'explorando');
    expect(partida.visible('${p1.id}-a'), isTrue);

    partida.tocar('${p1.id}-b');
    expect(partida.visible('${p1.id}-a'), isFalse);
    expect(partida.visible('${p1.id}-b'), isTrue);
    expect(partida.tocar('${p1.id}-a'), isTrue);
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.encontrada(p1.id), isTrue);
  });

  test('Memoria: solo es un fallo destapar dos cartas que ya se habían '
      'visto las dos', () {
    final nivel = memoria.niveles.first;
    final partida = PartidaMemoria(nivel: nivel);
    final [p1, p2, p3, ...] = nivel.parejas;

    // Dos cartas nuevas: explorar.
    partida.tocar('${p1.id}-a');
    expect(partida.tocar('${p2.id}-a'), isFalse);
    expect(partida.resultado!.estado, 'explorando');
    // Una nueva y una ya vista: tampoco es fallo.
    partida.tocar('${p3.id}-a');
    expect(partida.tocar('${p1.id}-a'), isFalse);
    expect(partida.resultado!.estado, 'explorando');
    // Aunque la primera sea nueva y su pareja ya haya salido: se está
    // destapando una carta que nunca se había visto.
    partida.tocar('${p2.id}-b');
    expect(partida.tocar('${p3.id}-a'), isFalse);
    expect(partida.resultado!.estado, 'explorando');
    // Una ya vista y otra nueva, en ese orden: explorar.
    partida.tocar('${p1.id}-a');
    expect(partida.tocar('${p3.id}-b'), isFalse);
    // Las dos ya vistas y no van juntas: ahora sí es un fallo.
    partida.tocar('${p1.id}-a');
    expect(partida.tocar('${p2.id}-a'), isTrue);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.estado, 'noPareja');
    // Y acertar después sí cuenta.
    partida.tocar('${p2.id}-b');
    expect(partida.tocar('${p2.id}-a'), isTrue);
    expect(partida.resultado!.acierto, isTrue);
  });

  test('Memoria: al encontrar todas las parejas el nivel se completa', () {
    for (final nivel in memoria.niveles) {
      final partida = PartidaMemoria(nivel: nivel);
      for (final pareja in nivel.parejas) {
        partida.tocar('${pareja.id}-a');
        partida.tocar('${pareja.id}-b');
      }
      expect(partida.completa, isTrue);
      expect(partida.resultado!.frase, contains(nivel.despedida));
    }
    expect(memoria.niveles.map((n) => n.cartas.length), [6, 10, 12]);
  });

  test('¿Quién soy?: un fallo descarta el animal y muestra otra pista', () {
    final nivel = adivinanza.niveles.first;
    final partida = PartidaAdivinanza(adivinanza: adivinanza, nivel: nivel);
    final ronda = partida.ronda!;
    final otro = ronda.opciones.firstWhere((id) => id != ronda.respuesta);

    expect(partida.pistasVistas, 1);
    partida.adivinar(otro);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.descartado(otro), isTrue);
    expect(partida.pistasVistas, 2);
    expect(
      partida.resultado!.frase,
      contains(adivinanza.animal(otro).conArticulo),
    );

    partida.otraPista();
    expect(partida.pistasVistas, 3);
    expect(partida.quedanPistas, isFalse);

    partida.adivinar(ronda.respuesta);
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.pistasUltimoAcierto, 3);
    expect(partida.indiceRonda, 0);
    expect(partida.ronda, ronda);
    expect(partida.resuelta, isTrue);
    partida.siguiente();
    expect(partida.indiceRonda, 1);
    expect(partida.pistasVistas, 1);
  });

  test('¿Quién soy?: más opciones en Medio y clave dicotómica en Difícil', () {
    expect(
      adivinanza.niveles.take(2).map((n) => n.rondas.first.opciones.length),
      [3, 4],
    );
    expect(adivinanza.niveles.map((n) => n.conClave), [false, false, true]);
    for (final nivel in adivinanza.niveles) {
      final partida = PartidaAdivinanza(adivinanza: adivinanza, nivel: nivel);
      for (final ronda in nivel.rondas) {
        if (nivel.conClave) {
          for (final (_, lado) in nivel.camino(ronda.grupo)!) {
            partida.elegir(lado);
          }
        } else {
          partida.adivinar(ronda.respuesta);
        }
        partida.siguiente();
      }
      expect(partida.completa, isTrue);
      expect(partida.resultado!.frase, contains(nivel.despedida));
    }
  });

  group('¿Quién soy? Difícil: clave dicotómica', () {
    final nivel = adivinanza.niveles.last;

    test('la clave separa vertebrados e invertebrados y llega a diez grupos '
        'distintos', () {
      final primera = nivel.clave.first;
      expect(primera.a.siguiente, isNotEmpty);
      expect(primera.b.siguiente, isNotEmpty);
      expect(nivel.grupos, hasLength(10));
      // Los animales caen en grupos distintos, de los dos lados.
      final grupos = {for (final r in nivel.rondas) r.grupo};
      expect(grupos, hasLength(nivel.rondas.length));
      final lados = {
        for (final r in nivel.rondas) nivel.camino(r.grupo)!.first.$2,
      };
      expect(lados, {'a', 'b'});
    });

    test('una frase que no describe al animal se explica y no avanza; la '
        'buena sigue hasta su grupo', () {
      final partida = PartidaAdivinanza(adivinanza: adivinanza, nivel: nivel);
      final ronda = partida.ronda!;
      expect(ronda.respuesta, 'murcielago');
      expect(partida.parejaActual!.id, '1');
      expect(partida.elegir('b'), JugadaClave.fallo);
      expect(partida.resultado!.frase, ronda.avisos['1']);
      expect(partida.ladoFallado, 'b');
      expect(partida.parejaActual!.id, '1');
      expect(partida.elegir('x'), JugadaClave.nada);

      expect(partida.elegir('a'), JugadaClave.sigue);
      expect(partida.ladoFallado, isNull);
      expect(partida.parejaActual!.id, '2');
      // Vuela, pero tiene pelo: no es un ave.
      expect(partida.elegir('b'), JugadaClave.fallo);
      expect(partida.resultado!.frase, ronda.avisos['2']);
      expect(partida.elegir('a'), JugadaClave.grupo);
      expect(partida.resuelta, isTrue);
      expect(partida.parejaActual, isNull);
      expect(partida.resultado!.frase, ronda.frase);
      expect(partida.elegidas.map((e) => e.$2), ['a', 'a']);

      partida.siguiente();
      expect(partida.ronda!.respuesta, 'salamandra');
      expect(partida.elegidas, isEmpty);
      expect(partida.parejaActual!.id, '1');
    });

    test('solo la última frase de la última ronda completa el nivel', () {
      final partida = PartidaAdivinanza(adivinanza: adivinanza, nivel: nivel);
      for (final ronda in nivel.rondas) {
        final camino = nivel.camino(ronda.grupo)!;
        for (var i = 0; i < camino.length; i++) {
          final ultima = ronda == nivel.rondas.last && i == camino.length - 1;
          expect(partida.completaria(camino[i].$2), ultima);
          partida.elegir(camino[i].$2);
        }
        partida.siguiente();
      }
      expect(partida.completa, isTrue);
    });

    test('rechaza una clave en la que un grupo sale dos veces', () {
      final mapa = jsonDecode(File('content/catalog.json').readAsStringSync());
      final datos = (mapa['actividades'] as List).firstWhere(
        (a) => a['id'] == 'quien-soy',
      )['adivinanza'];
      expect(() => Adivinanza.desdeMapa(datos), returnsNormally);
      final clave = datos['niveles'][2]['clave'] as List;
      clave.last['b']['grupo'] = clave.last['a']['grupo'];
      expect(() => Adivinanza.desdeMapa(datos), throwsArgumentError);
    });
  });
}
