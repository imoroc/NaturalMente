import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos de las cartas de «Memoria de las plantas», hechos con código en un
// cuadro de 100 × 100. Estilo de lámina: contorno suave, volumen con
// degradados y un brillo. Cada carta tiene su dibujo, también las que
// explican qué hace una parte, para que se recuerden por la imagen. Ningún
// dibujo repite el de su pareja.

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

Paint _bola(Offset o, double r, List<Color> colores) => Paint()
  ..isAntiAlias = true
  ..shader = RadialGradient(
    center: const Alignment(-.35, -.4),
    colors: colores,
  ).createShader(Rect.fromCircle(center: o, radius: r));

Color _osc(Color c, double t) => Color.lerp(c, Colors.black, t)!;
Color _cla(Color c, double t) => Color.lerp(c, Colors.white, t)!;

Offset _polar(double a, double r) => Offset(math.cos(a), math.sin(a)) * r;

/// Tallo o raíz que se afina de [g0] a [g1] siguiendo una curva por [pts].
void _rama(
  Canvas c,
  List<Offset> pts,
  double g0,
  double g1,
  Color color, {
  Color? borde,
}) {
  final camino = Path()..moveTo(pts.first.dx, pts.first.dy);
  if (pts.length == 2) {
    camino.lineTo(pts[1].dx, pts[1].dy);
  } else {
    for (var i = 1; i < pts.length - 1; i++) {
      final m = Offset.lerp(pts[i], pts[i + 1], .5)!;
      final fin = i == pts.length - 2 ? pts.last : m;
      camino.quadraticBezierTo(pts[i].dx, pts[i].dy, fin.dx, fin.dy);
    }
  }
  final metrica = camino.computeMetrics().first;
  const n = 24;
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final tg = metrica.getTangentForOffset(metrica.length * i / n)!;
    final normal = Offset(-tg.vector.dy, tg.vector.dx);
    final g = (g0 + (g1 - g0) * i / n) / 2;
    izq.add(tg.position + normal * g);
    der.add(tg.position - normal * g);
  }
  final forma = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in [...izq.skip(1), ...der.reversed]) {
    forma.lineTo(q.dx, q.dy);
  }
  forma.close();
  c.drawPath(forma, _r(color));
  c.drawPath(forma, _t(borde ?? _osc(color, .4), math.max(.5, g0 * .12)));
  if (g0 >= 3) {
    c.drawPath(
      metrica
          .extractPath(metrica.length * .08, metrica.length * .8)
          .shift(Offset(-g0 * .18, 0)),
      _t(Colors.white.withValues(alpha: .3), g0 * .16),
    );
  }
}

/// Hoja con nervios de [base] hacia [ang].
void _hoja(
  Canvas c,
  Offset base,
  double ang,
  double largo, {
  double ancho = .42,
  Color color = const Color(0xFF4CAF50),
  Color? nervio,
  bool dentada = false,
}) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(ang);
  final w = largo * ancho;
  final p = Path()..moveTo(0, 0);
  if (dentada) {
    const n = 7;
    final arriba = <Offset>[];
    for (var i = 1; i <= n; i++) {
      final f = i / (n + 1);
      final ww = w * math.sin(f * _pi) * (i.isEven ? 1.08 : .9);
      arriba.add(Offset(largo * f, -ww));
    }
    for (final q in arriba) {
      p.lineTo(q.dx, q.dy);
    }
    p.lineTo(largo, 0);
    for (final q in arriba.reversed) {
      p.lineTo(q.dx, -q.dy);
    }
    p.close();
  } else {
    p
      ..cubicTo(largo * .3, -w * 1.2, largo * .8, -w * .7, largo, 0)
      ..cubicTo(largo * .8, w * .7, largo * .3, w * 1.2, 0, 0)
      ..close();
  }
  final zona = Rect.fromLTRB(0, -w, largo, w);
  c.drawPath(p, _g(zona, [_cla(color, .3), color, _osc(color, .2)]));
  c.save();
  c.clipPath(p);
  c.drawRect(
    Rect.fromLTRB(0, w * .05, largo, w * 1.3),
    _r(const Color(0x1A000000)),
  );
  final fino = _t(
    (nervio ?? _osc(color, .35)).withValues(alpha: .6),
    largo * .016,
  );
  for (final f in const [.25, .42, .59, .76]) {
    for (final lado in const [-1.0, 1.0]) {
      c.drawLine(
        Offset(largo * f, 0),
        Offset(largo * (f + .14), lado * w * .75),
        fino,
      );
    }
  }
  c.restore();
  c.drawPath(p, _t(_osc(color, .45), largo * .022));
  c.drawLine(
    Offset.zero,
    Offset(largo * .92, 0),
    _t(nervio ?? _osc(color, .3), largo * .03),
  );
  c.restore();
}

/// Gota de agua con brillo.
void _gota(
  Canvas c,
  Offset o,
  double alto, {
  Color color = const Color(0xFF38BDF8),
}) {
  final w = alto * .62;
  final p = Path()
    ..moveTo(o.dx, o.dy - alto * .55)
    ..cubicTo(
      o.dx + w * .2,
      o.dy - alto * .2,
      o.dx + w * .56,
      o.dy + alto * .05,
      o.dx + w * .5,
      o.dy + alto * .2,
    )
    ..arcToPoint(
      Offset(o.dx - w * .5, o.dy + alto * .2),
      radius: Radius.circular(w * .5),
    )
    ..cubicTo(
      o.dx - w * .56,
      o.dy + alto * .05,
      o.dx - w * .2,
      o.dy - alto * .2,
      o.dx,
      o.dy - alto * .55,
    )
    ..close();
  c.drawPath(p, _g(p.getBounds(), [_cla(color, .4), color, _osc(color, .15)]));
  c.drawPath(p, _t(_osc(color, .35), alto * .05));
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-w * .18, alto * .02),
      width: w * .22,
      height: alto * .26,
    ),
    _r(Colors.white.withValues(alpha: .75)),
  );
}

/// Bloque de tierra cortada entre [arriba] y [abajo], con piedrecitas.
void _tierra(Canvas c, double arriba, double abajo, {bool hierba = true}) {
  final zona = Rect.fromLTRB(6, arriba, 94, abajo);
  final rr = RRect.fromRectAndCorners(
    zona,
    bottomLeft: const Radius.circular(10),
    bottomRight: const Radius.circular(10),
  );
  c.drawRRect(rr, _g(zona, const [Color(0xFFB88B5C), Color(0xFF7A5232)]));
  final rnd = math.Random(3);
  for (var i = 0; i < 26; i++) {
    final q = Offset(
      10 + rnd.nextDouble() * 80,
      arriba + 4 + rnd.nextDouble() * (abajo - arriba - 8),
    );
    c.drawOval(
      Rect.fromCenter(
        center: q,
        width: 1.6 + rnd.nextDouble() * 2,
        height: 1.2 + rnd.nextDouble(),
      ),
      _r(i % 4 == 0 ? const Color(0xFFD6C3A5) : const Color(0x55402814)),
    );
  }
  c.drawRRect(rr, _t(const Color(0xFF5A3A22), 1));
  if (hierba) {
    final verde = _t(const Color(0xFF65A30D), 1.2);
    for (var x = 9.0; x < 92; x += 4.2) {
      c.drawLine(Offset(x, arriba + .5), Offset(x - 1, arriba - 3.2), verde);
      c.drawLine(
        Offset(x + 1.4, arriba + .5),
        Offset(x + 2.4, arriba - 2.6),
        verde,
      );
    }
  }
}

/// Flor de cinco pétalos vista de frente.
void _florFrente(
  Canvas c,
  Offset o,
  double r, {
  List<Color> petalo = const [Color(0xFFFBCFE8), Color(0xFFEC4899)],
  Color centro = const Color(0xFFFACC15),
  int petalos = 5,
}) {
  for (var i = 0; i < petalos; i++) {
    final a = -_pi / 2 + i * 2 * _pi / petalos;
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(a);
    final p = Path()
      ..moveTo(0, 0)
      ..cubicTo(r * .3, -r * .55, r * 1.05, -r * .5, r, 0)
      ..cubicTo(r * 1.05, r * .5, r * .3, r * .55, 0, 0)
      ..close();
    c.drawPath(
      p,
      _g(
        Rect.fromLTRB(0, -r * .5, r, r * .5),
        petalo,
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawPath(p, _t(_osc(petalo.last, .35), r * .04));
    c.drawLine(
      Offset(r * .2, 0),
      Offset(r * .7, 0),
      _t(_osc(petalo.last, .2).withValues(alpha: .5), r * .03),
    );
    c.restore();
  }
  c.drawCircle(
    o,
    r * .28,
    _bola(o, r * .28, [_cla(centro, .4), centro, _osc(centro, .3)]),
  );
}

/// Abeja de perfil mirando a la derecha.
void _abeja(Canvas c, Offset o, double e, {bool polen = true}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e);
  // Alas.
  for (final (dx, a) in const [(-2.0, -.5), (3.0, -.2)]) {
    c.save();
    c.translate(dx, -6);
    c.rotate(a);
    final ala = Rect.fromCenter(
      center: const Offset(0, -6),
      width: 9,
      height: 15,
    );
    c.drawOval(ala, _r(const Color(0xAAE0F2FE)));
    c.drawOval(ala, _t(const Color(0xFF7DA7C7), .6));
    c.restore();
  }
  // Cuerpo a rayas.
  final cuerpo = Rect.fromCenter(center: Offset.zero, width: 22, height: 14);
  c.save();
  c.clipPath(Path()..addOval(cuerpo));
  c.drawOval(
    cuerpo,
    _bola(Offset.zero, 11, const [
      Color(0xFFFDE68A),
      Color(0xFFF59E0B),
      Color(0xFFB45309),
    ]),
  );
  for (final x in const [-5.0, 0.0, 5.0]) {
    c.drawRect(
      Rect.fromLTWH(x - 1.4, -8, 2.8, 16),
      _r(const Color(0xFF292524)),
    );
  }
  c.restore();
  c.drawOval(cuerpo, _t(const Color(0xFF292524), .8));
  // Aguijón y cabeza.
  c.drawPath(
    Path()
      ..moveTo(-11, -1)
      ..lineTo(-14, 0)
      ..lineTo(-11, 1.4)
      ..close(),
    _r(const Color(0xFF292524)),
  );
  c.drawCircle(
    const Offset(12.5, -1),
    5,
    _bola(const Offset(12.5, -1), 5, const [
      Color(0xFF57534E),
      Color(0xFF1C1917),
    ]),
  );
  c.drawCircle(const Offset(14.4, -2.4), 1.3, _r(Colors.white));
  c.drawCircle(const Offset(14.8, -2.4), .7, _r(const Color(0xFF1C1917)));
  final antena = _t(const Color(0xFF1C1917), .7);
  c.drawPath(
    Path()
      ..moveTo(13, -5)
      ..quadraticBezierTo(15, -10, 18, -10),
    antena,
  );
  c.drawPath(
    Path()
      ..moveTo(11.5, -5.5)
      ..quadraticBezierTo(12, -11, 14.5, -12),
    antena,
  );
  // Patas con cestillos de polen.
  final pata = _t(const Color(0xFF292524), .8);
  for (final x in const [-3.0, 1.0, 5.0]) {
    c.drawLine(Offset(x, 6), Offset(x - 1.5, 11), pata);
  }
  if (polen) {
    c.drawCircle(
      const Offset(-4.6, 10.6),
      2.6,
      _bola(const Offset(-4.6, 10.6), 2.6, const [
        Color(0xFFFEF08A),
        Color(0xFFF59E0B),
      ]),
    );
    c.drawCircle(
      const Offset(3.5, 11),
      2.2,
      _bola(const Offset(3.5, 11), 2.2, const [
        Color(0xFFFEF08A),
        Color(0xFFF59E0B),
      ]),
    );
  }
  c.restore();
}

/// Un grano de polen con pinchos.
void _granoPolen(Canvas c, Offset o, double r) {
  final p = _t(const Color(0xFFB45309), r * .14);
  for (var i = 0; i < 14; i++) {
    final a = i * 2 * _pi / 14;
    c.drawLine(o + _polar(a, r * .85), o + _polar(a, r * 1.3), p);
  }
  c.drawCircle(
    o,
    r,
    _bola(o, r, const [
      Color(0xFFFEF9C3),
      Color(0xFFFACC15),
      Color(0xFFCA8A04),
    ]),
  );
  c.drawCircle(o, r, _t(const Color(0xFFA16207), r * .1));
  final rnd = math.Random(r.round());
  for (var i = 0; i < 6; i++) {
    c.drawCircle(
      o + _polar(rnd.nextDouble() * 6.3, r * rnd.nextDouble() * .7),
      r * .1,
      _r(const Color(0x66A16207)),
    );
  }
}

/// Sol con rayos.
void _sol(Canvas c, Offset o, double r) {
  c.drawCircle(o, r * 1.9, _r(const Color(0x33FDE047)));
  for (var i = 0; i < 12; i++) {
    final a = i * _pi / 6;
    final rayo = Path()
      ..moveTo(
        (o + _polar(a - .12, r * 1.15)).dx,
        (o + _polar(a - .12, r * 1.15)).dy,
      )
      ..lineTo(
        (o + _polar(a, r * (i.isEven ? 1.75 : 1.5))).dx,
        (o + _polar(a, r * (i.isEven ? 1.75 : 1.5))).dy,
      )
      ..lineTo(
        (o + _polar(a + .12, r * 1.15)).dx,
        (o + _polar(a + .12, r * 1.15)).dy,
      )
      ..close();
    c.drawPath(rayo, _r(const Color(0xFFF59E0B)));
  }
  c.drawCircle(
    o,
    r,
    _bola(o, r, const [
      Color(0xFFFEF9C3),
      Color(0xFFFACC15),
      Color(0xFFEA8A0C),
    ]),
  );
  c.drawCircle(o, r, _t(const Color(0xFFD97706), r * .06));
}

/// Bellota con su caperuza.
void _bellota(Canvas c, Offset o, double e, double ang) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(ang);
  c.scale(e);
  final fruto = Path()
    ..moveTo(-6, -2)
    ..cubicTo(-7, 8, -2, 14, 0, 15)
    ..cubicTo(2, 14, 7, 8, 6, -2)
    ..close();
  c.drawPath(
    fruto,
    _g(
      const Rect.fromLTRB(-7, -2, 7, 15),
      const [Color(0xFFD9A15B), Color(0xFF9A6332)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  c.drawPath(fruto, _t(const Color(0xFF6B4423), .6));
  c.drawLine(
    const Offset(-3, 1),
    const Offset(-2.2, 9),
    _t(const Color(0x66FFFFFF), 1.2),
  );
  final capa = Rect.fromCenter(
    center: const Offset(0, -2.5),
    width: 15,
    height: 9,
  );
  c.drawArc(capa, _pi, _pi, true, _r(const Color(0xFF8A6B3E)));
  c.drawRect(
    Rect.fromLTRB(
      capa.left,
      capa.center.dy - .2,
      capa.right,
      capa.center.dy + 1.5,
    ),
    _r(const Color(0xFF8A6B3E)),
  );
  final escama = _t(const Color(0xFF5C4524), .5);
  for (var y = -6.0; y < 1; y += 2) {
    for (var x = -6.0; x < 7; x += 2.4) {
      c.drawArc(
        Rect.fromCenter(
          center: Offset(x + (y.round().isEven ? 0 : 1.2), y),
          width: 2.4,
          height: 1.6,
        ),
        0,
        _pi,
        false,
        escama,
      );
    }
  }
  c.drawLine(
    const Offset(0, -7),
    const Offset(.6, -9.5),
    _t(const Color(0xFF5C4524), 1),
  );
  c.restore();
}

/// Espiga de trigo inclinada [ang] desde la vertical.
void _espiga(
  Canvas c,
  Offset base,
  double alto,
  double ang, {
  Color color = const Color(0xFFE0B04A),
}) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(ang);
  c.drawPath(
    Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(1, -alto * .5, 0, -alto * .62),
    _t(_osc(color, .2), 1.3),
  );
  for (var i = 0; i < 7; i++) {
    final y = -alto * .62 - i * alto * .055;
    for (final lado in const [-1.0, 1.0]) {
      c.save();
      c.translate(lado * 1.4, y);
      c.rotate(lado * .5);
      final grano = Rect.fromCenter(
        center: Offset.zero,
        width: 3.4,
        height: 5.4,
      );
      c.drawOval(
        grano,
        _bola(Offset.zero, 3, [_cla(color, .35), color, _osc(color, .2)]),
      );
      c.drawOval(grano, _t(_osc(color, .4), .4));
      c.drawLine(
        const Offset(0, -2.6),
        Offset(lado * 1.5, -9),
        _t(_osc(color, .1), .35),
      );
      c.restore();
    }
  }
  c.restore();
}

// ── Las cartas ───────────────────────────────────────────────────────────

/// Dibujo de una carta de la memoria, por su id de dibujo o de icono.
class PintorCartaMemoria extends CustomPainter {
  const PintorCartaMemoria(this.id);

  final String id;

  /// Los ids que tienen dibujo propio.
  static const ids = {
    'raiz',
    'hoja',
    'fruto',
    'tallo',
    'flor',
    'hoja-caduca',
    'encina',
    'abeja-polen',
    'flor-estambres',
    'flor-pistilo',
    'trigo',
    'amapola',
    'agua',
    'sol',
    'semillas',
    'polen',
    'otono',
    'savia',
    'bellota',
    'harina',
    'campo',
    'fotosintesis',
    'sales',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado / 100);
    switch (id) {
      case 'raiz':
        _raiz(canvas);
      case 'hoja':
        _hojaCarta(canvas);
      case 'fruto':
        _fruto(canvas);
      case 'tallo':
        _tallo(canvas);
      case 'flor':
        _flor(canvas);
      case 'hoja-caduca':
        _hojaCaduca(canvas);
      case 'encina':
        _encina(canvas);
      case 'abeja-polen':
        _abejaFlor(canvas);
      case 'flor-estambres':
        _florCorte(canvas, estambres: true);
      case 'flor-pistilo':
        _florCorte(canvas, estambres: false);
      case 'trigo':
        _trigo(canvas);
      case 'amapola':
        _amapola(canvas);
      case 'agua':
        _agua(canvas);
      case 'sol':
        _solCarta(canvas);
      case 'semillas':
        _semillas(canvas);
      case 'polen':
        _polen(canvas);
      case 'otono':
        _otono(canvas);
      case 'savia':
        _savia(canvas);
      case 'bellota':
        _bellotas(canvas);
      case 'harina':
        _harina(canvas);
      case 'campo':
        _campo(canvas);
      case 'fotosintesis':
        _fotosintesis(canvas);
      case 'sales':
        _sales(canvas);
    }
    canvas.restore();
  }

  void _raiz(Canvas c) {
    _tierra(c, 30, 96);
    // Un poco de planta arriba.
    _rama(
      c,
      const [Offset(50, 31), Offset(50, 18), Offset(51, 8)],
      3.4,
      2.2,
      const Color(0xFF65A34A),
    );
    _hoja(c, const Offset(50, 20), -_pi + .5, 18);
    _hoja(c, const Offset(51, 14), -.45, 16);
    // Raíz principal, secundarias y pelillos.
    const color = Color(0xFFEAD7B0);
    const borde = Color(0xFF9A7448);
    _rama(
      c,
      const [Offset(50, 30), Offset(51, 55), Offset(49, 76), Offset(50, 92)],
      5.5,
      1.2,
      color,
      borde: borde,
    );
    for (final (y, dx, dy) in const [
      (40.0, -22.0, 10.0),
      (44.0, 20.0, 12.0),
      (56.0, -16.0, 14.0),
      (60.0, 18.0, 12.0),
      (72.0, -12.0, 10.0),
      (75.0, 10.0, 11.0),
    ]) {
      final o = Offset(50.5, y);
      _rama(
        c,
        [o, o + Offset(dx * .5, dy * .3), o + Offset(dx, dy)],
        2.4,
        .7,
        color,
        borde: borde,
      );
      final pelo = _t(const Color(0xAADCC6A0), .4);
      for (var k = 1; k <= 3; k++) {
        final q = o + Offset(dx * k / 4, dy * k / 4 * .8);
        c.drawLine(q, q + Offset(dx.sign * .6, 2.2), pelo);
      }
    }
  }

  void _hojaCarta(Canvas c) {
    _rama(
      c,
      const [Offset(20, 86), Offset(28, 78), Offset(34, 70)],
      3,
      2.2,
      const Color(0xFF4D8A35),
    );
    _hoja(
      c,
      const Offset(32, 72),
      -_pi / 4,
      74,
      ancho: .4,
      color: const Color(0xFF43A047),
      nervio: const Color(0xFFD9F2C4),
    );
    // Una gota de rocío.
    _gota(c, const Offset(58, 40), 9);
  }

  void _fruto(Canvas c) {
    // Manzana roja con su rabito y una hoja.
    const o = Offset(50, 58);
    final manzana = Path()
      ..moveTo(50, 32)
      ..cubicTo(62, 24, 84, 30, 82, 54)
      ..cubicTo(80, 76, 64, 88, 56, 86)
      ..cubicTo(53, 85, 47, 85, 44, 86)
      ..cubicTo(36, 88, 20, 76, 18, 54)
      ..cubicTo(16, 30, 38, 24, 50, 32)
      ..close();
    c.drawPath(
      manzana,
      _bola(o, 36, const [
        Color(0xFFFF8A80),
        Color(0xFFE53935),
        Color(0xFF9F1D1D),
      ]),
    );
    c.drawPath(manzana, _t(const Color(0xFF7F1D1D), 1.2));
    c.drawOval(
      Rect.fromCenter(center: const Offset(34, 46), width: 9, height: 14),
      _r(const Color(0x66FFFFFF)),
    );
    for (final (x, y) in const [
      (62.0, 50.0),
      (68.0, 62.0),
      (56.0, 70.0),
      (40.0, 64.0),
    ]) {
      c.drawCircle(Offset(x, y), .9, _r(const Color(0x55FFE0B2)));
    }
    _rama(
      c,
      const [Offset(50, 34), Offset(51, 24), Offset(54, 16)],
      2.6,
      1.8,
      const Color(0xFF7C5A3A),
    );
    _hoja(c, const Offset(53, 21), -.5, 22, color: const Color(0xFF4CAF50));
  }

  void _tallo(Canvas c) {
    // Un tallo con nudos, hojas y una yema arriba.
    _rama(
      c,
      const [Offset(50, 96), Offset(48, 60), Offset(52, 28), Offset(50, 10)],
      9,
      5,
      const Color(0xFF6DAE4A),
    );
    for (final y in const [70.0, 46.0, 26.0]) {
      c.drawLine(
        Offset(45, y),
        Offset(55, y - .6),
        _t(const Color(0xFF3F6E2A), 1.2),
      );
    }
    _hoja(c, const Offset(46, 70), _pi + .45, 32);
    _hoja(c, const Offset(54, 46), -.45, 30);
    _hoja(c, const Offset(47, 26), _pi + .55, 24);
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 9), width: 7, height: 10),
      _bola(const Offset(50, 9), 5, const [
        Color(0xFFD9F99D),
        Color(0xFF65A30D),
      ]),
    );
  }

  void _flor(Canvas c) {
    _rama(
      c,
      const [Offset(50, 96), Offset(52, 70), Offset(50, 46)],
      4,
      3,
      const Color(0xFF5B9C3C),
    );
    _hoja(c, const Offset(51, 78), -.55, 26);
    _hoja(c, const Offset(51, 70), _pi + .5, 22);
    _florFrente(c, const Offset(50, 32), 26);
    // Estambres alrededor del centro.
    for (var i = 0; i < 10; i++) {
      final a = i * 2 * _pi / 10;
      final fin = const Offset(50, 32) + _polar(a, 10);
      c.drawLine(
        const Offset(50, 32) + _polar(a, 6),
        fin,
        _t(const Color(0xFFCA8A04), .8),
      );
      c.drawCircle(fin, 1.3, _r(const Color(0xFFF59E0B)));
    }
  }

  void _hojaCaduca(Canvas c) {
    // Hoja de roble lobulada que se vuelve naranja.
    c.save();
    c.translate(50, 52);
    c.rotate(-.5);
    final pts = <Offset>[const Offset(0, 40)];
    for (var i = 0; i < 6; i++) {
      final y = 30 - i * 12.0;
      final w = 16 + 6 * math.sin(i / 5 * _pi) - i * 1.2;
      pts.add(Offset(w, y + 4));
      pts.add(Offset(w * .55, y - 2));
    }
    pts.add(const Offset(0, -44));
    final p = Path()..moveTo(0, 40);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      p.quadraticBezierTo((a.dx + b.dx) / 2 + 3, (a.dy + b.dy) / 2, b.dx, b.dy);
    }
    for (var i = pts.length - 2; i >= 0; i--) {
      final a = pts[i + 1], b = pts[i];
      p.quadraticBezierTo(
        -((a.dx + b.dx) / 2 + 3),
        (a.dy + b.dy) / 2,
        -b.dx,
        b.dy,
      );
    }
    p.close();
    c.drawPath(
      p,
      _g(const Rect.fromLTRB(-24, -44, 24, 40), const [
        Color(0xFFDC2626),
        Color(0xFFF97316),
        Color(0xFFFACC15),
        Color(0xFF84CC16),
      ]),
    );
    c.drawPath(p, _t(const Color(0xFF9A3412), 1));
    final nervio = _t(const Color(0xFF9A3412).withValues(alpha: .7), 1.1);
    c.drawLine(const Offset(0, 46), const Offset(0, -40), nervio);
    for (var i = 0; i < 6; i++) {
      final y = 30 - i * 12.0;
      c.drawLine(Offset(0, y + 6), Offset(13, y + 1), _t(nervio.color, .6));
      c.drawLine(Offset(0, y + 6), Offset(-13, y + 1), _t(nervio.color, .6));
    }
    c.restore();
  }

  void _encina(Canvas c) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 92), width: 70, height: 8),
      _r(const Color(0x334D7C0F)),
    );
    // Tronco gris oscuro con ramas.
    _rama(
      c,
      const [Offset(50, 92), Offset(48, 72), Offset(50, 56)],
      10,
      7,
      const Color(0xFF6B5B4E),
    );
    _rama(
      c,
      const [Offset(49, 64), Offset(38, 54), Offset(30, 50)],
      4,
      2,
      const Color(0xFF6B5B4E),
    );
    _rama(
      c,
      const [Offset(50, 62), Offset(62, 52), Offset(70, 48)],
      4,
      2,
      const Color(0xFF6B5B4E),
    );
    for (final y in const [70.0, 78.0, 86.0]) {
      c.drawLine(
        Offset(46, y),
        Offset(53, y - 1.5),
        _t(const Color(0x664A3B30), .8),
      );
    }
    // Copa redonda, densa y verde oscuro todo el año.
    for (final (x, y, r, color) in const [
      (30.0, 44.0, 16.0, Color(0xFF2F5E2E)),
      (70.0, 44.0, 16.0, Color(0xFF2F5E2E)),
      (50.0, 30.0, 22.0, Color(0xFF3A6B35)),
      (36.0, 30.0, 14.0, Color(0xFF3A6B35)),
      (64.0, 30.0, 14.0, Color(0xFF3A6B35)),
      (50.0, 46.0, 16.0, Color(0xFF34622F)),
    ]) {
      c.drawCircle(
        Offset(x, y),
        r,
        _bola(Offset(x, y), r, [_cla(color, .25), color, _osc(color, .25)]),
      );
    }
    final rnd = math.Random(8);
    for (var i = 0; i < 50; i++) {
      final q = Offset(18 + rnd.nextDouble() * 64, 12 + rnd.nextDouble() * 46);
      if ((q - const Offset(50, 36)).distance > 30) continue;
      _hoja(
        c,
        q,
        rnd.nextDouble() * 6.3,
        4.5,
        ancho: .5,
        color: i.isEven ? const Color(0xFF557F45) : const Color(0xFF2E5528),
      );
    }
  }

  void _abejaFlor(Canvas c) {
    _rama(
      c,
      const [Offset(40, 98), Offset(38, 82), Offset(36, 70)],
      3,
      2.4,
      const Color(0xFF5B9C3C),
    );
    _florFrente(
      c,
      const Offset(36, 62),
      18,
      petalo: const [Color(0xFFE9D5FF), Color(0xFF9333EA)],
    );
    // Rastro de vuelo con polen.
    final rastro = _t(const Color(0x8892400E), .8);
    for (var i = 0; i < 6; i++) {
      final a = i * .5;
      c.drawCircle(
        Offset(44 + i * 4, 52 - math.sin(a) * 6 - i * 3),
        .9,
        _r(rastro.color),
      );
    }
    _abeja(c, const Offset(66, 30), 1.6);
  }

  void _florCorte(Canvas c, {required bool estambres}) {
    // Una flor abierta por la mitad: pétalos claros y la parte que
    // importa resaltada.
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 90), width: 50, height: 6),
      _r(const Color(0x22000000)),
    );
    _rama(
      c,
      const [Offset(50, 96), Offset(50, 76)],
      5,
      4.6,
      const Color(0xFF5B9C3C),
    );
    // Receptáculo.
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 74), width: 22, height: 10),
      _r(const Color(0xFF6DAE4A)),
    );
    // Pétalos en corte, a los lados.
    for (final lado in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(50 + lado * 8, 72)
        ..cubicTo(50 + lado * 30, 70, 50 + lado * 44, 46, 50 + lado * 36, 26)
        ..cubicTo(50 + lado * 30, 40, 50 + lado * 18, 58, 50 + lado * 6, 70)
        ..close();
      c.drawPath(
        p,
        _g(
          const Rect.fromLTRB(10, 26, 90, 72),
          estambres
              ? const [Color(0xFFFFE4E6), Color(0xFFFDA4AF)]
              : const [Color(0xFFE0F2FE), Color(0xFF93C5FD)],
        ),
      );
      c.drawPath(
        p,
        _t(estambres ? const Color(0xFFBE123C) : const Color(0xFF1D4ED8), .8),
      );
    }
    // Pistilo en el centro: ovario, estilo y estigma.
    final colorPistilo = estambres
        ? const Color(0xFFBBD7A6)
        : const Color(0xFF16A34A);
    final ovario = Rect.fromCenter(
      center: const Offset(50, 64),
      width: 14,
      height: 14,
    );
    c.drawOval(
      ovario,
      _bola(ovario.center, 8, [
        _cla(colorPistilo, .35),
        colorPistilo,
        _osc(colorPistilo, .25),
      ]),
    );
    c.drawOval(ovario, _t(_osc(colorPistilo, .45), .8));
    if (!estambres) {
      for (final (x, y) in const [(47.0, 62.0), (53.0, 62.0), (50.0, 67.0)]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 3, height: 4),
          _r(const Color(0xFFF0FDF4)),
        );
      }
    }
    _rama(
      c,
      const [Offset(50, 58), Offset(50, 36)],
      estambres ? 2.4 : 3.4,
      estambres ? 2 : 2.8,
      colorPistilo,
    );
    final estigma = const Offset(50, 33);
    c.drawCircle(
      estigma,
      estambres ? 3 : 4.5,
      _bola(estigma, 4.5, [
        _cla(colorPistilo, .4),
        colorPistilo,
        _osc(colorPistilo, .3),
      ]),
    );
    if (!estambres) {
      _granoPolen(c, const Offset(46.5, 30), 1.6);
      _granoPolen(c, const Offset(53.5, 31), 1.4);
    }
    // Estambres: filamento y antera.
    final colorFilamento = estambres
        ? const Color(0xFFCA8A04)
        : const Color(0xFFD6D3D1);
    final colorAntera = estambres
        ? const Color(0xFFF59E0B)
        : const Color(0xFFE7E5E4);
    for (final (x0, x1, y1) in const [
      (44.0, 32.0, 40.0),
      (46.0, 38.0, 34.0),
      (56.0, 68.0, 40.0),
      (54.0, 62.0, 34.0),
    ]) {
      c.drawPath(
        Path()
          ..moveTo(x0, 70)
          ..quadraticBezierTo((x0 + x1) / 2, 60, x1, y1),
        _t(colorFilamento, estambres ? 1.6 : 1),
      );
      final antera = Rect.fromCenter(
        center: Offset(x1, y1 - 2),
        width: estambres ? 6 : 4,
        height: estambres ? 8 : 5.6,
      );
      c.drawOval(
        antera,
        _bola(antera.center, 4, [
          _cla(colorAntera, .4),
          colorAntera,
          _osc(colorAntera, .25),
        ]),
      );
      c.drawOval(antera, _t(_osc(colorAntera, .45), .6));
    }
  }

  void _trigo(Canvas c) {
    _tierra(c, 84, 98, hierba: false);
    for (final (x, a, alto) in const [
      (34.0, -.22, 76.0),
      (44.0, -.08, 84.0),
      (54.0, .06, 80.0),
      (64.0, .2, 72.0),
    ]) {
      // Hoja larga y fina del tallo.
      _hoja(
        c,
        Offset(x, 70),
        -_pi / 2 + a * 3 + .6,
        22,
        ancho: .12,
        color: const Color(0xFF9CB64A),
      );
      _espiga(c, Offset(x, 86), alto, a);
    }
  }

  void _amapola(Canvas c) {
    // Tallo peludo, un capullo que cuelga y la flor roja.
    _rama(
      c,
      const [Offset(46, 98), Offset(48, 70), Offset(50, 44)],
      2.6,
      2.2,
      const Color(0xFF6B9A3C),
    );
    final pelo = _t(const Color(0xAA6B9A3C), .4);
    for (var y = 50.0; y < 96; y += 4) {
      final x = 48 - (y - 70) * .07;
      c.drawLine(Offset(x, y), Offset(x - 2, y - 1.5), pelo);
      c.drawLine(Offset(x + 1, y + 2), Offset(x + 3, y + .5), pelo);
    }
    _rama(
      c,
      const [Offset(47, 80), Offset(30, 66), Offset(28, 76)],
      1.8,
      1.4,
      const Color(0xFF6B9A3C),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(28, 80), width: 7, height: 10),
      _bola(const Offset(28, 80), 5, const [
        Color(0xFFBEF264),
        Color(0xFF4D7C0F),
      ]),
    );
    _hoja(
      c,
      const Offset(47, 88),
      -.6,
      22,
      ancho: .3,
      color: const Color(0xFF6B9A3C),
      dentada: true,
    );
    // Cuatro pétalos rojos como papel arrugado.
    const o = Offset(52, 34);
    for (var i = 0; i < 4; i++) {
      final a = -_pi * .75 + i * _pi / 2;
      final centro = o + _polar(a, 11);
      final petalo = Rect.fromCircle(center: centro, radius: 15);
      c.drawOval(
        petalo,
        _bola(centro, 15, const [
          Color(0xFFFF6B6B),
          Color(0xFFDC2626),
          Color(0xFF991B1B),
        ]),
      );
      c.drawOval(petalo, _t(const Color(0xFF7F1D1D), .7));
      c.drawLine(
        centro + _polar(a, -6),
        centro + _polar(a, 9),
        _t(const Color(0x33FFFFFF), 1),
      );
    }
    // Centro negro con la cápsula.
    c.drawCircle(o, 8, _r(const Color(0xFF111827)));
    for (var i = 0; i < 16; i++) {
      final a = i * 2 * _pi / 16;
      c.drawLine(
        o + _polar(a, 5),
        o + _polar(a, 9.5),
        _t(const Color(0xFF111827), .8),
      );
      c.drawCircle(o + _polar(a, 9.5), .9, _r(const Color(0xFF1F2937)));
    }
    c.drawCircle(
      o,
      4.4,
      _bola(o, 4.4, const [Color(0xFFD9F99D), Color(0xFF65A30D)]),
    );
    for (var i = 0; i < 6; i++) {
      c.drawLine(
        o,
        o + _polar(i * _pi / 3, 4),
        _t(const Color(0xFF3F6212), .5),
      );
    }
  }

  void _agua(Canvas c) {
    // Lluvia que cae y empapa la tierra.
    for (final (x, y) in const [
      (26.0, 12.0),
      (50.0, 6.0),
      (72.0, 14.0),
      (38.0, 26.0),
      (62.0, 28.0),
    ]) {
      _gota(c, Offset(x, y), 11);
    }
    _tierra(c, 42, 96);
    final mojado = Rect.fromLTRB(6, 42, 94, 70);
    c.drawRect(
      mojado,
      _g(mojado, const [Color(0x6638BDF8), Color(0x0038BDF8)]),
    );
    for (final (x, y) in const [
      (22.0, 54.0),
      (44.0, 60.0),
      (70.0, 52.0),
      (80.0, 66.0),
      (32.0, 72.0),
    ]) {
      _gota(c, Offset(x, y), 6);
    }
  }

  void _solCarta(Canvas c) {
    _sol(c, const Offset(50, 50), 25);
  }

  void _semillas(Canvas c) {
    // Un montoncito de semillas distintas: judías, pipas y una bellota.
    for (final (x, y, a) in const [
      (30.0, 62.0, .4),
      (44.0, 70.0, -.3),
      (62.0, 66.0, .9),
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(a);
      final judia = Path()
        ..moveTo(-10, 0)
        ..cubicTo(-10, -8, 10, -9, 10, -1)
        ..cubicTo(10, 6, 2, 6, 0, 3)
        ..cubicTo(-3, 6, -10, 7, -10, 0)
        ..close();
      c.drawPath(
        judia,
        _bola(Offset.zero, 10, const [
          Color(0xFFFDE7D7),
          Color(0xFFC2410C),
          Color(0xFF7C2D12),
        ]),
      );
      c.drawPath(judia, _t(const Color(0xFF7C2D12), .8));
      c.drawOval(
        Rect.fromCenter(center: const Offset(0, 2), width: 4, height: 2),
        _r(const Color(0xFFFFF7ED)),
      );
      c.restore();
    }
    for (final (x, y, a) in const [
      (70.0, 40.0, .5),
      (52.0, 44.0, -.4),
      (34.0, 40.0, .2),
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(a);
      final pipa = Path()
        ..moveTo(0, -10)
        ..quadraticBezierTo(7, 0, 0, 9)
        ..quadraticBezierTo(-7, 0, 0, -10)
        ..close();
      c.drawPath(pipa, _r(const Color(0xFF292524)));
      for (final d in const [-2.0, 2.0]) {
        c.drawLine(Offset(d, -6), Offset(d, 6), _t(const Color(0xFFE7E5E4), 1));
      }
      c.drawPath(pipa, _t(const Color(0xFF0C0A09), .6));
      c.restore();
    }
    _bellota(c, const Offset(76, 74), .9, -.4);
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 88), width: 72, height: 7),
      _r(const Color(0x22000000)),
    );
  }

  void _polen(Canvas c) {
    // Granos de polen muy aumentados.
    _granoPolen(c, const Offset(40, 46), 18);
    _granoPolen(c, const Offset(70, 30), 10);
    _granoPolen(c, const Offset(68, 70), 12);
    _granoPolen(c, const Offset(22, 78), 7);
    _granoPolen(c, const Offset(24, 20), 5);
  }

  void _otono(Canvas c) {
    // Nube de lluvia, un árbol casi pelado y el suelo lleno de hojas y setas.
    for (final (x, y, r) in const [
      (22.0, 20.0, 9.0),
      (34.0, 13.0, 11.0),
      (48.0, 16.0, 10.0),
      (58.0, 21.0, 7.0),
    ]) {
      c.drawCircle(
        Offset(x, y),
        r,
        _bola(Offset(x, y), r, const [Color(0xFFF8FAFC), Color(0xFF94A3B8)]),
      );
    }
    final lluvia = _t(const Color(0xAA38BDF8), 1.2);
    for (final (x, y) in const [
      (22.0, 34.0),
      (32.0, 40.0),
      (42.0, 32.0),
      (52.0, 38.0),
      (28.0, 52.0),
      (46.0, 50.0),
    ]) {
      c.drawLine(Offset(x, y), Offset(x - 2, y + 6), lluvia);
    }
    const madera = Color(0xFF6B4A33);
    _rama(
      c,
      const [Offset(74, 88), Offset(73, 66), Offset(74, 48)],
      7,
      4,
      madera,
    );
    _rama(
      c,
      const [Offset(74, 56), Offset(64, 44), Offset(60, 32)],
      3,
      1.2,
      madera,
    );
    _rama(
      c,
      const [Offset(74, 52), Offset(84, 40), Offset(88, 28)],
      3,
      1.2,
      madera,
    );
    _rama(
      c,
      const [Offset(74, 48), Offset(74, 36), Offset(76, 26)],
      2.6,
      1,
      madera,
    );
    _hoja(c, const Offset(87, 31), .9, 9, color: const Color(0xFFEA580C));
    _hoja(c, const Offset(70, 60), 2.4, 9, color: const Color(0xFFFACC15));
    // Suelo con hojarasca.
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 92), width: 92, height: 14),
      _g(const Rect.fromLTRB(4, 85, 96, 99), const [
        Color(0xFF9A6B44),
        Color(0xFF6B4A33),
      ]),
    );
    final rnd = math.Random(11);
    const colores = [
      Color(0xFFF97316),
      Color(0xFFFACC15),
      Color(0xFFDC2626),
      Color(0xFFB45309),
    ];
    for (var i = 0; i < 18; i++) {
      final q = Offset(10 + rnd.nextDouble() * 80, 86 + rnd.nextDouble() * 9);
      _hoja(c, q, rnd.nextDouble() * 6.3, 7, color: colores[i % 4]);
    }
    // Setas.
    for (final (x, e) in const [(24.0, 1.0), (34.0, .7)]) {
      final pie = Rect.fromCenter(
        center: Offset(x, 84 - 3 * e),
        width: 4 * e,
        height: 9 * e,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(pie, Radius.circular(2 * e)),
        _r(const Color(0xFFF5F0E6)),
      );
      final sombrero = Rect.fromCenter(
        center: Offset(x, 80 - 6 * e),
        width: 16 * e,
        height: 12 * e,
      );
      c.drawArc(
        sombrero,
        _pi,
        _pi,
        true,
        _bola(sombrero.center, 8 * e, const [
          Color(0xFFFDBA74),
          Color(0xFFC2410C),
        ]),
      );
      c.drawArc(sombrero, _pi, _pi, true, _t(const Color(0xFF7C2D12), .6));
    }
  }

  void _savia(Canvas c) {
    // Dos corrientes: el agua con sales sube y el alimento baja.
    for (final (x, color, sube) in const [
      (34.0, Color(0xFF38BDF8), true),
      (66.0, Color(0xFFF59E0B), false),
    ]) {
      final cinta = Path()..moveTo(x, 90);
      for (var y = 90.0; y > 10; y -= 20) {
        cinta.quadraticBezierTo(x + 8, y - 5, x, y - 10);
        cinta.quadraticBezierTo(x - 8, y - 15, x, y - 20);
      }
      c.drawPath(cinta, _t(_cla(color, .6), 10));
      c.drawPath(cinta, _t(_cla(color, .2), 4));
      for (var i = 0; i < 4; i++) {
        final y = sube ? 74 - i * 20.0 : 22 + i * 20.0;
        final o = Offset(x, y);
        final dir = sube ? -1.0 : 1.0;
        c.drawPath(
          Path()
            ..moveTo(o.dx - 6, o.dy - dir * 3)
            ..lineTo(o.dx, o.dy + dir * 4)
            ..lineTo(o.dx + 6, o.dy - dir * 3),
          _t(_osc(color, .25), 2.6),
        );
      }
    }
    _gota(c, const Offset(34, 92), 12);
    _gota(c, const Offset(66, 8), 12, color: const Color(0xFFF59E0B));
  }

  void _bellotas(Canvas c) {
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 88), width: 70, height: 8),
      _r(const Color(0x22000000)),
    );
    _bellota(c, const Offset(36, 44), 2.2, .3);
    _bellota(c, const Offset(64, 40), 1.9, -.35);
    _bellota(c, const Offset(56, 80), 1.5, 1.45);
  }

  void _harina(Canvas c) {
    // Un saco de harina abierto y una barra de pan.
    final saco = Path()
      ..moveTo(22, 30)
      ..quadraticBezierTo(16, 60, 22, 88)
      ..lineTo(62, 88)
      ..quadraticBezierTo(68, 60, 62, 30)
      ..close();
    c.drawPath(
      saco,
      _g(
        const Rect.fromLTRB(16, 30, 68, 88),
        const [Color(0xFFF5E9D3), Color(0xFFD6C3A0)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawPath(saco, _t(const Color(0xFF8A7350), 1));
    c.drawOval(
      Rect.fromCenter(center: const Offset(42, 30), width: 40, height: 10),
      _r(const Color(0xFFFFFFFF)),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(42, 30), width: 40, height: 10),
      _t(const Color(0xFF8A7350), .8),
    );
    c.drawCircle(
      const Offset(42, 26),
      9,
      _bola(const Offset(42, 26), 9, const [Colors.white, Color(0xFFF1F5F9)]),
    );
    // Cacito de madera.
    c.drawLine(
      const Offset(48, 24),
      const Offset(64, 8),
      _t(const Color(0xFF92400E), 3),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(47, 25), width: 12, height: 7),
      _r(const Color(0xFFB45309)),
    );
    for (final (x, y) in const [(30.0, 60.0), (40.0, 70.0), (52.0, 56.0)]) {
      c.drawCircle(Offset(x, y), 1, _r(const Color(0x338A7350)));
    }
    // Pan.
    final pan = Path()
      ..moveTo(54, 86)
      ..cubicTo(54, 70, 94, 66, 94, 82)
      ..quadraticBezierTo(94, 90, 74, 91)
      ..quadraticBezierTo(54, 92, 54, 86)
      ..close();
    c.drawPath(
      pan,
      _bola(const Offset(70, 76), 22, const [
        Color(0xFFF6C177),
        Color(0xFFC2742B),
        Color(0xFF8A4A16),
      ]),
    );
    c.drawPath(pan, _t(const Color(0xFF7A3E12), .9));
    for (final x in const [64.0, 72.0, 80.0]) {
      c.drawLine(
        Offset(x, 75),
        Offset(x + 5, 80),
        _t(const Color(0xFFFDE7C1), 1.4),
      );
    }
  }

  void _campo(Canvas c) {
    // Un ribazo con hierbas y flores silvestres que nadie ha sembrado.
    final cielo = const Rect.fromLTRB(4, 6, 96, 62);
    c.drawRRect(
      RRect.fromRectAndRadius(cielo, const Radius.circular(10)),
      _g(cielo, const [Color(0xFFBAE6FD), Color(0xFFF0F9FF)]),
    );
    c.drawPath(
      Path()
        ..moveTo(4, 52)
        ..quadraticBezierTo(30, 36, 56, 48)
        ..quadraticBezierTo(78, 56, 96, 42)
        ..lineTo(96, 96)
        ..lineTo(4, 96)
        ..close(),
      _g(const Rect.fromLTRB(4, 36, 96, 96), const [
        Color(0xFF9BCB5B),
        Color(0xFF4D7C0F),
      ]),
    );
    final rnd = math.Random(4);
    for (var i = 0; i < 40; i++) {
      final x = 6 + rnd.nextDouble() * 88;
      final y = 60 + rnd.nextDouble() * 34;
      c.drawLine(
        Offset(x, y),
        Offset(x + (rnd.nextDouble() - .5) * 4, y - 6 - rnd.nextDouble() * 6),
        _t(const Color(0xFF3F6212), .8),
      );
    }
    for (final (x, y, r, petalo) in const [
      (22.0, 62.0, 4.5, [Color(0xFFFFFFFF), Color(0xFFE5E7EB)]),
      (46.0, 70.0, 4.0, [Color(0xFFFFFFFF), Color(0xFFE5E7EB)]),
      (72.0, 60.0, 4.6, [Color(0xFFDDD6FE), Color(0xFF8B5CF6)]),
      (84.0, 76.0, 3.8, [Color(0xFFFEF08A), Color(0xFFEAB308)]),
      (32.0, 82.0, 3.6, [Color(0xFFDDD6FE), Color(0xFF8B5CF6)]),
    ]) {
      c.drawLine(
        Offset(x, y + 12),
        Offset(x, y),
        _t(const Color(0xFF3F6212), .9),
      );
      _florFrente(c, Offset(x, y), r, petalo: petalo, petalos: 8);
    }
    _abeja(c, const Offset(60, 26), .7, polen: false);
  }

  void _fotosintesis(Canvas c) {
    // Luz, agua y aire entran; salen azúcar y burbujas de oxígeno.
    _sol(c, const Offset(16, 16), 9);
    _gota(c, const Offset(14, 84), 14);
    for (final (x, y, r) in const [
      (12.0, 48.0, 4.0),
      (20.0, 44.0, 3.0),
      (18.0, 54.0, 2.6),
    ]) {
      c.drawCircle(Offset(x, y), r, _r(const Color(0xFFCBD5E1)));
      c.drawCircle(Offset(x, y), r, _t(const Color(0xFF64748B), .6));
    }
    const centro = Offset(56, 54);
    final flecha = _t(const Color(0xFF16A34A), 2.4);
    for (final desde in const [
      Offset(26, 26),
      Offset(26, 50),
      Offset(24, 78),
    ]) {
      final hasta = Offset.lerp(desde, centro, .62)!;
      c.drawLine(desde, hasta, flecha);
      final d = (hasta - desde) / (hasta - desde).distance;
      final n = Offset(-d.dy, d.dx);
      c.drawPath(
        Path()
          ..moveTo((hasta - d * 5 + n * 4).dx, (hasta - d * 5 + n * 4).dy)
          ..lineTo(hasta.dx, hasta.dy)
          ..lineTo((hasta - d * 5 - n * 4).dx, (hasta - d * 5 - n * 4).dy),
        flecha,
      );
    }
    // Terrones de azúcar.
    for (final (x, y) in const [(50.0, 62.0), (64.0, 62.0), (57.0, 50.0)]) {
      final cara = Rect.fromLTWH(x - 6, y - 6, 12, 12);
      c.drawRRect(
        RRect.fromRectAndRadius(cara, const Radius.circular(1.6)),
        _g(cara, const [Colors.white, Color(0xFFE2E8F0)]),
      );
      c.drawPath(
        Path()
          ..moveTo(cara.left, cara.top)
          ..lineTo(cara.left + 3, cara.top - 3)
          ..lineTo(cara.right + 3, cara.top - 3)
          ..lineTo(cara.right + 3, cara.bottom - 3)
          ..lineTo(cara.right, cara.bottom)
          ..lineTo(cara.right, cara.top)
          ..close(),
        _r(const Color(0xFFCBD5E1)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(cara, const Radius.circular(1.6)),
        _t(const Color(0xFF94A3B8), .7),
      );
    }
    // Burbujas de oxígeno.
    for (final (x, y, r) in const [
      (78.0, 30.0, 4.4),
      (88.0, 18.0, 3.4),
      (76.0, 12.0, 2.6),
      (90.0, 36.0, 2.2),
    ]) {
      c.drawCircle(Offset(x, y), r, _r(const Color(0x8838BDF8)));
      c.drawCircle(Offset(x, y), r, _t(const Color(0xFF0284C7), .6));
      c.drawCircle(Offset(x - r * .35, y - r * .35), r * .3, _r(Colors.white));
    }
  }

  void _sales(Canvas c) {
    // Agua con cristalitos de sales minerales entre los granos de tierra.
    _tierra(c, 30, 96);
    for (final (x, y) in const [
      (24.0, 46.0),
      (52.0, 58.0),
      (76.0, 44.0),
      (38.0, 78.0),
      (70.0, 80.0),
    ]) {
      _gota(c, Offset(x, y), 13);
    }
    for (final (x, y, a) in const [
      (36.0, 54.0, .3),
      (62.0, 46.0, -.2),
      (60.0, 70.0, .7),
      (24.0, 66.0, 0.0),
      (82.0, 62.0, .5),
      (50.0, 84.0, .2),
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(a);
      final cristal = Path()
        ..moveTo(0, -4)
        ..lineTo(3.4, -2)
        ..lineTo(3.4, 2)
        ..lineTo(0, 4)
        ..lineTo(-3.4, 2)
        ..lineTo(-3.4, -2)
        ..close();
      c.drawPath(
        cristal,
        _g(const Rect.fromLTRB(-3.4, -4, 3.4, 4), const [
          Colors.white,
          Color(0xFFCBD5E1),
        ]),
      );
      c.drawPath(cristal, _t(const Color(0xFF64748B), .6));
      c.drawLine(
        const Offset(0, -4),
        const Offset(0, 4),
        _t(const Color(0x8894A3B8), .4),
      );
      c.restore();
    }
  }

  @override
  bool shouldRepaint(PintorCartaMemoria old) => old.id != id;
}

/// Dorso de las cartas: hojitas en diagonal y un brote en un medallón.
class PintorDorsoMemoria extends CustomPainter {
  const PintorDorsoMemoria({this.oscuro = false});

  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final zona = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(zona, const Radius.circular(16));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      zona,
      _g(
        zona,
        oscuro
            ? const [Color(0xFF166534), Color(0xFF052E16)]
            : const [Color(0xFF4ADE80), Color(0xFF15803D)],
        desde: Alignment.topLeft,
        hasta: Alignment.bottomRight,
      ),
    );
    final hojita = Colors.white.withValues(alpha: .14);
    final paso = math.max(14.0, size.width / 5);
    for (var y = -paso; y < size.height + paso; y += paso) {
      for (var x = -paso; x < size.width + paso; x += paso) {
        final o = Offset(x + ((y / paso).round().isEven ? paso / 2 : 0), y);
        _hoja(
          canvas,
          o,
          -_pi / 4,
          paso * .55,
          ancho: .45,
          color: hojita,
          nervio: hojita,
        );
      }
    }
    // Medallón con un brote.
    final c = zona.center;
    final r = math.min(size.width, size.height) * .26;
    canvas.drawCircle(c, r, _r(Colors.white.withValues(alpha: .92)));
    canvas.drawCircle(c, r, _t(const Color(0xFF166534), r * .08));
    canvas.save();
    canvas.translate(c.dx, c.dy);
    final e = r / 30;
    canvas.scale(e);
    _rama(
      canvas,
      const [Offset(0, 18), Offset(0, 2), Offset(0, -6)],
      4,
      3,
      const Color(0xFF4D8A35),
    );
    _hoja(
      canvas,
      const Offset(0, -2),
      -_pi + .5,
      20,
      color: const Color(0xFF43A047),
    );
    _hoja(canvas, const Offset(0, -6), -.5, 22, color: const Color(0xFF4CAF50));
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 20), width: 30, height: 8),
      _pi,
      _pi,
      true,
      _r(const Color(0xFF8D6E4F)),
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorDorsoMemoria old) => old.oscuro != oscuro;
}
