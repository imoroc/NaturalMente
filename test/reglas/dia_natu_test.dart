import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/reglas/dia_natu.dart';

void main() {
  late DiaNatu dia;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    dia = catalogo.actividades.firstWhere((a) => a.id == 'habitos').dia!;
  });

  NivelDia nivel(String id) => dia.niveles.firstWhere((n) => n.id == id);

  /// Avanza [p] hasta el primer paso del tipo [tipo], jugando bien los
  /// anteriores.
  void irA(PartidaDia p, String tipo) {
    while (p.paso.tipo != tipo) {
      final paso = p.paso;
      expect(paso.tipo, 'momento', reason: 'Solo se saltan momentos');
      p.elegir(paso.opciones.firstWhere((o) => o.mejor).id);
      p.siguiente();
    }
  }

  group('momentos del día', () {
    test('una opción peor enseña qué pasaría sin tocar los medidores', () {
      final p = PartidaDia(nivel: nivel('facil'));
      final antes = Map.of(p.medidores);
      final paso = p.paso;
      final peor = paso.opciones.firstWhere((o) => !o.mejor);

      final mal = p.elegir(peor.id)!;
      expect(mal.acierto, isFalse);
      expect(mal.frase, peor.frase);
      expect(mal.gesto, 'pensando');
      expect(p.vistaPrevia, peor.efectos);
      expect(p.medidores, antes);
      expect(p.pasoHecho, isFalse);
      expect(p.repetidos, contains(paso.id));

      expect(
        p.elegir(peor.id)!.gesto,
        'pista',
        reason: 'Al segundo fallo en lo mismo, Natu da una pista',
      );

      final mejor = paso.opciones.firstWhere((o) => o.mejor);
      final bien = p.elegir(mejor.id)!;
      expect(bien.acierto, isTrue);
      expect(p.pasoHecho, isTrue);
      expect(p.vistaPrevia, isEmpty);
      for (final MapEntry(:key, :value) in mejor.efectos.entries) {
        expect(p.medidores[key], (antes[key]! + value).clamp(0, 100));
      }
      expect(p.elegir(mejor.id), isNull, reason: 'Ya está hecho');
    });

    test('lo que sube o baja al acertar se sigue viendo en el momento '
        'siguiente', () {
      final p = PartidaDia(nivel: nivel('facil'));
      expect(p.ultimoCambio, isEmpty);
      final mejor = p.paso.opciones.firstWhere((o) => o.mejor);
      p.elegir(mejor.id);
      expect(p.ultimoCambio, mejor.efectos);
      p.siguiente();
      expect(
        p.ultimoCambio,
        mejor.efectos,
        reason: 'Al pasar de momento todavía se ve qué cambió',
      );
      final peor = p.paso.opciones.firstWhere((o) => !o.mejor);
      p.elegir(peor.id);
      expect(p.ultimoCambio, isEmpty, reason: 'Ahora manda la vista previa');
      expect(p.vistaPrevia, peor.efectos);
    });

    test('en cada momento la mejor opción no empeora ningún medidor', () {
      for (final n in dia.niveles) {
        for (final paso in n.pasos.where((p) => p.tipo == 'momento')) {
          final mejor = paso.opciones.firstWhere((o) => o.mejor);
          expect(
            mejor.efectos.values,
            everyElement(greaterThan(0)),
            reason: '${paso.id} de ${n.id}',
          );
          for (final o in paso.opciones.where((o) => !o.mejor)) {
            expect(
              o.efectos.values.any((v) => v < 0),
              isTrue,
              reason: '${o.id} en ${paso.id} tiene que costar algo',
            );
          }
        }
      }
    });

    test('el repaso pregunta qué subió más el medidor', () {
      final p = PartidaDia(nivel: nivel('facil'));
      irA(p, 'repaso');
      expect(p.opcionesRepaso, hasLength(6));
      final buena = p.respuestaRepaso!;
      expect(buena.id, 'desayuno-completo');
      final otra = p.opcionesRepaso.firstWhere((o) => o.id != buena.id);
      expect(p.responderRepaso(otra.id)!.acierto, isFalse);
      final bien = p.responderRepaso(buena.id)!;
      expect(bien.acierto, isTrue);
      expect(p.completa, isTrue);
      expect(bien.frase, endsWith(nivel('facil').despedida));
    });
  });

  group('la tarde', () {
    late PartidaDia p;
    setUp(() => p = PartidaDia(nivel: nivel('medio')));

    void poner(List<String> ids) {
      for (final id in ids) {
        expect(p.ponerBloque(id), isTrue, reason: 'Cabe $id');
      }
    }

    test('no se vive hasta que está llena y no se pasa del tiempo', () {
      poner(['deberes', 'parque']);
      expect(p.tardeLlena, isFalse);
      expect(p.vivirTarde(), isNull);
      poner(['merienda', 'leer']);
      expect(p.tardeLlena, isTrue);
      expect(p.ponerBloque('tele'), isFalse);
      p.quitarBloque(3);
      expect(p.minutosTarde, 150);
    });

    test('cada regla que no se cumple cuenta qué le pasa a Natu', () {
      final reglas = {for (final r in p.paso.reglas) r.tipo: r.frase};
      final casos = {
        'deberes': ['parque', 'merienda', 'leer', 'ducha', 'tele'],
        'comer': ['deberes', 'parque', 'leer', 'ducha'],
        'mover': ['deberes', 'merienda', 'leer', 'ducha', 'tele'],
        'pantalla': ['videojuego', 'videojuego', 'tele', 'deberes', 'merienda'],
      };
      for (final MapEntry(key: regla, value: bloques) in casos.entries) {
        p = PartidaDia(nivel: nivel('medio'));
        poner(bloques);
        final r = p.vivirTarde()!;
        expect(r.acierto, isFalse, reason: regla);
        expect(r.frase, reglas[regla], reason: regla);
        expect(p.vistaPrevia, isNotEmpty);
      }
    });

    test('una tarde equilibrada sale bien', () {
      poner(['deberes', 'parque', 'merienda', 'tele']);
      final r = p.vivirTarde()!;
      expect(r.acierto, isTrue);
      expect(p.pasoHecho, isTrue);
    });
  });

  group('a dormir', () {
    late PartidaDia p;
    setUp(() {
      p = PartidaDia(nivel: nivel('medio'));
      for (final id in ['deberes', 'parque', 'merienda', 'leer']) {
        p.ponerBloque(id);
      }
      p.vivirTarde();
      p.siguiente();
      irA(p, 'dormir');
    });

    test('el reloj empieza tarde y se mueve de media en media hora', () {
      expect(p.acostarse, 23);
      expect(p.horasDormidas, 8.5);
      p.moverReloj(21.2);
      expect(p.acostarse, 21);
      p.moverReloj(30);
      expect(p.acostarse, 24, reason: 'No pasa de la última hora');
      p.moverReloj(10);
      expect(p.acostarse, 19);
    });

    test('dormir poco o demasiado no vale; lo justo, sí', () {
      final paso = p.paso;
      p.moverReloj(23);
      expect(p.irADormir()!.frase, paso.poco);
      p.moverReloj(19);
      expect(p.horasDormidas, 12.5);
      expect(p.irADormir()!.frase, paso.mucho);
      p.moverReloj(21.5);
      final bien = p.irADormir()!;
      expect(bien.acierto, isTrue);
      expect(p.completa, isTrue);
    });
  });

  group('el diario', () {
    test('hay que encontrar todas las causas; lo demás se explica', () {
      final p = PartidaDia(nivel: nivel('dificil'));
      p.siguiente(); // No hace nada: el paso no está hecho.
      expect(p.paso.id, 'atencion');
      expect(p.tocarEntrada('lentejas')!.acierto, isFalse);
      expect(p.tocarEntrada('serie')!.acierto, isTrue);
      expect(p.pasoHecho, isTrue);
      p.siguiente();

      expect(p.paso.id, 'energia');
      expect(p.causasPorEncontrar, 2);
      final una = p.tocarEntrada('sin-desayuno')!;
      expect(una.acierto, isTrue);
      expect(p.pasoHecho, isFalse, reason: 'Falta la otra causa');
      expect(p.causasPorEncontrar, 1);
      expect(p.tocarEntrada('sin-desayuno'), isNull);
      expect(p.tocarEntrada('mochila')!.acierto, isFalse);
      expect(p.tocarEntrada('sin-calentar')!.acierto, isTrue);
      expect(p.pasoHecho, isTrue);
    });

    test('el día malo de cada gráfica es el de la causa', () {
      for (final paso in nivel(
        'dificil',
      ).pasos.where((p) => p.tipo == 'diario')) {
        final peor = paso.valores.indexOf(
          paso.valores.reduce((a, b) => a < b ? a : b),
        );
        final dias = paso.entradas.where((e) => e.causa).map((e) => e.dia);
        expect(
          dias.every((d) => d == peor || d == peor - 1),
          isTrue,
          reason: paso.id,
        );
      }
    });
  });

  group('la semana', () {
    int peor(double acostarse, int actividad, double pantallas) =>
        simularSemana(
          acostarse: acostarse,
          actividad: actividad,
          pantallas: pantallas,
        ).map((d) => d.energia).reduce((a, b) => a < b ? a : b);

    test('el cansancio por dormir poco se acumula', () {
      final semana = simularSemana(acostarse: 23, actividad: 90, pantallas: 1);
      final energias = semana.map((d) => d.energia).toList();
      for (var i = 1; i < 7; i++) {
        expect(energias[i], lessThanOrEqualTo(energias[i - 1]));
      }
      expect(energias.last, lessThan(energias.first));
    });

    test('solo con las tres cosas bien se llega a la meta', () {
      const meta = 65;
      expect(peor(22, 90, 1), greaterThanOrEqualTo(meta));
      expect(peor(23, 90, 1), lessThan(meta), reason: 'Falta dormir');
      expect(peor(22, 20, 1), lessThan(meta), reason: 'Falta moverse');
      expect(peor(22, 90, 3), lessThan(meta), reason: 'Sobran pantallas');
      expect(
        peor(22, 240, 1),
        lessThan(peor(22, 90, 1)),
        reason: 'Moverse demasiado tampoco ayuda',
      );
    });

    test('al probar, Natu dice qué le quita más energía', () {
      final p = PartidaDia(nivel: nivel('dificil'));
      p.tocarEntrada('serie');
      p.siguiente();
      p.tocarEntrada('sin-desayuno');
      p.tocarEntrada('sin-calentar');
      p.siguiente();
      p.tocarEntrada('consola');
      p.siguiente();
      final paso = p.paso;
      expect(paso.tipo, 'semana');

      p.ajustarSemana(acostarse: 22, actividad: 90);
      expect(p.probarSemana()!.frase, paso.fallos['pantallas']);
      p.ajustarSemana(pantallas: 1, actividad: 20);
      expect(p.probarSemana()!.frase, paso.fallos['actividad']);
      p.ajustarSemana(actividad: 90, acostarse: 23.5);
      expect(p.probarSemana()!.frase, paso.fallos['sueno']);
      p.ajustarSemana(acostarse: 21.5);
      final bien = p.probarSemana()!;
      expect(bien.acierto, isTrue);
      expect(p.completa, isTrue);
    });
  });

  test('los textos no dan la respuesta', () {
    for (final n in dia.niveles) {
      for (final paso in n.pasos) {
        for (final o in paso.opciones.where((o) => o.mejor)) {
          expect(
            paso.mal.toLowerCase(),
            isNot(contains(o.nombre.toLowerCase())),
            reason: '${paso.id} de ${n.id}',
          );
        }
        for (final e in paso.entradas.where((e) => e.causa)) {
          expect(
            paso.intro.toLowerCase(),
            isNot(contains(e.texto.toLowerCase())),
            reason: '${paso.id} de ${n.id}',
          );
        }
      }
    }
  });
}
