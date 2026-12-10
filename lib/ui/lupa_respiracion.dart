import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

// Dibujos de respaldo de «¿Cómo respira?» y flechas sobre la lupa de la trucha.
// Dibujos con código de «¿Cómo respira?»: lo que enseña la lupa de cada
// animal, el dibujo de cada caja y la ballena y la tortuga marina. La lupa y
// las cajas se quedan con código porque se mueven; la ballena y la tortuga
// son provisionales hasta que llegue su arte (docs/ilustraciones-pendientes.md).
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

/// Una flecha de [a] a [b] (recta o curva), con un borde blanco para que se
/// vea sobre cualquier fondo.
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
  final desde = curva ?? a;
  final d = (b - desde) / (b - desde).distance;
  final n = Offset(-d.dy, d.dx);
  final p = grosor * 1.9;
  final punta = Path()
    ..moveTo(b.dx + d.dx * p, b.dy + d.dy * p)
    ..lineTo(b.dx - d.dx * p + n.dx * p, b.dy - d.dy * p + n.dy * p)
    ..lineTo(b.dx - d.dx * p - n.dx * p, b.dy - d.dy * p - n.dy * p)
    ..close();
  final borde = _t(Colors.white, grosor + 2.2);
  canvas.drawPath(camino, borde);
  canvas.drawPath(punta, borde);
  canvas.drawPath(camino, _t(color, grosor));
  canvas.drawPath(punta, _r(color));
  canvas.drawPath(punta, _t(color, .6));
}

/// Una nubecita de vaho o de chorro.
void _nube(Canvas canvas, Offset c, double r, {double opacidad = 1}) {
  const bultos = [
    (0.0, 0.0, 1.0),
    (-.8, .25, .7),
    (.8, .2, .75),
    (-.3, -.55, .7),
    (.4, -.5, .65),
  ];
  for (final (dx, dy, f) in bultos) {
    canvas.drawCircle(
      c + Offset(dx, dy) * r,
      r * f + .9,
      _r(Color.fromRGBO(148, 163, 184, .7 * opacidad)),
    );
  }
  for (final (dx, dy, f) in bultos) {
    canvas.drawCircle(
      c + Offset(dx, dy) * r,
      r * f,
      _r(Color.fromRGBO(248, 250, 252, opacidad)),
    );
  }
}

/// Una bolita de oxígeno con su nombre.
void _o2(Canvas canvas, Offset c, {double r = 3.6}) {
  canvas.drawCircle(c, r + .8, _r(Colors.white));
  canvas.drawCircle(c, r, _r(const Color(0xFF0EA5E9)));
  final texto = TextPainter(
    text: TextSpan(
      text: 'O2',
      style: TextStyle(
        fontSize: r * 1.15,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  texto.paint(canvas, c - Offset(texto.width / 2, texto.height / 2));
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
        builder: (context, t, _) {
          final respaldo = CustomPaint(
            painter: PintorLupaRespira(organo: organo, animal: animal, t: t),
          );
          if (animal.isEmpty) return respaldo;
          if (animal == 'trucha-arroyo') return _TruchaConFlujo(t: t);
          return Transform.scale(
            scale: .96 + .04 * Curves.easeOut.transform(t),
            child: ClipOval(
              child: IlustracionEstatica(
                grupo: 'lupa',
                id: 'respira-$animal',
                respaldo: respaldo,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// El mismo corte de branquias que ya usa el juego, con el flujo de agua.
class _TruchaConFlujo extends StatelessWidget {
  const _TruchaConFlujo({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2FE), Color(0xFF7DD3FC)],
        ),
      ),
      child: CustomPaint(
        foregroundPainter: _PintorFlujoTrucha(t),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Image.asset(
            'assets/ilustraciones/retos/resp-branquias.webp',
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            frameBuilder: aparicionSuave,
          ),
        ),
      ),
    ),
  );
}

class _PintorFlujoTrucha extends CustomPainter {
  const _PintorFlujoTrucha(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    _escalar(canvas, size);
    final ajuste = t < 1 ? 2 * math.sin(t * math.pi) : 0.0;
    const color = Color(0xFF0369A1);
    _flecha(canvas, Offset(5 - ajuste, 55), const Offset(19, 52), color);
    _flecha(
      canvas,
      const Offset(74, 66),
      Offset(91 + ajuste, 61),
      color,
      curva: const Offset(85, 67),
    );
  }

  @override
  bool shouldRepaint(_PintorFlujoTrucha oldDelegate) => oldDelegate.t != t;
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

  /// Delfín o ballena asomando del agua: por el agujero de lo alto de la
  /// cabeza sale el chorro de aire.
  void _espiraculo(Canvas canvas) {
    final ballena = animal == 'ballena';
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 70),
      const Color(0xFF7DD3FC),
      const Color(0xFFE0F2FE),
    );
    final piel = ballena ? const Color(0xFF3F4C5E) : const Color(0xFF7489A6);
    final cuerpo = Path();
    if (ballena) {
      cuerpo
        ..moveTo(-4, 70)
        ..cubicTo(4, 54, 20, 46, 40, 45)
        ..cubicTo(60, 44, 74, 48, 80, 50)
        ..lineTo(84, 43)
        ..quadraticBezierTo(87, 47, 90, 52)
        ..cubicTo(96, 54, 102, 58, 106, 62)
        ..lineTo(106, 90)
        ..lineTo(-4, 90)
        ..close();
    } else {
      cuerpo
        ..moveTo(8, 63)
        ..quadraticBezierTo(14, 59, 22, 58)
        ..cubicTo(24, 48, 32, 44, 42, 44)
        ..cubicTo(50, 44, 56, 45, 60, 46)
        ..cubicTo(62, 38, 66, 31, 72, 27)
        ..cubicTo(71, 34, 72, 42, 76, 49)
        ..cubicTo(86, 52, 98, 58, 106, 64)
        ..lineTo(106, 90)
        ..lineTo(8, 90)
        ..close();
    }
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(piel, Colors.white, .25)!, piel],
        ).createShader(const Rect.fromLTRB(0, 28, 100, 72)),
    );
    canvas.drawPath(cuerpo, _t(const Color(0xFF1E293B), 1.6));
    // Boca, ojo y brillo.
    if (ballena) {
      canvas.drawPath(
        Path()
          ..moveTo(0, 64)
          ..quadraticBezierTo(12, 60, 22, 64),
        _t(const Color(0xFF1E293B), 1.4),
      );
      canvas.drawCircle(const Offset(24, 59), 1.8, _r(const Color(0xFF0F172A)));
    } else {
      canvas.drawLine(
        const Offset(9, 63),
        const Offset(24, 62),
        _t(const Color(0xFF1E293B), 1.3),
      );
      _ojo(canvas, const Offset(29, 55), 2.4);
    }
    canvas.drawPath(
      Path()
        ..moveTo(ballena ? 14 : 28, ballena ? 54 : 48)
        ..quadraticBezierTo(40, 44, 54, 47),
      _t(const Color(0x66FFFFFF), 2.4),
    );
    // Agujero: uno en el delfín y dos en la ballena.
    final abierto = .7 + _p * .8;
    final agujeros = ballena ? const [34.0, 40.0] : const [42.0];
    final y = ballena ? 45.0 : 44.6;
    for (final x in agujeros) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 1.7 * abierto),
        _r(const Color(0xFF0F172A)),
      );
    }
    // El chorro: el aire que sale, con gotitas.
    final alto = 8 + _p * 26;
    for (final x in agujeros) {
      final lado = ballena ? (x < 37 ? -1.0 : 1.0) : 0.0;
      for (var i = 0; i < 6; i++) {
        final f = i / 5;
        _nube(
          canvas,
          Offset(x + lado * f * alto * .5, y - 3 - f * alto),
          1.6 + f * 3.4,
          opacidad: .95 - f * .2,
        );
      }
    }
    _agua(canvas, 70);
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
      Offset(70, 20 - entra * 4),
      const Offset(84, 40),
      const Color(0xFF0369A1),
      curva: const Offset(86, 22),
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
      const Color(0xFFBFDBFE),
      const Color(0xFFF1F5F9),
    );
    for (final (x, y) in const [
      (20.0, 16.0),
      (34.0, 8.0),
      (88.0, 76.0),
      (16.0, 74.0),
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
    final pico = Path()
      ..moveTo(48, 40)
      ..quadraticBezierTo(66, 40, 78, 48)
      ..quadraticBezierTo(66, 51, 50, 52)
      ..close();
    canvas.drawPath(pico, _r(const Color(0xFF292524)));
    canvas.drawPath(
      Path()
        ..moveTo(50, 49.5)
        ..quadraticBezierTo(64, 50, 76, 48.6)
        ..quadraticBezierTo(64, 53, 50, 53)
        ..close(),
      _r(const Color(0xFFF97316)),
    );
    // Los agujeritos del pico.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(57, 43.6), width: 5, height: 1.8),
      _r(const Color(0xFFE5E7EB)),
    );
    // El vaho que sale al respirar, en nubecitas.
    final v = .35 + _p * .65;
    for (var i = 0; i < 3; i++) {
      final f = i / 2;
      _nube(
        canvas,
        Offset(68 + f * 8 * v, 36 - f * 16 * v),
        2.6 + f * 3.6 * v,
        opacidad: 1 - f * .25,
      );
    }
  }

  /// Murciélago: hocico con dos orificios y pecho que sube y baja al
  /// respirar, con las alas plegadas.
  void _murcielago(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFF1E1B4B),
      const Color(0xFF3730A3),
    );
    canvas.drawCircle(const Offset(80, 20), 8, _r(const Color(0xFFFEF9C3)));
    canvas.drawCircle(const Offset(84, 17), 7, _r(const Color(0xFF26235A)));
    for (final (x, y) in const [
      (16.0, 20.0),
      (30.0, 12.0),
      (62.0, 14.0),
      (90.0, 50.0),
    ]) {
      canvas.drawCircle(Offset(x, y), .9, _r(Colors.white));
    }
    const pelo = Color(0xFF6B4F3A);
    const membrana = Color(0xFF2E2118);
    // Alas plegadas a los lados, con los dedos marcados.
    for (final lado in const [-1.0, 1.0]) {
      final ala = Path()
        ..moveTo(50 + lado * 14, 56)
        ..quadraticBezierTo(50 + lado * 40, 52, 50 + lado * 42, 104)
        ..lineTo(50 + lado * 18, 104)
        ..close();
      canvas.drawPath(ala, _r(membrana));
      for (final f in const [.45, .7]) {
        canvas.drawLine(
          Offset(50 + lado * 16, 58),
          Offset(50 + lado * (18 + 22 * f), 104),
          _t(const Color(0xFF4A3628), 1.1),
        );
      }
    }
    // Pecho que se hincha.
    final pecho = Rect.fromCenter(
      center: const Offset(50, 84),
      width: 32 + _p * 6,
      height: 42 + _p * 4,
    );
    canvas.drawOval(pecho, _r(pelo));
    for (var i = 0; i < 4; i++) {
      final y = 74.0 + i * 6;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(50, y), width: 16 + _p * 4, height: 5),
        .3,
        math.pi - .6,
        false,
        _t(const Color(0xFF8B6B4F), 1),
      );
    }
    // Rayitas de que el pecho se mueve.
    for (final lado in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(50 + lado * (21 + i * 4 + _p * 3), 82),
            width: 5,
            height: 12,
          ),
          lado < 0 ? math.pi * .6 : -math.pi * .4,
          math.pi * .8,
          false,
          _t(const Color(0xFFFDE68A), 1.3),
        );
      }
    }
    // Orejas grandes y puntiagudas.
    for (final lado in const [-1.0, 1.0]) {
      final oreja = Path()
        ..moveTo(50 + lado * 4, 36)
        ..quadraticBezierTo(50 + lado * 10, 20, 50 + lado * 24, 14)
        ..quadraticBezierTo(50 + lado * 22, 30, 50 + lado * 14, 40)
        ..close();
      canvas.drawPath(oreja, _r(pelo));
      canvas.drawPath(
        Path()
          ..moveTo(50 + lado * 7, 34)
          ..quadraticBezierTo(50 + lado * 11, 23, 50 + lado * 21, 18)
          ..quadraticBezierTo(50 + lado * 19, 30, 50 + lado * 13, 36)
          ..close(),
        _r(const Color(0xFFD9A08B)),
      );
    }
    // Cabeza.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 46), width: 28, height: 24),
      _r(pelo),
    );
    _ojo(canvas, const Offset(44, 43), 2.2);
    _ojo(canvas, const Offset(56, 43), 2.2);
    // Hocico chato y oscuro, con dos orificios.
    canvas.drawPath(
      Path()
        ..moveTo(50, 46)
        ..quadraticBezierTo(56, 48, 54, 53)
        ..lineTo(46, 53)
        ..quadraticBezierTo(44, 48, 50, 46)
        ..close(),
      _r(const Color(0xFF3B2A1E)),
    );
    canvas.drawCircle(const Offset(48, 51), 1, _r(const Color(0xFF0F0A06)));
    canvas.drawCircle(const Offset(52, 51), 1, _r(const Color(0xFF0F0A06)));
    // Boca con los dientecitos.
    canvas.drawLine(
      const Offset(46, 56),
      const Offset(54, 56),
      _t(const Color(0xFF1C1917), 1),
    );
    for (final x in const [47.5, 52.5]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - .8, 56)
          ..lineTo(x, 58)
          ..lineTo(x + .8, 56)
          ..close(),
        _r(Colors.white),
      );
    }
    _flecha(
      canvas,
      Offset(72, 62 + _p * 2),
      const Offset(55, 51.5),
      const Color(0xFF0EA5E9),
      grosor: 1.8,
      curva: const Offset(68, 50),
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
      ..moveTo(20, 50)
      ..cubicTo(24, 30, 46, 24, 70, 26)
      ..lineTo(106, 26)
      ..lineTo(106, 78)
      ..lineTo(70, 76)
      ..cubicTo(46, 76, 24, 70, 20, 50)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lomo, const Color(0xFFCBD5E1), panza],
        ).createShader(const Rect.fromLTRB(0, 26, 100, 78)),
    );
    // Escamas.
    for (var x = 72.0; x < 100; x += 6) {
      for (var y = 34.0; y < 74; y += 6) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x + (((y - 34) ~/ 6).isOdd ? 3.0 : 0.0), y),
            width: 6,
            height: 6,
          ),
          -math.pi / 2,
          math.pi,
          false,
          _t(const Color(0x66FFFFFF), .9),
        );
      }
    }
    if (manchas) {
      for (final (x, y) in const [
        (80.0, 34.0),
        (90.0, 44.0),
        (84.0, 56.0),
        (94.0, 32.0),
      ]) {
        canvas.drawCircle(Offset(x, y), 1.5, _r(const Color(0xFF1F2937)));
      }
    }
    // Las láminas rojas, que asoman bajo la tapa.
    final abre = .35 + _p * .65;
    for (var i = 0; i < 4; i++) {
      final x = 52.0 + i * 3;
      for (var y = 38.0; y < 66; y += 2.4) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 2.4 + abre * 2, y + .7),
          _t(const Color(0xFFDC2626), 1.1),
        );
      }
    }
    canvas.drawPath(cuerpo, _t(const Color(0xFF0F172A), 1.6));
    // Boca abierta.
    final boca = 2.5 + _p * 2.5;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(21.5, 51),
        width: 4,
        height: boca * 2,
      ),
      _r(const Color(0xFF7F1D1D)),
    );
    _ojo(canvas, const Offset(33, 43), 4.4);
    // La tapa de las branquias, que se abre.
    canvas.save();
    canvas.translate(46, 51);
    canvas.rotate(-abre * .3);
    final tapa = Path()
      ..moveTo(0, -18)
      ..quadraticBezierTo(12 - abre * 3, -9, 11 - abre * 3, 0)
      ..quadraticBezierTo(12 - abre * 3, 11, 0, 18)
      ..quadraticBezierTo(-3, 0, 0, -18)
      ..close();
    canvas.drawPath(tapa, _r(Color.lerp(lomo, Colors.white, .5)!));
    canvas.drawPath(tapa, _t(const Color(0xFF0F172A), 1.5));
    canvas.restore();
    // El agua entra por la boca y sale por detrás de la tapa.
    const agua = Color(0xFF0369A1);
    _flecha(
      canvas,
      Offset(5 + _p * 3, 44),
      const Offset(16, 49),
      agua,
      grosor: 2.6,
    );
    _flecha(
      canvas,
      Offset(5 + _p * 3, 58),
      const Offset(16, 53),
      agua,
      grosor: 2.6,
    );
    _flecha(
      canvas,
      const Offset(58, 68),
      Offset(70 + _p * 4, 88),
      agua,
      grosor: 2.6,
      curva: const Offset(58, 84),
    );
    _burbuja(canvas, Offset(80 + _p * 3, 88), 2);
  }

  /// Caballito de mar: no parece un pez, pero detrás de la cabeza tiene una
  /// abertura por la que sale el agua que entra por el hocico.
  void _caballito(Canvas canvas) {
    _fondoAgua(canvas);
    canvas.drawPath(
      Path()
        ..moveTo(12, 104)
        ..quadraticBezierTo(4, 70, 18, 44)
        ..quadraticBezierTo(12, 72, 22, 104),
      _r(const Color(0xFF4D7C0F)),
    );
    const piel = Color(0xFFF59E0B);
    const borde = Color(0xFF92400E);
    // Cabeza y cuerpo de una pieza, con el hocico en tubo.
    final cuerpo = Path()
      ..moveTo(26, 34)
      ..lineTo(44, 30)
      ..cubicTo(46, 20, 56, 14, 64, 18)
      ..cubicTo(72, 22, 72, 34, 68, 42)
      ..cubicTo(74, 52, 76, 70, 66, 84)
      ..cubicTo(62, 92, 60, 98, 60, 104)
      ..lineTo(42, 104)
      ..cubicTo(44, 92, 52, 84, 54, 72)
      ..cubicTo(55, 60, 52, 50, 50, 44)
      ..lineTo(44, 41)
      ..lineTo(26, 40)
      ..quadraticBezierTo(24, 37, 26, 34)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFBBF24), piel, Color(0xFFD97706)],
        ).createShader(const Rect.fromLTRB(26, 0, 76, 0)),
    );
    // Anillos del cuerpo.
    for (var y = 50.0; y < 102; y += 5.5) {
      final izquierda = y < 72 ? 52 + (y - 50) * .1 : 54 - (y - 72) * .35;
      final derecha = y < 72 ? 70 + (y - 50) * .2 : 74 - (y - 72) * .4;
      canvas.drawLine(
        Offset(izquierda, y),
        Offset(derecha, y + 1.2),
        _t(borde, 1),
      );
    }
    canvas.drawPath(cuerpo, _t(borde, 1.6));
    // Boquita en la punta del hocico.
    canvas.drawLine(const Offset(26, 37), const Offset(29, 37), _t(borde, 1.2));
    // Corona de pinchos.
    for (final (x, y) in const [(57.0, 15.0), (62.0, 13.0), (67.0, 16.0)]) {
      canvas.drawCircle(Offset(x, y), 2, _r(const Color(0xFFD97706)));
      canvas.drawCircle(Offset(x, y), 2, _t(borde, .8));
    }
    _ojo(canvas, const Offset(58, 27), 3.4);
    // La abertura de las branquias detrás de la cabeza.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(66, 37), width: 7, height: 9),
      -math.pi / 2,
      math.pi,
      false,
      _t(borde, 1.8),
    );
    for (var y = 34.5; y < 40; y += 1.8) {
      canvas.drawLine(
        Offset(67, y),
        Offset(69, y),
        _t(const Color(0xFFDC2626), 1),
      );
    }
    const agua = Color(0xFF0369A1);
    _flecha(
      canvas,
      Offset(8 + _p * 3, 37),
      const Offset(21, 37),
      agua,
      grosor: 2.4,
    );
    _flecha(
      canvas,
      const Offset(71, 40),
      Offset(84 + _p * 3, 52),
      agua,
      grosor: 2.4,
      curva: const Offset(82, 38),
    );
  }

  /// Pulpo: el agua entra en su cuerpo por una abertura junto a los ojos,
  /// pasa por las branquias de dentro y sale con fuerza por un tubo (el
  /// sifón).
  void _pulpo(Canvas canvas) {
    _fondoAgua(canvas);
    canvas.drawPath(
      Path()
        ..moveTo(-4, 104)
        ..quadraticBezierTo(30, 84, 64, 94)
        ..quadraticBezierTo(84, 86, 104, 96)
        ..lineTo(104, 104)
        ..close(),
      _r(const Color(0xFF78716C)),
    );
    const piel = Color(0xFFE76F51);
    const borde = Color(0xFF9A3412);
    // Brazos con ventosas.
    for (var i = 0; i < 5; i++) {
      final x = 26.0 + i * 11;
      final brazo = Path()
        ..moveTo(x, 66)
        ..quadraticBezierTo(x - 8 + i * 3, 82, x - 6 + i * 6, 98);
      canvas.drawPath(brazo, _t(borde, 7.4));
      canvas.drawPath(brazo, _t(piel, 5.6));
      for (final m in brazo.computeMetrics()) {
        for (var d = 6.0; d < m.length; d += 5) {
          final tg = m.getTangentForOffset(d)!;
          canvas.drawCircle(
            tg.position + Offset(tg.vector.dy, -tg.vector.dx) * 1.6,
            1,
            _r(const Color(0xFFFED7AA)),
          );
        }
      }
    }
    // El cuerpo (manto), que se hincha al llenarse de agua.
    final hinchado = 1 + _p * .07;
    canvas.save();
    canvas.translate(48, 38);
    canvas.scale(hinchado);
    final manto = Path()
      ..moveTo(-20, 18)
      ..cubicTo(-28, 0, -20, -24, 2, -24)
      ..cubicTo(24, -24, 30, 0, 20, 18)
      ..close();
    canvas.drawPath(manto, _r(piel));
    for (final (x, y, r) in const [
      (-10.0, -12.0, 2.4),
      (6.0, -16.0, 2.0),
      (12.0, 0.0, 2.2),
      (-4.0, 2.0, 1.8),
    ]) {
      canvas.drawCircle(Offset(x, y), r, _r(const Color(0xFFC2410C)));
    }
    canvas.drawPath(manto, _t(borde, 1.6));
    canvas.restore();
    // Cabeza con los ojos.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 62), width: 42, height: 14),
      _r(piel),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 62), width: 42, height: 14),
      _t(borde, 1.4),
    );
    for (final x in const [38.0, 58.0]) {
      canvas.drawCircle(Offset(x, 60), 3.6, _r(const Color(0xFFFEF3C7)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 60), width: 4.6, height: 1.6),
          const Radius.circular(1),
        ),
        _r(const Color(0xFF1C1917)),
      );
    }
    // Abertura del manto por donde entra el agua.
    canvas.drawPath(
      Path()
        ..moveTo(24, 54)
        ..quadraticBezierTo(28, 58, 30, 56),
      _t(const Color(0xFF7C2D12), 2),
    );
    // Sifón y el chorro de agua.
    final sifon = Path()
      ..moveTo(66, 58)
      ..lineTo(78, 56)
      ..lineTo(79, 62)
      ..lineTo(66, 64)
      ..close();
    canvas.drawPath(sifon, _r(piel));
    canvas.drawPath(sifon, _t(borde, 1.4));
    const agua = Color(0xFF0369A1);
    _flecha(
      canvas,
      Offset(8, 46 - _p * 2),
      const Offset(23, 54),
      agua,
      grosor: 2.4,
      curva: const Offset(14, 54),
    );
    _flecha(
      canvas,
      const Offset(80, 59),
      Offset(93 + _p * 3, 58),
      agua,
      grosor: 2.6,
    );
    for (final (x, y, r) in const [(90.0, 52.0, 1.6), (94.0, 64.0, 1.2)]) {
      _burbuja(canvas, Offset(x, y), r);
    }
  }

  /// Renacuajo: a los lados de la cabeza, unos penachos rojos por donde
  /// toma el oxígeno del agua.
  void _renacuajo(Canvas canvas) {
    _fondoAgua(canvas);
    for (final (x, h) in const [(12.0, 50.0), (88.0, 40.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 3, 104)
          ..quadraticBezierTo(x - 6, 104 - h / 2, x, 104 - h)
          ..quadraticBezierTo(x + 2, 104 - h / 2, x + 3, 104),
        _r(const Color(0xFF4D7C0F)),
      );
    }
    const piel = Color(0xFF57534E);
    // Cola con su aleta transparente.
    final cola = Path()
      ..moveTo(60, 46)
      ..quadraticBezierTo(80, 34 + _p * 6, 102, 44)
      ..quadraticBezierTo(82, 64 - _p * 6, 60, 62)
      ..close();
    canvas.drawPath(cola, _r(const Color(0xAAA8A29E)));
    canvas.drawPath(cola, _t(piel, 1.2));
    canvas.drawLine(const Offset(60, 54), Offset(98, 46 + _p * 2), _t(piel, 3));
    // Penachos de branquias a los lados de la cabeza.
    for (final (x, y, s) in const [(50.0, 38.0, -1.0), (50.0, 70.0, 1.0)]) {
      for (var i = 0; i < 3; i++) {
        final base = Offset(x + i * 2.5, y - s * 2);
        final punta = base + Offset(4 + i * 3.0, s * (9 + i * 1.5 + _p * 2));
        canvas.drawLine(base, punta, _t(const Color(0xFFDC2626), 1.8));
        for (var f = .25; f < 1; f += .18) {
          final p = Offset.lerp(base, punta, f)!;
          canvas.drawLine(
            p,
            p + const Offset(2.6, 0),
            _t(const Color(0xFFF87171), 1),
          );
          canvas.drawLine(
            p,
            p + const Offset(-2.2, 0),
            _t(const Color(0xFFF87171), 1),
          );
        }
      }
    }
    // Cabeza redonda.
    final cabeza = Rect.fromCenter(
      center: const Offset(40, 54),
      width: 44,
      height: 34,
    );
    canvas.drawOval(cabeza, _r(piel));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(38, 61), width: 28, height: 12),
      _r(const Color(0xFF8A817C)),
    );
    canvas.drawOval(cabeza, _t(const Color(0xFF292524), 1.2));
    _ojo(canvas, const Offset(28, 48), 3.4);
    canvas.drawCircle(const Offset(19, 56), 1.8, _r(const Color(0xFF1C1917)));
    const agua = Color(0xFF0369A1);
    _flecha(
      canvas,
      Offset(4 + _p * 2, 56),
      const Offset(15, 56),
      agua,
      grosor: 2.2,
    );
    for (final (x, y) in const [(68.0, 24.0), (70.0, 84.0)]) {
      _burbuja(canvas, Offset(x, y - _p * 3), 1.8);
    }
  }

  /// Cangrejo: al levantar el borde del caparazón se ven, encima de las
  /// patas, unos penachos blandos y mojados.
  void _cangrejo(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFE0F2FE),
      const Color(0xFFFDE68A),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 86, 100, 100),
      _r(const Color(0xFFFCD34D)),
    );
    const naranja = Color(0xFFEA580C);
    const borde = Color(0xFF9A3412);
    // Patas, con sus articulaciones.
    for (var i = 0; i < 4; i++) {
      final x = 30.0 + i * 13;
      final pata = Path()
        ..moveTo(x, 62)
        ..lineTo(x + 6, 74)
        ..lineTo(x + 2, 92);
      canvas.drawPath(pata, _t(borde, 5.6));
      canvas.drawPath(pata, _t(naranja, 4));
    }
    // Pinza delante.
    final pinza = Path()
      ..moveTo(18, 58)
      ..quadraticBezierTo(6, 62, 8, 74)
      ..quadraticBezierTo(14, 70, 16, 74)
      ..quadraticBezierTo(22, 66, 18, 58)
      ..close();
    canvas.drawPath(pinza, _r(naranja));
    canvas.drawPath(pinza, _t(borde, 1.4));
    // Cuerpo de debajo, claro.
    canvas.drawOval(
      const Rect.fromLTRB(16, 50, 92, 70),
      _r(const Color(0xFFFFEDD5)),
    );
    canvas.drawOval(const Rect.fromLTRB(16, 50, 92, 70), _t(borde, 1.2));
    // Penachos de branquias, en fila sobre las patas.
    for (var i = 0; i < 5; i++) {
      final base = Offset(32.0 + i * 11, 60);
      final punta = Offset(28.0 + i * 11, 44 - _p * 4);
      canvas.drawLine(base, punta, _t(const Color(0xFFBE185D), 1.6));
      for (var f = .15; f < 1; f += .13) {
        final p = Offset.lerp(base, punta, f)!;
        final largo = 4.4 * math.sin(f * math.pi) + 1;
        canvas.drawLine(
          p,
          p + Offset(-largo, -1.2),
          _t(const Color(0xFFF472B6), 1.1),
        );
        canvas.drawLine(
          p,
          p + Offset(largo, -1.2),
          _t(const Color(0xFFF472B6), 1.1),
        );
      }
    }
    for (final (x, y) in const [(40.0, 52.0), (63.0, 50.0), (80.0, 54.0)]) {
      _gota(canvas, Offset(x, y), 1.8);
    }
    // Borde del caparazón levantado, con los ojos en sus palitos.
    final alzado = 4 + _p * 6;
    final caparazon = Path()
      ..moveTo(10, 42 - alzado)
      ..cubicTo(14, 14 - alzado, 86, 14 - alzado, 96, 42 - alzado)
      ..quadraticBezierTo(54, 48 - alzado, 10, 42 - alzado)
      ..close();
    canvas.drawPath(
      caparazon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF97316), Color(0xFFC2410C)],
        ).createShader(Rect.fromLTRB(0, 14 - alzado, 100, 44 - alzado)),
    );
    for (final (x, y) in const [(36.0, 30.0), (54.0, 26.0), (72.0, 30.0)]) {
      canvas.drawCircle(
        Offset(x, y - alzado),
        2.2,
        _r(const Color(0xFFFDBA74)),
      );
    }
    canvas.drawPath(caparazon, _t(borde, 1.6));
    for (final x in const [32.0, 42.0]) {
      canvas.drawLine(
        Offset(x, 28 - alzado),
        Offset(x - 3, 22 - alzado),
        _t(borde, 2),
      );
      canvas.drawCircle(
        Offset(x - 3, 21 - alzado),
        2.6,
        _r(const Color(0xFF1C1917)),
      );
      canvas.drawCircle(Offset(x - 3.8, 20.2 - alzado), .8, _r(Colors.white));
    }
    // Flecha: el borde se levanta.
    _flecha(
      canvas,
      Offset(86, 54),
      Offset(86, 44 - alzado),
      const Color(0xFF9A3412),
      grosor: 1.8,
    );
  }

  /// Insecto de perfil: en cada anillo del abdomen, un agujerito por el que
  /// entra el aire. El abdomen se hincha y se deshincha.
  void _insecto(Canvas canvas) {
    final abeja = animal == 'abeja-colmena';
    final mariposa = animal == 'mariposa-flor';
    final (fondo, piel, raya) = abeja
        ? (
            const Color(0xFFFEF9C3),
            const Color(0xFFFACC15),
            const Color(0xFF1C1917),
          )
        : mariposa
        ? (
            const Color(0xFFFCE7F3),
            const Color(0xFF57534E),
            const Color(0xFF1C1917),
          )
        : (
            const Color(0xFFECFCCB),
            const Color(0xFF84CC16),
            const Color(0xFF3F6212),
          );
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      fondo,
      Colors.white,
    );
    final hinchado = 1 + _p * .12;
    // Alas por encima.
    if (mariposa) {
      final trasera = Path()
        ..moveTo(44, 48)
        ..cubicTo(52, 30, 74, 24, 80, 32)
        ..cubicTo(82, 42, 64, 48, 46, 50)
        ..close();
      final delantera = Path()
        ..moveTo(36, 48)
        ..cubicTo(24, 22, 38, 6, 60, 10)
        ..cubicTo(68, 24, 56, 40, 44, 48)
        ..close();
      for (final ala in [trasera, delantera]) {
        canvas.drawPath(ala, _r(const Color(0xFFF97316)));
        canvas.drawPath(ala, _t(const Color(0xFF1C1917), 1.6));
      }
      canvas.drawLine(
        const Offset(38, 46),
        const Offset(52, 14),
        _t(const Color(0xFF1C1917), 1),
      );
      for (final (x, y) in const [(50.0, 16.0), (56.0, 22.0), (74.0, 32.0)]) {
        canvas.drawCircle(Offset(x, y), 2, _r(Colors.white));
      }
    } else {
      final ala = Path()
        ..moveTo(36, 44)
        ..cubicTo(50, 26, 82, 28, 96, 38)
        ..cubicTo(80, 42, 56, 44, 36, 46)
        ..close();
      canvas.drawPath(
        ala,
        _r(abeja ? const Color(0x99E0F2FE) : const Color(0xFFA3C76A)),
      );
      canvas.drawPath(ala, _t(abeja ? const Color(0xFF64748B) : raya, 1));
    }
    // Patas.
    for (final x in const [30.0, 38.0, 46.0]) {
      final pata = Path()
        ..moveTo(x, 58)
        ..lineTo(x - 4, 70)
        ..lineTo(x - 1, 82);
      canvas.drawPath(pata, _t(raya, 1.8));
    }
    if (!abeja && !mariposa) {
      // La pata saltadora del saltamontes.
      final salto = Path()
        ..moveTo(46, 54)
        ..lineTo(70, 40)
        ..lineTo(72, 44)
        ..lineTo(60, 76);
      canvas.drawPath(salto, _t(raya, 4.4));
      canvas.drawPath(salto, _t(piel, 2.8));
    }
    // Abdomen en anillos, con un agujerito en cada uno.
    for (var i = 0; i < 5; i++) {
      final x = 48.0 + i * 10;
      final alto = (22 - (i - 1.5).abs() * 2.4) * hinchado;
      final anillo = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x + 5, 58), width: 11, height: alto),
        const Radius.circular(5),
      );
      final color = abeja
          ? (i.isEven ? piel : raya)
          : Color.lerp(piel, Colors.white, i.isEven ? 0 : .12)!;
      canvas.drawRRect(anillo, _r(color));
      canvas.drawRRect(anillo, _t(raya, 1.2));
      final c = Offset(x + 5, 58 - alto * .12);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 4.6, height: 3.4),
        _r(const Color(0xFFFEF3C7)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 2.6, height: 1.8),
        _r(const Color(0xFF1C1917)),
      );
      if (i.isOdd) {
        _flecha(
          canvas,
          Offset(c.dx, c.dy + 22 - _p * 3),
          c + const Offset(0, 3.4),
          const Color(0xFF0369A1),
          grosor: 1.6,
        );
      }
    }
    // Tórax y cabeza.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(38, 54), width: 22, height: 18),
      _r(abeja ? const Color(0xFF92400E) : piel),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(38, 54), width: 22, height: 18),
      _t(raya, 1.2),
    );
    if (abeja) {
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          Offset(38 + math.cos(a) * 9, 54 + math.sin(a) * 7),
          Offset(38 + math.cos(a) * 11, 54 + math.sin(a) * 9),
          _t(const Color(0xFFB45309), 1),
        );
      }
    }
    final cabeza = Rect.fromCenter(
      center: const Offset(22, 52),
      width: 14,
      height: 16,
    );
    canvas.drawOval(cabeza, _r(abeja ? raya : piel));
    canvas.drawOval(cabeza, _t(raya, 1.2));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(20, 49), width: 6, height: 8),
      _r(abeja ? const Color(0xFF57534E) : const Color(0xFF292524)),
    );
    canvas.drawCircle(const Offset(19, 47.6), 1, _r(Colors.white));
    // Antenas.
    canvas.drawPath(
      Path()
        ..moveTo(20, 44)
        ..quadraticBezierTo(14, 30, mariposa ? 8 : 4, mariposa ? 26 : 30),
      _t(raya, 1.2),
    );
    if (mariposa) canvas.drawCircle(const Offset(8, 26), 1.6, _r(raya));
  }

  /// Lombriz: piel fina, siempre mojada, con anillos. No tiene nariz ni
  /// pulmones: el oxígeno entra por toda la piel.
  void _lombriz(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFF92400E),
      const Color(0xFF6B3410),
    );
    for (final (x, y, r) in const [
      (14.0, 16.0, 2.4),
      (82.0, 14.0, 1.8),
      (88.0, 84.0, 2.6),
      (22.0, 86.0, 1.6),
      (58.0, 90.0, 2.0),
      (44.0, 10.0, 1.4),
    ]) {
      canvas.drawCircle(Offset(x, y), r, _r(const Color(0xFF5B2C0C)));
    }
    final cuerpo = Path()
      ..moveTo(-6, 62)
      ..cubicTo(20, 38, 50, 74, 74, 48)
      ..quadraticBezierTo(86, 36, 106, 40);
    canvas.drawPath(cuerpo, _t(const Color(0xFFC2606A), 24));
    canvas.drawPath(cuerpo, _t(const Color(0xFFF4A3A8), 20));
    for (final m in cuerpo.computeMetrics()) {
      for (var d = 4.0; d < m.length; d += 4.2) {
        final tg = m.getTangentForOffset(d)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx) * 10;
        final cinturon = d > m.length * .38 && d < m.length * .5;
        canvas.drawLine(
          tg.position - n,
          tg.position + n,
          _t(
            cinturon ? const Color(0xFFB4535A) : const Color(0xFFD98189),
            cinturon ? 2.2 : 1,
          ),
        );
      }
      for (final f in const [.15, .55, .82]) {
        final tg = m.getTangentForOffset(m.length * f)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx) * 5;
        canvas.drawLine(
          tg.position - n - tg.vector * 4,
          tg.position - n + tg.vector * 4,
          _t(const Color(0xDDFFFFFF), 2),
        );
      }
      for (final f in const [.3, .68]) {
        final tg = m.getTangentForOffset(m.length * f)!;
        _gota(canvas, tg.position + Offset(-tg.vector.dy, tg.vector.dx) * 4, 2);
      }
    }
    // El oxígeno del aire de la tierra entra por la piel.
    for (final (x, y, dy) in const [
      (22.0, 24.0, 1.0),
      (54.0, 34.0, 1.0),
      (40.0, 86.0, -1.0),
      (80.0, 72.0, -1.0),
    ]) {
      final o = Offset(x, y);
      _o2(canvas, o);
      _flecha(
        canvas,
        o + Offset(0, dy * 5),
        o + Offset(0, dy * (12 + _p * 3)),
        const Color(0xFF0EA5E9),
        grosor: 1.6,
      );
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

  /// Caracol de huerta de perfil: junto al borde de la concha se abre y se
  /// cierra un agujero redondo por el que entra el aire.
  void _caracol(Canvas canvas) {
    _degradado(
      canvas,
      const Rect.fromLTRB(0, 0, 100, 100),
      const Color(0xFFDCFCE7),
      const Color(0xFFBBF7D0),
    );
    // Hoja de lechuga debajo.
    canvas.drawPath(
      Path()
        ..moveTo(-4, 84)
        ..quadraticBezierTo(50, 74, 104, 84)
        ..lineTo(104, 104)
        ..lineTo(-4, 104)
        ..close(),
      _r(const Color(0xFF65A30D)),
    );
    // El pie y la cabeza con los cuernos.
    const carne = Color(0xFFB8AFA6);
    const borde = Color(0xFF57534E);
    final cuerpo = Path()
      ..moveTo(92, 82)
      ..lineTo(26, 82)
      ..cubicTo(16, 82, 12, 74, 16, 66)
      ..cubicTo(18, 58, 26, 56, 30, 62)
      ..lineTo(40, 66)
      ..lineTo(92, 70)
      ..quadraticBezierTo(100, 76, 92, 82)
      ..close();
    canvas.drawPath(cuerpo, _r(carne));
    for (var x = 30.0; x < 92; x += 6) {
      canvas.drawLine(
        Offset(x, 72),
        Offset(x + 3, 80),
        _t(const Color(0xFF8A817C), .9),
      );
    }
    canvas.drawPath(cuerpo, _t(borde, 1.4));
    for (final (base, punta) in const [
      (Offset(20, 60), Offset(12, 40)),
      (Offset(24, 58), Offset(26, 38)),
    ]) {
      canvas.drawLine(base, punta, _t(carne, 3));
      canvas.drawLine(base, punta, _t(borde, .8));
      canvas.drawCircle(punta, 2.2, _r(const Color(0xFF44403C)));
    }
    _gota(canvas, const Offset(70, 86), 1.8);
    // Concha en espiral.
    const centro = Offset(64, 44);
    canvas.drawCircle(centro, 25, _r(const Color(0xFFD97706)));
    final espiral = Path();
    for (var a = 0.0; a < math.pi * 5; a += .1) {
      final r = 24 - a * 1.45;
      final p = centro + Offset(math.cos(a), math.sin(a)) * r;
      a == 0 ? espiral.moveTo(p.dx, p.dy) : espiral.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(espiral, _t(const Color(0xFF92400E), 1.8));
    canvas.drawCircle(centro, 25, _t(const Color(0xFF78350F), 2));
    // Borde del manto, bajo la concha, con el agujero que se abre.
    canvas.drawPath(
      Path()
        ..moveTo(38, 66)
        ..quadraticBezierTo(62, 74, 90, 68)
        ..lineTo(90, 72)
        ..quadraticBezierTo(62, 78, 38, 70)
        ..close(),
      _r(const Color(0xFFD6D3D1)),
    );
    final r = 1.6 + _p * 3;
    canvas.drawCircle(
      const Offset(46, 68),
      r + 1.4,
      _r(const Color(0xFF8A817C)),
    );
    canvas.drawCircle(const Offset(46, 68), r, _r(const Color(0xFF1C1917)));
    _flecha(
      canvas,
      Offset(34, 92 - _p * 2),
      const Offset(44, 72.5),
      const Color(0xFF0369A1),
      grosor: 2,
      curva: const Offset(36, 76),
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
