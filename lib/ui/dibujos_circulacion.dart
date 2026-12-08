import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «El viaje de la sangre». Son provisionales, hechos con código
// (ver docs/ilustraciones-pendientes.md). Casi todos se dibujan en unidades
// de s = ancho / 100.

const rojoVivo = Color(0xFFE11D48);
const rojoOscuro = Color(0xFF7F1D3A);
const _arteria = Color(0xFFDC2626);
const _vena = Color(0xFF2563EB);
const _pulmon = Color(0xFFF9A8D4);
const _pulmonBorde = Color(0xFFDB2777);
const _musculo = Color(0xFFE76F6F);
const _piel = Color(0xFFF2C29B);

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// El color de la sangre según lleve oxígeno o no (de 0, sin, a 1, con).
Color colorSangre(double oxigeno) =>
    Color.lerp(rojoOscuro, rojoVivo, oxigeno.clamp(0, 1))!;

/// Cuántos latidos caben en la tira de cada ritmo.
const golpesLatido = {'lento': 2, 'normal': 4, 'rapido': 7};

/// Un corazón con forma de corazón, centrado en [c] y de ancho [a].
Path caminoCorazon(Offset c, double a) {
  final m = a / 2;
  return Path()
    ..moveTo(c.dx, c.dy + m * .95)
    ..cubicTo(
      c.dx - m * 1.4,
      c.dy + m * .1,
      c.dx - m * .9,
      c.dy - m * 1.05,
      c.dx,
      c.dy - m * .45,
    )
    ..cubicTo(
      c.dx + m * .9,
      c.dy - m * 1.05,
      c.dx + m * 1.4,
      c.dy + m * .1,
      c.dx,
      c.dy + m * .95,
    )
    ..close();
}

/// Lo que crece un corazón en cada latido, con [fase] de 0 a 1 y [golpes]
/// latidos en ese tiempo.
double escalaLatido(double fase, int golpes) {
  if (fase <= 0 || fase >= 1) return 1;
  final v = math.sin(fase * golpes * math.pi * 2);
  return 1 + .14 * math.max(0, v);
}

void _corazon(Canvas canvas, Offset c, double a, {double escala = 1}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final camino = caminoCorazon(Offset.zero, a);
  canvas.drawPath(camino, _relleno(const Color(0xFFE11D48)));
  canvas.drawPath(camino, _trazo(const Color(0xFF9F1239), a * .06));
  // Brillo y arterias que salen por arriba.
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(-a * .2, -a * .12),
      width: a * .18,
      height: a * .1,
    ),
    _relleno(Colors.white.withValues(alpha: .45)),
  );
  canvas.restore();
}

/// Un glóbulo rojo visto de frente: un disco con el centro hundido.
void globuloRojo(Canvas canvas, Offset c, double r, Color color) {
  canvas.drawCircle(c + Offset(0, r * .15), r, _relleno(Colors.black26));
  canvas.drawCircle(c, r, _relleno(color));
  canvas.drawCircle(
    c,
    r * .52,
    _relleno(Color.lerp(color, Colors.black, .22)!),
  );
  canvas.drawCircle(
    c + Offset(-r * .4, -r * .45),
    r * .16,
    _relleno(Colors.white.withValues(alpha: .5)),
  );
}

// --- Fácil ---

/// Encima del niño de la linterna (300 × 400 puntos): el fonendo donde se
/// ha tocado y, cuando se encuentra, el corazón latiendo en el pecho.
class PintorFonendo extends CustomPainter {
  const PintorFonendo({this.zona, this.corazon = false, this.fase = 0});

  /// Dónde está el fonendo (una de `zonasFonendo`), o null.
  final String? zona;
  final bool corazon;

  /// De 0 a 1 mientras el corazón late tras encontrarlo.
  final double fase;

  /// El centro de cada zona, en los puntos del dibujo del niño.
  static const centros = {
    'cabeza': Offset(150, 70),
    'pecho': Offset(150, 166),
    'barriga': Offset(150, 222),
    'piernas': Offset(150, 320),
  };

  /// La caja que se puede tocar para cada zona, en los mismos puntos.
  static const cajas = {
    'cabeza': Rect.fromLTRB(100, 24, 200, 112),
    'pecho': Rect.fromLTRB(100, 120, 200, 200),
    'barriga': Rect.fromLTRB(100, 200, 200, 250),
    'piernas': Rect.fromLTRB(100, 250, 200, 384),
  };

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final pulso = escalaLatido(fase, 3);
      final radio = c.maxWidth * .1;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (corazon)
            Positioned(
              left: c.maxWidth * (158 / 300) - radio,
              top: c.maxHeight * (181 / 400) - radio,
              child: Transform.scale(
                scale: pulso,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFECDD3).withValues(alpha: .7),
                  ),
                  child: IconoLugarSangre(lugar: 'corazon', tamano: radio * 2),
                ),
              ),
            ),
          CustomPaint(painter: this),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    final z = zona;
    if (z != null) {
      final punto =
          centros[z]! + (z == 'pecho' ? const Offset(8, 14) : Offset.zero);
      // El tubo del fonendo, que sube hasta las orejas del médico (fuera).
      final tubo = Path()
        ..moveTo(punto.dx, punto.dy)
        ..cubicTo(
          punto.dx + 60,
          punto.dy - 10,
          270,
          punto.dy - 60,
          280,
          math.max(20, punto.dy - 120),
        );
      canvas.drawPath(tubo, _trazo(const Color(0xFF334155), 5));
      canvas.drawCircle(punto, 15, _relleno(const Color(0xFF94A3B8)));
      canvas.drawCircle(punto, 10, _relleno(const Color(0xFFE2E8F0)));
      canvas.drawCircle(punto, 15, _trazo(const Color(0xFF334155), 3));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorFonendo old) => old.zona != zona;
}

/// Un corazón que late y, debajo, la tira de sus latidos.
class PintorLatido extends CustomPainter {
  const PintorLatido({required this.golpes, this.fase = 0, this.color});

  final int golpes;

  /// De 0 a 1 mientras late (0 o 1: quieto).
  final double fase;

  /// El color de la tira; por defecto, rojo.
  final Color? color;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final lado = c.maxWidth * .42;
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: this),
          Positioned(
            left: (c.maxWidth - lado) / 2,
            top: c.maxHeight * .32 - lado / 2,
            child: Transform.scale(
              scale: escalaLatido(fase, golpes),
              child: IconoLugarSangre(lugar: 'corazon', tamano: lado),
            ),
          ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final alto = size.height / s;
    // La tira: una línea con un pico por latido.
    final base = alto * .8 * s;
    final linea = Path()..moveTo(6 * s, base);
    final paso = 88 * s / golpes;
    for (var i = 0; i < golpes; i++) {
      final x = 6 * s + paso * i + paso * .35;
      linea
        ..lineTo(x, base)
        ..lineTo(x + 2 * s, base - 4 * s)
        ..lineTo(x + 4 * s, base + 3 * s)
        ..lineTo(x + 6 * s, base - 14 * s)
        ..lineTo(x + 8 * s, base + 5 * s)
        ..lineTo(x + 10 * s, base);
    }
    linea.lineTo(94 * s, base);
    canvas.drawRRect(
      RRect.fromLTRBR(
        2 * s,
        base - 18 * s,
        98 * s,
        base + 9 * s,
        Radius.circular(4 * s),
      ),
      _relleno(const Color(0xFF0F172A)),
    );
    canvas.drawPath(linea, _trazo(color ?? const Color(0xFF4ADE80), 1.6 * s));
    if (fase > 0 && fase < 1) {
      final x = 6 * s + 88 * s * fase;
      canvas.drawCircle(
        Offset(x, base),
        2.2 * s,
        _relleno(const Color(0xFFBBF7D0)),
      );
    }
  }

  @override
  bool shouldRepaint(PintorLatido old) =>
      old.golpes != golpes || old.fase != fase || old.color != color;
}

// --- Medio: el circuito ---

/// Dónde está cada sitio del circuito, en un cuadro de 100 × 110.
const sitiosCircuito = {
  'pulmones': Offset(50, 17),
  'corazon': Offset(50, 50),
  'musculo': Offset(50, 92),
};

/// Las cuatro tuberías del circuito: dos al salir del corazón y dos de
/// vuelta. Se dibujan con su color: rojo con oxígeno, azul sin él.
Path tuboCircuito(String desde, String hasta, double s) {
  Offset p(double x, double y) => Offset(x * s, y * s);
  final a = sitiosCircuito[desde]!;
  final b = sitiosCircuito[hasta]!;
  // Por la izquierda las que salen del corazón y por la derecha las que
  // vuelven a él.
  final lado = desde == 'corazon' ? -1.0 : 1.0;
  final x = 50 + lado * 34;
  return Path()
    ..moveTo(a.dx * s, a.dy * s)
    ..cubicTo(
      p(x, a.dy).dx,
      p(x, a.dy).dy,
      p(x, b.dy).dx,
      p(x, b.dy).dy,
      b.dx * s,
      b.dy * s,
    );
}

/// Si una tubería lleva sangre con oxígeno.
bool tuboConOxigeno(String desde, String hasta) =>
    (desde == 'pulmones' && hasta == 'corazon') ||
    (desde == 'corazon' && hasta == 'musculo');

const tubosCircuito = [
  ('corazon', 'pulmones'),
  ('pulmones', 'corazon'),
  ('corazon', 'musculo'),
  ('musculo', 'corazon'),
];

/// El mapa del circuito con el glóbulo rojo.
class PintorCircuito extends CustomPainter {
  const PintorCircuito({
    required this.lugar,
    required this.oxigeno,
    this.destino,
    this.t = 0,
    this.conGlobulo = true,
  });

  /// Si se pinta el glóbulo quieto (la pantalla puede ponerlo encima para
  /// que se arrastre). Mientras viaja se pinta siempre.
  final bool conGlobulo;

  /// Dónde está el glóbulo rojo.
  final String lugar;

  /// Adónde viaja (mientras [t] va de 0 a 1).
  final String? destino;
  final double t;

  /// De 0 (oscuro) a 1 (rojo vivo).
  final double oxigeno;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final donde = _posicionGlobulo(s);
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: this),
          for (final (id, tamano) in const [
            ('pulmones', 30.0),
            ('corazon', 21.0),
            ('musculo', 25.0),
          ])
            Positioned(
              left: (sitiosCircuito[id]!.dx - tamano / 2) * s,
              top: (sitiosCircuito[id]!.dy - tamano / 2) * s,
              child: IconoLugarSangre(lugar: id, tamano: tamano * s),
            ),
          if (donde != null)
            Positioned(
              left: donde.dx - 7 * s,
              top: donde.dy - 7 * s,
              child: SizedBox.square(
                dimension: 14 * s,
                child: DibujoGlobuloSangre(oxigeno: oxigeno),
              ),
            ),
        ],
      );
    },
  );

  Offset? _posicionGlobulo(double s) {
    final d = destino;
    if (d != null && t > 0) {
      final m = tuboCircuito(lugar, d, s).computeMetrics().first;
      return m.getTangentForOffset(m.length * t.clamp(0, 1))!.position;
    }
    if (!conGlobulo) return null;
    return (sitiosCircuito[lugar]! + const Offset(9, -6)) * s;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    // La silueta del cuerpo, muy suave.
    final cuerpo = Paint()..color = const Color(0xFFFDE7D6);
    canvas.drawRRect(
      RRect.fromLTRBR(18 * s, 4 * s, 82 * s, 106 * s, Radius.circular(24 * s)),
      cuerpo,
    );
    for (final (desde, hasta) in tubosCircuito) {
      final tubo = tuboCircuito(desde, hasta, s);
      final color = tuboConOxigeno(desde, hasta) ? _arteria : _vena;
      canvas.drawPath(tubo, _trazo(color.withValues(alpha: .25), 9 * s));
      canvas.drawPath(tubo, _trazo(color, 4 * s));
      // Una flecha a mitad de camino que dice hacia dónde va la sangre.
      final m = tubo.computeMetrics().first;
      final mitad = m.getTangentForOffset(m.length * .5)!;
      final dir = mitad.vector;
      final perp = Offset(-dir.dy, dir.dx);
      final punta = mitad.position + dir * 3 * s;
      canvas.drawPath(
        Path()
          ..moveTo(punta.dx, punta.dy)
          ..lineTo(
            (mitad.position - dir * 2 * s + perp * 3 * s).dx,
            (mitad.position - dir * 2 * s + perp * 3 * s).dy,
          )
          ..lineTo(
            (mitad.position - dir * 2 * s - perp * 3 * s).dx,
            (mitad.position - dir * 2 * s - perp * 3 * s).dy,
          )
          ..close(),
        _relleno(Colors.white),
      );
    }
  }

  @override
  bool shouldRepaint(PintorCircuito old) => false;
}

void _pulmones(Canvas canvas, Offset c, double a, {double llenado = 1}) {
  final ancho = a * (.38 + .06 * llenado);
  final alto = a * (.62 + .1 * llenado);
  for (final lado in [-1.0, 1.0]) {
    final centro = c + Offset(lado * a * .25, a * .08);
    final pulmon = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromCenter(center: centro, width: ancho, height: alto),
          topLeft: Radius.circular(ancho * (lado < 0 ? .9 : .4)),
          topRight: Radius.circular(ancho * (lado < 0 ? .4 : .9)),
          bottomLeft: Radius.circular(ancho * .3),
          bottomRight: Radius.circular(ancho * .3),
        ),
      );
    canvas.drawPath(pulmon, _relleno(_pulmon));
    canvas.drawPath(pulmon, _trazo(_pulmonBorde, a * .03));
  }
  // Tráquea y bronquios.
  final via = _trazo(const Color(0xFF94A3B8), a * .06);
  canvas.drawLine(c + Offset(0, -a * .45), c + Offset(0, -a * .1), via);
  canvas.drawLine(c + Offset(0, -a * .1), c + Offset(-a * .2, a * .05), via);
  canvas.drawLine(c + Offset(0, -a * .1), c + Offset(a * .2, a * .05), via);
}

void _musculoPierna(Canvas canvas, Offset c, double a) {
  final rect = Rect.fromCenter(center: c, width: a * .55, height: a * .8);
  final fibra = RRect.fromRectAndRadius(rect, Radius.circular(a * .27));
  canvas.drawRRect(fibra, _relleno(_musculo));
  final linea = _trazo(const Color(0xFFB91C1C).withValues(alpha: .5), a * .03);
  for (var i = -2; i <= 2; i++) {
    final x = c.dx + i * a * .08;
    canvas.drawLine(
      Offset(x, rect.top + a * .12),
      Offset(x, rect.bottom - a * .12),
      linea,
    );
  }
  canvas.drawRRect(fibra, _trazo(const Color(0xFFB91C1C), a * .03));
}

// --- Paradas ---

/// El órgano de una parada, grande, con un vaso sanguíneo que pasa por
/// él. [t] va de 0 a 1 mientras se hace el intercambio; en el riñón, la
/// orina baja a la vejiga.
class PintorParada extends CustomPainter {
  const PintorParada({required this.lugar, this.t = 0, this.vejiga = 0});

  final String lugar;
  final double t;

  /// Lo llena que está la vejiga, de 0 a 1.
  final double vejiga;

  @override
  void paint(Canvas canvas, Size size) {
    // Cabe entero aunque el recuadro sea más bajo que ancho.
    final s = math.min(size.width, size.height * 1.1) / 100;
    final c = size.center(Offset.zero);
    switch (lugar) {
      case 'pulmones':
        _pulmones(canvas, c, 80 * s, llenado: .6 + .4 * t);
        // Alvéolos: racimos de burbujas al final de los bronquios.
        for (final p in const [
          Offset(-20, 10),
          Offset(-26, 22),
          Offset(18, 10),
          Offset(24, 22),
        ]) {
          for (final q in const [Offset(0, 0), Offset(4, 3), Offset(-3, 4)]) {
            canvas.drawCircle(
              c + (p + q) * s,
              2.6 * s,
              _relleno(const Color(0xFFFBCFE8)),
            );
            canvas.drawCircle(
              c + (p + q) * s,
              2.6 * s,
              _trazo(_pulmonBorde, .5 * s),
            );
          }
        }
      case 'musculo':
        _musculoPierna(canvas, c, 80 * s);
      case 'intestino':
        _intestino(canvas, c, 80 * s);
      case 'rinon':
        _rinon(canvas, c, 80 * s, vejiga);
      case 'corazon':
        _corazon(canvas, c, 60 * s);
    }
  }

  void _intestino(Canvas canvas, Offset c, double a) {
    final tubo = Path()..moveTo(c.dx - a * .4, c.dy - a * .3);
    for (var i = 0; i < 4; i++) {
      final y = c.dy - a * .3 + i * a * .2;
      tubo.cubicTo(
        c.dx + (i.isEven ? a * .55 : -a * .55),
        y,
        c.dx + (i.isEven ? a * .55 : -a * .55),
        y + a * .2,
        c.dx + (i.isEven ? a * .1 : -a * .1),
        y + a * .2,
      );
    }
    canvas.drawPath(tubo, _trazo(const Color(0xFFF472B6), a * .14));
    canvas.drawPath(tubo, _trazo(const Color(0xFFFBCFE8), a * .07));
    // Vellosidades en la pared, como pelillos.
    final metrica = tubo.computeMetrics().first;
    final pelo = _trazo(const Color(0xFFDB2777), a * .012);
    for (var d = 0.0; d < metrica.length; d += a * .05) {
      final tg = metrica.getTangentForOffset(d)!;
      final n = Offset(-tg.vector.dy, tg.vector.dx);
      canvas.drawLine(
        tg.position + n * a * .07,
        tg.position + n * a * .1,
        pelo,
      );
    }
  }

  void _rinon(Canvas canvas, Offset c, double a, double vejiga) {
    final rinon = Path()
      ..moveTo(c.dx - a * .05, c.dy - a * .42)
      ..cubicTo(
        c.dx - a * .5,
        c.dy - a * .45,
        c.dx - a * .5,
        c.dy + a * .15,
        c.dx - a * .05,
        c.dy + a * .1,
      )
      ..cubicTo(
        c.dx + a * .05,
        c.dy,
        c.dx - a * .08,
        c.dy - a * .12,
        c.dx + a * .02,
        c.dy - a * .2,
      )
      ..cubicTo(
        c.dx + a * .08,
        c.dy - a * .28,
        c.dx + a * .1,
        c.dy - a * .4,
        c.dx - a * .05,
        c.dy - a * .42,
      )
      ..close();
    canvas.drawPath(rinon, _relleno(const Color(0xFFB45309)));
    canvas.drawPath(rinon, _trazo(const Color(0xFF78350F), a * .025));
    // Uréter que baja hasta la vejiga.
    final ureter = Path()
      ..moveTo(c.dx - a * .02, c.dy - a * .14)
      ..cubicTo(
        c.dx + a * .15,
        c.dy,
        c.dx + a * .2,
        c.dy + a * .2,
        c.dx + a * .22,
        c.dy + a * .3,
      );
    canvas.drawPath(ureter, _trazo(const Color(0xFFFDE68A), a * .04));
    canvas.drawPath(ureter, _trazo(const Color(0xFFCA8A04), a * .012));
    final bolsa = Rect.fromCenter(
      center: c + Offset(a * .25, a * .4),
      width: a * .3,
      height: a * .22,
    );
    canvas.drawOval(bolsa, _relleno(const Color(0xFFFEF3C7)));
    canvas.save();
    canvas.clipPath(Path()..addOval(bolsa));
    final nivel = bolsa.bottom - bolsa.height * vejiga.clamp(0, 1);
    canvas.drawRect(
      Rect.fromLTRB(bolsa.left, nivel, bolsa.right, bolsa.bottom),
      _relleno(const Color(0xFFFACC15)),
    );
    canvas.restore();
    canvas.drawOval(bolsa, _trazo(const Color(0xFFCA8A04), a * .02));
    // Gotas de orina bajando por el uréter.
    if (t > 0 && t < 1) {
      final m = ureter.computeMetrics().first;
      for (final desfase in const [0.0, .33, .66]) {
        final f = (t * 2 + desfase) % 1;
        final punto = m.getTangentForOffset(m.length * f)!.position;
        canvas.drawCircle(punto, a * .02, _relleno(const Color(0xFFEAB308)));
      }
    }
  }

  @override
  bool shouldRepaint(PintorParada old) =>
      old.lugar != lugar || old.t != t || old.vejiga != vejiga;
}

/// Una parada vista de cerca: arriba, el órgano; en medio, la pared fina
/// con poros; abajo, el vaso sanguíneo con glóbulos rojos que van pasando.
/// Las sustancias se ponen encima, como widgets.
class PintorIntercambio extends CustomPainter {
  const PintorIntercambio({
    required this.lugar,
    required this.oxigeno,
    this.t = 0,
    this.vejiga = 0,
  });

  final String lugar;

  /// De 0 a 1, el color de los glóbulos rojos.
  final double oxigeno;

  /// De 0 a 1 mientras se termina el intercambio.
  final double t;

  /// En el riñón, lo llena que está la vejiga.
  final double vejiga;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      final h = c.maxHeight;
      final r = math.min(w * .05, h * .045);
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: h * .47,
            child: IlustracionEstatica(
              grupo: 'sangre',
              id: 'intercambio-$lugar',
              ajuste: BoxFit.cover,
              respaldo: CustomPaint(painter: _PintorFondoIntercambio(lugar)),
            ),
          ),
          Positioned.fill(
            top: h * .47,
            child: const IlustracionEstatica(
              grupo: 'sangre',
              id: 'capilar',
              ajuste: BoxFit.cover,
              respaldo: ColoredBox(color: Color(0xFFFFE4E6)),
            ),
          ),
          CustomPaint(painter: this),
          for (var i = 0; i < 4; i++)
            Positioned(
              left: (w + 4 * r) * ((i / 4 + t * .5) % 1) - 3 * r,
              top: h - r * 2.6,
              child: SizedBox.square(
                dimension: 2 * r,
                child: DibujoGlobuloSangre(oxigeno: oxigeno),
              ),
            ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pared = h * .47;
    if (lugar == 'rinon') _pintarVejiga(canvas, w, pared);
    // La pared: una membrana ondulada con poros por los que se pasa.
    final membrana = Path()..moveTo(0, pared);
    for (var x = 0.0; x <= w; x += w / 24) {
      membrana.lineTo(x, pared + math.sin(x / w * math.pi * 8) * h * .008);
    }
    canvas.drawPath(membrana, _trazo(const Color(0xFFDB2777), h * .018));
    for (var i = 1; i < 8; i++) {
      canvas.drawCircle(
        Offset(w * i / 8, pared),
        h * .012,
        _relleno(Colors.white),
      );
    }
  }

  void _pintarVejiga(Canvas canvas, double w, double pared) {
    // El tubito donde se forma la orina, que baja a la vejiga.
    final tubo = Path()
      ..moveTo(w * .05, pared * .55)
      ..cubicTo(w * .4, pared * .2, w * .6, pared * .9, w * .86, pared * .5);
    canvas.drawPath(tubo, _trazo(const Color(0xFFFDE68A), w * .05));
    canvas.drawPath(tubo, _trazo(const Color(0xFFCA8A04), w * .008));
    final bolsa = Rect.fromCenter(
      center: Offset(w * .9, pared * .28),
      width: w * .14,
      height: w * .11,
    );
    canvas.drawOval(bolsa, _relleno(const Color(0xFFFEF3C7)));
    canvas.save();
    canvas.clipPath(Path()..addOval(bolsa));
    canvas.drawRect(
      Rect.fromLTRB(
        bolsa.left,
        bolsa.bottom - bolsa.height * vejiga.clamp(0, 1),
        bolsa.right,
        bolsa.bottom,
      ),
      _relleno(const Color(0xFFFACC15)),
    );
    canvas.restore();
    canvas.drawOval(bolsa, _trazo(const Color(0xFFCA8A04), w * .008));
  }

  @override
  bool shouldRepaint(PintorIntercambio old) =>
      old.lugar != lugar || old.vejiga != vejiga;
}

class _PintorFondoIntercambio extends CustomPainter {
  const _PintorFondoIntercambio(this.lugar);

  final String lugar;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final pared = size.height;
    final h = pared / .47;
    // El órgano, arriba.
    final arriba = Rect.fromLTRB(0, 0, w, pared);
    switch (lugar) {
      case 'pulmones':
        canvas.drawRect(arriba, _relleno(const Color(0xFFE0F2FE)));
        // El alvéolo: una bolsita de aire.
        for (final (x, y, r) in [
          (.18, .2, .1),
          (.5, .14, .13),
          (.84, .22, .09),
        ]) {
          canvas.drawCircle(
            Offset(w * x, h * y),
            w * r,
            _trazo(const Color(0xFF7DD3FC), w * .012),
          );
        }
      case 'intestino':
        canvas.drawRect(arriba, _relleno(const Color(0xFFFCE7F3)));
        // Comida digerida: una papilla con grumos.
        for (var i = 0; i < 14; i++) {
          final x = (i * 37 % 100) / 100;
          final y = .06 + (i * 53 % 30) / 100;
          canvas.drawCircle(
            Offset(w * x, h * y),
            w * .018,
            _relleno(const Color(0xFFFBCFE8)),
          );
        }
      case 'rinon':
        canvas.drawRect(arriba, _relleno(const Color(0xFFFFEDD5)));
      default:
        canvas.drawRect(arriba, _relleno(const Color(0xFFF3D3C4)));
        // Fibras del músculo, largas y rayadas.
        final fibra = _trazo(const Color(0xFFD98C78), w * .02);
        for (var y = pared * .12; y < pared; y += pared * .16) {
          canvas.drawLine(Offset(0, y), Offset(w, y), fibra);
        }
    }
  }

  @override
  bool shouldRepaint(_PintorFondoIntercambio old) => old.lugar != lugar;
}

// --- Respirar con el diafragma ---

/// El pecho por dentro: tráquea, pulmones y diafragma. Con [llenado] a 1
/// los pulmones están llenos y el diafragma abajo.
class PintorDiafragma extends CustomPainter {
  const PintorDiafragma({
    required this.llenado,
    this.aire = 0,
    this.desplazamiento = 0,
    this.asa = false,
  });

  final double llenado;

  /// Lo que se ha movido el diafragma con el dedo, en fracción del ancho.
  final double desplazamiento;

  /// Si se dibuja el asa con flechas que invita a moverlo.
  final bool asa;

  /// Si el aire entra (1), sale (-1) o está quieto (0), para las flechas.
  final int aire;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final l = llenado.clamp(0.0, 1.0);
      final s = c.maxWidth / 100;
      final ancho = (54 + 12 * l) * s;
      return Stack(
        fit: StackFit.expand,
        children: [
          IlustracionEstatica(
            grupo: 'sangre',
            id: 'tronco-respiracion',
            respaldo: CustomPaint(painter: _PintorTroncoRespiracion(l)),
          ),
          Positioned(
            left: (c.maxWidth - ancho) / 2,
            top: (52 + 3 * l) * s - ancho / 2,
            child: IconoLugarSangre(lugar: 'pulmones', tamano: ancho),
          ),
          CustomPaint(painter: this),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final l = llenado.clamp(0.0, 1.0);
    // El diafragma: una cúpula bajo los pulmones que baja al coger aire.
    final y = (78 + 10 * l + desplazamiento * 100) * s;
    final cupula = Path()
      ..moveTo(16 * s, y + 6 * s)
      ..quadraticBezierTo(50 * s, y - (14 - 8 * l) * s, 84 * s, y + 6 * s);
    canvas.drawPath(cupula, _trazo(_musculo, 4.5 * s));
    canvas.drawPath(cupula, _trazo(const Color(0xFFB91C1C), 1 * s));
    if (asa) {
      // Un asa en lo alto de la cúpula con flechas arriba y abajo.
      final c = Offset(50 * s, y - (4 - 4 * l) * s);
      canvas.drawCircle(c, 5 * s, _relleno(Colors.white));
      canvas.drawCircle(c, 5 * s, _trazo(const Color(0xFFB91C1C), 1.2 * s));
      final f = _trazo(const Color(0xFFB91C1C), 1.4 * s);
      for (final dir in [-1.0, 1.0]) {
        final punta = c + Offset(0, dir * 3.2 * s);
        canvas.drawLine(punta, punta + Offset(-2 * s, -dir * 1.8 * s), f);
        canvas.drawLine(punta, punta + Offset(2 * s, -dir * 1.8 * s), f);
      }
    }
    if (aire != 0) {
      final flecha = _trazo(
        aire > 0 ? const Color(0xFF0EA5E9) : const Color(0xFF64748B),
        2.2 * s,
      );
      for (final x in [42.0, 58.0]) {
        final a = Offset(x * s, (aire > 0 ? 0 : 20) * s);
        final b = Offset(x * s, (aire > 0 ? 20 : 0) * s);
        canvas.drawLine(a, b, flecha);
        final dir = aire > 0 ? 1.0 : -1.0;
        canvas.drawLine(b, b + Offset(-3 * s, -3 * s * dir), flecha);
        canvas.drawLine(b, b + Offset(3 * s, -3 * s * dir), flecha);
      }
    }
  }

  @override
  bool shouldRepaint(PintorDiafragma old) =>
      old.llenado != llenado ||
      old.aire != aire ||
      old.desplazamiento != desplazamiento ||
      old.asa != asa;
}

class _PintorTroncoRespiracion extends CustomPainter {
  const _PintorTroncoRespiracion(this.llenado);

  final double llenado;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final tronco = RRect.fromLTRBR(
      (14 - 4 * llenado) * s,
      22 * s,
      (86 + 4 * llenado) * s,
      100 * s,
      Radius.circular(22 * s),
    );
    canvas.drawRRect(tronco, _relleno(_piel.withValues(alpha: .45)));
    canvas.drawRRect(tronco, _trazo(const Color(0xFFD9A07A), 1.5 * s));
    canvas.drawCircle(Offset(50 * s, 9 * s), 9 * s, _relleno(_piel));
    canvas.drawCircle(
      Offset(50 * s, 11 * s),
      1.6 * s,
      _relleno(const Color(0xFFD9A07A)),
    );
  }

  @override
  bool shouldRepaint(_PintorTroncoRespiracion old) => old.llenado != llenado;
}

/// Un dibujo pequeño de un sitio del cuerpo, para los botones.
class IconoLugarSangre extends StatelessWidget {
  const IconoLugarSangre({
    required this.lugar,
    this.tamano = 40,
    this.vejiga = 0,
    super.key,
  });

  final String lugar;
  final double tamano;
  final double vejiga;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'sangre',
      id: lugar,
      ajuste: BoxFit.contain,
      respaldo: CustomPaint(
        painter: PintorParada(
          lugar: lugar == 'fonendo' ? 'corazon' : lugar,
          vejiga: vejiga,
        ),
      ),
    ),
  );
}

class DibujoGlobuloSangre extends StatelessWidget {
  const DibujoGlobuloSangre({required this.oxigeno, super.key});

  final double oxigeno;

  @override
  Widget build(BuildContext context) => IlustracionEstatica(
    grupo: 'sangre',
    id: 'globulo-rojo',
    ajuste: BoxFit.contain,
    tinte: const Color(0xFF701529).withValues(alpha: .55 * (1 - oxigeno)),
    respaldo: CustomPaint(painter: _PintorGlobulo(oxigeno)),
  );
}

class _PintorGlobulo extends CustomPainter {
  const _PintorGlobulo(this.oxigeno);

  final double oxigeno;

  @override
  void paint(Canvas canvas, Size size) => globuloRojo(
    canvas,
    size.center(Offset.zero),
    size.width * .42,
    colorSangre(oxigeno),
  );

  @override
  bool shouldRepaint(_PintorGlobulo old) => old.oxigeno != oxigeno;
}
