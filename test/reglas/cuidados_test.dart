import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/reglas/cuidados.dart';
import 'package:naturalmente/reglas/resolver.dart';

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

  RetoDefensa reto(String nivelId, String retoId) =>
      nivel(nivelId).retos.firstWhere((r) => r.id == retoId);

  PartidaDefensas partidaEn(String nivelId, String retoId) {
    final p = PartidaDefensas(nivel: nivel(nivelId));
    while (p.reto.id != retoId) {
      _resolver(p);
      p.siguiente();
    }
    return p;
  }

  test('cada nivel trabaja algo distinto', () {
    expect(nivel('facil').retos.map((r) => r.tipo), [
      'buscar',
      'lavar',
      'elegir',
      'elegir',
    ]);
    expect(nivel('medio').retos.map((r) => r.tipo), [
      'elegir',
      'taponar',
      'cazar',
      'elegir',
      'emergencia',
    ]);
    expect(nivel('dificil').retos.map((r) => r.tipo), [
      'predecir',
      'medidas',
      'vacunas',
      'elegir',
    ]);
  });

  test('las pistas no nombran la respuesta', () {
    for (final n in cuidados.niveles) {
      for (final r in n.retos) {
        for (final o in r.opciones.where((o) => o.correcta)) {
          for (final otra in r.opciones.where((x) => !x.correcta)) {
            expect(
              otra.frase.toLowerCase().contains(o.nombre.toLowerCase()),
              isFalse,
              reason: '${r.id}/${otra.id} dice «${o.nombre}»',
            );
          }
          expect(
            r.intro.toLowerCase().contains(o.nombre.toLowerCase()),
            isFalse,
            reason: '${r.id} da la respuesta',
          );
        }
      }
    }
  });

  group('emergencia', () {
    test('proteger, avisar y socorrer van en orden', () {
      final p = partidaEn('medio', 'emergencia');
      final r = p.reto;
      expect(r.pasos.map((o) => o.id), ['proteger', 'avisar', 'socorrer']);
      expect(p.fase, 'pasos');
      final socorrer = p.paso('socorrer')!;
      expect(socorrer.acierto, isFalse);
      expect(socorrer.frase, r.pasos[2].aviso);
      expect(p.pasosHechos, isEmpty);
      expect(p.paso('proteger')!.acierto, isTrue);
      expect(p.paso('proteger'), isNull, reason: 'Ya está hecho');
      expect(p.paso('avisar')!.acierto, isTrue);
      expect(p.retoHecho, isFalse);
      expect(p.paso('socorrer')!.acierto, isTrue);
      expect(p.fase, 'telefono');
      expect(p.retoHecho, isFalse);
    });

    test('marcar no se evalúa; llamar a otro número da la pista a la '
        'segunda', () {
      final p = partidaEn('medio', 'emergencia');
      final r = p.reto;
      for (final paso in r.pasos) {
        p.paso(paso.id);
      }
      expect(p.llamar(), isNull, reason: 'Sin número no se llama');
      p.marcar('0');
      p.marcar('9');
      p.borrar();
      expect(p.marcado, '0');
      expect(p.resultado, isNull);
      p.marcar('9');
      p.marcar('1');
      final mal = p.llamar()!;
      expect(mal.acierto, isFalse);
      expect(mal.frase, r.numeroMal);
      expect(p.marcado, isEmpty);
      p.marcar('0');
      p.marcar('6');
      p.marcar('1');
      expect(p.llamar()!.frase, '${r.numeroMal} ${r.numeroPista}');
      expect(p.elegir('donde'), isNull, reason: 'Aún no hay llamada');
      '112'.split('').forEach(p.marcar);
      expect(p.llamar()!.acierto, isTrue);
      expect(p.fase, 'llamada');
      expect(p.elegir('prisa')!.acierto, isFalse);
      final bien = p.elegir('donde')!;
      expect(bien.acierto, isTrue);
      expect(bien.frase, contains(r.bien));
      expect(p.completa, isTrue);
      expect(bien.frase, endsWith(p.nivel.despedida));
    });
  });

  test('buscar: lo limpio da pista y encontrar todo cierra el reto', () {
    final p = PartidaDefensas(nivel: nivel('facil'));
    final r = p.reto;
    final limpio = r.objetos.firstWhere((o) => !o.correcto);
    expect(p.tocar(limpio.id)!.acierto, isFalse);
    expect(p.resultado!.frase, limpio.frase);
    final buenos = r.objetos.where((o) => o.correcto).toList();
    for (final o in buenos) {
      expect(p.tocar(o.id)!.acierto, isTrue);
    }
    expect(p.retoHecho, isTrue);
    expect(p.resultado!.frase, r.bien);
  });

  test('lavar: con agua sola quedan microbios; con jabón se van', () {
    final p = partidaEn('facil', 'lavar');
    final r = p.reto;
    final agua = r.opciones.firstWhere((o) => o.quita < 1);
    final jabon = r.opciones.firstWhere((o) => o.quita >= 1);
    expect(p.frotar(), isNull, reason: 'sin elegir no se frota');
    p.elegirHerramienta(agua.id);
    for (var i = 0; i < r.frotes - 1; i++) {
      expect(p.frotarEvalua, isFalse);
      expect(p.frotar(), isNull);
    }
    expect(p.frotarEvalua, isTrue);
    expect(p.frotar()!.acierto, isFalse);
    expect(p.microbios, greaterThan(0));
    p.elegirHerramienta(jabon.id);
    Resultado? ultimo;
    for (var i = 0; i < r.frotes; i++) {
      ultimo = p.frotar();
    }
    expect(ultimo!.acierto, isTrue);
    expect(p.microbios, 0);
  });

  test('taponar: solo las plaquetas cierran el corte', () {
    final p = partidaEn('medio', 'taponar');
    final r = p.reto;
    final rojo = r.objetos.firstWhere((o) => !o.correcto);
    final plaqueta = r.objetos.firstWhere((o) => o.correcto);
    expect(p.tocar(rojo.id)!.acierto, isFalse);
    expect(p.colocadas, 0);
    for (var i = 0; i < r.huecos; i++) {
      expect(p.tocar(plaqueta.id)!.acierto, isTrue);
    }
    expect(p.retoHecho, isTrue);
  });

  group('contagio', () {
    late ClaseContagio clase;
    setUp(() => clase = nivel('dificil').clase!);

    int enfermos(List<int> dias) => dias.where((d) => d >= 0).length;

    test('sin hacer nada enferma casi toda la clase', () {
      expect(enfermos(simularContagio(clase)), greaterThanOrEqualTo(20));
      final predecir = reto('dificil', 'predecir');
      expect(predecir.opciones.firstWhere((o) => o.correcta).id, 'toda');
    });

    test('tres medidas que sirven cumplen la meta; menos o falsas, no', () {
      final r = reto('dificil', 'medidas');
      final sirven = r.medidas.where((m) => m.sirve).toList();
      final falsas = r.medidas.where((m) => !m.sirve).toList();
      int con(Iterable<MedidaContagio> elegidas) {
        final p = partidaEn('dificil', 'medidas');
        for (final m in elegidas) {
          p.alternarMedida(m.id);
        }
        p.simular();
        return p.enfermos;
      }

      for (var a = 0; a < sirven.length; a++) {
        for (var b = a + 1; b < sirven.length; b++) {
          expect(con([sirven[a], sirven[b]]), greaterThan(r.meta));
          for (final f in falsas) {
            expect(con([sirven[a], sirven[b], f]), greaterThan(r.meta));
          }
          for (var c = b + 1; c < sirven.length; c++) {
            expect(
              con([sirven[a], sirven[b], sirven[c]]),
              lessThanOrEqualTo(r.meta),
            );
          }
        }
      }
    });

    test('una medida falsa explica por qué no sirve', () {
      final p = partidaEn('dificil', 'medidas');
      final falsa = p.reto.medidas.firstWhere((m) => !m.sirve);
      p.alternarMedida(falsa.id);
      p.simular();
      expect(p.evaluarContagio()!.frase, falsa.frase);
    });

    test('no se pueden elegir más medidas ni vacunas de las que hay', () {
      final p = partidaEn('dificil', 'medidas');
      for (final m in p.reto.medidas) {
        p.alternarMedida(m.id);
      }
      expect(p.medidasElegidas.length, p.reto.maxMedidas);
      p.siguiente();
      final v = partidaEn('dificil', 'vacunas');
      for (var i = 0; i < clase.total; i++) {
        v.alternarVacuna(i);
      }
      expect(v.vacunados.length, v.reto.vacunas);
      expect(v.vacunados.contains(clase.cero), isFalse);
    });

    test('vacunar alrededor de la primera mesa frena el virus', () {
      final p = partidaEn('dificil', 'vacunas');
      p.vacunados.addAll(_alrededor(clase));
      expect(p.vacunados.length, p.reto.vacunas);
      p.simular();
      expect(p.evaluarContagio()!.acierto, isTrue);

      final mal = partidaEn('dificil', 'vacunas');
      for (var i = clase.total - 1; mal.vacunados.length < 5; i--) {
        mal.alternarVacuna(i);
      }
      mal.simular();
      expect(mal.evaluarContagio()!.acierto, isFalse);
    });
  });

  test('cada nivel se completa con el último reto', () {
    for (final n in cuidados.niveles) {
      final p = PartidaDefensas(nivel: n);
      for (var i = 0; i < n.retos.length; i++) {
        expect(p.completa, isFalse);
        _resolver(p);
        p.siguiente();
      }
      expect(p.completa, isTrue, reason: n.id);
      expect(p.resultado!.frase, endsWith(n.despedida));
    }
  });
}

Set<int> _alrededor(ClaseContagio clase) {
  final f0 = clase.cero ~/ clase.columnas;
  final c0 = clase.cero % clase.columnas;
  return {
    for (var i = 0; i < clase.total; i++)
      if (i != clase.cero &&
          (i ~/ clase.columnas - f0).abs() <= 1 &&
          (i % clase.columnas - c0).abs() <= 1)
        i,
  };
}

/// Resuelve bien el reto actual.
void _resolver(PartidaDefensas p) {
  final r = p.reto;
  switch (r.tipo) {
    case 'buscar' || 'cazar':
      for (final o in r.objetos.where((o) => o.correcto)) {
        p.tocar(o.id);
      }
    case 'taponar':
      final o = r.objetos.firstWhere((o) => o.correcto);
      for (var i = 0; i < r.huecos; i++) {
        p.tocar(o.id);
      }
    case 'lavar':
      p.elegirHerramienta(r.opciones.firstWhere((o) => o.quita >= 1).id);
      for (var i = 0; i < r.frotes; i++) {
        p.frotar();
      }
    case 'elegir' || 'predecir':
      p.elegir(r.opciones.firstWhere((o) => o.correcta).id);
    case 'medidas':
      for (final m in r.medidas.where((m) => m.sirve).take(r.maxMedidas)) {
        p.alternarMedida(m.id);
      }
      p.simular();
      p.evaluarContagio();
    case 'vacunas':
      p.vacunados.addAll(_alrededor(p.nivel.clase!));
      p.simular();
      p.evaluarContagio();
    case 'emergencia':
      for (final paso in r.pasos) {
        p.paso(paso.id);
      }
      r.numero.split('').forEach(p.marcar);
      p.llamar();
      p.elegir(r.opciones.firstWhere((o) => o.correcta).id);
  }
  expect(p.retoHecho, isTrue, reason: r.id);
}
