import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/enciclopedia.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/ui/cromos_provisionales.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final ids = [for (final ficha in catalogo.enciclopedia) ficha.id];

  group('cromos de la Enciclopedia de Natu', () {
    test('son 8 por mundo y coinciden con la lista del progreso', () {
      expect(ids.toSet(), idsEnciclopedia);
      expect(ids, hasLength(24));
      for (final zona in catalogo.zonas) {
        expect(
          catalogo.enciclopedia.where((f) => f.zona == zona.id),
          hasLength(8),
          reason: zona.id,
        );
      }
    });

    test('no se mezclan con los cromos de los juegos', () {
      final deJuegos = {for (final ficha in catalogo.fichas) ficha.id};
      expect(ids.where(deJuegos.contains), isEmpty);
      expect(catalogo.enciclopedia.every((f) => f.juego.isEmpty), isTrue);
    });

    test('tienen resumen, pista propia y un dibujo provisional', () {
      for (final ficha in catalogo.enciclopedia) {
        expect(ficha.resumenCromo, hasLength(inInclusiveRange(1, 2)));
        expect(ficha.arteCromo, isFalse, reason: ficha.id);
        expect(cromosConArtePendiente, contains(ficha.id));
        expect(
          Progreso.pistaDesbloqueoFicha(ficha.id),
          contains('Enciclopedia'),
        );
        final dibujo = cromoProvisional(ficha.id, 60);
        expect(dibujo, isNotNull, reason: ficha.id);
        if (dibujo is Image) {
          final ruta = (dibujo.image as AssetImage).assetName;
          expect(File(ruta).existsSync(), isTrue, reason: ruta);
        }
      }
    });
  });

  group('sobres de la enciclopedia', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<void> hacerRetos(Progreso progreso, int cuantos) async {
      final hechos = progreso.retosDiariosCompletados;
      for (var i = hechos; i < hechos + cuantos; i++) {
        await progreso.completarExpedicionDiaria(
          fecha: DateTime(2026, 3, 1 + i),
        );
      }
    }

    test('se gana un sobre gratis cada tres retos diarios', () async {
      final progreso = await Progreso.abrir();
      await hacerRetos(progreso, 2);
      expect(progreso.sobresEnciclopedia(ids), 0);
      expect(progreso.retosParaSiguienteSobre, 1);
      expect(await progreso.abrirSobreEnciclopedia(ids: ids), isNull);

      await hacerRetos(progreso, 1);
      expect(progreso.sobresEnciclopedia(ids), 1);
      expect(progreso.retosParaSiguienteSobre, 3);

      final semillas = progreso.semillas;
      final cromo = await progreso.abrirSobreEnciclopedia(
        ids: ids,
        azar: Random(4),
      );
      expect(ids, contains(cromo));
      expect(progreso.fichaDesbloqueada(cromo!), isTrue);
      expect(progreso.semillas, semillas, reason: 'el sobre gratis no cobra');
      expect(progreso.sobresEnciclopedia(ids), 0);
      expect(await progreso.abrirSobreEnciclopedia(ids: ids), isNull);
    });

    test('nunca repite cromo y se acaba al completar la colección', () async {
      final progreso = await Progreso.abrir();
      await hacerRetos(progreso, 3 * ids.length + 3);
      final sacados = <String>{};
      String? cromo;
      while ((cromo = await progreso.abrirSobreEnciclopedia(
            ids: ids,
            azar: Random(sacados.length),
          )) !=
          null) {
        expect(sacados.add(cromo!), isTrue, reason: 'repetido: $cromo');
      }
      expect(sacados, ids.toSet());
      expect(progreso.sobresEnciclopedia(ids), 0);
    });

    test('en la tienda se compra uno por semana', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(100);
      final lunes = DateTime(2026, 12, 7);
      final jueves = DateTime(2026, 12, 10);
      final cromo = await progreso.abrirSobreEnciclopedia(
        ids: ids,
        comprado: true,
        fecha: jueves,
      );
      expect(cromo, isNotNull);
      expect(progreso.semillas, 100 - Progreso.precioSobreEnciclopedia);
      expect(progreso.sobreEnciclopediaCompradoEstaSemana(lunes), isTrue);
      // La compra no deja sobres gratis de más.
      expect(progreso.sobresEnciclopedia(ids), 0);

      expect(
        await progreso.abrirSobreEnciclopedia(
          ids: ids,
          comprado: true,
          fecha: DateTime(2026, 12, 13),
        ),
        isNull,
      );
      expect(progreso.semillas, 100 - Progreso.precioSobreEnciclopedia);

      final siguienteLunes = DateTime(2026, 12, 14);
      expect(
        progreso.sobreEnciclopediaCompradoEstaSemana(siguienteLunes),
        isFalse,
      );
      expect(
        await progreso.abrirSobreEnciclopedia(
          ids: ids,
          comprado: true,
          fecha: siguienteLunes,
        ),
        isNotNull,
      );
    });

    test('sin semillas no se compra ni se cobra', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(Progreso.precioSobreEnciclopedia - 1);
      expect(
        await progreso.abrirSobreEnciclopedia(ids: ids, comprado: true),
        isNull,
      );
      expect(progreso.semillas, Progreso.precioSobreEnciclopedia - 1);
      expect(ids.where(progreso.fichaDesbloqueada), isEmpty);
    });

    test('lo conseguido sobrevive a cerrar la app', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(50);
      final cromo = await progreso.abrirSobreEnciclopedia(
        ids: ids,
        comprado: true,
        fecha: DateTime(2026, 12, 10),
      );
      final otra = await Progreso.abrir();
      expect(otra.fichaDesbloqueada(cromo!), isTrue);
      expect(otra.semillas, 50 - Progreso.precioSobreEnciclopedia);
      expect(
        otra.sobreEnciclopediaCompradoEstaSemana(DateTime(2026, 12, 8)),
        isTrue,
      );
    });
  });
}
