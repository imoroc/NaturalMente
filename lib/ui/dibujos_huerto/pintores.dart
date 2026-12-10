part of '../dibujos_huerto.dart';

// ---------------------------------------------------------------- Pintor

/// Pinta un trazo con su volumen, sus nervios y su borde.
void _pintarTrazo(Canvas canvas, _Trazo t) {
  if (t.plano) {
    canvas.drawPath(t.forma, Paint()..color = t.color);
    return;
  }
  final caja = t.forma.getBounds();
  canvas.drawPath(
    t.forma,
    Paint()
      ..shader = t.redondo
          ? RadialGradient(
              center: const Alignment(-.35, -.45),
              radius: .95,
              colors: [
                _aclarar(t.color, .38),
                t.color,
                _oscurecer(t.color, .22),
              ],
              stops: const [0, .5, 1],
            ).createShader(caja.inflate(1))
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _aclarar(t.color, .2),
                t.color,
                _oscurecer(t.color, .16),
              ],
              stops: const [0, .5, 1],
            ).createShader(caja.inflate(1)),
  );
  if (t.lineas.isNotEmpty || t.redondo) {
    canvas.save();
    canvas.clipPath(t.forma);
    final linea = Paint()
      ..color = t.colorLineas ?? _aclarar(t.color, .45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = t.grosorLineas
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final l in t.lineas) {
      if (l.length < 2) continue;
      final p = Path()..moveTo(l.first.dx, l.first.dy);
      if (l.length == 3) {
        p.quadraticBezierTo(l[1].dx, l[1].dy, l[2].dx, l[2].dy);
      } else {
        for (final q in l.skip(1)) {
          p.lineTo(q.dx, q.dy);
        }
      }
      canvas.drawPath(p, linea);
    }
    if (t.redondo) {
      // Un brillo arriba a la izquierda.
      final brillo = Rect.fromLTWH(
        caja.left + caja.width * .2,
        caja.top + caja.height * .14,
        caja.width * .26,
        caja.height * .18,
      );
      canvas.drawOval(
        brillo,
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
    canvas.restore();
  }
  canvas.drawPath(
    t.forma,
    Paint()
      ..color = t.borde ?? _oscurecer(t.color, .38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round,
  );
}

/// Las piezas de los WebP y sus formas pulsables usan el mismo lienzo.
class DibujoPlantaHuerto extends StatelessWidget {
  const DibujoPlantaHuerto({
    required this.planta,
    this.resaltada,
    this.buena = false,
    this.cosecha = false,
    super.key,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool cosecha;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const IlustracionEstatica(
        grupo: 'huerto',
        id: 'suelo',
        respaldo: CustomPaint(painter: _PintorSueloHuerto()),
      ),
      for (final capa in capasPlantaHuerto(planta))
        IlustracionEstatica(
          grupo: 'huerto',
          id: '$planta-${capa?.name ?? 'base'}',
          respaldo: CustomPaint(
            painter: PintorCapaHuerto(planta: planta, parte: capa),
          ),
        ),
      if (cosecha || resaltada != null)
        CustomPaint(
          painter: _PintorMarcasHuerto(
            planta: planta,
            cosecha: cosecha,
            resaltada: resaltada,
            buena: buena,
          ),
        ),
    ],
  );
}

/// Orden de fondo a frente. Los adornos se pintan bajo las partes que se tocan.
List<ParteHuerto?> capasPlantaHuerto(String planta) {
  final partes = _trazos(planta).map((trazo) => trazo.parte).toSet();
  return [
    if (partes.contains(null)) null,
    for (final parte in ParteHuerto.values.reversed)
      if (partes.contains(parte)) parte,
  ];
}

/// Dibuja una pieza en su posición original en el lienzo de la planta.
class PintorCapaHuerto extends CustomPainter {
  const PintorCapaHuerto({required this.planta, required this.parte});

  final String planta;
  final ParteHuerto? parte;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    canvas.clipRect(const Rect.fromLTWH(0, 0, anchoHuerto, altoHuerto));
    for (final trazo in _trazos(planta)) {
      if (trazo.parte == parte) _pintarTrazo(canvas, trazo);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorCapaHuerto old) =>
      old.planta != planta || old.parte != parte;
}

class _PintorMarcasHuerto extends CustomPainter {
  const _PintorMarcasHuerto({
    required this.planta,
    required this.resaltada,
    required this.buena,
    required this.cosecha,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool cosecha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    canvas.clipRect(const Rect.fromLTWH(0, 0, anchoHuerto, altoHuerto));
    if (cosecha) {
      // Un halo amarillo alrededor de lo que se cosecha.
      final forma = formaCosechaHuerto(planta);
      canvas.drawPath(
        forma,
        Paint()
          ..color = const Color(0xE6FDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawPath(
        forma,
        Paint()
          ..color = const Color(0xFFEAB308)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (resaltada != null) {
      final forma = buena && cosecha
          ? formaCosechaHuerto(planta)
          : formasPlantaHuerto(planta)[resaltada];
      if (forma != null) {
        canvas.drawPath(
          forma,
          Paint()
            ..color = buena ? const Color(0xFF16A34A) : const Color(0xFFEA580C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorMarcasHuerto old) =>
      old.planta != planta ||
      old.resaltada != resaltada ||
      old.buena != buena ||
      old.cosecha != cosecha;
}

class _PintorSueloHuerto extends CustomPainter {
  const _PintorSueloHuerto();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    const cielo = Rect.fromLTWH(0, 0, anchoHuerto, _suelo);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFCDE7FA), Color(0xFFEFF8EE)],
        ).createShader(cielo),
    );
    // Lomas lejanas, muy suaves.
    canvas.drawPath(
      Path()
        ..moveTo(0, _suelo)
        ..lineTo(0, 170)
        ..quadraticBezierTo(60, 150, 130, 172)
        ..quadraticBezierTo(200, 190, 300, 160)
        ..lineTo(300, _suelo)
        ..close(),
      Paint()..color = const Color(0xFFDCEFCB),
    );
    // La tierra cortada, más oscura arriba y con capas.
    const tierra = Rect.fromLTWH(0, _suelo, anchoHuerto, altoHuerto - _suelo);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7A4E2A), Color(0xFF9A6A3E), Color(0xFF8A5C34)],
          stops: [0, .45, 1],
        ).createShader(tierra),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 268)
        ..quadraticBezierTo(80, 258, 150, 270)
        ..quadraticBezierTo(220, 282, 300, 266)
        ..lineTo(300, altoHuerto)
        ..lineTo(0, altoHuerto)
        ..close(),
      Paint()..color = const Color(0x22000000),
    );
    final grano = Paint()..color = const Color(0x40000000);
    for (var i = 0; i < 40; i++) {
      final p = Offset(
        (i * 47 + 13) % anchoHuerto,
        _suelo + 8 + (i * 29) % 110,
      );
      canvas.drawCircle(p, 1.3, grano);
    }
    // Unas piedrecitas junto a los bordes.
    for (final (x, y, w, h) in const [
      (16.0, 230.0, 12.0, 8.0),
      (284.0, 246.0, 14.0, 9.0),
      (30.0, 296.0, 10.0, 7.0),
      (270.0, 302.0, 12.0, 8.0),
    ]) {
      final r = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      canvas.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            colors: [Color(0xFFC9BFB2), Color(0xFF857A6E)],
          ).createShader(r),
      );
    }
    // La capa de arriba, mullida, y el borde de hierba.
    canvas.drawRect(
      const Rect.fromLTWH(0, _suelo, anchoHuerto, 5),
      Paint()..color = const Color(0xFF5E3B1E),
    );
    for (var x = 2.0; x < anchoHuerto; x += 7) {
      final alto = 6 + (x * 7) % 6;
      final lado = ((x ~/ 7).isEven ? 1 : -1) * 2.5;
      canvas.drawPath(
        Path()
          ..moveTo(x - 2.2, _suelo + 1)
          ..quadraticBezierTo(
            x - .5,
            _suelo - alto * .6,
            x + lado,
            _suelo - alto,
          )
          ..quadraticBezierTo(x + .8, _suelo - alto * .5, x + 2.2, _suelo + 1)
          ..close(),
        Paint()
          ..color = (x ~/ 7) % 3 == 0
              ? const Color(0xFF5E9E34)
              : const Color(0xFF79B648),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorSueloHuerto old) => false;
}
