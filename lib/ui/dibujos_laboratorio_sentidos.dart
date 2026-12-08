import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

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
    this.soloBrillo = false,
  });

  static const alto = 80.0;

  final bool antifaz;
  final bool pinza;

  /// La parte que se ilumina al notar algo.
  final String? encendida;

  /// Cómo va lo que se nota, de 0 a 1.
  final double t;

  final bool soloBrillo;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      return IlustracionEstatica(
        grupo: 'sentidos',
        id: 'cabeza',
        respaldo: CustomPaint(painter: this),
        sobreImagen: Stack(
          fit: StackFit.expand,
          children: [
            if (antifaz)
              Positioned(
                left: 31 * s,
                top: 24 * s,
                width: 38 * s,
                height: 15 * s,
                child: const IlustracionEstatica(
                  grupo: 'sentidos',
                  id: 'antifaz',
                  respaldo: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF1E3A8A),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
              ),
            if (pinza)
              Positioned(
                left: 47 * s,
                top: 34 * s,
                width: 6 * s,
                height: 11 * s,
                child: const IlustracionEstatica(
                  grupo: 'sentidos',
                  id: 'pinza',
                  ajuste: BoxFit.contain,
                  respaldo: CustomPaint(painter: PintorPinza()),
                ),
              ),
            CustomPaint(
              painter: PintorCabeza(
                encendida: encendida,
                t: t,
                soloBrillo: true,
              ),
            ),
          ],
        ),
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    if (!soloBrillo) {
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
      old.soloBrillo != soloBrillo ||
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

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final cero = dedos + caida * cm;
      Widget mano(String id, Rect caja) => Positioned(
        left: caja.left * s,
        top: caja.top * s,
        width: caja.width * s,
        height: caja.height * s,
        child: IlustracionEstatica(
          grupo: 'sentidos',
          id: id,
          respaldo: const SizedBox.expand(),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 42 * s,
            top: (cero - largo * cm) * s,
            width: 16 * s,
            height: largo * cm * s,
            child: const IlustracionEstatica(
              grupo: 'sentidos',
              id: 'regla',
              respaldo: ColoredBox(color: Color(0xFFFDE68A)),
            ),
          ),
          CustomPaint(painter: this),
          mano(
            soltada ? 'mano-suelta' : 'mano-sujeta',
            const Rect.fromLTWH(43, 0, 51, 24),
          ),
          mano(
            cerrados ? 'mano-atrapa' : 'mano-espera',
            Rect.fromLTWH(
              cerrados ? 45 : 52,
              dedos - 10,
              cerrados ? 55 : 48,
              25,
            ),
          ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    final cero = dedos + caida * cm;
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, alto));
    final marca = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = .4;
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

    // La altura de tus dedos.
    final guia = Paint()
      ..color = const Color(0x88DC2626)
      ..strokeWidth = .5;
    for (var x = 4.0; x < 26; x += 3) {
      canvas.drawLine(Offset(x, dedos), Offset(x + 1.6, dedos), guia);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorRegla old) => old.caida != caida;
}

/// El compás con sus dos puntas separadas [milimetros].
class PintorCompas extends CustomPainter {
  const PintorCompas({required this.milimetros});

  final double milimetros;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final ext = milimetros * .7;
      final largo = math.sqrt(38 * 38 + ext * ext) * s;
      return Stack(
        fit: StackFit.expand,
        children: [
          for (final lado in const [-1, 1])
            Positioned(
              left: 47 * s,
              top: 6 * s,
              width: 6 * s,
              height: largo,
              child: Transform.rotate(
                angle: -lado * math.atan2(ext, 38),
                alignment: Alignment.topCenter,
                child: const IlustracionEstatica(
                  grupo: 'sentidos',
                  id: 'compas-pata',
                  respaldo: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF64748B),
                      borderRadius: BorderRadius.all(Radius.circular(3)),
                    ),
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
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // 1 mm son 1,4 puntos, para que 50 mm quepan.
    final medio = milimetros * 1.4 / 2;
    const arriba = Offset(50, 6);
    final izq = Offset(50 - medio, 44);
    final der = Offset(50 + medio, 44);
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

/// Dónde se prueba el compás en [PintorEspalda] (rejilla 100 × 64).
const sitiosCompas = {
  'espalda': Offset(27, 44),
  'brazo': Offset(58, 31),
  'palma': Offset(83, 30),
  'yema': Offset(95, 30),
};

/// Tú, de espaldas, con el brazo estirado y la palma hacia arriba, para la
/// prueba del compás. Cada sitio de prueba lleva un círculo de puntos.
class PintorEspalda extends CustomPainter {
  const PintorEspalda({this.probados = const {}, this.soloMarcas = false});

  static const alto = 64.0;

  /// Los sitios donde ya se ha probado.
  final Set<String> probados;

  final bool soloMarcas;

  Widget construirEscena() => IlustracionEstatica(
    grupo: 'sentidos',
    id: 'espalda',
    respaldo: CustomPaint(painter: this),
    sobreImagen: CustomPaint(
      painter: PintorEspalda(probados: probados, soloMarcas: true),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    if (!soloMarcas) {
      final piel = Paint()..color = _piel;
      final borde = Paint()
        ..color = _contorno
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..strokeJoin = StrokeJoin.round;

      // El brazo que cuelga.
      final caido = RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 26, 7, 30),
        const Radius.circular(3.5),
      );
      canvas.drawRRect(caido, piel);
      canvas.drawRRect(caido, borde);

      // El brazo estirado hacia la derecha, hasta la muñeca.
      final brazo = Path()
        ..moveTo(40, 23)
        ..lineTo(72, 26)
        ..lineTo(72, 33)
        ..lineTo(40, 33)
        ..close();
      canvas.drawPath(brazo, piel);
      canvas.drawPath(brazo, borde);

      // La mano, con la palma hacia arriba y los dedos estirados.
      for (var k = 0; k < 4; k++) {
        final y = 25.0 + k * 2.4;
        final dedo = RRect.fromRectAndRadius(
          Rect.fromLTWH(82, y, k == 0 ? 16 : 14 - k * 1.2, 2.6),
          const Radius.circular(1.3),
        );
        canvas.drawRRect(dedo, piel);
        canvas.drawRRect(dedo, borde..strokeWidth = .6);
      }
      borde.strokeWidth = .9;
      final palma = RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 24, 15, 12),
        const Radius.circular(4),
      );
      canvas.drawRRect(palma, piel);
      canvas.drawRRect(palma, borde);
      final pulgar = RRect.fromRectAndRadius(
        const Rect.fromLTWH(74, 19, 3, 7),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(pulgar, piel);
      canvas.drawRRect(pulgar, borde);

      // La espalda y la cabeza, de espaldas.
      final espalda = RRect.fromRectAndRadius(
        const Rect.fromLTWH(11, 21, 32, 43),
        const Radius.circular(10),
      );
      canvas.drawRRect(espalda, piel);
      canvas.drawRRect(espalda, borde);
      canvas.drawLine(
        const Offset(27, 26),
        const Offset(27, 60),
        Paint()
          ..color = _pielOscura
          ..strokeWidth = .8,
      );
      canvas.drawRect(const Rect.fromLTWH(22, 15, 10, 7), piel);
      canvas.drawCircle(const Offset(27, 10), 9, piel);
      canvas.drawCircle(const Offset(27, 10), 9, borde);
      final pelo = Path()
        ..addArc(
          Rect.fromCircle(center: const Offset(27, 10), radius: 9.2),
          math.pi * .85,
          math.pi * 1.3,
        )
        ..close();
      canvas.drawPath(pelo, Paint()..color = _pelo);
    }
    // Los sitios de prueba.
    for (final MapEntry(key: id, value: c) in sitiosCompas.entries) {
      final hecho = probados.contains(id);
      final anillo = Paint()
        ..color = hecho ? const Color(0xFF7C3AED) : const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8;
      const r = 4.2;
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
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorEspalda old) =>
      old.soloMarcas != soloMarcas || old.probados.join() != probados.join();
}

/// Dónde está cada sitio del camino del aviso en [PintorNervios]
/// (rejilla 100 × 110).
const sitiosNervios = {
  'ojo': Offset(58, 20),
  'cerebro': Offset(48, 11),
  'medula': Offset(48, 46),
  'musculo': Offset(66, 53),
  'piel': Offset(84, 86),
};

/// Por dónde va el aviso de un sitio al siguiente.
List<Offset> tramoNervios(String desde, String hasta) {
  const hombro = Offset(58, 36);
    const codo = Offset(76, 64);
  const muneca = Offset(81, 79);
  const cuello = Offset(48, 28);
  return switch ((desde, hasta)) {
    ('ojo', 'cerebro') => const [Offset(58, 20), Offset(48, 11)],
    ('cerebro', 'medula') => const [Offset(48, 11), cuello, Offset(48, 46)],
    ('medula', 'musculo') => const [
      Offset(48, 46),
      Offset(48, 38),
      hombro,
      Offset(66, 53),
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
    this.soloTrayecto = false,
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

  final bool soloTrayecto;

  Widget construirEscena() => IlustracionEstatica(
    grupo: 'sentidos',
    id: 'nervios',
    respaldo: CustomPaint(painter: this),
    sobreImagen: CustomPaint(
      painter: PintorNervios(
        encendidos: encendidos,
        orden: orden,
        t: t,
        estimulo: estimulo,
        soloTrayecto: true,
      ),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    if (!soloTrayecto) {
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
      old.soloTrayecto != soloTrayecto ||
      old.t != t ||
      old.estimulo != estimulo ||
      old.encendidos.join() != encendidos.join() ||
      old.orden.join() != orden.join();
}
