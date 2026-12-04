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
  const PintorDisfrazNatu({
    required this.id,
    this.gesto = 'hola',
    this.enCapaNatu = false,
    this.parte = 'todo',
  });

  /// Identificador del disfraz, sin el prefijo `disfraz_`.
  final String id;
  final String gesto;

  /// Con el libro abierto («estudio») el disfraz se pinta dentro del dibujo de
  /// Natu, debajo del libro, y no encima.
  final bool enCapaNatu;

  /// Qué parte se pinta: `todo`, o por capas (`cuerpo`, `capucha`, `mangas`)
  /// cuando el dibujo de Natu intercala el disfraz entre sus piezas.
  final String parte;

  @override
  void paint(Canvas canvas, Size size) {
    if ((gesto == 'estudio' || gesto == 'pensando') && !enCapaNatu) return;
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
        br: 0.0,
      ),
      // Agachado con la lupa: el cuerpo se inclina de las patas a la cabeza.
      'pensando' => (
        hx: 0.62,
        hy: 0.36,
        hs: 0.95,
        hr: 0.08,
        bx: 0.47,
        by: 0.57,
        sx: 0.75,
        sy: 1.15,
        br: 0.85,
      ),
      // Sentado con el libro: el cuerpo es más ancho y asoma por detrás.
      'estudio' => (
        hx: 0.52,
        hy: 0.28,
        hs: 1.0,
        hr: 0.0,
        bx: 0.52,
        by: 0.60,
        sx: 1.45,
        sy: 1.15,
        br: 0.0,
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
        br: 0.0,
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
        br: 0.0,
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
        br: 0.0,
      ),
    };

    void enCuerpo(void Function() pintar) {
      canvas.save();
      canvas.translate(w * a.bx, h * a.by);
      if (a.br != 0) canvas.rotate(a.br);
      canvas.scale(a.sx, a.sy);
      canvas.translate(-w * 0.52, -h * 0.64);
      pintar();
      canvas.restore();
    }

    void enCabeza(void Function() pintar) {
      canvas.save();
      canvas.translate(w * a.hx, h * a.hy);
      if (a.hr != 0) canvas.rotate(a.hr);
      canvas.scale(a.hs, a.hs);
      canvas.translate(-w * 0.56, -h * 0.30);
      pintar();
      canvas.restore();
    }

    // Disfraces enteros (versión 2): capucha, mangas, perneras y torso.
    if (_pintarMonoDisfraz(
      d,
      id,
      gesto,
      enCuerpo: enCuerpo,
      enCabeza: enCabeza,
      parte: parte,
      centroTorso: Offset(w * a.bx, h * a.by),
    )) {
      return;
    }
  }

  @override
  bool shouldRepaint(covariant PintorDisfrazNatu oldDelegate) =>
      oldDelegate.id != id ||
      oldDelegate.gesto != gesto ||
      oldDelegate.enCapaNatu != enCapaNatu ||
      oldDelegate.parte != parte;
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
// Versión 2: disfraces enteros (mono con capucha, mangas y perneras)
// ---------------------------------------------------------------------------

typedef _BrazoMono = ({
  double hx,
  double hy,
  double mx,
  double my,
  double cx,
  double cy,
  double g,
});

typedef _PiernaMono = ({
  double x,
  double y,
  double ancho,
  double alto,
  double giro,
});

/// Cómo son los brazos y las piernas de Natu en cada pose (las mismas
/// medidas que usa el dibujo de Natu), para vestirlos.
(List<_BrazoMono>, List<_PiernaMono>) _extremidadesDisfraz(String gesto) {
  switch (gesto) {
    case 'feliz' || 'racha':
      return (
        [
          (hx: .38, hy: .50, mx: .22, my: .35, cx: .25, cy: .47, g: .095),
          (hx: .65, hy: .49, mx: .84, my: .34, cx: .78, cy: .46, g: .095),
        ],
        [
          (x: .39, y: .78, ancho: .13, alto: .16, giro: .25),
          (x: .65, y: .73, ancho: .13, alto: .16, giro: -.45),
        ],
      );
    case 'pensando':
      return (
        [(hx: .58, hy: .58, mx: .68, my: .64, cx: .62, cy: .65, g: .09)],
        [
          (x: .24, y: .78, ancho: .13, alto: .16, giro: 0),
          (x: .46, y: .79, ancho: .13, alto: .16, giro: 0),
        ],
      );
    case 'estudio':
      return (
        [
          (hx: .33, hy: .50, mx: .26, my: .69, cx: .27, cy: .58, g: .095),
          (hx: .71, hy: .50, mx: .78, my: .69, cx: .77, cy: .58, g: .095),
        ],
        [
          (x: .27, y: .82, ancho: .15, alto: .13, giro: -.3),
          (x: .75, y: .82, ancho: .15, alto: .13, giro: .3),
        ],
      );
    case 'pista':
      return (
        [
          (hx: .37, hy: .54, mx: .25, my: .60, cx: .28, cy: .52, g: .095),
          (hx: .66, hy: .53, mx: .86, my: .47, cx: .76, cy: .54, g: .095),
        ],
        [
          (x: .38, y: .81, ancho: .14, alto: .17, giro: .12),
          (x: .60, y: .81, ancho: .14, alto: .17, giro: -.10),
        ],
      );
    case 'solo' || 'icono':
      return (const [], const []);
    default:
      return (
        [
          (hx: .37, hy: .54, mx: .29, my: .68, cx: .27, cy: .58, g: .10),
          (hx: .66, hy: .53, mx: .84, my: .41, cx: .79, cy: .53, g: .10),
        ],
        [
          (x: .41, y: .81, ancho: .14, alto: .18, giro: 0),
          (x: .60, y: .81, ancho: .14, alto: .18, giro: 0),
        ],
      );
  }
}

/// Colores y detalles de un disfraz entero.
class _EspecMono {
  _EspecMono({
    required this.principal,
    required this.sombra,
    required this.luz,
    required this.puno,
    required this.detalle,
    Color? piernas,
    Color? punoPiernas,
    Color? capucha,
    Color? sombraCapucha,
    this.cremallera = true,
    this.sinCapucha = false,
    this.tras,
    this.bajoCapucha,
    this.sobreTorso,
    this.sobreCapucha,
  }) : piernas = piernas ?? principal,
       punoPiernas = punoPiernas ?? puno,
       capucha = capucha ?? principal,
       sombraCapucha = sombraCapucha ?? sombra;

  final Color principal;
  final Color sombra;
  final Color luz;
  final Color puno;
  final Color detalle;
  final Color piernas;
  final Color punoPiernas;
  final Color capucha;
  final Color sombraCapucha;
  final bool cremallera;

  /// Sin capucha se ve la cabeza entera de Natu (con gorro u otros detalles).
  final bool sinCapucha;

  /// Detrás del torso (cola, aletas).
  final void Function(_DibujoDisfraz d)? tras;

  /// Detrás de la capucha (orejas, aleta).
  final void Function(_DibujoDisfraz d)? bajoCapucha;

  /// Sobre el torso, recortado a su forma (vientre, bolsillos).
  final void Function(_DibujoDisfraz d)? sobreTorso;

  /// Sobre la capucha (insignias, costuras).
  final void Function(_DibujoDisfraz d)? sobreCapucha;
}

void _hojaDisfraz(
  _DibujoDisfraz d,
  Offset centro,
  double largo,
  double giro,
  Color color,
  Color nervio,
) {
  d.ovalo(centro, largo, largo * 0.42, color, giro: giro);
  d.c.save();
  d.c.translate(centro.dx, centro.dy);
  d.c.rotate(giro);
  d.c.drawLine(
    Offset(-largo * 0.8, 0),
    Offset(largo * 0.8, 0),
    _trazoMono(nervio, d.w * 0.008),
  );
  d.c.restore();
}

Paint _trazoMono(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _pintarMangaMono(_DibujoDisfraz d, _EspecMono e, _BrazoMono b) {
  final w = d.w;
  final h = d.h;
  final path = Path()
    ..moveTo(w * b.hx, h * b.hy)
    ..quadraticBezierTo(w * b.cx, h * b.cy, w * b.mx, h * b.my);
  final m = path.computeMetrics().first;
  final largo = m.length;
  final g = w * b.g * 1.34;
  final tramo = m.extractPath(0, largo * 0.72);
  final puno = m.extractPath(largo * 0.60, largo * 0.72);
  d.c.drawPath(tramo, _trazoMono(_DibujoDisfraz.tinta, g + w * 0.026));
  d.c.drawPath(tramo, _trazoMono(e.principal, g));
  d.c.drawPath(
    m.extractPath(largo * 0.05, largo * 0.55),
    _trazoMono(e.luz, g * 0.26),
  );
  d.c.drawPath(puno, _trazoMono(_DibujoDisfraz.tinta, g * 1.14 + w * 0.026));
  d.c.drawPath(puno, _trazoMono(e.puno, g * 1.14));
}

void _pintarPiernaMono(
  _DibujoDisfraz d,
  _EspecMono e,
  _PiernaMono p, {
  Offset? unirA,
}) {
  final w = d.w;
  final h = d.h;
  if (unirA != null) {
    // Tubo desde lo alto de la pierna hasta dentro del torso (que lo tapa).
    final arriba = Offset(w * p.x, h * (p.y - p.alto * 0.45));
    final grosor = w * p.ancho * 1.15;
    d.c.drawLine(arriba, unirA, _trazoMono(_DibujoDisfraz.tinta, grosor + w * 0.026));
    d.c.drawLine(arriba, unirA, _trazoMono(e.piernas, grosor));
  }
  final pw = w * p.ancho;
  final ph = h * p.alto;
  d.c.save();
  d.c.translate(w * p.x, h * p.y);
  if (p.giro != 0) d.c.rotate(p.giro);
  final pernera = RRect.fromLTRBAndCorners(
    -pw * 0.62,
    -ph * 0.62,
    pw * 0.62,
    ph * 0.10,
    topLeft: Radius.circular(pw * 0.5),
    topRight: Radius.circular(pw * 0.5),
    bottomLeft: Radius.circular(pw * 0.12),
    bottomRight: Radius.circular(pw * 0.12),
  );
  d.c.drawRRect(pernera, Paint()..color = e.piernas);
  d.c.drawRRect(pernera, d._borde);
  final puno = RRect.fromLTRBR(
    -pw * 0.68,
    -ph * 0.06,
    pw * 0.68,
    ph * 0.13,
    Radius.circular(pw * 0.16),
  );
  d.c.drawRRect(puno, Paint()..color = e.punoPiernas);
  d.c.drawRRect(puno, d._borde);
  d.c.restore();
}

void _pintarTorsoMono(
  _DibujoDisfraz d,
  _EspecMono e, {
  bool perfil = false,
}) {
  final w = d.w;
  // De perfil (agachado con la lupa) lo de delante se ve de lado: el vientre y
  // la cremallera se estrechan y se pegan al borde de delante.
  void enPerfil(void Function() pintar) {
    if (!perfil) {
      pintar();
      return;
    }
    final centro = d.cue(0, 0);
    d.c.save();
    d.c.translate(centro.dx + d.bw(0.36), centro.dy);
    d.c.scale(0.45, 1);
    d.c.translate(-centro.dx, -centro.dy);
    pintar();
    d.c.restore();
  }

  final path = _curvaDisfraz([
    d.cue(-0.55, -0.42),
    d.cue(-0.30, -0.52),
    d.cue(0, -0.49),
    d.cue(0.30, -0.52),
    d.cue(0.55, -0.42),
    d.cue(0.62, 0.0),
    d.cue(0.52, 0.46),
    d.cue(0, 0.55),
    d.cue(-0.52, 0.46),
    d.cue(-0.62, 0.0),
  ]);
  d.c.drawPath(path, Paint()..color = e.principal);
  d.c.save();
  d.c.clipPath(path);
  d.ovalo(
    d.cue(0.64, 0.30),
    d.bw(0.62),
    d.bh(0.80),
    e.sombra,
    contorno: false,
  );
  d.ovalo(
    d.cue(-0.40, -0.28),
    d.bw(0.10),
    d.bh(0.22),
    e.luz,
    giro: 0.4,
    contorno: false,
  );
  enPerfil(() => e.sobreTorso?.call(d));
  d.c.restore();
  d.c.drawPath(path, d._borde);
  if (e.cremallera) {
    enPerfil(() {
      d.trazo(
        [d.cue(0, -0.46), d.cue(0.01, 0.0), d.cue(0, 0.52)],
        e.detalle,
        0.014,
      );
      for (var i = 0; i < 9; i++) {
        d.punto(d.cue(0, -0.38 + i * 0.1), w * 0.006, e.luz);
      }
      d.ovalo(d.cue(0, -0.40), w * 0.014, w * 0.020, e.puno);
    });
  }
}

void _pintarCapuchaMono(_DibujoDisfraz d, _EspecMono e) {
  e.bajoCapucha?.call(d);
  if (e.sinCapucha) {
    e.sobreCapucha?.call(d);
    return;
  }
  final exterior = _curvaDisfraz([
    d.cab(-0.62, 0.32),
    d.cab(-0.70, -0.05),
    d.cab(-0.60, -0.42),
    d.cab(-0.32, -0.68),
    d.cab(0, -0.76),
    d.cab(0.32, -0.68),
    d.cab(0.60, -0.42),
    d.cab(0.70, -0.05),
    d.cab(0.62, 0.32),
    d.cab(0.40, 0.56),
    d.cab(0, 0.62),
    d.cab(-0.40, 0.56),
  ]);
  final rectAbertura = Rect.fromCenter(
    center: d.cab(0.0, 0.04),
    width: d.hw(0.90),
    height: d.hh(0.94),
  );
  // Un anillo: la capucha con un hueco para la cara.
  final anillo = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(exterior, Offset.zero)
    ..addOval(rectAbertura);
  d.c.drawPath(anillo, Paint()..color = e.capucha);
  d.c.save();
  d.c.clipPath(anillo);
  d.ovalo(
    d.cab(0.74, 0.10),
    d.hw(0.50),
    d.hh(1.2),
    e.sombraCapucha,
    contorno: false,
  );
  d.c.restore();
  d.c.drawPath(anillo, d._borde);
  d.c.drawOval(rectAbertura, _trazoMono(e.puno, d.w * 0.012));
  e.sobreCapucha?.call(d);
}

_EspecMono? _especMonoDisfraz(String id) {
  switch (id) {
    case 'delfin':
      return _EspecMono(
        principal: const Color(0xFF4F8FC0),
        sombra: const Color(0xFF3A74A3),
        luz: const Color(0xFF9BCBEA),
        puno: const Color(0xFFEAF5FC),
        detalle: const Color(0xFF2D5F8A),
        tras: (d) {
          d.forma(
            _curvaDisfraz([
              d.cue(-0.50, 0.30),
              d.cue(-0.80, 0.34),
              d.cue(-0.98, 0.14),
              d.cue(-1.10, 0.10),
              d.cue(-0.98, 0.40),
              d.cue(-1.12, 0.70),
              d.cue(-0.96, 0.66),
              d.cue(-0.76, 0.52),
              d.cue(-0.50, 0.50),
            ]),
            const Color(0xFF3A74A3),
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.60, -0.14),
                d.cab(lado * 0.92, -0.04),
                d.cab(lado * 1.02, 0.22),
                d.cab(lado * 0.70, 0.20),
              ]),
              const Color(0xFF3A74A3),
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cab(-0.28, -0.60),
              d.cab(-0.08, -0.92),
              d.cab(0.28, -1.04),
              d.cab(0.20, -0.78),
              d.cab(0.40, -0.60),
            ]),
            const Color(0xFF3A74A3),
          );
          d.trazo(
            [d.cab(-0.14, -0.66), d.cab(0.02, -0.84), d.cab(0.20, -0.96)],
            const Color(0xFF9BCBEA),
            0.012,
          );
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.24),
            d.bw(0.46),
            d.bh(0.56),
            const Color(0xFFEAF5FC),
          );
          for (final v in const [0.10, 0.28, 0.46]) {
            d.trazo(
              [d.cue(-0.22, v), d.cue(0, v + 0.05), d.cue(0.22, v)],
              const Color(0xFFBFDDF0),
              0.010,
            );
          }
          for (final (u, v) in const [(-0.44, -0.22), (-0.36, -0.06), (0.40, -0.30)]) {
            d.punto(d.cue(u, v), d.w * 0.010, const Color(0xFF9BCBEA));
          }
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF2D5F8A),
            0.010,
          );
          for (final lado in const [-1.0, 1.0]) {
            d.trazo(
              [d.cab(lado * 0.52, -0.30), d.cab(lado * 0.62, -0.10)],
              const Color(0xFF9BCBEA),
              0.012,
            );
          }
        },
      );
    case 'oso':
      return _EspecMono(
        principal: const Color(0xFF9A6234),
        sombra: const Color(0xFF7A4A24),
        luz: const Color(0xFFBE8556),
        puno: const Color(0xFFE9C9A0),
        detalle: const Color(0xFF5E3A17),
        tras: (d) {
          d.ovalo(
            d.cue(-0.62, 0.40),
            d.bw(0.22),
            d.bh(0.24),
            const Color(0xFF9A6234),
          );
          d.ovalo(
            d.cue(-0.62, 0.40),
            d.bw(0.10),
            d.bh(0.11),
            const Color(0xFFBE8556),
            contorno: false,
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.52, -0.54),
              d.hw(0.26),
              d.hh(0.28),
              const Color(0xFF9A6234),
            );
            d.ovalo(
              d.cab(lado * 0.52, -0.52),
              d.hw(0.14),
              d.hh(0.15),
              const Color(0xFFD9A58C),
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.42),
            d.bh(0.50),
            const Color(0xFFE9C9A0),
          );
          d.ovalo(
            d.cue(0.0, 0.24),
            d.bw(0.13),
            d.bh(0.11),
            const Color(0xFFC99A6B),
            contorno: false,
          );
          for (final (u, v) in const [(-0.16, 0.06), (-0.06, -0.03), (0.06, -0.03), (0.16, 0.06)]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.05),
              d.bh(0.06),
              const Color(0xFFC99A6B),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF5E3A17),
            0.010,
          );
          d.trazo(
            [d.cab(-0.14, -0.70), d.cab(-0.10, -0.52)],
            const Color(0xFFBE8556),
            0.012,
          );
        },
      );
    case 'doctor':
      return _EspecMono(
        principal: const Color(0xFFF8FAFC),
        sombra: const Color(0xFFD5DEE8),
        luz: const Color(0xFFFFFFFF),
        puno: const Color(0xFF2A9D8F),
        detalle: const Color(0xFF64748B),
        piernas: const Color(0xFF2A9D8F),
        punoPiernas: const Color(0xFFE6F4F1),
        capucha: const Color(0xFF2A9D8F),
        sombraCapucha: const Color(0xFF1F7A6F),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.52, -0.12),
              d.cab(-0.50, -0.40),
              d.cab(-0.30, -0.62),
              d.cab(0, -0.70),
              d.cab(0.30, -0.62),
              d.cab(0.50, -0.40),
              d.cab(0.52, -0.12),
              d.cab(0.30, -0.28),
              d.cab(0, -0.34),
              d.cab(-0.30, -0.28),
            ]),
            const Color(0xFF2A9D8F),
          );
        },
        sobreTorso: (d) {
          final w = d.w;
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.17, -0.52),
              d.cue(0.17, -0.52),
              d.cue(0.11, 0.56),
              d.cue(-0.11, 0.56),
            ]),
            const Color(0xFF2A9D8F),
          );
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cue(lado * 0.36, -0.50),
                d.cue(lado * 0.17, -0.52),
                d.cue(lado * 0.08, -0.04),
              ]),
              const Color(0xFFEFF3F8),
            );
            d.forma(
              _poligonoDisfraz([
                d.cue(lado * 0.52, 0.14),
                d.cue(lado * 0.24, 0.14),
                d.cue(lado * 0.24, 0.40),
                d.cue(lado * 0.52, 0.40),
              ]),
              const Color(0xFFEFF3F8),
            );
          }
          d.trazo(
            [d.cue(-0.40, 0.04), d.cue(-0.38, 0.20)],
            const Color(0xFF3A86FF),
            0.014,
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(0.24, -0.24),
              d.cue(0.46, -0.24),
              d.cue(0.46, -0.08),
              d.cue(0.24, -0.08),
            ]),
            const Color(0xFFFFFFFF),
          );
          d.trazo(
            [d.cue(0.28, -0.16), d.cue(0.42, -0.16)],
            const Color(0xFF94A3B8),
            0.010,
          );
          d.tubo(
            [
              d.cue(-0.30, -0.48),
              d.cue(-0.36, -0.14),
              d.cue(-0.20, 0.10),
              d.cue(-0.10, 0.10),
            ],
            const Color(0xFF475569),
            0.012,
          );
          d.ovalo(
            d.cue(-0.08, 0.12),
            w * 0.026,
            w * 0.026,
            const Color(0xFFCBD5E1),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(-0.46, -0.36), d.cab(0.0, -0.42), d.cab(0.46, -0.36)],
            const Color(0xFF1F7A6F),
            0.012,
          );
          d.ovalo(
            d.cab(-0.22, -0.52),
            d.hw(0.13),
            d.hh(0.13),
            const Color(0xFFCBD5E1),
          );
          d.punto(d.cab(-0.22, -0.52), d.w * 0.012, const Color(0xFF475569));
          d.ovalo(
            d.cab(0.22, -0.52),
            d.hw(0.13),
            d.hh(0.13),
            const Color(0xFFFFFFFF),
          );
          d.trazo(
            [d.cab(0.22, -0.58), d.cab(0.22, -0.46)],
            const Color(0xFFD62828),
            0.016,
          );
          d.trazo(
            [d.cab(0.16, -0.52), d.cab(0.28, -0.52)],
            const Color(0xFFD62828),
            0.016,
          );
        },
      );
    case 'pinguino':
      return _EspecMono(
        principal: const Color(0xFF2B2F3A),
        sombra: const Color(0xFF1C1F27),
        luz: const Color(0xFF4A5063),
        puno: const Color(0xFFF8F8F8),
        detalle: const Color(0xFF8A90A3),
        piernas: const Color(0xFFF59E0B),
        punoPiernas: const Color(0xFFE08600),
        tras: (d) {
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.50, 0.30),
              d.cue(-0.92, 0.62),
              d.cue(-0.44, 0.56),
            ]),
            const Color(0xFF1C1F27),
          );
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.44),
            d.bh(0.66),
            const Color(0xFFF8F8F8),
          );
          d.trazo(
            [d.cue(-0.26, 0.32), d.cue(0, 0.38), d.cue(0.26, 0.32)],
            const Color(0xFFD9DCE3),
            0.010,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.10, -0.70),
                d.cab(lado * 0.40, -0.92),
                d.cab(lado * 0.64, -0.88),
                d.cab(lado * 0.42, -0.76),
              ]),
              const Color(0xFFFDE047),
            );
          }
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF4A5063),
            0.010,
          );
        },
      );
    case 'tucan':
      return _EspecMono(
        principal: const Color(0xFF22252E),
        sombra: const Color(0xFF14161C),
        luz: const Color(0xFF3F4452),
        puno: const Color(0xFFFDE047),
        detalle: const Color(0xFF8A90A3),
        piernas: const Color(0xFF5B8DB8),
        punoPiernas: const Color(0xFFFDE047),
        tras: (d) {
          for (final (v, g) in const [(0.30, 0.0), (0.48, 0.18), (0.64, 0.34)]) {
            d.forma(
              _curvaDisfraz([
                d.cue(-0.50, v),
                d.cue(-0.90, v + g),
                d.cue(-1.12, v + g + 0.10),
                d.cue(-0.88, v + g + 0.18),
                d.cue(-0.50, v + 0.16),
              ]),
              const Color(0xFFE63946),
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0, -0.16),
            d.bw(0.46),
            d.bh(0.36),
            const Color(0xFFFFF3B0),
          );
          d.ovalo(
            d.cue(0, 0.42),
            d.bw(0.40),
            d.bh(0.16),
            const Color(0xFFE63946),
          );
        },
        sobreCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.10, -0.68),
              d.cab(0.40, -0.92),
              d.cab(0.92, -0.84),
              d.cab(0.88, -0.66),
              d.cab(0.40, -0.60),
            ]),
            const Color(0xFFF59E0B),
          );
          d.trazo(
            [d.cab(0.0, -0.70), d.cab(0.40, -0.80), d.cab(0.82, -0.76)],
            const Color(0xFFFDE047),
            0.016,
          );
          d.ovalo(
            d.cab(0.90, -0.76),
            d.hw(0.06),
            d.hh(0.09),
            const Color(0xFF22252E),
          );
        },
      );
    case 'pulpo':
      return _EspecMono(
        principal: const Color(0xFF9B5DE5),
        sombra: const Color(0xFF7A3FC4),
        luz: const Color(0xFFC9A6F2),
        puno: const Color(0xFFD9C2F5),
        detalle: const Color(0xFF5B2A9E),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [
                d.cue(lado * 0.45, 0.35),
                d.cue(lado * 0.80, 0.50),
                d.cue(lado * 0.98, 0.76),
                d.cue(lado * 0.80, 0.92),
              ],
              const Color(0xFF9B5DE5),
              0.04,
            );
          }
        },
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.62, -0.20),
              d.cab(-0.70, -0.60),
              d.cab(-0.36, -0.94),
              d.cab(0.10, -1.02),
              d.cab(0.50, -0.88),
              d.cab(0.72, -0.50),
              d.cab(0.62, -0.20),
            ]),
            const Color(0xFF9B5DE5),
          );
          for (final (u, v, r) in const [(-0.30, -0.78, 0.02), (0.10, -0.90, 0.026), (0.40, -0.70, 0.02), (-0.46, -0.52, 0.016)]) {
            d.punto(d.cab(u, v), d.w * r, const Color(0xFFD9C2F5));
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [(-0.28, -0.20), (0.0, -0.26), (0.28, -0.20), (-0.20, 0.04), (0.20, 0.04), (-0.30, 0.28), (0.0, 0.22), (0.30, 0.28)]) {
            d.ovalo(
              d.cue(u, v),
              d.w * 0.022,
              d.w * 0.022,
              const Color(0xFFD9C2F5),
            );
            d.punto(d.cue(u, v), d.w * 0.008, const Color(0xFF9B5DE5));
          }
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [
                d.cab(lado * 0.66, 0.05),
                d.cab(lado * 0.80, 0.34),
                d.cab(lado * 0.62, 0.66),
              ],
              const Color(0xFF9B5DE5),
              0.032,
            );
          }
        },
      );
    case 'mariposa':
      return _EspecMono(
        principal: const Color(0xFFF4A261),
        sombra: const Color(0xFFD9803F),
        luz: const Color(0xFFFFC88A),
        puno: const Color(0xFF5B3A29),
        detalle: const Color(0xFF5B3A29),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.45, -0.35),
                d.cue(lado * 0.85, -0.85),
                d.cue(lado * 1.15, -0.70),
                d.cue(lado * 1.12, -0.15),
                d.cue(lado * 0.85, 0.02),
                d.cue(lado * 0.55, 0.0),
              ]),
              const Color(0xFFFF8FAB),
            );
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.45, 0.0),
                d.cue(lado * 0.90, 0.10),
                d.cue(lado * 1.05, 0.45),
                d.cue(lado * 0.88, 0.72),
                d.cue(lado * 0.58, 0.50),
              ]),
              const Color(0xFFFFB3C7),
            );
            d.ovalo(
              d.cue(lado * 0.88, -0.42),
              d.bw(0.20),
              d.bh(0.24),
              const Color(0xFFFFE066),
            );
            d.punto(d.cue(lado * 0.88, -0.42), d.w * 0.016, const Color(0xFF9B2226));
            d.punto(d.cue(lado * 0.80, 0.36), d.w * 0.016, const Color(0xFFFFE066));
          }
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [d.cab(lado * 0.15, -0.66), d.cab(lado * 0.30, -0.82), d.cab(lado * 0.40, -0.94)],
              const Color(0xFF5B3A29),
              0.010,
            );
            d.ovalo(
              d.cab(lado * 0.42, -0.96),
              d.w * 0.026,
              d.w * 0.026,
              const Color(0xFFFFB703),
            );
          }
        },
        sobreTorso: (d) {
          for (final v in const [-0.24, -0.04, 0.16, 0.36]) {
            d.trazo(
              [d.cue(-0.56, v - 0.04), d.cue(0, v + 0.06), d.cue(0.56, v - 0.04)],
              const Color(0xFFD9803F),
              0.026,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [(-0.30, -0.56), (0.0, -0.64), (0.30, -0.56)]) {
            d.punto(d.cab(u, v), d.w * 0.016, const Color(0xFFFFE066));
          }
        },
      );
    case 'ardilla':
      return _EspecMono(
        principal: const Color(0xFFD2691E),
        sombra: const Color(0xFFAE5316),
        luz: const Color(0xFFEA8F4E),
        puno: const Color(0xFFFBE3C2),
        detalle: const Color(0xFF7A3A12),
        tras: (d) {
          d.forma(
            _curvaDisfraz([
              d.cue(-0.60, 0.50),
              d.cue(-0.95, 0.56),
              d.cue(-1.22, 0.32),
              d.cue(-1.28, -0.12),
              d.cue(-1.14, -0.52),
              d.cue(-0.96, -0.30),
              d.cue(-0.86, 0.04),
              d.cue(-0.70, 0.22),
            ]),
            const Color(0xFFE07B39),
          );
          d.trazo(
            [d.cue(-1.0, 0.40), d.cue(-1.14, 0.0), d.cue(-1.08, -0.34)],
            const Color(0xFFF4C28F),
            0.022,
          );
          d.trazo(
            [d.cue(-0.88, 0.28), d.cue(-1.0, 0.0), d.cue(-0.94, -0.18)],
            const Color(0xFFAE5316),
            0.012,
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.62, -0.30),
                d.cab(lado * 0.46, -0.96),
                d.cab(lado * 0.14, -0.58),
              ]),
              const Color(0xFFD2691E),
            );
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.52, -0.40),
                d.cab(lado * 0.44, -0.78),
                d.cab(lado * 0.26, -0.54),
              ]),
              const Color(0xFFD9A58C),
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.40),
            d.bh(0.52),
            const Color(0xFFFBE3C2),
          );
          d.ovalo(
            d.cue(0.0, 0.18),
            d.bw(0.12),
            d.bh(0.16),
            const Color(0xFF8B5A2B),
          );
          d.ovalo(
            d.cue(0.0, 0.08),
            d.bw(0.15),
            d.bh(0.07),
            const Color(0xFF6B4220),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF7A3A12),
            0.010,
          );
        },
      );
    case 'encina':
      return _EspecMono(
        principal: const Color(0xFF8B5A2B),
        sombra: const Color(0xFF6B4220),
        luz: const Color(0xFFA8733B),
        puno: const Color(0xFF4F9D3A),
        detalle: const Color(0xFF4A2D12),
        tras: (d) {
          for (final (u, v, g) in const [(-0.55, 0.45, 2.4), (0.55, 0.45, 0.7), (-0.35, 0.62, 2.0), (0.35, 0.62, 1.1)]) {
            _hojaDisfraz(d, d.cue(u, v), d.w * 0.075, g, const Color(0xFF4F9D3A), const Color(0xFF2E6B2A));
          }
        },
        bajoCapucha: (d) {
          for (final (u, v, g, c) in const [
            (-0.50, -0.74, -1.0, Color(0xFF4F9D3A)),
            (-0.26, -0.90, -0.5, Color(0xFF3F8A2E)),
            (0.04, -0.94, 0.0, Color(0xFF4F9D3A)),
            (0.32, -0.88, 0.5, Color(0xFF3F8A2E)),
            (0.56, -0.70, 1.0, Color(0xFF4F9D3A)),
          ]) {
            _hojaDisfraz(d, d.cab(u, v), d.hw(0.24), g, c, const Color(0xFF2E6B2A));
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [(-0.34, -0.18), (0.30, -0.08), (-0.22, 0.30), (0.34, 0.34)]) {
            d.trazo(
              [d.cue(u, v - 0.18), d.cue(u + 0.05, v), d.cue(u - 0.02, v + 0.18)],
              const Color(0xFF5E3A17),
              0.016,
            );
          }
          d.ovalo(
            d.cue(0.04, 0.06),
            d.bw(0.14),
            d.bh(0.17),
            const Color(0xFF5E3A17),
          );
          d.ovalo(
            d.cue(0.04, 0.08),
            d.bw(0.07),
            d.bh(0.09),
            const Color(0xFF3A2410),
            contorno: false,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.60, -0.46),
              d.w * 0.026,
              d.w * 0.032,
              const Color(0xFFB07A3C),
            );
            d.ovalo(
              d.cab(lado * 0.60, -0.54),
              d.w * 0.030,
              d.w * 0.016,
              const Color(0xFF7A4B1E),
            );
          }
        },
      );
    case 'helecho':
      return _EspecMono(
        principal: const Color(0xFF3F7D3A),
        sombra: const Color(0xFF2E6129),
        luz: const Color(0xFF6FB064),
        puno: const Color(0xFF7BC96F),
        detalle: const Color(0xFF24501F),
        tras: (d) {
          d.fronda(d.cue(-0.45, 0.45), -2.3, d.w * 0.20, const Color(0xFF58B55A));
          d.fronda(d.cue(0.45, 0.45), 2.3, d.w * 0.20, const Color(0xFF58B55A));
        },
        bajoCapucha: (d) {
          d.fronda(d.cab(0, -0.5), 0, d.w * 0.20, const Color(0xFF3F9B4B));
          d.fronda(d.cab(-0.1, -0.5), -0.8, d.w * 0.18, const Color(0xFF58B55A));
          d.fronda(d.cab(0.1, -0.5), 0.8, d.w * 0.18, const Color(0xFF58B55A));
        },
        sobreTorso: (d) {
          d.fronda(d.cue(0, 0.52), 0, d.w * 0.30, const Color(0xFF6FB064));
        },
        sobreCapucha: (d) {
          final espiral = <Offset>[
            for (var i = 0; i <= 14; i++)
              d.cab(
                -0.50 + math.cos(i * 0.5) * (0.02 + i * 0.006),
                -0.60 + math.sin(i * 0.5) * (0.02 + i * 0.006),
              ),
          ];
          d.trazo(espiral, const Color(0xFF9AD982), 0.014);
        },
      );
    case 'trigo':
      return _EspecMono(
        principal: const Color(0xFFE9B949),
        sombra: const Color(0xFFC9962B),
        luz: const Color(0xFFF7D77A),
        puno: const Color(0xFF4F9D3A),
        detalle: const Color(0xFF9A6B14),
        tras: (d) {
          for (final (a, b) in const [
            ((-0.50, 0.40), (-1.05, 0.72)),
            ((-0.50, 0.30), (-1.10, 0.38)),
            ((-0.50, 0.50), (-0.92, 0.94)),
          ]) {
            d.tubo(
              [d.cue(a.$1, a.$2), d.cue(b.$1, b.$2)],
              const Color(0xFFE9B949),
              0.020,
            );
          }
        },
        bajoCapucha: (d) {
          d.espiga(d.cab(-0.40, -0.56), -0.70, d.w * 0.17);
          d.espiga(d.cab(-0.20, -0.62), -0.30, d.w * 0.19);
          d.espiga(d.cab(0.0, -0.64), 0.0, d.w * 0.20);
          d.espiga(d.cab(0.20, -0.62), 0.30, d.w * 0.19);
          d.espiga(d.cab(0.40, -0.56), 0.70, d.w * 0.17);
        },
        sobreTorso: (d) {
          for (var i = -2; i <= 2; i++) {
            d.trazo(
              [d.cue(i * 0.22, -0.46), d.cue(i * 0.22, 0.50)],
              const Color(0xFFC9962B),
              0.010,
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cue(-0.62, 0.20),
              d.cue(0, 0.28),
              d.cue(0.62, 0.20),
              d.cue(0.62, 0.38),
              d.cue(0, 0.46),
              d.cue(-0.62, 0.38),
            ]),
            const Color(0xFF4F9D3A),
          );
          d.ovalo(
            d.cue(0, 0.33),
            d.bw(0.12),
            d.bh(0.12),
            const Color(0xFF3F8A2E),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(-0.60, -0.40), d.cab(0, -0.50), d.cab(0.60, -0.40)],
            const Color(0xFF4F9D3A),
            0.020,
          );
        },
      );
    case 'fresa':
      return _EspecMono(
        principal: const Color(0xFFE63946),
        sombra: const Color(0xFFB92836),
        luz: const Color(0xFFFF7A85),
        puno: const Color(0xFF3FA34D),
        detalle: const Color(0xFF7A1620),
        bajoCapucha: (d) {
          for (final (u, v, g) in const [
            (-0.46, -0.66, -1.1),
            (-0.22, -0.84, -0.5),
            (0.0, -0.90, 0.0),
            (0.22, -0.84, 0.5),
            (0.46, -0.66, 1.1),
          ]) {
            _hojaDisfraz(d, d.cab(u, v), d.hw(0.24), g, const Color(0xFF3FA34D), const Color(0xFF2E7D32));
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.34, -0.30), (-0.10, -0.34), (0.14, -0.30), (0.36, -0.24),
            (-0.40, -0.08), (-0.16, -0.10), (0.08, -0.06), (0.32, -0.02),
            (-0.30, 0.16), (-0.06, 0.20), (0.18, 0.18), (0.38, 0.22),
            (-0.18, 0.40), (0.08, 0.42), (0.28, 0.40),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.w * 0.011,
              d.w * 0.017,
              const Color(0xFFFFE066),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [(-0.46, -0.30), (-0.36, -0.54), (0.0, -0.62), (0.36, -0.54), (0.46, -0.30)]) {
            d.ovalo(
              d.cab(u, v),
              d.w * 0.010,
              d.w * 0.016,
              const Color(0xFFFFE066),
              contorno: false,
            );
          }
        },
      );
    case 'margarita':
      return _EspecMono(
        principal: const Color(0xFF6DBE5B),
        sombra: const Color(0xFF4F9D3A),
        luz: const Color(0xFF9AD982),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFF2E6B2A),
        capucha: const Color(0xFFFFD23F),
        sombraCapucha: const Color(0xFFE0A800),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            _hojaDisfraz(d, d.cue(lado * 0.80, 0.30), d.w * 0.11, lado * -0.6, const Color(0xFF4F9D3A), const Color(0xFF2E6B2A));
          }
        },
        bajoCapucha: (d) {
          for (var i = 0; i < 11; i++) {
            final a = -2.5 + i * 0.5;
            d.ovalo(
              d.cab(math.sin(a) * 0.92, -math.cos(a) * 0.90),
              d.w * 0.078,
              d.w * 0.040,
              const Color(0xFFFFFFFF),
              giro: math.atan2(-math.cos(a), math.sin(a)),
            );
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [(-0.30, -0.10), (0.26, 0.10), (-0.10, 0.30)]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.08),
              d.bh(0.08),
              const Color(0xFFFFD23F),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [(-0.30, -0.56), (0.0, -0.64), (0.30, -0.56), (-0.52, -0.30), (0.52, -0.30)]) {
            d.punto(d.cab(u, v), d.w * 0.010, const Color(0xFFE0A800));
          }
        },
      );
    case 'platano':
      return _EspecMono(
        principal: const Color(0xFFFFE135),
        sombra: const Color(0xFFE0B800),
        luz: const Color(0xFFFFF176),
        puno: const Color(0xFF6B4423),
        detalle: const Color(0xFF8C6A12),
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.10, -0.60),
                d.cab(lado * 0.46, -0.78),
                d.cab(lado * 0.74, -0.98),
                d.cab(lado * 0.66, -0.66),
                d.cab(lado * 0.34, -0.52),
              ]),
              const Color(0xFFFFE135),
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cab(-0.16, -0.58),
              d.cab(-0.12, -0.84),
              d.cab(0.0, -1.0),
              d.cab(0.12, -0.84),
              d.cab(0.16, -0.58),
            ]),
            const Color(0xFFFFEB5C),
          );
          d.ovalo(
            d.cab(0.0, -1.0),
            d.w * 0.020,
            d.w * 0.016,
            const Color(0xFF6B4423),
          );
        },
        sobreTorso: (d) {
          for (final u in const [-0.30, 0.0, 0.30]) {
            d.trazo(
              [d.cue(u, -0.46), d.cue(u + 0.04, 0.0), d.cue(u, 0.50)],
              const Color(0xFFE0B800),
              0.012,
            );
          }
          for (final (u, v) in const [(-0.36, -0.12), (0.34, 0.12), (-0.20, 0.34), (0.18, -0.30), (0.04, 0.04)]) {
            d.punto(d.cue(u, v), d.w * 0.012, const Color(0xFF8C6A12));
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [(-0.40, -0.40), (0.40, -0.40), (0.0, -0.66)]) {
            d.punto(d.cab(u, v), d.w * 0.010, const Color(0xFF8C6A12));
          }
        },
      );
    case 'pulmones':
      return _EspecMono(
        principal: const Color(0xFFF28B9B),
        sombra: const Color(0xFFD96A7C),
        luz: const Color(0xFFFFB3BF),
        puno: const Color(0xFFFFC8D0),
        detalle: const Color(0xFFB84A5E),
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.66, -0.34),
              d.hw(0.20),
              d.hh(0.36),
              const Color(0xFFF28B9B),
              giro: lado * 0.35,
            );
            d.trazo(
              [d.cab(lado * 0.60, -0.56), d.cab(lado * 0.66, -0.34), d.cab(lado * 0.72, -0.14)],
              const Color(0xFFFFC8D0),
              0.010,
            );
          }
          d.tubo(
            [d.cab(0, -0.60), d.cab(0, -0.96)],
            const Color(0xFFFFC8D0),
            0.046,
          );
          for (var i = 0; i < 4; i++) {
            d.trazo(
              [d.cab(-0.07, -0.68 - i * 0.07), d.cab(0.07, -0.68 - i * 0.07)],
              const Color(0xFFE08A98),
              0.010,
            );
          }
        },
        sobreTorso: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.07, -0.44),
                d.cue(lado * 0.52, -0.40),
                d.cue(lado * 0.58, 0.10),
                d.cue(lado * 0.44, 0.46),
                d.cue(lado * 0.07, 0.40),
              ]),
              const Color(0xFFF7A1AE),
            );
            d.trazo(
              [d.cue(lado * 0.10, -0.30), d.cue(lado * 0.28, -0.10), d.cue(lado * 0.40, 0.08)],
              const Color(0xFFFFD6DB),
              0.016,
            );
            d.trazo(
              [d.cue(lado * 0.28, -0.10), d.cue(lado * 0.30, 0.20)],
              const Color(0xFFFFD6DB),
              0.012,
            );
          }
          d.tubo(
            [d.cue(0, -0.50), d.cue(0, -0.08)],
            const Color(0xFFFFC8D0),
            0.034,
          );
        },
      );
    case 'esqueleto':
      return _EspecMono(
        principal: const Color(0xFF1F2937),
        sombra: const Color(0xFF111827),
        luz: const Color(0xFF374151),
        puno: const Color(0xFFF4F1E4),
        detalle: const Color(0xFFF4F1E4),
        capucha: const Color(0xFFF4F1E4),
        sombraCapucha: const Color(0xFFD8D3BC),
        cremallera: false,
        sobreTorso: (d) {
          d.trazo([d.cue(0, -0.46), d.cue(0, 0.20)], const Color(0xFFF4F1E4), 0.024);
          for (var i = 0; i < 5; i++) {
            d.punto(d.cue(0, -0.40 + i * 0.12), d.w * 0.014, const Color(0xFFF4F1E4));
          }
          for (final v in const [-0.32, -0.14, 0.04, 0.22]) {
            for (final lado in const [-1.0, 1.0]) {
              d.trazo(
                [d.cue(lado * 0.04, v), d.cue(lado * 0.34, v - 0.04), d.cue(lado * 0.46, v + 0.10)],
                const Color(0xFFF4F1E4),
                0.020,
              );
            }
          }
          d.ovalo(
            d.cue(0, 0.40),
            d.bw(0.34),
            d.bh(0.14),
            const Color(0xFFF4F1E4),
          );
          d.punto(d.cue(-0.10, 0.40), d.w * 0.012, const Color(0xFF1F2937));
          d.punto(d.cue(0.10, 0.40), d.w * 0.012, const Color(0xFF1F2937));
        },
        sobreCapucha: (d) {
          d.hueso(d.cab(-0.34, -0.96), d.cab(0.34, -0.62));
          d.hueso(d.cab(0.34, -0.96), d.cab(-0.34, -0.62));
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.04, -0.60), d.cab(-0.02, -0.46)],
            const Color(0xFF8A8570),
            0.010,
          );
        },
      );
    case 'corazon':
      return _EspecMono(
        principal: const Color(0xFFE63946),
        sombra: const Color(0xFFB92836),
        luz: const Color(0xFFFF7A85),
        puno: const Color(0xFFFFB3B9),
        detalle: const Color(0xFF7A1620),
        bajoCapucha: (d) {
          d.tubo(
            [d.cab(-0.10, -0.62), d.cab(-0.20, -0.92), d.cab(-0.50, -0.88)],
            const Color(0xFFD62839),
            0.030,
          );
          d.tubo(
            [d.cab(0.12, -0.62), d.cab(0.22, -0.90), d.cab(0.48, -0.84)],
            const Color(0xFF3A86FF),
            0.030,
          );
          d.tubo(
            [d.cab(0.0, -0.64), d.cab(0.0, -0.86)],
            const Color(0xFFD62839),
            0.022,
          );
        },
        sobreTorso: (d) {
          d.forma(
            d.corazonPath(d.cue(0, 0.0), d.w * 0.16),
            const Color(0xFFF2545F),
          );
          d.trazo(
            [d.cue(-0.56, 0.08), d.cue(-0.26, 0.08), d.cue(-0.14, -0.20), d.cue(0.0, 0.28), d.cue(0.12, -0.04), d.cue(0.56, 0.08)],
            const Color(0xFFFFFFFF),
            0.014,
          );
        },
        sobreCapucha: (d) {
          d.forma(
            d.corazonPath(d.cab(0, -0.58), d.w * 0.045),
            const Color(0xFFFF7A85),
          );
        },
      );
    case 'cerebro':
      return _EspecMono(
        principal: const Color(0xFFC8A2E8),
        sombra: const Color(0xFFA27BCB),
        luz: const Color(0xFFE6D0F7),
        puno: const Color(0xFFFFD60A),
        detalle: const Color(0xFF6B3FA0),
        capucha: const Color(0xFFF4A6C0),
        sombraCapucha: const Color(0xFFD1779A),
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.66, -0.30),
              d.cab(-0.70, -0.70),
              d.cab(-0.36, -0.96),
              d.cab(0.10, -1.0),
              d.cab(0.50, -0.90),
              d.cab(0.72, -0.60),
              d.cab(0.66, -0.30),
            ]),
            const Color(0xFFF4A6C0),
          );
        },
        sobreTorso: (d) {
          final nodos = const [(-0.30, -0.20), (0.30, -0.26), (0.0, 0.0), (-0.28, 0.24), (0.32, 0.20)];
          for (final (a, b) in const [(0, 2), (1, 2), (2, 3), (2, 4), (0, 1)]) {
            d.trazo(
              [d.cue(nodos[a].$1, nodos[a].$2), d.cue(nodos[b].$1, nodos[b].$2)],
              const Color(0xFFFFD60A),
              0.012,
            );
          }
          for (final (u, v) in nodos) {
            d.ovalo(d.cue(u, v), d.w * 0.020, d.w * 0.020, const Color(0xFFFFD60A));
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [(-0.32, -0.62), (0.0, -0.72), (0.32, -0.60)]) {
            d.trazo(
              [d.cab(u - 0.14, v + 0.06), d.cab(u, v - 0.06), d.cab(u + 0.14, v + 0.06)],
              const Color(0xFFC96F93),
              0.014,
            );
          }
          d.trazo([d.cab(0, -0.90), d.cab(0.02, -0.60)], const Color(0xFFC96F93), 0.012);
        },
      );
    case 'futbolista':
      return _EspecMono(
        principal: const Color(0xFFD62828),
        sombra: const Color(0xFFA81C1C),
        luz: const Color(0xFFEF5350),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFFFFFFFF),
        piernas: const Color(0xFF1D3F8A),
        punoPiernas: const Color(0xFFFFFFFF),
        cremallera: false,
        sinCapucha: true,
        sobreTorso: (d) {
          for (final u in const [-0.30, 0.0, 0.30]) {
            d.trazo(
              [d.cue(u, -0.46), d.cue(u, 0.50)],
              const Color(0xFFFFFFFF),
              0.034,
            );
          }
          d.forma(
            _poligonoDisfraz([d.cue(-0.20, -0.52), d.cue(0.20, -0.52), d.cue(0, -0.30)]),
            const Color(0xFFFFFFFF),
          );
          d.numero('10', d.cue(0, 0.14), d.w * 0.15, const Color(0xFFFFFFFF));
        },
        sobreCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.52, -0.30),
              d.cab(-0.25, -0.40),
              d.cab(0, -0.42),
              d.cab(0.25, -0.40),
              d.cab(0.52, -0.30),
              d.cab(0.52, -0.16),
              d.cab(0.25, -0.26),
              d.cab(0, -0.28),
              d.cab(-0.25, -0.26),
              d.cab(-0.52, -0.16),
            ]),
            const Color(0xFFD62828),
          );
          d.trazo(
            [d.cab(-0.40, -0.30), d.cab(0, -0.37), d.cab(0.40, -0.30)],
            const Color(0xFFFFFFFF),
            0.010,
          );
        },
      );
    case 'profe':
      return _EspecMono(
        principal: const Color(0xFF3D5A80),
        sombra: const Color(0xFF2B4466),
        luz: const Color(0xFF5F7FA8),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFF2B4466),
        piernas: const Color(0xFF4B5563),
        punoPiernas: const Color(0xFF1F2937),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          d.gorro(const Color(0xFFB8B8C8), bajo: 0.40);
        },
        sobreTorso: (d) {
          d.forma(
            _poligonoDisfraz([d.cue(-0.28, -0.52), d.cue(0.28, -0.52), d.cue(0.0, -0.06)]),
            const Color(0xFFFFFFFF),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.06, -0.34),
              d.cue(0.06, -0.34),
              d.cue(0.11, 0.22),
              d.cue(0, 0.36),
              d.cue(-0.11, 0.22),
            ]),
            const Color(0xFFD62828),
          );
          d.forma(
            _poligonoDisfraz([d.cue(0.24, 0.10), d.cue(0.48, 0.10), d.cue(0.48, 0.34), d.cue(0.24, 0.34)]),
            const Color(0xFF2F4A6B),
          );
          d.trazo(
            [d.cue(0.30, 0.04), d.cue(0.30, 0.18)],
            const Color(0xFFFFFFFF),
            0.012,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.aro(
              d.cab(0.025 + lado * 0.19, -0.09),
              d.hw(0.16),
              d.hh(0.17),
              const Color(0xFF334155),
            );
          }
          d.trazo(
            [d.cab(-0.005, -0.09), d.cab(0.055, -0.09)],
            const Color(0xFF334155),
            0.014,
          );
        },
      );
  }
  return null;
}

/// Pinta un disfraz entero (versión 2). Devuelve `false` si ese disfraz
/// todavía no tiene versión 2.
bool _pintarMonoDisfraz(
  _DibujoDisfraz d,
  String id,
  String gesto, {
  required void Function(void Function()) enCuerpo,
  required void Function(void Function()) enCabeza,
  String parte = 'todo',
  Offset? centroTorso,
}) {
  final e = _especMonoDisfraz(id);
  if (e == null) return false;
  final (brazos, piernas) = _extremidadesDisfraz(gesto);
  final todo = parte == 'todo';
  if (todo || parte == 'cuerpo') {
    enCuerpo(() => e.tras?.call(d));
    for (final p in piernas) {
      // Agachado con la lupa, cada pierna se une al torso con un tubo.
      _pintarPiernaMono(
        d,
        e,
        p,
        unirA: gesto == 'pensando' ? centroTorso : null,
      );
    }
  }
  if (todo || parte == 'mangas') {
    for (final b in brazos) {
      _pintarMangaMono(d, e, b);
    }
  }
  if (todo || parte == 'cuerpo') {
    enCuerpo(() => _pintarTorsoMono(d, e, perfil: gesto == 'pensando'));
  }
  if (todo || parte == 'capucha') {
    enCabeza(() => _pintarCapuchaMono(d, e));
  }
  return true;
}
