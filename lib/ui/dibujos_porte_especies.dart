part of 'dibujos_porte.dart';

// Las especies de «Árbol, arbusto o hierba» que se añadieron al rediseñar
// los niveles: cada una con su forma propia, a su tamaño real.

// ---------------------------------------------------------------------------
// Árboles
// ---------------------------------------------------------------------------

/// Pino piñonero: tronco rojizo y recto, ramas abiertas arriba y copa plana
/// como un paraguas.
void _pino(Canvas c, _Medida m) {
  const corteza = Color(0xFF8B5A3C);
  _tallo(
    c,
    [m.p(0, 0), m.p(.18, 3.5), m.p(-.05, 6.5), m.p(.1, 8.4)],
    m.r(.62),
    m.r(.34),
    corteza,
  );
  // Placas de la corteza.
  final placa = _linea(const Color(0xFF5A3420), math.max(.6, m.r(.05)));
  for (var i = 0; i < 9; i++) {
    final y = .4 + i * .85;
    final x = i.isEven ? -.12 : .1;
    c.drawLine(m.p(x - .12, y), m.p(x + .12, y + .05), placa);
  }
  for (final (x, y) in [
    (-3.4, 9.9),
    (-1.8, 10.8),
    (0.2, 11.2),
    (1.9, 10.7),
    (3.5, 9.8),
  ]) {
    _tallo(
      c,
      [m.p(.08, 8), m.p(x * .45, 8.6 + (y - 8.6) * .4), m.p(x, y)],
      m.r(.26),
      m.r(.08),
      corteza,
    );
  }
  final bolas = _bolasElipse(
    m.p(0, 10.6),
    m.r(4.3),
    m.r(1.35),
    34,
    71,
    rMin: .6,
    rMax: .9,
  );
  _copa(
    c,
    bolas,
    const Color(0xFF2F5D2A),
    const Color(0xFF5B8F45),
    const Color(0xFF1E3D1B),
    semilla: 7,
  );
  // Piñas colgando bajo la copa.
  for (final (x, y) in [(-2.6, 9.8), (-.6, 10.2), (1.4, 9.9), (2.9, 9.7)]) {
    final o = m.p(x, y);
    final t = math.max(2.0, m.r(.14));
    final pina = Rect.fromCenter(center: o, width: t * 1.5, height: t * 1.9);
    c.drawOval(pina, _relleno(const Color(0xFF9A6A3A)));
    c.drawOval(pina, _linea(const Color(0xFF5A3420), .7));
    if (t > 3) {
      c.drawLine(
        pina.topLeft + Offset(t * .2, t * .6),
        pina.bottomRight - Offset(t * .2, t * .6),
        _linea(const Color(0xFF5A3420), .6),
      );
    }
  }
}

/// Castaño: tronco grueso con surcos que giran, copa ancha y erizos.
void _castano(Canvas c, _Medida m) {
  const corteza = Color(0xFF5E4A3A);
  _tallo(
    c,
    [m.p(0, 0), m.p(-.1, 2.5), m.p(.05, 4.6)],
    m.r(1.25),
    m.r(.8),
    corteza,
  );
  _tallo(
    c,
    [m.p(-1.1, 0), m.p(-.4, .35), m.p(0, 1.2)],
    m.r(.4),
    m.r(.2),
    corteza,
  );
  _tallo(c, [m.p(1, 0), m.p(.4, .4), m.p(0, 1.2)], m.r(.38), m.r(.2), corteza);
  // Surcos de la corteza, que suben girando un poco.
  final surco = _linea(const Color(0xFF3B2A1F), math.max(.6, m.r(.07)));
  for (final x in [-.4, -.15, .12, .36]) {
    c.drawPath(
      _suave([m.p(x, .3), m.p(x + .1, 2.2), m.p(x + .22, 4.2)]),
      surco,
    );
  }
  for (final (x, y) in [
    (-4.2, 8.2),
    (4.3, 8.4),
    (-1.8, 10.6),
    (1.9, 10.8),
    (0.0, 11.5),
  ]) {
    _tallo(
      c,
      [m.p(0, 4.3), m.p(x * .5, 4.3 + (y - 4.3) * .45), m.p(x, y)],
      m.r(.5),
      m.r(.12),
      corteza,
    );
  }
  final bolas = _bolasElipse(m.p(0, 9.4), m.r(5.4), m.r(4.1), 28, 91);
  _copa(
    c,
    bolas,
    const Color(0xFF3F7A26),
    const Color(0xFF7DB44A),
    const Color(0xFF285218),
    semilla: 13,
  );
  // Erizos verdes con pinchos.
  final rnd = math.Random(19);
  for (var i = 0; i < 10; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final dd = math.sqrt(rnd.nextDouble()) * .8;
    final o = m.p(math.cos(a) * 4.6 * dd, 9.2 + math.sin(a) * 3.2 * dd);
    final r = math.max(1.8, m.r(.16));
    final pincho = _linea(const Color(0xFFA3C93A), math.max(.5, r * .16));
    for (var k = 0; k < 12; k++) {
      final b = k * math.pi * 2 / 12;
      c.drawLine(o, o + Offset(math.cos(b), math.sin(b)) * r * 1.45, pincho);
    }
    c.drawCircle(o, r, _relleno(const Color(0xFFB5D334)));
    c.drawCircle(o, r, _linea(const Color(0xFF5C7A12), .6));
  }
}

/// Olivo: tronco gris, retorcido y con huecos, y copa de hojas plateadas.
void _olivo(Canvas c, _Medida m) {
  const corteza = Color(0xFF7C7468);
  const oscura = Color(0xFF4A453D);
  // Dos troncos que se retuercen el uno sobre el otro.
  _tallo(
    c,
    [m.p(-.25, 0), m.p(.2, .6), m.p(-.15, 1.2), m.p(.1, 1.9)],
    m.r(.55),
    m.r(.32),
    corteza,
    borde: oscura,
  );
  _tallo(
    c,
    [m.p(.3, 0), m.p(-.1, .7), m.p(.25, 1.3), m.p(0, 1.9)],
    m.r(.42),
    m.r(.26),
    const Color(0xFF8E867A),
    borde: oscura,
  );
  // Un hueco oscuro en el tronco viejo.
  c.drawOval(
    Rect.fromCenter(center: m.p(-.02, .75), width: m.r(.18), height: m.r(.38)),
    _relleno(const Color(0xFF2F2A24)),
  );
  for (final (x, y) in [
    (-2.2, 3.4),
    (2.3, 3.5),
    (-.9, 4.2),
    (1.0, 4.4),
    (0.0, 4.8),
  ]) {
    _tallo(
      c,
      [m.p(0, 1.8), m.p(x * .45, 1.8 + (y - 1.8) * .45), m.p(x, y)],
      m.r(.2),
      m.r(.06),
      corteza,
      borde: oscura,
    );
  }
  final bolas = _bolasElipse(m.p(0, 3.6), m.r(2.75), m.r(1.45), 26, 33);
  _copa(
    c,
    bolas,
    const Color(0xFF6E8257),
    const Color(0xFFB4C29A),
    const Color(0xFF4A5A3C),
    semilla: 29,
  );
  // Aceitunas.
  final rnd = math.Random(23);
  for (var i = 0; i < 16; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final dd = math.sqrt(rnd.nextDouble()) * .85;
    final o = m.p(math.cos(a) * 2.4 * dd, 3.5 + math.sin(a) * 1.2 * dd);
    final r = math.max(1.4, m.r(.06));
    c.drawOval(
      Rect.fromCenter(center: o, width: r * 1.5, height: r * 2),
      _relleno(i.isEven ? const Color(0xFF3B2F4A) : const Color(0xFF6B7F2A)),
    );
  }
}

/// Encina joven: un solo tronquito de madera y una copa pequeña, más baja que
/// el niño.
void _encinaJoven(Canvas c, _Medida m) {
  const corteza = Color(0xFF6B5544);
  _tallo(
    c,
    [m.p(0, 0), m.p(.02, .28), m.p(-.01, .52)],
    m.r(.045),
    m.r(.028),
    corteza,
  );
  for (final (x, y) in [(-.2, .78), (.22, .8), (0.0, .9)]) {
    _tallo(
      c,
      [m.p(0, .5), m.p(x * .5, .5 + (y - .5) * .5), m.p(x, y)],
      m.r(.022),
      m.r(.008),
      corteza,
    );
  }
  final bolas = _bolasElipse(m.p(0, .76), m.r(.33), m.r(.24), 16, 51);
  _copa(
    c,
    bolas,
    const Color(0xFF3F6B21),
    const Color(0xFF6B9A3A),
    const Color(0xFF2B4A17),
    semilla: 5,
  );
  // Una bellota todavía verde, que aún no da.
  final o = m.p(.1, .6);
  final t = math.max(1.6, m.r(.02));
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(0, t * .6),
      width: t * 1.3,
      height: t * 1.9,
    ),
    _relleno(const Color(0xFF84A33A)),
  );
  c.drawOval(
    Rect.fromCenter(center: o, width: t * 1.6, height: t),
    _relleno(const Color(0xFF57534E)),
  );
}

/// Bonsái: un árbol de verdad en una maceta, con su tronco grueso y
/// retorcido, raíces que asoman y la copa en almohadillas.
void _bonsai(Canvas c, _Medida m) {
  const maceta = .1;
  // Maceta baja y alargada, con patitas.
  final pot = Path()
    ..moveTo(m.p(-.24, maceta).dx, m.p(-.24, maceta).dy)
    ..lineTo(m.p(.24, maceta).dx, m.p(.24, maceta).dy)
    ..lineTo(m.p(.2, .015).dx, m.p(.2, .015).dy)
    ..lineTo(m.p(-.2, .015).dx, m.p(-.2, .015).dy)
    ..close();
  c.drawPath(pot, _relleno(const Color(0xFF3F5E7A)));
  c.drawPath(pot, _linea(const Color(0xFF1E3348), 1));
  c.drawLine(
    m.p(-.23, maceta - .015),
    m.p(.23, maceta - .015),
    _linea(const Color(0xFF6B8AA6), math.max(.8, m.r(.008))),
  );
  for (final x in [-.16, .16]) {
    c.drawRect(
      Rect.fromPoints(m.p(x - .025, .015), m.p(x + .025, 0)),
      _relleno(const Color(0xFF1E3348)),
    );
  }
  // Tierra y musgo.
  c.drawOval(
    Rect.fromPoints(m.p(-.22, maceta + .012), m.p(.22, maceta - .008)),
    _relleno(const Color(0xFF5B8A3A)),
  );
  const corteza = Color(0xFF6B5444);
  // Raíces que asoman.
  for (final s in [-1.0, 1.0]) {
    _tallo(
      c,
      [
        m.p(s * .015, maceta + .03),
        m.p(s * .06, maceta + .008),
        m.p(s * .11, maceta),
      ],
      m.r(.025),
      m.r(.008),
      corteza,
    );
  }
  // Tronco en S.
  _tallo(
    c,
    [
      m.p(0, maceta),
      m.p(.05, maceta + .08),
      m.p(-.04, maceta + .17),
      m.p(.02, maceta + .26),
    ],
    m.r(.055),
    m.r(.022),
    corteza,
  );
  for (final (x, y) in [(-.17, .3), (.16, .34), (.0, .41)]) {
    _tallo(
      c,
      [m.p(.0, maceta + .2), m.p(x * .6, y - .02), m.p(x, y)],
      m.r(.016),
      m.r(.006),
      corteza,
    );
  }
  for (final (x, y, rx) in [
    (-.17, .31, .09),
    (.16, .35, .08),
    (0.0, .41, .1),
  ]) {
    _copa(
      c,
      _bolasElipse(
        m.p(x, y),
        m.r(rx),
        m.r(.035),
        10,
        (x * 100).round() + 7,
        rMin: .75,
        rMax: 1.05,
      ),
      const Color(0xFF3F7A26),
      const Color(0xFF7DB44A),
      const Color(0xFF285218),
      semilla: 3,
    );
  }
}

// ---------------------------------------------------------------------------
// Arbustos
// ---------------------------------------------------------------------------

/// Lavanda: mata de tallos de madera abajo, hojas grises y espigas moradas.
void _lavanda(Canvas c, _Medida m) {
  const madera = Color(0xFF7C5A3C);
  final rnd = math.Random(43);
  // La mata de hojas, hasta media altura.
  for (var i = 0; i < 13; i++) {
    final t = i / 12 - .5;
    final pts = [m.p(t * .04, 0), m.p(t * .25, .12), m.p(t * .5, .3)];
    _tallo(c, pts, math.max(1.4, m.r(.012)), math.max(.8, m.r(.005)), madera);
    final s = _muestrear(pts, pasos: 4);
    for (var k = 3; k < s.length; k += 2) {
      final dir = math.atan2((s[k] - s[k - 1]).dy, (s[k] - s[k - 1]).dx);
      for (final lado in [-1, 1]) {
        _hoja(
          c,
          s[k],
          dir + lado * .5,
          math.max(3, m.r(.045)),
          math.max(.7, m.r(.006)),
          (k + lado).isEven ? const Color(0xFF8FA182) : const Color(0xFF6E8466),
        );
      }
    }
  }
  // Varas finas y verdes con la espiga en la punta.
  for (var i = 0; i < 15; i++) {
    final t = i / 14 - .5;
    final h = .5 + rnd.nextDouble() * .1;
    final pts = [m.p(t * .3, .26), m.p(t * .5, h * .7), m.p(t * .7, h)];
    _tallo(c, pts, 1.1, .8, const Color(0xFF7D9466));
    final punta = pts.last;
    final dir = math.atan2((punta - pts[1]).dy, (punta - pts[1]).dx);
    final l = math.max(4.0, m.r(.08));
    for (var k = 0; k < 5; k++) {
      final o = punta - Offset(math.cos(dir), math.sin(dir)) * (l * k / 5);
      c.drawOval(
        Rect.fromCenter(center: o, width: l * .32, height: l * .26),
        _relleno(k.isEven ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED)),
      );
    }
  }
}

/// Jara pringosa: varios tallos de madera, hojas largas y brillantes y flores
/// blancas grandes con una mancha oscura en cada pétalo.
void _jara(Canvas c, _Medida m) {
  _mata(
    c,
    m,
    tallos: 7,
    alto: 1.6,
    abre: 1.0,
    hoja: const Color(0xFF2F5A27),
    hojaClara: const Color(0xFF4E7D3A),
    flor: const Color(0x00FFFFFF),
    largoHoja: .1,
    semilla: 61,
  );
  final rnd = math.Random(67);
  for (var i = 0; i < 9; i++) {
    final a = (i / 8 - .5) * 1.4;
    final h = 1.0 + rnd.nextDouble() * .5;
    final o = m.p(math.sin(a) * h * .55, math.cos(a) * h);
    final r = math.max(4.0, m.r(.075));
    for (var k = 0; k < 5; k++) {
      final b = k * math.pi * 2 / 5 + i;
      final p = o + Offset(math.cos(b), math.sin(b)) * r * .6;
      c.drawCircle(p, r * .62, _relleno(const Color(0xFFFFFFFF)));
      c.drawCircle(p, r * .62, _linea(const Color(0xFFCBD5E1), .5));
      c.drawCircle(
        o + Offset(math.cos(b), math.sin(b)) * r * .42,
        r * .17,
        _relleno(const Color(0xFF7F1D1D)),
      );
    }
    c.drawCircle(o, r * .24, _relleno(const Color(0xFFFACC15)));
  }
}

/// Adelfa: muchos tallos de madera desde el suelo, más alta que el niño,
/// con hojas largas y ramilletes rosas.
void _adelfa(Canvas c, _Medida m) {
  const madera = Color(0xFF8A7A66);
  final rnd = math.Random(83);
  final puntas = <List<Offset>>[];
  for (var i = 0; i < 9; i++) {
    final t = i / 8 - .5;
    final h = 3.5 * (.78 + rnd.nextDouble() * .22) * (1 - t.abs() * .3);
    final pts = [
      m.p(t * .3, 0),
      m.p(t * .9, h * .4),
      m.p(t * 1.9, h * .75),
      m.p(t * 2.5, h),
    ];
    puntas.add(pts);
    _tallo(c, pts, math.max(1.8, m.r(.06)), math.max(.9, m.r(.015)), madera);
  }
  for (final pts in puntas) {
    final s = _muestrear(pts, pasos: 5);
    for (var k = s.length ~/ 2; k < s.length; k += 2) {
      // Hojas de tres en tres, largas y estrechas.
      for (final giro in [-1.0, 0.0, 1.0]) {
        _hoja(
          c,
          s[k],
          -math.pi / 2 + giro * 1.1 + (k.isEven ? .2 : -.2),
          math.max(4.0, m.r(.22)),
          math.max(1.0, m.r(.025)),
          giro == 0 ? const Color(0xFF2F6B2A) : const Color(0xFF3F7F34),
          nervio: const Color(0xFF9CC48A),
        );
      }
    }
    final o = s.last;
    final r = math.max(2.2, m.r(.06));
    for (var k = 0; k < 6; k++) {
      final b = k * math.pi * 2 / 6;
      final p = o + Offset(math.cos(b), math.sin(b)) * r * 1.1;
      c.drawCircle(p, r, _relleno(const Color(0xFFEC4899)));
      c.drawCircle(p, r * .4, _relleno(const Color(0xFFFBCFE8)));
    }
  }
}

/// Boj podado en bola: muchos tallos cortos de madera y una bola tupida de
/// hojitas, recortada con tijeras.
void _boj(Canvas c, _Medida m) {
  const madera = Color(0xFF7C5A3C);
  for (var i = 0; i < 7; i++) {
    final t = i / 6 - .5;
    _tallo(
      c,
      [m.p(t * .06, 0), m.p(t * .22, .12), m.p(t * .4, .3)],
      math.max(1.6, m.r(.03)),
      math.max(1.0, m.r(.015)),
      madera,
    );
  }
  final centro = m.p(0, .58);
  final r = m.r(.52);
  c.drawCircle(
    centro,
    r + math.max(1.0, r * .03),
    _relleno(const Color(0xFF14361A)),
  );
  c.drawCircle(centro, r, _relleno(const Color(0xFF2F6B2A)));
  c.drawCircle(
    centro + Offset(-r * .2, -r * .25),
    r * .62,
    _relleno(const Color(0xFF3F8436)),
  );
  // Hojitas redondas muy juntas.
  final rnd = math.Random(97);
  final hojita = math.max(.8, r * .05);
  for (var i = 0; i < 160; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final d = math.sqrt(rnd.nextDouble()) * r * .96;
    final o = centro + Offset(math.cos(a), math.sin(a)) * d;
    final luz = (o - centro).dy < 0 && (o - centro).dx < 0;
    c.drawOval(
      Rect.fromCenter(center: o, width: hojita * 1.6, height: hojita),
      _relleno(
        luz
            ? const Color(0xFF6FAE4F)
            : (i.isEven ? const Color(0xFF285A22) : const Color(0xFF4C8F3C)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hierbas
// ---------------------------------------------------------------------------

/// Margarita: hojas en roseta y tallos finos con cabezuelas blancas.
void _margarita(Canvas c, _Medida m) {
  const verde = Color(0xFF5E9A2A);
  for (final a in [-2.8, -2.3, -1.9, -1.2, -.8, -.35]) {
    _hoja(
      c,
      m.p(0, .005),
      a,
      math.max(5, m.r(.09)),
      math.max(1.4, m.r(.018)),
      const Color(0xFF4D7C0F),
      nervio: const Color(0xFFA3E635),
    );
  }
  for (final (x, h) in [(-.12, .32), (-.04, .4), (.06, .36), (.13, .28)]) {
    final pts = [m.p(0, 0), m.p(x * .5, h * .5), m.p(x, h)];
    _tallo(c, pts, math.max(1.2, m.r(.006)), math.max(.9, m.r(.004)), verde);
    _hoja(
      c,
      m.p(x * .35, h * .35),
      x < 0 ? -math.pi * .8 : -math.pi * .2,
      math.max(3, m.r(.04)),
      math.max(.8, m.r(.008)),
      const Color(0xFF4D7C0F),
    );
    final o = pts.last;
    final r = math.max(3.0, m.r(.03));
    for (var k = 0; k < 14; k++) {
      final b = k * math.pi * 2 / 14;
      _hoja(c, o, b, r * 1.3, r * .26, const Color(0xFFFFFFFF));
    }
    c.drawCircle(o, r * .45, _relleno(const Color(0xFFFACC15)));
    c.drawCircle(o, r * .45, _linea(const Color(0xFFCA8A04), .6));
  }
}

/// Hoja de diente de león: alargada y con dientes que miran hacia la base.
void _hojaDentada(
  Canvas c,
  Offset base,
  double ang,
  double largo,
  Color color,
) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(ang);
  final a = largo * .13;
  final p = Path()..moveTo(0, 0);
  const dientes = 5;
  for (var i = 0; i < dientes; i++) {
    final x0 = largo * i / dientes;
    final x1 = largo * (i + 1) / dientes;
    final ancho = a * (1 - i / (dientes + 1));
    p
      ..lineTo(x0 + (x1 - x0) * .2, -ancho * .35)
      ..lineTo(x0 - (x1 - x0) * .15, -ancho * 1.1);
  }
  p.lineTo(largo, 0);
  for (var i = dientes - 1; i >= 0; i--) {
    final x0 = largo * i / dientes;
    final x1 = largo * (i + 1) / dientes;
    final ancho = a * (1 - i / (dientes + 1));
    p
      ..lineTo(x0 - (x1 - x0) * .15, ancho * 1.1)
      ..lineTo(x0 + (x1 - x0) * .2, ancho * .35);
  }
  p.close();
  c.drawPath(p, _relleno(color));
  c.drawPath(p, _linea(Color.lerp(color, Colors.black, .35)!, .6));
  c.drawLine(
    Offset.zero,
    Offset(largo * .9, 0),
    _linea(const Color(0xFFBEF264), math.max(.5, a * .15)),
  );
  c.restore();
}

/// Diente de león: roseta de hojas dentadas pegada al suelo y tallos huecos
/// sin hojas, uno con flor, otro con la bola de semillas y un capullo.
void _dienteLeon(Canvas c, _Medida m) {
  for (final a in [-3.0, -2.5, -2.0, -1.1, -.65, -.15]) {
    _hojaDentada(
      c,
      m.p(0, .004),
      a,
      math.max(8, m.r(.15)),
      const Color(0xFF4D7C0F),
    );
  }
  const tallo = Color(0xFF8FB04A);
  // Flor amarilla.
  var pts = [m.p(0, 0), m.p(-.04, .1), m.p(-.07, .2)];
  _tallo(c, pts, math.max(1.6, m.r(.008)), math.max(1.3, m.r(.006)), tallo);
  var o = pts.last;
  final r = math.max(3.5, m.r(.028));
  for (var anillo = 0; anillo < 3; anillo++) {
    for (var k = 0; k < 16; k++) {
      final b = k * math.pi * 2 / 16 + anillo * .2;
      _hoja(
        c,
        o,
        b,
        r * (1.2 - anillo * .3),
        r * .18,
        anillo == 0 ? const Color(0xFFFACC15) : const Color(0xFFF59E0B),
      );
    }
  }
  // Bola de semillas con sus paracaídas.
  pts = [m.p(0, 0), m.p(.05, .14), m.p(.08, .29)];
  _tallo(c, pts, math.max(1.6, m.r(.008)), math.max(1.3, m.r(.006)), tallo);
  o = pts.last;
  final rb = math.max(5.0, m.r(.04));
  final hilo = _linea(const Color(0xFFE2E8F0), .5);
  for (var k = 0; k < 30; k++) {
    final b = k * math.pi * 2 / 30;
    final fin = o + Offset(math.cos(b), math.sin(b)) * rb;
    c.drawLine(o, fin, hilo);
    c.drawCircle(
      fin,
      math.max(.7, rb * .08),
      _relleno(const Color(0xFFF8FAFC)),
    );
  }
  c.drawCircle(o, math.max(1.0, rb * .14), _relleno(const Color(0xFF78716C)));
  // Capullo cerrado.
  pts = [m.p(0, 0), m.p(.02, .06), m.p(.035, .13)];
  _tallo(c, pts, math.max(1.4, m.r(.007)), math.max(1.1, m.r(.005)), tallo);
  o = pts.last;
  c.drawOval(
    Rect.fromCenter(center: o, width: r * .8, height: r * 1.4),
    _relleno(const Color(0xFF65A30D)),
  );
}

/// Ortiga: tallos verdes y cuadrados con hojas dentadas de dos en dos y
/// pelillos que pican.
void _ortiga(Canvas c, _Medida m) {
  const verde = Color(0xFF4D7C0F);
  for (final (x, h) in [(-.12, .72), (.02, .8), (.14, .66)]) {
    final pts = [m.p(x * .3, 0), m.p(x * .6, h * .5), m.p(x, h)];
    _tallo(c, pts, math.max(1.8, m.r(.012)), math.max(1.1, m.r(.006)), verde);
    _pelos(c, pts, math.max(1.6, m.r(.012)), const Color(0xFFF7FEE7));
    final s = _muestrear(pts, pasos: 4);
    for (var k = 2; k < s.length; k += 2) {
      final dir = math.atan2((s[k] - s[k - 1]).dy, (s[k] - s[k - 1]).dx);
      final l = math.max(6.0, m.r(.15 * (1 - k / s.length * .45)));
      for (final lado in [-1, 1]) {
        _hoja(
          c,
          s[k],
          dir + lado * 1.35,
          l,
          l * .5,
          const Color(0xFF3F7A1E),
          nervio: const Color(0xFF9CC48A),
          asimetria: .1,
        );
        // Dientes de la hoja.
        final punta =
            s[k] +
            Offset(math.cos(dir + lado * 1.35), math.sin(dir + lado * 1.35)) *
                l;
        c.drawCircle(
          punta,
          math.max(.6, l * .06),
          _relleno(const Color(0xFF3F7A1E)),
        );
      }
      // Racimos de florecitas colgando.
      if (k > s.length ~/ 2) {
        c.drawLine(
          s[k],
          s[k] + Offset(l * .3, l * .7),
          _linea(const Color(0xFF9BB55A), math.max(.8, l * .1)),
        );
      }
    }
  }
}

/// Platanera: «tronco» de hojas enrolladas, hojas enormes y el racimo de
/// plátanos con su flor morada.
void _platanera(Canvas c, _Medida m) {
  const vaina = Color(0xFF6E8B3D);
  final tronco = [m.p(0, 0), m.p(.04, 1.4), m.p(0, 2.9)];
  _tallo(c, tronco, m.r(.36), m.r(.24), vaina, borde: const Color(0xFF3F5A1E));
  // Las vainas de las hojas, una sobre otra, con manchas pardas.
  final linea = _linea(const Color(0xFF4A6127), math.max(.6, m.r(.02)));
  for (var i = 0; i < 6; i++) {
    final y = .3 + i * .42;
    c.drawPath(
      _suave([m.p(-.17, y), m.p(0, y + .18), m.p(.15, y + .42)]),
      linea,
    );
  }
  final mancha = _relleno(const Color(0xFF7A5A2E).withValues(alpha: .6));
  for (final (x, y) in [(-.08, .6), (.07, 1.3), (-.05, 2.1)]) {
    c.drawOval(
      Rect.fromCenter(center: m.p(x, y), width: m.r(.1), height: m.r(.22)),
      mancha,
    );
  }
  // Racimo de plátanos y la flor colgando.
  final racimo = [m.p(.05, 2.85), m.p(.55, 2.6), m.p(.7, 1.9), m.p(.72, 1.5)];
  _tallo(c, racimo, math.max(1.6, m.r(.05)), math.max(1.2, m.r(.035)), vaina);
  final s = _muestrear(racimo, pasos: 5);
  for (var k = 4; k < s.length - 3; k += 2) {
    for (final lado in [-1.0, 1.0]) {
      _hoja(
        c,
        s[k],
        -math.pi / 2 + lado * .5,
        math.max(3, m.r(.26)),
        math.max(1, m.r(.05)),
        const Color(0xFF9ACD32),
      );
    }
  }
  final flor = s.last;
  c.drawOval(
    Rect.fromCenter(
      center: flor + Offset(0, m.r(.12)),
      width: m.r(.2),
      height: m.r(.34),
    ),
    _relleno(const Color(0xFF7E2B5C)),
  );
  // Hojas enormes que salen de arriba y se arquean.
  for (final (ang, l) in [
    (-2.75, 2.0),
    (-2.25, 2.1),
    (-1.75, 1.9),
    (-1.3, 2.0),
    (-.85, 2.1),
    (-.4, 1.9),
  ]) {
    final base = m.p(0, 2.85);
    final dir = Offset(math.cos(ang), math.sin(ang));
    final medio = base + dir * m.r(l * .5) + Offset(0, -m.r(.25));
    final fin = base + dir * m.r(l) + Offset(0, m.r(.15));
    final nervio = [base, medio, fin];
    final sm = _muestrear(nervio, pasos: 6);
    final ancho = m.r(.3);
    final izq = <Offset>[];
    final der = <Offset>[];
    for (var i = 0; i < sm.length; i++) {
      final a = sm[math.max(0, i - 1)];
      final b = sm[math.min(sm.length - 1, i + 1)];
      var d = b - a;
      d = d / math.max(.001, d.distance);
      final n = Offset(-d.dy, d.dx);
      final t = i / (sm.length - 1);
      final g = ancho * math.sin(math.pi * (.08 + t * .9)).clamp(.15, 1.0);
      izq.add(sm[i] + n * g);
      der.add(sm[i] - n * g * .9);
    }
    final hoja = Path()..moveTo(izq.first.dx, izq.first.dy);
    for (final q in izq.skip(1)) {
      hoja.lineTo(q.dx, q.dy);
    }
    for (final q in der.reversed) {
      hoja.lineTo(q.dx, q.dy);
    }
    hoja.close();
    c.drawPath(hoja, _relleno(const Color(0xFF4F9A2E)));
    c.drawPath(hoja, _linea(const Color(0xFF2E5E18), .8));
    c.drawPath(
      _suave(nervio),
      _linea(const Color(0xFFD9F99D), math.max(.8, m.r(.03))),
    );
    // Rasgados de la hoja.
    final corte = _linea(const Color(0xFFEFF6E8), math.max(.6, m.r(.015)));
    for (var i = 3; i < sm.length - 2; i += 4) {
      c.drawLine(sm[i], izq[i], corte);
    }
  }
}

/// La platanera un año después: el «tronco» que dio plátanos se ha secado y
/// de la base ha brotado otro nuevo.
void _plataneraRebrota(Canvas c, _Medida m) {
  const seco = Color(0xFF9C7A4E);
  _tallo(
    c,
    [m.p(-.35, 0), m.p(-.36, .9), m.p(-.38, 1.6)],
    m.r(.34),
    m.r(.26),
    seco,
  );
  for (final ang in [-2.6, -.6]) {
    final base = m.p(-.38, 1.55);
    final fin = base + Offset(math.cos(ang), math.sin(ang).abs()) * m.r(1.1);
    _tallo(
      c,
      [base, Offset.lerp(base, fin, .5)! + Offset(0, m.r(.1)), fin],
      m.r(.1),
      m.r(.05),
      seco,
    );
  }
  // El hijo nuevo, verde y más bajo.
  final hijo = _Medida(m.p(.45, 0), m.ppm, 2.2, m.doblez);
  _tallo(
    c,
    [hijo.p(0, 0), hijo.p(.02, .8), hijo.p(0, 1.4)],
    m.r(.22),
    m.r(.15),
    const Color(0xFF6E8B3D),
  );
  for (final (ang, l) in [(-2.5, 1.1), (-1.7, 1.2), (-.9, 1.1), (-.4, 1.0)]) {
    final base = hijo.p(0, 1.4);
    final fin = base + Offset(math.cos(ang), math.sin(ang)) * m.r(l);
    _hoja(
      c,
      base,
      math.atan2((fin - base).dy, (fin - base).dx),
      m.r(l),
      m.r(.16),
      const Color(0xFF5DAA35),
      nervio: const Color(0xFFD9F99D),
    );
  }
}
