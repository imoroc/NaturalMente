import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/reglas/temperatura.dart';

void main() {
  test('los de sangre caliente marcan lo mismo a todas horas', () {
    for (final id in ['oso-pardo', 'buho-nocturno']) {
      final grados = {
        for (final h in horasTemperatura) medirTemperatura(id, h).cuerpo,
      };
      expect(grados, hasLength(1), reason: id);
    }
  });

  test('los de sangre fría siguen al aire o al agua', () {
    for (final id in [
      'lagartija-sol',
      'trucha-arroyo',
      'saltamontes-prado',
      'rana-charca',
    ]) {
      final amanecer = medirTemperatura(id, 6);
      final mediodia = medirTemperatura(id, 14);
      expect(amanecer.cuerpo, lessThan(mediodia.cuerpo), reason: id);
      expect((amanecer.cuerpo - amanecer.medio).abs(), lessThanOrEqualTo(1));
    }
  });

  test('al mediodía la lagartija está casi tan caliente como el oso: una '
      'sola medida despista', () {
    final lagartija = medirTemperatura('lagartija-sol', 14).cuerpo;
    final oso = medirTemperatura('oso-pardo', 14).cuerpo;
    expect(lagartija, greaterThan(30));
    expect(oso - lagartija, lessThan(5));
  });

  test('hacen falta dos horas bien separadas para decidir', () {
    expect(datosSuficientesTemperatura([]), isFalse);
    expect(datosSuficientesTemperatura([14]), isFalse);
    expect(datosSuficientesTemperatura([10, 14]), isFalse);
    expect(datosSuficientesTemperatura([6, 14]), isTrue);
    expect(datosSuficientesTemperatura([22, 14, 10]), isTrue);
  });

  test('cada animal del nivel tiene sus temperaturas y su respuesta '
      'coincide con ellas', () {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    final nivel = catalogo.actividades
        .firstWhere((a) => a.id == 'grupos')
        .nivelesLugar
        .firstWhere((n) => n.id == 'dificil');
    for (final reto in nivel.retos) {
      final animal = animalesTemperatura[reto.id];
      expect(animal, isNotNull, reason: reto.id);
      expect(
        reto.respuesta,
        animal!.sangreCaliente ? 'temp-constante' : 'temp-variable',
        reason: reto.id,
      );
    }
  });
}
