import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Un día con Natu», hechos con código hasta que
// lleguen las ilustraciones (ver docs/ilustraciones-pendientes.md):
// - las escenas de cada momento del día, sin personajes;
// - el emblema redondo de cada momento en la línea del día;
// - las opciones que no tienen todavía un dibujo de hábitos que les encaje.
// Ninguna escena muestra qué opción es la buena.

const _tinta = Color(0xFF4A3426);
const _madera = Color(0xFFB7794A);
const _maderaClara = Color(0xFFD9A066);
const _blanco = Color(0xFFFFFFFF);

/// Las opciones que se dibujan aquí mientras no haya WebP.
const dibujosOpcionDia = {
  'lavar-cara',
  'rincon-patio',
  'bici',
  'sofa-tele',
  'consola',
  'cuento-noche',
  'pillar-casa',
  'cena-ligera',
  'picar-tele',
  'leer-cama',
  'movil-cama',
};

/// Un lienzo con una rejilla: [u] es lo que mide una unidad.
class _L {
  _L(this.c, this.u);

  final Canvas c;
  final double u;

  Offset p(double x, double y) => Offset(x * u, y * u);

  Rect r(double x, double y, double an, double al) =>
      Rect.fromLTWH(x * u, y * u, an * u, al * u);

  Paint trazo([double g = 1.2, Color color = _tinta]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = g * u
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  void forma(Path camino, Color relleno, {double g = 1.2, bool borde = true}) {
    c.drawPath(camino, Paint()..color = relleno);
    if (borde) c.drawPath(camino, trazo(g));
  }

  void caja(
    double x,
    double y,
    double an,
    double al,
    Color color, {
    double radio = 0,
    double g = 1.2,
    bool borde = true,
  }) => forma(
    Path()..addRRect(
      RRect.fromRectAndRadius(r(x, y, an, al), Radius.circular(radio * u)),
    ),
    color,
    g: g,
    borde: borde,
  );

  void circulo(
    double x,
    double y,
    double radio,
    Color color, {
    double g = 1.2,
    bool borde = true,
  }) => forma(
    Path()..addOval(Rect.fromCircle(center: p(x, y), radius: radio * u)),
    color,
    g: g,
    borde: borde,
  );

  void ovalo(
    double x,
    double y,
    double an,
    double al,
    Color color, {
    double g = 1.2,
    bool borde = true,
  }) => forma(
    Path()..addOval(
      Rect.fromCenter(center: p(x, y), width: an * u, height: al * u),
    ),
    color,
    g: g,
    borde: borde,
  );

  void linea(
    double x1,
    double y1,
    double x2,
    double y2, {
    double g = 1.2,
    Color color = _tinta,
  }) => c.drawLine(p(x1, y1), p(x2, y2), trazo(g, color));

  Path poli(List<(double, double)> puntos, {bool cerrar = true}) {
    final camino = Path();
    for (var i = 0; i < puntos.length; i++) {
      final o = p(puntos[i].$1, puntos[i].$2);
      i == 0 ? camino.moveTo(o.dx, o.dy) : camino.lineTo(o.dx, o.dy);
    }
    if (cerrar) camino.close();
    return camino;
  }

  void degradado(Rect rect, List<Color> colores) => c.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colores,
      ).createShader(rect),
  );

  void halo(double x, double y, double radio, Color color) {
    final rect = Rect.fromCircle(center: p(x, y), radius: radio * u);
    c.drawCircle(
      p(x, y),
      radio * u,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(rect),
    );
  }

  /// Una onda de vapor o de movimiento que sube desde (x, y).
  void onda(double x, double y, double alto, {Color color = _tinta}) {
    final camino = Path()..moveTo(x * u, y * u);
    for (var i = 0; i < 2; i++) {
      final y0 = y - i * alto / 2;
      camino.quadraticBezierTo(
        (x + (i.isEven ? 2.2 : -2.2)) * u,
        (y0 - alto / 4) * u,
        x * u,
        (y0 - alto / 2) * u,
      );
    }
    c.drawPath(camino, trazo(1, color));
  }
}

// --- Piezas comunes ---

void _pared(_L l, double ancho, Color arriba, Color abajo) =>
    l.degradado(l.r(0, 0, ancho, 100), [arriba, abajo]);

void _sueloMadera(_L l, double ancho, double y, Color color) {
  l.caja(0, y, ancho, 100 - y, color, borde: false);
  final veta = Color.lerp(color, _tinta, .25)!;
  for (var fila = 0; fila < 3; fila++) {
    final yf = y + 3 + fila * 6;
    l.linea(0, yf, ancho, yf, g: .6, color: veta);
    for (var x = (fila * 9.0) % 18; x < ancho; x += 18) {
      l.linea(x, yf, x, yf + 6, g: .6, color: veta);
    }
  }
  // Rodapié.
  l.caja(0, y - 2.5, ancho, 2.5, const Color(0xFFF8F1E7), g: .8);
}

void _sueloBaldosas(_L l, double ancho, double y, Color a, Color b) {
  l.caja(0, y, ancho, 100 - y, a, borde: false);
  for (var x = 0.0, i = 0; x < ancho; x += 7, i++) {
    for (var fila = 0; fila < 2; fila++) {
      if ((i + fila).isEven) {
        l.caja(x, y + fila * 5, 7, 5, b, borde: false);
      }
    }
  }
  l.linea(0, y, ancho, y, g: .8);
}

/// Una ventana con lo que se ve fuera ([fuera] pinta dentro del hueco).
void _ventana(
  _L l,
  double x,
  double y,
  double an,
  double al,
  List<Color> cielo,
  void Function() fuera, {
  Color? cortina,
}) {
  l.caja(x - 2, y - 2, an + 4, al + 4, _blanco, radio: 1.5);
  final hueco = l.r(x, y, an, al);
  l.c.save();
  l.c.clipRect(hueco);
  l.degradado(hueco, cielo);
  fuera();
  l.c.restore();
  l.c.drawRect(hueco, l.trazo(.9));
  // Parteluz.
  l.caja(x + an / 2 - .8, y, 1.6, al, _blanco, g: .6);
  l.caja(x, y + al * .45 - .8, an, 1.6, _blanco, g: .6);
  // Alféizar.
  l.caja(x - 4, y + al + 1.5, an + 8, 3, const Color(0xFFF1E7DA), radio: 1);
  if (cortina != null) {
    final oscura = Color.lerp(cortina, _tinta, .2)!;
    l.linea(x - 8, y - 5, x + an + 8, y - 5, g: 1.4);
    for (final (x0, dir) in [(x - 7.0, 1.0), (x + an + 7.0, -1.0)]) {
      final camino = Path()
        ..moveTo(x0 * l.u, (y - 5) * l.u)
        ..lineTo((x0 + dir * 9) * l.u, (y - 5) * l.u)
        ..quadraticBezierTo(
          (x0 + dir * 4) * l.u,
          (y + al * .45) * l.u,
          (x0 + dir * 7) * l.u,
          (y + al + 3) * l.u,
        )
        ..lineTo(x0 * l.u, (y + al + 3) * l.u)
        ..close();
      l.forma(camino, cortina, g: .9);
      l.linea(
        x0 + dir * 3,
        y - 3,
        x0 + dir * 2.5,
        y + al,
        g: .6,
        color: oscura,
      );
    }
  }
}

void _sol(_L l, double x, double y, double radio, {bool rayos = true}) {
  l.halo(x, y, radio * 2.4, const Color(0x66FDE68A));
  if (rayos) {
    for (var i = 0; i < 10; i++) {
      final a = i / 10 * 2 * math.pi;
      l.linea(
        x + math.cos(a) * radio * 1.35,
        y + math.sin(a) * radio * 1.35,
        x + math.cos(a) * radio * 1.75,
        y + math.sin(a) * radio * 1.75,
        g: .9,
        color: const Color(0xFFF59E0B),
      );
    }
  }
  l.circulo(x, y, radio, const Color(0xFFFBBF24), g: .8);
}

void _nube(_L l, double x, double y, double s) {
  final camino = Path()
    ..addOval(Rect.fromCircle(center: l.p(x, y), radius: 3.2 * s * l.u))
    ..addOval(
      Rect.fromCircle(center: l.p(x + 4 * s, y - 2 * s), radius: 4 * s * l.u),
    )
    ..addOval(
      Rect.fromCircle(center: l.p(x + 8.5 * s, y), radius: 3.2 * s * l.u),
    )
    ..addRect(l.r(x, y - 1 * s, 8.5 * s, 4.2 * s));
  l.c.drawPath(camino, Paint()..color = const Color(0xEEFFFFFF));
}

void _colinas(_L l, double x, double y, double an, Color cerca, Color lejos) {
  l.forma(
    Path()
      ..moveTo(x * l.u, (y + 30) * l.u)
      ..lineTo(x * l.u, y * l.u)
      ..quadraticBezierTo(
        (x + an * .3) * l.u,
        (y - 7) * l.u,
        (x + an * .6) * l.u,
        (y - 1) * l.u,
      )
      ..quadraticBezierTo(
        (x + an * .85) * l.u,
        (y - 6) * l.u,
        (x + an) * l.u,
        (y - 2) * l.u,
      )
      ..lineTo((x + an) * l.u, (y + 30) * l.u)
      ..close(),
    lejos,
    borde: false,
  );
  l.forma(
    Path()
      ..moveTo(x * l.u, (y + 30) * l.u)
      ..lineTo(x * l.u, (y + 5) * l.u)
      ..quadraticBezierTo(
        (x + an * .45) * l.u,
        (y - 2) * l.u,
        (x + an) * l.u,
        (y + 6) * l.u,
      )
      ..lineTo((x + an) * l.u, (y + 30) * l.u)
      ..close(),
    cerca,
    borde: false,
  );
}

/// Un reloj redondo que marca [hora] (con decimales: 7.5 son las 7:30).
void _reloj(
  _L l,
  double x,
  double y,
  double radio,
  double hora, {
  Color marco = const Color(0xFFEF4444),
}) {
  l.circulo(x, y, radio, marco, g: .9);
  l.circulo(x, y, radio * .78, _blanco, g: .6);
  for (var i = 0; i < 12; i++) {
    final a = i / 12 * 2 * math.pi;
    l.linea(
      x + math.cos(a) * radio * .62,
      y + math.sin(a) * radio * .62,
      x + math.cos(a) * radio * .7,
      y + math.sin(a) * radio * .7,
      g: .5,
    );
  }
  final ah = (hora % 12) / 12 * 2 * math.pi - math.pi / 2;
  final am = (hora % 1) * 2 * math.pi - math.pi / 2;
  l.linea(
    x,
    y,
    x + math.cos(ah) * radio * .4,
    y + math.sin(ah) * radio * .4,
    g: .9,
  );
  l.linea(
    x,
    y,
    x + math.cos(am) * radio * .6,
    y + math.sin(am) * radio * .6,
    g: .7,
  );
  l.circulo(x, y, radio * .08, _tinta, borde: false);
}

void _arbol(_L l, double x, double suelo, double s) {
  l.caja(
    x - 2 * s,
    suelo - 22 * s,
    4 * s,
    22 * s,
    const Color(0xFF8B5A2B),
    g: .8,
  );
  final copa = Path();
  for (final (dx, dy, r) in const [
    (0.0, -30.0, 10.0),
    (-8.0, -24.0, 8.0),
    (8.0, -24.0, 8.0),
    (-4.0, -36.0, 7.0),
    (5.0, -35.0, 7.0),
  ]) {
    copa.addOval(
      Rect.fromCircle(
        center: l.p(x + dx * s, suelo + dy * s),
        radius: r * s * l.u,
      ),
    );
  }
  l.c.drawPath(copa, l.trazo(1.6));
  l.c.drawPath(copa, Paint()..color = const Color(0xFF4ADE80));
  l.circulo(
    x - 4 * s,
    suelo - 32 * s,
    3.5 * s,
    const Color(0xFF86EFAC),
    borde: false,
  );
}

void _cama(_L l, double x, double suelo, double an, Color manta) {
  final sombra = Color.lerp(manta, _tinta, .25)!;
  // Patas y cabecero.
  l.caja(x + 2, suelo - 6, 3, 6, _madera, g: .8);
  l.caja(x + an - 5, suelo - 6, 3, 6, _madera, g: .8);
  l.caja(x, suelo - 38, 7, 32, _madera, radio: 2.5);
  l.caja(x + 1.8, suelo - 34, 3.4, 22, _maderaClara, radio: 1.5, g: .6);
  l.caja(x + an - 4, suelo - 22, 5, 16, _madera, radio: 1.5);
  // Colchón y almohada.
  l.caja(x + 5, suelo - 16, an - 7, 10, _blanco, radio: 2);
  l.ovalo(x + 15, suelo - 19.5, 16, 7.5, _blanco);
  // Manta arrugada (sin nadie debajo).
  final manta0 = Path()
    ..moveTo((x + 22) * l.u, (suelo - 6) * l.u)
    ..lineTo((x + 22) * l.u, (suelo - 18) * l.u)
    ..quadraticBezierTo(
      (x + 30) * l.u,
      (suelo - 23) * l.u,
      (x + an * .62) * l.u,
      (suelo - 19) * l.u,
    )
    ..quadraticBezierTo(
      (x + an - 4) * l.u,
      (suelo - 16) * l.u,
      (x + an - 1) * l.u,
      (suelo - 17) * l.u,
    )
    ..lineTo((x + an - 1) * l.u, (suelo - 6) * l.u)
    ..close();
  l.forma(manta0, manta);
  l.linea(x + 30, suelo - 18, x + 34, suelo - 9, g: .7, color: sombra);
  l.linea(
    x + an * .62,
    suelo - 17,
    x + an * .58,
    suelo - 8,
    g: .7,
    color: sombra,
  );
}

void _mesilla(_L l, double x, double suelo) {
  l.caja(x, suelo - 18, 15, 18, _madera, radio: 1.5);
  l.linea(x + 1.5, suelo - 10, x + 13.5, suelo - 10, g: .7);
  l.circulo(x + 7.5, suelo - 14, .9, _tinta, borde: false);
}

void _lampara(_L l, double x, double base, {required bool encendida}) {
  if (encendida) l.halo(x, base - 13, 22, const Color(0x88FDE68A));
  l.caja(x - 3, base - 2, 6, 2, const Color(0xFF94A3B8), radio: .8, g: .7);
  l.linea(x, base - 2, x, base - 9, g: 1);
  l.forma(
    l.poli([
      (x - 6, base - 9),
      (x + 6, base - 9),
      (x + 4, base - 17),
      (x - 4, base - 17),
    ]),
    encendida ? const Color(0xFFFDE68A) : const Color(0xFFFCA5A5),
    g: .9,
  );
}

void _mesa(_L l, double x, double y, double an, double suelo, Color mantel) {
  l.caja(x + 4, y + 4, 2.5, suelo - y - 4, _madera, g: .8);
  l.caja(x + an - 6.5, y + 4, 2.5, suelo - y - 4, _madera, g: .8);
  // Mantel con caída y borde ondulado.
  final caida = Path()
    ..moveTo((x - 1.5) * l.u, y * l.u)
    ..lineTo((x + an + 1.5) * l.u, y * l.u)
    ..lineTo((x + an + 2.5) * l.u, (y + 9) * l.u);
  const ondas = 6;
  for (var i = ondas; i > 0; i--) {
    final x1 = x + 2.5 + an * (i - 1) / ondas - 2.5 * (i == 1 ? 2 : 0);
    caida.quadraticBezierTo(
      (x + an * (i - .5) / ondas) * l.u,
      (y + 11) * l.u,
      x1 * l.u,
      (y + 9) * l.u,
    );
  }
  caida
    ..lineTo((x - 2.5) * l.u, (y + 9) * l.u)
    ..close();
  l.forma(caida, mantel);
  l.linea(
    x - 1.5,
    y + 2.2,
    x + an + 1.5,
    y + 2.2,
    g: .6,
    color: Color.lerp(mantel, _tinta, .3)!,
  );
}

void _silla(_L l, double x, double suelo, {bool derecha = false}) {
  final respaldo = derecha ? x + 10 : x;
  l.caja(respaldo, suelo - 32, 2.5, 32, _madera, g: .8);
  l.caja(x, suelo - 16, 12.5, 2.5, _madera, g: .8);
  l.caja(derecha ? x : x + 10, suelo - 14, 2.5, 14, _madera, g: .8);
}

void _plato(_L l, double x, double y, double an) {
  l.ovalo(x, y, an, an * .26, _blanco, g: .8);
  l.ovalo(x, y, an * .6, an * .14, const Color(0xFFF1F5F9), g: .5);
}

void _vaso(
  _L l,
  double x,
  double base, {
  Color agua = const Color(0xFFBAE6FD),
}) {
  l.forma(
    l.poli([
      (x - 2.5, base - 8),
      (x + 2.5, base - 8),
      (x + 2, base),
      (x - 2, base),
    ]),
    const Color(0xCCF8FAFC),
    g: .7,
  );
  l.forma(
    l.poli([
      (x - 2.3, base - 5),
      (x + 2.3, base - 5),
      (x + 2, base - .3),
      (x - 2, base - .3),
    ]),
    agua,
    borde: false,
  );
}

void _estrella(_L l, double x, double y, double r, Color color) {
  final camino = Path();
  for (var i = 0; i < 8; i++) {
    final a = i / 8 * 2 * math.pi - math.pi / 2;
    final radio = i.isEven ? r : r * .4;
    final o = l.p(x + math.cos(a) * radio, y + math.sin(a) * radio);
    i == 0 ? camino.moveTo(o.dx, o.dy) : camino.lineTo(o.dx, o.dy);
  }
  camino.close();
  l.c.drawPath(camino, Paint()..color = color);
}

void _luna(_L l, double x, double y, double r, Color color) {
  final luna = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: l.p(x, y), radius: r * l.u)),
    Path()..addOval(
      Rect.fromCircle(
        center: l.p(x + r * .55, y - r * .35),
        radius: r * .85 * l.u,
      ),
    ),
  );
  l.forma(luna, color, g: .7);
}

// --- Escenas ---

/// Pinta [dibujo] a escala [s] alrededor del punto (x, y).
void _escala(_L l, double x, double y, double s, void Function() dibujo) {
  l.c.save();
  l.c.translate(x * l.u, y * l.u);
  l.c.scale(s);
  l.c.translate(-x * l.u, -y * l.u);
  dibujo();
  l.c.restore();
}

void _armario(_L l, double x, double suelo, double an, double al, Color color) {
  l.caja(x, suelo - al, an, al, color, radio: 1.5);
  l.linea(x + an / 2, suelo - al + 2, x + an / 2, suelo - 4, g: .8);
  for (final dx in [-2.2, 2.2]) {
    l.circulo(x + an / 2 + dx, suelo - al / 2, .9, _tinta, borde: false);
  }
  l.caja(x + 2, suelo - 4, an - 4, 4, Color.lerp(color, _tinta, .2)!, g: .7);
}

void _estanteria(_L l, double x, double y, double an) {
  l.caja(x, y, an, 2, _madera, g: .8);
  const colores = [
    Color(0xFFEF4444),
    Color(0xFF3B82F6),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
  ];
  var xl = x + 2;
  for (var i = 0; xl < x + an - 8; i++) {
    final alto = 9.0 + (i * 7 % 4);
    final grueso = 3.0 + (i % 2);
    l.caja(xl, y - alto, grueso, alto, colores[i % colores.length], g: .6);
    xl += grueso + .4;
  }
  _maceta(l, x + an - 4, y, .55);
}

void _maceta(_L l, double x, double suelo, double s) {
  for (final (dx, dy, a) in const [
    (-5.0, -18.0, -.5),
    (5.0, -19.0, .5),
    (0.0, -24.0, 0.0),
    (-8.0, -12.0, -.9),
    (8.0, -12.0, .9),
  ]) {
    l.c.save();
    l.c.translate((x + dx * s) * l.u, (suelo + dy * s) * l.u);
    l.c.rotate(a);
    l.ovalo(0, 0, 5 * s, 11 * s, const Color(0xFF22C55E), g: .7);
    l.c.restore();
  }
  l.forma(
    l.poli([
      (x - 7 * s, suelo - 10 * s),
      (x + 7 * s, suelo - 10 * s),
      (x + 5 * s, suelo),
      (x - 5 * s, suelo),
    ]),
    const Color(0xFFEA580C),
    g: .9,
  );
}

void _alfombra(_L l, double x, double y, double an, Color color) {
  l.ovalo(x, y, an, 7, color, g: .8);
  l.ovalo(x, y, an * .78, 4.6, Color.lerp(color, _blanco, .35)!, borde: false);
}

/// Un dormitorio: ventana, cama, mesilla, armario y estantería. [mesilla]
/// pinta lo que hay encima de la mesilla.
void _dormitorio(
  _L l,
  double ancho, {
  required List<Color> pared,
  required Color suelo,
  required List<Color> cielo,
  required void Function(double x) fuera,
  required Color cortina,
  required Color manta,
  required void Function(double x, double y) mesilla,
}) {
  _pared(l, ancho, pared.first, pared.last);
  _sueloMadera(l, ancho, 84, suelo);
  const x = 10.0;
  _ventana(l, x, 10, 40, 50, cielo, () => fuera(x), cortina: cortina);
  const xb = 68.0;
  _alfombra(l, xb + 44, 92, 84, const Color(0xFFFCA5A5));
  _escala(l, xb, 84, 1.45, () => _cama(l, xb, 84, 58, manta));
  const xm = xb + 88;
  _escala(l, xm, 84, 1.3, () => _mesilla(l, xm, 84));
  mesilla(xm + 9.75, 60.6);
  _estanteria(l, xm + 30, 46, 34);
  final xa = math.max(xm + 72, ancho * .66);
  _armario(l, xa, 84, 42, 66, const Color(0xFFE9C9A1));
  if (xa + 64 < ancho) _maceta(l, xa + 56, 84, 1.1);
}

/// La escena de un momento del día, apaisada. Arriba a la derecha va la
/// hora, así que ahí no hay nada importante.
class PintorEscenaDia extends CustomPainter {
  const PintorEscenaDia(this.momento);

  final String momento;

  @override
  void paint(Canvas canvas, Size size) {
    final l = _L(canvas, size.height / 100);
    final ancho = size.width / l.u;
    canvas.clipRect(Offset.zero & size);
    switch (momento) {
      case 'despertar':
        _despertar(l, ancho);
      case 'desayuno':
        _desayuno(l, ancho);
      case 'recreo':
      case 'cole':
        _recreo(l, ancho);
      case 'comida':
        _comida(l, ancho);
      case 'tarde':
        _tarde(l, ancho);
      case 'cena':
        _cena(l, ancho);
      default:
        _noche(l, ancho);
    }
  }

  void _despertar(_L l, double ancho) => _dormitorio(
    l,
    ancho,
    pared: const [Color(0xFFFFEAD6), Color(0xFFFAD4B4)],
    suelo: _maderaClara,
    cielo: const [Color(0xFF93C5FD), Color(0xFFFDE68A), Color(0xFFFDBA74)],
    fuera: (x) {
      _sol(l, x + 24, 50, 8);
      _colinas(l, x, 50, 40, const Color(0xFF65A30D), const Color(0xFF84CC16));
      _nube(l, x + 4, 22, 1);
    },
    cortina: const Color(0xFFF9A8D4),
    manta: const Color(0xFF93C5FD),
    mesilla: (cx, base) {
      // Despertador sonando: campanas, patas y ondas.
      final cy = base - 9;
      for (final dx in [-4.6, 4.6]) {
        l.circulo(cx + dx, cy - 6, 2.6, const Color(0xFFFCD34D), g: .8);
      }
      l.linea(cx - 3.5, cy + 6, cx - 5, cy + 8.6, g: 1.1);
      l.linea(cx + 3.5, cy + 6, cx + 5, cy + 8.6, g: 1.1);
      _reloj(l, cx, cy, 6.8, 7.5);
      for (final (an, inicio) in const [(20.0, .85), (26.0, .87)]) {
        for (final base0 in [inicio, inicio - 1]) {
          l.c.drawArc(
            Rect.fromCenter(
              center: l.p(cx, cy),
              width: an * l.u,
              height: (an - 2) * l.u,
            ),
            math.pi * base0,
            math.pi * .3,
            false,
            l.trazo(.9, const Color(0xFFEF4444)),
          );
        }
      }
    },
  );

  void _noche(_L l, double ancho) => _dormitorio(
    l,
    ancho,
    pared: const [Color(0xFF312E81), Color(0xFF3B3A8C)],
    suelo: const Color(0xFF6B4F7A),
    cielo: const [Color(0xFF0B1437), Color(0xFF1E3A8A)],
    fuera: (x) {
      for (final (dx, dy, r) in const [
        (6.0, 6.0, 1.5),
        (15.0, 16.0, 1.0),
        (32.0, 30.0, 1.2),
        (8.0, 28.0, .9),
        (24.0, 4.0, 1.0),
      ]) {
        _estrella(l, x + dx, 10 + dy, r, const Color(0xFFFEF9C3));
      }
      _luna(l, x + 28, 22, 6, const Color(0xFFFDE68A));
      _colinas(l, x, 52, 40, const Color(0xFF14532D), const Color(0xFF1E3A5F));
    },
    cortina: const Color(0xFF6366F1),
    manta: const Color(0xFF60A5FA),
    mesilla: (cx, base) =>
        _escala(l, cx, base, 1.3, () => _lampara(l, cx, base, encendida: true)),
  );

  void _desayuno(_L l, double ancho) {
    _pared(l, ancho, const Color(0xFFFFF8DC), const Color(0xFFFDEBB5));
    _sueloBaldosas(
      l,
      ancho,
      88,
      const Color(0xFFF5E6C8),
      const Color(0xFFE9D3A8),
    );
    const x = 10.0;
    _ventana(l, x, 8, 36, 36, const [Color(0xFFBFDBFE), Color(0xFFFEF9C3)], () {
      _sol(l, x + 26, 12, 5);
      _colinas(l, x, 38, 36, const Color(0xFF4ADE80), const Color(0xFFA3E635));
      _nube(l, x + 3, 18, .8);
    }, cortina: const Color(0xFFFCD34D));
    _reloj(l, x + 52, 20, 9, 8, marco: const Color(0xFF0EA5E9));
    // Mesa con mantel de cuadros y la vajilla vacía.
    const xm = 66.0;
    const an = 84.0;
    _silla(l, xm - 14, 88);
    _mesa(l, xm, 60, an, 88, const Color(0xFFFCA5A5));
    for (var i = 0; i < 12; i++) {
      l.caja(xm + i * 7, 61, 3.5, 7.4, const Color(0x55FFFFFF), borde: false);
    }
    _plato(l, xm + 18, 59, 22);
    // Taza que humea.
    l.caja(xm + 38, 46, 12, 13, const Color(0xFF60A5FA), radio: 2.4);
    l.c.drawArc(
      Rect.fromCenter(
        center: l.p(xm + 50, 52.5),
        width: 7 * l.u,
        height: 7 * l.u,
      ),
      -math.pi / 2,
      math.pi,
      false,
      l.trazo(1.3),
    );
    l.onda(xm + 41.5, 43, 10, color: const Color(0xFF94A3B8));
    l.onda(xm + 46.5, 42, 11, color: const Color(0xFF94A3B8));
    // Jarra de agua.
    l.forma(
      l.poli([(xm + 60, 42), (xm + 70, 42), (xm + 71.5, 59), (xm + 58.5, 59)]),
      const Color(0xCCE0F2FE),
      g: .9,
    );
    l.caja(xm + 59, 48, 12, 10.6, const Color(0xFFBAE6FD), borde: false);
    l.linea(xm + 70, 44, xm + 74, 49, g: 1.1);
    l.linea(xm + 74, 49, xm + 71, 55, g: 1.1);
    _silla(l, xm + an + 2, 88, derecha: true);
    // Nevera y encimera.
    final xn = math.max(xm + an + 22, ancho * .6);
    l.caja(xn, 22, 30, 66, const Color(0xFFF1F5F9), radio: 3);
    l.linea(xn, 44, xn + 30, 44, g: .9);
    l.caja(xn + 24, 30, 2, 10, const Color(0xFF94A3B8), radio: 1, g: .6);
    l.caja(xn + 24, 50, 2, 14, const Color(0xFF94A3B8), radio: 1, g: .6);
    final xe = xn + 32;
    if (xe < ancho) {
      l.caja(xe, 56, ancho - xe + 2, 32, const Color(0xFF93C5FD), g: 1);
      l.caja(xe - 1, 53, ancho - xe + 4, 4, const Color(0xFFE5E7EB), g: 1);
      for (var xp = xe + 18; xp < ancho; xp += 18) {
        l.linea(xp, 58, xp, 86, g: .7);
        l.circulo(xp - 3, 64, .9, _tinta, borde: false);
      }
      _maceta(l, xe + 10, 53, .8);
    }
  }

  void _recreo(_L l, double ancho) {
    l.degradado(l.r(0, 0, ancho, 100), const [
      Color(0xFF7DD3FC),
      Color(0xFFE0F2FE),
    ]);
    _nube(l, ancho * .36, 12, 1.2);
    _nube(l, ancho * .58, 22, .8);
    // Valla del fondo y suelo del patio.
    l.caja(0, 80, ancho, 20, const Color(0xFFE7D7B8), borde: false);
    for (var xv = 0.0; xv < ancho; xv += 6) {
      l.linea(xv, 64, xv, 80, g: .6, color: const Color(0xFF64748B));
    }
    l.linea(0, 64, ancho, 64, g: .9, color: const Color(0xFF64748B));
    l.linea(0, 72, ancho, 72, g: .6, color: const Color(0xFF64748B));
    l.linea(0, 80, ancho, 80, g: .8);
    // El cole.
    const x = 6.0;
    l.caja(x, 30, 96, 52, const Color(0xFFF4A261));
    l.forma(
      l.poli([(x - 4, 31), (x + 48, 10), (x + 100, 31)]),
      const Color(0xFFB45309),
    );
    _reloj(l, x + 48, 23, 5, 11, marco: const Color(0xFFFDE68A));
    for (var fila = 0; fila < 2; fila++) {
      for (var col = 0; col < 5; col++) {
        if (fila == 1 && col == 2) continue;
        final xv = x + 6 + col * 18.4;
        final yv = 37.0 + fila * 21;
        l.caja(xv, yv, 12, 12, const Color(0xFFBAE6FD), g: .8);
        l.linea(xv + 6, yv, xv + 6, yv + 12, g: .5);
      }
    }
    l.caja(x + 40, 60, 16, 22, const Color(0xFF92400E), radio: 1);
    l.linea(x + 48, 60, x + 48, 82, g: .6);
    l.linea(x + 48, 10, x + 48, 1, g: .9);
    l.forma(
      l.poli([(x + 48, 1), (x + 58, 3.5), (x + 48, 6)]),
      const Color(0xFF22C55E),
      g: .6,
    );
    // Árbol con banco.
    _escala(l, 124, 84, 1.25, () => _arbol(l, 124, 84, 1));
    l.caja(110, 74, 28, 2.4, _madera, g: .7);
    l.linea(113, 76.4, 113, 84, g: 1.2);
    l.linea(135, 76.4, 135, 84, g: 1.2);
    // Rayuela pintada en el suelo.
    for (var i = 0; i < 4; i++) {
      l.c.drawRect(l.r(150 + i * 9, 86, 9, 8), l.trazo(.7, _blanco));
    }
    // Portería.
    final xp = math.max(160.0, ancho * .58);
    const an = 40.0;
    for (var i = 1; i < 8; i++) {
      l.linea(
        xp + i * an / 8,
        56,
        xp + i * an / 8,
        84,
        g: .35,
        color: const Color(0xFF94A3B8),
      );
    }
    for (var i = 1; i < 6; i++) {
      l.linea(
        xp,
        56 + i * 28 / 6,
        xp + an,
        56 + i * 28 / 6,
        g: .35,
        color: const Color(0xFF94A3B8),
      );
    }
    final marco = l.poli([
      (xp, 84),
      (xp, 56),
      (xp + an, 56),
      (xp + an, 84),
    ], cerrar: false);
    l.c.drawPath(marco, l.trazo(2.6));
    l.c.drawPath(marco, l.trazo(1.4, _blanco));
    if (xp + an + 30 < ancho) {
      _escala(l, xp + an + 22, 84, .9, () => _arbol(l, xp + an + 22, 84, 1));
    }
  }

  void _comida(_L l, double ancho) {
    _pared(l, ancho, const Color(0xFFE7F8EC), const Color(0xFFC9EED5));
    _sueloBaldosas(
      l,
      ancho,
      88,
      const Color(0xFFE2E8F0),
      const Color(0xFFCBD5E1),
    );
    for (final (x, ancha) in [(10.0, true), (ancho * .52, false)]) {
      final an = ancha ? 54.0 : 40.0;
      _ventana(
        l,
        x,
        8,
        an,
        34,
        const [Color(0xFF60A5FA), Color(0xFFDBEAFE)],
        () {
          if (ancha) _sol(l, x + an - 10, 10, 5);
          _colinas(
            l,
            x,
            38,
            an,
            const Color(0xFF22C55E),
            const Color(0xFF86EFAC),
          );
          _arbol(l, x + 12, 44, .55);
          _nube(l, x + 18, 16, .8);
        },
      );
    }
    // Cartel del comedor con los cubiertos.
    const xc = 80.0;
    l.caja(xc, 12, 22, 17, _blanco, radio: 2);
    l.linea(xc + 8, 16, xc + 8, 26, g: 1.1);
    for (final d in [-1.8, 0.0, 1.8]) {
      l.linea(xc + 8 + d, 16, xc + 8 + d, 20, g: .7);
    }
    l.forma(
      l.poli([(xc + 14, 16), (xc + 16, 16), (xc + 16, 26), (xc + 14, 26)]),
      _tinta,
      borde: false,
    );
    // Mesa larga con bandejas ya vacías.
    const xm = 8.0;
    final an = ancho - 16;
    l.caja(xm + 3, 66, 3, 22, const Color(0xFF94A3B8), g: .8);
    l.caja(xm + an - 6, 66, 3, 22, const Color(0xFF94A3B8), g: .8);
    l.caja(xm, 61, an, 5, const Color(0xFFF1F5F9), radio: 1);
    l.caja(xm + 4, 77, an - 8, 4, const Color(0xFF60A5FA), radio: 1, g: .9);
    for (var i = 0; (i + 1) * 34 <= an; i++) {
      final xt = xm + 6 + i * 34;
      l.caja(xt, 56, 28, 5, const Color(0xFFFB923C), radio: 1, g: .9);
      _plato(l, xt + 10, 56, 15);
      _vaso(l, xt + 23, 56.5);
      for (final (dx, dy) in const [(8.0, 55.6), (11.0, 56.3), (12.5, 55.4)]) {
        l.circulo(xt + dx, dy, .4, const Color(0xFFD97706), borde: false);
      }
    }
  }

  void _tarde(_L l, double ancho) {
    l.degradado(l.r(0, 0, ancho, 100), const [
      Color(0xFFFDBA74),
      Color(0xFFFFEDD5),
    ]);
    _sol(l, ancho * .52, 28, 9);
    _nube(l, ancho * .30, 16, 1);
    _colinas(l, 0, 64, ancho, const Color(0xFFBEF264), const Color(0xFFD9F99D));
    l.caja(0, 84, ancho, 16, const Color(0xFF86EFAC), borde: false);
    l.linea(0, 84, ancho, 84, g: .8);
    // Casa.
    const x = 8.0;
    l.caja(x, 40, 62, 44, const Color(0xFFFEF3C7));
    l.caja(x + 44, 16, 7, 16, const Color(0xFF9CA3AF), g: .8);
    l.forma(
      l.poli([(x - 5, 41), (x + 31, 16), (x + 67, 41)]),
      const Color(0xFFDC2626),
    );
    for (final xv in [x + 6, x + 42]) {
      l.caja(xv, 50, 14, 13, const Color(0xFFFDE68A), g: .8);
      l.linea(xv + 7, 50, xv + 7, 63, g: .5);
      l.linea(xv, 56.5, xv + 14, 56.5, g: .5);
    }
    l.caja(x + 24, 60, 13, 24, const Color(0xFF92400E), radio: 1);
    l.circulo(x + 34, 73, .9, const Color(0xFFFDE68A), borde: false);
    l.forma(
      l.poli([(x + 24, 84), (x + 37, 84), (x + 46, 100), (x + 16, 100)]),
      const Color(0xFFFDE68A),
      g: .6,
    );
    // Valla del jardín, arbusto y árboles.
    final finValla = math.min(ancho - 10, 190.0);
    for (var xv = x + 68; xv < finValla; xv += 5.5) {
      l.forma(
        l.poli([
          (xv, 84),
          (xv, 72),
          (xv + 1.8, 70),
          (xv + 3.6, 72),
          (xv + 3.6, 84),
        ]),
        _blanco,
        g: .6,
      );
    }
    l.linea(x + 67, 76, finValla + 2, 76, g: .9);
    for (final (xa, s) in [(104.0, 1.3), (150.0, 1.0)]) {
      _escala(l, xa, 85, s, () => _arbol(l, xa, 85, 1));
    }
    if (ancho > 230) {
      _escala(l, ancho * .78, 85, 1.2, () => _arbol(l, ancho * .78, 85, 1));
    }
    // Farola.
    final xf = math.max(200.0, ancho * .64);
    l.caja(xf - 1, 50, 2, 34, const Color(0xFF475569), g: .6);
    l.forma(
      l.poli([(xf - 4, 50), (xf + 4, 50), (xf + 2.5, 44), (xf - 2.5, 44)]),
      const Color(0xFFFEF9C3),
      g: .8,
    );
  }

  void _cena(_L l, double ancho) {
    _pared(l, ancho, const Color(0xFFEDE9FE), const Color(0xFFDDD6FE));
    _sueloMadera(l, ancho, 88, const Color(0xFFC08457));
    const x = 10.0;
    _ventana(
      l,
      x,
      10,
      38,
      44,
      const [Color(0xFF6366F1), Color(0xFFF0ABFC), Color(0xFFFDBA74)],
      () {
        _estrella(l, x + 9, 18, 2, const Color(0xFFFEF9C3));
        _estrella(l, x + 28, 24, 1.4, const Color(0xFFFEF9C3));
        _colinas(
          l,
          x,
          46,
          38,
          const Color(0xFF4C1D95),
          const Color(0xFF6D28D9),
        );
      },
      cortina: const Color(0xFFA78BFA),
    );
    // Lámpara que cuelga sobre la mesa.
    const xm = 76.0;
    const an = 78.0;
    const cx = xm + an / 2;
    l.halo(cx, 32, 42, const Color(0x66FDE68A));
    l.linea(cx, 0, cx, 20, g: .9);
    l.forma(
      l.poli([(cx - 4, 20), (cx + 4, 20), (cx + 12, 31), (cx - 12, 31)]),
      const Color(0xFFFBBF24),
      g: 1,
    );
    l.ovalo(cx, 31.5, 11, 2.6, const Color(0xFFFEF9C3), g: .6);
    _escala(l, xm - 16, 88, 1.25, () => _silla(l, xm - 16, 88));
    _escala(
      l,
      xm + an + 3.5,
      88,
      1.25,
      () => _silla(l, xm + an + 3.5, 88, derecha: true),
    );
    _mesa(l, xm, 60, an, 88, _blanco);
    for (var i = 0; i < 10; i++) {
      l.caja(
        xm + 1 + i * 8,
        61.6,
        3.4,
        1.6,
        const Color(0xFF93C5FD),
        borde: false,
      );
    }
    _plato(l, xm + 18, 59, 22);
    _plato(l, xm + 58, 59, 22);
    _escala(l, xm + 38, 59, 1.4, () => _vaso(l, xm + 38, 59));
    // Aparador con un cuadro encima.
    final xa = math.max(xm + an + 26, ancho * .62);
    if (xa + 30 < ancho) {
      final fin = math.min(ancho - 6, xa + 70);
      l.caja(xa, 64, fin - xa, 24, const Color(0xFF8B5E3C), radio: 1.5);
      l.linea(xa + (fin - xa) / 2, 66, xa + (fin - xa) / 2, 86, g: .8);
      _maceta(l, xa + 10, 64, .8);
      l.caja(xa + 22, 30, 26, 20, const Color(0xFFFEF3C7), g: 1.4);
      l.forma(
        l.poli([
          (xa + 24, 48),
          (xa + 32, 38),
          (xa + 38, 44),
          (xa + 46, 36),
          (xa + 46, 48),
        ]),
        const Color(0xFFA78BFA),
        g: .6,
      );
    }
  }

  @override
  bool shouldRepaint(PintorEscenaDia old) => old.momento != momento;
}

// --- Emblemas de la línea del día ---

/// El dibujo de un momento dentro de su círculo (rejilla de 100 × 100).
class PintorEmblemaMomento extends CustomPainter {
  const PintorEmblemaMomento(this.momento);

  final String momento;

  @override
  void paint(Canvas canvas, Size size) {
    final l = _L(canvas, size.width / 100);
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    switch (momento) {
      case 'despertar':
        _sol(l, 50, 66, 16);
        _colinas(
          l,
          0,
          68,
          100,
          const Color(0xFF65A30D),
          const Color(0xFF84CC16),
        );
      case 'desayuno':
        l.caja(26, 40, 36, 38, const Color(0xFF60A5FA), radio: 7, g: 4);
        l.c.drawArc(
          Rect.fromCenter(
            center: l.p(62, 58),
            width: 22 * l.u,
            height: 20 * l.u,
          ),
          -math.pi / 2,
          math.pi,
          false,
          l.trazo(5),
        );
        l.onda(36, 34, 18);
        l.onda(50, 34, 20);
      case 'recreo':
      case 'cole':
        final campana = Path()
          ..moveTo(24 * l.u, 70 * l.u)
          ..quadraticBezierTo(32 * l.u, 62 * l.u, 32 * l.u, 46 * l.u)
          ..quadraticBezierTo(32 * l.u, 22 * l.u, 50 * l.u, 22 * l.u)
          ..quadraticBezierTo(68 * l.u, 22 * l.u, 68 * l.u, 46 * l.u)
          ..quadraticBezierTo(68 * l.u, 62 * l.u, 76 * l.u, 70 * l.u)
          ..close();
        l.circulo(50, 76, 7, const Color(0xFFB45309), g: 4);
        l.forma(campana, const Color(0xFFFBBF24), g: 4);
        l.circulo(50, 18, 5, const Color(0xFFB45309), g: 3);
        l.linea(14, 40, 20, 46, g: 4);
        l.linea(86, 40, 80, 46, g: 4);
      case 'comida':
        l.circulo(50, 52, 24, _blanco, g: 4);
        l.circulo(50, 52, 14, const Color(0xFFF1F5F9), g: 2.5);
        l.linea(17, 30, 17, 76, g: 5);
        for (final d in [-5.0, 0.0, 5.0]) {
          l.linea(17 + d, 26, 17 + d, 40, g: 3);
        }
        l.forma(
          l.poli([(80, 26), (86, 30), (86, 52), (83, 52), (83, 76), (80, 76)]),
          const Color(0xFFCBD5E1),
          g: 3.5,
        );
      case 'tarde':
        _sol(l, 50, 46, 17);
        _colinas(
          l,
          0,
          78,
          100,
          const Color(0xFF84CC16),
          const Color(0xFFBEF264),
        );
      case 'cena':
        final cuenco = Path()
          ..moveTo(20 * l.u, 54 * l.u)
          ..lineTo(80 * l.u, 54 * l.u)
          ..quadraticBezierTo(78 * l.u, 80 * l.u, 50 * l.u, 80 * l.u)
          ..quadraticBezierTo(22 * l.u, 80 * l.u, 20 * l.u, 54 * l.u)
          ..close();
        l.forma(cuenco, const Color(0xFFF472B6), g: 4);
        l.ovalo(50, 54, 60, 10, const Color(0xFFFDE68A), g: 3.5);
        l.onda(40, 44, 18);
        l.onda(58, 44, 20);
        _estrella(l, 78, 26, 7, const Color(0xFFFEF9C3));
      case 'semana':
        l.caja(22, 26, 56, 52, _blanco, radio: 6, g: 4);
        l.caja(22, 26, 56, 14, const Color(0xFFEF4444), radio: 6, g: 4);
        for (final x in [36.0, 64.0]) {
          l.linea(x, 20, x, 30, g: 5);
        }
        for (var f = 0; f < 3; f++) {
          for (var c = 0; c < 3; c++) {
            l.circulo(35 + c * 15, 50 + f * 10, 3, _tinta, borde: false);
          }
        }
      default:
        _luna(l, 46, 52, 24, const Color(0xFFFDE68A));
        _estrella(l, 76, 30, 8, const Color(0xFFFEF9C3));
        _estrella(l, 72, 70, 5, const Color(0xFFFEF9C3));
    }
  }

  @override
  bool shouldRepaint(PintorEmblemaMomento old) => old.momento != momento;
}

// --- Opciones ---

/// Las opciones que todavía no tienen ilustración (rejilla de 100 × 100).
class PintorOpcionDia extends CustomPainter {
  const PintorOpcionDia(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final l = _L(canvas, size.width / 100);
    switch (id) {
      case 'lavar-cara':
        _lavarCara(l);
      case 'rincon-patio':
        _rincon(l);
      case 'bici':
        _bici(l);
      case 'sofa-tele':
        _sofaTele(l);
      case 'consola':
        _consola(l);
      case 'cuento-noche':
        _cuento(l);
      case 'pillar-casa':
        _pillar(l);
      case 'cena-ligera':
        _cenaLigera(l);
      case 'picar-tele':
        _picarTele(l);
      case 'leer-cama':
        _leerCama(l);
      case 'movil-cama':
        _movilCama(l);
    }
  }

  void _lavarCara(_L l) {
    // Espejo.
    l.caja(28, 6, 44, 30, const Color(0xFFDBEAFE), radio: 6, g: 2.4);
    l.linea(36, 14, 44, 10, g: 2, color: _blanco);
    l.linea(36, 22, 52, 12, g: 2, color: _blanco);
    // Toalla colgada.
    l.linea(80, 30, 96, 30, g: 3);
    l.caja(82, 30, 12, 26, const Color(0xFF4ADE80), radio: 2, g: 2);
    l.linea(82, 50, 94, 50, g: 1.4, color: const Color(0xFF15803D));
    // Pie y lavabo.
    l.caja(42, 72, 16, 24, _blanco, radio: 2, g: 2.4);
    final lavabo = Path()
      ..moveTo(12 * l.u, 56 * l.u)
      ..lineTo(88 * l.u, 56 * l.u)
      ..quadraticBezierTo(86 * l.u, 78 * l.u, 50 * l.u, 78 * l.u)
      ..quadraticBezierTo(14 * l.u, 78 * l.u, 12 * l.u, 56 * l.u)
      ..close();
    l.forma(lavabo, _blanco, g: 2.4);
    l.ovalo(50, 60, 56, 8, const Color(0xFFE0F2FE), g: 1.6);
    // Grifo con agua.
    l.caja(46, 42, 8, 12, const Color(0xFFCBD5E1), radio: 2, g: 2);
    l.caja(40, 40, 20, 4, const Color(0xFF94A3B8), radio: 2, g: 2);
    l.forma(
      l.poli([(54, 46), (62, 46), (62, 50), (57.5, 50), (57.5, 49)]),
      const Color(0xFFCBD5E1),
      g: 2,
    );
    l.caja(58, 50, 3, 10, const Color(0xFF7DD3FC), radio: 1.5, borde: false);
    for (final (x, y) in const [(52.0, 58.0), (66.0, 57.0), (63.0, 53.0)]) {
      l.circulo(x, y, 1.6, const Color(0xFF38BDF8), borde: false);
    }
  }

  void _rincon(_L l) {
    l.caja(0, 0, 100, 100, const Color(0xFFE0F2FE), borde: false);
    // Dos tapias que se juntan en la esquina.
    l.forma(
      l.poli([(0, 10), (50, 28), (50, 80), (0, 92)]),
      const Color(0xFFF4A261),
      g: 2,
    );
    l.forma(
      l.poli([(100, 10), (50, 28), (50, 80), (100, 92)]),
      const Color(0xFFE76F51),
      g: 2,
    );
    for (var i = 1; i < 5; i++) {
      final t = i / 5;
      l.linea(
        0,
        10 + 82 * t,
        50,
        28 + 52 * t,
        g: .9,
        color: const Color(0x66783C14),
      );
      l.linea(
        100,
        10 + 82 * t,
        50,
        28 + 52 * t,
        g: .9,
        color: const Color(0x66783C14),
      );
    }
    // Suelo del patio y la sombra de la esquina.
    l.forma(
      l.poli([(0, 92), (50, 80), (100, 92), (100, 100), (0, 100)]),
      const Color(0xFFE7D7B8),
      g: 2,
    );
    l.forma(
      l.poli([(30, 85), (50, 80), (70, 85), (50, 90)]),
      const Color(0x33000000),
      borde: false,
    );
    // Un taburete solo, en el rincón.
    l.ovalo(50, 70, 22, 6, _madera, g: 2);
    l.linea(43, 72, 41, 86, g: 2.4);
    l.linea(57, 72, 59, 86, g: 2.4);
    l.linea(50, 73, 50, 87, g: 2.4);
  }

  void _bici(_L l) {
    const rojo = Color(0xFFEF4444);
    for (final x in [24.0, 76.0]) {
      l.c.drawCircle(l.p(x, 66), 19 * l.u, l.trazo(5.2));
      l.c.drawCircle(l.p(x, 66), 19 * l.u, l.trazo(3, const Color(0xFF334155)));
      for (var i = 0; i < 8; i++) {
        final a = i / 8 * math.pi;
        l.linea(
          x + math.cos(a) * 17,
          66 + math.sin(a) * 17,
          x - math.cos(a) * 17,
          66 - math.sin(a) * 17,
          g: .6,
          color: const Color(0xFF94A3B8),
        );
      }
      l.circulo(x, 66, 2.4, const Color(0xFF94A3B8), g: 1);
    }
    // Cuadro.
    for (final (a, b) in const [
      ((24.0, 66.0), (44.0, 66.0)),
      ((24.0, 66.0), (38.0, 40.0)),
      ((44.0, 66.0), (38.0, 40.0)),
      ((38.0, 40.0), (68.0, 40.0)),
      ((44.0, 66.0), (68.0, 40.0)),
      ((68.0, 40.0), (76.0, 66.0)),
    ]) {
      l.linea(a.$1, a.$2, b.$1, b.$2, g: 5.2);
      l.linea(a.$1, a.$2, b.$1, b.$2, g: 3, color: rojo);
    }
    // Sillín y manillar.
    l.linea(38, 40, 35, 30, g: 2.4);
    l.forma(
      l.poli([(28, 28), (42, 28), (40, 32), (30, 31)]),
      const Color(0xFF1E293B),
      g: 1.6,
    );
    l.linea(68, 40, 66, 26, g: 2.4);
    l.linea(66, 26, 76, 24, g: 3.2);
    l.caja(73, 21.5, 8, 5, const Color(0xFF1E293B), radio: 2, g: 1.2);
    // Pedal.
    l.circulo(44, 66, 4, const Color(0xFF94A3B8), g: 1.6);
    l.linea(44, 66, 49, 74, g: 2);
    l.caja(46, 73, 7, 3, const Color(0xFF1E293B), radio: 1, g: 1);
  }

  void _sofaTele(_L l) {
    // La tele, encendida.
    l.halo(28, 28, 26, const Color(0x5593C5FD));
    l.caja(6, 10, 44, 30, const Color(0xFF1E293B), radio: 3, g: 2);
    l.caja(10, 14, 36, 22, const Color(0xFF93C5FD), radio: 1.5, g: 1.2);
    l.forma(
      l.poli([
        (10, 30),
        (20, 22),
        (28, 28),
        (36, 20),
        (46, 30),
        (46, 36),
        (10, 36),
      ]),
      const Color(0xFF4ADE80),
      borde: false,
    );
    l.caja(22, 40, 12, 3, const Color(0xFF475569), g: 1.4);
    // Sofá.
    l.caja(30, 52, 64, 22, const Color(0xFF8B5CF6), radio: 6, g: 2.2);
    l.caja(34, 66, 56, 12, const Color(0xFFA78BFA), radio: 4, g: 2);
    l.linea(62, 66, 62, 78, g: 1.4);
    l.caja(26, 62, 10, 22, const Color(0xFF7C3AED), radio: 4, g: 2.2);
    l.caja(88, 62, 10, 22, const Color(0xFF7C3AED), radio: 4, g: 2.2);
    l.caja(34, 84, 4, 6, _madera, g: 1.4);
    l.caja(86, 84, 4, 6, _madera, g: 1.4);
    l.ovalo(44, 62, 14, 10, const Color(0xFFFDE68A), g: 1.6);
  }

  void _consola(_L l) {
    // La pantalla con un juego de plataformas.
    l.caja(10, 6, 80, 50, const Color(0xFF1E293B), radio: 4, g: 2.2);
    l.caja(14, 10, 72, 40, const Color(0xFF312E81), radio: 2, g: 1.2);
    l.caja(18, 38, 20, 4, const Color(0xFF22C55E), borde: false);
    l.caja(46, 30, 18, 4, const Color(0xFF22C55E), borde: false);
    l.caja(66, 40, 16, 4, const Color(0xFF22C55E), borde: false);
    _estrella(l, 56, 22, 4, const Color(0xFFFDE047));
    l.caja(24, 31, 5, 7, const Color(0xFFF97316), radio: 1.5, borde: false);
    // Mando.
    l.linea(50, 56, 50, 62, g: 1.6);
    final mando = Path()
      ..moveTo(22 * l.u, 70 * l.u)
      ..quadraticBezierTo(22 * l.u, 62 * l.u, 32 * l.u, 62 * l.u)
      ..lineTo(68 * l.u, 62 * l.u)
      ..quadraticBezierTo(78 * l.u, 62 * l.u, 80 * l.u, 72 * l.u)
      ..quadraticBezierTo(84 * l.u, 94 * l.u, 72 * l.u, 92 * l.u)
      ..quadraticBezierTo(64 * l.u, 90 * l.u, 60 * l.u, 82 * l.u)
      ..lineTo(40 * l.u, 82 * l.u)
      ..quadraticBezierTo(36 * l.u, 90 * l.u, 28 * l.u, 92 * l.u)
      ..quadraticBezierTo(16 * l.u, 94 * l.u, 22 * l.u, 70 * l.u)
      ..close();
    l.forma(mando, const Color(0xFF64748B), g: 2.2);
    l.caja(28, 71, 10, 3.4, const Color(0xFF1E293B), radio: 1, borde: false);
    l.caja(
      31.3,
      67.7,
      3.4,
      10,
      const Color(0xFF1E293B),
      radio: 1,
      borde: false,
    );
    l.circulo(66, 69, 3, const Color(0xFFEF4444), g: 1);
    l.circulo(72, 74, 3, const Color(0xFF22C55E), g: 1);
  }

  void _cuento(_L l) {
    // La camiseta del pijama, con estrellas.
    l.forma(
      l.poli([
        (22, 8),
        (30, 12),
        (38, 12),
        (46, 8),
        (62, 18),
        (56, 28),
        (50, 25),
        (50, 52),
        (18, 52),
        (18, 25),
        (12, 28),
        (6, 18),
      ]),
      const Color(0xFFBFDBFE),
      g: 2,
    );
    l.c.drawArc(
      Rect.fromCenter(center: l.p(34, 11), width: 10 * l.u, height: 8 * l.u),
      0,
      math.pi,
      false,
      l.trazo(1.6),
    );
    for (final (x, y) in const [
      (26.0, 24.0),
      (42.0, 30.0),
      (28.0, 42.0),
      (42.0, 44.0),
    ]) {
      _estrella(l, x, y, 3.4, const Color(0xFFFDE047));
    }
    // Gotas de la ducha.
    for (final (x, y) in const [(72.0, 14.0), (84.0, 22.0), (70.0, 30.0)]) {
      final gota = Path()
        ..moveTo(x * l.u, (y - 6) * l.u)
        ..quadraticBezierTo(
          (x + 5) * l.u,
          (y + 1) * l.u,
          x * l.u,
          (y + 3) * l.u,
        )
        ..quadraticBezierTo(
          (x - 5) * l.u,
          (y + 1) * l.u,
          x * l.u,
          (y - 6) * l.u,
        )
        ..close();
      l.forma(gota, const Color(0xFF7DD3FC), g: 1.4);
    }
    // Cuento abierto.
    _libro(l, 50, 78, 38, const Color(0xFFDC2626));
  }

  void _libro(_L l, double x, double y, double medio, Color tapa) {
    l.forma(
      l.poli([
        (x - medio - 3, y - 14),
        (x, y - 10),
        (x + medio + 3, y - 14),
        (x + medio + 3, y + 14),
        (x, y + 18),
        (x - medio - 3, y + 14),
      ]),
      tapa,
      g: 2,
    );
    for (final dir in [-1.0, 1.0]) {
      l.forma(
        l.poli([
          (x, y - 12),
          (x + dir * medio, y - 17),
          (x + dir * medio, y + 11),
          (x, y + 15),
        ]),
        const Color(0xFFFFFBEB),
        g: 1.6,
      );
      for (var i = 0; i < 3; i++) {
        l.linea(
          x + dir * 6,
          y - 2 + i * 6,
          x + dir * (medio - 6),
          y - 6 + i * 6,
          g: 1,
          color: const Color(0xFFCBD5E1),
        );
      }
    }
  }

  void _pillar(_L l) {
    l.caja(0, 82, 100, 18, _maderaClara, g: 1.6);
    // Un cojín por el aire.
    l.c.save();
    l.c.translate(70 * l.u, 22 * l.u);
    l.c.rotate(.4);
    l.caja(-11, -8, 22, 16, const Color(0xFFF472B6), radio: 5, g: 2);
    l.c.restore();
    // Dos zapatillas corriendo, con rayas de velocidad.
    _zapatilla(l, 18, 80, const Color(0xFF3B82F6));
    l.c.save();
    l.c.translate(56 * l.u, 58 * l.u);
    l.c.rotate(-.35);
    l.c.translate(-56 * l.u, -58 * l.u);
    _zapatilla(l, 46, 64, const Color(0xFF3B82F6));
    l.c.restore();
    for (final (x, y) in const [
      (4.0, 66.0),
      (2.0, 74.0),
      (34.0, 50.0),
      (30.0, 58.0),
    ]) {
      l.linea(x, y, x + 10, y, g: 2, color: const Color(0xFF94A3B8));
    }
    for (final (x, y) in const [(46.0, 22.0), (50.0, 32.0), (88.0, 40.0)]) {
      l.linea(x - 3, y, x + 3, y, g: 1.6, color: const Color(0xFFF59E0B));
      l.linea(x, y - 3, x, y + 3, g: 1.6, color: const Color(0xFFF59E0B));
    }
  }

  void _zapatilla(_L l, double x, double suelo, Color color) {
    final cuerpo = Path()
      ..moveTo(x * l.u, suelo * l.u)
      ..lineTo(x * l.u, (suelo - 12) * l.u)
      ..quadraticBezierTo(
        (x + 2) * l.u,
        (suelo - 16) * l.u,
        (x + 10) * l.u,
        (suelo - 15) * l.u,
      )
      ..quadraticBezierTo(
        (x + 16) * l.u,
        (suelo - 8) * l.u,
        (x + 26) * l.u,
        (suelo - 7) * l.u,
      )
      ..quadraticBezierTo(
        (x + 32) * l.u,
        (suelo - 5) * l.u,
        (x + 32) * l.u,
        suelo * l.u,
      )
      ..close();
    l.forma(cuerpo, color, g: 2);
    l.caja(x - 1, suelo - 2, 34, 4, _blanco, radio: 2, g: 1.6);
    for (var i = 0; i < 3; i++) {
      l.linea(
        x + 9 + i * 4,
        suelo - 12 + i * 1.6,
        x + 13 + i * 4,
        suelo - 13 + i * 1.6,
        g: 1.2,
        color: _blanco,
      );
    }
  }

  void _cenaLigera(_L l) {
    _escala(l, 22, 22, 2.2, () {
      _reloj(l, 22, 22, 8, 8.5, marco: const Color(0xFF8B5CF6));
    });
    _escala(l, 84, 46, 3.6, () {
      _vaso(l, 84, 46, agua: const Color(0xFF7DD3FC));
    });
    l.ovalo(50, 72, 96, 44, _blanco, g: 2.4);
    l.ovalo(50, 72, 70, 30, const Color(0xFFF8FAFC), g: 1.4);
    // Un trozo de tortilla.
    l.forma(
      l.poli([(20, 80), (46, 62), (50, 82)]),
      const Color(0xFFFCD34D),
      g: 2,
    );
    l.linea(22, 80, 50, 82, g: 1.6, color: const Color(0xFFD97706));
    // Ensalada: hojas y rodajas de tomate.
    for (final (x, y) in const [(62.0, 64.0), (74.0, 69.0), (60.0, 74.0)]) {
      l.ovalo(x, y, 18, 10, const Color(0xFF86EFAC), g: 1.6);
    }
    for (final (x, y) in const [(70.0, 78.0), (80.0, 64.0)]) {
      l.circulo(x, y, 5.6, const Color(0xFFEF4444), g: 1.6);
      l.circulo(x, y, 3, const Color(0xFFFCA5A5), borde: false);
    }
  }

  void _picarTele(_L l) {
    l.halo(62, 32, 32, const Color(0x5593C5FD));
    l.caja(32, 8, 62, 42, const Color(0xFF1E293B), radio: 3, g: 2);
    l.caja(36, 12, 54, 34, const Color(0xFF93C5FD), radio: 1.5, g: 1.2);
    l.circulo(52, 26, 6, const Color(0xFFFDE047), borde: false);
    l.forma(
      l.poli([(36, 40), (52, 32), (66, 38), (90, 30), (90, 46), (36, 46)]),
      const Color(0xFF34D399),
      borde: false,
    );
    // Cuenco de patatas fritas.
    final cuenco = Path()
      ..moveTo(6 * l.u, 66 * l.u)
      ..lineTo(60 * l.u, 66 * l.u)
      ..quadraticBezierTo(58 * l.u, 92 * l.u, 33 * l.u, 92 * l.u)
      ..quadraticBezierTo(8 * l.u, 92 * l.u, 6 * l.u, 66 * l.u)
      ..close();
    for (final (x, y, a) in const [
      (16.0, 62.0, -.4),
      (26.0, 58.0, .3),
      (36.0, 61.0, -.2),
      (46.0, 59.0, .5),
      (52.0, 63.0, -.3),
      (22.0, 65.0, .1),
    ]) {
      l.c.save();
      l.c.translate(x * l.u, y * l.u);
      l.c.rotate(a);
      l.ovalo(0, 0, 13, 8, const Color(0xFFFCD34D), g: 1.4);
      l.c.restore();
    }
    l.forma(cuenco, const Color(0xFFF97316), g: 2.2);
    l.ovalo(33, 66, 54, 6, const Color(0xFFFB923C), g: 1.6);
    for (final (x, y) in const [(66.0, 90.0), (72.0, 86.0), (80.0, 92.0)]) {
      l.circulo(x, y, 1.4, const Color(0xFFF59E0B), borde: false);
    }
  }

  void _leerCama(_L l) {
    l.caja(0, 0, 100, 100, const Color(0xFF3730A3), borde: false);
    l.halo(14, 30, 40, const Color(0x99FDE68A));
    _lampara(l, 14, 48, encendida: true);
    // Almohada y manta.
    l.ovalo(56, 42, 54, 22, _blanco, g: 2);
    l.forma(
      Path()
        ..moveTo(0, 100 * l.u)
        ..lineTo(0, 64 * l.u)
        ..quadraticBezierTo(50 * l.u, 50 * l.u, 100 * l.u, 58 * l.u)
        ..lineTo(100 * l.u, 100 * l.u)
        ..close(),
      const Color(0xFF60A5FA),
      g: 2,
    );
    _libro(l, 58, 74, 24, const Color(0xFF16A34A));
  }

  void _movilCama(_L l) {
    l.caja(0, 0, 100, 100, const Color(0xFF312E81), borde: false);
    l.ovalo(50, 46, 80, 34, _blanco, g: 2);
    l.forma(
      Path()
        ..moveTo(0, 100 * l.u)
        ..lineTo(0, 70 * l.u)
        ..quadraticBezierTo(50 * l.u, 60 * l.u, 100 * l.u, 70 * l.u)
        ..lineTo(100 * l.u, 100 * l.u)
        ..close(),
      const Color(0xFF6366F1),
      g: 2,
    );
    // El móvil encendido, con su luz fría.
    l.halo(52, 46, 34, const Color(0x8893C5FD));
    l.c.save();
    l.c.translate(52 * l.u, 48 * l.u);
    l.c.rotate(-.25);
    l.caja(-11, -20, 22, 40, const Color(0xFF1E293B), radio: 4, g: 2);
    l.caja(
      -8.5,
      -16,
      17,
      30,
      const Color(0xFFBFDBFE),
      radio: 1.5,
      borde: false,
    );
    for (var i = 0; i < 3; i++) {
      l.caja(
        -6,
        -12 + i * 9,
        12,
        6,
        const Color(0xFF60A5FA),
        radio: 1,
        borde: false,
      );
    }
    l.c.restore();
    for (final (x, y) in const [(18.0, 14.0), (84.0, 18.0), (88.0, 84.0)]) {
      _estrella(l, x, y, 3, const Color(0xFFFEF9C3));
    }
  }

  @override
  bool shouldRepaint(PintorOpcionDia old) => old.id != id;
}
