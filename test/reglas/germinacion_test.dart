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
    expect(nivel('medio').retos.first.tipo, 'esperar');
    expect(
      nivel('medio').retos
          .where((r) => r.tipo == 'pareja')
          .map((r) => r.factor),
      unorderedEquals(factoresBote),
    );
    expect(
      nivel('dificil').retos.where((r) => r.tipo == 'sembrar'),
      hasLength(3),
    );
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

  group('Medio: los cinco botes', () {
    test('germina con agua, aire y calor, aunque no tenga luz', () {
      final botes = {for (final b in nivel('medio').botes) b.id: b};
      expect([
        for (final b in botes.values)
          if (b.germina) b.id,
      ], unorderedEquals(['mojado', 'armario']));
    });

    test('cada factor se demuestra con una sola pareja de botes', () {
      for (final reto in nivel(
        'medio',
      ).retos.where((r) => r.tipo == 'pareja')) {
        expect(
          LaboratorioSemilla.parejasDe(nivel('medio').botes, reto.factor),
          hasLength(1),
          reason: reto.factor,
        );
      }
    });

    test('el primer bote solo se elige; el segundo comprueba la pareja', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      expect(p.tocarBote('seco'), isNull, reason: 'Aún hay que esperar');
      p.pasarDias();
      expect(p.diasPasados, isTrue);
      expect(p.reto.factor, 'agua');
      expect(p.tocarBote('seco'), isNull);
      expect(p.elegidos, ['seco']);
      p.tocarBote('seco');
      expect(p.elegidos, isEmpty, reason: 'Tocarlo otra vez lo suelta');
      p.tocarBote('seco');
      final mal = p.tocarBote('armario')!;
      expect(mal.acierto, isFalse, reason: 'Cambian el agua y la luz');
      expect(mal.frase, p.reto.mal);
      expect(p.elegidos, isEmpty);
      p.tocarBote('mojado');
      expect(p.tocarBote('seco')!.acierto, isTrue);
    });

    test('para el frío no vale comparar con un bote con luz', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      p.pasarDias();
      while (p.reto.factor != 'calor') {
        final (a, b) = LaboratorioSemilla.parejasDe(
          p.nivel.botes,
          p.reto.factor,
        ).single;
        p.tocarBote(a.id);
        p.tocarBote(b.id);
        p.siguiente();
      }
      p.tocarBote('mojado');
      expect(p.tocarBote('nevera')!.acierto, isFalse);
      p.tocarBote('armario');
      expect(p.tocarBote('nevera')!.acierto, isTrue);
    });
  });

  group('Difícil: a qué profundidad', () {
    test('las semillas más pequeñas se siembran menos hondas', () {
      final siembras = nivel('dificil').retos
          .where((r) => r.tipo == 'sembrar')
          .toList();
      for (var i = 1; i < siembras.length; i++) {
        expect(siembras[i].tamano, lessThan(siembras[i - 1].tamano));
        expect(siembras[i].maximo, lessThan(siembras[i - 1].maximo));
      }
    });

    test('demasiado arriba se seca; demasiado hondo se acaba la comida', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      final reto = p.reto;
      p.enterrar(.2);
      expect(p.profundidad, 0, reason: 'Va de medio en medio centímetro');
      final arriba = p.sembrar()!;
      expect(arriba.frase, reto.somera);
      expect(p.siembra!.subida, 0);
      p.enterrar(99);
      expect(p.profundidad, profundidadMaxima);
      expect(p.siembra, isNull, reason: 'Moverla borra la siembra anterior');
      final hondo = p.sembrar()!;
      expect(hondo.frase, startsWith(reto.mal));
      expect(p.siembra!.subida, reto.maximo);
      expect(p.siembra!.salio, isFalse);
      p.enterrar(reto.minimo);
      expect(p.sembrar()!.acierto, isTrue);
      expect(p.siembra!.salio, isTrue);
    });

    test('la siembra simulada es la misma que la evaluada', () {
      final reto = nivel('dificil').retos.first;
      for (var d = 0.0; d <= profundidadMaxima; d += .5) {
        final p = PartidaSemilla(nivel: nivel('dificil'))..enterrar(d);
        p.sembrar();
        final s = PartidaSemilla.simular(reto, d);
        expect(p.siembra!.salio, s.salio);
        expect(p.siembra!.subida, s.subida);
      }
    });

    test('al terminar se despide', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      while (!p.completa) {
        if (p.reto.tipo == 'sembrar') {
          p.enterrar(p.reto.minimo);
          p.sembrar();
        } else {
          p.responder(p.reto.respuesta);
        }
        p.siguiente();
      }
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
      expect(p.progreso, 1);
    });
  });

  test('un laboratorio sin pareja única no se carga', () {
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
            botes: medio.botes.where((b) => b.id != 'seco').toList(),
          ),
          nivel('dificil'),
        ],
      ),
      throwsArgumentError,
    );
  });
}
