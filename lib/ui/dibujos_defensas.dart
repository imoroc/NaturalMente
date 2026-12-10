import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «Las defensas del cuerpo», hechos con código porque se animan, y
// con volumen (luz arriba a la izquierda); ver
// docs/ilustraciones-pendientes.md. Los microbios son bacterias de verdad
// (bacilos con flagelos y cocos en racimo), sin cara.

const _contorno = Color(0xFF4A3426);
const _verdeMicrobio = Color(0xFF65A30D);
const _piel = Color(0xFFF2C29B);
const _gotita = Color(0xFF38BDF8);

Paint _trazo([double ancho = 2.4, Color color = _contorno]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = color;

Paint _relleno(Color color) => Paint()..color = color;

Color _claro(Color c, [double t = .35]) => Color.lerp(c, Colors.white, t)!;
Color _oscuro(Color c, [double t = .18]) => Color.lerp(c, Colors.black, t)!;

/// Rellena [camino] con volumen y lo perfila.
void _pintar(
  Canvas canvas,
  Path camino,
  Color base, {
  double grosor = 2,
  Color borde = _contorno,
}) {
  final r = camino.getBounds();
  if (r.isEmpty) return;
  canvas.drawPath(
    camino,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.45, -.55),
        radius: 1.15,
        colors: [_claro(base), base, _oscuro(base)],
        stops: const [0, .55, 1],
      ).createShader(r),
  );
  if (grosor > 0) canvas.drawPath(camino, _trazo(grosor, borde));
}

Path _circ(Offset c, double r) =>
    Path()..addOval(Rect.fromCircle(center: c, radius: r));

Path _ovalo(Offset c, double an, double al) =>
    Path()..addOval(Rect.fromCenter(center: c, width: an, height: al));

Path _caja(double l, double t, double r, double b, double radio) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radio)));

Path _unir(List<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

/// Un tubo redondeado de [a] a [b].
Path _capsula(Offset a, Offset b, double grosor) {
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance * (grosor / 2);
  final cuerpo = Path()
    ..moveTo((a + n).dx, (a + n).dy)
    ..lineTo((b + n).dx, (b + n).dy)
    ..lineTo((b - n).dx, (b - n).dy)
    ..lineTo((a - n).dx, (a - n).dy)
    ..close();
  return _unir([cuerpo, _circ(a, grosor / 2), _circ(b, grosor / 2)]);
}

Path _poligono(List<Offset> puntos) {
  final p = Path()..moveTo(puntos.first.dx, puntos.first.dy);
  for (final q in puntos.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

/// Una forma redonda irregular (un cojín, una mancha, una célula).
Path _blando(Offset c, double r, int puntos, double irregular, double fase) {
  final p = Path();
  final vertices = [
    for (var i = 0; i < puntos; i++)
      () {
        final a = i * 2 * math.pi / puntos;
        final d = r * (1 + irregular * math.sin(i * 2.3 + fase));
        return c + Offset(math.cos(a) * d, math.sin(a) * d);
      }(),
  ];
  for (var i = 0; i < puntos; i++) {
    final a = vertices[i];
    final b = vertices[(i + 1) % puntos];
    final medio = (a + b) / 2;
    if (i == 0) {
      final previo = (vertices.last + a) / 2;
      p.moveTo(previo.dx, previo.dy);
    }
    p.quadraticBezierTo(a.dx, a.dy, medio.dx, medio.dy);
  }
  return p..close();
}

void _sombra(Canvas canvas, Offset c, double an, double al) => canvas.drawOval(
  Rect.fromCenter(center: c, width: an, height: al),
  _relleno(const Color(0x22000000)),
);

// --- Microbios ---

/// Una bacteria: un bacilo con flagelos o, con [coco], un racimo de cocos.
/// Sin cara: así son de verdad.
void pintarMicrobio(
  Canvas canvas,
  Offset c,
  double r, {
  Color color = _verdeMicrobio,
  double giro = 0,
  bool coco = false,
}) {
  final borde = _oscuro(color, .45);
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(giro);
  if (coco) {
    for (final o in [
      Offset(-r * .55, r * .3),
      Offset(r * .55, r * .3),
      Offset(0, -r * .5),
    ]) {
      _pintar(canvas, _circ(o, r * .58), color, grosor: r * .12, borde: borde);
      canvas.drawCircle(
        o + Offset(-r * .18, -r * .18),
        r * .14,
        _relleno(Colors.white.withValues(alpha: .45)),
      );
    }
  } else {
    final flagelo = _trazo(r * .11, borde);
    for (final dy in [-.25, .25]) {
      canvas.drawPath(
        Path()
          ..moveTo(r * 1.05, r * dy)
          ..cubicTo(
            r * 1.5,
            r * (dy - .6),
            r * 1.8,
            r * (dy + .6),
            r * 2.3,
            r * dy * 2,
          ),
        flagelo,
      );
    }
    _pintar(
      canvas,
      _caja(-r * 1.15, -r * .58, r * 1.15, r * .58, r * .58),
      color,
      grosor: r * .13,
      borde: borde,
    );
    for (final o in [
      Offset(-r * .55, r * .12),
      Offset(-r * .1, -r * .2),
      Offset(r * .35, r * .18),
      Offset(r * .7, -r * .15),
    ]) {
      canvas.drawCircle(o, r * .1, _relleno(_oscuro(color, .3)));
    }
    canvas.drawLine(
      Offset(-r * .75, -r * .3),
      Offset(r * .3, -r * .34),
      _trazo(r * .12, Colors.white.withValues(alpha: .5)),
    );
  }
  canvas.restore();
}

/// Un virus: una esfera con espículas alrededor.
void pintarVirus(
  Canvas canvas,
  Offset c,
  double r, {
  Color color = const Color(0xFFDB2777),
}) {
  final borde = _oscuro(color, .4);
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6;
    final d = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(c + d * r * .9, c + d * r * 1.32, _trazo(r * .09, borde));
    _pintar(
      canvas,
      _circ(c + d * r * 1.38, r * .14),
      _claro(color, .2),
      grosor: r * .05,
      borde: borde,
    );
  }
  _pintar(canvas, _circ(c, r), color, grosor: r * .09, borde: borde);
  for (var i = 0; i < 7; i++) {
    final a = i * 2.4;
    final d = r * (.25 + (i % 3) * .2);
    canvas.drawCircle(
      c + Offset(math.cos(a) * d, math.sin(a) * d),
      r * .11,
      _relleno(_oscuro(color, .25)),
    );
  }
}

/// Bacterias repartidas alrededor de un punto, siempre en los mismos sitios.
void pintarNubeMicrobios(Canvas canvas, Offset centro, double radio, int n) {
  for (var i = 0; i < n; i++) {
    final a = i * 2.399 + .6;
    final d = radio * (.35 + .6 * ((i * 37 % 10) / 10));
    pintarMicrobio(
      canvas,
      centro + Offset(math.cos(a) * d, math.sin(a) * d),
      radio * .15,
      giro: i * .7,
      coco: i % 3 == 1,
    );
  }
}

// --- Manos ---

/// Una mano con la palma hacia delante: la muñeca en (0, 0) y los dedos
/// hacia arriba. [pulgar] es 1 si el pulgar queda a la derecha.
Path _mano({double pulgar = 1}) => _unir([
  _caja(-12, -25, 12, 2, 8),
  _caja(-8, -2, 8, 13, 4),
  _capsula(const Offset(-8.6, -22), const Offset(-10.4, -41), 6.2),
  _capsula(const Offset(-2.9, -23), const Offset(-3.4, -46), 6.4),
  _capsula(const Offset(2.9, -22.5), const Offset(3.8, -44), 6.2),
  _capsula(const Offset(8.6, -20), const Offset(10.8, -36), 5.4),
  _capsula(Offset(pulgar * 9, -6), Offset(pulgar * 20, -21), 7),
]);

void _dibujarMano(
  Canvas canvas,
  Offset muneca,
  double escala,
  double giro, {
  double pulgar = 1,
  Color piel = _piel,
  bool sucia = false,
}) {
  canvas.save();
  canvas.translate(muneca.dx, muneca.dy);
  canvas.rotate(giro);
  canvas.scale(escala);
  _pintar(canvas, _mano(pulgar: pulgar), piel, grosor: 2.2);
  final pliegue = _trazo(1.1, _oscuro(piel, .22));
  canvas.drawArc(const Rect.fromLTWH(-9, -18, 16, 14), .3, 1.9, false, pliegue);
  canvas.drawLine(const Offset(-8, -16), const Offset(6, -19), pliegue);
  for (final (x, y) in const [
    (-9.6, -33.0),
    (-3.2, -36.0),
    (3.4, -35.0),
    (9.8, -29.0),
  ]) {
    canvas.drawLine(Offset(x - 2, y), Offset(x + 2, y), pliegue);
  }
  if (sucia) {
    final barro = _relleno(const Color(0x998B5E34));
    for (final (x, y, r) in const [
      (-5.0, -10.0, 4.4),
      (6.0, -14.0, 3.2),
      (-10.0, -40.0, 2.2),
      (3.6, -42.0, 2.0),
      (0.0, -2.0, 2.6),
    ]) {
      canvas.drawPath(_blando(Offset(x, y), r, 7, .25, x), barro);
    }
  }
  canvas.restore();
}

// --- Las cosas del recreo ---

/// Las cosas de la escena del recreo.
class DibujoObjetoDefensa extends StatelessWidget {
  const DibujoObjetoDefensa({
    required this.id,
    required this.tamano,
    super.key,
  });

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica.pintada(
      grupo: 'defensas',
      id: id,
      pintor: _PintorObjeto(id),
    ),
  );
}

class _PintorObjeto extends CustomPainter {
  _PintorObjeto(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    switch (id) {
      case 'manos':
        _sombra(canvas, const Offset(50, 92), 70, 8);
        _dibujarMano(
          canvas,
          const Offset(32, 76),
          .95,
          -.18,
          pulgar: 1,
          sucia: true,
        );
        _dibujarMano(
          canvas,
          const Offset(68, 76),
          .95,
          .18,
          pulgar: -1,
          sucia: true,
        );
      case 'manzana':
        _manzana(canvas);
      case 'pomo':
        _pomo(canvas);
      case 'panuelo':
        _panuelo(canvas, const Offset(50, 54), 1);
      case 'balon':
        _balon(canvas);
      case 'toalla':
        _toalla(canvas);
      default:
        _pintar(canvas, _circ(const Offset(50, 50), 30), Colors.grey);
    }
    canvas.restore();
  }

  void _manzana(Canvas canvas) {
    _sombra(canvas, const Offset(50, 90), 60, 8);
    final cuerpo = Path()
      ..moveTo(50, 30)
      ..cubicTo(26, 16, 10, 52, 28, 78)
      ..cubicTo(38, 92, 47, 88, 50, 85)
      ..cubicTo(53, 88, 62, 92, 72, 78)
      ..cubicTo(90, 52, 74, 16, 50, 30)
      ..close();
    _pintar(canvas, cuerpo, const Color(0xFFDC2626), grosor: 2.6);
    canvas.drawPath(
      Path()
        ..moveTo(30, 46)
        ..quadraticBezierTo(30, 34, 40, 30),
      _trazo(4, Colors.white.withValues(alpha: .55)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 31)
        ..quadraticBezierTo(51, 22, 55, 14),
      _trazo(3.4, const Color(0xFF78350F)),
    );
    final hoja = Path()
      ..moveTo(55, 19)
      ..quadraticBezierTo(64, 8, 78, 12)
      ..quadraticBezierTo(68, 24, 55, 19)
      ..close();
    _pintar(canvas, hoja, const Color(0xFF16A34A), grosor: 1.8);
    canvas.drawLine(
      const Offset(57, 18),
      const Offset(73, 13),
      _trazo(1, const Color(0xFF14532D)),
    );
    // Gotas: la manzana está recién lavada.
    for (final (x, y) in const [(36.0, 58.0), (66.0, 40.0), (70.0, 64.0)]) {
      final gota = Path()
        ..moveTo(x, y - 5)
        ..quadraticBezierTo(x + 4, y + 1, x, y + 3)
        ..quadraticBezierTo(x - 4, y + 1, x, y - 5)
        ..close();
      canvas.drawPath(gota, _relleno(const Color(0xCCBAE6FD)));
      canvas.drawPath(gota, _trazo(1, const Color(0xFF0284C7)));
      canvas.drawCircle(Offset(x - 1, y - 1), .9, _relleno(Colors.white));
    }
  }

  void _pomo(Canvas canvas) {
    final puerta = _caja(16, 2, 84, 98, 3);
    _pintar(canvas, puerta, const Color(0xFFB45309), grosor: 2.4);
    for (final y in const [14.0, 30.0, 70.0, 86.0]) {
      canvas.drawLine(
        Offset(20, y),
        Offset(80, y + 2),
        _trazo(.8, const Color(0x55451A03)),
      );
    }
    for (final r in [
      RRect.fromLTRBR(24, 9, 76, 40, const Radius.circular(3)),
      RRect.fromLTRBR(24, 64, 76, 93, const Radius.circular(3)),
    ]) {
      canvas.drawRRect(r, _trazo(2, const Color(0xFF7C2D12)));
      canvas.drawRRect(r.deflate(2), _trazo(1, const Color(0x55FFFFFF)));
    }
    // Pomo redondo de latón con su roseta.
    _sombra(canvas, const Offset(68, 58), 24, 10);
    _pintar(
      canvas,
      _circ(const Offset(66, 52), 11),
      const Color(0xFFCA8A04),
      grosor: 1.8,
    );
    _pintar(
      canvas,
      _circ(const Offset(66, 52), 7.5),
      const Color(0xFFFACC15),
      grosor: 1.8,
    );
    canvas.drawCircle(
      const Offset(63.5, 49.5),
      2.2,
      _relleno(Colors.white.withValues(alpha: .8)),
    );
    canvas.drawPath(
      _unir([_circ(const Offset(66, 63.5), 1.8), _caja(65, 63.5, 67, 68, .6)]),
      _relleno(_contorno),
    );
  }

  void _balon(Canvas canvas) {
    _sombra(canvas, const Offset(50, 92), 64, 9);
    const c = Offset(50, 52);
    const r = 36.0;
    final bola = _circ(c, r);
    _pintar(canvas, bola, const Color(0xFFF1F5F9), grosor: 0);
    canvas.save();
    canvas.clipPath(bola);
    Path pent(Offset centro, double tam, double giro) => _poligono([
      for (var i = 0; i < 5; i++)
        centro +
            Offset(
              math.cos(giro + i * 2 * math.pi / 5) * tam,
              math.sin(giro + i * 2 * math.pi / 5) * tam,
            ),
    ]);
    final negro = _relleno(const Color(0xFF1F2937));
    canvas.drawPath(pent(c, 11, -math.pi / 2), negro);
    final costura = _trazo(1.3, const Color(0xFF64748B));
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * 11, c + d * 24, costura);
      canvas.drawPath(pent(c + d * 33, 11, a + math.pi / 5), negro);
    }
    // Barro del patio.
    canvas.drawPath(
      _blando(c + const Offset(14, 22), 9, 8, .3, 1),
      _relleno(const Color(0x888B5E34)),
    );
    canvas.restore();
    canvas.drawCircle(
      c + const Offset(-14, -16),
      7,
      _relleno(Colors.white.withValues(alpha: .6)),
    );
    canvas.drawPath(bola, _trazo(2.6));
  }

  void _toalla(Canvas canvas) {
    // Barra y toalla colgada, doblada por encima.
    canvas.drawLine(
      const Offset(16, 18),
      const Offset(84, 18),
      _trazo(5, const Color(0xFF94A3B8)),
    );
    for (final x in const [16.0, 84.0]) {
      _pintar(
        canvas,
        _circ(Offset(x, 18), 4),
        const Color(0xFFCBD5E1),
        grosor: 1.6,
      );
    }
    final atras = _caja(26, 14, 74, 40, 3);
    _pintar(canvas, atras, const Color(0xFF0EA5E9), grosor: 2);
    final delante = Path()
      ..moveTo(24, 18)
      ..lineTo(76, 18)
      ..lineTo(77, 86)
      ..quadraticBezierTo(50, 90, 23, 86)
      ..close();
    _pintar(canvas, delante, const Color(0xFF7DD3FC), grosor: 2.4);
    for (final y in const [62.0, 70.0]) {
      canvas.drawLine(Offset(24, y), Offset(77, y), _trazo(3.4, Colors.white));
    }
    for (var x = 27.0; x < 75; x += 4) {
      canvas.drawLine(
        Offset(x, 87),
        Offset(x, 93),
        _trazo(1.2, const Color(0xFF0284C7)),
      );
    }
    canvas.drawLine(
      const Offset(30, 26),
      const Offset(32, 56),
      _trazo(1.2, const Color(0x660369A1)),
    );
  }

  @override
  bool shouldRepaint(_PintorObjeto old) => old.id != id;
}

/// Un pañuelo de papel usado y arrugado.
void _panuelo(Canvas canvas, Offset c, double k) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(k);
  _sombra(canvas, const Offset(2, 30), 64, 10);
  final bola = _blando(Offset.zero, 30, 11, .16, 2);
  _pintar(canvas, bola, const Color(0xFFF1F5F9), grosor: 2.4);
  final pliegue = _trazo(1.4, const Color(0xFF94A3B8));
  for (final (a, b, ctrl) in const [
    (Offset(-18, -10), Offset(2, 4), Offset(-4, -12)),
    (Offset(6, -20), Offset(10, 8), Offset(16, -6)),
    (Offset(-16, 12), Offset(14, 16), Offset(-2, 6)),
    (Offset(-6, -24), Offset(-12, -2), Offset(-14, -16)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
      pliegue,
    );
  }
  canvas.restore();
}

/// El suelo y la pared del patio, detrás de las cosas que se buscan.
class PintorFondoRecreo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final zocalo = h * .6;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, zocalo),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF7DD), Color(0xFFFDE9B8)],
        ).createShader(Rect.fromLTWH(0, 0, w, zocalo)),
    );
    // Zócalo de azulejos.
    canvas.drawRect(
      Rect.fromLTWH(0, zocalo - h * .05, w, h * .05),
      _relleno(const Color(0xFF99F6E4)),
    );
    for (var x = 0.0; x < w; x += w / 14) {
      canvas.drawLine(
        Offset(x, zocalo - h * .05),
        Offset(x, zocalo),
        _trazo(1, const Color(0xFF5EEAD4)),
      );
    }
    // Suelo con baldosas en perspectiva.
    final suelo = Rect.fromLTWH(0, zocalo, w, h - zocalo);
    canvas.drawRect(
      suelo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE7E5E4), Color(0xFFF5F5F4)],
        ).createShader(suelo),
    );
    final linea = _trazo(1, const Color(0xFFD6D3D1));
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        Offset(w / 2 + i * w * .07, zocalo),
        Offset(w / 2 + i * w * .2, h),
        linea,
      );
    }
    for (final t in const [.12, .3, .55, .85]) {
      final y = zocalo + (h - zocalo) * t;
      canvas.drawLine(Offset(0, y), Offset(w, y), linea);
    }
    canvas.drawLine(
      Offset(0, zocalo),
      Offset(w, zocalo),
      _trazo(2, const Color(0xFF14B8A6)),
    );
  }

  @override
  bool shouldRepaint(PintorFondoRecreo old) => false;
}

// --- Lavarse las manos ---

/// El lavabo con las manos, el agua, la espuma y los microbios que quedan.
/// [fase] va de 0 a 1 después de cada frote.
class PintorLavado extends CustomPainter {
  PintorLavado({
    required this.microbios,
    required this.herramienta,
    required this.frotes,
    this.fase = 1,
    this.soloLavado = false,
  });

  /// De 0 a 1.
  final double microbios;
  final String? herramienta;
  final int frotes;
  final double fase;
  final bool soloLavado;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 100);
    final hayAgua = herramienta != null;
    final mueve = frotes > 0 ? math.sin(fase * math.pi * 2) : 0.0;
    final hueco = Rect.fromCenter(
      center: const Offset(50, 63),
      width: 72,
      height: 14,
    );
    if (!soloLavado) {
      // Pared de azulejos.
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 58),
        _relleno(const Color(0xFFE0F2FE)),
      );
      final junta = _trazo(.5, const Color(0xFFBAE6FD));
      for (var x = 0.0; x <= 100; x += 10) {
        canvas.drawLine(Offset(x, 0), Offset(x, 58), junta);
      }
      for (var y = 0.0; y <= 58; y += 10) {
        canvas.drawLine(Offset(0, y), Offset(100, y), junta);
      }
      // Encimera, jabonera y hueco del lavabo.
      _pintar(
        canvas,
        _caja(-2, 55, 102, 63, 1.5),
        const Color(0xFFF8FAFC),
        grosor: 1.4,
      );
      _pintar(
        canvas,
        _caja(86, 51, 99, 56, 2),
        const Color(0xFFCBD5E1),
        grosor: 1,
      );
      _pintar(
        canvas,
        _caja(88.5, 48, 96.5, 53, 2.4),
        herramienta == 'jabon'
            ? const Color(0xFFF9A8D4)
            : const Color(0xFFFBCFE8),
        grosor: 1,
      );
      canvas.drawOval(
        hueco,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, .4),
            colors: [Color(0xFFCBD5E1), Color(0xFFF1F5F9)],
          ).createShader(hueco),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 65), width: 6, height: 2.4),
        _relleno(const Color(0xFF64748B)),
      );
      canvas.drawOval(hueco, _trazo(1.2));
      // Grifo cromado.
      _pintar(
        canvas,
        _circ(const Offset(50, 7), 5),
        const Color(0xFFCBD5E1),
        grosor: 1.2,
      );
      _pintar(
        canvas,
        _caja(47, 7, 53, 17, 2),
        const Color(0xFFE2E8F0),
        grosor: 1.2,
      );
      _pintar(
        canvas,
        _caja(46, 15.5, 54, 18.5, 1.2),
        const Color(0xFF94A3B8),
        grosor: 1.2,
      );
      canvas.drawLine(
        const Offset(50, 4),
        Offset(hayAgua ? 60 : 57, hayAgua ? 1.2 : 4),
        _trazo(2.4, const Color(0xFF94A3B8)),
      );
    }
    // Chorro de agua.
    if (hayAgua) {
      final chorro = Path()..moveTo(47.6, 18.5);
      for (var y = 18.5; y <= 63; y += 3) {
        chorro.lineTo(47.6 + math.sin(y * .7 + fase * 9) * .4, y);
      }
      for (var y = 63.0; y >= 18.5; y -= 3) {
        chorro.lineTo(52.4 + math.sin(y * .7 + fase * 9 + 1) * .4, y);
      }
      chorro.close();
      canvas.drawPath(chorro, _relleno(const Color(0xBB7DD3FC)));
      for (var i = 0; i < 3; i++) {
        final y = 20 + ((i * 15 + fase * 15) % 42);
        canvas.drawLine(
          Offset(49.3, y),
          Offset(49.3, y + 4),
          _trazo(.7, Colors.white.withValues(alpha: .85)),
        );
      }
      for (final r in [4.0, 7.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(50, 64),
            width: r * 2 + fase * 2,
            height: r * .6,
          ),
          _trazo(.6, const Color(0xFF38BDF8)),
        );
      }
    }
    // Las manos, frotándose.
    _dibujarMano(canvas, Offset(43 + mueve * 2.4, 66), .66, -.42, pulgar: 1);
    _dibujarMano(canvas, Offset(57 - mueve * 2.4, 66), .66, .42, pulgar: -1);
    // Espuma.
    if (herramienta == 'jabon' && frotes > 0) {
      for (var i = 0; i < 6 + frotes * 4; i++) {
        final a = i * 1.7;
        final p = Offset(
          50 + math.cos(a) * (6 + (i % 4) * 4.5),
          42 + math.sin(a) * (5 + (i % 3) * 5) - fase * (i % 2),
        );
        final r = 1.5 + (i % 3) * .8;
        canvas.drawCircle(p, r, _relleno(Colors.white.withValues(alpha: .92)));
        canvas.drawCircle(p, r, _trazo(.4, const Color(0xFF93C5FD)));
        canvas.drawCircle(
          p + Offset(-r * .35, -r * .35),
          r * .25,
          _relleno(const Color(0xFFBAE6FD)),
        );
      }
    }
    // Los microbios que quedan en las manos.
    final n = (microbios * 9).ceil();
    for (var i = 0; i < n; i++) {
      final a = i * 2.399;
      final d = 4 + 11 * ((i * 37 % 10) / 10);
      pintarMicrobio(
        canvas,
        Offset(50 + math.cos(a) * d * 1.2, 40 + math.sin(a) * d),
        2.3,
        giro: i * .9,
        coco: i % 3 == 1,
      );
    }
    // Y los que el agua se lleva al desagüe.
    if (hayAgua && frotes > 0 && fase < 1 && microbios < 1) {
      for (var i = 0; i < 2; i++) {
        canvas.saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, 1 - fase),
        );
        pintarMicrobio(
          canvas,
          Offset(46 + i * 8, 46 + fase * 18),
          2.1,
          giro: fase * 3 + i,
        );
        canvas.restore();
      }
    }
    // El frente del lavabo tapa las muñecas.
    final frente = Path()
      ..moveTo(14, 63)
      ..arcTo(hueco, math.pi, -math.pi, false)
      ..quadraticBezierTo(85, 79, 50, 80)
      ..quadraticBezierTo(15, 79, 14, 63)
      ..close();
    _pintar(canvas, frente, const Color(0xFFF8FAFC), grosor: 1.4);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorLavado old) =>
      old.soloLavado != soloLavado ||
      old.microbios != microbios ||
      old.herramienta != herramienta ||
      old.frotes != frotes ||
      old.fase != fase;
}

// --- Personas ---

const _pelos = [
  Color(0xFF3B2314),
  Color(0xFF1F2937),
  Color(0xFFA16207),
  Color(0xFF7C2D12),
];
const _pieles = [
  Color(0xFFF2C29B),
  Color(0xFFE0AC84),
  Color(0xFFC68B5E),
  Color(0xFFF5D0B5),
];
const _ropas = [
  Color(0xFF60A5FA),
  Color(0xFFF472B6),
  Color(0xFF34D399),
  Color(0xFFFBBF24),
  Color(0xFFA78BFA),
];

/// Una cabeza de frente, sencilla: ojos de punto, sin brillos.
void _cabezaFrente(
  Canvas canvas,
  Offset c,
  double r, {
  required int variante,
  String gesto = 'normal',
}) {
  final piel = _pieles[variante % _pieles.length];
  final pelo = _pelos[(variante ~/ 2) % _pelos.length];
  final estilo = variante % 3;
  if (estilo == 1) {
    // Melena por detrás.
    _pintar(
      canvas,
      _caja(
        c.dx - r * 1.08,
        c.dy - r * .6,
        c.dx + r * 1.08,
        c.dy + r * 1.05,
        r * .5,
      ),
      pelo,
      grosor: r * .08,
    );
  }
  for (final dx in [-1.0, 1.0]) {
    _pintar(
      canvas,
      _circ(c + Offset(dx * r * .98, r * .08), r * .2),
      piel,
      grosor: r * .07,
    );
  }
  _pintar(canvas, _ovalo(c, r * 2, r * 2.08), piel, grosor: r * .08);
  final flequillo = Path()
    ..moveTo(c.dx - r * 1.02, c.dy - r * .05)
    ..quadraticBezierTo(c.dx - r * 1.05, c.dy - r * 1.15, c.dx, c.dy - r * 1.08)
    ..quadraticBezierTo(
      c.dx + r * 1.05,
      c.dy - r * 1.15,
      c.dx + r * 1.02,
      c.dy - r * .05,
    )
    ..quadraticBezierTo(
      c.dx + r * .7,
      c.dy - r * .62,
      c.dx + r * .1,
      c.dy - r * .55,
    )
    ..quadraticBezierTo(
      c.dx - r * .5,
      c.dy - r * .7,
      c.dx - r * 1.02,
      c.dy - r * .05,
    )
    ..close();
  _pintar(canvas, flequillo, pelo, grosor: r * .08);
  if (estilo == 2) {
    _pintar(
      canvas,
      _circ(c + Offset(0, -r * 1.18), r * .34),
      pelo,
      grosor: r * .07,
    );
  }
  final tinta = _relleno(const Color(0xFF1F2937));
  final linea = _trazo(r * .09, const Color(0xFF1F2937));
  for (final dx in [-1.0, 1.0]) {
    final ojo = c + Offset(dx * r * .38, r * .02);
    if (gesto == 'cerrados' || gesto == 'mareo') {
      canvas.drawLine(
        ojo - Offset(r * .14, 0),
        ojo + Offset(r * .14, 0),
        linea,
      );
    } else {
      canvas.drawCircle(ojo, r * .1, tinta);
    }
    if (gesto == 'enfermo') {
      canvas.drawLine(
        ojo + Offset(-r * .16, -r * .14),
        ojo + Offset(r * .16, -r * .1),
        _trazo(r * .07, _oscuro(piel, .35)),
      );
    }
  }
  if (gesto == 'enfermo') {
    for (final dx in [-1.0, 1.0]) {
      canvas.drawCircle(
        c + Offset(dx * r * .55, r * .4),
        r * .2,
        _relleno(const Color(0x66EF4444)),
      );
    }
  }
  final boca = c + Offset(0, r * .52);
  switch (gesto) {
    case 'enfermo':
      canvas.drawArc(
        Rect.fromCenter(
          center: boca + Offset(0, r * .1),
          width: r * .4,
          height: r * .2,
        ),
        math.pi + .3,
        math.pi - .6,
        false,
        linea,
      );
    case 'preocupado':
      canvas.drawOval(
        Rect.fromCenter(center: boca, width: r * .22, height: r * .28),
        _relleno(const Color(0xFF7F1D1D)),
      );
    case 'cerrados' || 'mareo':
      canvas.drawLine(
        boca - Offset(r * .14, 0),
        boca + Offset(r * .14, 0),
        linea,
      );
    default:
      canvas.drawArc(
        Rect.fromCenter(
          center: boca - Offset(0, r * .08),
          width: r * .42,
          height: r * .26,
        ),
        .3,
        math.pi - .6,
        false,
        linea,
      );
  }
}

// --- Escenas de las preguntas ---

/// Dibujo de una pregunta (`estornudo`, `panuelo`, `herida`, `costra`,
/// `vacuna` o `tobogan`). [eleccion] es la respuesta que se ha elegido y [t]
/// va de 0 a 1 mientras se ve qué pasa. Ninguna escena dice cuál es la buena.
class PintorEscenaDefensa extends CustomPainter {
  PintorEscenaDefensa({required this.escena, this.eleccion, this.t = 1});

  final String escena;
  final String? eleccion;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRRect(RRect.fromLTRBR(0, 0, w, h, Radius.circular(w * .05)));
    // Rejilla de 200 de ancho; el alto depende de la escena.
    canvas.scale(w / 200);
    final alto = h / (w / 200);
    switch (escena) {
      case 'estornudo':
        _estornudo(canvas, alto);
      case 'panuelo':
        _escenaPanuelo(canvas, alto);
      case 'herida' || 'costra':
        _rodilla(canvas, alto, costra: escena == 'costra');
      case 'vacuna':
        _vacuna(canvas, alto);
      case 'tobogan':
        _tobogan(canvas, alto);
      default:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, 200, alto),
          _relleno(const Color(0xFFFFF7ED)),
        );
    }
    canvas.restore();
  }

  void _fondo(Canvas canvas, double alto, List<Color> colores) {
    final r = Rect.fromLTWH(0, 0, 200, alto);
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colores,
        ).createShader(r),
    );
  }

  void _gota(Canvas canvas, Offset p, double r, [double opacidad = 1]) {
    canvas.drawCircle(
      p,
      r,
      _relleno(_gotita.withValues(alpha: .75 * opacidad)),
    );
    canvas.drawCircle(
      p + Offset(-r * .3, -r * .3),
      r * .3,
      _relleno(Colors.white.withValues(alpha: .8 * opacidad)),
    );
  }

  /// En clase: a un niño le viene un estornudo y tiene compañeros al lado.
  void _estornudo(Canvas canvas, double alto) {
    _fondo(canvas, alto, const [Color(0xFFF0FDF4), Color(0xFFDCFCE7)]);
    // Pizarra al fondo.
    _pintar(
      canvas,
      _caja(104, 8, 194, 40, 2),
      const Color(0xFF8B5E34),
      grosor: 1.4,
    );
    canvas.drawRect(
      const Rect.fromLTRB(108, 12, 190, 36),
      _relleno(const Color(0xFF166534)),
    );
    final tiza = _trazo(1, const Color(0xCCFFFFFF));
    canvas.drawLine(const Offset(114, 19), const Offset(150, 19), tiza);
    canvas.drawLine(const Offset(114, 27), const Offset(138, 27), tiza);
    canvas.drawPath(
      Path()
        ..moveTo(160, 30)
        ..quadraticBezierTo(170, 16, 182, 26),
      tiza,
    );
    // Suelo.
    canvas.drawRect(
      Rect.fromLTWH(0, 92, 200, alto - 92),
      _relleno(const Color(0xFFD9A066)),
    );
    canvas.drawLine(const Offset(0, 92), const Offset(200, 92), _trazo(1.2));
    // Los compañeros, sentados detrás de su mesa.
    for (final (x, v) in const [(126.0, 2), (166.0, 5)]) {
      final ropa = _ropas[v % _ropas.length];
      _pintar(
        canvas,
        Path()
          ..moveTo(x - 15, 82)
          ..quadraticBezierTo(x - 15, 60, x, 60)
          ..quadraticBezierTo(x + 15, 60, x + 15, 82)
          ..close(),
        ropa,
        grosor: 1.4,
      );
      _cabezaFrente(canvas, Offset(x, 47), 11, variante: v);
    }
    _pintar(
      canvas,
      _caja(104, 78, 190, 84, 1.5),
      const Color(0xFFD97706),
      grosor: 1.4,
    );
    _pintar(
      canvas,
      _caja(108, 84, 186, 96, 1),
      const Color(0xFFB45309),
      grosor: 1.2,
    );
    // La mesa de Natu.
    _pintar(
      canvas,
      _caja(36, 76, 88, 81, 1.5),
      const Color(0xFFD97706),
      grosor: 1.4,
    );
    _pintar(
      canvas,
      _caja(40, 81, 84, 96, 1),
      const Color(0xFFB45309),
      grosor: 1.2,
    );
    // Quien va a estornudar, de perfil, mirando a los compañeros.
    const jersey = Color(0xFFF97316);
    const cara = Offset(44, 42);
    final cuerpo = Path()
      ..moveTo(26, 92)
      ..quadraticBezierTo(24, 60, 40, 57)
      ..quadraticBezierTo(54, 58, 56, 76)
      ..lineTo(56, 92)
      ..close();
    _pintar(canvas, cuerpo, jersey, grosor: 1.6);
    _pintar(canvas, _ovalo(cara, 30, 31), _piel, grosor: 1.6);
    final pelo = Path()
      ..moveTo(29, 46)
      ..quadraticBezierTo(26, 24, 46, 26)
      ..quadraticBezierTo(60, 27, 59, 37)
      ..quadraticBezierTo(48, 33, 40, 40)
      ..quadraticBezierTo(36, 46, 29, 46)
      ..close();
    _pintar(canvas, pelo, const Color(0xFF3B2314), grosor: 1.4);
    _pintar(canvas, _circ(const Offset(37, 44), 3.2), _piel, grosor: 1.2);
    // Nariz.
    canvas.drawPath(
      Path()
        ..moveTo(58, 40)
        ..quadraticBezierTo(63, 44, 58.5, 46),
      _trazo(1.4),
    );
    // Ojo apretado y boca abierta: está a punto de estornudar.
    canvas.drawPath(
      Path()
        ..moveTo(49, 39)
        ..quadraticBezierTo(52, 37, 55, 39),
      _trazo(1.4),
    );
    canvas.drawLine(
      const Offset(48, 34.5),
      const Offset(55, 33.5),
      _trazo(1.2),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(55.5, 51), width: 5.6, height: 4.2),
      _relleno(const Color(0xFF7F1D1D)),
    );
    const boca = Offset(58, 51);
    final brazo = _trazo(7, _oscuro(jersey, .05));
    switch (eleccion) {
      case 'mano':
        // Tose en la mano... y luego la mano toca la mesa.
        final mano = Offset.lerp(
          const Offset(61, 50),
          const Offset(72, 74),
          t > .5 ? (t - .5) * 2 : 0,
        )!;
        canvas.drawLine(const Offset(42, 64), const Offset(50, 74), brazo);
        canvas.drawLine(
          const Offset(50, 74),
          mano - const Offset(2, -3),
          brazo,
        );
        _pintar(canvas, _ovalo(mano, 9, 10), _piel, grosor: 1.4);
        for (var i = 0; i < 6; i++) {
          _gota(
            canvas,
            mano + Offset(math.cos(i * 1.1) * 3, math.sin(i * 1.1) * 3.5),
            1,
          );
        }
        if (t > .5) {
          for (var i = 0; i < 6; i++) {
            _gota(
              canvas,
              Offset(66 + i * 3.2, 75.5 - (i % 2)),
              1,
              (t - .5) * 2,
            );
          }
        }
      case 'aire':
        canvas.drawLine(const Offset(42, 64), const Offset(50, 74), brazo);
        canvas.drawLine(const Offset(50, 74), const Offset(64, 74), brazo);
        _pintar(canvas, _ovalo(const Offset(66, 74), 7, 5), _piel, grosor: 1.2);
        for (var i = 0; i < 30; i++) {
          final a = -.4 + (i % 9) * .1;
          final d = 4 + t * (40 + (i % 7) * 16);
          _gota(
            canvas,
            boca + Offset(math.cos(a) * d, math.sin(a) * d * .7),
            1.1,
          );
        }
      case 'codo':
        // El brazo doblado delante de la boca: las gotitas se quedan en la
        // manga.
        canvas.drawLine(
          const Offset(40, 62),
          const Offset(60, 50),
          _trazo(8, jersey),
        );
        canvas.drawLine(
          const Offset(60, 50),
          const Offset(46, 40),
          _trazo(7.4, jersey),
        );
        canvas.drawPath(
          _capsula(const Offset(40, 62), const Offset(60, 50), 8),
          _trazo(1.2),
        );
        for (var i = 0; i < 5; i++) {
          _gota(canvas, Offset(61 + (i % 2) * 1.6, 46 + i * 2), .9, t);
        }
      default:
        canvas.drawLine(const Offset(42, 64), const Offset(50, 74), brazo);
        canvas.drawLine(const Offset(50, 74), const Offset(64, 74), brazo);
        _pintar(canvas, _ovalo(const Offset(66, 74), 7, 5), _piel, grosor: 1.2);
        // Picor en la nariz.
        final picor = _trazo(1.2, const Color(0xFFEA580C));
        for (final (a, b) in const [
          (Offset(64, 36), Offset(69, 33)),
          (Offset(66, 41), Offset(72, 41)),
          (Offset(64, 46), Offset(69, 49)),
        ]) {
          canvas.drawLine(a, b, picor);
        }
    }
  }

  /// Un pañuelo usado encima de la mesa, con sus microbios.
  void _escenaPanuelo(Canvas canvas, double alto) {
    final mesa = Rect.fromLTWH(0, 0, 200, alto);
    canvas.drawRect(
      mesa,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9B97A), Color(0xFFD69A57)],
        ).createShader(mesa),
    );
    final veta = _trazo(.8, const Color(0x55854D0E));
    for (var y = 10.0; y < alto; y += 14) {
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(60, y + 4, 120, y - 2)
          ..quadraticBezierTo(170, y - 6, 200, y + 2),
        veta,
      );
    }
    // Un cuaderno y un lápiz.
    canvas.save();
    canvas.translate(8, 18);
    canvas.rotate(-.12);
    _pintar(
      canvas,
      _caja(0, 0, 50, 64, 2),
      const Color(0xFF60A5FA),
      grosor: 1.4,
    );
    _pintar(canvas, _caja(6, 4, 50, 60, 1), Colors.white, grosor: 1);
    for (var y = 14.0; y < 58; y += 7) {
      canvas.drawLine(
        Offset(10, y),
        Offset(46, y),
        _trazo(.6, const Color(0xFF93C5FD)),
      );
    }
    canvas.restore();
    canvas.save();
    canvas.translate(150, 84);
    canvas.rotate(-.5);
    _pintar(canvas, _caja(0, 0, 40, 5, 1), const Color(0xFFFACC15), grosor: 1);
    canvas.drawPath(
      _poligono(const [Offset(40, 0), Offset(47, 2.5), Offset(40, 5)]),
      _relleno(const Color(0xFFF5D0B5)),
    );
    canvas.restore();
    _panuelo(canvas, Offset(106, alto * .52), 1.15);
    pintarNubeMicrobios(canvas, Offset(106, alto * .5), 44, 7);
  }

  /// Una pierna doblada, sentada en un banco, con un rasguño o una costra
  /// en la rodilla.
  void _rodilla(Canvas canvas, double alto, {required bool costra}) {
    _fondo(canvas, alto, const [Color(0xFFE0F2FE), Color(0xFFF0F9FF)]);
    canvas.drawRect(
      Rect.fromLTWH(0, 96, 200, alto - 96),
      _relleno(const Color(0xFF86EFAC)),
    );
    // Banco.
    _pintar(
      canvas,
      _caja(0, 60, 96, 68, 1.5),
      const Color(0xFFB45309),
      grosor: 1.4,
    );
    _pintar(
      canvas,
      _caja(10, 68, 16, 98, 1),
      const Color(0xFF78350F),
      grosor: 1.2,
    );
    _pintar(
      canvas,
      _caja(78, 68, 84, 98, 1),
      const Color(0xFF78350F),
      grosor: 1.2,
    );
    final pierna = Path()
      ..moveTo(64, 34)
      ..lineTo(114, 34)
      ..quadraticBezierTo(136, 34, 137, 56)
      ..lineTo(132, 90)
      ..lineTo(114, 90)
      ..quadraticBezierTo(108, 74, 112, 62)
      ..lineTo(64, 60)
      ..close();
    _pintar(canvas, pierna, _piel, grosor: 1.8);
    // Pantalón corto.
    _pintar(
      canvas,
      _caja(20, 30, 74, 62, 5),
      const Color(0xFF2563EB),
      grosor: 1.8,
    );
    canvas.drawLine(
      const Offset(70, 32),
      const Offset(70, 60),
      _trazo(1, const Color(0xFF1E3A8A)),
    );
    // Calcetín y zapatilla.
    _pintar(canvas, _caja(112, 84, 134, 96, 2), Colors.white, grosor: 1.4);
    final zapa = Path()
      ..moveTo(108, 96)
      ..quadraticBezierTo(110, 90, 122, 92)
      ..quadraticBezierTo(140, 92, 152, 99)
      ..quadraticBezierTo(156, 104, 150, 106)
      ..lineTo(108, 106)
      ..close();
    _pintar(canvas, zapa, const Color(0xFFEF4444), grosor: 1.6);
    canvas.drawLine(
      const Offset(108, 104),
      const Offset(152, 104),
      _trazo(3, Colors.white),
    );
    // La herida, un poco más grande para que se vea bien.
    const rodilla = Offset(126, 48);
    canvas.save();
    canvas.translate(rodilla.dx, rodilla.dy);
    canvas.scale(1.45);
    canvas.translate(-rodilla.dx, -rodilla.dy);
    if (costra) {
      _costra(canvas, rodilla);
    } else {
      _rasguno(canvas, rodilla);
    }
    canvas.restore();
  }

  void _rasguno(Canvas canvas, Offset c) {
    final roce = _blando(c, 9, 9, .22, 1);
    canvas.drawPath(roce, _relleno(const Color(0xCCF87171)));
    canvas.drawPath(roce, _trazo(.8, const Color(0xFFDC2626)));
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        c + Offset(-6 + i * 2.6, -5 + (i % 2)),
        c + Offset(-3 + i * 2.6, 5 - (i % 2)),
        _trazo(.7, const Color(0xFFB91C1C)),
      );
    }
    // La tierra: granitos y alguna piedrecita.
    final quitar = switch (eleccion) {
      'lavar' => t,
      'soplar' => t * .15,
      _ => 0.0,
    };
    for (var i = 0; i < 11; i++) {
      final a = i * 2.2;
      final d = 2 + (i * 3 % 7);
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d * .8);
      final color = i % 4 == 0
          ? const Color(0xFF78716C)
          : const Color(0xFF78350F);
      canvas.drawCircle(
        p + Offset(0, quitar * 18),
        i % 4 == 0 ? 1.3 : .9,
        _relleno(color.withValues(alpha: 1 - quitar)),
      );
    }
    switch (eleccion) {
      case 'lavar':
        for (var i = 0; i < 8; i++) {
          _gota(
            canvas,
            c + Offset(-10 + i * 3, -14 + ((t * 30 + i * 7) % 30)),
            1.3,
          );
        }
        for (var i = 0; i < 5; i++) {
          final p = c + Offset(math.cos(i * 1.3) * 9, math.sin(i * 1.3) * 7);
          canvas.drawCircle(
            p,
            2 * t,
            _relleno(Colors.white.withValues(alpha: .9)),
          );
        }
      case 'tapar':
        // Una tirita encima, con la tierra debajo.
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(.25);
        _pintar(
          canvas,
          _caja(-15, -6, 15, 6, 5),
          const Color(0xFFFCD9B6),
          grosor: 1.2,
        );
        canvas.drawRect(
          const Rect.fromLTRB(-6, -6, 6, 6),
          _relleno(const Color(0xCCFFFFFF)),
        );
        canvas.restore();
        if (t > .4) {
          pintarMicrobio(canvas, c + const Offset(16, -6), 2.2, giro: 1);
          pintarMicrobio(canvas, c + const Offset(12, 9), 2, coco: true);
        }
      case 'soplar':
        for (var i = 0; i < 3; i++) {
          final y = c.dy - 8 + i * 8;
          final x0 = c.dx + 34 - t * 12;
          canvas.drawPath(
            Path()
              ..moveTo(x0 + 16, y)
              ..quadraticBezierTo(x0 + 8, y - 3, x0, y),
            _trazo(1.2, const Color(0xFF94A3B8)),
          );
        }
    }
  }

  void _costra(Canvas canvas, Offset c) {
    canvas.drawPath(
      _blando(c, 11, 9, .15, 3),
      _relleno(const Color(0x88FCA5A5)),
    );
    switch (eleccion) {
      case 'dejar':
        // Se va haciendo pequeña y debajo sale piel nueva.
        final k = 1 - t * .55;
        canvas.drawPath(
          _blando(c, 9, 9, .2, 2),
          _relleno(const Color(0xFFFBCFE8)),
        );
        _pintar(
          canvas,
          _blando(c, 8 * k, 9, .25, 2),
          const Color(0xFF7C2D12),
          grosor: .8,
        );
      case 'arrancar':
        canvas.drawPath(
          _blando(c, 7, 8, .2, 1),
          _relleno(const Color(0xFFDC2626)),
        );
        _gota(canvas, c + Offset(2, 9 + t * 6), 0);
        canvas.drawPath(
          Path()
            ..moveTo(c.dx + 1, c.dy + 6)
            ..quadraticBezierTo(
              c.dx + 2,
              c.dy + 12 + t * 6,
              c.dx + 1,
              c.dy + 16 + t * 8,
            ),
          _trazo(2, const Color(0xFFDC2626)),
        );
        canvas.save();
        canvas.translate(c.dx - 6, c.dy - 4);
        canvas.rotate(-.6 * t - .2);
        _pintar(
          canvas,
          _blando(const Offset(6, 0), 7, 8, .25, 2),
          const Color(0xFF7C2D12),
          grosor: .8,
        );
        canvas.restore();
      case 'rascar':
        _pintar(
          canvas,
          _blando(c, 8, 9, .25, 2),
          const Color(0xFF7C2D12),
          grosor: .8,
        );
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            c + Offset(-10 + i * 4, -10),
            c + Offset(-2 + i * 4 + 6 * t, 10),
            _trazo(1.2, const Color(0xFFDC2626)),
          );
        }
      default:
        _pintar(
          canvas,
          _blando(c, 8, 9, .25, 2),
          const Color(0xFF7C2D12),
          grosor: .8,
        );
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(
            c + Offset(-5 + i * 3, -3 + (i % 2) * 2),
            c + Offset(-3 + i * 3, 2 - (i % 2) * 2),
            _trazo(.6, const Color(0xFF451A03)),
          );
        }
    }
  }

  /// Una vacuna y un virus que llega: ¿qué pasará?
  void _vacuna(Canvas canvas, double alto) {
    _fondo(canvas, alto, const [Color(0xFFEFF6FF), Color(0xFFE0E7FF)]);
    // Vial.
    _pintar(
      canvas,
      _caja(22, 44, 46, 90, 4),
      const Color(0xCCE0F2FE),
      grosor: 1.6,
    );
    canvas.drawRect(
      const Rect.fromLTRB(24, 62, 44, 88),
      _relleno(const Color(0xFF7DD3FC)),
    );
    _pintar(
      canvas,
      _caja(24, 36, 44, 46, 2),
      const Color(0xFF94A3B8),
      grosor: 1.4,
    );
    _pintar(
      canvas,
      _caja(20, 32, 48, 38, 2),
      const Color(0xFF2563EB),
      grosor: 1.4,
    );
    canvas.drawLine(
      const Offset(28, 50),
      const Offset(28, 84),
      _trazo(1.4, Colors.white.withValues(alpha: .7)),
    );
    // Jeringa.
    canvas.save();
    canvas.translate(88, 64);
    canvas.rotate(-.55);
    _pintar(
      canvas,
      _caja(-30, -7, 20, 7, 2),
      const Color(0xCCF8FAFC),
      grosor: 1.6,
    );
    canvas.drawRect(
      const Rect.fromLTRB(-6, -5.6, 18, 5.6),
      _relleno(const Color(0xFF7DD3FC)),
    );
    for (var x = -24.0; x < 18; x += 6) {
      canvas.drawLine(Offset(x, -7), Offset(x, -3), _trazo(.8));
    }
    _pintar(
      canvas,
      _caja(20, -3, 26, 3, 1),
      const Color(0xFF94A3B8),
      grosor: 1,
    );
    canvas.drawLine(
      const Offset(26, 0),
      const Offset(42, 0),
      _trazo(1.4, const Color(0xFF64748B)),
    );
    canvas.drawLine(
      const Offset(-30, 0),
      const Offset(-42, 0),
      _trazo(3, const Color(0xFF94A3B8)),
    );
    _pintar(
      canvas,
      _caja(-46, -9, -41, 9, 1.5),
      const Color(0xFFCBD5E1),
      grosor: 1.2,
    );
    canvas.restore();
    // El virus, con su interrogación.
    pintarVirus(canvas, Offset(156, alto * .55), 20);
    // Una interrogación: ¿qué pasará cuando llegue?
    final pregunta = _trazo(4.4, _contorno);
    canvas.drawPath(
      Path()
        ..moveTo(176, 16)
        ..quadraticBezierTo(177, 7, 185, 7)
        ..quadraticBezierTo(194, 7, 194, 15)
        ..quadraticBezierTo(194, 21, 187, 24)
        ..quadraticBezierTo(185, 25.5, 185, 30),
      pregunta,
    );
    canvas.drawCircle(const Offset(185, 37), 2.6, _relleno(_contorno));
  }

  /// El parque: un niño tumbado al pie del tobogán, con los ojos cerrados y
  /// un chichón, y un amigo que llega corriendo. No dice qué hacer primero.
  void _tobogan(Canvas canvas, double alto) {
    final suelo = alto * .8;
    _fondo(canvas, suelo, const [Color(0xFFBAE6FD), Color(0xFFE0F2FE)]);
    canvas.drawCircle(
      const Offset(184, 16),
      18,
      _relleno(const Color(0x55FDE68A)),
    );
    _pintar(
      canvas,
      _circ(const Offset(184, 16), 9),
      const Color(0xFFFBBF24),
      grosor: 1.2,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, 200, alto - suelo),
      _relleno(const Color(0xFF86EFAC)),
    );
    canvas.drawLine(
      Offset(0, suelo),
      Offset(200, suelo),
      _trazo(1.2, const Color(0xFF16A34A)),
    );
    // Árbol.
    _pintar(
      canvas,
      _caja(10, suelo - 40, 17, suelo, 2),
      const Color(0xFF92400E),
      grosor: 1.4,
    );
    final copa = _unir([
      _circ(Offset(13, suelo - 48), 14),
      _circ(Offset(3, suelo - 40), 10),
      _circ(Offset(24, suelo - 40), 10),
    ]);
    _pintar(canvas, copa, const Color(0xFF22C55E), grosor: 1.6);
    // Tobogán: escalera, plataforma con barandilla y rampa.
    const xe = 38.0;
    final arriba = suelo - 52;
    final tubo = _trazo(3, const Color(0xFF64748B));
    canvas.drawLine(Offset(xe, suelo), Offset(xe, arriba - 10), tubo);
    canvas.drawLine(Offset(xe + 14, suelo), Offset(xe + 14, arriba - 10), tubo);
    for (var i = 1; i < 6; i++) {
      final y = suelo - (suelo - arriba) * i / 6;
      canvas.drawLine(
        Offset(xe, y),
        Offset(xe + 14, y),
        _trazo(2, const Color(0xFF94A3B8)),
      );
    }
    _pintar(
      canvas,
      _caja(xe - 2, arriba - 2, xe + 18, arriba + 4, 1),
      const Color(0xFFEF4444),
      grosor: 1.2,
    );
    final rampa = Path()
      ..moveTo(xe + 16, arriba - 1)
      ..quadraticBezierTo(xe + 40, arriba + 6, xe + 52, suelo - 8)
      ..quadraticBezierTo(xe + 56, suelo - 2, xe + 66, suelo - 2)
      ..lineTo(xe + 66, suelo + 3)
      ..quadraticBezierTo(xe + 50, suelo + 3, xe + 46, suelo - 6)
      ..quadraticBezierTo(xe + 36, arriba + 12, xe + 16, arriba + 6)
      ..close();
    _pintar(canvas, rampa, const Color(0xFFFBBF24), grosor: 1.4);
    canvas.drawPath(
      Path()
        ..moveTo(xe + 16, arriba - 6)
        ..quadraticBezierTo(xe + 42, arriba, xe + 54, suelo - 14),
      _trazo(2, const Color(0xFFF59E0B)),
    );
    // El niño tumbado boca arriba, un poco más allá del pie de la rampa.
    final y = suelo - 2;
    canvas.save();
    canvas.translate(16, 0);
    _pintar(
      canvas,
      _caja(118, y - 5, 140, y + 1, 3),
      const Color(0xFF1E3A8A),
      grosor: 1.2,
    );
    _pintar(
      canvas,
      _caja(100, y - 8, 120, y + 1, 4),
      const Color(0xFF10B981),
      grosor: 1.4,
    );
    canvas.drawLine(
      Offset(108, y - 6),
      Offset(112, y - 16),
      _trazo(4, const Color(0xFF10B981)),
    );
    _pintar(canvas, _circ(Offset(112, y - 18), 2.4), _piel, grosor: 1);
    _pintar(
      canvas,
      _caja(138, y - 6, 146, y + 1, 2),
      const Color(0xFFEF4444),
      grosor: 1.2,
    );
    canvas.save();
    canvas.translate(93, y - 6);
    canvas.rotate(-math.pi / 2);
    _cabezaFrente(canvas, Offset.zero, 7.5, variante: 0, gesto: 'cerrados');
    canvas.restore();
    // El chichón, con un poco de mareo.
    _pintar(
      canvas,
      _circ(Offset(86, y - 9), 2.4),
      const Color(0xFFF9A8A8),
      grosor: .8,
    );
    for (final (dx, dy) in const [
      (80.0, -20.0),
      (90.0, -24.0),
      (98.0, -19.0),
    ]) {
      _estrellita(canvas, Offset(dx, y + dy), 2.2);
    }
    canvas.restore();
    // El amigo, que llega corriendo.
    const xa = 180.0;
    final ya = suelo - 30;
    final pantalon = _trazo(5, const Color(0xFF334155));
    canvas.drawLine(Offset(xa, ya + 14), Offset(xa - 9, suelo - 4), pantalon);
    canvas.drawLine(Offset(xa, ya + 14), Offset(xa + 8, ya + 22), pantalon);
    canvas.drawLine(
      Offset(xa + 8, ya + 22),
      Offset(xa + 3, suelo - 1),
      pantalon,
    );
    _pintar(
      canvas,
      _caja(xa - 7, ya, xa + 7, ya + 16, 4),
      const Color(0xFFF472B6),
      grosor: 1.4,
    );
    final manga = _trazo(4, const Color(0xFFF472B6));
    canvas.drawLine(Offset(xa - 5, ya + 4), Offset(xa - 13, ya + 10), manga);
    canvas.drawLine(Offset(xa + 5, ya + 4), Offset(xa + 12, ya - 2), manga);
    _cabezaFrente(
      canvas,
      Offset(xa - 2, ya - 9),
      8,
      variante: 5,
      gesto: 'preocupado',
    );
    final prisa = _trazo(1.4, const Color(0xFF94A3B8));
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(xa + 12, ya + 2 + i * 7),
        Offset(xa + 19, ya + 2 + i * 7),
        prisa,
      );
    }
  }

  void _estrellita(Canvas canvas, Offset c, double r) {
    final p = _poligono([
      for (var i = 0; i < 8; i++)
        c +
            Offset(
              math.cos(i * math.pi / 4 - math.pi / 2) * (i.isEven ? r : r * .4),
              math.sin(i * math.pi / 4 - math.pi / 2) * (i.isEven ? r : r * .4),
            ),
    ]);
    canvas.drawPath(p, _relleno(const Color(0xFFFACC15)));
    canvas.drawPath(p, _trazo(.5));
  }

  @override
  bool shouldRepaint(PintorEscenaDefensa old) =>
      old.escena != escena || old.eleccion != eleccion || old.t != t;
}

// --- La sangre ---

/// Una célula o pieza de la sangre.
class DibujoCelulaDefensa extends StatelessWidget {
  const DibujoCelulaDefensa({
    required this.tipo,
    required this.tamano,
    this.fase = 0,
    super.key,
  });

  /// `microbio`, `rojo`, `blanco`, `piel` o `plaqueta`.
  final String tipo;
  final double tamano;

  /// Para que el glóbulo blanco cambie de forma mientras se mueve.
  final double fase;

  @override
  Widget build(BuildContext context) {
    final pintor = _PintorCelula(tipo, fase);
    return SizedBox.square(
      dimension: tamano,
      child: tipo == 'blanco' && fase != 0
          ? CustomPaint(painter: pintor)
          : IlustracionEstatica.pintada(
              grupo: tipo == 'rojo' ? 'sangre' : 'defensas',
              id: tipo == 'rojo' ? 'globulo-rojo' : tipo,
              pintor: pintor,
            ),
    );
  }
}

/// El tipo de dibujo de un objeto de los retos de la herida.
String tipoCelula(String id) => switch (id) {
  _ when id.startsWith('microbio') => 'microbio',
  _ when id.startsWith('rojo') || id == 'globulo-rojo' => 'rojo',
  'globulo-blanco' => 'blanco',
  'plaqueta' => 'plaqueta',
  _ => 'piel',
};

void pintarCelula(
  Canvas canvas,
  Offset c,
  double r,
  String tipo, {
  double fase = 0,
}) {
  switch (tipo) {
    case 'microbio':
      pintarMicrobio(canvas, c + Offset(-r * .25, 0), r * .5, giro: -.4);
    case 'rojo':
      // Un disco con el centro hundido.
      final disco = Rect.fromCenter(center: c, width: r * 2, height: r * 1.84);
      canvas.drawOval(
        disco,
        Paint()
          ..shader = const RadialGradient(
            colors: [
              Color(0xFFB91C1C),
              Color(0xFFDC2626),
              Color(0xFFF87171),
              Color(0xFFDC2626),
              Color(0xFF991B1B),
            ],
            stops: [0, .32, .62, .85, 1],
          ).createShader(disco),
      );
      canvas.drawOval(disco, _trazo(r * .07, const Color(0xFF7F1D1D)));
    case 'blanco':
      final membrana = _blando(c, r, 14, .07, fase * 6);
      canvas.drawPath(
        membrana,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.3, -.4),
            colors: [Color(0xFFFFFFFF), Color(0xFFEDE9FE), Color(0xFFD8CCF8)],
          ).createShader(membrana.getBounds()),
      );
      for (var i = 0; i < 12; i++) {
        final a = i * 2.4;
        final d = r * (.35 + (i % 4) * .14);
        canvas.drawCircle(
          c + Offset(math.cos(a) * d, math.sin(a) * d),
          r * .045,
          _relleno(const Color(0xFFC4B5FD)),
        );
      }
      // Núcleo de varios lóbulos.
      final nucleo = _unir([
        _circ(c + Offset(-r * .32, r * .08), r * .2),
        _circ(c + Offset(0, -r * .14), r * .22),
        _circ(c + Offset(r * .32, r * .1), r * .19),
        _capsula(
          c + Offset(-r * .32, r * .08),
          c + Offset(r * .32, r * .1),
          r * .12,
        ),
      ]);
      _pintar(
        canvas,
        nucleo,
        const Color(0xFF7C3AED),
        grosor: r * .04,
        borde: const Color(0xFF4C1D95),
      );
      canvas.drawPath(membrana, _trazo(r * .07, const Color(0xFF64748B)));
    case 'plaqueta':
      for (var i = 0; i < 3; i++) {
        final q = c + Offset((i - 1) * r * .62, (i.isOdd ? -1 : 1) * r * .28);
        final trozo = _blando(q, r * .3, 7, .22, i * 2.0);
        _pintar(
          canvas,
          trozo,
          const Color(0xFFFBBF24),
          grosor: r * .06,
          borde: const Color(0xFF92400E),
        );
        for (var j = 0; j < 3; j++) {
          canvas.drawCircle(
            q + Offset((j - 1) * r * .1, (j.isOdd ? 1 : -1) * r * .06),
            r * .04,
            _relleno(const Color(0xFF9333EA)),
          );
        }
      }
    default:
      // Una célula de la piel.
      final cel = _poligono([
        for (var i = 0; i < 6; i++)
          c +
              Offset(
                math.cos(i * math.pi / 3 + .3) * r * (i.isEven ? 1 : .88),
                math.sin(i * math.pi / 3 + .3) * r * .78,
              ),
      ]);
      _pintar(
        canvas,
        cel,
        const Color(0xFFFBCFE8),
        grosor: r * .08,
        borde: const Color(0xFF9D174D),
      );
      _pintar(canvas, _circ(c, r * .28), const Color(0xFFBE185D), grosor: 0);
  }
}

class _PintorCelula extends CustomPainter {
  _PintorCelula(this.tipo, this.fase);

  final String tipo;
  final double fase;

  @override
  void paint(Canvas canvas, Size size) => pintarCelula(
    canvas,
    size.center(Offset.zero),
    size.width * .42,
    tipo,
    fase: fase,
  );

  @override
  bool shouldRepaint(_PintorCelula old) => old.tipo != tipo || old.fase != fase;
}

/// La piel vista por dentro, con el corte y lo que lo va cerrando.
/// [llegada] va de 0 a 1 mientras baja la última plaqueta.
class PintorCorte extends CustomPainter {
  PintorCorte({
    required this.colocadas,
    required this.huecos,
    this.llegada = 1,
    this.soloCierre = false,
  });

  final int colocadas;
  final int huecos;
  final double llegada;

  final bool soloCierre;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Rejilla de 100 × 60.
    canvas.scale(size.width / 100);
    final cerrada = colocadas >= huecos;
    if (!soloCierre) {
      // Aire, epidermis y dermis.
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 14),
        _relleno(const Color(0xFFE0F2FE)),
      );
      canvas.drawRect(
        const Rect.fromLTWH(0, 14, 100, 9),
        _relleno(const Color(0xFFF6B99A)),
      );
      for (var fila = 0; fila < 3; fila++) {
        for (var x = (fila.isOdd ? -2.0 : 0.0); x < 100; x += 5) {
          canvas.drawRRect(
            RRect.fromLTRBR(
              x + .4,
              14.6 + fila * 2.8,
              x + 4.6,
              16.9 + fila * 2.8,
              const Radius.circular(1),
            ),
            _relleno(const Color(0xFFF9CDB4)),
          );
        }
      }
      canvas.drawLine(
        const Offset(0, 14),
        const Offset(100, 14),
        _trazo(.8, const Color(0xFFC2410C)),
      );
      final dermis = const Rect.fromLTWH(0, 23, 100, 37);
      canvas.drawRect(dermis, _relleno(const Color(0xFFFDE2D2)));
      final fibra = _trazo(.5, const Color(0xFFF5C0A8));
      for (var y = 26.0; y < 58; y += 4) {
        canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(15, y - 2, 30, y)
            ..quadraticBezierTo(45, y + 2, 60, y)
            ..quadraticBezierTo(80, y - 2, 100, y),
          fibra,
        );
      }
      // Un pelo con su raíz.
      _pintar(
        canvas,
        _caja(11, 22, 17, 38, 3),
        const Color(0xFFFBD3BE),
        grosor: .6,
        borde: const Color(0xFFC2410C),
      );
      canvas.drawPath(
        Path()
          ..moveTo(14, 36)
          ..quadraticBezierTo(14, 18, 12, 6)
          ..quadraticBezierTo(11, 2, 13, 0),
        _trazo(1.1, const Color(0xFF3B2314)),
      );
      _pintar(
        canvas,
        _ovalo(const Offset(19.5, 29), 4, 3),
        const Color(0xFFFEF3C7),
        grosor: .5,
      );
      // Vaso sanguíneo con su sangre.
      const vaso = Rect.fromLTWH(0, 44, 100, 9);
      canvas.drawRect(vaso, _relleno(const Color(0xFFFCA5A5)));
      canvas.drawLine(
        vaso.topLeft,
        vaso.topRight,
        _trazo(1.2, const Color(0xFFB91C1C)),
      );
      canvas.drawLine(
        vaso.bottomLeft,
        vaso.bottomRight,
        _trazo(1.2, const Color(0xFFB91C1C)),
      );
      for (var i = 0; i < 7; i++) {
        pintarCelula(
          canvas,
          Offset(6 + i * 15.0, 48.5),
          2.6,
          i == 2 ? 'blanco' : 'rojo',
        );
      }
    }
    // El corte: una V que baja hasta el vaso.
    final corte = _poligono(const [
      Offset(39, 14),
      Offset(61, 14),
      Offset(52, 44),
      Offset(48, 44),
    ]);
    canvas.drawPath(
      corte,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
        ).createShader(corte.getBounds()),
    );
    for (var i = 0; i < 4; i++) {
      pintarCelula(canvas, Offset(49 + (i % 2) * 3, 39 - i * 6.0), 1.8, 'rojo');
    }
    if (!cerrada) {
      // La sangre rebosa por arriba.
      final gota = Path()
        ..moveTo(56, 14)
        ..quadraticBezierTo(66, 13, 67, 17)
        ..quadraticBezierTo(67, 21, 64, 20)
        ..quadraticBezierTo(62, 16, 56, 15)
        ..close();
      _pintar(
        canvas,
        gota,
        const Color(0xFFDC2626),
        grosor: .5,
        borde: const Color(0xFF7F1D1D),
      );
    }
    // Las plaquetas se pegan en el corte, de abajo arriba.
    for (var i = 0; i < colocadas && i < huecos; i++) {
      // El corte se estrecha hacia abajo: cada pieza llena su anchura.
      final y = 37 - i * (20 / huecos);
      final ancho = 22 - (y - 14) * 18 / 30;
      final destino = Offset(50, y);
      final ultima = i == colocadas - 1;
      final p = ultima
          ? Offset.lerp(
              Offset(50, -6),
              destino,
              Curves.easeOut.transform(llegada),
            )!
          : destino;
      pintarCelula(canvas, p, ancho * .48, 'plaqueta');
    }
    if (cerrada) {
      // La red de fibrina y la costra encima.
      final red = _trazo(.5, const Color(0xFFFDE68A));
      for (var i = 0; i < 7; i++) {
        canvas.drawLine(
          Offset(41 + i * 3.0, 16),
          Offset(47 + i * 1.0, 40),
          red,
        );
        canvas.drawLine(
          Offset(58 - i * 3.0, 16),
          Offset(53 - i * 1.0, 40),
          red,
        );
      }
      final costra = Path()
        ..moveTo(36, 15)
        ..quadraticBezierTo(50, 6, 64, 15)
        ..close();
      _pintar(canvas, costra, const Color(0xFF7C2D12), grosor: .6);
    }
    canvas.drawPath(corte, _trazo(.8, const Color(0xFF9A3412)));
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorCorte old) =>
      old.soloCierre != soloCierre ||
      old.colocadas != colocadas ||
      old.huecos != huecos ||
      old.llegada != llegada;
}

/// El tejido bajo la piel, donde se cazan los microbios: células alrededor y
/// un capilar abajo a la izquierda, por donde sale el glóbulo blanco.
class PintorSangre extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * .05),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    canvas.clipRRect(r);
    // Las células del tejido.
    final lado = w / 7;
    for (var fila = 0; fila * lado * .85 < h + lado; fila++) {
      for (var col = -1; col * lado < w + lado; col++) {
        final c = Offset(
          col * lado + (fila.isOdd ? lado / 2 : 0),
          fila * lado * .85,
        );
        final cel = _blando(c, lado * .46, 6, .12, (fila * 7 + col).toDouble());
        canvas.drawPath(cel, _relleno(const Color(0xFFFFE4E6)));
        canvas.drawPath(cel, _trazo(1.2, const Color(0xFFFBCFE8)));
        canvas.drawCircle(c, lado * .1, _relleno(const Color(0xFFFBCFE8)));
      }
    }
    // Capilar.
    final capilar = Path()
      ..moveTo(-w * .05, h * .62)
      ..quadraticBezierTo(w * .18, h * .78, w * .3, h * 1.05);
    canvas.drawPath(capilar, _trazo(w * .11, const Color(0xFFB91C1C)));
    canvas.drawPath(capilar, _trazo(w * .09, const Color(0xFFFCA5A5)));
    for (final t in const [.15, .45, .75]) {
      final x = -w * .05 + t * w * .35;
      final y = h * .62 + t * t * h * .43 + t * h * .1;
      pintarCelula(canvas, Offset(x, y), w * .028, 'rojo');
    }
    canvas.restore();
    canvas.drawRRect(r, _trazo(2, const Color(0xFFFCA5A5)));
  }

  @override
  bool shouldRepaint(PintorSangre old) => false;
}

// --- La clase ---

/// Un alumno en su mesa durante el contagio: `sano`, `enfermo`, `curado`,
/// `vacunado` o `cero` (por donde llega el virus). [variante] cambia el pelo,
/// la piel y la ropa para que la clase no sea de clones.
class DibujoAlumno extends StatelessWidget {
  const DibujoAlumno({
    required this.estado,
    required this.tamano,
    this.variante = 0,
    super.key,
  });

  final String estado;
  final double tamano;
  final int variante;

  @override
  Widget build(BuildContext context) {
    final id = switch (estado) {
      'enfermo' || 'cero' => 'alumno-enfermo',
      'sano' => 'alumno-sano',
      _ => null,
    };
    final pintor = _PintorAlumno(estado, variante);
    return SizedBox.square(
      dimension: tamano,
      child: id == null || variante != 0
          ? CustomPaint(painter: pintor)
          : IlustracionEstatica.pintada(
              grupo: 'defensas',
              id: id,
              pintor: pintor,
            ),
    );
  }
}

class _PintorAlumno extends CustomPainter {
  _PintorAlumno(this.estado, this.variante);

  final String estado;
  final int variante;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final enfermo = estado == 'enfermo' || estado == 'cero';
    final ropa = _ropas[(variante * 3) % _ropas.length];
    // Cuerpo.
    final cuerpo = Path()
      ..moveTo(24, 76)
      ..quadraticBezierTo(24, 56, 40, 54)
      ..lineTo(60, 54)
      ..quadraticBezierTo(76, 56, 76, 76)
      ..close();
    _pintar(canvas, cuerpo, ropa, grosor: 2.4);
    if (estado == 'vacunado') {
      // Tirita en el brazo.
      canvas.save();
      canvas.translate(29, 64);
      canvas.rotate(-.9);
      _pintar(
        canvas,
        _caja(-7, -3, 7, 3, 3),
        const Color(0xFFFCD9B6),
        grosor: 1.2,
      );
      canvas.drawRect(
        const Rect.fromLTRB(-2.4, -3, 2.4, 3),
        _relleno(const Color(0xCCFFFFFF)),
      );
      canvas.restore();
    }
    _cabezaFrente(
      canvas,
      const Offset(50, 36),
      17,
      variante: variante,
      gesto: enfermo ? 'enfermo' : 'normal',
    );
    if (enfermo) {
      // Sudor y pañuelo.
      final gota = Path()
        ..moveTo(70, 20)
        ..quadraticBezierTo(74, 27, 70, 29)
        ..quadraticBezierTo(66, 27, 70, 20)
        ..close();
      canvas.drawPath(gota, _relleno(const Color(0xFF7DD3FC)));
      canvas.drawPath(gota, _trazo(1, const Color(0xFF0284C7)));
    }
    // Mesa.
    _pintar(
      canvas,
      _caja(4, 70, 96, 79, 2),
      const Color(0xFFD9A066),
      grosor: 2.2,
    );
    _pintar(
      canvas,
      _caja(9, 79, 91, 97, 1.5),
      const Color(0xFFB7794A),
      grosor: 2,
    );
    if (enfermo) {
      _panuelo(canvas, const Offset(78, 70), .22);
    } else {
      canvas.save();
      canvas.translate(62, 73);
      canvas.rotate(-.15);
      _pintar(
        canvas,
        _caja(0, 0, 22, 3.4, 1),
        const Color(0xFFFACC15),
        grosor: 1,
      );
      canvas.restore();
    }
    // Insignias del estado.
    switch (estado) {
      case 'cero':
        pintarVirus(canvas, const Offset(84, 14), 9);
      case 'vacunado':
        final escudo = Path()
          ..moveTo(84, 3)
          ..lineTo(96, 8)
          ..quadraticBezierTo(96, 22, 84, 28)
          ..quadraticBezierTo(72, 22, 72, 8)
          ..close();
        _pintar(canvas, escudo, const Color(0xFF22C55E), grosor: 2);
        canvas.drawPath(
          Path()
            ..moveTo(78.5, 15)
            ..lineTo(82.5, 19)
            ..lineTo(89.5, 11),
          _trazo(2.6, Colors.white),
        );
      case 'curado':
        _pintar(
          canvas,
          _circ(const Offset(85, 14), 10),
          const Color(0xFFE0F2FE),
          grosor: 2,
        );
        canvas.drawPath(
          Path()
            ..moveTo(80, 14)
            ..lineTo(84, 18)
            ..lineTo(91, 10),
          _trazo(2.6, const Color(0xFF0284C7)),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorAlumno old) =>
      old.estado != estado || old.variante != variante;
}

/// La gráfica de enfermos por día.
class PintorGraficaContagio extends CustomPainter {
  PintorGraficaContagio({
    required this.enfermos,
    required this.total,
    required this.hasta,
    required this.colorLinea,
    required this.colorEjes,
    this.meta,
  });

  final List<int> enfermos;
  final int total;

  /// Hasta qué día se ve (los días van apareciendo).
  final double hasta;
  final int? meta;
  final Color colorLinea;
  final Color colorEjes;

  @override
  void paint(Canvas canvas, Size size) {
    final ejes = _trazo(1.6, colorEjes);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      ejes,
    );
    canvas.drawLine(Offset.zero, Offset(0, size.height), ejes);
    if (meta != null) {
      final y = size.height * (1 - meta! / total);
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 4, y),
          _trazo(1.4, const Color(0xFF16A34A)),
        );
      }
    }
    if (enfermos.length < 2) return;
    final p = Path();
    final paso = size.width / (enfermos.length - 1);
    final ultimo = hasta.clamp(0, enfermos.length - 1).toDouble();
    var fin = Offset.zero;
    for (var d = 0; d <= ultimo.floor(); d++) {
      fin = Offset(d * paso, size.height * (1 - enfermos[d] / total));
      d == 0 ? p.moveTo(fin.dx, fin.dy) : p.lineTo(fin.dx, fin.dy);
    }
    final area = Path.from(p)
      ..lineTo(fin.dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(area, _relleno(colorLinea.withValues(alpha: .15)));
    canvas.drawPath(p, _trazo(3, colorLinea));
    canvas.drawCircle(fin, 4, _relleno(colorLinea));
  }

  @override
  bool shouldRepaint(PintorGraficaContagio old) =>
      old.hasta != hasta || old.enfermos != enfermos || old.meta != meta;
}
