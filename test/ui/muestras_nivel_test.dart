import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );

  test('cada juego de clasificar u ordenar enseña dibujos en cada nivel', () {
    for (final actividad in catalogo.actividades) {
      for (final nivel in actividad.nivelesLugar) {
        expect(
          muestrasNivelLugar['${actividad.id}/${nivel.id}'],
          isNotEmpty,
          reason: '${actividad.id}/${nivel.id} no tiene dibujos en su tarjeta',
        );
      }
    }
  });

  test('los dibujos de cada tarjeta salen en ese nivel', () {
    for (final MapEntry(key: clave, value: ids) in muestrasNivelLugar.entries) {
      final [actividadId, nivelId] = clave.split('/');
      final actividad = catalogo.actividades.firstWhere(
        (a) => a.id == actividadId,
      );
      final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == nivelId);
      final enNivel = {
        for (final r in nivel.retos) r.id,
        for (final o in nivel.opciones) o.id,
        for (final p in nivel.pasos.isEmpty ? actividad.pasos : nivel.pasos)
          p.id,
      };
      // El icono del tema del nivel (sangre caliente o fría) no es una
      // opción, pero resume de qué va.
      for (final id in ids.where((id) => id != 'temp-sangre')) {
        expect(
          enNivel,
          contains(id.substring(id.indexOf(':') + 1)),
          reason: '$id no sale en $clave',
        );
      }
    }
  });
}
