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
      _cabra(c, const Offset(86, 46), .5, cabezaAbajo: true);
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
      _cielo(c, const [Color(0xFFFCD98A), Color(0xFFFFF3D4)], 52);
      _sol(c, const Offset(82, 12), 6.5);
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
        _r(const Color(0xFFF0CF8C)),
      );
      _terreno(
        c,
        50,
        const [Color(0xFFF2C97A), Color(0xFFD9A35A)],
        ola: 1.4,
        fase: 1,
      );
      // Roca bajo la arena.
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
        _g(zonaRoca, const [Color(0xFFA3A3A8), Color(0xFF6B6B73)]),
      );
      c.drawPath(roca, _t(const Color(0xFF52525B), .4));
      final grieta = _t(const Color(0xFF4B4B53), .35);
      for (final x in [14.0, 38.0, 70.0, 90.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, _rocaDesierto + 3)
            ..lineTo(x + 2, _rocaDesierto + 7)
            ..lineTo(x + 1, _rocaDesierto + 11),
          grieta,
        );
      }
    case 'charca':
      _cielo(c, const [Color(0xFFC3E6FA), Color(0xFFEFF9FF)], 24);
      _nube(c, const Offset(64, 9), .8);
      // Orillas con hierba.
      c.drawRect(
        const Rect.fromLTWH(0, 18, 100, 5),
        _r(const Color(0xFF7FB862)),
      );
      final agua = Rect.fromLTRB(0, _aguaCharca, 100, 61);
      c.drawRect(agua, _g(agua, const [Color(0xFF86CDEB), Color(0xFF2B7AA3)]));
      _terreno(c, 60, const [Color(0xFF5A4532), Color(0xFF34281D)], ola: .8);
      // Juncos en la orilla.
      for (final x in [4.0, 7.0, 93.0, 96.5]) {
        c.drawLine(
          Offset(x, 60),
          Offset(x + .6, 12),
          _t(const Color(0xFF4F8A3A), .7),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x + .5, 15), width: 1.6, height: 5),
            const Radius.circular(.8),
          ),
          _r(const Color(0xFF7A4A2A)),
        );
      }
      // Un pececillo.
      final pez = Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(78, 44), width: 6, height: 2.6),
        )
        ..moveTo(81, 44)
        ..lineTo(83.4, 42.6)
        ..lineTo(83.4, 45.4)
        ..close();
      c.drawPath(pez, _r(const Color(0xFFF59E0B)));
      c.drawCircle(const Offset(76.3, 43.6), .35, _r(const Color(0xFF1F2937)));
      // Ondas de la superficie.
      final onda = _t(const Color(0x99FFFFFF), .4);
      for (final x in [20.0, 60.0, 84.0]) {
        c.drawLine(
          Offset(x, _aguaCharca + 1.2),
          Offset(x + 6, _aguaCharca + 1.2),
          onda,
        );
      }
    case 'montana':
      _cielo(c, const [Color(0xFF8EC2EC), Color(0xFFDDEEFA)], 56);
      // Picos con nieve.
      for (final (x, h) in [(18.0, 28.0), (56.0, 36.0), (90.0, 26.0)]) {
        final pico = Path()
          ..moveTo(x - 24, 54)
          ..lineTo(x, 54 - h)
          ..lineTo(x + 24, 54)
          ..close();
        c.drawPath(pico, _r(const Color(0xFF8B95A5)));
        final nieve = Path()
          ..moveTo(x - 7, 54 - h * .72)
          ..lineTo(x, 54 - h)
          ..lineTo(x + 7, 54 - h * .72)
          ..lineTo(x + 3, 54 - h * .78)
          ..lineTo(x, 54 - h * .7)
          ..lineTo(x - 3, 54 - h * .78)
          ..close();
        c.drawPath(nieve, _r(const Color(0xFFF8FAFC)));
      }
      // Debajo, roca con una grieta con algo de tierra.
      final zona = const Rect.fromLTRB(0, 52, 100, altoEscena);
      c.drawRect(zona, _g(zona, const [Color(0xFF9AA1AB), Color(0xFF6B7280)]));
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
      final grieta = _t(const Color(0xFF4B5563), .35);
      for (final x in [12.0, 30.0, 70.0, 86.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 58)
            ..lineTo(x + 2, 64)
            ..lineTo(x - 1, 72),
          grieta,
        );
      }
      // Piedras encima, con poca tierra entre ellas.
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
      }
      for (final x in [20.0, 76.0]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, 50.6), width: 7, height: 1.6),
          _r(const Color(0xFFF1F5F9)),
        );
      }
    case 'turbera':
      _cielo(c, const [Color(0xFFBFCBD6), Color(0xFFE5EBF0)], 52);
      _nube(c, const Offset(24, 12), 1.1);
      _nube(c, const Offset(70, 16), 1.2);
      _terreno(c, 50, const [Color(0xFF4A3A2A), Color(0xFF2B2118)]);
      // Charquitos oscuros y musgo en montículos.
      for (final (x, w) in [(22.0, 14.0), (70.0, 18.0)]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, 50.5), width: w, height: 2.6),
          _r(const Color(0xFF34453C)),
        );
      }
      final rnd = math.Random(11);
      for (var i = 0; i < 16; i++) {
        final q = Offset(rnd.nextDouble() * 100, 49 + rnd.nextDouble() * 1.5);
        c.drawCircle(
          q,
          1.6 + rnd.nextDouble(),
          _r(i % 3 == 0 ? const Color(0xFFB8664E) : const Color(0xFF8DBA4E)),
        );
      }
      // Agua que empapa la turba.
      final agua = _t(const Color(0x667FB8D8), .5);
      for (var y = 56.0; y < 78; y += 5) {
        c.drawLine(Offset(6, y), Offset(94, y + 1), agua);
      }
      // Hierba algodonera.
      for (final x in [12.0, 40.0, 56.0, 86.0]) {
        c.drawLine(
          Offset(x, 49),
          Offset(x + .5, 41),
          _t(const Color(0xFF6B8E4E), .4),
        );
        c.drawCircle(Offset(x + .5, 40.5), 1.3, _r(const Color(0xFFFFFFFF)));
      }
    case 'marisma':
      _cielo(c, const [Color(0xFFCDE8F6), Color(0xFFF5FBFF)], 50);
      // El mar al fondo.
      c.drawRect(
        const Rect.fromLTWH(0, 38, 100, 8),
        _g(const Rect.fromLTWH(0, 38, 100, 8), const [
          Color(0xFF3B8FC0),
          Color(0xFF7CC0E0),
        ]),
      );
      _terreno(c, 46, const [Color(0xFF8A7F70), Color(0xFF5E5549)], ola: .8);
      // Caños de agua salada que entran con la marea.
      for (final (x, w) in [(30.0, 26.0), (76.0, 20.0)]) {
        c.drawPath(
          _cerrada([
            Offset(x - w / 2, 48),
            Offset(x, 47),
            Offset(x + w / 2, 48.5),
            Offset(x, 50),
          ]),
          _r(const Color(0xFF6FA6C4)),
        );
      }
      // Costra de sal blanca.
      final rnd = math.Random(13);
      for (var i = 0; i < 12; i++) {
        final q = Offset(rnd.nextDouble() * 100, 51 + rnd.nextDouble() * 4);
        c.drawOval(
          Rect.fromCenter(
            center: q,
            width: 3 + rnd.nextDouble() * 3,
            height: .9,
          ),
          _r(const Color(0xDDFFFFFF)),
        );
      }
      // Gaviota.
      c.drawPath(
        Path()
          ..moveTo(58, 18)
          ..quadraticBezierTo(60, 16, 62, 18)
          ..quadraticBezierTo(64, 16, 66, 18),
        _t(const Color(0xFF475569), .55),
      );
    case 'monte-seco':
      _cielo(c, const [Color(0xFFB4DAF2), Color(0xFFFFF1D2)], 54);
      _sol(c, const Offset(16, 11), 5);
      _terreno(
        c,
        52,
        const [Color(0xFFB57D4A), Color(0xFF8A5A33)],
        hierba: const Color(0xFFD7B260),
        ola: .6,
      );
      // Encinas a lo lejos.
      for (final (x, r) in [(76.0, 7.0), (92.0, 5.0)]) {
        c.drawLine(
          Offset(x, 52),
          Offset(x, 52 - r),
          _t(const Color(0xFF5B3A22), 1.4),
        );
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x, 52 - r * 1.6),
            width: r * 2.6,
            height: r * 1.7,
          ),
          _r(const Color(0xFF4D6B3A)),
        );
      }
      for (final x in [10.0, 30.0, 62.0]) {
        _matojo(c, Offset(x, 52.3), const Color(0xFFC59A45));
      }
      // Grietas del suelo seco y, muy abajo, el agua que queda en verano.
      final grieta = _t(const Color(0xFF6B4423), .35);
      for (final x in [20.0, 44.0, 80.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 53)
            ..lineTo(x + 1.5, 56)
            ..lineTo(x + .5, 59),
          grieta,
        );
      }
      final freatico = const Rect.fromLTRB(0, 75, 100, altoEscena);
      c.drawRect(
        freatico,
        _g(freatico, const [Color(0x8860A5D0), Color(0xCC3B82B6)]),
      );
  }
}

/// Lo que pasa mientras se prueba la planta.
void _evento(Canvas c, String habitat, double t, {required bool estropea}) {
  switch (habitat) {
    case 'viento' || 'montana':
      final fuerza = math.sin(_tramo(t, 0, 1) * _pi);
      final raya = _t(Colors.white.withValues(alpha: .35 + .5 * fuerza), .7);
      for (var i = 0; i < 7; i++) {
        final y = 8.0 + i * 6.5;
        final x = (i * 37 + t * 220) % 140 - 25;
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 9, y - 2.4, x + 18, y)
            ..quadraticBezierTo(x + 22, y + 1.8, x + 19, y + 3.6),
          raya,
        );
      }
      if (habitat == 'montana') {
        // Llega el invierno: nieva y hiela.
        final nieve = _tramo(t, .35, .7);
        if (nieve > 0) {
          final rnd = math.Random(21);
          for (var i = 0; i < 26; i++) {
            final x0 = rnd.nextDouble() * 100;
            final y = (rnd.nextDouble() * 60 + t * 70) % 56;
            c.drawCircle(
              Offset(x0 + math.sin(t * 9 + i) * 2, y),
              .55,
              _r(Colors.white.withValues(alpha: nieve)),
            );
          }
        }
      }
    case 'cabras':
      final llega = _suaveT(_tramo(t, 0, .4));
      if (estropea) {
        final x = 112 - 46 * llega;
        _cabra(
          c,
          Offset(x, 46.5),
          1,
          cabezaAbajo: t > .4,
          masticando: t > .45 ? math.sin(t * 60) : 0,
        );
      } else {
        final huye = _suaveT(_tramo(t, .62, 1));
        final x = 112 - 46 * llega + 52 * huye;
        if (t > .48 && t < .7) {
          // ¡Ay! La cabra se pincha el hocico.
          final o = Offset(x - 10.5, 46);
          final p = _t(const Color(0xFFEF4444), .5);
          for (var i = 0; i < 6; i++) {
            final a = i * _pi / 3;
            c.drawLine(o + _polar(a, 1.4), o + _polar(a, 3), p);
          }
        }
        _cabra(
          c,
          Offset(x, 46.5),
          1,
          cabezaAbajo: t > .4 && t < .55,
          mirarAtras: huye > 0,
        );
      }
    case 'sombra':
      // Pasan los días: el sol cruza por encima de las copas.
      final dia = (t * 3) % 1;
      c.drawCircle(Offset(dia * 100, 4), 4, _r(const Color(0x44FDE68A)));
    case 'desierto':
      final lluvia = _tramo(t, .05, .22);
      if (lluvia > 0 && lluvia < 1) {
        final gota = _t(const Color(0xAA60A5FA), .5);
        final rnd = math.Random(4);
        for (var i = 0; i < 18; i++) {
          final x = rnd.nextDouble() * 100;
          final y = (rnd.nextDouble() * 40 + lluvia * 50) % 50;
          c.drawLine(Offset(x, y), Offset(x - .6, y + 2), gota);
        }
      }
      final calor = _tramo(t, .25, 1);
      if (calor > 0) {
        final p = _t(Colors.white.withValues(alpha: .45 * calor), .4);
        for (var i = 0; i < 4; i++) {
          final y = 30.0 + i * 4;
          final o = t * 30 + i;
          c.drawPath(
            Path()
              ..moveTo(8 + i * 20, y)
              ..cubicTo(
                12 + i * 20,
                y - 1.5 * math.sin(o),
                16 + i * 20,
                y + 1.5,
                20 + i * 20,
                y,
              ),
            p,
          );
        }
      }
    case 'charca':
      final onda = _t(Colors.white.withValues(alpha: .6), .35);
      for (final x in [30.0, 72.0]) {
        final r = ((t * 3 + x / 50) % 1) * 7;
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x, _aguaCharca + .5),
            width: r * 2,
            height: r * .5,
          ),
          onda,
        );
      }
  }
}

void _cabra(
  Canvas c,
  Offset o,
  double e, {
  bool cabezaAbajo = false,
  double masticando = 0,
  bool mirarAtras = false,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e);
  if (mirarAtras) c.scale(-1, 1);
  final pelo = const Color(0xFFF3EEE2);
  final borde = _t(const Color(0xFF6B5B45), .4);
  // Patas.
  for (final x in [-5.0, -3.0, 4.0, 6.0]) {
    c.drawLine(Offset(x, 2), Offset(x, 6.2), _t(const Color(0xFF8A7A63), 1.1));
    c.drawLine(
      Offset(x, 5.6),
      Offset(x, 6.4),
      _t(const Color(0xFF3F3528), 1.1),
    );
  }
  // Cuerpo.
  final cuerpo = Rect.fromCenter(center: Offset.zero, width: 16, height: 8);
  c.drawOval(cuerpo, _g(cuerpo, [pelo, const Color(0xFFD9CFBC)]));
  c.drawOval(cuerpo, borde);
  // Cola.
  c.drawLine(
    const Offset(7.6, -2.6),
    const Offset(9, -4.4),
    _t(const Color(0xFF8A7A63), .9),
  );
  // Cuello y cabeza.
  final cabeza = cabezaAbajo
      ? const Offset(-10, 2.2)
      : const Offset(-9.6, -4.6);
  c.drawPath(
    _cinta(
      [
        const Offset(-6, -1.5),
        Offset.lerp(const Offset(-6, -1.5), cabeza, .5)!,
        cabeza,
      ],
      4.4,
      3,
    ),
    _r(pelo),
  );
  c.save();
  c.translate(cabeza.dx, cabeza.dy);
  c.rotate(cabezaAbajo ? .5 : 0);
  final cara = Rect.fromCenter(
    center: const Offset(-1.2, 0),
    width: 5.8,
    height: 3.6,
  );
  c.drawOval(cara, _r(pelo));
  c.drawOval(cara, borde);
  // Cuernos y oreja.
  c.drawPath(
    Path()
      ..moveTo(.4, -1.4)
      ..quadraticBezierTo(2.6, -4.6, 4.4, -3.2),
    _t(const Color(0xFF8B7355), .9),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(1.8, -.4), width: 3, height: 1.2),
    _r(const Color(0xFFE5DCC8)),
  );
  c.drawCircle(const Offset(-1.2, -.6), .45, _r(const Color(0xFF1F2937)));
  // Barba y boca.
  c.drawLine(
    const Offset(-3, 1.6),
    Offset(-3.4, 3.4 + masticando * .4),
    _t(const Color(0xFFD6CCB8), .8),
  );
  c.restore();
  c.restore();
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

/// Flor que sale al superar la prueba. [k] la hace crecer.
void _flor(Canvas c, String tipo, Offset o, double k) {
  if (k <= 0) return;
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(k);
  switch (tipo) {
    case 'cactus':
      for (var i = 0; i < 9; i++) {
        _petalo(c, Offset.zero, -_pi / 2 + (i - 4) * .3, 6, 1.6, const [
          Color(0xFFFFE4EC),
          Color(0xFFF43F72),
        ]);
      }
      c.drawCircle(const Offset(0, -1), 1.3, _r(const Color(0xFFFDE047)));
    case 'nenufar':
      c.scale(1, .7);
      for (var i = 0; i < 12; i++) {
        final a = -_pi / 2 + (i - 5.5) * .27;
        _petalo(c, Offset.zero, a, 6.4, 1.5, const [
          Color(0xFFFFFFFF),
          Color(0xFFF9A8D4),
        ], agudo: true);
      }
      c.drawCircle(const Offset(0, -1.4), 1.6, _r(const Color(0xFFFACC15)));
    case 'edelweiss':
      for (var i = 0; i < 8; i++) {
        _petalo(c, Offset.zero, i * _pi / 4, 4.8, 1.3, const [
          Color(0xFFF8FAFC),
          Color(0xFFD6DDD3),
        ], agudo: true);
      }
      for (var i = 0; i < 5; i++) {
        c.drawCircle(_polar(i * 1.26, 1), .8, _r(const Color(0xFFF4EDC6)));
      }
    default:
      for (var i = 0; i < 5; i++) {
        _petalo(c, Offset.zero, i * 2 * _pi / 5 - _pi / 2, 4, 2, const [
          Color(0xFFFEF9C3),
          Color(0xFFFACC15),
        ]);
      }
      c.drawCircle(Offset.zero, 1.2, _r(const Color(0xFFEA8A0C)));
  }
  c.restore();
}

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

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = canvas;
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(s);
    _fondo(c, habitat);
    if (oscuro) {
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(const Color(0x2E000000)),
      );
    }

    final estropea = cambios.isNotEmpty;
    final dano = !estropea
        ? 0.0
        : _suaveT(switch (habitat) {
            'viento' => _tramo(tiempo, .25, .85),
            'cabras' => _tramo(tiempo, .45, .95),
            'sombra' => tiempo,
            _ => _tramo(tiempo, .3, .9),
          });
    final florK = superada ? _suaveT(_tramo(tiempo, .55, 1)) : 0.0;
    final b = Offset(50, _suelo(habitat));
    // La planta se ve más grande, salvo en la charca, donde el tallo tiene
    // que llegar justo a la superficie.
    final e = habitat == 'charca' ? 1.0 : 1.25;
    final enAgua = habitat == 'charca';

    final idRaiz = puestas['raiz'];
    final idTallo = puestas['tallo'];
    final idHojas = puestas['hojas'];
    final tallo = _tallo(idTallo ?? 'tallo-liso', b, enAgua: enAgua);

    // Cómo se estropea cada parte.
    final seca = cambios.containsValue('seca');
    Color? tinte(String lugar) {
      final propio = cambios[lugar];
      if (propio == 'pudre') return const Color(0xFF3B3424);
      if (propio == 'hiela') return const Color(0xFFCFE8FF);
      if (seca) return const Color(0xFF9C7A4A);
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
      if (propio == 'pudre') return .75 * dano;
      if (propio == 'hiela') return .6 * dano;
      if (seca) return .7 * dano;
      if (cambios['hojas'] == 'palida') {
        return (lugar == 'hojas' ? .7 : .4) * dano;
      }
      return .55 * dano;
    }

    final caida =
        switch (cambios['hojas']) {
          'pudre' || 'hiela' || 'palida' => .55,
          _ => 0.0,
        } *
        dano;
    final caidaTotal = math.max(caida, seca ? .7 * dano : 0.0);
    final arrugadas =
        1 - (seca ? .35 : (cambios['hojas'] == 'palida' ? .2 : 0)) * dano;
    // En el bosque oscuro la planta crece mientras pasan las semanas.
    final crece = habitat == 'sombra' && (superada || estropea || animando)
        ? .6 + .4 * tiempo - (estropea ? .15 * dano : 0)
        : habitat == 'sombra'
        ? .6
        : 1.0;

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
    }

    void pintarArriba() {
      c.save();
      c.translate(b.dx, b.dy);
      c.scale(crece);
      c.translate(-b.dx, -b.dy);
      if (idTallo != null) {
        _conTinte(c, tinte('tallo'), cuanto('tallo'), () => tallo.pintar(c));
      }
      if (idHojas != null) {
        _conTinte(c, tinte('hojas'), cuanto('hojas'), () {
          for (final a in tallo.anclas) {
            _hoja(
              c,
              idHojas,
              a,
              enAgua: enAgua && idTallo == 'tallo-largo',
              escala: arrugadas,
              caida: caidaTotal,
            );
          }
        });
      }
      if (cambios['tallo'] == 'hiela' || cambios['hojas'] == 'hiela') {
        final escarcha = _t(Colors.white.withValues(alpha: .9 * dano), .3);
        final rnd = math.Random(2);
        for (var i = 0; i < 14; i++) {
          final q = Offset(
            tallo.zona.left + rnd.nextDouble() * tallo.zona.width,
            tallo.zona.top + rnd.nextDouble() * tallo.zona.height,
          );
          c.drawLine(
            q - const Offset(.7, 0),
            q + const Offset(.7, 0),
            escarcha,
          );
          c.drawLine(
            q - const Offset(0, .7),
            q + const Offset(0, .7),
            escarcha,
          );
        }
      }
      _flor(c, flor, tallo.cima, florK);
      c.restore();
    }

    // La cabra se come la planta de arriba abajo.
    final corte = cambios['tallo'] == 'come'
        ? tallo.cima.dy - 6 + dano * (b.dy - tallo.cima.dy + 3)
        : null;
    // El viento rompe el tallo por la mitad.
    final rompe = cambios['tallo'] == 'rompe' ? dano : 0.0;

    void pintarPlanta() {
      pintarRaiz();
      if (corte != null) {
        c.save();
        c.clipRect(Rect.fromLTRB(0, corte, 100, altoEscena));
        pintarArriba();
        c.restore();
        // Mordiscos en lo que queda.
        if (dano > .05) {
          c.drawCircle(Offset(b.dx, corte), 1.3, _r(const Color(0xFFE7D9B0)));
        }
      } else if (rompe > 0) {
        final y = b.dy - (b.dy - tallo.cima.dy) * .45;
        c.save();
        c.clipRect(Rect.fromLTRB(0, y, 100, altoEscena));
        pintarArriba();
        c.restore();
        c.save();
        c.translate(b.dx, y);
        c.rotate(1.35 * rompe);
        c.translate(-b.dx, -y);
        c.clipRect(Rect.fromLTRB(0, -20, 100, y));
        pintarArriba();
        c.restore();
      } else {
        pintarArriba();
      }
    }

    c.save();
    c.translate(b.dx, b.dy);
    c.scale(e);
    c.translate(-b.dx, -b.dy);
    if (cambios['raiz'] == 'arranca') {
      c.save();
      c.translate(b.dx, b.dy);
      c.rotate(1.05 * dano);
      c.translate(-b.dx, -b.dy - 3 * dano);
      pintarPlanta();
      c.restore();
    } else {
      pintarPlanta();
    }

    // Lo que aún falta por poner.
    for (final lugar in lugares) {
      if (!puestas.containsKey(lugar)) _hueco(c, lugar, b, tallo);
    }

    if (enAgua) {
      // El agua por delante de lo sumergido.
      c.drawRect(
        Rect.fromLTRB(0, _aguaCharca + .6, 100, b.dy),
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
    c.restore();

    if (animando) _evento(c, habitat, tiempo, estropea: estropea);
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

/// Una planta de verdad, prensada en su pliego. Con [lupa] se ve de cerca lo
/// que la hace especial; [parte] resalta la raíz, el tallo o las hojas.
class PintorEjemplar extends CustomPainter {
  const PintorEjemplar({
    required this.planta,
    this.lupa = false,
    this.parte,
    this.oscuro = false,
  });

  final String planta;
  final bool lupa;
  final String? parte;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final lado = math.min(size.width, size.height);
    c.save();
    c.translate((size.width - lado) / 2, (size.height - lado) / 2);
    c.scale(lado / 100);
    // El pliego.
    final hoja = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 2, 94, 96),
      const Radius.circular(2.5),
    );
    c.drawRRect(hoja.shift(const Offset(.8, 1)), _r(const Color(0x33000000)));
    c.drawRRect(
      hoja,
      _r(oscuro ? const Color(0xFFE9E1CC) : const Color(0xFFFBF6E9)),
    );
    c.drawRRect(hoja, _t(const Color(0xFFD6CBB0), .5));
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
    if (lupa) _lupa(c);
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

  void _hojaDrosera(
    Canvas c,
    Offset base,
    double ang,
    double largo, {
    bool mosquito = false,
  }) {
    final punta = base + _polar(ang, largo);
    c.drawLine(base, punta, _t(const Color(0xFF8FB04A), .8));
    final centro = base + _polar(ang, largo + 3);
    // Pelillos rojos con gotas.
    for (var i = 0; i < 14; i++) {
      final a = i * _pi / 7;
      final fin = centro + _polar(a, 4.6);
      c.drawLine(
        centro + _polar(a, 2.6),
        fin,
        _t(const Color(0xFFDC2626), .35),
      );
      c.drawCircle(fin, .55, _r(const Color(0xCCE0F2FE)));
      c.drawCircle(
        fin - const Offset(.18, .18),
        .18,
        _r(const Color(0xFFFFFFFF)),
      );
    }
    c.drawCircle(
      centro,
      3,
      _g(Rect.fromCircle(center: centro, radius: 3), const [
        Color(0xFFB8C960),
        Color(0xFFC2412D),
      ]),
    );
    c.drawCircle(centro, 3, _t(const Color(0xFF7F1D1D), .25));
    if (mosquito) _mosquito(c, centro + const Offset(.4, -.4), 1);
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

  void _drosera(Canvas c) {
    const base = Offset(50, 62);
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(1.6);
    c.translate(-base.dx, -base.dy);
    // Musgo empapado alrededor de la base.
    for (final (dx, r) in [(-8.0, 3.2), (-3.0, 3.8), (3.0, 3.6), (8.0, 3.0)]) {
      c.drawCircle(base + Offset(dx, 2.6), r, _r(const Color(0xFF9BBF5A)));
    }
    // Raíces finas y cortas.
    for (final dx in [-5.0, -2.0, 1.0, 4.0]) {
      _rama(
        c,
        [
          base + const Offset(0, 3),
          base + Offset(dx * .5, 9),
          base + Offset(dx, 15),
        ],
        .9,
        .3,
        const Color(0xFF6B4A2E),
        brillo: false,
      );
    }
    // Tallito de la flor.
    _rama(
      c,
      [base, base + const Offset(1, -12), base + const Offset(3, -26)],
      1,
      .7,
      const Color(0xFF8FB04A),
    );
    for (final (dx, dy) in [(3.0, -26.0), (2.2, -22.0), (1.8, -18.5)]) {
      final o = base + Offset(dx, dy);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(o + _polar(i * 1.26, 1), .9, _r(const Color(0xFFFFFFFF)));
      }
      c.drawCircle(o, .5, _r(const Color(0xFFFDE68A)));
    }
    // Las hojas en corro.
    for (var i = 0; i < 7; i++) {
      final ang = -_pi + .25 + i * (_pi - .5) / 6;
      _hojaDrosera(c, base, ang, 8 + (i % 2) * 3, mosquito: i == 5);
    }
    _hojaDrosera(c, base, .5, 7);
    _hojaDrosera(c, base, _pi - .5, 7);
    _celo(c, base + const Offset(0, 6), .1);
    c.restore();
  }

  void _segmentos(Canvas c, List<Offset> pts, double g0, double g1) {
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      final t = i / (pts.length - 1);
      final g = g0 + (g1 - g0) * t;
      final color = Color.lerp(
        const Color(0xFFB4533C),
        const Color(0xFF6DB54A),
        math.min(1, t * 2.2),
      )!;
      _rama(c, [a, Offset.lerp(a, b, .5)!, b], g, g * .85, color, brillo: true);
      // Juntas y escamitas.
      c.drawLine(
        b + Offset(-g * .55, 0),
        b + Offset(g * .55, 0),
        _t(_osc(color, .45), .3),
      );
      final escama = Path()
        ..moveTo(b.dx - g * .5, b.dy)
        ..lineTo(b.dx - g * .5 - .9, b.dy - 1.2)
        ..lineTo(b.dx - g * .5 + .2, b.dy - .4)
        ..close();
      c.drawPath(escama, _r(_osc(color, .25)));
    }
  }

  void _salicornia(Canvas c) {
    const base = Offset(50, 68);
    // Barro con costra de sal entre las raíces.
    final barro = Rect.fromCenter(
      center: base + const Offset(0, 9),
      width: 30,
      height: 15,
    );
    c.drawOval(barro, _g(barro, const [Color(0xFF8A8478), Color(0xFF5F5A50)]));
    for (final (dx, dy, w) in [
      (-8.0, 5.0, 7.0),
      (5.0, 4.0, 9.0),
      (-2.0, 12.0, 6.0),
      (8.0, 11.0, 5.0),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: base + Offset(dx, dy), width: w, height: 1.6),
        _r(const Color(0xEEFFFFFF)),
      );
    }
    for (final dx in [-6.0, -2.0, 2.0, 6.0]) {
      _rama(
        c,
        [base, base + Offset(dx * .5, 6), base + Offset(dx, 13)],
        1,
        .4,
        const Color(0xFFD9B98A),
        borde: _bordeRaiz,
        brillo: false,
      );
    }
    // Tallo principal y ramas, hechos de trocitos.
    final principal = [
      for (var i = 0; i <= 9; i++)
        base + Offset(math.sin(i * .5) * .8, -i * 5.4),
    ];
    _segmentos(c, principal, 4.4, 2.6);
    for (final (desde, lado, n) in [
      (2, -1.0, 5),
      (3, 1.0, 5),
      (5, -1.0, 4),
      (6, 1.0, 3),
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
      _segmentos(c, pts, 3.4, 2.2);
    }
    _celo(c, base + const Offset(0, -12), -.15);
  }

  void _retama(Canvas c) {
    const base = Offset(50, 42);
    // Raíz muy larga que sigue fuera del pliego.
    _rama(
      c,
      [
        base,
        base + const Offset(.8, 18),
        base + const Offset(-.6, 38),
        base + const Offset(.3, 55),
      ],
      3,
      1.4,
      _colorRaiz,
      borde: _bordeRaiz,
    );
    for (final (y, dx) in [
      (8.0, -5.0),
      (14.0, 5.0),
      (24.0, -4.0),
      (34.0, 4.0),
    ]) {
      final o = base + Offset(0, y);
      _rama(
        c,
        [o, o + Offset(dx * .5, 1.5), o + Offset(dx, 3)],
        .9,
        .3,
        _colorRaiz,
        borde: _bordeRaiz,
        brillo: false,
      );
    }
    // Ramas finas, verdes y largas.
    for (var i = 0; i < 9; i++) {
      final a = -_pi / 2 + (i - 4) * .2;
      final fin = base + _polar(a, 36 - (i - 4).abs() * 2.5);
      final medio = Offset.lerp(base, fin, .55)! + Offset((i - 4) * .8, 0);
      _rama(
        c,
        [base, medio, fin],
        1.3,
        .6,
        const Color(0xFF7FA650),
        brillo: false,
      );
      // Alguna hojita diminuta y florecillas blancas.
      if (i.isOdd) {
        final q = Offset.lerp(base, fin, .5)!;
        c.drawOval(
          Rect.fromCenter(
            center: q + const Offset(1, 0),
            width: 1.8,
            height: .9,
          ),
          _r(const Color(0xFF8DBF5E)),
        );
      }
      if (i % 3 == 0) {
        final q = Offset.lerp(base, fin, .78)!;
        c.drawCircle(q + const Offset(.8, 0), 1, _r(const Color(0xFFFFFFFF)));
        c.drawCircle(
          q + const Offset(.8, 0),
          1,
          _t(const Color(0xFFCBD5E1), .2),
        );
      }
    }
    _celo(c, base + const Offset(0, -8), .2);
    // Doblez: la raíz sigue más abajo.
    final sigue = _t(const Color(0xFF8A6A3F), .5);
    _discontinua(
      c,
      Path()
        ..moveTo(50.3, 96)
        ..lineTo(50.3, 99),
      sigue,
      raya: .8,
    );
  }

  void _lupa(Canvas c) {
    final (centro, mira) = switch (planta) {
      'drosera' => (const Offset(78, 22), const Offset(67, 46)),
      'salicornia' => (const Offset(78, 78), const Offset(56, 78)),
      _ => (const Offset(78, 70), const Offset(51, 80)),
    };
    const r = 17.0;
    c.drawLine(mira, centro, _t(const Color(0x66475569), .4));
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: r)));
    c.drawCircle(centro, r, _r(const Color(0xFFFFFDF6)));
    c.translate(centro.dx, centro.dy);
    switch (planta) {
      case 'drosera':
        c.drawCircle(Offset.zero, r, _r(const Color(0xFFEFF6E4)));
        c.scale(2.4);
        c.translate(0, 1.5);
        for (var i = 0; i < 16; i++) {
          final a = i * _pi / 8;
          final fin = _polar(a, 6.2);
          c.drawLine(_polar(a, 2.6), fin, _t(const Color(0xFFDC2626), .35));
          c.drawCircle(fin, .8, _r(const Color(0xCCBAE6FD)));
          c.drawCircle(
            fin - const Offset(.25, .25),
            .25,
            _r(const Color(0xFFFFFFFF)),
          );
        }
        c.drawCircle(Offset.zero, 3, _r(const Color(0xFFC2412D)));
        _mosquito(c, const Offset(.5, -.5), 1.3);
      case 'salicornia':
        c.drawCircle(Offset.zero, r, _r(const Color(0xFF7A7468)));
        final rnd = math.Random(9);
        for (var i = 0; i < 22; i++) {
          final q = Offset(
            rnd.nextDouble() * 30 - 15,
            rnd.nextDouble() * 30 - 15,
          );
          final l = 1.2 + rnd.nextDouble() * 1.6;
          c.save();
          c.translate(q.dx, q.dy);
          c.rotate(rnd.nextDouble());
          c.drawRect(
            Rect.fromCenter(center: Offset.zero, width: l, height: l),
            _r(const Color(0xFFFFFFFF)),
          );
          c.drawRect(
            Rect.fromCenter(center: Offset.zero, width: l, height: l),
            _t(const Color(0xFFCBD5E1), .2),
          );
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
      default:
        // La raíz atraviesa capas de tierra hasta el agua de abajo.
        for (var i = 0; i < 4; i++) {
          c.drawRect(
            Rect.fromLTWH(-r, -r + i * 7, 2 * r, 7),
            _r(
              Color.lerp(
                const Color(0xFFC49A6C),
                const Color(0xFF8A5A33),
                i / 3,
              )!,
            ),
          );
        }
        c.drawRect(
          Rect.fromLTWH(-r, -r + 28, 2 * r, 8),
          _r(const Color(0xFF5FA4D3)),
        );
        _rama(
          c,
          const [Offset(0, -r), Offset(1, -4), Offset(-1, 8), Offset(0, 12)],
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
    c.restore();
    c.drawCircle(centro, r, _t(const Color(0xFF334155), 1.6));
    c.drawCircle(centro, r - 1, _t(const Color(0x55FFFFFF), .6));
  }

  @override
  bool shouldRepaint(PintorEjemplar old) =>
      old.planta != planta ||
      old.lupa != lupa ||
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
