import 'package:flutter/painting.dart';

/// Cómo se mueve un habitante del paisaje cuando ya se ha descubierto.
enum Movimiento { quieto, vuelo, nado, salto, paso, latido }

/// Un sitio del paisaje de Explorar.
///
/// Cada juego de un mundo tiene su sitio ([juego]): enseña el cromo más
/// avanzado que se ha conseguido en él. Los juegos cuyos cromos tienen un
/// lugar propio en el dibujo (los animales en su hogar, los órganos en el
/// cuerpo) ponen cada cromo en su sitio ([cromo]).
///
/// [x] e [y] van de 0 a 1 sobre el fondo de `PintorBiomasSantuarioDetallado`.
class LugarExplorar {
  const LugarExplorar.juego(
    String this.juego,
    this.x,
    this.y,
    this.lugar, {
    this.movimiento = Movimiento.quieto,
  }) : cromo = null;

  const LugarExplorar.cromo(
    String this.cromo,
    this.x,
    this.y,
    this.lugar, {
    this.movimiento = Movimiento.quieto,
  }) : juego = null;

  final String? juego;
  final String? cromo;
  final double x;
  final double y;

  /// Dónde está en el dibujo («Dunas del desierto»). Se traduce al mostrarlo.
  final String lugar;
  final Movimiento movimiento;
}

/// Sitios de cada mundo. `test/ui/explorar_test.dart` comprueba que todos los
/// juegos con cromos tienen sitio y que no se pisan entre ellos.
const lugaresExplorar = <String, List<LugarExplorar>>{
  'reserva': [
    // Cielo, rama de la selva y hielo.
    LugarExplorar.cromo(
      'tucan',
      .11,
      .20,
      'Rama de la selva',
      movimiento: Movimiento.vuelo,
    ),
    LugarExplorar.juego(
      'carrera',
      .33,
      .14,
      'Cielo abierto',
      movimiento: Movimiento.vuelo,
    ),
    LugarExplorar.juego('nacimiento', .55, .19, 'Nido de la ladera'),
    LugarExplorar.cromo(
      'pinguino',
      .87,
      .24,
      'Costa helada',
      movimiento: Movimiento.paso,
    ),
    // Pie de la montaña y bosque.
    LugarExplorar.juego('ecosistemas', .30, .39, 'Claro del bosque'),
    LugarExplorar.juego('vivo', .52, .40, 'Pradera'),
    LugarExplorar.juego('quien-soy', .72, .38, 'Prado de la montaña'),
    // Desierto, bosque y charca.
    LugarExplorar.cromo(
      'camello',
      .10,
      .58,
      'Dunas del desierto',
      movimiento: Movimiento.paso,
    ),
    LugarExplorar.cromo(
      'oso',
      .31,
      .60,
      'Bosque templado',
      movimiento: Movimiento.paso,
    ),
    LugarExplorar.juego('dieta', .49, .60, 'Orilla de la pradera'),
    LugarExplorar.cromo(
      'rana',
      .67,
      .58,
      'Charca de agua dulce',
      movimiento: Movimiento.salto,
    ),
    LugarExplorar.juego('respiracion', .87, .58, 'Arroyo de la charca'),
    // Mar.
    LugarExplorar.cromo(
      'delfin',
      .14,
      .86,
      'Océano abierto',
      movimiento: Movimiento.nado,
    ),
    LugarExplorar.juego('grupos', .37, .86, 'Playa de rocas'),
    LugarExplorar.juego('cuida-reserva', .61, .86, 'Orilla limpia'),
    LugarExplorar.cromo(
      'pulpo',
      .85,
      .86,
      'Arrecife',
      movimiento: Movimiento.nado,
    ),
  ],
  'invernadero': [
    LugarExplorar.juego('plantas', .13, .30, 'Dehesa'),
    LugarExplorar.juego(
      'polinizacion',
      .38,
      .26,
      'Pradera con colmena',
      movimiento: Movimiento.vuelo,
    ),
    LugarExplorar.juego('estaciones', .62, .28, 'Bosque de hoja caduca'),
    LugarExplorar.juego('oscuras', .87, .30, 'Ladera soleada'),
    LugarExplorar.juego('savia', .12, .58, 'Ribera del arroyo'),
    LugarExplorar.juego('herbario', .37, .58, 'Rincón del herbario'),
    LugarExplorar.juego('huerta', .62, .58, 'Huerta'),
    LugarExplorar.juego('pelicula', .87, .58, 'Campo de cultivo'),
    LugarExplorar.juego('germinacion', .30, .87, 'Bajo tierra'),
    LugarExplorar.juego('memoria-plantas', .70, .87, 'Raíces profundas'),
  ],
  'cuerpo': [
    // A la izquierda, cómo nos relacionamos y nos movemos.
    LugarExplorar.juego('sentidos', .12, .10, 'Los sentidos'),
    LugarExplorar.juego('digestion', .12, .30, 'Boca'),
    LugarExplorar.juego('organos', .12, .50, 'Vasos del brazo'),
    LugarExplorar.juego('linterna', .12, .70, 'Manos, huesos y células'),
    LugarExplorar.juego('habitos', .12, .90, 'Moverse y descansar'),
    // El cuerpo, cada órgano en su sitio.
    LugarExplorar.cromo('cerebro', .50, .10, 'Cabeza'),
    LugarExplorar.cromo(
      'pulmones',
      .42,
      .34,
      'Pecho',
      movimiento: Movimiento.latido,
    ),
    LugarExplorar.cromo(
      'corazon',
      .58,
      .34,
      'Pecho',
      movimiento: Movimiento.latido,
    ),
    LugarExplorar.cromo('higado', .42, .48, 'Barriga'),
    LugarExplorar.cromo('estomago', .58, .48, 'Barriga'),
    LugarExplorar.cromo('intestinos', .50, .61, 'Barriga'),
    LugarExplorar.cromo('esqueleto', .50, .82, 'Piernas'),
    // A la derecha, crecer y cuidarse.
    LugarExplorar.juego('emociones', .88, .10, 'Cara y emociones'),
    LugarExplorar.juego('vida', .88, .30, 'Cómo empieza la vida'),
    LugarExplorar.juego('plato', .88, .50, 'Comer bien'),
    LugarExplorar.juego('cuidados', .88, .70, 'Defensas del cuerpo'),
  ],
};

/// Hilos del dibujo del cuerpo que unen cada juego de los lados con su parte
/// del cuerpo: (sitio del juego, punto del cuerpo). No se cruzan entre ellos.
const conexionesCuerpo = <(Offset, Offset)>[
  (Offset(.12, .10), Offset(.405, .135)),
  (Offset(.12, .30), Offset(.47, .2)),
  (Offset(.12, .50), Offset(.33, .40)),
  (Offset(.12, .70), Offset(.27, .585)),
  (Offset(.12, .90), Offset(.415, .955)),
  (Offset(.88, .10), Offset(.595, .135)),
  (Offset(.88, .30), Offset(.565, .565)),
  (Offset(.88, .50), Offset(.73, .585)),
  (Offset(.88, .70), Offset(.568, .80)),
];
