import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/oscuras.dart';

import 'ilustracion_estatica.dart';

// Dibujos de «El laboratorio de la luz» (antes «La planta a oscuras»). La escena se pinta sobre un lienzo de
// 100 × 75. El cuarto tiene la ventana a la izquierda y el armario a la
// derecha; la caja tiene tres sitios posibles para el agujero.

/// Proporción alto/ancho de la escena.
const aspectoEscenaOscuras = .75;

const _pared = Color(0xFFFDF6E3);
const _suelo = Color(0xFFD6B98C);
const _madera = Color(0xFF8B5A2B);
const _maderaOscura = Color(0xFF5B3A1E);
const _carton = Color(0xFFD4A373);
const _cartonOscuro = Color(0xFF8C6239);
const _luz = Color(0xFFFDE047);
const _barro = Color(0xFFC2410C);

/// La escena del experimento. [crecimiento] es `null` mientras no han pasado
/// los días; [t] va de 0 a 1 y es lo que ha crecido la planta.
class PintorOscuras extends CustomPainter {
  const PintorOscuras({
    required this.escenario,
    required this.montaje,
    required this.crecimiento,
    required this.t,
    this.meta = '',
  });

  /// cuarto o caja.
  final String escenario;

  /// Dónde está la maceta, o `null` si aún no se ha elegido.
  final String? montaje;

  final String? crecimiento;
  final double t;
  final String meta;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 75), _relleno(_pared));
    canvas.drawRect(const Rect.fromLTWH(0, 66, 100, 9), _relleno(_suelo));
    if (escenario == 'caja') {
      _caja(canvas);
    } else {
      _cuarto(canvas);
    }
    canvas.restore();
  }

  void _cuarto(Canvas canvas) {
    // La ventana con el sol.
    const ventana = Rect.fromLTWH(5, 6, 34, 36);
    canvas.drawRect(ventana, _relleno(const Color(0xFFBAE6FD)));
    canvas.drawCircle(const Offset(15, 15), 6, _relleno(_luz));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        const Offset(15, 15) + Offset(math.cos(a), math.sin(a)) * 8,
        const Offset(15, 15) + Offset(math.cos(a), math.sin(a)) * 10.5,
        _trazo(_luz, 1.2),
      );
    }
    canvas.drawRect(ventana, _trazo(Colors.white, 2.4));
    canvas.drawLine(
      Offset(ventana.center.dx, ventana.top),
      Offset(ventana.center.dx, ventana.bottom),
      _trazo(Colors.white, 1.6),
    );
    canvas.drawLine(
      Offset(ventana.left, ventana.center.dy),
      Offset(ventana.right, ventana.center.dy),
      _trazo(Colors.white, 1.6),
    );
    // El alféizar.
    canvas.drawRect(const Rect.fromLTWH(2, 42, 40, 3), _relleno(_madera));
    // Luz que entra por la ventana.
    final rayo = Path()
      ..moveTo(39, 8)
      ..lineTo(60, 66)
      ..lineTo(36, 66)
      ..lineTo(39, 42)
      ..close();
    canvas.drawPath(rayo, _relleno(const Color(0x33FDE047)));

    // El armario, abierto y oscuro por dentro.
    const armario = Rect.fromLTWH(62, 4, 34, 62);
    canvas.drawRect(armario, _relleno(_maderaOscura));
    canvas.drawRect(armario.deflate(3), _relleno(const Color(0xFF111827)));
    canvas.drawRect(
      Rect.fromLTWH(armario.left + 3, 36, armario.width - 6, 2),
      _relleno(_maderaOscura),
    );
    // Las puertas, entornadas.
    final puerta = Path()
      ..moveTo(armario.left, armario.top)
      ..lineTo(armario.left - 6, armario.top + 4)
      ..lineTo(armario.left - 6, armario.bottom - 4)
      ..lineTo(armario.left, armario.bottom)
      ..close();
    canvas.drawPath(puerta, _relleno(_madera));

    final base = switch (montaje) {
      'ventana' => const Offset(22, 42),
      'armario' => const Offset(79, 63),
      _ => const Offset(50, 70),
    };
    final punta = switch (montaje) {
      'ventana' => const Offset(22, 12),
      'armario' => const Offset(79, 40),
      _ => const Offset(50, 46),
    };
    _maceta(canvas, base, punta, montaje == null);
  }

  void _caja(Canvas canvas) {
    // Una lámpara de sol fuera, que ilumina por donde haya agujero.
    const caja = Rect.fromLTWH(26, 16, 48, 52);
    canvas.drawRect(caja, _relleno(_cartonOscuro));
    canvas.drawRect(caja.deflate(3), _relleno(const Color(0xFF3B2A1A)));
    canvas.drawRect(caja, _trazo(_carton, 3));
    final agujero = switch (montaje) {
      'caja-izquierda' => const Offset(27.5, 28),
      'caja-arriba' => const Offset(50, 17.5),
      'caja-derecha' => const Offset(72.5, 28),
      _ => null,
    };
    if (agujero != null) {
      final rayo = switch (montaje) {
        'caja-izquierda' =>
          Path()
            ..moveTo(28, 23)
            ..lineTo(56, 52)
            ..lineTo(48, 64)
            ..lineTo(28, 33)
            ..close(),
        'caja-arriba' =>
          Path()
            ..moveTo(45, 18)
            ..lineTo(55, 18)
            ..lineTo(60, 64)
            ..lineTo(40, 64)
            ..close(),
        _ =>
          Path()
            ..moveTo(72, 23)
            ..lineTo(44, 52)
            ..lineTo(52, 64)
            ..lineTo(72, 33)
            ..close(),
      };
      canvas.drawPath(rayo, _relleno(const Color(0x44FDE047)));
      canvas.drawCircle(agujero, 4.2, _relleno(_luz));
      canvas.drawCircle(agujero, 4.2, _trazo(_cartonOscuro, 1));
    }
    final lugarMeta = switch (meta) {
      'izquierda' => const Offset(11, 26),
      'arriba' => const Offset(50, 7),
      'derecha' => const Offset(89, 26),
      _ => null,
    };
    if (lugarMeta != null) _mariposa(canvas, lugarMeta);

    const base = Offset(50, 65);
    final punta = switch (montaje) {
      'caja-izquierda' => const Offset(32, 30),
      'caja-derecha' => const Offset(68, 30),
      'caja-arriba' => const Offset(50, 22),
      _ => const Offset(50, 42),
    };
    _maceta(canvas, base, punta, montaje == null);
  }

  void _maceta(Canvas canvas, Offset base, Offset punta, bool sinSitio) {
    final estado = crecimiento;
    final crecido = estado == null ? .25 : .25 + .75 * t;
    final palida = estado == 'palida' && t > .2;
    final fin = Offset.lerp(base, punta, crecido)!;
    // El tallo se dobla poco a poco: el punto de control queda debajo del
    // final, como si la punta se fuese girando hacia la luz.
    final control = Offset(base.dx, (base.dy + fin.dy) / 2);
    Offset punto(double s) {
      final u = 1 - s;
      return base * (u * u) + control * (2 * u * s) + fin * (s * s);
    }

    final verde = palida
        ? Color.lerp(const Color(0xFF22A05A), const Color(0xFFE8E27A), t)!
        : const Color(0xFF22A05A);
    final grosor = palida ? 1.3 : 2.2;
    final tallo = Path()..moveTo(base.dx, base.dy);
    tallo.quadraticBezierTo(control.dx, control.dy, fin.dx, fin.dy);
    canvas.drawPath(
      tallo,
      _trazo(Color.lerp(verde, Colors.black, .1)!, grosor),
    );
    final pares = 1 + (crecido * 4).floor();
    final largo = palida ? 5.0 : 8.0;
    for (var i = 1; i <= pares; i++) {
      final s = i / (pares + .5);
      final p = punto(s);
      final siguiente = punto(math.min(1, s + .02));
      final rumbo = math.atan2(siguiente.dy - p.dy, siguiente.dx - p.dx);
      _hoja(canvas, p, rumbo - 1.1, largo * (1.1 - s * .4), verde);
      _hoja(canvas, p, rumbo + 1.1, largo * (1.1 - s * .4), verde);
    }
    _hoja(canvas, fin, -math.pi / 2 - .5, largo * .7, verde);
    _hoja(canvas, fin, -math.pi / 2 + .5, largo * .7, verde);

    // La maceta, delante del tallo.
    final maceta = Path()
      ..moveTo(base.dx - 7, base.dy - 2)
      ..lineTo(base.dx + 7, base.dy - 2)
      ..lineTo(base.dx + 5, base.dy + 8)
      ..lineTo(base.dx - 5, base.dy + 8)
      ..close();
    canvas.drawPath(maceta, _relleno(_barro));
    canvas.drawRect(
      Rect.fromLTWH(base.dx - 8, base.dy - 3.5, 16, 3),
      _relleno(const Color(0xFFEA580C)),
    );
    if (sinSitio) {
      canvas.drawCircle(
        base.translate(13, -10),
        5,
        _relleno(const Color(0xFFF59E0B)),
      );
      final tp = TextPainter(
        text: const TextSpan(
          text: '?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 7,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, base.translate(13 - tp.width / 2, -10 - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(PintorOscuras old) =>
      old.escenario != escenario ||
      old.montaje != montaje ||
      old.crecimiento != crecimiento ||
      old.t != t ||
      old.meta != meta;
}

/// Una planta pequeña tal como sale en cada predicción: sana, pálida o
/// doblada.
class PintorPrediccion extends CustomPainter {
  const PintorPrediccion(this.estado);

  final String estado;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 40, size.height / 40);
    const base = Offset(20, 32);
    final punta = switch (estado) {
      'doblada' => const Offset(8, 8),
      'palida' => const Offset(20, 2),
      _ => const Offset(20, 8),
    };
    final palida = estado == 'palida';
    final verde = palida ? const Color(0xFFD9D46A) : const Color(0xFF22A05A);
    final control = Offset(base.dx, (base.dy + punta.dy) / 2);
    final tallo = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(control.dx, control.dy, punta.dx, punta.dy);
    canvas.drawPath(tallo, _trazo(verde, palida ? 1.2 : 2));
    Offset punto(double s) {
      final u = 1 - s;
      return base * (u * u) + control * (2 * u * s) + punta * (s * s);
    }

    for (final s in const [.35, .7]) {
      final p = punto(s);
      _hoja(canvas, p, -math.pi / 2 - 1.1, palida ? 4 : 7, verde);
      _hoja(canvas, p, -math.pi / 2 + 1.1, palida ? 4 : 7, verde);
    }
    if (estado == 'doblada') {
      canvas.drawCircle(const Offset(4, 4), 3.5, _relleno(_luz));
    }
    final maceta = Path()
      ..moveTo(base.dx - 6, base.dy - 1)
      ..lineTo(base.dx + 6, base.dy - 1)
      ..lineTo(base.dx + 4.5, base.dy + 7)
      ..lineTo(base.dx - 4.5, base.dy + 7)
      ..close();
    canvas.drawPath(maceta, _relleno(_barro));
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPrediccion old) => old.estado != estado;
}

/// La hoja vista de cerca, como una fábrica. Si [encendida], brilla.
class PintorHojaFabrica extends CustomPainter {
  const PintorHojaFabrica({required this.encendida});

  final bool encendida;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 60);
    // El rabillo (peciolo) sale por la izquierda y la punta queda a la
    // derecha, un poco levantada, como una hoja de judía vista de cerca.
    const base = Offset(14, 32);
    const punta = Offset(95, 26);
    canvas.drawPath(
      Path()
        ..moveTo(1, 38)
        ..quadraticBezierTo(8, 35, base.dx, base.dy),
      _trazo(const Color(0xFF3F7D2C), 2.6),
    );
    final hoja = Path()
      ..moveTo(base.dx, base.dy)
      ..cubicTo(18, 12, 46, 3, 70, 8)
      ..cubicTo(84, 11, 91, 19, punta.dx, punta.dy)
      ..cubicTo(90, 36, 78, 48, 60, 52)
      ..cubicTo(40, 56, 20, 50, base.dx, base.dy)
      ..close();
    final clara = encendida ? const Color(0xFF6EE7A0) : const Color(0xFF4CC46E);
    final oscura = encendida
        ? const Color(0xFF22A05A)
        : const Color(0xFF1F8A4C);
    canvas.drawPath(
      hoja,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [clara, oscura],
        ).createShader(const Rect.fromLTWH(0, 4, 100, 52)),
    );
    if (encendida) {
      canvas.drawPath(
        hoja,
        Paint()
          ..color = const Color(0x55FDE047)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    // El nervio central se curva con la hoja y se estrecha hacia la punta.
    Offset central(double t) {
      const c = Offset(56, 26);
      final u = 1 - t;
      return base * (u * u) + c * (2 * u * t) + punta * (t * t);
    }

    final nervioCentral = Path()..moveTo(base.dx, base.dy);
    for (var i = 1; i <= 20; i++) {
      final p = central(i / 20 * .96);
      nervioCentral.lineTo(p.dx, p.dy);
    }
    final colorNervio = encendida
        ? const Color(0xFFD9F99D)
        : const Color(0xFFBBF7D0);
    canvas.drawPath(nervioCentral, _trazo(colorNervio, 1.6));
    // Los nervios secundarios salen alternos y se curvan hacia la punta.
    final nervio = _trazo(colorNervio.withValues(alpha: .85), .8);
    for (var i = 0; i < 6; i++) {
      final t = .14 + i * .13;
      final arranque = central(t);
      final largo = 18 * (1 - t * .65);
      for (final lado in const [-1.0, 1.0]) {
        final desfase = lado < 0 ? 0.0 : .05;
        final o = central(t + desfase);
        final fin = o + Offset(largo * .85, lado * largo * .6);
        final control = o + Offset(largo * .3, lado * largo * .42);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(control.dx, control.dy, fin.dx, fin.dy),
          nervio,
        );
      }
      if (arranque.dx > 90) break;
    }
    // Un brillo suave arriba y el borde un poco más oscuro.
    canvas.drawPath(
      Path()
        ..moveTo(24, 20)
        ..quadraticBezierTo(42, 9, 62, 10),
      _trazo(Colors.white.withValues(alpha: .35), 2.2),
    );
    canvas.drawPath(hoja, _trazo(Color.lerp(oscura, Colors.black, .3)!, 1.1));
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorHojaFabrica old) => old.encendida != encendida;
}

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round;

void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color,
) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final hoja = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(largo * .5, -largo * .4, largo, 0)
    ..quadraticBezierTo(largo * .5, largo * .4, 0, 0);
  canvas.drawPath(hoja, _relleno(color));
  canvas.restore();
}

void _mariposa(Canvas canvas, Offset c) {
  final ala = _relleno(const Color(0xFFF472B6));
  final alaBaja = _relleno(const Color(0xFFC084FC));
  canvas.drawOval(
    Rect.fromCenter(center: c.translate(-3.2, -2), width: 6, height: 5),
    ala,
  );
  canvas.drawOval(
    Rect.fromCenter(center: c.translate(3.2, -2), width: 6, height: 5),
    ala,
  );
  canvas.drawOval(
    Rect.fromCenter(center: c.translate(-2.4, 2), width: 4, height: 3.6),
    alaBaja,
  );
  canvas.drawOval(
    Rect.fromCenter(center: c.translate(2.4, 2), width: 4, height: 3.6),
    alaBaja,
  );
  canvas.drawLine(
    c.translate(0, -3),
    c.translate(0, 3.5),
    _trazo(const Color(0xFF1F2937), 1.2),
  );
}

/// Dibujo de cada cromo de «La planta a oscuras».
const cromosOscuras = {
  'planta-y-luz': ('cuarto', 'ventana', 'sana'),
  'crece-hacia-la-luz': ('caja', 'caja-derecha', 'derecha'),
  'hoja-fabrica': ('hoja', '', ''),
};

/// Miniatura de un cromo de «La planta a oscuras».
class MiniaturaOscuras extends StatelessWidget {
  const MiniaturaOscuras({required this.cromo, this.alto = 64, super.key});

  final String cromo;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final (escenario, montaje, crecimiento) = cromosOscuras[cromo]!;
    final pintor = escenario == 'hoja'
        ? const PintorHojaFabrica(encendida: true) as CustomPainter
        : PintorOscuras(
            escenario: escenario,
            montaje: montaje,
            crecimiento: crecimiento,
            t: 1,
          );
    final ancho = escenario == 'hoja' ? alto / .6 : alto / aspectoEscenaOscuras;
    return ClipRRect(
      borderRadius: BorderRadius.circular(alto * .12),
      child: SizedBox(
        width: ancho,
        height: alto,
        child: CustomPaint(painter: pintor),
      ),
    );
  }
}

// --- El laboratorio de la luz ---

/// Verde de una planta con luz y amarillo de una planta a oscuras.
const verdeJudia = Color(0xFF22A05A);
const palidaJudia = Color(0xFFE8E27A);

/// Una judía recta de [alto] (en unidades del lienzo) que sale de [base].
/// [palidez] va de 0 (verde y fuerte) a 1 (pálida, fina y con hojas
/// pequeñas).
void pintarJudia(
  Canvas canvas,
  Offset base,
  double alto, {
  double palidez = 0,
  double escala = 1,
  String? etiqueta,
  bool conMaceta = true,
}) {
  final verde = Color.lerp(verdeJudia, palidaJudia, palidez)!;
  final grosor = (2.4 - 1.3 * palidez) * escala;
  final punta = base.translate(0, -alto);
  canvas.drawLine(
    base,
    punta,
    _trazo(Color.lerp(verde, Colors.black, .12)!, grosor),
  );
  final largo = (8 - 4 * palidez) * escala;
  final pares = math.max(1, (alto / (14 * escala)).floor());
  for (var i = 1; i <= pares; i++) {
    final p = Offset.lerp(base, punta, i / (pares + .6))!;
    final l = largo * (1.05 - i / (pares + 1) * .35);
    _hoja(canvas, p, -math.pi / 2 - 1.15, l, verde);
    _hoja(canvas, p, -math.pi / 2 + 1.15, l, verde);
  }
  _hoja(canvas, punta, -math.pi / 2 - .5, largo * .75, verde);
  _hoja(canvas, punta, -math.pi / 2 + .5, largo * .75, verde);
  if (conMaceta) _macetaSola(canvas, base, escala, etiqueta);
}

void _macetaSola(Canvas canvas, Offset base, double escala, String? etiqueta) {
  final e = escala;
  final maceta = Path()
    ..moveTo(base.dx - 7 * e, base.dy - 2 * e)
    ..lineTo(base.dx + 7 * e, base.dy - 2 * e)
    ..lineTo(base.dx + 5 * e, base.dy + 8 * e)
    ..lineTo(base.dx - 5 * e, base.dy + 8 * e)
    ..close();
  canvas.drawPath(maceta, _relleno(_barro));
  canvas.drawRect(
    Rect.fromLTWH(base.dx - 8 * e, base.dy - 3.5 * e, 16 * e, 3 * e),
    _relleno(const Color(0xFFEA580C)),
  );
  if (etiqueta != null) {
    _texto(
      canvas,
      etiqueta,
      base.translate(0, 3.5 * e),
      tamano: 5 * e,
      color: Colors.white,
    );
  }
}

void _texto(
  Canvas canvas,
  String texto,
  Offset centro, {
  double tamano = 4,
  Color color = const Color(0xFF1F2937),
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        color: color,
        fontSize: tamano,
        fontWeight: FontWeight.w900,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, centro.translate(-tp.width / 2, -tp.height / 2));
}

void _ventana(Canvas canvas, Rect ventana) {
  canvas.drawRect(ventana, _relleno(const Color(0xFFBAE6FD)));
  final sol = ventana.topLeft.translate(
    ventana.width * .3,
    ventana.height * .25,
  );
  canvas.drawCircle(sol, 5, _relleno(_luz));
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    canvas.drawLine(
      sol + Offset(math.cos(a), math.sin(a)) * 7,
      sol + Offset(math.cos(a), math.sin(a)) * 9,
      _trazo(_luz, 1.1),
    );
  }
  canvas.drawRect(ventana, _trazo(Colors.white, 2.4));
  canvas.drawLine(
    Offset(ventana.center.dx, ventana.top),
    Offset(ventana.center.dx, ventana.bottom),
    _trazo(Colors.white, 1.4),
  );
}

void _armario(Canvas canvas, Rect armario) {
  canvas.drawRect(armario, _relleno(_maderaOscura));
  canvas.drawRect(armario.deflate(3), _relleno(const Color(0xFF111827)));
  final puerta = Path()
    ..moveTo(armario.left, armario.top)
    ..lineTo(armario.left - 6, armario.top + 4)
    ..lineTo(armario.left - 6, armario.bottom - 4)
    ..lineTo(armario.left, armario.bottom)
    ..close();
  canvas.drawPath(puerta, _relleno(_madera));
}

/// El hueco del cuarto donde se pone una maceta en [sitio] (en el lienzo de
/// 100 × 75).
Rect huecoCuarto(String sitio) => switch (sitio) {
  'ventana' => Rect.fromCenter(
    center: const Offset(22, 37),
    width: 24,
    height: 22,
  ),
  _ => Rect.fromCenter(center: const Offset(79, 55), width: 24, height: 22),
};

void _discontinuo(Canvas canvas, Path path, Paint pintura) {
  for (final medida in path.computeMetrics()) {
    for (var d = 0.0; d < medida.length; d += 4) {
      canvas.drawPath(medida.extractPath(d, d + 2.2), pintura);
    }
  }
}

/// Dónde se dibuja cada maceta del cuarto (en el lienzo de 100 × 75).
Offset baseMacetaCuarto(
  String maceta,
  String? sitio,
  Map<String, String?> sitios,
) {
  final juntas =
      sitio != null && sitios.values.where((s) => s == sitio).length > 1;
  final i = maceta == 'a' ? 0 : 1;
  return switch (sitio) {
    'ventana' => Offset(juntas ? 15.0 + 15 * i : 22, 46),
    'armario' => Offset(juntas ? 72.0 + 14 * i : 79, 64),
    _ => Offset(38.0 + 12 * i, 66),
  };
}

/// El cuarto de Fácil: la ventana a la izquierda, el armario a la derecha y
/// las dos macetas donde estén.
class PintorCuarto extends CustomPainter {
  const PintorCuarto({
    required this.sitios,
    this.seleccionada,
    this.regadas = const {},
    this.humedad = const {},
    this.oculta,
    this.conFondo = true,
  });

  final Map<String, String?> sitios;
  final String? seleccionada;
  final bool conFondo;

  /// La maceta que se está arrastrando: no se dibuja en su sitio.
  final String? oculta;

  /// Las macetas que ya se han regado: se ve la tierra mojada y gotas.
  final Set<String> regadas;

  /// Lo mojada que está la tierra de cada maceta, de 0 a 1.
  final Map<String, double> humedad;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    if (conFondo) {
      canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 75), _relleno(_pared));
      canvas.drawRect(const Rect.fromLTWH(0, 66, 100, 9), _relleno(_suelo));
      _ventana(canvas, const Rect.fromLTWH(5, 6, 34, 36));
      canvas.drawRect(const Rect.fromLTWH(2, 46, 40, 3), _relleno(_madera));
      _armario(canvas, const Rect.fromLTWH(62, 4, 34, 62));
    }
    // Los huecos donde se pone una maceta, si están libres.
    for (final sitio in sitiosLuz) {
      if (sitios.values.contains(sitio)) continue;
      final hueco = RRect.fromRectAndRadius(
        huecoCuarto(sitio),
        const Radius.circular(5),
      );
      final activo = seleccionada != null || oculta != null;
      canvas.drawRRect(
        hueco,
        _relleno(
          sitio == 'armario'
              ? Color(activo ? 0x55F59E0B : 0x33FFFFFF)
              : Color(activo ? 0x55F59E0B : 0x66FFFFFF),
        ),
      );
      _discontinuo(
        canvas,
        Path()..addRRect(hueco),
        _trazo(
          activo
              ? const Color(0xFFF59E0B)
              : sitio == 'armario'
              ? const Color(0xCCFDE68A)
              : const Color(0xFF8B5A2B),
          .9,
        ),
      );
      // Una maceta en sombra para que se vea qué va ahí.
      final base = baseMacetaCuarto('a', sitio, const {});
      canvas.drawPath(
        Path()
          ..moveTo(base.dx - 5, base.dy - 7)
          ..lineTo(base.dx + 5, base.dy - 7)
          ..lineTo(base.dx + 4, base.dy - 1)
          ..lineTo(base.dx - 4, base.dy - 1)
          ..close(),
        _relleno(
          sitio == 'armario'
              ? const Color(0x55FDE68A)
              : const Color(0x558B5A2B),
        ),
      );
    }
    for (final m in sitios.keys) {
      if (m == oculta) continue;
      final base = baseMacetaCuarto(m, sitios[m], sitios);
      if (m == seleccionada) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: base.translate(0, -7),
              width: 15,
              height: 19,
            ),
            const Radius.circular(4),
          ),
          _trazo(const Color(0xFFF59E0B), 1.4),
        );
      }
      pintarJudia(canvas, base, 5, escala: .8, etiqueta: m.toUpperCase());
      final mojada = regadas.contains(m) ? 1.0 : humedad[m] ?? 0;
      canvas.drawOval(
        Rect.fromCenter(
          center: base.translate(0, -2.9),
          width: 11,
          height: 1.8,
        ),
        _relleno(
          Color.lerp(const Color(0xFF9A6B3F), const Color(0xFF3B2512), mojada)!,
        ),
      );
      if (regadas.contains(m)) {
        for (final d in const [
          Offset(-6, -9),
          Offset(6, -11),
          Offset(0, -14),
        ]) {
          _gota(canvas, base + d, 1.6);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorCuarto old) =>
      old.conFondo != conFondo ||
      old.sitios.toString() != sitios.toString() ||
      old.seleccionada != seleccionada ||
      old.oculta != oculta ||
      old.regadas.length != regadas.length ||
      old.humedad.toString() != humedad.toString();
}

/// Las dos plantas en su sitio, con una regla en medio. [plantas] lleva, en
/// orden, la etiqueta, el sitio, lo que mide en centímetros y su palidez.
class PintorBanco extends CustomPainter {
  const PintorBanco({
    required this.plantas,
    this.maximo = 16,
    this.conTallos = true,
  });

  final List<(String, String, double, double)> plantas;
  final int maximo;
  final bool conTallos;

  static const _abajo = 68.0;
  static const _porCm = 3.4;

  Widget construirEscena(int dia) {
    final fase = switch (dia) {
      >= 10 => 10,
      >= 8 => 8,
      >= 5 => 5,
      >= 2 => 2,
      _ => null,
    };
    if (fase == null) return CustomPaint(painter: this);
    return LayoutBuilder(
      builder: (context, c) {
        final sx = c.maxWidth / 100;
        final sy = c.maxHeight / 75;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: PintorBanco(
                  plantas: plantas,
                  maximo: maximo,
                  conTallos: false,
                ),
              ),
              for (final (i, (_, sitio, cm, palidez)) in plantas.indexed)
                Positioned(
                  left: (i == 0 ? 11 : 61) * sx,
                  top: (_abajo - cm * _porCm) * sy,
                  width: 28 * sx,
                  height: math.max(1, cm * _porCm - 2) * sy,
                  child: IlustracionEstatica(
                    grupo: 'luz',
                    id: 'judia-${sitio == 'armario' ? 'oscuras' : 'luz'}-$fase',
                    respaldo: CustomPaint(
                      painter: _PintorTalloBanco(
                        escala: sx,
                        escalaVertical: sy,
                        centimetros: cm,
                        palidez: palidez,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    // Mitad con luz y mitad a oscuras.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 50, 75),
      _relleno(const Color(0xFFE0F2FE)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(50, 0, 50, 75),
      _relleno(const Color(0xFF1F2937)),
    );
    canvas.drawCircle(const Offset(8, 8), 4.5, _relleno(_luz));
    canvas.drawCircle(
      const Offset(92, 8),
      4,
      _relleno(const Color(0xFF94A3B8)),
    );
    canvas.drawCircle(
      const Offset(93.6, 6.8),
      3.4,
      _relleno(const Color(0xFF1F2937)),
    );
    canvas.drawRect(const Rect.fromLTWH(0, 70, 100, 5), _relleno(_madera));

    // La regla, de 0 a [maximo] cm, desde la base de las macetas.
    final regla = Rect.fromLTWH(
      46,
      _abajo - maximo * _porCm - 2,
      8,
      maximo * _porCm + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(1)),
      _relleno(const Color(0xFFFDE68A)),
    );
    for (var cm = 0; cm <= maximo; cm++) {
      final y = _abajo - cm * _porCm;
      final largo = cm.isEven ? 3.0 : 1.6;
      canvas.drawLine(
        Offset(46, y),
        Offset(46 + largo, y),
        _trazo(const Color(0xFF78350F), .5),
      );
      canvas.drawLine(
        Offset(54, y),
        Offset(54 - largo, y),
        _trazo(const Color(0xFF78350F), .5),
      );
      if (cm.isEven && cm > 0) {
        _texto(
          canvas,
          '$cm',
          Offset(50, y),
          tamano: 2.6,
          color: const Color(0xFF78350F),
        );
      }
    }

    for (final (i, (etiqueta, sitio, cm, palidez)) in plantas.indexed) {
      final x = i == 0 ? 25.0 : 75.0;
      final alto = cm * _porCm;
      // Una línea de puntos desde la punta hasta la regla.
      final y = _abajo - alto;
      final punteado = _trazo(
        sitio == 'armario' ? const Color(0xFFFDE68A) : const Color(0xFF0369A1),
        .5,
      );
      final desde = i == 0 ? x + 4 : x - 4;
      final hasta = i == 0 ? 46.0 : 54.0;
      for (
        var d = desde;
        i == 0 ? d < hasta : d > hasta;
        d += i == 0 ? 2 : -2
      ) {
        canvas.drawLine(
          Offset(d, y),
          Offset(d + (i == 0 ? 1 : -1), y),
          punteado,
        );
      }
      final base = Offset(x, _abajo);
      if (conTallos) {
        pintarJudia(
          canvas,
          base,
          alto,
          palidez: palidez,
          escala: .9,
          etiqueta: etiqueta,
        );
      } else {
        _macetaSola(canvas, base, .9, etiqueta);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorBanco old) =>
      old.plantas.toString() != plantas.toString() ||
      old.maximo != maximo ||
      old.conTallos != conTallos;
}

class _PintorTalloBanco extends CustomPainter {
  const _PintorTalloBanco({
    required this.escala,
    required this.escalaVertical,
    required this.centimetros,
    required this.palidez,
  });

  final double escala;
  final double escalaVertical;
  final double centimetros;
  final double palidez;

  @override
  void paint(Canvas canvas, Size size) {
    final alto = centimetros * PintorBanco._porCm;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(escala, escalaVertical);
    pintarJudia(
      canvas,
      Offset(14, alto),
      alto,
      palidez: palidez,
      escala: .9,
      conMaceta: false,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorTalloBanco old) =>
      escala != old.escala ||
      escalaVertical != old.escalaVertical ||
      centimetros != old.centimetros ||
      palidez != old.palidez;
}

/// Geometría de la caja laberinto dentro de un lienzo de [size].
class GeometriaCaja {
  GeometriaCaja(this.columnas, this.filas, Size size) {
    final ancho = size.width * .62;
    celda = math.min(ancho / columnas, size.height * .78 / filas);
    final w = celda * columnas;
    final h = celda * filas;
    caja = Rect.fromLTWH((size.width - w) / 2, size.height * .14, w, h);
  }

  final int columnas;
  final int filas;
  late final double celda;
  late final Rect caja;

  /// El centro de la casilla (fila 0 es la de abajo).
  Offset centro(int fila, int col) =>
      Offset(caja.left + (col + .5) * celda, caja.bottom - (fila + .5) * celda);

  /// El hueco de un tabique encima de [fila], en la columna [col].
  Rect hueco(int fila, int col) => Rect.fromCenter(
    center: Offset(
      caja.left + (col + .5) * celda,
      caja.bottom - (fila + 1) * celda,
    ),
    width: celda * .8,
    height: celda * .5,
  );
}

/// La caja laberinto. [elegidos] son los huecos que ha tocado el niño
/// (fila → columna); [camino] es por dónde crece el tallo, que se dibuja
/// hasta [t] (de 0 a 1).
class PintorCaja extends CustomPainter {
  const PintorCaja({
    required this.caja,
    this.elegidos = const {},
    this.camino = const [],
    this.t = 0,
    this.cerrada = false,
    this.trazo = const [],
  });

  /// El camino que dibuja el niño con el dedo, en píxeles.
  final List<Offset> trazo;

  final CajaDibujo caja;
  final Map<int, int> elegidos;
  final List<(int, int)> camino;
  final double t;
  final bool cerrada;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final g = GeometriaCaja(caja.columnas, caja.filas, c.biggest);
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: _pared),
          Positioned.fromRect(
            rect: g.caja.inflate(g.celda * .12),
            child: const IlustracionEstatica(
              grupo: 'luz',
              id: 'caja-laberinto',
              respaldo: ColoredBox(
                color: _cartonOscuro,
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: ColoredBox(color: Color(0xFF3B2A1A)),
                ),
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
    final g = GeometriaCaja(caja.columnas, caja.filas, size);
    final r = g.caja;
    final grosor = g.celda * .12;
    // El agujero y la luz que entra.
    if (!cerrada) {
      final (fila, col) = caja.salida;
      final c = g.centro(fila, col);
      final agujero = switch (caja.lado) {
        'arriba' => Offset(c.dx, r.top - grosor / 2),
        'izquierda' => Offset(r.left - grosor / 2, c.dy),
        _ => Offset(r.right + grosor / 2, c.dy),
      };
      final sol = switch (caja.lado) {
        'arriba' => agujero.translate(0, -g.celda * .55),
        'izquierda' => agujero.translate(-g.celda * .55, 0),
        _ => agujero.translate(g.celda * .55, 0),
      };
      canvas.drawCircle(c, g.celda * .45, _relleno(const Color(0x33FDE047)));
      canvas.drawRect(
        Rect.fromCenter(
          center: agujero,
          width: g.celda * .5,
          height: g.celda * .5,
        ),
        _relleno(_luz),
      );
      canvas.drawCircle(sol, g.celda * .2, _relleno(_luz));
    }

    // Los tabiques, con sus huecos.
    final carton = _relleno(_carton);
    for (final tabique in caja.tabiques) {
      final y = r.bottom - (tabique.$1 + 1) * g.celda;
      for (var col = 0; col < caja.columnas; col++) {
        final tramo = Rect.fromLTWH(
          r.left + col * g.celda,
          y - grosor / 2,
          g.celda,
          grosor,
        );
        if (!tabique.$2.contains(col)) {
          canvas.drawRect(tramo, carton);
        } else if (elegidos[tabique.$1] == col) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              g.hueco(tabique.$1, col),
              Radius.circular(g.celda * .12),
            ),
            _trazo(const Color(0xFFF59E0B), g.celda * .07),
          );
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              g.hueco(tabique.$1, col),
              Radius.circular(g.celda * .12),
            ),
            _trazo(const Color(0x88FDF6E3), g.celda * .03),
          );
        }
      }
    }

    // El tallo.
    final base = Offset(
      g.centro(0, caja.columnas ~/ 2).dx,
      r.bottom - g.celda * .18,
    );
    if (camino.isNotEmpty && t > 0) {
      final puntos = [
        base,
        for (final (f, c) in camino.skip(1)) g.centro(f, c),
      ];
      final (fila, col) = caja.salida;
      final fuera = switch (caja.lado) {
        'arriba' => g.centro(fila, col).translate(0, -g.celda * .75),
        'izquierda' => g.centro(fila, col).translate(-g.celda * .75, 0),
        _ => g.centro(fila, col).translate(g.celda * .75, 0),
      };
      puntos.add(fuera);
      final tallo = _caminoSuave(puntos);
      final medida = tallo.computeMetrics().first;
      final trozo = medida.extractPath(0, medida.length * t);
      canvas.drawPath(trozo, _trazo(const Color(0xFF15803D), g.celda * .1));
      final n = (6 * t).floor();
      for (var i = 1; i <= n; i++) {
        final pos = medida.getTangentForOffset(medida.length * i / 7)!;
        final a = -pos.angle;
        _hoja(canvas, pos.position, a - 1.2, g.celda * .28, verdeJudia);
        _hoja(canvas, pos.position, a + 1.2, g.celda * .28, verdeJudia);
      }
    } else if (cerrada && t > 0) {
      pintarJudia(
        canvas,
        base,
        g.celda * (caja.filas - .6) * t,
        palidez: 1,
        escala: g.celda / 30,
      );
    }
    _macetaSola(canvas, base, g.celda / 30, null);
    if (trazo.length > 1) {
      final linea = Path()..moveTo(trazo.first.dx, trazo.first.dy);
      for (final p in trazo.skip(1)) {
        linea.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        linea,
        _trazo(const Color(0xCCF59E0B), g.celda * .08)
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(PintorCaja old) =>
      old.caja != caja ||
      old.elegidos.toString() != elegidos.toString() ||
      old.camino != camino ||
      old.t != t ||
      old.cerrada != cerrada ||
      old.trazo.length != trazo.length;
}

/// Lo que hace falta para dibujar una caja, sin depender del modelo.
class CajaDibujo {
  const CajaDibujo({
    required this.columnas,
    required this.filas,
    required this.tabiques,
    required this.lado,
    required this.salida,
  });

  final int columnas;
  final int filas;

  /// (fila, huecos) de cada tabique.
  final List<(int, List<int>)> tabiques;
  final String lado;
  final (int, int) salida;
}

Path _caminoSuave(List<Offset> puntos) {
  final camino = Path()..moveTo(puntos.first.dx, puntos.first.dy);
  for (var i = 1; i < puntos.length - 1; i++) {
    final medio = Offset.lerp(puntos[i], puntos[i + 1], .5)!;
    camino.quadraticBezierTo(puntos[i].dx, puntos[i].dy, medio.dx, medio.dy);
  }
  camino.lineTo(puntos.last.dx, puntos.last.dy);
  return camino;
}

enum _CapaElodea { fondo, lampara, vaso, burbujas }

/// La elodea en un vaso de agua con una lámpara a [distancia] cm (de 10 a
/// 50). Las burbujas suben según [fase] (de 0 a 1); [cuantas] es cuántas se
/// ven a la vez.
class PintorElodea extends CustomPainter {
  const PintorElodea({
    required this.distancia,
    this.encendida = true,
    this.fase = 0,
    this.cuantas = 0,
    this.burbujas,
  }) : _capa = null;

  const PintorElodea._(
    this._capa, {
    required this.distancia,
    required this.encendida,
    required this.fase,
    required this.cuantas,
    required this.burbujas,
  });

  final int distancia;
  final bool encendida;
  final double fase;
  final int cuantas;
  final _CapaElodea? _capa;

  /// Dónde está cada burbuja que sube, si se anima desde fuera. Si no, se
  /// reparten [cuantas] según [fase].
  final List<Offset>? burbujas;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final x = 62 - distancia * 1.1;
      Widget pintar(_CapaElodea capa) => CustomPaint(
        painter: PintorElodea._(
          capa,
          distancia: distancia,
          encendida: encendida,
          fase: fase,
          cuantas: cuantas,
          burbujas: burbujas,
        ),
      );
      final sx = c.maxWidth / 100;
      final sy = c.maxHeight / 60;
      Widget pieza(String id, _CapaElodea capa, Rect area) => Positioned(
        left: area.left * sx,
        top: area.top * sy,
        width: area.width * sx,
        height: area.height * sy,
        child: IlustracionEstatica(
          grupo: 'luz',
          id: id,
          respaldo: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -area.left * sx,
                top: -area.top * sy,
                width: c.maxWidth,
                height: c.maxHeight,
                child: pintar(capa),
              ),
            ],
          ),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          pintar(_CapaElodea.fondo),
          pieza(
            'lampara',
            _CapaElodea.lampara,
            Rect.fromLTWH(x - 9, 17, 15, 35),
          ),
          pieza(
            'elodea',
            _CapaElodea.vaso,
            const Rect.fromLTWH(66, 14, 26, 38),
          ),
          pintar(_CapaElodea.burbujas),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final capa = _capa;
    canvas.save();
    canvas.scale(size.width / 100, size.height / 60);
    // La lámpara, más lejos cuanto mayor es la distancia.
    final x = 62 - distancia * 1.1;
    final cabeza = Offset(x, 22);
    final fondo = capa == null || capa == _CapaElodea.fondo;
    if (fondo) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 60),
        _relleno(encendida ? _pared : const Color(0xFF334155)),
      );
      canvas.drawRect(const Rect.fromLTWH(0, 52, 100, 8), _relleno(_madera));
    }
    if (fondo && encendida) {
      final intensidad = (10 / distancia).clamp(0.0, 1.0);
      final cono = Path()
        ..moveTo(cabeza.dx + 4, cabeza.dy - 3)
        ..lineTo(70, 12)
        ..lineTo(70, 50)
        ..lineTo(cabeza.dx + 4, cabeza.dy + 3)
        ..close();
      canvas.drawPath(
        cono,
        _relleno(_luz.withValues(alpha: .15 + .45 * intensidad)),
      );
    }
    if (capa == null || capa == _CapaElodea.lampara) {
      canvas.drawLine(
        Offset(x - 4, 52),
        Offset(x - 4, 26),
        _trazo(const Color(0xFF475569), 1.6),
      );
      canvas.drawLine(
        Offset(x - 4, 26),
        cabeza,
        _trazo(const Color(0xFF475569), 1.6),
      );
      canvas.drawRect(
        Rect.fromLTWH(x - 9, 50, 10, 2.5),
        _relleno(const Color(0xFF475569)),
      );
      final pantalla = Path()
        ..moveTo(cabeza.dx - 2, cabeza.dy - 5)
        ..lineTo(cabeza.dx + 5, cabeza.dy - 3)
        ..lineTo(cabeza.dx + 5, cabeza.dy + 3)
        ..lineTo(cabeza.dx - 2, cabeza.dy + 5)
        ..close();
      canvas.drawPath(pantalla, _relleno(const Color(0xFF0EA5E9)));
      canvas.drawCircle(
        cabeza.translate(5.5, 0),
        2,
        _relleno(encendida ? _luz : const Color(0xFF94A3B8)),
      );
    }

    // El vaso con agua.
    if (capa == null || capa == _CapaElodea.vaso) {
      const vaso = Rect.fromLTWH(66, 14, 26, 38);
      canvas.drawRect(
        Rect.fromLTWH(vaso.left, vaso.top + 5, vaso.width, vaso.height - 5),
        _relleno(const Color(0x6638BDF8)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(vaso.left, vaso.top)
          ..lineTo(vaso.left, vaso.bottom)
          ..lineTo(vaso.right, vaso.bottom)
          ..lineTo(vaso.right, vaso.top),
        _trazo(const Color(0xFF64748B), 1),
      );
      // La elodea: un tallo con hojitas en verticilo.
      const tallo = Offset(79, 50);
      canvas.drawLine(
        tallo,
        const Offset(79, 24),
        _trazo(const Color(0xFF166534), 1),
      );
      for (var y = 48.0; y > 25; y -= 3.2) {
        for (final a in const [-1.0, -.4, .4, 1.0]) {
          _hoja(canvas, Offset(79, y), -math.pi / 2 + a * 1.3, 3.4, verdeJudia);
        }
      }
    }
    // Las burbujas suben desde las hojas hasta la superficie.
    final sueltas = burbujas;
    final dibujarBurbujas =
        (capa == null || capa == _CapaElodea.burbujas) && encendida;
    if (dibujarBurbujas && sueltas != null) {
      for (final b in sueltas) {
        canvas.drawCircle(b, 1.1, _trazo(Colors.white, .5));
      }
    } else if (dibujarBurbujas && cuantas > 0) {
      final azar = math.Random(3);
      for (var i = 0; i < cuantas; i++) {
        final desfase = azar.nextDouble();
        final dx = (azar.nextDouble() - .5) * 8;
        final p = (fase + desfase) % 1;
        final y = 46 - p * 26;
        canvas.drawCircle(
          Offset(79 + dx, y),
          .9 + azar.nextDouble() * .5,
          _trazo(Colors.white, .5),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorElodea old) =>
      old._capa != _capa ||
      old.distancia != distancia ||
      old.encendida != encendida ||
      old.fase != fase ||
      old.cuantas != cuantas ||
      burbujas != null;

  /// Distancia de la lámpara (en cm) que corresponde a la posición [x] del
  /// lienzo de 100 de ancho.
  static double distanciaEn(double x) => (62 - x) / 1.1;
}

/// Un lago visto de lado: plantas en la orilla poco honda y el fondo hondo
/// sin plantas. El agua es del mismo color en todas partes.
class PintorLago extends CustomPainter {
  const PintorLago();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 60);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 60),
      _relleno(const Color(0xFFE0F2FE)),
    );
    canvas.drawCircle(const Offset(12, 7), 5, _relleno(_luz));
    const superficie = 14.0;
    canvas.drawRect(
      const Rect.fromLTWH(0, superficie, 100, 46),
      _relleno(const Color(0xFF7DD3FC)),
    );
    // El fondo: sube hacia la orilla de la izquierda.
    final fondo = Path()
      ..moveTo(0, superficie)
      ..lineTo(8, superficie)
      ..quadraticBezierTo(22, 20, 34, 30)
      ..quadraticBezierTo(48, 52, 100, 55)
      ..lineTo(100, 60)
      ..lineTo(0, 60)
      ..close();
    canvas.drawPath(fondo, _relleno(const Color(0xFFD6B98C)));
    canvas.drawLine(
      const Offset(0, superficie),
      const Offset(100, superficie),
      _trazo(const Color(0xFF0284C7), .8),
    );
    // Plantas en la orilla, donde el agua es poco honda.
    for (final (x, y, alto) in const [
      (11.0, 16.0, 6.0),
      (15.0, 17.5, 8.0),
      (19.0, 19.5, 9.0),
      (23.0, 22.0, 9.0),
      (27.0, 25.0, 8.0),
      (31.0, 28.0, 6.0),
    ]) {
      final base = Offset(x, y);
      canvas.drawLine(
        base,
        base.translate(0, -alto),
        _trazo(const Color(0xFF166534), .8),
      );
      for (var h = 1.5; h < alto; h += 2) {
        _hoja(
          canvas,
          base.translate(0, -h),
          -math.pi / 2 - .9,
          2.2,
          verdeJudia,
        );
        _hoja(
          canvas,
          base.translate(0, -h),
          -math.pi / 2 + .9,
          2.2,
          verdeJudia,
        );
      }
    }
    // Unas piedras en el fondo hondo.
    for (final (x, y) in const [(60.0, 53.0), (74.0, 54.0), (88.0, 54.5)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 5, height: 2.4),
        _relleno(const Color(0xFF94A3B8)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorLago old) => false;
}

void _gota(Canvas canvas, Offset c, double r) {
  final gota = Path()
    ..moveTo(c.dx, c.dy - r * 1.8)
    ..quadraticBezierTo(c.dx + r * 1.2, c.dy, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * 1.2, c.dy, c.dx, c.dy - r * 1.8)
    ..close();
  canvas.drawPath(gota, _relleno(const Color(0xFF38BDF8)));
}

/// Una judía en el alféizar de una ventana. [curva] es hacia dónde se dobla:
/// -1 hacia la ventana, 0 recta y 1 hacia dentro. [palidez] va de 0 a 1. Si
/// [girada], se dibuja una flecha de giro en la maceta.
class PintorVentana extends CustomPainter {
  const PintorVentana({
    this.curva = 0,
    this.palidez = 0,
    this.girada = false,
    this.solo = false,
    this.conTallo = true,
  });

  final double curva;
  final double palidez;
  final bool girada;

  /// Sin habitación: solo la planta y el sol, para las opciones.
  final bool solo;
  final bool conTallo;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final sx = c.maxWidth / 100;
      final sy = c.maxHeight / 75;
      final alto = solo ? 44.0 : 40.0;
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: PintorVentana(
              curva: curva,
              palidez: palidez,
              girada: girada,
              solo: solo,
              conTallo: false,
            ),
          ),
          Positioned(
            left: 44 * sx,
            top: (60 - alto) * sy,
            width: 28 * sx,
            height: alto * sy,
            child: Transform.rotate(
              angle: curva * .57,
              alignment: Alignment.bottomCenter,
              child: IlustracionEstatica(
                grupo: 'luz',
                id: 'judia-luz-10',
                tinte: const Color(0xBCDFD880).withValues(alpha: .75 * palidez),
                respaldo: CustomPaint(
                  painter: _PintorTalloBanco(
                    escala: sx,
                    escalaVertical: sy,
                    centimetros: alto / PintorBanco._porCm,
                    palidez: palidez,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 75), _relleno(_pared));
    if (solo) {
      canvas.drawCircle(const Offset(12, 14), 7, _relleno(_luz));
    } else {
      _ventana(canvas, const Rect.fromLTWH(4, 8, 30, 52));
      final rayo = Path()
        ..moveTo(34, 10)
        ..lineTo(90, 62)
        ..lineTo(34, 62)
        ..close();
      canvas.drawPath(rayo, _relleno(const Color(0x33FDE047)));
      canvas.drawRect(const Rect.fromLTWH(30, 62, 70, 4), _relleno(_madera));
    }
    const base = Offset(58, 62);
    final alto = solo ? 44.0 : 40.0;
    final punta = base + Offset(curva * 24, -alto);
    final control = Offset(base.dx, base.dy - alto * .75);
    final verde = Color.lerp(verdeJudia, palidaJudia, palidez)!;
    final tallo = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(control.dx, control.dy, punta.dx, punta.dy);
    if (conTallo) {
      canvas.drawPath(
        tallo,
        _trazo(Color.lerp(verde, Colors.black, .12)!, 2.6 - palidez),
      );
      final medida = tallo.computeMetrics().first;
      for (final f in const [.35, .6, .85]) {
        final tg = medida.getTangentForOffset(medida.length * f)!;
        final a = -tg.angle;
        _hoja(canvas, tg.position, a - 1.2, 8 - 3 * palidez, verde);
        _hoja(canvas, tg.position, a + 1.2, 8 - 3 * palidez, verde);
      }
    }
    _macetaSola(canvas, base, 1.1, null);
    if (girada) {
      final arco = Rect.fromCenter(
        center: base.translate(0, 4),
        width: 26,
        height: 10,
      );
      canvas.drawArc(
        arco,
        .3,
        2.5,
        false,
        _trazo(const Color(0xFFF97316), 1.6),
      );
      final fin = Offset(arco.center.dx - 12.5, arco.center.dy + 1);
      canvas.drawPath(
        Path()
          ..moveTo(fin.dx - 2.5, fin.dy - 2.5)
          ..lineTo(fin.dx + 1, fin.dy + 2.5)
          ..lineTo(fin.dx + 3, fin.dy - 2.5)
          ..close(),
        _relleno(const Color(0xFFF97316)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorVentana old) =>
      old.curva != curva ||
      old.palidez != palidez ||
      old.girada != girada ||
      old.conTallo != conTallo ||
      old.solo != solo;
}

/// Dónde está la boca de la regadera respecto a su centro, sin inclinar.
const bocaRegadera = Offset(-13, -6);

/// La balda donde descansa la regadera, en el lienzo del cuarto.
const baldaRegadera = Rect.fromLTWH(43, 34, 14, 1.6);

/// Una regadera con el centro en [centro], inclinada [angulo] radianes (si
/// es negativo, la boca baja). Si está [elegida], se rodea.
void pintarRegadera(
  Canvas canvas,
  Offset centro,
  double angulo, {
  bool elegida = false,
  bool soloSeleccion = false,
}) {
  const verde = Color(0xFF16A34A);
  const oscuro = Color(0xFF14532D);
  canvas.save();
  canvas.translate(centro.dx, centro.dy);
  if (elegida) {
    canvas.drawCircle(Offset.zero, 10, _relleno(const Color(0x33F59E0B)));
    canvas.drawCircle(Offset.zero, 10, _trazo(const Color(0xFFF59E0B), 1.2));
  }
  if (soloSeleccion) {
    canvas.restore();
    return;
  }
  canvas.rotate(angulo);
  // El caño y la alcachofa.
  canvas.drawLine(
    const Offset(-4.5, 2.5),
    const Offset(-12, -4.8),
    _trazo(verde, 1.8),
  );
  canvas.drawLine(
    const Offset(-4.5, 2.5),
    const Offset(-12, -4.8),
    _trazo(oscuro, .4),
  );
  canvas.save();
  canvas.translate(bocaRegadera.dx + .6, bocaRegadera.dy + .6);
  canvas.rotate(-.78);
  canvas.drawOval(
    Rect.fromCenter(center: Offset.zero, width: 4.2, height: 1.6),
    _relleno(oscuro),
  );
  canvas.restore();
  // El asa.
  canvas.drawPath(
    Path()
      ..moveTo(-2.5, -3.4)
      ..cubicTo(-1.5, -9.5, 5, -9.5, 5.4, -1),
    _trazo(oscuro, 1.4),
  );
  // El cuerpo.
  final cuerpo = Path()
    ..moveTo(-5, -3.5)
    ..lineTo(5, -3.5)
    ..lineTo(6, 4.5)
    ..lineTo(-6, 4.5)
    ..close();
  canvas.drawPath(cuerpo, _relleno(verde));
  canvas.drawPath(cuerpo, _trazo(oscuro, .5));
  canvas.drawLine(
    const Offset(-5.6, 1.5),
    const Offset(5.6, 1.5),
    _trazo(const Color(0x5514532D), .6),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, -3.5), width: 10, height: 1.8),
    _relleno(oscuro),
  );
  canvas.restore();
}

/// El agua que va soltando la regadera: gotas que caen y salpicaduras.
/// [salpicaduras] lleva dónde y cuánto ha crecido cada una (de 0 a 1).
class PintorRiego extends CustomPainter {
  const PintorRiego({
    required this.regadera,
    required this.angulo,
    required this.gotas,
    required this.salpicaduras,
    this.elegida = false,
  });

  final Offset regadera;
  final double angulo;
  final List<Offset> gotas;
  final List<(Offset, double)> salpicaduras;
  final bool elegida;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.drawRRect(
      RRect.fromRectAndRadius(baldaRegadera, const Radius.circular(.6)),
      _relleno(_madera),
    );
    for (final g in gotas) {
      _gota(canvas, g, .8);
    }
    for (final (p, t) in salpicaduras) {
      final pintura = _trazo(
        const Color(0xFF38BDF8).withValues(alpha: 1 - t),
        .5,
      );
      canvas.drawArc(
        Rect.fromCenter(center: p, width: 2 + 4 * t, height: 1 + 2 * t),
        math.pi,
        math.pi,
        false,
        pintura,
      );
    }
    pintarRegadera(
      canvas,
      regadera,
      angulo,
      elegida: elegida,
      soloSeleccion: true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorRiego old) => true;
}

class PintorRegadera extends CustomPainter {
  const PintorRegadera();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 23, size.height / 11.5);
    pintarRegadera(canvas, const Offset(13, 7), 0);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorRegadera oldDelegate) => false;
}
