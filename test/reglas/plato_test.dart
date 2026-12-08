import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/plato.dart';
import 'package:naturalmente/reglas/plato.dart';

void main() {
  late JuegoPlato juego;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    juego = catalogo.actividades.firstWhere((a) => a.id == 'plato').plato!;
  });

  NivelPlato nivel(String id) => juego.niveles.firstWhere((n) => n.id == id);

  /// Una partida del nivel [id] que empieza en el paso [paso].
  PartidaPlato partidaEn(String id, String paso) {
    final n = nivel(id);
    final pasos = [
      ...n.pasos.where((p) => p.id == paso),
      ...n.pasos.where((p) => p.id != paso),
    ];
    return PartidaPlato(juego: juego, nivel: n, pasos: pasos);
  }

  test('El semáforo usa los límites por 100 g de la etiqueta frontal', () {
    expect(nivelSemaforo('azucares', 5), NivelSemaforo.poco);
    expect(nivelSemaforo('azucares', 5.1), NivelSemaforo.algo);
    expect(nivelSemaforo('azucares', 22.5), NivelSemaforo.algo);
    expect(nivelSemaforo('azucares', 22.6), NivelSemaforo.mucho);
    expect(nivelSemaforo('grasas', 17.6), NivelSemaforo.mucho);
    expect(nivelSemaforo('saturadas', 5), NivelSemaforo.algo);
    expect(nivelSemaforo('sal', 0.3), NivelSemaforo.poco);
    expect(nivelSemaforo('sal', 1.6), NivelSemaforo.mucho);
  });

  test('Cada producto tiene en rojo lo que dice su etiqueta', () {
    expect(filasEnRojo(juego.producto('cereales-colores')), ['azucares']);
    expect(filasEnRojo(juego.producto('patatas-bolsa')), ['grasas']);
    expect(filasEnRojo(juego.producto('galletas-chocolate')), [
      'grasas',
      'saturadas',
      'azucares',
    ]);
    expect(filasEnRojo(juego.producto('lentejas-bote')), isEmpty);
    expect(filasEnRojo(juego.producto('lentejas-chorizo')), ['sal']);
    expect(filasEnRojo(juego.producto('yogur-natural')), isEmpty);
    expect(filasEnRojo(juego.producto('copos-avena')), isEmpty);
  });

  test('En cada comparación, lo que dice Natu sale de la etiqueta', () {
    String coma(double v) =>
        (v == v.roundToDouble() ? '${v.round()}' : '$v').replaceAll('.', ',');
    for (final paso in nivel(
      'dificil',
    ).pasos.where((p) => p.tipo == 'comparar')) {
      final bueno = juego.producto(paso.respuesta);
      final otro = juego.producto(
        paso.productos.firstWhere((id) => id != paso.respuesta),
      );
      // Hay una fila del semáforo en la que el otro sube de color.
      final peor = [
        for (final fila in filasSemaforo)
          if (nivelSemaforo(fila, otro.valores[fila]!).index >
              nivelSemaforo(fila, bueno.valores[fila]!).index)
            fila,
      ];
      expect(peor, isNotEmpty, reason: paso.id);
      // Y la frase del fallo cita su número tal cual.
      final frase = paso.frases[otro.id]!;
      expect(
        peor.any((f) => frase.contains('${coma(otro.valores[f]!)} g')),
        isTrue,
        reason: frase,
      );
    }
  });

  test('Cada pregunta lleva imagen: encima o en todas sus opciones', () {
    for (final n in juego.niveles) {
      for (final p in n.pasos.where((p) => p.tipo == 'pregunta')) {
        expect(
          p.escena.isNotEmpty || p.opciones.every((o) => o.dibujo.isNotEmpty),
          isTrue,
          reason: '${n.id}/${p.id}',
        );
      }
    }
  });

  test('La lata dice sus gramos: no hay que calcularlos de cabeza', () {
    final paso = nivel('dificil').pasos.firstWhere((p) => p.tipo == 'terrones');
    expect(paso.pregunta, contains('${gramosAzucar(paso).round()} g'));
    expect(paso.pregunta, contains('$gramosTerron g'));
  });

  test('Una lata de refresco son 9 terrones de 4 g', () {
    final paso = nivel('dificil').pasos.firstWhere((p) => p.tipo == 'terrones');
    expect(gramosAzucar(paso), closeTo(35, .1));
    expect(terronesDe(paso), 9);

    final partida = partidaEn('dificil', paso.id);
    expect(partida.contar(-1), isFalse, reason: 'No baja de cero');
    for (var i = 0; i < 7; i++) {
      partida.contar(1);
    }
    final pocos = partida.comprobarTerrones()!;
    expect(pocos.acierto, isFalse);
    expect(pocos.frase, paso.frases['pocos']);
    partida.contar(3);
    final muchos = partida.comprobarTerrones()!;
    expect(muchos.frase, startsWith(paso.frases['muchos']!));
    expect(muchos.frase, contains(paso.pista), reason: 'Pista al 2.º fallo');
    partida.contar(-1);
    expect(partida.comprobarTerrones()!.acierto, isTrue);
  });

  test('En las galletas hay que tocar las tres filas en rojo', () {
    final partida = partidaEn('dificil', 'semaforo-galletas');
    final sal = partida.responder('sal', porQue: 'No pasa de 1,5 g.')!;
    expect(sal.acierto, isFalse);
    expect(sal.frase, 'No pasa de 1,5 g.');
    expect(partida.responder('sal'), isNull, reason: 'Ya se tocó');
    expect(partida.responder('grasas')!.estado, 'parcial');
    expect(partida.responder('azucares')!.estado, 'parcial');
    expect(partida.completaria('saturadas'), isTrue);
    expect(partida.responder('saturadas')!.acierto, isTrue);
    expect(partida.hecho, isTrue);
  });

  test('Las lentejas de bote no tienen nada en rojo', () {
    final partida = partidaEn('dificil', 'semaforo-lentejas');
    expect(partida.objetivo, [ningunaEnRojo]);
    expect(partida.responder('sal')!.acierto, isFalse);
    expect(partida.responder(ningunaEnRojo)!.acierto, isTrue);
  });

  test('El azúcar escondido se encuentra con sus tres nombres', () {
    final partida = partidaEn('dificil', 'azucar-escondido');
    expect(partida.responder('maiz')!.acierto, isFalse);
    expect(partida.responder('dextrosa')!.estado, 'parcial');
    expect(partida.responder('azucar')!.estado, 'parcial');
    expect(partida.responder('glucosa')!.acierto, isTrue);
  });

  test('La merienda y el plato se van llenando con lo colocado', () {
    final partida = partidaEn('facil', 'bollo');
    final fallo = partida.responder('cada-dia')!;
    expect(fallo.acierto, isFalse);
    expect(partida.colocados, isEmpty, reason: 'Lo mal puesto no se queda');
    expect(partida.responder('de-vez-en-cuando')!.acierto, isTrue);
    expect(partida.colocados.single.$2, 'de-vez-en-cuando');
    partida.siguiente();
    expect(partida.colocados, hasLength(1));
    expect(partida.responder('nada'), isNull);
  });

  test('Cada nivel se completa con sus respuestas y despide al final', () {
    for (final n in juego.niveles) {
      final partida = PartidaPlato(juego: juego, nivel: n);
      while (true) {
        if (partida.paso.tipo == 'terrones') {
          partida.contar(terronesDe(partida.paso));
          expect(partida.comprobarTerrones()!.acierto, isTrue);
        } else {
          for (final o in partida.objetivo) {
            partida.responder(o);
          }
        }
        expect(partida.hecho, isTrue, reason: '${n.id}/${partida.paso.id}');
        if (partida.completa) break;
        partida.siguiente();
      }
      expect(partida.progreso, 1);
      expect(partida.resultado!.frase, endsWith(n.despedida));
      final sectores = n.pasos.where((p) => p.tipo == 'plato');
      if (sectores.isNotEmpty) {
        expect(
          sectores.map((p) => p.respuesta).toSet(),
          sectoresPlato.toSet(),
          reason: 'El plato se llena entero',
        );
      }
    }
  });
}
