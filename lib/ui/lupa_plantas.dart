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
    if (conFondo) {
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
    }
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
    final superficie = conFondo ? .42 : .48;
    if (conFondo) {
      degradado(const Color(0xFFB3E5FC), const Color(0xFFE6F5FC));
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
    if (conFondo) {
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
    }
    if (viajeSemilla(id) == 'animal') {
      if (conFondo) _zorro(o(.54, .59), .66);
      // Se queda enganchada al pelo y se va con el zorro.
      semilla(id, o(.46, .58), .32);
      semilla(id, o(.28, .51), .3);
    } else {
      // El zorro sigue su camino y la semilla se queda atrás, en el suelo.
      if (conFondo) _zorro(o(.56, .59), .66);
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

  // Tres miradas a cada planta: por dentro (el corte), de cerca (la lupa) y
  // dónde vive. Se ve dónde están las semillas o las esporas, sin marcas ni
  // rótulos: el grupo lo deduce quien juega.

  void planta(String id, int modo) {
    switch (modo) {
      case 0:
        _corte(id);
      case 1:
        _deCerca(id);
      default:
        _habitat(id);
    }
  }

  void _mesa() => degradado(const Color(0xFFFFF8E7), const Color(0xFFF3E3C3));

  void _fondoLupa() =>
      degradado(const Color(0xFFF6FBEF), const Color(0xFFE2F0D3));

  /// Varios círculos unidos en una sola forma, para copas y matas.
  Path _bolas(List<(double, double, double)> bolas) {
    var p = Path();
    for (final (x, y, rr) in bolas) {
      p = Path.combine(
        PathOperation.union,
        p,
        Path()..addOval(Rect.fromCircle(center: o(x, y), radius: s * rr)),
      );
    }
    return p;
  }

  void _sol(double x, double y) {
    c.drawCircle(o(x, y), s * .1, _r(const Color(0x33FFD54F)));
    c.drawCircle(o(x, y), s * .065, _r(const Color(0xFFFFD54F)));
    c.drawCircle(o(x, y), s * .065, _t(const Color(0xFFF9A825), s * .008));
  }

  void _suelo(double y, Color color, {double curva = .03}) => _f(
    Path()
      ..moveTo(-s * .02, s * y)
      ..quadraticBezierTo(s * .5, s * (y - curva), s * 1.02, s * y)
      ..lineTo(s * 1.02, s * 1.02)
      ..lineTo(-s * .02, s * 1.02)
      ..close(),
    color,
  );

  // ---------------------------------------------------------------- Corte

  void _corte(String id) {
    switch (id) {
      case 'manzano-flor':
        _manzanaCortada();
      case 'trigo-espiga':
        _granoCortado();
      case 'pino-pina':
        _conoCortado(abeto: false);
      case 'abeto-cono':
        _conoCortado(abeto: true);
      case 'enebro-galbulo':
        _galbuloAbierto();
      case 'helecho-soros':
        _pinnaHelecho();
      default:
        _plantasMusgo();
    }
  }

  /// La manzana cortada de través: la estrella con una pepita en cada
  /// cámara, rodeada de pulpa.
  void _manzanaCortada() {
    _mesa();
    ovalo(.5, .88, .62, .06, const Color(0x22000000));
    _pieza(o(.5, .5), 1, (b) {
      _f(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .37)),
        const Color(0xFFD32F2F),
        borde: b,
      );
      c.drawCircle(Offset.zero, .345, _r(const Color(0xFFFFF4D9)));
      c.drawCircle(Offset.zero, .345, _t(const Color(0x33C62828), .006));
      // Los hacecillos, un anillo de puntitos.
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5 + .3;
        c.drawCircle(
          Offset(math.cos(a), math.sin(a)) * .2,
          .009,
          _r(const Color(0x66A5B36B)),
        );
      }
      for (var i = 0; i < 5; i++) {
        c.save();
        c.rotate(i * 2 * math.pi / 5);
        final camara = Path()
          ..moveTo(0, -.03)
          ..cubicTo(.06, -.06, .055, -.15, 0, -.165)
          ..cubicTo(-.055, -.15, -.06, -.06, 0, -.03)
          ..close();
        c.drawPath(camara, _r(const Color(0xFFF1DFAE)));
        c.drawPath(camara, _t(const Color(0xFFC9A86A), .007));
        final pepita = Path()
          ..moveTo(0, -.06)
          ..cubicTo(.028, -.08, .022, -.13, 0, -.14)
          ..cubicTo(-.022, -.13, -.028, -.08, 0, -.06)
          ..close();
        _f(pepita, const Color(0xFF5D4037), borde: b * .8);
        c.drawCircle(
          const Offset(-.006, -.12),
          .006,
          _r(const Color(0x88FFFFFF)),
        );
        c.restore();
      }
      c.drawCircle(Offset.zero, .012, _r(const Color(0xFFC9A86A)));
      c.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: .33),
        math.pi * 1.15,
        .7,
        false,
        _t(const Color(0x66FFFFFF), .02),
      );
    });
  }

  /// El grano de trigo cortado a lo largo: una piel finísima pegada a la
  /// semilla, con la reserva blanca y el germen abajo.
  void _granoCortado() {
    _mesa();
    ovalo(.5, .88, .4, .05, const Color(0x22000000));
    _pieza(o(.5, .5), 1.05, (b) {
      final grano = Path()
        ..moveTo(0, -.3)
        ..cubicTo(.21, -.3, .22, .12, .12, .26)
        ..quadraticBezierTo(0, .36, -.12, .26)
        ..cubicTo(-.22, .12, -.21, -.3, 0, -.3)
        ..close();
      _f(grano, const Color(0xFFD9A54A), borde: b);
      c.save();
      c.scale(.9, .92);
      c.drawPath(grano, _r(const Color(0xFFFFF8E8)));
      c.drawPath(grano, _t(const Color(0xFFE6C27A), .006));
      c.restore();
      for (var x = -.12; x <= .12; x += .05) {
        for (var y = -.2; y <= .14; y += .06) {
          c.drawCircle(Offset(x, y), .006, _r(const Color(0x22B08A3E)));
        }
      }
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: const Offset(-.03, .21),
            width: .12,
            height: .09,
          ),
        ),
        const Color(0xFFF2CF6B),
        borde: b * .8,
      );
      // Los pelillos de la punta.
      for (var i = -3; i <= 3; i++) {
        c.drawLine(
          Offset(i * .012, -.29),
          Offset(i * .03, -.36),
          _t(const Color(0xFFC9A04A), .006),
        );
      }
    });
  }

  /// La piña o el cono cortado a lo largo: las escamas salen del eje y las
  /// semillas descansan encima de ellas.
  void _conoCortado({required bool abeto}) {
    _mesa();
    final ancho = abeto ? .2 : .27;
    _pieza(o(.5, .5), 1, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      if (abeto) {
        // El cono crece de pie sobre la rama.
        c.drawLine(
          const Offset(-.42, .38),
          const Offset(.42, .38),
          _t(linea, .05),
        );
        c.drawLine(
          const Offset(-.42, .38),
          const Offset(.42, .38),
          _t(const Color(0xFF6D4C41), .034),
        );
        for (var x = -.38; x <= .38; x += .05) {
          for (final lado in const [-1.0, 1.0]) {
            c.drawLine(
              Offset(x, .38),
              Offset(x + .03, .38 + lado * .07),
              _t(const Color(0xFF2E7D32), .012),
            );
          }
        }
      } else {
        // La piña cuelga de su rabito.
        c.drawLine(
          const Offset(0, -.36),
          const Offset(0, -.44),
          _t(linea, .05),
        );
        c.drawLine(
          const Offset(0, -.36),
          const Offset(0, -.44),
          _t(const Color(0xFF6D4C41), .034),
        );
      }
      final silueta = Path()
        ..moveTo(0, -.36)
        ..cubicTo(ancho, -.32, ancho * 1.04, .22, 0, .34)
        ..cubicTo(-ancho * 1.04, .22, -ancho, -.32, 0, -.36)
        ..close();
      c.drawPath(silueta, _r(const Color(0xFF3E2723)));
      c.save();
      c.clipPath(silueta);
      for (var y = -.31; y < .34; y += .066) {
        for (final lado in const [-1.0, 1.0]) {
          final escama = Path()
            ..moveTo(lado * .02, y + .012)
            ..lineTo(lado * .32, y - .09)
            ..lineTo(lado * .32, y - .02)
            ..lineTo(lado * .02, y + .045)
            ..close();
          c.drawPath(
            escama,
            _r(abeto ? const Color(0xFFA1887F) : const Color(0xFFB07A4A)),
          );
          c.drawPath(escama, _t(linea, .006));
          if (abeto) {
            // Semilla con su ala, sobre la escama.
            c.save();
            c.translate(lado * .05, y - .005);
            c.rotate(-lado * .32);
            c.drawPath(
              Path()
                ..moveTo(0, -.012)
                ..lineTo(lado * .13, -.028)
                ..lineTo(lado * .13, .0)
                ..lineTo(0, .012)
                ..close(),
              _r(const Color(0xDDF3E2BC)),
            );
            c.drawOval(
              Rect.fromCenter(center: Offset.zero, width: .045, height: .03),
              _r(const Color(0xFF5D4037)),
            );
            c.restore();
          } else {
            c.save();
            c.translate(lado * .075, y - .008);
            c.rotate(-lado * .32);
            c.drawOval(
              Rect.fromCenter(center: Offset.zero, width: .08, height: .04),
              _r(const Color(0xFFF0D9A8)),
            );
            c.drawOval(
              Rect.fromCenter(center: Offset.zero, width: .08, height: .04),
              _t(linea, .005),
            );
            c.restore();
          }
        }
      }
      c.restore();
      _f(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(-.018, -.35, .018, .33),
            const Radius.circular(.018),
          ),
        ),
        const Color(0xFF6D4C41),
        borde: b * .7,
      );
      c.drawPath(silueta, _t(linea, b));
    });
  }

  /// La bolita del enebro entera y abierta: tres escamas carnosas, cada
  /// una con su semilla encima.
  void _galbuloAbierto() {
    _mesa();
    ovalo(.28, .62, .24, .04, const Color(0x22000000));
    ovalo(.64, .86, .5, .05, const Color(0x22000000));
    // Entera: la costura en Y donde se juntan las tres escamas.
    _pieza(o(.28, .46), 1, (b) {
      c.drawLine(
        const Offset(0, .12),
        const Offset(0, .18),
        _t(const Color(0xFF6D4C41), .02),
      );
      _f(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .13)),
        const Color(0xFF4E5BA6),
        borde: b,
      );
      c.drawCircle(const Offset(-.03, -.03), .1, _r(const Color(0x40C5CAE9)));
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 3;
        c.drawLine(
          Offset.zero,
          Offset(math.cos(a), math.sin(a)) * .085,
          _t(const Color(0xFF283593), .009),
        );
        c.drawCircle(
          Offset(math.cos(a + math.pi / 3), math.sin(a + math.pi / 3)) * .05,
          .01,
          _r(const Color(0xFF283593)),
        );
      }
    });
    // Abierta por sus costuras: las tres escamas siguen unidas por la base
    // y cada una lleva su semilla encima, a la vista.
    _pieza(o(.64, .62), 1.1, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      c.drawLine(
        const Offset(0, .02),
        const Offset(.05, .2),
        _t(const Color(0xFF6D4C41), .02),
      );
      for (var i = 0; i < 3; i++) {
        c.save();
        c.rotate(i * 2 * math.pi / 3);
        final escama = Path()
          ..moveTo(-.025, 0)
          ..cubicTo(-.15, -.05, -.14, -.22, 0, -.24)
          ..cubicTo(.14, -.22, .15, -.05, .025, 0)
          ..close();
        c.drawPath(escama, _r(const Color(0xFF4E5BA6)));
        c.save();
        c.translate(0, -.12);
        c.scale(.84);
        c.translate(0, .12);
        c.drawPath(escama, _r(const Color(0xFFC8B98A)));
        c.restore();
        c.drawPath(escama, _t(linea, b));
        _f(
          Path()
            ..moveTo(0, -.18)
            ..quadraticBezierTo(.045, -.12, .028, -.07)
            ..lineTo(-.028, -.07)
            ..quadraticBezierTo(-.045, -.12, 0, -.18)
            ..close(),
          const Color(0xFF8D6E63),
          borde: b * .8,
        );
        c.restore();
      }
      _f(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .035)),
        const Color(0xFF3F4A8A),
        borde: b,
      );
    });
  }

  /// Una hoja del helecho vista por debajo: hojitas con puntitos marrones.
  void _pinnaHelecho() {
    degradado(const Color(0xFFF1F8E9), const Color(0xFFDDEFC9));
    _pieza(o(.5, .5), 1, (b) {
      const a = Offset(-.36, .34);
      const z = Offset(.32, -.32);
      final d = (z - a) / (z - a).distance;
      final n = Offset(-d.dy, d.dx);
      for (var k = 0; k < 10; k++) {
        final p = a + (z - a) * ((k + .6) / 10.6);
        final largo = .19 - k * .013;
        for (final lado in const [-1.0, 1.0]) {
          final eje = n * lado + d * .6;
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(math.atan2(eje.dy, eje.dx));
          final hojita = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(0, -.034, largo, .068),
                const Radius.circular(.034),
              ),
            );
          _f(hojita, const Color(0xFF8BC34A), borde: b * .8);
          c.drawLine(
            Offset.zero,
            Offset(largo - .02, 0),
            _t(const Color(0xFF689F38), .005),
          );
          for (var x = .04; x < largo - .02; x += .042) {
            for (final y in const [-.016, .016]) {
              c.drawCircle(Offset(x, y), .011, _r(const Color(0xFF8D5524)));
              c.drawCircle(
                Offset(x, y),
                .011,
                _t(const Color(0xFF5D3A1A), .004),
              );
            }
          }
          c.restore();
        }
      }
      c.drawLine(a - d * .06, z, _t(_tintaDieta.withValues(alpha: .8), .03));
      c.drawLine(a - d * .06, z, _t(const Color(0xFF558B2F), .018));
    });
  }

  /// Tres plantitas de musgo separadas: hojitas diminutas, raicillas y,
  /// arriba, un hilo con su cápsula.
  void _plantasMusgo() {
    _mesa();
    ovalo(.5, .84, .66, .06, const Color(0x22000000));
    for (final (x, alto, giro) in const [
      (.3, .3, -.12),
      (.5, .36, .05),
      (.7, .28, .14),
    ]) {
      _pieza(o(x, .8), 1, (b) {
        // Raicillas.
        for (var i = -2; i <= 2; i++) {
          c.drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(i * .02, .03, i * .03, .06),
            _t(const Color(0xFF8D6E63), .005),
          );
        }
        // Tallito con hojitas en espiral.
        const tallo = .2;
        c.drawLine(
          Offset.zero,
          const Offset(0, -tallo),
          _t(const Color(0xFF558B2F), .012),
        );
        for (var y = .02; y < tallo; y += .022) {
          final lado = ((y * 100).round().isEven) ? 1.0 : -1.0;
          c.save();
          c.translate(0, -y);
          c.rotate(lado * .9);
          _f(
            Path()..addOval(
              Rect.fromCenter(
                center: const Offset(0, -.025),
                width: .022,
                height: .05,
              ),
            ),
            const Color(0xFF7CB342),
            borde: b * .5,
          );
          c.restore();
        }
        // El hilo y la cápsula.
        final punta = Offset(giro * .4, -tallo - alto);
        c.drawPath(
          Path()
            ..moveTo(0, -tallo)
            ..quadraticBezierTo(
              giro * .1,
              -tallo - alto * .5,
              punta.dx,
              punta.dy,
            ),
          _t(const Color(0xFF8D4E2A), .009),
        );
        c.save();
        c.translate(punta.dx, punta.dy);
        c.rotate(giro * 2 + .3);
        _f(
          Path()..addOval(
            Rect.fromCenter(
              center: const Offset(0, -.035),
              width: .045,
              height: .08,
            ),
          ),
          const Color(0xFFA1743F),
          borde: b * .7,
        );
        _f(
          Path()
            ..moveTo(-.022, -.06)
            ..quadraticBezierTo(0, -.11, .022, -.06)
            ..close(),
          const Color(0xFFE8D9B5),
          borde: b * .6,
        );
        c.restore();
      });
    }
  }

  // ------------------------------------------------------------ De cerca

  void _deCerca(String id) {
    switch (id) {
      case 'manzano-flor':
        _florManzano();
      case 'trigo-espiga':
        _espigaFlorida();
      case 'pino-pina':
        _escamaSuelta(abeto: false);
      case 'abeto-cono':
        _escamaSuelta(abeto: true);
      case 'enebro-galbulo':
        _ramitaEnebro();
      case 'helecho-soros':
        _soroAbierto();
      default:
        _capsulaMusgo();
    }
  }

  /// La flor del manzano cortada a lo largo: pétalos, estambres y, abajo,
  /// la cámara cerrada con los óvulos dentro.
  void _florManzano() {
    _fondoLupa();
    _pieza(o(.5, .52), 1.05, (b) {
      c.drawLine(
        const Offset(0, .2),
        const Offset(0, .46),
        _t(_tintaDieta, .04),
      );
      c.drawLine(
        const Offset(0, .2),
        const Offset(0, .46),
        _t(const Color(0xFF7CB342), .026),
      );
      // Pétalos: uno detrás y dos a los lados.
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: const Offset(0, -.24),
            width: .3,
            height: .26,
          ),
        ),
        const Color(0xFFFCE4EC),
        borde: b,
      );
      for (final lado in const [-1.0, 1.0]) {
        c.save();
        c.translate(lado * .26, -.08);
        c.rotate(lado * .55);
        final petalo = Path()
          ..addOval(
            Rect.fromCenter(center: Offset.zero, width: .2, height: .3),
          );
        _f(petalo, const Color(0xFFF8BBD0), borde: b);
        for (final dx in const [-.04, 0.0, .04]) {
          c.drawLine(
            Offset(dx * .5, .13),
            Offset(dx, -.1),
            _t(const Color(0x66D81B60), .005),
          );
        }
        c.restore();
        // Sépalo.
        _f(
          Path()
            ..moveTo(lado * .14, .1)
            ..quadraticBezierTo(lado * .3, .14, lado * .34, .22)
            ..quadraticBezierTo(lado * .24, .2, lado * .1, .16)
            ..close(),
          const Color(0xFF689F38),
          borde: b,
        );
      }
      // Estambres.
      for (final x in const [-.15, -.11, -.07, .07, .11, .15]) {
        final punta = Offset(x * 1.25, -.17 + x.abs() * .2);
        c.drawPath(
          Path()
            ..moveTo(x, -.01)
            ..quadraticBezierTo(x * 1.1, -.1, punta.dx, punta.dy),
          _t(const Color(0xFFBDBDBD), .007),
        );
        _f(
          Path()
            ..addOval(Rect.fromCenter(center: punta, width: .03, height: .022)),
          const Color(0xFFFFD54F),
          borde: b * .6,
        );
      }
      // El receptáculo con la cámara cerrada.
      _f(
        Path()
          ..moveTo(-.18, -.02)
          ..cubicTo(-.18, .14, -.08, .22, 0, .22)
          ..cubicTo(.08, .22, .18, .14, .18, -.02)
          ..close(),
        const Color(0xFFAED581),
        borde: b,
      );
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: const Offset(0, .09),
            width: .17,
            height: .15,
          ),
        ),
        const Color(0xFFF7FBEF),
        borde: b * .8,
      );
      for (final (x, y) in const [
        (-.035, .06),
        (.035, .06),
        (-.035, .12),
        (.035, .12),
      ]) {
        _f(
          Path()..addOval(
            Rect.fromCenter(center: Offset(x, y), width: .035, height: .045),
          ),
          const Color(0xFFDCE775),
          borde: b * .5,
        );
      }
      // Los estilos salen de la cámara.
      for (final x in const [-.04, 0.0, .04]) {
        c.drawLine(
          Offset(x * .3, .02),
          Offset(x, -.17),
          _t(const Color(0xFF9CCC65), .012),
        );
        c.drawCircle(Offset(x, -.175), .014, _r(const Color(0xFFC0CA33)));
      }
    });
  }

  /// Unas espiguillas del trigo en flor: escamas verdes sin pétalos y los
  /// estambres colgando por fuera.
  void _espigaFlorida() {
    _fondoLupa();
    _pieza(o(.5, .5), 1, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      c.drawLine(const Offset(0, .46), const Offset(0, -.38), _t(linea, .03));
      c.drawLine(
        const Offset(0, .46),
        const Offset(0, -.38),
        _t(const Color(0xFF9CB64A), .018),
      );
      for (final (y, lado) in const [
        (.28, -1.0),
        (.14, 1.0),
        (0.0, -1.0),
        (-.14, 1.0),
        (-.28, -1.0),
      ]) {
        c.save();
        c.translate(lado * .03, y);
        c.rotate(lado * .45);
        // Barbas.
        for (final dx in const [-.04, 0.0, .04]) {
          c.drawLine(
            Offset(dx, -.08),
            Offset(dx * 2.5, -.3),
            _t(const Color(0xFFBFA54A), .005),
          );
        }
        for (final (dx, giro) in const [
          (-.035, -.25),
          (.035, .25),
          (0.0, 0.0),
        ]) {
          c.save();
          c.translate(dx, 0);
          c.rotate(giro);
          _f(
            Path()
              ..moveTo(0, .06)
              ..cubicTo(.05, .03, .04, -.06, 0, -.09)
              ..cubicTo(-.04, -.06, -.05, .03, 0, .06)
              ..close(),
            const Color(0xFFB7CC5E),
            borde: b * .8,
          );
          c.restore();
        }
        c.restore();
        // Estambres que cuelgan fuera de la espiguilla.
        final desde = Offset(lado * .1, y - .01);
        final hasta = Offset(lado * .2, y + .08);
        c.drawPath(
          Path()
            ..moveTo(desde.dx, desde.dy)
            ..quadraticBezierTo(lado * .18, y - .02, hasta.dx, hasta.dy),
          _t(const Color(0xFFE0E0E0), .005),
        );
        _f(
          Path()..addOval(
            Rect.fromCenter(
              center: hasta + const Offset(0, .025),
              width: .022,
              height: .055,
            ),
          ),
          const Color(0xFFFFD54F),
          borde: b * .6,
        );
      }
    });
  }

  /// Una escama suelta, vista por encima, con sus dos semillas.
  void _escamaSuelta({required bool abeto}) {
    _fondoLupa();
    ovalo(.5, .9, .4, .05, const Color(0x1A000000));
    _pieza(o(.5, .52), 1.1, (b) {
      if (abeto) {
        // La bráctea asoma por detrás de la escama.
        _f(
          Path()
            ..moveTo(-.05, 0)
            ..lineTo(-.04, -.33)
            ..lineTo(0, -.41)
            ..lineTo(.04, -.33)
            ..lineTo(.05, 0)
            ..close(),
          const Color(0xFFCDBB9C),
          borde: b,
        );
        _f(
          Path()
            ..moveTo(-.04, .34)
            ..lineTo(.04, .34)
            ..cubicTo(.3, .1, .3, -.24, 0, -.28)
            ..cubicTo(-.3, -.24, -.3, .1, -.04, .34)
            ..close(),
          const Color(0xFFA1887F),
          borde: b,
        );
        for (final lado in const [-1.0, 1.0]) {
          _f(
            Path()
              ..moveTo(lado * .03, .15)
              ..cubicTo(lado * .16, .1, lado * .24, -.06, lado * .18, -.17)
              ..cubicTo(lado * .1, -.15, lado * .02, -.02, lado * .015, .1)
              ..close(),
            const Color(0xCCF3E2BC),
            borde: b * .6,
          );
          _f(
            Path()..addOval(
              Rect.fromCenter(
                center: Offset(lado * .045, .19),
                width: .06,
                height: .085,
              ),
            ),
            const Color(0xFF6D4C41),
            borde: b * .8,
          );
        }
      } else {
        _f(
          Path()
            ..moveTo(-.04, .34)
            ..lineTo(.04, .34)
            ..cubicTo(.16, .18, .26, -.02, .24, -.12)
            ..lineTo(0, -.27)
            ..lineTo(-.24, -.12)
            ..cubicTo(-.26, -.02, -.16, .18, -.04, .34)
            ..close(),
          const Color(0xFFB07A4A),
          borde: b,
        );
        // La punta gruesa de madera.
        _f(
          _poligonoU(const [(-.22, -.12), (0, -.26), (.22, -.12), (0, -.03)]),
          const Color(0xFF8D5A32),
          borde: b,
        );
        c.drawCircle(const Offset(0, -.13), .02, _r(const Color(0xFF5D3A1A)));
        for (final lado in const [-1.0, 1.0]) {
          final pinon = Path()
            ..addOval(
              Rect.fromCenter(
                center: Offset(lado * .065, .13),
                width: .1,
                height: .17,
              ),
            );
          _f(pinon, const Color(0xFF6D4C41), borde: b);
          c.drawOval(
            Rect.fromCenter(
              center: Offset(lado * .065 - .015, .09),
              width: .025,
              height: .06,
            ),
            _r(const Color(0x44FFFFFF)),
          );
        }
      }
    });
  }

  Path _poligonoU(List<(double, double)> puntos) {
    final p = Path()..moveTo(puntos.first.$1, puntos.first.$2);
    for (final (x, y) in puntos.skip(1)) {
      p.lineTo(x, y);
    }
    return p..close();
  }

  /// Una ramita de enebro: hojas en aguja de tres en tres, una bolita
  /// joven con las escamas aún separadas y otra madura con su costura.
  void _ramitaEnebro() {
    _fondoLupa();
    _pieza(o(.5, .5), 1, (b) {
      final linea = _tintaDieta.withValues(alpha: .8);
      const a = Offset(-.4, .4);
      const z = Offset(.36, -.36);
      c.drawLine(a, z, _t(linea, .05));
      c.drawLine(a, z, _t(const Color(0xFF795548), .034));
      final d = (z - a) / (z - a).distance;
      for (var k = 0; k < 8; k++) {
        final p = a + (z - a) * ((k + .5) / 8);
        for (final giro in const [-.9, .9, .0]) {
          final dir = Offset(
            d.dx * math.cos(giro) - d.dy * math.sin(giro),
            d.dx * math.sin(giro) + d.dy * math.cos(giro),
          );
          final punta = p + dir * .12;
          final n = Offset(-dir.dy, dir.dx) * .012;
          c.drawPath(
            Path()
              ..moveTo(p.dx + n.dx, p.dy + n.dy)
              ..lineTo(punta.dx, punta.dy)
              ..lineTo(p.dx - n.dx, p.dy - n.dy)
              ..close(),
            _r(const Color(0xFF5B8C5A)),
          );
        }
      }
      // Joven: tres escamas verdes todavía separadas.
      c.save();
      c.translate(-.16, .18);
      c.scale(1.35);
      for (var i = 0; i < 3; i++) {
        c.save();
        c.rotate(i * 2 * math.pi / 3);
        _f(
          Path()
            ..moveTo(-.02, 0)
            ..cubicTo(-.07, -.03, -.06, -.1, 0, -.11)
            ..cubicTo(.06, -.1, .07, -.03, .02, 0)
            ..close(),
          const Color(0xFF9CCC65),
          borde: b * .8,
        );
        c.drawCircle(const Offset(0, -.045), .014, _r(const Color(0xFFF5F0DC)));
        c.drawCircle(const Offset(0, -.045), .014, _t(linea, .004));
        c.restore();
      }
      c.restore();
      // Madura: azulada, con las escamas soldadas y la costura en Y.
      c.save();
      c.translate(.14, -.12);
      _f(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .13)),
        const Color(0xFF4E5BA6),
        borde: b,
      );
      c.drawCircle(const Offset(-.03, -.03), .1, _r(const Color(0x40C5CAE9)));
      for (var i = 0; i < 3; i++) {
        final ang = -math.pi / 2 + i * 2 * math.pi / 3;
        c.drawLine(
          Offset.zero,
          Offset(math.cos(ang), math.sin(ang)) * .09,
          _t(const Color(0xFF283593), .01),
        );
      }
      c.restore();
    });
  }

  /// Un puntito marrón de debajo de la hoja, muy de cerca: cápsulas
  /// diminutas y una que se abre y suelta polvillo.
  void _soroAbierto() {
    fondo(const Color(0xFF9CCC65));
    for (final x in const [.2, .5, .8]) {
      c.drawLine(
        o(x - .3, 1),
        o(x + .2, 0),
        _t(const Color(0x337CB342), s * .03),
      );
    }
    void capsula(Offset centro, double t, {bool abierta = false}) {
      _pieza(centro, t, (b) {
        c.drawLine(
          const Offset(0, .05),
          const Offset(0, .12),
          _t(const Color(0xFFD7CCC8), .012),
        );
        if (abierta) {
          for (final lado in const [-1.0, 1.0]) {
            c.save();
            c.rotate(lado * .5);
            _f(
              Path()..addArc(
                Rect.fromCircle(center: Offset(lado * .02, 0), radius: .055),
                lado > 0 ? -math.pi / 2 : math.pi / 2,
                math.pi,
              ),
              const Color(0xFFC08A43),
              borde: b,
            );
            c.restore();
          }
        } else {
          _f(
            Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .055)),
            const Color(0xFFC08A43),
            borde: b,
          );
          // El anillo que la abre.
          c.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: .045),
            -math.pi * .9,
            math.pi * 1.8,
            false,
            _t(const Color(0xFF7A4A1E), .016),
          );
        }
      });
    }

    for (final (x, y) in const [
      (.36, .66),
      (.5, .7),
      (.64, .66),
      (.3, .54),
      (.44, .56),
      (.58, .55),
      (.7, .54),
      (.4, .44),
      (.62, .43),
    ]) {
      capsula(o(x, y), 1.1);
    }
    capsula(o(.5, .32), 1.2, abierta: true);
    for (var i = 0; i < 26; i++) {
      final a = -math.pi / 2 + (i % 7 - 3) * .28;
      final d = .06 + (i ~/ 7) * .05 + (i % 3) * .012;
      c.drawCircle(
        o(.5 + math.cos(a) * d, .28 + math.sin(a) * d),
        s * .007,
        _r(const Color(0xFF6D4C41)),
      );
    }
  }

  /// La cápsula del musgo muy de cerca: sin tapa, con dientecillos en la
  /// boca y soltando polvillo.
  void _capsulaMusgo() {
    _fondoLupa();
    // Hojitas del musgo, abajo.
    for (var i = 0; i < 9; i++) {
      final x = .22 + i * .07;
      _f(
        Path()..addOval(
          Rect.fromCenter(center: o(x, .9), width: s * .05, height: s * .12),
        ),
        const Color(0xFF7CB342),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(s * .46, s * .9)
        ..quadraticBezierTo(s * .44, s * .7, s * .5, s * .56),
      _t(_tintaDieta.withValues(alpha: .8), s * .03),
    );
    c.drawPath(
      Path()
        ..moveTo(s * .46, s * .9)
        ..quadraticBezierTo(s * .44, s * .7, s * .5, s * .56),
      _t(const Color(0xFF8D4E2A), s * .018),
    );
    _pieza(o(.52, .42), 1, (b) {
      c.save();
      c.rotate(.15);
      _f(
        Path()
          ..moveTo(-.07, -.1)
          ..cubicTo(-.12, .0, -.08, .13, 0, .15)
          ..cubicTo(.08, .13, .12, .0, .07, -.1)
          ..close(),
        const Color(0xFFA1743F),
        borde: b,
      );
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: const Offset(0, -.1),
            width: .15,
            height: .05,
          ),
        ),
        const Color(0xFF5D3A1A),
        borde: b,
      );
      for (var i = 0; i < 8; i++) {
        final x = -.06 + i * .017;
        _f(
          Path()
            ..moveTo(x - .007, -.1)
            ..lineTo(x, -.135)
            ..lineTo(x + .007, -.1)
            ..close(),
          const Color(0xFFE0B97A),
          borde: b * .4,
        );
      }
      c.restore();
      // La tapa, caída a un lado.
      c.save();
      c.translate(.24, -.2);
      c.rotate(.9);
      _f(
        Path()
          ..moveTo(-.07, .02)
          ..quadraticBezierTo(0, -.08, .07, .02)
          ..close(),
        const Color(0xFFA1743F),
        borde: b,
      );
      c.restore();
    });
    for (var i = 0; i < 30; i++) {
      final a = -math.pi / 2 + .15 + (i % 6 - 2.5) * .22;
      final d = .05 + (i ~/ 6) * .045 + (i % 2) * .015;
      c.drawCircle(
        o(.5 + math.cos(a) * d, .3 + math.sin(a) * d),
        s * .007,
        _r(const Color(0xFF8D6E4A)),
      );
    }
  }

  // ------------------------------------------------------------ Hábitat

  void _habitat(String id) {
    switch (id) {
      case 'manzano-flor':
        _huerto();
      case 'trigo-espiga':
        _campoTrigo();
      case 'pino-pina':
        _pinar();
      case 'abeto-cono':
        _montanaNevada();
      case 'enebro-galbulo':
        _laderaSeca();
      case 'helecho-soros':
        _bosqueSombrio();
      default:
        _rocaHumeda();
    }
  }

  void _tronco(double x, double abajo, double arriba, double ancho) => _f(
    Path()
      ..moveTo(s * (x - ancho), s * abajo)
      ..quadraticBezierTo(
        s * (x - ancho * .5),
        s * (abajo + arriba) / 2,
        s * (x - ancho * .4),
        s * arriba,
      )
      ..lineTo(s * (x + ancho * .4), s * arriba)
      ..quadraticBezierTo(
        s * (x + ancho * .5),
        s * (abajo + arriba) / 2,
        s * (x + ancho),
        s * abajo,
      )
      ..close(),
    const Color(0xFF795548),
  );

  void _huerto() {
    degradado(const Color(0xFF9FD8F5), const Color(0xFFE6F5FC));
    _sol(.78, .18);
    _suelo(.76, const Color(0xFFA5D46A));
    _tronco(.46, .8, .46, .04);
    _f(
      _bolas(const [
        (.46, .36, .19),
        (.3, .44, .13),
        (.62, .44, .13),
        (.38, .25, .12),
        (.55, .26, .12),
      ]),
      const Color(0xFF66BB6A),
    );
    for (final (x, y) in const [
      (.32, .38),
      (.44, .26),
      (.56, .34),
      (.62, .46),
      (.4, .46),
      (.52, .44),
      (.28, .48),
    ]) {
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        c.drawCircle(
          o(x + math.cos(a) * .016, y + math.sin(a) * .016),
          s * .013,
          _r(const Color(0xFFFCE4EC)),
        );
      }
      c.drawCircle(o(x, y), s * .008, _r(const Color(0xFFFFD54F)));
    }
    _abeja(o(.78, .5), .42);
    for (final x in const [.14, .82]) {
      hierba(o(x, .78), .05);
    }
  }

  void _espiga(Offset base, double alto, double giro) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(giro);
    c.drawLine(
      Offset.zero,
      Offset(0, -s * alto),
      _t(const Color(0xFFC9A04A), s * .01),
    );
    for (var k = 0; k < 6; k++) {
      final y = -s * alto + s * k * .022;
      for (final lado in const [-1.0, 1.0]) {
        c.save();
        c.translate(0, y);
        c.rotate(lado * .45);
        final grano = Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(0, -s * .016),
              width: s * .022,
              height: s * .036,
            ),
          );
        _f(grano, const Color(0xFFE5B85A), borde: .005);
        c.drawLine(
          Offset(0, -s * .034),
          Offset(0, -s * .1),
          _t(const Color(0xFFD4A84A), s * .004),
        );
        c.restore();
      }
    }
    c.restore();
  }

  void _campoTrigo() {
    degradado(const Color(0xFF9FD8F5), const Color(0xFFFFF3D6));
    _sol(.74, .2);
    _suelo(.6, const Color(0xFFE8C46A), curva: .04);
    for (var y = .66; y < 1; y += .06) {
      c.drawLine(o(0, y), o(1, y - .02), _t(const Color(0x33B08A3E), s * .008));
    }
    for (final (x, alto, giro) in const [
      (.2, .3, -.08),
      (.3, .36, .04),
      (.4, .32, -.03),
      (.5, .38, .06),
      (.6, .33, -.05),
      (.7, .36, .08),
      (.8, .3, .02),
    ]) {
      _espiga(o(x, .96), alto + .06, giro);
    }
  }

  void _pinar() {
    degradado(const Color(0xFF8FD0F2), const Color(0xFFFFF4DE));
    _sol(.8, .18);
    _suelo(.74, const Color(0xFFE2C799));
    for (final (x, y, w) in const [(.24, .86, .08), (.78, .84, .06)]) {
      _ov(x, y, w, w * .5, const Color(0xFFB0A28E));
    }
    // Tronco que se abre en ramas.
    _tronco(.5, .78, .36, .035);
    for (final lado in const [-1.0, 1.0]) {
      _trazo(o(.5, .46), o(.5 + lado * .16, .34), .02, const Color(0xFF795548));
    }
    // Copa ancha y plana, como una sombrilla.
    _f(
      _bolas(const [
        (.5, .3, .1),
        (.36, .32, .09),
        (.64, .32, .09),
        (.24, .35, .07),
        (.76, .35, .07),
        (.44, .26, .08),
        (.57, .26, .08),
      ]),
      const Color(0xFF3E8E41),
    );
    for (final (x, y) in const [
      (.32, .32),
      (.48, .27),
      (.62, .3),
      (.72, .35),
      (.4, .34),
    ]) {
      c.drawArc(
        Rect.fromCircle(center: o(x, y), radius: s * .04),
        math.pi * 1.1,
        math.pi * .8,
        false,
        _t(const Color(0xFF66BB6A), s * .008),
      );
    }
    for (final x in const [.36, .62]) {
      _f(
        Path()..addOval(
          Rect.fromCenter(center: o(x, .8), width: s * .05, height: s * .065),
        ),
        const Color(0xFF8D5A32),
      );
    }
    hierba(o(.14, .76), .04);
    hierba(o(.88, .76), .04);
  }

  void _abetoNevado(double x, double base, double alto) {
    _tronco(x, base, base - alto * .2, .015);
    for (var i = 0; i < 4; i++) {
      final arriba = base - alto + i * alto * .2;
      final abajo = arriba + alto * .32;
      final ancho = alto * (.12 + i * .07);
      _f(
        Path()
          ..moveTo(s * x, s * arriba)
          ..lineTo(s * (x + ancho), s * abajo)
          ..quadraticBezierTo(
            s * x,
            s * (abajo - alto * .06),
            s * (x - ancho),
            s * abajo,
          )
          ..close(),
        const Color(0xFF1B5E20),
      );
      c.drawPath(
        Path()
          ..moveTo(s * (x - ancho * .4), s * (arriba + alto * .13))
          ..quadraticBezierTo(
            s * x,
            s * (arriba + alto * .06),
            s * (x + ancho * .4),
            s * (arriba + alto * .13),
          ),
        _t(Colors.white, s * .012)..strokeCap = StrokeCap.round,
      );
    }
  }

  void _montanaNevada() {
    degradado(const Color(0xFF90CAF9), const Color(0xFFE3F2FD));
    _f(_poligono([(.1, .74), (.46, .22), (.86, .74)]), const Color(0xFF90A4AE));
    _f(
      _poligono([
        (.46, .22),
        (.36, .36),
        (.42, .34),
        (.47, .38),
        (.52, .33),
        (.56, .36),
      ]),
      Colors.white,
    );
    _suelo(.76, const Color(0xFFF5FAFF));
    _abetoNevado(.26, .82, .4);
    _abetoNevado(.52, .86, .5);
    _abetoNevado(.76, .82, .38);
    for (final (x, y) in const [
      (.2, .2),
      (.7, .16),
      (.84, .4),
      (.14, .46),
      (.62, .3),
    ]) {
      c.drawCircle(o(x, y), s * .009, _r(Colors.white));
    }
  }

  void _laderaSeca() {
    degradado(const Color(0xFF8FD0F2), const Color(0xFFFFF4DE));
    _sol(.78, .18);
    _f(
      _poligono([(-.02, .52), (1.02, .78), (1.02, 1.02), (-.02, 1.02)]),
      const Color(0xFFD7BF8C),
    );
    for (final pts in const [
      [(.16, .64), (.24, .58), (.32, .62), (.3, .68), (.18, .69)],
      [(.7, .84), (.78, .78), (.88, .82), (.86, .88), (.72, .89)],
    ]) {
      _f(_poligono(pts), const Color(0xFFB0A28E));
    }
    // Mata de enebro, espesa y pinchuda.
    final mata = _bolas(const [
      (.52, .58, .12),
      (.4, .64, .1),
      (.64, .65, .1),
      (.5, .48, .09),
      (.58, .52, .08),
    ]);
    _f(mata, const Color(0xFF4F7F5B));
    c.save();
    c.clipPath(mata);
    for (var i = 0; i < 60; i++) {
      final x = .3 + (i * 37 % 100) / 100 * .44;
      final y = .38 + (i * 53 % 100) / 100 * .38;
      c.drawLine(
        o(x, y),
        o(x + .02, y - .025),
        _t(const Color(0xFF7FA986), s * .006),
      );
    }
    c.restore();
    for (final (x, y) in const [
      (.44, .56),
      (.56, .62),
      (.6, .5),
      (.48, .66),
      (.66, .6),
    ]) {
      c.drawCircle(o(x, y), s * .016, _r(const Color(0xFF4E5BA6)));
      c.drawCircle(o(x, y), s * .016, _t(_tintaDieta, s * .004));
    }
    for (final x in const [.1, .84]) {
      final y = .52 + x * .26;
      for (var i = -2; i <= 2; i++) {
        c.drawLine(
          o(x, y),
          o(x + i * .02, y - .05),
          _t(const Color(0xFFC9A54A), s * .007),
        );
      }
    }
  }

  void _fronda(Offset base, double largo, double giro) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(giro);
    final eje = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(0, -s * largo * .7, s * largo * .3, -s * largo);
    for (final m in eje.computeMetrics()) {
      for (var t = .15; t < .98; t += .07) {
        final tg = m.getTangentForOffset(m.length * t)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx);
        final largoHoja = s * .09 * (1 - t) + s * .015;
        for (final lado in const [-1.0, 1.0]) {
          final punta =
              tg.position + n * lado * largoHoja + tg.vector * largoHoja * .4;
          c.drawLine(tg.position, punta, _t(const Color(0xFF1B5E20), s * .03));
          c.drawLine(tg.position, punta, _t(const Color(0xFF7CB342), s * .02));
        }
      }
    }
    c.drawPath(eje, _t(const Color(0xFF33691E), s * .012));
    c.restore();
  }

  void _bosqueSombrio() {
    degradado(const Color(0xFF2F5E36), const Color(0xFF1E3B22));
    for (final x in const [.3, .6]) {
      c.drawPath(
        _poligono([(x, 0), (x + .08, 0), (x + .2, 1), (x + .04, 1)]),
        _r(const Color(0x14FFFFFF)),
      );
    }
    _tronco(.12, 1, -.1, .06);
    _tronco(.88, 1, -.1, .07);
    _suelo(.8, const Color(0xFF4E3B2A));
    for (final (x, y, w) in const [(.3, .86, .18), (.72, .88, .2)]) {
      _ov(x, y, w, .05, const Color(0xFF558B2F));
    }
    for (final (giro, largo) in const [
      (-1.0, .34),
      (-.45, .42),
      (.1, .44),
      (.6, .38),
      (1.1, .3),
    ]) {
      _fronda(o(.5, .84), largo, giro);
    }
    for (final (x, y) in const [(.36, .5), (.66, .44), (.56, .62)]) {
      c.drawCircle(o(x, y), s * .012, _r(const Color(0xCCB3E5FC)));
    }
  }

  void _rocaHumeda() {
    degradado(const Color(0xFF6E8F70), const Color(0xFF3F5E44));
    _tronco(.16, 1, -.1, .07);
    _suelo(.84, const Color(0xFF4E3B2A));
    final roca = Path()
      ..moveTo(s * .16, s * .86)
      ..cubicTo(s * .14, s * .62, s * .3, s * .48, s * .5, s * .48)
      ..cubicTo(s * .72, s * .48, s * .86, s * .6, s * .84, s * .86)
      ..close();
    _f(roca, const Color(0xFF90A4AE));
    c.save();
    c.clipPath(roca);
    c.drawRect(r(0, .74, 1, 1), _r(const Color(0x33000000)));
    // Cojín de musgo sobre la roca.
    final musgo = _bolas(const [
      (.26, .6, .07),
      (.36, .53, .08),
      (.5, .5, .09),
      (.64, .53, .08),
      (.74, .6, .07),
    ]);
    c.drawPath(musgo, _r(const Color(0xFF7CB342)));
    for (var i = 0; i < 40; i++) {
      final x = .2 + (i * 37 % 100) / 100 * .6;
      final y = .44 + (i * 53 % 100) / 100 * .2;
      c.drawCircle(o(x, y), s * .006, _r(const Color(0xFF558B2F)));
    }
    c.restore();
    c.drawPath(roca, _t(_tintaDieta.withValues(alpha: .8), s * .01));
    for (final (x, giro) in const [
      (.34, -.2),
      (.44, -.05),
      (.54, .1),
      (.62, .2),
    ]) {
      final base = o(x, .47);
      final punta = base + Offset(s * giro * .2, -s * .14);
      c.drawLine(base, punta, _t(const Color(0xFF8D4E2A), s * .006));
      c.save();
      c.translate(punta.dx, punta.dy);
      c.rotate(giro + .4);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: s * .02, height: s * .035),
        _r(const Color(0xFFA1743F)),
      );
      c.restore();
    }
    for (final (x, y) in const [(.3, .7), (.7, .74), (.5, .78)]) {
      c.drawCircle(o(x, y), s * .01, _r(const Color(0xCCE1F5FE)));
    }
  }
}
