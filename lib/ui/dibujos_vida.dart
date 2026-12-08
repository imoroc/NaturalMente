import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Así empieza una vida», hechos con código sobre
// una rejilla de 100 × 100. Cada etapa es una escena sin texto: el niño
// tiene que reconocerla por lo que se ve. Ver docs/ilustraciones-pendientes.md.

const _contorno = Color(0xFF6B3F2A);
const _piel = Color(0xFFF7CFAA);
const _pielLuz = Color(0xFFFFE4CC);
const _pielSombra = Color(0xFFE5A97F);
const _pelo = Color(0xFF7A4A24);

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _radial(
  Offset c,
  double r,
  List<Color> colores, {
  Offset luz = Offset.zero,
}) => Paint()
  ..shader = RadialGradient(
    colors: colores,
    center: Alignment(luz.dx, luz.dy),
  ).createShader(Rect.fromCircle(center: c, radius: r));

Paint _lineal(Rect zona, List<Color> colores) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colores,
  ).createShader(zona);

/// Los colores del fondo de cada etapa.
const _fondos = <String, (Color, Color)>{
  'celulas': (Color(0xFFF5F3FF), Color(0xFFDDD6FE)),
  'division': (Color(0xFFF5F3FF), Color(0xFFDDD6FE)),
  'tejidos': (Color(0xFFFFF1F2), Color(0xFFFBCFE8)),
  'embrion': (Color(0xFFFFF1F2), Color(0xFFFBCFE8)),
  'barriga': (Color(0xFFFFF7ED), Color(0xFFFED7AA)),
  'placenta': (Color(0xFFFFF1F2), Color(0xFFFECDD3)),
  'feto': (Color(0xFFFFF1F2), Color(0xFFFECDD3)),
  'nace': (Color(0xFFEFF6FF), Color(0xFFBFDBFE)),
  'cuidados': (Color(0xFFFFFBEB), Color(0xFFFDE68A)),
  'bebe': (Color(0xFFF0FDF4), Color(0xFFBBF7D0)),
  'organismo': (Color(0xFFF0F9FF), Color(0xFFBAE6FD)),
};

/// Las etapas que sabe dibujar [PintorEtapaVida].
Iterable<String> get etapasVidaDibujadas => _fondos.keys;

/// Una etapa de la vida. [t] va de 0 a 1 mientras se anima al colocarla
/// (las células se acercan, el corazón late, el bebé toma aire…); quieta,
/// vale 1.
class PintorEtapaVida extends CustomPainter {
  const PintorEtapaVida({
    required this.etapa,
    this.t = 1,
    this.conFondo = true,
  });

  final String etapa;
  final double t;
  final bool conFondo;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado / 100);
    if (conFondo) {
      final (claro, oscuro) = _fondos[etapa] ?? _fondos['celulas']!;
      canvas.drawCircle(
        const Offset(50, 50),
        49,
        _radial(const Offset(50, 50), 49, [claro, oscuro]),
      );
    }
    switch (etapa) {
      case 'celulas':
        _celulas(canvas);
      case 'division':
        _division(canvas);
      case 'tejidos':
        _embrion(canvas, organos: true);
      case 'embrion':
        _embrion(canvas, organos: false);
      case 'barriga':
        _barriga(canvas);
      case 'placenta' || 'feto':
        _utero(canvas);
      case 'nace':
        _nace(canvas);
      case 'cuidados':
        _cuidados(canvas);
      case 'bebe':
        _bebe(canvas);
      case 'organismo':
        _organismo(canvas);
    }
    canvas.restore();
  }

  // Una célula grande y otra diminuta que se acerca nadando hasta tocarla.
  void _celulas(Canvas canvas) {
    const c = Offset(58, 50);
    // La corona de células pequeñas que rodea a la grande.
    for (var i = 0; i < 20; i++) {
      final a = i * math.pi * 2 / 20;
      final p = c + Offset(math.cos(a), math.sin(a)) * 28;
      canvas.drawCircle(p, 3.4, _relleno(const Color(0xFFFEF3C7)));
      canvas.drawCircle(p, 3.4, _trazo(const Color(0xFFD9A441), .7));
    }
    canvas.drawCircle(c, 25.5, _relleno(const Color(0xFFFFFBFE)));
    canvas.drawCircle(
      c,
      23,
      _radial(c, 23, const [
        Color(0xFFFFF1F5),
        Color(0xFFFBCFE8),
        Color(0xFFF472B6),
      ], luz: const Offset(-.3, -.4)),
    );
    canvas.drawCircle(c, 25.5, _trazo(const Color(0xFFDB2777), 1));
    // Su núcleo.
    const n = Offset(54, 46);
    canvas.drawCircle(
      n,
      6.5,
      _radial(n, 6.5, const [Color(0xFFE9D5FF), Color(0xFFA855F7)]),
    );
    canvas.drawCircle(n, 6.5, _trazo(const Color(0xFF7E22CE), .8));
    canvas.drawCircle(const Offset(52, 44), 1.6, _relleno(Colors.white70));

    // La célula pequeña: cabeza y cola que ondula.
    final avance = Curves.easeOut.transform(t.clamp(0, 1));
    final cabeza = Offset.lerp(
      const Offset(8, 74),
      const Offset(30, 60),
      avance,
    )!;
    final dir = (c - cabeza) / (c - cabeza).distance;
    final normal = Offset(-dir.dy, dir.dx);
    final cola = Path()..moveTo(cabeza.dx, cabeza.dy);
    for (var i = 1; i <= 24; i++) {
      final d = i * 1.1;
      final onda = math.sin(i * .55 - t * math.pi * 6) * 2.2 * (i / 24);
      final p = cabeza - dir * (3.5 + d) + normal * onda;
      cola.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(cola, _trazo(const Color(0xFF3B82F6), 1.3));
    canvas.save();
    canvas.translate(cabeza.dx, cabeza.dy);
    canvas.rotate(math.atan2(dir.dy, dir.dx));
    final ovalo = Rect.fromCenter(center: Offset.zero, width: 8, height: 5.4);
    canvas.drawOval(
      ovalo,
      _radial(Offset.zero, 4, const [Color(0xFFDBEAFE), Color(0xFF60A5FA)]),
    );
    canvas.drawOval(ovalo, _trazo(const Color(0xFF1D4ED8), .8));
    canvas.restore();
  }

  // De una célula salen muchas: 1, 2, 4 abajo, y el racimo grande arriba.
  void _division(Canvas canvas) {
    void celula(Offset p, double r) {
      canvas.drawCircle(
        p,
        r,
        _radial(p, r, const [
          Color(0xFFFAF5FF),
          Color(0xFFE9D5FF),
          Color(0xFFC084FC),
        ], luz: const Offset(-.35, -.4)),
      );
      canvas.drawCircle(p, r, _trazo(const Color(0xFF7E22CE), .8));
      canvas.drawCircle(
        p + Offset(r * .1, r * .1),
        r * .28,
        _relleno(const Color(0xFF9333EA)),
      );
    }

    final pulso = 1 + math.sin(t * math.pi) * .06;
    const c = Offset(50, 40);
    canvas.drawCircle(c, 27, _relleno(const Color(0x33FFFFFF)));
    canvas.drawCircle(c, 27, _trazo(const Color(0xFFA78BFA), 1.2));
    for (var i = 0; i < 7; i++) {
      final a = i * math.pi * 2 / 7 - math.pi / 2;
      celula(c + Offset(math.cos(a), math.sin(a)) * 14.5 * pulso, 8.6);
    }
    celula(c, 8.6);

    // La cuenta: 1 → 2 → 4.
    final flecha = _trazo(const Color(0xFF7C3AED), 1.4);
    void chevron(double x) {
      canvas.drawLine(Offset(x, 80), Offset(x + 3, 83), flecha);
      canvas.drawLine(Offset(x + 3, 83), Offset(x, 86), flecha);
    }

    celula(const Offset(22, 83), 4.2);
    chevron(29);
    celula(const Offset(40, 83), 3.6);
    celula(const Offset(47, 83), 3.6);
    chevron(54);
    for (final p in const [
      Offset(66, 79.5),
      Offset(73, 79.5),
      Offset(66, 86.5),
      Offset(73, 86.5),
    ]) {
      celula(p, 3.2);
    }
  }

  // El embrión enroscado en su bolsa de agua. Con [organos], se ven ya los
  // primeros: el cerebro, el corazón y la columna.
  void _embrion(Canvas canvas, {required bool organos}) {
    const c = Offset(50, 50);
    canvas.drawCircle(
      c,
      40,
      _radial(c, 40, const [Color(0x66FFFFFF), Color(0x33F9A8D4)]),
    );
    canvas.drawCircle(c, 40, _trazo(const Color(0xFFF9A8D4), 1.2));

    // El cuerpo en forma de C.
    const centro = Offset(52, 54);
    const radio = 17.0;
    final arco = Path()
      ..addArc(
        Rect.fromCircle(center: centro, radius: radio),
        -math.pi * 1.05,
        math.pi * 1.55,
      );
    canvas.drawPath(arco, _trazo(_contorno, 15.5));
    canvas.drawPath(arco, _trazo(const Color(0xFFFBCFE8), 13.5));
    // La colita.
    final punta =
        centro + Offset(math.cos(math.pi * .5), math.sin(math.pi * .5)) * radio;
    canvas.drawCircle(
      punta + const Offset(6, -2),
      3.2,
      _relleno(const Color(0xFFFBCFE8)),
    );

    // Los somitas: la futura columna, en la espalda.
    for (var i = 0; i < 9; i++) {
      final a = -math.pi * .95 + i * .16;
      final p = centro + Offset(math.cos(a), math.sin(a)) * (radio + 4.2);
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 3.4, height: 2.4),
        _relleno(organos ? const Color(0xFFF59E0B) : const Color(0xFFF9A8D4)),
      );
    }
    // Los brotes de brazos y piernas.
    for (final (p, giro) in const [
      (Offset(66, 50), .6),
      (Offset(62, 66), -.3),
    ]) {
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(giro);
      final brote = Rect.fromCenter(center: Offset.zero, width: 8, height: 4.6);
      canvas.drawOval(brote, _relleno(const Color(0xFFF9A8D4)));
      canvas.drawOval(brote, _trazo(_contorno, .8));
      canvas.restore();
    }
    // La cabeza, grande.
    const cabeza = Offset(37, 34);
    canvas.drawCircle(
      cabeza,
      14,
      _radial(cabeza, 14, const [
        Color(0xFFFFE4EE),
        Color(0xFFF9A8D4),
      ], luz: const Offset(-.3, -.4)),
    );
    canvas.drawCircle(cabeza, 14, _trazo(_contorno, 1.1));
    if (organos) {
      // El cerebro que se forma.
      canvas.drawCircle(
        cabeza + const Offset(-2, -3),
        8,
        _relleno(const Color(0x993B82F6)),
      );
      for (var i = 0; i < 3; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: cabeza + Offset(-5 + i * 3.0, -4), radius: 3),
          math.pi,
          math.pi,
          false,
          _trazo(const Color(0xFF1D4ED8), .7),
        );
      }
    }
    // El ojo, oscuro y grande.
    canvas.drawCircle(
      cabeza + const Offset(5, 3),
      2.6,
      _relleno(const Color(0xFF3F1D38)),
    );
    canvas.drawCircle(
      cabeza + const Offset(4.2, 2.2),
      .8,
      _relleno(Colors.white),
    );

    // El corazón que late.
    final latido = 1 + math.sin(t * math.pi * 4).abs() * .25;
    const corazon = Offset(57, 43);
    _corazon(canvas, corazon, 3.6 * latido);
    if (t < 1) {
      for (final r in [6.5, 8.5]) {
        canvas.drawArc(
          Rect.fromCircle(center: corazon, radius: r * latido),
          -.6,
          1.2,
          false,
          _trazo(const Color(0xFFEF4444), .8),
        );
      }
    }
  }

  void _corazon(Canvas canvas, Offset c, double r) {
    final camino = Path()
      ..moveTo(c.dx, c.dy + r)
      ..cubicTo(
        c.dx - r * 1.6,
        c.dy - r * .1,
        c.dx - r * .9,
        c.dy - r * 1.4,
        c.dx,
        c.dy - r * .5,
      )
      ..cubicTo(
        c.dx + r * .9,
        c.dy - r * 1.4,
        c.dx + r * 1.6,
        c.dy - r * .1,
        c.dx,
        c.dy + r,
      )
      ..close();
    canvas.drawPath(camino, _relleno(const Color(0xFFEF4444)));
    canvas.drawPath(camino, _trazo(const Color(0xFF991B1B), .7));
  }

  // Un feto enroscado, con la cabeza abajo.
  void _feto(Canvas canvas, Offset cabeza, double k) {
    // La espalda curvada y las piernas dobladas.
    final cuerpo = Path()
      ..moveTo(cabeza.dx - 9 * k, cabeza.dy - 6 * k)
      ..cubicTo(
        cabeza.dx - 20 * k,
        cabeza.dy - 22 * k,
        cabeza.dx - 2 * k,
        cabeza.dy - 38 * k,
        cabeza.dx + 12 * k,
        cabeza.dy - 30 * k,
      )
      ..cubicTo(
        cabeza.dx + 22 * k,
        cabeza.dy - 24 * k,
        cabeza.dx + 18 * k,
        cabeza.dy - 8 * k,
        cabeza.dx + 8 * k,
        cabeza.dy - 6 * k,
      )
      ..close();
    canvas.drawPath(
      cuerpo,
      _lineal(cuerpo.getBounds(), const [_pielLuz, _piel, _pielSombra]),
    );
    canvas.drawPath(cuerpo, _trazo(_contorno, 1));
    // La pierna doblada.
    final pierna = Path()
      ..moveTo(cabeza.dx + 12 * k, cabeza.dy - 30 * k)
      ..quadraticBezierTo(
        cabeza.dx + 22 * k,
        cabeza.dy - 22 * k,
        cabeza.dx + 14 * k,
        cabeza.dy - 14 * k,
      );
    canvas.drawPath(pierna, _trazo(_contorno, 7.4 * k));
    canvas.drawPath(pierna, _trazo(_piel, 5.6 * k));
    canvas.drawCircle(cabeza + Offset(15 * k, -13 * k), 3 * k, _relleno(_piel));
    canvas.drawCircle(
      cabeza + Offset(15 * k, -13 * k),
      3 * k,
      _trazo(_contorno, .8),
    );
    // El brazo junto a la cara.
    final brazo = Path()
      ..moveTo(cabeza.dx + 2 * k, cabeza.dy - 16 * k)
      ..quadraticBezierTo(
        cabeza.dx + 10 * k,
        cabeza.dy - 6 * k,
        cabeza.dx + 6 * k,
        cabeza.dy + 1 * k,
      );
    canvas.drawPath(brazo, _trazo(_contorno, 5.4 * k));
    canvas.drawPath(brazo, _trazo(_piel, 3.8 * k));
    // La cabeza.
    canvas.drawCircle(
      cabeza,
      11 * k,
      _radial(cabeza, 11 * k, const [
        _pielLuz,
        _piel,
        _pielSombra,
      ], luz: const Offset(-.3, -.3)),
    );
    canvas.drawCircle(cabeza, 11 * k, _trazo(_contorno, 1));
    // Ojo cerrado y nariz.
    canvas.drawArc(
      Rect.fromCircle(center: cabeza + Offset(3 * k, 1 * k), radius: 2.6 * k),
      .2,
      2.6,
      false,
      _trazo(_contorno, .9),
    );
    canvas.drawCircle(
      cabeza + Offset(7.5 * k, 3.5 * k),
      1.1 * k,
      _relleno(_pielSombra),
    );
    canvas.drawCircle(
      cabeza + Offset(-3 * k, 4 * k),
      2 * k,
      _relleno(const Color(0x55F87171)),
    );
  }

  // La madre de perfil y, en su barriga, el bebé que crece.
  void _barriga(Canvas canvas) {
    // El vestido con la barriga redonda.
    final vestido = Path()
      ..moveTo(34, 34)
      ..quadraticBezierTo(46, 31, 50, 36)
      ..cubicTo(56, 40, 84, 48, 82, 66)
      ..cubicTo(81, 78, 66, 82, 56, 82)
      ..lineTo(60, 96)
      ..lineTo(26, 96)
      ..quadraticBezierTo(28, 62, 34, 34)
      ..close();
    canvas.drawPath(
      vestido,
      _lineal(vestido.getBounds(), const [
        Color(0xFFC4B5FD),
        Color(0xFF8B5CF6),
      ]),
    );
    canvas.drawPath(vestido, _trazo(_contorno, 1.1));
    // El cuello y la cabeza.
    canvas.drawRect(const Rect.fromLTWH(37, 26, 7, 9), _relleno(_piel));
    const cara = Offset(42, 18);
    canvas.drawCircle(
      cara,
      10,
      _radial(cara, 10, const [
        _pielLuz,
        _piel,
        _pielSombra,
      ], luz: const Offset(.3, -.3)),
    );
    canvas.drawCircle(cara, 10, _trazo(_contorno, 1));
    // Pelo recogido en un moño.
    canvas.drawArc(
      Rect.fromCircle(center: cara, radius: 10.4),
      math.pi * .95,
      math.pi * 1.25,
      true,
      _relleno(_pelo),
    );
    canvas.drawCircle(const Offset(31, 12), 5, _relleno(_pelo));
    canvas.drawCircle(const Offset(31, 12), 5, _trazo(_contorno, .8));
    canvas.drawCircle(const Offset(47, 17), 1.3, _relleno(_contorno));
    canvas.drawArc(
      const Rect.fromLTWH(44, 19, 6, 5),
      .2,
      1.6,
      false,
      _trazo(_contorno, .9),
    );
    // La ventana a la barriga, con el bebé dentro.
    const v = Offset(66, 64);
    canvas.drawCircle(v, 15, _relleno(const Color(0xFFFFE4E6)));
    canvas.drawCircle(
      v,
      15,
      _radial(v, 15, const [Color(0x00FFFFFF), Color(0x66FB7185)]),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: v, radius: 14.5)));
    final balanceo = math.sin(t * math.pi * 2) * 1.2;
    _feto(canvas, v + Offset(-3, 8 + balanceo), .52);
    canvas.restore();
    canvas.drawCircle(v, 15, _trazo(const Color(0xFFE11D48), 1.2));
    // La mano que acaricia la barriga.
    final brazo = Path()
      ..moveTo(40, 40)
      ..quadraticBezierTo(42, 62, 58, 78);
    canvas.drawPath(brazo, _trazo(_contorno, 7));
    canvas.drawPath(brazo, _trazo(const Color(0xFFA78BFA), 5.4));
    canvas.drawCircle(const Offset(60, 80), 4, _relleno(_piel));
    canvas.drawCircle(const Offset(60, 80), 4, _trazo(_contorno, .9));
  }

  // El útero por dentro: la placenta, el cordón y el feto en su agua.
  void _utero(Canvas canvas) {
    const c = Offset(50, 52);
    canvas.drawCircle(
      c,
      42,
      _radial(c, 42, const [Color(0xFFFDA4AF), Color(0xFFE11D48)]),
    );
    canvas.drawCircle(c, 42, _trazo(const Color(0xFF9F1239), 1.2));
    canvas.drawCircle(
      c,
      35,
      _radial(c, 35, const [
        Color(0xFFFFF7F9),
        Color(0xFFFCE7F3),
      ], luz: const Offset(-.2, -.3)),
    );
    // La placenta, pegada a la pared.
    final placenta = Path()
      ..addArc(
        Rect.fromCircle(center: c, radius: 35),
        -math.pi * .62,
        math.pi * .5,
      );
    canvas.drawPath(placenta, _trazo(const Color(0xFF9F1239), 9));
    canvas.drawPath(placenta, _trazo(const Color(0xFFBE123C), 6));
    for (var i = 0; i < 6; i++) {
      final a = -math.pi * .58 + i * .085;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * 33,
        1.2,
        _relleno(const Color(0xFFFDA4AF)),
      );
    }
    // El cordón, enroscado, de la placenta al ombligo.
    const desde = Offset(60, 22);
    const hasta = Offset(55, 52);
    final cordon = Path()..moveTo(desde.dx, desde.dy);
    for (var i = 1; i <= 20; i++) {
      final f = i / 20;
      final base = Offset.lerp(desde, hasta, f)!;
      final curva = Offset(math.sin(f * math.pi) * 10, 0);
      final onda = Offset(math.sin(f * math.pi * 7 + t * 6) * 1.6, 0);
      final p = base + curva + onda;
      cordon.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(cordon, _trazo(const Color(0xFF7C3AED), 3.4));
    canvas.drawPath(cordon, _trazo(const Color(0xFFC4B5FD), 1.8));
    final balanceo = math.sin(t * math.pi * 2) * 1.5;
    _feto(canvas, Offset(42, 72 + balanceo), .95);
  }

  // Un recién nacido envuelto en su mantita, llorando: toma aire por primera
  // vez.
  void _nace(Canvas canvas) {
    final manta = Path()
      ..moveTo(50, 28)
      ..cubicTo(76, 28, 80, 58, 70, 78)
      ..cubicTo(64, 90, 36, 90, 30, 78)
      ..cubicTo(20, 58, 24, 28, 50, 28)
      ..close();
    canvas.drawPath(
      manta,
      _lineal(manta.getBounds(), const [Color(0xFFDBEAFE), Color(0xFF93C5FD)]),
    );
    canvas.drawPath(manta, _trazo(const Color(0xFF1E40AF), 1.1));
    // Los pliegues de la manta.
    for (final p in [
      Path()
        ..moveTo(32, 56)
        ..quadraticBezierTo(50, 66, 70, 52),
      Path()
        ..moveTo(36, 72)
        ..quadraticBezierTo(52, 78, 66, 68),
    ]) {
      canvas.drawPath(p, _trazo(const Color(0xFF3B82F6), 1));
    }
    // La cara.
    const cara = Offset(50, 42);
    canvas.drawCircle(
      cara,
      13,
      _radial(cara, 13, const [
        _pielLuz,
        _piel,
        _pielSombra,
      ], luz: const Offset(-.2, -.3)),
    );
    canvas.drawCircle(cara, 13, _trazo(_contorno, 1));
    // Un rizo de pelo.
    canvas.drawArc(
      Rect.fromCircle(center: cara + const Offset(0, -12), radius: 3),
      math.pi * .2,
      math.pi * 1.5,
      false,
      _trazo(_pelo, 1.4),
    );
    // Ojos apretados y boca abierta: el primer llanto.
    for (final x in [-5.0, 5.0]) {
      canvas.drawLine(
        cara + Offset(x - 2.4, -2),
        cara + Offset(x + 2.4, -1),
        _trazo(_contorno, 1.1),
      );
    }
    final grito = .8 + math.sin(t * math.pi) * .4;
    canvas.drawOval(
      Rect.fromCenter(
        center: cara + const Offset(0, 6),
        width: 6 * grito,
        height: 5 * grito,
      ),
      _relleno(const Color(0xFF9F1239)),
    );
    for (final x in [-8.0, 8.0]) {
      canvas.drawCircle(
        cara + Offset(x, 3),
        2.2,
        _relleno(const Color(0x66F87171)),
      );
    }
    // El aire que entra por primera vez.
    final aire = _trazo(const Color(0xFF0EA5E9), 1.4);
    final entra = (1 - t) * 5;
    for (var i = 0; i < 3; i++) {
      final y = 32.0 + i * 8;
      final x = 14.0 + entra;
      final onda = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 4, y - 3, x + 8, y)
        ..quadraticBezierTo(x + 12, y + 3, x + 16, y);
      canvas.drawPath(onda, aire);
    }
    // Su pulserita.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(62, 62, 9, 4),
        const Radius.circular(2),
      ),
      _relleno(Colors.white),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(62, 62, 9, 4),
        const Radius.circular(2),
      ),
      _trazo(const Color(0xFF94A3B8), .7),
    );
  }

  // El bebé dormido en unos brazos, con su biberón y mucho cariño.
  void _cuidados(Canvas canvas) {
    // El bebé en su manta.
    final manta = Rect.fromCenter(
      center: const Offset(46, 56),
      width: 50,
      height: 28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(manta, const Radius.circular(14)),
      _lineal(manta, const [Color(0xFFFEF3C7), Color(0xFFFCD34D)]),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(manta, const Radius.circular(14)),
      _trazo(const Color(0xFFB45309), 1),
    );
    const cara = Offset(30, 52);
    canvas.drawCircle(
      cara,
      10,
      _radial(cara, 10, const [_pielLuz, _piel, _pielSombra]),
    );
    canvas.drawCircle(cara, 10, _trazo(_contorno, 1));
    for (final x in [-3.5, 3.5]) {
      canvas.drawArc(
        Rect.fromCircle(center: cara + Offset(x, -1), radius: 2),
        .3,
        2.5,
        false,
        _trazo(_contorno, .9),
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: cara + const Offset(0, 3), radius: 2.6),
      .4,
      2.3,
      false,
      _trazo(_contorno, .9),
    );
    // Los brazos que lo sujetan.
    for (final (desde, hasta) in const [
      (Offset(10, 76), Offset(64, 70)),
      (Offset(18, 84), Offset(70, 64)),
    ]) {
      final brazo = Path()
        ..moveTo(desde.dx, desde.dy)
        ..quadraticBezierTo(42, desde.dy + 2, hasta.dx, hasta.dy);
      canvas.drawPath(brazo, _trazo(_contorno, 9));
      canvas.drawPath(brazo, _trazo(_piel, 7.4));
    }
    // El biberón.
    canvas.save();
    canvas.translate(78, 40);
    canvas.rotate(-.5);
    final bote = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-6, -10, 12, 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(bote, _relleno(const Color(0xCCFFFFFF)));
    canvas.save();
    canvas.clipRRect(bote);
    final leche = (1 - t * .3) * 16;
    canvas.drawRect(
      Rect.fromLTWH(-6, 14 - leche, 12, leche),
      _relleno(Colors.white),
    );
    canvas.restore();
    canvas.drawRRect(bote, _trazo(const Color(0xFF64748B), 1));
    canvas.drawRect(
      const Rect.fromLTWH(-7, -13, 14, 4),
      _relleno(const Color(0xFF38BDF8)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-3.5, -20, 7, 8),
      _relleno(const Color(0xFFFCD34D)),
    );
    canvas.restore();
    // El cariño.
    final sube = math.sin(t * math.pi) * 3;
    _corazon(canvas, Offset(52, 26 - sube), 5);
    _corazon(canvas, Offset(64, 20 - sube), 3);
  }

  // Un bebé que da sus primeros pasos, con un diente que ya asoma.
  void _bebe(Canvas canvas) {
    canvas.drawLine(
      const Offset(10, 90),
      const Offset(90, 90),
      _trazo(const Color(0xFF86EFAC), 2),
    );
    // Las huellas de los pasos que ya ha dado.
    for (final (x, y) in const [(14.0, 86.0), (24.0, 88.0)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 2.6),
        _relleno(const Color(0x8816A34A)),
      );
    }
    final paso = math.sin(t * math.pi * 2) * 3;
    // Las piernas, una delante.
    for (final (cadera, pie) in [
      (const Offset(48, 66), Offset(42 - paso, 87)),
      (const Offset(55, 66), Offset(61 + paso, 87)),
    ]) {
      canvas.drawLine(cadera, pie, _trazo(_contorno, 7.4));
      canvas.drawLine(cadera, pie, _trazo(_piel, 5.8));
      canvas.drawOval(
        Rect.fromCenter(
          center: pie + const Offset(1.5, 1),
          width: 8,
          height: 4.4,
        ),
        _relleno(const Color(0xFFEF4444)),
      );
    }
    // El pañal y la camiseta.
    final panal = RRect.fromRectAndRadius(
      const Rect.fromLTWH(41, 58, 21, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(panal, _relleno(Colors.white));
    canvas.drawRRect(panal, _trazo(_contorno, 1));
    final camiseta = RRect.fromRectAndRadius(
      const Rect.fromLTWH(40, 41, 23, 20),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      camiseta,
      _lineal(camiseta.outerRect, const [Color(0xFF86EFAC), Color(0xFF22C55E)]),
    );
    canvas.drawRRect(camiseta, _trazo(_contorno, 1));
    // Los brazos arriba, para no caerse.
    for (final (hombro, mano) in const [
      (Offset(42, 45), Offset(30, 34)),
      (Offset(61, 45), Offset(73, 34)),
    ]) {
      canvas.drawLine(hombro, mano, _trazo(_contorno, 6.4));
      canvas.drawLine(hombro, mano, _trazo(_piel, 4.8));
      canvas.drawCircle(mano, 3, _relleno(_piel));
      canvas.drawCircle(mano, 3, _trazo(_contorno, .8));
    }
    // La cabeza, grande.
    const cara = Offset(51.5, 28);
    canvas.drawCircle(
      cara,
      13,
      _radial(cara, 13, const [
        _pielLuz,
        _piel,
        _pielSombra,
      ], luz: const Offset(-.2, -.3)),
    );
    canvas.drawCircle(cara, 13, _trazo(_contorno, 1));
    canvas.drawArc(
      Rect.fromCircle(center: cara + const Offset(0, -12), radius: 3.4),
      math.pi * .2,
      math.pi * 1.5,
      false,
      _trazo(_pelo, 1.6),
    );
    for (final x in [-4.5, 4.5]) {
      canvas.drawCircle(cara + Offset(x, -1), 1.6, _relleno(_contorno));
    }
    // Sonrisa con un diente.
    final boca = Path()
      ..moveTo(cara.dx - 5, cara.dy + 4)
      ..quadraticBezierTo(cara.dx, cara.dy + 10, cara.dx + 5, cara.dy + 4)
      ..close();
    canvas.drawPath(boca, _relleno(const Color(0xFF9F1239)));
    canvas.drawRect(
      Rect.fromLTWH(cara.dx - 1.4, cara.dy + 4, 2.8, 2.4),
      _relleno(Colors.white),
    );
    for (final x in [-8.5, 8.5]) {
      canvas.drawCircle(
        cara + Offset(x, 3),
        2.2,
        _relleno(const Color(0x66F87171)),
      );
    }
  }

  // Tres personas de pie, cada una más alta: niña, adolescente y adulto.
  void _organismo(Canvas canvas) {
    canvas.drawLine(
      const Offset(8, 90),
      const Offset(92, 90),
      _trazo(const Color(0xFF7DD3FC), 2),
    );
    void persona(double x, double alto, Color ropa, {bool coleta = false}) {
      final k = alto / 60;
      final cabezaR = 6.5 * k + 1.5;
      final suelo = 90.0;
      final cadera = suelo - 24 * k;
      final hombro = cadera - 20 * k;
      final cabeza = Offset(x, hombro - cabezaR - 1);
      // Piernas.
      for (final dx in [-3.2 * k, 3.2 * k]) {
        canvas.drawLine(
          Offset(x + dx, cadera),
          Offset(x + dx * 1.2, suelo - 1),
          _trazo(_contorno, 5 * k + 1),
        );
        canvas.drawLine(
          Offset(x + dx, cadera),
          Offset(x + dx * 1.2, suelo - 1),
          _trazo(const Color(0xFF334155), 5 * k - .4),
        );
      }
      // Brazos.
      for (final dx in [-7.6 * k, 7.6 * k]) {
        canvas.drawLine(
          Offset(x + dx * .8, hombro + 2),
          Offset(x + dx * 1.15, cadera + 2 * k),
          _trazo(_contorno, 3.8 * k + 1),
        );
        canvas.drawLine(
          Offset(x + dx * .8, hombro + 2),
          Offset(x + dx * 1.15, cadera + 2 * k),
          _trazo(_piel, 3.8 * k - .4),
        );
      }
      // Cuerpo.
      final cuerpo = RRect.fromRectAndRadius(
        Rect.fromLTRB(x - 7 * k, hombro, x + 7 * k, cadera + 2 * k),
        Radius.circular(4 * k),
      );
      canvas.drawRRect(cuerpo, _relleno(ropa));
      canvas.drawRRect(cuerpo, _trazo(_contorno, 1));
      // Cabeza y pelo.
      canvas.drawCircle(
        cabeza,
        cabezaR,
        _radial(cabeza, cabezaR, const [_pielLuz, _piel, _pielSombra]),
      );
      canvas.drawCircle(cabeza, cabezaR, _trazo(_contorno, 1));
      canvas.drawArc(
        Rect.fromCircle(center: cabeza, radius: cabezaR + .3),
        math.pi,
        math.pi,
        true,
        _relleno(_pelo),
      );
      if (coleta) {
        canvas.drawCircle(
          cabeza + Offset(cabezaR + 1.5, -1),
          2.4,
          _relleno(_pelo),
        );
      }
      canvas.drawArc(
        Rect.fromCircle(
          center: cabeza + Offset(0, cabezaR * .2),
          radius: cabezaR * .45,
        ),
        .4,
        2.3,
        false,
        _trazo(_contorno, .8),
      );
    }

    final crece = .9 + t * .1;
    persona(22, 34 * crece, const Color(0xFFFBBF24), coleta: true);
    persona(50, 50 * crece, const Color(0xFF34D399));
    persona(78, 62 * crece, const Color(0xFF60A5FA));
    // La flecha del tiempo.
    final flecha = _trazo(const Color(0xFF0284C7), 1.6);
    canvas.drawLine(const Offset(14, 96), const Offset(86, 96), flecha);
    canvas.drawLine(const Offset(86, 96), const Offset(82, 93.5), flecha);
    canvas.drawLine(const Offset(86, 96), const Offset(82, 98.5), flecha);
  }

  @override
  bool shouldRepaint(PintorEtapaVida old) =>
      old.etapa != etapa || old.t != t || old.conFondo != conFondo;
}

/// Una etapa de la vida en un cuadrado de [tamano] de lado.
class DibujoEtapaVida extends StatelessWidget {
  const DibujoEtapaVida({
    required this.etapa,
    this.tamano = 64,
    this.t = 1,
    super.key,
  });

  final String etapa;
  final double tamano;
  final double t;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: CustomPaint(
      painter: PintorEtapaVida(etapa: etapa, t: t),
    ),
  );
}
