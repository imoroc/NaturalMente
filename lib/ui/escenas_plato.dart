import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Escenas de «Un plato que cuida», dibujadas con código sobre una rejilla de
// 100 de ancho (s = ancho / 100): la fiambrera y el tarro de la merienda, el
// plato que cuida visto desde arriba, los terrones de azúcar y las marcas
// que distinguen dos productos parecidos. Ver docs/ilustraciones-pendientes.md.

const _tinta = Color(0xFF4A3B2F);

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

void _sombra(Canvas canvas, Rect zona, {double opacidad = .18}) {
  canvas.drawOval(
    zona,
    Paint()
      ..color = Colors.black.withValues(alpha: opacidad)
      ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 2.5),
  );
}

/// La fiambrera abierta de la merienda de cada día (rejilla 100 × 76). Se
/// pinta en dos veces, como el tarro: detrás, la tapa y el hueco; [delante],
/// el frente de la caja, que tapa la parte de abajo de lo guardado en
/// [huecoFiambrera].
class PintorFiambrera extends CustomPainter {
  const PintorFiambrera({this.resaltada = false, this.delante = false});

  static const alto = 76.0;

  /// Si se está soltando algo encima.
  final bool resaltada;
  final bool delante;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    const verde = Color(0xFF34D399);
    const verdeOscuro = Color(0xFF059669);
    const verdeClaro = Color(0xFFA7F3D0);
    if (delante) {
      _frente(canvas, verde, verdeOscuro, verdeClaro);
      canvas.restore();
      return;
    }
    _sombra(canvas, const Rect.fromLTRB(8, 66, 92, 76));

    // La tapa, abierta hacia atrás: se ve su cara de dentro.
    final tapa = Path()
      ..moveTo(12, 30)
      ..lineTo(19, 5)
      ..quadraticBezierTo(20, 3, 23, 3)
      ..lineTo(77, 3)
      ..quadraticBezierTo(80, 3, 81, 5)
      ..lineTo(88, 30)
      ..close();
    canvas.drawPath(
      tapa,
      _degradado(tapa.getBounds(), const [verdeClaro, verde]),
    );
    canvas.drawPath(tapa, _trazo(_tinta, .9));
    canvas.drawPath(
      Path()
        ..moveTo(20, 26)
        ..lineTo(25, 8)
        ..lineTo(75, 8)
        ..lineTo(80, 26),
      _trazo(verdeOscuro.withValues(alpha: .45), .8),
    );
    // Las bisagras.
    for (final x in const [30.0, 70.0]) {
      final bisagra = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, 30), width: 8, height: 3.4),
        const Radius.circular(1.4),
      );
      canvas.drawRRect(bisagra, _relleno(verdeOscuro));
    }

    // La caja: el hueco de dentro, en sombra, y el frente.
    final dentro = RRect.fromRectAndRadius(
      const Rect.fromLTRB(9, 29, 91, 50),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      dentro,
      _degradado(dentro.outerRect, const [
        Color(0xFF047857),
        Color(0xFF10B981),
      ]),
    );
    canvas.drawRRect(dentro, _trazo(_tinta, .9));
    canvas.restore();
  }

  void _frente(Canvas canvas, Color verde, Color verdeOscuro, Color claro) {
    final frente = Path()
      ..moveTo(7, 42)
      ..lineTo(93, 42)
      ..lineTo(90, 66)
      ..quadraticBezierTo(89.4, 70, 85, 70)
      ..lineTo(15, 70)
      ..quadraticBezierTo(10.6, 70, 10, 66)
      ..close();
    canvas.drawPath(
      frente,
      _degradado(frente.getBounds(), [
        verde,
        resaltada ? const Color(0xFF10B981) : verdeOscuro,
      ]),
    );
    canvas.drawPath(frente, _trazo(_tinta, .9));
    // El borde de arriba del frente, con brillo.
    canvas.drawLine(
      const Offset(9, 44.2),
      const Offset(91, 44.2),
      _trazo(Colors.white.withValues(alpha: .45), 1),
    );
    // El cierre.
    final cierre = RRect.fromRectAndRadius(
      const Rect.fromLTRB(44, 44, 56, 53),
      const Radius.circular(2),
    );
    canvas.drawRRect(cierre, _relleno(claro));
    canvas.drawRRect(cierre, _trazo(_tinta, .7));
    // Un brillo a lo largo del frente.
    canvas.drawPath(
      Path()
        ..moveTo(14, 50)
        ..quadraticBezierTo(14.6, 60, 17, 65),
      _trazo(Colors.white.withValues(alpha: .35), 2),
    );
  }

  @override
  bool shouldRepaint(covariant PintorFiambrera old) =>
      old.resaltada != resaltada || old.delante != delante;
}

/// Dónde van, sobre la fiambrera, los alimentos guardados: el centro de cada
/// uno, por orden (rejilla 100 × 76).
const huecoFiambrera = [
  Offset(21, 36),
  Offset(41, 35),
  Offset(60, 36),
  Offset(79, 35),
  Offset(31, 29),
  Offset(70, 29),
];

/// El tarro de cristal de lo que es para de vez en cuando (rejilla
/// 100 × 100). Se pinta en dos veces: [delante] es el cristal que queda por
/// encima de lo que hay dentro.
class PintorTarro extends CustomPainter {
  const PintorTarro({this.delante = false, this.resaltado = false});

  final bool delante;
  final bool resaltado;

  static final _cuerpo = RRect.fromRectAndRadius(
    const Rect.fromLTRB(16, 22, 84, 96),
    const Radius.circular(15),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    if (!delante) {
      _sombra(canvas, const Rect.fromLTRB(14, 92, 86, 100));
      canvas.drawRRect(
        _cuerpo,
        _degradado(
          _cuerpo.outerRect,
          [
            const Color(0xFFE0F2FE).withValues(alpha: .9),
            (resaltado ? const Color(0xFFFDE68A) : const Color(0xFFBAE6FD))
                .withValues(alpha: .7),
          ],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      canvas.restore();
      return;
    }
    // El cristal: el contorno, los brillos y el reflejo del fondo.
    canvas.drawRRect(_cuerpo, _trazo(const Color(0xFF64748B), 1.1));
    canvas.drawPath(
      Path()
        ..moveTo(24, 34)
        ..quadraticBezierTo(21.6, 58, 24, 84),
      _trazo(Colors.white.withValues(alpha: .75), 3.2),
    );
    canvas.drawLine(
      const Offset(30, 30),
      const Offset(30, 40),
      _trazo(Colors.white.withValues(alpha: .6), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(76, 40)
        ..quadraticBezierTo(78, 62, 76, 82),
      _trazo(Colors.white.withValues(alpha: .35), 1.4),
    );
    // El cuello y la tapa de rosca.
    final cuello = RRect.fromRectAndRadius(
      const Rect.fromLTRB(24, 16, 76, 24),
      const Radius.circular(2),
    );
    canvas.drawRRect(
      cuello,
      _relleno(const Color(0xFFE0F2FE).withValues(alpha: .9)),
    );
    canvas.drawRRect(cuello, _trazo(const Color(0xFF64748B), 1));
    final tapa = RRect.fromRectAndRadius(
      const Rect.fromLTRB(21, 4, 79, 17),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      tapa,
      _degradado(tapa.outerRect, const [Color(0xFFF87171), Color(0xFFB91C1C)]),
    );
    for (var x = 25.0; x < 77; x += 4) {
      canvas.drawLine(
        Offset(x, 6.5),
        Offset(x, 14.5),
        _trazo(const Color(0x33000000), .8),
      );
    }
    canvas.drawRRect(tapa, _trazo(_tinta, 1));
    canvas.drawLine(
      const Offset(24, 6.6),
      const Offset(76, 6.6),
      _trazo(Colors.white.withValues(alpha: .4), 1),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorTarro old) =>
      old.delante != delante || old.resaltado != resaltado;
}

/// Dónde van, dentro del tarro, los caprichos guardados: el centro de cada
/// uno, por orden, de abajo arriba (rejilla 100 × 100).
const huecoTarro = [
  Offset(36, 76),
  Offset(64, 77),
  Offset(50, 56),
  Offset(32, 44),
  Offset(68, 45),
];

/// Las partes del plato que cuida, vistas desde arriba: la mitad izquierda
/// para verduras y frutas, el cuarto de arriba a la derecha para las
/// proteínas y el de abajo para los cereales.
const coloresSectorPlato = {
  'verduras': Color(0xFF22C55E),
  'proteinas': Color(0xFFF43F5E),
  'cereales': Color(0xFFF59E0B),
};

/// El plato que cuida desde arriba (rejilla 100 × 100), con el borde, el
/// fondo y las tres partes. [resaltado] es la parte sobre la que se suelta
/// algo; [acertado], la que acaba de recibir un alimento.
class PintorPlatoQueCuida extends CustomPainter {
  const PintorPlatoQueCuida({
    this.resaltado,
    this.acertado,
    this.conPartes = true,
  });

  final String? resaltado;
  final String? acertado;

  /// Sin partes, es un plato normal.
  final bool conPartes;

  static const centro = Offset(50, 50);
  static const radio = 47.0;
  static const radioFondo = 37.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    _sombra(
      canvas,
      Rect.fromCircle(center: centro + const Offset(1.6, 2.6), radius: radio),
      opacidad: .16,
    );
    // El borde del plato, de loza.
    final borde = Rect.fromCircle(center: centro, radius: radio);
    canvas.drawOval(
      borde,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.35),
          colors: [Colors.white, Color(0xFFF1F5F9), Color(0xFFDDE3EA)],
          stops: [0, .7, 1],
        ).createShader(borde),
    );
    canvas.drawOval(borde, _trazo(const Color(0xFF94A3B8), .9));
    // Una franja de adorno en el borde.
    canvas.drawCircle(
      centro,
      radio - 4.2,
      _trazo(const Color(0xFF7DD3FC).withValues(alpha: .55), .9),
    );
    // El fondo, un poco hundido.
    final fondo = Rect.fromCircle(center: centro, radius: radioFondo);
    canvas.drawOval(
      fondo,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.2, .25),
          colors: [Color(0xFFFFFFFF), Color(0xFFEFF3F7)],
        ).createShader(fondo),
    );
    canvas.drawOval(fondo, _trazo(const Color(0xFFCBD5E1), .8));
    if (conPartes) {
      // Cada parte con un velo de su color, más fuerte si se suelta algo
      // encima o si acaba de llenarse.
      for (final (id, inicio, barrido) in const [
        ('verduras', math.pi / 2, math.pi),
        ('proteinas', -math.pi / 2, math.pi / 2),
        ('cereales', 0.0, math.pi / 2),
      ]) {
        final fuerte = id == resaltado || id == acertado;
        canvas.drawArc(
          fondo.deflate(.6),
          inicio,
          barrido,
          true,
          _relleno(coloresSectorPlato[id]!.withValues(alpha: fuerte ? .3 : .1)),
        );
      }
      final raya = _trazo(const Color(0xFF94A3B8), .9);
      canvas.drawLine(
        centro - const Offset(0, radioFondo),
        centro + const Offset(0, radioFondo),
        raya,
      );
      canvas.drawLine(centro, centro + const Offset(radioFondo, 0), raya);
    }
    // El brillo de la loza.
    canvas.drawArc(
      borde.deflate(2),
      math.pi * 1.08,
      math.pi * .34,
      false,
      _trazo(Colors.white, 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorPlatoQueCuida old) =>
      old.resaltado != resaltado ||
      old.acertado != acertado ||
      old.conPartes != conPartes;
}

/// Dónde se colocan los alimentos de cada parte del plato (rejilla
/// 100 × 100), por orden.
const huecosPlato = {
  'verduras': [
    Offset(28, 31),
    Offset(30, 69),
    Offset(42, 23),
    Offset(43, 77),
    Offset(18, 61),
  ],
  'proteinas': [Offset(61, 28), Offset(76, 33), Offset(67, 19)],
  'cereales': [Offset(60, 66), Offset(76, 64), Offset(66, 79)],
};

/// Terrones de azúcar apilados en un platito (rejilla 100 × 45): hasta cinco
/// por fila, de abajo arriba.
class PintorTerrones extends CustomPainter {
  const PintorTerrones(this.cuantos, {this.soloTerrones = false});

  final int cuantos;
  final bool soloTerrones;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    if (!soloTerrones) {
      // El platito donde se van poniendo.
      _sombra(canvas, const Rect.fromLTRB(4, 38, 96, 45), opacidad: .14);
      final platito = Rect.fromLTRB(3, 31, 97, 43);
      canvas.drawOval(
        platito,
        _degradado(platito, const [Colors.white, Color(0xFFDDE3EA)]),
      );
      canvas.drawOval(platito, _trazo(const Color(0xFF94A3B8), .7));
      canvas.drawOval(
        platito.deflate(4),
        _trazo(const Color(0xFF7DD3FC).withValues(alpha: .5), .6),
      );
    }
    const lado = 12.0;
    for (var i = 0; i < cuantos; i++) {
      final fila = i ~/ 5;
      final col = i % 5;
      // Las filas de arriba se apoyan entre dos de abajo.
      final x = 14 + col * (lado + 3) + (fila.isOdd ? 7.5 : 0);
      final y = 39 - fila * (lado * .78);
      _terron(canvas, Offset(x, y), lado);
    }
    canvas.restore();
  }

  void _terron(Canvas canvas, Offset base, double l) {
    final arriba = Path()
      ..moveTo(base.dx, base.dy - l * .7)
      ..lineTo(base.dx + l * .5, base.dy - l * .95)
      ..lineTo(base.dx + l, base.dy - l * .7)
      ..lineTo(base.dx + l * .5, base.dy - l * .45)
      ..close();
    final izquierda = Path()
      ..moveTo(base.dx, base.dy - l * .7)
      ..lineTo(base.dx + l * .5, base.dy - l * .45)
      ..lineTo(base.dx + l * .5, base.dy)
      ..lineTo(base.dx, base.dy - l * .25)
      ..close();
    final derecha = Path()
      ..moveTo(base.dx + l * .5, base.dy - l * .45)
      ..lineTo(base.dx + l, base.dy - l * .7)
      ..lineTo(base.dx + l, base.dy - l * .25)
      ..lineTo(base.dx + l * .5, base.dy)
      ..close();
    canvas.drawPath(arriba, _relleno(Colors.white));
    canvas.drawPath(izquierda, _relleno(const Color(0xFFEFF2F6)));
    canvas.drawPath(derecha, _relleno(const Color(0xFFD9DFE7)));
    final borde = _trazo(const Color(0xFF94A3B8), .6);
    for (final cara in [arriba, izquierda, derecha]) {
      canvas.drawPath(cara, borde);
    }
    // Los granitos del azúcar.
    for (final (dx, dy) in const [(.3, .62), (.62, .78), (.75, .55)]) {
      canvas.drawCircle(
        Offset(base.dx + l * dx, base.dy - l * (1 - dy) * .9 - l * .1),
        .45,
        _relleno(const Color(0xFFCBD5E1)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PintorTerrones old) =>
      old.cuantos != cuantos || old.soloTerrones != soloTerrones;
}

/// Un detalle que distingue un producto de otro parecido, para pintarlo en
/// una esquina del dibujo: una fresa o unas rodajas de chorizo
/// (rejilla 100 × 100).
class PintorMarcaProducto extends CustomPainter {
  const PintorMarcaProducto(this.marca);

  final String marca;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s);
    // Un círculo blanco de fondo, como una pegatina.
    canvas.drawCircle(const Offset(50, 50), 46, _relleno(Colors.white));
    canvas.drawCircle(
      const Offset(50, 50),
      46,
      _trazo(const Color(0xFFCBD5E1), 3),
    );
    switch (marca) {
      case 'fresa':
        final fresa = Path()
          ..moveTo(50, 84)
          ..cubicTo(30, 74, 20, 50, 28, 38)
          ..quadraticBezierTo(50, 26, 72, 38)
          ..cubicTo(80, 50, 70, 74, 50, 84)
          ..close();
        canvas.drawPath(
          fresa,
          _degradado(fresa.getBounds(), const [
            Color(0xFFF87171),
            Color(0xFFDC2626),
          ]),
        );
        canvas.drawPath(fresa, _trazo(_tinta, 2.6));
        for (final (x, y) in const [
          (38.0, 48.0),
          (50.0, 46.0),
          (62.0, 48.0),
          (44.0, 60.0),
          (56.0, 60.0),
          (50.0, 72.0),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 3.4, height: 5),
            _relleno(const Color(0xFFFDE68A)),
          );
        }
        final hojas = Path();
        for (final a in const [-2.4, -1.57, -.74]) {
          hojas.addOval(
            Rect.fromCenter(
              center: const Offset(50, 34) + Offset.fromDirection(a, 9),
              width: 14,
              height: 8,
            ),
          );
        }
        canvas.drawPath(hojas, _relleno(const Color(0xFF22C55E)));
        canvas.drawPath(hojas, _trazo(_tinta, 2));
      case 'chorizo':
        // Un trozo de chorizo, con su cuerda, y una rodaja delante.
        canvas.save();
        canvas.translate(56, 42);
        canvas.rotate(-.55);
        final trozo = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 62, height: 22),
          const Radius.circular(11),
        );
        canvas.drawRRect(
          trozo,
          _degradado(trozo.outerRect, const [
            Color(0xFFB91C1C),
            Color(0xFF7F1D1D),
          ]),
        );
        canvas.drawRRect(trozo, _trazo(_tinta, 2.4));
        // Las arrugas de la tripa y el brillo.
        for (final x in const [-14.0, 0.0, 14.0]) {
          canvas.drawLine(
            Offset(x, -8),
            Offset(x + 3, 8),
            _trazo(const Color(0xFF450A0A).withValues(alpha: .45), 1.4),
          );
        }
        canvas.drawLine(
          const Offset(-20, -6),
          const Offset(18, -6),
          _trazo(Colors.white.withValues(alpha: .35), 2.4),
        );
        // La cuerda atada en la punta.
        canvas.drawLine(
          const Offset(31, 0),
          const Offset(38, -3),
          _trazo(const Color(0xFFF5E6C8), 2.4),
        );
        canvas.drawLine(
          const Offset(31, 0),
          const Offset(37, 5),
          _trazo(const Color(0xFFF5E6C8), 2.4),
        );
        canvas.restore();
        // La rodaja: borde de tripa oscuro y la carne con trozos de grasa.
        const centro = Offset(34, 64);
        final rodaja = Rect.fromCircle(center: centro, radius: 19);
        canvas.drawOval(rodaja, _relleno(const Color(0xFF7F1D1D)));
        canvas.drawOval(
          rodaja.deflate(3),
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFEA580C), Color(0xFFC2410C)],
            ).createShader(rodaja),
        );
        canvas.drawOval(rodaja, _trazo(_tinta, 2.4));
        for (final (dx, dy, giro) in const [
          (-7.0, -6.0, .4),
          (5.0, -8.0, -.6),
          (8.0, 4.0, .9),
          (-4.0, 7.0, -.2),
          (1.0, -1.0, 1.3),
        ]) {
          canvas.save();
          canvas.translate(centro.dx + dx, centro.dy + dy);
          canvas.rotate(giro);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5.5, height: 3.4),
            _relleno(const Color(0xFFFFEDD5)),
          );
          canvas.restore();
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorMarcaProducto old) => old.marca != marca;
}
