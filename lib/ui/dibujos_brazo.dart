import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// El brazo de «Explora el cuerpo» (Medio): una radiografía de perfil con el
// húmero, los huesos del antebrazo, el bíceps delante, el tríceps detrás y
// los tendones que los atan al hueso. El antebrazo gira en el codo; el
// músculo que se encoge se hace más corto y más gordo.
//
// Se dibuja sobre 300 × 400 puntos, como el resto de escenas.

const _fondo = Color(0xFF0B2545);
const _silueta = Color(0xFF22558F);
const _hueso = Color(0xFFF4F8FF);
const _tendon = Color(0xFFF8FAFC);
const _rojoMusculo = Color(0xFFC2453F);

/// El hombro (cabeza del húmero) y el codo.
const hombroBrazo = Offset(100, 78);
const codoBrazo = Offset(100, 228);
const _largoAntebrazo = 120.0;

/// Cuánto gira el antebrazo con el codo doblado del todo (unos 130°).
const _giro = 2.27;

/// Dirección del antebrazo: hacia abajo con el brazo estirado y hacia arriba
/// y adelante con el brazo doblado.
Offset _direccion(double codo) {
  final angulo = math.pi / 2 - codo * _giro;
  return Offset(math.cos(angulo), math.sin(angulo));
}

/// Hacia delante del antebrazo (el lado del bíceps).
Offset _delante(double codo) {
  final d = _direccion(codo);
  return Offset(-d.dy, d.dx) * -1;
}

/// Cuánto se dobla el codo si el dedo está en [punto] (de 0 a 1).
double codoHacia(Offset punto) {
  final v = punto - codoBrazo;
  if (v.distance < 8) return 0;
  final angulo = math.atan2(v.dy, v.dx);
  return ((math.pi / 2 - angulo) / _giro).clamp(0.0, 1.0);
}

/// Dónde está la mano.
Offset manoBrazo(double codo) =>
    codoBrazo + _direccion(codo) * (_largoAntebrazo + 24);

class _Musculo {
  const _Musculo(this.x, this.arriba, this.abajo, this.medio);

  final double x;
  final double arriba;
  final double abajo;

  /// Medio ancho en lo más gordo.
  final double medio;

  Offset get centro => Offset(x, (arriba + abajo) / 2);

  Path get forma {
    final k = medio * 4 / 3;
    final alto = abajo - arriba;
    return Path()
      ..moveTo(x, arriba)
      ..cubicTo(x + k, arriba + alto * .2, x + k, abajo - alto * .2, x, abajo)
      ..cubicTo(x - k, abajo - alto * .2, x - k, arriba + alto * .2, x, arriba)
      ..close();
  }
}

/// El bíceps se acorta y engorda al doblar el codo.
_Musculo _biceps(double codo) =>
    _Musculo(126 + 4 * codo, 96, 202 - 18 * codo, 8 + 7 * codo);

/// El tríceps se acorta y engorda al estirarlo.
_Musculo _triceps(double codo) =>
    _Musculo(80, 92, 202 - 12 * (1 - codo), 8 + 6 * (1 - codo));

/// Los tendones: del bíceps al hombro y al antebrazo, y del tríceps al
/// hombro y a la punta del codo.
List<(Offset, Offset)> _tendones(double codo) {
  final b = _biceps(codo);
  final t = _triceps(codo);
  final d = _direccion(codo);
  final delante = _delante(codo);
  return [
    (const Offset(112, 82), Offset(b.x, b.arriba)),
    (Offset(b.x, b.abajo), codoBrazo + d * 26 + delante * 7),
    (const Offset(88, 80), Offset(t.x, t.arriba)),
    (Offset(t.x, t.abajo), codoBrazo - delante * 10 - d * 2),
  ];
}

Path _tramo(Offset a, Offset b, double grosor) {
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance * (grosor / 2);
  return Path()
    ..moveTo(a.dx + n.dx, a.dy + n.dy)
    ..lineTo(b.dx + n.dx, b.dy + n.dy)
    ..lineTo(b.dx - n.dx, b.dy - n.dy)
    ..lineTo(a.dx - n.dx, a.dy - n.dy)
    ..close();
}

/// Forma de cada parte que se busca en el brazo, con el codo como esté.
Path? formaParteBrazo(String parte, double codo) {
  switch (parte) {
    case 'biceps':
      return _biceps(codo).forma;
    case 'triceps':
      return _triceps(codo).forma;
    case 'tendon':
      final forma = Path();
      for (final (a, b) in _tendones(codo)) {
        forma.addPath(_tramo(a, b, 14), Offset.zero);
      }
      return forma;
  }
  return null;
}

/// Dónde se rotula cada parte encontrada.
Offset? centroParteBrazo(String parte, double codo) => switch (parte) {
  'biceps' => _biceps(codo).centro,
  'triceps' => _triceps(codo).centro,
  'tendon' => () {
    final (a, b) = _tendones(codo)[1];
    return (a + b) / 2;
  }(),
  _ => null,
};

/// Dónde se pone el rótulo de cada parte encontrada: el del bíceps a la
/// derecha y el del tríceps a la izquierda, para que no se tapen.
Offset? rotuloParteBrazo(String parte, double codo) {
  final centro = centroParteBrazo(parte, codo);
  if (centro == null) return null;
  return switch (parte) {
    'biceps' => centro + const Offset(58, -18),
    'triceps' => Offset(58, centro.dy - 62),
    _ => centro + const Offset(52, 6),
  };
}

/// La placa y las costillas permanecen en el mismo sitio al doblar el codo.
class PintorFondoBrazo extends CustomPainter {
  const PintorFondoBrazo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    const lienzo = Rect.fromLTWH(0, 0, 300, 400);
    canvas.clipRect(lienzo);
    canvas.drawRect(
      lienzo,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.2, -.2),
          radius: .95,
          colors: [Color(0xFF15406E), _fondo, Color(0xFF061A33)],
        ).createShader(lienzo),
    );

    // El tronco a la izquierda, con las costillas en suave.
    final carne = Paint()..color = _silueta;
    canvas.drawRRect(
      RRect.fromLTRBR(-40, 40, 62, 420, const Radius.circular(30)),
      carne,
    );
    final costilla = _linea(_hueso.withValues(alpha: .35), 4);
    for (var y = 110.0; y < 330; y += 24) {
      canvas.drawPath(
        Path()
          ..moveTo(-10, y)
          ..quadraticBezierTo(40, y - 6, 54, y + 14),
        costilla,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorFondoBrazo oldDelegate) => false;
}

/// El brazo por dentro, de perfil. Los dos músculos tienen el mismo color:
/// el que se encoge solo se distingue porque cambia de forma, así que hay
/// que mirarlo para saber cuál es.
class PintorBrazo extends CustomPainter {
  const PintorBrazo({required this.codo, this.conFondo = true});

  final double codo;
  final bool conFondo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    const lienzo = Rect.fromLTWH(0, 0, 300, 400);
    canvas.clipRect(lienzo);
    if (conFondo) const PintorFondoBrazo().paint(canvas, lienzo.size);

    final d = _direccion(codo);
    final delante = _delante(codo);
    final muneca = codoBrazo + d * _largoAntebrazo;
    final mano = manoBrazo(codo);
    final carne = Paint()..color = _silueta;
    // La piel del brazo.
    final piel = _capsula(hombroBrazo, codoBrazo, 70);
    final antebrazo = _capsula(codoBrazo, muneca, 46);
    for (final forma in [piel, antebrazo]) {
      canvas.drawPath(forma, carne);
    }
    _mano(canvas, mano, d, carne, 1.25);
    final borde = _linea(const Color(0x664A86C5), 2);
    canvas.drawPath(piel, borde);
    canvas.drawPath(antebrazo, borde);

    // Clavícula y omóplato, en el hombro.
    _hueso2(
      canvas,
      Path()
        ..moveTo(8, 62)
        ..quadraticBezierTo(50, 56, 92, 66)
        ..lineTo(92, 72)
        ..quadraticBezierTo(50, 64, 8, 70)
        ..close(),
    );
    _hueso2(
      canvas,
      Path()
        ..moveTo(84, 62)
        ..lineTo(66, 150)
        ..lineTo(56, 70)
        ..close(),
      alfa: .4,
    );
    // Húmero, con su cabeza redonda en el hombro.
    _hueso2(
      canvas,
      _unir([
        _circ(hombroBrazo, 13),
        _capsula(hombroBrazo + const Offset(0, 8), codoBrazo, 13),
        _circ(codoBrazo, 10.5),
      ]),
    );
    // Cúbito (con la punta del codo detrás) y radio.
    _hueso2(
      canvas,
      _unir([
        _circ(codoBrazo - delante * 9, 6.5),
        _capsula(codoBrazo - delante * 5 + d * 4, muneca - delante * 5, 7),
      ]),
    );
    _hueso2(
      canvas,
      _capsula(codoBrazo + delante * 5 + d * 8, muneca + delante * 5, 7),
    );
    _huesosMano(canvas, mano, d);

    // Músculos y tendones.
    _musculo(canvas, _triceps(codo));
    _musculo(canvas, _biceps(codo));
    for (final (a, b) in _tendones(codo)) {
      canvas.drawLine(a, b, _linea(const Color(0xFF94A3B8), 6));
      canvas.drawLine(a, b, _linea(_tendon, 4));
    }
    canvas.restore();
  }

  void _musculo(Canvas canvas, _Musculo m) {
    final forma = m.forma;
    final r = forma.getBounds();
    canvas.drawPath(
      forma,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE0736B), _rojoMusculo, Color(0xFF8E3434)],
          stops: [0, .5, 1],
        ).createShader(r),
    );
    // Las fibras, a lo largo del músculo.
    canvas.save();
    canvas.clipPath(forma);
    final fibra = _linea(Colors.white.withValues(alpha: .28), 1.1);
    for (final f in [-.7, -.35, 0.0, .35, .7]) {
      canvas.drawPath(
        Path()
          ..moveTo(m.x, m.arriba)
          ..quadraticBezierTo(
            m.x + m.medio * f * 2.2,
            (m.arriba + m.abajo) / 2,
            m.x,
            m.abajo,
          ),
        fibra,
      );
    }
    canvas.restore();
    canvas.drawPath(forma, _linea(const Color(0xFF6B2424), 1.4));
  }

  void _huesosMano(Canvas canvas, Offset centro, Offset d) {
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(math.atan2(d.dy, d.dx) - math.pi / 2);
    _hueso2(canvas, _caja(-10, -22, 10, -12, 4));
    final dedo = _linea(_hueso, 3);
    for (final x in [-7.5, -2.5, 2.5, 7.5]) {
      canvas.drawLine(Offset(x, -10), Offset(x * 1.1, 18), dedo);
    }
    // El pulgar, hacia delante.
    canvas.drawLine(const Offset(10, -12), const Offset(19, 2), dedo);
    canvas.restore();
  }

  void _mano(Canvas canvas, Offset centro, Offset d, Paint paint, double k) {
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(math.atan2(d.dy, d.dx) - math.pi / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 26 * k, height: 40 * k),
        Radius.circular(12 * k),
      ),
      paint,
    );
    // El pulgar, hacia delante.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(15 * k, -6 * k),
        width: 9 * k,
        height: 18 * k,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorBrazo old) =>
      old.codo != codo || old.conFondo != conFondo;
}

Paint _linea(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = ancho;

Path _circ(Offset c, double r) =>
    Path()..addOval(Rect.fromCircle(center: c, radius: r));

Path _caja(double l, double t, double r, double b, double radio) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radio)));

Path _unir(List<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

Path _capsula(Offset a, Offset b, double grosor) =>
    _unir([_tramo(a, b, grosor), _circ(a, grosor / 2), _circ(b, grosor / 2)]);

/// Un hueso con volumen y un brillo suave, como en una radiografía.
void _hueso2(Canvas canvas, Path forma, {double alfa = 1}) {
  final r = forma.getBounds();
  canvas.drawPath(
    forma,
    Paint()
      ..color = Color.fromRGBO(147, 197, 253, .35 * alfa)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  canvas.drawPath(
    forma,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _hueso.withValues(alpha: alfa),
          const Color(0xFFC9DCF2).withValues(alpha: alfa),
        ],
      ).createShader(r),
  );
  canvas.drawPath(
    forma,
    _linea(const Color(0xFF8DB2DA).withValues(alpha: alfa), 1),
  );
}
