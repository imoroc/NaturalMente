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

  // Tres pruebas: el ventilador, el río y un animal que pasa. Cada escena
  // enseña lo que le ocurre a la semilla (se aleja o se queda donde está),
  // sin marcas ni flechas: quien juega compara las tres y razona cómo viaja.

  /// Tamaño de cada semilla en las escenas, para que se vean parecidas.
  double _tam(String id) => switch (id) {
    'coco-costa' || 'nenufar-semilla' => .9,
    'cereza-pajaro' || 'cadillo-pelo' => .8,
    'bellota-ardilla' => .85,
    'samara-arce' => .55,
    _ => .62,
  };

  /// Cuánto baja la semilla por debajo de su centro, para apoyarla.
  double _base(String id) => switch (id) {
    'diente-leon' => .19,
    'samara-arce' => .05,
    'coco-costa' || 'bellota-ardilla' => .16,
    'nenufar-semilla' => .12,
    'cereza-pajaro' => .13,
    _ => .17,
  };

  /// Dibuja en unidades propias (0 a 1) colocadas en [centro] y a escala
  /// [t]; [dibujo] recibe el grosor del contorno en esas unidades.
  void _pieza(Offset centro, double t, void Function(double borde) dibujo) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.scale(s * t);
    dibujo(.009 / (s * t));
    c.restore();
  }

  /// Lo mismo que [dibujo], pero transparente: un momento anterior del viaje.
  void _fantasma(double opacidad, void Function() dibujo) {
    c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, opacidad));
    dibujo();
    c.restore();
  }

  /// La semilla de cada reto, con contorno. [t] es la escala y [giro], la
  /// inclinación.
  void semilla(String id, Offset centro, double t, {double giro = 0}) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    c.translate(-centro.dx, -centro.dy);
    _pieza(centro, t, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      switch (id) {
        case 'diente-leon':
          // Vilano: la semilla abajo, un pico largo y el penacho arriba.
          const arriba = Offset(0, -.12);
          c.drawCircle(arriba, .17, _r(const Color(0x55FFFFFF)));
          for (var i = 0; i < 17; i++) {
            final a = math.pi + .12 + i * (math.pi - .24) / 16;
            final fin = arriba + Offset(math.cos(a), math.sin(a)) * .19;
            c.drawLine(arriba, fin, _t(const Color(0xFF90A4AE), .006));
            for (final d in const [-.5, 0.0, .5]) {
              c.drawLine(
                fin,
                fin + Offset(math.cos(a + d), math.sin(a + d)) * .03,
                _t(const Color(0xFFB0BEC5), .004),
              );
            }
          }
          c.drawLine(
            arriba,
            const Offset(0, .07),
            _t(const Color(0xFFA1887F), .008),
          );
          _f(
            Path()..addOval(
              Rect.fromCenter(
                center: const Offset(0, .12),
                width: .045,
                height: .14,
              ),
            ),
            const Color(0xFF8D6E63),
            borde: b * .7,
          );
        case 'samara-arce':
          for (final lado in const [-1.0, 1.0]) {
            c.save();
            c.rotate(lado * .55);
            final ala = Path()
              ..moveTo(-.03, -.02)
              ..cubicTo(-.1, -.16, -.07, -.34, .01, -.4)
              ..cubicTo(.1, -.34, .08, -.14, .04, -.02)
              ..close();
            _f(ala, const Color(0xFFE6C07B), borde: b);
            for (var v = 0; v < 4; v++) {
              c.drawLine(
                const Offset(-.01, -.05),
                Offset(-.04 + v * .03, -.33 + v * .02),
                _t(const Color(0x99A1887F), .007),
              );
            }
            _f(
              Path()..addOval(
                Rect.fromCenter(
                  center: const Offset(0, -.01),
                  width: .1,
                  height: .08,
                ),
              ),
              const Color(0xFFA1887F),
              borde: b,
            );
            c.restore();
          }
        case 'coco-costa':
          final casco = Path()
            ..moveTo(0, -.17)
            ..cubicTo(.15, -.16, .2, .04, .12, .13)
            ..cubicTo(.06, .18, -.06, .18, -.12, .13)
            ..cubicTo(-.2, .04, -.15, -.16, 0, -.17)
            ..close();
          c.drawPath(casco, _r(const Color(0xFF9C7449)));
          c.save();
          c.clipPath(casco);
          for (var i = -5; i <= 5; i++) {
            c.drawLine(
              Offset(i * .025, -.18),
              Offset(i * .04, .18),
              _t(const Color(0x665D4037), .008),
            );
          }
          c.drawOval(
            Rect.fromCenter(
              center: const Offset(-.06, -.07),
              width: .08,
              height: .05,
            ),
            _r(const Color(0x40FFFFFF)),
          );
          c.restore();
          c.drawPath(casco, _t(linea, b));
        case 'nenufar-semilla':
          // La semilla va envuelta en una bolsita esponjosa llena de aire.
          _f(
            Path()..addOval(
              Rect.fromCenter(center: Offset.zero, width: .3, height: .23),
            ),
            const Color(0xEEE8F5E9),
            borde: b,
          );
          for (final (x, y, rr) in const [
            (-.09, -.03, .025),
            (.08, .03, .022),
            (-.04, .06, .018),
            (.06, -.06, .02),
            (.11, -.01, .014),
          ]) {
            c.drawCircle(Offset(x, y), rr, _r(Colors.white));
            c.drawCircle(Offset(x, y), rr, _t(const Color(0xFF64B5F6), .006));
          }
          _f(
            Path()..addOval(
              Rect.fromCenter(center: Offset.zero, width: .09, height: .07),
            ),
            const Color(0xFF558B2F),
            borde: b * .8,
          );
        case 'cereza-pajaro':
          c.drawPath(
            Path()
              ..moveTo(0, -.1)
              ..quadraticBezierTo(-.01, -.24, .08, -.32),
            _t(const Color(0xFF558B2F), .022),
          );
          _f(
            Path()
              ..moveTo(.08, -.31)
              ..quadraticBezierTo(.16, -.38, .24, -.33)
              ..quadraticBezierTo(.16, -.26, .08, -.31)
              ..close(),
            const Color(0xFF66BB6A),
            borde: b * .8,
          );
          _f(
            Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .13)),
            const Color(0xFFC62828),
            borde: b,
          );
          c.drawOval(
            Rect.fromCenter(
              center: const Offset(-.05, -.05),
              width: .05,
              height: .035,
            ),
            _r(const Color(0x99FFFFFF)),
          );
        case 'cadillo-pelo':
          for (var i = 0; i < 18; i++) {
            final a = i * math.pi / 9;
            final d = Offset(math.cos(a), math.sin(a));
            final punta = d * .17;
            for (final (color, ancho) in [
              (linea, .022),
              (const Color(0xFF7C9A3E), .011),
            ]) {
              c.drawLine(d * .08, punta, _t(color, ancho));
              // La punta en gancho, como el velcro.
              c.drawArc(
                Rect.fromCircle(center: punta + d * -.012, radius: .022),
                a - .4,
                math.pi * .9,
                false,
                _t(color, ancho * .8),
              );
            }
          }
          _f(
            Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .1)),
            const Color(0xFF8FA84E),
            borde: b,
          );
        default:
          // Bellota con su capuchón.
          _f(
            Path()..addOval(
              Rect.fromCenter(
                center: const Offset(0, .04),
                width: .17,
                height: .24,
              ),
            ),
            const Color(0xFFC0A27B),
            borde: b,
          );
          _f(
            Path()
              ..moveTo(-.105, -.03)
              ..quadraticBezierTo(-.1, -.12, 0, -.13)
              ..quadraticBezierTo(.1, -.12, .105, -.03)
              ..quadraticBezierTo(0, -.0, -.105, -.03)
              ..close(),
            const Color(0xFF6D4C41),
            borde: b,
          );
          for (var x = -.07; x <= .07; x += .035) {
            c.drawCircle(Offset(x, -.06), .008, _r(const Color(0xFF4E342E)));
          }
          c.drawLine(
            const Offset(0, -.13),
            const Offset(.02, -.17),
            _t(const Color(0xFF5D4037), .02),
          );
          c.drawOval(
            Rect.fromCenter(
              center: const Offset(-.04, .04),
              width: .03,
              height: .08,
            ),
            _r(const Color(0x40FFFFFF)),
          );
      }
    });
    c.restore();
  }

  void viaje(String id, int modo) {
    switch (modo) {
      case 0:
        _pruebaViento(id);
      case 1:
        _pruebaAgua(id);
      default:
        _pruebaAnimal(id);
    }
  }

  void _nube(double x, double y, double t) {
    const bolas = [(-.09, .02, .055), (0.0, -.02, .075), (.09, .02, .055)];
    for (final (dx, dy, rr) in bolas) {
      c.drawCircle(
        o(x + dx * t, y + dy * t),
        s * rr * t,
        _t(const Color(0x40455A64), s * .014),
      );
    }
    for (final (dx, dy, rr) in bolas) {
      c.drawCircle(o(x + dx * t, y + dy * t), s * rr * t, _r(Colors.white));
    }
  }

  void _ventilador(Offset centro) {
    const radio = .14;
    _pieza(centro, 1, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      // Pie y base.
      c.drawLine(const Offset(0, .1), const Offset(0, .34), _t(linea, .04));
      c.drawLine(
        const Offset(0, .1),
        const Offset(0, .34),
        _t(const Color(0xFF90A4AE), .024),
      );
      _f(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(-.1, .32, .1, .37),
            const Radius.circular(.025),
          ),
        ),
        const Color(0xFF78909C),
        borde: b,
      );
      // Aspas detrás de la rejilla.
      c.drawCircle(Offset.zero, radio, _r(const Color(0xFFE3F2FD)));
      for (var i = 0; i < 3; i++) {
        c.save();
        c.rotate(i * 2 * math.pi / 3 + .3);
        _f(
          Path()
            ..moveTo(0, 0)
            ..cubicTo(.04, -.06, .12, -.05, .125, .0)
            ..cubicTo(.11, .05, .04, .04, 0, 0)
            ..close(),
          const Color(0xFF4FC3F7),
          borde: b * .7,
        );
        c.restore();
      }
      final rejilla = _t(const Color(0xAA546E7A), .005);
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8;
        final d = Offset(math.cos(a), math.sin(a));
        c.drawLine(d * .03, d * radio, rejilla);
      }
      c.drawCircle(Offset.zero, radio * .55, rejilla);
      c.drawCircle(Offset.zero, radio, _t(linea, .03));
      c.drawCircle(Offset.zero, radio, _t(const Color(0xFFB0BEC5), .016));
      _f(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .03)),
        const Color(0xFF607D8B),
        borde: b,
      );
    });
  }

  void _pruebaViento(String id) {
    degradado(const Color(0xFF9FD8F5), const Color(0xFFE6F5FC));
    _nube(.5, .13, .8);
    _f(
      Path()
        ..moveTo(-s * .02, s * .8)
        ..quadraticBezierTo(s * .5, s * .72, s * 1.02, s * .78)
        ..lineTo(s * 1.02, s * 1.02)
        ..lineTo(-s * .02, s * 1.02)
        ..close(),
      const Color(0xFFA5D46A),
    );
    for (final (x, y) in const [(.1, .8), (.5, .76), (.9, .78)]) {
      hierba(o(x, y), .05);
    }
    _ventilador(o(.2, .44));
    // El aire que sale del ventilador: igual en todas las pruebas.
    for (final (y, fin) in const [
      (.32, .88),
      (.42, .95),
      (.52, .95),
      (.62, .9),
    ]) {
      final aire = Path()
        ..moveTo(s * .37, s * y)
        ..cubicTo(
          s * .5,
          s * (y - .05),
          s * .64,
          s * (y + .05),
          s * fin,
          s * (y - .02),
        );
      c.drawPath(
        aire,
        _t(const Color(0x5529B6F6), s * .03)..strokeCap = StrokeCap.round,
      );
      c.drawPath(
        aire,
        _t(const Color(0xE6FFFFFF), s * .012)..strokeCap = StrokeCap.round,
      );
    }
    final t = _tam(id);
    if (viajeSemilla(id) == 'viento') {
      // El aire se la lleva: tres momentos del vuelo.
      const vuelo = [(.44, .66), (.6, .48), (.76, .32)];
      for (var i = 0; i < 3; i++) {
        final (x, y) = vuelo[i];
        void pinta() => semilla(
          id,
          o(x, y),
          t * (i == 2 ? .9 : .75),
          giro: id == 'samara-arce' ? i * 1.4 : -.25 + i * .12,
        );
        if (i < 2) {
          _fantasma(.25 + i * .2, pinta);
        } else {
          pinta();
        }
      }
    } else {
      // El aire pasa por encima y la semilla sigue en el suelo.
      ovalo(.66, .765, .2 * t, .03, const Color(0x33000000));
      semilla(id, o(.66, .765 - _base(id) * t * .9), t * .9);
    }
  }

  void _pruebaAgua(String id) {
    degradado(const Color(0xFFB3E5FC), const Color(0xFFE6F5FC));
    const superficie = .42;
    // El río, visto de lado: arriba el aire y abajo el agua.
    final agua = r(0, superficie, 1, 1);
    c.drawRect(
      agua,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF81D4FA), Color(0xFF29B6F6)],
        ).createShader(agua),
    );
    // Orilla con hierba a la izquierda.
    _f(
      _poligono([(-.02, .3), (.2, .3), (.3, .52), (-.02, .58)]),
      const Color(0xFF8D6E63),
    );
    _f(
      _poligono([(-.02, .27), (.21, .27), (.22, .31), (-.02, .31)]),
      const Color(0xFF7CB342),
    );
    hierba(o(.08, .28), .07);
    hierba(o(.17, .28), .05);
    // Fondo del río con piedras.
    _f(
      Path()
        ..moveTo(-s * .02, s * .87)
        ..quadraticBezierTo(s * .5, s * .82, s * 1.02, s * .86)
        ..lineTo(s * 1.02, s * 1.02)
        ..lineTo(-s * .02, s * 1.02)
        ..close(),
      const Color(0xFFD7B98E),
    );
    for (final (x, y, w) in const [(.3, .88, .08), (.8, .87, .1)]) {
      _ov(x, y, w, w * .55, const Color(0xFFB0BEC5));
    }
    // La corriente.
    for (final (x, y) in const [(.4, .58), (.66, .66), (.3, .74), (.72, .52)]) {
      c.drawPath(
        Path()
          ..moveTo(s * x, s * y)
          ..quadraticBezierTo(s * (x + .05), s * (y - .02), s * (x + .1), s * y)
          ..quadraticBezierTo(
            s * (x + .15),
            s * (y + .02),
            s * (x + .2),
            s * y,
          ),
        _t(const Color(0x88FFFFFF), s * .01)..strokeCap = StrokeCap.round,
      );
    }
    c.drawLine(
      o(.25, superficie),
      o(1, superficie),
      _t(const Color(0xCCFFFFFF), s * .012),
    );
    final t = _tam(id) * .95;
    void ondas(double x) {
      for (final w in const [.2, .3]) {
        c.drawOval(
          Rect.fromCenter(
            center: o(x, superficie),
            width: s * w,
            height: s * .035,
          ),
          _t(const Color(0xBBFFFFFF), s * .008),
        );
      }
    }

    if (viajeSemilla(id) == 'agua') {
      // Se queda arriba y la corriente se la lleva río abajo.
      _fantasma(.3, () => semilla(id, o(.42, superficie - .01), t * .85));
      ondas(.74);
      // La parte de abajo queda bajo el agua: se tiñe solo la semilla.
      c.saveLayer(null, Paint());
      semilla(id, o(.74, superficie - .01), t * .85);
      c.drawRect(
        r(0, superficie + .004, 1, 1),
        Paint()
          ..color = const Color(0x8881D4FA)
          ..blendMode = BlendMode.srcATop,
      );
      c.restore();
    } else {
      // Cae al agua y baja hasta el fondo.
      ondas(.42);
      _fantasma(.3, () => semilla(id, o(.46, .58), t));
      for (final (x, y, rr) in const [
        (.6, .7, .012),
        (.57, .62, .016),
        (.61, .54, .01),
      ]) {
        c.drawCircle(o(x, y), s * rr, _r(const Color(0x55FFFFFF)));
        c.drawCircle(o(x, y), s * rr, _t(Colors.white, s * .005));
      }
      semilla(id, o(.56, .845 - _base(id) * t), t);
    }
  }

  void _pruebaAnimal(String id) {
    if (id == 'cereza-pajaro') {
      _mirloCereza();
      return;
    }
    if (id == 'bellota-ardilla') {
      _ardillaBellota();
      return;
    }
    // Un zorro pasa rozando la semilla.
    degradado(const Color(0xFFDDF1FB), const Color(0xFFF1F8E9));
    _f(
      Path()
        ..moveTo(-s * .02, s * .76)
        ..quadraticBezierTo(s * .5, s * .72, s * 1.02, s * .76)
        ..lineTo(s * 1.02, s * 1.02)
        ..lineTo(-s * .02, s * 1.02)
        ..close(),
      const Color(0xFFA5D46A),
    );
    hierba(o(.08, .76), .07);
    hierba(o(.93, .76), .06);
    if (viajeSemilla(id) == 'animal') {
      _zorro(o(.54, .59), .66);
      // Se queda enganchada al pelo y se va con el zorro.
      semilla(id, o(.46, .58), .32);
      semilla(id, o(.28, .51), .3);
    } else {
      // El zorro sigue su camino y la semilla se queda atrás, en el suelo.
      _zorro(o(.56, .59), .66);
      final t = _tam(id) * .6;
      semilla(
        id,
        o(.2, .745 - (id == 'diente-leon' ? .02 : _base(id) * t)),
        t,
        giro: id == 'diente-leon' ? -1.3 : 0,
      );
    }
  }

  /// Zorro de perfil, mirando a la derecha.
  void _zorro(Offset centro, double t) {
    const naranja = Color(0xFFE8792B);
    const crema = Color(0xFFFFF3E0);
    const pata = Color(0xFF5D4037);
    _pieza(centro, t, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      void extremidad(Offset a, Offset z, Color color) {
        c.drawLine(a, z, _t(linea, .06)..strokeCap = StrokeCap.round);
        c.drawLine(a, z, _t(color, .042)..strokeCap = StrokeCap.round);
      }

      // Patas del otro lado, más oscuras.
      extremidad(const Offset(-.2, .02), const Offset(-.25, .22), _tintaDieta);
      extremidad(const Offset(.2, .02), const Offset(.17, .22), _tintaDieta);
      // Cola espesa con la punta blanca.
      final cola = Path()
        ..moveTo(-.22, -.07)
        ..cubicTo(-.34, -.06, -.46, -.1, -.52, -.26)
        ..cubicTo(-.58, -.1, -.42, .08, -.2, .06)
        ..close();
      c.drawPath(cola, _r(naranja));
      c.save();
      c.clipPath(cola);
      c.drawCircle(const Offset(-.53, -.2), .09, _r(crema));
      c.restore();
      c.drawPath(cola, _t(linea, b));
      // Cuerpo con la tripa clara.
      final cuerpo = Path()
        ..addOval(
          Rect.fromCenter(
            center: const Offset(0, -.02),
            width: .52,
            height: .22,
          ),
        );
      c.drawPath(cuerpo, _r(naranja));
      c.save();
      c.clipPath(cuerpo);
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(.04, .09),
          width: .46,
          height: .12,
        ),
        _r(crema),
      );
      c.restore();
      c.drawPath(cuerpo, _t(linea, b));
      // Patas de este lado: una hacia delante y otra hacia atrás.
      extremidad(const Offset(-.14, .04), const Offset(-.09, .22), pata);
      extremidad(const Offset(.16, .04), const Offset(.25, .21), pata);
      // Cuello y cabeza.
      _f(
        Path()
          ..moveTo(.14, -.1)
          ..quadraticBezierTo(.22, -.22, .32, -.24)
          ..lineTo(.34, -.06)
          ..quadraticBezierTo(.26, .02, .18, .04)
          ..close(),
        naranja,
        borde: b,
      );
      for (final (x0, x1, x2) in const [(.25, .27, .32), (.31, .37, .38)]) {
        _f(
          Path()
            ..moveTo(x0, -.22)
            ..lineTo(x1, -.37)
            ..lineTo(x2, -.23)
            ..close(),
          naranja,
          borde: b,
        );
        _f(
          Path()
            ..moveTo(x0 + (x1 - x0) * .5, -.3)
            ..lineTo(x1, -.37)
            ..lineTo(x1 + (x2 - x1) * .5, -.3)
            ..close(),
          _tintaDieta,
          borde: b * .5,
        );
      }
      final cabeza = Path()
        ..moveTo(.22, -.17)
        ..quadraticBezierTo(.26, -.27, .36, -.25)
        ..quadraticBezierTo(.46, -.2, .54, -.12)
        ..quadraticBezierTo(.46, -.06, .34, -.06)
        ..quadraticBezierTo(.24, -.08, .22, -.17)
        ..close();
      c.drawPath(cabeza, _r(naranja));
      c.save();
      c.clipPath(cabeza);
      c.drawPath(
        Path()
          ..moveTo(.26, -.09)
          ..quadraticBezierTo(.4, -.13, .56, -.12)
          ..lineTo(.56, 0)
          ..lineTo(.26, 0)
          ..close(),
        _r(crema),
      );
      c.restore();
      c.drawPath(cabeza, _t(linea, b));
      c.drawCircle(const Offset(.535, -.12), .02, _r(_tintaDieta));
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(.39, -.18),
          width: .035,
          height: .028,
        ),
        _r(_tintaDieta),
      );
      c.drawCircle(const Offset(.385, -.186), .007, _r(Colors.white));
    });
  }

  /// Un mirlo se lleva una cereza; lejos del árbol, del hueso sale un
  /// cerezo nuevo.
  void _mirloCereza() {
    degradado(const Color(0xFFDDF1FB), const Color(0xFFF1F8E9));
    _f(
      Path()
        ..moveTo(-s * .02, s * .8)
        ..quadraticBezierTo(s * .5, s * .76, s * 1.02, s * .8)
        ..lineTo(s * 1.02, s * 1.02)
        ..lineTo(-s * .02, s * 1.02)
        ..close(),
      const Color(0xFFA5D46A),
    );
    // Rama del cerezo, arriba a la izquierda.
    _trazo(o(-.02, .26), o(.4, .2), .03, const Color(0xFF795548));
    _hojaGrande(o(.2, .17), .12, -.5);
    _hojaGrande(o(.34, .25), .1, .6);
    semilla('cereza-pajaro', o(.12, .37), .5);
    semilla('cereza-pajaro', o(.27, .36), .45, giro: -.3);
    // El mirlo, volando con una cereza en el pico.
    _pieza(o(.58, .46), .75, (b) {
      const negro = Color(0xFF2B2B2B);
      _f(
        Path()
          ..moveTo(-.17, -.02)
          ..lineTo(-.37, -.12)
          ..quadraticBezierTo(-.41, -.03, -.38, .06)
          ..lineTo(-.17, .05)
          ..close(),
        negro,
        borde: b,
      );
      _f(
        Path.combine(
          PathOperation.union,
          Path()..addOval(
            Rect.fromCenter(center: Offset.zero, width: .42, height: .2),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(.2, -.06), radius: .09),
          ),
        ),
        negro,
        borde: b,
      );
      // El ala levantada, con las plumas largas al final.
      _f(
        Path()
          ..moveTo(-.12, -.04)
          ..cubicTo(-.22, -.2, -.16, -.36, -.02, -.41)
          ..quadraticBezierTo(-.02, -.33, .04, -.34)
          ..quadraticBezierTo(.02, -.26, .08, -.26)
          ..quadraticBezierTo(.05, -.17, .1, -.16)
          ..lineTo(.08, -.04)
          ..close(),
        const Color(0xFF454545),
        borde: b,
      );
      for (final (x0, y0, x1, y1) in const [
        (-.04, -.08, -.04, -.34),
        (.0, -.08, .03, -.27),
        (.04, -.07, .07, -.18),
      ]) {
        c.drawLine(
          Offset(x0, y0),
          Offset(x1, y1),
          _t(const Color(0xFF6B6B6B), .008),
        );
      }
      _f(
        Path()
          ..moveTo(.27, -.09)
          ..lineTo(.39, -.05)
          ..lineTo(.27, -.02)
          ..close(),
        const Color(0xFFFFA000),
        borde: b,
      );
      c.drawCircle(const Offset(.23, -.08), .026, _r(const Color(0xFFFFB300)));
      c.drawCircle(const Offset(.23, -.08), .013, _r(Colors.black));
      c.drawLine(
        const Offset(.36, -.05),
        const Offset(.38, .03),
        _t(const Color(0xFF558B2F), .014),
      );
      _f(
        Path()..addOval(
          Rect.fromCircle(center: const Offset(.38, .08), radius: .06),
        ),
        const Color(0xFFC62828),
        borde: b,
      );
    });
    // Lejos del árbol, del hueso sale un cerezo nuevo.
    _trazo(o(.78, .8), o(.78, .62), .016, const Color(0xFF558B2F));
    _hojaGrande(o(.72, .62), .1, -.4);
    _hojaGrande(o(.84, .6), .1, .4);
    _ov(.78, .81, .07, .05, const Color(0xFFEAD9BC));
  }

  /// Una ardilla entierra bellotas; de una que olvida sale una encina.
  void _ardillaBellota() {
    degradado(const Color(0xFFDDF1FB), const Color(0xFFF7FBEF));
    // Suelo cortado: la hierba arriba y la tierra debajo.
    c.drawRect(r(0, .66, 1, 1), _r(const Color(0xFF8D6E63)));
    for (final (x, y) in const [(.2, .86), (.62, .92), (.9, .74), (.36, .74)]) {
      ovalo(x, y, .04, .025, const Color(0xFF6D4C41));
    }
    _f(
      _poligono([(-.02, .64), (1.02, .64), (1.02, .68), (-.02, .68)]),
      const Color(0xFF7CB342),
    );
    hierba(o(.62, .65), .05);
    // La bellota que acaba de enterrar.
    _ov(.52, .82, .14, .09, const Color(0xFF5D4037));
    semilla('bellota-ardilla', o(.52, .82), .3, giro: 1.2);
    // Una bellota olvidada del año pasado: ya tiene raíz y brote.
    c.drawPath(
      Path()
        ..moveTo(s * .78, s * .86)
        ..quadraticBezierTo(s * .76, s * .9, s * .79, s * .94),
      _t(const Color(0xFFEFEBE9), s * .012),
    );
    _trazo(o(.78, .82), o(.78, .46), .016, const Color(0xFF558B2F));
    _hojaGrande(o(.72, .52), .11, -.5);
    _hojaGrande(o(.84, .48), .11, .5);
    _hojaGrande(o(.78, .42), .09, -1.4);
    semilla('bellota-ardilla', o(.78, .85), .3);
    // La ardilla, sentada, con una bellota entre las patas.
    _pieza(o(.38, .53), .6, (b) {
      const rojizo = Color(0xFFD2652F);
      const crema = Color(0xFFFFE0B2);
      _f(
        Path()
          ..moveTo(-.06, .2)
          ..cubicTo(-.4, .22, -.44, -.08, -.24, -.18)
          ..cubicTo(-.1, -.26, -.26, -.42, -.38, -.36)
          ..cubicTo(-.24, -.54, .02, -.38, -.08, -.16)
          ..cubicTo(-.14, -.04, -.1, .08, .02, .12)
          ..close(),
        const Color(0xFFBF5A2A),
        borde: b,
      );
      final cuerpo = Path()
        ..addOval(
          Rect.fromCenter(
            center: const Offset(0, .04),
            width: .26,
            height: .34,
          ),
        );
      c.drawPath(cuerpo, _r(rojizo));
      c.save();
      c.clipPath(cuerpo);
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(.07, .08),
          width: .13,
          height: .26,
        ),
        _r(crema),
      );
      c.restore();
      c.drawPath(cuerpo, _t(_tintaDieta.withValues(alpha: .8), b));
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: const Offset(.02, .19),
            width: .22,
            height: .07,
          ),
        ),
        rojizo,
        borde: b,
      );
      _f(
        Path()
          ..moveTo(-.01, -.24)
          ..lineTo(-.02, -.37)
          ..lineTo(.06, -.27)
          ..close(),
        rojizo,
        borde: b,
      );
      _f(
        Path.combine(
          PathOperation.union,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(.06, -.17), radius: .1),
          ),
          Path()..addOval(
            Rect.fromCenter(
              center: const Offset(.15, -.14),
              width: .1,
              height: .08,
            ),
          ),
        ),
        rojizo,
        borde: b,
      );
      c.drawCircle(const Offset(.2, -.15), .013, _r(_tintaDieta));
      c.drawCircle(const Offset(.1, -.2), .02, _r(_tintaDieta));
      c.drawCircle(const Offset(.095, -.207), .007, _r(Colors.white));
    });
    semilla('bellota-ardilla', o(.485, .51), .24);
    _ov(.47, .54, .05, .035, const Color(0xFFD2652F));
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
