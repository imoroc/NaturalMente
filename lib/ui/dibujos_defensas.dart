import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Dibujos provisionales de «Las defensas del cuerpo», hechos con código.
// Los definitivos están descritos en docs/ilustraciones-pendientes.md.

const _contorno = Color(0xFF4A3426);
const _verdeMicrobio = Color(0xFF65A30D);

Paint _trazo([double ancho = 2.4, Color color = _contorno]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = color;

Paint _relleno(Color color) => Paint()..color = color;

/// Un microbio: una bola verde con pinchos y ojos.
void pintarMicrobio(
  Canvas canvas,
  Offset c,
  double r, {
  Color color = _verdeMicrobio,
  double giro = 0,
}) {
  final pinchos = _trazo(r * .22, color);
  for (var i = 0; i < 8; i++) {
    final a = giro + i * math.pi / 4;
    final d = Offset(math.cos(a), math.sin(a));
    canvas.drawLine(c + d * r * .8, c + d * r * 1.35, pinchos);
    canvas.drawCircle(c + d * r * 1.38, r * .16, _relleno(color));
  }
  canvas.drawCircle(c, r, _relleno(color));
  canvas.drawCircle(c, r, _trazo(r * .14, const Color(0xFF365314)));
  final ojo = r * .22;
  canvas.drawCircle(
    c + Offset(-r * .32, -r * .18),
    ojo,
    _relleno(Colors.white),
  );
  canvas.drawCircle(c + Offset(r * .32, -r * .18), ojo, _relleno(Colors.white));
  canvas.drawCircle(
    c + Offset(-r * .28, -r * .14),
    ojo * .5,
    _relleno(const Color(0xFF1F2937)),
  );
  canvas.drawCircle(
    c + Offset(r * .36, -r * .14),
    ojo * .5,
    _relleno(const Color(0xFF1F2937)),
  );
  canvas.drawArc(
    Rect.fromCenter(
      center: c + Offset(0, r * .25),
      width: r * .7,
      height: r * .4,
    ),
    .2,
    math.pi - .4,
    false,
    _trazo(r * .1, const Color(0xFF1F2937)),
  );
}

/// Microbios repartidos alrededor de un punto, siempre en los mismos sitios.
void pintarNubeMicrobios(Canvas canvas, Offset centro, double radio, int n) {
  for (var i = 0; i < n; i++) {
    final a = i * 2.399 + .6;
    final d = radio * (.35 + .6 * ((i * 37 % 10) / 10));
    pintarMicrobio(
      canvas,
      centro + Offset(math.cos(a) * d, math.sin(a) * d),
      radio * .16,
      giro: i * .7,
    );
  }
}

/// Las cosas de la escena del recreo.
class DibujoObjetoDefensa extends StatelessWidget {
  const DibujoObjetoDefensa({
    required this.id,
    required this.tamano,
    super.key,
  });

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(tamano), painter: _PintorObjeto(id));
}

class _PintorObjeto extends CustomPainter {
  _PintorObjeto(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.scale(s / 100);
    switch (id) {
      case 'manos':
        _mano(canvas, const Offset(36, 56), -.25, const Color(0xFFF2C29B));
        _mano(canvas, const Offset(64, 56), .25, const Color(0xFFF2C29B));
        for (final p in const [
          Offset(30, 66),
          Offset(62, 44),
          Offset(70, 70),
        ]) {
          canvas.drawCircle(p, 3.4, _relleno(const Color(0xFF8B6B4A)));
        }
      case 'manzana':
        final cuerpo = Path()
          ..moveTo(50, 32)
          ..cubicTo(24, 18, 12, 56, 30, 78)
          ..cubicTo(40, 90, 48, 84, 50, 82)
          ..cubicTo(52, 84, 60, 90, 70, 78)
          ..cubicTo(88, 56, 76, 18, 50, 32)
          ..close();
        canvas.drawPath(cuerpo, _relleno(const Color(0xFFEF4444)));
        canvas.drawPath(cuerpo, _trazo(3));
        canvas.drawLine(const Offset(50, 32), const Offset(54, 16), _trazo(3));
        canvas.drawOval(
          const Rect.fromLTWH(54, 14, 18, 9),
          _relleno(const Color(0xFF22C55E)),
        );
        for (final p in const [
          Offset(38, 24),
          Offset(70, 30),
          Offset(80, 44),
        ]) {
          canvas.drawCircle(p, 3, _relleno(const Color(0xFF7DD3FC)));
        }
      case 'pomo':
        canvas.drawRRect(
          RRect.fromLTRBR(26, 8, 74, 96, const Radius.circular(6)),
          _relleno(const Color(0xFFB45309)),
        );
        canvas.drawRRect(
          RRect.fromLTRBR(26, 8, 74, 96, const Radius.circular(6)),
          _trazo(3),
        );
        canvas.drawRRect(
          RRect.fromLTRBR(56, 48, 80, 56, const Radius.circular(4)),
          _relleno(const Color(0xFFFACC15)),
        );
        canvas.drawRRect(
          RRect.fromLTRBR(56, 48, 80, 56, const Radius.circular(4)),
          _trazo(2.4),
        );
      case 'panuelo':
        final p = Path()
          ..moveTo(22, 70)
          ..quadraticBezierTo(16, 40, 34, 30)
          ..quadraticBezierTo(50, 18, 66, 30)
          ..quadraticBezierTo(86, 42, 78, 70)
          ..quadraticBezierTo(50, 84, 22, 70)
          ..close();
        canvas.drawPath(p, _relleno(const Color(0xFFF8FAFC)));
        canvas.drawPath(p, _trazo(3));
        canvas.drawLine(const Offset(36, 44), const Offset(50, 58), _trazo(2));
        canvas.drawLine(const Offset(60, 40), const Offset(54, 62), _trazo(2));
      case 'balon':
        canvas.drawCircle(const Offset(50, 54), 34, _relleno(Colors.white));
        final pent = Path();
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          final q = Offset(50 + math.cos(a) * 12, 54 + math.sin(a) * 12);
          i == 0 ? pent.moveTo(q.dx, q.dy) : pent.lineTo(q.dx, q.dy);
        }
        pent.close();
        canvas.drawPath(pent, _relleno(const Color(0xFF1F2937)));
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          canvas.drawLine(
            Offset(50 + math.cos(a) * 12, 54 + math.sin(a) * 12),
            Offset(50 + math.cos(a) * 30, 54 + math.sin(a) * 30),
            _trazo(2),
          );
        }
        canvas.drawCircle(const Offset(50, 54), 34, _trazo(3));
        canvas.drawArc(
          const Rect.fromLTWH(20, 78, 60, 16),
          0,
          math.pi,
          false,
          _trazo(2, const Color(0xFF8B6B4A)),
        );
      case 'toalla':
        canvas.drawRRect(
          RRect.fromLTRBR(18, 30, 82, 84, const Radius.circular(8)),
          _relleno(const Color(0xFF7DD3FC)),
        );
        canvas.drawRRect(
          RRect.fromLTRBR(18, 30, 82, 84, const Radius.circular(8)),
          _trazo(3),
        );
        for (final y in const [44.0, 70.0]) {
          canvas.drawLine(
            Offset(20, y),
            Offset(80, y),
            _trazo(3, Colors.white),
          );
        }
        canvas.drawLine(const Offset(30, 22), const Offset(70, 22), _trazo(4));
      default:
        canvas.drawCircle(const Offset(50, 50), 30, _relleno(Colors.grey));
    }
    canvas.restore();
  }

  void _mano(Canvas canvas, Offset c, double giro, Color piel) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(giro);
    final palma = RRect.fromLTRBR(-12, -6, 12, 22, const Radius.circular(10));
    canvas.drawRRect(palma, _relleno(piel));
    canvas.drawRRect(palma, _trazo(2.6));
    for (var i = 0; i < 4; i++) {
      final dedo = RRect.fromLTRBR(
        -12 + i * 6.4,
        -26 + (i == 0 || i == 3 ? 6 : 0),
        -6.4 + i * 6.4,
        -2,
        const Radius.circular(3.2),
      );
      canvas.drawRRect(dedo, _relleno(piel));
      canvas.drawRRect(dedo, _trazo(2));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorObjeto old) => old.id != id;
}

/// Las manos al lavarse, con los microbios que quedan y la espuma.
class PintorLavado extends CustomPainter {
  PintorLavado({
    required this.microbios,
    required this.herramienta,
    required this.frotes,
  });

  /// De 0 a 1.
  final double microbios;
  final String? herramienta;
  final int frotes;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Lavabo y grifo.
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * .08,
        h * .62,
        w * .92,
        h * .96,
        Radius.circular(w * .08),
      ),
      _relleno(const Color(0xFFE2E8F0)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * .08,
        h * .62,
        w * .92,
        h * .96,
        Radius.circular(w * .08),
      ),
      _trazo(),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * .44,
        h * .02,
        w * .56,
        h * .14,
        const Radius.circular(4),
      ),
      _relleno(const Color(0xFF94A3B8)),
    );
    if (herramienta != null) {
      final agua = _relleno(const Color(0xFF7DD3FC).withValues(alpha: .7));
      canvas.drawRect(Rect.fromLTRB(w * .47, h * .14, w * .53, h * .62), agua);
    }
    final escala = w / 100;
    canvas.save();
    canvas.translate(0, h * .18);
    canvas.scale(escala);
    final balanceo = (frotes.isOdd ? 1 : -1) * 3.0;
    _PintorObjeto(
      '',
    )._mano(canvas, Offset(38 + balanceo, 40), -.35, const Color(0xFFF2C29B));
    _PintorObjeto('')
        ._mano(canvas, Offset(62 - balanceo, 40), .35, const Color(0xFFF2C29B));
    canvas.restore();
    // Espuma si hay jabón.
    if (herramienta == 'jabon' && frotes > 0) {
      for (var i = 0; i < 6 + frotes * 2; i++) {
        final a = i * 1.7;
        final p = Offset(
          w * .5 + math.cos(a) * w * (.12 + (i % 4) * .05),
          h * .46 + math.sin(a) * h * (.08 + (i % 3) * .04),
        );
        canvas.drawCircle(p, w * .025, _relleno(Colors.white));
        canvas.drawCircle(p, w * .025, _trazo(1, const Color(0xFF93C5FD)));
      }
    }
    final n = (microbios * 9).ceil();
    for (var i = 0; i < n; i++) {
      final a = i * 2.399;
      final d = w * (.06 + .16 * ((i * 37 % 10) / 10));
      pintarMicrobio(
        canvas,
        Offset(w * .5 + math.cos(a) * d * 1.4, h * .44 + math.sin(a) * d),
        w * .035,
        giro: i * .9,
      );
    }
  }

  @override
  bool shouldRepaint(PintorLavado old) =>
      old.microbios != microbios ||
      old.herramienta != herramienta ||
      old.frotes != frotes;
}

/// Dibujo de una pregunta (`estornudo`, `panuelo`, `herida`, `costra` o
/// `vacuna`). [eleccion] es la respuesta que se ha elegido y [t] va de 0 a 1
/// mientras se ve qué pasa.
class PintorEscenaDefensa extends CustomPainter {
  PintorEscenaDefensa({required this.escena, this.eleccion, this.t = 1});

  final String escena;
  final String? eleccion;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, w, h, Radius.circular(w * .05)),
      _relleno(const Color(0xFFFFF7ED)),
    );
    switch (escena) {
      case 'estornudo':
        _estornudo(canvas, size);
      case 'panuelo':
        _panuelo(canvas, size);
      case 'herida' || 'costra':
        _rodilla(canvas, size, costra: escena == 'costra');
      case 'vacuna':
        _vacuna(canvas, size);
      case 'tobogan':
        _tobogan(canvas, size);
    }
  }

  /// El parque: un niño tumbado al pie del tobogán, con los ojos cerrados,
  /// y un amigo que llega corriendo. No dice qué hay que hacer primero.
  void _tobogan(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final suelo = h * .8;
    // Cielo y césped.
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, w, suelo, Radius.circular(w * .05)),
      _relleno(const Color(0xFFE0F2FE)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, w, h - suelo),
      _relleno(const Color(0xFF86EFAC)),
    );
    canvas.drawCircle(
      Offset(w * .9, h * .16),
      h * .08,
      _relleno(const Color(0xFFFCD34D)),
    );
    // Un árbol al fondo.
    canvas.drawRect(
      Rect.fromLTWH(w * .05, h * .38, w * .03, suelo - h * .38),
      _relleno(const Color(0xFF92400E)),
    );
    canvas.drawCircle(
      Offset(w * .065, h * .32),
      h * .14,
      _relleno(const Color(0xFF4ADE80)),
    );
    // El tobogán: escalera, plataforma y rampa.
    final pie = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = w * .012
      ..strokeCap = StrokeCap.round;
    final xEsc = w * .2;
    final arriba = h * .25;
    canvas.drawLine(Offset(xEsc, suelo), Offset(xEsc, arriba), pie);
    canvas.drawLine(
      Offset(xEsc + w * .07, suelo),
      Offset(xEsc + w * .07, arriba),
      pie,
    );
    for (var i = 1; i < 5; i++) {
      final y = suelo - (suelo - arriba) * i / 5;
      canvas.drawLine(Offset(xEsc, y), Offset(xEsc + w * .07, y), pie);
    }
    canvas.drawRect(
      Rect.fromLTWH(xEsc - w * .01, arriba - h * .03, w * .09, h * .04),
      _relleno(const Color(0xFFEF4444)),
    );
    final rampa = Path()
      ..moveTo(xEsc + w * .08, arriba - h * .02)
      ..quadraticBezierTo(w * .36, h * .45, w * .46, suelo - h * .02)
      ..lineTo(w * .46, suelo + h * .02)
      ..quadraticBezierTo(w * .34, h * .52, xEsc + w * .08, arriba + h * .03)
      ..close();
    canvas.drawPath(rampa, _relleno(const Color(0xFFFBBF24)));
    canvas.drawPath(rampa, _trazo(1.6));
    // El niño tumbado en el suelo, al pie de la rampa.
    final r = h * .085;
    final cabeza = Offset(w * .53, suelo - r * .7);
    final cuerpo = RRect.fromRectAndRadius(
      Rect.fromLTWH(cabeza.dx + r * .8, suelo - r * 1.15, w * .16, r * .95),
      Radius.circular(r * .45),
    );
    canvas.drawRRect(cuerpo, _relleno(const Color(0xFF3B82F6)));
    canvas.drawRRect(cuerpo, _trazo(1.6));
    final pierna = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..strokeWidth = r * .5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cuerpo.right - r * .2, suelo - r * .85),
      Offset(cuerpo.right + w * .08, suelo - r * .45),
      pierna,
    );
    canvas.drawLine(
      Offset(cuerpo.right - r * .2, suelo - r * .5),
      Offset(cuerpo.right + w * .07, suelo - r * .15),
      pierna,
    );
    canvas.drawCircle(cabeza, r, _relleno(const Color(0xFFF2C29B)));
    canvas.drawCircle(cabeza, r, _trazo(1.6));
    canvas.drawArc(
      Rect.fromCircle(center: cabeza, radius: r),
      math.pi * .5,
      math.pi,
      true,
      _relleno(const Color(0xFF6B4423)),
    );
    // Ojos cerrados: dos rayitas.
    final ojo = _trazo(1.4);
    canvas.drawLine(
      cabeza + Offset(r * .15, -r * .45),
      cabeza + Offset(r * .15, -r * .1),
      ojo,
    );
    canvas.drawLine(
      cabeza + Offset(r * .15, r * .15),
      cabeza + Offset(r * .15, r * .5),
      ojo,
    );
    // Un chichón y unas estrellitas del golpe.
    canvas.drawCircle(
      cabeza + Offset(-r * .2, -r * .95),
      r * .22,
      _relleno(const Color(0xFFFCA5A5)),
    );
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + (i - 1) * .7;
      _estrellita(
        canvas,
        cabeza + Offset(math.cos(a) * r * 1.9, math.sin(a) * r * 1.6),
        r * .28,
      );
    }
    // El amigo que llega corriendo.
    final amigo = Offset(w * .88, h * .42);
    final ra = r * .9;
    final camiseta = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: amigo + Offset(0, ra * 2),
        width: ra * 1.5,
        height: ra * 2,
      ),
      Radius.circular(ra * .4),
    );
    final piernaAmigo = Paint()
      ..color = const Color(0xFF374151)
      ..strokeWidth = ra * .45
      ..strokeCap = StrokeCap.round;
    final cadera = amigo + Offset(0, ra * 2.9);
    canvas.drawLine(cadera, Offset(amigo.dx - ra * .9, suelo - 2), piernaAmigo);
    canvas.drawLine(
      cadera,
      Offset(amigo.dx + ra * .8, suelo - ra * .3),
      piernaAmigo,
    );
    canvas.drawRRect(camiseta, _relleno(const Color(0xFF22C55E)));
    canvas.drawRRect(camiseta, _trazo(1.6));
    _cabeza(canvas, amigo, ra);
    // Rayas de velocidad.
    final raya = _trazo(1.6, const Color(0xFF94A3B8));
    for (var i = 0; i < 3; i++) {
      final y = amigo.dy + ra * (1.2 + i * .7);
      canvas.drawLine(
        Offset(amigo.dx + ra * 1.2, y),
        Offset(amigo.dx + ra * 2.1, y),
        raya,
      );
    }
  }

  void _estrellita(Canvas canvas, Offset c, double r) {
    final camino = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * .45;
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d);
      i == 0 ? camino.moveTo(p.dx, p.dy) : camino.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(camino..close(), _relleno(const Color(0xFFFACC15)));
  }

  void _cabeza(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, _relleno(const Color(0xFFF2C29B)));
    canvas.drawCircle(c, r, _trazo());
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      math.pi,
      math.pi,
      true,
      _relleno(const Color(0xFF6B4423)),
    );
    canvas.drawCircle(
      c + Offset(r * .35, -r * .05),
      r * .1,
      _relleno(_contorno),
    );
    canvas.drawCircle(
      c + Offset(-r * .15, -r * .05),
      r * .1,
      _relleno(_contorno),
    );
  }

  void _estornudo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cara = Offset(w * .22, h * .45);
    final r = h * .17;
    _cabeza(canvas, cara, r);
    // Los compañeros de al lado.
    for (final x in const [.72, .9]) {
      _cabeza(canvas, Offset(w * x, h * .5), r * .8);
    }
    final boca = cara + Offset(r * .95, r * .35);
    // Boca abierta, mirando hacia los compañeros.
    canvas.drawOval(
      Rect.fromCenter(
        center: cara + Offset(r * .62, r * .42),
        width: r * .34,
        height: r * .26,
      ),
      _relleno(const Color(0xFF7F1D1D)),
    );
    final gotas = _relleno(const Color(0xFF38BDF8));
    switch (eleccion) {
      case 'mano':
        final mano = boca + Offset(r * .45, 0);
        canvas.drawCircle(mano, r * .4, _relleno(const Color(0xFFF2C29B)));
        canvas.drawCircle(mano, r * .4, _trazo());
        for (var i = 0; i < 7; i++) {
          canvas.drawCircle(
            mano +
                Offset(
                  math.cos(i * 1.3) * r * .25,
                  math.sin(i * 1.3) * r * .25,
                ),
            r * .07,
            gotas,
          );
        }
        // Y luego la mano toca la mesa.
        if (t > .5) {
          final mesa = Rect.fromLTWH(w * .32, h * .8, w * .36, h * .06);
          canvas.drawRect(mesa, _relleno(const Color(0xFFB45309)));
          for (var i = 0; i < 5; i++) {
            canvas.drawCircle(
              Offset(mesa.left + mesa.width * (i + .5) / 5, mesa.top - 3),
              r * .07,
              gotas,
            );
          }
        }
      case 'aire':
        for (var i = 0; i < 26; i++) {
          final a = -.5 + (i % 9) * .12;
          final d = r * (.5 + t * (2.5 + (i % 5) * .9));
          canvas.drawCircle(
            boca + Offset(math.cos(a) * d, math.sin(a) * d * .6),
            r * .07,
            gotas,
          );
        }
      case 'codo':
        final codo = boca + Offset(r * .35, -r * .05);
        canvas.drawOval(
          Rect.fromCenter(center: codo, width: r * .9, height: r * .6),
          _relleno(const Color(0xFF60A5FA)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: codo, width: r * .9, height: r * .6),
          _trazo(),
        );
        for (var i = 0; i < 6; i++) {
          canvas.drawCircle(
            codo + Offset(-r * .3, (i - 2.5) * r * .1),
            r * .06,
            gotas,
          );
        }
      default:
        final texto = TextPainter(
          text: TextSpan(
            text: '!!',
            style: TextStyle(
              fontSize: r * .55,
              fontWeight: FontWeight.w900,
              color: _contorno,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        texto.paint(canvas, cara + Offset(r * 1.2, -r * 1.2));
    }
  }

  void _panuelo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    final lado = h * .7;
    canvas.translate(w / 2 - lado / 2, h * .12);
    canvas.scale(lado / 100);
    _PintorObjeto('panuelo').paint(canvas, const Size(100, 100));
    canvas.restore();
    pintarNubeMicrobios(canvas, Offset(w / 2, h * .48), h * .25, 5);
  }

  void _rodilla(Canvas canvas, Size size, {required bool costra}) {
    final w = size.width;
    final h = size.height;
    // Una pierna doblada, de lado.
    final pierna = Path()
      ..moveTo(w * .05, h * .3)
      ..lineTo(w * .5, h * .3)
      ..quadraticBezierTo(w * .66, h * .32, w * .66, h * .5)
      ..lineTo(w * .62, h * .95)
      ..lineTo(w * .44, h * .95)
      ..lineTo(w * .46, h * .62)
      ..lineTo(w * .05, h * .62)
      ..close();
    canvas.drawPath(pierna, _relleno(const Color(0xFFF2C29B)));
    canvas.drawPath(pierna, _trazo(3));
    final rodilla = Offset(w * .56, h * .42);
    if (costra) {
      canvas.drawOval(
        Rect.fromCenter(center: rodilla, width: w * .12, height: h * .12),
        _relleno(const Color(0xFF7C2D12)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: rodilla, width: w * .16, height: h * .16),
        _trazo(2, const Color(0xFFFCA5A5)),
      );
    } else {
      canvas.drawLine(
        rodilla + Offset(-w * .05, -h * .05),
        rodilla + Offset(w * .05, h * .05),
        _trazo(5, const Color(0xFFDC2626)),
      );
      for (var i = 0; i < 6; i++) {
        canvas.drawCircle(
          rodilla + Offset((i - 2.5) * w * .018, (i % 3 - 1) * h * .03),
          w * .009,
          _relleno(const Color(0xFF78350F)),
        );
      }
      if (eleccion == 'lavar') {
        for (var i = 0; i < 8; i++) {
          canvas.drawCircle(
            rodilla +
                Offset(math.cos(i * .8) * w * .08, math.sin(i * .8) * h * .1),
            w * .016,
            _relleno(Colors.white),
          );
        }
      }
    }
  }

  void _vacuna(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Jeringa.
    canvas.save();
    canvas.translate(w * .3, h * .5);
    canvas.rotate(-.5);
    final cuerpo = RRect.fromLTRBR(
      -w * .14,
      -h * .07,
      w * .1,
      h * .07,
      const Radius.circular(4),
    );
    canvas.drawRRect(cuerpo, _relleno(const Color(0xFFE0F2FE)));
    canvas.drawRRect(cuerpo, _trazo());
    canvas.drawRect(
      Rect.fromLTRB(-w * .1, -h * .05, w * .02, h * .05),
      _relleno(const Color(0xFF38BDF8)),
    );
    canvas.drawLine(Offset(w * .1, 0), Offset(w * .2, 0), _trazo(2));
    canvas.drawLine(Offset(-w * .14, 0), Offset(-w * .22, 0), _trazo(4));
    canvas.restore();
    // Un microbio con un signo de interrogación: ¿qué pasa cuando llega?
    pintarMicrobio(canvas, Offset(w * .72, h * .5), h * .16);
    final texto = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          fontSize: h * .28,
          fontWeight: FontWeight.w900,
          color: _contorno,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    texto.paint(canvas, Offset(w * .84, h * .1));
  }

  @override
  bool shouldRepaint(PintorEscenaDefensa old) =>
      old.escena != escena || old.eleccion != eleccion || old.t != t;
}

/// Una célula o pieza de la sangre.
class DibujoCelulaDefensa extends StatelessWidget {
  const DibujoCelulaDefensa({
    required this.tipo,
    required this.tamano,
    super.key,
  });

  /// `microbio`, `rojo`, `blanco`, `piel` o `plaqueta`.
  final String tipo;
  final double tamano;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(tamano), painter: _PintorCelula(tipo));
}

/// El tipo de dibujo de un objeto de los retos de la herida.
String tipoCelula(String id) => switch (id) {
  _ when id.startsWith('microbio') => 'microbio',
  _ when id.startsWith('rojo') || id == 'globulo-rojo' => 'rojo',
  'globulo-blanco' => 'blanco',
  'plaqueta' => 'plaqueta',
  _ => 'piel',
};

void pintarCelula(Canvas canvas, Offset c, double r, String tipo) {
  switch (tipo) {
    case 'microbio':
      pintarMicrobio(canvas, c, r * .62);
    case 'rojo':
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 2, height: r * 1.6),
        _relleno(const Color(0xFFDC2626)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 1, height: r * .7),
        _relleno(const Color(0xFFB91C1C)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 2, height: r * 1.6),
        _trazo(r * .1, const Color(0xFF7F1D1D)),
      );
    case 'blanco':
      final p = Path();
      for (var i = 0; i <= 12; i++) {
        final a = i * math.pi / 6;
        final d = r * (i.isEven ? 1 : .86);
        final q = c + Offset(math.cos(a) * d, math.sin(a) * d);
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      p.close();
      canvas.drawPath(p, _relleno(const Color(0xFFF8FAFC)));
      canvas.drawPath(p, _trazo(r * .1, const Color(0xFF64748B)));
      canvas.drawCircle(
        c + Offset(r * .15, r * .1),
        r * .38,
        _relleno(const Color(0xFFA78BFA)),
      );
    case 'plaqueta':
      for (var i = 0; i < 3; i++) {
        final q = c + Offset((i - 1) * r * .6, (i.isOdd ? -1 : 1) * r * .25);
        canvas.drawOval(
          Rect.fromCenter(center: q, width: r * .7, height: r * .45),
          _relleno(const Color(0xFFFBBF24)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: q, width: r * .7, height: r * .45),
          _trazo(r * .08, const Color(0xFF92400E)),
        );
      }
    default:
      final caja = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: r * 1.9, height: r * 1.5),
        Radius.circular(r * .3),
      );
      canvas.drawRRect(caja, _relleno(const Color(0xFFFBCFE8)));
      canvas.drawRRect(caja, _trazo(r * .1, const Color(0xFF9D174D)));
      canvas.drawCircle(c, r * .3, _relleno(const Color(0xFFBE185D)));
  }
}

class _PintorCelula extends CustomPainter {
  _PintorCelula(this.tipo);

  final String tipo;

  @override
  void paint(Canvas canvas, Size size) =>
      pintarCelula(canvas, size.center(Offset.zero), size.width * .42, tipo);

  @override
  bool shouldRepaint(_PintorCelula old) => old.tipo != tipo;
}

/// La piel vista por dentro, con el corte y lo que lo va cerrando.
class PintorCorte extends CustomPainter {
  PintorCorte({required this.colocadas, required this.huecos});

  final int colocadas;
  final int huecos;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cerrada = colocadas >= huecos;
    // Capas de la piel.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * .28),
      _relleno(const Color(0xFFE0F2FE)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * .28, w, h * .18),
      _relleno(const Color(0xFFF9C4A7)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * .46, w, h * .54),
      _relleno(const Color(0xFFFDE2D2)),
    );
    // Vaso sanguíneo.
    final vaso = Rect.fromLTWH(0, h * .74, w, h * .14);
    canvas.drawRect(vaso, _relleno(const Color(0xFFFCA5A5)));
    canvas.drawLine(
      vaso.topLeft,
      vaso.topRight,
      _trazo(2, const Color(0xFFB91C1C)),
    );
    canvas.drawLine(
      vaso.bottomLeft,
      vaso.bottomRight,
      _trazo(2, const Color(0xFFB91C1C)),
    );
    for (var i = 0; i < 6; i++) {
      pintarCelula(
        canvas,
        Offset(w * (.08 + i * .17), vaso.center.dy),
        h * .04,
        i == 2 ? 'blanco' : 'rojo',
      );
    }
    // El corte: una V que baja hasta el vaso.
    final corte = Path()
      ..moveTo(w * .38, h * .28)
      ..lineTo(w * .62, h * .28)
      ..lineTo(w * .52, h * .74)
      ..lineTo(w * .48, h * .74)
      ..close();
    canvas.drawPath(corte, _relleno(const Color(0xFFE0F2FE)));
    if (!cerrada) {
      // Sangre que sale.
      for (var i = 0; i < 4; i++) {
        canvas.drawCircle(
          Offset(w * (.47 + (i % 2) * .06), h * (.66 - i * .1)),
          h * .025,
          _relleno(const Color(0xFFDC2626)),
        );
      }
    }
    // Las plaquetas van llenando el corte desde abajo.
    for (var i = 0; i < colocadas && i < huecos; i++) {
      final y = h * (.68 - i * (.38 / huecos));
      pintarCelula(canvas, Offset(w * .5, y), h * .07, 'plaqueta');
    }
    if (cerrada) {
      final costra = Path()
        ..moveTo(w * .36, h * .3)
        ..quadraticBezierTo(w * .5, h * .18, w * .64, h * .3)
        ..close();
      canvas.drawPath(costra, _relleno(const Color(0xFF7C2D12)));
    }
    canvas.drawPath(corte, _trazo(2, const Color(0xFF9A3412)));
  }

  @override
  bool shouldRepaint(PintorCorte old) =>
      old.colocadas != colocadas || old.huecos != huecos;
}

/// El fondo de la sangre bajo la piel, donde se cazan los microbios.
class PintorSangre extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * .05),
    );
    canvas.drawRRect(r, _relleno(const Color(0xFFFEE2E2)));
    canvas.save();
    canvas.clipRRect(r);
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(size.width * (i * .17 + .05), size.height * (.1 + (i % 3) * .4)),
        size.width * .07,
        _relleno(const Color(0xFFFECACA)),
      );
    }
    canvas.restore();
    canvas.drawRRect(r, _trazo(2, const Color(0xFFFCA5A5)));
  }

  @override
  bool shouldRepaint(PintorSangre old) => false;
}

/// Una mesa de la clase en el contagio: `sano`, `enfermo`, `curado`,
/// `vacunado` o `cero` (por donde llega el virus).
class DibujoAlumno extends StatelessWidget {
  const DibujoAlumno({required this.estado, required this.tamano, super.key});

  final String estado;
  final double tamano;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(tamano), painter: _PintorAlumno(estado));
}

class _PintorAlumno extends CustomPainter {
  _PintorAlumno(this.estado);

  final String estado;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s * .42);
    final r = s * .26;
    final piel = switch (estado) {
      'enfermo' || 'cero' => const Color(0xFFFCA5A5),
      'curado' => const Color(0xFFE5E7EB),
      _ => const Color(0xFFF2C29B),
    };
    // Mesa.
    canvas.drawRRect(
      RRect.fromLTRBR(
        s * .08,
        s * .72,
        s * .92,
        s * .9,
        Radius.circular(s * .05),
      ),
      _relleno(const Color(0xFFD6A46B)),
    );
    canvas.drawCircle(c, r, _relleno(piel));
    canvas.drawCircle(c, r, _trazo(s * .04));
    final ojos = _relleno(_contorno);
    canvas.drawCircle(c + Offset(-r * .35, -r * .1), r * .1, ojos);
    canvas.drawCircle(c + Offset(r * .35, -r * .1), r * .1, ojos);
    final enfermo = estado == 'enfermo' || estado == 'cero';
    canvas.drawArc(
      Rect.fromCenter(
        center: c + Offset(0, r * (enfermo ? .5 : .25)),
        width: r,
        height: r * .5,
      ),
      enfermo ? math.pi + .3 : .3,
      math.pi - .6,
      false,
      _trazo(s * .035),
    );
    if (enfermo) {
      // Termómetro.
      canvas.drawLine(
        c + Offset(r * .6, r * .3),
        c + Offset(r * 1.2, r * .7),
        _trazo(s * .05, const Color(0xFF94A3B8)),
      );
      canvas.drawCircle(
        c + Offset(r * 1.2, r * .7),
        s * .04,
        _relleno(const Color(0xFFDC2626)),
      );
    }
    if (estado == 'cero') {
      pintarMicrobio(canvas, Offset(s * .82, s * .16), s * .1);
    }
    if (estado == 'vacunado') {
      final escudo = Path()
        ..moveTo(s * .78, s * .04)
        ..lineTo(s * .96, s * .1)
        ..quadraticBezierTo(s * .96, s * .3, s * .78, s * .38)
        ..quadraticBezierTo(s * .6, s * .3, s * .6, s * .1)
        ..close();
      canvas.drawPath(escudo, _relleno(const Color(0xFF22C55E)));
      canvas.drawPath(escudo, _trazo(s * .025));
    }
  }

  @override
  bool shouldRepaint(_PintorAlumno old) => old.estado != estado;
}

/// La gráfica de enfermos por día.
class PintorGraficaContagio extends CustomPainter {
  PintorGraficaContagio({
    required this.enfermos,
    required this.total,
    required this.hasta,
    required this.colorLinea,
    required this.colorEjes,
    this.meta,
  });

  final List<int> enfermos;
  final int total;

  /// Hasta qué día se ve (los días van apareciendo).
  final double hasta;
  final int? meta;
  final Color colorLinea;
  final Color colorEjes;

  @override
  void paint(Canvas canvas, Size size) {
    final ejes = _trazo(1.6, colorEjes);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      ejes,
    );
    canvas.drawLine(Offset.zero, Offset(0, size.height), ejes);
    if (meta != null) {
      final y = size.height * (1 - meta! / total);
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 4, y),
          _trazo(1.4, const Color(0xFF16A34A)),
        );
      }
    }
    if (enfermos.length < 2) return;
    final p = Path();
    final paso = size.width / (enfermos.length - 1);
    final ultimo = hasta.clamp(0, enfermos.length - 1).toDouble();
    for (var d = 0; d <= ultimo.floor(); d++) {
      final q = Offset(d * paso, size.height * (1 - enfermos[d] / total));
      d == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(p, _trazo(3, colorLinea));
  }

  @override
  bool shouldRepaint(PintorGraficaContagio old) =>
      old.hasta != hasta || old.enfermos != enfermos || old.meta != meta;
}
