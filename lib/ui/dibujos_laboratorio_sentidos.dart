import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Los cinco sentidos», hechos con código sobre una
// rejilla de 100 de ancho (s = ancho / 100). Ver
// docs/ilustraciones-pendientes.md.

const _piel = Color(0xFFF7CFAA);
const _pielSombra = Color(0xFFE5A97F);
const _pielLuz = Color(0xFFFFE4CC);
const _pelo = Color(0xFF7A4A24);
const _peloOscuro = Color(0xFF4E2E15);
const _contorno = Color(0xFF5B3A1E);
const _camiseta = Color(0xFF4F9DDE);
const _camisetaSombra = Color(0xFF2F7BC0);
const _brillo = Color(0xFFFACC15);

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _degradado(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

/// Rellena [camino] con un degradado de piel y lo perfila.
void _pintarPiel(Canvas canvas, Path camino, {double grosor = 1}) {
  canvas.drawPath(
    camino,
    _degradado(camino.getBounds(), const [_pielLuz, _piel, _pielSombra]),
  );
  canvas.drawPath(camino, _trazo(_contorno, grosor));
}

/// Una mano abierta, con la palma hacia quien mira y los dedos hacia
/// arriba. [c] es el centro de la palma; [r] su medio ancho.
void _manoAbierta(Canvas canvas, Offset c, double r) {
  final dedos = [
    (c.dx - r * .72, r * 1.55, -.12),
    (c.dx - r * .24, r * 1.85, -.04),
    (c.dx + r * .24, r * 1.8, .04),
    (c.dx + r * .7, r * 1.45, .12),
  ];
  for (final (x, largo, giro) in dedos) {
    canvas.save();
    canvas.translate(x, c.dy - r * .2);
    canvas.rotate(giro);
    final dedo = RRect.fromRectAndRadius(
      Rect.fromLTWH(-r * .21, -largo, r * .42, largo),
      Radius.circular(r * .21),
    );
    canvas.drawRRect(dedo, _relleno(_piel));
    canvas.drawRRect(dedo, _trazo(_contorno, r * .09));
    // La uña.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-r * .12, -largo + r * .08, r * .24, r * .26),
        Radius.circular(r * .1),
      ),
      _relleno(const Color(0xFFFBE3D3)),
    );
    canvas.restore();
  }
  // El pulgar, hacia un lado.
  canvas.save();
  canvas.translate(c.dx - r * .9, c.dy + r * .25);
  canvas.rotate(-.9);
  final pulgar = RRect.fromRectAndRadius(
    Rect.fromLTWH(-r * .23, -r * 1.15, r * .46, r * 1.15),
    Radius.circular(r * .23),
  );
  canvas.drawRRect(pulgar, _relleno(_piel));
  canvas.drawRRect(pulgar, _trazo(_contorno, r * .09));
  canvas.restore();
  final palma = RRect.fromRectAndRadius(
    Rect.fromCenter(center: c, width: r * 2, height: r * 2.1),
    Radius.circular(r * .75),
  );
  canvas.drawRRect(palma, _degradado(palma.outerRect, const [_pielLuz, _piel]));
  canvas.drawRRect(palma, _trazo(_contorno, r * .1));
  // Las rayas de la mano.
  final raya = Path()
    ..moveTo(c.dx - r * .6, c.dy - r * .2)
    ..quadraticBezierTo(c.dx, c.dy + r * .1, c.dx + r * .65, c.dy - r * .35);
  canvas.drawPath(raya, _trazo(_pielSombra, r * .08));
}

/// Una mano abierta con su antebrazo, que baja desde arriba a la derecha
/// para tocar algo.
class PintorMano extends CustomPainter {
  const PintorMano();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    final manga = Path()
      ..moveTo(70, 0)
      ..lineTo(100, 0)
      ..lineTo(100, 24)
      ..lineTo(84, 34)
      ..close();
    canvas.drawPath(manga, _relleno(_camiseta));
    canvas.drawPath(manga, _trazo(_contorno, 1.6));
    final antebrazo = Path()
      ..moveTo(74, 6)
      ..lineTo(92, 26)
      ..lineTo(58, 62)
      ..lineTo(42, 48)
      ..close();
    _pintarPiel(canvas, antebrazo, grosor: 1.6);
    canvas.save();
    canvas.translate(40, 64);
    canvas.rotate(-math.pi * .78);
    _manoAbierta(canvas, Offset.zero, 13);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorMano old) => false;
}

/// Dónde está cada parte del cuerpo en [PintorCabeza] (rejilla 100 × 80).
/// Las orejas son dos rectángulos.
const zonasCabeza = {
  'ojos': [Rect.fromLTWH(33, 24, 34, 13)],
  'orejas': [Rect.fromLTWH(18, 25, 13, 23), Rect.fromLTWH(69, 25, 13, 23)],
  'nariz': [Rect.fromLTWH(44, 37, 12, 7)],
  'boca': [Rect.fromLTWH(40, 44, 20, 9)],
  'mano': [Rect.fromLTWH(76, 38, 22, 26)],
};

/// El centro de cada parte, adonde vuela lo que se nota.
const centrosCabeza = {
  'ojos': Offset(50, 31),
  'orejas': Offset(27, 37),
  'nariz': Offset(50, 40),
  'boca': Offset(50, 48),
  'mano': Offset(87, 49),
};

/// Tu cabeza y tus hombros, de frente, con una mano levantada.
class PintorCabeza extends CustomPainter {
  const PintorCabeza({
    this.antifaz = false,
    this.pinza = false,
    this.mordiendo = false,
    this.encendida,
    this.t = 0,
  });

  static const alto = 80.0;

  final bool antifaz;
  final bool pinza;

  /// Con la boca abierta, dando un mordisco.
  final bool mordiendo;

  /// La parte que se ilumina al notar algo.
  final String? encendida;

  /// Cómo va lo que se nota, de 0 a 1.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);

    _cuerpo(canvas);
    _brazo(canvas);
    _orejas(canvas);
    _cara(canvas);
    if (antifaz) {
      _antifaz(canvas);
    } else {
      _ojos(canvas);
    }
    _nariz(canvas);
    _boca(canvas);
    if (pinza) _pinzaEnLaNariz(canvas);

    // La parte que nota algo se ilumina.
    final parte = encendida;
    if (parte != null && t > 0) {
      final pulso = .5 + .5 * math.sin(t * math.pi * 3);
      final luz = _trazo(_brillo.withValues(alpha: .35 + .35 * pulso), 2.2);
      for (final r in zonasCabeza[parte]!) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            r.inflate(1 + pulso),
            const Radius.circular(5),
          ),
          luz,
        );
      }
    }
    canvas.restore();
  }

  void _cuerpo(Canvas canvas) {
    final camiseta = Path()
      ..moveTo(20, 80)
      ..cubicTo(21, 66, 30, 60.5, 42, 59)
      ..lineTo(58, 59)
      ..cubicTo(70, 60.5, 79, 66, 80, 80)
      ..close();
    canvas.drawPath(
      camiseta,
      _degradado(camiseta.getBounds(), const [_camiseta, _camisetaSombra]),
    );
    canvas.drawPath(camiseta, _trazo(_contorno, 1.1));
    // Las costuras de las mangas y el cuello redondo.
    for (final lado in const [-1.0, 1.0]) {
      final costura = Path()
        ..moveTo(50 + lado * 19, 63)
        ..quadraticBezierTo(50 + lado * 21, 71, 50 + lado * 19.5, 80);
      canvas.drawPath(costura, _trazo(_camisetaSombra, .8));
    }
    final cuello = Path()
      ..moveTo(42.5, 59.2)
      ..quadraticBezierTo(50, 66, 57.5, 59.2);
    canvas.drawPath(cuello, _relleno(_pielSombra));
    canvas.drawPath(cuello, _trazo(_contorno, 1));
    final ribete = Path()
      ..moveTo(42, 59.5)
      ..quadraticBezierTo(50, 67.5, 58, 59.5);
    canvas.drawPath(ribete, _trazo(const Color(0xFF93C5FD), 1.3));
    // El cuello, con la sombra de la barbilla.
    final pescuezo = Path()
      ..moveTo(44.5, 50)
      ..lineTo(44, 60)
      ..quadraticBezierTo(50, 64, 56, 60)
      ..lineTo(55.5, 50)
      ..close();
    canvas.drawPath(pescuezo, _relleno(_piel));
    canvas.drawPath(
      Path()
        ..moveTo(44.4, 52)
        ..quadraticBezierTo(50, 56.5, 55.6, 52)
        ..lineTo(55.5, 50)
        ..lineTo(44.5, 50)
        ..close(),
      _relleno(_pielSombra.withValues(alpha: .7)),
    );
    canvas.drawLine(
      const Offset(44.5, 50),
      const Offset(44, 59.5),
      _trazo(_contorno, .9),
    );
    canvas.drawLine(
      const Offset(55.5, 50),
      const Offset(56, 59.5),
      _trazo(_contorno, .9),
    );
  }

  void _brazo(Canvas canvas) {
    // La manga y el antebrazo levantado hasta la mano.
    final manga = Path()
      ..moveTo(68, 62)
      ..quadraticBezierTo(74, 60, 79, 64)
      ..lineTo(76, 72)
      ..quadraticBezierTo(72, 70, 69, 72)
      ..close();
    canvas.drawPath(manga, _relleno(_camiseta));
    canvas.drawPath(manga, _trazo(_contorno, 1));
    final antebrazo = Path()
      ..moveTo(75.5, 63)
      ..lineTo(82.5, 54)
      ..lineTo(90, 56)
      ..lineTo(79, 67)
      ..close();
    _pintarPiel(canvas, antebrazo, grosor: .9);
    _manoAbierta(canvas, const Offset(87.5, 50), 5.4);
  }

  void _orejas(Canvas canvas) {
    for (final x in const [27.0, 73.0]) {
      final oreja = Rect.fromCenter(
        center: Offset(x, 37),
        width: 9,
        height: 14,
      );
      canvas.drawOval(oreja, _degradado(oreja, const [_piel, _pielSombra]));
      canvas.drawOval(oreja, _trazo(_contorno, 1.1));
      final hueco = Path()
        ..moveTo(x + (x < 50 ? 1.6 : -1.6), 32)
        ..quadraticBezierTo(
          x + (x < 50 ? -2.4 : 2.4),
          36,
          x + (x < 50 ? .2 : -.2),
          42,
        );
      canvas.drawPath(hueco, _trazo(_pielSombra, 1.1));
    }
  }

  void _cara(Canvas canvas) {
    const cara = Rect.fromLTWH(29, 13, 42, 44);
    canvas.drawOval(
      cara,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.25, -.3),
          radius: .95,
          colors: [_pielLuz, _piel, _pielSombra],
          stops: [0, .6, 1],
        ).createShader(cara),
    );
    canvas.drawOval(cara, _trazo(_contorno, 1.1));
    // Pelo con flequillo de mechones y un brillo.
    final pelo = Path()
      ..moveTo(29, 33)
      ..cubicTo(25, 9, 75, 9, 71, 33)
      ..quadraticBezierTo(69, 23, 64, 20.5)
      ..quadraticBezierTo(62, 25, 57.5, 23.5)
      ..quadraticBezierTo(55, 27, 50, 24)
      ..quadraticBezierTo(45, 27.5, 42, 23.2)
      ..quadraticBezierTo(37.5, 25.5, 35.5, 21)
      ..quadraticBezierTo(31, 24, 29, 33)
      ..close();
    canvas.drawPath(
      pelo,
      _degradado(pelo.getBounds(), const [
        Color(0xFF9A6236),
        _pelo,
        _peloOscuro,
      ]),
    );
    canvas.drawPath(pelo, _trazo(_peloOscuro, .9));
    for (final (a, b) in const [
      (Offset(38, 14.5), Offset(44, 13.2)),
      (Offset(47, 12.6), Offset(53, 12.6)),
    ]) {
      canvas.drawLine(a, b, _trazo(const Color(0x66FFFFFF), 1.2));
    }
    // Mofletes.
    for (final x in const [36.5, 63.5]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 42), width: 6.5, height: 4.2),
        _relleno(const Color(0x55F87171)),
      );
    }
  }

  void _ojos(Canvas canvas) {
    for (final x in const [42.0, 58.0]) {
      final ceja = Path()
        ..moveTo(x - 4, 26.4)
        ..quadraticBezierTo(x, 24.4, x + 4, 26.2);
      canvas.drawPath(ceja, _trazo(_peloOscuro, 1.3));
      final ojo = Rect.fromCenter(
        center: Offset(x, 31),
        width: 7.6,
        height: 6.6,
      );
      canvas.drawOval(ojo, _relleno(Colors.white));
      canvas.drawCircle(
        Offset(x, 31.4),
        2.4,
        _relleno(const Color(0xFF7C4A1E)),
      );
      canvas.drawCircle(
        Offset(x, 31.4),
        1.3,
        _relleno(const Color(0xFF1F130A)),
      );
      canvas.drawCircle(Offset(x + .8, 30.5), .7, _relleno(Colors.white));
      canvas.drawArc(
        ojo,
        math.pi * 1.05,
        math.pi * .9,
        false,
        _trazo(_contorno, 1),
      );
    }
  }

  void _antifaz(Canvas canvas) {
    // La cinta da la vuelta a la cabeza por encima de las orejas.
    canvas.drawLine(
      const Offset(29.2, 29.5),
      const Offset(70.8, 29.5),
      _trazo(const Color(0xFF1E3A8A), 2.6),
    );
    final mascara = Path()
      ..moveTo(33, 29)
      ..cubicTo(33, 23.5, 47, 23.5, 50, 26.5)
      ..cubicTo(53, 23.5, 67, 23.5, 67, 29)
      ..cubicTo(67, 36.5, 55, 37.5, 50, 34.2)
      ..cubicTo(45, 37.5, 33, 36.5, 33, 29)
      ..close();
    canvas.drawPath(
      mascara,
      _degradado(mascara.getBounds(), const [
        Color(0xFF3B5BDB),
        Color(0xFF1E3A8A),
      ]),
    );
    canvas.drawPath(mascara, _trazo(const Color(0xFF172554), 1));
    // Pespunte y dos estrellas de juego.
    canvas.drawPath(
      mascara.shift(Offset.zero),
      _trazo(const Color(0x55BFDBFE), .5)..strokeWidth = .45,
    );
    for (final c in const [Offset(41, 29.8), Offset(59, 29.8)]) {
      _estrella(canvas, c, 2.1, const Color(0xFFFDE68A));
    }
  }

  void _estrella(Canvas canvas, Offset c, double r, Color color) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * .45;
      final q = c + Offset(math.cos(a), math.sin(a)) * d;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(p..close(), _relleno(color));
  }

  void _nariz(Canvas canvas) {
    final nariz = Path()
      ..moveTo(50.4, 35)
      ..quadraticBezierTo(47, 41, 49.4, 42.2)
      ..quadraticBezierTo(51.6, 43, 53, 41);
    canvas.drawPath(nariz, _trazo(_contorno, 1));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(51, 38.5), width: 2.6, height: 4.6),
      _relleno(const Color(0x44FFFFFF)),
    );
  }

  void _boca(Canvas canvas) {
    if (mordiendo) {
      final boca = Rect.fromCenter(
        center: const Offset(50, 48.4),
        width: 10,
        height: 6.6,
      );
      canvas.drawOval(boca, _relleno(const Color(0xFF7F1D1D)));
      canvas.drawRect(
        Rect.fromLTWH(46.3, 45.3, 7.4, 1.7),
        _relleno(Colors.white),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(50, 50.4),
          width: 5.6,
          height: 2.4,
        ),
        _relleno(const Color(0xFFF87171)),
      );
      canvas.drawOval(boca, _trazo(_contorno, 1));
      return;
    }
    final sonrisa = Path()
      ..moveTo(44, 46.6)
      ..quadraticBezierTo(50, 53, 56, 46.6)
      ..quadraticBezierTo(50, 49, 44, 46.6)
      ..close();
    canvas.drawPath(sonrisa, _relleno(const Color(0xFFB91C1C)));
    canvas.drawPath(
      Path()
        ..moveTo(44.5, 46.8)
        ..quadraticBezierTo(50, 48.8, 55.5, 46.8)
        ..lineTo(55, 47.8)
        ..quadraticBezierTo(50, 49.6, 45, 47.8)
        ..close(),
      _relleno(Colors.white),
    );
    canvas.drawPath(sonrisa, _trazo(_contorno, 1.1));
  }

  /// Una pinza de tender de madera, cerrada sobre la nariz.
  void _pinzaEnLaNariz(Canvas canvas) {
    canvas.save();
    canvas.translate(50.2, 40.2);
    canvas.rotate(.5);
    PintorPinza.pintarPinza(canvas, largo: 15, ancho: 2.6, abierta: 0);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorCabeza old) =>
      old.antifaz != antifaz ||
      old.pinza != pinza ||
      old.mordiendo != mordiendo ||
      old.encendida != encendida ||
      old.t != t;
}

/// Un trozo de manzana o de patata, pelado: los dos parecen iguales.
class PintorTrozo extends CustomPainter {
  const PintorTrozo({this.mordido = false});

  final bool mordido;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // El platito.
    canvas.drawOval(
      const Rect.fromLTWH(8, 70, 84, 22),
      _relleno(const Color(0x22000000)),
    );
    final plato = const Rect.fromLTWH(8, 66, 84, 22);
    canvas.drawOval(
      plato,
      _degradado(plato, const [Colors.white, Color(0xFFE2E8F0)]),
    );
    canvas.drawOval(plato, _trazo(const Color(0xFF94A3B8), 1.4));
    canvas.drawOval(plato.deflate(7), _trazo(const Color(0xFFCBD5E1), 1));

    // Capa propia: el bocado borra solo el trozo, no el plato.
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 100, 100), Paint());
    final arriba = Path()
      ..moveTo(22, 42)
      ..quadraticBezierTo(22, 36, 30, 34)
      ..lineTo(56, 27)
      ..quadraticBezierTo(62, 26, 68, 29)
      ..lineTo(78, 35)
      ..quadraticBezierTo(82, 38, 76, 41)
      ..lineTo(50, 50)
      ..quadraticBezierTo(44, 52, 38, 50)
      ..lineTo(26, 46)
      ..close();
    final frente = Path()
      ..moveTo(26, 46)
      ..lineTo(38, 50)
      ..quadraticBezierTo(44, 52, 50, 50)
      ..lineTo(50, 76)
      ..quadraticBezierTo(44, 79, 38, 77)
      ..lineTo(26, 72)
      ..quadraticBezierTo(21, 70, 22, 64)
      ..lineTo(22, 42)
      ..close();
    final lado = Path()
      ..moveTo(50, 50)
      ..lineTo(76, 41)
      ..quadraticBezierTo(80, 40, 80, 45)
      ..lineTo(80, 66)
      ..quadraticBezierTo(80, 70, 75, 72)
      ..lineTo(50, 76)
      ..close();
    canvas.drawPath(
      frente,
      _degradado(frente.getBounds(), const [
        Color(0xFFFFF5D6),
        Color(0xFFF6E3AE),
      ]),
    );
    canvas.drawPath(
      lado,
      _degradado(lado.getBounds(), const [
        Color(0xFFF4DFA4),
        Color(0xFFE7CB85),
      ]),
    );
    canvas.drawPath(
      arriba,
      _degradado(arriba.getBounds(), const [
        Color(0xFFFFFCF0),
        Color(0xFFFFF2CC),
      ]),
    );
    // Puntitos de la pulpa y un brillo de jugo.
    for (final p in const [
      Offset(32, 58),
      Offset(40, 66),
      Offset(36, 70),
      Offset(60, 58),
      Offset(68, 62),
      Offset(46, 38),
      Offset(58, 34),
    ]) {
      canvas.drawCircle(p, .9, _relleno(const Color(0x33B08D4A)));
    }
    canvas.drawLine(
      const Offset(34, 39),
      const Offset(48, 35),
      _trazo(const Color(0xCCFFFFFF), 2),
    );
    final borde = _trazo(const Color(0xFFB08D4A), 1.8);
    canvas.drawPath(arriba, borde);
    canvas.drawPath(frente, borde);
    canvas.drawPath(lado, borde);
    if (mordido) {
      // El mordisco: un hueco con la marca de los dientes.
      final hueco = Paint()..blendMode = BlendMode.clear;
      for (final (c, r) in const [
        (Offset(74, 34), 9.0),
        (Offset(80, 43), 8.0),
        (Offset(68, 28), 7.0),
      ]) {
        canvas.drawCircle(c, r, hueco);
      }
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorTrozo old) => old.mordido != mordido;
}

/// Lo que se nota al morder un trozo: `manzana`, `patata` o `duda`.
class PintorSabor extends CustomPainter {
  const PintorSabor(this.sabor);

  final String sabor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    switch (sabor) {
      case 'manzana':
        final manzana = Path()
          ..moveTo(50, 30)
          ..cubicTo(30, 16, 10, 34, 16, 58)
          ..cubicTo(22, 82, 40, 92, 50, 84)
          ..cubicTo(60, 92, 78, 82, 84, 58)
          ..cubicTo(90, 34, 70, 16, 50, 30)
          ..close();
        canvas.drawPath(
          manzana,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-.35, -.35),
              colors: [Color(0xFFFCA5A5), Color(0xFFDC2626), Color(0xFF991B1B)],
              stops: [0, .55, 1],
            ).createShader(manzana.getBounds()),
        );
        canvas.drawPath(manzana, _trazo(const Color(0xFF7F1D1D), 3));
        canvas.drawLine(
          const Offset(50, 30),
          const Offset(46, 12),
          _trazo(const Color(0xFF78350F), 4),
        );
        final hoja = Path()
          ..moveTo(50, 20)
          ..quadraticBezierTo(62, 6, 76, 12)
          ..quadraticBezierTo(66, 26, 50, 20)
          ..close();
        canvas.drawPath(hoja, _relleno(const Color(0xFF22C55E)));
        canvas.drawPath(hoja, _trazo(const Color(0xFF166534), 2));
        canvas.drawOval(
          const Rect.fromLTWH(26, 38, 10, 16),
          _relleno(const Color(0x88FFFFFF)),
        );
      case 'patata':
        final patata = Path()
          ..moveTo(18, 50)
          ..cubicTo(14, 28, 44, 22, 62, 26)
          ..cubicTo(86, 30, 92, 52, 82, 68)
          ..cubicTo(70, 84, 36, 84, 24, 72)
          ..cubicTo(19, 66, 19, 58, 18, 50)
          ..close();
        canvas.drawPath(
          patata,
          _degradado(patata.getBounds(), const [
            Color(0xFFE9C98A),
            Color(0xFFC79A55),
          ]),
        );
        canvas.drawPath(patata, _trazo(const Color(0xFF7C5A2A), 3));
        for (final p in const [
          Offset(36, 44),
          Offset(60, 40),
          Offset(70, 60),
          Offset(44, 64),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: p, width: 6, height: 4),
            _relleno(const Color(0xFF9A7440)),
          );
        }
      default:
        // Una nube de duda con un interrogante.
        final nube = Path()
          ..addOval(const Rect.fromLTWH(14, 34, 34, 34))
          ..addOval(const Rect.fromLTWH(32, 20, 40, 40))
          ..addOval(const Rect.fromLTWH(54, 34, 32, 32))
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(22, 46, 58, 24),
              const Radius.circular(12),
            ),
          );
        canvas.drawPath(nube, _relleno(const Color(0xFFE2E8F0)));
        canvas.drawPath(nube, _trazo(const Color(0xFF94A3B8), 2));
        // El interrogante, dibujado.
        final interrogante = Path()
          ..moveTo(41, 38)
          ..cubicTo(41, 26, 60, 26, 60, 38)
          ..cubicTo(60, 46, 50, 46, 50, 54);
        canvas.drawPath(interrogante, _trazo(const Color(0xFF64748B), 6));
        canvas.drawCircle(
          const Offset(50, 63),
          3.6,
          _relleno(const Color(0xFF64748B)),
        );
        for (final (c, r) in const [
          (Offset(30, 80), 5.0),
          (Offset(20, 90), 3.0),
        ]) {
          canvas.drawCircle(c, r, _relleno(const Color(0xFFE2E8F0)));
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorSabor old) => old.sabor != sabor;
}

/// La pinza de tender, para la nariz.
class PintorPinza extends CustomPainter {
  const PintorPinza();

  /// Pinta una pinza horizontal con las bocas en el origen y el mango hacia
  /// la derecha. [abierta] separa las bocas.
  static void pintarPinza(
    Canvas canvas, {
    required double largo,
    required double ancho,
    double abierta = 0,
  }) {
    final madera = _degradado(
      Rect.fromLTWH(0, -ancho * 2, largo, ancho * 4),
      const [Color(0xFFF1CF93), Color(0xFFCB9A55)],
    );
    final borde = _trazo(const Color(0xFF8B5E34), ancho * .28);
    for (final lado in const [-1.0, 1.0]) {
      final pala = Path()
        ..moveTo(0, lado * (ancho * .15 + abierta))
        ..lineTo(largo * .55, lado * ancho * .55)
        ..quadraticBezierTo(largo, lado * ancho * 1.3, largo, lado * ancho * .2)
        ..lineTo(largo * .55, lado * ancho * .1)
        ..lineTo(0, lado * abierta * .4)
        ..close();
      canvas.drawPath(pala, madera);
      canvas.drawPath(pala, borde);
    }
    // El muelle de metal.
    final muelle = Offset(largo * .5, 0);
    canvas.drawCircle(muelle, ancho * .55, _relleno(const Color(0xFFCBD5E1)));
    canvas.drawCircle(
      muelle,
      ancho * .55,
      _trazo(const Color(0xFF64748B), ancho * .2),
    );
    canvas.drawLine(
      muelle + Offset(-ancho * .4, 0),
      muelle + Offset(ancho * .4, 0),
      _trazo(const Color(0xFF64748B), ancho * .18),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    canvas.translate(12, 70);
    canvas.rotate(-.55);
    pintarPinza(canvas, largo: 86, ancho: 15, abierta: 0);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorPinza old) => false;
}

/// La prueba de la regla: alguien sujeta la regla por arriba y tus dedos
/// esperan abiertos abajo, a la altura del 0. Al soltarla, la regla cae
/// entre tus dedos: el número que queda entre ellos dice cuánto ha caído.
class PintorRegla extends CustomPainter {
  const PintorRegla({
    required this.caida,
    required this.cerrados,
    required this.soltada,
  });

  /// Lo que ha caído, en centímetros (de 0 a [largo]).
  final double caida;

  /// Si tus dedos ya se han cerrado sobre la regla.
  final bool cerrados;

  /// Si la mano de arriba ya ha soltado la regla.
  final bool soltada;

  static const largo = 30.0;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 150.0;

  /// Dónde están tus dedos y cuánto mide 1 cm en el dibujo.
  static const dedos = 80.0;
  static const cm = 2.2;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);

    // El 0 de la regla empieza entre tus dedos y baja al caer.
    final cero = dedos + caida * cm;
    final arriba = cero - largo * cm;

    // Tu índice pasa por detrás de la regla.
    _dedo(
      canvas,
      Rect.fromLTRB(cerrados ? 37 : 27, dedos - 4.5, 72, dedos + 1.5),
    );

    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, alto));
    final regla = Rect.fromLTRB(42, arriba, 58, cero);
    final cuerpo = RRect.fromRectAndRadius(regla, const Radius.circular(1.6));
    canvas.drawRRect(
      cuerpo,
      _degradado(
        regla,
        const [Color(0xFFFFF3B0), Color(0xFFFCD34D)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(cuerpo, _trazo(const Color(0xFFB45309), .7));
    canvas.drawLine(
      Offset(56.5, arriba + 1),
      Offset(56.5, cero - 1),
      _trazo(const Color(0x66FFFFFF), 1),
    );
    final marca = _trazo(const Color(0xFF78350F), .4);
    for (var i = 0; i <= largo; i++) {
      final y = cero - i * cm;
      canvas.drawLine(Offset(42, y), Offset(i % 5 == 0 ? 48 : 45, y), marca);
      if (i % 5 == 0 && i > 0) {
        final texto = TextPainter(
          text: TextSpan(
            text: '$i',
            style: const TextStyle(
              fontSize: 4.2,
              fontWeight: FontWeight.w800,
              color: Color(0xFF78350F),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        texto.paint(canvas, Offset(49.5, y - texto.height / 2));
      }
    }
    canvas.restore();

    // La mano de arriba, con su manga: sujeta la regla con dos dedos y la
    // suelta.
    final abierta = soltada ? 6.0 : 0.0;
    final mangaArriba = RRect.fromRectAndRadius(
      const Rect.fromLTWH(86, 0, 20, 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(mangaArriba, _relleno(const Color(0xFF16A34A)));
    canvas.drawRRect(mangaArriba, _trazo(_contorno, .8));
    _dedo(
      canvas,
      Rect.fromLTRB(36 - abierta, 7 - abierta / 2, 66, 12.5 - abierta / 2),
    );
    final palmaArriba = RRect.fromRectAndRadius(
      const Rect.fromLTWH(60, 1.5, 30, 17),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      palmaArriba,
      _degradado(palmaArriba.outerRect, const [_pielLuz, _piel, _pielSombra]),
    );
    canvas.drawRRect(palmaArriba, _trazo(_contorno, .9));
    _dedo(
      canvas,
      Rect.fromLTRB(57 + abierta, 12 - abierta / 2, 69, 18 - abierta / 2),
    );

    // Tu mano, a la derecha, con su manga y el pulgar por delante.
    final manga = RRect.fromRectAndRadius(
      Rect.fromLTWH(88, dedos - 9, 16, 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(manga, _relleno(_camiseta));
    canvas.drawRRect(manga, _trazo(_contorno, .8));
    final palma = RRect.fromRectAndRadius(
      Rect.fromLTWH(64, dedos - 8.5, 27, 22),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      palma,
      _degradado(palma.outerRect, const [_pielLuz, _piel, _pielSombra]),
    );
    canvas.drawRRect(palma, _trazo(_contorno, .9));
    for (var k = 0; k < 3; k++) {
      _dedo(
        canvas,
        Rect.fromLTRB(
          66,
          dedos + 4 + k * 3.2,
          74 - k * 1.5,
          dedos + 7 + k * 3.2,
        ),
      );
    }
    _dedo(
      canvas,
      Rect.fromLTRB(cerrados ? 57 : 64, dedos + .5, 73, dedos + 6.5),
    );

    // La altura de tus dedos.
    final guia = _trazo(const Color(0x88DC2626), .5);
    for (var x = 4.0; x < 26; x += 3) {
      canvas.drawLine(Offset(x, dedos), Offset(x + 1.6, dedos), guia);
    }
    canvas.restore();
  }

  void _dedo(Canvas canvas, Rect r) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
    canvas.drawRRect(rr, _degradado(r, const [_pielLuz, _piel, _pielSombra]));
    canvas.drawRRect(rr, _trazo(_contorno, .8));
  }

  @override
  bool shouldRepaint(covariant PintorRegla old) =>
      old.caida != caida || old.cerrados != cerrados || old.soltada != soltada;
}

/// El compás con sus dos puntas separadas [milimetros]. Con [conMedida],
/// debajo de las puntas sale lo que miden.
class PintorCompas extends CustomPainter {
  const PintorCompas({required this.milimetros, this.conMedida = false});

  final double milimetros;
  final bool conMedida;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // 1 mm son 1,4 puntos, para que 50 mm quepan.
    final medio = milimetros * 1.4 / 2;
    const arriba = Offset(50, 9);
    final izq = Offset(50 - medio, 44);
    final der = Offset(50 + medio, 44);
    for (final punta in [izq, der]) {
      final pata = Path()
        ..moveTo(arriba.dx - 1.6, arriba.dy)
        ..lineTo(punta.dx - .5, punta.dy - 5)
        ..lineTo(punta.dx, punta.dy)
        ..lineTo(punta.dx + .5, punta.dy - 5)
        ..lineTo(arriba.dx + 1.6, arriba.dy)
        ..close();
      canvas.drawPath(
        pata,
        _degradado(
          pata.getBounds(),
          const [Color(0xFFE2E8F0), Color(0xFF94A3B8)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      canvas.drawPath(pata, _trazo(const Color(0xFF475569), .8));
      canvas.drawCircle(punta, 1.6, _relleno(const Color(0xFFDC2626)));
    }
    // El mango y la bisagra.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(47.5, 0, 5, 8),
        const Radius.circular(2),
      ),
      _relleno(const Color(0xFF334155)),
    );
    canvas.drawCircle(arriba, 3.6, _relleno(const Color(0xFF475569)));
    canvas.drawCircle(arriba, 1.4, _relleno(const Color(0xFFCBD5E1)));
    if (conMedida) {
      final y = 49.0;
      final medida = _trazo(const Color(0xFF7C3AED), .9);
      canvas.drawLine(Offset(izq.dx, y), Offset(der.dx, y), medida);
      for (final x in [izq.dx, der.dx]) {
        canvas.drawLine(Offset(x, y - 2), Offset(x, y + 2), medida);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorCompas old) =>
      old.milimetros != milimetros || old.conMedida != conMedida;
}

/// Dónde se prueba el compás en [PintorEspalda] (rejilla 100 × 64).
const sitiosCompas = {
  'espalda': Offset(27, 44),
  'brazo': Offset(58, 29),
  'palma': Offset(78, 30),
  'yema': Offset(95, 26),
};

/// Tú, de espaldas, con el brazo estirado y la palma hacia arriba, para la
/// prueba del compás. Cada sitio de prueba lleva un círculo de puntos; donde
/// está [apoyado], el compás se apoya con sus dos puntas.
class PintorEspalda extends CustomPainter {
  const PintorEspalda({this.probados = const {}, this.apoyado});

  static const alto = 64.0;

  /// Los sitios donde ya se ha probado.
  final Set<String> probados;

  /// El sitio donde está ahora el compás.
  final String? apoyado;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);

    // El brazo que cuelga, con la mano.
    final caido = Path()
      ..moveTo(12, 25)
      ..quadraticBezierTo(5, 34, 5.5, 52)
      ..lineTo(11.5, 52)
      ..quadraticBezierTo(12, 38, 16, 30)
      ..close();
    _pintarPiel(canvas, caido, grosor: .8);
    canvas.drawOval(
      const Rect.fromLTWH(4.6, 50.5, 8, 9.5),
      _degradado(const Rect.fromLTWH(4.6, 50.5, 8, 9.5), const [
        _piel,
        _pielSombra,
      ]),
    );
    canvas.drawOval(
      const Rect.fromLTWH(4.6, 50.5, 8, 9.5),
      _trazo(_contorno, .8),
    );

    // El brazo estirado: hombro, codo y antebrazo hasta la muñeca.
    final brazo = Path()
      ..moveTo(38, 22.5)
      ..quadraticBezierTo(50, 23, 56, 24.6)
      ..lineTo(72, 25.6)
      ..lineTo(72, 33.6)
      ..lineTo(56, 33)
      ..quadraticBezierTo(46, 33.6, 40, 31)
      ..close();
    _pintarPiel(canvas, brazo, grosor: .8);
    // El pliegue del codo.
    canvas.drawLine(
      const Offset(50, 31.6),
      const Offset(52.5, 29.6),
      _trazo(_pielSombra, .7),
    );

    // La mano con la palma hacia arriba y los dedos estirados.
    for (var k = 0; k < 4; k++) {
      final y = 24.2 + k * 2.55;
      final dedo = RRect.fromRectAndRadius(
        Rect.fromLTWH(80, y, k == 0 ? 17.5 : 16 - k * 1.4, 2.6),
        const Radius.circular(1.3),
      );
      canvas.drawRRect(dedo, _relleno(_piel));
      canvas.drawRRect(dedo, _trazo(_contorno, .55));
      // Las yemas, un poco más rosadas.
      canvas.drawCircle(
        Offset(dedo.right - 1.3, y + 1.3),
        .9,
        _relleno(const Color(0x55F87171)),
      );
    }
    final palma = RRect.fromRectAndRadius(
      const Rect.fromLTWH(69.5, 23.4, 15, 12.5),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(
      palma,
      _degradado(palma.outerRect, const [_pielLuz, _piel]),
    );
    canvas.drawRRect(palma, _trazo(_contorno, .8));
    canvas.drawArc(
      const Rect.fromLTWH(72, 25, 9, 8),
      .4,
      2,
      false,
      _trazo(_pielSombra, .55),
    );
    final pulgar = RRect.fromRectAndRadius(
      const Rect.fromLTWH(73.5, 17.8, 3.2, 7.6),
      const Radius.circular(1.6),
    );
    canvas.drawRRect(pulgar, _relleno(_piel));
    canvas.drawRRect(pulgar, _trazo(_contorno, .7));

    // La espalda, con los omóplatos y la columna, y el pantalón.
    final espalda = Path()
      ..moveTo(13, 22)
      ..quadraticBezierTo(27, 18.5, 41, 22)
      ..quadraticBezierTo(44, 26, 42, 36)
      ..quadraticBezierTo(40, 48, 41, 58)
      ..lineTo(13, 58)
      ..quadraticBezierTo(14, 48, 12, 36)
      ..quadraticBezierTo(10, 26, 13, 22)
      ..close();
    _pintarPiel(canvas, espalda, grosor: .9);
    for (final lado in const [-1.0, 1.0]) {
      final omoplato = Path()
        ..moveTo(27 + lado * 4, 26)
        ..quadraticBezierTo(27 + lado * 11, 27, 27 + lado * 9, 36);
      canvas.drawPath(omoplato, _trazo(_pielSombra, .8));
    }
    for (var y = 24.0; y < 56; y += 3) {
      canvas.drawCircle(Offset(27, y), .45, _relleno(_pielSombra));
    }
    final pantalon = Path()
      ..moveTo(13, 57)
      ..lineTo(41, 57)
      ..lineTo(42, 64)
      ..lineTo(12, 64)
      ..close();
    canvas.drawPath(pantalon, _relleno(const Color(0xFF16A34A)));
    canvas.drawPath(pantalon, _trazo(_contorno, .8));

    // La cabeza, de espaldas: el cuello, las orejas y el pelo.
    canvas.drawRect(const Rect.fromLTWH(22.5, 15, 9, 7), _relleno(_pielSombra));
    for (final x in const [18.4, 35.6]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 11), width: 3.6, height: 5.6),
        _relleno(_piel),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 11), width: 3.6, height: 5.6),
        _trazo(_contorno, .7),
      );
    }
    final cabeza = Rect.fromCircle(center: const Offset(27, 10), radius: 9);
    canvas.drawOval(
      cabeza,
      _degradado(cabeza, const [Color(0xFF9A6236), _pelo, _peloOscuro]),
    );
    canvas.drawOval(cabeza, _trazo(_peloOscuro, .8));
    // El remolino y unos mechones.
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(28, 6), radius: 2.2),
      0,
      math.pi * 1.5,
      false,
      _trazo(_peloOscuro, .6),
    );
    for (final x in const [22.0, 27.0, 32.0]) {
      canvas.drawLine(
        Offset(x, 14),
        Offset(x + .8, 18.5),
        _trazo(_peloOscuro, .6),
      );
    }

    // Los sitios de prueba.
    for (final MapEntry(key: id, value: c) in sitiosCompas.entries) {
      final hecho = probados.contains(id);
      const r = 4.2;
      if (hecho) {
        canvas.drawCircle(c, r, _relleno(const Color(0x297C3AED)));
      }
      final anillo = _trazo(
        hecho ? const Color(0xFF7C3AED) : const Color(0xFF64748B),
        hecho ? 1 : .8,
      );
      for (var a = 0.0; a < math.pi * 2; a += math.pi / 6) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r),
          a,
          math.pi / 10,
          false,
          anillo,
        );
      }
    }

    // El compás apoyado: sus dos puntas tocan la piel.
    final sitio = apoyado == null ? null : sitiosCompas[apoyado];
    if (sitio != null) {
      canvas.save();
      canvas.translate(sitio.dx - 15, sitio.dy - 44 * .3);
      canvas.scale(.3);
      const PintorCompas(milimetros: 10).paint(canvas, const Size(100, 53));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorEspalda old) =>
      old.probados.join() != probados.join() || old.apoyado != apoyado;
}

/// Dónde está cada sitio del camino del aviso en [PintorNervios]
/// (rejilla 100 × 110).
const sitiosNervios = {
  'ojo': Offset(58, 20),
  'cerebro': Offset(48, 11),
  'medula': Offset(48, 46),
  'musculo': Offset(70, 46),
  'piel': Offset(84, 86),
};

/// Por dónde va el aviso de un sitio al siguiente.
List<Offset> tramoNervios(String desde, String hasta) {
  const hombro = Offset(58, 36);
  const codo = Offset(76, 60);
  const muneca = Offset(81, 79);
  const cuello = Offset(48, 28);
  return switch ((desde, hasta)) {
    ('ojo', 'cerebro') => const [Offset(58, 20), Offset(48, 11)],
    ('cerebro', 'medula') => const [Offset(48, 11), cuello, Offset(48, 46)],
    ('medula', 'musculo') => const [
      Offset(48, 46),
      Offset(48, 38),
      hombro,
      Offset(70, 46),
    ],
    ('piel', 'medula') => const [
      Offset(84, 86),
      muneca,
      codo,
      hombro,
      Offset(48, 38),
      Offset(48, 46),
    ],
    _ => [sitiosNervios[desde]!, sitiosNervios[hasta]!],
  };
}

/// El cuerpo con el sistema nervioso: el cerebro, la médula espinal, los
/// nervios del brazo, el ojo, el músculo y la piel de la mano.
class PintorNervios extends CustomPainter {
  const PintorNervios({
    required this.encendidos,
    required this.orden,
    this.t = 0,
    this.estimulo = '',
  });

  static const alto = 110.0;

  /// Los sitios ya tocados.
  final List<String> encendidos;

  /// El camino entero, para llevar el aviso al acertar.
  final List<String> orden;

  /// Por dónde va el aviso al acertar, de 0 a 1.
  final double t;

  /// Lo que se nota: `regla` o `cazuela`.
  final String estimulo;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    const silueta = [Color(0xFFFFF1E6), Color(0xFFFBDCC4)];
    final borde = _trazo(const Color(0xFFC08A63), 1);

    // El brazo extendido, con su mano.
    final brazo = Path()
      ..moveTo(56, 31)
      ..quadraticBezierTo(66, 32, 72, 44)
      ..lineTo(80, 60)
      ..quadraticBezierTo(84, 70, 86, 80)
      ..lineTo(78, 82)
      ..quadraticBezierTo(76, 72, 72, 62)
      ..lineTo(62, 46)
      ..lineTo(60, 44)
      ..close();
    canvas.drawPath(brazo, _degradado(brazo.getBounds(), silueta));
    canvas.drawPath(brazo, borde);
    final mano = Path()
      ..addOval(
        Rect.fromCenter(center: const Offset(83, 85.5), width: 12, height: 11),
      );
    canvas.drawPath(mano, _degradado(mano.getBounds(), silueta));
    canvas.drawPath(mano, borde);
    for (var k = 0; k < 4; k++) {
      final dedo = RRect.fromRectAndRadius(
        Rect.fromLTWH(78 + k * 2.6, 89, 2.2, 6 - (k == 0 || k == 3 ? 1 : 0)),
        const Radius.circular(1.1),
      );
      canvas.drawRRect(dedo, _relleno(silueta.last));
      canvas.drawRRect(dedo, _trazo(const Color(0xFFC08A63), .6));
    }

    // El tronco y la cabeza, de perfil hacia la derecha.
    final tronco = Path()
      ..moveTo(38, 30)
      ..quadraticBezierTo(48, 26, 58, 30)
      ..quadraticBezierTo(63, 34, 62, 50)
      ..lineTo(61, 76)
      ..quadraticBezierTo(48, 81, 35, 76)
      ..lineTo(34, 50)
      ..quadraticBezierTo(33, 34, 38, 30)
      ..close();
    canvas.drawPath(tronco, _degradado(tronco.getBounds(), silueta));
    canvas.drawPath(tronco, borde);
    canvas.drawRect(
      const Rect.fromLTWH(43.5, 24, 9, 7),
      _relleno(silueta.last),
    );
    final cabeza = Path()
      ..moveTo(36, 16)
      ..cubicTo(36, 2, 58, 0, 60, 13)
      ..quadraticBezierTo(60.5, 16, 63, 21)
      ..quadraticBezierTo(60.5, 22, 60, 23.5)
      ..quadraticBezierTo(59, 27, 54, 27)
      ..lineTo(44, 27)
      ..quadraticBezierTo(36, 26, 36, 16)
      ..close();
    canvas.drawPath(cabeza, _degradado(cabeza.getBounds(), silueta));
    canvas.drawPath(cabeza, borde);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(44, 16), width: 4, height: 6),
      _trazo(const Color(0xFFC08A63), .8),
    );

    // El cerebro, con sus surcos.
    final cerebro = Rect.fromCenter(
      center: const Offset(48, 10.5),
      width: 19,
      height: 12,
    );
    canvas.drawOval(
      cerebro,
      _degradado(cerebro, const [Color(0xFFFBCFE8), Color(0xFFF472B6)]),
    );
    canvas.drawOval(cerebro, _trazo(const Color(0xFFBE185D), .7));
    for (final surco in [
      Path()
        ..moveTo(41, 9)
        ..quadraticBezierTo(44, 6, 46, 9)
        ..quadraticBezierTo(48, 12, 51, 8),
      Path()
        ..moveTo(43, 13.5)
        ..quadraticBezierTo(47, 11, 50, 14)
        ..quadraticBezierTo(53, 15, 55, 11.5),
    ]) {
      canvas.drawPath(surco, _trazo(const Color(0xFFDB2777), .5));
    }
    // El ojo.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(58, 20), width: 5, height: 3.8),
      _relleno(Colors.white),
    );
    canvas.drawCircle(
      const Offset(58.8, 20),
      1.3,
      _relleno(const Color(0xFF1F2937)),
    );
    canvas.drawCircle(const Offset(59.2, 19.6), .4, _relleno(Colors.white));
    // El músculo del brazo, con sus fibras.
    final musculo = Rect.fromCenter(
      center: const Offset(67, 48),
      width: 8.5,
      height: 14,
    );
    canvas.save();
    canvas.translate(67, 48);
    canvas.rotate(-.55);
    canvas.translate(-67, -48);
    canvas.drawOval(
      musculo,
      _degradado(musculo, const [Color(0xFFFCA5A5), Color(0xFFDC2626)]),
    );
    canvas.drawOval(musculo, _trazo(const Color(0xFF991B1B), .6));
    for (final dx in const [-2.0, 0.0, 2.0]) {
      canvas.drawLine(
        Offset(67 + dx, 43),
        Offset(67 + dx, 53),
        _trazo(const Color(0x66991B1B), .4),
      );
    }
    canvas.restore();

    // La médula espinal dentro de la columna, y los nervios en amarillo.
    for (var y = 30.0; y < 76; y += 4) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(48, y), width: 6, height: 2.8),
          const Radius.circular(1.2),
        ),
        _relleno(const Color(0xFFE7E5E4)),
      );
    }
    canvas.drawLine(
      const Offset(48, 20),
      const Offset(48, 76),
      _trazo(const Color(0xFFF59E0B), 2.6),
    );
    final nervio = _trazo(const Color(0xFFEAB308), 1.1);
    for (final (a, b) in const [
      ('ojo', 'cerebro'),
      ('medula', 'musculo'),
      ('piel', 'medula'),
    ]) {
      canvas.drawPath(_linea(tramoNervios(a, b)), nervio);
    }
    // Ramitas de nervios hacia los lados del tronco.
    for (final y in const [54.0, 62.0, 70.0]) {
      for (final lado in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(48, y),
          Offset(48 + lado * 9, y + 3),
          _trazo(const Color(0x99EAB308), .6),
        );
      }
    }

    // Lo que se nota.
    if (estimulo == 'regla') {
      final regla = const Rect.fromLTWH(70, 4, 5, 28);
      canvas.drawRect(
        regla,
        _degradado(regla, const [Color(0xFFFFF3B0), Color(0xFFFCD34D)]),
      );
      canvas.drawRect(regla, _trazo(const Color(0xFFB45309), .6));
      for (var y = 7.0; y < 32; y += 3) {
        canvas.drawLine(
          Offset(70, y),
          Offset(72, y),
          _trazo(const Color(0xFF78350F), .4),
        );
      }
      for (final x in const [67.0, 78.0]) {
        canvas.drawLine(
          Offset(x, 26),
          Offset(x, 32),
          _trazo(const Color(0x8894A3B8), .6),
        );
      }
    } else if (estimulo == 'cazuela') {
      final olla = Path()
        ..moveTo(72, 93)
        ..lineTo(96, 93)
        ..lineTo(94, 104)
        ..quadraticBezierTo(84, 107, 74, 104)
        ..close();
      canvas.drawPath(
        olla,
        _degradado(olla.getBounds(), const [
          Color(0xFFEF4444),
          Color(0xFF991B1B),
        ]),
      );
      canvas.drawPath(olla, _trazo(const Color(0xFF7F1D1D), .7));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(70, 91.5, 28, 3),
          const Radius.circular(1.5),
        ),
        _relleno(const Color(0xFF7F1D1D)),
      );
      for (final x in const [78.0, 84.0, 90.0]) {
        final vapor = Path()
          ..moveTo(x, 90)
          ..quadraticBezierTo(x - 2, 87.5, x, 85.5)
          ..quadraticBezierTo(x + 2, 83.5, x, 81.5);
        canvas.drawPath(vapor, _trazo(const Color(0x99F97316), 1));
      }
    }

    // Lo que ya está encendido.
    for (var i = 0; i + 1 < encendidos.length; i++) {
      canvas.drawPath(
        _linea(tramoNervios(encendidos[i], encendidos[i + 1])),
        _trazo(_brillo, 2.6),
      );
    }
    for (final id in encendidos) {
      canvas.drawCircle(
        sitiosNervios[id]!,
        5.5,
        _trazo(_brillo.withValues(alpha: .55), 2),
      );
    }

    // El aviso viajando por todo el camino al acertar.
    if (t > 0 && orden.length >= 2) {
      final puntos = <Offset>[];
      for (var i = 0; i + 1 < orden.length; i++) {
        final tramo = tramoNervios(orden[i], orden[i + 1]);
        puntos.addAll(i == 0 ? tramo : tramo.skip(1));
      }
      final p = _alo(puntos, t.clamp(0.0, 1.0));
      canvas.drawCircle(
        p,
        4,
        Paint()
          ..color = _brillo
          ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawCircle(p, 2, _relleno(Colors.white));
    }
    canvas.restore();
  }

  Path _linea(List<Offset> puntos) {
    final p = Path()..moveTo(puntos.first.dx, puntos.first.dy);
    for (final q in puntos.skip(1)) {
      p.lineTo(q.dx, q.dy);
    }
    return p;
  }

  /// El punto que está a [t] del recorrido de [puntos].
  Offset _alo(List<Offset> puntos, double t) {
    var total = 0.0;
    for (var i = 0; i + 1 < puntos.length; i++) {
      total += (puntos[i + 1] - puntos[i]).distance;
    }
    var falta = total * t;
    for (var i = 0; i + 1 < puntos.length; i++) {
      final d = (puntos[i + 1] - puntos[i]).distance;
      if (falta <= d) {
        return Offset.lerp(puntos[i], puntos[i + 1], d == 0 ? 0 : falta / d)!;
      }
      falta -= d;
    }
    return puntos.last;
  }

  @override
  bool shouldRepaint(covariant PintorNervios old) =>
      old.t != t ||
      old.estimulo != estimulo ||
      old.encendidos.join() != encendidos.join() ||
      old.orden.join() != orden.join();
}
