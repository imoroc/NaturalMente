import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('catálogo de objetos de Natu', () {
    test('cada objeto tiene una clave distinta', () {
      final claves = objetosNatu.map((o) => o.clave).toList();
      expect(claves.toSet().length, claves.length);
    });

    test('los accesorios son los mismos que conoce el progreso', () {
      final accesorios = {
        for (final o in objetosNatu)
          if (o.tipo == TipoObjetoNatu.accesorio) o.id,
      };
      expect(
        accesorios,
        Progreso.trajesDisponibles.where((id) => id != 'ninguno').toSet(),
      );
      final porLogro = {
        for (final o in objetosNatu)
          if (o.porLogro) o.id,
      };
      expect(porLogro, Progreso.trajesPorLogro);
    });

    test('los disfraces ya están dibujados y pueden tocar', () {
      expect(disfracesDisponibles, isTrue);
      expect(
        objetosNatu
            .where((o) => o.tipo == TipoObjetoNatu.disfraz)
            .every((o) => o.enSobre),
        isTrue,
      );
      final azar = Random(9);
      var salioDisfraz = false;
      for (var i = 0; i < 300 && !salioDisfraz; i++) {
        final premios = sortearSobre(
          config: configSobreNatu,
          yaTiene: const {},
          azar: azar,
        );
        salioDisfraz = premios.any(
          (p) => p.objeto.tipo == TipoObjetoNatu.disfraz,
        );
      }
      expect(salioDisfraz, isTrue);
    });

    test('hay 20 disfraces, todos épicos por ahora', () {
      final disfraces = objetosNatu.where(
        (o) => o.tipo == TipoObjetoNatu.disfraz,
      );
      expect(disfraces.length, 20);
      expect(disfraces.every((o) => o.rareza == RarezaNatu.epico), isTrue);
    });

    test('un accesorio y un disfraz con el mismo nombre no se confunden', () {
      expect(objetoNatuDeClave('traje/doctor')?.tipo, TipoObjetoNatu.accesorio);
      expect(objetoNatuDeClave('disfraz/doctor')?.tipo, TipoObjetoNatu.disfraz);
      expect(objetoNatuDeClave('traje/nada'), isNull);
    });
  });

  group('sorteo del sobre', () {
    test('trae entre 2 y 4 objetos, sin repetir ninguno ni logros', () {
      final azar = Random(3);
      for (var i = 0; i < 500; i++) {
        final premios = sortearSobre(
          config: configSobreNatu,
          yaTiene: const {},
          azar: azar,
        );
        expect(premios.length, inInclusiveRange(2, 4));
        final claves = premios.map((p) => p.objeto.clave).toList();
        expect(claves.toSet().length, claves.length);
        expect(premios.any((p) => p.objeto.porLogro), isFalse);
      }
    });

    test('lo que ya se tiene sale como repetido y devuelve semillas', () {
      final todo = {
        for (final o in objetosNatu)
          if (o.enSobre) o.clave,
      };
      final premios = sortearSobre(
        config: configSobreNatu,
        yaTiene: todo,
        azar: Random(1),
      );
      expect(premios.every((p) => p.repetido), isTrue);
      for (final premio in premios) {
        expect(
          premio.semillasDevueltas,
          configSobreNatu.devolucionRepetido[premio.objeto.rareza],
        );
      }
    });

    test('un objeto nuevo no devuelve semillas', () {
      final premios = sortearSobre(
        config: configSobreNatu,
        yaTiene: const {},
        azar: Random(1),
      );
      expect(premios.every((p) => !p.repetido), isTrue);
      expect(premios.every((p) => p.semillasDevueltas == 0), isTrue);
    });

    test('una rareza sin objetos no puede tocar', () {
      // Todavía no hay legendarios: aunque tuvieran el peso más alto, no salen.
      const config = ConfigSobre(
        precio: 1,
        pesoRareza: {RarezaNatu.legendario: 1000, RarezaNatu.epico: 1},
        pesoCantidad: {4: 1},
        devolucionRepetido: {},
      );
      final premios = sortearSobre(
        config: config,
        yaTiene: const {},
        azar: Random(5),
        catalogo: [
          for (final id in ['a', 'b', 'c', 'd', 'e'])
            ObjetoNatu(
              id: id,
              tipo: TipoObjetoNatu.disfraz,
              rareza: RarezaNatu.epico,
            ),
        ],
      );
      expect(premios.length, 4);
      expect(premios.every((p) => p.objeto.rareza == RarezaNatu.epico), isTrue);
    });

    test('con un solo peso positivo, siempre toca esa rareza', () {
      const config = ConfigSobre(
        precio: 1,
        pesoRareza: {RarezaNatu.comun: 1, RarezaNatu.especial: 0},
        pesoCantidad: {2: 1},
        devolucionRepetido: {},
      );
      final azar = Random(9);
      for (var i = 0; i < 200; i++) {
        final premios = sortearSobre(
          config: config,
          yaTiene: const {},
          azar: azar,
        );
        expect(
          premios.every((p) => p.objeto.rareza == RarezaNatu.comun),
          isTrue,
        );
      }
    });

    test('sin objetos disponibles el sobre sale vacío', () {
      final premios = sortearSobre(
        config: configSobreNatu,
        yaTiene: const {},
        azar: Random(1),
        catalogo: const [],
      );
      expect(premios, isEmpty);
    });

    test('los porcentajes del aviso salen de los pesos del sorteo', () {
      final suma = RarezaNatu.values
          .map(configSobreNatu.porcentajeRareza)
          .reduce((a, b) => a + b);
      expect(suma, closeTo(100, 1e-9));
      final cantidades = configSobreNatu.cantidades
          .map(configSobreNatu.porcentajeCantidad)
          .reduce((a, b) => a + b);
      expect(cantidades, closeTo(100, 1e-9));
      expect(configSobreNatu.cantidades, [2, 3, 4]);
    });
  });

  group('abrir un sobre', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('sin semillas suficientes no cambia nada', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(configSobreNatu.precio - 1);
      final resultado = await progreso.abrirSobre(azar: Random(1));
      expect(resultado, isNull);
      expect(progreso.semillas, configSobreNatu.precio - 1);
      expect(progreso.clavesObjetosNatu, isEmpty);
    });

    test('cobra, guarda lo que toca y sobrevive a cerrar la app', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(500);
      final resultado = await progreso.abrirSobre(azar: Random(2));
      expect(resultado, isNotNull);
      expect(resultado!.premios.length, inInclusiveRange(2, 4));
      expect(
        progreso.semillas,
        500 - configSobreNatu.precio + resultado.semillasDevueltas,
      );
      for (final premio in resultado.premios) {
        expect(progreso.tieneObjetoNatu(premio.objeto), isTrue);
      }

      final reabierto = await Progreso.abrir();
      expect(reabierto.semillas, progreso.semillas);
      expect(reabierto.clavesObjetosNatu, progreso.clavesObjetosNatu);
    });

    test('los repetidos devuelven semillas y no se duplican', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(100000);
      final azar = Random(7);
      var devueltas = 0;
      var abiertos = 0;
      // Hay pocos objetos que pueden tocar y cada sobre trae 2 o más: en 40
      // sobres sale alguno repetido seguro.
      for (var i = 0; i < 40; i++) {
        final resultado = await progreso.abrirSobre(azar: azar);
        expect(resultado, isNotNull);
        devueltas += resultado!.semillasDevueltas;
        abiertos++;
      }
      expect(devueltas, greaterThan(0));
      expect(
        progreso.semillas,
        100000 - abiertos * configSobreNatu.precio + devueltas,
      );
      final conseguidos = progreso.clavesObjetosNatu;
      expect(
        conseguidos.length,
        lessThanOrEqualTo(objetosNatu.where((o) => o.enSobre).length),
      );
    });

    test('un accesorio comprado cuenta como ya conseguido', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(25);
      expect(await progreso.desbloquearTraje('explorador', 25), isTrue);
      expect(progreso.clavesObjetosNatu, contains('traje/explorador'));
    });
  });
}
