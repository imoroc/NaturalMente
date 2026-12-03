import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/reglas/oscuras.dart';

void main() {
  late Oscuras oscuras;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    oscuras = catalogo.actividades
        .firstWhere((a) => a.id == 'oscuras')
        .oscuras!;
  });

  NivelOscuras nivel(String id) =>
      oscuras.niveles.firstWhere((n) => n.id == id);

  test('cada nivel es un experimento distinto', () {
    expect(nivel('facil').retos.map((r) => r.tipo), [
      'hipotesis',
      'colocar',
      'medir',
      'color',
      'pregunta',
      'pregunta',
    ]);
    expect(
      nivel('medio').retos.map((r) => r.tipo),
      containsAllInOrder(['camino', 'camino', 'camino', 'pregunta']),
    );
    expect(nivel('dificil').retos.map((r) => r.tipo).first, 'elodea');
    expect(nivel('dificil').retos.last.tipo, 'fotosintesis');
  });

  /// Una partida de Fácil ya montada como es debido.
  PartidaOscuras montada({String prediccion = 'mas'}) {
    final p = PartidaOscuras(nivel: nivel('facil'));
    expect(p.predecir(prediccion), isTrue);
    p.colocar('a', 'ventana');
    p.colocar('b', 'armario');
    p.regar('a');
    p.regar('b');
    expect(p.empezarExperimento()!.acierto, isTrue);
    p.siguiente();
    return p;
  }

  group('Fácil: dos macetas iguales', () {
    test('la predicción no se evalúa y se guarda', () {
      final p = PartidaOscuras(nivel: nivel('facil'));
      expect(p.predecir('nada'), isFalse);
      expect(p.predecir('menos'), isTrue);
      expect(p.prediccion, 'menos');
      expect(p.resultado, isNull);
      expect(p.reto.tipo, 'colocar');
    });

    test(
      'solo vale un experimento justo: un sitio distinto y las dos con agua',
      () {
        final p = PartidaOscuras(nivel: nivel('facil'))..predecir('mas');
        final reto = p.reto;
        expect(p.empezarExperimento(), isNull, reason: 'Faltan macetas');
        p.colocar('a', 'armario');
        p.colocar('b', 'armario');
        expect(p.empezarExperimento()!.frase, reto.frases['armario']);
        p.colocar('a', 'ventana');
        expect(p.empezarExperimento()!.frase, startsWith(reto.frases['seca']!));
        p.regar('a');
        final una = p.empezarExperimento()!;
        expect(una.acierto, isFalse);
        expect(una.frase, startsWith(reto.frases['agua']!));
        expect(una.frase, contains(reto.pista), reason: 'Ya van varios fallos');
        p.regar('b');
        expect(p.empezarExperimento()!.acierto, isTrue);
        expect(p.montaje, {'a': 'ventana', 'b': 'armario'});
      },
    );

    test('se mide con la regla al final y se contrasta la predicción', () {
      final p = montada(prediccion: 'menos');
      final reto = p.reto;
      expect(p.alturaDe('a'), p.alturaDe('b'), reason: 'Empiezan iguales');
      expect(p.anotar('a'), isNull, reason: 'Aún no han pasado los días');
      p.pasarDias(5);
      expect(p.alturaDe('b'), greaterThan(p.alturaDe('a')));
      p.pasarDias(99);
      expect(p.dia, reto.dias);
      expect(p.alturaDe('a'), reto.alturas['ventana']);
      expect(p.alturaDe('b'), reto.alturas['armario']);
      p.moverMarca('a', 99);
      expect(p.marcas['a'], p.largoRegla);
      expect(p.anotar('a')!.frase, reto.mal);
      p.moverMarca('a', reto.alturas['ventana']!);
      final primera = p.anotar('a')!;
      expect(primera.acierto, isTrue);
      expect(p.hecho, isFalse);
      p.moverMarca('a', 0);
      expect(p.marcas['a'], reto.alturas['ventana'], reason: 'Ya anotada');
      p.moverMarca('b', reto.alturas['armario']!);
      final fin = p.anotar('b')!;
      expect(fin.acierto, isTrue);
      expect(fin.frase, reto.frases['menos']);
    });

    test('la carta de colores pide el color de cada planta', () {
      final p = montada();
      p.pasarDias(99);
      for (final m in macetasLuz) {
        p.moverMarca(m, p.reto.alturas[p.montaje[m]]!);
        p.anotar(m);
      }
      p.siguiente();
      expect(p.elegirColor('b', 'verde')!.acierto, isFalse);
      final una = p.elegirColor('b', 'amarillo')!;
      expect(una.acierto, isTrue);
      expect(p.hecho, isFalse, reason: 'Falta la otra planta');
      expect(p.elegirColor('b', 'amarillo'), isNull);
      expect(p.elegirColor('a', 'verde')!.acierto, isTrue);
      expect(p.hecho, isTrue);
    });
  });

  group('Medio: la caja laberinto', () {
    test('cada caja tiene un único camino y cruza todos los tabiques', () {
      for (final reto in nivel('medio').retos.where((r) => r.caja != null)) {
        final (:camino, :iguales) = caminoDelTallo(reto.caja!);
        expect(iguales, 1, reason: reto.id);
        expect(camino.first, (0, 1));
        expect(camino.last, reto.caja!.salida);
        expect(huecosDelTallo(reto.caja!).keys.toSet(), {
          for (final t in reto.caja!.tabiques) t.fila,
        });
      }
    });

    test('hay una caja en la que no vale ir hacia el lado del agujero', () {
      final trampa = nivel('medio').retos.where((r) {
        final caja = r.caja;
        if (caja == null) return false;
        final lado = caja.lado == 'arriba'
            ? caja.posicion
            : caja.lado == 'izquierda'
            ? 0
            : caja.columnas - 1;
        return caja.tabiques.any((t) {
          final cercano = t.huecos.reduce(
            (a, b) => (a - lado).abs() <= (b - lado).abs() ? a : b,
          );
          return huecosDelTallo(caja)[t.fila] != cercano;
        });
      });
      expect(trampa, isNotEmpty);
    });

    test('si falla, el tallo crece igual y hay que cambiar un hueco', () {
      final p = PartidaOscuras(nivel: nivel('medio'));
      final caja = p.reto.caja!;
      final bueno = huecosDelTallo(caja);
      final t = caja.tabiques.single;
      final malo = t.huecos.firstWhere((c) => c != bueno[t.fila]);
      expect(p.probarCamino(), isNull, reason: 'No ha elegido');
      p.elegirHueco(t.fila, malo);
      final r = p.probarCamino()!;
      expect(r.acierto, isFalse);
      expect(p.tallo, isTrue);
      p.elegirHueco(t.fila, bueno[t.fila]!);
      expect(p.tallo, isFalse);
      expect(p.probarCamino()!.acierto, isTrue);
    });

    test('el camino dibujado no puede atravesar el cartón', () {
      final p = PartidaOscuras(nivel: nivel('medio'));
      final caja = p.reto.caja!;
      final (:camino, iguales: _) = caminoDelTallo(caja);
      final t = caja.tabiques.single;
      final malo = t.huecos.firstWhere(
        (c) => c != huecosDelTallo(caja)[t.fila],
      );
      final cerrada = List.generate(
        caja.columnas,
        (c) => c,
      ).firstWhere((c) => !t.huecos.contains(c));
      expect(p.trazar([(t.fila, cerrada), (t.fila + 1, cerrada)]), isFalse);
      expect(p.huecos, isEmpty);
      expect(
        p.trazar([(t.fila, 0), (t.fila + 1, 1)]),
        isFalse,
        reason: 'En diagonal no se sabe por dónde pasa',
      );
      expect(p.trazar([(t.fila, malo), (t.fila + 1, malo)]), isTrue);
      expect(p.probarCamino()!.acierto, isFalse);
      expect(p.trazar(camino), isTrue);
      expect(p.probarCamino()!.acierto, isTrue);
    });
  });

  group('Difícil: la elodea y la hoja fábrica', () {
    test('con la lámpara más lejos salen menos burbujas', () {
      final reto = nivel('dificil').retos.first;
      final distancias = reto.burbujas.keys.toList()..sort();
      for (var i = 1; i < distancias.length; i++) {
        expect(
          reto.burbujas[distancias[i]]!,
          lessThan(reto.burbujas[distancias[i - 1]]!),
        );
      }
    });

    test('no se responde hasta medir lo suficiente', () {
      final p = PartidaOscuras(nivel: nivel('dificil'));
      final reto = p.reto;
      expect(p.responder(reto.respuesta), isNull);
      p.anotarBurbujas();
      expect(p.medidas, {
        reto.medibles.first: reto.burbujas[reto.medibles.first],
      });
      p.anotarBurbujas();
      expect(p.medidas, hasLength(1), reason: 'Repetir no cuenta dos veces');
      final noMedible = reto.burbujas.keys.firstWhere(
        (d) => !reto.medibles.contains(d),
      );
      p.moverLampara(noMedible);
      expect(p.distancia, reto.medibles.first);
      for (final d in reto.medibles.skip(1)) {
        p.moverLampara(d);
        expect(p.burbujasAhora, reto.burbujas[d]);
        p.anotarBurbujas();
      }
      expect(p.medidasSuficientes, isTrue);
      final otra = reto.opciones.firstWhere((o) => o.id != reto.respuesta);
      expect(p.responder(otra.id)!.frase, otra.frase);
      expect(p.responder(reto.respuesta)!.acierto, isTrue);
    });

    test('al estimar bien, la medida que faltaba aparece en la gráfica', () {
      final p = PartidaOscuras(nivel: nivel('dificil'));
      final elodea = p.reto;
      for (final d in elodea.medibles) {
        p.moverLampara(d);
        p.anotarBurbujas();
      }
      p.responder(elodea.respuesta);
      p.siguiente();
      expect(p.reto.escena, 'grafica');
      expect(p.medidas.containsKey(p.reto.distancia), isFalse);
      p.responder(p.reto.respuesta);
      expect(p.medidas[p.reto.distancia], elodea.burbujas[p.reto.distancia]);
    });

    test('cada cosa a su sitio en la fábrica de la hoja; sobra la tierra', () {
      final p = PartidaOscuras(nivel: nivel('dificil'));
      for (final d in p.reto.medibles) {
        p.moverLampara(d);
        p.anotarBurbujas();
      }
      while (p.reto.tipo != 'fotosintesis') {
        p.responder(p.reto.respuesta);
        p.siguiente();
      }
      final hoja = p.reto;
      final tierra = hoja.ingredientes.firstWhere((i) => i.id == 'tierra');
      expect(p.llevar('tierra', 'raices')!.frase, tierra.aviso);
      final raices = hoja.ranuras.firstWhere((r) => r.id == 'raices');
      expect(p.llevar('luz', 'raices')!.frase, startsWith(raices.mal));
      final bien = p.llevar('agua', 'raices')!;
      expect(bien.acierto, isTrue);
      expect(bien.frase, raices.nombre);
      expect(p.llevar('luz', 'raices'), isNull, reason: 'Ya está ocupada');
      for (final r in hoja.ranuras.where((r) => r.id != 'raices')) {
        p.llevar(r.respuesta, r.id);
      }
      expect(p.completa, isTrue);
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  test('la altura en cada día sale de los extremos del experimento', () {
    for (final sitio in sitiosLuz) {
      expect(alturaEnDia(sitio: sitio, dia: 0, dias: 10, alturaFinal: 12), 2);
      expect(alturaEnDia(sitio: sitio, dia: 10, dias: 10, alturaFinal: 12), 12);
    }
  });
}
