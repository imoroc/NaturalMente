import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'lupa_plantas.dart';

/// Primer plano que se ve con la lupa en los laboratorios de «Picos, dientes
/// y huellas» (`dieta`), «Grupos de animales» (`grupos`) y «Polen y semillas
/// viajeras» (`polinizacion`): la dentadura, el pico, la pata, la huella en el
/// barro, el esqueleto o la piel de cada animal, y la flor, la semilla o la
/// planta por dentro. Son dibujos provisionales hechos con código.
class LupaLaboratorio extends StatelessWidget {
  const LupaLaboratorio({
    required this.actividadId,
    required this.nivel,
    required this.retoId,
    required this.modo,
    required this.color,
    super.key,
  });

  final String actividadId;
  final String nivel;
  final String retoId;

  /// Herramienta elegida (0, 1 o 2).
  final int modo;

  /// Color de la herramienta, para el aro de la lupa.
  final Color color;

  /// Los juegos que tienen lupa.
  static bool tiene(String actividadId, String nivel) =>
      actividadId == 'dieta' ||
      actividadId == 'polinizacion' ||
      (actividadId == 'grupos' && nivel != 'dificil');

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PintorLupa(actividadId, nivel, retoId, modo, color),
    child: const SizedBox.expand(),
  );
}

Paint _r(Color c) => Paint()..color = c;

Paint _t(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _PintorLupa extends CustomPainter {
  const _PintorLupa(
    this.actividadId,
    this.nivel,
    this.retoId,
    this.modo,
    this.color,
  );

  final String actividadId;
  final String nivel;
  final String retoId;
  final int modo;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height) * .92;
    final centro = size.center(Offset.zero);
    final circulo = Rect.fromCircle(center: centro, radius: lado / 2);
    // Mango de la lupa.
    canvas.drawLine(
      centro + Offset(lado * .33, lado * .33),
      centro + Offset(lado * .5, lado * .5),
      _t(const Color(0xFF5D4037), lado * .07),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(circulo));
    canvas.translate(circulo.left, circulo.top);
    final l = _L(canvas, lado);
    _dibujar(l);
    canvas.restore();
    // Brillo del cristal y aro.
    canvas.drawArc(
      circulo.deflate(lado * .08),
      math.pi * 1.1,
      .7,
      false,
      _t(const Color(0x66FFFFFF), lado * .03),
    );
    canvas.drawOval(circulo, _t(color, lado * .045));
  }

  void _dibujar(_L l) {
    if (actividadId == 'polinizacion') {
      switch (nivel) {
        case 'facil':
          l.flor(parteFlor(retoId), modo);
        case 'medio':
          l.viaje(retoId, modo);
        default:
          l.planta(retoId, modo);
      }
      return;
    }
    if (actividadId == 'grupos') {
      switch (modo) {
        case 0:
          l.rayosX(_esqueleto(retoId));
        case 1:
          l.piel(_piel(retoId));
        default:
          l.contar(_cuenta(retoId));
      }
      return;
    }
    if (nivel == 'dificil') {
      switch (modo) {
        case 0:
          l.barro(retoId);
        case 1:
          l.pata(retoId);
        default:
          l.terreno(retoId);
      }
      return;
    }
    if (nivel == 'medio') {
      switch (modo) {
        case 0:
          l.picoDetalle(retoId);
        case 1:
          l.pataAve(retoId);
        default:
          l.menu(_menuMedio(retoId));
      }
      return;
    }
    final dieta = _dietaFacil(retoId);
    switch (modo) {
      case 0:
        l.fondo(const Color(0xFF0E2A47));
        l.mandibula(dieta, rayos: true);
      case 1:
        l.menu(dieta);
      default:
        l.fondo(const Color(0xFFFFF8E7));
        l.mandibula(dieta, rayos: false);
        l.masticar(dieta);
    }
  }

  static String _dietaFacil(String id) => switch (id) {
    'lobo-iberico' || 'lince-cazador' => 'carnivoro',
    'jabali-bosque' || 'oso-pardo' => 'omnivoro',
    _ => 'herbivoro',
  };

  static String _menuMedio(String id) => switch (id) {
    'aguila-real' || 'buho-nocturno' => 'cazador',
    'garza-charca' => 'pescador',
    'pato-cuchara' => 'filtrador',
    _ => 'roedor',
  };

  static String _esqueleto(String id) => switch (id) {
    'caballo-prado' => 'cuadrupedo',
    'gorrion-rama' || 'ciguena-nido' => 'ave',
    'murcielago-cueva' => 'murcielago',
    'triton-charca' || 'lagartija-sol' || 'salamandra-musgo' => 'lagarto',
    'atun-oceano' => 'pez',
    'caballito-mar' => 'caballito',
    'escarabajo-corteza' => 'insecto',
    'cangrejo-rio' => 'cangrejo',
    _ => 'blando',
  };

  static String _piel(String id) => switch (id) {
    'caballo-prado' || 'murcielago-cueva' => 'pelo',
    'gorrion-rama' || 'ciguena-nido' => 'plumas',
    'lagartija-sol' => 'escamas',
    'triton-charca' || 'salamandra-musgo' => 'humeda',
    'atun-oceano' => 'escamas-pez',
    'caballito-mar' => 'placas',
    'escarabajo-corteza' => 'coraza',
    'cangrejo-rio' => 'caparazon',
    _ => 'blanda',
  };

  /// Patas, alas, aletas y brazos que se cuentan.
  static List<(String, int)> _cuenta(String id) => switch (id) {
    'caballo-prado' => const [('pata', 4)],
    'escarabajo-corteza' => const [('pata', 6), ('ala', 2)],
    'gorrion-rama' || 'ciguena-nido' => const [('pata', 2), ('ala', 2)],
    'murcielago-cueva' => const [('pata', 2), ('ala-piel', 2)],
    'pulpo-roca' => const [('brazo', 8)],
    'cangrejo-rio' => const [('pata', 8), ('pinza', 2)],
    'atun-oceano' || 'caballito-mar' => const [('aleta', 0)],
    _ => const [('pata', 4)],
  };

  @override
  bool shouldRepaint(_PintorLupa old) =>
      old.retoId != retoId ||
      old.modo != modo ||
      old.nivel != nivel ||
      old.actividadId != actividadId ||
      old.color != color;
}

class _L {
  _L(this.c, this.s);

  final Canvas c;
  final double s;

  Offset o(double x, double y) => Offset(s * x, s * y);
  Rect r(double l, double t, double rr, double b) =>
      Rect.fromLTRB(s * l, s * t, s * rr, s * b);

  void fondo(Color color) => c.drawRect(r(0, 0, 1, 1), _r(color));

  void degradado(Color a, Color b) => c.drawRect(
    r(0, 0, 1, 1),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [a, b],
      ).createShader(r(0, 0, 1, 1)),
  );

  void ovalo(double x, double y, double ancho, double alto, Color color) =>
      c.drawOval(
        Rect.fromCenter(center: o(x, y), width: s * ancho, height: s * alto),
        _r(color),
      );

  void flecha(Offset a, Offset b, Color color, {bool doble = false}) {
    final p = _t(color, s * .03);
    c.drawLine(a, b, p);
    void punta(Offset desde, Offset hasta) {
      final d = hasta - desde;
      final u = d / d.distance;
      final n = Offset(-u.dy, u.dx);
      c.drawPath(
        Path()
          ..moveTo(hasta.dx, hasta.dy)
          ..lineTo(
            hasta.dx - u.dx * s * .06 + n.dx * s * .04,
            hasta.dy - u.dy * s * .06 + n.dy * s * .04,
          )
          ..lineTo(
            hasta.dx - u.dx * s * .06 - n.dx * s * .04,
            hasta.dy - u.dy * s * .06 - n.dy * s * .04,
          )
          ..close(),
        _r(color),
      );
    }

    punta(a, b);
    if (doble) punta(b, a);
  }

  // ------------------------------------------------------------- Dientes

  /// Mandíbula de perfil, con el hocico a la derecha.
  void mandibula(String dieta, {required bool rayos}) {
    final hueso = rayos ? const Color(0xFFCFE8FF) : const Color(0xFFF3D9B1);
    final diente = rayos ? Colors.white : const Color(0xFFFFFDF5);
    final borde = rayos ? const Color(0xFF7FB8E6) : const Color(0xFF8D6E63);
    final largo = dieta == 'herbivoro'
        ? .78
        : (dieta == 'carnivoro' ? .58 : .68);
    final x0 = .14;
    final x1 = x0 + largo;
    // Hueso de arriba y de abajo.
    for (final arriba in [true, false]) {
      final y = arriba ? .36 : .64;
      final grosor = arriba ? .16 : .13;
      final hueso0 = RRect.fromRectAndRadius(
        r(x0, arriba ? y - grosor : y, x1, arriba ? y : y + grosor),
        Radius.circular(s * .07),
      );
      c.drawRRect(hueso0, _r(hueso));
      c.drawRRect(hueso0, _t(borde, s * .012));
    }
    if (rayos) {
      // Brillo de radiografía.
      c.drawRect(r(0, 0, 1, 1), _r(const Color(0x110FB5FF)));
    }
    void muela(double x, bool arriba, double ancho) {
      final alto = .1;
      final rect = arriba
          ? r(x, .36, x + ancho, .36 + alto)
          : r(x, .64 - alto, x + ancho, .64);
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .015)),
        _r(diente),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .015)),
        _t(borde, s * .008),
      );
      if (dieta == 'herbivoro') {
        // Crestas planas para moler.
        final y = arriba ? rect.bottom - s * .02 : rect.top + s * .02;
        c.drawLine(
          Offset(rect.left + s * .01, y),
          Offset(rect.right - s * .01, y),
          _t(borde, s * .008),
        );
      } else {
        // Bultos redondeados para triturar.
        for (var i = 0; i < 2; i++) {
          final cx = rect.left + rect.width * (.3 + i * .4);
          c.drawCircle(
            Offset(cx, arriba ? rect.bottom : rect.top),
            s * .018,
            _r(diente),
          );
        }
      }
    }

    void punta(double x, bool arriba, double alto, double ancho) {
      final base = arriba ? .36 : .64;
      final pico = arriba ? base + alto : base - alto;
      c.drawPath(
        Path()
          ..moveTo(s * x, s * base)
          ..quadraticBezierTo(
            s * (x + ancho * .1),
            s * (base + pico) / 2,
            s * (x + ancho * .5),
            s * pico,
          )
          ..lineTo(s * (x + ancho), s * base)
          ..close(),
        _r(diente),
      );
      c.drawPath(
        Path()
          ..moveTo(s * x, s * base)
          ..lineTo(s * (x + ancho * .5), s * pico)
          ..lineTo(s * (x + ancho), s * base),
        _t(borde, s * .008),
      );
    }

    switch (dieta) {
      case 'herbivoro':
        // Muelas anchas atrás, un hueco y los incisivos delante.
        for (var i = 0; i < 5; i++) {
          muela(x0 + .04 + i * .085, true, .075);
          muela(x0 + .04 + i * .085, false, .075);
        }
        for (var i = 0; i < 3; i++) {
          final x = x1 - .1 + i * .025;
          c.drawRRect(
            RRect.fromRectAndRadius(
              r(x, .52, x + .022, .64),
              Radius.circular(s * .01),
            ),
            _r(diente),
          );
        }
      case 'carnivoro':
        // Colmillos largos y muelas cortantes en zigzag.
        for (var i = 0; i < 4; i++) {
          punta(x0 + .04 + i * .07, true, .08, .065);
          punta(x0 + .04 + i * .07, false, .08, .065);
        }
        punta(x1 - .14, true, .2, .08);
        punta(x1 - .22, false, .18, .07);
      default:
        // Muelas con bultos y colmillos curvos.
        for (var i = 0; i < 4; i++) {
          muela(x0 + .04 + i * .08, true, .07);
          muela(x0 + .04 + i * .08, false, .07);
        }
        punta(x1 - .14, true, .13, .07);
        c.drawPath(
          Path()
            ..moveTo(s * (x1 - .2), s * .64)
            ..quadraticBezierTo(s * (x1 - .12), s * .5, s * (x1 - .02), s * .44)
            ..lineTo(s * (x1 - .12), s * .64)
            ..close(),
          _r(diente),
        );
    }
  }

  void masticar(String dieta) {
    const color = Color(0xFFE65100);
    if (dieta != 'carnivoro') {
      // De lado a lado: muelen como una piedra de molino.
      flecha(o(.22, .84), o(.62, .84), color, doble: true);
    }
    if (dieta != 'herbivoro') {
      // Arriba y abajo: cortan como unas tijeras.
      flecha(o(.84, .3), o(.84, .7), color, doble: true);
    }
  }

  // ---------------------------------------------------------------- Menús

  void menu(String que) {
    fondo(const Color(0xFFFFF8E7));
    ovalo(.5, .58, .86, .46, const Color(0xFFE0E0E0));
    ovalo(.5, .56, .82, .42, Colors.white);
    ovalo(.5, .56, .58, .26, const Color(0xFFF5F5F5));
    switch (que) {
      case 'herbivoro':
        hierba(o(.34, .62), .2);
        hoja(o(.58, .52), .18, -.4);
        bellota(o(.68, .64), .09);
        hoja(o(.46, .66), .14, .6);
      case 'carnivoro':
        carne(o(.46, .58), .2);
        raton(o(.68, .52), .14);
      case 'omnivoro':
        bayas(o(.32, .52));
        bellota(o(.5, .66), .08);
        pez(o(.66, .56), .22, const Color(0xFF90A4AE));
        seta(o(.38, .68), .08);
      case 'cazador':
        raton(o(.36, .58), .2);
        conejoSilueta(o(.64, .56), .2);
      case 'pescador':
        pez(o(.36, .54), .26, const Color(0xFF90A4AE));
        rana(o(.66, .6), .14);
      case 'filtrador':
        // Bichitos y semillas diminutos del agua.
        ovalo(.5, .58, .5, .2, const Color(0xFFB3E5FC));
        final rnd = math.Random(5);
        for (var i = 0; i < 12; i++) {
          final p = o(.3 + rnd.nextDouble() * .4, .52 + rnd.nextDouble() * .12);
          c.drawCircle(
            p,
            s * .015,
            _r(i.isEven ? const Color(0xFF66BB6A) : const Color(0xFFE57373)),
          );
        }
      default:
        nuez(o(.34, .58), .1);
        pina(o(.56, .54), .14);
        corteza(o(.7, .64));
    }
  }

  void hierba(Offset base, double alto) {
    final p = _t(const Color(0xFF43A047), s * .025);
    for (var i = -2; i <= 2; i++) {
      c.drawLine(
        base,
        base + Offset(s * i * .035, -s * alto * (1 - i.abs() * .15)),
        p,
      );
    }
  }

  void hoja(Offset centro, double largo, double giro) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    c.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * largo,
        height: s * largo * .5,
      ),
      _r(const Color(0xFF66BB6A)),
    );
    c.drawLine(
      Offset(-s * largo * .5, 0),
      Offset(s * largo * .5, 0),
      _t(const Color(0xFF2E7D32), s * .01),
    );
    c.restore();
  }

  void bellota(Offset centro, double t) {
    c.drawOval(
      Rect.fromCenter(
        center: centro + Offset(0, s * t * .2),
        width: s * t * .8,
        height: s * t * 1.1,
      ),
      _r(const Color(0xFFA1887F)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: centro - Offset(0, s * t * .25),
        width: s * t,
        height: s * t * .5,
      ),
      _r(const Color(0xFF6D4C41)),
    );
  }

  void carne(Offset centro, double t) {
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t * 1.2, height: s * t * .8),
      _r(const Color(0xFFD84343)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: centro - Offset(s * t * .15, s * t * .1),
        width: s * t * .5,
        height: s * t * .25,
      ),
      _r(const Color(0xFFFFCDD2)),
    );
    c.drawLine(
      centro + Offset(s * t * .4, 0),
      centro + Offset(s * t * .9, -s * t * .3),
      _t(const Color(0xFFFFF8E1), s * t * .16),
    );
  }

  void raton(Offset centro, double t) {
    const gris = Color(0xFF9E9E9E);
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t * 1.3, height: s * t * .8),
      _r(gris),
    );
    c.drawCircle(
      centro + Offset(s * t * .55, -s * t * .15),
      s * t * .3,
      _r(gris),
    );
    c.drawCircle(
      centro + Offset(s * t * .5, -s * t * .45),
      s * t * .18,
      _r(const Color(0xFFBDBDBD)),
    );
    c.drawCircle(
      centro + Offset(s * t * .7, -s * t * .2),
      s * t * .05,
      _r(Colors.black),
    );
    c.drawPath(
      Path()
        ..moveTo(centro.dx - s * t * .6, centro.dy)
        ..quadraticBezierTo(
          centro.dx - s * t * 1.1,
          centro.dy - s * t * .5,
          centro.dx - s * t * .9,
          centro.dy + s * t * .4,
        ),
      _t(const Color(0xFFF48FB1), s * .012),
    );
  }

  void conejoSilueta(Offset centro, double t) {
    const pelo = Color(0xFFA1887F);
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t * 1.2, height: s * t * .8),
      _r(pelo),
    );
    c.drawCircle(
      centro + Offset(s * t * .45, -s * t * .35),
      s * t * .28,
      _r(pelo),
    );
    for (final dx in const [.35, .55]) {
      c.drawOval(
        Rect.fromCenter(
          center: centro + Offset(s * t * dx, -s * t * .85),
          width: s * t * .16,
          height: s * t * .6,
        ),
        _r(pelo),
      );
    }
    c.drawCircle(
      centro + Offset(-s * t * .6, -s * t * .05),
      s * t * .14,
      _r(Colors.white),
    );
  }

  void bayas(Offset centro) {
    for (final (dx, dy) in const [
      (0.0, 0.0),
      (.05, .03),
      (-.04, .04),
      (.01, .07),
      (.07, -.02),
    ]) {
      c.drawCircle(centro + o(dx, dy), s * .03, _r(const Color(0xFF3949AB)));
    }
    c.drawCircle(centro + o(.1, .06), s * .03, _r(const Color(0xFFE53935)));
  }

  void seta(Offset centro, double t) {
    c.drawRect(
      Rect.fromCenter(
        center: centro + Offset(0, s * t * .3),
        width: s * t * .35,
        height: s * t * .6,
      ),
      _r(const Color(0xFFFFF3E0)),
    );
    c.drawArc(
      Rect.fromCenter(center: centro, width: s * t * 1.2, height: s * t),
      math.pi,
      math.pi,
      true,
      _r(const Color(0xFFA1887F)),
    );
  }

  void pez(Offset centro, double t, Color color) {
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t, height: s * t * .42),
      _r(color),
    );
    c.drawPath(
      Path()
        ..moveTo(centro.dx - s * t * .4, centro.dy)
        ..lineTo(centro.dx - s * t * .65, centro.dy - s * t * .2)
        ..lineTo(centro.dx - s * t * .65, centro.dy + s * t * .2)
        ..close(),
      _r(color),
    );
    c.drawCircle(
      centro + Offset(s * t * .3, -s * t * .04),
      s * t * .05,
      _r(Colors.black),
    );
  }

  void rana(Offset centro, double t) {
    const verde = Color(0xFF7CB342);
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t * 1.3, height: s * t),
      _r(verde),
    );
    for (final dx in const [-.3, .3]) {
      c.drawCircle(
        centro + Offset(s * t * dx, -s * t * .45),
        s * t * .2,
        _r(verde),
      );
      c.drawCircle(
        centro + Offset(s * t * dx, -s * t * .47),
        s * t * .09,
        _r(Colors.black),
      );
    }
  }

  void nuez(Offset centro, double t) {
    c.drawCircle(centro, s * t * .5, _r(const Color(0xFFBCAAA4)));
    c.drawLine(
      centro - Offset(0, s * t * .5),
      centro + Offset(0, s * t * .5),
      _t(const Color(0xFF8D6E63), s * .012),
    );
  }

  void pina(Offset centro, double t) {
    c.drawOval(
      Rect.fromCenter(center: centro, width: s * t * .7, height: s * t),
      _r(const Color(0xFF8D6E63)),
    );
    final p = _t(const Color(0xFF5D4037), s * .01);
    for (var i = -2; i <= 2; i++) {
      c.drawLine(
        centro + Offset(-s * t * .3, s * t * i * .15),
        centro + Offset(s * t * .3, s * t * (i * .15 + .1)),
        p,
      );
    }
  }

  void corteza(Offset centro) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: centro, width: s * .16, height: s * .08),
        Radius.circular(s * .02),
      ),
      _r(const Color(0xFF795548)),
    );
    c.drawLine(
      centro - Offset(s * .06, 0),
      centro + Offset(s * .06, 0),
      _t(const Color(0xFF4E342E), s * .01),
    );
  }

  // ------------------------------------------------------- Picos (Medio)

  void picoDetalle(String id) {
    degradado(const Color(0xFFE3F2FD), const Color(0xFFFFFFFF));
    switch (id) {
      case 'aguila-real' || 'buho-nocturno':
        // Cabeza con pico corto y ganchudo.
        final plumas = id == 'aguila-real'
            ? const Color(0xFF8D6E63)
            : const Color(0xFFBCAAA4);
        c.drawCircle(o(.4, .5), s * .26, _r(plumas));
        c.drawCircle(
          o(.42, .42),
          s * .06,
          _r(
            id == 'aguila-real'
                ? const Color(0xFFFFB300)
                : const Color(0xFFFF8F00),
          ),
        );
        c.drawCircle(o(.43, .42), s * .03, _r(Colors.black));
        c.drawPath(
          Path()
            ..moveTo(s * .6, s * .4)
            ..quadraticBezierTo(s * .86, s * .4, s * .82, s * .66)
            ..lineTo(s * .76, s * .58)
            ..quadraticBezierTo(s * .72, s * .56, s * .6, s * .58)
            ..close(),
          _r(const Color(0xFFFFC107)),
        );
        c.drawLine(
          o(.6, .5),
          o(.76, .52),
          _t(const Color(0xFF8D6E00), s * .012),
        );
      case 'garza-charca':
        // Pico largo y recto como una lanza.
        c.drawCircle(o(.28, .5), s * .18, _r(const Color(0xFFCFD8DC)));
        c.drawLine(
          o(.18, .44),
          o(.36, .42),
          _t(const Color(0xFF263238), s * .03),
        );
        c.drawCircle(o(.3, .47), s * .025, _r(Colors.black));
        c.drawPath(
          Path()
            ..moveTo(s * .42, s * .45)
            ..lineTo(s * .96, s * .53)
            ..lineTo(s * .42, s * .56)
            ..close(),
          _r(const Color(0xFFFFB300)),
        );
        pez(o(.8, .76), .2, const Color(0xFF90A4AE));
      case 'pato-cuchara':
        // Pico ancho como una cuchara, con un peine en el borde.
        c.drawCircle(o(.26, .5), s * .2, _r(const Color(0xFF2E7D32)));
        c.drawCircle(o(.28, .46), s * .03, _r(const Color(0xFFFFEB3B)));
        final pico = Path()
          ..moveTo(s * .42, s * .42)
          ..quadraticBezierTo(s * .7, s * .36, s * .9, s * .4)
          ..quadraticBezierTo(s * .98, s * .52, s * .9, s * .64)
          ..quadraticBezierTo(s * .7, s * .66, s * .42, s * .58)
          ..close();
        c.drawPath(pico, _r(const Color(0xFF37474F)));
        final peine = _t(const Color(0xFFECEFF1), s * .008);
        for (var x = .5; x < .9; x += .03) {
          c.drawLine(o(x, .55), o(x, .6), peine);
        }
        for (var i = 0; i < 6; i++) {
          c.drawCircle(
            o(.92 + (i % 2) * .03, .72 + i * .025),
            s * .012,
            _r(const Color(0xFF66BB6A)),
          );
        }
      default:
        // Roedor: dos dientes delanteros largos y naranjas, como cinceles.
        final pelo = id == 'castor-ribera'
            ? const Color(0xFF6D4C41)
            : const Color(0xFFD84315);
        c.drawOval(r(.12, .22, .78, .74), _r(pelo));
        c.drawCircle(o(.56, .36), s * .04, _r(Colors.black));
        c.drawOval(
          r(.66, .4, .88, .56),
          _r(Color.lerp(pelo, Colors.white, .3)!),
        );
        c.drawCircle(o(.86, .46), s * .03, _r(const Color(0xFF3E2723)));
        for (final x in const [.7, .76]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              r(x, .55, x + .055, .76),
              Radius.circular(s * .01),
            ),
            _r(const Color(0xFFFF9800)),
          );
        }
        nuez(o(.84, .84), .14);
    }
  }

  void pataAve(String id) {
    switch (id) {
      case 'aguila-real' || 'buho-nocturno':
        degradado(const Color(0xFFE3F2FD), const Color(0xFFFFF8E1));
        // Garras curvas agarrando una rama.
        c.drawLine(o(0, .66), o(1, .62), _t(const Color(0xFF795548), s * .09));
        c.drawRect(
          r(.42, .1, .58, .5),
          _r(
            id == 'aguila-real'
                ? const Color(0xFF8D6E63)
                : const Color(0xFFBCAAA4),
          ),
        );
        for (final (dx, giro) in const [
          (-.16, 1.0),
          (-.05, .4),
          (.06, -.2),
          (.16, -.8),
        ]) {
          final base = o(.5 + dx * .6, .52);
          c.drawPath(
            Path()
              ..moveTo(base.dx, base.dy)
              ..quadraticBezierTo(
                base.dx + s * dx * .9,
                base.dy + s * .1,
                base.dx + s * dx * .8 + s * .03 * giro,
                base.dy + s * .2,
              ),
            _t(const Color(0xFFFFC107), s * .05),
          );
          c.drawCircle(
            o(.5 + dx * 1.1, .72),
            s * .02,
            _r(const Color(0xFF212121)),
          );
        }
      case 'garza-charca':
        degradado(const Color(0xFFE1F5FE), const Color(0xFF81D4FA));
        // Patas largas y finas dentro del agua.
        for (final x in const [.4, .56]) {
          c.drawLine(
            o(x, 0),
            o(x + .02, .78),
            _t(const Color(0xFF8D6E63), s * .03),
          );
          c.drawLine(
            o(x + .02, .78),
            o(x - .08, .86),
            _t(const Color(0xFF8D6E63), s * .02),
          );
          c.drawLine(
            o(x + .02, .78),
            o(x + .14, .86),
            _t(const Color(0xFF8D6E63), s * .02),
          );
        }
        c.drawRect(r(0, .62, 1, 1), _r(const Color(0x664FC3F7)));
        pez(o(.76, .8), .16, const Color(0xFF90A4AE));
      case 'pato-cuchara':
        degradado(const Color(0xFFE1F5FE), const Color(0xFF4FC3F7));
        // Pata palmeada naranja.
        c.drawLine(o(.5, 0), o(.5, .4), _t(const Color(0xFFFF9800), s * .06));
        c.drawPath(
          Path()
            ..moveTo(s * .5, s * .4)
            ..lineTo(s * .2, s * .78)
            ..quadraticBezierTo(s * .35, s * .72, s * .42, s * .84)
            ..quadraticBezierTo(s * .5, s * .76, s * .58, s * .84)
            ..quadraticBezierTo(s * .65, s * .72, s * .8, s * .78)
            ..close(),
          _r(const Color(0xFFFF9800)),
        );
      default:
        degradado(const Color(0xFFFFF8E1), const Color(0xFFFFECB3));
        // Manos con dedos que sujetan la comida.
        final pelo = id == 'castor-ribera'
            ? const Color(0xFF6D4C41)
            : const Color(0xFFD84315);
        for (final x in const [.32, .68]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, .44), width: s * .2, height: s * .34),
            _r(pelo),
          );
          for (var i = 0; i < 4; i++) {
            c.drawLine(
              o(x - .06 + i * .04, .58),
              o(x - .06 + i * .04 + (x < .5 ? .03 : -.03), .66),
              _t(const Color(0xFF3E2723), s * .02),
            );
          }
        }
        if (id == 'castor-ribera') {
          c.drawRRect(
            RRect.fromRectAndRadius(
              r(.3, .66, .7, .74),
              Radius.circular(s * .03),
            ),
            _r(const Color(0xFFA1887F)),
          );
        } else {
          pina(o(.5, .7), .22);
        }
    }
  }

  // ---------------------------------------------------- Huellas (Difícil)

  void barro(String id) {
    degradado(const Color(0xFF8D6E4A), const Color(0xFF6D5235));
    final rnd = math.Random(2);
    for (var i = 0; i < 18; i++) {
      c.drawCircle(
        o(rnd.nextDouble(), rnd.nextDouble()),
        s * .01,
        _r(const Color(0x33FFFFFF)),
      );
    }
    const hueco = Color(0xFF4A3622);
    switch (id) {
      case 'cabra-montes':
        // Pezuña partida en dos.
        for (final dx in const [-.1, .1]) {
          c.drawPath(
            Path()
              ..moveTo(s * (.5 + dx * .2), s * .24)
              ..quadraticBezierTo(
                s * (.5 + dx * 2.4),
                s * .3,
                s * (.5 + dx * 1.6),
                s * .76,
              )
              ..lineTo(s * (.5 + dx * .3), s * .76)
              ..close(),
            _r(hueco),
          );
        }
      case 'caballo-galope':
        // Casco: una sola herradura redonda.
        c.drawArc(
          r(.22, .2, .78, .82),
          math.pi * .75,
          math.pi * 1.5,
          false,
          _t(hueco, s * .1),
        );
        ovalo(.5, .58, .2, .26, const Color(0xFF5A4330));
      case 'nutria-huella':
        // Cinco dedos unidos por una membrana.
        c.drawPath(
          Path()
            ..moveTo(s * .2, s * .44)
            ..quadraticBezierTo(s * .5, s * .16, s * .8, s * .44)
            ..lineTo(s * .7, s * .6)
            ..lineTo(s * .3, s * .6)
            ..close(),
          _r(const Color(0xFF5A4330)),
        );
        for (var i = 0; i < 5; i++) {
          final a = math.pi * (1.1 + i * .2);
          c.drawCircle(
            o(.5 + math.cos(a) * .3, .52 + math.sin(a) * .26),
            s * .055,
            _r(hueco),
          );
        }
        ovalo(.5, .7, .3, .22, hueco);
      default:
        // Almohadilla y cuatro dedos; el lobo deja también las uñas.
        ovalo(.5, .66, .32, .26, hueco);
        for (final (x, y) in const [
          (.26, .44),
          (.4, .32),
          (.6, .32),
          (.74, .44),
        ]) {
          ovalo(x, y, .13, .15, hueco);
          if (id == 'lobo-huella') {
            c.drawLine(
              o(x, y - .1),
              o(x + (x - .5) * .1, y - .16),
              _t(hueco, s * .03),
            );
          }
        }
    }
  }

  void pata(String id) {
    degradado(const Color(0xFFFFF8E1), const Color(0xFFFFECB3));
    switch (id) {
      case 'cabra-montes' || 'caballo-galope':
        final pelo = id == 'cabra-montes'
            ? const Color(0xFFA1887F)
            : const Color(0xFF6D4C41);
        c.drawRect(r(.38, 0, .62, .5), _r(pelo));
        if (id == 'cabra-montes') {
          for (final dx in const [-.1, .1]) {
            c.drawPath(
              Path()
                ..moveTo(s * (.5 + dx * .1), s * .5)
                ..lineTo(s * (.5 + dx * 1.4), s * .5)
                ..lineTo(s * (.5 + dx * 1.8), s * .82)
                ..lineTo(s * (.5 + dx * .2), s * .82)
                ..close(),
              _r(const Color(0xFF424242)),
            );
          }
        } else {
          c.drawPath(
            Path()
              ..moveTo(s * .36, s * .5)
              ..lineTo(s * .64, s * .5)
              ..lineTo(s * .72, s * .82)
              ..lineTo(s * .28, s * .82)
              ..close(),
            _r(const Color(0xFF424242)),
          );
        }
      case 'nutria-huella':
        const pelo = Color(0xFF6D4C41);
        c.drawOval(r(.3, .4, .7, .78), _r(pelo));
        for (var i = 0; i < 5; i++) {
          final x = .22 + i * .14;
          c.drawLine(o(.5, .5), o(x, .18), _t(pelo, s * .06));
        }
        c.drawPath(
          Path()
            ..moveTo(s * .22, s * .22)
            ..quadraticBezierTo(s * .5, s * .38, s * .78, s * .22)
            ..lineTo(s * .62, s * .5)
            ..lineTo(s * .38, s * .5)
            ..close(),
          _r(const Color(0xAA8D6E63)),
        );
      default:
        final pelo = id == 'lince-huella'
            ? const Color(0xFFD7A65A)
            : const Color(0xFF9E9E9E);
        c.drawOval(r(.2, .16, .8, .86), _r(pelo));
        ovalo(.5, .64, .28, .2, const Color(0xFF3E2723));
        for (final (x, y) in const [
          (.3, .44),
          (.42, .34),
          (.58, .34),
          (.7, .44),
        ]) {
          ovalo(x, y, .1, .12, const Color(0xFF3E2723));
          if (id == 'lobo-huella') {
            c.drawLine(
              o(x, y - .07),
              o(x, y - .16),
              _t(const Color(0xFF212121), s * .025),
            );
          }
        }
    }
  }

  void terreno(String id) {
    switch (id) {
      case 'cabra-montes':
        degradado(const Color(0xFFB3E5FC), const Color(0xFFE1F5FE));
        c.drawPath(
          Path()
            ..moveTo(0, s)
            ..lineTo(0, s * .7)
            ..lineTo(s * .2, s * .64)
            ..lineTo(s * .3, s * .46)
            ..lineTo(s * .5, s * .42)
            ..lineTo(s * .6, s * .24)
            ..lineTo(s * .82, s * .2)
            ..lineTo(s, s * .1)
            ..lineTo(s, s)
            ..close(),
          _r(const Color(0xFF9E9E9E)),
        );
        for (final (x, y) in const [
          (.18, .64),
          (.38, .44),
          (.62, .24),
          (.86, .18),
        ]) {
          ovalo(x, y, .05, .03, const Color(0xFF424242));
        }
      case 'caballo-galope':
        degradado(const Color(0xFFB3E5FC), const Color(0xFF9CCC65));
        c.drawRect(r(0, .5, 1, 1), _r(const Color(0xFF8BC34A)));
        for (var i = 0; i < 5; i++) {
          final x = .1 + i * .18;
          c.drawArc(
            r(x, .66 + (i % 2) * .08, x + .07, .74 + (i % 2) * .08),
            math.pi * .75,
            math.pi * 1.5,
            false,
            _t(const Color(0xFF5D4037), s * .015),
          );
        }
        final viento = _t(Colors.white, s * .015);
        c.drawLine(o(.1, .3), o(.4, .3), viento);
        c.drawLine(o(.2, .38), o(.5, .38), viento);
      case 'nutria-huella':
        degradado(const Color(0xFFDCEDC8), const Color(0xFFC5E1A5));
        c.drawPath(
          Path()
            ..moveTo(s * .55, 0)
            ..quadraticBezierTo(s * .45, s * .5, s * .7, s)
            ..lineTo(s, s)
            ..lineTo(s, 0)
            ..close(),
          _r(const Color(0xFF4FC3F7)),
        );
        for (var i = 0; i < 4; i++) {
          ovalo(.18 + i * .1, .8 - i * .14, .06, .05, const Color(0xFF6D4C41));
        }
      default:
        final nieve = id == 'lobo-huella';
        degradado(
          nieve ? const Color(0xFFECEFF1) : const Color(0xFFFFF3E0),
          nieve ? Colors.white : const Color(0xFFE6C88E),
        );
        for (final x in const [.12, .86]) {
          c.drawPath(
            Path()
              ..moveTo(s * (x - .1), s * .5)
              ..lineTo(s * x, s * .12)
              ..lineTo(s * (x + .1), s * .5)
              ..close(),
            _r(nieve ? const Color(0xFF2E7D32) : const Color(0xFF7C8F3A)),
          );
        }
        // Un rastro en línea recta: pisa donde pisó.
        for (var i = 0; i < 5; i++) {
          final y = .9 - i * .15;
          ovalo(
            .48 + (i.isEven ? -.03 : .03),
            y,
            .06,
            .05,
            const Color(0xFF6D4C41),
          );
        }
    }
  }

  // ------------------------------------------------------------ Grupos

  void rayosX(String tipo) {
    fondo(const Color(0xFF0B1E33));
    final hueso = _t(const Color(0xFFE3F2FD), s * .028);
    final fino = _t(const Color(0xFFBBDEFB), s * .016);
    final silueta = _t(const Color(0x664FC3F7), s * .012);
    void columna(List<Offset> puntos) {
      final p = Path()..moveTo(puntos.first.dx, puntos.first.dy);
      for (final q in puntos.skip(1)) {
        p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p, hueso);
      // Vértebras: puntitos a lo largo.
      for (var i = 0; i < puntos.length - 1; i++) {
        for (var t = 0.0; t < 1; t += .34) {
          c.drawCircle(
            Offset.lerp(puntos[i], puntos[i + 1], t)!,
            s * .02,
            _r(Colors.white),
          );
        }
      }
    }

    switch (tipo) {
      case 'cuadrupedo' || 'lagarto':
        final bajo = tipo == 'lagarto';
        final y = bajo ? .5 : .4;
        c.drawOval(r(.12, y - .14, .84, y + .14), silueta);
        columna([
          o(.1, y + .06),
          o(.3, y - .04),
          o(.7, y - .04),
          o(.82, y - .1),
        ]);
        c.drawOval(
          Rect.fromCenter(
            center: o(.86, y - .12),
            width: s * .14,
            height: s * .1,
          ),
          hueso,
        );
        for (var i = 0; i < (bajo ? 3 : 5); i++) {
          c.drawArc(
            Rect.fromCenter(
              center: o(.48 + i * .05, y + .04),
              width: s * .06,
              height: s * .2,
            ),
            0,
            math.pi,
            false,
            fino,
          );
        }
        for (final x in const [.3, .7]) {
          final pie = bajo ? y + .22 : y + .42;
          c.drawLine(o(x, y), o(x + (bajo ? -.08 : 0), (y + pie) / 2), hueso);
          c.drawLine(
            o(x + (bajo ? -.08 : 0), (y + pie) / 2),
            o(x + (bajo ? .02 : 0), pie),
            hueso,
          );
        }
        if (bajo) c.drawLine(o(.1, y + .06), o(0, y + .14), fino);
      case 'ave':
        c.drawOval(r(.2, .24, .74, .66), silueta);
        columna([o(.62, .26), o(.5, .42), o(.34, .5), o(.22, .58)]);
        c.drawCircle(o(.66, .22), s * .07, hueso);
        c.drawLine(o(.72, .22), o(.84, .24), hueso);
        c.drawPath(
          Path()
            ..moveTo(s * .5, s * .4)
            ..lineTo(s * .3, s * .3)
            ..lineTo(s * .14, s * .36),
          hueso,
        );
        for (final x in const [.4, .5]) {
          c.drawLine(o(x, .5), o(x - .02, .68), hueso);
          c.drawLine(o(x - .02, .68), o(x + .04, .82), hueso);
        }
      case 'murcielago':
        c.drawPath(
          Path()
            ..moveTo(s * .5, s * .36)
            ..lineTo(s * .1, s * .3)
            ..lineTo(s * .18, s * .56)
            ..lineTo(s * .5, s * .5)
            ..lineTo(s * .82, s * .56)
            ..lineTo(s * .9, s * .3)
            ..close(),
          _r(const Color(0x334FC3F7)),
        );
        columna([o(.5, .28), o(.5, .64)]);
        c.drawCircle(o(.5, .24), s * .06, hueso);
        for (final lado in const [-1.0, 1.0]) {
          c.drawLine(o(.5, .36), o(.5 + lado * .2, .32), hueso);
          for (final (x, y) in const [(.4, .2), (.36, .3), (.32, .46)]) {
            c.drawLine(o(.5 + lado * .2, .32), o(.5 + lado * x, y), fino);
          }
          c.drawLine(o(.5, .64), o(.5 + lado * .1, .78), hueso);
        }
      case 'pez' || 'caballito':
        if (tipo == 'pez') {
          c.drawOval(r(.12, .32, .86, .66), silueta);
          columna([o(.14, .5), o(.5, .48), o(.8, .48)]);
          c.drawOval(
            Rect.fromCenter(
              center: o(.82, .48),
              width: s * .12,
              height: s * .14,
            ),
            hueso,
          );
          for (var i = 0; i < 7; i++) {
            final x = .24 + i * .08;
            c.drawLine(o(x, .49), o(x - .03, .36), fino);
            c.drawLine(o(x, .49), o(x - .03, .62), fino);
          }
          c.drawLine(o(.14, .5), o(.04, .38), fino);
          c.drawLine(o(.14, .5), o(.04, .62), fino);
        } else {
          final cuerpo = Path()
            ..moveTo(s * .5, s * .2)
            ..quadraticBezierTo(s * .64, s * .44, s * .5, s * .66)
            ..quadraticBezierTo(s * .4, s * .84, s * .56, s * .88);
          c.drawPath(cuerpo, hueso);
          for (var t = .1; t < 1; t += .12) {
            final y = .2 + t * .66;
            c.drawLine(o(.46, y), o(.62, y), fino);
          }
          c.drawOval(
            Rect.fromCenter(center: o(.5, .18), width: s * .12, height: s * .1),
            hueso,
          );
          c.drawLine(o(.55, .17), o(.72, .2), hueso);
        }
      case 'insecto':
        // Sin huesos dentro: brilla la armadura de fuera.
        final coraza = _t(const Color(0xFF80DEEA), s * .035);
        c.drawOval(r(.3, .26, .7, .78), coraza);
        c.drawLine(
          o(.5, .34),
          o(.5, .78),
          _t(const Color(0xFF80DEEA), s * .015),
        );
        c.drawCircle(o(.5, .2), s * .08, coraza);
        for (final y in const [.4, .52, .64]) {
          c.drawLine(
            o(.3, y),
            o(.14, y + .06),
            _t(const Color(0xFF80DEEA), s * .02),
          );
          c.drawLine(
            o(.7, y),
            o(.86, y + .06),
            _t(const Color(0xFF80DEEA), s * .02),
          );
        }
      case 'cangrejo':
        final coraza = _t(const Color(0xFF80DEEA), s * .035);
        c.drawOval(r(.26, .36, .74, .66), coraza);
        for (final lado in const [-1.0, 1.0]) {
          c.drawLine(o(.5 + lado * .2, .44), o(.5 + lado * .34, .26), coraza);
          c.drawCircle(o(.5 + lado * .36, .22), s * .06, coraza);
          for (var i = 0; i < 4; i++) {
            c.drawLine(
              o(.5 + lado * .22, .54 + i * .03),
              o(.5 + lado * .42, .62 + i * .07),
              _t(const Color(0xFF80DEEA), s * .02),
            );
          }
        }
      default:
        // Pulpo: el escáner no encuentra ni un hueso.
        c.drawPath(
          Path()
            ..moveTo(s * .3, s * .46)
            ..quadraticBezierTo(s * .3, s * .14, s * .5, s * .14)
            ..quadraticBezierTo(s * .7, s * .14, s * .7, s * .46)
            ..close(),
          silueta,
        );
        for (var i = 0; i < 8; i++) {
          final x = .3 + i * .057;
          c.drawPath(
            Path()
              ..moveTo(s * x, s * .46)
              ..quadraticBezierTo(
                s * (x + (i.isEven ? -.08 : .08)),
                s * .66,
                s * (x + .02),
                s * .86,
              ),
            silueta,
          );
        }
    }
  }

  void piel(String tipo) {
    switch (tipo) {
      case 'pelo':
        fondo(const Color(0xFF8D6E63));
        final rnd = math.Random(1);
        for (var i = 0; i < 140; i++) {
          final p = o(rnd.nextDouble(), rnd.nextDouble());
          c.drawLine(
            p,
            p + Offset(s * .03, s * .1),
            _t(
              i.isEven ? const Color(0xFF6D4C41) : const Color(0xFFA1887F),
              s * .012,
            ),
          );
        }
      case 'plumas':
        fondo(const Color(0xFFD7CCC8));
        for (var fila = 0; fila < 6; fila++) {
          for (var col = 0; col < 5; col++) {
            final x = col * .24 + (fila.isEven ? 0 : .12);
            final y = fila * .18;
            final pluma = Rect.fromLTWH(
              s * (x - .04),
              s * (y - .02),
              s * .24,
              s * .3,
            );
            c.drawOval(
              pluma,
              _r(
                fila.isEven ? const Color(0xFF8D6E63) : const Color(0xFFA1887F),
              ),
            );
            c.drawLine(
              pluma.topCenter,
              pluma.bottomCenter,
              _t(const Color(0xFFEFEBE9), s * .01),
            );
            for (var k = 0; k < 4; k++) {
              final yy = pluma.top + pluma.height * (.2 + k * .18);
              c.drawLine(
                Offset(pluma.center.dx, yy),
                Offset(pluma.left + s * .03, yy + s * .03),
                _t(const Color(0x55FFFFFF), s * .006),
              );
              c.drawLine(
                Offset(pluma.center.dx, yy),
                Offset(pluma.right - s * .03, yy + s * .03),
                _t(const Color(0x55FFFFFF), s * .006),
              );
            }
          }
        }
      case 'escamas' || 'escamas-pez' || 'placas':
        final (base, brillo) = switch (tipo) {
          'escamas' => (const Color(0xFF7CB342), const Color(0xFF558B2F)),
          'escamas-pez' => (const Color(0xFF90A4AE), const Color(0xFFCFD8DC)),
          _ => (const Color(0xFFFFB74D), const Color(0xFFF57C00)),
        };
        fondo(brillo);
        for (var fila = 0; fila < 9; fila++) {
          for (var col = 0; col < 7; col++) {
            final x = col * .16 + (fila.isEven ? 0 : .08);
            final y = fila * .12;
            if (tipo == 'placas') {
              c.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromLTWH(s * x, s * y, s * .14, s * .1),
                  Radius.circular(s * .02),
                ),
                _r(base),
              );
            } else {
              c.drawArc(
                Rect.fromLTWH(s * x, s * y, s * .16, s * .16),
                0,
                math.pi,
                true,
                _r(base),
              );
              c.drawArc(
                Rect.fromLTWH(s * x, s * y, s * .16, s * .16),
                0,
                math.pi,
                false,
                _t(brillo, s * .008),
              );
            }
          }
        }
      case 'humeda':
        degradado(const Color(0xFF3E2723), const Color(0xFF212121));
        final rnd = math.Random(8);
        for (var i = 0; i < 10; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: o(rnd.nextDouble(), rnd.nextDouble()),
              width: s * .2,
              height: s * .12,
            ),
            _r(const Color(0xFFFFC107)),
          );
        }
        // Gotitas brillantes: la piel siempre está mojada.
        for (var i = 0; i < 14; i++) {
          final p = o(rnd.nextDouble(), rnd.nextDouble());
          c.drawCircle(p, s * .025, _r(const Color(0x88E1F5FE)));
          c.drawCircle(
            p - Offset(s * .007, s * .007),
            s * .008,
            _r(Colors.white),
          );
        }
      case 'coraza' || 'caparazon':
        final base = tipo == 'coraza'
            ? const Color(0xFF5D4037)
            : const Color(0xFF8D6E63);
        degradado(Color.lerp(base, Colors.white, .15)!, base);
        // Placas duras unidas por bisagras.
        final junta = _t(const Color(0xFF3E2723), s * .02);
        for (var i = 1; i < 5; i++) {
          c.drawLine(o(0, i * .2), o(1, i * .2 + .04), junta);
        }
        c.drawLine(o(.5, 0), o(.5, 1), junta);
        for (var i = 0; i < 5; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: o(.3, .1 + i * .2),
              width: s * .2,
              height: s * .05,
            ),
            _r(const Color(0x44FFFFFF)),
          );
        }
      default:
        fondo(const Color(0xFFE57373));
        // Piel blanda con ventosas.
        for (var i = 0; i < 9; i++) {
          final p = o(.2 + (i % 3) * .3, .2 + (i ~/ 3) * .3);
          c.drawCircle(p, s * .08, _r(const Color(0xFFFFCDD2)));
          c.drawCircle(p, s * .04, _r(const Color(0xFFEF9A9A)));
        }
    }
  }

  void contar(List<(String, int)> partes) {
    fondo(const Color(0xFFF3E5F5));
    var y = partes.length == 1 ? .5 : .34;
    for (final (que, n) in partes) {
      final texto = TextPainter(
        text: TextSpan(
          text: '$n',
          style: TextStyle(
            fontSize: s * .22,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF6A1B9A),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(c, o(.22, y) - Offset(texto.width / 2, texto.height / 2));
      _icono(que, o(.62, y));
      y += .32;
    }
  }

  void _icono(String que, Offset centro) {
    const morado = Color(0xFF7B1FA2);
    switch (que) {
      case 'pata':
        c.drawLine(
          centro + o(-.05, -.12),
          centro + o(.02, 0),
          _t(morado, s * .04),
        );
        c.drawLine(
          centro + o(.02, 0),
          centro + o(-.03, .12),
          _t(morado, s * .04),
        );
        c.drawLine(
          centro + o(-.03, .12),
          centro + o(.08, .12),
          _t(morado, s * .03),
        );
      case 'ala' || 'ala-piel':
        c.drawPath(
          Path()
            ..moveTo(centro.dx - s * .14, centro.dy + s * .06)
            ..quadraticBezierTo(
              centro.dx,
              centro.dy - s * .2,
              centro.dx + s * .16,
              centro.dy - s * .08,
            )
            ..quadraticBezierTo(
              centro.dx + s * .04,
              centro.dy + s * (que == 'ala' ? .02 : .1),
              centro.dx - s * .14,
              centro.dy + s * .06,
            )
            ..close(),
          _r(que == 'ala' ? morado : const Color(0xFF4A148C)),
        );
      case 'brazo':
        c.drawPath(
          Path()
            ..moveTo(centro.dx - s * .12, centro.dy - s * .1)
            ..quadraticBezierTo(
              centro.dx + s * .14,
              centro.dy - s * .1,
              centro.dx,
              centro.dy + s * .04,
            )
            ..quadraticBezierTo(
              centro.dx - s * .1,
              centro.dy + s * .16,
              centro.dx + s * .12,
              centro.dy + s * .12,
            ),
          _t(morado, s * .04),
        );
      case 'pinza':
        c.drawArc(
          Rect.fromCenter(center: centro, width: s * .2, height: s * .2),
          -math.pi * .2,
          math.pi * 1.5,
          false,
          _t(morado, s * .045),
        );
      default:
        // Aleta: los peces no tienen patas.
        c.drawPath(
          Path()
            ..moveTo(centro.dx - s * .1, centro.dy + s * .08)
            ..lineTo(centro.dx + s * .02, centro.dy - s * .14)
            ..lineTo(centro.dx + s * .12, centro.dy + s * .08)
            ..close(),
          _r(morado),
        );
        for (final dx in const [-.04, .02, .08]) {
          c.drawLine(
            centro + o(dx - .02, .08),
            centro + o(.02, -.1),
            _t(const Color(0xFFE1BEE7), s * .01),
          );
        }
    }
  }
}
