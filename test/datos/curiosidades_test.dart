import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/curiosidades.dart';
import 'package:naturalmente/datos/progreso.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  test('cada curiosidad de los juegos llega a un cromo del álbum', () {
    var total = 0;
    final sinCromo = <String>[];
    for (final MapEntry(key: clave, value: lista)
        in catalogo.curiosidades.entries) {
      total += lista.length;
      final [actividad, nivel] = clave.split('/');
      if (Progreso.fichasDeNivel(actividad, nivel).isEmpty) sinCromo.add(clave);
    }
    expect(sinCromo, isEmpty);
    final repartidas = [
      for (final ficha in catalogo.fichas)
        ...curiosidadesDeFicha(catalogo, ficha.id),
    ];
    expect(repartidas.length, total);
    expect(total, greaterThan(200));
  });

  test('la curiosidad de un animal va con su propio cromo', () {
    final camello = curiosidadesDeFicha(catalogo, 'camello');
    expect(camello.map((c) => c.id), contains('camello'));
    expect(
      curiosidadesDeFicha(catalogo, 'delfin').map((c) => c.id),
      isNot(contains('camello')),
    );
  });
}
