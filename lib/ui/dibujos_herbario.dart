import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'dibujos_herbario/escenario.dart';
part 'dibujos_herbario/planta.dart';
part 'dibujos_herbario/pintores.dart';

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
