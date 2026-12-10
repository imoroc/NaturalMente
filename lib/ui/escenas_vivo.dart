import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «¿Vivo o no vivo?»: elementos del parque, visor del
// microscopio, emblemas de los reinos y tipos de alimentación.

const _tinta = Color(0xFF334155);

Paint _trazo(double grosor, [Color color = _tinta]) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _relleno(Color color) => Paint()..color = color;

// --- Fácil: el parque ---

/// El parque: cielo con sol, colinas con árboles lejanos, césped, un camino
/// y, bajo algunas cosas, el sitio donde están (el banco del robot, el
/// arriate de la semilla, la flor de la mariquita…).
///
/// [sitios] son los rectángulos de cada cosa, para dibujar su sitio debajo.
class PintorParqueVivo extends CustomPainter {
  const PintorParqueVivo({
    required this.tiempo,
    required this.sitios,
    this.soloSitios = false,
  });

  /// De 0 (hoy) a 1 (un mes después).
  final double tiempo;
  final Map<String, Rect> sitios;
  final bool soloSitios;

  void _pintarPaisaje(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .36;
    final cielo = Rect.fromLTWH(0, 0, w, horizonte + 2);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(
              const Color(0xFF7CC6F7),
              const Color(0xFF93C5FD),
              tiempo,
            )!,
            const Color(0xFFE0F2FE),
          ],
        ).createShader(cielo),
    );
    // Sol.
    final sol = Offset(w * .9, h * .09);
    canvas.drawCircle(sol, w * .075, _relleno(const Color(0x55FDE047)));
    canvas.drawCircle(sol, w * .05, _relleno(const Color(0xFFFDE047)));
    // Colinas lejanas con árboles redondos.
    canvas.drawPath(
      Path()
        ..moveTo(0, horizonte)
        ..quadraticBezierTo(w * .2, horizonte - h * .12, w * .45, horizonte)
        ..quadraticBezierTo(w * .7, horizonte - h * .15, w, horizonte - h * .02)
        ..lineTo(w, horizonte + 2)
        ..lineTo(0, horizonte + 2)
        ..close(),
      _relleno(const Color(0xFF9CCB86)),
    );
    for (final (x, y, r) in const [
      (.36, -.035, .03),
      (.41, -.03, .025),
      (.62, -.07, .03),
      (.67, -.075, .035),
      (.73, -.07, .028),
    ]) {
      final c = Offset(w * x, horizonte + h * y);
      canvas.drawRect(
        Rect.fromCenter(
          center: c + Offset(0, w * r),
          width: w * .008,
          height: w * r * 1.2,
        ),
        _relleno(const Color(0xFF7C5A3A)),
      );
      canvas.drawCircle(c, w * r, _relleno(const Color(0xFF5FA55A)));
    }
    // Césped.
    final suelo = Rect.fromLTWH(0, horizonte, w, h - horizonte);
    canvas.drawRect(
      suelo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB7DE8C), Color(0xFF8BC164)],
        ).createShader(suelo),
    );
    // Camino de tierra que se aleja.
    canvas.drawPath(
      Path()
        ..moveTo(w * .4, h)
        ..cubicTo(w * .44, h * .78, w * .58, h * .6, w * .5, horizonte)
        ..lineTo(w * .55, horizonte)
        ..cubicTo(w * .66, h * .6, w * .56, h * .8, w * .62, h)
        ..close(),
      _relleno(const Color(0xFFE9D5A9)),
    );
    for (final (x, y) in const [(.47, .9), (.53, .74), (.57, .52), (.5, .82)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * y),
          width: w * .025,
          height: w * .012,
        ),
        _relleno(const Color(0xFFCDB98C)),
      );
    }
    // Matas de hierba.
    final hierba = _trazo(1.6, const Color(0xFF5E9E45));
    for (final (x, y) in const [
      (.08, .5),
      (.3, .62),
      (.7, .55),
      (.92, .64),
      (.2, .94),
      (.76, .96),
      (.36, .46),
    ]) {
      final b = Offset(w * x, h * y);
      for (final d in const [-1.0, 0.0, 1.0]) {
        canvas.drawLine(
          b,
          b + Offset(d * w * .012, -w * (.03 + tiempo * .012)),
          hierba,
        );
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!soloSitios) _pintarPaisaje(canvas, size);
    // El sitio de cada cosa.
    void bajo(String id, void Function(Rect r) pintar) {
      final r = sitios[id];
      if (r != null) pintar(r);
    }

    // Sombra bajo el árbol.
    bajo('vivo-arbol', (r) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r.center.dx, r.bottom - r.height * .06),
          width: r.width * .8,
          height: r.height * .12,
        ),
        _relleno(const Color(0x332F5D1E)),
      );
    });
    // Banco de madera bajo el robot.
    bajo('vivo-robot', (r) {
      final madera = _relleno(const Color(0xFFB7793F));
      final asiento = r.bottom - r.height * .12;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            r.left - r.width * .12,
            r.top + r.height * .3,
            r.width * 1.24,
            r.height * .12,
          ),
          const Radius.circular(3),
        ),
        madera,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            r.left - r.width * .15,
            asiento - r.height * .05,
            r.width * 1.3,
            r.height * .12,
          ),
          const Radius.circular(3),
        ),
        madera,
      );
      for (final x in [r.left - r.width * .05, r.right + r.width * .02]) {
        canvas.drawRect(
          Rect.fromLTWH(x, asiento, r.width * .06, r.height * .2),
          _relleno(const Color(0xFF7C4A21)),
        );
      }
    });
    // Arriate de tierra donde está la semilla.
    bajo('vivo-semilla', (r) {
      final arriate = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(r.center.dx, r.bottom - r.height * .2),
          width: r.width * 2,
          height: r.height * .6,
        ),
        Radius.circular(r.height * .2),
      );
      canvas.drawRRect(arriate, _relleno(const Color(0xFF8B5E34)));
      canvas.drawRRect(arriate, _trazo(3, const Color(0xFFA16207)));
      for (var i = 0; i < 5; i++) {
        canvas.drawLine(
          Offset(
            arriate.left + arriate.width * (.15 + i * .17),
            arriate.top + arriate.height * .35,
          ),
          Offset(
            arriate.left + arriate.width * (.22 + i * .17),
            arriate.top + arriate.height * .35,
          ),
          _trazo(1.4, const Color(0xFF6B4423)),
        );
      }
    });
    // Una flor grande donde está la mariquita.
    bajo('vivo-mariquita', (r) {
      final base = Offset(r.center.dx, r.bottom + r.height * .1);
      canvas.drawLine(
        base,
        base - Offset(0, r.height * .7),
        _trazo(3, const Color(0xFF3F8A2E)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy - r.height * .3)
          ..quadraticBezierTo(
            base.dx - r.width * .6,
            base.dy - r.height * .6,
            base.dx - r.width * .5,
            base.dy - r.height * .15,
          )
          ..close(),
        _relleno(const Color(0xFF65A30D)),
      );
      final flor = base - Offset(0, r.height * .72);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        canvas.drawCircle(
          flor + Offset(math.cos(a), math.sin(a)) * r.width * .3,
          r.width * .2,
          _relleno(const Color(0xFFFFFFFF)),
        );
      }
      canvas.drawCircle(flor, r.width * .17, _relleno(const Color(0xFFFACC15)));
    });
    // Musgo al pie de la seta.
    bajo('vivo-seta', (r) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r.center.dx, r.bottom - r.height * .1),
          width: r.width * 1.1,
          height: r.height * .22,
        ),
        _relleno(const Color(0xFF4D7C0F)),
      );
    });
    // Sombra de la piedra y del gato.
    for (final id in ['vivo-piedra', 'vivo-gato']) {
      bajo(id, (r) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(r.center.dx, r.bottom - r.height * .08),
            width: r.width * .8,
            height: r.height * .14,
          ),
          _relleno(const Color(0x332F5D1E)),
        );
      });
    }
  }

  @override
  bool shouldRepaint(PintorParqueVivo old) =>
      old.tiempo != tiempo ||
      old.soloSitios != soloSitios ||
      old.sitios.toString() != sitios.toString();
}

/// El charco del camino: el sol lo evapora y se hace pequeño.
class PintorCharco extends CustomPainter {
  const PintorCharco(this.tiempo, {this.soloVapor = false});

  final double tiempo;
  final bool soloVapor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final escala = 1 - tiempo * .7;
    final c = Offset(w / 2, h * .62);
    if (!soloVapor) {
      final forma = Path.combine(
        PathOperation.union,
        Path()..addOval(
          Rect.fromCenter(
            center: c,
            width: w * .95 * escala,
            height: h * .42 * escala,
          ),
        ),
        Path()..addOval(
          Rect.fromCenter(
            center: c + Offset(w * .22 * escala, -h * .1 * escala),
            width: w * .45 * escala,
            height: h * .3 * escala,
          ),
        ),
      );
      canvas.drawPath(forma, _relleno(const Color(0xFF7DD3FC)));
      canvas.drawPath(forma, _trazo(2, const Color(0xFF0284C7)));
      canvas.drawLine(
        c + Offset(-w * .25 * escala, -h * .04 * escala),
        c + Offset(-w * .05 * escala, -h * .1 * escala),
        _trazo(2.4, const Color(0xCCFFFFFF)),
      );
    }
    // Vapor que sube mientras se seca.
    if (tiempo > .15) {
      final vapor = _trazo(1.6, const Color(0x9994A3B8));
      for (final dx in const [-.18, .05, .25]) {
        final x = c.dx + w * dx;
        final y = c.dy - h * .2;
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x - w * .05, y - h * .1, x, y - h * .2)
            ..quadraticBezierTo(x + w * .05, y - h * .3, x, y - h * .4),
          vapor,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorCharco old) =>
      old.tiempo != tiempo || old.soloVapor != soloVapor;
}

/// El brote que sale de la semilla con el tiempo.
class PintorBrote extends CustomPainter {
  const PintorBrote(this.crecimiento);

  /// De 0 (nada) a 1 (una plantita con cuatro hojas).
  final double crecimiento;

  @override
  void paint(Canvas canvas, Size size) {
    if (crecimiento <= 0) return;
    final w = size.width, h = size.height;
    final base = Offset(w / 2, h);
    final alto = h * .9 * crecimiento;
    final punta = base - Offset(0, alto);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          base.dx - w * .08,
          base.dy - alto * .5,
          punta.dx,
          punta.dy,
        ),
      _trazo(w * .07, const Color(0xFF3F8A2E)),
    );
    void hoja(Offset en, double lado, double t) {
      canvas.drawPath(
        Path()
          ..moveTo(en.dx, en.dy)
          ..quadraticBezierTo(
            en.dx + lado * w * .25 * t,
            en.dy - h * .2 * t,
            en.dx + lado * w * .45 * t,
            en.dy - h * .05 * t,
          )
          ..quadraticBezierTo(
            en.dx + lado * w * .2 * t,
            en.dy + h * .02 * t,
            en.dx,
            en.dy,
          ),
        _relleno(const Color(0xFF65A30D)),
      );
    }

    hoja(punta, -1, crecimiento);
    hoja(punta, 1, crecimiento);
    if (crecimiento > .6) {
      final t = (crecimiento - .6) / .4;
      final medio = base - Offset(w * .03, alto * .5);
      hoja(medio, -1, t * .8);
      hoja(medio, 1, t * .8);
    }
  }

  @override
  bool shouldRepaint(PintorBrote old) => old.crecimiento != crecimiento;
}

/// Las flores se van abriendo en distintos puntos de la copa.
class FloresArbolVivo extends StatelessWidget {
  const FloresArbolVivo({
    required this.cantidad,
    required this.tamano,
    super.key,
  });

  final double cantidad;
  final double tamano;

  static const _sitios = [
    (.3, .2),
    (.5, .12),
    (.7, .22),
    (.22, .38),
    (.42, .3),
    (.62, .34),
    (.8, .4),
    (.35, .48),
    (.58, .5),
    (.48, .22),
  ];

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (final (x, y) in _sitios.take((_sitios.length * cantidad).ceil()))
        Positioned(
          left: tamano * (x - .065),
          top: tamano * (y - .065),
          width: tamano * .13,
          height: tamano * .13,
          child: const IlustracionEstatica(
            grupo: 'retos',
            id: 'cerezo-flor',
            ajuste: BoxFit.contain,
            respaldo: Icon(
              Icons.local_florist,
              color: Color(0xFFF9A8D4),
              size: 9,
            ),
          ),
        ),
    ],
  );
}

// --- Difícil: el microscopio ---

/// Lo que se ve al microscopio de cada muestra. A ×10 se ve la forma y
/// cuántas células hay; a ×100, también el núcleo y los cloroplastos.
class PintorMicroscopioVivo extends CustomPainter {
  const PintorMicroscopioVivo(
    this.id, {
    required this.cerca,
    this.soloAro = false,
  });

  final String id;
  final bool cerca;
  final bool soloAro;

  static const _nucleo = Color(0xFF7C3AED);
  static const _verde = Color(0xFF16A34A);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final centro = Offset(w / 2, size.height / 2);
    final radio = w / 2 - 3;
    if (!soloAro) {
      final campo = Path()
        ..addOval(Rect.fromCircle(center: centro, radius: radio));
      canvas.drawPath(
        campo,
        Paint()
          ..shader = RadialGradient(
            colors: const [Color(0xFFFFFDF0), Color(0xFFFDF3C7)],
          ).createShader(Rect.fromCircle(center: centro, radius: radio)),
      );
      canvas.save();
      canvas.clipPath(campo);
      switch (id) {
        case 'vivo-helecho':
          _plantas(canvas, w);
        case 'vivo-champinon':
          _hifas(canvas, w);
        case 'vivo-levadura':
          _levaduras(canvas, w);
        case 'vivo-bacteria':
          _bacterias(canvas, w);
        case 'vivo-paramecio':
          _paramecio(canvas, w);
        case 'vivo-alga':
          _alga(canvas, w);
        case 'vivo-mariquita':
          _animal(canvas, w);
        default:
          _cristales(canvas, w);
      }
      canvas.restore();
    }
    // Sombra del borde del ocular y el aro.
    canvas.drawCircle(
      centro,
      radio - 6,
      Paint()
        ..color = const Color(0x22000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(centro, radio, _trazo(6, const Color(0xFF1E293B)));
  }

  /// Tejido de helecho: células alargadas con pared gruesa, como ladrillos.
  void _plantas(Canvas canvas, double w) {
    final ancho = w * (cerca ? .3 : .15);
    final alto = ancho * .55;
    final pared = _trazo(cerca ? 4 : 2.2, const Color(0xFF65793A));
    for (var fila = 0; fila * alto < w + alto; fila++) {
      final desfase = fila.isOdd ? ancho / 2 : 0;
      for (var x = -ancho; x < w + ancho; x += ancho) {
        final r = Rect.fromLTWH(x + desfase, fila * alto, ancho, alto);
        canvas.drawRect(r.deflate(1), _relleno(const Color(0xFFE3F5C0)));
        canvas.drawRect(r, pared);
        if (cerca) {
          for (final (dx, dy) in const [
            (.15, .25),
            (.32, .75),
            (.55, .22),
            (.78, .7),
            (.88, .3),
            (.12, .72),
          ]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(r.left + r.width * dx, r.top + r.height * dy),
                width: r.width * .11,
                height: r.height * .16,
              ),
              _relleno(_verde),
            );
          }
          canvas.drawCircle(
            Offset(r.left + r.width * .5, r.top + r.height * .5),
            r.height * .16,
            _relleno(_nucleo),
          );
        } else {
          canvas.drawRect(
            r.deflate(r.height * .2),
            _relleno(const Color(0x3384CC16)),
          );
        }
      }
    }
  }

  /// Champiñón: hilos largos (hifas) que se ramifican, divididos en trozos.
  void _hifas(Canvas canvas, double w) {
    final grosor = w * (cerca ? .09 : .035);
    final hilo = Paint()
      ..color = const Color(0xFFE7D7B6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    final borde = _trazo(grosor + 3, const Color(0xFF8D6E46));
    final hilos = cerca
        ? const [
            [(-.1, .35), (.5, .45), (1.1, .3)],
            [(.4, .44), (.55, .8), (.5, 1.1)],
            [(-.1, .75), (.35, .7), (.7, .95)],
            [(.6, -.1), (.68, .2), (.95, .5)],
          ]
        : const [
            [(-.1, .3), (.4, .38), (1.1, .28)],
            [(.3, .36), (.42, .7), (.38, 1.1)],
            [(-.1, .62), (.5, .58), (1.1, .72)],
            [(.55, -.1), (.62, .3), (.85, .62)],
            [(.15, -.1), (.2, .3), (.05, .5)],
            [(.7, .6), (.8, .85), (1.1, .95)],
            [(-.1, .9), (.3, .86), (.5, 1.1)],
          ];
    final caminos = [
      for (final h in hilos)
        Path()
          ..moveTo(w * h[0].$1, w * h[0].$2)
          ..quadraticBezierTo(
            w * h[1].$1,
            w * h[1].$2,
            w * h[2].$1,
            w * h[2].$2,
          ),
    ];
    for (final p in caminos) {
      canvas.drawPath(p, borde);
    }
    for (final p in caminos) {
      canvas.drawPath(p, hilo);
    }
    // Tabiques que dividen cada hilo y, a ×100, un núcleo en cada trozo.
    for (final p in caminos) {
      for (final m in p.computeMetrics()) {
        final paso = w * (cerca ? .16 : .08);
        for (var d = paso; d < m.length; d += paso) {
          final t = m.getTangentForOffset(d);
          if (t == null) continue;
          final normal = Offset(-t.vector.dy, t.vector.dx) * (grosor / 2);
          canvas.drawLine(
            t.position - normal,
            t.position + normal,
            _trazo(1.6, const Color(0xFF8D6E46)),
          );
          if (cerca) {
            final n = m.getTangentForOffset(d - paso / 2);
            if (n != null) {
              canvas.drawCircle(n.position, grosor * .22, _relleno(_nucleo));
            }
          }
        }
      }
    }
  }

  /// Levadura: células ovaladas, algunas con una yema que les sale.
  void _levaduras(Canvas canvas, double w) {
    final sitios = cerca
        ? const [(.38, .42, .0), (.68, .66, .7)]
        : const [
            (.3, .3, .2),
            (.52, .25, -.4),
            (.7, .4, .8),
            (.4, .55, .1),
            (.62, .68, -.6),
            (.25, .7, .5),
            (.8, .62, .3),
            (.48, .82, .9),
          ];
    final tam = w * (cerca ? .3 : .1);
    for (final (x, y, giro) in sitios) {
      canvas.save();
      canvas.translate(w * x, w * y);
      canvas.rotate(giro);
      final cuerpo = Rect.fromCenter(
        center: Offset.zero,
        width: tam,
        height: tam * .8,
      );
      final yema = Rect.fromCenter(
        center: Offset(tam * .55, -tam * .1),
        width: tam * .42,
        height: tam * .36,
      );
      for (final r in [cuerpo, yema]) {
        canvas.drawOval(r, _relleno(const Color(0xFFFFF1D6)));
        canvas.drawOval(r, _trazo(cerca ? 2.4 : 1.4, const Color(0xFFB45309)));
      }
      if (cerca) {
        canvas.drawCircle(
          Offset(-tam * .15, tam * .05),
          tam * .12,
          _relleno(_nucleo),
        );
        canvas.drawCircle(
          Offset(tam * .15, -tam * .1),
          tam * .14,
          _relleno(const Color(0x66BAE6FD)),
        );
      }
      canvas.restore();
    }
  }

  /// Bacterias: bastoncitos diminutos, algunos en cadena. Por dentro, a
  /// ×100, un ovillo de material sin envoltura: no hay núcleo.
  void _bacterias(Canvas canvas, double w) {
    final largo = w * (cerca ? .3 : .07);
    final sitios = cerca
        ? const [
            (.32, .35, .3),
            (.62, .45, -.5),
            (.45, .7, 1.2),
            (.75, .75, .2),
          ]
        : [
            for (var i = 0; i < 26; i++)
              (.12 + (i * 37 % 77) / 100, .12 + (i * 53 % 77) / 100, i * .7),
          ];
    for (final (x, y, giro) in sitios) {
      canvas.save();
      canvas.translate(w * x, w * y);
      canvas.rotate(giro);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: largo, height: largo * .36),
        Radius.circular(largo * .18),
      );
      canvas.drawRRect(r, _relleno(const Color(0xFFDDD6FE)));
      canvas.drawRRect(r, _trazo(cerca ? 2.4 : 1.2, const Color(0xFF6D28D9)));
      if (cerca) {
        canvas.drawPath(
          Path()
            ..moveTo(-largo * .25, 0)
            ..cubicTo(
              -largo * .1,
              -largo * .12,
              0,
              largo * .12,
              largo * .08,
              -largo * .04,
            )
            ..cubicTo(
              largo * .16,
              -largo * .12,
              largo * .2,
              largo * .08,
              largo * .26,
              0,
            ),
          _trazo(1.6, const Color(0xFF6D28D9)),
        );
        // Flagelo.
        canvas.drawPath(
          Path()
            ..moveTo(largo * .5, 0)
            ..quadraticBezierTo(largo * .62, -largo * .12, largo * .72, 0)
            ..quadraticBezierTo(largo * .82, largo * .12, largo * .92, 0),
          _trazo(1.4, const Color(0xFF6D28D9)),
        );
      }
      canvas.restore();
    }
  }

  /// Paramecio: una célula con forma de zapatilla, cubierta de pelillos
  /// (cilios), con su boca y bolitas de comida dentro.
  void _paramecio(Canvas canvas, double w) {
    final sitios = cerca
        ? const [(.5, .5, -.3)]
        : const [(.32, .36, .4), (.66, .62, -.6), (.3, .74, 1.4)];
    final largo = w * (cerca ? .78 : .26);
    for (final (x, y, giro) in sitios) {
      canvas.save();
      canvas.translate(w * x, w * y);
      canvas.rotate(giro);
      final ancho = largo * .38;
      final cuerpo = Path()
        ..moveTo(-largo / 2, 0)
        ..cubicTo(
          -largo / 2,
          -ancho * .6,
          largo * .1,
          -ancho * .55,
          largo / 2,
          -ancho * .1,
        )
        ..cubicTo(
          largo * .55,
          ancho * .25,
          largo * .2,
          ancho * .55,
          -largo * .05,
          ancho * .35,
        )
        ..cubicTo(
          -largo * .2,
          ancho * .6,
          -largo / 2,
          ancho * .5,
          -largo / 2,
          0,
        )
        ..close();
      // Cilios alrededor.
      for (final m in cuerpo.computeMetrics()) {
        final paso = cerca ? 7.0 : 4.0;
        for (var d = 0.0; d < m.length; d += paso) {
          final t = m.getTangentForOffset(d)!;
          final fuera = Offset(t.vector.dy, -t.vector.dx) * (cerca ? 9 : 4);
          canvas.drawLine(
            t.position,
            t.position + fuera,
            _trazo(1, const Color(0xFF0F766E)),
          );
        }
      }
      canvas.drawPath(cuerpo, _relleno(const Color(0xFFD1FAE5)));
      canvas.drawPath(
        cuerpo,
        _trazo(cerca ? 2.6 : 1.4, const Color(0xFF0F766E)),
      );
      // Surco de la boca.
      canvas.drawPath(
        Path()
          ..moveTo(-largo * .1, -ancho * .25)
          ..quadraticBezierTo(
            largo * .05,
            ancho * .05,
            largo * .02,
            ancho * .28,
          ),
        _trazo(cerca ? 2.4 : 1.2, const Color(0xFF0F766E)),
      );
      if (cerca) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-largo * .12, ancho * .02),
            width: largo * .2,
            height: ancho * .32,
          ),
          _relleno(_nucleo),
        );
        for (final (dx, dy) in const [
          (.18, -.1),
          (.28, .08),
          (-.32, -.12),
          (.12, .14),
        ]) {
          canvas.drawCircle(
            Offset(largo * dx, ancho * dy),
            largo * .035,
            _relleno(const Color(0xFFFBBF24)),
          );
          canvas.drawCircle(
            Offset(largo * dx, ancho * dy),
            largo * .035,
            _trazo(1, const Color(0xFFB45309)),
          );
        }
      }
      canvas.restore();
    }
  }

  /// Alga verde de una célula: ovalada, con dos flagelos y un cloroplasto
  /// grande en forma de copa.
  void _alga(Canvas canvas, double w) {
    final sitios = cerca
        ? const [(.5, .55, .0)]
        : const [
            (.3, .32, .4),
            (.62, .3, -.3),
            (.45, .6, .2),
            (.74, .66, -.8),
            (.24, .72, .9),
          ];
    final tam = w * (cerca ? .44 : .11);
    for (final (x, y, giro) in sitios) {
      canvas.save();
      canvas.translate(w * x, w * y);
      canvas.rotate(giro);
      final cuerpo = Rect.fromCenter(
        center: Offset.zero,
        width: tam * .8,
        height: tam,
      );
      for (final lado in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(lado * tam * .05, -tam * .5)
            ..quadraticBezierTo(
              lado * tam * .2,
              -tam * .9,
              lado * tam * .6,
              -tam * 1.05,
            ),
          _trazo(cerca ? 2 : 1, const Color(0xFF15803D)),
        );
      }
      canvas.drawOval(cuerpo, _relleno(const Color(0xFFECFCCB)));
      if (cerca) {
        canvas.drawPath(
          Path()
            ..addArc(cuerpo.deflate(tam * .06), .2, math.pi * 1.9)
            ..close(),
          Paint()
            ..color = _verde
            ..style = PaintingStyle.stroke
            ..strokeWidth = tam * .16,
        );
        canvas.drawCircle(Offset(0, -tam * .05), tam * .12, _relleno(_nucleo));
        canvas.drawCircle(
          Offset(-tam * .26, -tam * .22),
          tam * .05,
          _relleno(const Color(0xFFDC2626)),
        );
      } else {
        canvas.drawOval(
          cuerpo.deflate(tam * .12),
          _relleno(const Color(0xFF4ADE80)),
        );
      }
      canvas.drawOval(
        cuerpo,
        _trazo(cerca ? 2.4 : 1.2, const Color(0xFF15803D)),
      );
      canvas.restore();
    }
  }

  /// Tejido de mariquita: células redondeadas pegadas, sin pared ni verde.
  void _animal(Canvas canvas, double w) {
    final lado = w * (cerca ? .26 : .12);
    final azar = math.Random(3);
    for (var fila = -1; fila * lado * .86 < w + lado; fila++) {
      for (var col = -1; col * lado < w + lado; col++) {
        final c = Offset(
          col * lado +
              (fila.isOdd ? lado / 2 : 0) +
              (azar.nextDouble() - .5) * lado * .15,
          fila * lado * .86 + (azar.nextDouble() - .5) * lado * .15,
        );
        final forma = Path();
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3 + math.pi / 6;
          final r = lado * (.5 + (azar.nextDouble() - .5) * .08);
          final p = c + Offset(math.cos(a), math.sin(a)) * r;
          i == 0 ? forma.moveTo(p.dx, p.dy) : forma.lineTo(p.dx, p.dy);
        }
        forma.close();
        canvas.drawPath(forma, _relleno(const Color(0xFFFFE4E6)));
        canvas.drawPath(
          forma,
          _trazo(cerca ? 1.8 : 1.1, const Color(0xFFBE6B7B)),
        );
        if (cerca) {
          canvas.drawCircle(c, lado * .14, _relleno(_nucleo));
        }
      }
    }
  }

  /// Cristal de sal: cubos transparentes con aristas, sin nada dentro.
  void _cristales(Canvas canvas, double w) {
    final zoom = cerca ? 2.0 : 1.0;
    for (final (x, y, l) in const [
      (.3, .34, .2),
      (.62, .56, .24),
      (.34, .7, .14),
      (.7, .26, .12),
    ]) {
      final c =
          Offset(w / 2, w / 2) +
          (Offset(w * x, w * y) - Offset(w / 2, w / 2)) * zoom;
      final lado = w * l * zoom;
      final frente = Rect.fromCenter(center: c, width: lado, height: lado);
      final fondo = frente.shift(Offset(lado * .25, -lado * .25));
      canvas.drawRect(fondo, _relleno(const Color(0xFFE0F2FE)));
      canvas.drawRect(frente, _relleno(const Color(0xFFF0F9FF)));
      final arista = _trazo(1.6, const Color(0xFF64748B));
      canvas.drawRect(fondo, arista);
      canvas.drawRect(frente, arista);
      for (final (a, b) in [
        (frente.topLeft, fondo.topLeft),
        (frente.topRight, fondo.topRight),
        (frente.bottomRight, fondo.bottomRight),
      ]) {
        canvas.drawLine(a, b, arista);
      }
    }
  }

  @override
  bool shouldRepaint(PintorMicroscopioVivo old) =>
      old.id != id || old.cerca != cerca || old.soloAro != soloAro;
}

// --- Difícil: emblemas de los reinos y forma de alimentarse ---

/// El emblema de cada reino: dibuja el rasgo que lo define, no un ejemplo.
class EmblemaReino extends StatelessWidget {
  const EmblemaReino({required this.id, this.tamano = 40, super.key});

  final String id;
  final double tamano;

  static Color color(String id) => switch (id) {
    'animales' => const Color(0xFFDC2626),
    'plantas' => const Color(0xFF16A34A),
    'hongos' => const Color(0xFF92400E),
    'protoctistas' => const Color(0xFF0284C7),
    'bacterias' => const Color(0xFF7C3AED),
    _ => const Color(0xFF57534E),
  };

  @override
  Widget build(BuildContext context) {
    final archivo = switch (id) {
      'protoctistas' => 'reino-diminutos',
      'bacterias' => 'vivo-bacteria',
      'no-vivo' => 'vivo-cristal',
      _ => 'reino-$id',
    };
    return SizedBox.square(
      dimension: tamano,
      child: ClipOval(
        child: ColoredBox(
          color: color(id).withValues(alpha: .14),
          child: IlustracionEstatica(
            grupo: 'vivo',
            id: archivo,
            ajuste: BoxFit.contain,
            respaldo: CustomPaint(painter: _PintorEmblema(id)),
          ),
        ),
      ),
    );
  }
}

class _PintorEmblema extends CustomPainter {
  const _PintorEmblema(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = Offset(w / 2, w / 2);
    final color = EmblemaReino.color(id);
    canvas.drawCircle(c, w / 2, _relleno(color.withValues(alpha: .14)));
    final linea = _trazo(w * .05, color);
    switch (id) {
      case 'plantas':
        // Hoja que recibe la luz del sol.
        final sol = Offset(w * .3, w * .3);
        canvas.drawCircle(sol, w * .1, _relleno(const Color(0xFFFACC15)));
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            sol + Offset(math.cos(a), math.sin(a)) * w * .14,
            sol + Offset(math.cos(a), math.sin(a)) * w * .19,
            _trazo(w * .03, const Color(0xFFEAB308)),
          );
        }
        final hoja = Path()
          ..moveTo(w * .3, w * .8)
          ..quadraticBezierTo(w * .35, w * .38, w * .8, w * .4)
          ..quadraticBezierTo(w * .75, w * .78, w * .3, w * .8)
          ..close();
        canvas.drawPath(hoja, _relleno(const Color(0xFF4ADE80)));
        canvas.drawPath(hoja, linea);
        canvas.drawLine(
          Offset(w * .3, w * .8),
          Offset(w * .66, w * .52),
          _trazo(w * .03, color),
        );
      case 'animales':
        // Una boca abierta que se come una hoja.
        final cabeza = Rect.fromCircle(
          center: Offset(w * .44, w * .52),
          radius: w * .28,
        );
        canvas.drawArc(
          cabeza,
          .55,
          2 * math.pi - 1.1,
          true,
          _relleno(const Color(0xFFFCA5A5)),
        );
        canvas.drawArc(cabeza, .55, 2 * math.pi - 1.1, true, linea);
        canvas.drawCircle(Offset(w * .44, w * .38), w * .045, _relleno(color));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * .8, w * .52),
            width: w * .18,
            height: w * .1,
          ),
          _relleno(const Color(0xFF4ADE80)),
        );
      case 'hongos':
        // Seta que suelta esporas.
        final sombrero = Path()
          ..moveTo(w * .18, w * .55)
          ..quadraticBezierTo(w * .5, w * .08, w * .82, w * .55)
          ..close();
        canvas.drawRect(
          Rect.fromLTWH(w * .42, w * .55, w * .16, w * .26),
          _relleno(const Color(0xFFFEF3C7)),
        );
        canvas.drawRect(
          Rect.fromLTWH(w * .42, w * .55, w * .16, w * .26),
          linea,
        );
        canvas.drawPath(sombrero, _relleno(const Color(0xFFD97706)));
        canvas.drawPath(sombrero, linea);
        for (final (x, y) in const [
          (.2, .72),
          (.28, .86),
          (.76, .7),
          (.82, .84),
          (.7, .9),
        ]) {
          canvas.drawCircle(Offset(w * x, w * y), w * .03, _relleno(color));
        }
      case 'protoctistas':
        // Una sola célula con núcleo, nadando en una gota de agua.
        final gota = Path()
          ..moveTo(w * .5, w * .1)
          ..quadraticBezierTo(w * .86, w * .52, w * .74, w * .74)
          ..arcToPoint(
            Offset(w * .26, w * .74),
            radius: Radius.circular(w * .26),
          )
          ..quadraticBezierTo(w * .14, w * .52, w * .5, w * .1)
          ..close();
        canvas.drawPath(gota, _relleno(const Color(0xFFBAE6FD)));
        canvas.drawPath(gota, linea);
        final celula = Rect.fromCenter(
          center: Offset(w * .5, w * .62),
          width: w * .36,
          height: w * .26,
        );
        canvas.drawOval(celula, _relleno(Colors.white));
        canvas.drawOval(celula, _trazo(w * .03, color));
        canvas.drawCircle(
          Offset(w * .46, w * .62),
          w * .06,
          _relleno(const Color(0xFF7C3AED)),
        );
      case 'bacterias':
        // Una célula en bastón, sin núcleo, con su flagelo.
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * .44, w * .5),
            width: w * .56,
            height: w * .26,
          ),
          Radius.circular(w * .13),
        );
        canvas.drawRRect(r, _relleno(const Color(0xFFDDD6FE)));
        canvas.drawRRect(r, linea);
        canvas.drawPath(
          Path()
            ..moveTo(w * .72, w * .5)
            ..quadraticBezierTo(w * .78, w * .4, w * .84, w * .5)
            ..quadraticBezierTo(w * .9, w * .6, w * .95, w * .5),
          _trazo(w * .035, color),
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * .26, w * .5)
            ..cubicTo(w * .34, w * .4, w * .42, w * .6, w * .5, w * .48)
            ..cubicTo(w * .56, w * .4, w * .6, w * .56, w * .64, w * .5),
          _trazo(w * .025, color),
        );
      default:
        // Un cristal: sin células.
        final p = Path()
          ..moveTo(w * .5, w * .14)
          ..lineTo(w * .78, w * .36)
          ..lineTo(w * .7, w * .8)
          ..lineTo(w * .3, w * .8)
          ..lineTo(w * .22, w * .36)
          ..close();
        canvas.drawPath(p, _relleno(const Color(0xFFE2E8F0)));
        canvas.drawPath(p, linea);
        canvas.drawLine(
          Offset(w * .5, w * .14),
          Offset(w * .5, w * .8),
          _trazo(w * .025, color),
        );
        canvas.drawLine(
          Offset(w * .22, w * .36),
          Offset(w * .78, w * .36),
          _trazo(w * .025, color),
        );
    }
  }

  @override
  bool shouldRepaint(_PintorEmblema old) => old.id != id;
}

/// Cómo se alimenta la muestra: fabrica su alimento con la luz, se come a
/// otros seres vivos o absorbe lo que tiene alrededor.
class PintorAlimentoVivo extends CustomPainter {
  const PintorAlimentoVivo(this.tipo);

  final String tipo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    switch (tipo) {
      case 'fabrica':
        final sol = Offset(w * .22, w * .26);
        canvas.drawCircle(sol, w * .13, _relleno(const Color(0xFFFACC15)));
        for (var i = 0; i < 3; i++) {
          final a = Offset(w * (.38 + i * .05), w * (.3 + i * .08));
          canvas.drawLine(
            a,
            a + Offset(w * .2, w * .14),
            _trazo(w * .04, const Color(0xFFEAB308)),
          );
        }
        final hoja = Path()
          ..moveTo(w * .5, w * .88)
          ..quadraticBezierTo(w * .52, w * .5, w * .9, w * .52)
          ..quadraticBezierTo(w * .86, w * .86, w * .5, w * .88)
          ..close();
        canvas.drawPath(hoja, _relleno(const Color(0xFF4ADE80)));
        canvas.drawPath(hoja, _trazo(w * .04, const Color(0xFF15803D)));
      case 'come':
        final boca = Rect.fromCircle(
          center: Offset(w * .4, w * .5),
          radius: w * .3,
        );
        canvas.drawArc(
          boca,
          .6,
          2 * math.pi - 1.2,
          true,
          _relleno(const Color(0xFFFCA5A5)),
        );
        canvas.drawArc(
          boca,
          .6,
          2 * math.pi - 1.2,
          true,
          _trazo(w * .04, const Color(0xFFDC2626)),
        );
        for (final x in const [.72, .86]) {
          canvas.drawCircle(
            Offset(w * x, w * .5),
            w * .06,
            _relleno(const Color(0xFF84CC16)),
          );
        }
      case 'absorbe':
        final hilo = _trazo(w * .12, const Color(0xFFD6B98C));
        canvas.drawLine(Offset(w * .1, w * .62), Offset(w * .9, w * .62), hilo);
        final flecha = _trazo(w * .035, const Color(0xFF92400E));
        for (final x in const [.25, .5, .75]) {
          canvas.drawCircle(
            Offset(w * x, w * .2),
            w * .05,
            _relleno(const Color(0xFFFDE68A)),
          );
          canvas.drawLine(
            Offset(w * x, w * .3),
            Offset(w * x, w * .48),
            flecha,
          );
          canvas.drawLine(
            Offset(w * x, w * .48),
            Offset(w * (x - .05), w * .42),
            flecha,
          );
          canvas.drawLine(
            Offset(w * x, w * .48),
            Offset(w * (x + .05), w * .42),
            flecha,
          );
        }
      default:
        canvas.drawLine(
          Offset(w * .2, w * .2),
          Offset(w * .8, w * .8),
          _trazo(w * .06, const Color(0xFF94A3B8)),
        );
        canvas.drawLine(
          Offset(w * .8, w * .2),
          Offset(w * .2, w * .8),
          _trazo(w * .06, const Color(0xFF94A3B8)),
        );
    }
  }

  @override
  bool shouldRepaint(PintorAlimentoVivo old) => old.tipo != tipo;
}
