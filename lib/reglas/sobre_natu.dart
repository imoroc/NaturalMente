import 'dart:math';

import 'package:naturalmente/modelo/objeto_natu.dart';

/// Reglas del sobre de Natu: cuánto cuesta, qué rareza toca y cuántos objetos
/// trae.
///
/// Los números están pensados para que con el 75 % de las semillas del juego
/// completo (sin retos diarios) se pueda conseguir todo el armario. Un sobre
/// de objetos repetidos devuelve menos semillas de las que cuesta, para que
/// abrir sobres nunca sea una forma de ganarlas.
class ConfigSobre {
  const ConfigSobre({
    required this.precio,
    required this.pesoRareza,
    required this.pesoCantidad,
    required this.devolucionRepetido,
    this.garantiaLegendario = 0,
  });

  /// Semillas que cuesta un sobre.
  final int precio;

  /// Peso relativo de cada rareza al sortear un objeto.
  final Map<RarezaNatu, int> pesoRareza;

  /// Peso relativo de cada cantidad de objetos por sobre (de 2 a 5).
  final Map<int, int> pesoCantidad;

  /// Semillas que se devuelven por un objeto que ya se tenía.
  final Map<RarezaNatu, int> devolucionRepetido;

  /// Cada cuántos sobres toca un legendario seguro: si los anteriores no han
  /// traído ninguno, el siguiente trae uno. `0` desactiva la garantía.
  final int garantiaLegendario;

  /// Sobres que faltan para el legendario asegurado, contando el que se va a
  /// abrir: `1` significa que el próximo ya lo trae. `null` sin garantía.
  int? sobresHastaGarantia(int sobresSinLegendario) {
    if (garantiaLegendario <= 0) return null;
    return max(1, garantiaLegendario - max(0, sobresSinLegendario));
  }

  /// Porcentaje con el que sale cada rareza, para el aviso del sobre. Sale de
  /// los mismos pesos que usa el sorteo, así nunca pueden diferir.
  double porcentajeRareza(RarezaNatu rareza) =>
      _porcentaje(pesoRareza[rareza] ?? 0, _suma(pesoRareza.values));

  /// Porcentaje con el que el sobre trae [cantidad] objetos.
  double porcentajeCantidad(int cantidad) =>
      _porcentaje(pesoCantidad[cantidad] ?? 0, _suma(pesoCantidad.values));

  /// Cantidades posibles de objetos por sobre, de menor a mayor.
  List<int> get cantidades =>
      pesoCantidad.entries.where((e) => e.value > 0).map((e) => e.key).toList()
        ..sort();

  static int _suma(Iterable<int> valores) =>
      valores.fold(0, (total, valor) => total + valor);

  static double _porcentaje(int peso, int total) =>
      total == 0 ? 0 : 100 * peso / total;
}

const configSobreNatu = ConfigSobre(
  precio: 20,
  pesoRareza: {
    RarezaNatu.comun: 45,
    RarezaNatu.especial: 30,
    RarezaNatu.epico: 21,
    RarezaNatu.legendario: 4,
  },
  // De 2 a 5 objetos, 3 de media.
  pesoCantidad: {2: 35, 3: 40, 4: 15, 5: 10},
  devolucionRepetido: {
    RarezaNatu.comun: 4,
    RarezaNatu.especial: 6,
    RarezaNatu.epico: 10,
    RarezaNatu.legendario: 20,
  },
  garantiaLegendario: 12,
);

/// Un objeto que ha tocado en el sobre.
class PremioSobre {
  const PremioSobre({
    required this.objeto,
    required this.repetido,
    required this.semillasDevueltas,
  });

  final ObjetoNatu objeto;

  /// Ya lo tenía: no se añade de nuevo y se devuelven semillas.
  final bool repetido;
  final int semillasDevueltas;
}

/// Lo que ha pasado al abrir un sobre.
class ResultadoSobre {
  const ResultadoSobre({required this.premios, required this.precio});

  final List<PremioSobre> premios;
  final int precio;

  Iterable<PremioSobre> get nuevos => premios.where((p) => !p.repetido);

  /// Ha tocado algún objeto legendario, nuevo o repetido.
  bool get traeLegendario =>
      premios.any((p) => p.objeto.rareza == RarezaNatu.legendario);

  int get semillasDevueltas =>
      premios.fold(0, (total, premio) => total + premio.semillasDevueltas);
}

/// Sortea lo que trae un sobre. [yaTiene] son las [ObjetoNatu.clave] de lo que
/// el jugador tiene antes de abrirlo.
///
/// Un mismo objeto no sale dos veces en el mismo sobre. Si una rareza no tiene
/// objetos disponibles (por ejemplo, todavía no hay legendarios), no puede
/// tocar y las demás se reparten su probabilidad.
///
/// [sobresSinLegendario] son los sobres seguidos que se han abierto sin
/// legendario. Al llegar a la garantía, el último objeto del sobre es un
/// legendario si todavía no ha salido otro.
List<PremioSobre> sortearSobre({
  required ConfigSobre config,
  required Set<String> yaTiene,
  required Random azar,
  int sobresSinLegendario = 0,
  Iterable<ObjetoNatu> catalogo = objetosNatu,
}) {
  final disponibles = [
    for (final objeto in catalogo)
      if (objeto.enSobre) objeto,
  ];
  final cantidad = _elegirPeso<int>(config.pesoCantidad, azar) ?? 0;
  final premios = <PremioSobre>[];
  for (var i = 0; i < cantidad && disponibles.isNotEmpty; i++) {
    final porRareza = {
      for (final rareza in RarezaNatu.values)
        rareza: [
          for (final objeto in disponibles)
            if (objeto.rareza == rareza) objeto,
        ],
    };
    final pesos = {
      for (final entrada in config.pesoRareza.entries)
        if (porRareza[entrada.key]!.isNotEmpty) entrada.key: entrada.value,
    };
    final garantizado =
        config.sobresHastaGarantia(sobresSinLegendario) == 1 &&
        i == cantidad - 1 &&
        porRareza[RarezaNatu.legendario]!.isNotEmpty &&
        !premios.any((p) => p.objeto.rareza == RarezaNatu.legendario);
    final rareza = garantizado
        ? RarezaNatu.legendario
        : _elegirPeso<RarezaNatu>(pesos, azar);
    // Sin pesos válidos se elige entre todo lo que queda.
    final grupo = rareza == null ? disponibles : porRareza[rareza]!;
    final objeto = grupo[azar.nextInt(grupo.length)];
    disponibles.remove(objeto);
    final repetido = yaTiene.contains(objeto.clave);
    premios.add(
      PremioSobre(
        objeto: objeto,
        repetido: repetido,
        semillasDevueltas: repetido
            ? config.devolucionRepetido[objeto.rareza] ?? 0
            : 0,
      ),
    );
  }
  return premios;
}

/// Elige una clave según su peso. Devuelve `null` si no hay peso positivo.
T? _elegirPeso<T>(Map<T, int> pesos, Random azar) {
  final total = pesos.values.fold(0, (suma, peso) => suma + max(0, peso));
  if (total <= 0) return null;
  var punto = azar.nextInt(total);
  for (final entrada in pesos.entries) {
    final peso = max(0, entrada.value);
    if (punto < peso) return entrada.key;
    punto -= peso;
  }
  return null;
}
