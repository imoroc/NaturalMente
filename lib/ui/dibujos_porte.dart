import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'dibujos_porte_especies.dart';

// Dibujos de «Árbol, arbusto o hierba».
//
// Cada planta se pinta a su tamaño real junto a un niño de 1,3 m y una
// regla, para que se pueda comparar. Las medidas van en metros: x crece a la
// derecha desde el centro de la planta y y hacia arriba desde el suelo. El
// viento dobla cada planta según lo flexible que es su tallo.
//
// Los primeros planos (la lupa del tallo, el corte y la base) se pintan
// aparte, en un cuadrado que la pantalla recorta en círculo.

enum _Porte { arbol, arbusto, hierba }

class _Datos {
  const _Datos(
    this.alto,
    this.ancho,
    this.porte,
    this.flex, {
    this.anual = false,
    this.rebrota = false,
  });

  /// Altura y anchura de la planta adulta, en metros.
  final double alto;
  final double ancho;
  final _Porte porte;

  /// Lo que se dobla la punta con el viento, en proporción a su altura.
  final double flex;

  /// Vive un solo año: al siguiente solo quedan sus semillas.
  final bool anual;

  /// Su tallo muere, pero de la base brota otro nuevo (sin hacer madera).
  final bool rebrota;
}

const _datos = <String, _Datos>{
  'encina': _Datos(10, 9, _Porte.arbol, .025),
  'chopo': _Datos(18, 4.2, _Porte.arbol, .03),
  'manzano': _Datos(5, 5.2, _Porte.arbol, .035),
  'romero': _Datos(1.2, 1.3, _Porte.arbusto, .08),
  'tomillo': _Datos(.35, .6, _Porte.arbusto, .07),
  'cesped': _Datos(.12, 1.1, _Porte.hierba, .9),
  'amapola': _Datos(.55, .4, _Porte.hierba, .5, anual: true),
  'trigo': _Datos(.9, .45, _Porte.hierba, .42, anual: true),
  'tomatera': _Datos(1.1, .85, _Porte.hierba, .22, anual: true),
  'girasol': _Datos(2.3, .75, _Porte.hierba, .16, anual: true),
  'pino': _Datos(12, 8.4, _Porte.arbol, .022),
  'castano': _Datos(14, 11, _Porte.arbol, .025),
  'margarita': _Datos(.4, .35, _Porte.hierba, .5),
  'diente-leon': _Datos(.3, .4, _Porte.hierba, .45),
  'olivo': _Datos(5, 5.6, _Porte.arbol, .03),
  'encina-joven': _Datos(1, .7, _Porte.arbol, .06),
  'lavanda': _Datos(.6, .85, _Porte.arbusto, .12),
  'jara': _Datos(1.6, 1.5, _Porte.arbusto, .07),
  'adelfa': _Datos(3.5, 3.2, _Porte.arbusto, .05),
  'ortiga': _Datos(.8, .5, _Porte.hierba, .35),
  'platanera': _Datos(4.6, 4.2, _Porte.hierba, .05, rebrota: true),
  'bonsai': _Datos(.45, .5, _Porte.arbol, .02),
  'boj': _Datos(1.1, 1.1, _Porte.arbusto, .015),
};

_Datos _de(String id) =>
    _datos[id] ?? const _Datos(1, 1, _Porte.hierba, .3, anual: false);

/// Altura real de la planta, en metros.
double alturaPorte(String id) => _de(id).alto;

/// Texto de la altura con la coma o el punto de cada idioma.
String textoAlturaPorte(String id, {bool ingles = false}) {
  final a = alturaPorte(id);
  final t = a >= 10 ? a.toStringAsFixed(0) : a.toStringAsFixed(a < 1 ? 2 : 1);
  final limpio = t.contains('.')
      ? t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : t;
  return '${ingles ? limpio : limpio.replaceAll('.', ',')} m';
}

/// Qué primer plano se mira.
enum DetallePorte { tallo, corte, base }

// ---------------------------------------------------------------------------
// Utilidades de dibujo
// ---------------------------------------------------------------------------

Paint _relleno(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint _linea(Color c, double g) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = g
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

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
  if (pts.length < 3) return pts;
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

Path _suave(List<Offset> pts) {
  final s = _muestrear(pts);
  final p = Path()..moveTo(s.first.dx, s.first.dy);
  for (final q in s.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p;
}

/// Cinta que sigue la curva y se estrecha de [g0] a [g1] píxeles.
Path _cinta(List<Offset> pts, double g0, double g1) {
  final s = _muestrear(pts);
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i < s.length; i++) {
    final a = s[math.max(0, i - 1)];
    final b = s[math.min(s.length - 1, i + 1)];
    var d = b - a;
    final l = d.distance;
    d = l == 0 ? const Offset(0, -1) : d / l;
    final n = Offset(-d.dy, d.dx);
    final t = s.length == 1 ? 0.0 : i / (s.length - 1);
    final g = math.max(.6, g0 + (g1 - g0) * t) / 2;
    izq.add(s[i] + n * g);
    der.add(s[i] - n * g);
  }
  final p = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in izq.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  for (final q in der.reversed) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

void _tallo(
  Canvas c,
  List<Offset> pts,
  double g0,
  double g1,
  Color color, {
  Color? borde,
}) {
  final p = _cinta(pts, g0, g1);
  c.drawPath(p, _relleno(color));
  c.drawPath(
    p,
    _linea(
      borde ?? Color.lerp(color, Colors.black, .35)!,
      math.min(1.1, g0 * .25 + .3),
    ),
  );
}

/// Hoja en forma de huso que nace en [base] y apunta según [angulo].
void _hoja(
  Canvas c,
  Offset base,
  double angulo,
  double largo,
  double ancho,
  Color color, {
  Color? nervio,
  double asimetria = 0,
}) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(angulo);
  final p = Path()
    ..moveTo(0, 0)
    ..cubicTo(
      largo * .25,
      -ancho * (1 + asimetria),
      largo * .7,
      -ancho * .9,
      largo,
      0,
    )
    ..cubicTo(
      largo * .7,
      ancho * .9,
      largo * .25,
      ancho * (1 - asimetria),
      0,
      0,
    )
    ..close();
  c.drawPath(p, _relleno(color));
  c.drawPath(
    p,
    _linea(Color.lerp(color, Colors.black, .35)!, math.max(.5, ancho * .12)),
  );
  if (nervio != null && largo > 6) {
    c.drawLine(
      Offset.zero,
      Offset(largo * .85, 0),
      _linea(nervio, math.max(.4, ancho * .1)),
    );
  }
  c.restore();
}

/// Copa de árbol: bolas de hojas con contorno, sombra y brillo.
void _copa(
  Canvas c,
  List<(Offset, double)> bolas,
  Color base,
  Color luz,
  Color sombra, {
  int semilla = 1,
}) {
  final contorno = Color.lerp(sombra, Colors.black, .45)!;
  for (final (o, r) in bolas) {
    c.drawCircle(o, r + math.max(1.0, r * .08), _relleno(contorno));
  }
  for (final (o, r) in bolas) {
    c.drawCircle(o, r, _relleno(sombra));
  }
  for (final (o, r) in bolas) {
    c.drawCircle(o + Offset(-r * .1, -r * .14), r * .84, _relleno(base));
  }
  for (final (o, r) in bolas) {
    c.drawCircle(
      o + Offset(-r * .3, -r * .36),
      r * .42,
      _relleno(luz.withValues(alpha: .85)),
    );
  }
  // Hojitas sueltas para que no parezcan bolas lisas.
  final rnd = math.Random(semilla);
  final hojita = _relleno(luz);
  final hojitaOscura = _relleno(sombra);
  for (final (o, r) in bolas) {
    if (r < 4) continue;
    for (var i = 0; i < 5; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = r * (.35 + rnd.nextDouble() * .5);
      final q = o + Offset(math.cos(a) * d, math.sin(a) * d);
      final t = math.max(.9, r * .1);
      c.drawOval(
        Rect.fromCenter(center: q, width: t * 1.8, height: t),
        i.isEven ? hojita : hojitaOscura,
      );
    }
  }
}

/// Bolas repartidas por una elipse, con más en el borde para que la copa
/// tenga silueta de hojas.
List<(Offset, double)> _bolasElipse(
  Offset centro,
  double rx,
  double ry,
  int n,
  int semilla, {
  double rMin = .26,
  double rMax = .4,
}) {
  final rnd = math.Random(semilla);
  final lado = math.min(rx, ry);
  final out = <(Offset, double)>[];
  final borde = (n * .55).round();
  for (var i = 0; i < borde; i++) {
    final a = (i / borde) * math.pi * 2 + rnd.nextDouble() * .3;
    final r = lado * (rMin + rnd.nextDouble() * (rMax - rMin));
    out.add((
      centro + Offset(math.cos(a) * (rx - r * .7), math.sin(a) * (ry - r * .7)),
      r,
    ));
  }
  for (var i = borde; i < n; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final d = math.sqrt(rnd.nextDouble()) * .55;
    final r = lado * (rMin + .06 + rnd.nextDouble() * (rMax - rMin));
    out.add((centro + Offset(math.cos(a) * rx * d, math.sin(a) * ry * d), r));
  }
  // Las de arriba se pintan al final para que la luz quede encima.
  out.sort((a, b) => b.$1.dy.compareTo(a.$1.dy));
  return out;
}

void _texto(
  Canvas c,
  String t,
  Offset centro,
  double tam, {
  Color color = const Color(0xFF0F172A),
  Color? fondo,
  Color? bordeFondo,
  TextStyle? estilo,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: t,
      style: (estilo ?? const TextStyle()).copyWith(
        color: color,
        fontSize: tam,
        fontWeight: FontWeight.w900,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final r = Rect.fromCenter(
    center: centro,
    width: tp.width + (fondo == null ? 0 : tam * .9),
    height: tp.height + (fondo == null ? 0 : tam * .55),
  );
  if (fondo != null) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
    c.drawRRect(rr, _relleno(fondo));
    if (bordeFondo != null) c.drawRRect(rr, _linea(bordeFondo, 1));
  }
  tp.paint(c, centro - Offset(tp.width / 2, tp.height / 2));
}

// ---------------------------------------------------------------------------
// La escena: cielo, suelo, regla, el niño y la planta
// ---------------------------------------------------------------------------

/// Pasa medidas de la planta (metros, con y hacia arriba) a píxeles y dobla
/// la planta con el viento: cuanto más arriba, más se mueve.
class _Medida {
  _Medida(this.base, this.ppm, this.alto, this.doblez);

  final Offset base;
  final double ppm;
  final double alto;
  final double doblez;

  Offset p(double x, double y) {
    final t = alto <= 0 ? 0.0 : (y / alto).clamp(0.0, 1.4);
    final dx = doblez * alto * t * t;
    final caida = doblez * doblez * alto * t * t * .3;
    return base + Offset((x + dx) * ppm, -(y - caida) * ppm);
  }

  double r(double metros) => metros * ppm;
}

class PintorPortePlanta extends CustomPainter {
  const PintorPortePlanta({
    required this.id,
    this.viento = 0,
    this.fase = 0,
    this.anioDespues = false,
    this.retrato = false,
    this.etiquetaNino = 'Tú',
    this.etiquetaAltura,
    this.estilo,
  });

  final String id;

  /// De 0 (quieto) a 1 (viento fuerte).
  final double viento;

  /// Momento de la ráfaga, de 0 a 1, para mover las líneas de aire.
  final double fase;

  /// Enseña la planta un año después.
  final bool anioDespues;

  /// Solo la planta, sin cielo, regla ni niño (para las miniaturas).
  final bool retrato;
  final String etiquetaNino;
  final String? etiquetaAltura;

  /// Letra de la app para los números de la regla y las etiquetas.
  final TextStyle? estilo;

  @override
  void paint(Canvas canvas, Size size) {
    if (retrato) {
      _retrato(canvas, size);
      return;
    }
    final d = _de(id);
    final w = size.width;
    final h = size.height;
    final suelo = h - math.max(16.0, h * .09);

    // Cielo, sol, colinas y suelo.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFF0FDF4)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      Offset(w - 26, 24),
      13,
      _relleno(const Color(0xFFFDE68A)),
    );
    canvas.drawCircle(Offset(w - 26, 24), 9, _relleno(const Color(0xFFFBBF24)));
    _nube(canvas, Offset(w * .55, 22), 10);
    _nube(canvas, Offset(w * .3, 40), 7);
    final colinas = Path()
      ..moveTo(0, suelo - h * .12)
      ..quadraticBezierTo(w * .25, suelo - h * .24, w * .5, suelo - h * .1)
      ..quadraticBezierTo(w * .75, suelo - h * .02, w, suelo - h * .16)
      ..lineTo(w, suelo)
      ..lineTo(0, suelo)
      ..close();
    canvas.drawPath(
      colinas,
      _relleno(const Color(0xFFD9F99D).withValues(alpha: .8)),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, suelo, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA16207), Color(0xFF78350F)],
        ).createShader(Rect.fromLTRB(0, suelo, w, h)),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, suelo - 2, w, suelo + 3),
      _relleno(const Color(0xFF65A30D)),
    );
    final piedra = _relleno(const Color(0xFFD6D3D1).withValues(alpha: .6));
    for (var i = 0; i < 9; i++) {
      final x = (i * 53.0 + 17) % w;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, suelo + 6 + (i % 3) * 3),
          width: 4 + (i % 2) * 2,
          height: 2.4,
        ),
        piedra,
      );
    }

    // Escala: cabe la planta, el niño y un poco de cielo.
    const regla = 30.0;
    final arriba = 18.0;
    final altoVisto = math.max(d.alto * 1.08, 1.6);
    final ppmAlto = (suelo - arriba) / altoVisto;
    final ninoX = -d.ancho / 2 - math.max(.55, d.ancho * .08);
    final izq = ninoX - .35;
    final der = d.ancho / 2 + .15;
    final anchoUtil = w - regla - 12;
    final ppmAncho = anchoUtil / (der - izq);
    final ppm = math.min(ppmAlto, ppmAncho);
    final xBase = regla + 6 + (anchoUtil - (der - izq) * ppm) / 2 - izq * ppm;
    final base = Offset(xBase, suelo + 1);

    _regla(canvas, suelo, arriba, ppm);

    // El niño.
    _nino(canvas, Offset(xBase + ninoX * ppm, suelo + 1), ppm, etiquetaNino);

    // Viento.
    final soplo = viento.clamp(0.0, 1.0);
    if (soplo > 0) {
      final aire = _linea(Colors.white.withValues(alpha: .9), 2.2);
      for (var i = 0; i < 4; i++) {
        final y = arriba + 18 + i * (suelo - arriba - 30) / 4;
        final x0 = ((fase + i * .27) % 1) * w * .9 - w * .1;
        final p = Path()
          ..moveTo(x0, y)
          ..cubicTo(x0 + 24, y - 6, x0 + 44, y + 6, x0 + 70, y)
          ..relativeQuadraticBezierTo(8, -2, 6, -8);
        canvas.drawPath(p, aire);
      }
    }
    final rafaga = soplo * (.75 + .25 * math.sin(fase * math.pi * 2));
    final m = _Medida(base, ppm, d.alto, d.flex * rafaga);
    _planta(canvas, m, id, anioDespues: anioDespues);

    // Línea de la altura hasta la regla (si la planta sigue en pie).
    if (anioDespues && (d.anual || d.rebrota)) return;
    final yTope = suelo - d.alto * ppm;
    final guion = _linea(const Color(0xFF0369A1).withValues(alpha: .8), 1.3);
    final xFin = base.dx - d.ancho * ppm * .1;
    for (var x = regla.toDouble(); x < xFin; x += 7) {
      canvas.drawLine(
        Offset(x, yTope),
        Offset(math.min(x + 3.5, xFin), yTope),
        guion,
      );
    }
    final etiqueta = etiquetaAltura;
    if (etiqueta != null) {
      _texto(
        canvas,
        etiqueta,
        Offset(math.max(regla + 22, base.dx), math.max(9, yTope - 11)),
        10,
        color: Colors.white,
        fondo: const Color(0xFF0369A1),
        estilo: estilo,
      );
    }
  }

  void _retrato(Canvas canvas, Size size) {
    final d = _de(id);
    final suelo = size.height * .9;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, suelo + 1),
        width: size.width * .86,
        height: size.height * .1,
      ),
      _relleno(const Color(0xFFA16207)),
    );
    final ppm = math.min(
      size.height * .84 / d.alto,
      size.width * .9 / math.max(d.ancho, .3),
    );
    _planta(
      canvas,
      _Medida(Offset(size.width / 2, suelo), ppm, d.alto, 0),
      id,
      anioDespues: false,
    );
  }

  void _nube(Canvas c, Offset o, double r) {
    final p = _relleno(Colors.white.withValues(alpha: .9));
    c.drawCircle(o, r, p);
    c.drawCircle(o + Offset(r, r * .3), r * .8, p);
    c.drawCircle(o + Offset(-r, r * .35), r * .7, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(o.dx - r * 1.6, o.dy, o.dx + r * 1.7, o.dy + r * .95),
        Radius.circular(r * .5),
      ),
      p,
    );
  }

  void _regla(Canvas c, double suelo, double arriba, double ppm) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTRB(4, arriba - 6, 26, suelo + 2),
      const Radius.circular(6),
    );
    c.drawRRect(r, _relleno(const Color(0xFFFFFBEB)));
    c.drawRRect(r, _linea(const Color(0xFFB45309), 1.2));
    final total = (suelo - arriba) / ppm;
    final paso = total <= 2.2
        ? .5
        : total <= 7
        ? 1.0
        : total <= 14
        ? 2.0
        : 5.0;
    final marca = _linea(const Color(0xFF92400E), 1);
    for (var v = 0.0; v <= total + .001; v += paso) {
      final y = suelo - v * ppm;
      final entero = (v - v.roundToDouble()).abs() < .01;
      c.drawLine(Offset(4, y), Offset(entero ? 13 : 9, y), marca);
      if (entero && v > 0) {
        _texto(
          c,
          v.toStringAsFixed(0),
          Offset(19.5, y),
          8.5,
          color: const Color(0xFF78350F),
          estilo: estilo,
        );
      }
    }
    _texto(
      c,
      'm',
      Offset(15, arriba + 1),
      8.5,
      color: const Color(0xFF78350F),
      estilo: estilo,
    );
  }

  void _nino(Canvas c, Offset pies, double ppm, String etiqueta) {
    Offset q(double x, double y) => pies + Offset(x * ppm, -y * ppm);
    final piel = const Color(0xFFF1C27D);
    final camiseta = const Color(0xFF14B8A6);
    final pantalon = const Color(0xFF3B5B92);
    final borde = _linea(const Color(0xFF1E293B), math.max(.6, ppm * .012));
    // Piernas y zapatillas.
    for (final s in [-1.0, 1.0]) {
      final pierna = RRect.fromRectAndRadius(
        Rect.fromPoints(q(s * .015, .62), q(s * .115, .04)),
        Radius.circular(ppm * .03),
      );
      c.drawRRect(pierna, _relleno(pantalon));
      c.drawRRect(pierna, borde);
      final zapato = Rect.fromCenter(
        center: q(s * .075, .03),
        width: ppm * .15,
        height: ppm * .06,
      );
      c.drawOval(zapato, _relleno(const Color(0xFFF8FAFC)));
      c.drawOval(zapato, borde);
    }
    // Brazos.
    for (final s in [-1.0, 1.0]) {
      final brazo = _cinta(
        [q(s * .14, 1.0), q(s * .2, .8), q(s * .2, .63)],
        ppm * .08,
        ppm * .065,
      );
      c.drawPath(brazo, _relleno(piel));
      c.drawPath(brazo, borde);
      final manga = _cinta(
        [q(s * .14, 1.0), q(s * .19, .86)],
        ppm * .1,
        ppm * .09,
      );
      c.drawPath(manga, _relleno(camiseta));
      c.drawPath(manga, borde);
    }
    // Tronco.
    final tronco = RRect.fromRectAndCorners(
      Rect.fromPoints(q(-.15, 1.04), q(.15, .58)),
      topLeft: Radius.circular(ppm * .08),
      topRight: Radius.circular(ppm * .08),
      bottomLeft: Radius.circular(ppm * .02),
      bottomRight: Radius.circular(ppm * .02),
    );
    c.drawRRect(tronco, _relleno(camiseta));
    c.drawRRect(tronco, borde);
    // Cabeza y pelo.
    final cabeza = q(0, 1.18);
    final rc = ppm * .115;
    c.drawCircle(cabeza, rc, _relleno(piel));
    c.drawCircle(cabeza, rc, borde);
    final pelo = Path()
      ..addArc(
        Rect.fromCircle(center: cabeza, radius: rc * 1.04),
        math.pi * 1.02,
        math.pi * .96,
      )
      ..close();
    c.drawPath(pelo, _relleno(const Color(0xFF4A3426)));
    if (rc > 5) {
      final ojo = _relleno(const Color(0xFF1E293B));
      c.drawCircle(cabeza + Offset(-rc * .35, rc * .12), rc * .1, ojo);
      c.drawCircle(cabeza + Offset(rc * .35, rc * .12), rc * .1, ojo);
      c.drawArc(
        Rect.fromCircle(center: cabeza + Offset(0, rc * .3), radius: rc * .3),
        .3,
        math.pi - .6,
        false,
        _linea(const Color(0xFF9A3412), math.max(.6, rc * .08)),
      );
    }
    _texto(
      c,
      etiqueta,
      q(0, 1.3) - const Offset(0, 9),
      9.5,
      fondo: Colors.white,
      bordeFondo: const Color(0xFF0F766E),
      color: const Color(0xFF0F766E),
      estilo: estilo,
    );
  }

  @override
  bool shouldRepaint(covariant PintorPortePlanta old) =>
      old.id != id ||
      old.viento != viento ||
      old.fase != fase ||
      old.anioDespues != anioDespues ||
      old.retrato != retrato ||
      old.etiquetaNino != etiquetaNino ||
      old.etiquetaAltura != etiquetaAltura ||
      old.estilo != estilo;
}

// ---------------------------------------------------------------------------
// Las plantas
// ---------------------------------------------------------------------------

void _planta(Canvas c, _Medida m, String id, {required bool anioDespues}) {
  final d = _de(id);
  if (anioDespues && d.anual) {
    _anual(c, m, id);
    return;
  }
  if (anioDespues && d.rebrota) {
    _plataneraRebrota(c, m);
    return;
  }
  // Sombra en el suelo.
  c.drawOval(
    Rect.fromCenter(
      center: m.base + const Offset(0, 1),
      width: m.r(d.ancho) * .95,
      height: math.max(3, m.r(d.ancho) * .1),
    ),
    _relleno(Colors.black.withValues(alpha: .16)),
  );
  switch (id) {
    case 'encina':
      _encina(c, m);
    case 'chopo':
      _chopo(c, m);
    case 'manzano':
      _manzano(c, m);
    case 'romero':
      _romero(c, m);
    case 'tomillo':
      _tomillo(c, m);
    case 'cesped':
      _cesped(c, m);
    case 'amapola':
      _amapola(c, m);
    case 'trigo':
      _trigo(c, m);
    case 'tomatera':
      _tomatera(c, m);
    case 'girasol':
      _girasol(c, m);
    case 'pino':
      _pino(c, m);
    case 'castano':
      _castano(c, m);
    case 'olivo':
      _olivo(c, m);
    case 'encina-joven':
      _encinaJoven(c, m);
    case 'bonsai':
      _bonsai(c, m);
    case 'lavanda':
      _lavanda(c, m);
    case 'jara':
      _jara(c, m);
    case 'adelfa':
      _adelfa(c, m);
    case 'boj':
      _boj(c, m);
    case 'margarita':
      _margarita(c, m);
    case 'diente-leon':
      _dienteLeon(c, m);
    case 'ortiga':
      _ortiga(c, m);
    case 'platanera':
      _platanera(c, m);
    default:
      _cesped(c, m);
  }
}

void _grietas(
  Canvas c,
  _Medida m,
  double x0,
  double y0,
  double y1,
  double ancho,
  Color color,
  int semilla,
) {
  final rnd = math.Random(semilla);
  final g = _linea(color, math.max(.5, m.r(ancho) * .06));
  final n = (m.r(y1 - y0) / 5).clamp(2, 14).round();
  for (var i = 0; i < n; i++) {
    final x = x0 + (rnd.nextDouble() - .5) * ancho * .7;
    final y = y0 + rnd.nextDouble() * (y1 - y0);
    final l = (y1 - y0) * (.08 + rnd.nextDouble() * .1);
    c.drawLine(m.p(x, y), m.p(x + (rnd.nextDouble() - .5) * .05, y + l), g);
  }
}

void _encina(Canvas c, _Medida m) {
  const corteza = Color(0xFF5B4636);
  _tallo(
    c,
    [m.p(-.05, 0), m.p(.05, 1.6), m.p(.1, 3.2)],
    m.r(.95),
    m.r(.6),
    corteza,
  );
  // Pie ancho donde el tronco entra en el suelo.
  _tallo(
    c,
    [m.p(-.75, 0), m.p(-.3, .25), m.p(0, .9)],
    m.r(.35),
    m.r(.2),
    corteza,
  );
  _tallo(c, [m.p(.7, 0), m.p(.3, .3), m.p(0, .9)], m.r(.32), m.r(.2), corteza);
  _grietas(c, m, 0, .2, 3, .8, const Color(0xFF3B2A1F), 3);
  for (final (x, y) in [
    (-3.2, 6.4),
    (3.4, 6.6),
    (.3, 7.2),
    (-1.4, 7.4),
    (1.8, 7.3),
  ]) {
    _tallo(
      c,
      [m.p(.1, 3), m.p(x * .5, 3 + (y - 3) * .55), m.p(x, y)],
      m.r(.38),
      m.r(.1),
      corteza,
    );
  }
  final bolas = _bolasElipse(m.p(0, 6.7), m.r(4.5), m.r(2.9), 24, 11);
  _copa(
    c,
    bolas,
    const Color(0xFF3F6B21),
    const Color(0xFF6B9A3A),
    const Color(0xFF2B4A17),
    semilla: 4,
  );
  // Bellotas.
  final rnd = math.Random(8);
  for (var i = 0; i < 9; i++) {
    final x = (rnd.nextDouble() - .5) * 7.2;
    final y = 4.6 + rnd.nextDouble() * 1.2;
    final o = m.p(x, y);
    final t = math.max(1.6, m.r(.07));
    c.drawOval(
      Rect.fromCenter(
        center: o + Offset(0, t * .6),
        width: t * 1.3,
        height: t * 1.9,
      ),
      _relleno(const Color(0xFF7C4A1E)),
    );
    c.drawOval(
      Rect.fromCenter(center: o, width: t * 1.6, height: t),
      _relleno(const Color(0xFF57534E)),
    );
  }
}

void _chopo(Canvas c, _Medida m) {
  const corteza = Color(0xFFD6D3C4);
  _tallo(
    c,
    [m.p(0, 0), m.p(.05, 6), m.p(0, 13), m.p(.02, 17.2)],
    m.r(.75),
    m.r(.12),
    corteza,
    borde: const Color(0xFF78716C),
  );
  // Marcas oscuras de la corteza clara.
  final marca = _relleno(const Color(0xFF44403C));
  for (var i = 0; i < 7; i++) {
    final y = .5 + i * .45;
    final o = m.p(i.isEven ? -.12 : .14, y);
    final t = math.max(1.0, m.r(.12));
    c.drawPath(
      Path()
        ..moveTo(o.dx - t, o.dy)
        ..lineTo(o.dx, o.dy - t * .55)
        ..lineTo(o.dx + t, o.dy)
        ..lineTo(o.dx, o.dy + t * .55)
        ..close(),
      marca,
    );
  }
  // Ramas que suben pegadas al tronco.
  for (var i = 0; i < 6; i++) {
    final y = 3.0 + i * 2.2;
    final s = i.isEven ? -1 : 1;
    _tallo(
      c,
      [m.p(0, y), m.p(s * .9, y + 1.4), m.p(s * 1.2, y + 2.6)],
      m.r(.16),
      m.r(.05),
      corteza,
      borde: const Color(0xFF78716C),
    );
  }
  final bolas = <(Offset, double)>[];
  final rnd = math.Random(21);
  for (var i = 0; i < 26; i++) {
    final t = i / 25;
    final y = 3 + t * 14.6;
    final ancho = 2.05 * math.sin(math.pi * (.12 + t * .82));
    final x = (rnd.nextDouble() - .5) * ancho * 1.3;
    bolas.add((m.p(x, y), m.r(.55 + ancho * .32)));
  }
  bolas.sort((a, b) => b.$1.dy.compareTo(a.$1.dy));
  _copa(
    c,
    bolas,
    const Color(0xFF65A30D),
    const Color(0xFFA3E635),
    const Color(0xFF3F6212),
    semilla: 9,
  );
}

void _manzano(Canvas c, _Medida m) {
  const corteza = Color(0xFF6B4F3A);
  _tallo(
    c,
    [m.p(0, 0), m.p(.12, .7), m.p(-.05, 1.5)],
    m.r(.4),
    m.r(.28),
    corteza,
  );
  _grietas(c, m, 0, .1, 1.4, .35, const Color(0xFF44301F), 5);
  for (final (x, y) in [
    (-1.9, 3.0),
    (2.0, 3.2),
    (0.0, 3.9),
    (-.8, 3.6),
    (1.0, 3.7),
  ]) {
    _tallo(
      c,
      [m.p(-.05, 1.4), m.p(x * .45, 1.4 + (y - 1.4) * .5), m.p(x, y)],
      m.r(.18),
      m.r(.05),
      corteza,
    );
  }
  final bolas = _bolasElipse(m.p(0, 3.25), m.r(2.55), m.r(1.6), 22, 17);
  _copa(
    c,
    bolas,
    const Color(0xFF4D9A2A),
    const Color(0xFF86C75A),
    const Color(0xFF2F6B17),
    semilla: 12,
  );
  final rnd = math.Random(14);
  for (var i = 0; i < 14; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final dd = math.sqrt(rnd.nextDouble()) * .85;
    final o = m.p(math.cos(a) * 2.3 * dd, 3.15 + math.sin(a) * 1.35 * dd);
    final r = math.max(2.0, m.r(.13));
    c.drawCircle(o, r + .8, _relleno(const Color(0xFF7F1D1D)));
    c.drawCircle(o, r, _relleno(const Color(0xFFDC2626)));
    c.drawCircle(
      o + Offset(-r * .35, -r * .35),
      r * .32,
      _relleno(Colors.white.withValues(alpha: .6)),
    );
  }
}

/// Tallos leñosos que salen juntos del suelo, con hojas en aguja.
void _mata(
  Canvas c,
  _Medida m, {
  required int tallos,
  required double alto,
  required double abre,
  required Color hoja,
  required Color hojaClara,
  required Color flor,
  required double largoHoja,
  required int semilla,
}) {
  const madera = Color(0xFF7C5A3C);
  final rnd = math.Random(semilla);
  final puntas = <List<Offset>>[];
  for (var i = 0; i < tallos; i++) {
    final t = tallos == 1 ? .5 : i / (tallos - 1);
    final ang = (t - .5) * abre + (rnd.nextDouble() - .5) * .15;
    final l =
        alto * (.75 + rnd.nextDouble() * .25) * (1 - (t - .5).abs() * .35);
    final x0 = (t - .5) * alto * .08;
    final pts = [
      m.p(x0, 0),
      m.p(x0 + math.sin(ang) * l * .35, math.cos(ang) * l * .35),
      m.p(x0 + math.sin(ang * 1.1) * l * .7, math.cos(ang) * l * .7),
      m.p(x0 + math.sin(ang * 1.15) * l, math.cos(ang * 1.1) * l),
    ];
    puntas.add(pts);
    _tallo(
      c,
      pts,
      math.max(1.6, m.r(alto * .028)),
      math.max(.8, m.r(alto * .006)),
      madera,
    );
  }
  // Hojas en aguja por la mitad de arriba de cada tallo.
  for (final pts in puntas) {
    final s = _muestrear(pts, pasos: 6);
    for (var k = s.length ~/ 3; k < s.length - 1; k++) {
      final a = s[k];
      final b = s[k + 1];
      final dir = math.atan2(b.dy - a.dy, b.dx - a.dx);
      final l = math.max(2.5, m.r(largoHoja));
      for (final lado in [-1, 1]) {
        _hoja(
          c,
          a,
          dir + lado * .75,
          l,
          math.max(.7, l * .18),
          (k + lado).isEven ? hoja : hojaClara,
        );
      }
    }
    final tip = s.last;
    final r = math.max(1.4, m.r(largoHoja * .35));
    for (var j = 0; j < 3; j++) {
      c.drawCircle(
        tip +
            Offset(
              (rnd.nextDouble() - .5) * r * 3,
              (rnd.nextDouble() - .5) * r * 3,
            ),
        r,
        _relleno(flor),
      );
    }
  }
}

void _romero(Canvas c, _Medida m) => _mata(
  c,
  m,
  tallos: 11,
  alto: 1.2,
  abre: 1.5,
  hoja: const Color(0xFF3F6212),
  hojaClara: const Color(0xFF7C9A5E),
  flor: const Color(0xFFA5B4FC),
  largoHoja: .055,
  semilla: 31,
);

void _tomillo(Canvas c, _Medida m) => _mata(
  c,
  m,
  tallos: 15,
  alto: .35,
  abre: 2.2,
  hoja: const Color(0xFF6B7F4E),
  hojaClara: const Color(0xFF9CAF84),
  flor: const Color(0xFFF5D0FE),
  largoHoja: .018,
  semilla: 37,
);

void _cesped(Canvas c, _Medida m) {
  final rnd = math.Random(41);
  const verdes = [
    Color(0xFF4D7C0F),
    Color(0xFF65A30D),
    Color(0xFF84CC16),
    Color(0xFF3F6212),
  ];
  for (var i = 0; i < 70; i++) {
    final x = (rnd.nextDouble() - .5) * 1.1;
    final h = .07 + rnd.nextDouble() * .06;
    final lado = (rnd.nextDouble() - .5) * .05;
    _tallo(
      c,
      [m.p(x, 0), m.p(x + lado * .4, h * .5), m.p(x + lado, h)],
      math.max(1.5, m.r(.006)),
      .6,
      verdes[i % verdes.length],
    );
  }
}

/// Pelillos a lo largo de un tallo.
void _pelos(Canvas c, List<Offset> pts, double largo, Color color) {
  final s = _muestrear(pts, pasos: 5);
  final p = _linea(color, .6);
  for (var i = 1; i < s.length - 1; i++) {
    final d = s[i + 1] - s[i - 1];
    final l = d.distance;
    if (l == 0) continue;
    final n = Offset(-d.dy, d.dx) / l;
    final lado = i.isEven ? 1.0 : -1.0;
    c.drawLine(s[i], s[i] + n * largo * lado + d / l * largo * .5, p);
  }
}

void _amapola(Canvas c, _Medida m) {
  const verde = Color(0xFF65A30D);
  // Roseta de hojas recortadas pegada al suelo.
  for (final (a, l) in [(-2.6, .16), (-2.0, .14), (-1.1, .14), (-.5, .16)]) {
    final base = m.p(0, .01);
    final largo = m.r(l);
    for (var k = 0; k < 4; k++) {
      final o =
          base +
          Offset(math.cos(a) * largo * (k / 4), math.sin(a) * largo * (k / 4));
      _hoja(
        c,
        o,
        a + (k.isEven ? .5 : -.5),
        largo * .35,
        largo * .08,
        const Color(0xFF4D7C0F),
      );
    }
    _hoja(
      c,
      base,
      a,
      largo,
      largo * .1,
      const Color(0xFF4D7C0F),
      nervio: const Color(0xFFA3E635),
    );
  }
  for (final (x, h, cae) in [
    (-.08, .48, false),
    (.05, .55, false),
    (.12, .36, true),
  ]) {
    final pts = cae
        ? [m.p(0, 0), m.p(x * .6, h * .6), m.p(x, h), m.p(x + .05, h - .06)]
        : [m.p(0, 0), m.p(x * .5, h * .5), m.p(x, h)];
    _tallo(c, pts, math.max(1.4, m.r(.008)), math.max(1, m.r(.005)), verde);
    _pelos(c, pts, math.max(1.2, m.r(.008)), const Color(0xFFD9F99D));
    final tope = pts.last;
    if (cae) {
      // Capullo colgando.
      c.drawOval(
        Rect.fromCenter(
          center: tope + Offset(0, m.r(.015)),
          width: m.r(.03),
          height: m.r(.045),
        ),
        _relleno(const Color(0xFF4D7C0F)),
      );
      continue;
    }
    final r = math.max(3.5, m.r(.04));
    for (var k = 0; k < 4; k++) {
      final a = k * math.pi / 2 + .4;
      final o =
          tope + Offset(math.cos(a) * r * .55, math.sin(a) * r * .4 - r * .35);
      c.drawCircle(o, r * .8, _relleno(const Color(0xFF991B1B)));
      c.drawCircle(
        o,
        r * .72,
        _relleno(k.isEven ? const Color(0xFFDC2626) : const Color(0xFFEF4444)),
      );
    }
    c.drawCircle(
      tope - Offset(0, r * .35),
      r * .3,
      _relleno(const Color(0xFF111827)),
    );
    c.drawCircle(
      tope - Offset(0, r * .4),
      r * .12,
      _relleno(const Color(0xFF65A30D)),
    );
  }
}

void _espiga(
  Canvas c,
  Offset base,
  double dir,
  double largo,
  Color grano,
  Color barba,
) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(dir);
  final g = math.max(1.2, largo * .09);
  for (var k = 0; k < 7; k++) {
    final x = largo * (k / 7);
    for (final lado in [-1.0, 1.0]) {
      final o = Offset(x + g * .5, lado * g * .55);
      c.drawOval(
        Rect.fromCenter(center: o, width: g * 1.8, height: g * 1.1),
        _relleno(grano),
      );
      c.drawOval(
        Rect.fromCenter(center: o, width: g * 1.8, height: g * 1.1),
        _linea(Color.lerp(grano, Colors.black, .35)!, .5),
      );
      c.drawLine(o, o + Offset(g * 3.2, lado * g * 1.1), _linea(barba, .55));
    }
  }
  c.restore();
}

void _trigo(Canvas c, _Medida m, {bool seco = false}) {
  final tallo = seco ? const Color(0xFFC8A15A) : const Color(0xFF9DB33A);
  final hoja = seco ? const Color(0xFFB08D57) : const Color(0xFF65A30D);
  final grano = seco ? const Color(0xFFB7791F) : const Color(0xFFD9A93B);
  final rnd = math.Random(53);
  for (var i = 0; i < 7; i++) {
    final t = i / 6;
    final x = (t - .5) * .22;
    final h = .9 * (.86 + rnd.nextDouble() * .14);
    final pts = [m.p(x * .3, 0), m.p(x * .7, h * .5), m.p(x, h * .82)];
    _tallo(c, pts, math.max(1.5, m.r(.008)), math.max(1.1, m.r(.006)), tallo);
    // Nudos del tallo.
    for (final f in [.25, .5]) {
      final o = m.p(x * .3 + (x - x * .3) * f, h * .82 * f);
      c.drawLine(
        o - const Offset(2, 0),
        o + const Offset(2, 0),
        _linea(Color.lerp(tallo, Colors.black, .3)!, 1),
      );
    }
    // Hoja larga que cae.
    final ob = m.p(x * .5, h * .3);
    _hoja(
      c,
      ob,
      -math.pi / 2 + (t - .5) * 2.2,
      m.r(.25),
      math.max(1, m.r(.012)),
      hoja,
    );
    final a = pts.last;
    final dir = math.atan2((a - pts[1]).dy, (a - pts[1]).dx);
    _espiga(c, a, dir, m.r(.1), grano, const Color(0xFFE7C27A));
  }
}

void _tomatera(Canvas c, _Medida m) {
  const verde = Color(0xFF4D7C0F);
  const hoja = Color(0xFF3F8A1A);
  final principal = [m.p(0, 0), m.p(.04, .4), m.p(-.03, .8), m.p(.02, 1.08)];
  _tallo(
    c,
    principal,
    math.max(2.5, m.r(.03)),
    math.max(1.2, m.r(.012)),
    verde,
  );
  _pelos(c, principal, math.max(1, m.r(.008)), const Color(0xFFBEF264));
  final ramas = [
    (.25, -1.0, .3),
    (.42, 1.0, .32),
    (.6, -1.0, .28),
    (.76, 1.0, .25),
    (.92, -1.0, .18),
  ];
  for (final (y, s, l) in ramas) {
    final o = [m.p(0, y), m.p(s * l * .5, y + .08), m.p(s * l, y + .02)];
    _tallo(c, o, math.max(1.4, m.r(.012)), math.max(.8, m.r(.006)), verde);
    // Hoja compuesta: hojuelas a los dos lados.
    final pts = _muestrear(o, pasos: 4);
    for (var k = 2; k < pts.length; k += 2) {
      final dir = math.atan2(
        pts[k].dy - pts[k - 1].dy,
        pts[k].dx - pts[k - 1].dx,
      );
      final l2 = math.max(3.0, m.r(.06));
      _hoja(
        c,
        pts[k],
        dir - 1.0,
        l2,
        l2 * .32,
        hoja,
        nervio: const Color(0xFF86EFAC),
      );
      _hoja(
        c,
        pts[k],
        dir + 1.0,
        l2,
        l2 * .32,
        hoja,
        nervio: const Color(0xFF86EFAC),
      );
    }
    _hoja(
      c,
      pts.last,
      math.atan2(
        pts.last.dy - pts[pts.length - 2].dy,
        pts.last.dx - pts[pts.length - 2].dx,
      ),
      math.max(3, m.r(.07)),
      math.max(1, m.r(.022)),
      hoja,
      nervio: const Color(0xFF86EFAC),
    );
  }
  // Tomates y flores.
  for (final (x, y, maduro) in [
    (-.12, .48, true),
    (-.05, .42, true),
    (.15, .66, false),
    (.2, .6, true),
    (-.14, .86, false),
  ]) {
    final o = m.p(x, y);
    final r = math.max(2.6, m.r(.045));
    c.drawCircle(o, r + .8, _relleno(const Color(0xFF7F1D1D)));
    c.drawCircle(
      o,
      r,
      _relleno(maduro ? const Color(0xFFEF4444) : const Color(0xFF84CC16)),
    );
    c.drawCircle(
      o + Offset(-r * .35, -r * .35),
      r * .3,
      _relleno(Colors.white.withValues(alpha: .55)),
    );
    for (var k = 0; k < 5; k++) {
      final a = -math.pi / 2 + k * math.pi * 2 / 5;
      c.drawLine(
        o - Offset(0, r * .85),
        o -
            Offset(0, r * .85) +
            Offset(math.cos(a), math.sin(a) * .5) * r * .55,
        _linea(const Color(0xFF166534), math.max(.8, r * .18)),
      );
    }
  }
  for (final (x, y) in [(.05, 1.0), (-.2, .7)]) {
    final o = m.p(x, y);
    final r = math.max(2.0, m.r(.02));
    for (var k = 0; k < 5; k++) {
      final a = k * math.pi * 2 / 5;
      _hoja(c, o, a, r * 1.4, r * .35, const Color(0xFFFACC15));
    }
  }
}

void _girasol(Canvas c, _Medida m) {
  const verde = Color(0xFF65A30D);
  final tallo = [m.p(0, 0), m.p(.03, .8), m.p(-.02, 1.6), m.p(.06, 2.12)];
  _tallo(c, tallo, math.max(3.0, m.r(.05)), math.max(2.0, m.r(.032)), verde);
  _pelos(c, tallo, math.max(1.2, m.r(.012)), const Color(0xFFECFCCB));
  // Hojas grandes en forma de corazón, alternas.
  for (final (y, s, l) in [
    (.35, -1.0, .3),
    (.62, 1.0, .32),
    (.92, -1.0, .3),
    (1.22, 1.0, .28),
    (1.5, -1.0, .24),
    (1.78, 1.0, .2),
  ]) {
    final o = m.p(0, y);
    final fin = m.p(s * l, y - .06);
    c.drawLine(
      o,
      Offset.lerp(o, fin, .35)!,
      _linea(verde, math.max(1.2, m.r(.012))),
    );
    final dir = math.atan2(fin.dy - o.dy, fin.dx - o.dx);
    final largo = m.r(l * .75);
    _hoja(
      c,
      Offset.lerp(o, fin, .3)!,
      dir + s * .15,
      largo,
      largo * .42,
      const Color(0xFF4D7C0F),
      nervio: const Color(0xFFA3E635),
      asimetria: .15,
    );
  }
  // Cabezuela mirando al sol.
  final centro = m.p(.12, 2.2);
  final r = math.max(5.0, m.r(.15));
  for (var k = 0; k < 22; k++) {
    final a = k * math.pi * 2 / 22;
    _hoja(
      c,
      centro + Offset(math.cos(a), math.sin(a)) * r * .8,
      a,
      r * .75,
      r * .17,
      k.isEven ? const Color(0xFFFACC15) : const Color(0xFFF59E0B),
    );
  }
  c.drawCircle(centro, r, _relleno(const Color(0xFF78350F)));
  final pipa = _relleno(const Color(0xFF451A03));
  for (var k = 0; k < 60; k++) {
    final a = k * 2.39996;
    final d = r * .92 * math.sqrt(k / 60);
    c.drawCircle(
      centro + Offset(math.cos(a), math.sin(a)) * d,
      math.max(.5, r * .045),
      pipa,
    );
  }
}

/// La planta anual un año después: se ha secado y deja semillas y plantitas.
void _anual(Canvas c, _Medida m, String id) {
  const seco = Color(0xFFB08D57);
  final d = _de(id);
  if (id == 'trigo') {
    // Rastrojo: tallos cortados y secos.
    final rnd = math.Random(5);
    for (var i = 0; i < 9; i++) {
      final x = (i / 8 - .5) * .3;
      final h = .08 + rnd.nextDouble() * .05;
      _tallo(
        c,
        [m.p(x, 0), m.p(x + .01, h)],
        math.max(1.4, m.r(.008)),
        math.max(1.2, m.r(.007)),
        seco,
      );
    }
  } else {
    // Tallo seco doblado hasta el suelo.
    final h = d.alto;
    final pts = [
      m.p(0, 0),
      m.p(.02, h * .5),
      m.p(h * .1, h * .68),
      m.p(h * .22, h * .5),
    ];
    _tallo(
      c,
      pts,
      math.max(1.6, m.r(d.alto * .02)),
      math.max(1, m.r(d.alto * .01)),
      seco,
    );
    final punta = pts.last;
    final r = math.max(2.5, m.r(id == 'girasol' ? .12 : .025));
    c.drawCircle(punta, r, _relleno(const Color(0xFF57534E)));
    c.drawCircle(punta, r, _linea(const Color(0xFF292524), .8));
  }
  // Semillas caídas.
  final rnd = math.Random(61);
  final s = _relleno(const Color(0xFF44403C));
  for (var i = 0; i < 16; i++) {
    final x = (rnd.nextDouble() - .5) * d.ancho * 1.4;
    final o = m.p(x, 0) + Offset(0, 2 + rnd.nextDouble() * 4);
    c.drawOval(Rect.fromCenter(center: o, width: 2.6, height: 1.6), s);
  }
  // Plantitas nuevas que nacen de esas semillas.
  for (final x in [-d.ancho * .45, d.ancho * .1, d.ancho * .55]) {
    final o = m.p(x, 0);
    final h = math.max(7.0, m.r(.05));
    c.drawLine(o, o - Offset(0, h), _linea(const Color(0xFF65A30D), 1.4));
    _hoja(
      c,
      o - Offset(0, h),
      -math.pi * .85,
      h * .7,
      h * .22,
      const Color(0xFF84CC16),
    );
    _hoja(
      c,
      o - Offset(0, h),
      -math.pi * .15,
      h * .7,
      h * .22,
      const Color(0xFF84CC16),
    );
  }
}

// ---------------------------------------------------------------------------
// Primeros planos: lupa del tallo, corte y base
// ---------------------------------------------------------------------------

class PintorDetallePorte extends CustomPainter {
  const PintorDetallePorte({required this.id, required this.detalle});

  final String id;
  final DetallePorte detalle;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado / 100);
    switch (detalle) {
      case DetallePorte.tallo:
        _lupaTallo(canvas, id);
      case DetallePorte.corte:
        _corte(canvas, id);
      case DetallePorte.base:
        _base(canvas, id);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorDetallePorte old) =>
      old.id != id || old.detalle != detalle;
}

void _fondoClaro(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE0F2FE), Color(0xFFF0FDF4)],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
  );
}

void _lupaTallo(Canvas c, String id) {
  final d = _de(id);
  switch (id) {
    case 'encina':
      // Corteza gruesa partida en placas.
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFF3B2A1F)),
      );
      final rnd = math.Random(2);
      for (var fila = 0; fila < 8; fila++) {
        var x = -6.0 + rnd.nextDouble() * 6;
        while (x < 100) {
          final w = 9 + rnd.nextDouble() * 9;
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              x,
              fila * 13 - 4 + rnd.nextDouble() * 3,
              w,
              11 + rnd.nextDouble() * 3,
            ),
            const Radius.circular(3),
          );
          c.drawRRect(
            r,
            _relleno(
              fila.isEven ? const Color(0xFF6B5544) : const Color(0xFF5E4A3B),
            ),
          );
          c.drawLine(
            r.outerRect.topLeft + const Offset(2, 2),
            r.outerRect.topRight + const Offset(-2, 2),
            _linea(const Color(0xFF8A7360), 1),
          );
          x += w + 2.5;
        }
      }
    case 'chopo':
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFFE7E5E4)),
      );
      for (var i = 0; i < 5; i++) {
        c.drawLine(
          Offset(10 + i * 18.0, 0),
          Offset(12 + i * 18.0, 100),
          _linea(const Color(0xFFD6D3D1), 3),
        );
      }
      final marca = _relleno(const Color(0xFF292524));
      for (final (x, y, t) in [
        (30.0, 30.0, 9.0),
        (68.0, 55.0, 11.0),
        (40.0, 78.0, 7.0),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(x - t, y)
            ..lineTo(x, y - t * .6)
            ..lineTo(x + t, y)
            ..lineTo(x, y + t * .6)
            ..close(),
          marca,
        );
      }
      final len = _linea(const Color(0xFF78716C), 1.6);
      for (var i = 0; i < 10; i++) {
        final y = 8.0 + i * 9.5;
        final x = (i * 37.0) % 80 + 6;
        c.drawLine(Offset(x, y), Offset(x + 7, y), len);
      }
    case 'manzano':
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFF5C4535)),
      );
      final rnd = math.Random(4);
      for (var i = 0; i < 22; i++) {
        final o = Offset(rnd.nextDouble() * 100, rnd.nextDouble() * 100);
        final p = Path()
          ..moveTo(o.dx, o.dy)
          ..relativeLineTo(8 + rnd.nextDouble() * 6, 2)
          ..relativeLineTo(-2, 7 + rnd.nextDouble() * 5)
          ..relativeLineTo(-9, -1)
          ..close();
        c.drawPath(
          p,
          _relleno(
            i.isEven ? const Color(0xFF8B6B52) : const Color(0xFFA0785A),
          ),
        );
        c.drawPath(p, _linea(const Color(0xFF3B2A1F), .8));
      }
    case 'pino':
      // Placas rojizas separadas por grietas hondas.
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFF4A2A1A)),
      );
      final rnd = math.Random(6);
      for (var fila = 0; fila < 6; fila++) {
        var x = -8.0 + rnd.nextDouble() * 8;
        while (x < 100) {
          final w = 14 + rnd.nextDouble() * 14;
          final placa = Path()
            ..moveTo(x, fila * 17.0 + 2)
            ..lineTo(x + w, fila * 17.0 + rnd.nextDouble() * 3)
            ..lineTo(x + w - 2, fila * 17.0 + 15)
            ..lineTo(x + 2, fila * 17.0 + 16)
            ..close();
          c.drawPath(
            placa,
            _relleno(
              fila.isEven ? const Color(0xFFB5703F) : const Color(0xFFA35F33),
            ),
          );
          c.drawPath(placa, _linea(const Color(0xFFD4935C), .8));
          x += w + 3;
        }
      }
    case 'castano':
      // Surcos largos que suben girando.
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFF6B5444)),
      );
      for (var i = -2; i < 9; i++) {
        final x = i * 14.0;
        c.drawPath(
          _suave([Offset(x, 104), Offset(x + 14, 50), Offset(x + 30, -4)]),
          _linea(const Color(0xFF3B2A1F), 4),
        );
        c.drawPath(
          _suave([Offset(x + 6, 104), Offset(x + 20, 50), Offset(x + 36, -4)]),
          _linea(const Color(0xFF8A7060), 2),
        );
      }
    case 'olivo':
      // Corteza gris, retorcida, con nudos.
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        _relleno(const Color(0xFF8E867A)),
      );
      for (var i = 0; i < 7; i++) {
        final x = 6.0 + i * 15;
        c.drawPath(
          _suave([
            Offset(x, 104),
            Offset(x + 8, 70),
            Offset(x - 6, 36),
            Offset(x + 6, -4),
          ]),
          _linea(const Color(0xFF5C564C), 2.4),
        );
      }
      for (final (x, y) in [(30.0, 40.0), (70.0, 68.0)]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 16, height: 11),
          _relleno(const Color(0xFF5C564C)),
        );
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 8, height: 5),
          _relleno(const Color(0xFF3B362F)),
        );
      }
    case 'encina-joven':
      // Un árbol joven: la corteza aún es fina y lisa, pero ya es madera.
      _fondoClaro(c);
      c.drawRect(
        const Rect.fromLTWH(30, 0, 40, 100),
        _relleno(const Color(0xFF7A6656)),
      );
      c.drawRect(
        const Rect.fromLTWH(34, 0, 7, 100),
        _relleno(Colors.white.withValues(alpha: .18)),
      );
      c.drawLine(
        const Offset(30, 0),
        const Offset(30, 100),
        _linea(const Color(0xFF3B2A1F), 1.2),
      );
      c.drawLine(
        const Offset(70, 0),
        const Offset(70, 100),
        _linea(const Color(0xFF3B2A1F), 1.2),
      );
      final grieta = _linea(const Color(0xFF55463A), 1);
      for (final (x, y) in [(40.0, 18.0), (56.0, 44.0), (44.0, 72.0)]) {
        c.drawLine(Offset(x, y), Offset(x + 1, y + 12), grieta);
      }
      _hoja(
        c,
        const Offset(70, 30),
        -math.pi * .2,
        22,
        8,
        const Color(0xFF3F6B21),
        nervio: const Color(0xFF9CC48A),
      );
    default:
      _fondoClaro(c);
      if (d.porte == _Porte.arbusto) {
        // Ramitas de madera finas, con la corteza en tiras.
        final m = _Medida(const Offset(50, 104), 100, 1, 0);
        for (final (x0, x1, g) in [
          (-.3, -.12, 9.0),
          (-.05, .08, 11.0),
          (.22, .4, 8.0),
        ]) {
          final pts = [m.p(x0, 0), m.p((x0 + x1) / 2 + .04, .55), m.p(x1, 1.1)];
          _tallo(c, pts, g, g * .8, const Color(0xFF7C5A3C));
          final s = _muestrear(pts, pasos: 6);
          for (var k = 1; k < s.length - 1; k += 2) {
            c.drawLine(
              s[k] - Offset(g * .3, 0),
              s[k + 1] - Offset(g * .2, 0),
              _linea(const Color(0xFF4A3426), .9),
            );
          }
          final (hoja, largo, ancho) = switch (id) {
            'tomillo' => (const Color(0xFF6B7F4E), 6.0, 2.2),
            'lavanda' => (const Color(0xFF8FA182), 13.0, 1.8),
            'jara' => (const Color(0xFF2F5A27), 18.0, 3.6),
            'adelfa' => (const Color(0xFF2F6B2A), 22.0, 3.2),
            'boj' => (const Color(0xFF2F6B2A), 6.0, 3.4),
            _ => (const Color(0xFF3F6212), 14.0, 2.4),
          };
          for (var k = 2; k < s.length - 1; k += 3) {
            _hoja(c, s[k], -math.pi * .25, largo, ancho, hoja);
            _hoja(c, s[k], -math.pi * .75, largo, ancho, hoja);
            if (id == 'jara') {
              // Resina pegajosa que brilla.
              c.drawCircle(
                s[k] + const Offset(6, -6),
                1.3,
                _relleno(Colors.white.withValues(alpha: .8)),
              );
            }
          }
        }
      } else {
        _talloVerde(c, id);
      }
  }
}

void _talloVerde(Canvas c, String id) {
  switch (id) {
    case 'cesped':
      for (var i = 0; i < 5; i++) {
        final x = 12.0 + i * 19;
        final p = _cinta(
          [Offset(x, 104), Offset(x + 4, 50), Offset(x + 10, -4)],
          13,
          9,
        );
        c.drawPath(
          p,
          _relleno(
            i.isEven ? const Color(0xFF65A30D) : const Color(0xFF4D7C0F),
          ),
        );
        for (var k = -2; k <= 2; k++) {
          c.drawPath(
            _suave([
              Offset(x + k * 2, 102),
              Offset(x + 4 + k * 2, 50),
              Offset(x + 10 + k * 1.6, -2),
            ]),
            _linea(const Color(0xFFA3E635).withValues(alpha: .6), .6),
          );
        }
      }
    case 'trigo':
      final g = const Color(0xFFB5B33A);
      c.drawRect(const Rect.fromLTWH(36, 0, 28, 100), _relleno(g));
      c.drawRect(
        const Rect.fromLTWH(40, 0, 6, 100),
        _relleno(Colors.white.withValues(alpha: .35)),
      );
      // Nudo.
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(33, 44, 34, 9),
          const Radius.circular(4),
        ),
        _relleno(const Color(0xFF8A8A2A)),
      );
      // Vaina de la hoja.
      _hoja(
        c,
        const Offset(62, 50),
        -math.pi * .32,
        52,
        7,
        const Color(0xFF65A30D),
        nervio: const Color(0xFFA3E635),
      );
    case 'diente-leon':
      // Tallo hueco y liso; al romperlo sale una gota de leche blanca.
      c.drawRect(
        const Rect.fromLTWH(38, 0, 24, 100),
        _relleno(const Color(0xFFA3B85A)),
      );
      c.drawRect(
        const Rect.fromLTWH(42, 0, 5, 100),
        _relleno(Colors.white.withValues(alpha: .35)),
      );
      c.drawRect(
        const Rect.fromLTWH(38, 0, 24, 100),
        _linea(const Color(0xFF5C6B2A), 1),
      );
      c.drawOval(
        Rect.fromCenter(center: const Offset(50, 6), width: 24, height: 9),
        _relleno(const Color(0xFF5C6B2A)),
      );
      c.drawOval(
        Rect.fromCenter(center: const Offset(50, 6), width: 16, height: 5),
        _relleno(const Color(0xFF2F3A14)),
      );
      c.drawCircle(const Offset(63, 14), 3.2, _relleno(Colors.white));
      c.drawCircle(
        const Offset(63, 14),
        3.2,
        _linea(const Color(0xFFCBD5E1), .6),
      );
    case 'ortiga':
      // Tallo cuadrado con pelos largos que pican.
      c.drawRect(
        const Rect.fromLTWH(36, 0, 28, 100),
        _relleno(const Color(0xFF4D7C0F)),
      );
      c.drawRect(
        const Rect.fromLTWH(46, 0, 8, 100),
        _relleno(const Color(0xFF65A30D)),
      );
      c.drawLine(
        const Offset(46, 0),
        const Offset(46, 100),
        _linea(const Color(0xFF365314), 1),
      );
      c.drawLine(
        const Offset(54, 0),
        const Offset(54, 100),
        _linea(const Color(0xFF365314), 1),
      );
      final pelo = _linea(const Color(0xFFF7FEE7), 1.1);
      for (var i = 0; i < 18; i++) {
        final y = 3.0 + i * 5.5;
        final izq = i.isEven;
        final x = izq ? 36.0 : 64.0;
        final fin = Offset(x + (izq ? -11 : 11), y - 5);
        c.drawLine(Offset(x, y), fin, pelo);
        c.drawCircle(fin, 1.1, _relleno(const Color(0xFFF7FEE7)));
      }
      _hoja(
        c,
        const Offset(64, 54),
        -math.pi * .15,
        30,
        11,
        const Color(0xFF3F7A1E),
        nervio: const Color(0xFF9CC48A),
      );
    default:
      final grueso = id == 'girasol'
          ? 34.0
          : (id == 'tomatera' ? 24.0 : (id == 'margarita' ? 10.0 : 14.0));
      final verde = id == 'amapola'
          ? const Color(0xFF65A30D)
          : const Color(0xFF4D7C0F);
      final x0 = 50 - grueso / 2;
      c.drawRect(Rect.fromLTWH(x0, 0, grueso, 100), _relleno(verde));
      c.drawRect(
        Rect.fromLTWH(x0 + grueso * .18, 0, grueso * .18, 100),
        _relleno(Colors.white.withValues(alpha: .3)),
      );
      c.drawLine(
        Offset(x0, 0),
        Offset(x0, 100),
        _linea(const Color(0xFF365314), 1),
      );
      c.drawLine(
        Offset(x0 + grueso, 0),
        Offset(x0 + grueso, 100),
        _linea(const Color(0xFF365314), 1),
      );
      // Pelillos.
      final pelo = _linea(const Color(0xFFF7FEE7), id == 'girasol' ? 1.3 : .9);
      for (var i = 0; i < 26; i++) {
        final y = 2.0 + i * 3.8;
        final izq = i.isEven;
        final x = izq ? x0 : x0 + grueso;
        final l = id == 'tomatera' ? 5.0 : 7.0;
        c.drawLine(Offset(x, y), Offset(x + (izq ? -l : l), y - 3), pelo);
        if (id == 'tomatera') {
          c.drawCircle(
            Offset(x + (izq ? -l : l), y - 3),
            1,
            _relleno(const Color(0xFFFEF08A)),
          );
        }
      }
      if (id == 'tomatera' || id == 'girasol') {
        final dentro = _relleno(Colors.white.withValues(alpha: .5));
        for (var i = 0; i < 14; i++) {
          c.drawCircle(
            Offset(x0 + 3 + (i * 7.3) % (grueso - 6), 4 + i * 7.0),
            .9,
            dentro,
          );
        }
      }
  }
}

void _corte(Canvas c, String id) {
  final d = _de(id);
  c.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    _relleno(const Color(0xFFF5F5F4)),
  );
  const centro = Offset(50, 50);
  if (d.porte != _Porte.hierba) {
    final arbusto = d.porte == _Porte.arbusto;
    final r = arbusto ? 30.0 : 44.0;
    final anillos = switch (id) {
      'bonsai' => 30,
      'boj' => 12,
      'olivo' => 20,
      'pino' => 14,
      'castano' => 16,
      'encina-joven' => 5,
      'adelfa' => 7,
      'jara' => 5,
      'lavanda' => 4,
      'encina' => 15,
      'chopo' => 8,
      'manzano' => 10,
      'romero' => 6,
      'tomillo' => 4,
      _ => 6,
    };
    final corteza = id == 'chopo'
        ? const Color(0xFF78716C)
        : const Color(0xFF4A3426);
    c.drawCircle(centro, r, _relleno(corteza));
    final madera = r * .86;
    c.drawCircle(centro, madera, _relleno(const Color(0xFFF2D3A2)));
    // Anillos: uno por año, del centro hacia fuera.
    for (var i = 1; i <= anillos; i++) {
      final ri = madera * i / anillos;
      final p = Path();
      for (var k = 0; k <= 36; k++) {
        final a = k * math.pi * 2 / 36;
        final ond = 1 + math.sin(a * 3 + i) * .02;
        final q = centro + Offset(math.cos(a), math.sin(a)) * ri * ond;
        k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      c.drawPath(
        p..close(),
        _linea(const Color(0xFFB7793F), i == anillos ? 1.4 : 1.1),
      );
    }
    c.drawCircle(centro, 1.6, _relleno(const Color(0xFF78350F)));
    for (var k = 0; k < 6; k++) {
      final a = k * 1.1 + .4;
      c.drawLine(
        centro + Offset(math.cos(a), math.sin(a)) * madera * .3,
        centro + Offset(math.cos(a), math.sin(a)) * madera * .95,
        _linea(const Color(0xFFD9B27C), .7),
      );
    }
    c.drawCircle(centro, r, _linea(const Color(0xFF292524), 1.2));
    return;
  }
  if (id == 'platanera') {
    // Su «tronco» cortado: hojas enrolladas unas sobre otras, sin madera.
    for (var i = 0; i < 7; i++) {
      final ri = 46.0 - i * 5.8;
      final rect = Rect.fromCenter(
        center: centro + Offset(i * .8, i * .4),
        width: ri * 2,
        height: ri * 1.86,
      );
      c.drawOval(
        rect,
        _relleno(i.isEven ? const Color(0xFF8DB45A) : const Color(0xFFDCEBB8)),
      );
      c.drawOval(rect, _linea(const Color(0xFF4A6127), .9));
    }
    // Celdillas llenas de aire y agua en cada capa.
    final celda = _relleno(const Color(0xFF6E8B3D).withValues(alpha: .5));
    for (var k = 0; k < 40; k++) {
      final a = k * 2.39996;
      final dd = 40 * math.sqrt(k / 40);
      c.drawCircle(centro + Offset(math.cos(a), math.sin(a)) * dd, .9, celda);
    }
    return;
  }
  final r = id == 'girasol'
      ? 42.0
      : (id == 'tomatera' ? 34.0 : (id == 'cesped' ? 26.0 : 28.0));
  if (id == 'cesped') {
    // La brizna cortada: una hoja plana doblada en V.
    final p = Path()
      ..moveTo(14, 40)
      ..quadraticBezierTo(50, 72, 86, 40)
      ..lineTo(82, 36)
      ..quadraticBezierTo(50, 62, 18, 36)
      ..close();
    c.drawPath(p, _relleno(const Color(0xFF65A30D)));
    c.drawPath(p, _linea(const Color(0xFF365314), 1));
    for (var k = 0; k < 7; k++) {
      final t = k / 6;
      final x = 20 + t * 60;
      final y = 40 + math.sin(t * math.pi) * 22;
      c.drawCircle(Offset(x, y), 1.4, _relleno(const Color(0xFF365314)));
    }
    return;
  }
  final verde = id == 'trigo'
      ? const Color(0xFFB5B33A)
      : const Color(0xFF65A30D);
  c.drawCircle(centro, r, _relleno(verde));
  c.drawCircle(centro, r, _linea(const Color(0xFF365314), 1.3));
  if (id == 'trigo') {
    // Caña hueca.
    c.drawCircle(centro, r * .68, _relleno(const Color(0xFF44403C)));
    c.drawCircle(centro, r * .68, _linea(const Color(0xFF365314), 1));
  } else {
    // Médula blanda y blanca en el centro.
    c.drawCircle(centro, r * .62, _relleno(const Color(0xFFF7FEE7)));
    final esponja = _relleno(const Color(0xFFE2E8C8));
    for (var k = 0; k < 22; k++) {
      final a = k * 2.39996;
      final dd = r * .55 * math.sqrt(k / 22);
      c.drawCircle(
        centro + Offset(math.cos(a), math.sin(a)) * dd,
        r * .06,
        esponja,
      );
    }
  }
  // Haces por donde sube la savia, en corro.
  final n = id == 'girasol' ? 16 : 10;
  for (var k = 0; k < n; k++) {
    final a = k * math.pi * 2 / n;
    final o = centro + Offset(math.cos(a), math.sin(a)) * r * .78;
    c.drawOval(
      Rect.fromCenter(center: o, width: r * .13, height: r * .13),
      _relleno(const Color(0xFF365314)),
    );
  }
}

void _base(Canvas c, String id) {
  final d = _de(id);
  _fondoClaro(c);
  // Tierra con raíces.
  c.drawRect(
    const Rect.fromLTWH(0, 62, 100, 38),
    _relleno(const Color(0xFF92400E)),
  );
  c.drawRect(
    const Rect.fromLTWH(0, 60, 100, 4),
    _relleno(const Color(0xFF65A30D)),
  );
  final raiz = _linea(const Color(0xFFE7C9A0), 1.4);
  final m = _Medida(const Offset(50, 62), 100, 1, 0);
  switch (d.porte) {
    case _Porte.arbol:
      final corteza = switch (id) {
        'chopo' => const Color(0xFFD6D3C4),
        'manzano' => const Color(0xFF6B4F3A),
        'olivo' => const Color(0xFF8E867A),
        'pino' => const Color(0xFF8B5A3C),
        'encina-joven' => const Color(0xFF7A6656),
        'bonsai' => const Color(0xFF6B5444),
        _ => const Color(0xFF5B4636),
      };
      if (id == 'encina-joven' || id == 'bonsai') {
        if (id == 'bonsai') {
          // El borde de la maceta.
          c.drawRect(
            const Rect.fromLTWH(0, 66, 100, 34),
            _relleno(const Color(0xFF3F5E7A)),
          );
          c.drawRect(
            const Rect.fromLTWH(0, 62, 100, 5),
            _relleno(const Color(0xFF6B8AA6)),
          );
        }
        // Un tronco solo: fino en la encina joven, grueso y retorcido en
        // el bonsái.
        final g = id == 'bonsai' ? 26.0 : 12.0;
        _tallo(
          c,
          [
            const Offset(50, 64),
            Offset(id == 'bonsai' ? 60 : 51, 30),
            const Offset(48, -4),
          ],
          g,
          g * .8,
          corteza,
        );
        if (id == 'bonsai') {
          for (final s in [-1.0, 1.0]) {
            _tallo(
              c,
              [
                const Offset(50, 62),
                Offset(50 + s * 14, 60),
                Offset(50 + s * 30, 63),
              ],
              8,
              3,
              corteza,
            );
          }
        }
        return;
      }
      for (final s in [-1.0, 1.0]) {
        c.drawPath(
          _suave([
            const Offset(50, 64),
            Offset(50 + s * 22, 78),
            Offset(50 + s * 44, 92),
          ]),
          _linea(const Color(0xFF6B4F3A), 4),
        );
      }
      final tronco = Path()
        ..moveTo(16, 63)
        ..quadraticBezierTo(30, 58, 32, 40)
        ..lineTo(34, -2)
        ..lineTo(66, -2)
        ..lineTo(68, 40)
        ..quadraticBezierTo(70, 58, 84, 63)
        ..close();
      c.drawPath(tronco, _relleno(corteza));
      c.drawPath(tronco, _linea(const Color(0xFF292524), 1.2));
      final grieta = _linea(Color.lerp(corteza, Colors.black, .45)!, 1.2);
      for (final x in [40.0, 48.0, 57.0, 62.0]) {
        c.drawPath(
          _suave([Offset(x, 4), Offset(x + 1.5, 24), Offset(x - 1, 46)]),
          grieta,
        );
      }
    case _Porte.arbusto:
      for (var k = 0; k < 6; k++) {
        final s = (k / 5 - .5) * 2;
        c.drawPath(
          _suave([
            const Offset(50, 64),
            Offset(50 + s * 14, 80),
            Offset(50 + s * 24, 96),
          ]),
          raiz,
        );
      }
      final (n, grueso, color) = switch (id) {
        'tomillo' => (12, 4.5, const Color(0xFF7C5A3C)),
        'lavanda' => (13, 4.0, const Color(0xFF7C5A3C)),
        'jara' => (7, 6.5, const Color(0xFF5C3A28)),
        'adelfa' => (9, 7.5, const Color(0xFF8A7A66)),
        'boj' => (8, 6.0, const Color(0xFF7C5A3C)),
        _ => (9, 6.5, const Color(0xFF7C5A3C)),
      };
      for (var k = 0; k < n; k++) {
        final t = k / (n - 1) - .5;
        final pts = [
          Offset(50 + t * 10, 63),
          Offset(50 + t * 40, 40),
          Offset(50 + t * 80, -4),
        ];
        _tallo(c, pts, grueso, 3, color);
      }
      c.drawOval(
        Rect.fromCenter(center: const Offset(50, 63), width: 20, height: 6),
        _relleno(const Color(0xFF5B4030)),
      );
    case _Porte.hierba:
      for (var k = 0; k < 9; k++) {
        final s = (k / 8 - .5) * 2;
        c.drawPath(
          _suave([
            const Offset(50, 64),
            Offset(50 + s * 10, 80),
            Offset(50 + s * 16, 98),
          ]),
          _linea(const Color(0xFFF5E6C8), .9),
        );
      }
      if (id == 'girasol' || id == 'tomatera') {
        // Un solo tallo, pero verde y blando.
        final g = id == 'girasol' ? 22.0 : 15.0;
        _tallo(
          c,
          [m.p(0, 0), m.p(.01, .35), m.p(0, .66)],
          g,
          g * .9,
          const Color(0xFF65A30D),
        );
        _pelos(
          c,
          [m.p(0, 0), m.p(.01, .35), m.p(0, .66)],
          4,
          const Color(0xFFF7FEE7),
        );
        _hoja(
          c,
          m.p(0, .45),
          -math.pi * .15,
          34,
          10,
          const Color(0xFF4D7C0F),
          nervio: const Color(0xFFA3E635),
        );
      } else if (id == 'platanera') {
        // Un «tronco» gordo hecho de vainas de hojas, sin corteza.
        final tronco = Path()
          ..moveTo(22, 63)
          ..lineTo(26, -4)
          ..lineTo(74, -4)
          ..lineTo(78, 63)
          ..close();
        c.drawPath(tronco, _relleno(const Color(0xFF7E9A48)));
        for (final x in [34.0, 46.0, 58.0, 68.0]) {
          c.drawPath(
            _suave([Offset(x - 8, 63), Offset(x - 2, 30), Offset(x + 4, -4)]),
            _linea(const Color(0xFF4A6127), 1.6),
          );
        }
        c.drawOval(
          const Rect.fromLTWH(38, 30, 9, 16),
          _relleno(const Color(0xFF7A5A2E).withValues(alpha: .55)),
        );
        c.drawPath(tronco, _linea(const Color(0xFF3F5A1E), 1.2));
      } else if (id == 'ortiga') {
        for (final x in [-.14, .0, .13]) {
          final pts = [m.p(x * .4, 0), m.p(x * .7, .35), m.p(x, .7)];
          _tallo(c, pts, 5, 4, const Color(0xFF4D7C0F));
          _pelos(c, pts, 4, const Color(0xFFF7FEE7));
        }
      } else if (id == 'amapola') {
        for (final a in [-2.8, -2.3, -.85, -.35]) {
          _hoja(
            c,
            const Offset(50, 61),
            a,
            36,
            6,
            const Color(0xFF4D7C0F),
            nervio: const Color(0xFFA3E635),
          );
        }
        for (final x in [-.12, .02, .14]) {
          final pts = [m.p(0, 0), m.p(x * .5, .35), m.p(x, .7)];
          _tallo(c, pts, 4, 3.5, const Color(0xFF65A30D));
          _pelos(c, pts, 3, const Color(0xFFF7FEE7));
        }
      } else {
        // Muchos tallitos verdes y blandos (trigo, césped).
        final color = id == 'trigo'
            ? const Color(0xFF9DB33A)
            : const Color(0xFF65A30D);
        for (var k = 0; k < 11; k++) {
          final t = k / 10 - .5;
          _tallo(
            c,
            [
              Offset(50 + t * 14, 63),
              Offset(50 + t * 30, 30),
              Offset(50 + t * 46, -4),
            ],
            id == 'trigo' ? 5 : 4,
            3,
            color,
          );
        }
      }
  }
}

// ---------------------------------------------------------------------------
// Emblemas de los grupos para las tarjetas
// ---------------------------------------------------------------------------

/// Silueta genérica de un árbol, un arbusto o una hierba.
class PintorGrupoPorte extends CustomPainter {
  const PintorGrupoPorte(this.grupo, {this.color = const Color(0xFF15803D)});

  final String grupo;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado / 40);
    final madera = _relleno(const Color(0xFF8B5E34));
    final hoja = _relleno(color);
    canvas.drawLine(
      const Offset(4, 37),
      const Offset(36, 37),
      _linea(const Color(0xFF92400E), 2),
    );
    switch (grupo) {
      case 'arbol':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(17.5, 18, 5, 19),
            const Radius.circular(1.5),
          ),
          madera,
        );
        canvas.drawCircle(const Offset(20, 13), 10, hoja);
        canvas.drawCircle(const Offset(13, 17), 6.5, hoja);
        canvas.drawCircle(const Offset(27, 17), 6.5, hoja);
      case 'arbusto':
        final g = _linea(const Color(0xFF8B5E34), 1.8);
        for (final x in [8.0, 14.0, 20.0, 26.0, 32.0]) {
          canvas.drawLine(Offset(20 + (x - 20) * .3, 37), Offset(x, 26), g);
        }
        canvas.drawCircle(const Offset(12, 24), 6.5, hoja);
        canvas.drawCircle(const Offset(20, 21), 8, hoja);
        canvas.drawCircle(const Offset(28, 24), 6.5, hoja);
      default:
        final g = _linea(color, 2);
        for (final (x0, x1, y) in [
          (12.0, 9.0, 20.0),
          (17.0, 15.0, 14.0),
          (22.0, 24.0, 16.0),
          (27.0, 31.0, 22.0),
        ]) {
          canvas.drawPath(
            _suave([
              Offset(x0, 37),
              Offset((x0 + x1) / 2, (37 + y) / 2),
              Offset(x1, y),
            ]),
            g,
          );
        }
        canvas.drawCircle(
          const Offset(15, 13),
          3,
          _relleno(const Color(0xFFEF4444)),
        );
        canvas.drawCircle(
          const Offset(15, 13),
          1.2,
          _relleno(const Color(0xFF1F2937)),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorGrupoPorte old) =>
      old.grupo != grupo || old.color != color;
}
