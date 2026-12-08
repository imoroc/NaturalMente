import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// El brazo de «Explora el cuerpo» (Medio): una radiografía de perfil con el
// húmero, los huesos del antebrazo, el bíceps delante, el tríceps detrás y
// los tendones que los atan al hueso. El antebrazo gira en el codo; el
// músculo que se encoge se hace más corto y más gordo.
//
// Se dibuja sobre 300 × 400 puntos, como el resto de escenas.

const _fondo = Color(0xFF0B2545);
const _silueta = Color(0xFF1D4E89);
const _hueso = Color(0xFFE6F1FF);
const _tendon = Color(0xFFF8FAFC);
const _musculo = Color(0xFFB45353);
const _musculoTenso = Color(0xFFF43F5E);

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

/// El brazo por dentro. [tenso] es el músculo que acaba de encogerse
/// (`biceps`, `triceps` o vacío) y se pinta más vivo.
class PintorBrazo extends CustomPainter {
  const PintorBrazo({
    required this.codo,
    this.tenso = '',
    this.soloTendones = false,
  });

  final double codo;
  final String tenso;
  final bool soloTendones;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final sx = c.maxWidth / 300;
      final sy = c.maxHeight / 400;
      Widget musculo(String id, _Musculo forma) => Positioned(
        left: (forma.x - forma.medio) * sx,
        top: forma.arriba * sy,
        width: forma.medio * 2 * sx,
        height: (forma.abajo - forma.arriba) * sy,
        child: IlustracionEstatica(
          grupo: 'cuerpo',
          id: id,
          tinte: tenso == id ? const Color(0x33F43F5E) : null,
          respaldo: const SizedBox.expand(),
        ),
      );
      return ColoredBox(
        color: _fondo,
        child: IlustracionEstatica(
          grupo: 'cuerpo',
          id: 'brazo-superior',
          respaldo: CustomPaint(painter: this),
          sobreImagen: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: (codoBrazo.dx - 26) * sx,
                top: (codoBrazo.dy - 15) * sy,
                width: 52 * sx,
                height: 154 * sy,
                child: Transform.rotate(
                  angle: -codo * _giro,
                  alignment: const Alignment(0, -0.805),
                  child: const IlustracionEstatica(
                    grupo: 'cuerpo',
                    id: 'brazo-antebrazo',
                    respaldo: SizedBox.expand(),
                  ),
                ),
              ),
              musculo('triceps', _triceps(codo)),
              musculo('biceps', _biceps(codo)),
              CustomPaint(painter: PintorBrazo(codo: codo, soloTendones: true)),
            ],
          ),
        ),
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    if (!soloTendones) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 300, 400),
        Paint()..color = _fondo,
      );

      final d = _direccion(codo);
      final muneca = codoBrazo + d * _largoAntebrazo;
      final mano = manoBrazo(codo);

      // Silueta: el tronco a la izquierda y el brazo.
      final silueta = Paint()..color = _silueta;
      canvas.drawRRect(
        RRect.fromLTRBR(-40, 40, 62, 420, const Radius.circular(30)),
        silueta,
      );
      final piel = Paint()
        ..color = _silueta
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 66;
      canvas.drawLine(hombroBrazo, codoBrazo, piel);
      canvas.drawLine(codoBrazo, muneca, piel..strokeWidth = 46);
      _mano(canvas, mano, d, silueta, 1.25);

      // Huesos: húmero, cúbito y radio, y los de la mano.
      final hueso = Paint()
        ..color = _hueso
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 13;
      canvas.drawLine(hombroBrazo + const Offset(0, 8), codoBrazo, hueso);
      canvas.drawCircle(hombroBrazo, 13, Paint()..color = _hueso);
      canvas.drawCircle(codoBrazo, 10, Paint()..color = _hueso);
      final delante = _delante(codo);
      final fino = Paint()
        ..color = _hueso
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7;
      for (final lado in [-5.0, 5.0]) {
        canvas.drawLine(
          codoBrazo + delante * lado + d * 6,
          muneca + delante * lado,
          fino,
        );
      }
      _mano(canvas, mano, d, Paint()..color = _hueso.withValues(alpha: .85), 1);

      // Músculos y tendones.
      void musculo(_Musculo m, bool vivo) {
        canvas.drawPath(
          m.forma,
          Paint()..color = vivo ? _musculoTenso : _musculo,
        );
        // Las fibras, a lo largo del músculo.
        final fibra = Paint()
          ..color = Colors.white.withValues(alpha: vivo ? .45 : .25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        for (final f in [-.45, 0.0, .45]) {
          canvas.drawLine(
            Offset(m.x + m.medio * f, m.arriba + 14),
            Offset(m.x + m.medio * f, m.abajo - 14),
            fibra,
          );
        }
      }

      musculo(_triceps(codo), tenso == 'triceps');
      musculo(_biceps(codo), tenso == 'biceps');
    }
    final tendon = Paint()
      ..color = _tendon
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (final (a, b) in _tendones(codo)) {
      canvas.drawLine(a, b, tendon);
    }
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
      old.codo != codo ||
      old.tenso != tenso ||
      old.soloTendones != soloTendones;
}
