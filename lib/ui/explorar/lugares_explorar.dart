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
    LugarExplorar.cromo('tucan', .11, .20, 'Rama de la selva',
        movimiento: Movimiento.vuelo),
    LugarExplorar.juego('carrera', .33, .14, 'Cielo abierto',
        movimiento: Movimiento.vuelo),
    LugarExplorar.juego('nacimiento', .55, .19, 'Nido de la ladera'),
    LugarExplorar.cromo('pinguino', .87, .24, 'Costa helada',
        movimiento: Movimiento.paso),
    // Pie de la montaña y bosque.
    LugarExplorar.juego('ecosistemas', .30, .39, 'Claro del bosque'),
    LugarExplorar.juego('vivo', .52, .40, 'Pradera'),
    LugarExplorar.juego('quien-soy', .72, .38, 'Prado de la montaña'),
    // Desierto, bosque y charca.
    LugarExplorar.cromo('camello', .10, .58, 'Dunas del desierto',
        movimiento: Movimiento.paso),
    LugarExplorar.cromo('oso', .31, .60, 'Bosque templado',
        movimiento: Movimiento.paso),
    LugarExplorar.juego('dieta', .49, .60, 'Orilla de la pradera'),
    LugarExplorar.cromo('rana', .67, .58, 'Charca de agua dulce',
        movimiento: Movimiento.salto),
    LugarExplorar.juego('respiracion', .87, .58, 'Arroyo de la charca'),
    // Mar.
    LugarExplorar.cromo('delfin', .14, .86, 'Océano abierto',
        movimiento: Movimiento.nado),
    LugarExplorar.juego('grupos', .37, .86, 'Playa de rocas'),
    LugarExplorar.juego('cuida-reserva', .61, .86, 'Orilla limpia'),
    LugarExplorar.cromo('pulpo', .85, .86, 'Arrecife',
        movimiento: Movimiento.nado),
  ],
  'invernadero': [
    LugarExplorar.juego('plantas', .13, .30, 'Dehesa'),
    LugarExplorar.juego('polinizacion', .38, .26, 'Pradera con colmena',
        movimiento: Movimiento.vuelo),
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
    // Panel de la izquierda: cómo sentimos y nos relacionamos.
    LugarExplorar.juego('emociones', .14, .18, 'Cerebro y emociones'),
    LugarExplorar.juego('sentidos', .14, .50, 'Los sentidos'),
    LugarExplorar.juego('linterna', .14, .82, 'Huesos y células'),
    // El cuerpo, cada órgano en su sitio.
    LugarExplorar.cromo('cerebro', .50, .13, 'Cabeza'),
    LugarExplorar.juego('digestion', .50, .28, 'Boca'),
    LugarExplorar.cromo('pulmones', .41, .45, 'Pecho',
        movimiento: Movimiento.latido),
    LugarExplorar.cromo('corazon', .59, .45, 'Pecho',
        movimiento: Movimiento.latido),
    LugarExplorar.juego('organos', .41, .63, 'Tronco'),
    LugarExplorar.cromo('estomago', .59, .63, 'Barriga'),
    LugarExplorar.cromo('intestinos', .50, .78, 'Barriga'),
    LugarExplorar.cromo('esqueleto', .50, .93, 'Piernas'),
    // Panel de la derecha: crecer y cuidarse.
    LugarExplorar.juego('vida', .86, .14, 'Cómo empieza la vida'),
    LugarExplorar.juego('plato', .86, .38, 'Comer bien'),
    LugarExplorar.juego('habitos', .86, .62, 'Buenos hábitos'),
    LugarExplorar.juego('cuidados', .86, .86, 'Defensas del cuerpo'),
  ],
};

/// Líneas del dibujo del cuerpo que unen cada panel con su parte del cuerpo:
/// (sitio del panel, punto del cuerpo). No se cruzan entre ellas.
const conexionesCuerpo = <(Offset, Offset)>[
  (Offset(.23, .18), Offset(.45, .13)),
  (Offset(.23, .50), Offset(.44, .21)),
  (Offset(.23, .82), Offset(.43, .88)),
  (Offset(.77, .14), Offset(.65, .38)),
  (Offset(.77, .38), Offset(.59, .63)),
  (Offset(.77, .62), Offset(.62, .72)),
  (Offset(.77, .86), Offset(.57, .88)),
];
