import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

/// Hábitats de «Cada uno a su hogar» que tienen escena propia.
const idsHabitats = {'desierto', 'mar', 'polo', 'bosque', 'selva', 'rio'};

/// Una escena pequeña de cada hábitat para las tarjetas del juego, con el
/// contorno marrón de las demás ilustraciones.
class EscenaHabitat extends StatelessWidget {
  const EscenaHabitat({required this.id, this.tamano = 64, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tamano * .26),
        border: Border.all(color: _trazo, width: math.max(1.5, tamano * .03)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tamano * .24),
        child: IlustracionEstatica(
          grupo: 'habitats',
          id: id,
          respaldo: CustomPaint(painter: _PintorHabitat(id)),
        ),
      ),
    ),
  );
}

const _trazo = Color(0xFF4A2E1A);

class _PintorHabitat extends CustomPainter {
  const _PintorHabitat(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final linea = Paint()
      ..color = _trazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .03
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    Paint relleno(Color c) => Paint()..color = c;
    void cielo(Color arriba, Color abajo) => canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [arriba, abajo],
        ).createShader(Offset.zero & size),
    );
    void sol(Offset c, double r) {
      final rayo = Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = w * .025
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * r * 1.35,
          c + Offset(math.cos(a), math.sin(a)) * r * 1.75,
          rayo,
        );
      }
      canvas.drawCircle(c, r, relleno(const Color(0xFFFCD34D)));
      canvas.drawCircle(c, r, linea);
    }

    void forma(Path p, Color c) {
      canvas.drawPath(p, relleno(c));
      canvas.drawPath(p, linea);
    }

    switch (id) {
      case 'desierto':
        cielo(const Color(0xFFFFF4D6), const Color(0xFFFDE68A));
        sol(Offset(w * .74, h * .26), w * .11);
        forma(
          Path()
            ..moveTo(-w * .1, h * .72)
            ..quadraticBezierTo(w * .3, h * .5, w * .7, h * .7)
            ..lineTo(w * .7, h * 1.1)
            ..lineTo(-w * .1, h * 1.1)
            ..close(),
          const Color(0xFFF2C879),
        );
        forma(
          Path()
            ..moveTo(w * .35, h * 1.1)
            ..quadraticBezierTo(w * .75, h * .58, w * 1.1, h * .74)
            ..lineTo(w * 1.1, h * 1.1)
            ..close(),
          const Color(0xFFE9A955),
        );
        // Cactus
        final cactus = Path()
          ..addRRect(
            RRect.fromLTRBR(
              w * .22,
              h * .38,
              w * .32,
              h * .74,
              Radius.circular(w * .05),
            ),
          )
          ..addRRect(
            RRect.fromLTRBR(
              w * .12,
              h * .46,
              w * .2,
              h * .6,
              Radius.circular(w * .04),
            ),
          )
          ..addRRect(
            RRect.fromLTRBR(
              w * .34,
              h * .42,
              w * .42,
              h * .56,
              Radius.circular(w * .04),
            ),
          )
          ..addRect(Rect.fromLTRB(w * .18, h * .56, w * .24, h * .6))
          ..addRect(Rect.fromLTRB(w * .3, h * .52, w * .36, h * .56));
        forma(cactus, const Color(0xFF4CA35A));
      case 'mar':
        cielo(const Color(0xFFE0F2FE), const Color(0xFFBAE6FD));
        sol(Offset(w * .76, h * .22), w * .09);
        forma(
          Path()
            ..moveTo(-w * .1, h * .45)
            ..quadraticBezierTo(w * .15, h * .38, w * .35, h * .45)
            ..quadraticBezierTo(w * .6, h * .52, w * .8, h * .44)
            ..quadraticBezierTo(w, h * .38, w * 1.1, h * .45)
            ..lineTo(w * 1.1, h * 1.1)
            ..lineTo(-w * .1, h * 1.1)
            ..close(),
          const Color(0xFF38BDF8),
        );
        canvas.drawRect(
          Rect.fromLTRB(0, h * .72, w, h),
          relleno(const Color(0xFF0EA5E9).withValues(alpha: .7)),
        );
        final ola = Paint()
          ..color = Colors.white.withValues(alpha: .85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .025
          ..strokeCap = StrokeCap.round;
        for (final (x, y) in [(.12, .6), (.5, .64), (.3, .82), (.7, .86)]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * x, h * y)
              ..quadraticBezierTo(
                w * (x + .06),
                h * (y - .05),
                w * (x + .12),
                h * y,
              ),
            ola,
          );
        }
        // Pez
        final pez = Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(w * .62, h * .7),
              width: w * .2,
              height: h * .11,
            ),
          )
          ..moveTo(w * .72, h * .7)
          ..lineTo(w * .8, h * .64)
          ..lineTo(w * .8, h * .76)
          ..close();
        forma(pez, const Color(0xFFFB923C));
      case 'polo':
        cielo(const Color(0xFFEFF6FF), const Color(0xFFDBEAFE));
        canvas.drawRect(
          Rect.fromLTRB(0, h * .68, w, h),
          relleno(const Color(0xFF7DD3FC)),
        );
        // Iceberg con varias cimas y su parte en sombra.
        Path cimas(List<(double, double)> puntos) {
          final p = Path()..moveTo(w * puntos.first.$1, h * puntos.first.$2);
          for (final (x, y) in puntos.skip(1)) {
            p.lineTo(w * x, h * y);
          }
          return p..close();
        }
        forma(
          cimas([
            (.08, .72),
            (.2, .44),
            (.3, .5),
            (.44, .24),
            (.56, .4),
            (.66, .34),
            (.8, .56),
            (.92, .72),
          ]),
          const Color(0xFFF8FAFC),
        );
        forma(
          cimas([
            (.44, .24),
            (.56, .4),
            (.66, .34),
            (.8, .56),
            (.92, .72),
            (.5, .72),
          ]),
          const Color(0xFFBFDBFE),
        );
        final brillo = Paint()
          ..color = Colors.white.withValues(alpha: .9)
          ..strokeWidth = w * .02
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(w * .2, h * .84),
          Offset(w * .36, h * .84),
          brillo,
        );
        canvas.drawLine(
          Offset(w * .58, h * .9),
          Offset(w * .78, h * .9),
          brillo,
        );
        final copo = Paint()
          ..color = const Color(0xFF60A5FA)
          ..strokeWidth = w * .02
          ..strokeCap = StrokeCap.round;
        for (final (x, y) in [(.16, .22), (.82, .3), (.86, .58)]) {
          final c = Offset(w * x, h * y);
          for (var i = 0; i < 3; i++) {
            final a = i * math.pi / 3;
            final d = Offset(math.cos(a), math.sin(a)) * w * .045;
            canvas.drawLine(c - d, c + d, copo);
          }
        }
      case 'bosque':
        cielo(const Color(0xFFE0F2FE), const Color(0xFFDCFCE7));
        forma(
          Path()
            ..moveTo(-w * .1, h * .78)
            ..quadraticBezierTo(w * .5, h * .58, w * 1.1, h * .76)
            ..lineTo(w * 1.1, h * 1.1)
            ..lineTo(-w * .1, h * 1.1)
            ..close(),
          const Color(0xFF86EFAC),
        );
        void arbol(double x, double y, double r, Color copa) {
          forma(
            Path()..addRect(
              Rect.fromLTRB(w * (x - .03), h * y, w * (x + .03), h * (y + .22)),
            ),
            const Color(0xFF92400E),
          );
          forma(
            Path()..addOval(
              Rect.fromCircle(center: Offset(w * x, h * y), radius: w * r),
            ),
            copa,
          );
        }
        arbol(.24, .44, .16, const Color(0xFF22C55E));
        arbol(.72, .4, .18, const Color(0xFF16A34A));
        // Pino
        forma(
          Path()
            ..moveTo(w * .48, h * .3)
            ..lineTo(w * .6, h * .66)
            ..lineTo(w * .36, h * .66)
            ..close(),
          const Color(0xFF15803D),
        );
      case 'selva':
        cielo(const Color(0xFF14532D), const Color(0xFF166534));
        void hoja(Offset base, double angulo, double largo, Color c) {
          canvas.save();
          canvas.translate(base.dx, base.dy);
          canvas.rotate(angulo);
          forma(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(largo * .5, -largo * .32, largo, 0)
              ..quadraticBezierTo(largo * .5, largo * .32, 0, 0)
              ..close(),
            c,
          );
          canvas.restore();
        }
        hoja(Offset(0, h * .2), .3, w * .7, const Color(0xFF22C55E));
        hoja(Offset(w, h * .1), math.pi - .5, w * .65, const Color(0xFF4ADE80));
        hoja(Offset(0, h * .9), -.6, w * .75, const Color(0xFF16A34A));
        hoja(Offset(w, h * .85), math.pi + .4, w * .7, const Color(0xFF34D399));
        // Liana y flor
        canvas.drawPath(
          Path()
            ..moveTo(w * .45, 0)
            ..quadraticBezierTo(w * .6, h * .3, w * .48, h * .55),
          linea,
        );
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5;
          forma(
            Path()..addOval(
              Rect.fromCircle(
                center:
                    Offset(w * .48, h * .58) +
                    Offset(math.cos(a), math.sin(a)) * w * .07,
                radius: w * .055,
              ),
            ),
            const Color(0xFFF472B6),
          );
        }
        canvas.drawCircle(
          Offset(w * .48, h * .58),
          w * .045,
          relleno(const Color(0xFFFDE047)),
        );
      case 'rio':
        cielo(const Color(0xFFE0F2FE), const Color(0xFFBBF7D0));
        canvas.drawRect(
          Rect.fromLTRB(0, h * .42, w, h),
          relleno(const Color(0xFF86EFAC)),
        );
        forma(
          Path()
            ..moveTo(w * .35, h * .42)
            ..quadraticBezierTo(w * .15, h * .7, w * .3, h * 1.1)
            ..lineTo(w * .75, h * 1.1)
            ..quadraticBezierTo(w * .5, h * .7, w * .58, h * .42)
            ..close(),
          const Color(0xFF38BDF8),
        );
        final corriente = Paint()
          ..color = Colors.white.withValues(alpha: .85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .022
          ..strokeCap = StrokeCap.round;
        for (final (x, y) in [(.42, .58), (.4, .78), (.5, .92)]) {
          canvas.drawLine(
            Offset(w * x, h * y),
            Offset(w * (x + .08), h * y),
            corriente,
          );
        }
        // Juncos y piedra
        for (final x in [.12, .18, .84, .9]) {
          canvas.drawLine(
            Offset(w * x, h * .8),
            Offset(w * (x + .02), h * .5),
            linea..color = _trazo,
          );
          forma(
            Path()..addOval(
              Rect.fromCenter(
                center: Offset(w * (x + .02), h * .52),
                width: w * .05,
                height: h * .12,
              ),
            ),
            const Color(0xFF92400E),
          );
        }
        forma(
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(w * .78, h * .9),
              width: w * .2,
              height: h * .1,
            ),
          ),
          const Color(0xFF94A3B8),
        );
    }
  }

  @override
  bool shouldRepaint(_PintorHabitat old) => old.id != id;
}
