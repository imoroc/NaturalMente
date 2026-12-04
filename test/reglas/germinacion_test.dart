import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/germinacion.dart';
import 'package:naturalmente/reglas/germinacion.dart';

void main() {
  late LaboratorioSemilla laboratorio;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    laboratorio = catalogo.actividades
        .firstWhere((a) => a.id == 'germinacion')
        .germinacion!;
  });

  NivelSemilla nivel(String id) =>
      laboratorio.niveles.firstWhere((n) => n.id == id);

  test('cada nivel es una investigación distinta', () {
    expect(nivel('facil').retos.map((r) => r.tipo).take(4), [
      'remojar',
      'pelar',
      'abrir',
      'buscar',
    ]);
    expect(
      nivel('medio').retos
          .where((r) => r.tipo == 'detective')
          .map((r) => r.problema),
      unorderedEquals(problemasHuerto),
    );
    expect(nivel('dificil').retos.map((r) => r.tipo), [
      'girar',
      'girar',
      'pregunta',
      'cotiledones',
      'pregunta',
      'pregunta',
    ]);
  });

  group('Fácil: lo que hay dentro de una judía', () {
    test('solo se ablanda en agua', () {
      final p = PartidaSemilla(nivel: nivel('facil'));
      final reto = p.reto;
      expect(p.hinchada, isFalse);
      final sol = reto.opciones.firstWhere((o) => o.id == 'sol');
      expect(p.remojar('sol')!.frase, sol.frase);
      expect(p.hinchada, isFalse);
      expect(
        p.remojar('nevera')!.frase,
        endsWith(reto.pista),
        reason: 'Al segundo fallo llega la pista',
      );
      expect(p.remojar('agua')!.acierto, isTrue);
      expect(p.hinchada, isTrue);
    });

    test('pelar y abrir se hacen con el dedo y no se evalúan', () {
      final p = PartidaSemilla(nivel: nivel('facil'));
      p.remojar('agua');
      p.siguiente();
      final pelar = p.reto;
      p.pelar(.6);
      expect(p.reto.tipo, 'pelar');
      expect(p.resultado, isNull);
      p.pelar(.6);
      expect(p.reto.tipo, 'abrir', reason: 'Pelada del todo, se sigue');
      expect(p.hecho, isFalse);
      expect(p.frase, startsWith(pelar.bien));
      expect(p.frase, endsWith(p.reto.pregunta));
      p.abrir(1);
      expect(p.reto.tipo, 'buscar');
    });

    test('la plantita es la parte pequeña, no las mitades gordas', () {
      final p = PartidaSemilla(nivel: nivel('facil'));
      p.remojar('agua');
      p.siguiente();
      p.pelar(1);
      p.abrir(1);
      expect(p.buscar('cotiledon')!.acierto, isFalse);
      expect(p.buscar('embrion')!.acierto, isTrue);
    });
  });

  group('Medio: el huerto detective', () {
    test('cada maceta se arregla con una herramienta distinta', () {
      final medio = nivel('medio');
      final arreglos = [
        for (final r in medio.retos)
          if (r.tipo == 'detective') r.respuesta,
      ];
      expect(arreglos.toSet(), hasLength(arreglos.length));
      expect(
        medio.herramientas.map((h) => h.id),
        containsAll([...arreglos, 'luz']),
        reason: 'La lámpara no arregla ninguna: no hace falta luz',
      );
    });

    test('una herramienta equivocada no la arregla, y al segundo fallo hay '
        'pista', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      final reto = p.reto;
      final luz = p.nivel.herramientas.firstWhere((h) => h.id == 'luz');
      expect(p.usar('luz')!.frase, luz.frase);
      expect(p.hecho, isFalse);
      expect(p.usar('nada'), isNull);
      final otra = p.nivel.herramientas.firstWhere(
        (h) => h.id != reto.respuesta && h.id != 'luz',
      );
      expect(p.usar(otra.id)!.frase, '${otra.frase} ${reto.pista}');
      expect(p.usar(reto.respuesta)!.acierto, isTrue);
      expect(p.usar(reto.respuesta), isNull, reason: 'Ya está arreglada');
    });

    test('al terminar se despide', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      while (!p.completa) {
        if (p.reto.tipo == 'detective') {
          p.usar(p.reto.respuesta);
        } else {
          p.responder(p.reto.respuesta);
        }
        p.siguiente();
      }
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  group('Difícil: el germinador de cristal', () {
    test('al girar el bote, la raíz siempre crece hacia abajo', () {
      expect(PartidaSemilla.direccionGirada(90), 'izquierda');
      expect(PartidaSemilla.direccionGirada(180), 'arriba');
      expect(PartidaSemilla.direccionGirada(270), 'derecha');
      final p = PartidaSemilla(nivel: nivel('dificil'));
      final reto = p.reto;
      expect(reto.giro, 90);
      expect(p.predecirRaiz('izquierda')!.frase, reto.recta);
      expect(p.predecirRaiz('arriba')!.frase, startsWith(reto.mal));
      expect(p.predecirRaiz('dentro'), isNull);
      expect(p.predecirRaiz('abajo')!.acierto, isTrue);
      p.siguiente();
      expect(p.reto.giro, 180);
      expect(
        p.predecirRaiz('arriba')!.frase,
        p.reto.recta,
        reason: 'Boca abajo, la raíz apunta al techo',
      );
      expect(p.predecirRaiz('abajo')!.acierto, isTrue);
    });

    test('con más cotiledones, más crece', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      while (p.reto.tipo != 'cotiledones') {
        if (p.reto.tipo == 'girar') {
          p.predecirRaiz(PartidaSemilla.raizCreceHacia);
        } else {
          p.responder(p.reto.respuesta);
        }
        p.siguiente();
      }
      final reto = p.reto;
      final reales = PartidaSemilla.alturasReales;
      expect(reales['dos']! > reales['uno']! && reales['uno']! > 0, isTrue);
      expect(p.comprobarCotiledones()!.frase, reto.igual);
      p.predecirAltura('dos', 1);
      p.predecirAltura('uno', 3);
      p.predecirAltura('cero', 5);
      expect(p.comprobarCotiledones()!.frase, startsWith(reto.mal));
      p.predecirAltura('dos', 99);
      expect(p.alturas['dos'], PartidaSemilla.alturaMaxima);
      p.predecirAltura('uno', 2);
      p.predecirAltura('cero', 0);
      expect(p.ordenCotiledones, isTrue);
      expect(p.comprobarCotiledones()!.acierto, isTrue);
      p.predecirAltura('dos', 0);
      expect(p.alturas['dos'], PartidaSemilla.alturaMaxima, reason: 'Hecho');
    });

    test('al terminar se despide', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      while (!p.completa) {
        switch (p.reto.tipo) {
          case 'girar':
            p.predecirRaiz(PartidaSemilla.raizCreceHacia);
          case 'cotiledones':
            p.predecirAltura('dos', 3);
            p.predecirAltura('uno', 2);
            p.predecirAltura('cero', 1);
            p.comprobarCotiledones();
          default:
            p.responder(p.reto.respuesta);
        }
        p.siguiente();
        if (!p.completa) {
          expect(p.alturas.values, everyElement(0), reason: 'Empieza de cero');
        }
      }
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
      expect(p.progreso, 1);
    });
  });

  test('un huerto con una herramienta que no existe no se carga', () {
    final medio = nivel('medio');
    expect(
      () => LaboratorioSemilla(
        niveles: [
          nivel('facil'),
          NivelSemilla(
            id: medio.id,
            nombre: medio.nombre,
            curso: medio.curso,
            resumen: medio.resumen,
            intro: medio.intro,
            curiosidad: medio.curiosidad,
            despedida: medio.despedida,
            retos: medio.retos,
            herramientas: medio.herramientas
                .where((h) => h.id != 'regar')
                .toList(),
          ),
          nivel('dificil'),
        ],
      ),
      throwsArgumentError,
    );
  });
}
