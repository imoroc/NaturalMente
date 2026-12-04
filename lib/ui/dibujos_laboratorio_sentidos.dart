import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Los cinco sentidos», hechos con código sobre una
// rejilla de 100 de ancho (s = ancho / 100). Ver
// docs/ilustraciones-pendientes.md.

const _piel = Color(0xFFF5C9A3);
const _pielOscura = Color(0xFFD99C72);
const _pelo = Color(0xFF7A4A24);
const _contorno = Color(0xFF5B3A1E);
const _camiseta = Color(0xFF4F9DDE);
const _brillo = Color(0xFFFACC15);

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
    this.encendida,
    this.t = 0,
  });

  static const alto = 80.0;

  final bool antifaz;
  final bool pinza;

  /// La parte que se ilumina al notar algo.
  final String? encendida;

  /// Cómo va lo que se nota, de 0 a 1.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    final trazo = Paint()
      ..color = _contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final relleno = Paint();

    // Hombros y camiseta.
    final cuerpo = Path()
      ..moveTo(24, 80)
      ..quadraticBezierTo(26, 62, 42, 59)
      ..lineTo(58, 59)
      ..quadraticBezierTo(74, 62, 76, 80)
      ..close();
    canvas.drawPath(cuerpo, relleno..color = _camiseta);
    canvas.drawPath(cuerpo, trazo);
    // Cuello.
    canvas.drawRect(
      const Rect.fromLTWH(45, 52, 10, 8),
      relleno..color = _pielOscura,
    );

    // El brazo levantado y la mano abierta.
    final brazo = Paint()
      ..color = _camiseta
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(70, 66), const Offset(84, 60), brazo);
    _mano(canvas, const Offset(87, 50), trazo);

    // Orejas.
    for (final x in [27.0, 73.0]) {
      final oreja = Rect.fromCenter(
        center: Offset(x, 37),
        width: 9,
        height: 14,
      );
      canvas.drawOval(oreja, relleno..color = _piel);
      canvas.drawOval(oreja, trazo);
      canvas.drawArc(
        oreja.deflate(2.5),
        x < 50 ? math.pi * .6 : -math.pi * .4,
        math.pi * .8,
        false,
        trazo..strokeWidth = .8,
      );
      trazo.strokeWidth = 1.1;
    }

    // Cara.
    const cara = Rect.fromLTWH(29, 13, 42, 44);
    canvas.drawOval(cara, relleno..color = _piel);
    canvas.drawOval(cara, trazo);
    // Pelo.
    final pelo = Path()
      ..moveTo(29.5, 30)
      ..quadraticBezierTo(28, 10, 50, 10)
      ..quadraticBezierTo(72, 10, 70.5, 30)
      ..quadraticBezierTo(62, 20, 52, 22)
      ..quadraticBezierTo(40, 19, 29.5, 30)
      ..close();
    canvas.drawPath(pelo, relleno..color = _pelo);

    // Ojos.
    if (!antifaz) {
      for (final x in [42.0, 58.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 31), width: 7, height: 6),
          relleno..color = Colors.white,
        );
        canvas.drawCircle(Offset(x, 31.4), 2, relleno..color = _contorno);
      }
    }
    // Nariz.
    final nariz = Path()
      ..moveTo(50, 35)
      ..quadraticBezierTo(47, 41, 50, 42)
      ..quadraticBezierTo(53, 42, 52.5, 40.5);
    canvas.drawPath(nariz, trazo);
    // Boca sonriente.
    final boca = Path()
      ..moveTo(44, 47)
      ..quadraticBezierTo(50, 52, 56, 47);
    canvas.drawPath(boca, trazo..strokeWidth = 1.4);
    trazo.strokeWidth = 1.1;
    // Mofletes.
    for (final x in [37.0, 63.0]) {
      canvas.drawCircle(
        Offset(x, 42),
        2.6,
        relleno..color = const Color(0x55F87171),
      );
    }

    if (antifaz) {
      final cinta = Paint()
        ..color = const Color(0xFF1E3A8A)
        ..strokeWidth = 2.4;
      canvas.drawLine(const Offset(29, 30), const Offset(71, 30), cinta);
      final mascara = RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 25.5, 32, 11),
        const Radius.circular(5),
      );
      canvas.drawRRect(mascara, relleno..color = const Color(0xFF1E40AF));
      canvas.drawRRect(mascara, trazo);
      // Unas estrellitas para que se vea que es un antifaz de juego.
      for (final p in [const Offset(41, 30), const Offset(59, 30)]) {
        canvas.drawCircle(p, 1.2, relleno..color = const Color(0xFFFDE68A));
      }
    }

    if (pinza) {
      final madera = RRect.fromRectAndRadius(
        const Rect.fromLTWH(46.5, 33.5, 7, 10),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(madera, relleno..color = const Color(0xFFE0B97A));
      canvas.drawRRect(madera, trazo);
      canvas.drawLine(
        const Offset(50, 33.5),
        const Offset(50, 43.5),
        trazo..strokeWidth = .7,
      );
      trazo.strokeWidth = 1.1;
      canvas.drawCircle(
        const Offset(50, 38.5),
        1.4,
        relleno..color = const Color(0xFF9CA3AF),
      );
    }

    // La parte que nota algo se ilumina.
    final parte = encendida;
    if (parte != null && t > 0) {
      final pulso = .5 + .5 * math.sin(t * math.pi * 3);
      final luz = Paint()
        ..color = _brillo.withValues(alpha: .35 + .35 * pulso)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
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

  void _mano(Canvas canvas, Offset c, Paint trazo) {
    final relleno = Paint()..color = _piel;
    final palma = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c + const Offset(0, 4), width: 12, height: 12),
      const Radius.circular(4),
    );
    for (var i = 0; i < 4; i++) {
      final x = c.dx - 4.5 + i * 3;
      final dedo = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 1.3, c.dy - 9 + (i == 0 || i == 3 ? 2 : 0), 2.6, 10),
        const Radius.circular(1.3),
      );
      canvas.drawRRect(dedo, relleno);
      canvas.drawRRect(dedo, trazo..strokeWidth = .8);
    }
    final pulgar = RRect.fromRectAndRadius(
      Rect.fromLTWH(c.dx - 9.5, c.dy + 1, 6, 2.8),
      const Radius.circular(1.4),
    );
    canvas.drawRRect(pulgar, relleno);
    canvas.drawRRect(pulgar, trazo);
    canvas.drawRRect(palma, relleno);
    canvas.drawRRect(palma, trazo..strokeWidth = 1.1);
  }

  @override
  bool shouldRepaint(covariant PintorCabeza old) =>
      old.antifaz != antifaz ||
      old.pinza != pinza ||
      old.encendida != encendida ||
      old.t != t;
}

/// Un trozo de manzana o de patata pelado: los dos parecen iguales.
class PintorTrozo extends CustomPainter {
  const PintorTrozo({this.mordido = false});

  final bool mordido;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // Capa propia: el bocado borra solo el trozo, no lo que hay debajo.
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 100, 100), Paint());
    final cara = Path()
      ..moveTo(20, 40)
      ..lineTo(55, 30)
      ..lineTo(82, 42)
      ..lineTo(82, 74)
      ..lineTo(47, 86)
      ..lineTo(20, 72)
      ..close();
    canvas.drawPath(cara, Paint()..color = const Color(0xFFFFF4D6));
    final arriba = Path()
      ..moveTo(20, 40)
      ..lineTo(55, 30)
      ..lineTo(82, 42)
      ..lineTo(47, 52)
      ..close();
    canvas.drawPath(arriba, Paint()..color = const Color(0xFFFFFBEB));
    final lado = Path()
      ..moveTo(47, 52)
      ..lineTo(82, 42)
      ..lineTo(82, 74)
      ..lineTo(47, 86)
      ..close();
    canvas.drawPath(lado, Paint()..color = const Color(0xFFF7E7B8));
    final trazo = Paint()
      ..color = const Color(0xFFB08D4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(cara, trazo);
    canvas.drawLine(const Offset(47, 52), const Offset(47, 86), trazo);
    canvas.drawLine(const Offset(20, 40), const Offset(47, 52), trazo);
    canvas.drawLine(const Offset(47, 52), const Offset(82, 42), trazo);
    if (mordido) {
      // El bocado: un hueco redondo en la esquina.
      canvas.drawCircle(
        const Offset(80, 40),
        12,
        Paint()..blendMode = BlendMode.clear,
      );
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorTrozo old) => old.mordido != mordido;
}

/// La pinza de tender, para la nariz.
class PintorPinza extends CustomPainter {
  const PintorPinza();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    canvas.rotate(-.5);
    canvas.translate(-20, 30);
    final madera = Paint()..color = const Color(0xFFE0B97A);
    final trazo = Paint()
      ..color = const Color(0xFF8B5E34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final y in [30.0, 46.0]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(14, y, 80, 14),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, madera);
      canvas.drawRRect(r, trazo);
    }
    canvas.drawCircle(
      const Offset(58, 45),
      7,
      Paint()..color = const Color(0xFF9CA3AF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorPinza old) => false;
}

/// La prueba de la regla: la regla cuelga entre tus dedos abiertos y, al
/// caer, el número que queda entre los dedos dice cuánto ha caído.
class PintorRegla extends CustomPainter {
  const PintorRegla({
    required this.caida,
    required this.cerrados,
    this.colorTexto = const Color(0xFF1F2937),
  });

  /// Lo que ha caído, en centímetros (de 0 a [largo]).
  final double caida;

  /// Si los dedos ya se han cerrado sobre la regla.
  final bool cerrados;

  final Color colorTexto;

  static const largo = 30.0;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 150.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // Los dedos están en y = 118; 1 cm de regla son 3,4 puntos.
    const dedos = 118.0;
    const cm = 3.4;
    final cero = dedos - caida * cm;
    final arriba = cero - largo * cm;
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, alto));
    final regla = Rect.fromLTRB(40, arriba, 60, cero + 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(2)),
      Paint()..color = const Color(0xFFFDE68A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(2)),
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
    final marca = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = .5;
    for (var i = 0; i <= largo; i++) {
      final y = cero - i * cm;
      canvas.drawLine(Offset(40, y), Offset(i % 5 == 0 ? 47 : 44, y), marca);
      if (i % 5 == 0) {
        final texto = TextPainter(
          text: TextSpan(
            text: '$i',
            style: const TextStyle(
              fontSize: 5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF78350F),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        texto.paint(canvas, Offset(49, y - texto.height / 2));
      }
    }
    canvas.restore();

    // Pulgar e índice, a cada lado de la regla.
    final dedo = Paint()..color = _piel;
    final borde = Paint()
      ..color = _contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    final hueco = cerrados ? 0.0 : 7.0;
    final izq = RRect.fromRectAndRadius(
      Rect.fromLTWH(22 - hueco + 7, dedos - 4, 11 + (cerrados ? 0 : 0), 8),
      const Radius.circular(4),
    );
    final der = RRect.fromRectAndRadius(
      Rect.fromLTWH(60 + hueco - 7 + 7, dedos - 4, 11, 8),
      const Radius.circular(4),
    );
    final mano = Path()
      ..moveTo(10, alto)
      ..quadraticBezierTo(12, dedos + 8, 26, dedos + 6)
      ..lineTo(74, dedos + 6)
      ..quadraticBezierTo(88, dedos + 8, 90, alto)
      ..close();
    canvas.drawPath(mano, dedo);
    canvas.drawPath(mano, borde);
    for (final d in [izq, der]) {
      canvas.drawRRect(d, dedo);
      canvas.drawRRect(d, borde);
    }
    // La línea de los dedos.
    canvas.drawLine(
      const Offset(14, dedos),
      const Offset(86, dedos),
      Paint()
        ..color = const Color(0x55DC2626)
        ..strokeWidth = .6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorRegla old) =>
      old.caida != caida ||
      old.cerrados != cerrados ||
      old.colorTexto != colorTexto;
}

/// El compás con sus dos puntas separadas [milimetros].
class PintorCompas extends CustomPainter {
  const PintorCompas({required this.milimetros});

  final double milimetros;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // 1 mm son 1,4 puntos, para que 50 mm quepan.
    final medio = milimetros * 1.4 / 2;
    const arriba = Offset(50, 6);
    final izq = Offset(50 - medio, 44);
    final der = Offset(50 + medio, 44);
    final pata = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(arriba, izq, pata);
    canvas.drawLine(arriba, der, pata);
    canvas.drawCircle(arriba, 4, Paint()..color = const Color(0xFF334155));
    for (final p in [izq, der]) {
      canvas.drawCircle(p, 2.2, Paint()..color = const Color(0xFFDC2626));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorCompas old) =>
      old.milimetros != milimetros;
}

/// Una zona de la piel para la prueba del compás, con un punto rojo donde
/// se toca.
class PintorZonaPiel extends CustomPainter {
  const PintorZonaPiel({required this.zona});

  final String zona;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    final piel = Paint()..color = _piel;
    final borde = Paint()
      ..color = _contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;
    final punto = Paint()..color = const Color(0xFFDC2626);
    switch (zona) {
      case 'yema':
        final dedo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(34, 10, 32, 86),
          const Radius.circular(16),
        );
        canvas.drawRRect(dedo, piel);
        canvas.drawRRect(dedo, borde);
        canvas.drawArc(
          const Rect.fromLTWH(40, 14, 20, 16),
          math.pi,
          math.pi,
          false,
          borde..strokeWidth = 1.6,
        );
        canvas.drawCircle(const Offset(50, 22), 5, punto);
      case 'palma':
        final palma = RRect.fromRectAndRadius(
          const Rect.fromLTWH(22, 38, 56, 54),
          const Radius.circular(16),
        );
        for (var i = 0; i < 4; i++) {
          final d = RRect.fromRectAndRadius(
            Rect.fromLTWH(24 + i * 14, i == 0 || i == 3 ? 14 : 6, 11, 40),
            const Radius.circular(6),
          );
          canvas.drawRRect(d, piel);
          canvas.drawRRect(d, borde);
        }
        canvas.drawRRect(palma, piel);
        canvas.drawRRect(palma, borde);
        canvas.drawCircle(const Offset(50, 66), 5, punto);
      case 'brazo':
        final brazo = Path()
          ..moveTo(8, 40)
          ..quadraticBezierTo(50, 28, 92, 42)
          ..lineTo(92, 66)
          ..quadraticBezierTo(50, 74, 8, 62)
          ..close();
        canvas.drawPath(brazo, piel);
        canvas.drawPath(brazo, borde);
        canvas.drawCircle(const Offset(50, 51), 5, punto);
      default:
        // La espalda: hombros y la línea de la columna.
        final espalda = Path()
          ..moveTo(14, 96)
          ..quadraticBezierTo(10, 26, 36, 18)
          ..quadraticBezierTo(50, 26, 64, 18)
          ..quadraticBezierTo(90, 26, 86, 96)
          ..close();
        canvas.drawPath(espalda, piel);
        canvas.drawPath(espalda, borde);
        canvas.drawLine(
          const Offset(50, 30),
          const Offset(50, 92),
          borde..strokeWidth = 1.2,
        );
        canvas.drawCircle(const Offset(50, 58), 5, punto);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorZonaPiel old) => old.zona != zona;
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
    final silueta = Paint()..color = const Color(0xFFFBE3CF);
    final borde = Paint()
      ..color = const Color(0xFFC08A63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Cabeza, tronco y el brazo extendido.
    canvas.drawCircle(const Offset(48, 15), 12, silueta);
    canvas.drawCircle(const Offset(48, 15), 12, borde);
    final tronco = RRect.fromRectAndRadius(
      const Rect.fromLTWH(34, 29, 28, 50),
      const Radius.circular(10),
    );
    canvas.drawRRect(tronco, silueta);
    canvas.drawRRect(tronco, borde);
    final brazo = Paint()
      ..color = const Color(0xFFFBE3CF)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final camino = Path()
      ..moveTo(58, 36)
      ..lineTo(76, 60)
      ..lineTo(82, 82);
    canvas.drawPath(camino, brazo..style = PaintingStyle.stroke);
    canvas.drawCircle(const Offset(83, 85), 5.5, silueta);
    canvas.drawCircle(const Offset(83, 85), 5.5, borde);

    // El cerebro.
    final cerebro = Rect.fromCenter(
      center: const Offset(48, 11),
      width: 17,
      height: 11,
    );
    canvas.drawOval(cerebro, Paint()..color = const Color(0xFFF9A8D4));
    canvas.drawOval(
      cerebro,
      Paint()
        ..color = const Color(0xFFBE185D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
    // El ojo.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(58, 20), width: 5, height: 3.6),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      const Offset(58.6, 20),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    // El músculo del brazo.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(67, 48), width: 8, height: 13),
      Paint()..color = const Color(0xFFF87171),
    );

    // Los nervios, en amarillo, y la médula a lo largo de la espalda.
    final nervio = Paint()
      ..color = const Color(0xFFEAB308)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(
      const Offset(48, 22),
      const Offset(48, 76),
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final (a, b) in const [
      ('ojo', 'cerebro'),
      ('medula', 'musculo'),
      ('piel', 'medula'),
    ]) {
      canvas.drawPath(_linea(tramoNervios(a, b)), nervio);
    }

    // Lo que se nota.
    if (estimulo == 'regla') {
      final regla = Rect.fromLTWH(70, 6, 5, 26);
      canvas.drawRect(regla, Paint()..color = const Color(0xFFFDE68A));
      canvas.drawRect(
        regla,
        Paint()
          ..color = const Color(0xFFB45309)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .6,
      );
      for (var y = 9.0; y < 32; y += 3) {
        canvas.drawLine(
          Offset(70, y),
          Offset(72, y),
          Paint()
            ..color = const Color(0xFF78350F)
            ..strokeWidth = .4,
        );
      }
    } else if (estimulo == 'cazuela') {
      final olla = RRect.fromRectAndRadius(
        const Rect.fromLTWH(74, 92, 22, 12),
        const Radius.circular(3),
      );
      canvas.drawRRect(olla, Paint()..color = const Color(0xFFDC2626));
      for (final x in [79.0, 85.0, 91.0]) {
        canvas.drawLine(
          Offset(x, 90),
          Offset(x + 1.5, 86),
          Paint()
            ..color = const Color(0x99F97316)
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Lo que ya está encendido.
    for (var i = 0; i + 1 < encendidos.length; i++) {
      canvas.drawPath(
        _linea(tramoNervios(encendidos[i], encendidos[i + 1])),
        Paint()
          ..color = _brillo
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final id in encendidos) {
      canvas.drawCircle(
        sitiosNervios[id]!,
        5.5,
        Paint()
          ..color = _brillo.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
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
      canvas.drawCircle(p, 2, Paint()..color = Colors.white);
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
