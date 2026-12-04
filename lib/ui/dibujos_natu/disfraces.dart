part of '../dibujos_natu.dart';

/// Los 20 disfraces enteros de Natu. Cada uno se dibuja en código, encima de
/// Natu, con dos piezas: una para la cabeza y otra para el cuerpo. Natu sigue
/// siempre debajo: la cara, las manos y los pies quedan a la vista y el
/// caparazón no se tapa.
const idsDisfracesNatu = <String>[
  'delfin',
  'pinguino',
  'tucan',
  'pulpo',
  'mariposa',
  'oso',
  'ardilla',
  'encina',
  'helecho',
  'trigo',
  'fresa',
  'margarita',
  'platano',
  'pulmones',
  'esqueleto',
  'corazon',
  'cerebro',
  'futbolista',
  'doctor',
  'profe',
];

/// Prefijo del identificador con el que se equipa un disfraz
/// (`disfraz_delfin`). Solo lleva letras minúsculas, números y `_`.
const prefijoTrajeDisfraz = 'disfraz_';

bool esTrajeDisfraz(String traje) => traje.startsWith(prefijoTrajeDisfraz);

String trajeIdDeDisfraz(String id) => '$prefijoTrajeDisfraz$id';

String idDeDisfraz(String traje) => traje.substring(prefijoTrajeDisfraz.length);

/// Dibuja un disfraz de Natu. [gesto] es la pose de Natu sobre la que se
/// coloca (`hola`, `feliz`, `racha`, `pensando`, `estudio` o `pista`). Con
/// `solo` (o `icono`) se dibuja el disfraz sin Natu.
class PintorDisfrazNatu extends CustomPainter {
  const PintorDisfrazNatu({required this.id, this.gesto = 'hola'});

  /// Identificador del disfraz, sin el prefijo `disfraz_`.
  final String id;
  final String gesto;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final d = _DibujoDisfraz(canvas, w, h);

    // Dónde están la cabeza y el cuerpo de Natu en cada pose:
    // (hx, hy) centro de la cabeza, hs escala y hr giro; (bx, by) centro del
    // torso y (sx, sy) su escala respecto al torso de la pose «hola».
    final a = switch (gesto) {
      'feliz' || 'racha' => (
        hx: 0.54,
        hy: 0.28,
        hs: 1.0,
        hr: -0.03,
        bx: 0.52,
        by: 0.60,
        sx: 0.97,
        sy: 0.93,
      ),
      'pensando' => (
        hx: 0.62,
        hy: 0.36,
        hs: 0.95,
        hr: 0.08,
        bx: 0.38,
        by: 0.67,
        sx: 1.24,
        sy: 0.67,
      ),
      'estudio' => (
        hx: 0.52,
        hy: 0.28,
        hs: 1.0,
        hr: 0.0,
        bx: 0.52,
        by: 0.64,
        sx: 1.0,
        sy: 0.93,
      ),
      'pista' => (
        hx: 0.56,
        hy: 0.29,
        hs: 1.0,
        hr: 0.0,
        bx: 0.52,
        by: 0.63,
        sx: 1.0,
        sy: 0.97,
      ),
      // Sin Natu: la cabeza baja un poco para que las dos piezas queden juntas.
      'solo' || 'icono' => (
        hx: 0.56,
        hy: 0.40,
        hs: 1.0,
        hr: 0.0,
        bx: 0.52,
        by: 0.64,
        sx: 1.0,
        sy: 1.0,
      ),
      _ => (
        hx: 0.56,
        hy: 0.30,
        hs: 1.0,
        hr: 0.0,
        bx: 0.52,
        by: 0.64,
        sx: 1.0,
        sy: 1.0,
      ),
    };

    // Cuerpo. Con el libro abierto («estudio») no se pinta sobre el libro.
    canvas.save();
    if (gesto == 'estudio') {
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Rect.fromLTWH(0, 0, w, h)),
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(w * 0.24, h * 0.50, w * 0.80, h * 0.85),
              Radius.circular(w * 0.04),
            ),
          ),
        ),
      );
    }
    canvas.translate(w * a.bx, h * a.by);
    canvas.scale(a.sx, a.sy);
    canvas.translate(-w * 0.52, -h * 0.64);
    _cuerpoDisfraz(id, d);
    canvas.restore();

    // Cabeza.
    canvas.save();
    canvas.translate(w * a.hx, h * a.hy);
    if (a.hr != 0) canvas.rotate(a.hr);
    canvas.scale(a.hs, a.hs);
    canvas.translate(-w * 0.56, -h * 0.30);
    _cabezaDisfraz(id, d);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorDisfrazNatu oldDelegate) =>
      oldDelegate.id != id || oldDelegate.gesto != gesto;
}

// ---------------------------------------------------------------------------
// Herramientas de dibujo. Las posiciones se dan respecto a la cabeza
// (`cab`, de -0.5 a 0.5 en cada eje) o respecto al torso (`cue`).
// ---------------------------------------------------------------------------

Path _curvaDisfraz(List<Offset> p, {bool cerrada = true}) {
  final path = Path();
  final n = p.length;
  if (n < 2) return path;
  Offset g(int i) => cerrada ? p[(i % n + n) % n] : p[math.min(math.max(i, 0), n - 1)];
  path.moveTo(p[0].dx, p[0].dy);
  final tramos = cerrada ? n : n - 1;
  for (var i = 0; i < tramos; i++) {
    final p0 = g(i - 1);
    final p1 = g(i);
    final p2 = g(i + 1);
    final p3 = g(i + 2);
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  if (cerrada) path.close();
  return path;
}

Path _poligonoDisfraz(List<Offset> p) {
  final path = Path()..moveTo(p[0].dx, p[0].dy);
  for (var i = 1; i < p.length; i++) {
    path.lineTo(p[i].dx, p[i].dy);
  }
  return path..close();
}

class _DibujoDisfraz {
  _DibujoDisfraz(this.c, this.w, this.h);

  final Canvas c;
  final double w;
  final double h;

  static const Color tinta = Color(0xFF3B2314);

  /// Punto de la cabeza: `u` a lo ancho y `v` a lo alto, de -0.5 a 0.5.
  Offset cab(double u, double v) =>
      Offset(w * (0.56 + u * 0.40), h * (0.30 + v * 0.31));

  /// Punto del torso, igual que [cab].
  Offset cue(double u, double v) =>
      Offset(w * (0.52 + u * 0.34), h * (0.64 + v * 0.30));

  double hw(double u) => w * 0.40 * u;
  double hh(double v) => h * 0.31 * v;
  double bw(double u) => w * 0.34 * u;
  double bh(double v) => h * 0.30 * v;

  Paint get _borde => Paint()
    ..color = tinta
    ..style = PaintingStyle.stroke
    ..strokeWidth = w * 0.024
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void forma(Path p, Color color, {bool contorno = true}) {
    c.drawPath(p, Paint()..color = color);
    if (contorno) c.drawPath(p, _borde);
  }

  void ovalo(
    Offset centro,
    double rx,
    double ry,
    Color color, {
    double giro = 0,
    bool contorno = true,
  }) {
    c.save();
    c.translate(centro.dx, centro.dy);
    if (giro != 0) c.rotate(giro);
    final r = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    c.drawOval(r, Paint()..color = color);
    if (contorno) c.drawOval(r, _borde);
    c.restore();
  }

  /// Solo el aro de una elipse (gafas).
  void aro(Offset centro, double rx, double ry, Color color) {
    final r = Rect.fromCenter(center: centro, width: rx * 2, height: ry * 2);
    c.drawOval(r, _borde..strokeWidth = w * 0.032);
    c.drawOval(
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.016,
    );
  }

  void punto(Offset p, double r, Color color) =>
      c.drawCircle(p, r, Paint()..color = color);

  /// Línea suave sin contorno.
  void trazo(List<Offset> pts, Color color, double grosor) {
    c.drawPath(
      _curvaDisfraz(pts, cerrada: false),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * grosor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Tubo con contorno (tallos, tentáculos, huesos).
  void tubo(List<Offset> pts, Color color, double grosor) {
    final path = _curvaDisfraz(pts, cerrada: false);
    c.drawPath(
      path,
      Paint()
        ..color = tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * (grosor + 0.026)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    c.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * grosor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Gorro que cubre la parte alta de la cabeza sin tocar la cara.
  void gorro(Color color, {double bajo = 0.36}) {
    forma(
      _curvaDisfraz([
        cab(-0.52, -0.10),
        cab(-0.47, -0.34),
        cab(-0.25, -0.50),
        cab(0, -0.56),
        cab(0.27, -0.50),
        cab(0.48, -0.34),
        cab(0.52, -0.10),
        cab(0.30, -0.27),
        cab(0, -bajo),
        cab(-0.30, -0.27),
      ]),
      color,
    );
  }

  /// Cúpula grande sobre la cabeza (pulpo, cerebro).
  void cupula(Color color) {
    forma(
      _curvaDisfraz([
        cab(-0.55, -0.12),
        cab(-0.62, -0.55),
        cab(-0.30, -0.90),
        cab(0.10, -0.98),
        cab(0.45, -0.82),
        cab(0.62, -0.50),
        cab(0.55, -0.12),
        cab(0.30, -0.27),
        cab(0, -0.36),
        cab(-0.30, -0.27),
      ]),
      color,
    );
  }

  /// Tela que cubre el torso.
  void tunica(Color color) {
    forma(
      _curvaDisfraz([
        cue(-0.52, -0.40),
        cue(-0.28, -0.50),
        cue(0, -0.47),
        cue(0.28, -0.50),
        cue(0.52, -0.40),
        cue(0.56, 0.0),
        cue(0.46, 0.42),
        cue(0, 0.52),
        cue(-0.46, 0.42),
        cue(-0.56, 0.0),
      ]),
      color,
    );
  }

  /// Fronda de helecho: `ang` 0 es hacia arriba.
  void fronda(Offset base, double ang, double largo, Color color) {
    final dir = Offset(math.sin(ang), -math.cos(ang));
    final perp = Offset(-dir.dy, dir.dx);
    tubo([base, base + dir * (largo * 0.5), base + dir * largo], color, 0.014);
    for (var i = 1; i <= 6; i++) {
      final t = i / 7;
      final p = base + dir * (largo * t);
      final r = largo * 0.17 * (1 - t * 0.55);
      for (final lado in const [-1.0, 1.0]) {
        ovalo(
          p + perp * (lado * r * 0.9),
          r,
          r * 0.42,
          color,
          giro: math.atan2(dir.dy, dir.dx) + lado * 0.9,
        );
      }
    }
  }

  /// Espiga de trigo.
  void espiga(Offset base, double ang, double largo) {
    final dir = Offset(math.sin(ang), -math.cos(ang));
    final perp = Offset(-dir.dy, dir.dx);
    tubo([base, base + dir * (largo * 0.6), base + dir * largo], const Color(0xFFC9962B), 0.012);
    for (var i = 0; i < 5; i++) {
      final p = base + dir * (largo * (0.45 + i * 0.12));
      for (final lado in const [-1.0, 1.0]) {
        ovalo(
          p + perp * (lado * w * 0.018),
          w * 0.032,
          w * 0.016,
          const Color(0xFFF2C94C),
          giro: math.atan2(dir.dy, dir.dx) + lado * 0.5,
        );
      }
    }
    ovalo(base + dir * (largo * 1.05), w * 0.03, w * 0.016, const Color(0xFFF2C94C), giro: math.atan2(dir.dy, dir.dx));
  }

  Path corazonPath(Offset m, double r) {
    return Path()
      ..moveTo(m.dx, m.dy + r * 0.95)
      ..cubicTo(m.dx - r * 1.7, m.dy + r * 0.10, m.dx - r * 0.95, m.dy - r * 1.15, m.dx, m.dy - r * 0.35)
      ..cubicTo(m.dx + r * 0.95, m.dy - r * 1.15, m.dx + r * 1.7, m.dy + r * 0.10, m.dx, m.dy + r * 0.95)
      ..close();
  }

  /// Hueso con dos puntas redondas.
  void hueso(Offset a, Offset b) {
    tubo([a, b], const Color(0xFFF4F1E4), 0.026);
    final dir = (b - a) / (b - a).distance;
    final perp = Offset(-dir.dy, dir.dx);
    for (final extremo in [a, b]) {
      for (final lado in const [-1.0, 1.0]) {
        ovalo(extremo + perp * (lado * w * 0.016), w * 0.020, w * 0.020, const Color(0xFFF4F1E4));
      }
    }
  }

  void numero(String texto, Offset centro, double tam, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          color: color,
          fontSize: tam,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, centro - Offset(tp.width / 2, tp.height / 2));
  }
}

// ---------------------------------------------------------------------------
// Cabeza de cada disfraz
// ---------------------------------------------------------------------------

void _cabezaDisfraz(String id, _DibujoDisfraz d) {
  final w = d.w;
  switch (id) {
    case 'delfin':
      d.forma(
        _curvaDisfraz([
          d.cab(-0.22, -0.46),
          d.cab(-0.04, -0.80),
          d.cab(0.22, -0.98),
          d.cab(0.16, -0.76),
          d.cab(0.34, -0.46),
        ]),
        const Color(0xFF4A7BA3),
      );
      d.gorro(const Color(0xFF5F8DB5));
    case 'pinguino':
      d.gorro(const Color(0xFF2B2F3A));
      d.ovalo(d.cab(0, -0.43), d.hw(0.22), d.hh(0.07), const Color(0xFFF59E0B));
    case 'tucan':
      d.gorro(const Color(0xFF22252E));
      d.forma(
        _curvaDisfraz([
          d.cab(0.0, -0.46),
          d.cab(0.55, -0.80),
          d.cab(1.05, -0.64),
          d.cab(1.0, -0.46),
          d.cab(0.50, -0.38),
        ]),
        const Color(0xFFF59E0B),
      );
      d.trazo(
        [d.cab(0.05, -0.50), d.cab(0.50, -0.62), d.cab(0.95, -0.55)],
        const Color(0xFFFDE047),
        0.022,
      );
      d.ovalo(d.cab(1.0, -0.55), d.hw(0.05), d.hh(0.09), const Color(0xFF22252E));
    case 'pulpo':
      for (final lado in const [-1.0, 1.0]) {
        d.tubo(
          [
            d.cab(lado * 0.55, -0.12),
            d.cab(lado * 0.72, 0.10),
            d.cab(lado * 0.56, 0.30),
            d.cab(lado * 0.70, 0.50),
          ],
          const Color(0xFF9B5DE5),
          0.034,
        );
      }
      d.cupula(const Color(0xFF9B5DE5));
      d.punto(d.cab(-0.22, -0.72), w * 0.018, const Color(0xFFD9C2F5));
      d.punto(d.cab(0.14, -0.84), w * 0.022, const Color(0xFFD9C2F5));
      d.punto(d.cab(0.36, -0.60), w * 0.016, const Color(0xFFD9C2F5));
    case 'mariposa':
      for (final lado in const [-1.0, 1.0]) {
        d.tubo(
          [d.cab(lado * 0.15, -0.48), d.cab(lado * 0.30, -0.74), d.cab(lado * 0.40, -0.90)],
          const Color(0xFF5B3A29),
          0.010,
        );
        d.ovalo(d.cab(lado * 0.41, -0.93), w * 0.026, w * 0.026, const Color(0xFFFFB703));
      }
    case 'oso':
      for (final lado in const [-1.0, 1.0]) {
        d.ovalo(d.cab(lado * 0.42, -0.46), d.hw(0.20), d.hh(0.25), const Color(0xFF8D5524));
        d.ovalo(d.cab(lado * 0.42, -0.44), d.hw(0.10), d.hh(0.13), const Color(0xFFE0B88C), contorno: false);
      }
    case 'ardilla':
      for (final lado in const [-1.0, 1.0]) {
        d.forma(
          _poligonoDisfraz([
            d.cab(lado * 0.47, -0.36),
            d.cab(lado * 0.40, -0.84),
            d.cab(lado * 0.16, -0.50),
          ]),
          const Color(0xFFD2691E),
        );
        d.trazo([d.cab(lado * 0.40, -0.80), d.cab(lado * 0.42, -0.98)], const Color(0xFF8B4513), 0.020);
      }
    case 'encina':
      for (final (u, v, g) in const [
        (-0.38, -0.60, -0.9),
        (-0.15, -0.74, -0.4),
        (0.12, -0.76, 0.3),
        (0.36, -0.62, 0.9),
        (0.0, -0.58, 0.0),
      ]) {
        d.ovalo(d.cab(u, v), d.hw(0.22), d.hh(0.12), const Color(0xFF4F9D3A), giro: g);
      }
      for (final lado in const [-1.0, 1.0]) {
        d.ovalo(d.cab(lado * 0.50, -0.44), w * 0.026, w * 0.032, const Color(0xFFB07A3C));
        d.ovalo(d.cab(lado * 0.50, -0.50), w * 0.030, w * 0.016, const Color(0xFF7A4B1E));
      }
    case 'helecho':
      d.fronda(d.cab(0, -0.45), 0, w * 0.20, const Color(0xFF3F9B4B));
      d.fronda(d.cab(-0.1, -0.45), -0.75, w * 0.18, const Color(0xFF58B55A));
      d.fronda(d.cab(0.1, -0.45), 0.75, w * 0.18, const Color(0xFF58B55A));
    case 'trigo':
      d.espiga(d.cab(-0.2, -0.45), -0.45, w * 0.19);
      d.espiga(d.cab(0.0, -0.46), 0.0, w * 0.21);
      d.espiga(d.cab(0.2, -0.45), 0.45, w * 0.19);
    case 'fresa':
      for (final (u, v, g) in const [
        (-0.38, -0.50, -1.1),
        (-0.18, -0.62, -0.5),
        (0.18, -0.62, 0.5),
        (0.38, -0.50, 1.1),
        (0.0, -0.64, 0.0),
      ]) {
        d.ovalo(d.cab(u, v), d.hw(0.20), d.hh(0.10), const Color(0xFF3FA34D), giro: g);
      }
      d.tubo([d.cab(0, -0.62), d.cab(0.04, -0.82)], const Color(0xFF2E7D32), 0.016);
    case 'margarita':
      for (final a in const [-1.9, -1.4, -0.95, -0.45, 0.0, 0.45, 0.95, 1.4, 1.9]) {
        d.ovalo(
          d.cab(math.sin(a) * 0.66, -math.cos(a) * 0.72),
          w * 0.056,
          w * 0.026,
          const Color(0xFFFFFFFF),
          giro: math.atan2(-math.cos(a), math.sin(a)),
        );
      }
    case 'platano':
      d.forma(
        _curvaDisfraz([
          d.cab(-0.10, -0.48),
          d.cab(-0.45, -0.72),
          d.cab(-0.72, -0.98),
          d.cab(-0.62, -0.62),
          d.cab(-0.30, -0.44),
        ]),
        const Color(0xFFFFE135),
      );
      d.forma(
        _curvaDisfraz([
          d.cab(0.10, -0.48),
          d.cab(0.45, -0.72),
          d.cab(0.72, -0.98),
          d.cab(0.62, -0.62),
          d.cab(0.30, -0.44),
        ]),
        const Color(0xFFFFE135),
      );
      d.forma(
        _curvaDisfraz([
          d.cab(-0.16, -0.48),
          d.cab(-0.12, -0.92),
          d.cab(0.0, -1.04),
          d.cab(0.12, -0.90),
          d.cab(0.16, -0.48),
        ]),
        const Color(0xFFFFEB5C),
      );
      d.ovalo(d.cab(0.0, -1.04), w * 0.020, w * 0.016, const Color(0xFF6B4423));
    case 'pulmones':
      d.tubo([d.cab(0, -0.45), d.cab(0, -0.95)], const Color(0xFFFFC8D0), 0.050);
      for (var i = 0; i < 4; i++) {
        d.trazo(
          [d.cab(-0.07, -0.58 - i * 0.12), d.cab(0.07, -0.58 - i * 0.12)],
          const Color(0xFFE08A98),
          0.012,
        );
      }
    case 'esqueleto':
      d.gorro(const Color(0xFFF4F1E4));
      d.hueso(d.cab(-0.30, -0.95), d.cab(0.30, -0.55));
      d.hueso(d.cab(0.30, -0.95), d.cab(-0.30, -0.55));
    case 'corazon':
      d.tubo([d.cab(-0.08, -0.46), d.cab(-0.14, -0.70)], const Color(0xFFD62839), 0.022);
      d.tubo([d.cab(0.08, -0.46), d.cab(0.14, -0.70)], const Color(0xFF3A86FF), 0.022);
      d.forma(d.corazonPath(d.cab(0, -0.92), w * 0.075), const Color(0xFFE63946));
      d.punto(d.cab(-0.07, -0.98), w * 0.014, const Color(0xFFFFB3B9));
    case 'cerebro':
      d.cupula(const Color(0xFFF4A6C0));
      for (final (u, v) in const [(-0.28, -0.60), (0.0, -0.72), (0.28, -0.58)]) {
        d.trazo(
          [d.cab(u - 0.12, v + 0.06), d.cab(u, v - 0.06), d.cab(u + 0.12, v + 0.06)],
          const Color(0xFFC96F93),
          0.014,
        );
      }
      d.trazo([d.cab(0, -0.95), d.cab(0.02, -0.55)], const Color(0xFFC96F93), 0.012);
    case 'futbolista':
      d.forma(
        _curvaDisfraz([
          d.cab(-0.52, -0.30),
          d.cab(-0.25, -0.40),
          d.cab(0, -0.42),
          d.cab(0.25, -0.40),
          d.cab(0.52, -0.30),
          d.cab(0.52, -0.18),
          d.cab(0.25, -0.28),
          d.cab(0, -0.30),
          d.cab(-0.25, -0.28),
          d.cab(-0.52, -0.18),
        ]),
        const Color(0xFFD62828),
      );
    case 'doctor':
      d.gorro(const Color(0xFF8ECAE6));
      d.ovalo(d.cab(-0.26, -0.38), d.hw(0.13), d.hh(0.15), const Color(0xFFCBD5E1));
      d.punto(d.cab(-0.26, -0.38), w * 0.014, const Color(0xFF475569));
      d.trazo([d.cab(0.20, -0.46), d.cab(0.20, -0.30)], const Color(0xFFD62828), 0.028);
      d.trazo([d.cab(0.12, -0.38), d.cab(0.28, -0.38)], const Color(0xFFD62828), 0.028);
    case 'profe':
      d.gorro(const Color(0xFFB8B8C8), bajo: 0.40);
      for (final lado in const [-1.0, 1.0]) {
        d.aro(d.cab(0.025 + lado * 0.19, -0.09), d.hw(0.16), d.hh(0.17), const Color(0xFF334155));
      }
      d.trazo([d.cab(0.025 - 0.03, -0.09), d.cab(0.025 + 0.03, -0.09)], const Color(0xFF334155), 0.014);
  }
}

// ---------------------------------------------------------------------------
// Cuerpo de cada disfraz
// ---------------------------------------------------------------------------

void _cuerpoDisfraz(String id, _DibujoDisfraz d) {
  final w = d.w;
  switch (id) {
    case 'delfin':
      d.forma(
        _curvaDisfraz([
          d.cue(-0.60, 0.42),
          d.cue(-0.90, 0.18),
          d.cue(-1.02, 0.20),
          d.cue(-0.86, 0.42),
          d.cue(-1.02, 0.66),
          d.cue(-0.90, 0.68),
        ]),
        const Color(0xFF4A7BA3),
      );
      d.tunica(const Color(0xFF5F8DB5));
      d.ovalo(d.cue(0, 0.12), d.bw(0.30), d.bh(0.34), const Color(0xFFEAF3FA), contorno: false);
    case 'pinguino':
      for (final lado in const [-1.0, 1.0]) {
        d.ovalo(d.cue(lado * 0.64, 0.02), d.bw(0.14), d.bh(0.34), const Color(0xFF2B2F3A), giro: lado * -0.25);
      }
      d.tunica(const Color(0xFF2B2F3A));
      d.ovalo(d.cue(0, 0.10), d.bw(0.32), d.bh(0.36), const Color(0xFFF8F8F8), contorno: false);
    case 'tucan':
      d.forma(
        _curvaDisfraz([
          d.cue(-0.60, 0.40),
          d.cue(-0.90, 0.20),
          d.cue(-1.08, 0.36),
          d.cue(-0.92, 0.58),
        ]),
        const Color(0xFFE63946),
      );
      d.tunica(const Color(0xFF22252E));
      d.ovalo(d.cue(0, -0.22), d.bw(0.34), d.bh(0.22), const Color(0xFFFFF3B0), contorno: false);
      d.trazo([d.cue(-0.3, -0.04), d.cue(0, 0.02), d.cue(0.3, -0.04)], const Color(0xFFE63946), 0.018);
    case 'pulpo':
      d.tunica(const Color(0xFF9B5DE5));
      for (var i = 0; i < 3; i++) {
        d.ovalo(d.cue(-0.34 + i * 0.34, 0.50), d.bw(0.18), d.bh(0.12), const Color(0xFF9B5DE5));
      }
      for (final (u, v) in const [(-0.25, -0.15), (0.2, -0.22), (0.0, 0.08), (-0.28, 0.22), (0.26, 0.18)]) {
        d.punto(d.cue(u, v), w * 0.020, const Color(0xFFD9C2F5));
      }
    case 'mariposa':
      for (final lado in const [-1.0, 1.0]) {
        d.forma(
          _curvaDisfraz([
            d.cue(lado * 0.50, -0.20),
            d.cue(lado * 0.85, -0.45),
            d.cue(lado * 1.20, -0.25),
            d.cue(lado * 1.18, 0.15),
            d.cue(lado * 0.88, 0.30),
            d.cue(lado * 0.56, 0.15),
          ]),
          const Color(0xFFFF8FAB),
        );
        d.ovalo(d.cue(lado * 0.92, -0.08), d.bw(0.20), d.bh(0.20), const Color(0xFFFFE066));
        d.punto(d.cue(lado * 0.92, -0.08), w * 0.016, const Color(0xFF9B2226));
      }
      d.tunica(const Color(0xFFF4A261));
      d.trazo([d.cue(0, -0.40), d.cue(0, 0.42)], const Color(0xFF8D5524), 0.024);
    case 'oso':
      d.tunica(const Color(0xFF8D5524));
      d.ovalo(d.cue(0, 0.10), d.bw(0.32), d.bh(0.36), const Color(0xFFE0B88C), contorno: false);
    case 'ardilla':
      d.forma(
        _curvaDisfraz([
          d.cue(-0.80, 0.52),
          d.cue(-1.05, 0.38),
          d.cue(-1.28, 0.0),
          d.cue(-1.20, -0.42),
          d.cue(-0.98, -0.16),
          d.cue(-0.86, 0.22),
        ]),
        const Color(0xFFE07B39),
      );
      d.trazo([d.cue(-1.05, 0.30), d.cue(-1.18, -0.05), d.cue(-1.12, -0.30)], const Color(0xFFF4C28F), 0.020);
      d.tunica(const Color(0xFFD2691E));
      d.ovalo(d.cue(0, 0.10), d.bw(0.30), d.bh(0.34), const Color(0xFFFBE3C2), contorno: false);
    case 'encina':
      d.tunica(const Color(0xFF8B5A2B));
      for (final (u, v) in const [(-0.3, -0.2), (0.28, -0.1), (-0.2, 0.25), (0.3, 0.3)]) {
        d.trazo([d.cue(u, v - 0.15), d.cue(u + 0.04, v), d.cue(u, v + 0.15)], const Color(0xFF5E3A17), 0.016);
      }
      d.ovalo(d.cue(0.02, 0.05), d.bw(0.12), d.bh(0.14), const Color(0xFF5E3A17), contorno: false);
      for (final (u, g) in const [(-0.32, -0.5), (0.0, 0.0), (0.32, 0.5)]) {
        d.ovalo(d.cue(u, -0.44), d.bw(0.20), d.bh(0.10), const Color(0xFF4F9D3A), giro: g);
      }
    case 'helecho':
      d.tunica(const Color(0xFF3F7D3A));
      d.fronda(d.cue(-0.1, 0.42), -0.5, w * 0.22, const Color(0xFF7BC96F));
      d.fronda(d.cue(0.1, 0.42), 0.5, w * 0.22, const Color(0xFF7BC96F));
    case 'trigo':
      d.tunica(const Color(0xFFE9B949));
      for (var i = -2; i <= 2; i++) {
        d.trazo([d.cue(i * 0.2, -0.38), d.cue(i * 0.2, 0.30)], const Color(0xFFC9962B), 0.012);
      }
      d.forma(
        _curvaDisfraz([
          d.cue(-0.54, 0.22),
          d.cue(0, 0.30),
          d.cue(0.54, 0.22),
          d.cue(0.54, 0.38),
          d.cue(0, 0.46),
          d.cue(-0.54, 0.38),
        ]),
        const Color(0xFF4F9D3A),
      );
    case 'fresa':
      d.tunica(const Color(0xFFE63946));
      for (final (u, v) in const [
        (-0.28, -0.20), (0.0, -0.26), (0.28, -0.20),
        (-0.34, 0.04), (-0.08, 0.0), (0.2, 0.04),
        (-0.22, 0.28), (0.06, 0.26), (0.30, 0.24),
      ]) {
        d.ovalo(d.cue(u, v), w * 0.012, w * 0.018, const Color(0xFFFFE066), contorno: false);
      }
      for (final (u, g) in const [(-0.30, -0.6), (0.0, 0.0), (0.30, 0.6)]) {
        d.ovalo(d.cue(u, -0.46), d.bw(0.22), d.bh(0.10), const Color(0xFF3FA34D), giro: g);
      }
    case 'margarita':
      d.tunica(const Color(0xFF7BC96F));
      for (final lado in const [-1.0, 1.0]) {
        d.ovalo(d.cue(lado * 0.30, 0.12), d.bw(0.30), d.bh(0.12), const Color(0xFF4F9D3A), giro: lado * -0.6);
      }
      for (final (u, v) in const [(-0.12, -0.25), (0.14, -0.18), (0.0, -0.05)]) {
        d.punto(d.cue(u, v), w * 0.014, const Color(0xFFFFD23F));
      }
    case 'platano':
      d.tunica(const Color(0xFFFFE135));
      d.trazo([d.cue(0, -0.42), d.cue(0.04, 0.0), d.cue(0, 0.44)], const Color(0xFF8C6A12), 0.016);
      for (final (u, v) in const [(-0.3, -0.12), (0.32, 0.12), (-0.22, 0.3), (0.2, -0.3)]) {
        d.punto(d.cue(u, v), w * 0.014, const Color(0xFF8C6A12));
      }
    case 'pulmones':
      for (final lado in const [-1.0, 1.0]) {
        d.forma(
          _curvaDisfraz([
            d.cue(lado * 0.05, -0.45),
            d.cue(lado * 0.55, -0.40),
            d.cue(lado * 0.62, 0.10),
            d.cue(lado * 0.46, 0.48),
            d.cue(lado * 0.05, 0.40),
          ]),
          const Color(0xFFF28B9B),
        );
        d.trazo([d.cue(lado * 0.05, -0.30), d.cue(lado * 0.25, -0.10), d.cue(lado * 0.38, 0.10)], const Color(0xFFFFC8D0), 0.018);
        d.trazo([d.cue(lado * 0.25, -0.10), d.cue(lado * 0.28, 0.20)], const Color(0xFFFFC8D0), 0.014);
      }
      d.tubo([d.cue(0, -0.50), d.cue(0, -0.10)], const Color(0xFFFFC8D0), 0.036);
    case 'esqueleto':
      d.tunica(const Color(0xFF1F2937));
      d.trazo([d.cue(0, -0.42), d.cue(0, 0.44)], const Color(0xFFF4F1E4), 0.026);
      for (final v in const [-0.28, -0.10, 0.08, 0.26]) {
        d.trazo([d.cue(-0.42, v - 0.06), d.cue(0, v + 0.06), d.cue(0.42, v - 0.06)], const Color(0xFFF4F1E4), 0.020);
      }
    case 'corazon':
      d.tubo([d.cue(-0.12, -0.30), d.cue(-0.16, -0.52)], const Color(0xFFD62839), 0.030);
      d.tubo([d.cue(0.12, -0.30), d.cue(0.18, -0.52)], const Color(0xFF3A86FF), 0.030);
      d.forma(d.corazonPath(d.cue(0, 0.0), w * 0.18), const Color(0xFFE63946));
      d.trazo([d.cue(-0.30, -0.12), d.cue(-0.18, -0.26)], const Color(0xFFFFB3B9), 0.022);
    case 'cerebro':
      d.tunica(const Color(0xFFC8A2E8));
      d.trazo(
        [d.cue(0.12, -0.38), d.cue(-0.10, -0.06), d.cue(0.10, -0.02), d.cue(-0.12, 0.38)],
        const Color(0xFFFFD60A),
        0.030,
      );
      for (final (u, v) in const [(-0.32, -0.20), (0.32, 0.14), (-0.30, 0.28)]) {
        d.punto(d.cue(u, v), w * 0.018, const Color(0xFFFFD60A));
      }
    case 'futbolista':
      for (final lado in const [-1.0, 1.0]) {
        d.ovalo(d.cue(lado * 0.58, -0.28), d.bw(0.16), d.bh(0.20), const Color(0xFFD62828));
      }
      d.tunica(const Color(0xFFD62828));
      for (final u in const [-0.30, 0.30]) {
        d.trazo([d.cue(u, -0.40), d.cue(u, 0.44)], const Color(0xFFFFFFFF), 0.026);
      }
      d.trazo([d.cue(-0.18, -0.46), d.cue(0, -0.34), d.cue(0.18, -0.46)], const Color(0xFFFFFFFF), 0.026);
      d.numero('10', d.cue(0, 0.10), w * 0.12, const Color(0xFFFFFFFF));
    case 'doctor':
      d.tunica(const Color(0xFFFFFFFF));
      d.forma(
        _poligonoDisfraz([d.cue(-0.30, -0.48), d.cue(0.0, -0.05), d.cue(-0.04, -0.48)]),
        const Color(0xFFE2E8F0),
      );
      d.forma(
        _poligonoDisfraz([d.cue(0.30, -0.48), d.cue(0.0, -0.05), d.cue(0.04, -0.48)]),
        const Color(0xFFE2E8F0),
      );
      d.tubo(
        [d.cue(-0.30, -0.46), d.cue(-0.34, -0.10), d.cue(-0.14, 0.14)],
        const Color(0xFF475569),
        0.014,
      );
      d.ovalo(d.cue(-0.14, 0.16), w * 0.024, w * 0.024, const Color(0xFFCBD5E1));
      for (final v in const [0.10, 0.28]) {
        d.punto(d.cue(0.04, v), w * 0.012, const Color(0xFF94A3B8));
      }
      d.forma(
        _poligonoDisfraz([d.cue(0.18, 0.12), d.cue(0.44, 0.12), d.cue(0.44, 0.34), d.cue(0.18, 0.34)]),
        const Color(0xFFF1F5F9),
      );
      d.trazo([d.cue(0.28, 0.06), d.cue(0.28, 0.20)], const Color(0xFF3A86FF), 0.014);
    case 'profe':
      d.tunica(const Color(0xFF3D5A80));
      d.forma(
        _poligonoDisfraz([d.cue(-0.26, -0.48), d.cue(0.26, -0.48), d.cue(0.0, -0.10)]),
        const Color(0xFFFFFFFF),
      );
      d.forma(
        _poligonoDisfraz([d.cue(-0.06, -0.30), d.cue(0.06, -0.30), d.cue(0.11, 0.22), d.cue(0.0, 0.34), d.cue(-0.11, 0.22)]),
        const Color(0xFFD62828),
      );
      d.forma(
        _poligonoDisfraz([d.cue(-0.44, 0.12), d.cue(-0.20, 0.12), d.cue(-0.20, 0.32), d.cue(-0.44, 0.32)]),
        const Color(0xFF2F4A6B),
      );
  }
}
