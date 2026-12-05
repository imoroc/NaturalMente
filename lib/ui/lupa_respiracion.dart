import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos con código de «¿Cómo respira?»: lo que enseña la lupa de cada
// animal, el dibujo de cada caja y la ballena y la tortuga marina. Son
// provisionales hasta que llegue el arte (docs/ilustraciones-pendientes.md).
//
// Todo se pinta en un lienzo de 100 × 100.

Paint _r(Color c) => Paint()..color = c;

Paint _t(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _escalar(Canvas canvas, Size size) {
  final s = math.min(size.width, size.height) / 100;
  canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
  canvas.scale(s);
}

void _degradado(Canvas canvas, Rect r, Color a, Color b) {
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [a, b],
      ).createShader(r),
  );
}

/// Una flecha curva o recta de [a] a [b], con su punta.
void _flecha(
  Canvas canvas,
  Offset a,
  Offset b,
  Color color, {
  double grosor = 2.2,
  Offset? curva,
}) {
  final camino = Path()..moveTo(a.dx, a.dy);
  if (curva == null) {
    camino.lineTo(b.dx, b.dy);
  } else {
    camino.quadraticBezierTo(curva.dx, curva.dy, b.dx, b.dy);
  }
  canvas.drawPath(camino, _t(color, grosor));
  final desde = curva ?? a;
  final d = (b - desde) / (b - desde).distance;
  final n = Offset(-d.dy, d.dx);
  final p = grosor * 1.8;
  canvas.drawPath(
    Path()
      ..moveTo(b.dx + d.dx * p, b.dy + d.dy * p)
      ..lineTo(b.dx - d.dx * p + n.dx * p, b.dy - d.dy * p + n.dy * p)
      ..lineTo(b.dx - d.dx * p - n.dx * p, b.dy - d.dy * p - n.dy * p)
      ..close(),
    _r(color),
  );
}

void _agua(Canvas canvas, double desde) {
  _degradado(
    canvas,
    Rect.fromLTRB(0, desde, 100, 100),
    const Color(0xFF7DD3FC),
    const Color(0xFF0369A1),
  );
  final ola = Path()..moveTo(0, desde);
  for (var x = 0.0; x <= 100; x += 10) {
    ola.quadraticBezierTo(x + 5, desde - 2.4, x + 10, desde);
  }
  canvas.drawPath(ola, _t(const Color(0xFFE0F2FE), 1.6));
}

void _fondoAgua(Canvas canvas) {
  _degradado(
    canvas,
    const Rect.fromLTRB(0, 0, 100, 100),
    const Color(0xFFBAE6FD),
    const Color(0xFF0EA5E9),
  );
  for (final (x, y) in const [(14.0, 20.0), (84.0, 16.0), (88.0, 84.0)]) {
    canvas.drawLine(
      Offset(x - 4, y),
      Offset(x + 4, y),
      _t(const Color(0x66FFFFFF), 1.2),
    );
  }
}

void _burbuja(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(c, r, _r(const Color(0x66E0F2FE)));
  canvas.drawCircle(c, r, _t(const Color(0xFFF0F9FF), .9));
  canvas.drawCircle(c - Offset(r * .35, r * .35), r * .25, _r(Colors.white));
}

void _gota(Canvas canvas, Offset c, double r) {
  canvas.drawPath(
    Path()
      ..moveTo(c.dx, c.dy - r * 1.6)
      ..quadraticBezierTo(c.dx + r, c.dy - r * .2, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r, c.dy - r * .2, c.dx, c.dy - r * 1.6)
      ..close(),
    _r(const Color(0xCCBAE6FD)),
  );
  canvas.drawCircle(c + Offset(-r * .3, -r * .2), r * .25, _r(Colors.white));
}

void _ojo(
  Canvas canvas,
  Offset c,
  double r, {
  Color iris = const Color(0xFF1C1917),
}) {
  canvas.drawCircle(c, r, _r(Colors.white));
  canvas.drawCircle(c, r, _t(const Color(0xFF1C1917), .9));
  canvas.drawCircle(c + Offset(-r * .15, 0), r * .62, _r(iris));
  if (iris != const Color(0xFF1C1917)) {
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-r * .15, 0),
        width: r * .9,
        height: r * .35,
      ),
      _r(const Color(0xFF1C1917)),
    );
  }
  canvas.drawCircle(c + Offset(-r * .35, -r * .35), r * .22, _r(Colors.white));
}

// --- La lupa ---

/// Lo que se ve con la lupa de cada animal: el sitio por donde respira, por
/// fuera, y el aire o el agua que entra y sale. Siempre a la vista. Al
/// aparecer se mueve una vez (sin repetir, para no distraer); con el
/// movimiento reducido se ve ya quieto.
class LupaRespira extends StatelessWidget {
  const LupaRespira({
    required this.organo,
    this.animal = '',
    this.tamano = 160,
    super.key,
  });

  final String organo;

  /// El animal, para dibujar su propia cabeza o su propio cuerpo.
  final String animal;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final quieto = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      key: ValueKey('lupa-$organo'),
      dimension: tamano,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: quieto ? 1 : 0, end: 1),
        duration: Duration(milliseconds: quieto ? 0 : 1800),
        builder: (context, t, _) => CustomPaint(
          painter: PintorLupaRespira(organo: organo, animal: animal, t: t),
        ),
      ),
    );
  }
}

class PintorLupaRespira extends CustomPainter {
  const PintorLupaRespira({
    required this.organo,
    required this.animal,
    required this.t,
  });

  final String organo;
  final String animal;

  /// De 0 a 1 mientras aparece la lupa.
  final double t;

  /// Una respiración completa mientras aparece: sube y baja una vez y se
  /// queda a medias, para que el dibujo quieto también se entienda.
  double get _p => t >= 1 ? .7 : math.sin(t * math.pi * 1.5).abs();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    final circulo = Path()..addOval(const Rect.fromLTWH(2, 2, 96, 96));
    canvas.drawPath(circulo, _r(const Color(0xFFFFFBEB)));
    canvas.save();
    canvas.clipPath(circulo);
    switch (organo) {
      case 'espiraculo':
        _espiraculo(canvas);
      case 'nariz':
        _tortuga(canvas);
      case 'pulmones':
        animal == 'murcielago-noche' ? _murcielago(canvas) : _pinguino(canvas);
      case 'branquias':
        switch (animal) {
          case 'caballito-mar':
            _caballito(canvas);
          case 'pulpo-roca':
            _pulpo(canvas);
          case 'renacuajo-charca':
            _renacuajo(canvas);
          default:
            _pez(canvas);
        }
      case 'branquias-patas':
        _cangrejo(canvas);
      case 'traqueas':
        _insecto(canvas);
      case 'piel':
        _lombriz(canvas);
      case 'piel-pulmones':
        _anfibio(canvas);
      case 'todo-cuerpo':
        animal == 'vivo-coral' ? _coral(canvas) : _medusa(canvas);
      case 'neumostoma':
        _caracol(canvas);
    }
    canvas.restore();
    // Brillo y aro de la lupa.
    canvas.drawArc(
      const Rect.fromLTWH(10, 10, 80, 80),
      math.pi * 1.1,
      math.pi * .35,
      false,
      _t(const Color(0x88FFFFFF), 3),
    );
    canvas.drawCircle(
      const Offset(50, 50),
      48,
      _t(const Color(0xFF78350F), 4.5),
    );
    canvas.drawCircle(
      const Offset(50, 50),
      45.5,
      _t(const Color(0xFFD97706), 1.2),
    );
    canvas.restore();
  }

  /// Delfín o ballena: el lomo asoma del agua y por el agujero de arriba de
  /// la cabeza sale el chorro de aire.
  void _espiraculo(Canvas canvas) {
    final ballena = animal == 'ballena';
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 60),
      const Color(0xFF7DD3FC),
      const Color(0xFFE0F2FE),
    );
    final piel = ballena ? const Color(0xFF3F4C5E) : const Color(0xFF6B7F99);
    final lomo = Path()
      ..moveTo(-4, 78)
      ..cubicTo(14, 52, 40, 48, 58, 52)
      ..cubicTo(78, 56, 96, 66, 106, 80)
      ..lineTo(106, 106)
      ..lineTo(-4, 106)
      ..close();
    canvas.drawPath(
      lomo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(piel, Colors.white, .18)!, piel],
        ).createShader(const Rect.fromLTRB(0, 48, 100, 90)),
    );
    canvas.drawPath(lomo, _t(const Color(0xFF1E293B), 1.6));
    canvas.drawPath(
      Path()
        ..moveTo(16, 62)
        ..quadraticBezierTo(36, 52, 56, 54),
      _t(const Color(0x55FFFFFF), 2.4),
    );
    // Agujero: uno en el delfín, dos en la ballena.
    final abierto = .6 + _p * .9;
    final agujeros = ballena ? const [44.0, 52.0] : const [48.0];
    for (final x in agujeros) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 53), width: 6, height: 1.6 * abierto),
        _r(const Color(0xFF0F172A)),
      );
    }
    // El chorro.
    final alto = 6 + _p * 34;
    for (final x in agujeros) {
      final lado = ballena ? (x < 48 ? -1.0 : 1.0) : 0.0;
      for (var i = 0; i < 9; i++) {
        final f = i / 8;
        final c = Offset(
          x + lado * f * alto * .45 + math.sin(i * 1.7) * 2.5,
          50 - f * alto,
        );
        canvas.drawCircle(c, 2.6 + f * 3, _r(const Color(0xCCF0F9FF)));
      }
    }
    _agua(canvas, 80);
  }

  /// Tortuga marina: asoma el hocico del agua para tomar aire por la nariz.
  void _tortuga(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 58),
      const Color(0xFF7DD3FC),
      const Color(0xFFE0F2FE),
    );
    final cabeza = Path()
      ..moveTo(4, 104)
      ..lineTo(28, 66)
      ..cubicTo(34, 50, 54, 36, 74, 40)
      ..cubicTo(88, 43, 92, 54, 84, 62)
      ..cubicTo(76, 70, 60, 70, 52, 78)
      ..lineTo(48, 104)
      ..close();
    canvas.drawPath(cabeza, _r(const Color(0xFF6B8E23)));
    // Escamas de la cabeza.
    final escama = _t(const Color(0xFF3F5A12), 1.2);
    for (final (x, y, w) in const [
      (58.0, 46.0, 10.0),
      (68.0, 46.0, 8.0),
      (50.0, 54.0, 9.0),
      (42.0, 62.0, 9.0),
      (62.0, 56.0, 7.0),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: w, height: w * .75),
          const Radius.circular(2),
        ),
        _r(const Color(0xFF8DB33A)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: w, height: w * .75),
          const Radius.circular(2),
        ),
        escama,
      );
    }
    canvas.drawPath(cabeza, _t(const Color(0xFF365314), 1.8));
    // Pico y boca.
    canvas.drawPath(
      Path()
        ..moveTo(86, 58)
        ..quadraticBezierTo(76, 64, 62, 64),
      _t(const Color(0xFF365314), 1.6),
    );
    _ojo(canvas, const Offset(66, 51), 3.6);
    // Los dos agujeritos de la nariz y el aire que entra.
    for (final dx in const [0.0, 3.6]) {
      canvas.drawCircle(
        Offset(84 + dx * .3, 47 + dx),
        1.2,
        _r(const Color(0xFF1C1917)),
      );
    }
    final entra = 1 - _p;
    _flecha(
      canvas,
      Offset(98, 30 - entra * 6),
      const Offset(87, 44),
      const Color(0xFF0369A1),
      curva: const Offset(96, 40),
    );
    _agua(canvas, 70);
    for (final (x, y, r) in const [(30.0, 90.0, 2.0), (62.0, 86.0, 1.4)]) {
      _burbuja(canvas, Offset(x, y), r);
    }
  }

  /// Pingüino: el aire frío entra y sale por los agujeritos del pico; al
  /// salir, se ve el vaho.
  void _pinguino(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFDBEAFE),
      const Color(0xFFF8FAFC),
    );
    for (final (x, y) in const [
      (14.0, 18.0),
      (30.0, 10.0),
      (86.0, 70.0),
      (20.0, 70.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 1.4, _r(Colors.white));
    }
    final cabeza = Path()
      ..moveTo(-4, 104)
      ..lineTo(-4, 40)
      ..cubicTo(6, 20, 40, 18, 52, 36)
      ..cubicTo(58, 46, 58, 62, 50, 74)
      ..lineTo(56, 104)
      ..close();
    canvas.drawPath(cabeza, _r(const Color(0xFF1F2937)));
    // Mancha naranja del cuello y mejilla blanca.
    canvas.drawPath(
      Path()
        ..moveTo(30, 62)
        ..quadraticBezierTo(44, 66, 46, 80)
        ..quadraticBezierTo(36, 76, 28, 74)
        ..close(),
      _r(const Color(0xFFFBBF24)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 74)
        ..quadraticBezierTo(46, 90, 56, 104)
        ..lineTo(70, 104)
        ..quadraticBezierTo(58, 90, 50, 74)
        ..close(),
      _r(Colors.white),
    );
    _ojo(canvas, const Offset(36, 40), 3.2);
    // Pico largo con la franja naranja y su agujerito.
    final pico = Path()
      ..moveTo(48, 40)
      ..quadraticBezierTo(70, 40, 84, 50)
      ..quadraticBezierTo(70, 52, 50, 52)
      ..close();
    canvas.drawPath(pico, _r(const Color(0xFF292524)));
    canvas.drawPath(
      Path()
        ..moveTo(50, 50)
        ..quadraticBezierTo(66, 51, 80, 50)
        ..quadraticBezierTo(66, 54, 50, 53)
        ..close(),
      _r(const Color(0xFFF97316)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(58, 43), width: 6, height: 1.6),
      _r(const Color(0xFFE5E7EB)),
    );
    // El vaho que sale al respirar.
    final v = _p;
    for (var i = 0; i < 5; i++) {
      final f = i / 4;
      final centro = Offset(84 - f * 6, 40 - f * 24 * (.4 + v * .6));
      final radio = 3 + f * 6 * (.4 + v * .6);
      canvas.drawCircle(centro, radio, _r(const Color(0xF2F1F5F9)));
      canvas.drawCircle(centro, radio, _t(const Color(0xFF64748B), 1.1));
    }
  }

  /// Murciélago colgado: tiene nariz con dos orificios y el pecho le sube y
  /// baja al respirar.
  void _murcielago(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFF1E1B4B),
      const Color(0xFF4338CA),
    );
    canvas.drawCircle(const Offset(80, 18), 8, _r(const Color(0xFFFEF9C3)));
    for (final (x, y) in const [(14.0, 14.0), (30.0, 26.0), (60.0, 10.0)]) {
      canvas.drawCircle(Offset(x, y), .9, _r(Colors.white));
    }
    const pelo = Color(0xFF7C5A3A);
    // Pecho que se hincha.
    final pecho = Rect.fromCenter(
      center: const Offset(50, 86),
      width: 50 + _p * 8,
      height: 40 + _p * 4,
    );
    canvas.drawOval(pecho, _r(pelo));
    for (var i = 0; i < 3; i++) {
      final y = 78.0 + i * 6;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(50, y), width: 30 + _p * 6, height: 8),
        .2,
        math.pi - .4,
        false,
        _t(const Color(0xFF5C3F24), 1.2),
      );
    }
    // Marcas de que el pecho se mueve.
    for (final lado in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(50 + lado * (30 + i * 5 + _p * 3), 84),
            width: 6,
            height: 14,
          ),
          lado < 0 ? math.pi * .6 : -math.pi * .4,
          math.pi * .8,
          false,
          _t(const Color(0xFFFDE68A), 1.4),
        );
      }
    }
    // Cabeza con orejas grandes.
    for (final lado in const [-1.0, 1.0]) {
      final oreja = Path()
        ..moveTo(50 + lado * 6, 40)
        ..quadraticBezierTo(50 + lado * 26, 34, 50 + lado * 24, 8)
        ..quadraticBezierTo(50 + lado * 12, 18, 50 + lado * 4, 32)
        ..close();
      canvas.drawPath(oreja, _r(const Color(0xFF5C3F24)));
      canvas.drawPath(oreja, _t(const Color(0xFF3B2614), 1.2));
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 46), width: 32, height: 28),
      _r(pelo),
    );
    _ojo(canvas, const Offset(43, 42), 2.6);
    _ojo(canvas, const Offset(57, 42), 2.6);
    // Hocico con dos orificios.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 52), width: 12, height: 8),
      _r(const Color(0xFFE7A98A)),
    );
    canvas.drawCircle(
      const Offset(47.5, 51.5),
      1.2,
      _r(const Color(0xFF3B2614)),
    );
    canvas.drawCircle(
      const Offset(52.5, 51.5),
      1.2,
      _r(const Color(0xFF3B2614)),
    );
    _flecha(
      canvas,
      Offset(70, 60 + _p * 2),
      const Offset(56, 53),
      const Color(0xFF7DD3FC),
      grosor: 1.8,
    );
  }

  /// Cabeza de pez bajo el agua: el agua entra por la boca y sale por
  /// detrás de la tapa, que se abre y deja ver las láminas rojas.
  void _pez(Canvas canvas) {
    _fondoAgua(canvas);
    final (lomo, panza, manchas) = switch (animal) {
      'salmon-rio' => (const Color(0xFF64748B), const Color(0xFFFBCFE8), true),
      'trucha-arroyo' => (
        const Color(0xFF6B7F3A),
        const Color(0xFFFDE68A),
        true,
      ),
      'atun-oceano' => (
        const Color(0xFF1E3A8A),
        const Color(0xFFE2E8F0),
        false,
      ),
      _ => (const Color(0xFF3B6E91), const Color(0xFFE2E8F0), false),
    };
    final cuerpo = Path()
      ..moveTo(10, 52)
      ..cubicTo(14, 30, 40, 22, 70, 24)
      ..lineTo(106, 22)
      ..lineTo(106, 84)
      ..lineTo(70, 82)
      ..cubicTo(40, 82, 14, 74, 10, 52)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lomo, const Color(0xFFCBD5E1), panza],
        ).createShader(const Rect.fromLTRB(0, 22, 100, 84)),
    );
    // Escamas.
    for (var x = 74.0; x < 100; x += 7) {
      for (var y = 32.0; y < 80; y += 7) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x + (y % 14 == 4 ? 3.5 : 0), y),
            width: 7,
            height: 7,
          ),
          -math.pi / 2,
          math.pi,
          false,
          _t(const Color(0x55FFFFFF), .9),
        );
      }
    }
    if (manchas) {
      for (final (x, y) in const [
        (80.0, 34.0),
        (90.0, 44.0),
        (84.0, 56.0),
        (96.0, 30.0),
      ]) {
        canvas.drawCircle(Offset(x, y), 1.6, _r(const Color(0xFF1F2937)));
      }
    }
    canvas.drawPath(cuerpo, _t(const Color(0xFF0F172A), 1.6));
    // Boca abierta.
    final boca = 2 + _p * 3;
    canvas.drawPath(
      Path()
        ..moveTo(10, 52 - boca)
        ..quadraticBezierTo(18, 52, 10, 52 + boca),
      _t(const Color(0xFF0F172A), 1.8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(12, 52), width: 4, height: boca * 2),
      _r(const Color(0xFF7F1D1D)),
    );
    _ojo(canvas, const Offset(26, 42), 5, iris: const Color(0xFF1C1917));
    // Las láminas rojas bajo la tapa.
    final abre = .35 + _p * .65;
    for (var i = 0; i < 4; i++) {
      final x = 48.0 + i * 3.2;
      for (var y = 36.0; y < 70; y += 2.6) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 2.5 + abre * 2, y + .8),
          _t(const Color(0xFFDC2626), 1.1),
        );
      }
    }
    // La tapa de las branquias, que se abre.
    canvas.save();
    canvas.translate(42, 52);
    canvas.rotate(-abre * .35);
    final tapa = Path()
      ..moveTo(0, -20)
      ..quadraticBezierTo(14 - abre * 4, -10, 12 - abre * 4, 0)
      ..quadraticBezierTo(14 - abre * 4, 12, 0, 20)
      ..quadraticBezierTo(-4, 0, 0, -20)
      ..close();
    canvas.drawPath(tapa, _r(Color.lerp(lomo, Colors.white, .45)!));
    canvas.drawPath(tapa, _t(const Color(0xFF0F172A), 1.6));
    canvas.restore();
    // El agua entra por la boca y sale por detrás de la tapa.
    const agua = Color(0xFF075985);
    _flecha(
      canvas,
      Offset(-4 + _p * 3, 40),
      const Offset(9, 49),
      agua,
      grosor: 2.8,
    );
    _flecha(
      canvas,
      Offset(-4 + _p * 3, 64),
      const Offset(9, 55),
      agua,
      grosor: 2.8,
    );
    _flecha(
      canvas,
      const Offset(58, 70),
      Offset(76 + _p * 4, 94),
      agua,
      grosor: 2.8,
      curva: const Offset(56, 90),
    );
    _burbuja(canvas, Offset(82 + _p * 3, 92), 2);
  }

  /// Caballito de mar: no parece un pez, pero detrás de la cabeza tiene una
  /// abertura por la que sale el agua que entra por el hocico.
  void _caballito(Canvas canvas) {
    _fondoAgua(canvas);
    // Alga.
    canvas.drawPath(
      Path()
        ..moveTo(14, 104)
        ..quadraticBezierTo(4, 70, 18, 40)
        ..quadraticBezierTo(10, 70, 22, 104),
      _r(const Color(0xFF4D7C0F)),
    );
    const piel = Color(0xFFF59E0B);
    final cuerpo = Path()
      ..moveTo(46, 30)
      ..cubicTo(52, 18, 66, 16, 70, 28)
      ..cubicTo(74, 40, 66, 46, 70, 58)
      ..cubicTo(74, 72, 66, 86, 60, 104)
      ..lineTo(40, 104)
      ..cubicTo(48, 86, 54, 72, 50, 60)
      ..cubicTo(48, 52, 48, 46, 50, 42)
      ..close();
    canvas.drawPath(cuerpo, _r(piel));
    // Anillos del cuerpo.
    for (var y = 50.0; y < 100; y += 6) {
      canvas.drawLine(
        Offset(52 + (y - 50) * -.05, y),
        Offset(68 - (y - 50) * .12, y + 1),
        _t(const Color(0xFFB45309), 1.1),
      );
    }
    // Hocico en tubo.
    final hocico = Path()
      ..moveTo(50, 28)
      ..lineTo(26, 34)
      ..lineTo(26, 40)
      ..lineTo(50, 38)
      ..close();
    canvas.drawPath(hocico, _r(piel));
    canvas.drawPath(hocico, _t(const Color(0xFF92400E), 1.4));
    canvas.drawPath(cuerpo, _t(const Color(0xFF92400E), 1.6));
    // Corona.
    for (final (x, y) in const [(58.0, 18.0), (63.0, 16.0), (67.0, 20.0)]) {
      canvas.drawCircle(Offset(x, y), 2, _r(const Color(0xFFD97706)));
    }
    _ojo(canvas, const Offset(57, 28), 3.4);
    // La abertura de las branquias detrás de la cabeza.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(64, 38), width: 8, height: 10),
      -math.pi / 2,
      math.pi,
      false,
      _t(const Color(0xFF92400E), 1.8),
    );
    for (var y = 35.0; y < 42; y += 2) {
      canvas.drawLine(
        Offset(65, y),
        Offset(67, y),
        _t(const Color(0xFFDC2626), 1),
      );
    }
    const agua = Color(0xFF075985);
    _flecha(canvas, Offset(10 + _p * 3, 37), const Offset(22, 37), agua);
    _flecha(
      canvas,
      const Offset(70, 40),
      Offset(84 + _p * 4, 50),
      agua,
      curva: const Offset(80, 38),
    );
  }

  /// Pulpo: el agua entra en su cuerpo, pasa por unas branquias como plumas
  /// y sale con fuerza por un tubo (el sifón).
  void _pulpo(Canvas canvas) {
    _fondoAgua(canvas);
    canvas.drawPath(
      Path()
        ..moveTo(-4, 104)
        ..quadraticBezierTo(30, 80, 64, 92)
        ..quadraticBezierTo(84, 84, 104, 96)
        ..lineTo(104, 104)
        ..close(),
      _r(const Color(0xFF78716C)),
    );
    const piel = Color(0xFFE76F51);
    final hinchado = 1 + _p * .08;
    // Brazos.
    for (var i = 0; i < 4; i++) {
      final x = 28.0 + i * 12;
      canvas.drawPath(
        Path()
          ..moveTo(x, 70)
          ..quadraticBezierTo(x - 10 + i * 4, 86, x - 4 + i * 6, 98),
        _t(piel, 6),
      );
    }
    // Manto (la «cabeza») que se hincha al llenarse de agua.
    canvas.save();
    canvas.translate(46, 44);
    canvas.scale(hinchado);
    final manto = Rect.fromCenter(center: Offset.zero, width: 46, height: 52);
    canvas.drawOval(manto, _r(piel));
    for (final (x, y) in const [
      (-10.0, -12.0),
      (6.0, -16.0),
      (12.0, 0.0),
      (-4.0, 4.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 2, _r(const Color(0xFFC2410C)));
    }
    canvas.drawOval(manto, _t(const Color(0xFF9A3412), 1.6));
    // Ventana a una branquia: una pluma roja dentro del manto.
    final ventana = Rect.fromCenter(
      center: const Offset(4, 8),
      width: 24,
      height: 20,
    );
    canvas.drawOval(ventana, _r(const Color(0xFFFFE4E6)));
    canvas.save();
    canvas.clipPath(Path()..addOval(ventana));
    canvas.drawLine(
      const Offset(-4, 12),
      const Offset(12, 8),
      _t(const Color(0xFFB91C1C), 1.4),
    );
    for (var x = -4.0; x < 12; x += 2) {
      canvas.drawLine(
        Offset(x, 11),
        Offset(x + 1, 4),
        _t(const Color(0xFFDC2626), .9),
      );
      canvas.drawLine(
        Offset(x, 11),
        Offset(x + 1, 17),
        _t(const Color(0xFFDC2626), .9),
      );
    }
    canvas.restore();
    canvas.drawOval(ventana, _t(const Color(0xFF9A3412), 1.2));
    canvas.restore();
    _ojo(canvas, const Offset(36, 58), 3.4, iris: const Color(0xFFFBBF24));
    // Sifón con el chorro de agua.
    final sifon = Path()
      ..moveTo(64, 56)
      ..lineTo(78, 60)
      ..lineTo(78, 66)
      ..lineTo(62, 64)
      ..close();
    canvas.drawPath(sifon, _r(piel));
    canvas.drawPath(sifon, _t(const Color(0xFF9A3412), 1.4));
    const agua = Color(0xFF075985);
    _flecha(canvas, Offset(8, 26 + _p * 2), const Offset(24, 34), agua);
    _flecha(canvas, const Offset(80, 63), Offset(94 + _p * 4, 63), agua);
  }

  /// Renacuajo: a los lados de la cabeza, unos penachos por donde toma el
  /// oxígeno del agua.
  void _renacuajo(Canvas canvas) {
    _fondoAgua(canvas);
    for (final (x, h) in const [(10.0, 50.0), (90.0, 40.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 3, 104)
          ..quadraticBezierTo(x - 6, 104 - h / 2, x, 104 - h)
          ..quadraticBezierTo(x + 2, 104 - h / 2, x + 3, 104),
        _r(const Color(0xFF4D7C0F)),
      );
    }
    const piel = Color(0xFF44403C);
    // Cola.
    final cola = Path()
      ..moveTo(60, 50)
      ..quadraticBezierTo(80, 36 + _p * 6, 100, 40)
      ..quadraticBezierTo(82, 60 - _p * 6, 60, 60)
      ..close();
    canvas.drawPath(cola, _r(const Color(0xCC78716C)));
    canvas.drawPath(cola, _t(piel, 1.4));
    final cabeza = Rect.fromCenter(
      center: const Offset(40, 55),
      width: 46,
      height: 36,
    );
    canvas.drawOval(cabeza, _r(piel));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(36, 62), width: 26, height: 12),
      _r(const Color(0xFF78716C)),
    );
    _ojo(canvas, const Offset(28, 48), 3.6);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(20, 58), width: 8, height: 5),
      0,
      math.pi,
      false,
      _t(const Color(0xFF1C1917), 1.2),
    );
    // Penachos de branquias a los lados de la cabeza.
    for (final (x, y, giro) in const [(46.0, 38.0, -1.0), (50.0, 70.0, 1.0)]) {
      for (var i = 0; i < 3; i++) {
        final base = Offset(x + i * 3, y);
        final punta = base + Offset(6 + i * 2.0, giro * (8 + i * 2.0 + _p * 2));
        canvas.drawLine(base, punta, _t(const Color(0xFFF87171), 2));
        for (var f = .3; f < 1; f += .25) {
          final p = Offset.lerp(base, punta, f)!;
          canvas.drawLine(
            p,
            p + const Offset(2.4, 0),
            _t(const Color(0xFFFCA5A5), 1),
          );
        }
      }
    }
    const agua = Color(0xFF075985);
    _flecha(canvas, Offset(64, 22 - _p * 2), const Offset(56, 32), agua);
    _flecha(canvas, Offset(66, 88 + _p * 2), const Offset(58, 78), agua);
  }

  /// Cangrejo: al levantar el borde del caparazón se ven, junto a las patas,
  /// unos penachos blandos y mojados.
  void _cangrejo(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFFEF3C7),
      const Color(0xFFFDE68A),
    );
    const naranja = Color(0xFFEA580C);
    // Patas.
    for (var i = 0; i < 4; i++) {
      final x = 20.0 + i * 18;
      canvas.drawPath(
        Path()
          ..moveTo(x, 64)
          ..lineTo(x - 4, 84)
          ..lineTo(x + 2, 100),
        _t(naranja, 6),
      );
      canvas.drawCircle(Offset(x - 4, 84), 2.4, _r(const Color(0xFFC2410C)));
    }
    // Cuerpo de debajo, claro.
    canvas.drawRect(
      const Rect.fromLTRB(0, 46, 100, 68),
      _r(const Color(0xFFFFEDD5)),
    );
    // Penachos de branquias, entre las patas.
    for (var i = 0; i < 5; i++) {
      final x = 12.0 + i * 18;
      final base = Offset(x, 66);
      final punta = Offset(x + 3, 46 - _p * 4);
      canvas.drawLine(base, punta, _t(const Color(0xFFBE185D), 1.6));
      for (var f = .15; f < 1; f += .12) {
        final p = Offset.lerp(base, punta, f)!;
        final largo = 5 * math.sin(f * math.pi);
        canvas.drawLine(
          p,
          p + Offset(-largo, -1.5),
          _t(const Color(0xFFF9A8D4), 1.2),
        );
        canvas.drawLine(
          p,
          p + Offset(largo, -1.5),
          _t(const Color(0xFFF9A8D4), 1.2),
        );
      }
      _gota(canvas, Offset(x + 8, 58 + (i % 2) * 4), 1.8);
    }
    // Borde del caparazón levantado.
    final caparazon = Path()
      ..moveTo(-4, 4)
      ..lineTo(104, 4)
      ..lineTo(104, 34 - _p * 6)
      ..quadraticBezierTo(50, 50 - _p * 8, -4, 34 - _p * 6)
      ..close();
    canvas.drawPath(caparazon, _r(naranja));
    for (final (x, y) in const [(20.0, 18.0), (50.0, 14.0), (78.0, 20.0)]) {
      canvas.drawCircle(Offset(x, y), 3, _r(const Color(0xFFC2410C)));
    }
    canvas.drawPath(caparazon, _t(const Color(0xFF9A3412), 1.8));
  }

  /// Insecto: en cada anillo del costado, un agujerito por el que entra el
  /// aire. El cuerpo se hincha y se deshincha.
  void _insecto(Canvas canvas) {
    final (fondo, piel, raya) = switch (animal) {
      'abeja-colmena' => (
        const Color(0xFFFEF9C3),
        const Color(0xFFFACC15),
        const Color(0xFF1C1917),
      ),
      'mariposa-flor' => (
        const Color(0xFFFCE7F3),
        const Color(0xFF57534E),
        const Color(0xFF292524),
      ),
      _ => (
        const Color(0xFFECFCCB),
        const Color(0xFF84CC16),
        const Color(0xFF4D7C0F),
      ),
    };
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      fondo,
      Colors.white,
    );
    final hinchado = 1 + _p * .1;
    // Ala por encima.
    canvas.drawPath(
      Path()
        ..moveTo(-4, 14)
        ..quadraticBezierTo(50, 0, 104, 18)
        ..lineTo(104, 26)
        ..quadraticBezierTo(50, 14, -4, 24)
        ..close(),
      _r(
        animal == 'mariposa-flor'
            ? const Color(0xFFF97316)
            : const Color(0x99E0F2FE),
      ),
    );
    // Anillos del abdomen.
    for (var i = 0; i < 6; i++) {
      final x = 2.0 + i * 17;
      final alto = (40 - (i - 2.5).abs() * 3) * hinchado;
      final anillo = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x + 8, 56), width: 18, height: alto),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        anillo,
        _r(
          i.isEven
              ? piel
              : Color.lerp(piel, raya, animal == 'abeja-colmena' ? .9 : .2)!,
        ),
      );
      canvas.drawRRect(anillo, _t(raya, 1.4));
      if (animal == 'mariposa-flor') {
        for (var y = 44.0; y < 70; y += 4) {
          canvas.drawLine(
            Offset(x + 3, y),
            Offset(x + 5, y + 2),
            _t(const Color(0x88D6D3D1), .8),
          );
        }
      }
      // El agujerito (espiráculo) con su borde claro.
      final c = Offset(x + 8, 50);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 6, height: 4.4),
        _r(const Color(0xFFFEF3C7)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 3.6, height: 2.4),
        _r(const Color(0xFF1C1917)),
      );
      if (i.isOdd) {
        _flecha(
          canvas,
          Offset(c.dx, c.dy - 18 + _p * 3),
          c - const Offset(0, 4),
          const Color(0xFF0369A1),
          grosor: 1.6,
        );
      }
    }
    // Patas debajo.
    for (var i = 0; i < 3; i++) {
      final x = 20.0 + i * 26;
      canvas.drawPath(
        Path()
          ..moveTo(x, 76)
          ..lineTo(x - 6, 90)
          ..lineTo(x + 4, 102),
        _t(raya, 2.4),
      );
    }
  }

  /// Lombriz: piel fina, siempre mojada, con anillos. No tiene nariz ni
  /// pulmones: el oxígeno entra por toda la piel.
  void _lombriz(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFF92400E),
      const Color(0xFF78350F),
    );
    for (final (x, y, r) in const [
      (12.0, 14.0, 2.4),
      (80.0, 12.0, 1.8),
      (90.0, 86.0, 2.6),
      (20.0, 88.0, 1.6),
      (60.0, 90.0, 2.0),
      (40.0, 10.0, 1.4),
    ]) {
      canvas.drawCircle(Offset(x, y), r, _r(const Color(0xFF6B3410)));
    }
    final cuerpo = Path()
      ..moveTo(-6, 62)
      ..cubicTo(20, 36, 50, 74, 74, 46)
      ..quadraticBezierTo(86, 34, 106, 40);
    canvas.drawPath(cuerpo, _t(const Color(0xFFE8838B), 26));
    canvas.drawPath(cuerpo, _t(const Color(0xFFF4A3A8), 18));
    // Anillos.
    for (final m in cuerpo.computeMetrics()) {
      for (var d = 4.0; d < m.length; d += 4.2) {
        final tg = m.getTangentForOffset(d)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx) * 12;
        final cinturon = d > m.length * .38 && d < m.length * .5;
        canvas.drawLine(
          tg.position - n,
          tg.position + n,
          _t(
            cinturon ? const Color(0xFFB4535A) : const Color(0xFFCC6D75),
            cinturon ? 2.2 : 1,
          ),
        );
      }
      // Brillo de piel mojada y gotitas.
      for (final f in const [.15, .55, .82]) {
        final tg = m.getTangentForOffset(m.length * f)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx) * 6;
        canvas.drawLine(
          tg.position - n - tg.vector * 4,
          tg.position - n + tg.vector * 4,
          _t(const Color(0xCCFFFFFF), 2),
        );
      }
      for (final f in const [.3, .68, .95]) {
        final tg = m.getTangentForOffset(m.length * f)!;
        _gota(
          canvas,
          tg.position + Offset(-tg.vector.dy, tg.vector.dx) * 14,
          2.2,
        );
      }
    }
    // El oxígeno del aire de la tierra entra por la piel.
    const o2 = Color(0xFF7DD3FC);
    for (final (x, y, dy) in const [
      (20.0, 22.0, 1.0),
      (50.0, 30.0, 1.0),
      (40.0, 88.0, -1.0),
      (82.0, 72.0, -1.0),
    ]) {
      final desde = Offset(x, y);
      final hasta = Offset(x, y + dy * (10 + _p * 4));
      _flecha(canvas, desde, hasta, o2, grosor: 1.6);
      canvas.drawCircle(desde - Offset(0, dy * 3), 2.2, _r(o2));
    }
  }

  /// Rana o tritón: piel lisa y mojada, orificios en el hocico por donde
  /// entra el aire, y la garganta que sube y baja.
  void _anfibio(Canvas canvas) {
    final triton = animal == 'triton-charca';
    final (piel, panza) = triton
        ? (const Color(0xFF6B5B3E), const Color(0xFFF97316))
        : (const Color(0xFF65A30D), const Color(0xFFFEF3C7));
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFD9F99D),
      const Color(0xFFBEF264),
    );
    _agua(canvas, 86);
    // Garganta que se hincha.
    final garganta = Rect.fromCenter(
      center: const Offset(42, 72),
      width: 30 + _p * 12,
      height: 14 + _p * 10,
    );
    canvas.drawOval(garganta, _r(panza));
    canvas.drawOval(garganta, _t(const Color(0xFF3F6212), 1.2));
    final cabeza = Path()
      ..moveTo(-4, 92)
      ..lineTo(-4, 40)
      ..cubicTo(10, 26, 40, 22, 64, 34)
      ..cubicTo(
        triton ? 92 : 84,
        triton ? 44 : 42,
        triton ? 94 : 86,
        56,
        74,
        62,
      )
      ..cubicTo(56, 70, 30, 70, 14, 78)
      ..lineTo(10, 92)
      ..close();
    canvas.drawPath(cabeza, _r(piel));
    if (!triton) {
      for (final (x, y, r) in const [
        (14.0, 44.0, 4.0),
        (26.0, 58.0, 3.0),
        (48.0, 50.0, 2.6),
      ]) {
        canvas.drawCircle(Offset(x, y), r, _r(const Color(0xFF3F6212)));
      }
    } else {
      // Cresta del tritón.
      canvas.drawPath(
        Path()
          ..moveTo(-4, 38)
          ..quadraticBezierTo(14, 18, 30, 28)
          ..quadraticBezierTo(16, 26, -4, 44)
          ..close(),
        _r(const Color(0xFF57492F)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(10, 78)
          ..quadraticBezierTo(40, 66, 70, 62)
          ..lineTo(74, 64)
          ..quadraticBezierTo(40, 72, 12, 84)
          ..close(),
        _r(panza),
      );
    }
    canvas.drawPath(cabeza, _t(const Color(0xFF1A2E05), 1.6));
    // Boca.
    canvas.drawPath(
      Path()
        ..moveTo(triton ? 88 : 82, 56)
        ..quadraticBezierTo(60, 66, 30, 64),
      _t(const Color(0xFF1A2E05), 1.4),
    );
    _ojo(
      canvas,
      Offset(triton ? 56 : 46, triton ? 40 : 34),
      triton ? 4.2 : 7,
      iris: triton ? const Color(0xFF1C1917) : const Color(0xFFD97706),
    );
    // Brillo de piel mojada y gotitas.
    canvas.drawPath(
      Path()
        ..moveTo(16, 34)
        ..quadraticBezierTo(30, 26, 44, 26),
      _t(const Color(0xCCFFFFFF), 2.4),
    );
    for (final (x, y) in const [(24.0, 46.0), (62.0, 46.0), (8.0, 62.0)]) {
      _gota(canvas, Offset(x, y), 2);
    }
    // Orificio de la nariz y el aire que entra.
    final nariz = Offset(triton ? 84 : 76, triton ? 48 : 42);
    canvas.drawOval(
      Rect.fromCenter(center: nariz, width: 3.4, height: 2.2),
      _r(const Color(0xFF1C1917)),
    );
    _flecha(
      canvas,
      Offset(nariz.dx + 14, nariz.dy - 20 + _p * 3),
      nariz + const Offset(1, -3),
      const Color(0xFF0369A1),
      curva: Offset(nariz.dx + 12, nariz.dy - 4),
    );
    // Y también entra oxígeno por la piel.
    for (final (x, y) in const [(30.0, 14.0), (56.0, 18.0)]) {
      _flecha(
        canvas,
        Offset(x, y - 6 + _p * 2),
        Offset(x, y + 8),
        const Color(0xFF0EA5E9),
        grosor: 1.4,
      );
    }
  }

  /// Medusa: casi todo agua, con una capa finísima. El oxígeno del agua
  /// entra directamente por toda su superficie; no se le ve sangre.
  void _medusa(Canvas canvas) {
    _fondoAgua(canvas);
    final sube = _p * 4;
    // Tentáculos.
    for (var i = 0; i < 6; i++) {
      final x = 30.0 + i * 8;
      canvas.drawPath(
        Path()
          ..moveTo(x, 56 - sube)
          ..cubicTo(x - 6, 70, x + 6, 82, x - 2, 100),
        _t(const Color(0x99C4B5FD), 1.6),
      );
    }
    final campana = Path()
      ..moveTo(18, 58 - sube)
      ..cubicTo(18, 20 - sube, 82, 20 - sube, 82, 58 - sube)
      ..quadraticBezierTo(50, 50 - sube, 18, 58 - sube)
      ..close();
    canvas.drawPath(campana, _r(const Color(0x88DDD6FE)));
    canvas.drawPath(campana, _t(const Color(0xFF8B5CF6), 1.6));
    // Canales finos por dentro.
    for (var i = 0; i < 5; i++) {
      final x = 30.0 + i * 10;
      canvas.drawLine(
        Offset(50, 30 - sube),
        Offset(x, 54 - sube),
        _t(const Color(0x668B5CF6), 1),
      );
    }
    canvas.drawCircle(Offset(50, 40 - sube), 5, _r(const Color(0x66F472B6)));
    // El oxígeno entra por toda la superficie.
    const o2 = Color(0xFF0C4A6E);
    for (var i = 0; i < 7; i++) {
      final a = math.pi + i * math.pi / 6;
      final borde = Offset(50 + math.cos(a) * 30, 46 - sube + math.sin(a) * 24);
      final fuera = Offset(
        50 + math.cos(a) * (44 - _p * 3),
        46 - sube + math.sin(a) * (38 - _p * 3),
      );
      _flecha(canvas, fuera, borde, o2, grosor: 1.4);
    }
  }

  /// Coral: muchos animalitos diminutos (pólipos) de cuerpo finísimo, con
  /// sus tentáculos abiertos; el oxígeno del agua entra por todo su cuerpo.
  void _coral(Canvas canvas) {
    _fondoAgua(canvas);
    canvas.drawRect(
      const Rect.fromLTRB(0, 70, 100, 100),
      _r(const Color(0xFFFB7185)),
    );
    for (var x = 6.0; x < 100; x += 12) {
      canvas.drawCircle(Offset(x, 78), 2, _r(const Color(0xFFBE123C)));
    }
    for (final (x, y) in const [(24.0, 54.0), (52.0, 46.0), (78.0, 56.0)]) {
      final abre = .7 + _p * .3;
      canvas.drawRect(
        Rect.fromLTRB(x - 5, y, x + 5, 72),
        _r(const Color(0x99FECDD3)),
      );
      canvas.drawRect(
        Rect.fromLTRB(x - 5, y, x + 5, 72),
        _t(const Color(0xFFE11D48), 1.2),
      );
      for (var i = 0; i < 8; i++) {
        final a = -math.pi + i * math.pi / 7;
        final punta = Offset(
          x + math.cos(a) * 12 * abre,
          y + math.sin(a) * 14 * abre,
        );
        canvas.drawLine(Offset(x, y), punta, _t(const Color(0xCCFDF2F8), 2.4));
        canvas.drawCircle(punta, 1.4, _r(Colors.white));
      }
      canvas.drawCircle(Offset(x, y), 2.4, _r(const Color(0xFFF472B6)));
    }
    const o2 = Color(0xFF0C4A6E);
    for (final (a, b) in const [
      (Offset(10, 30), Offset(18, 44)),
      (Offset(40, 16), Offset(48, 30)),
      (Offset(90, 34), Offset(84, 46)),
      (Offset(66, 20), Offset(60, 34)),
    ]) {
      _flecha(canvas, a + Offset(0, -_p * 3), b, o2, grosor: 1.4);
    }
  }

  /// Caracol de huerta: junto al borde de la concha se abre y se cierra un
  /// agujero redondo por el que entra el aire.
  void _caracol(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFDCFCE7),
      const Color(0xFF86EFAC),
    );
    // Cuerpo húmedo.
    final cuerpo = Path()
      ..moveTo(-4, 74)
      ..quadraticBezierTo(40, 60, 104, 70)
      ..lineTo(104, 104)
      ..lineTo(-4, 104)
      ..close();
    canvas.drawPath(cuerpo, _r(const Color(0xFFA8A29E)));
    for (var x = 4.0; x < 100; x += 8) {
      canvas.drawLine(
        Offset(x, 80),
        Offset(x + 4, 90),
        _t(const Color(0xFF78716C), 1),
      );
    }
    for (final (x, y) in const [(20.0, 84.0), (70.0, 90.0)]) {
      _gota(canvas, Offset(x, y), 2);
    }
    // Concha.
    final concha = Rect.fromCenter(
      center: const Offset(56, 30),
      width: 86,
      height: 70,
    );
    canvas.drawOval(concha, _r(const Color(0xFFD97706)));
    for (var i = 1; i < 4; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(56 + i * 3.0, 30 - i * 2.0),
          width: 86 - i * 20.0,
          height: 70 - i * 16.0,
        ),
        _t(const Color(0xFF92400E), 1.6),
      );
    }
    canvas.drawOval(concha, _t(const Color(0xFF78350F), 2));
    // Borde del manto, bajo la concha.
    canvas.drawPath(
      Path()
        ..moveTo(8, 62)
        ..quadraticBezierTo(50, 72, 100, 62)
        ..lineTo(100, 70)
        ..quadraticBezierTo(50, 80, 8, 70)
        ..close(),
      _r(const Color(0xFFD6D3D1)),
    );
    // El agujero que se abre y se cierra.
    final r = 2 + _p * 4;
    canvas.drawCircle(
      const Offset(30, 68),
      r + 1.6,
      _r(const Color(0xFF78716C)),
    );
    canvas.drawCircle(const Offset(30, 68), r, _r(const Color(0xFF1C1917)));
    _flecha(
      canvas,
      Offset(14, 92 - _p * 2),
      const Offset(27, 73),
      const Color(0xFF0369A1),
      curva: const Offset(12, 76),
    );
  }

  @override
  bool shouldRepaint(PintorLupaRespira old) =>
      old.organo != organo || old.animal != animal || old.t != t;
}

// --- El dibujo de cada caja ---

/// El dibujo de cada caja: el órgano, como en un libro.
class PintorFormaRespira extends CustomPainter {
  const PintorFormaRespira(this.forma);

  final String forma;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    switch (forma) {
      case 'pulmones':
        _pulmones(canvas, const Offset(50, 54), 1.45);
        _flecha(
          canvas,
          const Offset(50, 0),
          const Offset(50, 12),
          const Color(0xFF0284C7),
          grosor: 3,
        );
      case 'branquias':
        _branquias(canvas);
      case 'traqueas':
        _traqueas(canvas);
      case 'piel':
        _piel(canvas, 46);
      case 'piel-pulmones':
        _piel(canvas, 18, alto: 20);
        _pulmones(canvas, const Offset(50, 72), .85);
      default:
        _todoCuerpo(canvas);
    }
    canvas.restore();
  }

  /// Arcos de branquias, cada uno con su peine de láminas rojas, y el agua
  /// que pasa entre ellas.
  void _branquias(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      final x = 30.0 + i * 20;
      final arco = Path()
        ..moveTo(x, 14)
        ..quadraticBezierTo(x + 14, 50, x, 86);
      for (final m in arco.computeMetrics()) {
        for (var d = 4.0; d < m.length - 2; d += 3) {
          final tg = m.getTangentForOffset(d)!;
          final n = Offset(tg.vector.dy, -tg.vector.dx);
          final largo = 9 * math.sin(d / m.length * math.pi) + 3;
          canvas.drawLine(
            tg.position,
            tg.position - n * largo,
            _t(const Color(0xFFEF4444), 1.6),
          );
        }
      }
      canvas.drawPath(arco, _t(const Color(0xFFF5F5F4), 4));
      canvas.drawPath(arco, _t(const Color(0xFFA8A29E), 1.2));
    }
    _flecha(
      canvas,
      const Offset(4, 50),
      const Offset(18, 50),
      const Color(0xFF0284C7),
      grosor: 3,
    );
    _flecha(
      canvas,
      const Offset(82, 50),
      const Offset(98, 50),
      const Color(0xFF0284C7),
      grosor: 3,
    );
  }

  /// Un agujerito del costado y los tubos con anillos que llevan el aire
  /// por dentro del cuerpo.
  void _traqueas(Canvas canvas) {
    final cuerpo = RRect.fromRectAndRadius(
      const Rect.fromLTRB(6, 26, 94, 94),
      const Radius.circular(16),
    );
    canvas.drawRRect(cuerpo, _r(const Color(0xFFFEF3C7)));
    canvas.drawRRect(cuerpo, _t(const Color(0xFFB45309), 2.4));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 26), width: 14, height: 8),
      _r(const Color(0xFF1C1917)),
    );
    final tubo = _t(const Color(0xFFCBD5E1), 5);
    final borde = _t(const Color(0xFF64748B), 1);
    final ramas = [
      (const Offset(50, 30), const Offset(50, 52)),
      (const Offset(50, 52), const Offset(28, 70)),
      (const Offset(50, 52), const Offset(72, 70)),
      (const Offset(28, 70), const Offset(18, 88)),
      (const Offset(28, 70), const Offset(38, 88)),
      (const Offset(72, 70), const Offset(62, 88)),
      (const Offset(72, 70), const Offset(82, 88)),
    ];
    for (final (a, b) in ramas) {
      canvas.drawLine(a, b, tubo);
      final d = (b - a) / (b - a).distance;
      final n = Offset(-d.dy, d.dx) * 2.4;
      for (var f = .1; f < 1; f += .18) {
        final p = Offset.lerp(a, b, f)!;
        canvas.drawLine(p - n, p + n, borde);
      }
    }
    _flecha(
      canvas,
      const Offset(50, 2),
      const Offset(50, 16),
      const Color(0xFF0284C7),
      grosor: 3,
    );
  }

  /// Un trozo de piel fina y mojada: el oxígeno la atraviesa y pasa a la
  /// sangre de debajo.
  void _piel(Canvas canvas, double y, {double alto = 30}) {
    final piel = RRect.fromLTRBR(6, y, 94, y + alto, const Radius.circular(8));
    canvas.drawRRect(piel, _r(const Color(0xFFFBCFE8)));
    canvas.drawRRect(piel, _t(const Color(0xFFDB2777), 2));
    canvas.drawLine(Offset(12, y + 3), Offset(40, y + 3), _t(Colors.white, 2));
    // Vaso de sangre debajo.
    canvas.drawPath(
      Path()
        ..moveTo(6, y + alto * .72)
        ..quadraticBezierTo(50, y + alto * .5, 94, y + alto * .72),
      _t(const Color(0xFFDC2626), 3),
    );
    for (final x in const [24.0, 50.0, 76.0]) {
      canvas.drawCircle(Offset(x, y - 22), 4, _r(const Color(0xFF7DD3FC)));
      _flecha(
        canvas,
        Offset(x, y - 16),
        Offset(x, y + alto * .4),
        const Color(0xFF0284C7),
        grosor: 2.4,
      );
    }
  }

  /// Un cuerpo de dos capas finísimas: el oxígeno llega a todas sus partes
  /// directamente desde el agua.
  void _todoCuerpo(Canvas canvas) {
    final campana = Path()
      ..moveTo(18, 70)
      ..cubicTo(18, 22, 82, 22, 82, 70)
      ..quadraticBezierTo(50, 62, 18, 70)
      ..close();
    canvas.drawPath(campana, _r(const Color(0x55A78BFA)));
    canvas.drawPath(campana, _t(const Color(0xFF7C3AED), 2.4));
    for (var i = 0; i < 4; i++) {
      final x = 30.0 + i * 13;
      canvas.drawPath(
        Path()
          ..moveTo(x, 68)
          ..quadraticBezierTo(x - 4, 82, x + 2, 96),
        _t(const Color(0xFF8B5CF6), 1.8),
      );
    }
    for (var i = 0; i < 7; i++) {
      final a = math.pi + i * math.pi / 6;
      _flecha(
        canvas,
        Offset(50 + math.cos(a) * 48, 56 + math.sin(a) * 46),
        Offset(50 + math.cos(a) * 34, 56 + math.sin(a) * 30),
        const Color(0xFF0284C7),
        grosor: 2.2,
      );
    }
  }

  @override
  bool shouldRepaint(PintorFormaRespira old) => old.forma != forma;
}

/// Un par de pulmones con la tráquea, centrados en [c].
void _pulmones(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  for (final lado in const [-1.0, 1.0]) {
    canvas.save();
    canvas.scale(lado, 1);
    final pulmon = Path()
      ..moveTo(4, -12)
      ..cubicTo(16, -18, 27, -2, 25, 14)
      ..cubicTo(24, 25, 12, 27, 5, 21)
      ..cubicTo(3, 12, 3, 0, 4, -12)
      ..close();
    canvas.drawPath(
      pulmon,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFBCFE8), Color(0xFFF472B6)],
        ).createShader(const Rect.fromLTRB(0, -18, 28, 28)),
    );
    canvas.drawPath(pulmon, _t(const Color(0xFFBE185D), 1.8));
    final bronquio = _t(const Color(0xFFBE185D), 1.4);
    canvas.drawLine(const Offset(2, -6), const Offset(12, 4), bronquio);
    canvas.drawLine(const Offset(12, 4), const Offset(19, 0), bronquio);
    canvas.drawLine(const Offset(12, 4), const Offset(15, 14), bronquio);
    canvas.drawLine(const Offset(15, 14), const Offset(20, 16), bronquio);
    canvas.restore();
  }
  canvas.drawLine(
    const Offset(0, -28),
    const Offset(0, -6),
    _t(const Color(0xFFBE185D), 4),
  );
  for (var y = -26.0; y < -8; y += 4) {
    canvas.drawLine(
      Offset(-2.4, y),
      Offset(2.4, y),
      _t(const Color(0xFFFBCFE8), 1),
    );
  }
  canvas.restore();
}

// --- Ballena y tortuga marina ---

/// Dibujos provisionales de la ballena y la tortuga marina.
class PintorAnimalMarino extends CustomPainter {
  const PintorAnimalMarino(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    id == 'ballena' ? _ballena(canvas) : _tortuga(canvas);
    canvas.restore();
  }

  void _ballena(Canvas canvas) {
    // Ola debajo.
    canvas.drawPath(
      Path()
        ..moveTo(4, 84)
        ..quadraticBezierTo(20, 78, 36, 84)
        ..quadraticBezierTo(52, 90, 68, 84)
        ..quadraticBezierTo(84, 78, 96, 84),
      _t(const Color(0xFF7DD3FC), 3),
    );
    final cuerpo = Path()
      ..moveTo(4, 56)
      ..cubicTo(4, 36, 30, 30, 54, 38)
      ..cubicTo(70, 43, 80, 50, 86, 50)
      ..lineTo(94, 36)
      ..quadraticBezierTo(98, 46, 92, 54)
      ..quadraticBezierTo(100, 62, 96, 70)
      ..lineTo(86, 58)
      ..cubicTo(74, 66, 54, 74, 32, 74)
      ..cubicTo(14, 74, 4, 68, 4, 56)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4B6584), Color(0xFF2F4058)],
        ).createShader(const Rect.fromLTRB(0, 30, 100, 76)),
    );
    // Garganta con surcos.
    final garganta = Path()
      ..moveTo(6, 60)
      ..cubicTo(14, 74, 36, 76, 56, 68)
      ..cubicTo(40, 70, 18, 68, 6, 60)
      ..close();
    canvas.drawPath(garganta, _r(const Color(0xFFE2E8F0)));
    for (var x = 12.0; x < 52; x += 5) {
      canvas.drawLine(
        Offset(x, 64 + (x - 12) * .05),
        Offset(x + 6, 68 + (x - 12) * .04),
        _t(const Color(0xFF94A3B8), .9),
      );
    }
    canvas.drawPath(cuerpo, _t(const Color(0xFF0F172A), 1.8));
    // Aleta larga.
    final aleta = Path()
      ..moveTo(34, 66)
      ..cubicTo(30, 78, 36, 88, 48, 88)
      ..cubicTo(44, 80, 44, 72, 42, 66)
      ..close();
    canvas.drawPath(aleta, _r(const Color(0xFF2F4058)));
    canvas.drawPath(aleta, _t(const Color(0xFF0F172A), 1.4));
    // Ojo y boca.
    canvas.drawPath(
      Path()
        ..moveTo(5, 58)
        ..quadraticBezierTo(16, 62, 26, 58),
      _t(const Color(0xFF0F172A), 1.4),
    );
    canvas.drawCircle(const Offset(22, 54), 2.2, _r(Colors.white));
    canvas.drawCircle(
      const Offset(22.4, 54.2),
      1.2,
      _r(const Color(0xFF0F172A)),
    );
    // Espiráculo y su chorro en V.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(30, 34), width: 6, height: 2),
      _r(const Color(0xFF0F172A)),
    );
    for (final lado in const [-1.0, 1.0]) {
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset(30 + lado * i * 2.4, 30 - i * 5),
          1.6 + i * .5,
          _r(const Color(0xFF7DD3FC)),
        );
      }
    }
  }

  void _tortuga(Canvas canvas) {
    const piel = Color(0xFF8DB33A);
    const borde = Color(0xFF365314);
    // Aletas.
    for (final (x, y, giro, largo) in const [
      (36.0, 40.0, -2.2, 34.0),
      (40.0, 66.0, 2.5, 30.0),
      (72.0, 42.0, -.9, 18.0),
      (72.0, 64.0, .9, 16.0),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(giro);
      final aleta = Path()
        ..moveTo(0, -5)
        ..quadraticBezierTo(largo * .7, -8, largo, 0)
        ..quadraticBezierTo(largo * .6, 6, 0, 5)
        ..close();
      canvas.drawPath(aleta, _r(piel));
      canvas.drawPath(aleta, _t(borde, 1.4));
      canvas.restore();
    }
    // Cabeza.
    final cabeza = Rect.fromCenter(
      center: const Offset(18, 52),
      width: 20,
      height: 16,
    );
    canvas.drawOval(cabeza, _r(piel));
    canvas.drawOval(cabeza, _t(borde, 1.4));
    canvas.drawCircle(const Offset(14, 49), 2, _r(Colors.white));
    canvas.drawCircle(const Offset(13.6, 49), 1.1, _r(const Color(0xFF1C1917)));
    canvas.drawCircle(const Offset(9, 51), .8, _r(const Color(0xFF1C1917)));
    // Caparazón con placas.
    final concha = Rect.fromCenter(
      center: const Offset(56, 53),
      width: 58,
      height: 38,
    );
    canvas.drawOval(concha, _r(const Color(0xFF6B4F1D)));
    canvas.save();
    canvas.clipPath(Path()..addOval(concha));
    final placa = _r(const Color(0xFF8B6B2E));
    final linea = _t(const Color(0xFF3F2E10), 1.2);
    for (final (x, y) in const [
      (44.0, 46.0),
      (56.0, 44.0),
      (68.0, 46.0),
      (50.0, 58.0),
      (62.0, 58.0),
    ]) {
      final hex = Path();
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final p = Offset(x + math.cos(a) * 6.4, y + math.sin(a) * 6);
        i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
      }
      hex.close();
      canvas.drawPath(hex, placa);
      canvas.drawPath(hex, linea);
    }
    canvas.restore();
    canvas.drawOval(concha, _t(const Color(0xFF3F2E10), 1.8));
    // Burbujas.
    for (final (x, y, r) in const [(8.0, 36.0, 2.0), (12.0, 28.0, 1.4)]) {
      canvas.drawCircle(Offset(x, y), r, _t(const Color(0xFF38BDF8), 1));
    }
  }

  @override
  bool shouldRepaint(PintorAnimalMarino old) => old.id != id;
}
