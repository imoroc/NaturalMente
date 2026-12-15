import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/ui/carta_cromo.dart';

/// Instante en el que coinciden la carta de frente, el sonido y el máximo de luz.
const finGiroCromo = .74;

extension LuzSobre on AcabadoCromo {
  Color get resplandor => switch (this) {
    AcabadoCromo.comun => const Color(0xFF75F6B4),
    AcabadoCromo.especial => const Color(0xFFFFC246),
    AcabadoCromo.epica => const Color(0xFFBB7AFF),
    AcabadoCromo.legendaria => const Color(0xFF83FFEC),
  };
}

/// El paisaje se conserva en una capa aparte. El cielo y la carta comparten
/// reloj para que el golpe de luz coincida con el final del giro.
class LuzSobreCromos extends CustomPainter {
  LuzSobreCromos({
    required this.zona,
    required this.acabado,
    required this.entrada,
    required this.rasgado,
    required this.revelacion,
    required this.estela,
    required this.desdeSobre,
    required this.abierto,
    required this.reducido,
  }) : super(repaint: Listenable.merge([entrada, rasgado, revelacion, estela]));

  final String zona;
  final AcabadoCromo acabado;
  final Animation<double> entrada, rasgado, revelacion, estela;
  final bool desdeSobre, abierto, reducido;

  // Coordenadas relativas al radio. La escena completa gira y cambia de
  // intensidad, pero la forma y el degradado de cada haz son constantes.
  static final _haces = {
    for (final tipo in AcabadoCromo.values) tipo: _crearHaces(tipo),
  };

  static List<({Path forma, ui.Gradient degradado})> _crearHaces(
    AcabadoCromo tipo,
  ) {
    final total = 11 + tipo.index * 4;
    final colores = tipo.marco;
    return List.generate(total, (i) {
      final color = tipo == AcabadoCromo.legendaria
          ? colores[i % colores.length]
          : tipo.resplandor;
      final largo = .84 + .15 * math.sin(i * 7);
      final ancho = largo * (.035 + .08 * (i % 3) / 2);
      final eje = Offset.fromDirection(math.pi * 2 * i / total - math.pi / 2);
      final punta = eje * largo;
      final borde = Offset(-eje.dy, eje.dx) * ancho;
      final forma = Path()
        ..moveTo(0, 0)
        ..lineTo(punta.dx - borde.dx, punta.dy - borde.dy)
        ..lineTo(punta.dx + borde.dx, punta.dy + borde.dy)
        ..close();
      return (
        forma: forma,
        degradado: ui.Gradient.linear(Offset.zero, punta, [
          color,
          color.withValues(alpha: 0),
        ]),
      );
    }, growable: false);
  }

  static final _estrella = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.05, -.05, 1, 0)
    ..quadraticBezierTo(.05, .05, 0, 1)
    ..quadraticBezierTo(-.05, .05, -1, 0)
    ..quadraticBezierTo(-.05, -.05, 0, -1)
    ..close();
  static final _faceta = Path()
    ..moveTo(0, -1.7)
    ..lineTo(.62, 0)
    ..lineTo(0, 1.7);
  static final _cristal = Path.from(_faceta)
    ..lineTo(-.62, 0)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final t = reducido || !desdeSobre ? 1.0 : revelacion.value;
    final cola = reducido || !desdeSobre
        ? 1.0
        : t < 1
        ? 0.0
        : estela.value;
    final carga = abierto ? 1.0 : rasgado.value.clamp(0.0, 1.0);
    final tono = Color.lerp(
      const Color(0xFFFFDC80),
      acabado.resplandor,
      carga,
    )!;
    final intensidad = abierto ? acabado.index / 3 : 0.0;
    final avance = const Interval(
      .48,
      finGiroCromo,
      curve: Curves.easeOut,
    ).transform(t);
    final reposo =
        const Interval(finGiroCromo, 1).transform(t) * .55 + cola * .45;
    final destello = avance * (1 - reposo);
    final centro = Offset(size.width / 2, size.height * .45);
    final radio = math.min(size.shortestSide * .88, 480.0);
    final visibles = (Offset.zero & size).shift(-centro).inflate(20);
    final pincel = Paint();
    canvas.drawRect(
      Offset.zero & size,
      pincel
        ..color = const Color(0xFF04111F)
            .withValues(alpha: .28 + .36 * intensidad * (1 - avance)),
    );
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    final halo = Rect.fromCircle(center: Offset.zero, radius: radio);
    canvas.drawCircle(
      Offset.zero,
      radio,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tono.withValues(alpha: .48 + .48 * destello),
            tono.withValues(alpha: .17 + .42 * destello),
            tono.withValues(alpha: 0),
          ],
          stops: const [0, .48, 1],
        ).createShader(halo),
    );

    if (destello > 0) {
      final haces = _haces[acabado]!;
      canvas.save();
      canvas.rotate(.22 * (t + cola));
      canvas.scale(radio);
      final luz = Paint()
        ..color = Colors.white.withValues(alpha: .66 * destello);
      for (final haz in haces) {
        canvas.drawPath(haz.forma, luz..shader = haz.degradado);
      }
      canvas.restore();
      _particulasPremio(canvas, radio, tono, destello, t + cola, visibles);
      final onda = const Interval(.52, 1).transform(t);
      canvas.drawCircle(
        Offset.zero,
        radio * (.28 + .65 * Curves.easeOut.transform(onda)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: .55 * destello * (1 - onda)),
      );
    }

    // Secuencia determinista: cada partícula conserva trayectoria y tamaño.
    final tiempo = reducido ? 0.0 : entrada.value + (abierto ? t + cola : 0);
    final alcance =
        math.sqrt(size.width * size.width + size.height * size.height) * .6;
    final atraccion = abierto ? (1 - avance) * math.sin(t * math.pi) : 0.0;
    final tonos = [
      for (var i = 0; i < 3; i++) Color.lerp(tono, Colors.white, i / 3)!,
    ];
    final haloPolen = tono.withValues(alpha: .10);
    for (var i = 0; i < 62; i++) {
      final angulo = i * 2.4 + tiempo * .043;
      final distancia = (.12 + (i * .618 % 1) * .88) * alcance;
      final punto =
          Offset.fromDirection(angulo, distancia * (1 - .68 * atraccion)) +
          Offset(0, math.sin(i + tiempo) * 13);
      if (!visibles.contains(punto)) continue;
      final lado = 1.2 + i % 4;
      pincel.color = tonos[i % 3].withValues(
        alpha: .44 + .26 * math.cos(i + tiempo * 2),
      );
      if (i.isEven) {
        canvas.drawCircle(punto, lado * .4, pincel);
      } else if (zona == 'invernadero') {
        canvas.save();
        canvas.translate(punto.dx, punto.dy);
        canvas.rotate(angulo + tiempo * .3);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: lado, height: lado * 2.4),
          pincel,
        );
        canvas.restore();
      } else if (zona == 'cuerpo') {
        canvas.drawCircle(
          punto,
          lado,
          pincel
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
        pincel.style = PaintingStyle.fill;
      } else {
        canvas.drawCircle(punto, lado * .46, pincel);
        canvas.drawCircle(punto, lado * 1.5, pincel..color = haloPolen);
      }
    }
    canvas.restore();
  }

  void _particulasPremio(
    Canvas canvas,
    double radio,
    Color tono,
    double fuerza,
    double tiempo,
    Rect visibles,
  ) {
    final pintura = Paint();
    final colores = acabado.marco;
    final cantidad = 14 + acabado.index * 6;
    for (var i = 0; i < cantidad; i++) {
      final angulo = i * 2.4 + tiempo * .22;
      final r = radio * (.28 + (i * .71 % 1) * .34 + .30 * tiempo);
      final punto = Offset.fromDirection(angulo, r);
      if (!visibles.contains(punto)) continue;
      final color = acabado == AcabadoCromo.legendaria
          ? colores[i % colores.length]
          : tono;
      final brillo = .7 + .3 * math.sin(i + tiempo * 7);
      final lado = (4 + i % 6) * brillo;
      canvas.save();
      canvas.translate(punto.dx, punto.dy);
      pintura.color = color.withValues(alpha: .18 * fuerza);
      canvas.drawCircle(Offset.zero, lado * 1.65, pintura);
      pintura.color = Color.lerp(
        color,
        Colors.white,
        .45,
      )!.withValues(alpha: fuerza * brillo);
      switch (acabado) {
        case AcabadoCromo.comun:
          canvas.drawCircle(Offset.zero, lado * .48, pintura);
        case AcabadoCromo.epica:
          canvas.rotate(angulo + tiempo);
          canvas.scale(lado);
          canvas.drawPath(_cristal, pintura);
          canvas.drawPath(
            _faceta,
            pintura..color = tono.withValues(alpha: fuerza * .8),
          );
        case AcabadoCromo.especial:
        case AcabadoCromo.legendaria:
          canvas.scale(lado, lado * 1.4);
          canvas.drawPath(_estrella, pintura);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(LuzSobreCromos old) =>
      old.acabado != acabado ||
      old.zona != zona ||
      old.abierto != abierto ||
      old.desdeSobre != desdeSobre ||
      old.reducido != reducido ||
      old.entrada != entrada ||
      old.rasgado != rasgado ||
      old.revelacion != revelacion ||
      old.estela != estela;
}
