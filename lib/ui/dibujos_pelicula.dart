import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/modelo/pelicula.dart';
import 'package:naturalmente/ui/dibujos_vivero.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «La película de la planta». Cada fotograma es una planta en un
// momento de su vida, pintada sobre un lienzo de 100 × 100: el cielo arriba
// y, a partir de y = 72, la tierra cortada para ver la semilla y las raíces.
// Estilo de lámina: contorno suave, volumen con degradados y algún brillo.

const _suelo = 72.0;
const _pi = math.pi;

const _verde = Color(0xFF3FA34D);
const _verdeOscuro = Color(0xFF2D6A35);
const _verdeClaro = Color(0xFF9ACD5A);
const _raiz = Color(0xFFF1E6CC);
const _raizBorde = Color(0xFFB09468);

/// Un fotograma: la planta [planta] en el momento [fase].
class DibujoPelicula extends StatelessWidget {
  const DibujoPelicula({
    required this.planta,
    required this.fase,
    this.tamano = 64,
    super.key,
  });

  final String planta;
  final String fase;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'pelicula',
      id: '$planta-$fase',
      respaldo: CustomPaint(
        painter: PintorPelicula(planta: planta, fase: fase),
      ),
    ),
  );
}

class PintorPelicula extends CustomPainter {
  const PintorPelicula({required this.planta, required this.fase});

  final String planta;
  final String fase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    _fondo(canvas, lluvia: fase == 'germina');
    switch (fase) {
      case 'semilla':
        // La semilla en su hoyito, bajo tierra.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(50, 86), width: 40, height: 22),
          _r(const Color(0x22000000)),
        );
        _semilla(canvas, planta, const Offset(50, 86), 2.2);
      case 'germina':
        _germina(canvas, planta);
      case 'brote':
        _brote(canvas, planta);
      default:
        switch (planta) {
          case 'judia':
            _judia(canvas, fase);
          case 'girasol':
            _girasol(canvas, fase);
          case 'tomatera':
            _tomatera(canvas, fase);
          case 'encina':
            _encina(canvas, fase);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPelicula old) =>
      old.planta != planta || old.fase != fase;
}

// ── Pinceles ────────────────────────────────────────────────────────────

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
  c.drawPath(forma, _t(borde ?? _osc(color, .4), math.max(.4, g0 * .12)));
  if (g0 >= 3) {
    c.drawPath(
      metrica
          .extractPath(metrica.length * .08, metrica.length * .8)
          .shift(Offset(-g0 * .18, 0)),
      _t(Colors.white.withValues(alpha: .28), g0 * .16),
    );
  }
}

/// Hoja con nervios que sale de [base] hacia [ang].
void _hoja(
  Canvas c,
  Offset base,
  double ang,
  double largo, {
  double ancho = .42,
  Color color = _verde,
  bool dentada = false,
  bool nervios = true,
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
      final ww = w * math.sin(f * _pi) * (i.isEven ? 1.1 : .86);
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
      ..cubicTo(largo * .25, -w * 1.25, largo * .8, -w * .75, largo, 0)
      ..cubicTo(largo * .8, w * .75, largo * .25, w * 1.25, 0, 0)
      ..close();
  }
  final zona = Rect.fromLTRB(0, -w, largo, w);
  c.drawPath(p, _g(zona, [_cla(color, .28), color, _osc(color, .18)]));
  if (nervios && largo > 6) {
    c.save();
    c.clipPath(p);
    c.drawRect(
      Rect.fromLTRB(0, w * .05, largo, w * 1.3),
      _r(const Color(0x16000000)),
    );
    final fino = _t(_osc(color, .3).withValues(alpha: .55), largo * .018);
    for (final f in const [.25, .45, .65]) {
      for (final lado in const [-1.0, 1.0]) {
        c.drawLine(
          Offset(largo * f, 0),
          Offset(largo * (f + .15), lado * w * .75),
          fino,
        );
      }
    }
    c.restore();
  }
  c.drawPath(p, _t(_osc(color, .42), math.max(.3, largo * .022)));
  if (nervios) {
    c.drawLine(
      Offset.zero,
      Offset(largo * .9, 0),
      _t(_osc(color, .28), math.max(.3, largo * .028)),
    );
  }
  c.restore();
}

/// Gota de agua con brillo.
void _gota(Canvas c, Offset o, double alto) {
  const color = Color(0xFF38BDF8);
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

void _nube(Canvas c, Offset o, double e) {
  for (final (dx, dy, r) in const [
    (-9.0, 2.0, 6.0),
    (-2.0, -2.0, 8.0),
    (7.0, 1.0, 6.5),
    (0.0, 4.0, 6.0),
  ]) {
    final q = o + Offset(dx, dy) * e;
    c.drawCircle(
      q,
      r * e,
      _bola(q, r * e, const [Color(0xFFFFFFFF), Color(0xFFCBD5E1)]),
    );
  }
}

// ── Fondo ───────────────────────────────────────────────────────────────

void _fondo(Canvas c, {bool lluvia = false}) {
  const cielo = Rect.fromLTWH(0, 0, 100, _suelo);
  c.drawRect(
    cielo,
    _g(
      cielo,
      lluvia
          ? const [Color(0xFFCBD5E1), Color(0xFFEFF6F1)]
          : const [Color(0xFFB4E1FA), Color(0xFFF0FBF2)],
    ),
  );
  if (!lluvia) {
    const sol = Offset(88, 11);
    c.drawCircle(sol, 13, _r(const Color(0x33FDE047)));
    c.drawCircle(
      sol,
      6.5,
      _bola(sol, 6.5, const [
        Color(0xFFFEF9C3),
        Color(0xFFFACC15),
        Color(0xFFF59E0B),
      ]),
    );
  }
  // Lomas lejanas.
  c.drawPath(
    Path()
      ..moveTo(0, 62)
      ..quadraticBezierTo(22, 52, 46, 60)
      ..quadraticBezierTo(72, 67, 100, 55)
      ..lineTo(100, _suelo)
      ..lineTo(0, _suelo)
      ..close(),
    _r(lluvia ? const Color(0xFFC3D3B3) : const Color(0xFFD2EBB6)),
  );
  // Tierra cortada: una capa oscura de mantillo y, debajo, tierra con
  // piedrecitas.
  const tierra = Rect.fromLTWH(0, _suelo, 100, 28);
  c.drawRect(tierra, _g(tierra, const [Color(0xFFA47148), Color(0xFF6F4627)]));
  c.drawRect(
    const Rect.fromLTWH(0, _suelo, 100, 3.2),
    _r(const Color(0xFF5B3A21)),
  );
  final rnd = math.Random(7);
  for (var i = 0; i < 34; i++) {
    final q = Offset(
      rnd.nextDouble() * 100,
      _suelo + 5 + rnd.nextDouble() * 24,
    );
    if (i % 6 == 0) {
      final piedra = Rect.fromCenter(center: q, width: 3.4, height: 2.2);
      c.drawOval(
        piedra,
        _bola(q, 2, const [Color(0xFFE7E1D6), Color(0xFFA8A29E)]),
      );
      c.drawOval(piedra, _t(const Color(0xFF78716C), .3));
    } else {
      c.drawCircle(q, .5 + rnd.nextDouble() * .6, _r(const Color(0x55402814)));
    }
  }
  // Hierba en el borde.
  final hierba = _t(const Color(0xFF4D7C0F), .8);
  for (var x = 2.0; x < 100; x += 3.4) {
    final alto = 2.2 + (x * 7) % 2.4;
    c.drawLine(Offset(x, _suelo + .4), Offset(x - .8, _suelo - alto), hierba);
    c.drawLine(
      Offset(x + 1, _suelo + .4),
      Offset(x + 1.8, _suelo - alto * .7),
      hierba,
    );
  }
}

/// Raíces bajo tierra desde [base]: una principal y raíces laterales.
void _raices(
  Canvas c,
  Offset base,
  double largo, {
  double ancho = 16,
  bool nodulos = false,
}) {
  _rama(
    c,
    [base, base + Offset(1.4, largo * .5), base + Offset(-.8, largo)],
    3,
    .6,
    _raiz,
    borde: _raizBorde,
  );
  for (var k = 0; k < 4; k++) {
    final y = base.dy + 3 + k * largo * .2;
    for (final lado in const [-1.0, 1.0]) {
      final alcance = ancho * (1 - k * .2) * (lado < 0 ? 1 : .85);
      final inicio = Offset(base.dx, y);
      final fin = inicio + Offset(lado * alcance, 5.0 + k);
      _rama(
        c,
        [inicio, inicio + Offset(lado * alcance * .5, 1), fin],
        1.5,
        .4,
        _raiz,
        borde: _raizBorde,
      );
      // Pelillos absorbentes.
      final pelo = _t(const Color(0xAAE6D8B8), .3);
      for (var j = 1; j <= 2; j++) {
        final q = Offset.lerp(inicio, fin, j / 3)!;
        c.drawLine(q, q + const Offset(0, 1.8), pelo);
      }
      if (nodulos && k < 3) {
        c.drawCircle(
          Offset.lerp(inicio, fin, .6)!,
          .9,
          _bola(Offset.lerp(inicio, fin, .6)!, .9, const [
            Color(0xFFFCE7F3),
            Color(0xFFDB8BAE),
          ]),
        );
      }
    }
  }
}

// ── Semillas ────────────────────────────────────────────────────────────

/// La semilla de cada planta, de unas 13 unidades de largo con [e] = 1.
void _semilla(
  Canvas c,
  String planta,
  Offset o,
  double e, {
  bool abierta = false,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e);
  switch (planta) {
    case 'judia':
      final p = Path()
        ..moveTo(-6, -1)
        ..cubicTo(-6, -5.5, 0, -5.5, 1, -2.6)
        ..cubicTo(2, -5.5, 7, -4.6, 6.4, 0)
        ..cubicTo(6, 4.6, -6, 5.2, -6, -1)
        ..close();
      c.drawPath(
        p,
        _bola(Offset.zero, 7, const [
          Color(0xFFFFFBF2),
          Color(0xFFF1E4CC),
          Color(0xFFCDB48E),
        ]),
      );
      c.drawPath(p, _t(const Color(0xFF9C7E55), .45));
      c.drawOval(
        Rect.fromCenter(center: const Offset(1, -1.9), width: 2.4, height: 1),
        _r(const Color(0xFF8A6B45)),
      );
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(-3, -1.4),
          width: 2.4,
          height: 1.1,
        ),
        _r(const Color(0x99FFFFFF)),
      );
      if (abierta) {
        c.drawPath(
          Path()
            ..moveTo(-4.4, 2.4)
            ..lineTo(-1.8, 1)
            ..lineTo(.6, 2.6)
            ..lineTo(3.4, 1.2),
          _t(const Color(0xFF7C6240), .45),
        );
      }
    case 'girasol':
      final p = Path()
        ..moveTo(0, -6.5)
        ..cubicTo(3.6, -3, 3.4, 3, 0, 6.5)
        ..cubicTo(-3.4, 3, -3.6, -3, 0, -6.5)
        ..close();
      c.drawPath(
        p,
        _g(
          const Rect.fromLTRB(-3.6, -6.5, 3.6, 6.5),
          const [Color(0xFF4B5563), Color(0xFF111827)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      for (final x in const [-1.4, 0.0, 1.4]) {
        c.drawLine(
          Offset(x, -4.8 + x.abs()),
          Offset(x, 4.8 - x.abs()),
          _t(const Color(0xFFE5E7EB), .45),
        );
      }
      c.drawPath(p, _t(const Color(0xFF030712), .4));
      if (abierta) {
        c.drawPath(
          Path()
            ..moveTo(-1.2, 6)
            ..lineTo(0, 3.6)
            ..lineTo(1.2, 6),
          _t(const Color(0xFFD1D5DB), .5),
        );
      }
    case 'tomatera':
      final r = Rect.fromCenter(center: Offset.zero, width: 7, height: 5.4);
      final pelo = _t(const Color(0x55E9D9A6), .25);
      for (var i = 0; i < 14; i++) {
        final a = i * 2 * _pi / 14;
        c.drawLine(
          _polar(a, 3).scale(1.15, .9),
          _polar(a, 3.5).scale(1.15, .9),
          pelo,
        );
      }
      c.drawOval(
        r,
        _bola(Offset.zero, 4, const [
          Color(0xFFFFF7D6),
          Color(0xFFF2D88A),
          Color(0xFFC9A64E),
        ]),
      );
      c.drawOval(r, _t(const Color(0xFFA88A3C), .35));
      c.drawCircle(const Offset(-2.8, .2), .5, _r(const Color(0xFF8E7637)));
      if (abierta) {
        c.drawLine(
          const Offset(-3.2, .3),
          const Offset(1, -.4),
          _t(const Color(0xFF8E7637), .35),
        );
      }
    case 'encina':
      // La bellota tumbada, con la punta a la derecha.
      _bellota(c, const Offset(-.9, 0), .5, -_pi / 2);
  }
  c.restore();
}

/// Bellota con su caperuza. Con [ang] = 0 la caperuza queda arriba.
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
  c.drawPath(fruto, _t(const Color(0xFF6B4423), .7));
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
  final caperuza = Path()
    ..addArc(capa, _pi, _pi)
    ..addRect(Rect.fromLTRB(capa.left, capa.center.dy - .2, capa.right, -.6));
  c.drawPath(caperuza, _r(const Color(0xFF8A6B3E)));
  final escama = _t(const Color(0xFF5C4524), .5);
  for (var y = -6.0; y < 0; y += 2) {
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

// ── Germina ─────────────────────────────────────────────────────────────

void _germina(Canvas c, String planta) {
  _nube(c, const Offset(30, 14), 1.1);
  _nube(c, const Offset(66, 20), .8);
  for (final (x, y) in const [
    (22.0, 32.0),
    (34.0, 40.0),
    (28.0, 54.0),
    (62.0, 34.0),
    (72.0, 46.0),
    (44.0, 50.0),
  ]) {
    _gota(c, Offset(x, y), 5.5);
  }
  // Tierra mojada alrededor de la semilla.
  c.drawOval(
    Rect.fromCenter(center: const Offset(50, 86), width: 64, height: 26),
    _r(const Color(0x1838BDF8)),
  );
  if (planta == 'encina') {
    // La raíz sale por la punta de la bellota y baja.
    const punta = Offset(62, 86);
    _rama(
      c,
      const [punta, Offset(64, 93), Offset(61, 100)],
      2.6,
      1,
      _raiz,
      borde: _raizBorde,
    );
    _pelillos(c, const [Offset(63.6, 92), Offset(62.6, 96)]);
    _semilla(c, planta, const Offset(50, 86), 2);
    return;
  }
  const semilla = Offset(50, 85);
  _rama(
    c,
    const [Offset(50, 88), Offset(47, 94), Offset(50, 100)],
    2.6,
    .9,
    _raiz,
    borde: _raizBorde,
  );
  _pelillos(c, const [Offset(47.6, 93), Offset(48.4, 96.5)]);
  // El tallito asoma doblado en gancho, a punto de salir.
  _rama(
    c,
    const [Offset(51, 83), Offset(52, 73), Offset(58, 75.5)],
    3.2,
    2.4,
    const Color(0xFF84CC16),
  );
  if (planta == 'girasol') {
    // La pipa germina tumbada: así se ve el gancho que sale de ella.
    c.save();
    c.translate(semilla.dx, semilla.dy);
    c.rotate(_pi / 2 - .25);
    _semilla(c, planta, Offset.zero, 1.8, abierta: true);
    c.restore();
    return;
  }
  _semilla(c, planta, semilla, 2, abierta: true);
}

void _pelillos(Canvas c, List<Offset> sitios) {
  final pelo = _t(const Color(0xCCE6D8B8), .35);
  for (final q in sitios) {
    c.drawLine(q, q + const Offset(-2.4, .6), pelo);
    c.drawLine(q, q + const Offset(2.4, .4), pelo);
  }
}

// ── Brote ───────────────────────────────────────────────────────────────

void _brote(Canvas c, String planta) {
  if (planta == 'encina') {
    // La bellota se queda bajo tierra y da de comer al brote.
    _rama(
      c,
      const [Offset(62, 86), Offset(64, 94), Offset(60, 100)],
      3,
      1.2,
      _raiz,
      borde: _raizBorde,
    );
    for (final (y, lado) in const [(91.0, -1.0), (95.0, 1.0)]) {
      _rama(
        c,
        [Offset(63.5, y), Offset(63.5 + lado * 6, y + 2)],
        1.2,
        .4,
        _raiz,
        borde: _raizBorde,
      );
    }
    _rama(
      c,
      const [Offset(60, 83), Offset(54, 70), Offset(52, 50), Offset(53, 36)],
      2,
      1.4,
      const Color(0xFF8B5E3C),
    );
    for (final (x, y, a, l) in const [
      (53.0, 60.0, _pi + .7, 10.0),
      (52.5, 52.0, -.6, 10.0),
      (52.0, 45.0, _pi + .5, 9.0),
      (53.0, 39.0, -.7, 8.0),
      (53.0, 36.0, -_pi / 2 - .3, 7.0),
    ]) {
      _hoja(
        c,
        Offset(x, y),
        a,
        l,
        ancho: .5,
        color: const Color(0xFF4F7A3A),
        dentada: true,
      );
    }
    _semilla(c, planta, const Offset(50, 86), 1.7);
    return;
  }
  _raices(c, const Offset(50, _suelo), 22, ancho: 10);
  switch (planta) {
    case 'judia':
      _rama(
        c,
        const [Offset(50, _suelo), Offset(48, 62), Offset(50, 42)],
        2.8,
        2.2,
        _verdeClaro,
      );
      // Dos cotiledones gorditos y las dos primeras hojas.
      for (final lado in const [-1.0, 1.0]) {
        c.save();
        c.translate(49 + lado * 4.6, 58);
        c.rotate(lado * .35);
        final cot = Rect.fromCenter(center: Offset.zero, width: 9, height: 5.6);
        c.drawOval(
          cot,
          _bola(Offset.zero, 5, const [Color(0xFFEFF7C8), Color(0xFFB5CC6A)]),
        );
        c.drawOval(cot, _t(const Color(0xFF7D8F3A), .45));
        c.restore();
      }
      _hoja(c, const Offset(50, 43), -_pi / 2 - .85, 17, ancho: .55);
      _hoja(c, const Offset(50, 43), -_pi / 2 + .85, 17, ancho: .55);
      // La piel vacía de la semilla, en el suelo.
      c.drawPath(
        Path()
          ..moveTo(64, 71)
          ..quadraticBezierTo(68, 66, 73, 70.5)
          ..quadraticBezierTo(68.5, 68.5, 64, 71),
        _r(const Color(0xFFF1E4CC)),
      );
    case 'girasol':
      _rama(
        c,
        const [Offset(50, _suelo), Offset(51, 60), Offset(50, 44)],
        3,
        2.4,
        _verdeClaro,
      );
      _hoja(
        c,
        const Offset(50, 45),
        -_pi / 2 - 1.15,
        14,
        ancho: .34,
        color: const Color(0xFF86C35A),
        nervios: false,
      );
      _hoja(
        c,
        const Offset(50, 45),
        -_pi / 2 + 1.15,
        14,
        ancho: .34,
        color: const Color(0xFF86C35A),
        nervios: false,
      );
      _hoja(c, const Offset(50, 44), -_pi / 2 - .35, 10, ancho: .5);
      _hoja(c, const Offset(50, 44), -_pi / 2 + .35, 10, ancho: .5);
    case 'tomatera':
      _rama(
        c,
        const [Offset(50, _suelo), Offset(49, 58), Offset(50, 46)],
        2,
        1.6,
        const Color(0xFF7DB356),
      );
      _hoja(
        c,
        const Offset(50, 47),
        -_pi / 2 - 1.25,
        14,
        ancho: .18,
        color: const Color(0xFF7DBA5A),
        nervios: false,
      );
      _hoja(
        c,
        const Offset(50, 47),
        -_pi / 2 + 1.25,
        14,
        ancho: .18,
        color: const Color(0xFF7DBA5A),
        nervios: false,
      );
      _hojaCompuesta(c, const Offset(50, 46), -_pi / 2 + .15, 14);
  }
}

// ── Piezas de las plantas ───────────────────────────────────────────────

/// Hoja compuesta de la tomatera: un raquis con hojuelas dentadas.
void _hojaCompuesta(Canvas c, Offset base, double ang, double largo) {
  const color = Color(0xFF2F8F4E);
  final fin = base + _polar(ang, largo);
  c.drawLine(base, fin, _t(_osc(color, .2), largo * .05));
  for (final f in const [.35, .65]) {
    final q = Offset.lerp(base, fin, f)!;
    for (final lado in const [-1.0, 1.0]) {
      _hoja(
        c,
        q,
        ang + lado * 1.05,
        largo * .36,
        ancho: .5,
        color: color,
        dentada: true,
        nervios: false,
      );
    }
  }
  _hoja(
    c,
    fin - _polar(ang, largo * .05),
    ang,
    largo * .42,
    ancho: .5,
    color: color,
    dentada: true,
    nervios: false,
  );
}

/// Hoja de la judía: un rabillo y tres hojuelas.
void _trifoliada(Canvas c, Offset base, double ang, double largo) {
  final punta = base + _polar(ang, largo * .32);
  c.drawLine(base, punta, _t(_verdeOscuro, .9));
  _hoja(c, punta, ang + 1.05, largo * .46, ancho: .58);
  _hoja(c, punta, ang - 1.05, largo * .46, ancho: .58);
  _hoja(c, punta, ang, largo * .58, ancho: .58);
}

/// Flor de la judía, como una mariposita blanca y lila.
void _florJudia(Canvas c, Offset o, double r) {
  c.drawOval(
    Rect.fromCenter(center: o + Offset(0, r * .7), width: r, height: r * .8),
    _r(_verdeOscuro),
  );
  for (final lado in const [-1.0, 1.0]) {
    c.drawOval(
      Rect.fromCenter(
        center: o + Offset(lado * r * .55, r * .25),
        width: r * .9,
        height: r * .7,
      ),
      _r(const Color(0xFFEDE9FE)),
    );
  }
  final estandarte = Rect.fromCenter(
    center: o - Offset(0, r * .2),
    width: r * 1.7,
    height: r * 1.4,
  );
  c.drawOval(
    estandarte,
    _bola(estandarte.center, r, const [
      Colors.white,
      Color(0xFFF5F3FF),
      Color(0xFFC084FC),
    ]),
  );
  c.drawOval(estandarte, _t(const Color(0xFF7E22CE), r * .07));
}

/// Vaina de judía que cuelga desde [o].
void _vaina(Canvas c, Offset o, double largo, {double ang = 0}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(ang);
  final p = Path()..moveTo(0, 0);
  // Borde con bultitos de las judías de dentro.
  for (var i = 1; i <= 4; i++) {
    p.quadraticBezierTo(2.6, largo * (i - .5) / 4.4, 1.6, largo * i / 4.4);
  }
  p
    ..quadraticBezierTo(1.4, largo * 1.02, -.4, largo * 1.08)
    ..quadraticBezierTo(-1.6, largo * .5, 0, 0)
    ..close();
  c.drawPath(
    p,
    _g(
      Rect.fromLTRB(-2, 0, 3, largo),
      const [Color(0xFFBEF264), Color(0xFF65A30D)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  c.drawPath(p, _t(const Color(0xFF3F6212), .45));
  c.restore();
}

/// Una vaina abierta en el suelo con las judías nuevas dentro.
void _vainaAbierta(Canvas c, Offset o) {
  final p = Path()
    ..moveTo(o.dx - 10, o.dy - 2)
    ..quadraticBezierTo(o.dx, o.dy + 5, o.dx + 10, o.dy - 3)
    ..quadraticBezierTo(o.dx, o.dy - 1, o.dx - 10, o.dy - 2)
    ..close();
  c.drawPath(p, _r(const Color(0xFF84CC16)));
  c.drawPath(p, _t(const Color(0xFF3F6212), .5));
  for (var i = 0; i < 4; i++) {
    _semilla(c, 'judia', Offset(o.dx - 6 + i * 4, o.dy - .6), .3);
  }
}

/// Racimo de flores amarillas de la tomatera.
void _floresTomate(Canvas c, Offset o, {int cuantas = 3}) {
  for (var i = 0; i < cuantas; i++) {
    final q = o + Offset((i - (cuantas - 1) / 2) * 5, 3 + (i.isEven ? 0 : 2));
    c.drawLine(o, q, _t(_verdeOscuro, .5));
    for (var k = 0; k < 5; k++) {
      final a = -_pi / 2 + k * 2 * _pi / 5;
      final petalo = Path()
        ..moveTo(q.dx, q.dy)
        ..lineTo((q + _polar(a - .3, 1.4)).dx, (q + _polar(a - .3, 1.4)).dy)
        ..lineTo((q + _polar(a, 3.2)).dx, (q + _polar(a, 3.2)).dy)
        ..lineTo((q + _polar(a + .3, 1.4)).dx, (q + _polar(a + .3, 1.4)).dy)
        ..close();
      c.drawPath(petalo, _r(const Color(0xFFFDE047)));
      c.drawPath(petalo, _t(const Color(0xFFCA8A04), .25));
    }
    c.drawCircle(q, 1, _r(const Color(0xFFEAB308)));
  }
}

/// Tomate con su estrella de sépalos. [maduro] = rojo; si no, verde.
void _tomate(Canvas c, Offset o, double r, {bool maduro = true}) {
  c.drawCircle(
    o,
    r,
    _bola(
      o,
      r,
      maduro
          ? const [Color(0xFFFF8A80), Color(0xFFE53935), Color(0xFF9F1D1D)]
          : const [Color(0xFFD9F99D), Color(0xFF84CC16), Color(0xFF4D7C0F)],
    ),
  );
  c.drawCircle(
    o,
    r,
    _t(maduro ? const Color(0xFF7F1D1D) : const Color(0xFF3F6212), r * .06),
  );
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-r * .38, -r * .32),
      width: r * .34,
      height: r * .5,
    ),
    _r(const Color(0x66FFFFFF)),
  );
  for (var k = 0; k < 5; k++) {
    final a = -_pi / 2 + k * 2 * _pi / 5;
    c.drawLine(
      o + Offset(0, -r * .85),
      o + Offset(0, -r * .85) + _polar(a, r * .5),
      _t(const Color(0xFF15803D), r * .14),
    );
  }
}

/// Medio tomate en el suelo, abierto para ver las semillas.
void _tomateCortado(Canvas c, Offset o, double r) {
  final rect = Rect.fromCenter(center: o, width: r * 2, height: r * 1.3);
  c.drawOval(rect, _r(const Color(0xFFDC2626)));
  c.drawOval(rect.deflate(r * .14), _r(const Color(0xFFF87171)));
  for (final lado in const [-1.0, 1.0]) {
    final hueco = Rect.fromCenter(
      center: o + Offset(lado * r * .4, 0),
      width: r * .6,
      height: r * .66,
    );
    c.drawOval(hueco, _r(const Color(0xFFFCA5A5)));
    for (var i = 0; i < 4; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: hueco.center + _polar(i * 1.6, r * .14),
          width: r * .16,
          height: r * .11,
        ),
        _r(const Color(0xFFFDE68A)),
      );
    }
  }
  c.drawOval(rect, _t(const Color(0xFF7F1D1D), .5));
}

/// Abeja de perfil mirando a la derecha.
void _abeja(Canvas c, Offset o, double e) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e);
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
  final pata = _t(const Color(0xFF292524), .8);
  for (final x in const [-3.0, 1.0, 5.0]) {
    c.drawLine(Offset(x, 6), Offset(x - 1.5, 11), pata);
  }
  // Polen pegado a las patas.
  for (final q in const [Offset(-4.6, 10.6), Offset(3.5, 11)]) {
    c.drawCircle(
      q,
      2.4,
      _bola(q, 2.4, const [Color(0xFFFEF08A), Color(0xFFF59E0B)]),
    );
  }
  c.restore();
}

/// Rastro de vuelo punteado que acaba en [fin].
void _vuelo(Canvas c, Offset desde, Offset fin) {
  final punto = _r(const Color(0x88475569));
  for (var i = 0; i < 7; i++) {
    final f = i / 7;
    final q =
        Offset.lerp(desde, fin, f)! + Offset(0, math.sin(f * _pi * 2) * 4);
    c.drawCircle(q, .7, punto);
  }
}

// ── La judía ────────────────────────────────────────────────────────────

void _judia(Canvas c, String fase) {
  _raices(c, const Offset(50, _suelo), 24, ancho: 15, nodulos: true);
  // La caña por la que trepa.
  _rama(
    c,
    const [Offset(57, 78), Offset(57, 3)],
    2.6,
    2.2,
    const Color(0xFFD9B77A),
    borde: const Color(0xFF9C7A40),
  );
  for (final y in const [62.0, 42.0, 22.0]) {
    c.drawLine(
      Offset(55.6, y),
      Offset(58.4, y),
      _t(const Color(0xFF9C7A40), .7),
    );
  }
  // El tallo se enrosca en la caña.
  final tallo = Path()..moveTo(50, _suelo);
  for (var y = _suelo; y > 10; y -= 12) {
    tallo
      ..quadraticBezierTo(64, y - 3, 57, y - 6)
      ..quadraticBezierTo(50, y - 9, 57, y - 12);
  }
  c.drawPath(tallo, _t(_verdeOscuro, 1.5));
  for (final (x, y, a) in const [
    (53.0, 63.0, _pi + .5),
    (61.0, 53.0, -.35),
    (53.0, 41.0, _pi + .4),
    (61.0, 30.0, -.45),
    (54.0, 18.0, _pi + .7),
    (60.0, 12.0, -.8),
  ]) {
    _trifoliada(c, Offset(x, y), a, 21);
  }
  const sitios = [
    Offset(64, 46),
    Offset(48, 35),
    Offset(64, 24),
    Offset(49, 52),
  ];
  switch (fase) {
    case 'flor':
      for (final q in sitios) {
        _florJudia(c, q, 4.2);
      }
    case 'poliniza':
      for (final q in sitios) {
        _florJudia(c, q, 4.2);
      }
      _vuelo(c, const Offset(90, 58), const Offset(72, 42));
      _abeja(c, const Offset(70, 42), .45);
    case 'fruto':
      for (final (i, q) in sitios.indexed) {
        _vaina(c, q, 19, ang: i.isEven ? -.15 : .15);
      }
      _vainaAbierta(c, const Offset(24, 70));
  }
}

// ── El girasol ──────────────────────────────────────────────────────────

void _girasol(Canvas c, String fase) {
  _raices(c, const Offset(50, _suelo), 26, ancho: 20);
  final madura = fase == 'fruto';
  _rama(
    c,
    [
      const Offset(50, _suelo),
      const Offset(49, 50),
      const Offset(50, 32),
      if (madura) const Offset(55, 24) else const Offset(50, 22),
    ],
    4.6,
    3,
    const Color(0xFF5FA041),
  );
  // Pelillos del tallo.
  final pelo = _t(const Color(0x88E7F5D0), .35);
  for (var y = 30.0; y < 70; y += 3) {
    c.drawLine(Offset(47.4, y), Offset(46, y - 1.2), pelo);
    c.drawLine(Offset(51.6, y + 1.5), Offset(53, y + .3), pelo);
  }
  for (final (x, y, a, l) in const [
    (49.0, 63.0, _pi + .45, 22.0),
    (50.0, 55.0, -.45, 22.0),
    (49.0, 45.0, _pi + .55, 19.0),
    (50.0, 37.0, -.55, 17.0),
  ]) {
    final base = Offset(x, y);
    final rabillo = base + _polar(a, 4);
    c.drawLine(base, rabillo, _t(const Color(0xFF4D8A35), 1.1));
    _hoja(c, rabillo, a, l, ancho: .62, color: const Color(0xFF4C9A3E));
  }
  switch (fase) {
    case 'planta':
      // El capullo cerrado, con sus brácteas.
      const o = Offset(50, 20);
      for (var i = 0; i < 9; i++) {
        _hoja(
          c,
          o + const Offset(0, 2),
          -_pi / 2 + (i - 4) * .36,
          8,
          ancho: .4,
          color: const Color(0xFF5C9E3F),
          nervios: false,
        );
      }
      c.drawCircle(
        o,
        5,
        _bola(o, 5, const [Color(0xFFA3D46A), Color(0xFF4D7C0F)]),
      );
    case 'flor':
      _cabezaGirasol(c, const Offset(50, 20), 16);
    case 'poliniza':
      _cabezaGirasol(c, const Offset(50, 20), 16);
      _vuelo(c, const Offset(92, 40), const Offset(64, 18));
      _abeja(c, const Offset(56, 16), .45);
    case 'fruto':
      _cabezaMadura(c, const Offset(58, 26), 14);
      for (final (x, a) in const [(24.0, .4), (30.0, -.6), (76.0, 1.2)]) {
        c.save();
        c.translate(x, 70.6);
        c.rotate(_pi / 2 + a);
        _semilla(c, 'girasol', Offset.zero, .32);
        c.restore();
      }
  }
}

/// Cabeza de girasol abierta, de frente.
void _cabezaGirasol(Canvas c, Offset o, double r) {
  for (final (n, giro, color) in const [
    (14, 0.0, Color(0xFFEAB308)),
    (14, .22, Color(0xFFFACC15)),
  ]) {
    for (var i = 0; i < n; i++) {
      final a = giro + i * 2 * _pi / n;
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(a);
      final petalo = Path()
        ..moveTo(r * .4, 0)
        ..quadraticBezierTo(r * .75, -r * .2, r * 1.1, 0)
        ..quadraticBezierTo(r * .75, r * .2, r * .4, 0)
        ..close();
      c.drawPath(petalo, _r(color));
      c.drawPath(petalo, _t(const Color(0xFFB45309), .3));
      c.restore();
    }
  }
  _disco(c, o, r * .55, maduro: false);
}

/// El disco del girasol: flores en espiral o, si está [maduro], pipas.
void _disco(Canvas c, Offset o, double r, {required bool maduro}) {
  c.drawCircle(
    o,
    r,
    _bola(
      o,
      r,
      maduro
          ? const [Color(0xFF57412A), Color(0xFF2B1D10)]
          : const [Color(0xFFB45309), Color(0xFF5B2E0E)],
    ),
  );
  const n = 70;
  for (var i = 1; i < n; i++) {
    final d = r * .92 * math.sqrt(i / n);
    final a = i * 2.39996;
    final q = o + _polar(a, d);
    if (maduro) {
      c.save();
      c.translate(q.dx, q.dy);
      c.rotate(a);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 1.5, height: .9),
        _r(i.isEven ? const Color(0xFFE5E7EB) : const Color(0xFF111827)),
      );
      c.restore();
    } else {
      c.drawCircle(
        q,
        .45,
        _r(d > r * .6 ? const Color(0xFFFCD34D) : const Color(0xFF78350F)),
      );
    }
  }
  c.drawCircle(o, r, _t(const Color(0xFF3B2410), .5));
}

/// Cabeza madura y agachada, llena de pipas.
void _cabezaMadura(Canvas c, Offset o, double r) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(.5);
  c.scale(1, .82);
  for (var i = 0; i < 14; i++) {
    final a = i * 2 * _pi / 14;
    _hoja(
      c,
      _polar(a, r * .55),
      a,
      r * .35,
      ancho: .3,
      color: const Color(0xFFB7791F),
      nervios: false,
    );
  }
  _disco(c, Offset.zero, r * .62, maduro: true);
  c.restore();
}

// ── La tomatera ─────────────────────────────────────────────────────────

void _tomatera(Canvas c, String fase) {
  _raices(c, const Offset(50, _suelo), 24, ancho: 17);
  // Tutor y tallo atado.
  _rama(
    c,
    const [Offset(57, 78), Offset(57, 6)],
    2.2,
    1.8,
    const Color(0xFFC8A46A),
    borde: const Color(0xFF8B6B34),
  );
  _rama(
    c,
    const [Offset(50, _suelo), Offset(47, 54), Offset(53, 36), Offset(51, 12)],
    3.2,
    1.6,
    const Color(0xFF5E9E3C),
  );
  for (final (y, x) in const [(56.0, 48.0), (38.0, 52.5), (20.0, 52.0)]) {
    c.drawLine(
      Offset(x, y),
      Offset(57, y - .6),
      _t(const Color(0xFFE7D7A8), 1),
    );
  }
  for (final (x, y, a, l) in const [
    (48.0, 64.0, _pi + .35, 24.0),
    (48.0, 56.0, -.25, 22.0),
    (51.0, 44.0, _pi + .45, 21.0),
    (52.0, 34.0, -.35, 20.0),
    (52.0, 24.0, _pi + .55, 17.0),
    (51.0, 16.0, -.6, 14.0),
  ]) {
    _hojaCompuesta(c, Offset(x, y), a, l);
  }
  const sitios = [Offset(38, 46), Offset(66, 36), Offset(40, 26)];
  switch (fase) {
    case 'flor':
      for (final q in sitios) {
        _floresTomate(c, q);
      }
    case 'poliniza':
      for (final q in sitios) {
        _floresTomate(c, q);
      }
      _vuelo(c, const Offset(92, 56), const Offset(74, 38));
      _abeja(c, const Offset(72, 36), .45);
    case 'fruto':
      _tomate(c, const Offset(35, 51), 5.4);
      _tomate(c, const Offset(43, 53), 4.6);
      _tomate(c, const Offset(66, 42), 5.6);
      _tomate(c, const Offset(40, 30), 3.6, maduro: false);
      _tomateCortado(c, const Offset(24, 70), 7);
  }
}

// ── La encina ───────────────────────────────────────────────────────────

void _encina(Canvas c, String fase) {
  _raices(c, const Offset(50, _suelo), 26, ancho: 24);
  const tronco = Color(0xFF6B5B4E);
  _rama(
    c,
    const [Offset(50, _suelo + 2), Offset(48, 56), Offset(50, 40)],
    8,
    5.5,
    tronco,
  );
  _rama(
    c,
    const [Offset(49, 48), Offset(40, 40), Offset(32, 36)],
    3.4,
    1.6,
    tronco,
  );
  _rama(
    c,
    const [Offset(50, 46), Offset(60, 38), Offset(68, 34)],
    3.4,
    1.6,
    tronco,
  );
  for (final y in const [52.0, 58.0, 64.0, 69.0]) {
    c.drawLine(
      Offset(46.5, y),
      Offset(51.5, y - 1.4),
      _t(const Color(0x664A3B30), .7),
    );
  }
  // Copa redonda, verde oscuro todo el año.
  for (final (x, y, r) in const [
    (32.0, 32.0, 13.0),
    (68.0, 32.0, 13.0),
    (50.0, 24.0, 18.0),
    (38.0, 18.0, 12.0),
    (62.0, 18.0, 12.0),
    (50.0, 36.0, 13.0),
  ]) {
    const color = Color(0xFF3A6B35);
    c.drawCircle(
      Offset(x, y),
      r,
      _bola(Offset(x, y), r, [_cla(color, .25), color, _osc(color, .3)]),
    );
  }
  final rnd = math.Random(8);
  for (var i = 0; i < 46; i++) {
    final q = Offset(20 + rnd.nextDouble() * 60, 8 + rnd.nextDouble() * 38);
    if ((q - const Offset(50, 27)).distance > 24) continue;
    _hoja(
      c,
      q,
      rnd.nextDouble() * 6.3,
      4,
      ancho: .5,
      color: i.isEven ? const Color(0xFF5C8A4B) : const Color(0xFF2E5528),
      nervios: false,
    );
  }
  // Sitios a lo largo de la copa para amentos y bellotas.
  const sitios = [
    Offset(26, 38),
    Offset(36, 42),
    Offset(46, 46),
    Offset(58, 45),
    Offset(70, 40),
    Offset(76, 30),
    Offset(30, 24),
    Offset(64, 22),
  ];
  switch (fase) {
    case 'flor':
      _amentos(c, sitios);
    case 'poliniza':
      // La encina no necesita abejas: el viento lleva su polen.
      _amentos(c, sitios);
      final viento = _t(const Color(0xAA94A3B8), 1.1);
      for (final (x, y) in const [(4.0, 50.0), (66.0, 54.0), (8.0, 14.0)]) {
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 12, y - 5, x + 22, y)
            ..quadraticBezierTo(x + 27, y + 4, x + 22, y + 7),
          viento,
        );
      }
      final polen = _r(const Color(0xFFFACC15));
      for (var i = 0; i < 16; i++) {
        c.drawCircle(
          Offset(74 + rnd.nextDouble() * 24, 30 + rnd.nextDouble() * 34),
          .7,
          polen,
        );
      }
    case 'fruto':
      for (final q in sitios) {
        _bellota(c, q, .42, 0);
      }
      for (final (x, a) in const [(22.0, 1.3), (30.0, -1.2), (74.0, 1.5)]) {
        _bellota(c, Offset(x, 69.6), .36, a);
      }
  }
}

/// Amentos: las flores de la encina, como cordoncitos que cuelgan.
void _amentos(Canvas c, List<Offset> sitios) {
  for (final q in sitios) {
    c.drawLine(q, q + const Offset(.6, 7), _t(const Color(0xFF8A7B2C), .5));
    for (var k = 0; k < 5; k++) {
      final p = q + Offset(.12 * k, 1.2 + k * 1.3);
      c.drawCircle(
        p,
        .95,
        _bola(p, .95, const [Color(0xFFFEF08A), Color(0xFFCA8A04)]),
      );
    }
  }
}

/// Fotograma de cada cromo de «La película de la planta». Las plantas sin
/// semillas se dibujan con `DibujoVivero`.
const cromosPelicula = {
  'semilla-brote-planta': ('girasol', 'brote'),
  'ciclo-de-la-planta': ('tomatera', 'fruto'),
  'de-semilla-a-semilla': ('fresa', 'madre'),
};

/// Miniatura de un cromo de «La película de la planta».
class MiniaturaPelicula extends StatelessWidget {
  const MiniaturaPelicula({required this.cromo, this.alto = 64, super.key});

  final String cromo;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final (planta, fase) = cromosPelicula[cromo]!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(alto * .14),
      child: trozosVivero.containsKey(planta)
          ? DibujoVivero(planta: planta, fase: fase, tamano: alto)
          : DibujoPelicula(planta: planta, fase: fase, tamano: alto),
    );
  }
}
