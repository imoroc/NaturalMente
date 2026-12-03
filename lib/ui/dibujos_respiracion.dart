import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/dibujos_vivo.dart';

/// Animales con dibujo detallado (con su ilustración si la hay).
const _detallados = {'delfin', 'pinguino', 'serpiente', 'rana'};

/// Un animal de «¿Cómo respira?». Usa los dibujos que ya hay en la app y,
/// para la ballena y la tortuga marina, un dibujo provisional hecho con
/// código (están en docs/ilustraciones-pendientes.md).
class DibujoAnimalRespira extends StatelessWidget {
  const DibujoAnimalRespira({required this.id, this.tamano = 120, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (_detallados.contains(id)) {
      return DibujoAnimalDetallado(
        id: id,
        ancho: tamano,
        alto: tamano,
        sinFondo: true,
      );
    }
    if (idsVivo.contains(id)) return DibujoVivo(id: id, tamano: tamano);
    if (id == 'ballena' || id == 'tortuga-marina') {
      return SizedBox.square(
        dimension: tamano,
        child: CustomPaint(painter: _PintorAnimalMarino(id)),
      );
    }
    return DibujoNuevoJuego(id: id, tamano: tamano);
  }
}

/// Lo que se ve con la lupa: el órgano en el propio animal. Al abrirse, el
/// aire o el agua recorren el dibujo una vez (sin repetir, para respetar el
/// movimiento reducido y no distraer).
class LupaRespira extends StatelessWidget {
  const LupaRespira({required this.organo, this.tamano = 160, super.key});

  final String organo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final quieto = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      key: ValueKey('lupa-$organo'),
      dimension: tamano,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: quieto ? 1 : 0, end: 1),
        duration: Duration(milliseconds: quieto ? 0 : 1400),
        builder: (context, t, _) => CustomPaint(
          painter: _PintorLupa(organo: organo, t: t),
        ),
      ),
    );
  }
}

/// El dibujo de cada caja: el órgano solo, como en un libro.
class IconoFormaRespira extends StatelessWidget {
  const IconoFormaRespira({required this.forma, this.tamano = 48, super.key});

  final String forma;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: CustomPaint(painter: _PintorForma(forma)),
  );
}

/// Color de cada forma de respirar.
Color colorFormaRespira(String forma) => switch (forma) {
  'pulmones' => const Color(0xFFDB2777),
  'branquias' => const Color(0xFF0369A1),
  'traqueas' => const Color(0xFFB45309),
  'piel' => const Color(0xFF15803D),
  'piel-pulmones' => const Color(0xFF7C3AED),
  _ => const Color(0xFF0E7490),
};

// --- Ayudas de pintura (todo en un lienzo de 100 × 100) ---

Paint _relleno(Color c) => Paint()..color = c;
Paint _trazo(Color c, double w) => Paint()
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

/// Un par de pulmones con la tráquea, centrados en [c].
void _pulmones(Canvas canvas, Offset c, double escala, {double lleno = 1}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final hinchado = .85 + .15 * lleno;
  for (final lado in const [-1.0, 1.0]) {
    canvas.save();
    canvas.scale(lado * hinchado, hinchado);
    final pulmon = Path()
      ..moveTo(4, -10)
      ..cubicTo(14, -16, 26, -2, 24, 14)
      ..cubicTo(23, 24, 12, 26, 6, 20)
      ..cubicTo(3, 12, 3, 0, 4, -10)
      ..close();
    canvas.drawPath(pulmon, _relleno(const Color(0xFFF9A8D4)));
    canvas.drawPath(pulmon, _trazo(const Color(0xFFBE185D), 2));
    // Bronquios.
    canvas.drawLine(
      const Offset(2, -6),
      const Offset(12, 4),
      _trazo(const Color(0xFFBE185D), 1.6),
    );
    canvas.drawLine(
      const Offset(12, 4),
      const Offset(18, 2),
      _trazo(const Color(0xFFBE185D), 1.2),
    );
    canvas.drawLine(
      const Offset(12, 4),
      const Offset(14, 14),
      _trazo(const Color(0xFFBE185D), 1.2),
    );
    canvas.restore();
  }
  canvas.drawLine(
    const Offset(0, -26),
    const Offset(0, -6),
    _trazo(const Color(0xFFBE185D), 4),
  );
  canvas.drawLine(
    const Offset(0, -6),
    const Offset(-3, -4),
    _trazo(const Color(0xFFBE185D), 2.5),
  );
  canvas.drawLine(
    const Offset(0, -6),
    const Offset(3, -4),
    _trazo(const Color(0xFFBE185D), 2.5),
  );
  canvas.restore();
}

/// Bolitas de oxígeno que avanzan de [desde] a [hasta] según [t].
void _oxigeno(
  Canvas canvas,
  Offset desde,
  Offset hasta,
  double t, {
  int n = 3,
}) {
  for (var i = 0; i < n; i++) {
    final f = ((t + i / n) % 1.0);
    final p = Offset.lerp(desde, hasta, f)!;
    canvas.drawCircle(p, 2.6, _relleno(const Color(0xFF38BDF8)));
    canvas.drawCircle(p, 2.6, _trazo(Colors.white, .8));
  }
}

void _flecha(Canvas canvas, Offset a, Offset b, Color color) {
  canvas.drawLine(a, b, _trazo(color, 2.4));
  final d = (b - a) / (b - a).distance;
  final n = Offset(-d.dy, d.dx);
  canvas.drawPath(
    Path()
      ..moveTo(b.dx + d.dx * 3, b.dy + d.dy * 3)
      ..lineTo(b.dx - d.dx * 4 + n.dx * 4, b.dy - d.dy * 4 + n.dy * 4)
      ..lineTo(b.dx - d.dx * 4 - n.dx * 4, b.dy - d.dy * 4 - n.dy * 4)
      ..close(),
    _relleno(color),
  );
}

void _agua(Canvas canvas, double desde) {
  final rect = Rect.fromLTRB(0, desde, 100, 100);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7DD3FC), Color(0xFF0EA5E9)],
      ).createShader(rect),
  );
  final ola = Path()..moveTo(0, desde);
  for (var x = 0.0; x <= 100; x += 10) {
    ola.quadraticBezierTo(x + 5, desde - 2.5, x + 10, desde);
  }
  canvas.drawPath(ola, _trazo(const Color(0xFFE0F2FE), 1.6));
}

class _PintorLupa extends CustomPainter {
  const _PintorLupa({required this.organo, required this.t});

  final String organo;

  /// De 0 a 1: cómo va el aire o el agua.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    final circulo = Path()..addOval(const Rect.fromLTWH(2, 2, 96, 96));
    canvas.drawPath(circulo, _relleno(const Color(0xFFFFFBEB)));
    canvas.save();
    canvas.clipPath(circulo);
    switch (organo) {
      case 'pulmones':
        _lupaPulmones(canvas);
      case 'espiraculo':
        _lupaEspiraculo(canvas);
      case 'nariz':
        _lupaNariz(canvas);
      case 'branquias':
        _lupaBranquias(canvas);
      case 'branquias-patas':
        _lupaBranquiasPatas(canvas);
      case 'traqueas':
        _lupaTraqueas(canvas);
      case 'piel':
        _lupaPiel(canvas);
      case 'piel-pulmones':
        _lupaPielPulmones(canvas);
      case 'todo-cuerpo':
        _lupaTodoCuerpo(canvas);
      case 'neumostoma':
        _lupaNeumostoma(canvas);
    }
    canvas.restore();
    // El aro de la lupa.
    canvas.drawCircle(
      const Offset(50, 50),
      48,
      _trazo(const Color(0xFF78350F), 4),
    );
    canvas.restore();
  }

  /// Un pecho por dentro: el aire entra por la nariz y llena los pulmones.
  void _lupaPulmones(Canvas canvas) {
    final pecho = RRect.fromLTRBR(22, 20, 78, 92, const Radius.circular(24));
    canvas.drawRRect(pecho, _relleno(const Color(0xFFFDE7D3)));
    canvas.drawRRect(pecho, _trazo(const Color(0xFFD6A77A), 2));
    // Costillas.
    for (var y = 46.0; y < 84; y += 9) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(50, y), width: 52, height: 14),
        math.pi * 1.05,
        math.pi * .9,
        false,
        _trazo(const Color(0xFFE7C9A9), 2),
      );
    }
    _pulmones(canvas, const Offset(50, 58), 1.15, lleno: math.sin(t * math.pi));
    _oxigeno(canvas, const Offset(50, 4), const Offset(50, 40), t);
    _flecha(
      canvas,
      const Offset(36, 8),
      const Offset(44, 24),
      const Color(0xFF0284C7),
    );
  }

  /// El lomo de un cetáceo en la superficie: suelta el aire por un
  /// agujero de la cabeza y vuelve a llenar los pulmones.
  void _lupaEspiraculo(Canvas canvas) {
    _agua(canvas, 58);
    final lomo = Path()
      ..moveTo(-4, 78)
      ..cubicTo(14, 48, 70, 44, 104, 66)
      ..lineTo(104, 104)
      ..lineTo(-4, 104)
      ..close();
    canvas.drawPath(lomo, _relleno(const Color(0xFF64748B)));
    canvas.drawPath(lomo, _trazo(const Color(0xFF334155), 2));
    // El agujero de la cabeza.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(46, 53), width: 12, height: 5),
      _relleno(const Color(0xFF1E293B)),
    );
    // El chorro: sale aire con gotitas.
    final alto = 10 + 34 * math.sin(t * math.pi).clamp(.35, 1);
    for (final (dx, dy, r) in const [
      (0.0, 1.0, 3.2),
      (-6.0, .8, 2.6),
      (6.0, .8, 2.6),
      (-3.0, .55, 2.2),
      (4.0, .45, 2.0),
      (0.0, .3, 2.4),
    ]) {
      canvas.drawCircle(
        Offset(46 + dx * alto / 40, 50 - alto * dy),
        r,
        _relleno(const Color(0xFFE0F2FE)),
      );
      canvas.drawCircle(
        Offset(46 + dx * alto / 40, 50 - alto * dy),
        r,
        _trazo(const Color(0xFF7DD3FC), .8),
      );
    }
    // Los pulmones se intuyen dentro.
    _pulmones(canvas, const Offset(64, 82), .55, lleno: t);
  }

  /// El hocico de la tortuga asoma del agua: dos orificios para tomar aire.
  void _lupaNariz(Canvas canvas) {
    _agua(canvas, 52);
    final cabeza = Path()
      ..moveTo(10, 100)
      ..cubicTo(18, 60, 52, 34, 82, 44)
      ..cubicTo(94, 48, 92, 62, 80, 66)
      ..cubicTo(60, 72, 44, 84, 40, 100)
      ..close();
    canvas.drawPath(cabeza, _relleno(const Color(0xFF65A30D)));
    canvas.drawPath(cabeza, _trazo(const Color(0xFF365314), 2));
    for (final (x, y) in const [(40.0, 66.0), (52.0, 58.0), (30.0, 80.0)]) {
      canvas.drawCircle(Offset(x, y), 4, _relleno(const Color(0xFF84CC16)));
    }
    canvas.drawCircle(
      const Offset(66, 50),
      3.5,
      _relleno(const Color(0xFF1C1917)),
    );
    // Los orificios de la nariz, en la punta.
    canvas.drawCircle(
      const Offset(86, 50),
      1.8,
      _relleno(const Color(0xFF1C1917)),
    );
    canvas.drawCircle(
      const Offset(82, 47),
      1.8,
      _relleno(const Color(0xFF1C1917)),
    );
    _oxigeno(canvas, const Offset(90, 14), const Offset(85, 47), t);
    _flecha(
      canvas,
      const Offset(72, 12),
      const Offset(80, 34),
      const Color(0xFF0284C7),
    );
  }

  /// La cabeza de un pez con la tapa levantada: láminas rojas por las que
  /// pasa el agua.
  void _lupaBranquias(Canvas canvas) {
    _agua(canvas, 0);
    final cuerpo = Path()
      ..moveTo(0, 30)
      ..cubicTo(40, 16, 92, 30, 104, 50)
      ..cubicTo(92, 72, 40, 86, 0, 72)
      ..close();
    canvas.drawPath(cuerpo, _relleno(const Color(0xFFCBD5E1)));
    canvas.drawPath(cuerpo, _trazo(const Color(0xFF475569), 2));
    // Las láminas rojas, como peines.
    for (var i = 0; i < 4; i++) {
      final x = 34.0 + i * 6;
      canvas.drawArc(
        Rect.fromLTRB(x - 10, 32, x + 10, 72),
        -math.pi / 2,
        math.pi,
        false,
        _trazo(const Color(0xFFDC2626), 3),
      );
      for (var y = 36.0; y < 70; y += 3) {
        final dentro = (y - 52).abs() < 16;
        if (dentro) {
          canvas.drawLine(
            Offset(x + 6, y),
            Offset(x + 10, y),
            _trazo(const Color(0xFFF87171), 1.2),
          );
        }
      }
    }
    // La tapa (opérculo), levantada.
    final tapa = Path()
      ..moveTo(60, 28)
      ..quadraticBezierTo(76, 52, 60, 76)
      ..quadraticBezierTo(70, 52, 60, 28)
      ..close();
    canvas.drawPath(tapa, _relleno(const Color(0xFF94A3B8)));
    canvas.drawPath(tapa, _trazo(const Color(0xFF475569), 2));
    canvas.drawCircle(
      const Offset(16, 44),
      4,
      _relleno(const Color(0xFF0F172A)),
    );
    // El agua entra por la boca y sale por detrás de las láminas.
    _flecha(
      canvas,
      const Offset(-2, 58),
      const Offset(16, 58),
      const Color(0xFFE0F2FE),
    );
    _flecha(
      canvas,
      const Offset(70, 70),
      const Offset(88, 84),
      const Color(0xFFE0F2FE),
    );
    _oxigeno(canvas, const Offset(4, 58), const Offset(40, 54), t);
  }

  /// Bajo el caparazón de un cangrejo: penachos junto a las patas, siempre
  /// mojados.
  void _lupaBranquiasPatas(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      _relleno(const Color(0xFFFFEDD5)),
    );
    final caparazon = Path()
      ..moveTo(-4, 40)
      ..quadraticBezierTo(50, -6, 104, 40)
      ..lineTo(104, 30)
      ..lineTo(-4, 30)
      ..close();
    canvas.drawPath(
      Path()
        ..moveTo(-4, 44)
        ..quadraticBezierTo(50, 0, 104, 44)
        ..lineTo(104, -4)
        ..lineTo(-4, -4)
        ..close(),
      _relleno(const Color(0xFFEA580C)),
    );
    canvas.drawPath(caparazon, _trazo(const Color(0xFF9A3412), 2));
    for (var i = 0; i < 4; i++) {
      final x = 20.0 + i * 20;
      // La pata.
      canvas.drawLine(
        Offset(x, 60),
        Offset(x - 4, 100),
        _trazo(const Color(0xFFC2410C), 7),
      );
      // El penacho (branquia) junto a la pata.
      for (var j = 0; j < 6; j++) {
        final a = -math.pi / 2 + (j - 2.5) * .28;
        canvas.drawLine(
          Offset(x + 6, 52),
          Offset(x + 6 + math.cos(a) * 14, 52 + math.sin(a) * 14),
          _trazo(const Color(0xFFF472B6), 2),
        );
      }
    }
    // Gotas: tienen que estar húmedas.
    for (final (x, y) in const [(14.0, 70.0), (48.0, 66.0), (88.0, 72.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - 5)
          ..quadraticBezierTo(x + 4, y, x, y + 3)
          ..quadraticBezierTo(x - 4, y, x, y - 5),
        _relleno(const Color(0xFF38BDF8)),
      );
    }
    _oxigeno(canvas, const Offset(50, 96), const Offset(46, 54), t);
  }

  /// El costado de un insecto: agujeritos en fila y tubitos que llevan el
  /// aire por dentro.
  void _lupaTraqueas(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      _relleno(const Color(0xFFECFCCB)),
    );
    for (var i = 0; i < 4; i++) {
      final x = 2.0 + i * 25;
      final seg = RRect.fromLTRBR(x, 18, x + 24, 82, const Radius.circular(10));
      canvas.drawRRect(seg, _relleno(const Color(0xFF84CC16)));
      canvas.drawRRect(seg, _trazo(const Color(0xFF3F6212), 2));
      final agujero = Offset(x + 12, 30);
      canvas.drawOval(
        Rect.fromCenter(center: agujero, width: 7, height: 5),
        _relleno(const Color(0xFF1A2E05)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: agujero, width: 7, height: 5),
        _trazo(const Color(0xFFFDE68A), 1.2),
      );
      // Los tubitos se ramifican por dentro.
      final tubo = _trazo(const Color(0xFFF8FAFC), 2);
      canvas.drawLine(agujero, Offset(x + 12, 52), tubo);
      canvas.drawLine(
        Offset(x + 12, 52),
        Offset(x + 4, 70),
        _trazo(const Color(0xFFF8FAFC), 1.4),
      );
      canvas.drawLine(
        Offset(x + 12, 52),
        Offset(x + 20, 70),
        _trazo(const Color(0xFFF8FAFC), 1.4),
      );
      canvas.drawLine(
        Offset(x + 6, 64),
        Offset(x + 2, 76),
        _trazo(const Color(0xFFF8FAFC), .9),
      );
      canvas.drawLine(
        Offset(x + 18, 64),
        Offset(x + 22, 76),
        _trazo(const Color(0xFFF8FAFC), .9),
      );
      _oxigeno(canvas, Offset(x + 12, 8), Offset(x + 12, 52), t, n: 2);
    }
  }

  /// Un trozo de piel húmeda: el oxígeno la atraviesa y pasa a la sangre.
  void _lupaPiel(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      _relleno(const Color(0xFFFEF3C7)),
    );
    final piel = Rect.fromLTRB(0, 40, 100, 100);
    canvas.drawRect(piel, _relleno(const Color(0xFFFDA4AF)));
    // Anillos de la lombriz.
    for (var x = 8.0; x < 100; x += 14) {
      canvas.drawLine(
        Offset(x, 40),
        Offset(x, 100),
        _trazo(const Color(0xFFF472B6), 2),
      );
    }
    // Brillo de humedad.
    canvas.drawLine(
      const Offset(0, 42),
      const Offset(100, 42),
      _trazo(const Color(0xFFE0F2FE), 3),
    );
    // Vasitos de sangre debajo.
    final sangre = Path()..moveTo(0, 74);
    for (var x = 0.0; x < 100; x += 20) {
      sangre.cubicTo(x + 6, 64, x + 14, 84, x + 20, 74);
    }
    canvas.drawPath(sangre, _trazo(const Color(0xFFDC2626), 3));
    for (final x in const [20.0, 50.0, 80.0]) {
      _oxigeno(canvas, Offset(x, 10), Offset(x, 72), t, n: 2);
    }
  }

  /// La piel de un anfibio y, dentro, unos pulmones pequeños.
  void _lupaPielPulmones(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      _relleno(const Color(0xFFFEF9C3)),
    );
    final cuerpo = RRect.fromLTRBR(-6, 34, 106, 112, const Radius.circular(30));
    canvas.drawRRect(cuerpo, _relleno(const Color(0xFF4ADE80)));
    canvas.drawRRect(cuerpo, _trazo(const Color(0xFF166534), 2));
    for (final (x, y) in const [
      (14.0, 48.0),
      (84.0, 52.0),
      (20.0, 86.0),
      (82.0, 88.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 4, _relleno(const Color(0xFF166534)));
    }
    canvas.drawLine(
      const Offset(0, 37),
      const Offset(100, 37),
      _trazo(const Color(0xFFE0F2FE), 2.5),
    );
    _pulmones(canvas, const Offset(50, 72), .7, lleno: math.sin(t * math.pi));
    _oxigeno(canvas, const Offset(16, 6), const Offset(16, 60), t, n: 2);
    _oxigeno(canvas, const Offset(84, 6), const Offset(84, 64), t, n: 2);
    _oxigeno(canvas, const Offset(50, 4), const Offset(50, 50), t, n: 2);
  }

  /// Un cuerpo muy fino, sin pulmones ni branquias ni sangre: el oxígeno
  /// del agua llega directo a cada célula.
  void _lupaTodoCuerpo(Canvas canvas) {
    _agua(canvas, 0);
    final campana = Path()
      ..moveTo(10, 70)
      ..cubicTo(10, 14, 90, 14, 90, 70)
      ..quadraticBezierTo(50, 60, 10, 70)
      ..close();
    canvas.drawPath(campana, _relleno(const Color(0xAAF5D0FE)));
    canvas.drawPath(campana, _trazo(const Color(0xFFA21CAF), 2));
    // Las células de la pared.
    for (var i = 0; i < 9; i++) {
      final a = math.pi + i * math.pi / 8;
      canvas.drawCircle(
        Offset(50 + math.cos(a) * 34, 56 + math.sin(a) * 34),
        3.6,
        _relleno(const Color(0xFFE879F9)),
      );
    }
    for (var x = 18.0; x < 86; x += 12) {
      canvas.drawLine(
        Offset(x, 68),
        Offset(x + 2, 96),
        _trazo(const Color(0xFFD946EF), 1.6),
      );
    }
    for (var i = 0; i < 5; i++) {
      final a = math.pi + (i + .5) * math.pi / 5;
      final dentro = Offset(50 + math.cos(a) * 34, 56 + math.sin(a) * 34);
      _oxigeno(
        canvas,
        dentro + Offset(math.cos(a) * 18, math.sin(a) * 18),
        dentro,
        t,
        n: 1,
      );
    }
  }

  /// El borde de la concha de un caracol: un agujero que se abre para que
  /// entre el aire a una cavidad con vasitos.
  void _lupaNeumostoma(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      _relleno(const Color(0xFFFEF3C7)),
    );
    final concha = Path()
      ..moveTo(-4, 0)
      ..lineTo(104, 0)
      ..lineTo(104, 40)
      ..quadraticBezierTo(50, 56, -4, 40)
      ..close();
    canvas.drawPath(concha, _relleno(const Color(0xFFB45309)));
    for (var x = 10.0; x < 100; x += 18) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 10), width: 30, height: 40),
        .3,
        2.4,
        false,
        _trazo(const Color(0xFF78350F), 2),
      );
    }
    final manto = Path()
      ..moveTo(-4, 40)
      ..quadraticBezierTo(50, 56, 104, 40)
      ..lineTo(104, 104)
      ..lineTo(-4, 104)
      ..close();
    canvas.drawPath(manto, _relleno(const Color(0xFFD6D3D1)));
    canvas.drawPath(manto, _trazo(const Color(0xFF78716C), 2));
    // La cavidad con vasitos, como un pulmón.
    final cavidad = Rect.fromLTRB(40, 60, 92, 92);
    canvas.drawOval(cavidad, _relleno(const Color(0xFFFBCFE8)));
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(48 + i * 9, 64),
        Offset(44 + i * 10, 88),
        _trazo(const Color(0xFFDB2777), 1.4),
      );
    }
    // El agujero, que se abre.
    final abierto = 4 + 4 * math.sin(t * math.pi);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(28, 56),
        width: abierto * 2,
        height: abierto * 1.4,
      ),
      _relleno(const Color(0xFF292524)),
    );
    _oxigeno(canvas, const Offset(10, 82), const Offset(28, 58), t, n: 2);
    _flecha(
      canvas,
      const Offset(30, 60),
      const Offset(46, 74),
      const Color(0xFF0284C7),
    );
  }

  @override
  bool shouldRepaint(_PintorLupa old) => old.organo != organo || old.t != t;
}

class _PintorForma extends CustomPainter {
  const _PintorForma(this.forma);

  final String forma;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    final color = colorFormaRespira(forma);
    switch (forma) {
      case 'pulmones':
        _pulmones(canvas, const Offset(50, 56), 1.5);
      case 'branquias':
        for (var i = 0; i < 4; i++) {
          final x = 26.0 + i * 15;
          canvas.drawArc(
            Rect.fromLTRB(x - 12, 18, x + 12, 82),
            -math.pi / 2,
            math.pi,
            false,
            _trazo(const Color(0xFFDC2626), 4),
          );
          for (var y = 24.0; y < 78; y += 5) {
            if ((y - 50).abs() < 24) {
              canvas.drawLine(
                Offset(x + 8, y),
                Offset(x + 13, y),
                _trazo(const Color(0xFFF87171), 2),
              );
            }
          }
        }
      case 'traqueas':
        final tubo = _trazo(color, 4);
        canvas.drawCircle(
          const Offset(50, 14),
          6,
          _relleno(const Color(0xFF1C1917)),
        );
        canvas.drawLine(const Offset(50, 20), const Offset(50, 50), tubo);
        canvas.drawLine(const Offset(50, 50), const Offset(28, 74), tubo);
        canvas.drawLine(const Offset(50, 50), const Offset(72, 74), tubo);
        final fino = _trazo(color, 2.4);
        canvas.drawLine(const Offset(28, 74), const Offset(18, 92), fino);
        canvas.drawLine(const Offset(28, 74), const Offset(36, 92), fino);
        canvas.drawLine(const Offset(72, 74), const Offset(64, 92), fino);
        canvas.drawLine(const Offset(72, 74), const Offset(82, 92), fino);
      case 'piel':
        _piel(canvas, color);
      case 'piel-pulmones':
        _piel(canvas, color, alto: 34);
        _pulmones(canvas, const Offset(50, 74), .8);
      default:
        // El oxígeno entra por todas partes en un cuerpo muy fino.
        canvas.drawCircle(
          const Offset(50, 54),
          22,
          _relleno(const Color(0x33A21CAF)),
        );
        canvas.drawCircle(
          const Offset(50, 54),
          22,
          _trazo(const Color(0xFFA21CAF), 3),
        );
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          _flecha(
            canvas,
            Offset(50 + math.cos(a) * 46, 54 + math.sin(a) * 46),
            Offset(50 + math.cos(a) * 28, 54 + math.sin(a) * 28),
            const Color(0xFF0284C7),
          );
        }
    }
    canvas.restore();
  }

  void _piel(Canvas canvas, Color color, {double alto = 56}) {
    final piel = RRect.fromLTRBR(
      8,
      alto,
      92,
      alto + 26,
      const Radius.circular(8),
    );
    canvas.drawRRect(piel, _relleno(color.withValues(alpha: .3)));
    canvas.drawRRect(piel, _trazo(color, 3));
    for (final x in const [24.0, 50.0, 76.0]) {
      _flecha(
        canvas,
        Offset(x, alto - 40 < 2 ? 4 : alto - 40),
        Offset(x, alto + 6),
        const Color(0xFF0284C7),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorForma old) => old.forma != forma;
}

/// Dibujos provisionales de la ballena y la tortuga marina.
class _PintorAnimalMarino extends CustomPainter {
  const _PintorAnimalMarino(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _escalar(canvas, size);
    if (id == 'ballena') {
      final cuerpo = Path()
        ..moveTo(6, 52)
        ..cubicTo(8, 28, 56, 26, 76, 46)
        ..quadraticBezierTo(84, 54, 90, 50)
        ..lineTo(98, 38)
        ..lineTo(96, 58)
        ..lineTo(98, 74)
        ..lineTo(88, 62)
        ..quadraticBezierTo(70, 74, 40, 72)
        ..cubicTo(18, 72, 6, 66, 6, 52)
        ..close();
      canvas.drawPath(cuerpo, _relleno(const Color(0xFF475569)));
      // Vientre claro con surcos.
      final vientre = Path()
        ..moveTo(8, 58)
        ..cubicTo(20, 72, 50, 74, 74, 62)
        ..cubicTo(50, 68, 24, 66, 8, 58)
        ..close();
      canvas.drawPath(vientre, _relleno(const Color(0xFFCBD5E1)));
      for (var x = 16.0; x < 60; x += 8) {
        canvas.drawLine(
          Offset(x, 63),
          Offset(x + 6, 67),
          _trazo(const Color(0xFF94A3B8), 1),
        );
      }
      canvas.drawPath(cuerpo, _trazo(const Color(0xFF1E293B), 2));
      // Aleta, ojo y espiráculo con su chorro.
      canvas.drawPath(
        Path()
          ..moveTo(34, 64)
          ..quadraticBezierTo(30, 80, 44, 82)
          ..quadraticBezierTo(42, 72, 44, 66)
          ..close(),
        _relleno(const Color(0xFF334155)),
      );
      canvas.drawCircle(const Offset(20, 54), 2.4, _relleno(Colors.white));
      canvas.drawCircle(
        const Offset(20, 54),
        1.2,
        _relleno(const Color(0xFF0F172A)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(30, 34), width: 6, height: 2.4),
        _relleno(const Color(0xFF0F172A)),
      );
      for (final (dx, dy) in const [
        (0.0, -8.0),
        (-5.0, -14.0),
        (5.0, -14.0),
        (-8.0, -20.0),
        (8.0, -20.0),
      ]) {
        canvas.drawCircle(
          Offset(30 + dx, 32 + dy),
          2.4,
          _relleno(const Color(0xFF7DD3FC)),
        );
      }
    } else {
      // Tortuga marina vista desde arriba.
      for (final (x, y, giro) in const [
        (24.0, 34.0, -.7),
        (76.0, 34.0, .7),
        (30.0, 74.0, -2.4),
        (70.0, 74.0, 2.4),
      ]) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(giro);
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(0, -10),
            width: 14,
            height: y < 50 ? 30 : 18,
          ),
          _relleno(const Color(0xFF65A30D)),
        );
        canvas.restore();
      }
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 16), width: 18, height: 20),
        _relleno(const Color(0xFF84CC16)),
      );
      canvas.drawCircle(
        const Offset(45, 12),
        1.8,
        _relleno(const Color(0xFF1C1917)),
      );
      canvas.drawCircle(
        const Offset(55, 12),
        1.8,
        _relleno(const Color(0xFF1C1917)),
      );
      final concha = Rect.fromCenter(
        center: const Offset(50, 54),
        width: 52,
        height: 62,
      );
      canvas.drawOval(concha, _relleno(const Color(0xFF4D7C0F)));
      canvas.drawOval(concha, _trazo(const Color(0xFF365314), 2.4));
      final placa = _trazo(const Color(0xFFA3E635), 1.6);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 54), width: 22, height: 26),
        placa,
      );
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + math.pi / 6;
        canvas.drawLine(
          Offset(50 + math.cos(a) * 11, 54 + math.sin(a) * 13),
          Offset(50 + math.cos(a) * 25, 54 + math.sin(a) * 30),
          placa,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorAnimalMarino old) => old.id != id;
}
