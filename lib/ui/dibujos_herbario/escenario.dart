part of '../dibujos_herbario.dart';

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
      const zonaRoca = Rect.fromLTRB(0, _rocaDesierto, 100, altoEscena);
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
      const agua = Rect.fromLTRB(0, _aguaCharca, 100, 61);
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
      const zona = Rect.fromLTRB(0, 52, 100, altoEscena);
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
        const concha = Rect.fromLTWH(-1.2, -1, 2.4, 2);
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
