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
          .where((r) => r.tipo == 'experimento')
          .map((r) => r.factor),
      unorderedEquals(factoresBote),
    );
    expect(nivel('dificil').retos.map((r) => r.tipo), [
      'sembrar',
      'pregunta',
      'planificar',
      'planificar',
      'planificar',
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

  /// Cómo se prepara un bote que solo cambia [factor] respecto al testigo.
  (String, String) preparacion(String factor) => [
    for (final c in contenidosBote)
      for (final s in sitiosBote)
        if (BoteSemilla.testigo
                .diferencias(BoteSemilla.preparado(c, s))
                .join() ==
            factor)
          (c, s),
  ].single;

  group('Medio: diseña tu experimento', () {
    test(
      'cada cosa se puede quitar con un solo cambio, y solo de una forma',
      () {
        for (final f in factoresBote) {
          expect(() => preparacion(f), returnsNormally, reason: f);
        }
        expect(BoteSemilla.testigo.germina, isTrue);
        expect(BoteSemilla.preparado('mojado', 'armario').germina, isTrue);
      },
    );

    test('solo vale un experimento justo', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      final reto = p.reto;
      expect(reto.factor, 'agua');
      expect(p.probar(germinara: true)!.frase, reto.igual);
      p.elegirContenido('seco');
      p.elegirSitio('armario');
      expect(p.cambios, {'agua', 'luz'});
      expect(p.probar(germinara: false)!.frase, startsWith(reto.varias));
      p.elegirContenido('mojado');
      expect(p.probar(germinara: false)!.frase, startsWith(reto.mal));
      expect(p.conclusiones, isEmpty, reason: 'Aún no hay experimento');
      p.elegirSitio('ventana');
      p.elegirContenido('seco');
      final r = p.probar(germinara: true)!;
      expect(r.acierto, isTrue);
      expect(r.frase, contains(p.nivel.prediccionMal));
      expect(p.conclusiones, {'agua': true});
    });

    test('la luz no hace falta, y acertar la predicción se celebra', () {
      final p = PartidaSemilla(nivel: nivel('medio'));
      while (p.reto.factor != 'luz') {
        final (c, s) = preparacion(p.reto.factor);
        p.elegirContenido(c);
        p.elegirSitio(s);
        p.probar(germinara: false);
        p.siguiente();
      }
      expect(p.contenido, 'mojado', reason: 'Cada experimento empieza igual');
      p.elegirSitio('armario');
      final r = p.probar(germinara: true)!;
      expect(r.frase, contains(p.nivel.prediccionBien));
      expect(p.conclusiones['luz'], isFalse);
      expect(p.conclusiones.values.where((v) => v), hasLength(2));
    });
  });

  group('Difícil: planificar la siembra', () {
    test('la judía se prueba a varias profundidades y se apunta', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      final reto = p.reto;
      p.enterrar(.2);
      expect(p.profundidad, 0, reason: 'Va de medio en medio centímetro');
      expect(p.sembrar()!.frase, reto.somera);
      expect(p.siembra!.dormida, isTrue);
      p.enterrar(99);
      expect(p.profundidad, profundidadMaxima);
      expect(p.siembra, isNull, reason: 'Moverla borra la siembra anterior');
      expect(p.sembrar()!.frase, startsWith(reto.mal));
      expect(p.siembra!.subida, reto.maximo);
      p.enterrar(reto.minimo);
      expect(p.sembrar()!.acierto, isTrue);
      expect(p.cuaderno.map((s) => s.motivo), ['somera', 'honda', 'bien']);
    });

    test('la regla de dos o tres veces su tamaño vale para todas', () {
      for (final r in nivel('dificil').retos.where((r) => r.siembra)) {
        if (r.luz) {
          expect(r.minimo, 0, reason: '${r.id} necesita luz');
          continue;
        }
        expect(r.minimo, lessThanOrEqualTo(r.tamano * 2), reason: r.id);
        expect(r.maximo, greaterThanOrEqualTo(r.tamano * 3), reason: r.id);
        expect(r.maximo, lessThan(r.tamano * 4), reason: r.id);
      }
    });

    test('hay que elegir un mes con la tierra a su temperatura', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      while (p.reto.tipo != 'planificar') {
        if (p.reto.tipo == 'sembrar') {
          p.enterrar(p.reto.minimo);
          p.sembrar();
        } else {
          p.responder(p.reto.respuesta);
        }
        p.siguiente();
      }
      final reto = p.reto;
      p.enterrar(reto.minimo);
      expect(p.sembrar(), isNull, reason: 'Falta el mes');
      final frio = [
        for (var m = 1; m <= 12; m++)
          if (p.temperaturaEn(m) < reto.temperaturaMinima) m,
      ];
      final calor = [
        for (var m = 1; m <= 12; m++)
          if (p.temperaturaEn(m) > reto.temperaturaMaxima) m,
      ];
      expect(frio.isNotEmpty || calor.isNotEmpty, isTrue);
      if (frio.isNotEmpty) {
        p.elegirMes(frio.first);
        expect(p.sembrar()!.frase, startsWith(reto.frio));
      }
      if (calor.isNotEmpty) {
        p.elegirMes(calor.first);
        expect(p.sembrar()!.frase, startsWith(reto.caliente));
        expect(p.cuaderno, hasLength(1), reason: 'Solo se apunta la judía');
      }
      final bueno = [
        for (var m = 1; m <= 12; m++)
          if (p.temperaturaEn(m) >= reto.temperaturaMinima &&
              p.temperaturaEn(m) <= reto.temperaturaMaxima)
            m,
      ].first;
      p.elegirMes(bueno);
      expect(p.sembrar()!.acierto, isTrue);
    });

    test('la lechuga necesita luz: tapada no despierta', () {
      final lechuga = nivel('dificil').retos.firstWhere((r) => r.luz);
      final honda = PartidaSemilla.simular(lechuga, 3, temperatura: 15);
      expect(honda.motivo, 'honda');
      expect(honda.dormida, isTrue, reason: 'Ni siquiera germina');
      expect(PartidaSemilla.simular(lechuga, 0, temperatura: 15).salio, isTrue);
    });

    test('al terminar se despide', () {
      final p = PartidaSemilla(nivel: nivel('dificil'));
      while (!p.completa) {
        if (p.reto.siembra) {
          p.enterrar(p.reto.minimo);
          if (p.reto.tipo == 'planificar') {
            p.elegirMes(
              [
                for (var m = 1; m <= 12; m++)
                  if (p.temperaturaEn(m) >= p.reto.temperaturaMinima &&
                      p.temperaturaEn(m) <= p.reto.temperaturaMaxima)
                    m,
              ].first,
            );
          }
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

  test('un laboratorio con una siembra imposible no se carga', () {
    final dificil = nivel('dificil');
    final r = dificil.retos.firstWhere((r) => r.tipo == 'planificar');
    expect(
      () => LaboratorioSemilla(
        niveles: [
          nivel('facil'),
          nivel('medio'),
          NivelSemilla(
            id: dificil.id,
            nombre: dificil.nombre,
            curso: dificil.curso,
            resumen: dificil.resumen,
            intro: dificil.intro,
            curiosidad: dificil.curiosidad,
            despedida: dificil.despedida,
            retos: dificil.retos,
            temperaturas: [
              for (final _ in dificil.temperaturas) r.temperaturaMaxima + 1,
            ],
          ),
        ],
      ),
      throwsArgumentError,
    );
  });
}
