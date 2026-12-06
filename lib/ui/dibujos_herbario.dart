import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos de «Herbario desmontable», hechos con código y con estilo de
// lámina de botánica: formas con contorno, volumen con degradados y brillos,
// y los rasgos de cada especie a la vista.
//
// - Fácil: los pliegos del pino, la amapola y el cactus, con la sombra de
//   cada hueco y sus nueve piezas (raíz, tallo y hojas de cada planta).
// - Medio: la raíz, la hoja y la flor de tulipán, lirio, amapola y geranio, y
//   los emblemas de cada grupo.
// - Difícil: las plantas del campo, la prensa en sus cinco momentos y el
//   pliego terminado.

// ── Utilidades ───────────────────────────────────────────────────────────

/// Pinta con colores normales o, si [fantasma] no es nulo, todo de ese color:
/// así se dibuja la sombra de un hueco con la misma forma que su pieza.
class _Lapiz {
  const _Lapiz([this.fantasma]);

  final Color? fantasma;

  bool get esFantasma => fantasma != null;

  Paint r(int color) => Paint()
    ..color = fantasma ?? Color(color)
    ..isAntiAlias = true;

  Paint t(int color, double ancho) => Paint()
    ..color = fantasma ?? Color(color)
    ..style = PaintingStyle.stroke
    ..strokeWidth = ancho
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  /// Relleno con degradado entre [colores], de [desde] a [hasta] en [zona].
  Paint g(
    Rect zona,
    List<int> colores, {
    Alignment desde = Alignment.centerLeft,
    Alignment hasta = Alignment.centerRight,
  }) {
    final f = fantasma;
    if (f != null) return Paint()..color = f;
    return Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: desde,
        end: hasta,
        colors: [for (final c in colores) Color(c)],
      ).createShader(zona);
  }
}

/// [color] oscurecido (t > 0) o aclarado (t < 0).
int _tono(int color, double t) =>
    (t >= 0
            ? Color.lerp(Color(color), Colors.black, t)!
            : Color.lerp(Color(color), Colors.white, -t)!)
        .toARGB32();

/// Rellena [p] y, si no es una sombra, le pone contorno.
void _forma(
  Canvas c,
  _Lapiz l,
  Path p,
  Paint relleno,
  int borde,
  double grosor,
) {
  c.drawPath(p, relleno);
  if (!l.esFantasma) c.drawPath(p, l.t(borde, grosor));
}

Offset _cr(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
  final t2 = t * t;
  final t3 = t2 * t;
  return (p1 * 2 +
          (p2 - p0) * t +
          (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 +
          (p1 * 3 - p0 - p2 * 3 + p3) * t3) *
      .5;
}

/// Puntos de una curva suave que pasa por [pts].
List<Offset> _muestrear(List<Offset> pts, {int pasos = 8}) {
  if (pts.length < 3) {
    return [
      for (var i = 0; i <= pasos; i++)
        Offset.lerp(pts.first, pts.last, i / pasos)!,
    ];
  }
  final out = <Offset>[];
  for (var i = 0; i < pts.length - 1; i++) {
    final p0 = i == 0 ? pts[0] : pts[i - 1];
    final p3 = i + 2 < pts.length ? pts[i + 2] : pts[i + 1];
    for (var s = 0; s < pasos; s++) {
      out.add(_cr(p0, pts[i], pts[i + 1], p3, s / pasos));
    }
  }
  out.add(pts.last);
  return out;
}

/// Curva suave que pasa por los puntos.
Path _suave(List<Offset> p, {bool cerrar = false}) {
  if (cerrar) {
    final camino = Path()..moveTo(p.first.dx, p.first.dy);
    final n = p.length;
    Offset en(int i) => p[(i + n) % n];
    for (var i = 0; i < n; i++) {
      final p0 = en(i - 1), p1 = en(i), p2 = en(i + 1), p3 = en(i + 2);
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      camino.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return camino..close();
  }
  final s = _muestrear(p);
  final camino = Path()..moveTo(s.first.dx, s.first.dy);
  for (final q in s.skip(1)) {
    camino.lineTo(q.dx, q.dy);
  }
  return camino;
}

/// Cinta que sigue la curva y se afina de [g0] a [g1].
Path _cinta(List<Offset> pts, double g0, double g1) {
  final s = _muestrear(pts);
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i < s.length; i++) {
    final a = s[math.max(0, i - 1)];
    final b = s[math.min(s.length - 1, i + 1)];
    var d = b - a;
    final largo = d.distance;
    d = largo == 0 ? const Offset(0, -1) : d / largo;
    final n = Offset(-d.dy, d.dx);
    final t = i / (s.length - 1);
    final g = (g0 + (g1 - g0) * t) / 2;
    izq.add(s[i] + n * g);
    der.add(s[i] - n * g);
  }
  final p = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in izq.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  // Punta redondeada.
  p.quadraticBezierTo(
    s.last.dx + (s.last - s[s.length - 2]).dx * .6,
    s.last.dy + (s.last - s[s.length - 2]).dy * .6,
    der.last.dx,
    der.last.dy,
  );
  for (final q in der.reversed.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

/// Rama, tallo o raíz que se afina, con contorno y un brillo a un lado.
void _rama(
  Canvas c,
  _Lapiz l,
  List<Offset> pts,
  double g0,
  double g1,
  int color, {
  int? borde,
  double? trazo,
  bool brillo = true,
}) {
  final p = _cinta(pts, g0, g1);
  c.drawPath(p, l.r(color));
  if (l.esFantasma) return;
  c.drawPath(
    p,
    l.t(borde ?? _tono(color, .45), trazo ?? math.max(.0035, g0 * .1)),
  );
  if (!brillo || g0 < .012) return;
  final s = _muestrear(pts);
  final luz = Path();
  for (var i = 0; i < s.length * .85; i++) {
    final a = s[math.max(0, i - 1)];
    final b = s[math.min(s.length - 1, i + 1)];
    var d = b - a;
    d = d / math.max(1e-6, d.distance);
    final n = Offset(-d.dy, d.dx);
    final g = (g0 + (g1 - g0) * i / (s.length - 1)) / 2;
    // El brillo va siempre a la izquierda de la pieza (luz de arriba a la
    // izquierda).
    final lado = n.dx < 0 ? 1.0 : -1.0;
    final q = s[i] - n * g * .45 * lado;
    i == 0 ? luz.moveTo(q.dx, q.dy) : luz.lineTo(q.dx, q.dy);
  }
  c.drawPath(luz, l.t(0x55FFFFFF, math.max(.002, g0 * .16)));
}

/// Hoja de lanza de [base] a [punta], con [curva] para doblarla.
Path _hojaLanza(
  Offset base,
  Offset punta,
  double ancho, {
  double curva = 0,
  double hombro = .35,
}) {
  final eje = punta - base;
  final n = Offset(-eje.dy, eje.dx) / eje.distance;
  final b = n * curva * eje.distance;
  final c1 = base + eje * hombro + n * ancho + b;
  final c2 = base + eje * .82 + n * ancho * .45 + b;
  final c3 = base + eje * .82 - n * ancho * .45 + b;
  final c4 = base + eje * hombro - n * ancho + b;
  return Path()
    ..moveTo(base.dx, base.dy)
    ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, punta.dx, punta.dy)
    ..cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, base.dx, base.dy)
    ..close();
}

/// Hoja muy recortada (como la de la amapola): lóbulos que miran a la punta.
/// Devuelve el contorno y, en [nervios], las puntas de cada lóbulo.
Path _hojaLobulada(
  Offset base,
  Offset punta,
  double ancho, {
  int lobulos = 5,
  double hondo = .28,
  List<(Offset, Offset)>? nervios,
}) {
  final eje = punta - base;
  final largo = eje.distance;
  final d = eje / largo;
  final n = Offset(-d.dy, d.dx);
  Offset en(double t, double w) => base + d * (largo * t) + n * w;
  // Puntos de un lado y el control de cada tramo, de la base a la punta.
  (List<Offset>, List<Offset>) lado(double s) {
    final pts = <Offset>[base];
    final ctr = <Offset>[];
    for (var i = 0; i < lobulos; i++) {
      final paso = .86 / lobulos;
      final t0 = .1 + i * paso;
      final t1 = t0 + paso * .8;
      final w = ancho * (1 - .5 * i / lobulos);
      final seno = en(t0, s * w * hondo * (1 - .35 * i / lobulos));
      final pico = en(t1, s * w);
      ctr.add(en(t0 - paso * .35, s * w * hondo * .7));
      pts.add(seno);
      ctr.add(en(t0 + (t1 - t0) * .15, s * w * 1.02));
      pts.add(pico);
      nervios?.add((en(t0 + paso * .15, 0), en(t1 - paso * .05, s * w * .9)));
    }
    ctr.add(en(.97, s * ancho * .18));
    pts.add(punta);
    return (pts, ctr);
  }

  final (izq, ci) = lado(1);
  final (der, cd) = lado(-1);
  final p = Path()..moveTo(base.dx, base.dy);
  for (var i = 1; i < izq.length; i++) {
    p.quadraticBezierTo(ci[i - 1].dx, ci[i - 1].dy, izq[i].dx, izq[i].dy);
  }
  for (var i = der.length - 1; i >= 1; i--) {
    p.quadraticBezierTo(
      cd[i - 1].dx,
      cd[i - 1].dy,
      der[i - 1].dx,
      der[i - 1].dy,
    );
  }
  return p..close();
}

/// Pétalo que sale de [o] en la dirección [ang]: degradado de la base a la
/// punta, contorno y nervios finos.
void _petalo(
  Canvas c,
  _Lapiz l,
  Offset o,
  double ang,
  double largo,
  double ancho,
  List<int> colores, {
  bool agudo = false,
  int? nervio,
  double base = .08,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(ang);
  final w = ancho;
  final p = Path()
    ..moveTo(0, -w * base)
    ..cubicTo(largo * .25, -w * 1.05, largo * .9, -w * .95, largo, 0)
    ..cubicTo(
      agudo ? largo * .8 : largo * .9,
      w * (agudo ? .5 : .95),
      largo * .25,
      w * 1.05,
      0,
      w * base,
    )
    ..close();
  final zona = Rect.fromLTWH(0, -w, largo, w * 2);
  _forma(
    c,
    l,
    p,
    l.g(zona, colores),
    _tono(colores[colores.length ~/ 2], .45),
    math.max(.003, largo * .015),
  );
  if (!l.esFantasma) {
    final v = l.t(nervio ?? 0x33FFFFFF, math.max(.002, largo * .012));
    c.save();
    c.clipPath(p);
    for (final k in [-.55, -.25, 0.0, .25, .55]) {
      c.drawPath(
        Path()
          ..moveTo(largo * .05, 0)
          ..quadraticBezierTo(largo * .5, w * k * 1.1, largo * .92, w * k * .7),
        v,
      );
    }
    c.restore();
  }
  c.restore();
}

/// Dibuja en un rectángulo con su propia proporción: x de 0 a 1 y y de 0 a
/// `alto / ancho`.
void _enCaja(Canvas c, Rect caja, void Function() pintar) {
  c.save();
  c.translate(caja.left, caja.top);
  c.scale(caja.width);
  pintar();
  c.restore();
}

// ── Fácil: los pliegos ──────────────────────────────────────────────────

/// Un hueco del pliego: dónde se dibuja su pieza y dónde se toca o se suelta.
class HuecoPliego {
  const HuecoPliego(this.dibujo, this.toque);

  final Rect dibujo;
  final List<Rect> toque;
}

/// Altura del suelo en los pliegos, en fracción del lado.
const sueloPliego = .66;

/// Los huecos de cada planta en un pliego cuadrado de lado 1.
Map<String, HuecoPliego> huecosPliego(String planta) => switch (planta) {
  'pino' => const {
    'hoja': HuecoPliego(Rect.fromLTWH(.1, .02, .8, .34), [
      Rect.fromLTWH(.08, .02, .84, .3),
    ]),
    'tallo': HuecoPliego(Rect.fromLTWH(.42, .2, .16, .5), [
      Rect.fromLTWH(.36, .32, .28, .34),
    ]),
    'raiz': HuecoPliego(Rect.fromLTWH(.2, .66, .6, .3), [
      Rect.fromLTWH(.16, .67, .68, .31),
    ]),
  },
  'amapola' => const {
    'tallo': HuecoPliego(Rect.fromLTWH(.44, .2, .12, .5), [
      Rect.fromLTWH(.38, .16, .24, .3),
    ]),
    'hoja': HuecoPliego(Rect.fromLTWH(.14, .44, .72, .24), [
      Rect.fromLTWH(.08, .44, .3, .22),
      Rect.fromLTWH(.62, .44, .3, .22),
    ]),
    'raiz': HuecoPliego(Rect.fromLTWH(.38, .66, .24, .32), [
      Rect.fromLTWH(.28, .67, .44, .31),
    ]),
  },
  _ => const {
    'tallo': HuecoPliego(Rect.fromLTWH(.36, .18, .28, .5), [
      Rect.fromLTWH(.4, .18, .2, .48),
    ]),
    'hoja': HuecoPliego(Rect.fromLTWH(.3, .18, .4, .48), [
      Rect.fromLTWH(.19, .18, .21, .48),
      Rect.fromLTWH(.6, .18, .21, .48),
    ]),
    'raiz': HuecoPliego(Rect.fromLTWH(.1, .66, .8, .18), [
      Rect.fromLTWH(.08, .67, .84, .26),
    ]),
  },
};

/// Proporción (alto / ancho) de cada pieza, la de su hueco en el pliego.
double proporcionPieza(String pieza) {
  final [planta, lugar] = pieza.split('-');
  final r = huecosPliego(planta)[lugar]!.dibujo;
  return r.height / r.width;
}

/// Dibuja una pieza dentro de [caja], que debe tener su proporción.
void pintarPieza(Canvas c, Rect caja, String pieza, {Color? fantasma}) {
  final l = _Lapiz(fantasma);
  final a = caja.height / caja.width;
  _enCaja(c, caja, () {
    switch (pieza) {
      case 'pino-raiz':
        _pinoRaiz(c, l, a);
      case 'pino-tallo':
        _pinoTallo(c, l, a);
      case 'pino-hoja':
        _pinoHoja(c, l, a);
      case 'amapola-raiz':
        _amapolaRaiz(c, l, a);
      case 'amapola-tallo':
        _amapolaTallo(c, l, a);
      case 'amapola-hoja':
        _amapolaHoja(c, l, a);
      case 'cactus-raiz':
        _cactusRaiz(c, l, a);
      case 'cactus-tallo':
        _cactusTallo(c, l, a);
      case 'cactus-hoja':
        _cactusHoja(c, l, a);
    }
  });
}

// Pino ------------------------------------------------------------------

/// Raíz del pino: una raíz principal gruesa y raíces laterales fuertes, con
/// raicillas.
void _pinoRaiz(Canvas c, _Lapiz l, double a) {
  const color = 0xFF9A6B3F;
  final raices = [
    (
      [
        const Offset(.5, 0),
        Offset(.52, a * .4),
        Offset(.48, a * .75),
        Offset(.5, a * .97),
      ],
      .1,
      .012,
    ),
    (
      [
        const Offset(.46, .01),
        Offset(.3, a * .16),
        Offset(.13, a * .3),
        Offset(.02, a * .44),
      ],
      .07,
      .008,
    ),
    (
      [
        const Offset(.54, .01),
        Offset(.7, a * .18),
        Offset(.87, a * .28),
        Offset(.98, a * .46),
      ],
      .07,
      .008,
    ),
    (
      [
        Offset(.48, a * .14),
        Offset(.38, a * .42),
        Offset(.28, a * .68),
        Offset(.2, a * .93),
      ],
      .05,
      .006,
    ),
    (
      [
        Offset(.52, a * .18),
        Offset(.63, a * .48),
        Offset(.72, a * .74),
        Offset(.79, a * .95),
      ],
      .05,
      .006,
    ),
  ];
  // Raicillas, detrás de las raíces gruesas.
  for (final (pts, g0, _) in raices) {
    final s = _muestrear(pts, pasos: 4);
    for (var i = 3; i < s.length - 1; i += 3) {
      final d = s[i + 1] - s[i];
      final n = Offset(-d.dy, d.dx) / math.max(1e-6, d.distance);
      final lado = i.isEven ? 1.0 : -1.0;
      final fin = s[i] + n * lado * g0 * 1.3 + d * 1.5;
      _rama(
        c,
        l,
        [s[i], Offset.lerp(s[i], fin, .5)! + d * .2, fin],
        g0 * .3,
        .003,
        0xFFB08050,
        brillo: false,
      );
    }
  }
  for (final (pts, g0, g1) in raices) {
    _rama(c, l, pts, g0, g1, color, borde: 0xFF5A3A1C);
  }
}

/// Tronco del pino: corteza rojiza partida en placas.
void _pinoTallo(Canvas c, _Lapiz l, double a) {
  final eje = [
    Offset(.5, a * 1.01),
    Offset(.47, a * .7),
    Offset(.53, a * .38),
    const Offset(.5, 0),
  ];
  final tronco = _cinta(eje, .66, .4);
  // Pie del tronco, que se ensancha al entrar en la tierra.
  final pie = Path()
    ..moveTo(.06, a * 1.01)
    ..quadraticBezierTo(.3, a * .97, .32, a * .86)
    ..lineTo(.68, a * .86)
    ..quadraticBezierTo(.7, a * .97, .94, a * 1.01)
    ..close();
  final zona = Rect.fromLTWH(0, 0, 1, a);
  final relleno = l.g(zona, const [0xFFC0804A, 0xFF96582C, 0xFF5E3417]);
  c.drawPath(pie, relleno);
  c.drawPath(tronco, relleno);
  if (l.esFantasma) return;
  c.save();
  c.clipPath(Path.combine(PathOperation.union, tronco, pie));
  // Placas de la corteza separadas por grietas oscuras.
  final rnd = math.Random(3);
  final grieta = l.t(0xFF3E2410, .035);
  for (var fila = 0; fila < 22; fila++) {
    final y = a * fila / 22;
    var x = -.1 + rnd.nextDouble() * .2;
    while (x < 1) {
      final w = .22 + rnd.nextDouble() * .22;
      final placa = RRect.fromRectAndRadius(
        Rect.fromLTWH(x + .02, y + a * .006, w - .04, a / 22 - a * .012),
        const Radius.circular(.05),
      );
      c.drawRRect(placa, l.r(rnd.nextBool() ? 0x22FFD7A8 : 0x18000000));
      c.drawLine(Offset(x, y), Offset(x + .01, y + a / 22), grieta);
      x += w;
    }
    c.drawLine(Offset(0, y), Offset(1, y + a * .004), l.t(0x553E2410, .018));
  }
  // Luz a la izquierda y sombra a la derecha, para darle volumen.
  c.drawRect(Rect.fromLTWH(0, 0, .3, a), l.r(0x1FFFFFFF));
  c.drawRect(Rect.fromLTWH(.72, 0, .3, a), l.r(0x26000000));
  c.restore();
  c.drawPath(tronco, l.t(0xFF4A2A12, .035));
  c.drawPath(pie, l.t(0xFF4A2A12, .035));
}

/// Copa del pino piñonero: ramas que se abren y una copa plana de agujas,
/// como un paraguas.
void _pinoHoja(Canvas c, _Lapiz l, double a) {
  // Ramas que salen de lo alto del tronco.
  for (final fin in [
    Offset(.12, a * .62),
    Offset(.3, a * .42),
    Offset(.5, a * .36),
    Offset(.7, a * .42),
    Offset(.88, a * .62),
  ]) {
    _rama(
      c,
      l,
      [
        Offset(.5, a * 1.02),
        Offset.lerp(Offset(.5, a), fin, .5)! + Offset(0, -a * .05),
        fin,
      ],
      .055,
      .016,
      0xFF8B4F28,
      borde: 0xFF4A2A12,
    );
  }
  final grupos = <(Offset, double, double)>[
    (Offset(.13, a * .66), .14, a * .2),
    (Offset(.31, a * .64), .15, a * .22),
    (Offset(.5, a * .63), .15, a * .22),
    (Offset(.69, a * .64), .15, a * .22),
    (Offset(.87, a * .66), .14, a * .2),
    (Offset(.22, a * .44), .15, a * .22),
    (Offset(.41, a * .4), .15, a * .24),
    (Offset(.59, a * .4), .15, a * .24),
    (Offset(.78, a * .44), .15, a * .22),
    (Offset(.33, a * .24), .14, a * .2),
    (Offset(.5, a * .2), .15, a * .2),
    (Offset(.67, a * .24), .14, a * .2),
  ];
  final copa = Path();
  for (final (o, rx, ry) in grupos) {
    copa.addOval(Rect.fromCenter(center: o, width: rx * 2, height: ry * 2));
  }
  if (l.esFantasma) {
    c.drawPath(copa, l.r(0));
    return;
  }
  // Contorno oscuro, cuerpo y, encima, los manojos de agujas.
  for (final (o, rx, ry) in grupos) {
    c.drawOval(
      Rect.fromCenter(center: o, width: rx * 2 + .025, height: ry * 2 + .025),
      l.r(0xFF16341A),
    );
  }
  for (final (o, rx, ry) in grupos) {
    c.drawOval(
      Rect.fromCenter(center: o, width: rx * 2, height: ry * 2),
      l.g(
        Rect.fromCenter(center: o, width: rx * 2, height: ry * 2),
        const [0xFF3C7A3A, 0xFF24552A],
        desde: Alignment.topLeft,
        hasta: Alignment.bottomRight,
      ),
    );
  }
  final rnd = math.Random(11);
  for (final (o, rx, ry) in grupos) {
    for (var k = 0; k < 7; k++) {
      final ang = rnd.nextDouble() * math.pi * 2;
      final d = math.sqrt(rnd.nextDouble()) * .75;
      final p = o + Offset(math.cos(ang) * rx * d, math.sin(ang) * ry * d);
      final arriba = (p.dy - o.dy) < 0;
      final color = arriba
          ? (k.isEven ? 0xFF7DBB5E : 0xFF5E9E48)
          : (k.isEven ? 0xFF3F8040 : 0xFF2F6834);
      for (var j = -4; j <= 4; j++) {
        final g = -math.pi / 2 + j * .24 + (p.dx - .5) * .8;
        c.drawLine(
          p,
          p + Offset(math.cos(g), math.sin(g)) * (.05 - j.abs() * .004),
          l.t(color, .007),
        );
      }
    }
  }
}

/// Piña del pino, con sus escamas en rombo.
void _pina(Canvas c, _Lapiz l, Offset o, double alto) {
  final r = Rect.fromCenter(center: o, width: alto * .72, height: alto);
  final p = Path()..addOval(r);
  _forma(
    c,
    l,
    p,
    l.g(r, const [0xFFC08A52, 0xFF8B5A2B, 0xFF5E3A1A]),
    0xFF4A2A12,
    alto * .05,
  );
  if (l.esFantasma) return;
  c.save();
  c.clipPath(p);
  final escama = l.t(0xFF4A2A12, alto * .045);
  for (var i = -4; i <= 4; i++) {
    c.drawLine(
      Offset(r.left + r.width * (.5 + i * .25), r.top),
      Offset(r.left + r.width * (.5 + i * .25) - r.width, r.bottom),
      escama,
    );
    c.drawLine(
      Offset(r.left + r.width * (.5 + i * .25), r.top),
      Offset(r.left + r.width * (.5 + i * .25) + r.width, r.bottom),
      escama,
    );
  }
  c.restore();
  c.drawLine(
    Offset(o.dx, r.top),
    Offset(o.dx, r.top - alto * .15),
    l.t(0xFF5E3A1A, alto * .08),
  );
}

// Amapola ---------------------------------------------------------------

/// Raíz de la amapola: una raíz principal clara que se afina, con raíces
/// laterales finas.
void _amapolaRaiz(Canvas c, _Lapiz l, double a) {
  const color = 0xFFEEDCB4;
  for (final (y, lado) in [
    (.16, -1.0),
    (.28, 1.0),
    (.42, -1.0),
    (.55, 1.0),
    (.68, -1.0),
    (.8, 1.0),
  ]) {
    final o = Offset(.5 + lado * .03, a * y);
    _rama(
      c,
      l,
      [o, o + Offset(lado * .2, a * .05), o + Offset(lado * .42, a * .12)],
      .05,
      .006,
      0xFFE3CC9C,
      borde: 0xFF9C7B4C,
      brillo: false,
    );
  }
  _rama(
    c,
    l,
    [
      const Offset(.5, 0),
      Offset(.54, a * .3),
      Offset(.46, a * .64),
      Offset(.5, a * .97),
    ],
    .26,
    .02,
    color,
    borde: 0xFF9C7B4C,
  );
}

/// Tallo de la amapola: largo, fino y con pelillos que se ven a contraluz.
void _amapolaTallo(Canvas c, _Lapiz l, double a) {
  final eje = [
    Offset(.5, a),
    Offset(.6, a * .62),
    Offset(.42, a * .28),
    const Offset(.5, 0),
  ];
  if (!l.esFantasma) {
    final s = _muestrear(eje, pasos: 6);
    final pelo = l.t(0xFFCDE6B0, .03);
    for (var i = 1; i < s.length - 1; i++) {
      final d = s[i + 1] - s[i - 1];
      final n = Offset(-d.dy, d.dx) / math.max(1e-6, d.distance);
      final lado = i.isEven ? 1.0 : -1.0;
      c.drawLine(s[i], s[i] + n * lado * .3 + d * .6, pelo);
    }
  }
  _rama(c, l, eje, .3, .22, 0xFF5E9E3A, borde: 0xFF3A6B22);
}

/// Hojas de la amapola: muy recortadas, en roseta junto al suelo.
void _amapolaHoja(Canvas c, _Lapiz l, double a) {
  final base = Offset(.5, a * .97);
  for (final (punta, ancho, color) in [
    (Offset(.2, a * .04), .075, 0xFF4F8E33),
    (Offset(.8, a * .03), .075, 0xFF4F8E33),
    (Offset(.02, a * .32), .1, 0xFF5FA03D),
    (Offset(.98, a * .34), .1, 0xFF5FA03D),
  ]) {
    final nervios = <(Offset, Offset)>[];
    final hoja = _hojaLobulada(base, punta, ancho, nervios: nervios);
    final zona = Rect.fromPoints(base, punta).inflate(ancho);
    _forma(
      c,
      l,
      hoja,
      l.g(
        zona,
        [_tono(color, -.15), color, _tono(color, .2)],
        desde: Alignment.topCenter,
        hasta: Alignment.bottomCenter,
      ),
      0xFF2F5A1C,
      .006,
    );
    if (l.esFantasma) continue;
    c.drawLine(base, punta, l.t(0xFFC8E3A8, .008));
    final fino = l.t(0xAAC8E3A8, .004);
    for (final (desde, hasta) in nervios) {
      c.drawLine(desde, hasta, fino);
    }
  }
}

/// Flor de amapola vista de frente: cuatro pétalos de seda con su mancha
/// negra, los estambres oscuros y la cápsula verde con su disco.
void _florAmapola(Canvas c, _Lapiz l, Offset o, double r) {
  const fondo = [0xFF9B1C1C, 0xFFD32F2F, 0xFFE8453C];
  const delante = [0xFFB71C1C, 0xFFE53935, 0xFFF26B5B];
  for (final (i, colores) in [
    (1, fondo),
    (3, fondo),
    (0, delante),
    (2, delante),
  ]) {
    final ang = math.pi / 4 + i * math.pi / 2;
    _petalo(c, l, o, ang, r, r * .72, colores, nervio: 0x30FFFFFF, base: .25);
    if (!l.esFantasma) {
      final dir = Offset(math.cos(ang), math.sin(ang));
      c.drawOval(
        Rect.fromCenter(
          center: o + dir * r * .24,
          width: r * .3,
          height: r * .3,
        ),
        l.r(0xFF1B1B1F),
      );
    }
  }
  if (l.esFantasma) return;
  for (var i = 0; i < 24; i++) {
    final ang = i * math.pi * 2 / 24;
    final dir = Offset(math.cos(ang), math.sin(ang));
    c.drawLine(o + dir * r * .14, o + dir * r * .3, l.t(0xFF2B2B35, r * .025));
    c.drawCircle(o + dir * r * .31, r * .035, l.r(0xFF1F1F2A));
  }
  c.drawCircle(o, r * .17, l.r(0xFF6B9A2E));
  c.drawCircle(o, r * .17, l.t(0xFF3F6118, r * .02));
  for (var i = 0; i < 8; i++) {
    final ang = i * math.pi / 4;
    c.drawLine(
      o,
      o + Offset(math.cos(ang), math.sin(ang)) * r * .14,
      l.t(0xFF4C1D4F, r * .025),
    );
  }
  c.drawCircle(o, r * .04, l.r(0xFF4C1D4F));
}

// Cactus ----------------------------------------------------------------

/// Raíces del cactus: muchas, finas y someras, abiertas justo bajo el suelo
/// para recoger enseguida el agua de la lluvia.
void _cactusRaiz(Canvas c, _Lapiz l, double a) {
  const color = 0xFFCDAA78;
  for (final (fin, g) in [
    (Offset(.02, a * .3), .045),
    (Offset(.16, a * .82), .04),
    (Offset(.36, a * .97), .035),
    (Offset(.64, a * .97), .035),
    (Offset(.84, a * .84), .04),
    (Offset(.98, a * .34), .045),
  ]) {
    final medio =
        Offset.lerp(const Offset(.5, 0), fin, .5)! + Offset(0, a * .12);
    _rama(
      c,
      l,
      [const Offset(.5, 0), medio, fin],
      g,
      .006,
      color,
      borde: 0xFF8A6A3F,
    );
    if (l.esFantasma) continue;
    final s = _muestrear([const Offset(.5, 0), medio, fin], pasos: 4);
    for (var i = 3; i < s.length - 1; i += 2) {
      c.drawLine(
        s[i],
        s[i] + Offset((i.isEven ? .02 : -.02), a * .18),
        l.t(0xFFB8956A, .006),
      );
    }
  }
}

/// Contorno del cuerpo del cactus, en su caja.
Path _cuerpoCactus(double a) => Path()
  ..moveTo(.14, a)
  ..lineTo(.09, a * .3)
  ..arcTo(const Rect.fromLTWH(.09, .02, .82, .8), math.pi, math.pi, false)
  ..lineTo(.86, a)
  ..close();

/// Tallo del cactus: grueso, verde y con costillas, porque guarda agua.
void _cactusTallo(Canvas c, _Lapiz l, double a) {
  final cuerpo = _cuerpoCactus(a);
  c.drawPath(
    cuerpo,
    l.g(Rect.fromLTWH(0, 0, 1, a), const [0xFF7CC46A, 0xFF4E9B48, 0xFF2B6630]),
  );
  if (l.esFantasma) return;
  c.save();
  c.clipPath(cuerpo);
  // Costillas: surcos oscuros y lomos con brillo.
  for (final x in [.24, .4, .6, .76]) {
    final surco = Path()
      ..moveTo(.5 + (x - .5) * .3, .03)
      ..quadraticBezierTo(x + (x - .5) * .15, a * .2, x, a * .45)
      ..lineTo(x + (x - .5) * .08, a);
    c.drawPath(surco, l.t(0xFF235A27, .03));
  }
  for (final x in [.17, .32, .5, .68, .83]) {
    final lomo = Path()
      ..moveTo(.5 + (x - .5) * .35, .06)
      ..quadraticBezierTo(x + (x - .5) * .1, a * .22, x - .025, a * .5)
      ..lineTo(x - .02 + (x - .5) * .06, a * .97);
    c.drawPath(lomo, l.t(x < .5 ? 0x55FFFFFF : 0x30FFFFFF, .022));
  }
  // La base, más vieja, se vuelve parda.
  c.drawRect(
    Rect.fromLTWH(0, a * .9, 1, a * .1),
    l.g(
      Rect.fromLTWH(0, a * .9, 1, a * .1),
      const [0x00A0825A, 0xAA8C7048],
      desde: Alignment.topCenter,
      hasta: Alignment.bottomCenter,
    ),
  );
  c.restore();
  c.drawPath(cuerpo, l.t(0xFF1E4D23, .02));
}

/// Espinas del cactus (sus hojas): en cada areola, un copo blanco y varias
/// espinas.
void _cactusHoja(Canvas c, _Lapiz l, double a) {
  // La caja de las espinas es más ancha que el tallo, para que asomen.
  const centro = Offset(.5, .308);
  const radio = .294;
  double tope(double x) {
    final dx = (x - centro.dx).abs();
    return dx >= radio
        ? centro.dy
        : centro.dy - math.sqrt(radio * radio - dx * dx);
  }

  final areolas = <(Offset, double)>[];
  for (final (i, x) in [.2, .35, .5, .65, .8].indexed) {
    final borde = i == 0 || i == 4;
    var y = tope(x) + (borde ? .1 : .05) + (i.isOdd ? .05 : 0);
    while (y < a * .95) {
      final hacia = borde
          ? (x < .5 ? math.pi : 0.0)
          : -math.pi / 2 + (x - .5) * 2;
      areolas.add((Offset(x, y), hacia));
      y += .17;
    }
  }
  final g = l.esFantasma ? .02 : .011;
  for (final (p, hacia) in areolas) {
    for (final k in [-1.0, -.45, .45, 1.0, 0.0]) {
      final ang = hacia + k * .85;
      final largo = k == 0 ? .07 : .05;
      final fin = p + Offset(math.cos(ang), math.sin(ang)) * largo;
      if (!l.esFantasma) c.drawLine(p, fin, l.t(0xFF8A6A3A, g + .006));
      c.drawLine(p, fin, l.t(0xFFFFF4C8, g));
    }
    c.drawCircle(p, .018, l.r(0xFFF5F1E6));
    if (!l.esFantasma) c.drawCircle(p, .018, l.t(0xFFBDB49C, .004));
  }
}

/// Flor del cactus: muchos pétalos rosas y un centro de estambres amarillos.
void _florCactus(Canvas c, _Lapiz l, Offset o, double r) {
  for (var capa = 0; capa < 2; capa++) {
    for (var i = 0; i < 10; i++) {
      final ang = -math.pi / 2 + (i - 4.5) * .3 + capa * .15;
      _petalo(
        c,
        l,
        o,
        ang,
        r * (capa == 0 ? 1 : .75),
        r * .2,
        capa == 0
            ? const [0xFFDB2777, 0xFFF472B6, 0xFFFBCFE8]
            : const [0xFFBE185D, 0xFFEC4899, 0xFFF9A8D4],
        agudo: true,
      );
    }
  }
  c.drawOval(
    Rect.fromCenter(center: o, width: r * .5, height: r * .26),
    l.r(0xFFFACC15),
  );
  if (!l.esFantasma) {
    for (var i = 0; i < 9; i++) {
      c.drawCircle(
        o + Offset((i - 4) * r * .05, -r * .05 - (i.isEven ? r * .04 : 0)),
        r * .035,
        l.r(0xFFF59E0B),
      );
    }
  }
}

/// Lo que aparece en la planta cuando ya tiene su tallo: la flor o la piña.
void _extraPliego(Canvas c, _Lapiz l, String planta) {
  switch (planta) {
    case 'pino':
      _pina(c, l, const Offset(.66, .335), .085);
      _pina(c, l, const Offset(.31, .345), .07);
    case 'amapola':
      _florAmapola(c, l, const Offset(.5, .16), .075);
    default:
      _florCactus(c, l, const Offset(.5, .175), .07);
  }
}

/// El pliego de una planta: papel, suelo, sombras de los huecos vacíos y
/// piezas colocadas.
class PintorPliego extends CustomPainter {
  const PintorPliego({
    required this.planta,
    required this.colocadas,
    required this.oscuro,
    this.resaltado,
  });

  final String planta;

  /// Lugares ya montados (`raiz`, `tallo`, `hoja`).
  final Set<String> colocadas;
  final bool oscuro;

  /// Hueco sobre el que se está arrastrando una pieza.
  final String? resaltado;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = size.width;
    canvas.save();
    canvas.scale(lado);
    final alto = size.height / lado;
    // El papel del pliego, con fibras y un poco de sombra en el borde.
    final papel = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, 1, alto),
      const Radius.circular(.04),
    );
    canvas.drawRRect(
      papel,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.3, -.4),
          radius: 1.2,
          colors: oscuro
              ? const [Color(0xFF45443C), Color(0xFF33322B)]
              : const [Color(0xFFFFFBF0), Color(0xFFF3EAD3)],
        ).createShader(Rect.fromLTWH(0, 0, 1, alto)),
    );
    canvas.save();
    canvas.clipRRect(papel);
    final fibras = Paint()
      ..color = (oscuro ? Colors.white : const Color(0xFF8B6B43)).withValues(
        alpha: .06,
      )
      ..strokeWidth = .003;
    final rnd = math.Random(planta.length * 7);
    for (var i = 0; i < 40; i++) {
      final o = Offset(rnd.nextDouble(), rnd.nextDouble() * sueloPliego);
      canvas.drawLine(
        o,
        o + Offset(.02 + rnd.nextDouble() * .04, rnd.nextDouble() * .01),
        fibras,
      );
    }
    // La tierra, cortada como en un dibujo de botánica.
    final tierra = Rect.fromLTWH(0, sueloPliego, 1, 1 - sueloPliego);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF574330), Color(0xFF3A2D20)]
              : const [Color(0xFFE6CBA0), Color(0xFFC9A574)],
        ).createShader(tierra),
    );
    for (var i = 0; i < 22; i++) {
      final o = Offset(
        rnd.nextDouble(),
        sueloPliego + .03 + rnd.nextDouble() * .3,
      );
      final r = .005 + rnd.nextDouble() * .009;
      canvas.drawOval(
        Rect.fromCenter(center: o, width: r * 2.4, height: r * 1.7),
        Paint()..color = const Color(0x40765A36),
      );
      canvas.drawCircle(
        o - Offset(r * .3, r * .3),
        r * .4,
        Paint()..color = const Color(0x33FFFFFF),
      );
    }
    canvas.drawLine(
      const Offset(0, sueloPliego),
      const Offset(1, sueloPliego),
      Paint()
        ..color = const Color(0xFF7A5A33)
        ..strokeWidth = .008,
    );
    // Hierba pequeña sobre la línea del suelo.
    final hierba = Paint()
      ..color = const Color(0xFF7FAE5A)
      ..strokeWidth = .005
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 18; i++) {
      final x = .02 + i * .055 + rnd.nextDouble() * .02;
      if ((x - .5).abs() < .12) continue;
      for (final d in [-.012, 0.0, .012]) {
        canvas.drawLine(
          Offset(x, sueloPliego),
          Offset(x + d, sueloPliego - .018 - rnd.nextDouble() * .012),
          hierba,
        );
      }
    }
    canvas.restore();

    final huecos = huecosPliego(planta);
    // Orden de dibujo: raíz, tallo y hojas encima.
    for (final lugar in ['raiz', 'tallo', 'hoja']) {
      final hueco = huecos[lugar]!;
      final pieza = '$planta-$lugar';
      if (colocadas.contains(lugar)) {
        pintarPieza(canvas, hueco.dibujo, pieza);
      } else {
        // La sombra se pinta opaca en una capa y se funde entera, para que
        // no se oscurezca donde se solapan sus formas.
        final brilla = resaltado == lugar;
        canvas.saveLayer(
          null,
          Paint()
            ..color = Color.fromRGBO(
              0,
              0,
              0,
              brilla ? .5 : (oscuro ? .24 : .16),
            ),
        );
        pintarPieza(
          canvas,
          hueco.dibujo,
          pieza,
          fantasma: brilla
              ? const Color(0xFF16A34A)
              : (oscuro ? Colors.white : const Color(0xFF334155)),
        );
        canvas.restore();
      }
      if (lugar == 'tallo' && colocadas.contains('tallo')) {
        _extraPliego(canvas, const _Lapiz(), planta);
      }
    }
    // Tiras de papel engomado en las esquinas, como en un pliego de verdad.
    for (final (x, y, ang) in [(.07, .05, -.65), (.93, .05, .65)]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(ang);
      final tira = Path()
        ..moveTo(-.08, -.022)
        ..lineTo(.08, -.022)
        ..lineTo(.075, -.008)
        ..lineTo(.082, .006)
        ..lineTo(.076, .022)
        ..lineTo(-.08, .022)
        ..lineTo(-.074, .007)
        ..lineTo(-.082, -.008)
        ..close();
      canvas.drawPath(tira, Paint()..color = const Color(0x88E2CF9A));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPliego old) =>
      old.planta != planta ||
      old.colocadas.length != colocadas.length ||
      !old.colocadas.containsAll(colocadas) ||
      old.oscuro != oscuro ||
      old.resaltado != resaltado;
}

/// Una pieza suelta de la bandeja, centrada y sin deformar.
class PintorPieza extends CustomPainter {
  const PintorPieza(this.pieza);

  final String pieza;

  @override
  void paint(Canvas canvas, Size size) {
    final a = proporcionPieza(pieza);
    final ancho = math.min(size.width, size.height / a);
    final caja = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: ancho,
      height: ancho * a,
    );
    pintarPieza(canvas, caja, pieza);
  }

  @override
  bool shouldRepaint(PintorPieza old) => old.pieza != pieza;
}

// ── Medio: muestras y emblemas ──────────────────────────────────────────

/// La raíz, la hoja o la flor (según [ronda]) de una planta de Medio, en un
/// cuadrado. Con [lupa], se ve más de cerca.
class PintorMuestra extends CustomPainter {
  const PintorMuestra({
    required this.ronda,
    required this.planta,
    required this.oscuro,
    this.lupa = false,
  });

  final String ronda;
  final String planta;
  final bool oscuro;
  final bool lupa;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado);
    final papel = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 1, 1),
      const Radius.circular(.06),
    );
    canvas.drawRRect(
      papel,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.3, -.4),
          radius: 1.2,
          colors: oscuro
              ? const [Color(0xFF45443C), Color(0xFF33322B)]
              : const [Color(0xFFFFFBF0), Color(0xFFF3EAD3)],
        ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
    );
    canvas.clipRRect(papel);
    if (lupa) {
      // Se acerca al centro de lo que interesa mirar.
      final foco = switch (ronda) {
        'raiz' => const Offset(.5, .66),
        'nervios' => const Offset(.5, .45),
        _ => const Offset(.5, .5),
      };
      canvas.translate(.5, .5);
      canvas.scale(1.8);
      canvas.translate(-foco.dx, -foco.dy);
    }
    const l = _Lapiz();
    switch ((ronda, planta)) {
      case ('raiz', 'tulipan'):
        _raizBulbo(canvas, l);
      case ('raiz', 'lirio'):
        _raizRizoma(canvas, l);
      case ('raiz', 'amapola'):
        _raizPivotante(canvas, l, geranio: false);
      case ('raiz', _):
        _raizPivotante(canvas, l, geranio: true);
      case ('nervios', 'tulipan'):
        _hojaParalela(
          canvas,
          l,
          ancho: .2,
          colores: const [0xFF5E9A6A, 0xFF8CC09A, 0xFF4A7F56],
        );
      case ('nervios', 'lirio'):
        _hojaParalela(
          canvas,
          l,
          ancho: .085,
          colores: const [0xFF3F7F65, 0xFF74AC94, 0xFF33694F],
          curva: .04,
        );
      case ('nervios', 'amapola'):
        _hojaRecortada(canvas, l);
      case ('nervios', _):
        _hojaRedonda(canvas, l);
      case ('flor', 'tulipan'):
        _fondoFlor(canvas);
        _florTulipan(canvas, l, const Offset(.5, .5), .4);
      case ('flor', 'lirio'):
        _fondoFlor(canvas);
        _florLirio(canvas, l, const Offset(.5, .5), .42);
      case ('flor', 'amapola'):
        _fondoFlor(canvas);
        _florAmapola(canvas, l, const Offset(.5, .5), .4);
      case ('flor', _):
        _fondoFlor(canvas);
        _florGeranio(canvas, l, const Offset(.5, .5), .38);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorMuestra old) =>
      old.ronda != ronda ||
      old.planta != planta ||
      old.oscuro != oscuro ||
      old.lupa != lupa;
}

void _fondoFlor(Canvas c) {
  c.drawCircle(
    const Offset(.5, .52),
    .44,
    Paint()..color = const Color(0x14000000),
  );
}

/// La tierra de las muestras de raíz, cortada para ver lo que hay debajo.
void _tierraMuestra(Canvas c) {
  const zona = Rect.fromLTWH(0, .34, 1, .66);
  c.drawRect(
    zona,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFDDBF90), Color(0xFFBF9663)],
      ).createShader(zona),
  );
  final rnd = math.Random(4);
  for (var i = 0; i < 26; i++) {
    final o = Offset(rnd.nextDouble(), .38 + rnd.nextDouble() * .6);
    final r = .006 + rnd.nextDouble() * .01;
    c.drawOval(
      Rect.fromCenter(center: o, width: r * 2.4, height: r * 1.7),
      Paint()..color = const Color(0x3D6B4E2C),
    );
  }
  c.drawLine(
    const Offset(0, .34),
    const Offset(1, .34),
    Paint()
      ..color = const Color(0xFF7A5A33)
      ..strokeWidth = .007,
  );
}

/// Raicilla clara con un borde oscuro, para que destaque sobre la tierra.
void _raizFina(Canvas c, Path camino, double grosor) {
  c.drawPath(
    camino,
    Paint()
      ..color = const Color(0xFF7A5A33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor * 2
      ..strokeCap = StrokeCap.round,
  );
  c.drawPath(
    camino,
    Paint()
      ..color = const Color(0xFFFFF6E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round,
  );
}

/// Tulipán: un bulbo con su túnica de papel y, debajo, un manojo de raíces
/// finas, todas iguales (raíz en cabellera).
void _raizBulbo(Canvas c, _Lapiz l) {
  _tierraMuestra(c);
  for (final (punta, curva) in [
    (const Offset(.3, .02), -.08),
    (const Offset(.72, .05), .08),
  ]) {
    final hoja = _hojaLanza(const Offset(.5, .3), punta, .07, curva: curva);
    _forma(
      c,
      l,
      hoja,
      l.g(const Rect.fromLTWH(.25, 0, .5, .3), const [0xFF8CC09A, 0xFF4A7F56]),
      0xFF2F5A3A,
      .006,
    );
  }
  for (var i = 0; i < 18; i++) {
    final t = i / 17 - .5;
    final x0 = .5 + t * .14;
    _raizFina(
      c,
      _suave([
        Offset(x0, .6),
        Offset(x0 + t * .2, .7),
        Offset(x0 + t * .38 + (i.isEven ? .015 : -.015), .82),
        Offset(x0 + t * .5, .95),
      ]),
      .008,
    );
  }
  final bulbo = Path()
    ..moveTo(.47, .25)
    ..cubicTo(.47, .32, .32, .37, .33, .48)
    ..cubicTo(.34, .57, .42, .61, .5, .61)
    ..cubicTo(.58, .61, .66, .57, .67, .48)
    ..cubicTo(.68, .37, .53, .32, .53, .25)
    ..close();
  _forma(
    c,
    l,
    bulbo,
    l.g(const Rect.fromLTWH(.33, .25, .34, .36), const [
      0xFFF3DCB8,
      0xFFD2A26E,
      0xFF8E5E34,
    ]),
    0xFF6B4423,
    .007,
  );
  c.save();
  c.clipPath(bulbo);
  final linea = l.t(0x667A4A22, .004);
  for (final k in [-.12, -.07, -.02, .03, .08, .13]) {
    c.drawPath(
      Path()
        ..moveTo(.5 + k * .1, .26)
        ..quadraticBezierTo(.5 + k * 1.6, .45, .5 + k * .9, .61),
      linea,
    );
  }
  c.drawOval(const Rect.fromLTWH(.37, .36, .08, .14), l.r(0x40FFFFFF));
  c.restore();
  // Túnica rota en la punta.
  c.drawPath(
    Path()
      ..moveTo(.46, .25)
      ..lineTo(.44, .2)
      ..lineTo(.48, .23)
      ..lineTo(.5, .18)
      ..lineTo(.52, .23)
      ..lineTo(.56, .2)
      ..lineTo(.54, .25)
      ..close(),
    l.r(0xFFB88A5A),
  );
  c.drawOval(const Rect.fromLTWH(.41, .595, .18, .03), l.r(0xFF7A5A33));
}

/// Lirio: un tallo grueso tumbado bajo tierra (rizoma) del que salen muchas
/// raíces finas y un abanico de hojas.
void _raizRizoma(Canvas c, _Lapiz l) {
  _tierraMuestra(c);
  for (var i = 0; i < 14; i++) {
    final x0 = .2 + i * .045;
    _raizFina(
      c,
      _suave([
        Offset(x0, .48),
        Offset(x0 + (i - 6.5) * .006, .62),
        Offset(x0 + (i - 6.5) * .014, .78),
        Offset(x0 + (i - 6.5) * .022, .94),
      ]),
      .008,
    );
  }
  for (final (dx, color, curva) in [
    (-.2, 0xFF3F7F65, -.06),
    (.2, 0xFF3F7F65, .06),
    (-.1, 0xFF4E8F74, -.03),
    (.1, 0xFF4E8F74, .03),
    (0.0, 0xFF5EA084, 0.0),
  ]) {
    final hoja = _hojaLanza(
      Offset(.62 + dx * .15, .38),
      Offset(.62 + dx, .02),
      .028,
      curva: curva,
    );
    _forma(c, l, hoja, l.r(color), 0xFF26503F, .005);
  }
  const eje = [
    Offset(.14, .45),
    Offset(.34, .43),
    Offset(.52, .46),
    Offset(.7, .41),
    Offset(.86, .43),
  ];
  _rama(c, l, eje, .1, .085, 0xFFC1925F, borde: 0xFF6B4423);
  for (final x in [.27, .42, .58, .74]) {
    c.drawPath(
      Path()
        ..moveTo(x, .4)
        ..quadraticBezierTo(x + .02, .44, x, .49),
      l.t(0xFF7A5230, .006),
    );
  }
  for (final x in [.33, .5, .66]) {
    c.drawCircle(Offset(x, .45), .01, l.r(0xFF8E6440));
  }
}

/// Amapola y geranio: una raíz principal más gruesa que baja recta, con
/// raíces laterales más finas (raíz pivotante).
void _raizPivotante(Canvas c, _Lapiz l, {required bool geranio}) {
  _tierraMuestra(c);
  final tallo = geranio ? 0xFF6B8E3A : 0xFF5E9E3A;
  _rama(
    c,
    l,
    const [Offset(.5, .36), Offset(.49, .2), Offset(.51, .03)],
    geranio ? .05 : .035,
    geranio ? .04 : .028,
    tallo,
  );
  if (geranio) {
    for (final (o, fin) in [
      (const Offset(.5, .22), const Offset(.27, .14)),
      (const Offset(.5, .14), const Offset(.74, .07)),
    ]) {
      _rama(
        c,
        l,
        [o, Offset.lerp(o, fin, .5)! - const Offset(0, .03), fin],
        .014,
        .01,
        tallo,
      );
      _hojaRedondaPequena(c, l, fin, .09);
    }
  } else {
    for (final (o, punta) in [
      (const Offset(.5, .3), const Offset(.22, .1)),
      (const Offset(.5, .26), const Offset(.8, .08)),
    ]) {
      final hoja = _hojaLobulada(o, punta, .07, lobulos: 4);
      _forma(c, l, hoja, l.r(0xFF5FA03D), 0xFF2F5A1C, .005);
    }
  }
  final raiz = geranio ? 0xFFDDBB88 : 0xFFF0DFB8;
  final laterales = [
    (.44, -1.0),
    (.5, 1.0),
    (.57, -1.0),
    (.64, 1.0),
    (.72, -1.0),
    (.8, 1.0),
  ];
  for (final (y, lado) in laterales) {
    final o = Offset(.5, y);
    _rama(
      c,
      l,
      [o, o + Offset(lado * .12, .03), o + Offset(lado * .24, .1)],
      .025,
      .004,
      raiz,
      borde: 0xFF7A5A33,
      brillo: false,
    );
  }
  _rama(
    c,
    l,
    const [
      Offset(.5, .34),
      Offset(.52, .55),
      Offset(.48, .76),
      Offset(.5, .97),
    ],
    geranio ? .1 : .08,
    .012,
    raiz,
    borde: 0xFF7A5A33,
  );
}

/// Hoja de nervios paralelos (tulipán, lirio): los nervios van de la base a la
/// punta sin cruzarse.
void _hojaParalela(
  Canvas c,
  _Lapiz l, {
  required double ancho,
  required List<int> colores,
  double curva = 0,
}) {
  const base = Offset(.5, .97);
  const punta = Offset(.5, .03);
  final hoja = _hojaLanza(base, punta, ancho * 1.25, curva: curva, hombro: .3);
  _forma(
    c,
    l,
    hoja,
    l.g(Rect.fromLTWH(.5 - ancho, 0, ancho * 2, 1), colores),
    _tono(colores.last, .4),
    .006,
  );
  c.save();
  c.clipPath(hoja);
  final nervio = l.t(0x88E4F2E0, .005);
  for (var i = -5; i <= 5; i++) {
    final x = .5 + i * ancho * .2;
    c.drawPath(
      Path()
        ..moveTo(.5 + i * ancho * .05, .97)
        ..quadraticBezierTo(x + curva * -1.2 + i * ancho * .05, .5, .5, .04),
      nervio,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(.5, .97)
      ..quadraticBezierTo(.5 - curva * 1.2, .5, .5, .04),
    l.t(0xAAF0FAEC, .008),
  );
  c.restore();
}

/// Hoja de la amapola: recortada, con nervios en red.
void _hojaRecortada(Canvas c, _Lapiz l) {
  const base = Offset(.5, .98);
  const punta = Offset(.5, .03);
  final nervios = <(Offset, Offset)>[];
  final hoja = _hojaLobulada(base, punta, .34, nervios: nervios);
  _forma(
    c,
    l,
    hoja,
    l.g(const Rect.fromLTWH(.15, 0, .7, 1), const [
      0xFF4F8E33,
      0xFF7DBA55,
      0xFF4F8E33,
    ]),
    0xFF2F5A1C,
    .007,
  );
  c.save();
  c.clipPath(hoja);
  c.drawLine(base, punta, l.t(0xFFDCEFC8, .012));
  final medio = l.t(0xCCDCEFC8, .006);
  final fino = l.t(0x77DCEFC8, .003);
  for (final (desde, hasta) in nervios) {
    c.drawLine(desde, hasta, medio);
    // Nervios más finos que se ramifican y se unen: una red.
    for (final t in [.35, .65]) {
      final p = Offset.lerp(desde, hasta, t)!;
      final d = hasta - desde;
      final n = Offset(-d.dy, d.dx) * .35;
      c.drawLine(p, p + n + d * .15, fino);
      c.drawLine(p, p - n + d * .15, fino);
      c.drawLine(p + n + d * .15, p + d * .45, fino);
    }
  }
  c.restore();
}

/// Contorno de una hoja de geranio: redonda, con lóbulos suaves y el seno
/// donde se une el rabito.
Path _contornoGeranio(Offset centro, double radio) {
  final pts = <Offset>[];
  for (var i = 0; i < 120; i++) {
    final phi = i / 120 * math.pi * 2;
    final desdeAbajo = (phi - math.pi / 2).abs() < math.pi
        ? (phi - math.pi / 2).abs()
        : math.pi * 2 - (phi - math.pi / 2).abs();
    final seno = 1 - .45 * math.exp(-desdeAbajo * desdeAbajo / .03);
    final r =
        radio *
        (.93 + .07 * math.cos(phi * 7)) *
        (1 + .015 * math.cos(phi * 35)) *
        seno;
    pts.add(centro + Offset(math.cos(phi), math.sin(phi)) * r);
  }
  final p = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final q in pts.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

void _hojaRedondaPequena(Canvas c, _Lapiz l, Offset o, double r) {
  final hoja = _contornoGeranio(o, r);
  _forma(c, l, hoja, l.r(0xFF5E9E3A), 0xFF2F5A1C, .004);
  if (!l.esFantasma) {
    c.drawCircle(o, r * .55, l.t(0x553F2A14, r * .18));
  }
}

/// Hoja del geranio: redonda, con su anillo oscuro y nervios en red que
/// salen del rabito como los dedos de una mano.
void _hojaRedonda(Canvas c, _Lapiz l) {
  const centro = Offset(.5, .45);
  _rama(
    c,
    l,
    const [Offset(.5, .99), Offset(.5, .9), Offset(.5, .8)],
    .035,
    .028,
    0xFF6B9A3A,
  );
  final hoja = _contornoGeranio(centro, .4);
  _forma(
    c,
    l,
    hoja,
    l.g(
      const Rect.fromLTWH(.1, .05, .8, .8),
      const [0xFF7DB84E, 0xFF5E9E3A, 0xFF3F7A26],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
    0xFF2F5A1C,
    .007,
  );
  c.save();
  c.clipPath(hoja);
  // El anillo oscuro de los geranios, que no llega al rabito.
  c.drawArc(
    Rect.fromCircle(center: centro, radius: .23),
    math.pi * .72,
    math.pi * 1.56,
    false,
    l.t(0x66503A1A, .07),
  );
  const origen = Offset(.5, .78);
  final nervio = l.t(0xDDE4F4D2, .009);
  final medio = l.t(0x99E4F4D2, .005);
  final fino = l.t(0x55E4F4D2, .003);
  for (var i = 0; i < 7; i++) {
    final ang = -math.pi / 2 + (i - 3) * .5;
    final hasta = centro + Offset(math.cos(ang), math.sin(ang)) * .36;
    c.drawLine(origen, hasta, nervio);
    for (final t in [.4, .6, .8]) {
      final p = Offset.lerp(origen, hasta, t)!;
      for (final g in [-.7, .7]) {
        final rama = p + Offset(math.cos(ang + g), math.sin(ang + g)) * .08;
        c.drawLine(p, rama, medio);
        c.drawLine(
          rama,
          rama + Offset(math.cos(ang - g * .6), math.sin(ang - g * .6)) * .04,
          fino,
        );
      }
    }
  }
  c.restore();
}

/// Tulipán visto desde arriba: tres pétalos fuera y tres dentro (de tres en
/// tres), con la mancha oscura del centro, seis estambres y el estigma.
void _florTulipan(Canvas c, _Lapiz l, Offset o, double r) {
  for (var i = 0; i < 3; i++) {
    _petalo(
      c,
      l,
      o,
      -math.pi / 2 + i * math.pi * 2 / 3,
      r,
      r * .5,
      const [0xFF881337, 0xFFE11D48, 0xFFFB7185],
      agudo: true,
      base: .3,
    );
  }
  for (var i = 0; i < 3; i++) {
    _petalo(
      c,
      l,
      o,
      math.pi / 2 + i * math.pi * 2 / 3,
      r * .8,
      r * .44,
      const [0xFF9F1239, 0xFFF43F5E, 0xFFFDA4AF],
      agudo: true,
      base: .3,
    );
  }
  for (var i = 0; i < 6; i++) {
    final ang = -math.pi / 2 + i * math.pi / 3;
    c.drawOval(
      Rect.fromCenter(
        center: o + Offset(math.cos(ang), math.sin(ang)) * r * .14,
        width: r * .2,
        height: r * .2,
      ),
      l.r(0xFF1E1B4B),
    );
  }
  c.drawCircle(o, r * .16, l.r(0xFF1E1B4B));
  c.drawCircle(o, r * .16, l.t(0xFFFACC15, r * .03));
  for (var i = 0; i < 6; i++) {
    final ang = -math.pi / 2 + i * math.pi / 3 + math.pi / 6;
    final dir = Offset(math.cos(ang), math.sin(ang));
    c.drawLine(o + dir * r * .05, o + dir * r * .2, l.t(0xFF312E81, r * .02));
    c.drawOval(
      Rect.fromCenter(
        center: o + dir * r * .22,
        width: r * .07,
        height: r * .07,
      ),
      l.r(0xFF3B3563),
    );
  }
  for (var i = 0; i < 3; i++) {
    final ang = -math.pi / 2 + i * math.pi * 2 / 3;
    c.drawCircle(
      o + Offset(math.cos(ang), math.sin(ang)) * r * .045,
      r * .05,
      l.r(0xFFD9E77A),
    );
  }
}

/// Lirio visto desde arriba: tres pétalos anchos que caen, con su mancha
/// amarilla, tres estrechos que suben entre ellos y tres brazos del estilo
/// encima (todo de tres en tres).
void _florLirio(Canvas c, _Lapiz l, Offset o, double r) {
  for (var i = 0; i < 3; i++) {
    final ang = -math.pi / 2 + math.pi / 3 + i * math.pi * 2 / 3;
    _petalo(c, l, o, ang, r * .78, r * .3, const [
      0xFF5B21B6,
      0xFF8B5CF6,
      0xFFC4B5FD,
    ], base: .25);
  }
  for (var i = 0; i < 3; i++) {
    final ang = -math.pi / 2 + i * math.pi * 2 / 3;
    final dir = Offset(math.cos(ang), math.sin(ang));
    _petalo(c, l, o, ang, r, r * .46, const [
      0xFF3B0764,
      0xFF6D28D9,
      0xFF8B5CF6,
    ], base: .25);
    if (l.esFantasma) continue;
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ang);
    c.drawOval(
      Rect.fromLTWH(r * .16, -r * .07, r * .42, r * .14),
      l.r(0xFFFDF4D6),
    );
    c.drawOval(
      Rect.fromLTWH(r * .2, -r * .04, r * .3, r * .08),
      l.r(0xFFFACC15),
    );
    for (final k in [-.18, -.09, .09, .18]) {
      c.drawLine(
        Offset(r * .2, r * k * .5),
        Offset(r * .72, r * k * 1.5),
        l.t(0xAA3B0764, r * .012),
      );
    }
    c.restore();
    _petalo(c, l, o + dir * r * .02, ang, r * .5, r * .12, const [
      0xFFC4B5FD,
      0xFFDDD6FE,
      0xFFEDE9FE,
    ], base: .3);
  }
  c.drawCircle(o, r * .07, l.r(0xFFEDE9FE));
}

/// Geranio visto desde arriba: cinco pétalos, los dos de arriba con rayas
/// oscuras.
void _florGeranio(Canvas c, _Lapiz l, Offset o, double r) {
  for (final (ang, largo, ancho, rayas) in [
    (math.pi / 2 - 1.15, .92, .5, false),
    (math.pi / 2 + 1.15, .92, .5, false),
    (math.pi / 2, .95, .52, false),
    (-math.pi / 2 - .62, .85, .44, true),
    (-math.pi / 2 + .62, .85, .44, true),
  ]) {
    _petalo(
      c,
      l,
      o,
      ang,
      r * largo,
      r * ancho,
      const [0xFF9D174D, 0xFFEC4899, 0xFFF9A8D4],
      nervio: rayas ? 0xAA831843 : 0x44FFFFFF,
      base: .2,
    );
  }
  c.drawCircle(o, r * .12, l.r(0xFFFDF2F8));
  for (var i = 0; i < 7; i++) {
    final ang = -math.pi / 2 + (i - 3) * .35;
    final dir = Offset(math.cos(ang), math.sin(ang));
    c.drawLine(o, o + dir * r * .2, l.t(0xFFF9A8D4, r * .018));
    c.drawCircle(o + dir * r * .21, r * .03, l.r(0xFFB45309));
  }
}

/// Emblema de un grupo de Medio: el rasgo dibujado de forma sencilla.
class PintorEmblema extends CustomPainter {
  const PintorEmblema(this.grupo, {required this.color});

  final String grupo;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado);
    final trazo = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fino = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .03
      ..strokeCap = StrokeCap.round;
    final relleno = Paint()..color = color.withValues(alpha: .18);
    switch (grupo) {
      case 'pivotante':
        canvas.drawLine(const Offset(.2, .14), const Offset(.8, .14), fino);
        final raiz = _cinta(
          const [Offset(.5, .14), Offset(.52, .5), Offset(.5, .9)],
          .14,
          .02,
        );
        canvas.drawPath(raiz, Paint()..color = color);
        for (final (y, lado) in [(.34, -1), (.46, 1), (.58, -1), (.7, 1)]) {
          canvas.drawPath(
            Path()
              ..moveTo(.5, y)
              ..quadraticBezierTo(
                .5 + lado * .12,
                y + .02,
                .5 + lado * .22,
                y + .1,
              ),
            fino,
          );
        }
      case 'cabellera':
        canvas.drawLine(const Offset(.2, .14), const Offset(.8, .14), fino);
        canvas.drawOval(
          const Rect.fromLTWH(.4, .12, .2, .08),
          Paint()..color = color,
        );
        for (var i = 0; i < 7; i++) {
          final x = .36 + i * .047;
          canvas.drawPath(
            Path()
              ..moveTo(.5, .18)
              ..quadraticBezierTo(x, .4, .5 + (x - .5) * 2.6, .86),
            fino,
          );
        }
      case 'paralelos':
        final hoja = _hojaLanza(
          const Offset(.5, .94),
          const Offset(.5, .06),
          .2,
        );
        canvas.drawPath(hoja, relleno);
        canvas.drawPath(hoja, trazo);
        for (final d in [-.08, 0.0, .08]) {
          canvas.drawPath(
            Path()
              ..moveTo(.5 + d, .9)
              ..quadraticBezierTo(.5 + d * 1.2, .5, .5, .1),
            fino,
          );
        }
      case 'red':
        final hoja = Path()..addOval(const Rect.fromLTWH(.2, .08, .6, .8));
        canvas.drawPath(hoja, relleno);
        canvas.drawPath(hoja, trazo);
        canvas.drawLine(const Offset(.5, .86), const Offset(.5, .12), fino);
        for (final y in [.3, .48, .66]) {
          for (final lado in [-1.0, 1.0]) {
            final desde = Offset(.5, y + .08);
            final hasta = Offset(.5 + lado * .22, y - .04);
            canvas.drawLine(desde, hasta, fino);
            final medio = Offset.lerp(desde, hasta, .6)!;
            canvas.drawLine(medio, medio + Offset(lado * .02, -.08), fino);
          }
        }
      case 'tres':
      case 'cinco':
        final n = grupo == 'tres' ? 3 : 5;
        for (var i = 0; i < n; i++) {
          final ang = -math.pi / 2 + i * math.pi * 2 / n;
          canvas.save();
          canvas.translate(.5, .5);
          canvas.rotate(ang - math.pi / 2);
          final petalo = Path()
            ..moveTo(0, .05)
            ..cubicTo(.16, .12, .14, .4, 0, .4)
            ..cubicTo(-.14, .4, -.16, .12, 0, .05)
            ..close();
          canvas.drawPath(petalo, relleno);
          canvas.drawPath(petalo, trazo);
          canvas.restore();
        }
        canvas.drawCircle(const Offset(.5, .5), .06, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorEmblema old) =>
      old.grupo != grupo || old.color != color;
}

// ── Difícil: el campo, la prensa y el pliego ───────────────────────────

/// Una planta del campo: varias matas si abundan, una sola si no, y el
/// cartel si está protegida.
class PintorCampo extends CustomPainter {
  const PintorCampo({
    required this.planta,
    required this.oscuro,
    this.cortada = false,
  });

  final String planta;
  final bool oscuro;

  /// Ya se ha cortado una ramita.
  final bool cortada;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = math.min(w, h);
    _paisaje(canvas, size);
    final matas = switch (planta) {
      'tomillo' || 'romero' => [
        (.36, .64, .62),
        (.68, .62, .6),
        (.18, .76, .85),
        (.82, .78, .88),
        (.5, .84, 1.0),
      ],
      _ => [(.42, .84, 1.1)],
    };
    for (final (x, y, s) in matas) {
      final base = Offset(w * x, h * y);
      // Sombra en el suelo.
      canvas.drawOval(
        Rect.fromCenter(center: base, width: u * .3 * s, height: u * .05 * s),
        Paint()..color = const Color(0x2A1F2A10),
      );
      switch (planta) {
        case 'tomillo':
          _mataTomillo(canvas, base, u * .16 * s);
        case 'romero':
          _mataRomero(canvas, base, u * .24 * s);
        case 'orquidea':
          _orquidea(canvas, base, u * .5 * s);
        default:
          _lavanda(canvas, base, u * .42 * s);
      }
    }
    if (planta == 'orquidea') {
      _cartelProtegida(canvas, Offset(w * .8, h * .88), u);
    }
    if (cortada) _cesta(canvas, Offset(w * .06, h * .1), u, planta);
  }

  void _paisaje(Canvas c, Size size) {
    final w = size.width;
    final h = size.height;
    final cielo = Rect.fromLTWH(0, 0, w, h * .55);
    c.drawRect(
      cielo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF16263A), Color(0xFF2C4256)]
              : const [Color(0xFFBFE3FA), Color(0xFFEAF6FD)],
        ).createShader(cielo),
    );
    final nube = Paint()
      ..color = Colors.white.withValues(alpha: oscuro ? .15 : .85);
    for (final (x, y, r) in [(.72, .12, .05), (.3, .2, .035)]) {
      final o = Offset(w * x, h * y);
      final s = math.min(w, h) * r;
      c.drawCircle(o, s, nube);
      c.drawCircle(o + Offset(s, s * .3), s * .8, nube);
      c.drawCircle(o - Offset(s, -s * .35), s * .7, nube);
    }
    // Montes lejanos y cercanos.
    for (final (y, color, fase) in [
      (.46, oscuro ? 0xFF2F4A3A : 0xFFB5D3B0, 0.0),
      (.54, oscuro ? 0xFF35502E : 0xFFA4C98A, 1.7),
    ]) {
      final p = Path()..moveTo(0, h);
      for (var i = 0; i <= 20; i++) {
        final x = w * i / 20;
        p.lineTo(
          x,
          h * y -
              math.sin(i / 20 * math.pi * 2 + fase) * h * .04 -
              math.sin(i / 7 + fase) * h * .02,
        );
      }
      p
        ..lineTo(w, h)
        ..close();
      c.drawPath(p, Paint()..color = Color(color));
    }
    final prado = Rect.fromLTWH(0, h * .58, w, h * .42);
    c.drawRect(
      prado,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF3A4A2A), Color(0xFF2A3620)]
              : const [Color(0xFFC6DE98), Color(0xFFA8C977)],
        ).createShader(prado),
    );
    final hierba = Paint()
      ..color = oscuro ? const Color(0xFF4F6A3A) : const Color(0xFF86AD58)
      ..strokeWidth = math.max(1, w * .004)
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(planta.length);
    for (var i = 0; i < 40; i++) {
      final o = Offset(rnd.nextDouble() * w, h * (.6 + rnd.nextDouble() * .4));
      final l = h * (.015 + rnd.nextDouble() * .02);
      c.drawLine(o, o + Offset(-l * .3, -l), hierba);
      c.drawLine(o, o + Offset(l * .3, -l), hierba);
    }
  }

  void _mataTomillo(Canvas c, Offset base, double r) {
    // Tallitos de madera abajo.
    final madera = Paint()
      ..color = const Color(0xFF7A5E44)
      ..strokeWidth = r * .05
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      c.drawLine(base, base + Offset((i - 3) * r * .2, -r * .4), madera);
    }
    // Cojín de hojitas grises y verdes.
    final cojin = Rect.fromCenter(
      center: base.translate(0, -r * .55),
      width: r * 2.1,
      height: r * 1.1,
    );
    final forma = Path()
      ..moveTo(cojin.left, base.dy - r * .2)
      ..cubicTo(
        cojin.left,
        cojin.top - r * .1,
        cojin.right,
        cojin.top - r * .1,
        cojin.right,
        base.dy - r * .2,
      )
      ..quadraticBezierTo(
        base.dx,
        base.dy - r * .05,
        cojin.left,
        base.dy - r * .2,
      )
      ..close();
    c.drawPath(
      forma,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9DB287), Color(0xFF5E7552)],
        ).createShader(cojin),
    );
    c.drawPath(
      forma,
      Paint()
        ..color = const Color(0xFF465A3C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .04,
    );
    final rnd = math.Random(base.dx.round());
    c.save();
    c.clipPath(forma);
    for (var i = 0; i < 70; i++) {
      final p = Offset(
        cojin.left + rnd.nextDouble() * cojin.width,
        cojin.top + rnd.nextDouble() * cojin.height,
      );
      c.drawOval(
        Rect.fromCenter(center: p, width: r * .1, height: r * .06),
        Paint()..color = Color(i.isEven ? 0xFFB7C9A0 : 0xFF6B845C),
      );
    }
    c.restore();
    // Flores en racimitos encima.
    for (var i = 0; i < 9; i++) {
      final ang = math.pi + (i + .5) / 9 * math.pi;
      final p = Offset(
        base.dx + math.cos(ang) * r * .85,
        base.dy - r * .55 + math.sin(ang) * r * .5,
      );
      for (var k = 0; k < 3; k++) {
        c.drawCircle(
          p + Offset((k - 1) * r * .07, (k == 1 ? -r * .06 : 0)),
          r * .065,
          Paint()..color = Color(k == 1 ? 0xFFF5D0FE : 0xFFE9A8F2),
        );
      }
    }
  }

  void _mataRomero(Canvas c, Offset base, double r) {
    final rnd = math.Random(base.dy.round());
    for (var i = 0; i < 11; i++) {
      final t = i / 10 - .5;
      final punta =
          base +
          Offset(
            t * r * 1.3 + (rnd.nextDouble() - .5) * r * .15,
            -r * (1.05 - t.abs() * .45),
          );
      final medio = Offset.lerp(base, punta, .5)! + Offset(t * r * .15, 0);
      final s = _muestrear([base, medio, punta], pasos: 6);
      c.drawPath(
        _cinta([base, medio, punta], r * .05, r * .015),
        Paint()..color = const Color(0xFF7A6248),
      );
      for (var k = 3; k < s.length; k++) {
        final d = s[k] - s[k - 1];
        final dir = d / math.max(1e-6, d.distance);
        for (final lado in [-1.0, 1.0]) {
          final n = Offset(-dir.dy, dir.dx) * lado;
          final fin = s[k] + (n * .8 + dir * .6) * r * .14;
          c.drawLine(
            s[k],
            fin,
            Paint()
              ..color = Color(lado < 0 ? 0xFF2F5A3E : 0xFF4A7A5A)
              ..strokeWidth = r * .035
              ..strokeCap = StrokeCap.round,
          );
        }
        if (k > s.length * .6 && k.isEven) {
          _florecilla(
            c,
            s[k] + Offset(r * .06, 0),
            r * .05,
            const Color(0xFFA5B4FC),
          );
        }
      }
    }
  }

  void _orquidea(Canvas c, Offset base, double r) {
    // Roseta de hojas anchas con manchas.
    for (final (lado, largo) in [
      (-1.0, .42),
      (1.0, .4),
      (-1.0, .3),
      (1.0, .28),
    ]) {
      final hoja = _hojaLanza(
        base,
        base + Offset(lado * r * largo, -r * .14 * (largo * 3)),
        r * .07,
        curva: -lado * .08,
      );
      c.drawPath(hoja, Paint()..color = const Color(0xFF4F8C4A));
      c.drawPath(
        hoja,
        Paint()
          ..color = const Color(0xFF2F5A2E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .01,
      );
      for (var k = 1; k <= 3; k++) {
        c.drawOval(
          Rect.fromCenter(
            center: base + Offset(lado * r * largo * k / 4.5, -r * .05 * k),
            width: r * .035,
            height: r * .02,
          ),
          Paint()..color = const Color(0x995B2142),
        );
      }
    }
    final cima = base.translate(r * .03, -r);
    c.drawPath(
      _cinta(
        [base, Offset.lerp(base, cima, .5)! + Offset(-r * .03, 0), cima],
        r * .035,
        r * .015,
      ),
      Paint()..color = const Color(0xFF5E8F3A),
    );
    // Flores de abajo arriba, cada vez más pequeñas, y capullos en la punta.
    for (var i = 0; i < 8; i++) {
      final t = .45 + i * .065;
      final p =
          Offset.lerp(base, cima, t)! +
          Offset(i.isEven ? r * .05 : -r * .05, 0);
      final s = r * (.1 - i * .008);
      if (i >= 6) {
        c.drawOval(
          Rect.fromCenter(center: p, width: s * .6, height: s),
          Paint()..color = const Color(0xFFC026D3),
        );
        continue;
      }
      final lado = i.isEven ? 1.0 : -1.0;
      // Tres sépalos y el labelo grande con manchas.
      for (final ang in [
        -math.pi / 2,
        -math.pi / 2 - 1.2,
        -math.pi / 2 + 1.2,
      ]) {
        c.drawPath(
          _hojaLanza(
            p,
            p + Offset(math.cos(ang), math.sin(ang)) * s * .8,
            s * .2,
          ),
          Paint()..color = const Color(0xFFD946EF),
        );
      }
      final labelo = Rect.fromCenter(
        center: p + Offset(lado * s * .1, s * .45),
        width: s * .75,
        height: s * .8,
      );
      c.drawOval(labelo, Paint()..color = const Color(0xFFF0ABFC));
      c.drawOval(
        labelo,
        Paint()
          ..color = const Color(0xFFA21CAF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .05,
      );
      for (final d in [-.15, .15]) {
        c.drawCircle(
          labelo.center + Offset(d * s, 0),
          s * .06,
          Paint()..color = const Color(0xFF86198F),
        );
      }
    }
  }

  void _lavanda(Canvas c, Offset base, double r) {
    // Mata de hojas estrechas y grises.
    for (var i = 0; i < 16; i++) {
      final ang = -math.pi / 2 + (i - 7.5) * .16;
      final fin = base + Offset(math.cos(ang), math.sin(ang)) * r * .32;
      c.drawPath(
        _hojaLanza(base, fin, r * .025),
        Paint()..color = Color(i.isEven ? 0xFF8FA182 : 0xFF6E8466),
      );
    }
    // Varas largas con la espiga morada de flores en pisos.
    for (var i = 0; i < 9; i++) {
      final ang = -math.pi / 2 + (i - 4) * .12;
      final punta =
          base +
          Offset(math.cos(ang), math.sin(ang)) *
              r *
              (.9 + (i.isEven ? .08 : 0));
      c.drawLine(
        base.translate(0, -r * .15),
        punta,
        Paint()
          ..color = const Color(0xFF7D9466)
          ..strokeWidth = r * .018
          ..strokeCap = StrokeCap.round,
      );
      final dir = (base - punta) / (base - punta).distance;
      for (var k = 0; k < 6; k++) {
        final p = punta + dir * (r * .035 * k);
        final ancho = r * (.04 + k * .006);
        c.drawOval(
          Rect.fromCenter(center: p, width: ancho, height: ancho * .8),
          Paint()..color = Color(k.isEven ? 0xFF7C3AED : 0xFF8B5CF6),
        );
        c.drawCircle(
          p - Offset(ancho * .15, ancho * .15),
          ancho * .12,
          Paint()..color = const Color(0x66FFFFFF),
        );
      }
    }
  }

  void _cartelProtegida(Canvas c, Offset pie, double u) {
    final madera = Paint()..color = const Color(0xFF8B5A2B);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pie.dx - u * .015, pie.dy - u * .36, u * .03, u * .36),
        Radius.circular(u * .01),
      ),
      madera,
    );
    final tabla = Rect.fromCenter(
      center: pie.translate(0, -u * .38),
      width: u * .26,
      height: u * .22,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        tabla.shift(Offset(u * .008, u * .01)),
        Radius.circular(u * .03),
      ),
      Paint()..color = const Color(0x33000000),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(tabla, Radius.circular(u * .03)),
      Paint()..color = Colors.white,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(tabla, Radius.circular(u * .03)),
      Paint()
        ..color = const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .01,
    );
    final o = tabla.center;
    _florecilla(c, o, u * .04, const Color(0xFFC026D3));
    c.drawLine(
      o.translate(0, u * .02),
      o.translate(0, u * .07),
      Paint()
        ..color = const Color(0xFF5E8F3A)
        ..strokeWidth = u * .012,
    );
    c.drawCircle(
      o,
      u * .085,
      Paint()
        ..color = const Color(0xFFDC2626)
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .022,
    );
    c.drawLine(
      o + Offset(-u * .06, -u * .06),
      o + Offset(u * .06, u * .06),
      Paint()
        ..color = const Color(0xFFDC2626)
        ..strokeWidth = u * .022,
    );
  }

  /// La cesta con la ramita que se ha recogido.
  void _cesta(Canvas c, Offset arriba, double u, String planta) {
    final cesta = Rect.fromLTWH(
      arriba.dx,
      arriba.dy + u * .12,
      u * .3,
      u * .17,
    );
    final mimbre = Paint()
      ..color = const Color(0xFF92400E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * .02
      ..strokeCap = StrokeCap.round;
    c.drawArc(
      Rect.fromLTWH(
        cesta.left + u * .04,
        cesta.top - u * .12,
        cesta.width - u * .08,
        u * .24,
      ),
      math.pi,
      math.pi,
      false,
      mimbre,
    );
    // La ramita asoma.
    final ramita = Offset(cesta.center.dx + u * .03, cesta.top);
    final punta = ramita.translate(u * .05, -u * .12);
    c.drawLine(
      ramita,
      punta,
      Paint()
        ..color = const Color(0xFF6B5A44)
        ..strokeWidth = u * .012
        ..strokeCap = StrokeCap.round,
    );
    for (var k = 1; k <= 3; k++) {
      final p = Offset.lerp(ramita, punta, k / 4)!;
      for (final d in [-1.0, 1.0]) {
        c.drawOval(
          Rect.fromCenter(
            center: p + Offset(d * u * .018, 0),
            width: u * .026,
            height: u * .014,
          ),
          Paint()..color = const Color(0xFF6E9A5A),
        );
      }
    }
    _florecilla(
      c,
      punta,
      u * .028,
      planta == 'tomillo' ? const Color(0xFFF0ABFC) : const Color(0xFFA5B4FC),
    );
    final cuerpo = Path()
      ..moveTo(cesta.left, cesta.top)
      ..lineTo(cesta.right, cesta.top)
      ..lineTo(cesta.right - u * .035, cesta.bottom)
      ..lineTo(cesta.left + u * .035, cesta.bottom)
      ..close();
    c.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE59A3A), Color(0xFFB86A1C)],
        ).createShader(cesta),
    );
    c.save();
    c.clipPath(cuerpo);
    final trenza = Paint()..color = const Color(0xFF9A5512);
    for (var fila = 0; fila < 4; fila++) {
      final y = cesta.top + cesta.height * fila / 4;
      for (var col = 0; col < 8; col++) {
        final x =
            cesta.left +
            cesta.width * col / 8 +
            (fila.isEven ? 0 : cesta.width / 16);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              x + u * .004,
              y + u * .006,
              cesta.width / 8 - u * .008,
              cesta.height / 4 - u * .012,
            ),
            Radius.circular(u * .01),
          ),
          Paint()..color = const Color(0x33FFFFFF),
        );
      }
      c.drawLine(
        Offset(cesta.left, y),
        Offset(cesta.right, y),
        trenza..strokeWidth = u * .006,
      );
    }
    c.restore();
    c.drawPath(
      cuerpo,
      Paint()
        ..color = const Color(0xFF7C3A0A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .008,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cesta.left - u * .008,
          cesta.top - u * .012,
          cesta.width + u * .016,
          u * .024,
        ),
        Radius.circular(u * .012),
      ),
      Paint()..color = const Color(0xFFA0560F),
    );
  }

  @override
  bool shouldRepaint(PintorCampo old) =>
      old.planta != planta || old.oscuro != oscuro || old.cortada != cortada;
}

void _florecilla(Canvas c, Offset p, double r, Color color) {
  for (var i = 0; i < 5; i++) {
    final ang = i * math.pi * 2 / 5 - math.pi / 2;
    c.drawCircle(
      p + Offset(math.cos(ang), math.sin(ang)) * r * .6,
      r * .5,
      Paint()..color = color,
    );
  }
  c.drawCircle(p, r * .32, Paint()..color = const Color(0xFFFDE047));
}

/// Ramita de tomillo, fresca o seca y aplastada.
void _ramitaTomillo(Canvas c, Rect caja, {bool seca = false}) {
  final tallo = seca ? 0xFF8A7458 : 0xFF6B5240;
  final hoja = seca ? 0xFF94A47E : 0xFF6E9A5A;
  final hojaClara = seca ? 0xFFADBA98 : 0xFF8DB878;
  final flor = seca ? 0xFFC9A6C9 : 0xFFE879F9;
  final florClara = seca ? 0xFFDCC4DC : 0xFFF5D0FE;
  Offset p(double x, double y) =>
      Offset(caja.left + caja.width * x, caja.top + caja.height * y);
  final g = caja.width * .03;
  const l = _Lapiz();
  final ramas = [
    [p(.5, .98), p(.48, .6), p(.52, .3), p(.5, .06)],
    [p(.49, .66), p(.36, .45), p(.24, .26)],
    [p(.51, .52), p(.64, .36), p(.78, .2)],
    [p(.5, .82), p(.34, .7), p(.18, .58)],
    [p(.5, .78), p(.66, .66), p(.83, .55)],
  ];
  for (final (i, r) in ramas.indexed) {
    _rama(c, l, r, i == 0 ? g * 1.3 : g * .8, g * .35, tallo, brillo: false);
  }
  // Hojitas de dos en dos a lo largo de cada rama.
  for (final r in ramas) {
    final s = _muestrear(r, pasos: 5);
    for (var k = 2; k < s.length - 2; k += 2) {
      final d = s[k + 1] - s[k];
      final dir = d / math.max(1e-6, d.distance);
      for (final lado in [-1.0, 1.0]) {
        final n = Offset(-dir.dy, dir.dx) * lado;
        final hojita = _hojaLanza(
          s[k],
          s[k] + (n + dir * .5) * caja.width * .085,
          caja.width * .025,
        );
        c.drawPath(hojita, Paint()..color = Color(lado < 0 ? hoja : hojaClara));
        c.drawPath(
          hojita,
          Paint()
            ..color = Color(_tono(hoja, .4))
            ..style = PaintingStyle.stroke
            ..strokeWidth = caja.width * .005,
        );
      }
    }
  }
  // Cabezuelas de flores en la punta de cada rama.
  for (final r in ramas.take(3)) {
    final o = r.last;
    for (var k = 0; k < 9; k++) {
      final ang = k * 2.39996;
      final d = caja.width * .035 * math.sqrt(k / 9);
      c.drawCircle(
        o + Offset(math.cos(ang), math.sin(ang)) * d,
        caja.width * .024,
        Paint()..color = Color(k.isEven ? flor : florClara),
      );
    }
  }
}

/// La prensa en cada momento: 0, la ramita en la mesa; 1, extendida en el
/// periódico; 2, apretada en la prensa; 3, cambiando el papel; 4, pegada en
/// la cartulina.
class PintorPrensa extends CustomPainter {
  const PintorPrensa({required this.etapa, required this.oscuro});

  final int etapa;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = math.min(w, h);
    _mesa(canvas, size);
    final hoja = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: u * .62,
      height: u * .82,
    );
    switch (etapa) {
      case 0:
        _periodico(canvas, hoja.shift(Offset(u * .2, u * .03)), u);
        _ramitaTomillo(
          canvas,
          Rect.fromCenter(
            center: hoja.center.translate(-u * .22, 0),
            width: u * .36,
            height: u * .56,
          ),
        );
        _tijeras(canvas, Offset(w * .5 - u * .5, h * .82), u);
      case 1:
        _periodico(canvas, hoja, u);
        _ramitaTomillo(canvas, hoja.deflate(u * .08));
      case 2:
      case 3:
        _prensaCerrada(canvas, hoja, u);
        if (etapa == 3) {
          // Papel húmedo fuera y días que pasan.
          final humedo = Rect.fromLTWH(w * .03, h * .58, u * .32, u * .24);
          _periodico(canvas, humedo, u, humedo: true);
          for (final (x, y) in [(.1, .56), (.17, .52), (.24, .57)]) {
            final o = Offset(
              humedo.left + u * x * 1.2,
              humedo.top - u * .02 + u * (y - .55),
            );
            final gota = Path()
              ..moveTo(o.dx, o.dy - u * .05)
              ..quadraticBezierTo(o.dx + u * .03, o.dy, o.dx, o.dy + u * .018)
              ..quadraticBezierTo(o.dx - u * .03, o.dy, o.dx, o.dy - u * .05);
            canvas.drawPath(gota, Paint()..color = const Color(0xFF38BDF8));
            canvas.drawCircle(
              o.translate(-u * .008, -u * .005),
              u * .006,
              Paint()..color = Colors.white.withValues(alpha: .8),
            );
          }
          _calendario(canvas, Offset(w - u * .2, h * .24), u * .24);
        }
      default:
        _cartulina(canvas, hoja, u);
    }
  }

  void _mesa(Canvas c, Size size) {
    final w = size.width;
    final h = size.height;
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: oscuro
              ? const [Color(0xFF45372A), Color(0xFF2F251B)]
              : const [Color(0xFFEBD5B2), Color(0xFFD9BC92)],
        ).createShader(Offset.zero & size),
    );
    final veta = Paint()
      ..color = (oscuro ? Colors.black : const Color(0xFF8B6B43)).withValues(
        alpha: .16,
      )
      ..strokeWidth = math.max(1, h * .006)
      ..style = PaintingStyle.stroke;
    final junta = Paint()
      ..color = (oscuro ? Colors.black : const Color(0xFF8B6B43)).withValues(
        alpha: .35,
      )
      ..strokeWidth = math.max(1, h * .008);
    for (var i = 1; i < 4; i++) {
      c.drawLine(Offset(0, h * i / 4), Offset(w, h * i / 4), junta);
    }
    final rnd = math.Random(9);
    for (var i = 0; i < 12; i++) {
      final y = h * (i + .5) / 12;
      final p = Path()..moveTo(0, y);
      for (var k = 1; k <= 8; k++) {
        p.lineTo(
          w * k / 8,
          y + math.sin(k + i) * h * .012 + (rnd.nextDouble() - .5) * h * .006,
        );
      }
      c.drawPath(p, veta);
    }
  }

  void _periodico(Canvas c, Rect r, double u, {bool humedo = false}) {
    c.drawRect(
      r.shift(Offset(u * .012, u * .018)),
      Paint()..color = const Color(0x26000000),
    );
    c.drawRect(r, Paint()..color = Color(humedo ? 0xFFDCE3E6 : 0xFFF4F1E8));
    final titulo = Paint()..color = const Color(0xFF6B6B6B);
    c.drawRect(
      Rect.fromLTWH(
        r.left + r.width * .08,
        r.top + r.height * .06,
        r.width * .84,
        r.height * .05,
      ),
      titulo,
    );
    c.drawLine(
      Offset(r.left + r.width * .08, r.top + r.height * .14),
      Offset(r.right - r.width * .08, r.top + r.height * .14),
      Paint()
        ..color = const Color(0xFF9A9A9A)
        ..strokeWidth = math.max(1, u * .004),
    );
    c.drawRect(
      Rect.fromLTWH(
        r.left + r.width * .08,
        r.top + r.height * .19,
        r.width * .38,
        r.height * .2,
      ),
      Paint()..color = const Color(0xFFC9C5BA),
    );
    final linea = Paint()
      ..color = const Color(0xFFB8B4A8)
      ..strokeWidth = math.max(1, u * .007);
    for (
      var y = r.top + r.height * .2;
      y < r.bottom - r.height * .05;
      y += r.height * .055
    ) {
      final izquierdaLibre = y > r.top + r.height * .42;
      if (izquierdaLibre) {
        c.drawLine(
          Offset(r.left + r.width * .08, y),
          Offset(r.center.dx - r.width * .04, y),
          linea,
        );
      }
      c.drawLine(
        Offset(r.center.dx + r.width * .04, y),
        Offset(r.right - r.width * .08, y),
        linea,
      );
    }
    if (humedo) {
      c.drawOval(
        Rect.fromCenter(
          center: r.center,
          width: r.width * .7,
          height: r.height * .5,
        ),
        Paint()..color = const Color(0x3338BDF8),
      );
    }
  }

  void _tijeras(Canvas c, Offset o, double u) {
    final metal = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = u * .018
      ..strokeCap = StrokeCap.round;
    c.drawLine(o, o + Offset(u * .16, -u * .06), metal);
    c.drawLine(o + Offset(0, -u * .05), o + Offset(u * .16, -u * .01), metal);
    for (final d in [Offset(-u * .03, u * .015), Offset(-u * .03, -u * .065)]) {
      c.drawCircle(
        o + d,
        u * .028,
        Paint()
          ..color = const Color(0xFFDC2626)
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * .014,
      );
    }
  }

  void _prensaCerrada(Canvas c, Rect r, double u) {
    // Sombra y canto de la prensa, para que se vea su grosor.
    c.drawRRect(
      RRect.fromRectAndRadius(
        r.shift(Offset(u * .02, u * .03)),
        Radius.circular(u * .03),
      ),
      Paint()..color = const Color(0x33000000),
    );
    // Papel y cartón asomando entre las tablas.
    for (final (i, color) in [
      (0, 0xFFF4F1E8),
      (1, 0xFFC8A878),
      (2, 0xFFF4F1E8),
    ].reversed) {
      c.drawRect(
        r
            .deflate(u * .015)
            .shift(Offset(u * (.02 + i * .012), u * (.012 + i * .008))),
        Paint()..color = Color(color),
      );
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        r.shift(Offset(u * .01, u * .016)),
        Radius.circular(u * .03),
      ),
      Paint()..color = const Color(0xFF7C4A12),
    );
    // La tabla de arriba: listones con rejilla.
    final tabla = RRect.fromRectAndRadius(r, Radius.circular(u * .03));
    c.drawRRect(
      tabla,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC98A3A), Color(0xFF9A5E1C)],
        ).createShader(r),
    );
    c.save();
    c.clipRRect(tabla);
    final hueco = Paint()..color = const Color(0xFF5A3410);
    const n = 5;
    for (var i = 1; i < n; i++) {
      c.drawRect(
        Rect.fromLTWH(
          r.left + r.width * i / n - u * .01,
          r.top,
          u * .02,
          r.height,
        ),
        hueco,
      );
      c.drawRect(
        Rect.fromLTWH(
          r.left,
          r.top + r.height * i / n - u * .01,
          r.width,
          u * .02,
        ),
        hueco,
      );
    }
    final brillo = Paint()..color = const Color(0x22FFFFFF);
    for (var i = 0; i < n; i++) {
      c.drawRect(
        Rect.fromLTWH(
          r.left + r.width * i / n + u * .015,
          r.top,
          u * .012,
          r.height,
        ),
        brillo,
      );
    }
    c.restore();
    c.drawRRect(
      tabla,
      Paint()
        ..color = const Color(0xFF5A3410)
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .012,
    );
    // Correas con hebilla que aprietan.
    for (final y in [.24, .76]) {
      final banda = Rect.fromLTWH(
        r.left - u * .04,
        r.top + r.height * y - u * .035,
        r.width + u * .08,
        u * .07,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(banda, Radius.circular(u * .02)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF475569), Color(0xFF1E293B)],
          ).createShader(banda),
      );
      final hebilla = Rect.fromCenter(
        center: Offset(r.center.dx, banda.center.dy),
        width: u * .09,
        height: u * .1,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(hebilla, Radius.circular(u * .015)),
        Paint()
          ..color = const Color(0xFFCBD5E1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * .016,
      );
      c.drawLine(
        Offset(hebilla.center.dx, hebilla.top + u * .01),
        Offset(hebilla.center.dx, hebilla.bottom - u * .01),
        Paint()
          ..color = const Color(0xFFCBD5E1)
          ..strokeWidth = u * .01,
      );
    }
  }

  void _calendario(Canvas c, Offset centro, double lado) {
    final hoja = Rect.fromCenter(center: centro, width: lado, height: lado);
    c.drawRRect(
      RRect.fromRectAndRadius(
        hoja.shift(Offset(lado * .04, lado * .05)),
        Radius.circular(lado * .1),
      ),
      Paint()..color = const Color(0x33000000),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(hoja, Radius.circular(lado * .1)),
      Paint()..color = Colors.white,
    );
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(hoja, Radius.circular(lado * .1)));
    c.drawRect(
      Rect.fromLTWH(hoja.left, hoja.top, hoja.width, hoja.height * .26),
      Paint()..color = const Color(0xFFEF4444),
    );
    c.restore();
    for (final x in [.3, .7]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(hoja.left + hoja.width * x, hoja.top),
            width: lado * .07,
            height: lado * .18,
          ),
          Radius.circular(lado * .03),
        ),
        Paint()..color = const Color(0xFF64748B),
      );
    }
    final dia = Paint()..color = const Color(0xFFE2E8F0);
    for (var f = 0; f < 3; f++) {
      for (var k = 0; k < 4; k++) {
        final o = Offset(
          hoja.left + hoja.width * (.18 + k * .21),
          hoja.top + hoja.height * (.42 + f * .19),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: o, width: lado * .15, height: lado * .13),
            Radius.circular(lado * .02),
          ),
          dia,
        );
        if (f * 4 + k < 6) {
          // Días que ya han pasado: la casilla coloreada con una hojita.
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: o, width: lado * .15, height: lado * .13),
              Radius.circular(lado * .02),
            ),
            Paint()..color = const Color(0xFFBBF7D0),
          );
          c.drawOval(
            Rect.fromCenter(center: o, width: lado * .08, height: lado * .05),
            Paint()..color = const Color(0xFF16A34A),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(PintorPrensa old) =>
      old.etapa != etapa || old.oscuro != oscuro;
}

void _cartulina(Canvas c, Rect r, double u) {
  c.drawRect(
    r.shift(Offset(u * .014, u * .02)),
    Paint()..color = const Color(0x2E000000),
  );
  c.drawRect(r, Paint()..color = const Color(0xFFFFFDF6));
  _ramitaTomillo(
    c,
    Rect.fromLTWH(
      r.left + r.width * .12,
      r.top + r.height * .05,
      r.width * .76,
      r.height * .64,
    ),
    seca: true,
  );
  // Tiras de papel engomado que sujetan la planta.
  for (final (x, y, ang) in [(.5, .62, .1), (.3, .32, -.4), (.7, .27, .4)]) {
    c.save();
    c.translate(r.left + r.width * x, r.top + r.height * y);
    c.rotate(ang);
    final tw = r.width * .16;
    final th = r.width * .05;
    c.drawPath(
      Path()
        ..moveTo(-tw / 2, -th / 2)
        ..lineTo(tw / 2, -th / 2)
        ..lineTo(tw / 2 - th * .25, 0)
        ..lineTo(tw / 2, th / 2)
        ..lineTo(-tw / 2, th / 2)
        ..lineTo(-tw / 2 + th * .25, 0)
        ..close(),
      Paint()..color = const Color(0xAAE7D7A8),
    );
    c.restore();
  }
  // La etiqueta, abajo a la derecha.
  final etiqueta = Rect.fromLTWH(
    r.left + r.width * .42,
    r.top + r.height * .76,
    r.width * .52,
    r.height * .2,
  );
  c.drawRect(etiqueta, Paint()..color = const Color(0xFFF5F0E1));
  c.drawRect(
    etiqueta,
    Paint()
      ..color = const Color(0xFF8A7A5A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, u * .006),
  );
  c.drawRect(
    Rect.fromLTWH(
      etiqueta.left,
      etiqueta.top,
      etiqueta.width,
      etiqueta.height * .22,
    ),
    Paint()..color = const Color(0xFF7A9A5A),
  );
  for (var i = 2; i <= 4; i++) {
    final y = etiqueta.top + etiqueta.height * i / 5;
    c.drawLine(
      Offset(etiqueta.left + etiqueta.width * .08, y),
      Offset(etiqueta.right - etiqueta.width * .08, y),
      Paint()
        ..color = const Color(0xFFCBBF9F)
        ..strokeWidth = math.max(1, u * .005),
    );
  }
}

/// El pliego terminado, con la ramita seca y el hueco de la etiqueta.
class PintorPliegoTerminado extends CustomPainter {
  const PintorPliegoTerminado({required this.oscuro});

  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    PintorPrensa(etapa: 4, oscuro: oscuro).paint(canvas, size);
  }

  @override
  bool shouldRepaint(PintorPliegoTerminado old) => old.oscuro != oscuro;
}
