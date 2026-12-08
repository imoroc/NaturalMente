import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Las madres, las piezas y las hijas de «La película de la planta» usan WebP.
// El vaso, las raíces y el primer brote se componen en un lienzo de 100 × 100.
//
// - `madre`: la planta madre entera, con la tierra cortada para ver lo que
//   hay debajo (las patatas, el bulbo…).
// - `pieza`: un trozo suelto de la madre, para las cartas.
// - `trozo`, `raices`, `brote` e `hija`: la película del trozo plantado en un
//   vaso transparente, hasta que es una planta igual que su madre.
// - `seca`: un trozo que no crece y se seca en el vaso.

const _suelo = 70.0;
const _cielo = Color(0xFFE0F2FE);
const _cieloBajo = Color(0xFFF0FDF4);
const _tierra = Color(0xFF8B5A2B);
const _tierraOscura = Color(0xFF6B4423);
const _verde = Color(0xFF22A05A);
const _verdeOscuro = Color(0xFF157043);
const _verdeClaro = Color(0xFF84CC16);
const _raiz = Color(0xFFF5F0E1);
const _piel = Color(0xFFC08A4E);
const _carne = Color(0xFFF3E1B5);
const _seco = Color(0xFF8D7B68);

/// Un dibujo de las plantas sin semillas.
class DibujoVivero extends StatelessWidget {
  const DibujoVivero({
    required this.planta,
    required this.fase,
    this.trozo = '',
    this.tamano = 64,
    super.key,
  });

  final String planta;
  final String fase;

  /// El trozo que se dibuja en `pieza`, `trozo`… y `seca`.
  final String trozo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final respaldo = CustomPaint(
      painter: PintorVivero(planta: planta, fase: fase, trozo: trozo),
    );
    if (fase == 'madre' || fase == 'pieza') {
      return SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: 'vivero',
          id: fase == 'madre' ? '$planta-madre' : '$planta-pieza-$trozo',
          respaldo: respaldo,
        ),
      );
    }

    final adulta = fase == 'hija';
    if (!adulta && trozo.isEmpty) {
      return SizedBox.square(dimension: tamano, child: respaldo);
    }
    final id = adulta ? '$planta-hija' : '$planta-pieza-$trozo';
    return SizedBox.square(
      dimension: tamano,
      child: Image.asset(
        'assets/ilustraciones/vivero/$id.webp',
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        color: fase == 'seca' ? const Color(0x88766344) : null,
        colorBlendMode: BlendMode.srcATop,
        excludeFromSemantics: true,
        frameBuilder: (context, imagen, frame, _) {
          if (frame == null) return respaldo;
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: PintorVivero(
                  planta: planta, fase: fase, trozo: trozo, soloVaso: true,
                ),
              ),
              Align(
                alignment: Alignment(0, adulta ? -.86 : .21),
                child: FractionallySizedBox(
                  widthFactor: adulta ? .67 : .36,
                  heightFactor: adulta ? .56 : .33,
                  child: imagen,
                ),
              ),
            ],
          );
        },
        errorBuilder: (context, error, stackTrace) => respaldo,
      ),
    );
  }
}

class PintorVivero extends CustomPainter {
  const PintorVivero({
    required this.planta,
    required this.fase,
    this.trozo = '',
    this.soloVaso = false,
  });

  final String planta;
  final String fase;
  final String trozo;
  final bool soloVaso;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    _cieloDeFondo(canvas);
    switch (fase) {
      case 'madre':
        _tierraCortada(canvas);
        _madre(canvas, planta);
      case 'pieza':
        _pieza(canvas, planta, trozo, const Offset(50, 50), 1.6);
      case 'seca':
        _vaso(
          canvas,
          encima: soloVaso ? null : () => _pieza(
            canvas,
            planta,
            trozo,
            const Offset(50, 58),
            1.1,
            seca: true,
          ),
        );
        _olor(canvas);
      default:
        final paso = const ['trozo', 'raices', 'brote', 'hija'].indexOf(fase);
        _vaso(
          canvas,
          dentro: () {
            if (paso >= 1) {
              _raices(canvas, paso >= 3 ? 1 : (paso == 1 ? .5 : .8));
            }
          },
          encima: () {
            if (paso == 2) _brotecillo(canvas);
            if (paso < 3 && !soloVaso) {
              _pieza(canvas, planta, trozo, const Offset(50, 58), 1.1);
            }
          },
        );
        if (paso >= 3 && !soloVaso) {
          canvas.save();
          canvas.translate(50, 58);
          canvas.scale(.85);
          _adulta(canvas, planta);
          canvas.restore();
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorVivero old) =>
      old.planta != planta ||
      old.fase != fase ||
      old.trozo != trozo ||
      old.soloVaso != soloVaso;
}

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round;

void _cieloDeFondo(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_cielo, _cieloBajo],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
  );
}

/// La tierra cortada, para ver lo que crece debajo.
void _tierraCortada(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, _suelo, 100, 100 - _suelo),
    _relleno(_tierra),
  );
  final grano = _relleno(_tierraOscura);
  for (final p in const [
    Offset(8, 78),
    Offset(26, 94),
    Offset(74, 92),
    Offset(92, 80),
    Offset(16, 88),
  ]) {
    canvas.drawCircle(p, 1.3, grano);
  }
  canvas.drawLine(
    const Offset(0, _suelo),
    const Offset(100, _suelo),
    _trazo(const Color(0xFF65A30D), 2),
  );
}

/// Un vaso transparente con tierra: se ve crecer las raíces. [dentro] pinta
/// lo que hay enterrado, recortado por el vaso; [encima], lo que se ve sobre
/// la tierra (el trozo plantado).
void _vaso(Canvas canvas, {VoidCallback? dentro, VoidCallback? encima}) {
  final vaso = Path()
    ..moveTo(22, 46)
    ..lineTo(78, 46)
    ..lineTo(72, 98)
    ..lineTo(28, 98)
    ..close();
  final tierra = Path()
    ..moveTo(23.2, 58)
    ..lineTo(76.8, 58)
    ..lineTo(72, 98)
    ..lineTo(28, 98)
    ..close();
  canvas.drawPath(tierra, _relleno(_tierra));
  for (final p in const [Offset(34, 72), Offset(64, 80), Offset(44, 92)]) {
    canvas.drawCircle(p, 1.3, _relleno(_tierraOscura));
  }
  canvas.save();
  canvas.clipPath(vaso);
  dentro?.call();
  canvas.restore();
  encima?.call();
  canvas.drawPath(vaso, _relleno(const Color(0x22BFDBFE)));
  canvas.drawPath(vaso, _trazo(const Color(0xFF93C5FD), 1.6));
  canvas.drawLine(
    const Offset(27, 52),
    const Offset(31, 92),
    _trazo(const Color(0x88FFFFFF), 1.8),
  );
}

void _raices(Canvas canvas, double largo) {
  final raiz = _trazo(_raiz, 1.6);
  for (final (dx, giro) in const [(-6.0, -1.0), (0.0, 0.0), (6.0, 1.0)]) {
    final fin = Offset(50 + dx * 2 + giro * 6, 62 + 32 * largo);
    final camino = Path()
      ..moveTo(50 + dx * .5, 62)
      ..quadraticBezierTo(50 + dx, 62 + 16 * largo, fin.dx, fin.dy);
    canvas.drawPath(camino, raiz);
    canvas.drawLine(
      Offset(50 + dx * .8, 70 + 8 * largo),
      Offset(50 + dx * 1.5 + giro * 6, 74 + 9 * largo),
      _trazo(_raiz, .7),
    );
  }
}

void _brotecillo(Canvas canvas) {
  canvas.drawLine(
    const Offset(50, 56),
    const Offset(50, 30),
    _trazo(_verdeClaro, 2.6),
  );
  _hoja(canvas, const Offset(50, 32), -.5, 13, _verdeClaro);
  _hoja(canvas, const Offset(50, 32), math.pi + .5, 13, _verdeClaro);
}

/// Unas rayitas de olor sobre un trozo que se pudre.
void _olor(Canvas canvas) {
  final trazo = _trazo(const Color(0xFF9CA3AF), 1.2);
  for (final x in const [40.0, 50.0, 60.0]) {
    final onda = Path()
      ..moveTo(x, 36)
      ..quadraticBezierTo(x + 3, 31, x, 27)
      ..quadraticBezierTo(x - 3, 23, x, 19);
    canvas.drawPath(onda, trazo);
  }
}

void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color, {
  double ancho = .42,
}) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final hoja = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(largo * .5, -largo * ancho, largo, 0)
    ..quadraticBezierTo(largo * .5, largo * ancho, 0, 0);
  canvas.drawPath(hoja, _relleno(color));
  canvas.drawLine(
    Offset.zero,
    Offset(largo * .85, 0),
    _trazo(Color.lerp(color, Colors.black, .25)!, .6),
  );
  canvas.restore();
}

// --- La madre entera ---

void _madre(Canvas canvas, String planta) {
  switch (planta) {
    case 'patata':
      // Las patatas cuelgan de tallos bajo tierra.
      final estolon = _trazo(const Color(0xFFE7D7B8), 1.2);
      for (final (fin, r) in const [
        (Offset(28, 84), 6.5),
        (Offset(70, 88), 7.5),
        (Offset(50, 93), 5.5),
      ]) {
        final camino = Path()
          ..moveTo(50, 72)
          ..quadraticBezierTo((50 + fin.dx) / 2, fin.dy - 10, fin.dx, fin.dy);
        canvas.drawPath(camino, estolon);
        _patata(canvas, fin, r, ojos: true);
      }
      _raicillas(canvas, const Offset(50, 72));
    case 'fresa':
      // El estolón corre por el suelo y forma una hija al final.
      final estolon = Path()
        ..moveTo(42, 69)
        ..quadraticBezierTo(62, 64, 84, 69);
      canvas.drawPath(estolon, _trazo(const Color(0xFFB45309), 1.4));
      _plantita(canvas, const Offset(85, 69));
      _raicillas(canvas, const Offset(40, 71));
    case 'tulipan':
      _bulbo(canvas, const Offset(50, 84), 1);
    case 'geranio':
      _raicillas(canvas, const Offset(50, 71));
  }
  canvas.save();
  canvas.translate(planta == 'fresa' ? 40 : 50, _suelo);
  _adulta(canvas, planta);
  canvas.restore();
}

void _raicillas(Canvas canvas, Offset c) {
  final raiz = _trazo(_raiz, 1);
  for (final dx in const [-6.0, -2.0, 3.0, 7.0]) {
    canvas.drawLine(c, c.translate(dx, 9 + dx.abs() * .4), raiz);
  }
}

/// La planta adulta con la base en (0, 0), unas 55 unidades de alto.
void _adulta(Canvas canvas, String planta) {
  switch (planta) {
    case 'patata':
      canvas.drawLine(
        Offset.zero,
        const Offset(0, -26),
        _trazo(_verdeOscuro, 2.4),
      );
      for (final (p, a) in const [
        (Offset(0, -8), -2.6),
        (Offset(0, -12), -.5),
        (Offset(0, -18), -2.4),
        (Offset(0, -22), -.7),
        (Offset(0, -26), -1.57),
      ]) {
        _hojaCompuesta(canvas, p, a, 18);
      }
      for (final p in const [Offset(-6, -36), Offset(3, -38), Offset(8, -33)]) {
        _florecita(canvas, p, Colors.white, 2.6);
      }
    case 'fresa':
      for (final a in const [-2.5, -1.9, -1.2, -.6]) {
        _trebol(canvas, Offset.zero, a, 20);
      }
      for (final p in const [Offset(-16, -6), Offset(14, -4)]) {
        canvas.drawLine(p.translate(0, -8), p, _trazo(_verdeOscuro, .8));
        _fresa(canvas, p.translate(0, 3), 1);
      }
      _florecita(canvas, const Offset(4, -24), Colors.white, 3.4);
    case 'tulipan':
      _hoja(canvas, Offset.zero, -1.9, 30, _verde, ancho: .22);
      _hoja(canvas, Offset.zero, -1.25, 28, _verde, ancho: .22);
      canvas.drawLine(
        Offset.zero,
        const Offset(0, -42),
        _trazo(_verdeOscuro, 2),
      );
      _tulipa(canvas, const Offset(0, -46), 1);
    case 'geranio':
      final tallo = _trazo(const Color(0xFF65A30D), 2.2);
      for (final fin in const [
        Offset(-14, -34),
        Offset(0, -44),
        Offset(14, -32),
      ]) {
        canvas.drawLine(Offset.zero, fin, tallo);
        // Los nudos, de donde salen hojas y raíces.
        for (final t in const [.35, .7]) {
          canvas.drawCircle(fin * t, 1.4, _relleno(_verdeOscuro));
        }
        _ramillete(canvas, fin.translate(0, -5), 1);
      }
      for (final p in const [
        Offset(-10, -12),
        Offset(10, -14),
        Offset(-6, -24),
        Offset(7, -26),
      ]) {
        _hojaRedonda(canvas, p, 6);
      }
  }
}

// --- Piezas sueltas ---

void _pieza(
  Canvas canvas,
  String planta,
  String trozo,
  Offset c,
  double escala, {
  bool seca = false,
}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  if (seca) {
    // Un trozo que se seca o se pudre: sin color y caído.
    canvas.saveLayer(
      const Rect.fromLTWH(-40, -40, 80, 80),
      Paint()..colorFilter = const ColorFilter.mode(_seco, BlendMode.modulate),
    );
    canvas.rotate(.35);
  }
  switch ('$planta/$trozo') {
    case 'patata/trozo-ojo':
      _trozoPatata(canvas, ojo: true);
    case 'patata/trozo-liso':
      _trozoPatata(canvas, ojo: false);
    case 'patata/hoja':
      _hojaCompuesta(canvas, const Offset(0, 14), -1.57, 28);
    case 'fresa/estolon':
      final estolon = Path()
        ..moveTo(-20, 4)
        ..quadraticBezierTo(-4, -2, 8, 4);
      canvas.drawPath(estolon, _trazo(const Color(0xFFB45309), 1.6));
      _plantita(canvas, const Offset(10, 4));
      _raicillas(canvas, const Offset(10, 5));
    case 'fresa/fresa':
      _fresa(canvas, Offset.zero, 2.6);
    case 'fresa/flor' || 'geranio/flor':
      canvas.drawLine(
        const Offset(0, 18),
        const Offset(0, -2),
        _trazo(_verdeOscuro, 1.4),
      );
      if (planta == 'fresa') {
        _florecita(canvas, const Offset(0, -6), Colors.white, 9);
      } else {
        _ramillete(canvas, const Offset(0, -8), 2.2);
      }
    case 'tulipan/bulbo':
      _bulbo(canvas, Offset.zero, 2);
    case 'tulipan/petalo':
      final petalo = Path()
        ..moveTo(0, 16)
        ..quadraticBezierTo(-12, 0, -6, -14)
        ..quadraticBezierTo(0, -18, 6, -14)
        ..quadraticBezierTo(12, 0, 0, 16);
      canvas.drawPath(petalo, _relleno(const Color(0xFFDC2626)));
      canvas.drawPath(petalo, _trazo(const Color(0xFF991B1B), .8));
    case 'tulipan/hoja':
      _hoja(canvas, const Offset(-4, 18), -1.45, 36, _verde, ancho: .22);
    case 'geranio/esqueje':
      canvas.drawLine(
        const Offset(0, 20),
        const Offset(0, -12),
        _trazo(const Color(0xFF65A30D), 2.6),
      );
      for (final y in const [12.0, 2.0, -8.0]) {
        canvas.drawCircle(Offset(0, y), 1.8, _relleno(_verdeOscuro));
      }
      _hojaRedonda(canvas, const Offset(-7, -12), 7);
      _hojaRedonda(canvas, const Offset(7, -16), 7);
    case 'geranio/hoja':
      canvas.drawLine(
        const Offset(0, 18),
        const Offset(0, 2),
        _trazo(const Color(0xFF65A30D), 1.4),
      );
      _hojaRedonda(canvas, const Offset(0, -6), 12);
  }
  if (seca) canvas.restore();
  canvas.restore();
}

void _trozoPatata(Canvas canvas, {required bool ojo}) {
  final trozo = Path()
    ..moveTo(-16, 6)
    ..cubicTo(-18, -8, -4, -14, 8, -10)
    ..cubicTo(18, -6, 18, 8, 6, 12)
    ..cubicTo(-4, 15, -14, 13, -16, 6)
    ..close();
  canvas.drawPath(trozo, _relleno(_piel));
  // La cara cortada, más clara.
  final corte = Path()
    ..moveTo(-12, 6)
    ..cubicTo(-12, -2, 0, -4, 10, 2)
    ..cubicTo(6, 10, -6, 11, -12, 6);
  canvas.drawPath(corte, _relleno(_carne));
  canvas.drawPath(trozo, _trazo(const Color(0xFF7C5A2E), 1));
  if (ojo) {
    const c = Offset(2, -8);
    canvas.drawCircle(c, 2.4, _relleno(const Color(0xFF7C5A2E)));
    // El brote que asoma del ojo.
    final brote = Path()
      ..moveTo(c.dx, c.dy)
      ..quadraticBezierTo(c.dx + 2, c.dy - 6, c.dx + 6, c.dy - 8);
    canvas.drawPath(brote, _trazo(const Color(0xFFA855F7), 2));
    canvas.drawCircle(c.translate(6, -8), 1.6, _relleno(_verdeClaro));
  }
}

void _patata(Canvas canvas, Offset c, double r, {bool ojos = false}) {
  canvas.drawOval(
    Rect.fromCenter(center: c, width: r * 2.2, height: r * 1.6),
    _relleno(_piel),
  );
  canvas.drawOval(
    Rect.fromCenter(center: c, width: r * 2.2, height: r * 1.6),
    _trazo(const Color(0xFF7C5A2E), .8),
  );
  if (!ojos) return;
  for (final d in [Offset(-r * .5, -r * .2), Offset(r * .45, r * .25)]) {
    canvas.drawCircle(c + d, r * .14, _relleno(const Color(0xFF7C5A2E)));
  }
}

void _hojaCompuesta(Canvas canvas, Offset base, double angulo, double largo) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  canvas.drawLine(Offset.zero, Offset(largo, 0), _trazo(_verdeOscuro, 1));
  for (final t in const [.35, .65]) {
    _hoja(canvas, Offset(largo * t, 0), -.9, largo * .35, _verde);
    _hoja(canvas, Offset(largo * t, 0), .9, largo * .35, _verde);
  }
  _hoja(canvas, Offset(largo * .9, 0), 0, largo * .38, _verde);
  canvas.restore();
}

void _trebol(Canvas canvas, Offset base, double angulo, double largo) {
  final fin = base + Offset(math.cos(angulo), math.sin(angulo)) * largo;
  canvas.drawLine(base, fin, _trazo(_verdeOscuro, 1.2));
  for (final giro in const [-.8, 0.0, .8]) {
    _hoja(canvas, fin, angulo + giro, largo * .45, _verde, ancho: .5);
  }
}

void _plantita(Canvas canvas, Offset base) {
  for (final a in const [-2.2, -1.57, -.9]) {
    _hoja(canvas, base, a, 8, _verdeClaro, ancho: .5);
  }
}

void _fresa(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final fruto = Path()
    ..moveTo(-4, -2)
    ..quadraticBezierTo(0, -4, 4, -2)
    ..quadraticBezierTo(4, 3, 0, 6)
    ..quadraticBezierTo(-4, 3, -4, -2);
  canvas.drawPath(fruto, _relleno(const Color(0xFFDC2626)));
  for (final p in const [
    Offset(-2, 0),
    Offset(1.5, -.5),
    Offset(0, 2.5),
    Offset(-1.5, 3),
    Offset(2, 2),
  ]) {
    canvas.drawCircle(p, .45, _relleno(const Color(0xFFFDE047)));
  }
  for (final a in const [-2.6, -1.57, -.5]) {
    _hoja(canvas, const Offset(0, -2.5), a, 3.4, _verdeOscuro);
  }
  canvas.restore();
}

void _florecita(Canvas canvas, Offset c, Color color, double r) {
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5 - math.pi / 2;
    canvas.drawCircle(
      c + Offset(math.cos(a), math.sin(a)) * r * .6,
      r * .5,
      _relleno(color),
    );
  }
  canvas.drawCircle(c, r * .38, _relleno(const Color(0xFFFACC15)));
}

void _tulipa(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final copa = Path()
    ..moveTo(-7, -8)
    ..lineTo(-3.5, -3)
    ..lineTo(0, -9)
    ..lineTo(3.5, -3)
    ..lineTo(7, -8)
    ..quadraticBezierTo(8, 6, 0, 6)
    ..quadraticBezierTo(-8, 6, -7, -8);
  canvas.drawPath(copa, _relleno(const Color(0xFFDC2626)));
  canvas.drawPath(copa, _trazo(const Color(0xFF991B1B), .8));
  canvas.restore();
}

void _bulbo(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  _raicillas(canvas, const Offset(0, 7));
  final bulbo = Path()
    ..moveTo(0, -12)
    ..quadraticBezierTo(2, -6, 8, -2)
    ..quadraticBezierTo(12, 6, 0, 8)
    ..quadraticBezierTo(-12, 6, -8, -2)
    ..quadraticBezierTo(-2, -6, 0, -12);
  canvas.drawPath(bulbo, _relleno(const Color(0xFFD6A46C)));
  // Las capas, como en una cebolla.
  final capa = _trazo(const Color(0xFF9A6B3A), .8);
  canvas.drawArc(const Rect.fromLTWH(-6, -6, 12, 14), 3.6, 2.2, false, capa);
  canvas.drawArc(const Rect.fromLTWH(-3, -8, 6, 16), 3.8, 1.8, false, capa);
  canvas.drawPath(bulbo, _trazo(const Color(0xFF7C5A2E), 1));
  canvas.restore();
}

void _ramillete(Canvas canvas, Offset c, double escala) {
  for (final d in const [
    Offset(0, 0),
    Offset(-3, -2),
    Offset(3, -2),
    Offset(-2, 2.5),
    Offset(2.5, 2),
    Offset(0, -4),
  ]) {
    canvas.drawCircle(
      c + d * escala,
      2.2 * escala,
      _relleno(const Color(0xFFE11D48)),
    );
  }
  for (final d in const [Offset(-1, -1), Offset(1.5, 1)]) {
    canvas.drawCircle(
      c + d * escala,
      .8 * escala,
      _relleno(const Color(0xFFFDA4AF)),
    );
  }
}

void _hojaRedonda(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(c, r, _relleno(_verde));
  canvas.drawCircle(
    c,
    r * .6,
    _trazo(const Color(0xFF7C5A2E).withValues(alpha: .5), r * .15),
  );
  canvas.drawCircle(c, r, _trazo(_verdeOscuro, .7));
}
