import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/ui/expedicion_diaria.dart';

void main() {
  const niveles = ['facil', 'medio', 'dificil'];
  final fechas = [
    for (var d = 0; d < 60; d++) DateTime(2026, 11).add(Duration(days: d)),
  ];

  test('cada día hay cinco retos variados y el último es la sorpresa', () {
    for (final fecha in fechas) {
      for (final nivel in niveles) {
        final mision = ExpedicionDiariaPage.generarMisionDelDia(fecha, nivel);
        final donde = '$nivel ${fecha.toIso8601String()}';
        expect(mision, hasLength(ExpedicionDiariaPage.pasosPorDia));
        expect(mision.map((p) => p.id).toSet(), hasLength(5), reason: donde);
        expect(
          [for (final p in mision) p.sorpresa],
          [false, false, false, false, true],
          reason: donde,
        );
        expect(
          mision.map((p) => p.tipo).toSet().length,
          greaterThanOrEqualTo(3),
          reason: donde,
        );
        final tema = TemaDelDia.deFecha(fecha);
        final zonas = mision.map((p) => p.zonaNombre).toSet();
        expect(zonas, hasLength(3), reason: donde);
        if (tema.zona != null) {
          expect(
            mision.where((p) => p.zonaNombre == tema.zona),
            hasLength(3),
            reason: donde,
          );
        }
      }
    }
  });

  test('la misión es la misma al reabrir y cambia de un día a otro', () {
    final hoy = DateTime(2026, 11, 26);
    for (final nivel in niveles) {
      final a = ExpedicionDiariaPage.generarMisionDelDia(hoy, nivel);
      final b = ExpedicionDiariaPage.generarMisionDelDia(hoy, nivel);
      expect(
        [for (final p in a) '${p.id}${p.opciones}'],
        [for (final p in b) '${p.id}${p.opciones}'],
      );
      final manana = ExpedicionDiariaPage.generarMisionDelDia(
        hoy.add(const Duration(days: 1)),
        nivel,
      );
      expect(
        a
            .map((p) => p.id)
            .toSet()
            .intersection(manana.map((p) => p.id).toSet()),
        hasLength(lessThan(3)),
      );
    }
  });

  test('ninguna pregunta se repite hasta haber salido todas las de su mundo', () {
    for (final nivel in niveles) {
      final banco = ExpedicionDiariaPage.bancoDe(nivel);
      final porZona = <String, int>{};
      for (final p in banco) {
        porZona[p.zonaNombre] = (porZona[p.zonaNombre] ?? 0) + 1;
      }
      final vistas = <String, Set<String>>{};
      // Se cuenta desde el primer día del reparto, cuando empiezan las vueltas.
      final inicio = ExpedicionDiariaPage.inicioReparto;
      DateTime dia(int d) =>
          DateTime(inicio.year, inicio.month, inicio.day + d);
      final porDia = [
        for (var d = 0; d < 400; d++)
          ExpedicionDiariaPage.generarMisionDelDia(dia(d), nivel),
      ];
      for (var d = 0; d < porDia.length; d++) {
        for (final p in porDia[d]) {
          final zona = vistas.putIfAbsent(p.zonaNombre, () => {});
          if (zona.length == porZona[p.zonaNombre]) zona.clear();
          expect(
            zona.add(p.id),
            isTrue,
            reason: '$nivel: ${p.id} se repite el ${dia(d).toIso8601String()}',
          );
        }
        expect(
          porDia[d].map((p) => p.tipo).toSet().length,
          greaterThanOrEqualTo(3),
          reason: '$nivel ${dia(d).toIso8601String()}',
        );
      }
      // Ninguna pregunta vuelve antes de dos semanas.
      for (var d = 0; d + 14 <= porDia.length; d++) {
        final ids = [
          for (final mision in porDia.sublist(d, d + 14))
            ...mision.map((p) => p.id),
        ];
        expect(ids.toSet(), hasLength(ids.length), reason: '$nivel día $d');
      }
    }
  });

  test('el banco tiene ids únicos, todos los formatos y dibujos del álbum', () {
    final catalogo = jsonDecode(
      File('content/catalog.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final fichas = {
      for (final f in catalogo['fichas'] as List) (f as Map)['id'] as String,
    };
    final ids = <String>{};
    for (final nivel in niveles) {
      final banco = ExpedicionDiariaPage.bancoDe(nivel);
      expect(banco.length, greaterThanOrEqualTo(90), reason: nivel);
      expect(
        banco.map((p) => p.tipo).toSet(),
        FormatoRetoDiario.values.toSet(),
        reason: nivel,
      );
      for (final p in banco) {
        expect(ids.add(p.id), isTrue, reason: p.id);
        expect(fichas, contains(p.fichaIlustracion), reason: p.id);
        expect(p.opciones, isNotEmpty, reason: p.id);
        expect(p.indiceCorrecto, lessThan(p.opciones.length), reason: p.id);
        if (p.tipo == FormatoRetoDiario.completa) {
          expect(p.pregunta, contains('___'), reason: p.id);
        }
      }
    }
  });

  test('barajar conserva la respuesta correcta y desordena los pasos', () {
    for (final nivel in niveles) {
      final banco = {
        for (final p in ExpedicionDiariaPage.bancoDe(nivel)) p.id: p,
      };
      for (final fecha in fechas) {
        for (final p in ExpedicionDiariaPage.generarMisionDelDia(
          fecha,
          nivel,
        )) {
          final original = banco[p.id]!;
          expect(p.opciones.toSet(), original.opciones.toSet());
          if (p.tipo == FormatoRetoDiario.ordenar) {
            expect([
              for (final i in p.ordenCorrecto) p.opciones[i],
            ], original.opciones);
            expect(p.opciones, isNot(original.opciones));
          } else {
            expect(
              p.opciones[p.indiceCorrecto],
              original.opciones[original.indiceCorrecto],
            );
          }
          if (p.tipo == FormatoRetoDiario.verdaderoFalso) {
            expect(p.opciones, ['Verdadero', 'Falso']);
          }
        }
      }
    }
  });

  test('el tema rota por días y el domingo es mezcla', () {
    expect(TemaDelDia.deFecha(DateTime(2026, 11, 23)), TemaDelDia.animales);
    expect(TemaDelDia.deFecha(DateTime(2026, 11, 24)), TemaDelDia.plantas);
    expect(TemaDelDia.deFecha(DateTime(2026, 11, 25)), TemaDelDia.cuerpo);
    expect(TemaDelDia.deFecha(DateTime(2026, 11, 29)), TemaDelDia.mezcla);
  });

  test('todos los textos de los retos diarios están traducidos', () {
    final traducciones = jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    // Como en la app, vale la traducción sin distinguir mayúsculas.
    final claves = {for (final k in traducciones.keys) k.toLowerCase()};
    final faltan = <String>{};
    for (final nivel in niveles) {
      for (final p in ExpedicionDiariaPage.bancoDe(nivel)) {
        for (final texto in [p.pregunta, p.explicacion, ...p.opciones]) {
          if (!claves.contains(texto.toLowerCase())) faltan.add(texto);
        }
      }
    }
    for (final tema in [
      TemaDelDia.animales,
      TemaDelDia.plantas,
      TemaDelDia.cuerpo,
      TemaDelDia.mezcla,
    ]) {
      for (final texto in [tema.titulo, tema.descripcion]) {
        if (!claves.contains(texto.toLowerCase())) faltan.add(texto);
      }
    }
    expect(faltan, isEmpty);
  });
}
