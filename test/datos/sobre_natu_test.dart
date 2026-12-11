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

    test('hay 33 disfraces: 21 épicos y 12 legendarios', () {
      final disfraces = objetosNatu.where(
        (o) => o.tipo == TipoObjetoNatu.disfraz,
      );
      expect(disfraces.length, 33);
      expect(disfraces.where((o) => o.rareza == RarezaNatu.epico).length, 21);
      expect(
        disfraces.where((o) => o.rareza == RarezaNatu.legendario).length,
        12,
      );
    });

    test('cada disfraz tiene grupo y hay 11 en cada uno', () {
      final disfraces = objetosNatu.where(
        (o) => o.tipo == TipoObjetoNatu.disfraz,
      );
      expect(disfraces.every((o) => o.grupo != null), isTrue);
      for (final grupo in GrupoDisfrazNatu.values) {
        expect(disfraces.where((o) => o.grupo == grupo).length, 11);
      }
    });

    test('un accesorio y un disfraz con el mismo nombre no se confunden', () {
      expect(objetoNatuDeClave('traje/doctor')?.tipo, TipoObjetoNatu.accesorio);
      expect(objetoNatuDeClave('disfraz/doctor')?.tipo, TipoObjetoNatu.disfraz);
      expect(objetoNatuDeClave('traje/nada'), isNull);
    });
  });

  group('sorteo del sobre', () {
    test('trae entre 2 y 5 objetos, sin repetir ninguno ni logros', () {
      final azar = Random(3);
      for (var i = 0; i < 500; i++) {
        final premios = sortearSobre(
          config: configSobreNatu,
          yaTiene: const {},
          azar: azar,
        );
        expect(premios.length, inInclusiveRange(2, 5));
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
      expect(configSobreNatu.cantidades, [2, 3, 4, 5]);
    });
  });

  group('economía del sobre', () {
    test('trae 3 objetos de media', () {
      final media = configSobreNatu.cantidades.fold<double>(
        0,
        (suma, c) => suma + c * configSobreNatu.porcentajeCantidad(c) / 100,
      );
      expect(media, closeTo(3, 1e-9));
    });

    test('un sobre de repetidos devuelve menos de lo que cuesta', () {
      final mediaPorObjeto = RarezaNatu.values.fold<double>(
        0,
        (suma, r) =>
            suma +
            configSobreNatu.porcentajeRareza(r) /
                100 *
                (configSobreNatu.devolucionRepetido[r] ?? 0),
      );
      expect(mediaPorObjeto * 3, lessThan(configSobreNatu.precio));
    });

    test('la garantía cuenta los sobres que faltan', () {
      expect(configSobreNatu.garantiaLegendario, 12);
      expect(configSobreNatu.sobresHastaGarantia(0), 12);
      expect(configSobreNatu.sobresHastaGarantia(5), 7);
      expect(configSobreNatu.sobresHastaGarantia(11), 1);
      expect(configSobreNatu.sobresHastaGarantia(40), 1);
      const sin = ConfigSobre(
        precio: 1,
        pesoRareza: {},
        pesoCantidad: {},
        devolucionRepetido: {},
      );
      expect(sin.sobresHastaGarantia(11), isNull);
    });

    test('al llegar a la garantía el sobre trae un legendario', () {
      const legendario = ObjetoNatu(
        id: 'prueba',
        tipo: TipoObjetoNatu.disfraz,
        rareza: RarezaNatu.legendario,
      );
      const comun = ObjetoNatu(
        id: 'otro',
        tipo: TipoObjetoNatu.disfraz,
        rareza: RarezaNatu.comun,
      );
      const otroComun = ObjetoNatu(
        id: 'otro2',
        tipo: TipoObjetoNatu.disfraz,
        rareza: RarezaNatu.comun,
      );
      const config = ConfigSobre(
        precio: 1,
        // Sin garantía, el legendario no podría salir nunca.
        pesoRareza: {RarezaNatu.comun: 1, RarezaNatu.legendario: 0},
        pesoCantidad: {2: 1},
        devolucionRepetido: {},
        garantiaLegendario: 12,
      );
      final azar = Random(4);
      for (var i = 0; i < 50; i++) {
        final antes = sortearSobre(
          config: config,
          yaTiene: const {},
          azar: azar,
          sobresSinLegendario: 10,
          catalogo: const [legendario, comun, otroComun],
        );
        expect(
          antes.any((p) => p.objeto.rareza == RarezaNatu.legendario),
          isFalse,
        );
        final garantizado = sortearSobre(
          config: config,
          yaTiene: const {},
          azar: azar,
          sobresSinLegendario: 11,
          catalogo: const [legendario, comun, otroComun],
        );
        expect(garantizado, hasLength(2));
        expect(
          garantizado
              .where((p) => p.objeto.rareza == RarezaNatu.legendario)
              .length,
          1,
        );
      }
    });

    test('sin legendarios disponibles la garantía no hace nada', () {
      final premios = sortearSobre(
        config: configSobreNatu,
        yaTiene: const {},
        azar: Random(3),
        sobresSinLegendario: 50,
        catalogo: [
          for (final o in objetosNatu)
            if (o.rareza != RarezaNatu.legendario) o,
        ],
      );
      expect(
        premios.any((p) => p.objeto.rareza == RarezaNatu.legendario),
        isFalse,
      );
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
      expect(resultado!.premios.length, inInclusiveRange(2, 5));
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

    test('el contador cuenta los sobres sin legendario y nunca pasa de la garantía', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(100000);
      final azar = Random(1);
      var esperado = 0;
      for (var i = 0; i < 60; i++) {
        final resultado = await progreso.abrirSobre(azar: azar);
        expect(resultado, isNotNull);
        esperado = resultado!.traeLegendario ? 0 : esperado + 1;
        expect(progreso.sobresSinLegendario, esperado);
        expect(
          progreso.sobresSinLegendario,
          lessThan(configSobreNatu.garantiaLegendario),
        );
      }
    });

    test('un accesorio comprado cuenta como ya conseguido', () async {
      final progreso = await Progreso.abrir();
      await progreso.sumarSemillas(25);
      expect(await progreso.desbloquearTraje('explorador', 25), isTrue);
      expect(progreso.clavesObjetosNatu, contains('traje/explorador'));
    });
  });
}
