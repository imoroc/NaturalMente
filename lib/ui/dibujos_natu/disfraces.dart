part of '../dibujos_natu.dart';

/// Los 33 disfraces enteros de Natu. Cada uno se dibuja en código, encima de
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
  'aguila',
  'zorro',
  'rana',
  'cangrejo',
  'sandia',
  'diente_de_leon',
  'arbusto',
  'cactus',
  'zanahoria',
  'ojo',
  'musculos',
  'policia',
  'oreja',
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
  Offset g(int i) =>
      cerrada ? p[(i % n + n) % n] : p[math.min(math.max(i, 0), n - 1)];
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
    tubo(
      [base, base + dir * (largo * 0.6), base + dir * largo],
      const Color(0xFFC9962B),
      0.012,
    );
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
    ovalo(
      base + dir * (largo * 1.05),
      w * 0.03,
      w * 0.016,
      const Color(0xFFF2C94C),
      giro: math.atan2(dir.dy, dir.dx),
    );
  }

  Path corazonPath(Offset m, double r) {
    return Path()
      ..moveTo(m.dx, m.dy + r * 0.95)
      ..cubicTo(
        m.dx - r * 1.7,
        m.dy + r * 0.10,
        m.dx - r * 0.95,
        m.dy - r * 1.15,
        m.dx,
        m.dy - r * 0.35,
      )
      ..cubicTo(
        m.dx + r * 0.95,
        m.dy - r * 1.15,
        m.dx + r * 1.7,
        m.dy + r * 0.10,
        m.dx,
        m.dy + r * 0.95,
      )
      ..close();
  }

  /// Hueso con dos puntas redondas.
  void hueso(Offset a, Offset b) {
    tubo([a, b], const Color(0xFFF4F1E4), 0.026);
    final dir = (b - a) / (b - a).distance;
    final perp = Offset(-dir.dy, dir.dx);
    for (final extremo in [a, b]) {
      for (final lado in const [-1.0, 1.0]) {
        ovalo(
          extremo + perp * (lado * w * 0.016),
          w * 0.020,
          w * 0.020,
          const Color(0xFFF4F1E4),
        );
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
    this.sobreManga,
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

  /// Sobre cada manga ya pintada (pinzas, bíceps). `i` es el brazo.
  final void Function(_DibujoDisfraz d, _BrazoMono brazo, int i)? sobreManga;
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
    d.c.drawLine(
      arriba,
      unirA,
      _trazoMono(_DibujoDisfraz.tinta, grosor + w * 0.026),
    );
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

void _pintarTorsoMono(_DibujoDisfraz d, _EspecMono e, {bool perfil = false}) {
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
  d.ovalo(d.cue(0.64, 0.30), d.bw(0.62), d.bh(0.80), e.sombra, contorno: false);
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

_EspecMono? _especMonoDisfraz(String id) =>
    _especMonoAnimal(id) ??
    _especMonoPlanta(id) ??
    _especMonoCuerpo(id) ??
    _especMonoOficio(id);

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
    for (var i = 0; i < brazos.length; i++) {
      _pintarMangaMono(d, e, brazos[i]);
      e.sobreManga?.call(d, brazos[i], i);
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
