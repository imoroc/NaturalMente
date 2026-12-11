import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/opciones_sin_dibujo.dart';

/// Reglas de contenido que se comprueban al escribir el catálogo, para que un
/// nivel mal hecho falle en el CI y no al jugar.
void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  const niveles = ['facil', 'medio', 'dificil'];

  group('niveles de retos', () {
    for (final actividad in catalogo.actividades) {
      for (final nivel in actividad.nivelesLugar) {
        if (nivel.retos.isEmpty) continue;
        final opciones = nivel.opciones.isNotEmpty
            ? nivel.opciones
            : actividad.opciones;
        final ids = {for (final o in opciones) o.id};

        test('${actividad.id}/${nivel.id} tiene sentido', () {
          // Con menos de cuatro retos la partida se acaba antes de empezar.
          expect(nivel.retos.length, greaterThanOrEqualTo(4));
          final retos = nivel.retos.map((r) => r.id).toList();
          expect(retos.toSet().length, retos.length, reason: 'retos repetidos');
          for (final reto in nivel.retos) {
            expect(reto.pregunta, isNotEmpty, reason: reto.id);
            expect(reto.pista, isNotEmpty, reason: reto.id);
            expect(ids, contains(reto.respuesta), reason: reto.id);
            // Cada respuesta equivocada explica por qué, en lugar de decir
            // solo que está mal.
            for (final opcion in ids) {
              expect(
                reto.frases[opcion],
                isNotNull,
                reason: '${reto.id} no explica la opción $opcion',
              );
            }
          }
        });
      }
    }
  });

  group('cromos', () {
    final porJuego = {for (final a in catalogo.actividades) a.titulo: a};

    test('cada cromo pertenece a un juego del catálogo', () {
      for (final ficha in catalogo.fichas) {
        expect(porJuego[ficha.juego], isNotNull, reason: ficha.id);
        expect(porJuego[ficha.juego]!.zona, ficha.zona, reason: ficha.id);
      }
    });

    test('cada cromo se puede conseguir en algún nivel de su juego', () {
      for (final ficha in catalogo.fichas) {
        final juego = porJuego[ficha.juego]!;
        expect(
          niveles.any(
            (n) => Progreso.fichasDeNivel(juego.id, n).contains(ficha.id),
          ),
          isTrue,
          reason: '${ficha.id} no sale en ningún nivel de ${juego.id}',
        );
      }
    });

    test('los cromos de cada nivel existen y son de ese juego', () {
      final fichas = {for (final f in catalogo.fichas) f.id: f};
      for (final actividad in catalogo.actividades) {
        for (final nivel in niveles) {
          for (final id in Progreso.fichasDeNivel(actividad.id, nivel)) {
            expect(fichas[id], isNotNull, reason: '$id en ${actividad.id}');
            expect(fichas[id]!.juego, actividad.titulo, reason: id);
          }
        }
      }
    });

    test('la pista de cada cromo nombra su juego', () {
      for (final ficha in catalogo.fichas) {
        expect(
          Progreso.pistaDesbloqueoFicha(ficha.id),
          contains('«${ficha.juego}»'),
          reason: ficha.id,
        );
      }
    });
  });

  group('sin pistas en las respuestas', () {
    final crudo = jsonDecode(File('content/catalog.json').readAsStringSync());

    // Todas las preguntas de elegir una respuesta, estén donde estén.
    final preguntas = <Map<String, dynamic>>[];
    void recorrer(Object? o) {
      if (o is Map<String, dynamic>) {
        final opciones = o['opciones'];
        if (opciones is List &&
            opciones.isNotEmpty &&
            opciones.first is Map &&
            o['respuesta'] is String &&
            (o.containsKey('enunciado') || o.containsKey('pregunta'))) {
          preguntas.add(o);
        }
        o.values.forEach(recorrer);
      } else if (o is List) {
        o.forEach(recorrer);
      }
    }

    recorrer(crudo['actividades']);

    test('la respuesta correcta no destaca por ser mucho más larga', () {
      // Comprueba que se recorre de verdad el catálogo: hay unas cien
      // preguntas de opción múltiple (¿Vivo o no vivo? ya no tiene).
      expect(preguntas.length, greaterThan(90));
      for (final p in preguntas) {
        final opciones = (p['opciones'] as List).cast<Map<String, dynamic>>();
        final correcta =
            opciones.firstWhere((o) => o['id'] == p['respuesta'])['nombre']
                as String;
        final otras = [
          for (final o in opciones)
            if (o['id'] != p['respuesta']) (o['nombre'] as String).length,
        ];
        if (correcta.length <= 25 || otras.isEmpty) continue;
        final mayor = otras.reduce((a, b) => a > b ? a : b);
        expect(
          correcta.length,
          lessThanOrEqualTo(mayor * 1.5),
          reason: 'Demasiado larga frente a las demás: «$correcta»',
        );
      }
    });

    test('las tarjetas de clasificar no llevan un dibujo de los ejemplos', () {
      const juegos = {
        'dieta',
        'grupos',
        'polinizacion',
        'estaciones',
        'huerta',
        'vivo',
      };
      for (final actividad in catalogo.actividades) {
        if (!juegos.contains(actividad.id)) continue;
        for (final nivel in actividad.nivelesLugar) {
          for (final opcion in nivel.opciones) {
            expect(opcionSinDibujo(opcion.id), isTrue, reason: opcion.id);
          }
        }
      }
    });

    test('el descriptor de un ejemplo no nombra su grupo', () {
      String limpia(String t) => t
          .toLowerCase()
          .replaceAll(RegExp('[áà]'), 'a')
          .replaceAll(RegExp('[éè]'), 'e')
          .replaceAll(RegExp('[íì]'), 'i')
          .replaceAll(RegExp('[óò]'), 'o')
          .replaceAll(RegExp('[úùü]'), 'u');
      Set<String> raices(String t) => {
        for (final p in RegExp('[a-zñ]+').allMatches(limpia(t)))
          if (p[0]!.length >= 5) p[0]!.substring(0, 5),
      };
      for (final actividad in catalogo.actividades) {
        for (final nivel in actividad.nivelesLugar) {
          final opciones = nivel.opciones.isNotEmpty
              ? nivel.opciones
              : actividad.opciones;
          for (final reto in nivel.retos) {
            final descriptor = pistaRetoNuevoJuego(reto.id, actividad.id);
            final correcta = opciones.firstWhere((o) => o.id == reto.respuesta);
            final otras = {
              for (final o in opciones)
                if (o.id != correcta.id) ...raices(o.nombre),
            };
            final eco = raices(descriptor)
                .intersection(raices(correcta.nombre))
                .difference(otras);
            expect(
              eco,
              isEmpty,
              reason:
                  '${actividad.id}/${reto.id}: «$descriptor» → «${correcta.nombre}»',
            );
          }
        }
      }
    });
  });
}
