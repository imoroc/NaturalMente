part of 'lupa_laboratorio.dart';

// Primeros planos de «Polen y semillas viajeras» (`polinizacion`): la flor
// cortada con su parte resaltada, lo que hace cada parte con la abeja, en qué
// se convierte al formarse el fruto, cómo viaja cada semilla y qué hay dentro
// de cada planta. Todo en coordenadas de 0 a 1 dentro de la lupa.

const _tinta = Color(0xFF3F2A1E);
const _verde = Color(0xFF4CAF50);
const _verdeOscuro = Color(0xFF2E7D32);
const _rosa = Color(0xFFF48FB1);
const _rosaOscuro = Color(0xFFD81B60);
const _amarillo = Color(0xFFFDD835);
const _resalte = Color(0xFFF59E0B);

/// Qué parte de la flor es cada pieza de «Polen y semillas viajeras», Fácil.
String parteFlor(String id) => switch (id) {
  'sepalo-verde' => 'sepalos',
  'petalo-color' => 'petalos',
  'antena-polen' => 'estambres',
  'saco-polinico' => 'polen',
  'estigma-cuello' => 'estigma',
  _ => 'ovario',
};

/// Cómo viaja cada semilla de «Polen y semillas viajeras», Medio.
String viajeSemilla(String id) => switch (id) {
  'diente-leon' || 'samara-arce' => 'viento',
  'coco-costa' || 'nenufar-semilla' => 'agua',
  _ => 'animal',
};

/// Grupo de cada planta de «Polen y semillas viajeras», Difícil.
String grupoPlanta(String id) => switch (id) {
  'manzano-flor' || 'trigo-espiga' => 'angiosperma',
  'pino-pina' || 'abeto-cono' || 'enebro-galbulo' => 'gimnosperma',
  _ => 'esporas',
};

extension _LupaPlantas on _L {
  Color _a(Color color, bool vivo) =>
      vivo ? color : Color.lerp(color, Colors.white, .7)!;

  /// Un halo amarillo alrededor de lo que hay que mirar.
  void _halo(Rect rect) {
    c.drawOval(rect.inflate(s * .02), _r(const Color(0x33F59E0B)));
    c.drawOval(rect.inflate(s * .02), _t(_resalte, s * .018));
  }

  void _petalo(
    Offset base,
    double largo,
    double ancho,
    double giro,
    Color color, {
    Color? borde,
  }) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(giro);
    final p = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        s * ancho,
        -s * largo * .3,
        s * ancho,
        -s * largo * .85,
        0,
        -s * largo,
      )
      ..cubicTo(-s * ancho, -s * largo * .85, -s * ancho, -s * largo * .3, 0, 0)
      ..close();
    c.drawPath(p, _r(color));
    c.drawPath(p, _t(borde ?? _tinta.withValues(alpha: .5), s * .01));
    c.restore();
  }

  void _granoPolen(Offset centro, double radio) {
    c.drawCircle(centro, s * radio, _r(_amarillo));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(
        centro + Offset(math.cos(a), math.sin(a)) * s * radio,
        centro + Offset(math.cos(a), math.sin(a)) * s * radio * 1.45,
        _t(const Color(0xFFF9A825), s * .006),
      );
    }
    c.drawCircle(centro, s * radio, _t(const Color(0xFFF9A825), s * .006));
  }

  void _abeja(Offset centro, double t, {bool conPolen = false}) {
    // Alas.
    for (final dx in [-.08, .05]) {
      c.drawOval(
        Rect.fromCenter(
          center: centro + Offset(s * t * dx, -s * t * .13),
          width: s * t * .16,
          height: s * t * .22,
        ),
        _r(const Color(0xCCE3F2FD)),
      );
    }
    final cuerpo = Rect.fromCenter(
      center: centro,
      width: s * t * .34,
      height: s * t * .2,
    );
    c.drawOval(cuerpo, _r(const Color(0xFFFFC107)));
    c.save();
    c.clipPath(Path()..addOval(cuerpo));
    for (final dx in [-.05, .04]) {
      c.drawRect(
        Rect.fromCenter(
          center: centro + Offset(s * t * dx, 0),
          width: s * t * .05,
          height: s * t * .3,
        ),
        _r(_tinta),
      );
    }
    c.restore();
    c.drawOval(cuerpo, _t(_tinta, s * .008));
    c.drawCircle(
      centro + Offset(s * t * .19, -s * t * .01),
      s * t * .07,
      _r(_tinta),
    );
    if (conPolen) {
      for (final (dx, dy) in const [(-.1, -.06), (0.0, -.09), (.08, -.05)]) {
        _granoPolen(centro + Offset(s * t * dx, s * t * dy), .012);
      }
    }
  }

  // ------------------------------------------------------- Flor (Fácil)

  void flor(String parte, int modo) {
    switch (modo) {
      case 0:
        _florCortada(parte);
      case 1:
        _funcionFlor(parte);
      default:
        _florFruto(parte);
    }
  }

  /// La flor cortada por la mitad, con la parte que se busca en color y
  /// rodeada por un halo; las demás, en tono suave.
  void _florCortada(String parte) {
    degradado(const Color(0xFFE3F2FD), const Color(0xFFFFFDE7));
    c.drawLine(o(.5, 1), o(.5, .74), _t(_verdeOscuro, s * .045));
    // Sépalos.
    final sepalos = parte == 'sepalos';
    for (final lado in [-1, 1]) {
      _petalo(
        o(.5 + lado * .05, .73),
        .2,
        .06,
        lado * 1.15,
        _a(_verde, sepalos),
      );
    }
    // Pétalos.
    final petalos = parte == 'petalos';
    for (final lado in [-1, 1]) {
      _petalo(
        o(.5 + lado * .06, .69),
        .42,
        .13,
        lado * .62,
        _a(_rosa, petalos),
      );
    }
    // Estambres: filamento y antera.
    final estambres = parte == 'estambres';
    final polen = parte == 'polen';
    for (final (x0, x1, y1) in const [
      (.45, .35, .42),
      (.47, .41, .36),
      (.55, .65, .42),
      (.53, .59, .36),
    ]) {
      c.drawLine(
        o(x0, .66),
        o(x1, y1),
        _t(_a(const Color(0xFF9CCC65), estambres), s * .014),
      );
      c.drawOval(
        Rect.fromCenter(
          center: o(x1, y1 - .02),
          width: s * .05,
          height: s * .07,
        ),
        _r(_a(const Color(0xFFFBC02D), estambres || polen)),
      );
    }
    if (polen) {
      for (final (x, y) in const [
        (.3, .3),
        (.36, .27),
        (.42, .25),
        (.62, .27),
        (.68, .3),
        (.66, .22),
      ]) {
        _granoPolen(o(x, y), .012);
      }
    }
    // Pistilo: ovario, estilo y estigma.
    final ovario = parte == 'ovario';
    final estigma = parte == 'estigma';
    final rOvario = Rect.fromCenter(
      center: o(.5, .64),
      width: s * .17,
      height: s * .15,
    );
    c.drawOval(rOvario, _r(_a(const Color(0xFFAED581), ovario)));
    c.drawOval(rOvario, _t(_a(_verdeOscuro, ovario), s * .01));
    for (final (x, y) in const [(.47, .62), (.53, .62), (.5, .67)]) {
      c.drawCircle(o(x, y), s * .018, _r(_a(const Color(0xFFFFF8E1), ovario)));
    }
    c.drawLine(
      o(.5, .57),
      o(.5, .36),
      _t(_a(const Color(0xFF8BC34A), estigma), s * .025),
    );
    c.drawOval(
      Rect.fromCenter(center: o(.5, .34), width: s * .09, height: s * .05),
      _r(_a(const Color(0xFFCDDC39), estigma)),
    );
    switch (parte) {
      case 'sepalos':
        _halo(
          Rect.fromCenter(center: o(.5, .74), width: s * .48, height: s * .16),
        );
      case 'petalos':
        _halo(
          Rect.fromCenter(center: o(.5, .5), width: s * .86, height: s * .5),
        );
      case 'estambres':
        _halo(
          Rect.fromCenter(center: o(.5, .5), width: s * .42, height: s * .36),
        );
      case 'polen':
        _halo(
          Rect.fromCenter(center: o(.5, .3), width: s * .5, height: s * .16),
        );
      case 'estigma':
        _halo(
          Rect.fromCenter(center: o(.5, .4), width: s * .14, height: s * .2),
        );
      default:
        _halo(rOvario.inflate(s * .02));
    }
  }

  /// Para qué sirve cada parte: la lluvia en el capullo, la abeja que llega,
  /// el polen en su lomo, el estigma pegajoso y el tubo que llega al óvulo.
  void _funcionFlor(String parte) {
    switch (parte) {
      case 'sepalos':
        degradado(const Color(0xFFB0BEC5), const Color(0xFFE3F2FD));
        c.drawLine(o(.5, 1), o(.5, .72), _t(_verdeOscuro, s * .045));
        c.drawOval(
          Rect.fromCenter(center: o(.5, .5), width: s * .2, height: s * .34),
          _r(_rosa),
        );
        for (final g in [-.5, 0.0, .5]) {
          _petalo(o(.5, .72), .36, .1, g, _verde, borde: _verdeOscuro);
        }
        // La lluvia resbala por fuera.
        for (final (x, y) in const [
          (.3, .2),
          (.5, .14),
          (.7, .22),
          (.25, .42),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .03, height: s * .05),
            _r(const Color(0xFF42A5F5)),
          );
        }
        flecha(o(.62, .36), o(.78, .5), const Color(0xFF1E88E5));
        flecha(o(.38, .36), o(.22, .5), const Color(0xFF1E88E5));
      case 'petalos':
        degradado(const Color(0xFFE8F5E9), const Color(0xFFFFFFFF));
        for (var i = 0; i < 5; i++) {
          _petalo(o(.42, .56), .3, .11, i * 2 * math.pi / 5, _rosa);
        }
        // Líneas guía que llevan al centro.
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5 - math.pi / 2;
          c.drawLine(
            o(.42, .56) + Offset(math.cos(a), math.sin(a)) * s * .06,
            o(.42, .56) + Offset(math.cos(a), math.sin(a)) * s * .18,
            _t(_rosaOscuro, s * .01),
          );
        }
        c.drawCircle(o(.42, .56), s * .06, _r(_amarillo));
        final camino = Path()
          ..moveTo(s * .88, s * .2)
          ..quadraticBezierTo(s * .72, s * .18, s * .55, s * .45);
        for (final m in camino.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += s * .04) {
            c.drawCircle(
              m.getTangentForOffset(d)!.position,
              s * .006,
              _r(_tinta),
            );
          }
        }
        _abeja(o(.7, .26), .8);
      case 'estambres':
        degradado(const Color(0xFFFFF3E0), const Color(0xFFFFFFFF));
        for (final lado in [-1, 1]) {
          _petalo(o(.5 + lado * .06, .9), .5, .15, lado * .55, _rosa);
        }
        for (final (x1, y1) in const [
          (.32, .44),
          (.68, .44),
          (.42, .4),
          (.58, .4),
        ]) {
          c.drawLine(
            o(.5, .9),
            o(x1, y1),
            _t(const Color(0xFF9CCC65), s * .016),
          );
          c.drawOval(
            Rect.fromCenter(center: o(x1, y1), width: s * .06, height: s * .08),
            _r(const Color(0xFFFBC02D)),
          );
        }
        _abeja(o(.5, .34), 1.5, conPolen: true);
        _halo(
          Rect.fromCenter(center: o(.5, .42), width: s * .48, height: s * .16),
        );
      case 'polen':
        // La abeja de cerca, con los granos de polen pegados a su pelo.
        fondo(const Color(0xFFFFF8E1));
        _abeja(o(.44, .56), 1.8);
        final pelo = _t(const Color(0xFF8D6E63), s * .006);
        for (var i = 0; i < 28; i++) {
          final a = i * math.pi / 14;
          final borde =
              o(.46, .54) +
              Offset(math.cos(a) * s * .31, math.sin(a) * s * .18);
          c.drawLine(
            borde,
            borde + Offset(math.cos(a), math.sin(a)) * s * .035,
            pelo,
          );
        }
        for (final (x, y) in const [
          (.3, .46),
          (.46, .42),
          (.58, .62),
          (.38, .66),
          (.22, .56),
        ]) {
          _granoPolen(o(x, y), .03);
        }
      case 'estigma':
        degradado(const Color(0xFFF1F8E9), const Color(0xFFFFFFFF));
        c.drawRect(r(.44, .42, .56, 1), _r(const Color(0xFFAED581)));
        c.drawOval(
          Rect.fromCenter(center: o(.5, .36), width: s * .44, height: s * .2),
          _r(const Color(0xFFCDDC39)),
        );
        // Gotitas pegajosas.
        for (final (x, y) in const [(.36, .3), (.52, .28), (.64, .33)]) {
          c.drawCircle(o(x, y), s * .02, _r(const Color(0xAAFFFFFF)));
        }
        for (final (x, y) in const [(.42, .27), (.58, .3), (.48, .34)]) {
          _granoPolen(o(x, y), .03);
        }
        // Un grano echa su tubo hacia abajo.
        c.drawLine(o(.48, .37), o(.5, .9), _t(_resalte, s * .014));
        flecha(o(.62, .2), o(.56, .27), const Color(0xFF8D6E63));
        _abeja(o(.68, .2), .7, conPolen: true);
      default:
        fondo(const Color(0xFFF1F8E9));
        final pared = Rect.fromCenter(
          center: o(.5, .6),
          width: s * .64,
          height: s * .56,
        );
        c.drawOval(pared, _r(const Color(0xFFAED581)));
        c.drawOval(pared, _t(_verdeOscuro, s * .016));
        c.drawOval(pared.deflate(s * .05), _r(const Color(0xFFDCEDC8)));
        for (final (x, y) in const [(.38, .62), (.5, .72), (.62, .62)]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .1, height: s * .13),
            _r(const Color(0xFFFFF8E1)),
          );
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .1, height: s * .13),
            _t(const Color(0xFFBCAAA4), s * .008),
          );
        }
        // El tubo del polen baja por el estilo y llega a un óvulo.
        c.drawRect(r(.47, 0, .53, .34), _r(const Color(0xFFAED581)));
        c.drawPath(
          Path()
            ..moveTo(s * .5, 0)
            ..lineTo(s * .5, s * .4)
            ..quadraticBezierTo(s * .5, s * .56, s * .38, s * .57),
          _t(_resalte, s * .016),
        );
        _granoPolen(o(.5, .05), .03);
        _halo(
          Rect.fromCenter(center: o(.38, .62), width: s * .13, height: s * .16),
        );
    }
  }

  /// Qué queda de cada parte cuando la flor ya es fruto.
  void _florFruto(String parte) {
    degradado(const Color(0xFFFFF8E1), const Color(0xFFFFFFFF));
    if (parte == 'ovario') {
      // La flor con su ovario pequeño y, después, el fruto con semillas.
      c.drawLine(o(.24, .9), o(.24, .62), _t(_verdeOscuro, s * .03));
      c.drawOval(
        Rect.fromCenter(center: o(.24, .56), width: s * .12, height: s * .1),
        _r(const Color(0xFFAED581)),
      );
      for (final lado in [-1, 1]) {
        _petalo(
          o(.24 + lado * .03, .54),
          .16,
          .06,
          lado * .7,
          _a(_rosa, false),
        );
      }
      flecha(o(.36, .56), o(.5, .56), _resalte);
      final fruto = Rect.fromCenter(
        center: o(.72, .58),
        width: s * .38,
        height: s * .36,
      );
      c.drawOval(fruto, _r(const Color(0xFFE53935)));
      c.drawOval(fruto.deflate(s * .035), _r(const Color(0xFFFFF3E0)));
      for (final (x, y) in const [(.68, .54), (.76, .54), (.72, .63)]) {
        c.drawOval(
          Rect.fromCenter(center: o(x, y), width: s * .045, height: s * .07),
          _r(const Color(0xFF5D4037)),
        );
      }
      c.drawLine(o(.72, .4), o(.74, .3), _t(const Color(0xFF6D4C41), s * .02));
      _halo(fruto);
      return;
    }
    // Una manzana colgando de su rabito.
    c.drawLine(o(.5, .05), o(.5, .26), _t(const Color(0xFF6D4C41), s * .025));
    hoja(o(.6, .2), .18, -.5);
    final manzana = Rect.fromCenter(
      center: o(.5, .52),
      width: s * .52,
      height: s * .5,
    );
    c.drawOval(manzana, _r(const Color(0xFFE53935)));
    c.drawOval(
      Rect.fromCenter(center: o(.38, .42), width: s * .1, height: s * .06),
      _r(const Color(0x66FFFFFF)),
    );
    switch (parte) {
      case 'sepalos':
        // La estrellita seca de los sépalos, en el culo de la manzana.
        for (var i = 0; i < 5; i++) {
          _petalo(
            o(.5, .77),
            .08,
            .025,
            math.pi + (i - 2) * .5,
            const Color(0xFF8D6E63),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.5, .8), width: s * .2, height: s * .14),
        );
      case 'petalos':
        // Los pétalos se marchitan y caen al suelo.
        c.drawRect(r(0, .88, 1, 1), _r(const Color(0xFFA5D6A7)));
        const marchito = Color(0xFFD7A4A4);
        for (final (x, y, g) in const [(.84, .4, .8), (.8, .66, -.6)]) {
          _petalo(o(x, y), .12, .045, g, marchito);
        }
        flecha(o(.9, .46), o(.9, .58), const Color(0xFF8D6E63));
        for (final (x, y, g) in const [(.22, .92, 1.4), (.66, .93, -1.5)]) {
          _petalo(o(x, y), .12, .045, g, marchito);
        }
      case 'estigma':
        c.drawLine(
          o(.5, .76),
          o(.5, .86),
          _t(const Color(0xFF795548), s * .02),
        );
        c.drawCircle(o(.5, .87), s * .015, _r(const Color(0xFF5D4037)));
        _halo(
          Rect.fromCenter(center: o(.5, .83), width: s * .12, height: s * .16),
        );
      default:
        // Estambres secos, con las bolsitas ya vacías.
        for (final (dx, g) in const [(-.04, .5), (0.0, 0.0), (.04, -.5)]) {
          c.drawLine(
            o(.5 + dx, .76),
            o(.5 + dx, .76) + Offset(math.sin(g), math.cos(g)) * s * .1,
            _t(const Color(0xFF795548), s * .01),
          );
          c.drawOval(
            Rect.fromCenter(
              center:
                  o(.5 + dx, .76) + Offset(math.sin(g), math.cos(g)) * s * .11,
              width: s * .03,
              height: s * .04,
            ),
            _t(const Color(0xFF795548), s * .008),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.5, .84), width: s * .24, height: s * .18),
        );
    }
  }

  // ---------------------------------------------------- Semillas (Medio)

  /// El resultado de la prueba, arriba en la lupa: ✓ verde si la semilla
  /// viaja así, ✗ gris si no.
  void semilla(String id, Offset centro, double t) {
    switch (id) {
      case 'diente-leon':
        // Vilano: la semilla abajo, el pico y el paraguas de pelitos arriba.
        final arriba = centro - Offset(0, s * t * .1);
        c.drawPath(
          Path()..addArc(
            Rect.fromCircle(center: arriba, radius: s * t * .17),
            math.pi,
            math.pi,
          ),
          _r(const Color(0x55FFFFFF)),
        );
        for (var i = 0; i <= 12; i++) {
          final a = math.pi + .1 + i * (math.pi - .2) / 12;
          final fin = arriba + Offset(math.cos(a), math.sin(a)) * s * t * .17;
          c.drawLine(arriba, fin, _t(const Color(0xFF78909C), s * t * .007));
          c.drawCircle(fin, s * t * .009, _r(const Color(0xFFB0BEC5)));
        }
        c.drawLine(
          arriba,
          centro + Offset(0, s * t * .08),
          _t(const Color(0xFFBDBDBD), s * t * .009),
        );
        c.drawOval(
          Rect.fromCenter(
            center: centro + Offset(0, s * t * .13),
            width: s * t * .035,
            height: s * t * .1,
          ),
          _r(const Color(0xFF6D4C41)),
        );
      case 'samara-arce':
        for (final lado in [-1, 1]) {
          c.save();
          c.translate(centro.dx, centro.dy);
          c.rotate(lado * .9);
          final ala = Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(s * t * .1, -s * t * .2, 0, -s * t * .34)
            ..quadraticBezierTo(-s * t * .06, -s * t * .18, 0, 0);
          c.drawPath(ala, _r(const Color(0xDDD7A86E)));
          c.drawPath(ala, _t(const Color(0xFF8D6E63), s * t * .008));
          for (var k = 1; k < 4; k++) {
            c.drawLine(
              Offset(0, -s * t * .02),
              Offset(s * t * .02 * k, -s * t * .3 + s * t * .03 * k),
              _t(const Color(0x668D6E63), s * t * .004),
            );
          }
          c.restore();
        }
        c.drawCircle(centro, s * t * .05, _r(const Color(0xFF8D6E63)));
      case 'coco-costa':
        final coco = Rect.fromCenter(
          center: centro,
          width: s * t * .34,
          height: s * t * .3,
        );
        c.drawOval(coco, _r(const Color(0xFF8D6E63)));
        c.save();
        c.clipPath(Path()..addOval(coco));
        for (var i = -4; i <= 4; i++) {
          c.drawLine(
            centro + Offset(s * t * i * .04, -s * t * .16),
            centro + Offset(s * t * i * .05, s * t * .16),
            _t(const Color(0xFF6D4C41), s * t * .007),
          );
        }
        c.restore();
        c.drawOval(coco, _t(const Color(0xFF4E342E), s * t * .008));
        for (final (dx, dy) in const [(-.035, -.04), (.035, -.04), (0.0, .0)]) {
          c.drawCircle(
            centro + Offset(s * t * dx, s * t * dy),
            s * t * .016,
            _r(const Color(0xFF3E2723)),
          );
        }
      case 'nenufar-semilla':
        // La semilla va envuelta en una bolsita esponjosa llena de aire.
        final bolsa = Rect.fromCenter(
          center: centro,
          width: s * t * .3,
          height: s * t * .22,
        );
        c.drawOval(bolsa, _r(const Color(0xCCF1F8E9)));
        c.drawOval(bolsa, _t(const Color(0xFF9CCC65), s * t * .008));
        for (final (dx, dy) in const [
          (-.08, -.03),
          (.08, .02),
          (-.03, .05),
          (.05, -.05),
          (.1, -.01),
        ]) {
          c.drawCircle(
            centro + Offset(s * t * dx, s * t * dy),
            s * t * .018,
            _t(const Color(0xFF64B5F6), s * t * .006),
          );
        }
        c.drawCircle(centro, s * t * .045, _r(const Color(0xFF558B2F)));
      case 'cereza-pajaro':
        c.drawLine(
          centro - Offset(0, s * t * .08),
          centro - Offset(-s * t * .06, s * t * .3),
          _t(_verdeOscuro, s * t * .02),
        );
        c.drawCircle(centro, s * t * .12, _r(const Color(0xFFC62828)));
        c.drawCircle(
          centro - Offset(s * t * .04, s * t * .04),
          s * t * .03,
          _r(const Color(0x88FFFFFF)),
        );
      case 'cadillo-pelo':
        c.drawCircle(centro, s * t * .1, _r(const Color(0xFF7CB342)));
        for (var i = 0; i < 14; i++) {
          final a = i * math.pi / 7;
          final p1 = centro + Offset(math.cos(a), math.sin(a)) * s * t * .1;
          final p2 = centro + Offset(math.cos(a), math.sin(a)) * s * t * .17;
          c.drawLine(p1, p2, _t(const Color(0xFF33691E), s * t * .012));
          // La punta en gancho, como el velcro.
          c.drawArc(
            Rect.fromCircle(center: p2, radius: s * t * .018),
            a,
            math.pi,
            false,
            _t(const Color(0xFF33691E), s * t * .01),
          );
        }
      default:
        bellota(centro, t * .2);
    }
  }

  // Tres vistas sin experimentos ni resultados: la semilla de cerca, la
  // semilla cortada y el sitio donde crece la planta. La respuesta se razona
  // a partir de lo que se ve; ningún dibujo la enseña.

  void viaje(String id, int modo) {
    switch (modo) {
      case 0:
        _semillaLupa(id);
      case 1:
        _semillaCortada(id);
      default:
        _dondeCrece(id);
    }
  }

  void _semillaLupa(String id) {
    fondo(const Color(0xFFFFFDF5));
    ovalo(.5, .84, .5, .07, const Color(0x1A000000));
    final t = switch (id) {
      'diente-leon' => 1.9,
      'samara-arce' => 1.5,
      'coco-costa' => 2.0,
      'nenufar-semilla' => 2.2,
      'cereza-pajaro' => 2.6,
      'cadillo-pelo' => 2.1,
      _ => 2.4,
    };
    semilla(
      id,
      o(.5, switch (id) {
        'diente-leon' => .58,
        'samara-arce' => .6,
        _ => .5,
      }),
      t,
    );
  }

  void _semillaCortada(String id) {
    fondo(const Color(0xFFFFFDF5));
    switch (id) {
      case 'diente-leon':
        // Casi todo es paraguas: la semilla, abajo, es diminuta.
        for (var i = 0; i <= 10; i++) {
          final a = math.pi + .15 + i * (math.pi - .3) / 10;
          c.drawLine(
            o(.5, .3),
            o(.5, .3) + Offset(math.cos(a), math.sin(a)) * s * .2,
            _t(const Color(0xFFB0BEC5), s * .006),
          );
        }
        c.drawLine(
          o(.5, .3),
          o(.5, .62),
          _t(const Color(0xFFBDBDBD), s * .008),
        );
        _ov(.5, .72, .09, .22, const Color(0xFF8D6E63));
        _ov(.5, .72, .04, .14, const Color(0xFFFFE0B2));
      case 'samara-arce':
        // Una lámina fina como el papel y la semilla en la punta gordita.
        final ala = Path()
          ..moveTo(s * .3, s * .7)
          ..quadraticBezierTo(s * .5, s * .26, s * .84, s * .22)
          ..quadraticBezierTo(s * .74, s * .5, s * .42, s * .78)
          ..close();
        _f(ala, const Color(0xFFE6C9A0));
        for (var k = 0; k < 5; k++) {
          c.drawLine(
            o(.36, .72),
            o(.56 + k * .07, .3 + k * .05),
            _t(const Color(0x668D6E63), s * .005),
          );
        }
        _ov(.34, .72, .2, .16, const Color(0xFF8D6E63));
        _ov(.34, .72, .13, .09, const Color(0xFFFFE0B2));
      case 'coco-costa':
        // Piel fina, fibras con aire, cáscara dura, pulpa blanca y agua.
        _ov(.5, .52, .8, .76, const Color(0xFF6D4C41));
        _ov(.5, .52, .74, .7, const Color(0xFFD7B98E));
        final fibra = _t(const Color(0xFFA1887F), s * .006);
        for (var i = 0; i < 24; i++) {
          final a = i * math.pi / 12;
          final u = Offset(math.cos(a), math.sin(a));
          c.drawLine(
            o(.5, .52) + Offset(u.dx * .25, u.dy * .23) * s,
            o(.5, .52) + Offset(u.dx * .36, u.dy * .34) * s,
            fibra,
          );
          c.drawCircle(
            o(.5, .52) + Offset(u.dx * .3, u.dy * .28) * s,
            s * .008,
            _r(Colors.white),
          );
        }
        _ov(.5, .52, .48, .44, const Color(0xFF4E342E));
        _ov(.5, .52, .4, .36, Colors.white);
        _ov(.5, .52, .28, .24, const Color(0xFFE1F5FE));
      case 'nenufar-semilla':
        // Una bolsita blanda llena de burbujitas alrededor de la semilla.
        _ov(.5, .52, .66, .52, const Color(0xFFF1F8E9));
        for (final (x, y, rr) in const [
          (.3, .46, .04),
          (.38, .64, .035),
          (.62, .38, .04),
          (.7, .56, .045),
          (.58, .68, .03),
          (.42, .36, .03),
          (.26, .58, .03),
        ]) {
          c.drawCircle(o(x, y), s * rr, _r(Colors.white));
          c.drawCircle(o(x, y), s * rr, _t(const Color(0xFF64B5F6), s * .006));
        }
        _ov(.5, .52, .16, .13, const Color(0xFF558B2F));
      case 'cereza-pajaro':
        // Piel roja, pulpa jugosa y un hueso duro con la semilla.
        c.drawLine(o(.5, .2), o(.56, .04), _t(_verdeOscuro, s * .025));
        _ov(.5, .54, .68, .64, const Color(0xFFC62828));
        _ov(.5, .54, .6, .56, const Color(0xFFEF9A9A));
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          c.drawCircle(
            o(.5 + math.cos(a) * .2, .54 + math.sin(a) * .18),
            s * .012,
            _r(const Color(0x66FFFFFF)),
          );
        }
        _ov(.5, .54, .22, .26, const Color(0xFFFFE0B2));
        _ov(.5, .54, .1, .14, const Color(0xFFBCAAA4));
      case 'cadillo-pelo':
        // Por fuera, pinchos con la punta doblada; dentro, semillas.
        for (var i = 0; i < 16; i++) {
          final a = i * math.pi / 8;
          final u = Offset(math.cos(a), math.sin(a));
          final p1 = o(.5, .52) + u * s * .24;
          final p2 = o(.5, .52) + u * s * .38;
          c.drawLine(p1, p2, _t(const Color(0xFF33691E), s * .014));
          c.drawArc(
            Rect.fromCircle(center: p2 - u * s * .02, radius: s * .022),
            a - math.pi / 2,
            math.pi * 1.2,
            false,
            _t(const Color(0xFF33691E), s * .012),
          );
        }
        _ov(.5, .52, .5, .5, const Color(0xFF9CCC65));
        _ov(.5, .52, .38, .38, const Color(0xFFF1F8E9));
        for (final (x, y) in const [(.44, .48), (.56, .5), (.5, .6)]) {
          _ov(x, y, .07, .1, const Color(0xFF6D4C41));
        }
      default:
        // Bellota: cáscara dura y, dentro, una semilla grande y llena.
        _f(
          Path()..addArc(r(.26, .16, .74, .5), math.pi, math.pi),
          const Color(0xFF6D4C41),
        );
        for (var i = 0; i < 6; i++) {
          c.drawCircle(
            o(.32 + i * .07, .28),
            s * .012,
            _r(const Color(0xFF4E342E)),
          );
        }
        _ov(.5, .58, .42, .56, const Color(0xFFA1887F));
        _ov(.5, .6, .32, .46, const Color(0xFFFFE9C4));
        c.drawLine(o(.5, .4), o(.5, .8), _t(const Color(0x55A1887F), s * .008));
    }
  }

  void _dondeCrece(String id) {
    switch (id) {
      case 'diente-leon':
        // Un prado abierto y soleado.
        degradado(const Color(0xFF81D4FA), const Color(0xFFE1F5FE));
        c.drawCircle(o(.78, .2), s * .08, _r(_amarillo));
        c.drawRect(r(0, .66, 1, 1), _r(const Color(0xFF9CCC65)));
        c.drawLine(
          o(.5, .92),
          o(.5, .4),
          _t(const Color(0xFF7CB342), s * .016),
        );
        for (final lado in [-1.0, 1.0]) {
          _petalo(o(.5, .9), .2, .05, lado * 1.1, const Color(0xFF66BB6A));
        }
        for (var i = 0; i < 20; i++) {
          final a = i * math.pi / 10;
          final fin = o(.5, .32) + Offset(math.cos(a), math.sin(a)) * s * .11;
          c.drawLine(o(.5, .32), fin, _t(const Color(0xFFCFD8DC), s * .005));
          c.drawCircle(fin, s * .008, _r(Colors.white));
        }
      case 'samara-arce':
        // Un árbol grande con los frutos colgando de las ramas altas.
        degradado(const Color(0xFF90CAF9), const Color(0xFFE3F2FD));
        c.drawRect(r(0, .86, 1, 1), _r(const Color(0xFF9CCC65)));
        _rr(.45, .5, .55, .9, .02, const Color(0xFF6D4C41));
        _ov(.5, .34, .84, .52, const Color(0xFF66BB6A));
        for (final (x, y) in const [
          (.26, .5),
          (.5, .58),
          (.72, .5),
          (.38, .44),
        ]) {
          for (final lado in [-1.0, 1.0]) {
            c.save();
            c.translate(s * x, s * y);
            c.rotate(lado * .5);
            _f(
              Path()..addOval(
                Rect.fromCenter(
                  center: Offset(0, s * .04),
                  width: s * .035,
                  height: s * .08,
                ),
              ),
              const Color(0xFFE6C9A0),
            );
            c.restore();
          }
        }
      case 'coco-costa':
        // Una palmera en la arena, inclinada hacia el mar.
        degradado(const Color(0xFF81D4FA), const Color(0xFFE1F5FE));
        c.drawRect(r(0, .52, 1, .72), _r(const Color(0xFF29B6F6)));
        c.drawPath(
          Path()
            ..moveTo(0, s * .66)
            ..quadraticBezierTo(s * .5, s * .7, s, s * .84)
            ..lineTo(s, s)
            ..lineTo(0, s)
            ..close(),
          _r(const Color(0xFFFFE082)),
        );
        final tronco = Path()
          ..moveTo(s * .22, s * .92)
          ..quadraticBezierTo(s * .3, s * .5, s * .62, s * .3);
        c.drawPath(tronco, _t(const Color(0xFF4E342E), s * .07));
        c.drawPath(tronco, _t(const Color(0xFF8D6E63), s * .055));
        for (final g in [-2.2, -1.5, -.8, -.1, .6]) {
          _petalo(o(.62, .3), .3, .05, g, const Color(0xFF43A047));
        }
        for (final (x, y) in const [(.6, .35), (.66, .34)]) {
          _ov(x, y, .07, .07, const Color(0xFF795548));
        }
      case 'nenufar-semilla':
        // Una charca con las hojas apoyadas en el agua.
        degradado(const Color(0xFF4FC3F7), const Color(0xFF0288D1));
        for (final (x, y, w) in const [
          (.3, .36, .3),
          (.66, .6, .36),
          (.32, .74, .24),
        ]) {
          _f(
            Path()
              ..moveTo(s * x, s * y)
              ..arcTo(
                Rect.fromCenter(
                  center: o(x, y),
                  width: s * w,
                  height: s * w * .7,
                ),
                -.35,
                math.pi * 2 - .7,
                false,
              )
              ..close(),
            const Color(0xFF43A047),
          );
        }
        for (final g in [-1.2, -.4, .4, 1.2]) {
          _petalo(o(.66, .56), .12, .04, g, Colors.white);
        }
        c.drawCircle(o(.66, .55), s * .02, _r(_amarillo));
      case 'cereza-pajaro':
        // Una rama del cerezo con las cerezas colgando.
        degradado(const Color(0xFFB3E5FC), const Color(0xFFF1F8E9));
        c.drawLine(
          o(-.05, .3),
          o(1.05, .2),
          _t(const Color(0xFF5D4037), s * .05),
        );
        for (final (x, g) in const [(.2, .4), (.72, -.4)]) {
          _petalo(o(x, .28), .2, .06, g, const Color(0xFF66BB6A));
        }
        for (final x in const [.36, .58]) {
          for (final dx in const [-.05, .05]) {
            c.drawLine(o(x, .26), o(x + dx, .6), _t(_verdeOscuro, s * .01));
            _ov(x + dx, .64, .12, .12, const Color(0xFFC62828));
          }
        }
      case 'cadillo-pelo':
        // La planta al borde de un camino de tierra.
        degradado(const Color(0xFF90CAF9), const Color(0xFFE3F2FD));
        c.drawRect(r(0, .56, 1, 1), _r(const Color(0xFF9CCC65)));
        c.drawPath(
          Path()
            ..moveTo(s * .55, s * .56)
            ..lineTo(s * .62, s * .56)
            ..lineTo(s * .95, s)
            ..lineTo(s * .5, s)
            ..close(),
          _r(const Color(0xFFD7B98E)),
        );
        c.drawLine(o(.3, .9), o(.3, .34), _t(const Color(0xFF558B2F), s * .02));
        for (final (y, g) in const [(.8, -1.1), (.78, 1.1), (.6, -.9)]) {
          _petalo(o(.3, y), .22, .08, g, const Color(0xFF66BB6A));
        }
        for (final (x, y) in const [
          (.24, .34),
          (.34, .3),
          (.3, .42),
          (.38, .4),
        ]) {
          c.drawCircle(o(x, y), s * .035, _r(const Color(0xFF7CB342)));
          for (var i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            c.drawLine(
              o(x, y) + Offset(math.cos(a), math.sin(a)) * s * .035,
              o(x, y) + Offset(math.cos(a), math.sin(a)) * s * .05,
              _t(const Color(0xFF33691E), s * .006),
            );
          }
        }
      default:
        // Una encina en el bosque; los frutos caen al suelo.
        degradado(const Color(0xFF90CAF9), const Color(0xFFE8F5E9));
        c.drawRect(r(0, .78, 1, 1), _r(const Color(0xFF8D9F5A)));
        _rr(.45, .48, .55, .84, .02, const Color(0xFF5D4037));
        _ov(.5, .34, .8, .48, const Color(0xFF2E7D32));
        for (final x in const [.34, .56, .7]) {
          bellota(o(x, .88), .06);
        }
    }
  }

  // ------------------------------------------------------ Plantas (Difícil)

  void planta(String id, int modo) {
    switch (modo) {
      case 0:
        _corte(id);
      case 1:
        _lupaSemillas(id);
      default:
        _habitat(id);
    }
  }

  void _conifera(Offset base, double alto, Color color) {
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, s * alto * .08),
        width: s * alto * .08,
        height: s * alto * .16,
      ),
      _r(const Color(0xFF6D4C41)),
    );
    for (var i = 0; i < 3; i++) {
      final y = base.dy - s * alto * (.12 + i * .26);
      final ancho = s * alto * (.5 - i * .12);
      c.drawPath(
        Path()
          ..moveTo(base.dx - ancho / 2, y)
          ..lineTo(base.dx + ancho / 2, y)
          ..lineTo(base.dx, y - s * alto * .4)
          ..close(),
        _r(color),
      );
    }
  }

  void _corte(String id) {
    switch (id) {
      case 'manzano-flor':
        fondo(const Color(0xFFFFF8E1));
        c.drawCircle(o(.5, .5), s * .36, _r(const Color(0xFFE53935)));
        c.drawCircle(o(.5, .5), s * .33, _r(const Color(0xFFFFF3E0)));
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          final p = o(.5, .5) + Offset(math.cos(a), math.sin(a)) * s * .1;
          c.drawLine(o(.5, .5), p, _t(const Color(0xFFD7CCC8), s * .03));
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(a + math.pi / 2);
          c.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: s * .045,
              height: s * .08,
            ),
            _r(const Color(0xFF4E342E)),
          );
          c.restore();
        }
        _halo(
          Rect.fromCenter(center: o(.5, .5), width: s * .3, height: s * .3),
        );
      case 'trigo-espiga':
        // El grano cortado: la semilla va pegada a la piel que la envuelve.
        fondo(const Color(0xFFFFFDE7));
        final grano = Rect.fromCenter(
          center: o(.5, .52),
          width: s * .46,
          height: s * .7,
        );
        c.drawOval(grano, _r(const Color(0xFFD4A04A)));
        c.drawOval(grano.deflate(s * .03), _r(const Color(0xFFFFFAF0)));
        c.drawOval(
          Rect.fromCenter(center: o(.5, .8), width: s * .14, height: s * .1),
          _r(const Color(0xFFF0C674)),
        );
        c.drawLine(o(.5, .2), o(.5, .74), _t(const Color(0xFFE0C9A6), s * .01));
        _halo(grano);
      case 'pino-pina' || 'abeto-cono':
        // La piña cortada a lo largo: el eje, las escamas de madera y, sobre
        // cada escama, sus semillas sin nada que las envuelva.
        fondo(const Color(0xFFFFF8E1));
        final abeto = id == 'abeto-cono';
        final silueta = Path()
          ..addOval(
            Rect.fromCenter(
              center: o(.5, .52),
              width: s * (abeto ? .44 : .6),
              height: s * (abeto ? .8 : .7),
            ),
          );
        _f(silueta, const Color(0xFF8D6E63));
        c.save();
        c.clipPath(silueta);
        for (var fila = 0; fila < 9; fila++) {
          final y = .12 + fila * .09;
          for (final lado in [-1.0, 1.0]) {
            // Cada escama sale del eje hacia fuera y hacia arriba.
            final escama = Path()
              ..moveTo(s * .5, s * (y + .06))
              ..lineTo(s * (.5 + lado * .36), s * (y - .04))
              ..lineTo(s * (.5 + lado * .36), s * (y + .02))
              ..lineTo(s * .5, s * (y + .1))
              ..close();
            c.drawPath(escama, _r(const Color(0xFFBCAAA4)));
            c.drawPath(escama, _t(const Color(0xFF5D4037), s * .008));
            if (fila > 1 && fila < 8) {
              final semilla = o(.5 + lado * .07, y + .045);
              if (abeto) {
                c.drawOval(
                  Rect.fromCenter(
                    center: semilla + Offset(lado * s * .07, -s * .015),
                    width: s * .1,
                    height: s * .04,
                  ),
                  _r(const Color(0xCCE6C9A0)),
                );
              }
              _f(
                Path()..addOval(
                  Rect.fromCenter(
                    center: semilla,
                    width: s * .06,
                    height: s * .035,
                  ),
                ),
                const Color(0xFFFFE0B2),
                borde: .005,
              );
            }
          }
        }
        c.restore();
        c.drawLine(o(.5, .16), o(.5, .9), _t(const Color(0xFF5D4037), s * .03));
        c.drawPath(silueta, _t(const Color(0xFF4E342E), s * .012));
      case 'enebro-galbulo':
        // Parece una baya, pero dentro hay escamas carnosas soldadas.
        fondo(const Color(0xFFF3E5F5));
        c.drawCircle(o(.5, .52), s * .32, _r(const Color(0xFF5C6BC0)));
        c.drawCircle(o(.5, .52), s * .29, _r(const Color(0xFFC5E1A5)));
        for (var i = 0; i < 3; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 3;
          c.drawLine(
            o(.5, .52),
            o(.5, .52) + Offset(math.cos(a), math.sin(a)) * s * .29,
            _t(const Color(0xFF7986CB), s * .012),
          );
          final p =
              o(.5, .52) +
              Offset(math.cos(a + math.pi / 3), math.sin(a + math.pi / 3)) *
                  s *
                  .12;
          c.drawOval(
            Rect.fromCenter(center: p, width: s * .07, height: s * .1),
            _r(const Color(0xFF8D6E63)),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.5, .52), width: s * .5, height: s * .5),
        );
      case 'helecho-soros':
        // La hoja del helecho, por debajo: filas de puntitos marrones.
        degradado(const Color(0xFFE8F5E9), const Color(0xFFC8E6C9));
        c.drawLine(o(.5, .95), o(.5, .08), _t(_verdeOscuro, s * .02));
        for (var i = 0; i < 6; i++) {
          final y = .2 + i * .12;
          final largo = .34 - (i - 2.5).abs() * .03;
          for (final lado in [-1.0, 1.0]) {
            final hojita = Path()
              ..moveTo(s * .5, s * y)
              ..quadraticBezierTo(
                s * (.5 + lado * largo * .6),
                s * (y - .06),
                s * (.5 + lado * largo),
                s * (y - .02),
              )
              ..quadraticBezierTo(
                s * (.5 + lado * largo * .6),
                s * (y + .05),
                s * .5,
                s * (y + .02),
              )
              ..close();
            c.drawPath(hojita, _r(const Color(0xFF66BB6A)));
            c.drawPath(hojita, _t(_verdeOscuro, s * .006));
            for (var k = 1; k <= 3; k++) {
              c.drawCircle(
                o(.5 + lado * largo * k * .24, y - .005),
                s * .016,
                _r(const Color(0xFF8D6E63)),
              );
            }
          }
        }
        _halo(
          Rect.fromCenter(center: o(.66, .43), width: s * .3, height: s * .1),
        );
      default:
        // Musgo: una alfombra de plantitas con hojitas y, en lo alto de
        // unos pelos, sus cápsulas de esporas.
        fondo(const Color(0xFFECEFF1));
        c.drawOval(r(-.05, .68, 1.05, 1.15), _r(const Color(0xFF8D6E63)));
        for (var i = 0; i < 9; i++) {
          final x = .1 + i * .1;
          c.drawLine(
            o(x, .78),
            o(x, .62),
            _t(const Color(0xFF558B2F), s * .02),
          );
          for (var k = 0; k < 3; k++) {
            final y = .64 + k * .05;
            for (final lado in [-1.0, 1.0]) {
              c.drawLine(
                o(x, y),
                o(x + lado * .035, y - .03),
                _t(const Color(0xFF7CB342), s * .012),
              );
            }
          }
        }
        for (var i = 0; i < 4; i++) {
          final x = .24 + i * .17;
          final alto = .3 + (i % 2) * .08;
          final arriba = o(x + .03, .62 - alto);
          c.drawLine(o(x, .62), arriba, _t(const Color(0xFFA1887F), s * .012));
          c.drawOval(
            Rect.fromCenter(center: arriba, width: s * .06, height: s * .1),
            _r(const Color(0xFF8D6E63)),
          );
          c.drawOval(
            Rect.fromCenter(
              center: arriba - Offset(0, s * .055),
              width: s * .05,
              height: s * .03,
            ),
            _r(const Color(0xFFBCAAA4)),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.44, .24), width: s * .14, height: s * .2),
        );
    }
  }

  void _lupaSemillas(String id) {
    switch (grupoPlanta(id)) {
      case 'angiosperma':
        if (id == 'trigo-espiga') {
          // Flores sin pétalos: estambres colgando y el polen al viento.
          fondo(const Color(0xFFFFFDE7));
          c.drawLine(
            o(.5, .95),
            o(.5, .1),
            _t(const Color(0xFFC8A04A), s * .02),
          );
          for (var i = 0; i < 4; i++) {
            final y = .22 + i * .17;
            for (final lado in [-1, 1]) {
              c.drawOval(
                Rect.fromCenter(
                  center: o(.5 + lado * .08, y),
                  width: s * .12,
                  height: s * .14,
                ),
                _r(const Color(0xFFE6C36A)),
              );
              c.drawLine(
                o(.5 + lado * .12, y + .04),
                o(.5 + lado * .2, y + .1),
                _t(const Color(0xFFBDBDBD), s * .006),
              );
              c.drawOval(
                Rect.fromCenter(
                  center: o(.5 + lado * .2, y + .12),
                  width: s * .03,
                  height: s * .05,
                ),
                _r(_amarillo),
              );
            }
          }
          return;
        }
        // La flor del manzano cortada: los óvulos, encerrados en el ovario.
        fondo(const Color(0xFFFCE4EC));
        for (final lado in [-1, 1]) {
          _petalo(o(.5 + lado * .06, .62), .4, .13, lado * .7, _rosa);
        }
        final ovario = Rect.fromCenter(
          center: o(.5, .66),
          width: s * .26,
          height: s * .22,
        );
        c.drawOval(ovario, _r(const Color(0xFFAED581)));
        c.drawOval(ovario, _t(_verdeOscuro, s * .014));
        for (final (x, y) in const [(.45, .64), (.55, .64), (.5, .7)]) {
          c.drawCircle(o(x, y), s * .025, _r(const Color(0xFFFFF8E1)));
        }
        c.drawLine(
          o(.5, .55),
          o(.5, .34),
          _t(const Color(0xFF8BC34A), s * .02),
        );
        _halo(ovario);
      case 'gimnosperma':
        if (id == 'enebro-galbulo') {
          // El gálbulo entero: tres escamas blandas soldadas, que se notan
          // por la costura en forma de Y.
          fondo(const Color(0xFFF3E5F5));
          final centro = o(.5, .52);
          c.drawCircle(centro, s * .3, _r(const Color(0xFF5C6BC0)));
          c.drawCircle(
            centro - Offset(s * .1, s * .1),
            s * .08,
            _r(const Color(0x55FFFFFF)),
          );
          for (var i = 0; i < 3; i++) {
            final a = -math.pi / 2 + i * 2 * math.pi / 3;
            c.drawLine(
              centro,
              centro + Offset(math.cos(a), math.sin(a)) * s * .2,
              _t(const Color(0xFF283593), s * .016),
            );
            final bulto =
                centro +
                Offset(math.cos(a + math.pi / 3), math.sin(a + math.pi / 3)) *
                    s *
                    .14;
            c.drawCircle(bulto, s * .07, _r(const Color(0x225C6BC0)));
          }
          c.drawLine(
            o(.5, .22),
            o(.5, .12),
            _t(const Color(0xFF6D4C41), s * .02),
          );
          for (final lado in [-1.0, 1.0]) {
            c.drawLine(
              o(.5, .16),
              o(.5 + lado * .14, .08),
              _t(const Color(0xFF2E7D32), s * .014),
            );
          }
          _halo(Rect.fromCenter(center: centro, width: s * .3, height: s * .3));
          return;
        }
        // Una escama de la piña, de cerca, con sus dos semillas encima, al
        // descubierto (las del abeto, con su ala).
        fondo(const Color(0xFFFFF8E1));
        final escama = Path()
          ..moveTo(s * .44, s * .9)
          ..lineTo(s * .18, s * .36)
          ..quadraticBezierTo(s * .5, s * .14, s * .82, s * .36)
          ..lineTo(s * .56, s * .9)
          ..close();
        c.drawPath(escama, _r(const Color(0xFFA1887F)));
        c.drawPath(escama, _t(const Color(0xFF4E342E), s * .012));
        // El rombo de la punta, la parte que se ve desde fuera de la piña.
        c.drawPath(
          Path()
            ..moveTo(s * .5, s * .22)
            ..lineTo(s * .6, s * .29)
            ..lineTo(s * .5, s * .36)
            ..lineTo(s * .4, s * .29)
            ..close(),
          _r(const Color(0xFF8D6E63)),
        );
        for (final dx in [-.12, .12]) {
          final semilla = o(.5 + dx, .56);
          if (id == 'abeto-cono') {
            c.drawOval(
              Rect.fromCenter(
                center: semilla + Offset(s * dx * .6, -s * .12),
                width: s * .12,
                height: s * .2,
              ),
              _r(const Color(0xBBD7A86E)),
            );
          }
          c.drawOval(
            Rect.fromCenter(center: semilla, width: s * .14, height: s * .2),
            _r(const Color(0xFFFFE0B2)),
          );
          c.drawOval(
            Rect.fromCenter(center: semilla, width: s * .14, height: s * .2),
            _t(const Color(0xFF6D4C41), s * .012),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.5, .56), width: s * .44, height: s * .26),
        );
      default:
        if (id == 'musgo-capsula') {
          // La cápsula del musgo, abierta: se le cae la tapa y salen las
          // esporas como polvo.
          fondo(const Color(0xFFF1F8E9));
          c.drawLine(o(.5, 1), o(.5, .6), _t(const Color(0xFFA1887F), s * .03));
          final capsula = Rect.fromCenter(
            center: o(.5, .48),
            width: s * .24,
            height: s * .3,
          );
          c.drawOval(capsula, _r(const Color(0xFF8D6E63)));
          c.drawOval(capsula, _t(const Color(0xFF4E342E), s * .012));
          for (var i = 0; i < 7; i++) {
            final x = .41 + i * .03;
            c.drawLine(
              o(x, .35),
              o(x, .31),
              _t(const Color(0xFF4E342E), s * .012),
            );
          }
          // La tapa, ya suelta, a un lado.
          c.save();
          c.translate(s * .76, s * .3);
          c.rotate(.5);
          _f(
            Path()
              ..moveTo(-s * .07, s * .02)
              ..quadraticBezierTo(0, -s * .1, s * .07, s * .02)
              ..close(),
            const Color(0xFFBCAAA4),
          );
          c.restore();
          for (var i = 0; i < 26; i++) {
            final a = -math.pi / 2 + (i - 13) * .09;
            final d = .06 + (i * 7 % 5) * .035;
            c.drawCircle(
              o(.5, .32) + Offset(math.cos(a), math.sin(a)) * s * d,
              s * .01,
              _r(const Color(0xFF6D4C41)),
            );
          }
          _halo(capsula);
          return;
        }
        // Un trozo de hoja del helecho, de cerca: cada punto marrón es un
        // montoncito de saquitos que sueltan esporas.
        fondo(const Color(0xFFF1F8E9));
        final hoja = Path()
          ..moveTo(0, s * .95)
          ..quadraticBezierTo(s * .1, s * .5, s * .5, s * .48)
          ..quadraticBezierTo(s * .9, s * .5, s, s * .95)
          ..close();
        c.drawPath(hoja, _r(const Color(0xFF66BB6A)));
        c.drawLine(o(.5, .5), o(.5, 1), _t(_verdeOscuro, s * .014));
        for (final (x, y) in const [
          (.28, .7),
          (.72, .7),
          (.4, .86),
          (.6, .86),
        ]) {
          c.drawCircle(o(x, y), s * .07, _r(const Color(0xFF8D6E63)));
          for (var i = 0; i < 7; i++) {
            final a = i * 2 * math.pi / 7;
            c.drawCircle(
              o(x, y) + Offset(math.cos(a), math.sin(a)) * s * .045,
              s * .018,
              _r(const Color(0xFF5D4037)),
            );
          }
        }
        // Uno se abre y suelta sus esporas.
        for (var i = 0; i < 22; i++) {
          final a = -math.pi / 2 + (i - 11) * .1;
          final d = .08 + (i * 7 % 5) * .05;
          c.drawCircle(
            o(.28, .62) + Offset(math.cos(a), math.sin(a)) * s * d,
            s * .009,
            _r(const Color(0xFF6D4C41)),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.28, .7), width: s * .18, height: s * .18),
        );
    }
  }

  void _habitat(String id) {
    switch (id) {
      case 'helecho-soros':
        // Suelo húmedo a la sombra de los árboles.
        degradado(const Color(0xFF2E7D32), const Color(0xFF1B5E20));
        for (final x in const [.12, .86]) {
          _rr(x - .05, 0, x + .05, .8, .02, const Color(0xFF4E342E));
        }
        c.drawRect(r(0, .8, 1, 1), _r(const Color(0xFF4E342E)));
        for (final g in [-.8, 0.0, .8]) {
          c.save();
          c.translate(s * .5, s * .84);
          c.rotate(g * .9);
          c.drawLine(
            Offset.zero,
            Offset(0, -s * .5),
            _t(_verdeOscuro, s * .012),
          );
          for (var k = 1; k < 9; k++) {
            final y = -s * .055 * k;
            final largo = s * (.1 - k * .009);
            for (final lado in [-1.0, 1.0]) {
              c.drawLine(
                Offset(0, y),
                Offset(lado * largo, y - s * .02),
                _t(const Color(0xFF66BB6A), s * .014),
              );
            }
          }
          c.restore();
        }
        for (final (x, y) in const [(.24, .22), (.7, .14), (.8, .4)]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .025, height: s * .04),
            _r(const Color(0xFFB3E5FC)),
          );
        }
      case 'musgo-capsula':
        // Una piedra húmeda a la sombra, cubierta por una alfombra verde.
        degradado(const Color(0xFF388E3C), const Color(0xFF1B5E20));
        c.drawRect(r(0, .78, 1, 1), _r(const Color(0xFF4E342E)));
        _ov(.5, .74, .8, .46, const Color(0xFF90A4AE));
        c.drawPath(
          Path()
            ..moveTo(s * .14, s * .7)
            ..quadraticBezierTo(s * .5, s * .38, s * .86, s * .7)
            ..quadraticBezierTo(s * .5, s * .6, s * .14, s * .7)
            ..close(),
          _r(const Color(0xFF8BC34A)),
        );
        for (var i = 0; i < 6; i++) {
          final x = .28 + i * .09;
          final base = o(x, .6 - (i == 0 || i == 5 ? -.04 : 0));
          final punta = base - Offset(-s * .01, s * .14);
          c.drawLine(base, punta, _t(const Color(0xFF8D6E63), s * .006));
          _ov(punta.dx / s, punta.dy / s, .02, .035, const Color(0xFF8D6E63));
        }
        for (final (x, y) in const [(.2, .2), (.5, .12), (.78, .26)]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .025, height: s * .04),
            _r(const Color(0xFFB3E5FC)),
          );
        }
      case 'trigo-espiga':
        degradado(const Color(0xFF90CAF9), const Color(0xFFFFF59D));
        c.drawCircle(o(.8, .2), s * .08, _r(_amarillo));
        c.drawRect(r(0, .62, 1, 1), _r(const Color(0xFFE6C36A)));
        for (var i = 0; i < 9; i++) {
          final x = .08 + i * .105;
          c.drawLine(
            o(x, .9),
            o(x + .02, .5),
            _t(const Color(0xFFC8A04A), s * .012),
          );
          c.drawOval(
            Rect.fromCenter(
              center: o(x + .02, .46),
              width: s * .04,
              height: s * .1,
            ),
            _r(const Color(0xFFD4A04A)),
          );
        }
      case 'manzano-flor':
        degradado(const Color(0xFFB3E5FC), const Color(0xFFDCEDC8));
        c.drawRect(r(0, .78, 1, 1), _r(const Color(0xFF9CCC65)));
        c.drawRect(r(.46, .5, .54, .82), _r(const Color(0xFF6D4C41)));
        c.drawCircle(o(.5, .38), s * .24, _r(const Color(0xFF66BB6A)));
        for (final (x, y) in const [
          (.4, .34),
          (.58, .3),
          (.52, .46),
          (.64, .42),
        ]) {
          c.drawCircle(o(x, y), s * .035, _r(const Color(0xFFE53935)));
        }
        _abeja(o(.2, .3), .8);
      case 'abeto-cono':
        degradado(const Color(0xFF90CAF9), const Color(0xFFE3F2FD));
        c.drawPath(
          Path()
            ..moveTo(0, s * .8)
            ..lineTo(s * .45, s * .2)
            ..lineTo(s, s * .8)
            ..close(),
          _r(const Color(0xFF90A4AE)),
        );
        c.drawPath(
          Path()
            ..moveTo(s * .33, s * .36)
            ..lineTo(s * .45, s * .2)
            ..lineTo(s * .57, s * .36)
            ..close(),
          _r(Colors.white),
        );
        c.drawRect(r(0, .8, 1, 1), _r(Colors.white));
        for (final x in [.2, .5, .78]) {
          _conifera(o(x, .9), .4, const Color(0xFF1B5E20));
        }
      default:
        // Pino y enebro: ladera soleada y seca.
        degradado(const Color(0xFF81D4FA), const Color(0xFFFFF3E0));
        c.drawCircle(o(.8, .2), s * .08, _r(_amarillo));
        c.drawPath(
          Path()
            ..moveTo(0, s * .7)
            ..quadraticBezierTo(s * .5, s * .5, s, s * .74)
            ..lineTo(s, s)
            ..lineTo(0, s)
            ..close(),
          _r(const Color(0xFFD7B98E)),
        );
        for (final (x, y) in const [(.3, .82), (.7, .86)]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .1, height: s * .05),
            _r(const Color(0xFFA1887F)),
          );
        }
        if (id == 'enebro-galbulo') {
          _f(
            _poligono([(.5, .3), (.7, .76), (.3, .76)]),
            const Color(0xFF558B2F),
          );
          final aguja = _t(const Color(0xFF33691E), s * .006);
          for (var i = 0; i < 14; i++) {
            final y = .38 + i * .027;
            final ancho = (y - .3) * .4;
            c.drawLine(o(.5 - ancho, y), o(.5 - ancho - .03, y - .02), aguja);
            c.drawLine(o(.5 + ancho, y), o(.5 + ancho + .03, y - .02), aguja);
          }
          for (final (x, y) in const [(.46, .52), (.56, .64)]) {
            c.drawCircle(o(x, y), s * .022, _r(const Color(0xFF5C6BC0)));
          }
        } else {
          c.drawRect(r(.47, .4, .53, .74), _r(const Color(0xFF6D4C41)));
          c.drawOval(r(.22, .2, .78, .46), _r(const Color(0xFF2E7D32)));
        }
    }
  }
}
