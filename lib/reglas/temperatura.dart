// «¿Huesos o caparazón?» (Difícil): sangre caliente o sangre fría.
//
// No basta con mirar si un animal está caliente: al mediodía, la lagartija
// al sol está casi tan caliente como el oso. Lo que los distingue es si su
// temperatura se queda igual todo el día o sube y baja con la del aire (o la
// del agua). Por eso hay que medir a horas distintas y comparar.

/// Dónde vive el animal: su temperatura se compara con la de ese sitio.
enum MedioTemperatura { aire, arroyo, charca }

class AnimalTemperatura {
  const AnimalTemperatura({required this.medio, this.cuerpo, this.sol = 0});

  final MedioTemperatura medio;

  /// Temperatura fija del cuerpo de los animales de sangre caliente; `null`
  /// en los de sangre fría.
  final int? cuerpo;

  /// Cuántos grados sube por encima del aire cuando le da el sol de lleno
  /// (los que toman el sol, como la lagartija).
  final int sol;

  bool get sangreCaliente => cuerpo != null;
}

const animalesTemperatura = <String, AnimalTemperatura>{
  'lagartija-sol': AnimalTemperatura(medio: MedioTemperatura.aire, sol: 8),
  'oso-pardo': AnimalTemperatura(medio: MedioTemperatura.aire, cuerpo: 37),
  'trucha-arroyo': AnimalTemperatura(medio: MedioTemperatura.arroyo),
  'buho-nocturno': AnimalTemperatura(medio: MedioTemperatura.aire, cuerpo: 40),
  'saltamontes-prado': AnimalTemperatura(medio: MedioTemperatura.aire, sol: 6),
  'rana-charca': AnimalTemperatura(medio: MedioTemperatura.charca),
};

/// Las horas a las que se puede medir: amanecer, media mañana, mediodía,
/// tarde y noche.
const horasTemperatura = [6, 10, 14, 18, 22];

/// Grados del aire, del arroyo y de la charca a cada hora de un día de
/// primavera. El agua del arroyo cambia poco; la de la charca, más.
const _medio = <MedioTemperatura, Map<int, int>>{
  MedioTemperatura.aire: {6: 8, 10: 18, 14: 26, 18: 21, 22: 13},
  MedioTemperatura.arroyo: {6: 9, 10: 11, 14: 13, 18: 12, 22: 10},
  MedioTemperatura.charca: {6: 10, 10: 16, 14: 21, 18: 18, 22: 13},
};

/// Cuánto sol da a cada hora (de 0 a 1).
const _sol = {6: 0.0, 10: .6, 14: 1.0, 18: .3, 22: 0.0};

/// Lo que marcan los dos termómetros a la [hora]: el del aire (o el agua) y
/// el del animal.
({int medio, int cuerpo}) medirTemperatura(String animal, int hora) {
  final a = animalesTemperatura[animal]!;
  final medio = _medio[a.medio]![hora]!;
  final cuerpo = a.cuerpo ?? medio + (a.sol * _sol[hora]!).round();
  return (medio: medio, cuerpo: cuerpo);
}

/// Hace falta medir a dos horas bien separadas (al menos ocho horas) para
/// saber si la temperatura cambia o no. Con una sola medida no se sabe.
bool datosSuficientesTemperatura(Iterable<int> horas) {
  if (horas.isEmpty) return false;
  final orden = [...horas]..sort();
  return orden.last - orden.first >= 8;
}
