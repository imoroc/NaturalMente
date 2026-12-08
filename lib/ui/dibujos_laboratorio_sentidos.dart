import 'dart:math' as math;
import 'dart:typed_data';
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

/// [camino] girado [angulo] radianes y llevado a [a].
Path _colocar(Path camino, Offset a, [double angulo = 0]) {
  final c = math.cos(angulo);
  final s = math.sin(angulo);
  return camino.transform(
    Float64List.fromList([
      c,
      s,
      0,
      0,
      -s,
      c,
      0,
      0,
      0,
      0,
      1,
      0,
      a.dx,
      a.dy,
      0,
      1,
    ]),
  );
}

/// Un tubo de puntas redondas de [desde] a [hasta]: un dedo, un brazo...
/// Si [anchoFinal] se da, se estrecha hacia [hasta].
Path _tubo(Offset desde, Offset hasta, double ancho, [double? anchoFinal]) {
  final d = hasta - desde;
  final largo = d.distance;
  final a = ancho / 2;
  final b = (anchoFinal ?? ancho) / 2;
  final forma = Path()
    ..moveTo(0, -a)
    ..lineTo(largo, -b)
    ..arcToPoint(Offset(largo, b), radius: Radius.circular(b))
    ..lineTo(0, a)
    ..arcToPoint(Offset(0, -a), radius: Radius.circular(a))
    ..close();
  return _colocar(forma, desde, d.direction);
}

Path _unir(Iterable<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

/// Una mano abierta de frente, con la palma hacia quien mira: la muñeca en
/// el origen, los dedos hacia arriba y el pulgar hacia la izquierda.
/// [w] es el ancho de la palma. Devuelve la silueta de una pieza.
Path _siluetaMano(double w) {
  final palma = Path()
    ..addRRect(
      RRect.fromLTRBAndCorners(
        -w * .5,
        -w * 1.02,
        w * .5,
        0,
        topLeft: Radius.circular(w * .28),
        topRight: Radius.circular(w * .28),
        bottomLeft: Radius.circular(w * .45),
        bottomRight: Radius.circular(w * .45),
      ),
    );
  return _unir([
    palma,
    for (final (x, largo, ancho, giro) in _dedosMano)
      _tubo(
        Offset(x * w, -w * .8),
        Offset(x * w, -w * .8) +
            Offset.fromDirection(-math.pi / 2 + giro, (largo + .2) * w),
        ancho * w,
        ancho * w * .92,
      ),
    // El pulgar sale de abajo, hacia fuera.
    _tubo(
      Offset(-w * .3, -w * .3),
      Offset(-w * .86, -w * .82),
      w * .3,
      w * .26,
    ),
  ]);
}

/// Los cuatro dedos, del índice al meñique: (x, largo, ancho, giro).
const _dedosMano = [
  (-.355, .62, .235, -.1),
  (-.115, .72, .245, -.03),
  (.125, .67, .24, .04),
  (.36, .5, .215, .13),
];

/// Pinta la mano abierta de [_siluetaMano] con sus pliegues.
void _pintarManoAbierta(Canvas canvas, double w, {double grosor = 1}) {
  final mano = _siluetaMano(w);
  canvas.drawPath(
    mano,
    _degradado(
      mano.getBounds(),
      const [_pielLuz, _piel, _pielSombra],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
  );
  canvas.drawPath(mano, _trazo(_contorno, grosor));
  final pliegue = _trazo(_pielSombra, grosor * .75);
  // Dónde se separan los dedos.
  for (var i = 0; i < 3; i++) {
    final x = (_dedosMano[i].$1 + _dedosMano[i + 1].$1) / 2 * w;
    canvas.drawLine(Offset(x, -w * 1.06), Offset(x, -w * .9), pliegue);
  }
  // Las rayas de la palma.
  canvas.drawPath(
    Path()
      ..moveTo(-w * .42, -w * .62)
      ..quadraticBezierTo(-w * .05, -w * .48, w * .4, -w * .7),
    pliegue,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-w * .2, -w * .14)
      ..quadraticBezierTo(-w * .32, -w * .42, -w * .1, -w * .66),
    pliegue,
  );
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
    const codo = Offset(98, -4);
    const muneca = Offset(56, 46);
    final brazo = _tubo(codo, muneca, 21, 15);
    _pintarPiel(canvas, brazo, grosor: 1.6);
    // La manga de la camiseta, cortada recta.
    final manga = _colocar(
      Path()..addRect(const Rect.fromLTRB(-20, -13.5, 20, 13.5)),
      codo,
      (muneca - codo).direction,
    );
    canvas.drawPath(
      manga,
      _degradado(manga.getBounds(), const [_camiseta, _camisetaSombra]),
    );
    canvas.drawPath(manga, _trazo(_contorno, 1.6));
    canvas.save();
    canvas.translate(muneca.dx, muneca.dy);
    // Los dedos apuntan abajo a la izquierda, hacia lo que va a tocar.
    canvas.rotate(-math.pi * .78);
    canvas.translate(0, 3);
    _pintarManoAbierta(canvas, 25, grosor: 1.6);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorMano old) => false;
}

/// Dónde está cada parte del cuerpo en [PintorCabeza] (rejilla 100 × 80).
/// Las orejas son dos rectángulos.
const zonasCabeza = {
  'ojos': [Rect.fromLTWH(36, 23, 28, 13)],
  'orejas': [Rect.fromLTWH(24, 22, 11, 19), Rect.fromLTWH(65, 22, 11, 19)],
  'nariz': [Rect.fromLTWH(45, 33.5, 10, 7)],
  'boca': [Rect.fromLTWH(42, 40.5, 16, 8)],
  'mano': [Rect.fromLTWH(79, 27, 19, 28)],
};

/// El centro de cada parte, adonde vuela lo que se nota.
const centrosCabeza = {
  'ojos': Offset(50, 29.5),
  'orejas': Offset(30, 31.5),
  'nariz': Offset(50, 37),
  'boca': Offset(50, 44.5),
  'mano': Offset(88, 40),
};

/// Tu cabeza y tus hombros, de frente, saludando con una mano.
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

  static const _muneca = Offset(87, 54);
  static const _codo = Offset(85, 73.5);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, alto));

    _brazo(canvas);
    _cuerpo(canvas);
    _cuello(canvas);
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
      ..moveTo(15, 82)
      ..cubicTo(15, 70, 22, 63.5, 34, 61)
      ..quadraticBezierTo(40, 59.6, 44, 58)
      ..lineTo(56, 58)
      ..quadraticBezierTo(60, 59.6, 66, 61)
      ..cubicTo(78, 63.5, 85, 70, 85, 82)
      ..close();
    // La manga corta del brazo que saluda: recta en el borde.
    const inicio = Offset(67, 63.5);
    const largoManga = 11.0;
    final manga = _colocar(
      Path()
        ..moveTo(0, -6.6)
        ..lineTo(largoManga, -5.9)
        ..lineTo(largoManga, 5.9)
        ..lineTo(0, 6.6)
        ..arcToPoint(const Offset(0, -6.6), radius: const Radius.circular(6.6))
        ..close(),
      inicio,
      (_codo - inicio).direction,
    );
    final ropa = Path.combine(PathOperation.union, camiseta, manga);
    canvas.drawPath(
      ropa,
      _degradado(ropa.getBounds(), const [_camiseta, _camisetaSombra]),
    );
    canvas.drawPath(ropa, _trazo(_contorno, 1));
    // Las costuras de los hombros, hacia las mangas.
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(50 + lado * 21, 62.5)
          ..quadraticBezierTo(50 + lado * 23.5, 71, 50 + lado * 22.5, 82),
        _trazo(_camisetaSombra, .8),
      );
    }
    // Un bolsillo con una hoja, para que sea su camiseta.
    final bolsillo = RRect.fromLTRBAndCorners(
      34,
      68,
      43,
      77,
      bottomLeft: const Radius.circular(2.5),
      bottomRight: const Radius.circular(2.5),
    );
    canvas.drawRRect(bolsillo, _relleno(const Color(0xFF3B8BD0)));
    canvas.drawRRect(bolsillo, _trazo(_camisetaSombra, .7));
    final hoja = Path()
      ..moveTo(36.5, 75)
      ..quadraticBezierTo(36, 70, 41, 70)
      ..quadraticBezierTo(41.5, 75, 36.5, 75)
      ..close();
    canvas.drawPath(hoja, _relleno(const Color(0xFF86EFAC)));
    canvas.drawLine(
      const Offset(36.5, 75),
      const Offset(39.5, 72),
      _trazo(const Color(0xFF16A34A), .5),
    );
  }

  void _cuello(Canvas canvas) {
    final cuello = Path()
      ..moveTo(44.6, 46)
      ..lineTo(44.2, 58.4)
      ..quadraticBezierTo(50, 62.5, 55.8, 58.4)
      ..lineTo(55.4, 46)
      ..close();
    canvas.drawPath(cuello, _relleno(_piel));
    // La sombra de la barbilla.
    canvas.drawPath(
      Path()
        ..moveTo(44.5, 49)
        ..quadraticBezierTo(50, 54.5, 55.5, 49)
        ..lineTo(55.4, 46)
        ..lineTo(44.6, 46)
        ..close(),
      _relleno(_pielSombra.withValues(alpha: .75)),
    );
    final borde = _trazo(_contorno, .9);
    canvas.drawLine(const Offset(44.6, 47), const Offset(44.2, 58.4), borde);
    canvas.drawLine(const Offset(55.4, 47), const Offset(55.8, 58.4), borde);
    // El cuello redondo de la camiseta.
    final ribete = Path()
      ..moveTo(43.2, 57.8)
      ..quadraticBezierTo(50, 64.5, 56.8, 57.8);
    canvas.drawPath(ribete, _trazo(const Color(0xFF93C5FD), 1.6));
    canvas.drawPath(ribete, _trazo(_contorno, .5));
  }

  void _brazo(Canvas canvas) {
    // Del hombro sale al codo y sube hasta la mano, que saluda.
    const hombro = Offset(69, 64);
    final brazo = _unir([
      _tubo(hombro, _codo, 9, 8),
      _tubo(_codo, _muneca, 8, 6.6),
    ]);
    _pintarPiel(canvas, brazo, grosor: .9);
    // El pliegue del codo.
    canvas.drawPath(
      Path()
        ..moveTo(_codo.dx - 2.6, _codo.dy - 1.2)
        ..quadraticBezierTo(
          _codo.dx - .8,
          _codo.dy - 1.8,
          _codo.dx - .2,
          _codo.dy - 3.6,
        ),
      _trazo(_pielSombra, .7),
    );
    canvas.save();
    canvas.translate(_muneca.dx, _muneca.dy + 1.4);
    canvas.rotate(.08);
    _pintarManoAbierta(canvas, 12.5, grosor: .85);
    canvas.restore();
  }

  void _orejas(Canvas canvas) {
    for (final lado in const [-1.0, 1.0]) {
      final x = 50 + lado * 18.4;
      final oreja = Path()
        ..moveTo(x - lado * 1.6, 25.5)
        ..cubicTo(x + lado * 4.4, 23, x + lado * 5.4, 33.5, x + lado * 1.4, 38)
        ..quadraticBezierTo(x, 39.4, x - lado * 1.8, 37.6)
        ..close();
      canvas.drawPath(
        oreja,
        _degradado(oreja.getBounds(), const [_piel, _pielSombra]),
      );
      canvas.drawPath(oreja, _trazo(_contorno, .95));
      canvas.drawPath(
        Path()
          ..moveTo(x + lado * .4, 28)
          ..quadraticBezierTo(x + lado * 3, 30.5, x + lado * .6, 35),
        _trazo(_pielSombra, .9),
      );
    }
  }

  void _cara(Canvas canvas) {
    final cara = Path()
      ..moveTo(50, 9)
      ..cubicTo(61.5, 9, 67.5, 17.5, 67.5, 29.5)
      ..cubicTo(67.5, 41, 60, 50, 50, 50.4)
      ..cubicTo(40, 50, 32.5, 41, 32.5, 29.5)
      ..cubicTo(32.5, 17.5, 38.5, 9, 50, 9)
      ..close();
    canvas.drawPath(
      cara,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.2, -.25),
          radius: .95,
          colors: [_pielLuz, _piel, _pielSombra],
          stops: [0, .62, 1],
        ).createShader(cara.getBounds()),
    );
    canvas.drawPath(cara, _trazo(_contorno, 1));
    // Mofletes.
    for (final x in const [38.8, 61.2]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 38.6), width: 6, height: 3.6),
        _relleno(const Color(0x4DF87171)),
      );
    }
    // El pelo: un casco con flequillo de mechones que deja ver la frente.
    final pelo = Path()
      ..moveTo(32, 31)
      ..cubicTo(28.5, 12, 38, 4.6, 50.5, 4.6)
      ..cubicTo(63, 4.6, 71.5, 12.5, 68, 31)
      ..quadraticBezierTo(67.4, 22.5, 63.6, 18.4)
      ..quadraticBezierTo(61.8, 22.6, 57.8, 21.6)
      ..quadraticBezierTo(55.4, 17.6, 54.2, 16.6)
      ..quadraticBezierTo(51.4, 22.4, 45.8, 21.4)
      ..quadraticBezierTo(43.2, 18.6, 42.6, 17)
      ..quadraticBezierTo(39.4, 22.6, 36.6, 20.4)
      ..quadraticBezierTo(33.4, 23.5, 32, 31)
      ..close();
    canvas.drawPath(
      pelo,
      _degradado(pelo.getBounds(), const [
        Color(0xFFA0683A),
        _pelo,
        _peloOscuro,
      ]),
    );
    canvas.drawPath(pelo, _trazo(_peloOscuro, .9));
    // Mechones y brillo.
    final mechon = _trazo(_peloOscuro, .6);
    for (final p in [
      Path()
        ..moveTo(45, 8)
        ..quadraticBezierTo(41, 12, 40.5, 17.5),
      Path()
        ..moveTo(53, 7.4)
        ..quadraticBezierTo(55.6, 11, 56.4, 16),
      Path()
        ..moveTo(62, 10.5)
        ..quadraticBezierTo(64.6, 14, 65.4, 19.5),
    ]) {
      canvas.drawPath(p, mechon);
    }
    canvas.drawPath(
      Path()
        ..moveTo(40, 9.6)
        ..quadraticBezierTo(45, 6.8, 50, 6.8),
      _trazo(const Color(0x66FFFFFF), 1.3),
    );
    // El remolino de arriba.
    canvas.drawPath(
      Path()
        ..moveTo(50, 4.8)
        ..quadraticBezierTo(51, 1.6, 54, 2.4),
      _trazo(_peloOscuro, 1),
    );
  }

  void _ojos(Canvas canvas) {
    for (final x in const [43.4, 56.6]) {
      final dentro = x < 50 ? 1.0 : -1.0;
      // La ceja, un poco arqueada.
      canvas.drawPath(
        Path()
          ..moveTo(x - 3.6, 24.8 + dentro * .4)
          ..quadraticBezierTo(x, 22.8, x + 3.6, 24.8 - dentro * .4),
        _trazo(_peloOscuro, 1.25),
      );
      final ojo = Rect.fromCenter(
        center: Offset(x, 30),
        width: 6.6,
        height: 6.4,
      );
      canvas.drawOval(ojo, _relleno(Colors.white));
      canvas.save();
      canvas.clipPath(Path()..addOval(ojo));
      canvas.drawCircle(
        Offset(x, 30.5),
        2.5,
        _relleno(const Color(0xFF7C4A1E)),
      );
      canvas.drawCircle(
        Offset(x, 30.5),
        1.35,
        _relleno(const Color(0xFF1F130A)),
      );
      canvas.restore();
      canvas.drawCircle(Offset(x + .9, 29.5), .75, _relleno(Colors.white));
      canvas.drawCircle(Offset(x - .8, 31.4), .35, _relleno(Colors.white));
      // El párpado de arriba, con una pestaña hacia fuera.
      canvas.drawArc(
        ojo,
        math.pi * 1.08,
        math.pi * .84,
        false,
        _trazo(_contorno, 1.1),
      );
      canvas.drawLine(
        Offset(x - dentro * 3.1, 28.6),
        Offset(x - dentro * 4.2, 27.6),
        _trazo(_contorno, .8),
      );
    }
  }

  void _antifaz(Canvas canvas) {
    // La cinta rodea la cabeza por encima de las orejas.
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(50 + lado * 13, 29.4),
        Offset(50 + lado * 17.6, 28.4),
        _trazo(const Color(0xFF1E3A8A), 2.4),
      );
    }
    final mascara = Path()
      ..moveTo(35.4, 29)
      ..cubicTo(35.4, 23.4, 47, 23.2, 50, 26.2)
      ..cubicTo(53, 23.2, 64.6, 23.4, 64.6, 29)
      ..cubicTo(64.6, 36, 55, 36.8, 50, 33.6)
      ..cubicTo(45, 36.8, 35.4, 36, 35.4, 29)
      ..close();
    canvas.drawPath(
      mascara,
      _degradado(mascara.getBounds(), const [
        Color(0xFF3B5BDB),
        Color(0xFF1E3A8A),
      ]),
    );
    canvas.drawPath(mascara, _trazo(const Color(0xFF172554), 1));
    canvas.drawPath(
      Path()
        ..moveTo(38, 26.6)
        ..quadraticBezierTo(42, 24.6, 46.5, 25.6),
      _trazo(const Color(0x66BFDBFE), .8),
    );
    for (final c in const [Offset(42.6, 29.4), Offset(57.4, 29.4)]) {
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
    // Solo la punta: una curva y las dos aletas.
    canvas.drawPath(
      Path()
        ..moveTo(47.6, 37.6)
        ..quadraticBezierTo(50, 39.4, 52.4, 37.6),
      _trazo(_contorno, .95),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 35.6), width: 3, height: 3.4),
      _relleno(const Color(0x40FFFFFF)),
    );
  }

  void _boca(Canvas canvas) {
    if (mordiendo) {
      final boca = Path()
        ..moveTo(45, 42.6)
        ..quadraticBezierTo(50, 41.2, 55, 42.6)
        ..quadraticBezierTo(55.4, 48.4, 50, 48.6)
        ..quadraticBezierTo(44.6, 48.4, 45, 42.6)
        ..close();
      canvas.drawPath(boca, _relleno(const Color(0xFF7F1D1D)));
      canvas.save();
      canvas.clipPath(boca);
      canvas.drawRect(
        const Rect.fromLTWH(44, 41, 12, 2.8),
        _relleno(Colors.white),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 48), width: 7, height: 3.6),
        _relleno(const Color(0xFFF87171)),
      );
      canvas.restore();
      canvas.drawPath(boca, _trazo(_contorno, .95));
      return;
    }
    final sonrisa = Path()
      ..moveTo(44.6, 42.4)
      ..quadraticBezierTo(50, 44.2, 55.4, 42.4)
      ..quadraticBezierTo(54.4, 47.8, 50, 47.8)
      ..quadraticBezierTo(45.6, 47.8, 44.6, 42.4)
      ..close();
    canvas.drawPath(sonrisa, _relleno(const Color(0xFF9F1D1D)));
    canvas.save();
    canvas.clipPath(sonrisa);
    canvas.drawRect(
      const Rect.fromLTWH(44, 41.5, 12, 2.9),
      _relleno(Colors.white),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 48.2), width: 6.4, height: 3.4),
      _relleno(const Color(0xFFF87171)),
    );
    canvas.restore();
    canvas.drawPath(sonrisa, _trazo(_contorno, .95));
  }

  /// Una pinza de tender de madera, cerrada sobre la nariz.
  void _pinzaEnLaNariz(Canvas canvas) {
    canvas.save();
    canvas.translate(50.2, 37);
    canvas.rotate(.5);
    PintorPinza.pintarPinza(canvas, largo: 14, ancho: 2.5, abierta: 0);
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

    // Tu mano espera abajo: el índice pasa por detrás de la regla.
    final tuya = Offset(83, dedos + 3.8);
    _indice(canvas, tuya, cerrados ? 40 : 37.5, 0);

    // La mano de arriba: su índice también va por detrás.
    final abierta = soltada ? 3.2 : 0.0;
    const suya = Offset(84, 23.4);
    _indice(canvas, suya, 39, -abierta);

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

    // Lo que queda por delante de la regla: la palma, los dedos doblados y
    // el pulgar. Al soltar, el pulgar de arriba se aparta.
    _manoDelante(
      canvas,
      suya,
      puntaPulgar: soltada ? 60.5 : 51.5,
      bajaPulgar: soltada ? 7 : 0,
      manga: const Color(0xFF16A34A),
      mangaSombra: const Color(0xFF15803D),
    );
    // Tu pulgar se cierra sobre la regla al atraparla.
    _manoDelante(
      canvas,
      tuya,
      puntaPulgar: cerrados ? 51 : 59.5,
      bajaPulgar: cerrados ? 0 : 7.4,
      manga: _camiseta,
      mangaSombra: _camisetaSombra,
    );

    // La altura de tus dedos.
    final guia = _trazo(const Color(0x88DC2626), .5);
    for (var x = 4.0; x < 30; x += 3) {
      canvas.drawLine(Offset(x, dedos), Offset(x + 1.6, dedos), guia);
    }
    canvas.restore();
  }

  /// El índice, estirado hacia la izquierda desde la mano que tiene la
  /// muñeca en [muneca], hasta [punta] (x). [sube] lo aparta hacia arriba.
  void _indice(Canvas canvas, Offset muneca, double punta, double sube) {
    final dedo = _tubo(
      muneca + Offset(-13, -5.6 + sube),
      Offset(punta + 2.4, muneca.dy - 5.4 + sube),
      5.4,
      4.6,
    );
    _pintarPiel(canvas, dedo, grosor: .8);
    // La uña, en la punta.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(punta + .6, muneca.dy - 7.3 + sube, 3.6, 2),
        const Radius.circular(1),
      ),
      _relleno(const Color(0xFFFDE4D2)),
    );
    // Los pliegues de los nudillos.
    for (final x in const [-21.0, -29.0]) {
      if (muneca.dx + x < punta + 5) continue;
      canvas.drawLine(
        Offset(muneca.dx + x, muneca.dy - 3.6 + sube),
        Offset(muneca.dx + x + .6, muneca.dy - 2.4 + sube),
        _trazo(_pielSombra, .6),
      );
    }
  }

  /// La palma con los dedos doblados, el pulgar y la manga de la mano que
  /// tiene la muñeca en [muneca].
  void _manoDelante(
    Canvas canvas,
    Offset muneca, {
    required double puntaPulgar,
    required double bajaPulgar,
    required Color manga,
    required Color mangaSombra,
  }) {
    final m = muneca;
    final palma = _unir([
      Path()..addRRect(
        RRect.fromLTRBAndCorners(
          m.dx - 18.5,
          m.dy - 9,
          m.dx + 2,
          m.dy + 10.5,
          topLeft: const Radius.circular(5),
          bottomLeft: const Radius.circular(7),
          topRight: const Radius.circular(2),
          bottomRight: const Radius.circular(2),
        ),
      ),
      // Los tres dedos doblados, recogidos contra la palma.
      for (final (dy, r) in const [(-1.4, 3.1), (3.4, 3.0), (7.8, 2.7)])
        Path()..addOval(
          Rect.fromCircle(center: Offset(m.dx - 18.8, m.dy + dy), radius: r),
        ),
    ]);
    _pintarPiel(canvas, palma, grosor: .85);
    for (final dy in const [.9, 5.6]) {
      canvas.drawLine(
        Offset(m.dx - 21.6, m.dy + dy),
        Offset(m.dx - 18, m.dy + dy),
        _trazo(_pielSombra, .6),
      );
    }
    // El pulgar, por delante.
    final base = m + const Offset(-7, 7.4);
    final punta = Offset(puntaPulgar + 2.6, m.dy + 1.2 + bajaPulgar);
    final pulgar = _tubo(base, punta, 6.2, 5.2);
    _pintarPiel(canvas, pulgar, grosor: .85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(puntaPulgar + .6, punta.dy - 2.3, 3.8, 2.2),
        const Radius.circular(1.1),
      ),
      _relleno(const Color(0xFFFDE4D2)),
    );
    // La manga, con su puño.
    final tela = RRect.fromLTRBAndCorners(
      m.dx,
      m.dy - 11.5,
      m.dx + 20,
      m.dy + 13,
      topLeft: const Radius.circular(3),
      bottomLeft: const Radius.circular(3),
    );
    canvas.drawRRect(tela, _degradado(tela.outerRect, [manga, mangaSombra]));
    canvas.drawRRect(tela, _trazo(_contorno, .85));
    canvas.drawLine(
      Offset(m.dx + 3.4, m.dy - 11),
      Offset(m.dx + 3.4, m.dy + 12.5),
      _trazo(mangaSombra, .9),
    );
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
  'palma': Offset(79, 29.5),
  'yema': Offset(95, 27),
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
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, alto));

    // El cuerpo de una pieza: la espalda, el brazo que cuelga y el que se
    // estira con la mano abierta, la palma hacia arriba.
    final espalda = Path()
      ..moveTo(23, 19.5)
      ..lineTo(31, 19.5)
      ..quadraticBezierTo(33, 22.4, 38.5, 23)
      ..quadraticBezierTo(43, 24, 43, 29)
      ..quadraticBezierTo(41.6, 36, 40.6, 42)
      ..quadraticBezierTo(39.8, 50, 40.6, 60)
      ..lineTo(13.4, 60)
      ..quadraticBezierTo(14.2, 50, 13.4, 42)
      ..quadraticBezierTo(12.4, 36, 11, 29)
      ..quadraticBezierTo(11, 24, 15.5, 23)
      ..quadraticBezierTo(21, 22.4, 23, 19.5)
      ..close();
    final cuerpo = _unir([
      espalda,
      // El brazo que cuelga, con la mano.
      _tubo(const Offset(14, 27), const Offset(10.6, 42), 7.4, 6.4),
      _tubo(const Offset(10.6, 42), const Offset(10, 52), 6.4, 5.6),
      Path()..addOval(
        Rect.fromCenter(center: const Offset(10, 54.6), width: 6.4, height: 8),
      ),
      // El brazo estirado: hombro, codo y antebrazo.
      _tubo(const Offset(38, 26.6), const Offset(56, 29.2), 8.6, 7.4),
      _tubo(const Offset(56, 29.2), const Offset(73, 29.8), 7.4, 6.2),
      // La mano, de lado: la palma, los dedos juntos y el pulgar.
      _tubo(const Offset(72, 30), const Offset(82, 29.4), 7.6, 7),
      _tubo(const Offset(81, 28.1), const Offset(96.4, 27.2), 3.6, 3.2),
      _tubo(const Offset(81, 30.9), const Offset(94.6, 30.6), 3.6, 3.2),
      _tubo(const Offset(76, 27.6), const Offset(79.6, 23.2), 3.6, 3.2),
    ]);
    canvas.drawPath(
      cuerpo,
      _degradado(const Rect.fromLTWH(0, 15, 100, 50), const [
        _pielLuz,
        _piel,
        _pielSombra,
      ]),
    );
    canvas.drawPath(cuerpo, _trazo(_contorno, .85));
    final pliegue = _trazo(_pielSombra, .6);
    // Los dedos, los nudillos y el codo.
    canvas.drawLine(const Offset(84, 29.5), const Offset(94, 29.1), pliegue);
    canvas.drawPath(
      Path()
        ..moveTo(78.4, 31.6)
        ..quadraticBezierTo(80.6, 30.4, 81, 28.4),
      pliegue,
    );
    canvas.drawLine(const Offset(55, 32.2), const Offset(57.4, 31), pliegue);
    canvas.drawPath(
      Path()
        ..moveTo(7.8, 55.6)
        ..quadraticBezierTo(10, 57, 12.2, 55.6),
      pliegue,
    );
    // Los omóplatos y la columna.
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(27 + lado * 4.4, 27)
          ..quadraticBezierTo(27 + lado * 11, 27.6, 27 + lado * 9.4, 36.4)
          ..quadraticBezierTo(27 + lado * 7, 38.6, 27 + lado * 4.6, 37.6),
        _trazo(_pielSombra, .75),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(27, 24)
        ..quadraticBezierTo(27.6, 40, 27, 58),
      _trazo(_pielSombra.withValues(alpha: .8), .7),
    );

    // El pantalón corto, con su goma.
    final pantalon = Path()
      ..moveTo(13.4, 57)
      ..lineTo(40.6, 57)
      ..lineTo(41.6, 64.5)
      ..lineTo(12.4, 64.5)
      ..close();
    canvas.drawPath(
      pantalon,
      _degradado(pantalon.getBounds(), const [
        Color(0xFF22C55E),
        Color(0xFF15803D),
      ]),
    );
    canvas.drawPath(pantalon, _trazo(_contorno, .85));
    canvas.drawLine(
      const Offset(13.6, 59),
      const Offset(40.6, 59),
      _trazo(const Color(0xFF166534), .6),
    );

    // La cabeza de espaldas: la nuca, las orejas y el pelo con su remolino.
    final nuca = Path()
      ..moveTo(23.2, 14)
      ..lineTo(23, 21)
      ..quadraticBezierTo(27, 22.6, 31, 21)
      ..lineTo(30.8, 14)
      ..close();
    canvas.drawPath(nuca, _relleno(_piel));
    canvas.drawPath(nuca, _trazo(_contorno, .75));
    for (final lado in const [-1.0, 1.0]) {
      final oreja = Rect.fromCenter(
        center: Offset(27 + lado * 8.6, 11.6),
        width: 3.6,
        height: 6,
      );
      canvas.drawOval(oreja, _degradado(oreja, const [_piel, _pielSombra]));
      canvas.drawOval(oreja, _trazo(_contorno, .7));
    }
    final pelo = Path()
      ..moveTo(18.6, 13)
      ..cubicTo(17, 2.6, 37, 2.6, 35.4, 13)
      ..quadraticBezierTo(35, 16.4, 32.4, 17.6)
      ..quadraticBezierTo(31, 16.4, 29.6, 17.8)
      ..quadraticBezierTo(28.4, 16.6, 27, 18)
      ..quadraticBezierTo(25.6, 16.6, 24.4, 17.8)
      ..quadraticBezierTo(23, 16.4, 21.6, 17.6)
      ..quadraticBezierTo(19, 16.4, 18.6, 13)
      ..close();
    canvas.drawPath(
      pelo,
      _degradado(pelo.getBounds(), const [
        Color(0xFFA0683A),
        _pelo,
        _peloOscuro,
      ]),
    );
    canvas.drawPath(pelo, _trazo(_peloOscuro, .75));
    final mechon = _trazo(_peloOscuro, .5);
    for (final (a, b, c) in const [
      (Offset(27.6, 7.4), Offset(23, 9), Offset(21.4, 14.6)),
      (Offset(27.6, 7.4), Offset(26.6, 11.6), Offset(26.4, 16.4)),
      (Offset(27.6, 7.4), Offset(32, 9.6), Offset(32.6, 15)),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(b.dx, b.dy, c.dx, c.dy),
        mechon,
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(27.6, 7.4), radius: 1.6),
      0,
      math.pi * 1.6,
      false,
      mechon,
    );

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
  'ojo': Offset(53.2, 18),
  'cerebro': Offset(48, 9.6),
  'medula': Offset(48, 46),
  'musculo': Offset(69.6, 46.6),
  'piel': Offset(83.4, 87),
};

const _hombroNervios = Offset(62.5, 37);
const _codoNervios = Offset(75.5, 59);
const _munecaNervios = Offset(81, 77.5);

/// Por dónde va el aviso de un sitio al siguiente.
List<Offset> tramoNervios(String desde, String hasta) {
  const cuello = Offset(48, 28);
  return switch ((desde, hasta)) {
    ('ojo', 'cerebro') => const [
      Offset(53.2, 18),
      Offset(52, 13.4),
      Offset(48, 9.6),
    ],
    ('cerebro', 'medula') => const [Offset(48, 9.6), cuello, Offset(48, 46)],
    ('medula', 'musculo') => const [
      Offset(48, 46),
      Offset(48, 38),
      _hombroNervios,
      Offset(69.6, 46.6),
    ],
    ('piel', 'medula') => const [
      Offset(83.4, 87),
      _munecaNervios,
      _codoNervios,
      _hombroNervios,
      Offset(48, 38),
      Offset(48, 46),
    ],
    _ => [sitiosNervios[desde]!, sitiosNervios[hasta]!],
  };
}

/// Un niño de frente con su sistema nervioso a la vista: el cerebro, la
/// médula espinal dentro de la columna, los nervios, el ojo, el músculo del
/// brazo y la piel de la mano.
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

    _cuerpo(canvas);
    _cara(canvas);
    _dentro(canvas);
    _estimulo(canvas);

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

  void _cuerpo(Canvas canvas) {
    final tronco = Path()
      ..moveTo(44.4, 31)
      ..quadraticBezierTo(43.8, 33.4, 38, 34.2)
      ..quadraticBezierTo(32, 35, 32, 40)
      ..quadraticBezierTo(33.6, 52, 35.6, 62)
      ..quadraticBezierTo(36.4, 70, 36, 78)
      ..lineTo(60, 78)
      ..quadraticBezierTo(59.6, 70, 60.4, 62)
      ..quadraticBezierTo(62.4, 52, 64, 40)
      ..quadraticBezierTo(64, 35, 58, 34.2)
      ..quadraticBezierTo(52.2, 33.4, 51.6, 31)
      ..close();
    final cuerpo = _unir([
      tronco,
      Path()..addRect(const Rect.fromLTRB(44.4, 26, 51.6, 32)),
      // El brazo que cuelga, con su mano.
      _tubo(const Offset(34, 38), const Offset(30.4, 58), 6.8, 6),
      _tubo(const Offset(30.4, 58), const Offset(29.4, 75), 6, 5.2),
      Path()..addOval(
        Rect.fromCenter(
          center: const Offset(29.2, 78.6),
          width: 6,
          height: 7.6,
        ),
      ),
      // El brazo que baja hacia la cazuela.
      _tubo(_hombroNervios, _codoNervios, 7, 6.2),
      _tubo(_codoNervios, _munecaNervios, 6.2, 5.4),
      // Las piernas.
      _tubo(const Offset(42.4, 80), const Offset(42, 102), 7.6, 6.4),
      _tubo(const Offset(53.6, 80), const Offset(54, 102), 7.6, 6.4),
    ]);
    canvas.drawPath(
      cuerpo,
      _degradado(cuerpo.getBounds(), const [_pielLuz, _piel, _pielSombra]),
    );
    canvas.drawPath(cuerpo, _trazo(_contorno, .85));
    // La mano que va a tocar, abierta, con los dedos hacia abajo.
    canvas.save();
    canvas.translate(_munecaNervios.dx, _munecaNervios.dy - 1);
    canvas.rotate(math.pi - .22);
    _pintarManoAbierta(canvas, 7.6, grosor: .75);
    canvas.restore();
    // El pantalón corto y las zapatillas.
    final pantalon = Path()
      ..moveTo(36.2, 72)
      ..lineTo(59.8, 72)
      ..lineTo(60.6, 86)
      ..lineTo(49.6, 86)
      ..lineTo(48, 79)
      ..lineTo(46.4, 86)
      ..lineTo(35.4, 86)
      ..close();
    canvas.drawPath(
      pantalon,
      _degradado(pantalon.getBounds(), const [_camiseta, _camisetaSombra]),
    );
    canvas.drawPath(pantalon, _trazo(_contorno, .85));
    // Las zapatillas apuntan hacia fuera.
    for (final (x, d) in const [(42.0, -1.0), (54.0, 1.0)]) {
      final zapatilla = Path()
        ..moveTo(x - d * 4.6, 108)
        ..lineTo(x - d * 4.4, 102.6)
        ..quadraticBezierTo(x, 100.6, x + d * 4.4, 102.6)
        ..quadraticBezierTo(x + d * 7.6, 104.4, x + d * 7.2, 108)
        ..close();
      canvas.drawPath(zapatilla, _relleno(const Color(0xFFEF4444)));
      canvas.drawPath(zapatilla, _trazo(_contorno, .8));
    }
  }

  void _cara(Canvas canvas) {
    for (final lado in const [-1.0, 1.0]) {
      final oreja = Rect.fromCenter(
        center: Offset(48 + lado * 12.6, 17.4),
        width: 4.2,
        height: 7,
      );
      canvas.drawOval(oreja, _degradado(oreja, const [_piel, _pielSombra]));
      canvas.drawOval(oreja, _trazo(_contorno, .75));
    }
    const cabeza = Rect.fromLTRB(35.6, 1.6, 60.4, 29);
    canvas.drawOval(
      cabeza,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.2, -.2),
          colors: [_pielLuz, _piel, _pielSombra],
          stops: [0, .65, 1],
        ).createShader(cabeza),
    );
    canvas.drawOval(cabeza, _trazo(_contorno, .85));
    // El pelo, solo por detrás y a los lados, para dejar ver el cerebro.
    canvas.drawArc(
      cabeza.deflate(.9),
      math.pi * .92,
      math.pi * 1.16,
      false,
      _trazo(_pelo, 1.8),
    );
    for (final x in const [43.0, 53.4]) {
      final ojo = Rect.fromCenter(center: Offset(x, 18), width: 4.2, height: 4);
      canvas.drawOval(ojo, _relleno(Colors.white));
      canvas.drawCircle(
        Offset(x, 18.3),
        1.4,
        _relleno(const Color(0xFF7C4A1E)),
      );
      canvas.drawCircle(Offset(x, 18.3), .7, _relleno(const Color(0xFF1F130A)));
      canvas.drawCircle(Offset(x + .5, 17.7), .35, _relleno(Colors.white));
      canvas.drawArc(
        ojo,
        math.pi * 1.1,
        math.pi * .8,
        false,
        _trazo(_contorno, .7),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(47, 21.6)
        ..quadraticBezierTo(48.2, 22.6, 49.4, 21.6),
      _trazo(_contorno, .6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(45.2, 24.4)
        ..quadraticBezierTo(48.2, 26.6, 51.2, 24.4),
      _trazo(_contorno, .75),
    );
    for (final x in const [40.6, 55.8]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 22.4), width: 3.4, height: 2),
        _relleno(const Color(0x4DF87171)),
      );
    }
  }

  /// El cerebro, la columna con la médula, los nervios y el músculo.
  void _dentro(Canvas canvas) {
    final cerebro = Path()
      ..moveTo(39, 12)
      ..cubicTo(37.6, 4.6, 45, 3, 48, 4.4)
      ..cubicTo(51, 3, 58.4, 4.6, 57, 12)
      ..cubicTo(56.6, 15.4, 52, 15.8, 50, 14.6)
      ..quadraticBezierTo(48, 16.2, 46, 14.6)
      ..cubicTo(44, 15.8, 39.4, 15.4, 39, 12)
      ..close();
    canvas.drawPath(
      cerebro,
      _degradado(cerebro.getBounds(), const [
        Color(0xFFFBCFE8),
        Color(0xFFF472B6),
      ]),
    );
    canvas.drawPath(cerebro, _trazo(const Color(0xFFBE185D), .7));
    final surco = _trazo(const Color(0xFFDB2777), .5);
    canvas.drawLine(const Offset(48, 4.8), const Offset(48, 13.6), surco);
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(48 + lado * 1.6, 7)
          ..quadraticBezierTo(48 + lado * 4, 5.4, 48 + lado * 5, 8)
          ..quadraticBezierTo(48 + lado * 6, 10.6, 48 + lado * 8.4, 9),
        surco,
      );
      canvas.drawPath(
        Path()
          ..moveTo(48 + lado * 2, 11.6)
          ..quadraticBezierTo(48 + lado * 4.4, 10, 48 + lado * 6.4, 12.6),
        surco,
      );
    }

    // La columna, con sus vértebras, y la médula espinal por dentro.
    for (var y = 31.0; y < 78; y += 3.6) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(48, y), width: 5.6, height: 2.6),
          const Radius.circular(1.2),
        ),
        _relleno(const Color(0xCCF5F5F4)),
      );
    }
    canvas.drawLine(
      const Offset(48, 28.6),
      const Offset(48, 77),
      _trazo(const Color(0xFFF59E0B), 2.4),
    );

    // El músculo del brazo, con sus fibras.
    final eje = (_codoNervios - _hombroNervios).direction;
    canvas.save();
    canvas.translate(
      sitiosNervios['musculo']!.dx,
      sitiosNervios['musculo']!.dy,
    );
    canvas.rotate(eje);
    final musculo = Rect.fromCenter(
      center: Offset.zero,
      width: 15,
      height: 5.6,
    );
    canvas.drawOval(
      musculo,
      _degradado(musculo, const [Color(0xFFFCA5A5), Color(0xFFDC2626)]),
    );
    canvas.drawOval(musculo, _trazo(const Color(0xFF991B1B), .6));
    for (final dy in const [-1.2, 0.0, 1.2]) {
      canvas.drawLine(
        Offset(-5, dy),
        Offset(5, dy),
        _trazo(const Color(0x66991B1B), .35),
      );
    }
    canvas.restore();

    // Los nervios: los del camino, más gruesos, y algunas ramas.
    final rama = _trazo(const Color(0x99EAB308), .6);
    for (final camino in const [
      [Offset(48, 38), Offset(34.4, 38.6), Offset(30.4, 58), Offset(29.4, 76)],
      [Offset(48, 77), Offset(42.4, 82), Offset(42.2, 101)],
      [Offset(48, 77), Offset(53.6, 82), Offset(53.8, 101)],
    ]) {
      canvas.drawPath(_linea(camino), rama);
    }
    for (final y in const [50.0, 58.0, 66.0]) {
      for (final lado in const [-1.0, 1.0]) {
        canvas.drawLine(Offset(48, y), Offset(48 + lado * 9, y + 3), rama);
      }
    }
    final nervio = _trazo(const Color(0xFFEAB308), 1.1);
    for (final (a, b) in const [
      ('ojo', 'cerebro'),
      ('medula', 'musculo'),
      ('piel', 'medula'),
    ]) {
      canvas.drawPath(_linea(tramoNervios(a, b)), nervio);
    }
    // Del cerebro baja a la médula por detrás de la cara.
    for (var y = 15.6; y < 28; y += 2.4) {
      canvas.drawLine(
        Offset(48, y),
        Offset(48, y + 1.2),
        _trazo(const Color(0xAAF59E0B), 1),
      );
    }
  }

  void _estimulo(Canvas canvas) {
    if (estimulo == 'regla') {
      // La regla que cae delante de los ojos.
      const regla = Rect.fromLTWH(68, 4, 5.4, 27);
      canvas.drawRRect(
        RRect.fromRectAndRadius(regla, const Radius.circular(.8)),
        _degradado(regla, const [Color(0xFFFFF3B0), Color(0xFFFCD34D)]),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(regla, const Radius.circular(.8)),
        _trazo(const Color(0xFFB45309), .6),
      );
      for (var y = 6.5; y < 31; y += 2.5) {
        canvas.drawLine(
          Offset(68, y),
          Offset(y % 5 < 1 ? 71 : 70, y),
          _trazo(const Color(0xFF78350F), .4),
        );
      }
      for (final x in const [65.6, 75.8]) {
        canvas.drawLine(
          Offset(x, 24),
          Offset(x, 31),
          _trazo(const Color(0x8894A3B8), .7),
        );
      }
    } else if (estimulo == 'cazuela') {
      final olla = Path()
        ..moveTo(70, 95)
        ..lineTo(97, 95)
        ..lineTo(95, 106)
        ..quadraticBezierTo(83.5, 109, 72, 106)
        ..close();
      canvas.drawPath(
        olla,
        _degradado(olla.getBounds(), const [
          Color(0xFFEF4444),
          Color(0xFF991B1B),
        ]),
      );
      canvas.drawPath(olla, _trazo(const Color(0xFF7F1D1D), .7));
      // Las asas y el borde.
      for (final x in const [67.6, 99.4]) {
        canvas.drawLine(
          Offset(x, 97.6),
          Offset(x + (x < 80 ? 3 : -3), 97.6),
          _trazo(const Color(0xFF7F1D1D), 1.6),
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(68.6, 93.4, 30, 3),
          const Radius.circular(1.5),
        ),
        _relleno(const Color(0xFF7F1D1D)),
      );
      for (final x in const [76.0, 91.0]) {
        final vapor = Path()
          ..moveTo(x, 92)
          ..quadraticBezierTo(x - 2, 89.5, x, 87.5)
          ..quadraticBezierTo(x + 2, 85.5, x, 83.5);
        canvas.drawPath(vapor, _trazo(const Color(0x99F97316), 1));
      }
    }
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
