import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Herbario desmontable», hechos con código.
//
// Todo se dibuja en unidades: el ancho mide 100 y las escenas, 80 de alto.
//
// - La escena de cada sitio (viento, cabras, sombra, desierto, charca,
//   montaña, turbera, marisma y monte seco), con lo que pasa al probar.
// - La planta que se monta: cuatro raíces, cinco tallos y cinco hojas que
//   encajan entre sí, y cómo se estropea cada una (la arranca el viento, se la
//   come la cabra, se seca, se pudre, se hiela…).
// - Las piezas sueltas de la bandeja.
// - Las plantas de Difícil (drosera, salicornia y retama) en su pliego, con
//   lo que se ve con la lupa.

/// Alto de las escenas y de los sitios, en unidades (el ancho mide 100).
const altoEscena = 80.0;

const _pi = math.pi;

Paint _r(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint _t(Color c, double g) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = g
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

Paint _g(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..isAntiAlias = true
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

Color _osc(Color c, double t) => Color.lerp(c, Colors.black, t)!;

double _tramo(double t, double desde, double hasta) =>
    ((t - desde) / (hasta - desde)).clamp(0.0, 1.0);

double _suaveT(double t) => t * t * (3 - 2 * t);

Offset _polar(double ang, double r) => Offset(math.cos(ang), math.sin(ang)) * r;

// ── Curvas ───────────────────────────────────────────────────────────────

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

/// Curva suave cerrada que pasa por los puntos.
Path _cerrada(List<Offset> p) {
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

Path _linea(List<Offset> pts) {
  final s = _muestrear(pts);
  final p = Path()..moveTo(s.first.dx, s.first.dy);
  for (final q in s.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p;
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
    final g = (g0 + (g1 - g0) * i / (s.length - 1)) / 2;
    izq.add(s[i] + n * g);
    der.add(s[i] - n * g);
  }
  final p = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in izq.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  final fin = s.last + (s.last - s[s.length - 2]) * .6;
  p.quadraticBezierTo(fin.dx, fin.dy, der.last.dx, der.last.dy);
  for (final q in der.reversed.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

/// Tallo o raíz que se afina, con contorno y un brillo a un lado.
void _rama(
  Canvas c,
  List<Offset> pts,
  double g0,
  double g1,
  Color color, {
  Color? borde,
  bool brillo = true,
}) {
  final p = _cinta(pts, g0, g1);
  c.drawPath(p, _r(color));
  c.drawPath(p, _t(borde ?? _osc(color, .45), math.max(.22, g0 * .12)));
  if (!brillo || g0 < 1.2) return;
  final s = _muestrear(pts);
  final luz = Path();
  for (var i = 0; i < s.length * .85; i++) {
    final a = s[math.max(0, i - 1)];
    final b = s[math.min(s.length - 1, i + 1)];
    var d = b - a;
    d = d / math.max(1e-6, d.distance);
    final n = Offset(-d.dy, d.dx);
    final g = (g0 + (g1 - g0) * i / (s.length - 1)) / 2;
    final lado = n.dx < 0 ? 1.0 : -1.0;
    final q = s[i] - n * g * .45 * lado;
    i == 0 ? luz.moveTo(q.dx, q.dy) : luz.lineTo(q.dx, q.dy);
  }
  c.drawPath(luz, _t(const Color(0x55FFFFFF), math.max(.2, g0 * .18)));
}

/// Hoja de lanza de [base] a [punta].
Path _lanza(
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

/// Pétalo que sale de [o] hacia [ang].
void _petalo(
  Canvas c,
  Offset o,
  double ang,
  double largo,
  double ancho,
  List<Color> colores, {
  bool agudo = false,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(ang);
  final w = ancho;
  final p = Path()
    ..moveTo(0, -w * .08)
    ..cubicTo(largo * .25, -w * 1.05, largo * .9, -w * .95, largo, 0)
    ..cubicTo(
      agudo ? largo * .8 : largo * .9,
      w * (agudo ? .5 : .95),
      largo * .25,
      w * 1.05,
      0,
      w * .08,
    )
    ..close();
  c.drawPath(
    p,
    _g(
      Rect.fromLTWH(0, -w, largo, w * 2),
      colores,
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  c.drawPath(p, _t(_osc(colores.last, .35), math.max(.15, largo * .03)));
  c.restore();
}

/// Línea discontinua sobre [p].
void _discontinua(Canvas c, Path p, Paint pintura, {double raya = 1.6}) {
  for (final m in p.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += raya * 2) {
      c.drawPath(m.extractPath(d, math.min(d + raya, m.length)), pintura);
    }
  }
}

/// Pinta con [pintar] y tiñe de [tinte] lo pintado, en la medida [cuanto].
void _conTinte(Canvas c, Color? tinte, double cuanto, void Function() pintar) {
  if (tinte == null || cuanto <= 0) {
    pintar();
    return;
  }
  c.saveLayer(null, Paint());
  pintar();
  c.drawPaint(
    Paint()
      ..color = tinte.withValues(alpha: cuanto.clamp(0.0, 1.0))
      ..blendMode = BlendMode.srcATop,
  );
  c.restore();
}

// ── Sitios ───────────────────────────────────────────────────────────────

/// Altura del suelo de cada sitio.
double _suelo(String habitat) => switch (habitat) {
  'charca' => 60,
  'desierto' || 'turbera' => 50,
  'marisma' => 49,
  _ => 52,
};

/// Superficie del agua de la charca.
const _aguaCharca = 22.0;

/// Roca bajo la arena del desierto.
const _rocaDesierto = 63.0;

void _cielo(Canvas c, List<Color> colores, double hasta) {
  final zona = Rect.fromLTWH(0, 0, 100, hasta);
  c.drawRect(zona, _g(zona, colores));
}

void _nube(Canvas c, Offset o, double e) {
  final p = Path();
  for (final (dx, dy, r) in [
    (-5.0, 1.0, 3.4),
    (-1.0, -1.6, 4.4),
    (4.0, .2, 3.6),
    (7.5, 1.5, 2.6),
  ]) {
    p.addOval(Rect.fromCircle(center: o + Offset(dx, dy) * e, radius: r * e));
  }
  c.drawPath(p, _r(const Color(0xF2FFFFFF)));
}

void _sol(Canvas c, Offset o, double r, {double rayos = 1}) {
  c.drawCircle(o, r * 1.9, _r(const Color(0x33FDE047)));
  if (rayos > 0) {
    final p = _t(const Color(0xAAF59E0B), .7);
    for (var i = 0; i < 10; i++) {
      final a = i * _pi / 5;
      c.drawLine(
        o + _polar(a, r * 1.3),
        o + _polar(a, r * (1.3 + .5 * rayos)),
        p,
      );
    }
  }
  final zona = Rect.fromCircle(center: o, radius: r);
  c.drawCircle(o, r, _g(zona, const [Color(0xFFFEF08A), Color(0xFFF59E0B)]));
}

/// Suelo con una franja de [arriba] y tierra de [tierra] debajo.
void _terreno(
  Canvas c,
  double y,
  List<Color> tierra, {
  Color? hierba,
  double ola = 0,
  double fase = 0,
}) {
  final p = Path()..moveTo(0, y);
  for (var x = 0.0; x <= 100; x += 5) {
    p.lineTo(x, y + math.sin(x / 100 * _pi * 2 + fase) * ola);
  }
  p
    ..lineTo(100, altoEscena)
    ..lineTo(0, altoEscena)
    ..close();
  final zona = Rect.fromLTRB(0, y - ola, 100, altoEscena);
  c.drawPath(p, _g(zona, tierra));
  // Piedrecitas y grumos de tierra.
  final rnd = math.Random(7);
  for (var i = 0; i < 26; i++) {
    final q = Offset(rnd.nextDouble() * 100, y + 4 + rnd.nextDouble() * 24);
    c.drawOval(
      Rect.fromCenter(center: q, width: 1.4, height: .8),
      _r(_osc(tierra.last, .25).withValues(alpha: .55)),
    );
  }
  if (hierba != null) {
    final franja = Path()..moveTo(0, y);
    for (var x = 0.0; x <= 100; x += 5) {
      franja.lineTo(x, y + math.sin(x / 100 * _pi * 2 + fase) * ola);
    }
    c.drawPath(franja, _t(hierba, 2.2));
    final brizna = _t(_osc(hierba, .15), .45);
    for (var x = 1.5; x < 100; x += 3.1) {
      final yy = y + math.sin(x / 100 * _pi * 2 + fase) * ola;
      c.drawLine(Offset(x, yy), Offset(x + .6, yy - 2.2), brizna);
      c.drawLine(Offset(x + 1, yy), Offset(x + .3, yy - 1.6), brizna);
    }
  }
}

void _matojo(
  Canvas c,
  Offset o,
  Color color, {
  double e = 1,
  double viento = 0,
}) {
  final p = _t(color, .55 * e);
  for (var i = -2; i <= 2; i++) {
    final punta =
        o + Offset(i * 1.1 * e + viento * 2.5, -(4 - i.abs() * .6) * e);
    c.drawPath(
      Path()
        ..moveTo(o.dx + i * .4 * e, o.dy)
        ..quadraticBezierTo(
          o.dx + i * .6 * e,
          o.dy - 2 * e,
          punta.dx,
          punta.dy,
        ),
      p,
    );
  }
}

void _piedra(Canvas c, Offset o, double w, double h, {int semilla = 0}) {
  final rnd = math.Random(semilla);
  final pts = [
    for (var i = 0; i < 7; i++)
      o +
          Offset(
            math.cos(i / 7 * _pi * 2) * w * (.8 + rnd.nextDouble() * .25),
            math.sin(i / 7 * _pi * 2) * h * (.8 + rnd.nextDouble() * .25),
          ),
  ];
  final p = _cerrada(pts);
  final zona = Rect.fromCenter(center: o, width: w * 2, height: h * 2);
  c.drawPath(
    p,
    _g(
      zona,
      const [Color(0xFFC4C8CE), Color(0xFF7C838D)],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
  );
  c.drawPath(p, _t(const Color(0xFF4B5563), .35));
}

/// Puntitos de [colores] repartidos por [zona], para dar textura.
void _grano(
  Canvas c,
  Rect zona,
  List<Color> colores, {
  int n = 60,
  int semilla = 1,
  double tam = .35,
}) {
  final rnd = math.Random(semilla);
  for (var i = 0; i < n; i++) {
    final q = Offset(
      zona.left + rnd.nextDouble() * zona.width,
      zona.top + rnd.nextDouble() * zona.height,
    );
    c.drawCircle(
      q,
      tam * (.6 + rnd.nextDouble() * .8),
      _r(colores[i % colores.length]),
    );
  }
}

/// Capa de suelo de borde ondulado entre [arriba] y [abajo].
void _capa(
  Canvas c,
  double arriba,
  double abajo,
  List<Color> colores, {
  double ola = .6,
}) {
  final p = Path()..moveTo(0, arriba);
  for (var x = 0.0; x <= 100; x += 4) {
    p.lineTo(x, arriba + math.sin(x / 9) * ola);
  }
  p
    ..lineTo(100, abajo)
    ..lineTo(0, abajo)
    ..close();
  c.drawPath(p, _g(Rect.fromLTRB(0, arriba - ola, 100, abajo), colores));
}

/// Montículo de musgo esponjoso, hecho de cabecitas en estrella.
void _musgo(Canvas c, Offset base, double ancho, double alto, Color color) {
  final zona = Rect.fromCenter(center: base, width: ancho, height: alto * 2);
  final loma = Path()
    ..addArc(zona, _pi, _pi)
    ..close();
  c.drawPath(
    loma,
    _g(Rect.fromLTRB(zona.left, zona.top, zona.right, base.dy), [
      Color.lerp(color, Colors.white, .25)!,
      _osc(color, .2),
    ]),
  );
  c.save();
  c.clipPath(loma);
  final rnd = math.Random(ancho.round() * 7 + alto.round());
  final n = (ancho * alto * .9).round();
  for (var i = 0; i < n; i++) {
    final q = Offset(
      zona.left + rnd.nextDouble() * ancho,
      base.dy - rnd.nextDouble() * alto,
    );
    final tono = Color.lerp(
      _osc(color, .18),
      Color.lerp(color, const Color(0xFFE8E3A0), .35)!,
      rnd.nextDouble(),
    )!;
    final p = _t(tono, .22);
    for (var k = 0; k < 4; k++) {
      final a = k * _pi / 4 + rnd.nextDouble();
      c.drawLine(q - _polar(a, .55), q + _polar(a, .55), p);
    }
  }
  c.restore();
  c.drawPath(loma, _t(_osc(color, .35), .2));
}

/// Copo blanco de la hierba algodonera.
void _copo(Canvas c, Offset o) {
  for (final (dx, dy, r) in [
    (0.0, 0.0, 1.3),
    (-.9, .5, 1.0),
    (.9, .4, 1.0),
    (0.0, -.9, .9),
  ]) {
    c.drawCircle(o + Offset(dx, dy), r, _r(const Color(0xFFFFFFFF)));
  }
  c.drawCircle(o, 1.7, _t(const Color(0x33475569), .15));
  final hebra = _t(const Color(0xCCFFFFFF), .12);
  for (var k = 0; k < 6; k++) {
    final a = -_pi / 2 + (k - 2.5) * .45;
    c.drawLine(o + _polar(a, 1.2), o + _polar(a, 2.2), hebra);
  }
}

/// Pez de colores; [e] es su tamaño.
void _pez(Canvas c, Offset o, double e, {bool haciaDerecha = false}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(haciaDerecha ? -e : e, e);
  final cuerpo = Path()
    ..moveTo(-3.4, 0)
    ..quadraticBezierTo(-1, -2, 2.6, 0)
    ..quadraticBezierTo(-1, 2, -3.4, 0)
    ..close();
  final cola = Path()
    ..moveTo(2.2, 0)
    ..lineTo(4.6, -1.6)
    ..lineTo(4.2, 0)
    ..lineTo(4.6, 1.6)
    ..close();
  c.drawPath(cola, _r(const Color(0xFFEA7C0C)));
  c.drawPath(
    cuerpo,
    _g(const Rect.fromLTWH(-3.4, -1.4, 6, 2.8), const [
      Color(0xFFFBBF24),
      Color(0xFFEA7C0C),
    ]),
  );
  c.drawPath(
    Path()
      ..moveTo(-.4, -1.2)
      ..quadraticBezierTo(.4, -2.4, 1.2, -1),
    _r(const Color(0xFFEA7C0C)),
  );
  c.drawCircle(const Offset(-2.2, -.3), .38, _r(const Color(0xFF1F2937)));
  c.restore();
}

/// Libélula vista desde arriba.
void _libelula(Canvas c, Offset o) {
  final ala = _r(const Color(0x88E0F2FE));
  final borde = _t(const Color(0x6694A3B8), .12);
  for (final (a, l) in [(-.5, 4.2), (.5, 4.2), (-.25, 3.6), (.25, 3.6)]) {
    for (final lado in [-1.0, 1.0]) {
      c.save();
      c.translate(o.dx, o.dy + (l < 4 ? .9 : 0));
      c.rotate(lado * (_pi / 2 + a));
      final zona = Rect.fromLTWH(0, -.6, l, 1.2);
      c.drawOval(zona, ala);
      c.drawOval(zona, borde);
      c.restore();
    }
  }
  c.drawLine(
    o + const Offset(0, -1),
    o + const Offset(0, 6),
    _t(const Color(0xFF0E7490), .6),
  );
  c.drawCircle(o + const Offset(0, -1.4), .7, _r(const Color(0xFF155E75)));
}

/// Garceta blanca de pie en el barro.
void _garceta(Canvas c, Offset pies) {
  final pata = _t(const Color(0xFF27272A), .3);
  c.drawLine(pies, pies + const Offset(.6, -4), pata);
  c.drawLine(pies + const Offset(1.4, 0), pies + const Offset(1, -4), pata);
  final cuerpo = Rect.fromCenter(
    center: pies + const Offset(1, -5.4),
    width: 5,
    height: 2.8,
  );
  c.drawOval(cuerpo, _r(const Color(0xFFFFFFFF)));
  c.drawOval(cuerpo, _t(const Color(0xFFCBD5E1), .2));
  final cuello = Path()
    ..moveTo(pies.dx - .8, pies.dy - 6)
    ..quadraticBezierTo(
      pies.dx - 2.6,
      pies.dy - 8.4,
      pies.dx - 1.4,
      pies.dy - 10,
    );
  c.drawPath(cuello, _t(const Color(0xFFFFFFFF), .9));
  c.drawCircle(
    Offset(pies.dx - 1.4, pies.dy - 10.2),
    .8,
    _r(const Color(0xFFFFFFFF)),
  );
  c.drawLine(
    Offset(pies.dx - 2, pies.dy - 10.2),
    Offset(pies.dx - 4.4, pies.dy - 9.8),
    _t(const Color(0xFF27272A), .35),
  );
}

/// Fondo de cada sitio. [t] mueve el agua, el viento y la arena.
void _fondo(Canvas c, String habitat) {
  switch (habitat) {
    case 'viento':
      _cielo(c, const [Color(0xFFA9D8F2), Color(0xFFE3F4FC)], 56);
      _nube(c, const Offset(20, 12), 1.1);
      _nube(c, const Offset(74, 8), .8);
      // Montes al fondo.
      c.drawPath(
        _cerrada(const [
          Offset(-10, 52),
          Offset(18, 36),
          Offset(44, 44),
          Offset(70, 32),
          Offset(110, 46),
          Offset(110, 60),
          Offset(-10, 60),
        ]),
        _r(const Color(0xFF9CC98A)),
      );
      _terreno(
        c,
        52,
        const [Color(0xFFA2714A), Color(0xFF6E4A2E)],
        hierba: const Color(0xFF7DB85C),
        ola: 1.2,
      );
      for (final x in [12.0, 30.0, 72.0, 88.0]) {
        _matojo(c, Offset(x, 52.4), const Color(0xFF5E9A43), viento: 1);
      }
      // El viento sopla siempre: unas rayas suaves.
      final raya = _t(const Color(0x88FFFFFF), .6);
      for (final (x, y) in [(10.0, 22.0), (58.0, 18.0), (30.0, 30.0)]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 7, y - 2, x + 14, y)
            ..quadraticBezierTo(x + 17, y + 1.5, x + 15, y + 3),
          raya,
        );
      }
    case 'cabras':
      _cielo(c, const [Color(0xFFC3E5FA), Color(0xFFF0F9FF)], 56);
      _nube(c, const Offset(28, 10), .9);
      c.drawPath(
        _cerrada(const [
          Offset(-10, 50),
          Offset(30, 40),
          Offset(60, 46),
          Offset(110, 38),
          Offset(110, 60),
          Offset(-10, 60),
        ]),
        _r(const Color(0xFFB5D99C)),
      );
      // Valla de madera.
      final madera = _r(const Color(0xFFB08356));
      final borde = _t(const Color(0xFF6F4E2E), .3);
      for (final x in [4.0, 16.0, 28.0]) {
        final poste = Rect.fromLTWH(x, 40, 2, 12);
        c.drawRect(poste, madera);
        c.drawRect(poste, borde);
      }
      for (final y in [43.0, 47.5]) {
        final travesano = Rect.fromLTWH(2, y, 30, 1.4);
        c.drawRect(travesano, madera);
        c.drawRect(travesano, borde);
      }
      _terreno(c, 52, const [
        Color(0xFF9C6B44),
        Color(0xFF6B472B),
      ], hierba: const Color(0xFF6FB24F));
      final rnd = math.Random(3);
      for (var i = 0; i < 9; i++) {
        final q = Offset(4 + rnd.nextDouble() * 92, 51.5 + rnd.nextDouble());
        c.drawCircle(
          q,
          .7,
          _r(i.isEven ? const Color(0xFFFDE047) : const Color(0xFFFFFFFF)),
        );
      }
      // Una cabra pastando a lo lejos.
      _cabra(c, const Offset(86, 46), .5, cabeza: 1);
    case 'sombra':
      _cielo(c, const [Color(0xFF29412F), Color(0xFF4B6A4A)], 56);
      // Troncos.
      for (final (x, w) in [(2.0, 10.0), (84.0, 13.0), (64.0, 5.0)]) {
        final zona = Rect.fromLTWH(x, 0, w, 54);
        c.drawRect(
          zona,
          _g(
            zona,
            const [Color(0xFF6B4A33), Color(0xFF3E2A1C)],
            desde: Alignment.centerLeft,
            hasta: Alignment.centerRight,
          ),
        );
      }
      // Copas que tapan el cielo.
      final copa = Path();
      for (var x = -4.0; x < 108; x += 9) {
        copa.addOval(
          Rect.fromCircle(center: Offset(x, 4 + (x % 3) * 2), radius: 10),
        );
      }
      c.drawPath(copa, _r(const Color(0xFF1F3A26)));
      // Rayos de luz muy débiles.
      for (final x in [36.0, 54.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 8)
            ..lineTo(x + 3, 8)
            ..lineTo(x + 9, 52)
            ..lineTo(x + 4, 52)
            ..close(),
          _r(const Color(0x1AFDE68A)),
        );
      }
      _terreno(c, 52, const [Color(0xFF5B4330), Color(0xFF3B2A1D)]);
      final rnd = math.Random(5);
      for (var i = 0; i < 22; i++) {
        final q = Offset(rnd.nextDouble() * 100, 51 + rnd.nextDouble() * 2.5);
        c.drawOval(
          Rect.fromCenter(center: q, width: 2.4, height: 1),
          _r(
            [
              const Color(0xFF9A6A35),
              const Color(0xFFB4782F),
              const Color(0xFF6E4B2A),
            ][i % 3],
          ),
        );
      }
    case 'desierto':
      _cielo(c, const [Color(0xFFF7C27A), Color(0xFFFFF2D6)], 52);
      _sol(c, const Offset(82, 12), 6.5);
      // Mesetas de roca a lo lejos, con sus capas.
      for (final (x0, x1, arriba, color) in [
        (2.0, 26.0, 31.0, const Color(0xFFD69C72)),
        (54.0, 72.0, 35.0, const Color(0xFFE2B48C)),
      ]) {
        final meseta = Path()
          ..moveTo(x0, 46)
          ..lineTo(x0 + 3, arriba + 1)
          ..lineTo(x0 + 5, arriba)
          ..lineTo(x1 - 4, arriba)
          ..lineTo(x1 - 2, arriba + 1.5)
          ..lineTo(x1, 46)
          ..close();
        c.drawPath(meseta, _r(color));
        c.save();
        c.clipPath(meseta);
        final capa = _t(_osc(color, .12), .4);
        for (var y = arriba + 3; y < 46; y += 3) {
          c.drawLine(Offset(x0, y), Offset(x1, y + .4), capa);
        }
        c.drawRect(
          Rect.fromLTRB((x0 + x1) / 2 + 2, arriba, x1, 46),
          _r(const Color(0x1A7C2D12)),
        );
        c.restore();
      }
      // Dunas lejanas.
      c.drawPath(
        _cerrada(const [
          Offset(-10, 50),
          Offset(20, 42),
          Offset(48, 47),
          Offset(78, 40),
          Offset(110, 46),
          Offset(110, 58),
          Offset(-10, 58),
        ]),
        _g(const Rect.fromLTRB(0, 40, 100, 52), const [
          Color(0xFFF3D69A),
          Color(0xFFE8BF78),
        ]),
      );
      // El aire tiembla de calor.
      final calor = _t(const Color(0x55FFFFFF), .35);
      for (final (x, y) in [(10.0, 39.0), (36.0, 37.0), (64.0, 33.0)]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 2, y - 1, x + 4, y)
            ..quadraticBezierTo(x + 6, y + 1, x + 8, y),
          calor,
        );
      }
      _terreno(
        c,
        50,
        const [Color(0xFFF2C97A), Color(0xFFD9A35A)],
        ola: 1.4,
        fase: 1,
      );
      // Ondas que deja el viento en la arena y granos sueltos.
      final onda = _t(const Color(0x66B7793A), .35);
      for (final (x, y) in [
        (6.0, 53.0),
        (20.0, 55.5),
        (62.0, 53.5),
        (80.0, 56.0),
        (34.0, 58.5),
        (88.0, 60.0),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 3, y - 1, x + 7, y),
          onda,
        );
      }
      _grano(
        c,
        const Rect.fromLTRB(0, 51, 100, _rocaDesierto),
        const [Color(0x66A86B2C), Color(0x99FFF6DC)],
        n: 110,
        semilla: 21,
      );
      _piedra(c, const Offset(28, 50.8), 1.8, 1, semilla: 8);
      _piedra(c, const Offset(74, 50.4), 1.2, .7, semilla: 9);
      // Huellas de lagartija.
      for (var i = 0; i < 5; i++) {
        final q = Offset(84 + i * 2.2, 52.2 + (i.isEven ? 0 : .7));
        c.drawCircle(q, .28, _r(const Color(0x88A16A2C)));
      }
      // Roca bajo la arena, con capas y grietas.
      final roca = Path()..moveTo(0, _rocaDesierto + 1);
      for (var x = 0.0; x <= 100; x += 6) {
        roca.lineTo(x, _rocaDesierto + (x % 12 == 0 ? -.8 : .8));
      }
      roca
        ..lineTo(100, altoEscena)
        ..lineTo(0, altoEscena)
        ..close();
      final zonaRoca = Rect.fromLTRB(0, _rocaDesierto, 100, altoEscena);
      c.drawPath(
        roca,
        _g(zonaRoca, const [Color(0xFFA8A29E), Color(0xFF6B6560)]),
      );
      c.save();
      c.clipPath(roca);
      final estrato = _t(const Color(0x33FFFFFF), .4);
      for (final y in [68.0, 73.5, 78.0]) {
        c.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(30, y - 1.2, 55, y + .3)
            ..quadraticBezierTo(80, y + 1.2, 100, y - .3),
          estrato,
        );
      }
      _grano(
        c,
        zonaRoca,
        const [Color(0x33000000), Color(0x22FFFFFF)],
        n: 70,
        semilla: 22,
        tam: .45,
      );
      c.restore();
      c.drawPath(roca, _t(const Color(0xFF52525B), .4));
      final grieta = _t(const Color(0xFF44403C), .35);
      for (final x in [14.0, 38.0, 70.0, 90.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, _rocaDesierto + 1.5)
            ..lineTo(x + 2, _rocaDesierto + 6)
            ..lineTo(x + 1, _rocaDesierto + 11)
            ..moveTo(x + 2, _rocaDesierto + 6)
            ..lineTo(x + 4, _rocaDesierto + 8),
          grieta,
        );
      }
    case 'charca':
      _cielo(c, const [Color(0xFFBEE3F8), Color(0xFFEFF9FF)], 24);
      _nube(c, const Offset(64, 8), .8);
      // Arboleda en la otra orilla.
      final arboles = Path();
      for (final (x, r) in [
        (6.0, 6.0),
        (14.0, 7.5),
        (24.0, 5.0),
        (80.0, 5.5),
        (90.0, 7.0),
        (99.0, 6.0),
      ]) {
        arboles.addOval(
          Rect.fromCircle(center: Offset(x, 17 - r * .4), radius: r),
        );
      }
      c.drawPath(arboles, _r(const Color(0xFF5E9450)));
      // Orillas con hierba.
      c.drawRect(
        const Rect.fromLTWH(0, 17, 100, 6),
        _g(const Rect.fromLTWH(0, 17, 100, 6), const [
          Color(0xFF8CC46C),
          Color(0xFF6FA552),
        ]),
      );
      for (var x = 2.0; x < 100; x += 6.5) {
        _matojo(c, Offset(x, 19.5), const Color(0xFF4F8A3A), e: .6);
      }
      // El agua: clara arriba, más honda y oscura abajo.
      final agua = Rect.fromLTRB(0, _aguaCharca, 100, 61);
      c.drawRect(
        agua,
        _g(agua, const [
          Color(0xFF8FD3EE),
          Color(0xFF3A8DB8),
          Color(0xFF1F5F86),
        ]),
      );
      // Reflejo de la nube.
      c.drawOval(
        const Rect.fromLTWH(56, 23.4, 18, 2.2),
        _r(const Color(0x66FFFFFF)),
      );
      // Rayos de sol que entran en el agua.
      for (final x in [30.0, 46.0, 66.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, _aguaCharca)
            ..lineTo(x + 3, _aguaCharca)
            ..lineTo(x + 9, 58)
            ..lineTo(x + 5, 58)
            ..close(),
          _r(const Color(0x1AFFFFFF)),
        );
      }
      _terreno(c, 60, const [Color(0xFF5A4532), Color(0xFF34281D)], ola: .8);
      // Cantos rodados en el fondo.
      for (final (x, w, s) in [
        (16.0, 2.4, 11),
        (30.0, 1.6, 12),
        (72.0, 2.8, 13),
        (86.0, 1.8, 14),
      ]) {
        _piedra(c, Offset(x, 60.2), w, w * .55, semilla: s);
      }
      // Juncos en las orillas, con su espiga.
      for (final x in [3.0, 5.5, 8.0, 92.0, 94.5, 97.0]) {
        final alto = 12.0 + (x * 7) % 4;
        c.drawPath(
          Path()
            ..moveTo(x, 60)
            ..quadraticBezierTo(x + .2, 36, x + .6, alto),
          _t(const Color(0xFF4F8A3A), .7),
        );
        c.drawPath(
          Path()
            ..moveTo(x, 40)
            ..quadraticBezierTo(x - 2, 30, x - 3.2, 24),
          _t(const Color(0xFF5E9A43), .45),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x + .55, alto + 3),
              width: 1.7,
              height: 5,
            ),
            const Radius.circular(.85),
          ),
          _r(const Color(0xFF7A4A2A)),
        );
      }
      // Peces y burbujas.
      _pez(c, const Offset(78, 44), 1);
      _pez(c, const Offset(24, 50), .7, haciaDerecha: true);
      for (final (x, y, r) in [
        (74.0, 40.0, .5),
        (73.4, 37.0, .4),
        (74.2, 34.0, .3),
      ]) {
        c.drawCircle(Offset(x, y), r, _t(const Color(0xAAFFFFFF), .2));
      }
      // Ondas en la superficie.
      final ondaAgua = _t(const Color(0x99FFFFFF), .35);
      for (final x in [20.0, 84.0]) {
        c.drawLine(
          Offset(x, _aguaCharca + 1.2),
          Offset(x + 6, _aguaCharca + 1.2),
          ondaAgua,
        );
      }
      for (final w in [4.0, 7.0]) {
        c.drawOval(
          Rect.fromCenter(
            center: const Offset(40, _aguaCharca + 1.6),
            width: w,
            height: w * .22,
          ),
          ondaAgua,
        );
      }
      // Una libélula sobre el agua.
      _libelula(c, const Offset(38, 13));
    case 'montana':
      _cielo(c, const [Color(0xFF7DB6E6), Color(0xFFDDEEFA)], 56);
      // Sierras lejanas, azuladas por la distancia.
      c.drawPath(
        _cerrada(const [
          Offset(-10, 44),
          Offset(8, 32),
          Offset(30, 38),
          Offset(44, 28),
          Offset(70, 36),
          Offset(88, 27),
          Offset(110, 38),
          Offset(110, 56),
          Offset(-10, 56),
        ]),
        _r(const Color(0xFFB4C6DA)),
      );
      // Picos con nieve, con su cara en sombra.
      for (final (x, h) in [(18.0, 28.0), (56.0, 36.0), (90.0, 26.0)]) {
        final pico = Path()
          ..moveTo(x - 24, 54)
          ..lineTo(x, 54 - h)
          ..lineTo(x + 24, 54)
          ..close();
        c.drawPath(pico, _r(const Color(0xFF8B95A5)));
        c.drawPath(
          Path()
            ..moveTo(x, 54 - h)
            ..lineTo(x + 24, 54)
            ..lineTo(x + 6, 54)
            ..lineTo(x + 3, 54 - h * .5)
            ..close(),
          _r(const Color(0xFF6E7787)),
        );
        final nieve = Path()
          ..moveTo(x - 7, 54 - h * .72)
          ..lineTo(x, 54 - h)
          ..lineTo(x + 7, 54 - h * .72)
          ..lineTo(x + 3, 54 - h * .78)
          ..lineTo(x, 54 - h * .7)
          ..lineTo(x - 3, 54 - h * .78)
          ..close();
        c.drawPath(nieve, _r(const Color(0xFFF8FAFC)));
        c.drawPath(
          Path()
            ..moveTo(x, 54 - h)
            ..lineTo(x + 7, 54 - h * .72)
            ..lineTo(x + 3, 54 - h * .78)
            ..lineTo(x + 1, 54 - h * .74)
            ..close(),
          _r(const Color(0xFFD6DEE8)),
        );
      }
      // Un águila planeando.
      c.drawPath(
        Path()
          ..moveTo(36, 14)
          ..quadraticBezierTo(39, 11.6, 42, 13.4)
          ..quadraticBezierTo(45, 11.6, 48, 14),
        _t(const Color(0xFF3F3F46), .7),
      );
      // Debajo, roca con capas y una grieta con algo de tierra.
      final zona = const Rect.fromLTRB(0, 52, 100, altoEscena);
      c.drawRect(zona, _g(zona, const [Color(0xFF9AA1AB), Color(0xFF5F6670)]));
      final capaRoca = _t(const Color(0x22FFFFFF), .5);
      for (final y in [60.0, 67.0, 74.0]) {
        c.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(25, y + 1.5, 50, y)
            ..quadraticBezierTo(75, y - 1.5, 100, y + .5),
          capaRoca,
        );
      }
      _grano(
        c,
        zona,
        const [Color(0x33000000), Color(0x22FFFFFF)],
        n: 70,
        semilla: 31,
        tam: .5,
      );
      c.drawPath(
        _cinta(
          const [
            Offset(50, 52),
            Offset(51, 60),
            Offset(49, 68),
            Offset(50.5, 78),
          ],
          4,
          1.5,
        ),
        _r(const Color(0xFF7A5A3A)),
      );
      final grieta = _t(const Color(0xFF3F4652), .4);
      for (final x in [12.0, 30.0, 70.0, 86.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 56)
            ..lineTo(x + 2, 63)
            ..lineTo(x - 1, 72)
            ..moveTo(x + 2, 63)
            ..lineTo(x + 4.5, 66),
          grieta,
        );
      }
      // Piedras encima, con poca tierra entre ellas y líquenes.
      c.drawRect(
        const Rect.fromLTWH(0, 51, 100, 2),
        _r(const Color(0xFF8A6A48)),
      );
      for (final (x, w, h, s) in [
        (8.0, 9.0, 4.0, 1),
        (26.0, 7.0, 3.4, 2),
        (38.0, 4.0, 2.4, 3),
        (68.0, 6.0, 3.0, 4),
        (84.0, 10.0, 4.4, 5),
      ]) {
        _piedra(c, Offset(x, 51.5), w, h, semilla: s);
        c.drawCircle(
          Offset(x - w * .3, 51.5 - h * .45),
          w * .12,
          _r(const Color(0xCCE2A13A)),
        );
        c.drawCircle(
          Offset(x + w * .25, 51.5 - h * .2),
          w * .08,
          _r(const Color(0xAAB6C46A)),
        );
      }
      for (final x in [18.0, 46.0, 76.0]) {
        _matojo(c, Offset(x, 51.4), const Color(0xFF7FA650), e: .6);
      }
      for (final x in [20.0, 76.0]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, 49.8), width: 6, height: 1.4),
          _r(const Color(0xFFF1F5F9)),
        );
      }
    case 'turbera':
      _cielo(c, const [Color(0xFFB3C1CD), Color(0xFFE3E9EE)], 52);
      _nube(c, const Offset(24, 12), 1.1);
      _nube(c, const Offset(70, 16), 1.2);
      // Lomas bajas a lo lejos y niebla.
      c.drawPath(
        _cerrada(const [
          Offset(-10, 48),
          Offset(18, 40),
          Offset(46, 44),
          Offset(78, 38),
          Offset(110, 45),
          Offset(110, 54),
          Offset(-10, 54),
        ]),
        _r(const Color(0xFF8E9C7E)),
      );
      for (final (x, y, w) in [(20.0, 44.0, 40.0), (74.0, 42.0, 46.0)]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: 3),
          _r(const Color(0x40F1F5F9)),
        );
      }
      // La turba: capas de musgo viejo que no se pudre, empapadas.
      _terreno(c, 50, const [Color(0xFF5A4632), Color(0xFF2B2118)]);
      for (final (y, color) in [
        (57.0, const Color(0x33C08A4A)),
        (64.0, const Color(0x26C08A4A)),
        (71.0, const Color(0x1FC08A4A)),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(30, y + 1, 60, y - .5)
            ..quadraticBezierTo(85, y - 1.2, 100, y + .5)
            ..lineTo(100, y + 3)
            ..quadraticBezierTo(50, y + 4, 0, y + 3)
            ..close(),
          _r(color),
        );
      }
      final fibra = _t(const Color(0x66A97A48), .3);
      final rndF = math.Random(17);
      for (var i = 0; i < 40; i++) {
        final q = Offset(rndF.nextDouble() * 100, 53 + rndF.nextDouble() * 25);
        final a = rndF.nextDouble() * .8 - .4;
        c.drawLine(q, q + _polar(a, 1.5 + rndF.nextDouble() * 1.5), fibra);
      }
      final agua = _t(const Color(0x667FB8D8), .5);
      for (var y = 56.0; y < 78; y += 5) {
        c.drawPath(
          Path()
            ..moveTo(4, y)
            ..quadraticBezierTo(50, y + 1.4, 96, y + .6),
          agua,
        );
      }
      for (final (x, y) in [(20.0, 60.0), (66.0, 66.0), (40.0, 74.0)]) {
        c.drawCircle(Offset(x, y), .6, _r(const Color(0xAA7FB8D8)));
      }
      // Charquitos oscuros que reflejan el cielo.
      for (final (x, w) in [(22.0, 14.0), (78.0, 16.0)]) {
        final charco = Rect.fromCenter(
          center: Offset(x, 50.6),
          width: w,
          height: 2.8,
        );
        c.drawOval(charco, _r(const Color(0xFF2E3B36)));
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x - w * .1, 50.3),
            width: w * .6,
            height: .8,
          ),
          _r(const Color(0x66C9D6DF)),
        );
      }
      // Montículos de musgo esponjoso.
      for (final (x, w, h, color) in [
        (6.0, 14.0, 3.6, const Color(0xFF8DB04E)),
        (36.0, 11.0, 3.0, const Color(0xFFA7B45A)),
        (62.0, 10.0, 2.8, const Color(0xFF7FA648)),
        (93.0, 15.0, 4.0, const Color(0xFF9DB356)),
      ]) {
        _musgo(c, Offset(x, 50.8), w, h, color);
      }
      // Hierba algodonera, con sus copos blancos.
      for (final (x, alto) in [
        (14.0, 9.0),
        (29.0, 7.0),
        (44.0, 8.0),
        (70.0, 10.0),
        (86.0, 7.5),
      ]) {
        final tallo = _t(const Color(0xFF6B8E4E), .4);
        c.drawPath(
          Path()
            ..moveTo(x, 50)
            ..quadraticBezierTo(x + .3, 50 - alto * .5, x + .8, 50 - alto),
          tallo,
        );
        c.drawLine(
          Offset(x - .3, 50),
          Offset(x - 1.6, 50 - alto * .45),
          _t(const Color(0xFF7D9A55), .35),
        );
        _copo(c, Offset(x + .8, 50 - alto - 1));
      }
    case 'marisma':
      _cielo(c, const [Color(0xFFC6E4F5), Color(0xFFF5FBFF)], 50);
      _nube(c, const Offset(22, 12), .9);
      // El mar al fondo, con olas.
      const mar = Rect.fromLTWH(0, 38, 100, 8);
      c.drawRect(mar, _g(mar, const [Color(0xFF2F7FB0), Color(0xFF7CC0E0)]));
      final ola = _t(const Color(0xBBFFFFFF), .35);
      for (final (x, y) in [
        (8.0, 40.0),
        (30.0, 41.5),
        (52.0, 39.6),
        (74.0, 42.0),
        (90.0, 40.4),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 2, y - .8, x + 4, y),
          ola,
        );
      }
      // Barro gris, por capas, con conchas.
      _terreno(c, 46, const [Color(0xFF8D8475), Color(0xFF555046)], ola: .8);
      for (final y in [58.0, 67.0, 75.0]) {
        c.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(40, y + 1.4, 100, y - .6),
          _t(const Color(0x22000000), .6),
        );
      }
      for (final (x, y, a) in [
        (12.0, 61.0, .3),
        (46.0, 70.0, -.4),
        (82.0, 63.0, .8),
        (64.0, 76.0, 0.0),
      ]) {
        c.save();
        c.translate(x, y);
        c.rotate(a);
        final concha = const Rect.fromLTWH(-1.2, -1, 2.4, 2);
        c.drawArc(concha, _pi, _pi, true, _r(const Color(0xFFF3E4D7)));
        c.drawArc(concha, _pi, _pi, true, _t(const Color(0xFFB59A86), .2));
        c.restore();
      }
      // Caños por donde entra el agua salada con la marea.
      for (final (x, w) in [(30.0, 26.0), (76.0, 20.0)]) {
        final cano = _cerrada([
          Offset(x - w / 2, 48.2),
          Offset(x - w / 4, 47.2),
          Offset(x + w / 4, 47.6),
          Offset(x + w / 2, 48.6),
          Offset(x + w / 5, 50),
          Offset(x - w / 4, 49.6),
        ]);
        c.drawPath(cano, _r(const Color(0xFF5E9CBE)));
        c.drawLine(
          Offset(x - w / 4, 48),
          Offset(x + w / 6, 48.2),
          _t(const Color(0x88FFFFFF), .3),
        );
      }
      // Hasta dónde llegó la marea: una raya de algas.
      for (var x = 2.0; x < 100; x += 2.6) {
        c.drawCircle(
          Offset(x, 46.9 + math.sin(x) * .3),
          .35,
          _r(const Color(0xFF6B5B2E)),
        );
      }
      // Costra de sal blanca, cuarteada.
      final rnd = math.Random(13);
      for (var i = 0; i < 11; i++) {
        final q = Offset(rnd.nextDouble() * 100, 51 + rnd.nextDouble() * 4);
        final w = 3 + rnd.nextDouble() * 3.5;
        final placa = _cerrada([
          q + Offset(-w / 2, 0),
          q + Offset(-w / 4, -.6),
          q + Offset(w / 3, -.5),
          q + Offset(w / 2, .1),
          q + Offset(w / 5, .6),
          q + Offset(-w / 3, .5),
        ]);
        c.drawPath(placa, _r(const Color(0xEEFFFFFF)));
        c.drawLine(
          q + Offset(-w * .1, -.5),
          q + Offset(w * .05, .5),
          _t(const Color(0x66A8A29E), .15),
        );
      }
      // Gaviotas y una garceta buscando comida en el barro.
      for (final (x, y, e) in [(58.0, 18.0, 1.0), (70.0, 24.0, .7)]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 2 * e, y - 2 * e, x + 4 * e, y)
            ..quadraticBezierTo(x + 6 * e, y - 2 * e, x + 8 * e, y),
          _t(const Color(0xFF475569), .55),
        );
      }
      _garceta(c, const Offset(88, 48));
    case 'monte-seco':
      _cielo(c, const [Color(0xFFA9D3F0), Color(0xFFFFEFCB)], 54);
      _sol(c, const Offset(16, 11), 5);
      // Lomas secas a lo lejos.
      c.drawPath(
        _cerrada(const [
          Offset(-10, 50),
          Offset(22, 42),
          Offset(50, 46),
          Offset(82, 40),
          Offset(110, 46),
          Offset(110, 56),
          Offset(-10, 56),
        ]),
        _r(const Color(0xFFE2C48A)),
      );
      _terreno(
        c,
        52,
        const [Color(0xFFC08A55), Color(0xFF9A6A3E)],
        hierba: const Color(0xFFD7B260),
        ola: .6,
      );
      // Capa de arcilla roja y, muy abajo, el agua que queda en verano.
      _capa(c, 63, 75, const [Color(0xFFA2593A), Color(0xFF7E412A)]);
      _grano(
        c,
        const Rect.fromLTRB(0, 64, 100, 75),
        const [Color(0x44000000), Color(0x33FFD7B0)],
        n: 60,
        semilla: 41,
        tam: .4,
      );
      for (final (x, y, w, s) in [
        (12.0, 69.0, 1.8, 42),
        (40.0, 66.0, 1.2, 43),
        (78.0, 70.0, 2.0, 44),
      ]) {
        _piedra(c, Offset(x, y), w, w * .6, semilla: s);
      }
      _capa(c, 75, altoEscena, const [
        Color(0xCC5FA4D3),
        Color(0xFF2F6FA0),
      ], ola: .4);
      c.drawPath(
        Path()
          ..moveTo(0, 75.6)
          ..quadraticBezierTo(50, 76.6, 100, 75.4),
        _t(const Color(0x88FFFFFF), .35),
      );
      // Encinas a lo lejos, con su sombra.
      for (final (x, r) in [(76.0, 7.0), (92.0, 5.0)]) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x + r * .4, 52.4),
            width: r * 2.4,
            height: 1.4,
          ),
          _r(const Color(0x335B3A22)),
        );
        _rama(
          c,
          [Offset(x, 52.4), Offset(x - .3, 52 - r * .6), Offset(x, 52 - r)],
          r * .26,
          r * .18,
          const Color(0xFF5B3A22),
          brillo: false,
        );
        for (final (dx, dy, k, color) in [
          (-r * .5, -r * 1.4, .7, const Color(0xFF3F5C30)),
          (r * .5, -r * 1.5, .75, const Color(0xFF3F5C30)),
          (0.0, -r * 1.85, .8, const Color(0xFF4D6B3A)),
          (-r * .2, -r * 1.55, .55, const Color(0xFF5E7E46)),
        ]) {
          c.drawCircle(Offset(x + dx, 52 + dy), r * k, _r(color));
        }
      }
      for (final x in [10.0, 30.0, 62.0]) {
        _matojo(c, Offset(x, 52.3), const Color(0xFFC59A45));
      }
      // El suelo de arriba, seco y cuarteado.
      final grieta = _t(const Color(0xFF6B4423), .35);
      for (final x in [20.0, 44.0, 80.0, 6.0, 56.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 53)
            ..lineTo(x + 1.5, 56)
            ..lineTo(x + .5, 59)
            ..moveTo(x + 1.5, 56)
            ..lineTo(x + 3.4, 57.4),
          grieta,
        );
      }
  }
}

/// Fuerza del viento mientras se prueba: sube, sopla y se calma.
double _racha(double t, {double desde = .06, double hasta = 1}) {
  final u = _tramo(t, desde, hasta);
  return _suaveT(_tramo(u, 0, .22)) * (1 - _suaveT(_tramo(u, .82, 1)));
}

/// Rayas y rizos de viento que cruzan la escena.
void _rayasViento(Canvas c, double t, double fuerza) {
  if (fuerza <= 0) return;
  for (var i = 0; i < 10; i++) {
    final y = 5.0 + i * 4.8 + math.sin(i * 1.7) * 2;
    final largo = 11 + (i % 3) * 5.0;
    final x = (i * 41 + t * 300 * (1 + (i % 2) * .35)) % 150 - 30;
    final p = _t(
      Colors.white.withValues(alpha: (.2 + .6 * fuerza) * (i.isEven ? 1 : .65)),
      .5 + (i % 3) * .14,
    );
    final raya = Path()
      ..moveTo(x, y)
      ..cubicTo(
        x + largo * .35,
        y - 2,
        x + largo * .7,
        y + 1.2,
        x + largo,
        y - .5,
      );
    if (i % 3 == 0) {
      raya.arcTo(
        Rect.fromCircle(center: Offset(x + largo, y + 1.5), radius: 2),
        -_pi / 2,
        _pi * 1.5,
        false,
      );
    }
    c.drawPath(raya, p);
  }
}

/// Hojitas y briznas que se lleva el viento.
void _briznasVolando(Canvas c, double t, double fuerza) {
  if (fuerza <= .05) return;
  for (var i = 0; i < 6; i++) {
    final x = (t * 210 + i * 29) % 140 - 20;
    final y = 14 + i * 6.5 + math.sin(t * 22 + i) * 3;
    c.save();
    c.translate(x, y);
    c.rotate(t * 14 + i);
    final p = _lanza(const Offset(-1.4, 0), const Offset(1.4, 0), .8);
    c.drawPath(
      p,
      _r(
        Color.lerp(
          const Color(0xFF8BC34A),
          const Color(0xFFD9B15A),
          (i % 3) / 2,
        )!.withValues(alpha: fuerza),
      ),
    );
    c.restore();
  }
}

/// Copos que caen; [cuantos] de 0 a 1.
void _nevada(Canvas c, double t, double cuantos) {
  if (cuantos <= 0) return;
  final rnd = math.Random(21);
  for (var i = 0; i < 40; i++) {
    final x0 = rnd.nextDouble() * 100;
    final v = .7 + rnd.nextDouble() * .6;
    final y = (rnd.nextDouble() * 80 + t * 90 * v) % 82 - 2;
    final r = .35 + rnd.nextDouble() * .4;
    c.drawCircle(
      Offset(x0 + math.sin(t * 9 + i) * 2.2, y),
      r,
      _r(Colors.white.withValues(alpha: cuantos * (.6 + .4 * v / 1.3))),
    );
  }
}

/// Nube de lluvia que pasa y las gotas que caen.
void _lluvia(Canvas c, double t, double desde, double hasta) {
  final u = _tramo(t, desde - .06, hasta + .06);
  if (u <= 0 || u >= 1) return;
  final x = -20 + u * 140;
  final nube = Path();
  for (final (dx, dy, r) in [
    (-8.0, 1.0, 4.6),
    (-2.0, -2.0, 6.0),
    (5.0, 0.0, 5.0),
    (11.0, 1.6, 3.6),
  ]) {
    nube.addOval(Rect.fromCircle(center: Offset(x + dx, 9 + dy), radius: r));
  }
  c.drawPath(nube, _r(const Color(0xFF94A3B8)));
  c.drawPath(nube.shift(const Offset(0, -1)), _r(const Color(0xFFCBD5E1)));
  final llueve = _tramo(t, desde, hasta);
  if (llueve <= 0 || llueve >= 1) return;
  final gota = _t(const Color(0xCC60A5FA), .45);
  final rnd = math.Random(4);
  for (var i = 0; i < 22; i++) {
    final gx = x - 12 + rnd.nextDouble() * 26;
    final gy = 13 + (rnd.nextDouble() * 40 + llueve * 160) % 38;
    c.drawLine(Offset(gx, gy), Offset(gx - .5, gy + 2.2), gota);
  }
}

/// Destellos del calor sobre la arena.
void _calor(Canvas c, double t, double fuerza) {
  if (fuerza <= 0) return;
  final p = _t(Colors.white.withValues(alpha: .45 * fuerza), .4);
  for (var i = 0; i < 5; i++) {
    final y = 28.0 + i * 4.2;
    final o = t * 40 + i * 1.3;
    final x = 4.0 + i * 19;
    c.drawPath(
      Path()
        ..moveTo(x, y)
        ..cubicTo(
          x + 4,
          y - 1.6 * math.sin(o),
          x + 8,
          y + 1.6 * math.sin(o + 1),
          x + 12,
          y,
        ),
      p,
    );
  }
}

/// Dónde empieza cada estación del año que pasa en Medio: primavera,
/// verano, otoño, invierno y otra vez primavera.
const _cortesAno = [.22, .45, .65, .88];

/// La estación del año en el momento [t] de la prueba de Medio.
String estacionHerbario(double t) {
  var i = 0;
  while (i < 4 && t >= _cortesAno[i]) {
    i++;
  }
  return const ['Primavera', 'Verano', 'Otoño', 'Invierno', 'Primavera'][i];
}

/// Cambio de luz según la estación (Medio).
void _estacion(Canvas c, double t) {
  const colores = [
    Color(0x00000000),
    Color(0x1AFFD54F),
    Color(0x1FFF8A3D),
    Color(0x332563EB),
    Color(0x00000000),
  ];
  var i = 0;
  while (i < 4 && t >= _cortesAno[i]) {
    i++;
  }
  final ini = i == 0 ? 0.0 : _cortesAno[i - 1];
  final fin = i < 4 ? _cortesAno[i] : 1.0;
  final u = (t - ini) / (fin - ini);
  final color = Color.lerp(
    colores[i],
    colores[math.min(4, i + 1)],
    _suaveT(_tramo(u, .75, 1)),
  )!;
  c.drawRect(const Rect.fromLTWH(0, 0, 100, altoEscena), _r(color));
}

/// Una abeja que llega a la flor y revolotea.
void _abeja(Canvas c, Offset o, double t) {
  c.save();
  c.translate(o.dx, o.dy);
  // Alas que baten.
  final bate = math.sin(t * 120) * .5 + .5;
  final ala = _r(Color.fromRGBO(255, 255, 255, .55 + .3 * bate));
  for (final d in [-1.0, 1.0]) {
    c.save();
    c.rotate(d * (.5 + .4 * bate));
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, -1.4), width: 1.8, height: 2.6),
      ala,
    );
    c.restore();
  }
  final cuerpo = Rect.fromCenter(center: Offset.zero, width: 3.4, height: 2.2);
  c.drawOval(cuerpo, _r(const Color(0xFFFACC15)));
  c.save();
  c.clipPath(Path()..addOval(cuerpo));
  for (final x in [-.5, .6]) {
    c.drawRect(Rect.fromLTWH(x, -1.2, .45, 2.4), _r(const Color(0xFF1F2937)));
  }
  c.restore();
  c.drawOval(cuerpo, _t(const Color(0xFF78350F), .15));
  c.drawCircle(const Offset(-1.8, 0), .65, _r(const Color(0xFF1F2937)));
  c.restore();
}

/// La cabra, mirando a la izquierda (o a la derecha si [haciaDerecha]).
/// [paso] mueve las patas al andar; [cabeza] la baja hasta el suelo (1).
void _cabra(
  Canvas c,
  Offset o,
  double e, {
  double paso = 0,
  double cabeza = 0,
  double mastica = 0,
  bool haciaDerecha = false,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e);
  if (haciaDerecha) c.scale(-1, 1);
  const pelo = Color(0xFFF4EFE4);
  const sombraPelo = Color(0xFFD8CCB6);
  final borde = _t(const Color(0xFF6B5B45), .35);
  // Sombra en el suelo.
  c.drawOval(
    Rect.fromCenter(center: const Offset(.5, 6.6), width: 17, height: 1.8),
    _r(const Color(0x33000000)),
  );
  // Patas: las de un lado más oscuras, detrás.
  void pata(double x, double fase, {required bool detras}) {
    final giro = math.sin(paso + fase) * .45;
    final cadera = Offset(x, 1.6);
    final rodilla = cadera + _polar(_pi / 2 + giro, 2.6);
    final pezuna = rodilla + _polar(_pi / 2 + giro * .4 - .05, 2.4);
    final color = detras ? const Color(0xFFB9AD97) : const Color(0xFFE2D8C4);
    c.drawLine(cadera, rodilla, _t(color, 1.3));
    c.drawLine(rodilla, pezuna, _t(color, 1));
    c.drawLine(
      pezuna,
      pezuna + const Offset(0, .6),
      _t(const Color(0xFF3F3528), 1.1),
    );
  }

  pata(-4.2, _pi, detras: true);
  pata(5.4, 0, detras: true);
  // Cola levantada.
  c.drawPath(
    Path()
      ..moveTo(7.4, -2.2)
      ..quadraticBezierTo(9.2, -4.4 + math.sin(paso * 2) * .5, 8.6, -5.2),
    _t(const Color(0xFFB9AD97), 1),
  );
  // Cuerpo.
  final cuerpo = _cerrada(const [
    Offset(-7, -1.2),
    Offset(-4, -3.6),
    Offset(2, -3.8),
    Offset(7.6, -2.6),
    Offset(8.2, .6),
    Offset(5, 2.8),
    Offset(-2, 3),
    Offset(-6.8, 1.8),
  ]);
  c.drawPath(
    cuerpo,
    _g(const Rect.fromLTRB(-8, -4, 8, 3), const [pelo, sombraPelo]),
  );
  c.drawPath(cuerpo, borde);
  // Mechones del lomo.
  final mechon = _t(const Color(0x55A89B82), .3);
  for (final x in [-3.0, 0.0, 3.0]) {
    c.drawLine(Offset(x, -2.4), Offset(x + .8, -1.2), mechon);
  }
  pata(-5.6, 0, detras: false);
  pata(4, _pi, detras: false);
  // Cuello y cabeza: de levantada (0) a comiendo del suelo (1).
  final cuelloFin = Offset.lerp(
    const Offset(-9.2, -5.2),
    const Offset(-10.4, 2.6),
    cabeza,
  )!;
  c.drawPath(
    _cinta(
      [
        const Offset(-5.6, -1),
        Offset.lerp(const Offset(-5.6, -1), cuelloFin, .55)! +
            Offset(0, -1 + cabeza),
        cuelloFin,
      ],
      4.4,
      3.2,
    ),
    _r(pelo),
  );
  c.save();
  c.translate(cuelloFin.dx, cuelloFin.dy);
  c.rotate(-.15 + cabeza * .95);
  final cara = _cerrada(const [
    Offset(1.6, -1.6),
    Offset(-1, -1.8),
    Offset(-3.8, -.6),
    Offset(-4.2, .6),
    Offset(-2.6, 1.5),
    Offset(1.4, 1.2),
  ]);
  c.drawPath(
    cara,
    _g(const Rect.fromLTRB(-4.5, -2, 2, 2), const [pelo, sombraPelo]),
  );
  c.drawPath(cara, borde);
  // Hocico, boca que mastica y barba.
  c.drawCircle(const Offset(-3.7, .1), .35, _r(const Color(0xFF6B5B45)));
  c.drawLine(
    const Offset(-3.8, 1),
    Offset(-2.4, 1.1 + mastica.abs() * .5),
    _t(const Color(0xFF6B5B45), .25),
  );
  c.drawPath(
    Path()
      ..moveTo(-2.6, 1.4)
      ..quadraticBezierTo(-3.2, 3, -2.8 + mastica * .3, 3.6),
    _t(const Color(0xFFD6CCB8), .8),
  );
  // Ojo con brillo.
  c.drawCircle(const Offset(-1, -.5), .55, _r(const Color(0xFF1F2937)));
  c.drawCircle(const Offset(-1.15, -.7), .18, _r(Colors.white));
  // Cuernos y oreja.
  c.drawPath(
    Path()
      ..moveTo(.2, -1.6)
      ..cubicTo(1, -4, 3.4, -4.6, 4.2, -2.8),
    _t(const Color(0xFF8B7355), 1),
  );
  c.drawPath(
    Path()
      ..moveTo(.2, -1.6)
      ..cubicTo(1, -4, 3.4, -4.6, 4.2, -2.8),
    _t(const Color(0x55FFFFFF), .3),
  );
  c.save();
  c.translate(1.4, -.2);
  c.rotate(.5 + math.sin(paso) * .1);
  c.drawOval(
    Rect.fromCenter(center: const Offset(1.4, 0), width: 3, height: 1.2),
    _r(const Color(0xFFE5DCC8)),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(1.4, 0), width: 3, height: 1.2),
    borde,
  );
  c.restore();
  c.restore();
  c.restore();
}

/// Lo que se ve detrás de la planta mientras se prueba (cielo, luz, lluvia).
void _eventoDetras(Canvas c, String habitat, double t, {required bool medio}) {
  switch (habitat) {
    case 'sombra':
      // Pasan los días: el sol cruza por encima de las copas.
      final dia = (t * 4) % 1;
      c.drawCircle(
        Offset(-10 + dia * 120, 5),
        5,
        _r(Color.fromRGBO(253, 230, 138, .35 * math.sin(dia * _pi))),
      );
    case 'desierto':
      _lluvia(c, t, .06, .2);
    case 'montana':
      // En verano el sol pega fuerte en la montaña.
      final verano = math.sin(_tramo(t, .2, .47) * _pi);
      if (verano > 0) {
        _sol(c, const Offset(84, 10), 4 + 2 * verano, rayos: verano);
      }
  }
}

/// Lo que se ve delante de la planta mientras se prueba.
void _eventoDelante(
  Canvas c,
  String habitat,
  double t, {
  required bool estropea,
  required bool medio,
}) {
  switch (habitat) {
    case 'viento':
      final f = _racha(t);
      _rayasViento(c, t, f);
      _briznasVolando(c, t, f);
    case 'montana':
      final f = _racha(t, desde: .45, hasta: .66);
      _rayasViento(c, t, f);
      _nevada(
        c,
        t,
        _suaveT(_tramo(t, .65, .7)) * (1 - _suaveT(_tramo(t, .86, .92))),
      );
    case 'cabras':
      _escenaCabra(c, t, come: estropea);
    case 'sombra':
      // Noches y días: la escena se oscurece cuatro veces.
      final noche = (1 - math.cos(t * 4 * 2 * _pi)) / 2;
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(Color.fromRGBO(8, 15, 35, .42 * noche * (1 - _tramo(t, .92, 1)))),
      );
    case 'desierto':
      _calor(c, t, _suaveT(_tramo(t, .22, .32)));
    case 'charca':
      // Un pez cruza y la luz baila en el agua.
      final x = -12 + t * 128;
      c.save();
      c.translate(x, 46 + math.sin(t * 9) * 1.5);
      final cola = math.sin(t * 40) * .9;
      final pez = Path()
        ..addOval(Rect.fromCenter(center: Offset.zero, width: 6, height: 2.6))
        ..moveTo(-2.6, 0)
        ..lineTo(-5, -1.4 + cola)
        ..lineTo(-5, 1.4 + cola)
        ..close();
      c.drawPath(pez, _r(const Color(0xFFF97316)));
      c.drawCircle(const Offset(1.8, -.4), .35, _r(const Color(0xFF1F2937)));
      c.restore();
      final luz = _t(Colors.white.withValues(alpha: .22), .35);
      for (var i = 0; i < 6; i++) {
        final xi = (i * 19 + t * 30) % 110 - 5;
        c.drawPath(
          Path()
            ..moveTo(xi, _aguaCharca + 3)
            ..quadraticBezierTo(
              xi + 3,
              _aguaCharca + 5 + math.sin(t * 8 + i),
              xi + 6,
              _aguaCharca + 3,
            ),
          luz,
        );
      }
  }
  if (medio) _estacion(c, t);
}

void _escenaCabra(Canvas c, double t, {required bool come}) {
  final llega = _suaveT(_tramo(t, 0, .32));
  var x = 116 - 49 * llega;
  var y = 46.5;
  var cabeza = 0.0;
  var mastica = 0.0;
  var derecha = false;
  var paso = t * 60 * (llega < 1 ? 1 : 0);
  if (come) {
    cabeza = _suaveT(_tramo(t, .32, .4)) * (1 - _suaveT(_tramo(t, .9, 1)) * .7);
    if (t > .4 && t < .9) mastica = math.sin(t * 90);
  } else {
    cabeza = _suaveT(_tramo(t, .32, .42)) * (1 - _tramo(t, .42, .46));
    final salto = _tramo(t, .42, .56);
    if (salto > 0) {
      x += 7 * _suaveT(salto);
      y -= math.sin(salto * _pi) * 5;
      if (salto < 1) {
        // ¡Ay! Destellos donde se pincha.
        const o = Offset(53, 46);
        final p = _t(Color.fromRGBO(239, 68, 68, 1 - salto), .55);
        for (var i = 0; i < 8; i++) {
          final a = i * _pi / 4;
          c.drawLine(
            o + _polar(a, 1.2 + salto * 2),
            o + _polar(a, 2.6 + salto * 3),
            p,
          );
        }
      }
    }
    final huye = _suaveT(_tramo(t, .58, 1));
    if (t > .56) {
      derecha = true;
      x += 60 * huye;
      paso = t * 110;
    }
  }
  _cabra(
    c,
    Offset(x, y),
    1,
    paso: paso,
    cabeza: cabeza,
    mastica: mastica,
    haciaDerecha: derecha,
  );
}

// ── La planta que se monta ───────────────────────────────────────────────

class _Ancla {
  const _Ancla(this.p, this.ang);

  final Offset p;
  final double ang;
}

class _Tallo {
  const _Tallo(this.pintar, this.anclas, this.cima, this.zona);

  final void Function(Canvas c) pintar;
  final List<_Ancla> anclas;
  final Offset cima;
  final Rect zona;
}

const _verdeTallo = Color(0xFF6BA34A);

_Tallo _tallo(String id, Offset b, {bool enAgua = false}) {
  switch (id) {
    case 'tallo-pinchos':
      final pts = [
        b,
        b + const Offset(.5, -10),
        b + const Offset(-.4, -20),
        b + const Offset(.2, -28),
      ];
      return _Tallo(
        (c) {
          _rama(c, pts, 3.2, 1.6, const Color(0xFF5E8F3E));
          final pincho = _r(const Color(0xFFB45309));
          final borde = _t(const Color(0xFF7C2D12), .18);
          for (var i = 0; i < 8; i++) {
            final y = b.dy - 3 - i * 3.1;
            final lado = i.isEven ? 1.0 : -1.0;
            final x = b.dx + .1 + lado * (1.5 - i * .1);
            final p = Path()
              ..moveTo(x, y + .6)
              ..lineTo(x + lado * 2.2, y - 1)
              ..lineTo(x, y - .6)
              ..close();
            c.drawPath(p, pincho);
            c.drawPath(p, borde);
          }
        },
        [
          for (var i = 0; i < 4; i++)
            _Ancla(Offset(b.dx, b.dy - 9 - i * 5), i.isEven ? -.5 : -_pi + .5),
        ],
        pts.last,
        Rect.fromLTRB(b.dx - 5, b.dy - 30, b.dx + 5, b.dy),
      );
    case 'tallo-gordo':
      final cuerpo = Path()
        ..moveTo(b.dx - 6.6, b.dy)
        ..cubicTo(
          b.dx - 7.6,
          b.dy - 8,
          b.dx - 7.8,
          b.dy - 18,
          b.dx - 6.4,
          b.dy - 22,
        )
        ..cubicTo(
          b.dx - 4.6,
          b.dy - 25.6,
          b.dx + 4.6,
          b.dy - 25.6,
          b.dx + 6.4,
          b.dy - 22,
        )
        ..cubicTo(b.dx + 7.8, b.dy - 18, b.dx + 7.6, b.dy - 8, b.dx + 6.6, b.dy)
        ..close();
      return _Tallo(
        (c) {
          final zona = Rect.fromLTRB(b.dx - 8, b.dy - 25, b.dx + 8, b.dy);
          c.drawPath(
            cuerpo,
            _g(
              zona,
              const [Color(0xFF8CCB6A), Color(0xFF5FA046), Color(0xFF3E7A30)],
              desde: Alignment.centerLeft,
              hasta: Alignment.centerRight,
            ),
          );
          c.save();
          c.clipPath(cuerpo);
          final costilla = _t(const Color(0x553A6B2A), .45);
          for (final x in [-3.8, 0.0, 3.8]) {
            c.drawPath(
              Path()
                ..moveTo(b.dx + x * .9, b.dy)
                ..quadraticBezierTo(
                  b.dx + x * 1.15,
                  b.dy - 13,
                  b.dx + x * .6,
                  b.dy - 25,
                ),
              costilla,
            );
          }
          c.restore();
          c.drawPath(cuerpo, _t(const Color(0xFF2F5E25), .4));
        },
        [
          _Ancla(Offset(b.dx - 7.4, b.dy - 7), _pi + .2),
          _Ancla(Offset(b.dx + 7.5, b.dy - 10), -.2),
          _Ancla(Offset(b.dx - 7.6, b.dy - 15), _pi + .35),
          _Ancla(Offset(b.dx + 7.6, b.dy - 18), -.35),
          _Ancla(Offset(b.dx - 4, b.dy - 23.8), -_pi / 2 - .7),
          _Ancla(Offset(b.dx + 4, b.dy - 23.8), -_pi / 2 + .7),
          _Ancla(Offset(b.dx, b.dy - 24.8), -_pi / 2),
        ],
        Offset(b.dx, b.dy - 25),
        Rect.fromLTRB(b.dx - 9, b.dy - 27, b.dx + 9, b.dy),
      );
    case 'tallo-largo':
      if (enAgua) {
        final h = b.dy - _aguaCharca;
        final tallos = [
          [
            b,
            b + Offset(-2, -h * .3),
            b + Offset(3, -h * .65),
            Offset(b.dx + 2, _aguaCharca),
          ],
          [
            b,
            b + Offset(-3, -h * .3),
            b + Offset(-9, -h * .7),
            Offset(b.dx - 15, _aguaCharca),
          ],
          [
            b,
            b + Offset(3, -h * .25),
            b + Offset(11, -h * .62),
            Offset(b.dx + 17, _aguaCharca),
          ],
        ];
        return _Tallo(
          (c) {
            for (final pts in tallos) {
              _rama(c, pts, 1.4, 1, const Color(0xFF86C06A), brillo: false);
            }
          },
          [for (final pts in tallos) _Ancla(pts.last, -_pi / 2)],
          tallos.first.last,
          Rect.fromLTRB(b.dx - 17, _aguaCharca, b.dx + 19, b.dy),
        );
      }
      final pts = [
        b,
        b + const Offset(1, -12),
        b + const Offset(3, -24),
        b + const Offset(8, -32),
        b + const Offset(14, -33.5),
      ];
      return _Tallo(
        (c) {
          _rama(c, pts, 2.2, 1.3, const Color(0xFF86C06A));
          c.drawPath(_linea(pts), _t(const Color(0x66E8F5D8), .5));
        },
        [_Ancla(pts[2], -_pi + .6), _Ancla(pts[3], -.5), _Ancla(pts.last, -.1)],
        pts.last,
        Rect.fromLTRB(b.dx - 4, b.dy - 36, b.dx + 17, b.dy),
      );
    case 'tallo-cojin':
      final bolitas = <Offset>[
        for (var fila = 0; fila < 4; fila++)
          for (var i = 0; i <= 6 - fila; i++)
            Offset(b.dx - (6 - fila) * 1.8 + i * 3.6, b.dy - 1.6 - fila * 2.2),
      ];
      return _Tallo(
        (c) {
          final cojin = Rect.fromCenter(center: b, width: 26, height: 17);
          final domo = Path()..addArc(cojin, _pi, _pi);
          c.drawPath(domo, _r(const Color(0xFF5E8A45)));
          for (final q in bolitas) {
            final zona = Rect.fromCircle(center: q, radius: 1.9);
            c.drawCircle(
              q,
              1.9,
              _g(
                zona,
                const [Color(0xFF9CCB7A), Color(0xFF4F7F3A)],
                desde: Alignment.topLeft,
                hasta: Alignment.bottomRight,
              ),
            );
          }
          c.drawPath(domo, _t(const Color(0xFF2F5224), .4));
        },
        [
          for (var i = 0; i < 7; i++)
            () {
              final a = -_pi + .35 + i * (_pi - .7) / 6;
              return _Ancla(b + Offset(math.cos(a) * 12, math.sin(a) * 8), a);
            }(),
        ],
        Offset(b.dx, b.dy - 8.5),
        Rect.fromLTRB(b.dx - 14, b.dy - 10, b.dx + 14, b.dy),
      );
    default: // tallo-liso
      final pts = [
        b,
        b + const Offset(.6, -10),
        b + const Offset(-.4, -20),
        b + const Offset(.3, -28),
      ];
      return _Tallo(
        (c) => _rama(c, pts, 2.4, 1.1, _verdeTallo),
        [
          for (var i = 0; i < 4; i++)
            _Ancla(Offset(b.dx, b.dy - 9 - i * 5), i.isEven ? -.5 : -_pi + .5),
        ],
        pts.last,
        Rect.fromLTRB(b.dx - 4, b.dy - 30, b.dx + 4, b.dy),
      );
  }
}

/// Una hoja de tipo [id] en [a]. [caida] la dobla hacia abajo.
void _hoja(
  Canvas c,
  String id,
  _Ancla a, {
  bool enAgua = false,
  double escala = 1,
  double caida = 0,
}) {
  final derecha = math.cos(a.ang) >= 0;
  final ang = a.ang + (derecha ? caida : -caida);
  if (id == 'hojas-flotantes' && enAgua) {
    _hojaFlotante(c, a.p + const Offset(0, .5), escala);
    return;
  }
  c.save();
  c.translate(a.p.dx, a.p.dy);
  c.rotate(ang);
  c.scale(escala);
  switch (id) {
    case 'hojas-grandes':
      c.drawLine(Offset.zero, const Offset(2.6, 0), _t(_verdeTallo, .6));
      final p = _lanza(
        const Offset(2.4, 0),
        const Offset(16, 0),
        6,
        hombro: .42,
      );
      c.drawPath(
        p,
        _g(const Rect.fromLTWH(2, -6, 14, 12), const [
          Color(0xFFA6DD85),
          Color(0xFF5DAE47),
        ]),
      );
      final nervio = _t(const Color(0x88E9F7DD), .3);
      c.drawLine(const Offset(2.6, 0), const Offset(15, 0), nervio);
      for (final x in [5.5, 8.5, 11.5]) {
        c.drawLine(Offset(x, 0), Offset(x + 2.4, -3), nervio);
        c.drawLine(Offset(x, 0), Offset(x + 2.4, 3), nervio);
      }
      c.drawPath(p, _t(const Color(0xFF3A7A2C), .3));
    case 'hojas-espinas':
      c.drawCircle(Offset.zero, .9, _r(const Color(0xFFF5F5F4)));
      final espina = _t(const Color(0xFFFFF5D1), .45);
      final sombra = _t(const Color(0xFF9C8A5E), .7);
      for (final d in [-.5, 0.0, .5]) {
        final fin = _polar(d, 4.4);
        c.drawLine(Offset.zero, fin, sombra);
        c.drawLine(Offset.zero, fin, espina);
      }
    case 'hojas-flotantes':
      c.drawLine(Offset.zero, const Offset(3, 0), _t(_verdeTallo, .6));
      _hojaRedonda(c, const Offset(7.2, 0), 4.4, 0);
    case 'hojas-pelos':
      final p = _lanza(Offset.zero, const Offset(7.5, 0), 2.4);
      c.drawPath(p, _r(const Color(0xFFC6D3C0)));
      // Pelillos blancos alrededor.
      final pelo = _t(const Color(0xFFFFFFFF), .3);
      for (final m in p.computeMetrics()) {
        for (var d = .3; d < m.length; d += .55) {
          final tg = m.getTangentForOffset(d);
          if (tg == null) continue;
          final n = Offset(-tg.vector.dy, tg.vector.dx);
          c.drawLine(tg.position, tg.position + n * .9, pelo);
        }
      }
      c.drawPath(p, _t(const Color(0xEEFFFFFF), .5));
    default: // hojas-pequenas
      final p = _lanza(Offset.zero, const Offset(5.2, 0), 1.8);
      c.drawPath(
        p,
        _g(const Rect.fromLTWH(0, -2, 5.2, 4), const [
          Color(0xFF86C963),
          Color(0xFF4C9A38),
        ]),
      );
      c.drawLine(
        Offset.zero,
        const Offset(4.6, 0),
        _t(const Color(0x77E9F7DD), .2),
      );
      c.drawPath(p, _t(const Color(0xFF2F6B25), .25));
  }
  c.restore();
}

/// Hoja redonda con cera y una muesca, mirando hacia [ang].
void _hojaRedonda(Canvas c, Offset o, double r, double ang) {
  final p = Path()
    ..moveTo(o.dx, o.dy)
    ..arcTo(
      Rect.fromCircle(center: o, radius: r),
      ang + _pi + .28,
      2 * _pi - .56,
      false,
    )
    ..close();
  c.drawPath(
    p,
    _g(
      Rect.fromCircle(center: o, radius: r),
      const [Color(0xFF5FBF5A), Color(0xFF2E8A3E)],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
  );
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-r * .3, -r * .35),
      width: r * .9,
      height: r * .45,
    ),
    _r(const Color(0x55FFFFFF)),
  );
  c.drawPath(p, _t(const Color(0xFF1F6B2E), .3));
}

void _hojaFlotante(Canvas c, Offset o, double e) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e, e * .32);
  _hojaRedonda(c, Offset.zero, 8, -_pi / 2);
  c.restore();
}

const _colorRaiz = Color(0xFFD9B98A);
const _bordeRaiz = Color(0xFF8A6A3F);

/// La raíz [id] que sale de [b]. Si hay [roca], no la atraviesa.
void _raiz(Canvas c, String id, Offset b, {double? roca}) {
  void raicilla(List<Offset> pts, double g0, double g1, [Color? color]) =>
      _rama(
        c,
        pts,
        g0,
        g1,
        color ?? _colorRaiz,
        borde: _bordeRaiz,
        brillo: g0 > 1.5,
      );

  switch (id) {
    case 'raiz-larga':
      final fondo = b.dy + 22;
      if (roca != null && fondo > roca) {
        final y = roca - .9;
        raicilla(
          [
            b,
            b + Offset(.6, (y - b.dy) * .5),
            Offset(b.dx, y),
            Offset(b.dx + 6, y + .2),
          ],
          2.6,
          1,
        );
      } else {
        raicilla(
          [
            b,
            b + const Offset(.8, 8),
            b + const Offset(-.6, 16),
            b + const Offset(.4, 22),
          ],
          2.6,
          .5,
        );
      }
      for (final (y, dx) in [
        (5.0, -4.0),
        (8.0, 4.5),
        (12.0, -3.5),
        (16.0, 3.0),
      ]) {
        if (roca != null && b.dy + y + 2 > roca) continue;
        final o = b + Offset(0, y);
        raicilla([o, o + Offset(dx * .5, 1.2), o + Offset(dx, 2.6)], .8, .3);
      }
    case 'raiz-ancha':
      for (final dx in [-21.0, -14.0, -7.0, 7.0, 14.0, 21.0]) {
        raicilla(
          [
            b,
            b + Offset(dx * .4, 1.6 + dx.abs() * .04),
            b + Offset(dx, 3 + dx.abs() * .1),
          ],
          1.4,
          .35,
        );
      }
      for (final dx in [-3.0, 3.0]) {
        raicilla([b, b + Offset(dx, 3), b + Offset(dx * 1.4, 5)], 1, .3);
      }
    case 'raiz-aire':
      for (final dx in [-6.0, -3.0, 0.0, 3.0, 6.0]) {
        final pts = [
          b,
          b + Offset(dx * .4, 4),
          b + Offset(dx, 10 - dx.abs() * .2),
        ];
        raicilla(pts, 2.4, 1.3, const Color(0xFFEFE6D4));
        // Huecos con aire.
        final s = _muestrear(pts, pasos: 3);
        for (var i = 1; i < s.length - 1; i++) {
          c.drawCircle(s[i], .45, _r(const Color(0xFFFFFFFF)));
          c.drawCircle(s[i], .45, _t(const Color(0xFFB7A88C), .15));
        }
      }
    default: // raiz-corta
      for (final dx in [-5.0, -2.5, 0.0, 2.5, 5.0]) {
        raicilla(
          [b, b + Offset(dx * .5, 3), b + Offset(dx, 6.4 - dx.abs() * .15)],
          1,
          .3,
        );
      }
  }
}

Rect _zonaRaiz(Offset b) =>
    Rect.fromLTRB(b.dx - 23, b.dy + .5, b.dx + 23, b.dy + 25);

/// Huecos de las piezas que faltan, con línea discontinua.
void _hueco(Canvas c, String lugar, Offset b, _Tallo tallo) {
  final raya = _t(const Color(0xCC475569), .45);
  final fondo = _r(const Color(0x33FFFFFF));
  switch (lugar) {
    case 'raiz':
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: b + const Offset(0, 8), width: 22, height: 14),
        const Radius.circular(4),
      );
      c.drawRRect(r, fondo);
      _discontinua(c, Path()..addRRect(r), raya);
    case 'tallo':
      final r = RRect.fromRectAndRadius(
        Rect.fromLTRB(b.dx - 3, b.dy - 26, b.dx + 3, b.dy),
        const Radius.circular(3),
      );
      c.drawRRect(r, fondo);
      _discontinua(c, Path()..addRRect(r), raya);
    case 'hojas':
      for (final a in tallo.anclas.take(4)) {
        c.save();
        c.translate(a.p.dx, a.p.dy);
        c.rotate(a.ang);
        final p = _lanza(Offset.zero, const Offset(7, 0), 2.6);
        c.drawPath(p, fondo);
        _discontinua(c, p, raya, raya: 1);
        c.restore();
      }
  }
}

/// Colores de cada flor: capullo, pétalo de la base y de la punta.
(Color, List<Color>) _coloresFlor(String tipo) => switch (tipo) {
  'cactus' => (
    const Color(0xFFF472B6),
    const [Color(0xFFFFE4EC), Color(0xFFF43F72)],
  ),
  'nenufar' => (
    const Color(0xFFFBCFE8),
    const [Color(0xFFFFFFFF), Color(0xFFF9A8D4)],
  ),
  'edelweiss' => (
    const Color(0xFFE2E8DF),
    const [Color(0xFFF8FAFC), Color(0xFFD6DDD3)],
  ),
  _ => (const Color(0xFFFDE047), const [Color(0xFFFEF9C3), Color(0xFFFACC15)]),
};

/// Flor que sale al superar la prueba: primero asoma el capullo ([capullo])
/// y después se abren los pétalos ([abre]).
void _flor(
  Canvas c,
  String tipo,
  Offset o, {
  double capullo = 1,
  double abre = 1,
}) {
  if (capullo <= 0) return;
  final (colorCapullo, colores) = _coloresFlor(tipo);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(_suaveT(capullo));
  // Sépalos verdes.
  for (final d in [-.7, .7]) {
    _petalo(c, Offset.zero, -_pi / 2 + d * (1 + abre * .6), 2.4, .8, const [
      Color(0xFF8BC56A),
      Color(0xFF4E8A38),
    ], agudo: true);
  }
  if (abre <= .02) {
    final p = _lanza(const Offset(0, .4), const Offset(0, -4.6), 1.7);
    c.drawPath(
      p,
      _g(const Rect.fromLTRB(-2, -5, 2, 1), [
        colorCapullo,
        const Color(0xFF6DAA4E),
      ]),
    );
    c.drawPath(p, _t(_osc(colorCapullo, .4), .2));
    c.restore();
    return;
  }
  final k = _suaveT(abre);
  // Cada pétalo sale cerrado hacia arriba y se abre hasta su sitio.
  void corona(int n, double largo, double ancho, {bool agudo = false}) {
    for (var i = 0; i < n; i++) {
      final fin = tipo == 'edelweiss' || tipo == ''
          ? i * 2 * _pi / n - _pi / 2
          : -_pi / 2 + (i - (n - 1) / 2) * (2.6 / (n - 1));
      final a = -_pi / 2 + (fin + _pi / 2) * (.12 + .88 * k);
      _petalo(
        c,
        Offset.zero,
        a,
        largo * (.55 + .45 * k),
        ancho,
        colores,
        agudo: agudo,
      );
    }
  }

  switch (tipo) {
    case 'cactus':
      corona(9, 6, 1.6);
      c.drawCircle(const Offset(0, -1), 1.3 * k, _r(const Color(0xFFFDE047)));
    case 'nenufar':
      c.scale(1, .72);
      corona(12, 6.4, 1.5, agudo: true);
      c.drawCircle(const Offset(0, -1.4), 1.6 * k, _r(const Color(0xFFFACC15)));
    case 'edelweiss':
      corona(8, 4.8, 1.3, agudo: true);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(_polar(i * 1.26, 1), .8 * k, _r(const Color(0xFFF4EDC6)));
      }
    default:
      corona(5, 4, 2);
      c.drawCircle(Offset.zero, 1.2 * k, _r(const Color(0xFFEA8A0C)));
  }
  c.restore();
}

/// Cuándo se estropea cada parte mientras se prueba.
double _dano(String cambio, String habitat, double t) =>
    _suaveT(switch ((cambio, habitat)) {
      ('arranca', 'viento') => _tramo(t, .2, 1),
      ('arranca', _) => _tramo(t, .47, .66),
      ('come', _) => _tramo(t, .42, .88),
      ('palida', _) => _tramo(t, .12, 1),
      ('seca', _) => _tramo(t, .38, .8),
      ('pudre', _) => _tramo(t, .25, .75),
      ('hunde', _) => _tramo(t, .08, .5),
      ('hiela', _) => _tramo(t, .68, .86),
      ('rompe', _) => _tramo(t, .48, .6),
      _ => t,
    });

/// La planta arrancada por el viento: se tambalea, sale del suelo con su
/// raíz y cae tumbada. Devuelve el giro, lo que se aparta y lo que se alza.
(double, double, double) _poseArranca(double d) {
  if (d < .35) {
    final u = d / .35;
    return (.28 * u + math.sin(u * _pi * 6) * .1 * u, 0, 0);
  }
  if (d < .72) {
    final u = _suaveT((d - .35) / .37);
    return (.28 + 1.0 * u, 13 * u, 7 * math.sin(u * _pi * .85));
  }
  final u = _suaveT((d - .72) / .28);
  final alto = 7 * math.sin(.85 * _pi);
  return (1.28 + .27 * u, 13 + 7 * u, alto + (1.6 - alto) * u);
}

/// Cuánto se mece cada tallo con el viento.
double _flexible(String? tallo) => switch (tallo) {
  'tallo-largo' => .3,
  'tallo-liso' => .17,
  'tallo-pinchos' => .12,
  'tallo-gordo' => .025,
  'tallo-cojin' => .02,
  _ => .15,
};

/// Escena de un sitio con la planta que se está montando.
///
/// [tiempo] va de 0 a 1 mientras se prueba la planta (y se queda en 1 si ya
/// se ha probado); [animando] enseña el viento, la cabra o lo que toque.
class PintorEscena extends CustomPainter {
  const PintorEscena({
    required this.habitat,
    required this.puestas,
    required this.cambios,
    required this.lugares,
    this.tiempo = 0,
    this.animando = false,
    this.superada = false,
    this.flor = '',
    this.resaltado,
    this.oscuro = false,
  });

  final String habitat;

  /// Pieza puesta en cada sitio (`raiz`, `tallo`, `hojas`).
  final Map<String, String> puestas;

  /// Cómo se estropea cada sitio.
  final Map<String, String> cambios;

  /// Sitios de la planta que se dibujan (los que faltan salen como hueco).
  final List<String> lugares;
  final double tiempo;
  final bool animando;
  final bool superada;
  final String flor;
  final String? resaltado;
  final bool oscuro;

  /// En Medio pasa un año entero.
  bool get _medio => const {'desierto', 'charca', 'montana'}.contains(habitat);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = canvas;
    final t = tiempo;
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(s);
    _fondo(c, habitat);
    if (animando) _eventoDetras(c, habitat, t, medio: _medio);
    if (oscuro) {
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(const Color(0x2E000000)),
      );
    }

    final estropea = cambios.isNotEmpty;
    final b = Offset(50, _suelo(habitat));
    final enAgua = habitat == 'charca';
    // La planta se ve más grande, salvo en la charca, donde el tallo tiene
    // que llegar justo a la superficie.
    final e = enAgua ? 1.0 : 1.25;
    final idRaiz = puestas['raiz'];
    final idTallo = puestas['tallo'];
    final idHojas = puestas['hojas'];
    final tallo = _tallo(idTallo ?? 'tallo-liso', b, enAgua: enAgua);

    double danoDe(String lugar) {
      final cambio = cambios[lugar];
      return cambio == null ? 0 : _dano(cambio, habitat, t);
    }

    final dRaiz = danoDe('raiz');
    final dTallo = danoDe('tallo');
    final dHojas = danoDe('hojas');
    final seca = [
      for (final l in const ['raiz', 'tallo', 'hojas'])
        if (cambios[l] == 'seca') danoDe(l),
    ].fold(0.0, math.max);

    // Lo que se ve en el suelo mientras pasa el año.
    if (animando && habitat == 'desierto') {
      // La lluvia moja solo la arena de arriba y enseguida se seca.
      final moja =
          7 * _suaveT(_tramo(t, .08, .2)) * (1 - _suaveT(_tramo(t, .28, .55)));
      if (moja > 0) {
        final p = Path()..moveTo(0, b.dy + 1);
        for (var x = 0.0; x <= 100; x += 5) {
          p.lineTo(x, b.dy + moja + math.sin(x * .3) * .8);
        }
        p
          ..lineTo(100, b.dy + 1)
          ..close();
        c.drawPath(p, _r(const Color(0x553B82F6)));
      }
    }
    if (animando && habitat == 'montana') {
      final nieve =
          1.8 *
          _suaveT(_tramo(t, .66, .84)) *
          (1 - _suaveT(_tramo(t, .86, .95)));
      if (nieve > 0) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-2, b.dy - nieve - 1.2, 104, nieve + 1.4),
            const Radius.circular(1),
          ),
          _r(const Color(0xF2F8FAFC)),
        );
      }
    }
    // Sombra de la planta en el suelo.
    if (!enAgua && puestas.isNotEmpty && cambios['raiz'] != 'arranca') {
      c.drawOval(
        Rect.fromCenter(
          center: b + const Offset(1.5, .3),
          width: 18,
          height: 2.4,
        ),
        _r(const Color(0x2E000000)),
      );
    }

    // Cómo se tiñe cada parte.
    Color? tinte(String lugar) {
      final propio = cambios[lugar];
      if (propio == 'pudre') return const Color(0xFF3B3424);
      if (propio == 'hiela') return const Color(0xFFCFE8FF);
      if (seca > 0) return const Color(0xFF9C7A4A);
      if (cambios['hojas'] == 'palida' && lugar != 'raiz') {
        return const Color(0xFFEDE7A6);
      }
      if (cambios['tallo'] == 'hunde' && lugar == 'hojas') {
        return const Color(0xFF2F4A3A);
      }
      return null;
    }

    double cuanto(String lugar) {
      final propio = cambios[lugar];
      if (propio == 'pudre') return .75 * danoDe(lugar);
      if (propio == 'hiela') return .6 * danoDe(lugar);
      if (seca > 0) return .72 * seca;
      if (cambios['hojas'] == 'palida') {
        return (lugar == 'hojas' ? .7 : .4) * dHojas;
      }
      if (cambios['tallo'] == 'hunde') return .55 * dTallo;
      return 0;
    }

    final caida = math.max(
      switch (cambios['hojas']) {
            'pudre' || 'hiela' || 'palida' => .55,
            _ => 0.0,
          } *
          dHojas,
      .75 * seca,
    );
    final double arrugadas =
        1 -
        math.max(.35 * seca, cambios['hojas'] == 'palida' ? .2 * dHojas : 0.0);

    // En el bosque oscuro la planta crece mientras pasan las semanas.
    final probada = superada || estropea || animando;
    final crece = habitat != 'sombra'
        ? 1.0
        : probada
        ? .55 + .45 * _suaveT(t) - (estropea ? .17 * dHojas : 0)
        : .55;

    // El viento la mece: más cuanto más largo y blando es el tallo.
    final racha = !animando
        ? 0.0
        : switch (habitat) {
            'viento' => _racha(t),
            'montana' => _racha(t, desde: .45, hasta: .66),
            _ => 0.0,
          };
    final mece =
        racha *
        _flexible(idTallo) *
        (.55 + .45 * math.sin(t * 2 * _pi * (habitat == 'viento' ? 6 : 3)));

    // Flor: capullo y pétalos que se abren; después llega una abeja.
    final (desdeFlor, abreFlor, abejaFlor) = _medio
        ? (.86, .9, .94)
        : (.6, .7, .82);
    final capullo = superada ? _tramo(t, desdeFlor, desdeFlor + .08) : 0.0;
    final abre = superada
        ? _tramo(t, abreFlor, math.min(1, abreFlor + .12))
        : 0.0;

    void pintarRaiz() {
      if (idRaiz == null) return;
      _conTinte(c, tinte('raiz'), cuanto('raiz'), () {
        _raiz(
          c,
          idRaiz,
          b,
          roca: habitat == 'desierto'
              ? b.dy + (_rocaDesierto - b.dy) / e
              : null,
        );
      });
      // El agua de la lluvia sube por las raíces que la recogen.
      if (animando && habitat == 'desierto' && cambios['raiz'] == null) {
        final sube = _tramo(t, .12, .34);
        if (sube > 0 && sube < 1) {
          for (var i = 0; i < 8; i++) {
            final lado = i.isEven ? -1.0 : 1.0;
            final u = (sube * 2.2 + i * .13) % 1;
            final inicio = b + Offset(lado * (8 + (i % 4) * 3.5), 3);
            final q = u < .55
                ? Offset.lerp(inicio, b, u / .55)!
                : Offset.lerp(b, b + const Offset(0, -16), (u - .55) / .45)!;
            c.drawCircle(q, .65, _r(const Color(0xDD3B82F6)));
            c.drawCircle(q - const Offset(.2, .2), .2, _r(Colors.white));
          }
        }
      }
    }

    void pintarArriba() {
      c.save();
      c.translate(b.dx, b.dy);
      c.rotate(mece);
      c.scale(crece);
      c.translate(-b.dx, -b.dy);
      if (idTallo != null) {
        _conTinte(c, tinte('tallo'), cuanto('tallo'), () => tallo.pintar(c));
      }
      if (idHojas != null) {
        _conTinte(c, tinte('hojas'), cuanto('hojas'), () {
          var i = 0;
          for (final a in tallo.anclas) {
            // Con el viento, cada hoja se agita un poco.
            final agita = racha * .25 * math.sin(t * 60 + i++ * 1.7);
            _hoja(
              c,
              idHojas,
              _Ancla(a.p, a.ang + agita),
              enAgua: enAgua && idTallo == 'tallo-largo',
              escala: arrugadas,
              caida: caida,
            );
          }
        });
      }
      // Manchas de podrido y escarcha.
      if (cambios['hojas'] == 'pudre' && dHojas > .2) {
        final rnd = math.Random(8);
        for (final a in tallo.anclas) {
          c.drawCircle(
            a.p + _polar(a.ang, 3 + rnd.nextDouble() * 3),
            .7 * dHojas,
            _r(const Color(0xAA1C1917)),
          );
        }
      }
      if (cambios['tallo'] == 'hiela' || cambios['hojas'] == 'hiela') {
        final hielo = math.max(
          cambios['tallo'] == 'hiela' ? dTallo : 0.0,
          cambios['hojas'] == 'hiela' ? dHojas : 0.0,
        );
        final escarcha = _t(Colors.white.withValues(alpha: .95 * hielo), .3);
        final rnd = math.Random(2);
        for (var i = 0; i < 18; i++) {
          final q = Offset(
            tallo.zona.left + rnd.nextDouble() * tallo.zona.width,
            tallo.zona.top + rnd.nextDouble() * tallo.zona.height,
          );
          final r = .5 + .5 * hielo;
          for (var k = 0; k < 3; k++) {
            final d = _polar(k * _pi / 3, r);
            c.drawLine(q - d, q + d, escarcha);
          }
        }
      }
      _flor(c, flor, tallo.cima, capullo: capullo, abre: abre);
      c.restore();
    }

    // La cabra se come la planta de arriba abajo.
    final corte = cambios['tallo'] == 'come'
        ? tallo.cima.dy - 6 + dTallo * (b.dy - tallo.cima.dy + 3)
        : null;
    // El viento rompe el tallo por la mitad.
    final rompe = cambios['tallo'] == 'rompe' ? dTallo : 0.0;

    void pintarPlanta() {
      pintarRaiz();
      if (corte != null) {
        c.save();
        c.clipRect(Rect.fromLTRB(-50, corte, 150, altoEscena + 40));
        pintarArriba();
        c.restore();
        if (dTallo > .05) {
          // Mordisco en lo que queda.
          c.drawOval(
            Rect.fromCenter(center: Offset(b.dx, corte), width: 2.6, height: 1),
            _r(const Color(0xFFE7D9B0)),
          );
        }
      } else if (rompe > 0) {
        final y = b.dy - (b.dy - tallo.cima.dy) * .45;
        c.save();
        c.clipRect(Rect.fromLTRB(-50, y, 150, altoEscena + 40));
        pintarArriba();
        c.restore();
        c.save();
        c.translate(b.dx, y);
        // Si además la arranca, la punta rota se dobla hacia arriba para no
        // hundirse en el suelo al caer tumbada.
        c.rotate((cambios['raiz'] == 'arranca' ? -.55 : 1.45) * rompe);
        c.translate(-b.dx, -y);
        c.clipRect(Rect.fromLTRB(-50, -40, 150, y));
        pintarArriba();
        c.restore();
        // Astillas en la rotura.
        final astilla = _t(const Color(0xFFDCE8C8), .35);
        for (final d in [-.8, 0.0, .8]) {
          c.drawLine(
            Offset(b.dx + d * .6, y),
            Offset(b.dx + d * 1.2, y - 1.2),
            astilla,
          );
        }
      } else {
        pintarArriba();
      }
    }

    c.save();
    c.translate(b.dx, b.dy);
    c.scale(e);
    c.translate(-b.dx, -b.dy);
    if (cambios['raiz'] == 'arranca') {
      final (giro, aparta, alza) = _poseArranca(dRaiz);
      if (dRaiz > .35) {
        // El hoyo que deja en el suelo.
        c.drawOval(
          Rect.fromCenter(
            center: b + const Offset(0, .6),
            width: 8,
            height: 2.4,
          ),
          _r(const Color(0xFF3B2A1D)),
        );
      }
      c.save();
      c.translate(b.dx + aparta, b.dy - alza);
      c.rotate(giro);
      c.translate(-b.dx, -b.dy);
      pintarPlanta();
      c.restore();
      // Terrones que salen volando.
      final vuelo = _tramo(dRaiz, .35, .75);
      if (animando && vuelo > 0 && vuelo < 1) {
        for (var i = 0; i < 8; i++) {
          final v = Offset(-6 + i * 2.2, -9 - (i % 3) * 3);
          final q = b + v * vuelo + Offset(0, 22 * vuelo * vuelo);
          c.drawCircle(q, .7 + (i % 3) * .25, _r(const Color(0xFF7A5232)));
        }
      }
    } else {
      pintarPlanta();
    }

    // Hojas secas o trocitos que caen mientras se prueba.
    if (animando) {
      final caen = <(double, Color)>[
        if (corte != null) (.45, const Color(0xFF6BA34A)),
        if (seca > .5) (.6, const Color(0xFFB08A50)),
      ];
      for (final (desde, color) in caen) {
        for (var i = 0; i < 5; i++) {
          final u = _tramo(t, desde + i * .06, desde + i * .06 + .3);
          if (u <= 0 || u >= 1) continue;
          final arriba = corte ?? tallo.cima.dy + 6;
          final q = Offset(
            b.dx + math.sin(i * 2.1) * 6 + math.sin(u * 8 + i) * 1.5,
            arriba + u * (b.dy - arriba),
          );
          c.save();
          c.translate(q.dx, q.dy);
          c.rotate(u * 7 + i);
          c.drawPath(
            _lanza(const Offset(-1.3, 0), const Offset(1.3, 0), .7),
            _r(color.withValues(alpha: 1 - u * .4)),
          );
          c.restore();
        }
      }
    }

    // Nieve encima de la planta en invierno.
    if (animando && habitat == 'montana') {
      final copo =
          _suaveT(_tramo(t, .7, .84)) * (1 - _suaveT(_tramo(t, .86, .95)));
      if (copo > 0 && cambios['tallo'] != 'rompe') {
        c.drawOval(
          Rect.fromCenter(
            center: tallo.cima + const Offset(0, .6),
            width: 8 + 6 * copo,
            height: 1.6 * copo,
          ),
          _r(const Color(0xF2FFFFFF)),
        );
      }
    }

    // Lo que aún falta por poner.
    for (final lugar in lugares) {
      if (!puestas.containsKey(lugar)) _hueco(c, lugar, b, tallo);
    }

    if (enAgua) {
      // El agua por delante de lo sumergido.
      c.drawRect(
        Rect.fromLTRB(-50, _aguaCharca + .6, 150, b.dy),
        _r(const Color(0x1F2B7AA3)),
      );
    }

    final r = resaltado;
    if (r != null) {
      final zona = switch (r) {
        'raiz' => _zonaRaiz(b),
        'tallo' => tallo.zona.inflate(2),
        _ => Rect.fromLTRB(b.dx - 26, tallo.cima.dy - 9, b.dx + 26, b.dy - 3),
      };
      final rr = RRect.fromRectAndRadius(zona, const Radius.circular(4));
      c.drawRRect(rr, _r(const Color(0x40FDE047)));
      c.drawRRect(rr, _t(const Color(0xFFF59E0B), .7));
    }

    // La abeja llega a la flor.
    final abeja = superada ? _tramo(t, abejaFlor, 1) : 0.0;
    if (abeja > 0) {
      final destino = tallo.cima + const Offset(3.4, -4);
      final q =
          Offset.lerp(const Offset(118, -4), destino, _suaveT(abeja))! +
          Offset(0, math.sin(t * 30) * .6);
      _abeja(c, q, t);
    }
    c.restore();

    if (animando) {
      _eventoDelante(c, habitat, t, estropea: estropea, medio: _medio);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(PintorEscena old) =>
      old.habitat != habitat ||
      !_mismo(old.puestas, puestas) ||
      !_mismo(old.cambios, cambios) ||
      old.lugares.join() != lugares.join() ||
      old.tiempo != tiempo ||
      old.animando != animando ||
      old.superada != superada ||
      old.flor != flor ||
      old.resaltado != resaltado ||
      old.oscuro != oscuro;
}

bool _mismo(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Una pieza suelta de la bandeja, en un cuadro.
class PintorPieza extends CustomPainter {
  const PintorPieza(this.pieza);

  final String pieza;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final lado = math.min(size.width, size.height);
    c.save();
    c.translate((size.width - lado) / 2, (size.height - lado) / 2);
    c.scale(lado / 46);
    final lugar = pieza.split('-').first;
    switch (lugar) {
      case 'raiz':
        // Un poco de tierra arriba, para ver que va debajo.
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6, 4, 34, 4),
            const Radius.circular(2),
          ),
          _r(const Color(0xFFB58A5E)),
        );
        final e = switch (pieza) {
          'raiz-corta' => 2.6,
          'raiz-aire' => 2.2,
          'raiz-larga' => 1.4,
          _ => 1.0,
        };
        c.save();
        c.translate(23, 7);
        c.scale(e);
        c.translate(-23, -7);
        _raiz(c, pieza, const Offset(23, 7));
        c.restore();
      case 'tallo':
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 41, 26, 3),
            const Radius.circular(1.5),
          ),
          _r(const Color(0xFFB58A5E)),
        );
        final e = switch (pieza) {
          'tallo-cojin' => 1.5,
          'tallo-gordo' => 1.4,
          'tallo-largo' => 1.05,
          _ => 1.3,
        };
        final b = Offset(pieza == 'tallo-largo' ? 15 : 23, 42);
        c.save();
        c.translate(b.dx, b.dy);
        c.scale(e);
        c.translate(-b.dx, -b.dy);
        _tallo(pieza, b).pintar(c);
        c.restore();
      default:
        // Una ramita con tres hojas.
        final o = const Offset(23, 34);
        c.drawLine(o + const Offset(0, 8), o, _t(_verdeTallo, .9));
        final e = switch (pieza) {
          'hojas-grandes' => 1.1,
          'hojas-flotantes' => 1.6,
          'hojas-pelos' => 2.4,
          _ => 2.8,
        };
        for (final a in [
          _Ancla(o, -_pi / 2),
          _Ancla(o + const Offset(0, 3), -_pi + .6),
          _Ancla(o + const Offset(0, 3), -.6),
        ]) {
          _hoja(c, pieza, a, escala: e);
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(PintorPieza old) => old.pieza != pieza;
}

/// Un sitio en pequeño, para elegir dónde vive una planta.
class PintorSitio extends CustomPainter {
  const PintorSitio(this.habitat, {this.oscuro = false});

  final String habitat;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final s = size.width / 100;
    canvas.scale(s);
    canvas.translate(0, (size.height / s - altoEscena) / 2);
    _fondo(canvas, habitat);
    if (oscuro) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(const Color(0x2E000000)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorSitio old) =>
      old.habitat != habitat || old.oscuro != oscuro;
}

// ── Plantas de Difícil ───────────────────────────────────────────────────

/// Zona de cada parte de las plantas de Difícil, en un cuadro de 100 × 100.
Map<String, Rect> zonasEjemplar(String planta) => switch (planta) {
  'drosera' => const {
    'hojas': Rect.fromLTRB(16, 28, 84, 76),
    'tallo': Rect.fromLTRB(46, 14, 60, 34),
    'raiz': Rect.fromLTRB(40, 76, 60, 88),
  },
  'salicornia' => const {
    'tallo': Rect.fromLTRB(24, 12, 76, 66),
    'hojas': Rect.fromLTRB(32, 24, 68, 52),
    'raiz': Rect.fromLTRB(34, 66, 66, 88),
  },
  _ => const {
    'tallo': Rect.fromLTRB(18, 4, 82, 40),
    'hojas': Rect.fromLTRB(26, 10, 74, 34),
    'raiz': Rect.fromLTRB(42, 40, 58, 98),
  },
};

/// Una planta de verdad, prensada en su pliego. Con [observando] se mira de
/// cerca esa parte (raíz, tallo u hojas) con la lupa; [parte] la resalta.
class PintorEjemplar extends CustomPainter {
  const PintorEjemplar({
    required this.planta,
    this.observando,
    this.parte,
    this.oscuro = false,
  });

  final String planta;
  final String? observando;
  final String? parte;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final lado = math.min(size.width, size.height);
    c.save();
    c.translate((size.width - lado) / 2, (size.height - lado) / 2);
    c.scale(lado / 100);
    // El pliego: papel grueso con fibras, alguna mancha de los años y su
    // etiqueta en una esquina.
    final hoja = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 2, 94, 96),
      const Radius.circular(2.5),
    );
    c.drawRRect(hoja.shift(const Offset(.8, 1)), _r(const Color(0x33000000)));
    c.drawRRect(
      hoja,
      _g(
        hoja.outerRect,
        oscuro
            ? const [Color(0xFFEDE5D0), Color(0xFFDCD2B8)]
            : const [Color(0xFFFDF9EE), Color(0xFFF3EAD3)],
        desde: Alignment.topLeft,
        hasta: Alignment.bottomRight,
      ),
    );
    final rnd = math.Random(planta.length * 31);
    final fibra = _t(const Color(0x14806A3F), .25);
    for (var i = 0; i < 46; i++) {
      final q = Offset(5 + rnd.nextDouble() * 90, 4 + rnd.nextDouble() * 92);
      c.drawLine(
        q,
        q + _polar(rnd.nextDouble() * _pi, 1.5 + rnd.nextDouble() * 2),
        fibra,
      );
    }
    for (final (q, r) in [
      (const Offset(12, 90), 1.6),
      (const Offset(88, 12), 1.1),
      (const Offset(20, 10), .8),
    ]) {
      c.drawCircle(q, r, _r(const Color(0x14A16207)));
    }
    c.drawRRect(hoja, _t(const Color(0xFFD6CBB0), .5));
    _etiqueta(c);
    switch (planta) {
      case 'drosera':
        _drosera(c);
      case 'salicornia':
        _salicornia(c);
      default:
        _retama(c);
    }
    final p = parte;
    if (p != null) {
      final zona = zonasEjemplar(planta)[p];
      if (zona != null) {
        final rr = RRect.fromRectAndRadius(zona, const Radius.circular(4));
        c.drawRRect(rr, _r(const Color(0x33FDE047)));
        _discontinua(
          c,
          Path()..addRRect(rr),
          _t(const Color(0xFFD97706), .8),
          raya: 2.2,
        );
      }
    }
    final mirando = observando;
    if (mirando != null) _lupa(c, mirando);
    c.restore();
  }

  void _celo(Canvas c, Offset o, double ang) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ang);
    c.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 9, height: 3),
      _r(const Color(0x88F5EFD8)),
    );
    c.restore();
  }

  /// Etiqueta del pliego, con renglones (sin texto que dé pistas).
  void _etiqueta(Canvas c) {
    const zona = Rect.fromLTWH(68, 85, 25, 10);
    c.drawRect(zona.shift(const Offset(.4, .5)), _r(const Color(0x22000000)));
    c.drawRect(zona, _r(const Color(0xFFFFFDF7)));
    c.drawRect(zona, _t(const Color(0xFF9C8B6A), .3));
    c.drawLine(
      const Offset(68, 88),
      const Offset(93, 88),
      _t(const Color(0xFF9C8B6A), .25),
    );
    final renglon = _t(const Color(0x667C6A4A), .45);
    for (final (y, largo) in [(86.6, 14.0), (90.0, 20.0), (92.8, 12.0)]) {
      c.drawLine(Offset(70, y), Offset(70 + largo, y), renglon);
    }
  }

  /// Hoja de drosera: un rabillo y una cuchara cubierta de pelillos con
  /// gotas pegajosas.
  void _hojaDrosera(
    Canvas c,
    Offset base,
    double ang,
    double largo, {
    bool mosquito = false,
  }) {
    final cuello = base + _polar(ang, largo);
    _rama(
      c,
      [
        base,
        base + _polar(ang, largo * .5) + _polar(ang + _pi / 2, .4),
        cuello,
      ],
      .9,
      .6,
      const Color(0xFF9DB45A),
      brillo: false,
    );
    c.save();
    c.translate(cuello.dx, cuello.dy);
    c.rotate(ang);
    const centro = Offset(2.6, 0);
    // Pelillos del borde, largos, con su gota en la punta.
    for (var i = 0; i < 18; i++) {
      final a = -_pi * .85 + i * (_pi * 1.7) / 17;
      final borde = centro + Offset(math.cos(a) * 3, math.sin(a) * 2.3);
      final fin = borde + _polar(a, 1.6 + (i % 2) * .5);
      c.drawLine(borde, fin, _t(const Color(0xFFC81E1E), .3));
      c.drawCircle(fin, .5, _r(const Color(0xCCDFF3FF)));
      c.drawCircle(fin, .5, _t(const Color(0x669AC7E6), .1));
      c.drawCircle(
        fin - const Offset(.16, .16),
        .16,
        _r(const Color(0xFFFFFFFF)),
      );
    }
    // La cuchara.
    final cuchara = Rect.fromCenter(center: centro, width: 6.2, height: 4.8);
    c.drawOval(
      cuchara,
      _g(
        cuchara,
        const [Color(0xFFB9C862), Color(0xFFD0603A), Color(0xFFA8281E)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawOval(cuchara, _t(const Color(0xFF7F1D1D), .2));
    // Pelillos cortos por encima de la cuchara.
    for (final (dx, dy) in [
      (1.4, -1.0),
      (2.6, -1.4),
      (3.8, -.8),
      (1.6, .9),
      (2.8, 1.2),
      (3.9, .5),
      (2.4, 0.0),
    ]) {
      final q = Offset(dx, dy);
      c.drawCircle(q, .38, _r(const Color(0xFFB91C1C)));
      c.drawCircle(q, .26, _r(const Color(0xCCE0F2FE)));
    }
    c.restore();
    if (mosquito) _mosquito(c, cuello + _polar(ang, 2.8), .9);
  }

  void _mosquito(Canvas c, Offset o, double e) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(e);
    c.drawOval(
      Rect.fromCenter(center: const Offset(-1.6, -1.2), width: 3, height: 1.4),
      _r(const Color(0x99E0F2FE)),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(1.6, -1.2), width: 3, height: 1.4),
      _r(const Color(0x99E0F2FE)),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 1.2, height: 3.4),
      _r(const Color(0xFF374151)),
    );
    final pata = _t(const Color(0xFF374151), .18);
    for (final d in [-1.0, 1.0]) {
      c.drawLine(const Offset(0, .3), Offset(d * 2.2, 1.6), pata);
      c.drawLine(const Offset(0, -.2), Offset(d * 2.4, .2), pata);
    }
    c.restore();
  }

  /// Florecilla de cinco pétalos.
  void _florecilla(Canvas c, Offset o, double r, Color color) {
    for (var i = 0; i < 5; i++) {
      final p = o + _polar(i * 1.257 - _pi / 2, r * .9);
      c.drawCircle(p, r * .75, _r(color));
      c.drawCircle(p, r * .75, _t(const Color(0x33A8A29E), .12));
    }
    c.drawCircle(o, r * .45, _r(const Color(0xFFFDE68A)));
  }

  void _drosera(Canvas c) {
    const base = Offset(50, 62);
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(1.6);
    c.translate(-base.dx, -base.dy);
    // Un poco del musgo empapado en el que vivía.
    _musgo(c, base + const Offset(0, 5.4), 22, 3.4, const Color(0xFF93B552));
    // Raíces cortas, finas y oscuras.
    for (final (dx, largo) in [
      (-5.0, 12.0),
      (-2.4, 15.0),
      (.6, 13.0),
      (3.4, 15.0),
      (6.0, 11.0),
    ]) {
      _rama(
        c,
        [
          base + const Offset(0, 3),
          base + Offset(dx * .4, largo * .55),
          base + Offset(dx, largo),
        ],
        .7,
        .25,
        const Color(0xFF5B3A22),
        brillo: false,
      );
    }
    // Tallito de la flor, que se enrolla en la punta.
    _rama(
      c,
      [
        base,
        base + const Offset(1, -12),
        base + const Offset(3, -23),
        base + const Offset(5.4, -26),
      ],
      1,
      .6,
      const Color(0xFF9DB45A),
    );
    for (final (dx, dy, abierta) in [
      (1.6, -15.5, true),
      (2.2, -19.5, true),
      (3.4, -23.4, false),
      (5.4, -26.2, false),
    ]) {
      final o = base + Offset(dx, dy);
      if (abierta) {
        _florecilla(c, o + const Offset(1.3, 0), 1, const Color(0xFFFFF5F7));
      } else {
        c.drawOval(
          Rect.fromCenter(
            center: o + const Offset(.8, 0),
            width: 1.4,
            height: 1.9,
          ),
          _r(const Color(0xFFC3D08E)),
        );
      }
    }
    // Las hojas en corro, extendidas sobre el papel.
    for (var i = 0; i < 9; i++) {
      final ang = -_pi + .2 + i * (_pi - .4) / 8;
      _hojaDrosera(c, base, ang, 7 + (i % 2) * 3.4, mosquito: i == 6);
    }
    _hojaDrosera(c, base, .45, 6.4);
    _hojaDrosera(c, base, _pi - .45, 6.4);
    _celo(c, base + const Offset(0, 7), .1);
    c.restore();
  }

  /// Trocito carnoso de salicornia, de [a] a [b] y de grosor [g].
  void _artejo(Canvas c, Offset a, Offset b, double g, Color color) {
    final eje = b - a;
    final largo = eje.distance;
    c.save();
    c.translate(a.dx, a.dy);
    c.rotate(math.atan2(eje.dy, eje.dx) + _pi / 2);
    // Ahora el trozo va de (0, 0) hacia arriba, a (0, -largo).
    final cuerpo = Path()
      ..moveTo(-g * .42, 0)
      ..cubicTo(-g * .62, -largo * .3, -g * .62, -largo * .7, -g * .5, -largo)
      ..lineTo(g * .5, -largo)
      ..cubicTo(g * .62, -largo * .7, g * .62, -largo * .3, g * .42, 0)
      ..close();
    c.drawPath(
      cuerpo,
      _g(
        Rect.fromLTRB(-g * .6, -largo, g * .6, 0),
        [Color.lerp(color, Colors.white, .3)!, color, _osc(color, .25)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawPath(cuerpo, _t(_osc(color, .45), .2));
    // Brillo de algo lleno de agua.
    c.drawLine(
      Offset(-g * .28, -largo * .2),
      Offset(-g * .3, -largo * .75),
      _t(const Color(0x77FFFFFF), g * .14),
    );
    // Junta con dos escamitas: lo que queda de sus hojas.
    final junta = _osc(color, .35);
    c.drawLine(Offset(-g * .5, -largo), Offset(g * .5, -largo), _t(junta, .3));
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(d * g * .5, -largo + .2)
          ..lineTo(d * (g * .5 + .7), -largo - .9)
          ..lineTo(d * g * .3, -largo - .2)
          ..close(),
        _r(junta),
      );
    }
    c.restore();
  }

  /// Rama de salicornia hecha de artejos que se afinan.
  void _segmentos(Canvas c, List<Offset> pts, double g0, double g1) {
    for (var i = 0; i < pts.length - 1; i++) {
      final t = i / (pts.length - 1);
      final g = g0 + (g1 - g0) * t;
      final color = Color.lerp(
        const Color(0xFFA8473A),
        t > .6 ? const Color(0xFF8CC255) : const Color(0xFF6DB54A),
        math.min(1, t * 2.2),
      )!;
      _artejo(c, pts[i], pts[i + 1], g, color);
    }
  }

  void _salicornia(Canvas c) {
    const base = Offset(50, 68);
    // Barro con costra de sal entre las raíces.
    final barro = Rect.fromCenter(
      center: base + const Offset(0, 9),
      width: 32,
      height: 15,
    );
    c.drawOval(barro, _g(barro, const [Color(0xFF8A8478), Color(0xFF55504A)]));
    _grano(
      c,
      barro.deflate(3),
      const [Color(0x33000000), Color(0x22FFFFFF)],
      n: 30,
      semilla: 61,
      tam: .3,
    );
    for (final (dx, dy, w) in [
      (-8.0, 4.0, 7.0),
      (5.0, 3.4, 9.0),
      (-2.0, 12.0, 6.0),
      (9.0, 10.0, 5.0),
    ]) {
      final q = base + Offset(dx, dy);
      c.drawPath(
        _cerrada([
          q + Offset(-w / 2, 0),
          q + Offset(-w / 5, -.8),
          q + Offset(w / 3, -.6),
          q + Offset(w / 2, .2),
          q + Offset(0, .8),
        ]),
        _r(const Color(0xEEFFFFFF)),
      );
    }
    for (final dx in [-7.0, -3.0, 1.0, 4.0, 7.0]) {
      _rama(
        c,
        [base, base + Offset(dx * .5, 6), base + Offset(dx, 13)],
        1,
        .35,
        _colorRaiz,
        borde: _bordeRaiz,
        brillo: false,
      );
    }
    // Tallo principal y ramas, hechos de trocitos.
    final principal = [
      for (var i = 0; i <= 9; i++)
        base + Offset(math.sin(i * .5) * .8, -i * 5.4),
    ];
    for (final (desde, lado, n) in [
      (2, -1.0, 5),
      (3, 1.0, 5),
      (5, -1.0, 4),
      (6, 1.0, 3),
      (7, -1.0, 2),
    ]) {
      final o = principal[desde];
      final pts = [
        for (var i = 0; i <= n; i++)
          o +
              Offset(
                lado * (i * 3.3 - i * i * .12),
                -i * 3.6 - math.max(0, i - 1) * .8,
              ),
      ];
      _segmentos(c, pts, 3.4, 2.1);
    }
    _segmentos(c, principal, 4.6, 2.6);
    _celo(c, base + const Offset(0, -12), -.15);
  }

  void _retama(Canvas c) {
    const base = Offset(50, 42);
    // Raíz muy larga, con raicillas, que sigue fuera del pliego.
    _rama(
      c,
      [
        base,
        base + const Offset(.8, 18),
        base + const Offset(-.6, 38),
        base + const Offset(.3, 55),
      ],
      3.2,
      1.2,
      _colorRaiz,
      borde: _bordeRaiz,
    );
    for (final (y, dx) in [
      (6.0, -6.0),
      (11.0, 5.0),
      (19.0, -5.0),
      (27.0, 4.0),
      (36.0, -3.5),
      (45.0, 3.0),
    ]) {
      final o = base + Offset(0, y);
      _rama(
        c,
        [o, o + Offset(dx * .5, 1.6), o + Offset(dx, 3.6)],
        .9,
        .25,
        _colorRaiz,
        borde: _bordeRaiz,
        brillo: false,
      );
      final pelo = _t(const Color(0x88A0805A), .12);
      for (var k = 1; k <= 3; k++) {
        final q = o + Offset(dx * k / 4, 1.6 * k / 2);
        c.drawLine(q, q + Offset(0, .9), pelo);
      }
    }
    // Cepa leñosa.
    _rama(
      c,
      [base + const Offset(0, 2), base + const Offset(.3, -3)],
      3.6,
      3,
      const Color(0xFF7C5A3A),
      brillo: false,
    );
    // Varas finas, verdes y largas, con estrías.
    for (var i = 0; i < 13; i++) {
      final k = (i - 6) / 6;
      final a = -_pi / 2 + k * .62;
      final largo = 37 - k.abs() * 9;
      final fin = base + _polar(a, largo) + Offset(k * 3, k.abs() * 4);
      final medio = base + _polar(a, largo * .55) + Offset(k * .6, 0);
      final inicio = base + const Offset(0, -2.6);
      final verde = Color.lerp(
        const Color(0xFF7FA650),
        const Color(0xFF94B865),
        (i % 3) / 2,
      )!;
      _rama(c, [inicio, medio, fin], 1.3, .5, verde, brillo: false);
      c.drawPath(_linea([inicio, medio, fin]), _t(_osc(verde, .3), .15));
      // Alguna hojita diminuta y racimos de flores blancas.
      if (i % 4 == 1) {
        final q = Offset.lerp(medio, fin, .2)!;
        c.drawOval(
          Rect.fromCenter(
            center: q + const Offset(1, 0),
            width: 1.8,
            height: .8,
          ),
          _r(const Color(0xFF8DBF5E)),
        );
      }
      if (i.isEven) {
        for (final f in [.62, .78]) {
          final q = Offset.lerp(medio, fin, f)!;
          _florRetama(c, q + Offset(k >= 0 ? .9 : -.9, 0), k >= 0);
        }
      }
    }
    _celo(c, base + const Offset(0, -10), .2);
    // Doblez: la raíz sigue más abajo.
    _discontinua(
      c,
      Path()
        ..moveTo(50.3, 96)
        ..lineTo(50.3, 99),
      _t(const Color(0xFF8A6A3F), .5),
      raya: .8,
    );
  }

  /// Flor de retama: blanca, con forma de mariposa.
  void _florRetama(Canvas c, Offset o, bool derecha) {
    final d = derecha ? 1.0 : -1.0;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(1.5);
    c.translate(-o.dx, -o.dy);
    c.drawCircle(o + Offset(-d * .5, .2), .45, _r(const Color(0xFF8A6A3F)));
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .2, -.4), width: 1.6, height: 1.8),
      _r(const Color(0xFFFFFFFF)),
    );
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .6, .4), width: 1.6, height: .9),
      _r(const Color(0xFFF5F5F4)),
    );
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .2, -.4), width: 1.6, height: 1.8),
      _t(const Color(0x55A8A29E), .12),
    );
    c.restore();
  }

  /// Dónde se pone la lupa y qué punto de la planta mira, para cada parte.
  static (Offset, Offset) _sitioLupa(String planta, String lugar) =>
      switch ((planta, lugar)) {
        ('drosera', 'raiz') => (const Offset(79, 79), const Offset(50, 82)),
        ('drosera', 'tallo') => (const Offset(22, 21), const Offset(54, 25)),
        ('drosera', _) => (const Offset(79, 21), const Offset(67, 47)),
        ('salicornia', 'raiz') => (const Offset(79, 79), const Offset(57, 79)),
        ('salicornia', 'tallo') => (const Offset(21, 22), const Offset(49, 45)),
        ('salicornia', _) => (const Offset(80, 22), const Offset(60, 37)),
        (_, 'raiz') => (const Offset(78, 70), const Offset(51, 80)),
        (_, 'tallo') => (const Offset(22, 70), const Offset(38, 18)),
        _ => (const Offset(78, 70), const Offset(56, 22)),
      };

  void _lupa(Canvas c, String lugar) {
    final (centro, mira) = _sitioLupa(planta, lugar);
    const r = 17.0;
    // Círculo en la parte que se mira y cordón hasta la lupa.
    c.drawCircle(mira, 4.2, _r(const Color(0x33FDE047)));
    c.drawCircle(mira, 4.2, _t(const Color(0xFFD97706), .7));
    final dir = centro - mira;
    final unidad = dir / dir.distance;
    c.drawLine(
      mira + unidad * 4.2,
      centro - unidad * r,
      _t(const Color(0x99475569), .5),
    );
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: r)));
    c.drawCircle(centro, r, _r(const Color(0xFFFFFDF6)));
    c.translate(centro.dx, centro.dy);
    switch ((planta, lugar)) {
      case ('drosera', 'raiz'):
        _cercaRaizDrosera(c, r);
      case ('drosera', 'tallo'):
        _cercaTalloDrosera(c, r);
      case ('drosera', _):
        _cercaHojaDrosera(c, r);
      case ('salicornia', 'raiz'):
        _cercaRaizSalicornia(c, r);
      case ('salicornia', 'tallo'):
        _cercaTalloSalicornia(c, r);
      case ('salicornia', _):
        _cercaHojasSalicornia(c, r);
      case (_, 'raiz'):
        _cercaRaizRetama(c, r);
      case (_, 'tallo'):
        _cercaTalloRetama(c, r);
      default:
        _cercaHojasRetama(c, r);
    }
    c.restore();
    // Reflejo del cristal y aro de la lupa.
    c.drawArc(
      Rect.fromCircle(center: centro, radius: r - 3),
      3.6,
      .9,
      false,
      _t(const Color(0x88FFFFFF), 1.4),
    );
    c.drawCircle(centro, r, _t(const Color(0xFF334155), 1.8));
    c.drawCircle(centro, r - 1.1, _t(const Color(0x55FFFFFF), .6));
    final mango = centro + _polar(.8, r + .8);
    c.drawLine(
      mango,
      mango + _polar(.8, 7),
      _t(const Color(0xFF334155), 3)..strokeCap = StrokeCap.round,
    );
  }

  // ── Vistas de cerca (centradas en 0,0, radio r) ──────────────────────────

  void _cercaRaizDrosera(Canvas c, double r) {
    // Musgo empapado: cabecitas en estrella con agua brillando entre ellas.
    c.drawCircle(Offset.zero, r, _r(const Color(0xFF3F6A2C)));
    final rnd = math.Random(4);
    for (var i = 0; i < 26; i++) {
      final q = Offset(rnd.nextDouble() * 36 - 18, rnd.nextDouble() * 36 - 18);
      final rr = 2.2 + rnd.nextDouble() * 1.6;
      final tono = Color.lerp(
        const Color(0xFF7FA84A),
        const Color(0xFFC2CF72),
        rnd.nextDouble(),
      )!;
      for (var k = 0; k < 6; k++) {
        final a = k * _pi / 3 + rnd.nextDouble() * .3;
        c.drawPath(
          _lanza(q, q + _polar(a, rr), rr * .28),
          _r(k.isEven ? tono : _osc(tono, .12)),
        );
      }
      c.drawCircle(q, rr * .25, _r(_osc(tono, .25)));
    }
    for (final (q, rr) in [
      (const Offset(-7, 6), 1.5),
      (const Offset(5, -2), 1.2),
      (const Offset(9, 9), 1.4),
      (const Offset(-2, 12), 1.0),
      (const Offset(-10, -6), 1.1),
      (const Offset(2, 4), .9),
    ]) {
      c.drawCircle(q, rr, _r(const Color(0xCC7DD3FC)));
      c.drawCircle(q, rr, _t(const Color(0x880284C7), .15));
      c.drawCircle(
        q - Offset(rr * .35, rr * .35),
        rr * .3,
        _r(const Color(0xFFFFFFFF)),
      );
    }
    // Unas pocas raíces finas y cortas.
    for (final dx in [-4.0, 1.0, 5.0]) {
      _rama(
        c,
        [Offset(dx * .3, -r), Offset(dx * .7, -6), Offset(dx, 3)],
        .9,
        .3,
        const Color(0xFF5B3A22),
        brillo: false,
      );
    }
  }

  void _cercaTalloDrosera(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF1F7E6)));
    c.scale(1.7);
    c.translate(0, 2);
    // Un rabillo fino con capullos y flores blancas.
    _rama(
      c,
      const [Offset(-2, 18), Offset(-1, 4), Offset(2, -8)],
      1.2,
      .9,
      const Color(0xFF8FB04A),
    );
    for (final (q, abierta) in [
      (const Offset(2.4, -9), true),
      (const Offset(-2.6, -3), true),
      (const Offset(3.6, 2), false),
    ]) {
      if (abierta) {
        for (var i = 0; i < 5; i++) {
          final p = q + _polar(i * 1.257 - _pi / 2, 2.1);
          c.drawCircle(p, 1.7, _r(const Color(0xFFFFFFFF)));
          c.drawCircle(p, 1.7, _t(const Color(0xFFD6D3D1), .2));
        }
        c.drawCircle(q, 1, _r(const Color(0xFFFDE68A)));
      } else {
        c.drawOval(
          Rect.fromCenter(center: q, width: 2, height: 3),
          _r(const Color(0xFFB5C98A)),
        );
      }
    }
  }

  void _cercaHojaDrosera(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFEFF6E4)));
    c.scale(2.3);
    c.translate(-.6, 1);
    // El rabillo que llega desde abajo.
    _rama(
      c,
      const [Offset(-4, 9), Offset(-2.4, 5), Offset(-1.4, 2.6)],
      1.1,
      .9,
      const Color(0xFF9DB45A),
      brillo: false,
    );
    const centro = Offset(.4, -.6);
    // Pelillos largos: los de cerca del mosquito se doblan hacia él.
    for (var i = 0; i < 20; i++) {
      final a = i * _pi / 10;
      final borde = centro + Offset(math.cos(a) * 3.4, math.sin(a) * 2.8);
      final fuera = borde + _polar(a, 2.6);
      final cerca = (a - 5.2).abs() < 1.1 || (a - 5.2 + 2 * _pi).abs() < 1.1;
      final fin = cerca ? Offset.lerp(fuera, centro, .55)! : fuera;
      final pelo = Path()
        ..moveTo(borde.dx, borde.dy)
        ..quadraticBezierTo(fuera.dx, fuera.dy, fin.dx, fin.dy);
      c.drawPath(pelo, _t(const Color(0xFFC81E1E), .32));
      c.drawCircle(fin, .62, _r(const Color(0xCCDFF3FF)));
      c.drawCircle(fin, .62, _t(const Color(0x669AC7E6), .1));
      c.drawCircle(fin - const Offset(.2, .2), .2, _r(const Color(0xFFFFFFFF)));
    }
    final cuchara = Rect.fromCenter(center: centro, width: 7, height: 5.8);
    c.drawOval(
      cuchara,
      _g(cuchara, const [
        Color(0xFFB9C862),
        Color(0xFFD0603A),
        Color(0xFFA8281E),
      ]),
    );
    c.drawOval(cuchara, _t(const Color(0xFF7F1D1D), .15));
    for (var i = 0; i < 9; i++) {
      final q = centro + _polar(i * 2.4, 1 + (i % 3) * .7);
      c.drawCircle(q, .34, _r(const Color(0xFFB91C1C)));
      c.drawCircle(q, .22, _r(const Color(0xCCE0F2FE)));
    }
    _mosquito(c, centro + const Offset(1.2, -1), 1.1);
  }

  void _cercaRaizSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFF7A7468)));
    // Grietas del barro al secarse.
    final grieta = _t(const Color(0xFF57534E), .5);
    c.drawPath(
      Path()
        ..moveTo(-r, 4)
        ..lineTo(-6, 2)
        ..lineTo(-2, 8)
        ..lineTo(6, 6)
        ..lineTo(r, 10),
      grieta,
    );
    final rnd = math.Random(9);
    for (var i = 0; i < 24; i++) {
      final q = Offset(rnd.nextDouble() * 30 - 15, rnd.nextDouble() * 30 - 15);
      final l = 1.2 + rnd.nextDouble() * 1.6;
      c.save();
      c.translate(q.dx, q.dy);
      c.rotate(rnd.nextDouble());
      final cubo = Rect.fromCenter(center: Offset.zero, width: l, height: l);
      c.drawRect(cubo, _r(const Color(0xFFFFFFFF)));
      c.drawRect(cubo, _t(const Color(0xFFCBD5E1), .2));
      c.restore();
    }
    _rama(
      c,
      const [Offset(-4, -16), Offset(-2, -4), Offset(2, 10)],
      2.6,
      1.4,
      _colorRaiz,
      borde: _bordeRaiz,
    );
  }

  void _cercaTalloSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF3F7EC)));
    // Trocitos gordos y brillantes, uno encima de otro.
    for (var i = 0; i < 4; i++) {
      final y = 12 - i * 8.5;
      final caja = Rect.fromCenter(center: Offset(0, y), width: 12, height: 8);
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(3.5)),
        _g(
          caja,
          const [Color(0xFF8FCB63), Color(0xFF4E8F35)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(3.5)),
        _t(const Color(0xFF3F6E2A), .4),
      );
      c.drawLine(
        Offset(-3.6, y - 2.4),
        Offset(-3.6, y + 2),
        _t(const Color(0x88FFFFFF), .9),
      );
    }
    // Una gota de agua que sale al apretarlo.
    final gota = Path()
      ..moveTo(7, -1)
      ..quadraticBezierTo(11, 2, 10.4, 4.6)
      ..arcToPoint(const Offset(7.4, 4), radius: const Radius.circular(1.6))
      ..close();
    c.drawPath(gota, _r(const Color(0xDD7DD3FC)));
    c.drawCircle(const Offset(9.2, 3.4), .45, _r(const Color(0xFFFFFFFF)));
    // Dedos que lo aprietan.
    for (final d in [-1.0, 1.0]) {
      final dedo = Rect.fromCenter(
        center: Offset(d * 11, -6),
        width: 7,
        height: 9,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(dedo, const Radius.circular(3.5)),
        _r(const Color(0xFFF2C6A0)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(dedo, const Radius.circular(3.5)),
        _t(const Color(0xFFC58B63), .4),
      );
    }
  }

  void _cercaHojasSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF3F7EC)));
    c.scale(1.35);
    // Una junta del tallo, muy aumentada: solo escamitas, ninguna hoja.
    for (final (y, alto) in [(-9.0, 14.0), (6.0, 14.0)]) {
      final caja = Rect.fromCenter(
        center: Offset(0, y),
        width: 13,
        height: alto,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(4)),
        _g(
          caja,
          const [Color(0xFF8FCB63), Color(0xFF4E8F35)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
    }
    for (final d in [-1.0, 1.0]) {
      final escama = Path()
        ..moveTo(d * 6.4, -1.6)
        ..quadraticBezierTo(d * 9.4, -3.2, d * 8.2, -6.4)
        ..quadraticBezierTo(d * 6.6, -4.2, d * 5.8, -1.6)
        ..close();
      c.drawPath(escama, _r(const Color(0xFF6E9E45)));
      c.drawPath(escama, _t(const Color(0xFF3F6E2A), .35));
    }
    c.drawLine(
      const Offset(-6.5, -1.4),
      const Offset(6.5, -1.4),
      _t(const Color(0xFF3F6E2A), .5),
    );
  }

  void _cercaRaizRetama(Canvas c, double r) {
    // La raíz atraviesa capas de tierra hasta el agua de abajo.
    for (var i = 0; i < 4; i++) {
      c.drawRect(
        Rect.fromLTWH(-r, -r + i * 7, 2 * r, 7),
        _r(
          Color.lerp(const Color(0xFFC49A6C), const Color(0xFF8A5A33), i / 3)!,
        ),
      );
    }
    c.drawRect(
      Rect.fromLTWH(-r, -r + 28, 2 * r, 8),
      _r(const Color(0xFF5FA4D3)),
    );
    _rama(
      c,
      [
        const Offset(0, -18),
        const Offset(1, -4),
        const Offset(-1, 8),
        const Offset(0, 12),
      ],
      2.4,
      1.2,
      _colorRaiz,
      borde: _bordeRaiz,
    );
    final regla = _t(const Color(0xFF334155), .35);
    for (var y = -r + 2; y < r; y += 4) {
      c.drawLine(Offset(-r + 3, y), Offset(-r + 6, y), regla);
    }
  }

  void _cercaTalloRetama(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF5F2E6)));
    // Varas verdes con estrías, casi paralelas.
    for (final (x, ang) in [(-7.0, -.12), (0.0, .02), (7.0, .14)]) {
      c.save();
      c.translate(x, 0);
      c.rotate(ang);
      final vara = Rect.fromCenter(center: Offset.zero, width: 4, height: 40);
      c.drawRRect(
        RRect.fromRectAndRadius(vara, const Radius.circular(2)),
        _g(
          vara,
          const [Color(0xFF94BC62), Color(0xFF5E8A3A)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      for (final d in [-.8, .8]) {
        c.drawLine(
          Offset(d, -20),
          Offset(d, 20),
          _t(const Color(0xFF4A7330), .3),
        );
      }
      c.restore();
    }
  }

  void _cercaHojasRetama(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF5F2E6)));
    c.scale(1.6);
    c.translate(-1, 0);
    // Una vara con una hojita diminuta, la marca de otra que se cayó y una
    // que va cayendo.
    final vara = Rect.fromCenter(center: Offset.zero, width: 4.2, height: 40);
    c.drawRRect(
      RRect.fromRectAndRadius(vara, const Radius.circular(2)),
      _g(
        vara,
        const [Color(0xFF94BC62), Color(0xFF5E8A3A)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    final hojita = Path()
      ..moveTo(2, -6)
      ..quadraticBezierTo(5.5, -8.5, 7.5, -7)
      ..quadraticBezierTo(5, -5, 2, -5.4)
      ..close();
    c.drawPath(hojita, _r(const Color(0xFF7DB352)));
    c.drawPath(hojita, _t(const Color(0xFF4A7330), .3));
    c.drawOval(
      Rect.fromCenter(center: const Offset(-2.1, 5), width: 1.4, height: 1),
      _r(const Color(0xFF8A6A3F)),
    );
    c.save();
    c.translate(-8, 10);
    c.rotate(.9);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 4, height: 1.6),
      _r(const Color(0xFFC9B26A)),
    );
    c.restore();
    final cae = _t(const Color(0x88A8A29E), .3);
    _discontinua(
      c,
      Path()
        ..moveTo(-3, 5.5)
        ..quadraticBezierTo(-7, 6, -7.6, 9),
      cae,
      raya: .8,
    );
  }

  @override
  bool shouldRepaint(PintorEjemplar old) =>
      old.planta != planta ||
      old.observando != observando ||
      old.parte != parte ||
      old.oscuro != oscuro;
}

/// Icono de una parte (raíz, tallo u hojas) para elegir el truco.
class PintorParte extends CustomPainter {
  const PintorParte(this.lugar);

  final String lugar;

  @override
  void paint(Canvas canvas, Size size) => PintorPieza(switch (lugar) {
    'raiz' => 'raiz-larga',
    'tallo' => 'tallo-liso',
    _ => 'hojas-grandes',
  }).paint(canvas, size);

  @override
  bool shouldRepaint(PintorParte old) => old.lugar != lugar;
}
