import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/oscuras.dart';

// Dibujos de «El laboratorio de la luz» (antes «La planta a oscuras»). La escena se pinta sobre un lienzo de
// 100 × 75. El cuarto tiene la ventana a la izquierda y el armario a la
// derecha; la caja tiene tres sitios posibles para el agujero.

/// Proporción alto/ancho de la escena.
const aspectoEscenaOscuras = .75;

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
    _paredYSuelo(canvas);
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
    _ventana(canvas, ventana);
    // El alféizar.
    _tabla(canvas, const Rect.fromLTWH(2, 42, 40, 3));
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
    _armario(canvas, armario);
    _tabla(canvas, Rect.fromLTWH(armario.left + 3, 36, armario.width - 6, 2));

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
    final grosor = palida ? 1.4 : 2.4;
    _rama(
      canvas,
      [base, control, fin],
      grosor,
      grosor * .65,
      Color.lerp(verde, Colors.black, .08)!,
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
    _macetaSola(canvas, base, 1, null);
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

Paint _g(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..isAntiAlias = true
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

Paint _bola(Offset o, double r, List<Color> colores) => Paint()
  ..isAntiAlias = true
  ..shader = RadialGradient(
    center: const Alignment(-.35, -.4),
    colors: colores,
  ).createShader(Rect.fromCircle(center: o, radius: r));

Color _osc(Color c, double t) => Color.lerp(c, Colors.black, t)!;
Color _cla(Color c, double t) => Color.lerp(c, Colors.white, t)!;

/// Tallo que se afina de [g0] a [g1] siguiendo una curva por [pts].
void _rama(Canvas c, List<Offset> pts, double g0, double g1, Color color) {
  final camino = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (var i = 1; i < pts.length - 1; i++) {
    final m = Offset.lerp(pts[i], pts[i + 1], .5)!;
    final fin = i == pts.length - 2 ? pts.last : m;
    camino.quadraticBezierTo(pts[i].dx, pts[i].dy, fin.dx, fin.dy);
  }
  if (pts.length == 2) camino.lineTo(pts[1].dx, pts[1].dy);
  final metricas = camino.computeMetrics().toList();
  if (metricas.isEmpty || metricas.first.length < .01) return;
  final metrica = metricas.first;
  const n = 20;
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final tg = metrica.getTangentForOffset(metrica.length * i / n)!;
    final normal = Offset(-tg.vector.dy, tg.vector.dx);
    final g = (g0 + (g1 - g0) * i / n) / 2;
    izq.add(tg.position + normal * g);
    der.add(tg.position - normal * g);
  }
  final forma = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in [...izq.skip(1), ...der.reversed]) {
    forma.lineTo(q.dx, q.dy);
  }
  forma.close();
  c.drawPath(forma, _relleno(color));
  c.drawPath(forma, _trazo(_osc(color, .35), math.max(.15, g0 * .14)));
  c.drawPath(
    metrica
        .extractPath(metrica.length * .05, metrica.length * .85)
        .shift(Offset(-g0 * .18, 0)),
    _trazo(Colors.white.withValues(alpha: .3), g0 * .18),
  );
}

/// Hoja con volumen y nervio que sale de [base] hacia [angulo].
void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color, {
  double ancho = .42,
}) {
  if (largo <= 0) return;
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final w = largo * ancho;
  final hoja = Path()
    ..moveTo(0, 0)
    ..cubicTo(largo * .22, -w * 1.15, largo * .78, -w * .8, largo, 0)
    ..cubicTo(largo * .78, w * .8, largo * .22, w * 1.15, 0, 0)
    ..close();
  canvas.drawPath(
    hoja,
    _g(Rect.fromLTRB(0, -w, largo, w), [
      _cla(color, .32),
      color,
      _osc(color, .22),
    ]),
  );
  if (largo > 3) {
    canvas.drawLine(
      Offset(largo * .06, 0),
      Offset(largo * .86, 0),
      _trazo(_cla(color, .45).withValues(alpha: .8), largo * .045),
    );
  }
  canvas.drawPath(hoja, _trazo(_osc(color, .4), math.max(.12, largo * .03)));
  canvas.restore();
}

/// Pared con zócalo y suelo de tarima, en el lienzo de 100 × 75.
void _paredYSuelo(Canvas canvas, {double suelo = 66}) {
  final pared = Rect.fromLTWH(0, 0, 100, suelo);
  canvas.drawRect(
    pared,
    _g(pared, const [Color(0xFFFFF9EC), Color(0xFFF7E8C9)]),
  );
  final tarima = Rect.fromLTWH(0, suelo, 100, 75 - suelo);
  canvas.drawRect(
    tarima,
    _g(tarima, const [Color(0xFFD9B07A), Color(0xFFB0824F)]),
  );
  final junta = _trazo(const Color(0x558A5A2B), .35);
  for (var y = suelo + 3; y < 75; y += 3) {
    canvas.drawLine(Offset(0, y), Offset(100, y), junta);
  }
  for (final (x, y) in const [
    (14.0, 0.0),
    (47.0, 1.0),
    (78.0, 0.0),
    (31.0, 2.0),
    (63.0, 2.0),
  ]) {
    canvas.drawLine(
      Offset(x, suelo + y * 3),
      Offset(x, suelo + y * 3 + 3),
      junta,
    );
  }
  // Zócalo.
  canvas.drawRect(
    Rect.fromLTWH(0, suelo - 1.6, 100, 1.6),
    _relleno(const Color(0xFFEADBC0)),
  );
  canvas.drawLine(
    Offset(0, suelo - 1.6),
    Offset(100, suelo - 1.6),
    _trazo(const Color(0x33000000), .3),
  );
}

/// Una tabla de madera (alféizar o balda) con canto claro y sombra.
void _tabla(Canvas canvas, Rect tabla) {
  canvas.drawRect(
    tabla.translate(0, tabla.height * .9),
    _relleno(const Color(0x22000000)),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(tabla, Radius.circular(tabla.height * .3)),
    _g(tabla, const [Color(0xFFB07A45), Color(0xFF7A4A24)]),
  );
  canvas.drawLine(
    tabla.topLeft.translate(.6, .3),
    tabla.topRight.translate(-.6, .3),
    _trazo(const Color(0x66FFE8C8), tabla.height * .25),
  );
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
}) {
  final verde = Color.lerp(verdeJudia, palidaJudia, palidez)!;
  final colorTallo = Color.lerp(
    const Color(0xFF3E9B4F),
    const Color(0xFFD8CF7A),
    palidez,
  )!;
  final grosor = (2.6 - 1.6 * palidez) * escala;
  final punta = base.translate(0, -alto);
  if (alto > .5) {
    _rama(
      canvas,
      [base, base.translate(.5 * escala, -alto * .5), punta],
      grosor,
      grosor * .65,
      colorTallo,
    );
  }
  final largo = (8.5 - 4.6 * palidez) * escala;
  final pares = math.max(1, (alto / (14 * escala)).floor());
  for (var i = 1; i <= pares; i++) {
    final p = Offset.lerp(base, punta, i / (pares + .6))!;
    final l = largo * (1.05 - i / (pares + 1) * .35);
    for (final lado in const [-1.0, 1.0]) {
      // Un rabillo corto y la hoja.
      final rabillo = p + Offset(lado * 1.6 * escala, -.8 * escala);
      canvas.drawLine(p, rabillo, _trazo(colorTallo, .5 * escala));
      _hoja(canvas, rabillo, -math.pi / 2 + lado * 1.15, l, verde);
    }
  }
  if (palidez > .5) {
    // A oscuras, la punta sigue doblada en gancho, con las hojitas
    // cerradas: la planta no gasta en hojas lo que no puede usar.
    final gancho = Path()
      ..moveTo(punta.dx, punta.dy)
      ..quadraticBezierTo(
        punta.dx + .4 * escala,
        punta.dy - 3 * escala,
        punta.dx + 2.8 * escala,
        punta.dy - 1.4 * escala,
      );
    canvas.drawPath(gancho, _trazo(colorTallo, grosor * .7));
    final fin = punta.translate(2.8 * escala, -1.4 * escala);
    _hoja(canvas, fin, .9, largo * .45, verde, ancho: .3);
    _hoja(canvas, fin, 1.5, largo * .4, verde, ancho: .3);
  } else {
    _hoja(canvas, punta, -math.pi / 2 - .5, largo * .75, verde);
    _hoja(canvas, punta, -math.pi / 2 + .5, largo * .75, verde);
  }
  _macetaSola(canvas, base, escala, etiqueta);
}

void _macetaSola(Canvas canvas, Offset base, double escala, String? etiqueta) {
  final e = escala;
  final zona = Rect.fromLTRB(
    base.dx - 8 * e,
    base.dy - 3.5 * e,
    base.dx + 8 * e,
    base.dy + 9 * e,
  );
  final cuerpo = Path()
    ..moveTo(base.dx - 6.8 * e, base.dy - 1 * e)
    ..lineTo(base.dx + 6.8 * e, base.dy - 1 * e)
    ..lineTo(base.dx + 5 * e, base.dy + 8 * e)
    ..quadraticBezierTo(
      base.dx,
      base.dy + 8.7 * e,
      base.dx - 5 * e,
      base.dy + 8 * e,
    )
    ..close();
  canvas.drawPath(
    cuerpo,
    _g(
      zona,
      const [Color(0xFFE8834A), Color(0xFFC2410C), Color(0xFF8A2E0A)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  canvas.drawRect(
    Rect.fromLTWH(base.dx - 6.8 * e, base.dy - 1 * e, 13.6 * e, 1.3 * e),
    _relleno(const Color(0x40000000)),
  );
  canvas.drawLine(
    Offset(base.dx - 4.4 * e, base.dy + .8 * e),
    Offset(base.dx - 3.5 * e, base.dy + 6.6 * e),
    _trazo(const Color(0x40FFFFFF), .9 * e),
  );
  canvas.drawPath(cuerpo, _trazo(const Color(0xFF7C2D12), .35 * e));
  final borde = RRect.fromRectAndRadius(
    Rect.fromLTWH(base.dx - 8 * e, base.dy - 3.5 * e, 16 * e, 3 * e),
    Radius.circular(.9 * e),
  );
  canvas.drawRRect(
    borde,
    _g(borde.outerRect, const [Color(0xFFF6A26E), Color(0xFFD9541A)]),
  );
  canvas.drawRRect(borde, _trazo(const Color(0xFF7C2D12), .35 * e));
  if (etiqueta != null) {
    final placa = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: base.translate(0, 3.8 * e),
        width: 5.6 * e,
        height: 4.8 * e,
      ),
      Radius.circular(1 * e),
    );
    canvas.drawRRect(placa, _relleno(const Color(0xFFFFF7ED)));
    canvas.drawRRect(placa, _trazo(const Color(0xFF9A3412), .3 * e));
    _texto(
      canvas,
      etiqueta,
      base.translate(0, 3.8 * e),
      tamano: 4 * e,
      color: const Color(0xFF7C2D12),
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
  canvas.drawRect(
    ventana,
    _g(ventana, const [Color(0xFF6FC2F0), Color(0xFFD3EEFC)]),
  );
  final sol = ventana.topLeft.translate(
    ventana.width * .3,
    ventana.height * .25,
  );
  canvas.save();
  canvas.clipRect(ventana);
  canvas.drawCircle(sol, 12, _relleno(const Color(0x2EFDE047)));
  canvas.drawCircle(sol, 8, _relleno(const Color(0x40FDE047)));
  canvas.drawCircle(
    sol,
    5,
    _bola(sol, 5, const [
      Color(0xFFFFFBEB),
      Color(0xFFFDE047),
      Color(0xFFF59E0B),
    ]),
  );
  // Una nube y lomas a lo lejos.
  final nube = ventana.topLeft.translate(
    ventana.width * .75,
    ventana.height * .42,
  );
  for (final (dx, dy, r) in const [
    (-3.0, .6, 2.6),
    (0.0, -.8, 3.4),
    (3.2, .4, 2.6),
  ]) {
    canvas.drawCircle(
      nube.translate(dx, dy),
      r,
      _relleno(const Color(0xEEFFFFFF)),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(ventana.left, ventana.bottom - ventana.height * .18)
      ..quadraticBezierTo(
        ventana.left + ventana.width * .35,
        ventana.bottom - ventana.height * .32,
        ventana.left + ventana.width * .7,
        ventana.bottom - ventana.height * .2,
      )
      ..quadraticBezierTo(
        ventana.right - 2,
        ventana.bottom - ventana.height * .14,
        ventana.right,
        ventana.bottom - ventana.height * .22,
      )
      ..lineTo(ventana.right, ventana.bottom)
      ..lineTo(ventana.left, ventana.bottom)
      ..close(),
    _g(ventana, const [Color(0xFFB7E08F), Color(0xFF7DBF5A)]),
  );
  // Reflejo en el cristal.
  canvas.drawLine(
    ventana.topLeft.translate(ventana.width * .62, 3),
    ventana.topLeft.translate(ventana.width * .45, 10),
    _trazo(const Color(0x55FFFFFF), 1.4),
  );
  canvas.restore();
  // Marco con grosor.
  canvas.drawRect(ventana.inflate(1.2), _trazo(const Color(0xFFD6CFC2), .6));
  canvas.drawRect(ventana, _trazo(Colors.white, 2.2));
  canvas.drawLine(
    Offset(ventana.center.dx, ventana.top),
    Offset(ventana.center.dx, ventana.bottom),
    _trazo(Colors.white, 1.4),
  );
  // Cortinas recogidas a los lados.
  for (final lado in const [-1.0, 1.0]) {
    final x = lado < 0 ? ventana.left - 1 : ventana.right + 1;
    final cortina = Path()
      ..moveTo(x - lado * 1, ventana.top - 2)
      ..lineTo(x + lado * 4.5, ventana.top - 2)
      ..quadraticBezierTo(
        x + lado * 1.5,
        ventana.center.dy,
        x + lado * 3.8,
        ventana.bottom + 1,
      )
      ..lineTo(x - lado * 1, ventana.bottom + 1)
      ..close();
    canvas.drawPath(
      cortina,
      _g(
        cortina.getBounds(),
        const [Color(0xFFFDBA74), Color(0xFFF59E0B)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawPath(cortina, _trazo(const Color(0xFFC2700F), .35));
    canvas.drawLine(
      Offset(x + lado * 1.5, ventana.top),
      Offset(x + lado * 1.2, ventana.bottom - 2),
      _trazo(const Color(0x55C2700F), .5),
    );
  }
  // La barra de la cortina.
  canvas.drawLine(
    Offset(ventana.left - 3, ventana.top - 2.4),
    Offset(ventana.right + 3, ventana.top - 2.4),
    _trazo(const Color(0xFF8B5A2B), 1),
  );
}

void _armario(Canvas canvas, Rect armario) {
  // Mueble de madera con remate arriba.
  canvas.drawRect(
    armario,
    _g(
      armario,
      const [Color(0xFF8A5530), Color(0xFF5B3A1E)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  canvas.drawRect(
    Rect.fromLTWH(
      armario.left - 1.2,
      armario.top - 1.6,
      armario.width + 2.4,
      2,
    ),
    _g(armario, const [Color(0xFF9A6234), Color(0xFF6B4423)]),
  );
  final veta = _trazo(const Color(0x334A2A12), .3);
  for (final x in [armario.left + 1, armario.right - 1.6]) {
    canvas.drawLine(
      Offset(x, armario.top + 2),
      Offset(x, armario.bottom - 1),
      veta,
    );
  }
  // Dentro, oscuro: cuanto más al fondo, más negro.
  final dentro = armario.deflate(3);
  canvas.drawRect(
    dentro,
    _g(dentro, const [Color(0xFF070B14), Color(0xFF1B2433)]),
  );
  canvas.drawRect(
    Rect.fromLTWH(dentro.left, dentro.top, dentro.width, 2.4),
    _relleno(const Color(0x88000000)),
  );
  canvas.drawRect(
    Rect.fromLTWH(dentro.left, dentro.top, 2, dentro.height),
    _relleno(const Color(0x55000000)),
  );
  // Una percha colgada, para que se vea que es un armario.
  final barra = dentro.top + 4;
  canvas.drawLine(
    Offset(dentro.left + 1, barra),
    Offset(dentro.right - 1, barra),
    _trazo(const Color(0xFF475569), .6),
  );
  final percha = Offset(dentro.center.dx + 6, barra);
  canvas.drawPath(
    Path()
      ..moveTo(percha.dx, percha.dy)
      ..lineTo(percha.dx, percha.dy + 1.4)
      ..lineTo(percha.dx - 4, percha.dy + 3.8)
      ..lineTo(percha.dx + 4, percha.dy + 3.8)
      ..close(),
    _trazo(const Color(0xFF64748B), .5),
  );
  // La puerta abierta, con su panel y su tirador.
  final puerta = Path()
    ..moveTo(armario.left, armario.top)
    ..lineTo(armario.left - 7, armario.top + 4)
    ..lineTo(armario.left - 7, armario.bottom - 4)
    ..lineTo(armario.left, armario.bottom)
    ..close();
  canvas.drawPath(
    puerta,
    _g(
      puerta.getBounds(),
      const [Color(0xFF7A4A24), Color(0xFFA56B3A)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  canvas.drawPath(
    Path()
      ..moveTo(armario.left - 1.4, armario.top + 4)
      ..lineTo(armario.left - 5.6, armario.top + 6.6)
      ..lineTo(armario.left - 5.6, armario.bottom - 6.6)
      ..lineTo(armario.left - 1.4, armario.bottom - 4)
      ..close(),
    _trazo(const Color(0x88502E14), .5),
  );
  canvas.drawCircle(
    Offset(armario.left - 5, armario.center.dy),
    .9,
    _bola(Offset(armario.left - 5, armario.center.dy), .9, const [
      Color(0xFFFDE68A),
      Color(0xFFB45309),
    ]),
  );
  canvas.drawPath(puerta, _trazo(_maderaOscura, .5));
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
    this.soloMacetas = false,
  });

  final Map<String, String?> sitios;
  final String? seleccionada;
  final bool soloMacetas;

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
    if (!soloMacetas) {
      _paredYSuelo(canvas);
      _ventana(canvas, const Rect.fromLTWH(5, 6, 34, 36));
      // La luz de la ventana cae sobre el alféizar y el suelo.
      final rayo = Path()
        ..moveTo(39, 8)
        ..lineTo(58, 66)
        ..lineTo(64, 75)
        ..lineTo(30, 75)
        ..lineTo(39, 42)
        ..close();
      canvas.drawPath(
        rayo,
        _g(const Rect.fromLTWH(30, 8, 34, 67), const [
          Color(0x38FDE047),
          Color(0x10FDE047),
        ]),
      );
      _tabla(canvas, const Rect.fromLTWH(2, 46, 40, 3));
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
      old.soloMacetas != soloMacetas ||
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
    this.soloMacetas = false,
  });

  final List<(String, String, double, double)> plantas;
  final int maximo;
  final bool soloMacetas;

  static const base = 68.0;
  static const unidadesPorCm = 3.4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    // Mitad junto a la ventana, con luz, y mitad dentro del armario.
    const conLuz = Rect.fromLTWH(0, 0, 50, 75);
    canvas.drawRect(
      conLuz,
      _g(conLuz, const [Color(0xFFFFF4C9), Color(0xFFE0F2FE)]),
    );
    const sol = Offset(8, 8);
    canvas.drawCircle(sol, 11, _relleno(const Color(0x30FDE047)));
    canvas.drawCircle(
      sol,
      4.8,
      _bola(sol, 4.8, const [
        Color(0xFFFFFBEB),
        Color(0xFFFDE047),
        Color(0xFFF59E0B),
      ]),
    );
    for (final (x, y) in const [(14.0, 16.0), (20.0, 12.0), (12.0, 22.0)]) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 14, y + 22),
        _trazo(const Color(0x33F59E0B), 2.4),
      );
    }
    const armario = Rect.fromLTWH(50, 0, 50, 75);
    canvas.drawRect(
      armario,
      _g(armario, const [Color(0xFF070B14), Color(0xFF1E293B)]),
    );
    // El canto del armario y sus tablas, apenas visibles.
    canvas.drawRect(
      const Rect.fromLTWH(50, 0, 2, 75),
      _g(
        const Rect.fromLTWH(50, 0, 2, 75),
        const [Color(0xFF8A5530), Color(0xFF5B3A1E)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    for (final x in const [66.0, 82.0]) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, 70),
        _trazo(const Color(0x22FFFFFF), .3),
      );
    }
    _tabla(canvas, const Rect.fromLTWH(-1, 70, 102, 6));

    // La regla, de 0 a [maximo] cm, desde la base de las macetas.
    final regla = Rect.fromLTWH(
      46,
      base - maximo * unidadesPorCm - 2,
      8,
      maximo * unidadesPorCm + 4,
    );
    canvas.drawRect(regla.translate(.8, .8), _relleno(const Color(0x33000000)));
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(1)),
      _g(
        regla,
        const [Color(0xFFFEF3C7), Color(0xFFFCD34D), Color(0xFFE9B949)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(1)),
      _trazo(const Color(0xFFA16207), .35),
    );
    for (var cm = 0; cm <= maximo; cm++) {
      final y = base - cm * unidadesPorCm;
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
      final alto = cm * unidadesPorCm;
      // Una línea de puntos desde la punta hasta la regla.
      final y = base - alto;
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
      if (soloMacetas) {
        _macetaSola(canvas, Offset(x, base), .9, etiqueta);
      } else {
        pintarJudia(
          canvas,
          Offset(x, base),
          alto,
          palidez: palidez,
          escala: .9,
          etiqueta: etiqueta,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorBanco old) =>
      old.soloMacetas != soloMacetas ||
      old.plantas.toString() != plantas.toString() ||
      old.maximo != maximo;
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
    this.soloContenido = false,
  });

  /// El camino que dibuja el niño con el dedo, en píxeles.
  final List<Offset> trazo;

  final CajaDibujo caja;
  final Map<int, int> elegidos;
  final List<(int, int)> camino;
  final double t;
  final bool cerrada;

  final bool soloContenido;

  @override
  void paint(Canvas canvas, Size size) {
    final g = GeometriaCaja(caja.columnas, caja.filas, size);
    final r = g.caja;
    final grosor = g.celda * .12;
    if (!soloContenido) {
      final fondo = Offset.zero & size;
      canvas.drawRect(
        fondo,
        _g(fondo, const [Color(0xFFFFF9EC), Color(0xFFF3E3C3)]),
      );
      // Sombra de la caja en la mesa.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r.center.dx, r.bottom + grosor * 1.6),
          width: r.width * 1.2,
          height: grosor * 2.4,
        ),
        _relleno(const Color(0x22000000)),
      );
      // Cartón por fuera, con su canto ondulado.
      final fuera = r.inflate(grosor);
      canvas.drawRect(
        fuera,
        _g(
          fuera,
          const [Color(0xFFC8935C), Color(0xFF9A6A3A)],
          desde: Alignment.topLeft,
          hasta: Alignment.bottomRight,
        ),
      );
      final onda = _relleno(const Color(0x33000000));
      for (
        var x = fuera.left + grosor * .5;
        x < fuera.right;
        x += grosor * .9
      ) {
        canvas.drawCircle(
          Offset(x, fuera.top + grosor * .5),
          grosor * .22,
          onda,
        );
        canvas.drawCircle(
          Offset(x, fuera.bottom - grosor * .5),
          grosor * .22,
          onda,
        );
      }
      canvas.drawRect(fuera, _trazo(const Color(0xFF6B4423), grosor * .15));
      // Por dentro, oscuro y con sombra arriba.
      canvas.drawRect(r, _g(r, const [Color(0xFF1C140C), Color(0xFF3B2A1A)]));
      canvas.drawRect(
        Rect.fromLTWH(r.left, r.top, r.width, grosor * 1.6),
        _relleno(const Color(0x66000000)),
      );
    }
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
      canvas.drawCircle(
        c,
        g.celda * .6,
        _bola(c, g.celda * .6, const [Color(0x55FDE047), Color(0x00FDE047)]),
      );
      // Un hueco recortado en el cartón y un haz de luz que entra por él.
      final vertical = caja.lado == 'arriba';
      final hueco = Rect.fromCenter(
        center: agujero,
        width: vertical ? g.celda * .5 : grosor * 1.3,
        height: vertical ? grosor * 1.3 : g.celda * .5,
      );
      final dentro = switch (caja.lado) {
        'arriba' => const Offset(0, 1),
        'izquierda' => const Offset(1, 0),
        _ => const Offset(-1, 0),
      };
      final lado = Offset(dentro.dy, dentro.dx) * (g.celda * .25);
      final largo = dentro * (g.celda * .9);
      final ancho = Offset(dentro.dy, dentro.dx) * (g.celda * .45);
      final haz = Path()
        ..moveTo(agujero.dx - lado.dx, agujero.dy - lado.dy)
        ..lineTo(agujero.dx + lado.dx, agujero.dy + lado.dy)
        ..lineTo(
          agujero.dx + largo.dx + ancho.dx,
          agujero.dy + largo.dy + ancho.dy,
        )
        ..lineTo(
          agujero.dx + largo.dx - ancho.dx,
          agujero.dy + largo.dy - ancho.dy,
        )
        ..close();
      canvas.drawPath(
        haz,
        _g(
          haz.getBounds(),
          const [Color(0x88FDE047), Color(0x00FDE047)],
          desde: Alignment(-dentro.dx, -dentro.dy),
          hasta: Alignment(dentro.dx, dentro.dy),
        ),
      );
      canvas.drawRect(hueco, _relleno(const Color(0xFFFFF7C2)));
      canvas.drawRect(hueco, _trazo(const Color(0xFF6B4423), grosor * .15));
      canvas.drawCircle(sol, g.celda * .38, _relleno(const Color(0x33FDE047)));
      canvas.drawCircle(
        sol,
        g.celda * .22,
        _bola(sol, g.celda * .22, const [
          Color(0xFFFFFBEB),
          Color(0xFFFDE047),
          Color(0xFFF59E0B),
        ]),
      );
    }

    // Los tabiques, con sus huecos.
    final carton = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE6B67E), Color(0xFFB07A45)],
      ).createShader(Rect.fromLTWH(0, 0, 1, grosor));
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
          canvas.save();
          canvas.translate(tramo.left, tramo.top);
          canvas.drawRect(Offset.zero & tramo.size, carton);
          canvas.drawLine(
            Offset.zero,
            Offset(tramo.width, 0),
            _trazo(const Color(0x88FFF1D6), grosor * .2),
          );
          canvas.restore();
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
      canvas.drawPath(trozo, _trazo(const Color(0xFF166534), g.celda * .12));
      canvas.drawPath(trozo, _trazo(const Color(0xFF3E9B4F), g.celda * .08));
      canvas.drawPath(
        trozo.shift(Offset(-g.celda * .015, 0)),
        _trazo(const Color(0x40FFFFFF), g.celda * .025),
      );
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
      old.soloContenido != soloContenido ||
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

enum CapaElodea { completa, base, burbujas }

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
    this.capa = CapaElodea.completa,
  });

  final int distancia;
  final bool encendida;
  final double fase;
  final int cuantas;

  /// Dónde está cada burbuja que sube, si se anima desde fuera. Si no, se
  /// reparten [cuantas] según [fase].
  final List<Offset>? burbujas;
  final CapaElodea capa;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 60);
    if (capa != CapaElodea.burbujas) {
      const fondo = Rect.fromLTWH(0, 0, 100, 52);
      canvas.drawRect(
        fondo,
        _g(
          fondo,
          encendida
              ? const [Color(0xFFFFF9EC), Color(0xFFF3E3C3)]
              : const [Color(0xFF1E293B), Color(0xFF334155)],
        ),
      );
      if (!encendida) {
        // La persiana bajada.
        for (var y = 2.0; y < 30; y += 2.6) {
          canvas.drawLine(
            Offset(4, y),
            Offset(30, y),
            _trazo(const Color(0xFF475569), 1.6),
          );
        }
      }
      _tabla(canvas, const Rect.fromLTWH(-1, 52, 102, 8));

      // La lámpara de flexo, más lejos cuanto mayor es la distancia.
      final x = 62 - distancia * 1.1;
      final cabeza = Offset(x, 22);
      if (encendida) {
        final intensidad = (10 / distancia).clamp(0.0, 1.0);
        final cono = Path()
          ..moveTo(cabeza.dx + 4, cabeza.dy - 3.6)
          ..lineTo(70, 10)
          ..lineTo(70, 52)
          ..lineTo(cabeza.dx + 4, cabeza.dy + 3.6)
          ..close();
        canvas.drawPath(
          cono,
          _g(
            Rect.fromLTRB(cabeza.dx, 10, 70, 52),
            [
              _luz.withValues(alpha: .25 + .5 * intensidad),
              _luz.withValues(alpha: .06 + .2 * intensidad),
            ],
            desde: Alignment.centerLeft,
            hasta: Alignment.centerRight,
          ),
        );
      }
      const metal = Color(0xFF475569);
      // Pie, brazo con codo y cabeza.
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x - 4, 52.4), width: 13, height: 3),
        _relleno(const Color(0x33000000)),
      );
      final pie = Rect.fromCenter(
        center: Offset(x - 4, 51),
        width: 11,
        height: 3.4,
      );
      canvas.drawOval(
        pie,
        _g(pie, const [Color(0xFF94A3B8), Color(0xFF334155)]),
      );
      final codo = Offset(x - 7, 36);
      canvas.drawLine(Offset(x - 4, 50), codo, _trazo(metal, 1.6));
      canvas.drawLine(codo, cabeza.translate(-2, 0), _trazo(metal, 1.6));
      for (final q in [Offset(x - 4, 50), codo, cabeza.translate(-2, 0)]) {
        canvas.drawCircle(q, 1.2, _relleno(const Color(0xFF1E293B)));
      }
      final pantalla = Path()
        ..moveTo(cabeza.dx - 2.4, cabeza.dy - 2.4)
        ..lineTo(cabeza.dx + 5, cabeza.dy - 5.4)
        ..lineTo(cabeza.dx + 5, cabeza.dy + 5.4)
        ..lineTo(cabeza.dx - 2.4, cabeza.dy + 2.4)
        ..close();
      canvas.drawPath(
        pantalla,
        _g(pantalla.getBounds(), const [
          Color(0xFF7DD3FC),
          Color(0xFF0284C7),
          Color(0xFF075985),
        ]),
      );
      canvas.drawPath(pantalla, _trazo(const Color(0xFF0C4A6E), .5));
      final bombilla = cabeza.translate(5.4, 0);
      if (encendida) {
        canvas.drawCircle(bombilla, 5, _relleno(const Color(0x55FDE047)));
      }
      canvas.drawOval(
        Rect.fromCenter(center: bombilla, width: 2.6, height: 9.6),
        _relleno(encendida ? const Color(0xFFFFF7C2) : const Color(0xFF94A3B8)),
      );
    }
    const vaso = Rect.fromLTWH(66, 14, 26, 38);
    if (capa == CapaElodea.completa) {
      // El vaso de precipitados con agua.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(79, 52.4), width: 30, height: 2.6),
        _relleno(const Color(0x22000000)),
      );
      canvas.drawRect(vaso, _relleno(const Color(0x14FFFFFF)));
      final agua = Rect.fromLTWH(
        vaso.left,
        vaso.top + 5,
        vaso.width,
        vaso.height - 5,
      );
      canvas.drawRect(
        agua,
        _g(agua, const [Color(0x6638BDF8), Color(0x8838BDF8)]),
      );
      canvas.drawLine(
        agua.topLeft,
        agua.topRight,
        _trazo(const Color(0xAAE0F2FE), .8),
      );
      // La elodea: un tallo con verticilos de hojitas estrechas.
      _rama(
        canvas,
        const [Offset(79, 51), Offset(78, 38), Offset(79.5, 24)],
        1.2,
        .8,
        const Color(0xFF166534),
      );
      var i = 0;
      for (var y = 48.0; y > 25; y -= 2.9) {
        final tam = 3.6 + (y - 25) * .03;
        for (final a in const [-1.15, -.45, .45, 1.15]) {
          _hoja(
            canvas,
            Offset(78.6 + (y - 38).abs() * .03, y),
            -math.pi / 2 + a * 1.25 + (i.isEven ? .12 : -.12),
            tam,
            i.isEven ? const Color(0xFF2F9E4F) : const Color(0xFF22803F),
            ancho: .28,
          );
        }
        i++;
      }
    }
    if (capa != CapaElodea.base) {
      // Las burbujas suben desde las hojas hasta la superficie.
      void burbuja(Offset b, double r) {
        canvas.drawCircle(b, r, _relleno(const Color(0x55FFFFFF)));
        canvas.drawCircle(b, r, _trazo(Colors.white, .4));
        canvas.drawCircle(
          b.translate(-r * .35, -r * .35),
          r * .3,
          _relleno(Colors.white),
        );
      }

      final sueltas = burbujas;
      if (encendida && sueltas != null) {
        for (final b in sueltas) {
          burbuja(b, 1.1);
        }
      } else if (encendida && cuantas > 0) {
        final azar = math.Random(3);
        for (var i = 0; i < cuantas; i++) {
          final desfase = azar.nextDouble();
          final dx = (azar.nextDouble() - .5) * 8;
          final p = (fase + desfase) % 1;
          final y = 46 - p * 26;
          burbuja(Offset(79 + dx, y), .9 + azar.nextDouble() * .5);
        }
      }
    }
    if (capa == CapaElodea.completa) {
      // El cristal por delante: borde, pico, rayitas de medida y un reflejo.
      final cristal = _trazo(const Color(0xFF94A3B8), 1);
      canvas.drawPath(
        Path()
          ..moveTo(vaso.left - 1.4, vaso.top - 1)
          ..lineTo(vaso.left, vaso.top)
          ..lineTo(vaso.left, vaso.bottom)
          ..lineTo(vaso.right, vaso.bottom)
          ..lineTo(vaso.right, vaso.top),
        cristal,
      );
      for (var y = vaso.top + 8; y < vaso.bottom - 3; y += 6) {
        canvas.drawLine(
          Offset(vaso.right - 4, y),
          Offset(vaso.right - 1, y),
          _trazo(const Color(0x8894A3B8), .5),
        );
      }
      canvas.drawLine(
        Offset(vaso.left + 2.2, vaso.top + 3),
        Offset(vaso.left + 2.2, vaso.bottom - 4),
        _trazo(const Color(0x66FFFFFF), 1.4),
      );
    }
    if (!encendida && capa != CapaElodea.base) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 60),
        _relleno(const Color(0x33000000)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorElodea old) =>
      old.capa != capa ||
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
    const superficie = 14.0;
    const cielo = Rect.fromLTWH(0, 0, 100, superficie);
    canvas.drawRect(
      cielo,
      _g(cielo, const [Color(0xFF8FD3F5), Color(0xFFE0F2FE)]),
    );
    const sol = Offset(30, 6.5);
    canvas.drawCircle(sol, 9, _relleno(const Color(0x33FDE047)));
    canvas.drawCircle(
      sol,
      5,
      _bola(sol, 5, const [
        Color(0xFFFFFBEB),
        Color(0xFFFDE047),
        Color(0xFFF59E0B),
      ]),
    );
    // Montes al fondo, al otro lado del lago.
    canvas.drawPath(
      Path()
        ..moveTo(40, superficie)
        ..quadraticBezierTo(60, 4, 78, 10)
        ..quadraticBezierTo(90, 6, 100, 9)
        ..lineTo(100, superficie)
        ..close(),
      _relleno(const Color(0xFFA9D18E)),
    );
    // El agua, del mismo color en todas partes.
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
    canvas.drawPath(
      fondo,
      _g(const Rect.fromLTWH(0, 14, 100, 46), const [
        Color(0xFFE2C799),
        Color(0xFFB89464),
      ]),
    );
    canvas.drawPath(
      Path()
        ..moveTo(8, superficie)
        ..quadraticBezierTo(22, 20, 34, 30)
        ..quadraticBezierTo(48, 52, 100, 55),
      _trazo(const Color(0xFF9C7A4A), .6),
    );
    final arena = math.Random(5);
    for (var i = 0; i < 40; i++) {
      final x = arena.nextDouble() * 100;
      final yFondo = x < 34 ? superficie + x * .47 : 30 + (x - 34) * .38;
      final y = math.min(59.0, yFondo + 1.5 + arena.nextDouble() * 4);
      canvas.drawCircle(Offset(x, y), .35, _relleno(const Color(0x667A5A30)));
    }
    // Hierba en la orilla, fuera del agua.
    for (var x = 0.5; x < 8; x += 1.4) {
      canvas.drawLine(
        Offset(x, superficie),
        Offset(x - .6, superficie - 3 - (x * 3) % 2),
        _trazo(const Color(0xFF4D7C0F), .5),
      );
    }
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
      _rama(
        canvas,
        [base, base.translate(.6, -alto * .5), base.translate(0, -alto)],
        .9,
        .5,
        const Color(0xFF166534),
      );
      for (var h = 1.5; h < alto; h += 2) {
        for (final lado in const [-1.0, 1.0]) {
          _hoja(
            canvas,
            base.translate(0, -h),
            -math.pi / 2 + lado * .9,
            2.6,
            verdeJudia,
            ancho: .32,
          );
        }
      }
    }
    // Unas piedras en el fondo hondo.
    for (final (x, y) in const [(60.0, 53.0), (74.0, 54.0), (88.0, 54.5)]) {
      final piedra = Rect.fromCenter(
        center: Offset(x, y),
        width: 5,
        height: 2.4,
      );
      canvas.drawOval(
        piedra,
        _bola(Offset(x, y), 2.6, const [Color(0xFFE2E8F0), Color(0xFF94A3B8)]),
      );
      canvas.drawOval(piedra, _trazo(const Color(0xFF64748B), .3));
    }
    // La superficie, con ondas.
    canvas.drawLine(
      const Offset(0, superficie),
      const Offset(100, superficie),
      _trazo(const Color(0xFF0284C7), .8),
    );
    for (final (x, y) in const [(46.0, 17.0), (66.0, 19.0), (84.0, 16.6)]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: 7, height: 1.6),
        math.pi * 1.1,
        math.pi * .8,
        false,
        _trazo(const Color(0x99FFFFFF), .5),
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
  canvas.drawPath(
    gota,
    _g(gota.getBounds(), const [Color(0xFF9EDCFB), Color(0xFF0EA5E9)]),
  );
  canvas.drawPath(gota, _trazo(const Color(0xFF0369A1), r * .12));
  canvas.drawCircle(
    c.translate(-r * .35, -r * .1),
    r * .22,
    _relleno(const Color(0xCCFFFFFF)),
  );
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
  });

  final double curva;
  final double palidez;
  final bool girada;

  /// Sin habitación: solo la planta y el sol, para las opciones.
  final bool solo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 75);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 75));
    _paredYSuelo(canvas);
    if (solo) {
      const sol = Offset(12, 14);
      canvas.drawCircle(sol, 12, _relleno(const Color(0x30FDE047)));
      canvas.drawCircle(
        sol,
        7,
        _bola(sol, 7, const [
          Color(0xFFFFFBEB),
          Color(0xFFFDE047),
          Color(0xFFF59E0B),
        ]),
      );
    } else {
      _ventana(canvas, const Rect.fromLTWH(4, 8, 30, 52));
      final rayo = Path()
        ..moveTo(34, 10)
        ..lineTo(90, 62)
        ..lineTo(34, 62)
        ..close();
      canvas.drawPath(
        rayo,
        _g(
          const Rect.fromLTWH(34, 10, 56, 52),
          const [Color(0x40FDE047), Color(0x10FDE047)],
          desde: Alignment.topLeft,
          hasta: Alignment.bottomRight,
        ),
      );
      _tabla(canvas, const Rect.fromLTWH(30, 62, 70, 4));
    }
    const base = Offset(58, 62);
    final alto = solo ? 44.0 : 40.0;
    final punta = base + Offset(curva * 24, -alto);
    final control = Offset(base.dx, base.dy - alto * .75);
    final verde = Color.lerp(verdeJudia, palidaJudia, palidez)!;
    final tallo = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(control.dx, control.dy, punta.dx, punta.dy);
    _rama(
      canvas,
      [base, control, punta],
      2.8 - palidez,
      1.8 - palidez * .6,
      Color.lerp(const Color(0xFF3E9B4F), const Color(0xFFD8CF7A), palidez)!,
    );
    final medida = tallo.computeMetrics().first;
    for (final f in const [.35, .6, .85]) {
      final tg = medida.getTangentForOffset(medida.length * f)!;
      final a = -tg.angle;
      _hoja(canvas, tg.position, a - 1.2, 8 - 3 * palidez, verde);
      _hoja(canvas, tg.position, a + 1.2, 8 - 3 * palidez, verde);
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
}) {
  const verde = Color(0xFF16A34A);
  const oscuro = Color(0xFF14532D);
  canvas.save();
  canvas.translate(centro.dx, centro.dy);
  if (elegida) {
    canvas.drawCircle(Offset.zero, 10, _relleno(const Color(0x33F59E0B)));
    canvas.drawCircle(Offset.zero, 10, _trazo(const Color(0xFFF59E0B), 1.2));
  }
  canvas.rotate(angulo);
  // El caño y la alcachofa con agujeritos.
  canvas.drawLine(
    const Offset(-4.5, 2.5),
    const Offset(-12, -4.8),
    _trazo(oscuro, 2.2),
  );
  canvas.drawLine(
    const Offset(-4.5, 2.5),
    const Offset(-12, -4.8),
    _trazo(verde, 1.4),
  );
  canvas.save();
  canvas.translate(bocaRegadera.dx + .6, bocaRegadera.dy + .6);
  canvas.rotate(-.78);
  final alcachofa = Rect.fromCenter(center: Offset.zero, width: 4.6, height: 2);
  canvas.drawOval(alcachofa, _relleno(oscuro));
  for (final dx in const [-1.2, 0.0, 1.2]) {
    canvas.drawCircle(Offset(dx, 0), .22, _relleno(const Color(0xFF86EFAC)));
  }
  canvas.restore();
  // El asa.
  canvas.drawPath(
    Path()
      ..moveTo(-2.5, -3.4)
      ..cubicTo(-1.5, -9.5, 5, -9.5, 5.4, -1),
    _trazo(oscuro, 1.6),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-2.5, -3.4)
      ..cubicTo(-1.5, -9.5, 5, -9.5, 5.4, -1),
    _trazo(verde, .8),
  );
  // El cuerpo, con volumen.
  final cuerpo = Path()
    ..moveTo(-5, -3.5)
    ..lineTo(5, -3.5)
    ..lineTo(6, 4.5)
    ..quadraticBezierTo(0, 5.4, -6, 4.5)
    ..close();
  canvas.drawPath(
    cuerpo,
    _g(
      const Rect.fromLTRB(-6, -4, 6, 5),
      const [Color(0xFF4ADE80), verde, Color(0xFF15803D)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  canvas.drawPath(cuerpo, _trazo(oscuro, .5));
  canvas.drawLine(
    const Offset(-5.6, 1.5),
    const Offset(5.6, 1.5),
    _trazo(const Color(0x5514532D), .6),
  );
  canvas.drawLine(
    const Offset(-3.4, -2.2),
    const Offset(-3.9, 3.4),
    _trazo(const Color(0x66FFFFFF), .8),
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
    pintarRegadera(canvas, regadera, angulo, elegida: elegida);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorRiego old) => true;
}
