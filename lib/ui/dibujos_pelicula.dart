import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/modelo/pelicula.dart';
import 'package:naturalmente/ui/dibujos_vivero.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «La película de la planta». Cada fotograma es una planta en un
// momento de su vida. Todo se pinta sobre un lienzo de 100 × 100: el cielo
// arriba y la tierra a partir de y = 72.

const _suelo = 72.0;

const _cielo = Color(0xFFE0F2FE);
const _cieloBajo = Color(0xFFF0FDF4);
const _tierra = Color(0xFF8B5A2B);
const _tierraOscura = Color(0xFF6B4423);
const _verde = Color(0xFF22A05A);
const _verdeOscuro = Color(0xFF157043);
const _raiz = Color(0xFFF5F0E1);

/// Un fotograma: la planta [planta] en el momento [fase].
class DibujoPelicula extends StatelessWidget {
  const DibujoPelicula({
    required this.planta,
    required this.fase,
    this.tamano = 64,
    super.key,
  });

  final String planta;
  final String fase;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'pelicula',
      id: '$planta-$fase',
      respaldo: CustomPaint(
        painter: PintorPelicula(planta: planta, fase: fase),
      ),
    ),
  );
}

class PintorPelicula extends CustomPainter {
  const PintorPelicula({required this.planta, required this.fase});

  final String planta;
  final String fase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    _fondo(canvas);
    switch (fase) {
      case 'semilla':
        _semilla(canvas, planta, const Offset(50, 84), 2.2);
      case 'germina':
        _germina(canvas, planta);
      case 'brote':
        _brote(canvas, planta);
      case 'planta':
        _planta(canvas, planta, 'planta');
      case 'flor':
        _planta(canvas, planta, 'flor');
      case 'fruto':
        _planta(canvas, planta, 'fruto');
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPelicula old) =>
      old.planta != planta || old.fase != fase;
}

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round;

void _fondo(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_cielo, _cieloBajo],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
  );
  canvas.drawRect(const Rect.fromLTWH(0, _suelo, 100, 28), _relleno(_tierra));
  final grano = _relleno(_tierraOscura);
  for (final p in const [
    Offset(12, 80),
    Offset(30, 92),
    Offset(70, 86),
    Offset(88, 95),
    Offset(20, 97),
    Offset(80, 77),
  ]) {
    canvas.drawCircle(p, 1.4, grano);
  }
  canvas.drawLine(
    const Offset(0, _suelo),
    const Offset(100, _suelo),
    _trazo(const Color(0xFF65A30D), 2),
  );
}

// --- Semillas ---

void _semilla(Canvas canvas, String planta, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  switch (planta) {
    case 'judia':
      final judia = Path()
        ..moveTo(-6, 0)
        ..cubicTo(-6, -5, 0, -5, 1, -2)
        ..cubicTo(2, -5, 7, -4, 6, 0)
        ..cubicTo(6, 4, -6, 5, -6, 0);
      canvas.drawPath(judia, _relleno(const Color(0xFFF5EBDD)));
      canvas.drawPath(judia, _trazo(const Color(0xFFB89B72), .8));
    case 'girasol':
      final pipa = Path()
        ..moveTo(0, -6)
        ..quadraticBezierTo(4, -1, 0, 6)
        ..quadraticBezierTo(-4, -1, 0, -6);
      canvas.drawPath(pipa, _relleno(const Color(0xFF1F2937)));
      canvas.drawLine(
        const Offset(0, -5),
        const Offset(0, 5),
        _trazo(const Color(0xFFE5E7EB), .9),
      );
    case 'tomatera':
      canvas.drawOval(
        const Rect.fromLTWH(-3.5, -2.5, 7, 5),
        _relleno(const Color(0xFFFDE68A)),
      );
  }
  canvas.restore();
}

void _germina(Canvas canvas, String planta) {
  final raiz = Path()
    ..moveTo(50, 86)
    ..cubicTo(48, 90, 52, 94, 49, 99);
  canvas.drawPath(raiz, _trazo(_raiz, 2));
  canvas.drawLine(
    const Offset(49.5, 93),
    const Offset(45, 96),
    _trazo(_raiz, 1),
  );
  canvas.drawLine(
    const Offset(50.5, 95),
    const Offset(55, 98),
    _trazo(_raiz, 1),
  );
  _semilla(canvas, planta, const Offset(50, 82), 1.8);
  // Un gancho verde que empieza a asomar.
  final gancho = Path()
    ..moveTo(51, 79)
    ..quadraticBezierTo(52, 75, 55, 76);
  canvas.drawPath(gancho, _trazo(const Color(0xFF84CC16), 1.6));
  _gotas(canvas);
}

void _gotas(Canvas canvas) {
  final agua = _relleno(const Color(0xFF60A5FA));
  for (final p in const [Offset(30, 60), Offset(70, 56), Offset(62, 64)]) {
    final gota = Path()
      ..moveTo(p.dx, p.dy - 4)
      ..quadraticBezierTo(p.dx + 3, p.dy, p.dx, p.dy + 2)
      ..quadraticBezierTo(p.dx - 3, p.dy, p.dx, p.dy - 4);
    canvas.drawPath(gota, agua);
  }
}

void _brote(Canvas canvas, String planta) {
  final raiz = Path()
    ..moveTo(50, _suelo + 2)
    ..cubicTo(48, 84, 53, 90, 50, 98);
  canvas.drawPath(raiz, _trazo(_raiz, 1.6));
  canvas.drawLine(
    const Offset(50, 86),
    const Offset(44, 92),
    _trazo(_raiz, .9),
  );
  canvas.drawLine(
    const Offset(50, _suelo + 1),
    const Offset(50, 46),
    _trazo(const Color(0xFF65A30D), 2.4),
  );
  _hoja(canvas, const Offset(50, 48), -.5, 11, const Color(0xFF84CC16));
  _hoja(
    canvas,
    const Offset(50, 48),
    math.pi + .5,
    11,
    const Color(0xFF84CC16),
  );
}

/// Una hoja que sale de [base] con el ángulo [angulo] (0 apunta a la derecha).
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
    ..quadraticBezierTo(largo * .5, -largo * .42, largo, 0)
    ..quadraticBezierTo(largo * .5, largo * .42, 0, 0);
  canvas.drawPath(hoja, _relleno(color));
  canvas.drawLine(
    Offset.zero,
    Offset(largo * .85, 0),
    _trazo(Color.lerp(color, Colors.black, .25)!, .6),
  );
  canvas.restore();
}

// --- Plantas enteras ---

void _planta(Canvas canvas, String planta, String fase) {
  switch (planta) {
    case 'judia':
      _judia(canvas, fase);
    case 'girasol':
      _girasol(canvas, fase);
    case 'tomatera':
      _tomatera(canvas, fase);
  }
}

void _tallo(Canvas canvas, List<Offset> puntos, double grosor) {
  final tallo = Path()..moveTo(puntos.first.dx, puntos.first.dy);
  for (var i = 1; i < puntos.length; i++) {
    tallo.lineTo(puntos[i].dx, puntos[i].dy);
  }
  canvas.drawPath(tallo, _trazo(_verdeOscuro, grosor));
}

void _judia(Canvas canvas, String fase) {
  // Un tutor de caña y la judía enrollada.
  canvas.drawLine(
    const Offset(56, _suelo + 2),
    const Offset(56, 8),
    _trazo(const Color(0xFFD6B680), 2),
  );
  final tallo = Path()..moveTo(52, _suelo);
  for (var y = _suelo; y > 12; y -= 10) {
    tallo.quadraticBezierTo(62, y - 3, 54, y - 6);
    tallo.quadraticBezierTo(48, y - 8, 54, y - 10);
  }
  canvas.drawPath(tallo, _trazo(_verdeOscuro, 1.8));
  const hojas = [
    (Offset(54, 62), math.pi + .4),
    (Offset(56, 52), -.4),
    (Offset(54, 42), math.pi + .3),
    (Offset(56, 32), -.3),
    (Offset(54, 22), math.pi + .5),
  ];
  for (final (p, a) in hojas) {
    _hoja(canvas, p, a, 15, _verde);
  }
  if (fase == 'flor') {
    for (final p in const [Offset(62, 47), Offset(47, 37), Offset(62, 27)]) {
      _florecilla(canvas, p, Colors.white, 3.2);
    }
  } else if (fase == 'fruto') {
    for (final p in const [Offset(62, 44), Offset(46, 34), Offset(62, 24)]) {
      _vaina(canvas, p);
    }
  }
}

void _vaina(Canvas canvas, Offset p) {
  final vaina = Path()
    ..moveTo(p.dx, p.dy)
    ..quadraticBezierTo(p.dx + 4, p.dy + 8, p.dx + 1, p.dy + 17)
    ..quadraticBezierTo(p.dx - 2, p.dy + 9, p.dx, p.dy);
  canvas.drawPath(vaina, _relleno(const Color(0xFF65A30D)));
  canvas.drawPath(vaina, _trazo(const Color(0xFF3F6212), .6));
  for (var i = 0; i < 3; i++) {
    canvas.drawCircle(
      Offset(p.dx + 1.5, p.dy + 4 + i * 4.2),
      1.2,
      _relleno(const Color(0xFFA3E635)),
    );
  }
}

void _florecilla(Canvas canvas, Offset c, Color color, double r) {
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    canvas.drawCircle(
      c + Offset(math.cos(a), math.sin(a)) * r * .7,
      r * .6,
      _relleno(color),
    );
  }
  canvas.drawCircle(c, r * .45, _relleno(const Color(0xFFFACC15)));
}

void _girasol(Canvas canvas, String fase) {
  _tallo(canvas, const [Offset(50, _suelo), Offset(50, 26)], 3.4);
  for (final (p, a) in const [
    (Offset(50, 60), math.pi + .5),
    (Offset(50, 54), -.5),
    (Offset(50, 44), math.pi + .4),
    (Offset(50, 38), -.4),
  ]) {
    _hoja(canvas, p, a, 18, _verde);
  }
  const centro = Offset(50, 20);
  switch (fase) {
    case 'planta':
      canvas.drawCircle(centro, 5, _relleno(const Color(0xFF4D7C0F)));
      for (var i = 0; i < 6; i++) {
        _hoja(canvas, centro, -math.pi / 2 + (i - 2.5) * .45, 7, _verde);
      }
    case 'flor':
      _cabezaGirasol(canvas, centro, 15, petalos: true, madura: false);
    case 'fruto':
      _cabezaGirasol(canvas, centro, 15, petalos: false, madura: true);
  }
}

void _cabezaGirasol(
  Canvas canvas,
  Offset c,
  double r, {
  required bool petalos,
  required bool madura,
}) {
  if (petalos) {
    for (var i = 0; i < 16; i++) {
      final a = i * 2 * math.pi / 16;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromLTWH(r * .45, -r * .17, r * .7, r * .34),
        _relleno(const Color(0xFFFACC15)),
      );
      canvas.restore();
    }
  } else {
    for (var i = 0; i < 12; i++) {
      final a = i * 2 * math.pi / 12;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromLTWH(r * .45, -r * .12, r * .35, r * .24),
        _relleno(const Color(0xFFCA8A04)),
      );
      canvas.restore();
    }
  }
  canvas.drawCircle(
    c,
    r * .55,
    _relleno(madura ? const Color(0xFF3F2A14) : const Color(0xFF78350F)),
  );
  if (madura) {
    final pipa = _relleno(const Color(0xFFE7E5E4));
    for (var i = 0; i < 14; i++) {
      final a = i * 2.4;
      final d = r * .1 + (i / 14) * r * .38;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * d, .8, pipa);
    }
  }
}

void _tomatera(Canvas canvas, String fase) {
  _tallo(canvas, const [
    Offset(50, _suelo),
    Offset(49, 50),
    Offset(51, 30),
    Offset(50, 16),
  ], 2.6);
  _tallo(canvas, const [Offset(49, 52), Offset(34, 40)], 1.6);
  _tallo(canvas, const [Offset(51, 40), Offset(66, 30)], 1.6);
  for (final (p, a, l) in const [
    (Offset(49, 62), math.pi + .5, 14.0),
    (Offset(50, 58), -.6, 14.0),
    (Offset(34, 40), math.pi + .7, 11.0),
    (Offset(66, 30), -.7, 11.0),
    (Offset(51, 26), math.pi + .4, 11.0),
    (Offset(50, 18), -.6, 9.0),
  ]) {
    _hoja(canvas, p, a, l, const Color(0xFF2F9E58));
  }
  if (fase == 'flor') {
    for (final p in const [Offset(38, 46), Offset(62, 36), Offset(54, 22)]) {
      _florecilla(canvas, p, const Color(0xFFFDE047), 3);
    }
  } else if (fase == 'fruto') {
    for (final p in const [Offset(38, 48), Offset(63, 38), Offset(55, 24)]) {
      _tomate(canvas, p, 5.5);
    }
  }
}

void _tomate(Canvas canvas, Offset c, double r) {
  canvas.drawCircle(c, r, _relleno(const Color(0xFFDC2626)));
  canvas.drawCircle(
    c.translate(-r * .35, -r * .35),
    r * .25,
    _relleno(const Color(0x66FFFFFF)),
  );
  for (var i = 0; i < 5; i++) {
    _hoja(
      canvas,
      c.translate(0, -r * .85),
      -math.pi / 2 + (i - 2) * .7,
      r * .7,
      const Color(0xFF15803D),
    );
  }
}

/// Fotograma de cada cromo de «La película de la planta». Las plantas sin
/// semillas se dibujan con `DibujoVivero`.
const cromosPelicula = {
  'semilla-brote-planta': ('girasol', 'brote'),
  'ciclo-de-la-planta': ('tomatera', 'fruto'),
  'de-semilla-a-semilla': ('fresa', 'madre'),
};

/// Miniatura de un cromo de «La película de la planta».
class MiniaturaPelicula extends StatelessWidget {
  const MiniaturaPelicula({required this.cromo, this.alto = 64, super.key});

  final String cromo;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final (planta, fase) = cromosPelicula[cromo]!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(alto * .14),
      child: trozosVivero.containsKey(planta)
          ? DibujoVivero(planta: planta, fase: fase, tamano: alto)
          : DibujoPelicula(planta: planta, fase: fase, tamano: alto),
    );
  }
}
