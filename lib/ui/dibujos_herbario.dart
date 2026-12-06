import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos de «Herbario desmontable», hechos con código:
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

  bool get esFantasma => fantasma != null;
}

/// Curva suave que pasa por los puntos (Catmull-Rom).
Path _suave(List<Offset> p, {bool cerrar = false}) {
  final camino = Path()..moveTo(p.first.dx, p.first.dy);
  final n = p.length;
  final tramos = cerrar ? n : n - 1;
  Offset en(int i) => cerrar ? p[(i + n) % n] : p[i.clamp(0, n - 1)];
  for (var i = 0; i < tramos; i++) {
    final p0 = en(i - 1), p1 = en(i), p2 = en(i + 1), p3 = en(i + 2);
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    camino.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  if (cerrar) camino.close();
  return camino;
}

/// Una raíz que se afina: un trazo con varios grosores.
void _raicilla(Canvas c, _Lapiz l, List<Offset> p, double grosor, int color) {
  for (var i = 0; i < p.length - 1; i++) {
    final g = grosor * (1 - i / (p.length - 1) * .75);
    c.drawLine(p[i], p[i + 1], l.t(color, g));
  }
}

/// Hoja simple con forma de lanza, de [base] a [punta].
Path _lanza(Offset base, Offset punta, double ancho) {
  final eje = punta - base;
  final normal = Offset(-eje.dy, eje.dx) / eje.distance * ancho;
  final m1 = base + eje * .35;
  return Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(
      m1.dx + normal.dx,
      m1.dy + normal.dy,
      punta.dx,
      punta.dy,
    )
    ..quadraticBezierTo(m1.dx - normal.dx, m1.dy - normal.dy, base.dx, base.dy)
    ..close();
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

void _pinoRaiz(Canvas c, _Lapiz l, double a) {
  const marron = 0xFF8B5A2B;
  for (final rama in [
    [const Offset(.5, 0), Offset(.5, a * .45), Offset(.47, a * .9)],
    [const Offset(.47, .02), Offset(.3, a * .3), Offset(.08, a * .55)],
    [const Offset(.53, .02), Offset(.72, a * .28), Offset(.93, a * .5)],
    [Offset(.48, a * .2), Offset(.36, a * .55), Offset(.24, a * .92)],
    [Offset(.52, a * .22), Offset(.64, a * .6), Offset(.74, a * .9)],
  ]) {
    _raicilla(c, l, rama, .07, marron);
  }
  final fina = l.t(0xFFA8764A, .012);
  for (final (x, y, dx, dy) in [
    (.2, .45, -.06, .1),
    (.8, .42, .05, .1),
    (.32, .7, -.08, .06),
    (.66, .72, .08, .05),
    (.4, .82, -.05, .1),
  ]) {
    c.drawLine(Offset(x, a * y), Offset(x + dx, a * y + dy * a), fina);
  }
}

void _pinoTallo(Canvas c, _Lapiz l, double a) {
  final tronco = Path()
    ..moveTo(.3, 0)
    ..lineTo(.7, 0)
    ..lineTo(.82, a * .97)
    ..quadraticBezierTo(.5, a * 1.02, .18, a * .97)
    ..close();
  c.drawPath(tronco, l.r(0xFF8B5A2B));
  if (l.esFantasma) return;
  c.save();
  c.clipPath(tronco);
  c.drawRect(Rect.fromLTWH(0, 0, .38, a), l.r(0xFF6F4420));
  final corteza = l.t(0xFF4E2F14, .03);
  final rnd = math.Random(3);
  for (var i = 0; i < 9; i++) {
    final x = .2 + rnd.nextDouble() * .6;
    final y = rnd.nextDouble() * a * .9;
    c.drawLine(Offset(x, y), Offset(x + .03, y + a * .08), corteza);
  }
  c.restore();
}

void _pinoHoja(Canvas c, _Lapiz l, double a) {
  // Copa: ramas con manojos de agujas.
  final rama = l.t(0xFF6F4420, .022);
  final aguja = l.t(0xFF2F6B3A, .012);
  final aguja2 = l.t(0xFF3F8A4C, .01);
  final ramas = [
    (const Offset(.5, .92), const Offset(.08, .62)),
    (const Offset(.5, .92), const Offset(.92, .6)),
    (const Offset(.5, .7), const Offset(.18, .3)),
    (const Offset(.5, .7), const Offset(.82, .28)),
    (const Offset(.5, .92), const Offset(.5, .05)),
  ];
  for (final (desde, hasta) in ramas) {
    final d = Offset(desde.dx, desde.dy * a);
    final h = Offset(hasta.dx, hasta.dy * a);
    c.drawLine(d, h, rama);
    for (var i = 1; i <= 6; i++) {
      final p = Offset.lerp(d, h, i / 6.5)!;
      for (var k = -3; k <= 3; k++) {
        final ang = -math.pi / 2 + k * .32 + (h.dx - d.dx) * .6;
        final largo = .07 + (k.abs() == 3 ? -.015 : 0);
        c.drawLine(
          p,
          p + Offset(math.cos(ang), math.sin(ang)) * largo,
          k.isEven ? aguja : aguja2,
        );
      }
    }
  }
}

void _amapolaRaiz(Canvas c, _Lapiz l, double a) {
  const clara = 0xFFE8D7B5;
  _raicilla(
    c,
    l,
    [
      const Offset(.5, 0),
      Offset(.52, a * .35),
      Offset(.48, a * .7),
      Offset(.5, a * .96),
    ],
    .14,
    clara,
  );
  final fina = l.t(0xFFD9C29A, .03);
  for (final (y, lado) in [(.2, -1), (.35, 1), (.5, -1), (.65, 1), (.78, -1)]) {
    c.drawPath(
      Path()
        ..moveTo(.5, a * y)
        ..quadraticBezierTo(
          .5 + lado * .25,
          a * (y + .02),
          .5 + lado * .42,
          a * (y + .1),
        ),
      fina,
    );
  }
}

void _amapolaTallo(Canvas c, _Lapiz l, double a) {
  final tallo = l.t(0xFF5E9E3A, .2);
  c.drawPath(
    Path()
      ..moveTo(.5, a)
      ..quadraticBezierTo(.62, a * .5, .5, 0),
    tallo,
  );
  if (l.esFantasma) return;
  final pelo = l.t(0xFFB9D99C, .05);
  for (var i = 1; i < 10; i++) {
    final y = a * i / 10;
    final x = .5 + math.sin(i / 10 * math.pi) * .07;
    c.drawLine(
      Offset(x, y),
      Offset(x + (i.isEven ? .22 : -.22), y - .06),
      pelo,
    );
  }
}

void _amapolaHoja(Canvas c, _Lapiz l, double a) {
  // Dos hojas muy recortadas que salen de la base, a cada lado.
  for (final lado in [-1.0, 1.0]) {
    final base = Offset(.5, a * .95);
    final punta = Offset(.5 + lado * .48, a * .15);
    final eje = punta - base;
    final normal = Offset(-eje.dy, eje.dx) / eje.distance;
    final contorno = <Offset>[base];
    const lobulos = 5;
    for (var i = 1; i <= lobulos; i++) {
      final t = i / (lobulos + .5);
      final ancho = .11 * (1 - t * .5);
      contorno.add(base + eje * (t - .06) + normal * ancho * .35);
      contorno.add(base + eje * t + normal * ancho);
    }
    contorno.add(punta);
    for (var i = lobulos; i >= 1; i--) {
      final t = i / (lobulos + .5);
      final ancho = .11 * (1 - t * .5);
      contorno.add(base + eje * t - normal * ancho);
      contorno.add(base + eje * (t - .06) - normal * ancho * .35);
    }
    c.drawPath(_suave(contorno, cerrar: true), l.r(0xFF6BAA45));
    if (!l.esFantasma) {
      c.drawLine(base, punta, l.t(0xFF9CCB7A, .012));
    }
  }
}

void _cactusRaiz(Canvas c, _Lapiz l, double a) {
  const color = 0xFFC9A877;
  for (final lado in [-1.0, 1.0]) {
    _raicilla(
      c,
      l,
      [
        const Offset(.5, 0),
        Offset(.5 + lado * .18, a * .3),
        Offset(.5 + lado * .34, a * .4),
        Offset(.5 + lado * .48, a * .55),
      ],
      .035,
      color,
    );
    _raicilla(
      c,
      l,
      [
        Offset(.5 + lado * .05, a * .05),
        Offset(.5 + lado * .12, a * .55),
        Offset(.5 + lado * .26, a * .9),
      ],
      .028,
      color,
    );
  }
  _raicilla(c, l, [const Offset(.5, 0), Offset(.5, a * .7)], .03, color);
}

void _cactusTallo(Canvas c, _Lapiz l, double a) {
  final cuerpo = RRect.fromRectAndCorners(
    Rect.fromLTWH(.08, 0, .84, a),
    topLeft: const Radius.circular(.42),
    topRight: const Radius.circular(.42),
    bottomLeft: const Radius.circular(.08),
    bottomRight: const Radius.circular(.08),
  );
  c.drawRRect(cuerpo, l.r(0xFF4F9A4A));
  if (l.esFantasma) return;
  c.save();
  c.clipRRect(cuerpo);
  c.drawRect(Rect.fromLTWH(.6, 0, .4, a), l.r(0xFF3E7F3B));
  final surco = l.t(0xFF2F6B2E, .025);
  for (final x in [.3, .5, .7]) {
    c.drawPath(
      Path()
        ..moveTo(x, .1)
        ..quadraticBezierTo(x + (x - .5) * .3, a * .5, x, a),
      surco,
    );
  }
  c.drawRect(Rect.fromLTWH(.18, .08, .08, a * .8), l.r(0xFF6DB765));
  c.restore();
}

void _cactusHoja(Canvas c, _Lapiz l, double a) {
  // Manojos de espinas a lo largo del borde y de los surcos.
  final espina = l.t(0xFFF5E6B8, .012);
  final base = l.r(0xFFE8D9A8);
  for (var i = 0; i < 7; i++) {
    final y = a * (.12 + i * .13);
    for (final x in [.1, .35, .65, .9]) {
      if ((x == .35 || x == .65) && i.isOdd) continue;
      final p = Offset(x, y);
      c.drawCircle(p, .018, base);
      for (var k = 0; k < 5; k++) {
        final ang = -math.pi / 2 + (k - 2) * .55 + (x - .5) * 1.4;
        c.drawLine(p, p + Offset(math.cos(ang), math.sin(ang)) * .07, espina);
      }
    }
  }
}

/// Lo que aparece en la planta cuando ya tiene su tallo: la flor o la piña.
void _extraPliego(Canvas c, _Lapiz l, String planta) {
  switch (planta) {
    case 'pino':
      final pina = Rect.fromCenter(
        center: const Offset(.66, .33),
        width: .06,
        height: .09,
      );
      c.drawOval(pina, l.r(0xFF9A6A3A));
      final escama = l.t(0xFF6F4420, .006);
      for (var i = 1; i < 4; i++) {
        c.drawLine(
          Offset(pina.left, pina.top + pina.height * i / 4),
          Offset(pina.right, pina.top + pina.height * i / 4),
          escama,
        );
      }
    case 'amapola':
      const centro = Offset(.5, .16);
      for (var i = 0; i < 4; i++) {
        final ang = i * math.pi / 2 + math.pi / 4;
        c.drawCircle(
          centro + Offset(math.cos(ang), math.sin(ang)) * .045,
          .06,
          l.r(i.isEven ? 0xFFE53935 : 0xFFD32F2F),
        );
      }
      c.drawCircle(centro, .028, l.r(0xFF1F2937));
      c.drawCircle(centro, .012, l.r(0xFF65A30D));
    default:
      const centro = Offset(.5, .17);
      for (var i = 0; i < 6; i++) {
        final ang = i * math.pi / 3;
        c.drawOval(
          Rect.fromCenter(
            center: centro + Offset(math.cos(ang), math.sin(ang)) * .025,
            width: .05,
            height: .05,
          ),
          l.r(0xFFF472B6),
        );
      }
      c.drawCircle(centro, .015, l.r(0xFFFDE047));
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
    // El papel del pliego, con su tierra pintada.
    final papel = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, 1, size.height / lado),
      const Radius.circular(.04),
    );
    canvas.drawRRect(
      papel,
      Paint()
        ..color = oscuro ? const Color(0xFF3B3A33) : const Color(0xFFFBF6E9),
    );
    canvas.save();
    canvas.clipRRect(papel);
    final tierra = Rect.fromLTWH(0, sueloPliego, 1, 1 - sueloPliego);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF4A3A2A), Color(0xFF3A2D20)]
              : const [Color(0xFFE9D3B0), Color(0xFFD8BB8E)],
        ).createShader(tierra),
    );
    canvas.drawLine(
      const Offset(0, sueloPliego),
      const Offset(1, sueloPliego),
      Paint()
        ..color = const Color(0xFF8B6B43)
        ..strokeWidth = .008,
    );
    final rnd = math.Random(planta.length);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble(), sueloPliego + .03 + rnd.nextDouble() * .3),
        .006 + rnd.nextDouble() * .006,
        Paint()..color = const Color(0x338B6B43),
      );
    }
    canvas.restore();

    final huecos = huecosPliego(planta);
    final sombra = oscuro ? const Color(0x40FFFFFF) : const Color(0x2E334155);
    final brillo = const Color(0x6622C55E);
    // Orden de dibujo: raíz, tallo y hojas encima.
    for (final lugar in ['raiz', 'tallo', 'hoja']) {
      final hueco = huecos[lugar]!;
      final pieza = '$planta-$lugar';
      if (colocadas.contains(lugar)) {
        pintarPieza(canvas, hueco.dibujo, pieza);
      } else {
        pintarPieza(
          canvas,
          hueco.dibujo,
          pieza,
          fantasma: resaltado == lugar ? brillo : sombra,
        );
      }
      if (lugar == 'tallo' && colocadas.contains('tallo')) {
        _extraPliego(canvas, const _Lapiz(), planta);
      }
    }
    // Cinta adhesiva en las esquinas, como en un pliego de verdad.
    final cinta = Paint()..color = const Color(0x55D6C08A);
    for (final (x, y, ang) in [(.06, .05, -.6), (.94, .05, .6)]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(ang);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: .14, height: .04),
        cinta,
      );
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
        ..color = oscuro ? const Color(0xFF3B3A33) : const Color(0xFFFBF6E9),
    );
    canvas.clipRRect(papel);
    if (lupa) {
      // Se acerca al centro de lo que interesa mirar.
      final foco = switch (ronda) {
        'raiz' => const Offset(.5, .62),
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
        _raizPivotante(canvas, l, 0xFF6BAA45, 0xFFE8D7B5, .9);
      case ('raiz', _):
        _raizPivotante(canvas, l, 0xFF5E8F3A, 0xFFD9B98A, 1.15);
      case ('nervios', 'tulipan'):
        _hojaParalela(canvas, l, ancho: .17, color: 0xFF5C9A4E);
      case ('nervios', 'lirio'):
        _hojaParalela(canvas, l, ancho: .085, color: 0xFF4F8C6A);
      case ('nervios', 'amapola'):
        _hojaRecortada(canvas, l);
      case ('nervios', _):
        _hojaRedonda(canvas, l);
      case ('flor', 'tulipan'):
        _florPetalos(canvas, l, [
          (3, .32, .19, 0xFFE11D48, -math.pi / 2),
          (3, .26, .15, 0xFFFB7185, math.pi / 2),
        ], 0xFFFACC15);
      case ('flor', 'lirio'):
        _florLirio(canvas, l);
      case ('flor', 'amapola'):
        _florPetalos(canvas, l, [
          (4, .3, .2, 0xFFE53935, math.pi / 4),
        ], 0xFF1F2937);
      case ('flor', _):
        _florPetalos(canvas, l, [
          (5, .27, .14, 0xFFEC4899, -math.pi / 2),
        ], 0xFFFDE68A);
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

void _tierraMuestra(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, .34, 1, .66),
    Paint()..color = const Color(0x33B08A55),
  );
  c.drawLine(
    const Offset(0, .34),
    const Offset(1, .34),
    Paint()
      ..color = const Color(0x668B6B43)
      ..strokeWidth = .006,
  );
}

/// Raicilla clara con un borde oscuro, para que destaque sobre la tierra.
void _raizFina(Canvas c, Path camino, double grosor) {
  c.drawPath(
    camino,
    Paint()
      ..color = const Color(0xFF8B6B43)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor * 2
      ..strokeCap = StrokeCap.round,
  );
  c.drawPath(
    camino,
    Paint()
      ..color = const Color(0xFFFFF8E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round,
  );
}

void _raizBulbo(Canvas c, _Lapiz l) {
  _tierraMuestra(c);
  // Hojas que salen arriba.
  c.drawPath(
    _lanza(const Offset(.5, .32), const Offset(.38, .02), .05),
    l.r(0xFF5C9A4E),
  );
  c.drawPath(
    _lanza(const Offset(.5, .32), const Offset(.62, .04), .05),
    l.r(0xFF6BAA5C),
  );
  // El bulbo.
  final bulbo = Path()
    ..moveTo(.5, .26)
    ..cubicTo(.66, .34, .7, .5, .6, .56)
    ..lineTo(.4, .56)
    ..cubicTo(.3, .5, .34, .34, .5, .26)
    ..close();
  c.drawPath(bulbo, l.r(0xFFD9B48A));
  c.drawPath(
    Path()
      ..moveTo(.5, .28)
      ..quadraticBezierTo(.6, .42, .55, .56),
    l.t(0xFFB08A5E, .008),
  );
  // Muchas raíces finas, todas parecidas.
  for (var i = 0; i < 11; i++) {
    final x0 = .4 + i * .02;
    final ang = (i - 5) * .12;
    _raizFina(
      c,
      _suave([
        Offset(x0, .56),
        Offset(x0 + math.sin(ang) * .12, .7),
        Offset(x0 + math.sin(ang) * .25 + (i.isEven ? .02 : -.02), .84),
        Offset(x0 + math.sin(ang) * .32, .95),
      ]),
      .012,
    );
  }
}

void _raizRizoma(Canvas c, _Lapiz l) {
  _tierraMuestra(c);
  // Abanico de hojas.
  for (final (dx, color) in [
    (-.12, 0xFF4F8C6A),
    (0.0, 0xFF5E9E78),
    (.12, 0xFF4F8C6A),
  ]) {
    c.drawPath(
      _lanza(Offset(.5 + dx * .3, .36), Offset(.5 + dx, .02), .03),
      l.r(color),
    );
  }
  // Tallo grueso tumbado bajo tierra.
  final rizoma = RRect.fromRectAndRadius(
    const Rect.fromLTWH(.2, .38, .6, .12),
    const Radius.circular(.06),
  );
  c.drawRRect(rizoma, l.r(0xFFB98B5E));
  for (final x in [.35, .5, .65]) {
    c.drawLine(Offset(x, .39), Offset(x, .49), l.t(0xFF8E6440, .006));
  }
  for (var i = 0; i < 12; i++) {
    final x0 = .24 + i * .047;
    _raizFina(
      c,
      _suave([
        Offset(x0, .49),
        Offset(x0 + (i.isEven ? .03 : -.03), .64),
        Offset(x0 + (i.isEven ? -.01 : .02), .8),
        Offset(x0 + (i.isEven ? .02 : -.02), .94),
      ]),
      .012,
    );
  }
}

void _raizPivotante(Canvas c, _Lapiz l, int tallo, int raiz, double grosor) {
  _tierraMuestra(c);
  c.drawLine(
    const Offset(.5, .02),
    const Offset(.5, .36),
    l.t(tallo, .05 * grosor),
  );
  for (final (lado, y) in [(-1.0, .12), (1.0, .2)]) {
    c.drawPath(
      _lanza(Offset(.5, y + .06), Offset(.5 + lado * .26, y - .06), .05),
      l.r(tallo),
    );
  }
  const eje = [
    Offset(.5, .34),
    Offset(.51, .52),
    Offset(.49, .72),
    Offset(.5, .95),
  ];
  _raicilla(c, l, eje, .09 * grosor + .02, 0xFF8B6B43);
  _raicilla(c, l, eje, .09 * grosor, raiz);
  final fina = l.t(0xFF8B6B43, .012);
  for (final (y, lado) in [
    (.42, -1),
    (.5, 1),
    (.58, -1),
    (.66, 1),
    (.74, -1),
    (.82, 1),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(.5, y)
        ..quadraticBezierTo(.5 + lado * .12, y + .01, .5 + lado * .2, y + .07),
      fina,
    );
  }
}

void _hojaParalela(
  Canvas c,
  _Lapiz l, {
  required double ancho,
  required int color,
}) {
  const base = Offset(.5, .96);
  const punta = Offset(.5, .04);
  final hoja = _lanza(base, punta, ancho * 1.3);
  c.drawPath(hoja, l.r(color));
  c.save();
  c.clipPath(hoja);
  final nervio = l.t(0xFFCFE8C2, .006);
  for (var i = -4; i <= 4; i++) {
    final x = .5 + i * ancho * .2;
    c.drawPath(
      Path()
        ..moveTo(x, .96)
        ..quadraticBezierTo(x + i * ancho * .06, .5, .5, .04),
      nervio,
    );
  }
  c.restore();
}

void _hojaRecortada(Canvas c, _Lapiz l) {
  const base = Offset(.5, .97);
  const punta = Offset(.5, .05);
  final eje = punta - base;
  final contorno = <Offset>[base];
  const lobulos = 5;
  for (var i = 1; i <= lobulos; i++) {
    final t = i / (lobulos + .6);
    final ancho = .3 * (1 - t * .55);
    contorno.add(base + eje * (t - .07) + Offset(ancho * .3, 0));
    contorno.add(base + eje * t + Offset(ancho, -.02));
  }
  contorno.add(punta);
  for (var i = lobulos; i >= 1; i--) {
    final t = i / (lobulos + .6);
    final ancho = .3 * (1 - t * .55);
    contorno.add(base + eje * t + Offset(-ancho, -.02));
    contorno.add(base + eje * (t - .07) + Offset(-ancho * .3, 0));
  }
  c.drawPath(_suave(contorno, cerrar: true), l.r(0xFF6BAA45));
  final nervio = l.t(0xFFD9EFC8, .012);
  final fino = l.t(0xFFD9EFC8, .006);
  c.drawLine(base, punta, nervio);
  for (var i = 1; i <= lobulos; i++) {
    final t = i / (lobulos + .6);
    final ancho = .3 * (1 - t * .55);
    for (final lado in [-1.0, 1.0]) {
      final desde = base + eje * (t - .04);
      final hasta = base + eje * t + Offset(lado * ancho * .85, -.02);
      c.drawLine(desde, hasta, fino);
      final medio = Offset.lerp(desde, hasta, .55)!;
      c.drawLine(medio, medio + Offset(lado * .03, -.05), fino);
      c.drawLine(medio, medio + Offset(lado * .03, .04), fino);
    }
  }
}

void _hojaRedonda(Canvas c, _Lapiz l) {
  const centro = Offset(.5, .45);
  final borde = <Offset>[];
  for (var i = 0; i < 28; i++) {
    final ang = i / 28 * math.pi * 2 + math.pi / 2;
    final r = (.38 + (i.isEven ? .025 : 0)) * (i == 0 ? .7 : 1);
    borde.add(centro + Offset(math.cos(ang), math.sin(ang)) * r);
  }
  c.drawPath(_suave(borde, cerrar: true), l.r(0xFF5E9E3A));
  // Una mancha más oscura, como tienen los geranios.
  c.drawCircle(centro, .2, l.t(0x553F6B25, .05));
  c.drawLine(
    const Offset(.5, .82),
    const Offset(.5, .99),
    l.t(0xFF5E9E3A, .03),
  );
  final nervio = l.t(0xFFD9EFC8, .01);
  final fino = l.t(0xFFD9EFC8, .005);
  for (var i = 0; i < 7; i++) {
    final ang = -math.pi / 2 + (i - 3) * .48;
    final hasta = centro + Offset(math.cos(ang), math.sin(ang)) * .33;
    c.drawLine(const Offset(.5, .8), hasta, nervio);
    final medio = Offset.lerp(const Offset(.5, .8), hasta, .6)!;
    for (final g in [-.5, .5]) {
      c.drawLine(
        medio,
        medio + Offset(math.cos(ang + g), math.sin(ang + g)) * .09,
        fino,
      );
    }
  }
}

/// Flor vista desde arriba: capas de pétalos (número, largo, ancho, color y
/// giro) y el centro.
void _florPetalos(
  Canvas c,
  _Lapiz l,
  List<(int, double, double, int, double)> capas,
  int centro,
) {
  const medio = Offset(.5, .5);
  c.drawCircle(medio, .45, l.r(0x14000000));
  for (final (n, largo, ancho, color, giro) in capas) {
    for (var i = 0; i < n; i++) {
      final ang = giro + i * math.pi * 2 / n;
      c.save();
      c.translate(medio.dx, medio.dy);
      c.rotate(ang);
      final petalo = Path()
        ..moveTo(0, 0)
        ..cubicTo(ancho, largo * .2, ancho * .9, largo, 0, largo)
        ..cubicTo(-ancho * .9, largo, -ancho, largo * .2, 0, 0)
        ..close();
      c.drawPath(petalo, l.r(color));
      c.drawPath(petalo, l.t(0x33000000, .004));
      c.drawLine(Offset.zero, Offset(0, largo * .8), l.t(0x22FFFFFF, .006));
      c.restore();
    }
  }
  c.drawCircle(medio, .06, l.r(centro));
  if (centro == 0xFF1F2937) {
    // Los estambres oscuros de la amapola.
    for (var i = 0; i < 14; i++) {
      final ang = i * math.pi * 2 / 14;
      c.drawCircle(
        medio + Offset(math.cos(ang), math.sin(ang)) * .085,
        .012,
        l.r(0xFF111827),
      );
    }
    c.drawCircle(medio, .035, l.r(0xFF84CC16));
  }
}

void _florLirio(Canvas c, _Lapiz l) {
  // Tres pétalos anchos que caen y tres estrechos que suben, alternos.
  _florPetalos(c, l, [
    (3, .38, .2, 0xFF7C3AED, -math.pi / 2),
    (3, .24, .1, 0xFFA78BFA, math.pi / 2),
  ], 0xFFFDE68A);
  for (var i = 0; i < 3; i++) {
    final ang = -math.pi / 2 + i * math.pi * 2 / 3 + math.pi / 2;
    final dir = Offset(
      math.cos(ang - math.pi / 2),
      math.sin(ang - math.pi / 2),
    );
    c.drawLine(
      const Offset(.5, .5) + dir * .08,
      const Offset(.5, .5) + dir * .22,
      l.t(0xFFFACC15, .03),
    );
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
        final raiz = Path()
          ..moveTo(.42, .14)
          ..lineTo(.58, .14)
          ..lineTo(.51, .9)
          ..lineTo(.49, .9)
          ..close();
        canvas.drawPath(raiz, Paint()..color = color);
        for (final (y, lado) in [(.34, -1), (.46, 1), (.58, -1), (.7, 1)]) {
          canvas.drawLine(Offset(.5, y), Offset(.5 + lado * .22, y + .1), fino);
        }
      case 'cabellera':
        canvas.drawLine(const Offset(.2, .14), const Offset(.8, .14), fino);
        for (var i = 0; i < 7; i++) {
          final x = .36 + i * .047;
          canvas.drawPath(
            Path()
              ..moveTo(.5, .16)
              ..quadraticBezierTo(x, .4, .5 + (x - .5) * 2.6, .86),
            fino,
          );
        }
      case 'paralelos':
        final hoja = _lanza(const Offset(.5, .94), const Offset(.5, .06), .2);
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
/// cartel rojo si está protegida.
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
    final fondo = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      fondo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF1E3A4A), Color(0xFF2F4A2A)]
              : const [Color(0xFFDCF0FD), Color(0xFFCFE8B0)],
          stops: const [.45, .46],
        ).createShader(fondo),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * .72, w, h * .28),
      Paint()
        ..color = oscuro ? const Color(0xFF3A4A2A) : const Color(0xFFB7D88A),
    );
    final u = math.min(w, h);
    final matas = switch (planta) {
      'tomillo' || 'romero' => [
        (.2, .72, .8),
        (.5, .78, 1.0),
        (.8, .72, .85),
        (.36, .58, .6),
        (.66, .58, .62),
      ],
      _ => [(.42, .8, 1.15)],
    };
    for (final (x, y, s) in matas) {
      final base = Offset(w * x, h * y);
      switch (planta) {
        case 'tomillo':
          _mataTomillo(canvas, base, u * .22 * s);
        case 'romero':
          _mataRomero(canvas, base, u * .26 * s);
        case 'orquidea':
          _orquidea(canvas, base, u * .5 * s);
        default:
          _lavanda(canvas, base, u * .45 * s);
      }
    }
    if (planta == 'orquidea') {
      // Cartel de especie protegida.
      final poste = Offset(w * .8, h * .86);
      canvas.drawLine(
        poste,
        poste.translate(0, -u * .34),
        Paint()
          ..color = const Color(0xFF8B5A2B)
          ..strokeWidth = u * .03,
      );
      final cartel = Offset(w * .8, h * .86 - u * .38);
      canvas.drawCircle(cartel, u * .12, Paint()..color = Colors.white);
      canvas.drawCircle(
        cartel,
        u * .11,
        Paint()
          ..color = const Color(0xFFDC2626)
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * .03,
      );
      canvas.drawLine(
        cartel + Offset(-u * .075, -u * .075),
        cartel + Offset(u * .075, u * .075),
        Paint()
          ..color = const Color(0xFFDC2626)
          ..strokeWidth = u * .03,
      );
      _florecilla(canvas, cartel, u * .035, const Color(0xFF7C3AED));
    }
    if (cortada) {
      // Una ramita en la cesta.
      final cesta = Rect.fromLTWH(w * .05, h * .22, u * .3, u * .18);
      final mimbre = Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .022
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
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
      // La ramita asoma por arriba.
      final ramita = Offset(cesta.center.dx, cesta.top);
      canvas.drawLine(
        ramita,
        ramita.translate(u * .05, -u * .1),
        Paint()
          ..color = const Color(0xFF5E8F3A)
          ..strokeWidth = u * .015,
      );
      _florecilla(
        canvas,
        ramita.translate(u * .05, -u * .1),
        u * .03,
        planta == 'tomillo' ? const Color(0xFFF0ABFC) : const Color(0xFF93C5FD),
      );
      final cuerpo = Path()
        ..moveTo(cesta.left, cesta.top)
        ..lineTo(cesta.right, cesta.top)
        ..lineTo(cesta.right - u * .04, cesta.bottom)
        ..lineTo(cesta.left + u * .04, cesta.bottom)
        ..close();
      canvas.drawPath(cuerpo, Paint()..color = const Color(0xFFD97706));
      final trenza = Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = u * .01;
      for (var i = 1; i < 3; i++) {
        final y = cesta.top + cesta.height * i / 3;
        canvas.drawLine(
          Offset(cesta.left + u * .015 * i, y),
          Offset(cesta.right - u * .015 * i, y),
          trenza,
        );
      }
    }
  }

  void _mataTomillo(Canvas c, Offset base, double r) {
    final rama = Paint()
      ..color = const Color(0xFF7A6A55)
      ..strokeWidth = r * .05
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(base.dx.round());
    for (var i = 0; i < 9; i++) {
      final ang = -math.pi / 2 + (i - 4) * .3;
      final punta = base + Offset(math.cos(ang), math.sin(ang)) * r;
      c.drawLine(base, punta, rama);
      for (var k = 1; k < 4; k++) {
        final p = Offset.lerp(base, punta, k / 4)!;
        c.drawCircle(
          p + Offset(rnd.nextDouble() * r * .1, 0),
          r * .07,
          Paint()..color = const Color(0xFF7D9A6A),
        );
      }
      c.drawCircle(punta, r * .1, Paint()..color = const Color(0xFFF0ABFC));
    }
  }

  void _mataRomero(Canvas c, Offset base, double r) {
    for (var i = 0; i < 8; i++) {
      final ang = -math.pi / 2 + (i - 3.5) * .25;
      final punta = base + Offset(math.cos(ang), math.sin(ang)) * r;
      c.drawLine(
        base,
        punta,
        Paint()
          ..color = const Color(0xFF5B7A55)
          ..strokeWidth = r * .04,
      );
      for (var k = 1; k < 6; k++) {
        final p = Offset.lerp(base, punta, k / 6)!;
        for (final lado in [-1.0, 1.0]) {
          c.drawLine(
            p,
            p + Offset(lado * r * .1, -r * .05),
            Paint()
              ..color = const Color(0xFF3E6B4E)
              ..strokeWidth = r * .03
              ..strokeCap = StrokeCap.round,
          );
        }
      }
      if (i.isEven) {
        _florecilla(c, punta, r * .07, const Color(0xFF93C5FD));
      }
    }
  }

  void _orquidea(Canvas c, Offset base, double r) {
    for (final lado in [-1.0, 1.0]) {
      c.drawPath(
        _lanza(base, base + Offset(lado * r * .35, -r * .25), r * .08),
        Paint()..color = const Color(0xFF4F8C4A),
      );
    }
    final cima = base.translate(0, -r);
    c.drawLine(
      base,
      cima,
      Paint()
        ..color = const Color(0xFF5E8F3A)
        ..strokeWidth = r * .035,
    );
    for (var i = 0; i < 6; i++) {
      final p = Offset.lerp(cima, base, .1 + i * .1)!;
      _florecilla(
        c,
        p + Offset(i.isEven ? r * .06 : -r * .06, 0),
        r * .055,
        const Color(0xFFD946EF),
      );
    }
  }

  void _lavanda(Canvas c, Offset base, double r) {
    for (var i = 0; i < 7; i++) {
      final ang = -math.pi / 2 + (i - 3) * .17;
      final punta = base + Offset(math.cos(ang), math.sin(ang)) * r;
      c.drawLine(
        base,
        punta,
        Paint()
          ..color = const Color(0xFF7A9A7A)
          ..strokeWidth = r * .025,
      );
      for (var k = 0; k < 5; k++) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset.lerp(punta, base, k * .05)!,
            width: r * .06,
            height: r * .05,
          ),
          Paint()..color = const Color(0xFF8B5CF6),
        );
      }
    }
  }

  void _florecilla(Canvas c, Offset p, double r, Color color) {
    for (var i = 0; i < 5; i++) {
      final ang = i * math.pi * 2 / 5;
      c.drawCircle(
        p + Offset(math.cos(ang), math.sin(ang)) * r * .6,
        r * .5,
        Paint()..color = color,
      );
    }
    c.drawCircle(p, r * .35, Paint()..color = const Color(0xFFFDE047));
  }

  @override
  bool shouldRepaint(PintorCampo old) =>
      old.planta != planta || old.oscuro != oscuro || old.cortada != cortada;
}

/// Ramita de tomillo, fresca o seca y aplastada.
void _ramitaTomillo(Canvas c, Rect caja, {bool seca = false}) {
  final tallo = Paint()
    ..color = seca ? const Color(0xFF8A7A62) : const Color(0xFF6B5A44)
    ..strokeWidth = caja.width * .025
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final hoja = Paint()
    ..color = seca ? const Color(0xFF8FA07A) : const Color(0xFF6E9A5A);
  final flor = Paint()
    ..color = seca ? const Color(0xFFC9A3C9) : const Color(0xFFE879F9);
  Offset p(double x, double y) =>
      Offset(caja.left + caja.width * x, caja.top + caja.height * y);
  final eje = [p(.5, .98), p(.48, .6), p(.52, .3), p(.5, .05)];
  c.drawPath(_suave(eje), tallo);
  for (final (desde, hasta) in [
    ((.49, .62), (.25, .3)),
    ((.51, .5), (.78, .22)),
    ((.5, .8), (.2, .6)),
    ((.5, .75), (.82, .55)),
  ]) {
    c.drawLine(p(desde.$1, desde.$2), p(hasta.$1, hasta.$2), tallo);
  }
  final rnd = math.Random(5);
  for (var i = 0; i < 26; i++) {
    final x = .2 + rnd.nextDouble() * .62;
    final y = .1 + rnd.nextDouble() * .8;
    c.drawOval(
      Rect.fromCenter(
        center: p(x, y),
        width: caja.width * .05,
        height: caja.width * .028,
      ),
      hoja,
    );
  }
  for (final (x, y) in [(.5, .05), (.25, .3), (.78, .22)]) {
    for (var i = 0; i < 4; i++) {
      c.drawCircle(
        p(x + (i - 1.5) * .025, y + (i.isEven ? .01 : -.01)),
        caja.width * .025,
        flor,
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
    // La mesa.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = oscuro ? const Color(0xFF3A2E22) : const Color(0xFFE8D2B0),
    );
    final veta = Paint()
      ..color = (oscuro ? Colors.black : const Color(0xFF8B6B43)).withValues(
        alpha: .15,
      )
      ..strokeWidth = 1.2;
    for (var y = h * .1; y < h; y += h * .14) {
      canvas.drawLine(Offset(0, y), Offset(w, y + h * .03), veta);
    }
    final hoja = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: u * .62,
      height: u * .82,
    );
    switch (etapa) {
      case 0:
        _periodico(canvas, hoja.shift(Offset(u * .18, u * .03)), u);
        _ramitaTomillo(
          canvas,
          Rect.fromCenter(
            center: hoja.center.translate(-u * .2, 0),
            width: u * .34,
            height: u * .5,
          ),
        );
      case 1:
        _periodico(canvas, hoja, u);
        _ramitaTomillo(canvas, hoja.deflate(u * .08));
      case 2:
      case 3:
        _prensaCerrada(canvas, hoja, u);
        if (etapa == 3) {
          // Papel húmedo fuera y días que pasan.
          final humedo = Rect.fromLTWH(w * .02, h * .62, u * .3, u * .2);
          _periodico(canvas, humedo, u);
          for (final (x, y) in [(.1, .6), (.18, .58), (.24, .62)]) {
            final gota = Path()
              ..moveTo(w * x, h * y - u * .05)
              ..quadraticBezierTo(
                w * x + u * .03,
                h * y,
                w * x,
                h * y + u * .015,
              )
              ..quadraticBezierTo(
                w * x - u * .03,
                h * y,
                w * x,
                h * y - u * .05,
              );
            canvas.drawPath(gota, Paint()..color = const Color(0xFF38BDF8));
          }
          _calendario(canvas, Offset(w * .86, h * .18), u * .2);
        }
      default:
        _cartulina(canvas, hoja, u);
    }
  }

  void _periodico(Canvas c, Rect r, double u) {
    c.drawRect(
      r.shift(Offset(u * .01, u * .015)),
      Paint()..color = const Color(0x22000000),
    );
    c.drawRect(r, Paint()..color = const Color(0xFFF1EFE8));
    final linea = Paint()
      ..color = const Color(0xFFB8B4A8)
      ..strokeWidth = math.max(1, u * .008);
    for (
      var y = r.top + r.height * .08;
      y < r.bottom - r.height * .05;
      y += r.height * .06
    ) {
      c.drawLine(
        Offset(r.left + r.width * .08, y),
        Offset(r.center.dx - r.width * .04, y),
        linea,
      );
      c.drawLine(
        Offset(r.center.dx + r.width * .04, y),
        Offset(r.right - r.width * .08, y),
        linea,
      );
    }
  }

  void _prensaCerrada(Canvas c, Rect r, double u) {
    final madera = Paint()..color = const Color(0xFFA16207);
    final oscura = Paint()..color = const Color(0xFF7C4A12);
    // Pila de papel y cartón asomando.
    for (var i = 0; i < 5; i++) {
      c.drawRect(
        r.deflate(u * .02).shift(Offset(i.isEven ? u * .012 : -u * .01, 0)),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFF1EFE8)
              : const Color(0xFFC8A878),
      );
    }
    // Tablas de la prensa con rejilla.
    final tabla = RRect.fromRectAndRadius(r, Radius.circular(u * .03));
    c.drawRRect(tabla, madera);
    final hueco = Paint()
      ..color = const Color(0xFF7C4A12).withValues(alpha: .55);
    for (var i = 1; i < 4; i++) {
      c.drawRect(
        Rect.fromLTWH(
          r.left + r.width * i / 4 - u * .012,
          r.top,
          u * .024,
          r.height,
        ),
        hueco,
      );
      c.drawRect(
        Rect.fromLTWH(
          r.left,
          r.top + r.height * i / 4 - u * .012,
          r.width,
          u * .024,
        ),
        hueco,
      );
    }
    // Correas que aprietan.
    for (final y in [.25, .75]) {
      final banda = Rect.fromLTWH(
        r.left - u * .04,
        r.top + r.height * y - u * .035,
        r.width + u * .08,
        u * .07,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(banda, Radius.circular(u * .02)),
        Paint()..color = const Color(0xFF334155),
      );
      c.drawRect(
        Rect.fromCenter(
          center: Offset(r.right + u * .01, banda.center.dy),
          width: u * .06,
          height: u * .09,
        ),
        oscura,
      );
    }
  }

  void _calendario(Canvas c, Offset centro, double lado) {
    final hoja = Rect.fromCenter(center: centro, width: lado, height: lado);
    c.drawRRect(
      RRect.fromRectAndRadius(hoja, Radius.circular(lado * .1)),
      Paint()..color = Colors.white,
    );
    c.drawRect(
      Rect.fromLTWH(hoja.left, hoja.top, hoja.width, hoja.height * .28),
      Paint()..color = const Color(0xFFEF4444),
    );
    final marca = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = lado * .05
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = hoja.left + hoja.width * (.25 + i * .25);
      final y = hoja.top + hoja.height * .62;
      c.drawLine(
        Offset(x - lado * .06, y - lado * .06),
        Offset(x + lado * .06, y + lado * .06),
        marca,
      );
      c.drawLine(
        Offset(x + lado * .06, y - lado * .06),
        Offset(x - lado * .06, y + lado * .06),
        marca,
      );
    }
  }

  @override
  bool shouldRepaint(PintorPrensa old) =>
      old.etapa != etapa || old.oscuro != oscuro;
}

void _cartulina(Canvas c, Rect r, double u) {
  c.drawRect(
    r.shift(Offset(u * .012, u * .018)),
    Paint()..color = const Color(0x26000000),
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
  final cinta = Paint()..color = const Color(0x88E7D7A8);
  for (final (x, y) in [(.5, .62), (.3, .3), (.7, .25)]) {
    c.drawRect(
      Rect.fromCenter(
        center: Offset(r.left + r.width * x, r.top + r.height * y),
        width: r.width * .14,
        height: r.width * .05,
      ),
      cinta,
    );
  }
  // Hueco de la etiqueta, abajo a la derecha.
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
      ..color = const Color(0xFFB8A98A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, u * .006),
  );
  for (var i = 1; i <= 3; i++) {
    final y = etiqueta.top + etiqueta.height * i / 4;
    c.drawLine(
      Offset(etiqueta.left + etiqueta.width * .08, y),
      Offset(etiqueta.right - etiqueta.width * .08, y),
      Paint()
        ..color = const Color(0xFFD6CBB0)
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
