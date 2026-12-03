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
      'colocar',
      'medir',
      'color',
      'pregunta',
    ]);
    expect(
      nivel('medio').retos.map((r) => r.tipo),
      containsAllInOrder(['camino', 'camino', 'camino', 'pregunta']),
    );
    expect(nivel('dificil').retos.map((r) => r.tipo), [
      'elodea',
      'pregunta',
      'pregunta',
      'fabricar',
      'productos',
    ]);
  });

  group('Fácil: dos macetas iguales', () {
    test('las dos en el mismo sitio no sirven para comparar', () {
      final p = PartidaOscuras(nivel: nivel('facil'));
      final reto = p.reto;
      expect(p.empezarExperimento(), isNull, reason: 'Faltan macetas');
      p.colocar('a', 'armario');
      p.colocar('b', 'armario');
      final mal = p.empezarExperimento()!;
      expect(mal.acierto, isFalse);
      expect(mal.frase, reto.frases['armario']);
      p.colocar('a', 'ventana');
      p.colocar('b', 'ventana');
      expect(p.empezarExperimento()!.frase, contains(reto.frases['ventana']!));
      expect(
        p.empezarExperimento()!.frase,
        contains(reto.pista),
        reason: 'Al segundo fallo se añade la pista',
      );
      p.colocar('b', 'armario');
      expect(p.empezarExperimento()!.acierto, isTrue);
      expect(p.montaje, {'a': 'ventana', 'b': 'armario'});
    });

    test('a oscuras crece más alta, pero solo se mide al final', () {
      final p = PartidaOscuras(nivel: nivel('facil'));
      p.colocar('a', 'armario');
      p.colocar('b', 'ventana');
      p.empezarExperimento();
      p.siguiente();
      final reto = p.reto;
      expect(p.alturaDe('a'), p.alturaDe('b'), reason: 'Empiezan iguales');
      expect(p.elegirAlta('a'), isNull, reason: 'Aún no han pasado los días');
      p.pasarDias(5);
      expect(p.alturaDe('a'), greaterThan(p.alturaDe('b')));
      p.pasarDias(99);
      expect(p.dia, reto.dias);
      expect(p.alturaDe('a'), reto.alturas['armario']);
      expect(p.alturaDe('b'), reto.alturas['ventana']);
      expect(reto.alturas['armario']!, greaterThan(reto.alturas['ventana']!));
      expect(p.elegirAlta('b')!.frase, reto.mal);
      expect(p.elegirAlta('a')!.acierto, isTrue);
    });

    test('la carta de colores pide el color de cada planta', () {
      final p = PartidaOscuras(nivel: nivel('facil'));
      p.colocar('a', 'ventana');
      p.colocar('b', 'armario');
      p.empezarExperimento();
      p.siguiente();
      p.pasarDias(10);
      p.elegirAlta('b');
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
  });

  group('Difícil: la hoja fábrica', () {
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
      final distancias = reto.burbujas.keys.toList()..sort();
      p.moverLampara(distancias.first);
      expect(p.contar(), reto.burbujas[distancias.first]);
      p.contar();
      expect(p.medidas, hasLength(1), reason: 'Repetir no cuenta dos veces');
      p.moverLampara(7);
      expect(p.distancia, distancias.first, reason: '7 cm no está');
      for (final d in distancias.skip(1).take(reto.medidasMinimas - 1)) {
        p.moverLampara(d);
        p.contar();
      }
      expect(p.medidasSuficientes, isTrue);
      final otra = reto.opciones.firstWhere((o) => o.id != reto.respuesta);
      expect(p.responder(otra.id)!.frase, otra.frase);
      expect(p.responder(reto.respuesta)!.acierto, isTrue);
    });

    test('la hoja avisa primero de lo que sobra y luego de lo que falta', () {
      final p = PartidaOscuras(nivel: nivel('dificil'));
      final retos = p.nivel.retos;
      for (final d in retos.first.burbujas.keys.take(3)) {
        p.moverLampara(d);
        p.contar();
      }
      p.responder(retos.first.respuesta);
      p.siguiente();
      p.responder(p.reto.respuesta);
      p.siguiente();
      p.responder(p.reto.respuesta);
      p.siguiente();
      final hoja = p.reto;
      String aviso(String id) =>
          hoja.ingredientes.firstWhere((i) => i.id == id).aviso;
      expect(hoja.tipo, 'fabricar');
      expect(p.probarHoja(), isNull, reason: 'La hoja está vacía');
      p.alternar('luz');
      p.alternar('oxigeno');
      expect(p.probarHoja()!.frase, aviso('oxigeno'));
      p.alternar('oxigeno');
      expect(p.probarHoja()!.frase, startsWith(aviso('agua')));
      p.alternar('agua');
      p.alternar('co2');
      expect(p.probarHoja()!.acierto, isTrue);
      expect(p.fabricado, isTrue);
      p.siguiente();

      expect(p.reto.tipo, 'productos');
      p.alternar('azucar');
      expect(p.probarHoja()!.acierto, isFalse);
      p.alternar('oxigeno');
      final fin = p.probarHoja()!;
      expect(fin.acierto, isTrue);
      expect(p.completa, isTrue);
      expect(fin.frase, endsWith(p.nivel.despedida));
    });
  });

  test('la altura en cada día sale de los extremos del experimento', () {
    for (final sitio in sitiosLuz) {
      expect(alturaEnDia(sitio: sitio, dia: 0, dias: 10, alturaFinal: 12), 2);
      expect(alturaEnDia(sitio: sitio, dia: 10, dias: 10, alturaFinal: 12), 12);
    }
  });
}
