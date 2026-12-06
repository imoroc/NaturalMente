part of 'lupa_laboratorio.dart';

// Primeros planos de «Picos, dientes y huellas» (`dieta`): la cabeza con el
// pico o los dientes, las patas, lo que come cada animal y, en Difícil, la
// pata que deja cada huella. Todo en coordenadas de 0 a 1 dentro de la lupa,
// con contorno oscuro para que se lea bien en pequeño. Lo que hay que mirar
// lleva un halo amarillo, como en «Polen y semillas viajeras».

const _tintaDieta = Color(0xFF3E2723);
const _aguaDieta = Color(0xFF81D4FA);

extension _LupaDieta on _L {
  // ------------------------------------------------------------ Ayudas

  void _f(Path p, Color color, {double borde = .01}) {
    c.drawPath(p, _r(color));
    c.drawPath(p, _t(_tintaDieta.withValues(alpha: .8), s * borde));
  }

  void _ov(double x, double y, double w, double h, Color color) => _f(
    Path()
      ..addOval(Rect.fromCenter(center: o(x, y), width: s * w, height: s * h)),
    color,
  );

  void _rr(
    double l,
    double t,
    double rr,
    double b,
    double radio,
    Color color,
  ) => _f(
    Path()..addRRect(
      RRect.fromRectAndRadius(r(l, t, rr, b), Radius.circular(s * radio)),
    ),
    color,
  );

  Path _poligono(List<(double, double)> puntos) {
    final p = Path()..moveTo(s * puntos.first.$1, s * puntos.first.$2);
    for (final (x, y) in puntos.skip(1)) {
      p.lineTo(s * x, s * y);
    }
    return p..close();
  }

  void _ojo(double x, double y, double radio, Color iris) {
    c.drawCircle(o(x, y), s * radio, _r(iris));
    c.drawCircle(o(x, y), s * radio, _t(_tintaDieta, s * .008));
    c.drawCircle(o(x, y), s * radio * .55, _r(const Color(0xFF111111)));
    c.drawCircle(
      o(x - radio * .3, y - radio * .3),
      s * radio * .25,
      _r(Colors.white),
    );
  }

  /// Un trazo grueso con contorno (dedos, patas, ramas).
  void _trazo(Offset a, Offset b, double grosor, Color color) {
    c.drawLine(
      a,
      b,
      _t(_tintaDieta.withValues(alpha: .8), s * (grosor + .016)),
    );
    c.drawLine(a, b, _t(color, s * grosor));
  }

  Offset _bezier(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  void _agua(double desde) {
    c.drawRect(r(0, desde, 1, 1), _r(_aguaDieta));
    final ola = _t(const Color(0xFF4FC3F7), s * .01);
    for (var x = 0.0; x < 1; x += .16) {
      c.drawArc(
        r(x, desde - .015, x + .08, desde + .015),
        0,
        math.pi,
        false,
        ola,
      );
    }
  }

  void _rama(double y, {double grosor = .1}) {
    _rr(-.05, y, 1.05, y + grosor, .04, const Color(0xFF795548));
    final veta = _t(const Color(0xFF5D4037), s * .008);
    for (final x in const [.12, .3, .78, .9]) {
      c.drawLine(o(x, y + grosor * .35), o(x + .07, y + grosor * .4), veta);
    }
  }

  // ------------------------------------------------------------- Comida

  void _conejo(Offset centro, double t) {
    const pelo = Color(0xFFA1887F);
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    for (final (dx, giro) in const [(.3, -.35), (.46, -.05)]) {
      c.save();
      c.translate(p(dx, -.62).dx, p(dx, -.62).dy);
      c.rotate(giro);
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * t * .2,
            height: s * t * .62,
          ),
        ),
        pelo,
      );
      c.restore();
    }
    _f(
      Path()..addOval(
        Rect.fromCenter(
          center: p(0, 0),
          width: s * t * 1.2,
          height: s * t * .8,
        ),
      ),
      pelo,
    );
    _f(
      Path()
        ..addOval(Rect.fromCircle(center: p(.42, -.3), radius: s * t * .28)),
      pelo,
    );
    c.drawCircle(p(-.6, -.05), s * t * .14, _r(Colors.white));
    c.drawCircle(p(-.6, -.05), s * t * .14, _t(_tintaDieta, s * .006));
    c.drawCircle(p(.5, -.36), s * t * .05, _r(_tintaDieta));
    c.drawCircle(p(.68, -.24), s * t * .04, _r(const Color(0xFFF48FB1)));
  }

  void _perdiz(Offset centro, double t) {
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    _f(
      Path()..addOval(
        Rect.fromCenter(
          center: p(0, 0),
          width: s * t * 1.3,
          height: s * t * .9,
        ),
      ),
      const Color(0xFF9E9E9E),
    );
    // Rayas del costado.
    for (var i = 0; i < 3; i++) {
      c.drawLine(
        p(-.2 + i * .18, -.1),
        p(-.28 + i * .18, .2),
        _t(const Color(0xFF8D6E63), s * t * .07),
      );
    }
    _f(
      Path()
        ..addOval(Rect.fromCircle(center: p(.56, -.36), radius: s * t * .24)),
      const Color(0xFFFFB74D),
    );
    c.drawCircle(p(.6, -.4), s * t * .08, _r(const Color(0xFFE53935)));
    c.drawCircle(p(.6, -.4), s * t * .04, _r(_tintaDieta));
    _f(
      _poligono([
        (centro.dx / s + t * .76, centro.dy / s - t * .4),
        (centro.dx / s + t * .9, centro.dy / s - t * .34),
        (centro.dx / s + t * .76, centro.dy / s - t * .28),
      ]),
      const Color(0xFFE53935),
    );
  }

  void _raton(Offset centro, double t) {
    const gris = Color(0xFF9E9E9E);
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    c.drawPath(
      Path()
        ..moveTo(p(-.55, .1).dx, p(-.55, .1).dy)
        ..quadraticBezierTo(
          p(-1.1, .1).dx,
          p(-1.1, .1).dy,
          p(-1, -.4).dx,
          p(-1, -.4).dy,
        ),
      _t(const Color(0xFFF48FB1), s * t * .07),
    );
    _f(
      Path()
        ..moveTo(p(-.6, .2).dx, p(-.6, .2).dy)
        ..cubicTo(
          p(-.6, -.5).dx,
          p(-.6, -.5).dy,
          p(.4, -.5).dx,
          p(.4, -.5).dy,
          p(.8, .05).dx,
          p(.8, .05).dy,
        )
        ..quadraticBezierTo(
          p(.3, .3).dx,
          p(.3, .3).dy,
          p(-.6, .2).dx,
          p(-.6, .2).dy,
        )
        ..close(),
      gris,
    );
    _f(
      Path()
        ..addOval(Rect.fromCircle(center: p(.28, -.34), radius: s * t * .18)),
      const Color(0xFFF8BBD0),
    );
    c.drawCircle(p(.5, -.12), s * t * .05, _r(_tintaDieta));
    c.drawCircle(p(.8, .05), s * t * .05, _r(const Color(0xFFF06292)));
  }

  void _pez(Offset centro, double t, Color color) {
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    _f(
      Path()
        ..moveTo(p(-.42, 0).dx, p(-.42, 0).dy)
        ..lineTo(p(-.66, -.22).dx, p(-.66, -.22).dy)
        ..lineTo(p(-.62, 0).dx, p(-.62, 0).dy)
        ..lineTo(p(-.66, .22).dx, p(-.66, .22).dy)
        ..close(),
      color,
    );
    _f(
      Path()
        ..moveTo(p(-.46, 0).dx, p(-.46, 0).dy)
        ..quadraticBezierTo(
          p(0, -.42).dx,
          p(0, -.42).dy,
          p(.5, 0).dx,
          p(.5, 0).dy,
        )
        ..quadraticBezierTo(
          p(0, .42).dx,
          p(0, .42).dy,
          p(-.46, 0).dx,
          p(-.46, 0).dy,
        )
        ..close(),
      color,
    );
    c.drawArc(
      Rect.fromCenter(
        center: p(.22, 0),
        width: s * t * .2,
        height: s * t * .32,
      ),
      -math.pi / 2,
      math.pi,
      false,
      _t(_tintaDieta.withValues(alpha: .6), s * .006),
    );
    c.drawCircle(p(.32, -.06), s * t * .06, _r(Colors.white));
    c.drawCircle(p(.33, -.06), s * t * .035, _r(_tintaDieta));
  }

  void _rana(Offset centro, double t) {
    const verde = Color(0xFF7CB342);
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    for (final dx in const [-.55, .55]) {
      _f(
        Path()..addOval(
          Rect.fromCenter(
            center: p(dx, .25),
            width: s * t * .5,
            height: s * t * .35,
          ),
        ),
        const Color(0xFF689F38),
      );
    }
    _f(
      Path()..addOval(
        Rect.fromCenter(
          center: p(0, 0),
          width: s * t * 1.1,
          height: s * t * .85,
        ),
      ),
      verde,
    );
    for (final dx in const [-.28, .28]) {
      _f(
        Path()
          ..addOval(Rect.fromCircle(center: p(dx, -.4), radius: s * t * .18)),
        verde,
      );
      c.drawCircle(p(dx, -.42), s * t * .09, _r(_tintaDieta));
    }
    c.drawArc(
      Rect.fromCenter(center: p(0, -.1), width: s * t * .5, height: s * t * .2),
      .2,
      math.pi - .4,
      false,
      _t(_tintaDieta, s * .006),
    );
  }

  void _pina(Offset centro, double t) {
    final rect = Rect.fromCenter(
      center: centro,
      width: s * t * .7,
      height: s * t,
    );
    _f(Path()..addOval(rect), const Color(0xFF8D6E63));
    c.save();
    c.clipPath(Path()..addOval(rect));
    final escama = _t(const Color(0xFF4E342E), s * .008);
    for (var k = -6; k <= 6; k++) {
      final dx = s * t * k * .12;
      c.drawLine(
        Offset(rect.left + dx, rect.top),
        Offset(rect.left + dx + rect.height * .6, rect.bottom),
        escama,
      );
      c.drawLine(
        Offset(rect.right - dx, rect.top),
        Offset(rect.right - dx - rect.height * .6, rect.bottom),
        escama,
      );
    }
    c.restore();
  }

  void _nuez(Offset centro, double t) {
    _f(
      Path()..addOval(Rect.fromCircle(center: centro, radius: s * t * .5)),
      const Color(0xFFD7B98E),
    );
    final arruga = _t(const Color(0xFF8D6E63), s * .007);
    c.drawLine(
      centro - Offset(0, s * t * .5),
      centro + Offset(0, s * t * .5),
      arruga,
    );
    for (final dx in const [-.25, .25]) {
      c.drawArc(
        Rect.fromCenter(
          center: centro + Offset(s * t * dx, 0),
          width: s * t * .25,
          height: s * t * .6,
        ),
        -math.pi / 2,
        math.pi,
        false,
        arruga,
      );
    }
  }

  void _bellotaGrande(Offset centro, double t) {
    _f(
      Path()..addOval(
        Rect.fromCenter(
          center: centro + Offset(0, s * t * .18),
          width: s * t * .7,
          height: s * t * 1.0,
        ),
      ),
      const Color(0xFFC0A27B),
    );
    _f(
      Path()..addArc(
        Rect.fromCenter(
          center: centro - Offset(0, s * t * .12),
          width: s * t * .86,
          height: s * t * .6,
        ),
        math.pi,
        math.pi,
      ),
      const Color(0xFF6D4C41),
    );
    c.drawLine(
      centro - Offset(0, s * t * .42),
      centro - Offset(-s * t * .08, s * t * .56),
      _t(const Color(0xFF5D4037), s * t * .08),
    );
  }

  void _seta(Offset centro, double t) {
    _rr(
      centro.dx / s - t * .14,
      centro.dy / s - t * .1,
      centro.dx / s + t * .14,
      centro.dy / s + t * .45,
      .02,
      const Color(0xFFFFF3E0),
    );
    _f(
      Path()..addArc(
        Rect.fromCenter(center: centro, width: s * t * 1.1, height: s * t * .9),
        math.pi,
        math.pi,
      ),
      const Color(0xFFA1887F),
    );
  }

  void _bayas(Offset centro, double t) {
    for (final (dx, dy) in const [
      (0.0, 0.0),
      (.28, .1),
      (-.24, .14),
      (.04, .3),
      (.3, -.18),
    ]) {
      final p = centro + Offset(s * t * dx, s * t * dy);
      _f(
        Path()..addOval(Rect.fromCircle(center: p, radius: s * t * .16)),
        const Color(0xFF3949AB),
      );
      c.drawCircle(
        p - Offset(s * t * .05, s * t * .05),
        s * t * .04,
        _r(const Color(0x88FFFFFF)),
      );
    }
  }

  void _carne(Offset centro, double t) {
    Offset p(double x, double y) => centro + Offset(s * t * x, s * t * y);
    _trazo(p(.4, 0), p(.85, -.35), t * .14, const Color(0xFFFFF8E1));
    _f(
      Path()..addOval(
        Rect.fromCenter(
          center: p(0, 0),
          width: s * t * 1.1,
          height: s * t * .75,
        ),
      ),
      const Color(0xFFD84343),
    );
    c.drawOval(
      Rect.fromCenter(
        center: p(-.12, -.08),
        width: s * t * .45,
        height: s * t * .22,
      ),
      _r(const Color(0xFFFFCDD2)),
    );
  }

  void _hierbaGrande(Offset base, double alto) {
    for (var i = -3; i <= 3; i++) {
      final punta = base + Offset(s * i * .04, -s * alto * (1 - i.abs() * .12));
      c.drawPath(
        Path()
          ..moveTo(base.dx - s * .015, base.dy)
          ..quadraticBezierTo(
            base.dx + s * i * .01,
            (base.dy + punta.dy) / 2,
            punta.dx,
            punta.dy,
          )
          ..quadraticBezierTo(
            base.dx + s * i * .015,
            (base.dy + punta.dy) / 2,
            base.dx + s * .015,
            base.dy,
          )
          ..close(),
        _r(i.isEven ? const Color(0xFF43A047) : const Color(0xFF66BB6A)),
      );
    }
  }

  void _hojaGrande(Offset centro, double largo, double giro) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    final p = Path()
      ..moveTo(-s * largo * .5, 0)
      ..quadraticBezierTo(0, -s * largo * .4, s * largo * .5, 0)
      ..quadraticBezierTo(0, s * largo * .4, -s * largo * .5, 0)
      ..close();
    _f(p, const Color(0xFF66BB6A));
    c.drawLine(
      Offset(-s * largo * .5, 0),
      Offset(s * largo * .45, 0),
      _t(const Color(0xFF2E7D32), s * .008),
    );
    c.restore();
  }

  /// Un plato sobre un mantel, con la comida encima.
  void _plato(void Function() comida) {
    fondo(const Color(0xFFFFF3E0));
    final cuadro = _r(const Color(0x22E65100));
    for (var x = 0; x < 10; x++) {
      for (var y = 0; y < 10; y++) {
        if ((x + y).isEven) {
          c.drawRect(r(x * .1, y * .1, x * .1 + .1, y * .1 + .1), cuadro);
        }
      }
    }
    ovalo(.5, .62, .94, .62, const Color(0xFFBDBDBD));
    ovalo(.5, .6, .92, .58, Colors.white);
    ovalo(.5, .6, .66, .4, const Color(0xFFF5F5F5));
    comida();
  }

  // ------------------------------------------------------------ Fácil

  void menuDietaFacil(String dieta) => _plato(() {
    switch (dieta) {
      case 'herbivoro':
        _hierbaGrande(o(.3, .72), .3);
        _hojaGrande(o(.56, .5), .26, -.5);
        _hojaGrande(o(.5, .7), .2, .4);
        _bellotaGrande(o(.72, .62), .16);
      case 'carnivoro':
        _carne(o(.38, .62), .34);
        _raton(o(.7, .56), .2);
      default:
        _bayas(o(.28, .52), .2);
        _seta(o(.4, .7), .16);
        _bellotaGrande(o(.56, .46), .14);
        _pez(o(.68, .66), .3, const Color(0xFF90A4AE));
    }
  });

  // ------------------------------------------------------------ Medio

  void dietaMedio(String id, int modo) {
    switch (modo) {
      case 0:
        degradado(const Color(0xFFE3F2FD), const Color(0xFFFFFFFF));
        _cabeza(id);
      case 1:
        _patas(id);
      default:
        _menuMedio(id);
    }
  }

  void _cabeza(String id) {
    switch (id) {
      case 'aguila-real':
        _ov(.3, .95, .74, .62, const Color(0xFF5D4037));
        _ov(.42, .48, .48, .42, const Color(0xFFC08A4A));
        c.drawOval(
          Rect.fromCenter(center: o(.44, .6), width: s * .32, height: s * .14),
          _r(const Color(0xFF8D5A2B)),
        );
        _rr(.6, .38, .68, .5, .025, const Color(0xFFFFCA28));
        // Pico corto y curvado en gancho.
        _f(
          Path()
            ..moveTo(s * .66, s * .38)
            ..cubicTo(s * .77, s * .35, s * .87, s * .43, s * .86, s * .57)
            ..quadraticBezierTo(s * .86, s * .65, s * .8, s * .68)
            ..quadraticBezierTo(s * .82, s * .59, s * .76, s * .54)
            ..quadraticBezierTo(s * .71, s * .51, s * .66, s * .51)
            ..close(),
          const Color(0xFF455A64),
        );
        _f(
          Path()
            ..moveTo(s * .66, s * .51)
            ..quadraticBezierTo(s * .72, s * .52, s * .76, s * .56)
            ..quadraticBezierTo(s * .7, s * .59, s * .66, s * .57)
            ..close(),
          const Color(0xFF607D8B),
        );
        c.drawCircle(o(.7, .42), s * .009, _r(_tintaDieta));
        c.drawPath(
          Path()
            ..moveTo(s * .42, s * .37)
            ..quadraticBezierTo(s * .52, s * .32, s * .62, s * .38),
          _t(_tintaDieta, s * .03),
        );
        _ojo(.53, .43, .045, const Color(0xFFFFA000));
        _halo(
          Rect.fromCenter(center: o(.82, .6), width: s * .16, height: s * .18),
        );
      case 'buho-nocturno':
        for (final (base, punta) in const [
          ([(.22, .4), (.36, .3)], (.18, .1)),
          ([(.78, .4), (.64, .3)], (.82, .1)),
        ]) {
          _f(_poligono([base[0], punta, base[1]]), const Color(0xFF6D4C41));
        }
        _ov(.5, .64, .8, .84, const Color(0xFF8D6E63));
        final mancha = _r(const Color(0xFF6D4C41));
        for (final (x, y) in const [
          (.24, .72),
          (.34, .84),
          (.66, .82),
          (.76, .7),
          (.5, .9),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * .05, height: s * .03),
            mancha,
          );
        }
        _ov(.38, .47, .3, .3, const Color(0xFFEFE2D0));
        _ov(.62, .47, .3, .3, const Color(0xFFEFE2D0));
        _ojo(.38, .47, .075, const Color(0xFFFF8F00));
        _ojo(.62, .47, .075, const Color(0xFFFF8F00));
        // Pico pequeño y curvo, entre las plumas de la cara.
        _f(
          Path()
            ..moveTo(s * .46, s * .55)
            ..quadraticBezierTo(s * .5, s * .52, s * .54, s * .55)
            ..quadraticBezierTo(s * .53, s * .64, s * .5, s * .68)
            ..quadraticBezierTo(s * .47, s * .64, s * .46, s * .55)
            ..close(),
          const Color(0xFF424242),
        );
        final pluma = _t(const Color(0xFFEFE2D0), s * .012);
        for (final dx in const [-.05, -.03, .03, .05]) {
          c.drawLine(o(.5 + dx, .55), o(.5 + dx * .5, .6), pluma);
        }
        _halo(
          Rect.fromCenter(center: o(.5, .6), width: s * .14, height: s * .18),
        );
      case 'garza-charca':
        _agua(.7);
        c.drawPath(
          Path()
            ..moveTo(s * .16, s * 1.05)
            ..quadraticBezierTo(s * .1, s * .64, s * .3, s * .44),
          _t(const Color(0xFF78909C), s * .12),
        );
        c.drawPath(
          Path()
            ..moveTo(s * .16, s * 1.05)
            ..quadraticBezierTo(s * .1, s * .64, s * .3, s * .44),
          _t(const Color(0xFFCFD8DC), s * .09),
        );
        _ov(.33, .4, .2, .15, const Color(0xFFECEFF1));
        final mono = _t(const Color(0xFF263238), s * .022);
        c.drawPath(
          Path()
            ..moveTo(s * .3, s * .36)
            ..quadraticBezierTo(s * .18, s * .32, s * .07, s * .38),
          mono,
        );
        c.drawPath(
          Path()
            ..moveTo(s * .3, s * .38)
            ..quadraticBezierTo(s * .2, s * .38, s * .1, s * .45),
          mono,
        );
        // Pico largo, recto y puntiagudo, como una lanza.
        _f(
          _poligono([(.41, .36), (.94, .43), (.41, .43)]),
          const Color(0xFFFBC02D),
        );
        c.drawLine(
          o(.42, .397),
          o(.88, .427),
          _t(const Color(0xFFF57F17), s * .006),
        );
        _ojo(.37, .385, .022, const Color(0xFFFFEB3B));
        _pez(o(.72, .84), .24, const Color(0xFF90A4AE));
        _halo(Rect.fromLTRB(s * .42, s * .34, s * .95, s * .46));
      case 'pato-cuchara':
        _agua(.74);
        _ov(.18, .9, .42, .52, Colors.white);
        _ov(.28, .45, .36, .32, const Color(0xFF1B5E20));
        c.drawOval(
          Rect.fromCenter(center: o(.24, .38), width: s * .14, height: s * .07),
          _r(const Color(0x5566BB6A)),
        );
        // Pico ancho y aplanado, con un peine en el borde.
        const a = Offset(.84, .58),
            b = Offset(.68, .61),
            d = Offset(.58, .52),
            e = Offset(.43, .5);
        _f(
          Path()
            ..moveTo(s * .43, s * .38)
            ..cubicTo(s * .58, s * .37, s * .68, s * .28, s * .84, s * .3)
            ..quadraticBezierTo(s * .97, s * .44, s * a.dx, s * a.dy)
            ..cubicTo(
              s * b.dx,
              s * b.dy,
              s * d.dx,
              s * d.dy,
              s * e.dx,
              s * e.dy,
            )
            ..close(),
          const Color(0xFF37474F),
        );
        final peine = _t(Colors.white, s * .007);
        for (var i = 1; i < 16; i++) {
          final q = _bezier(a, b, d, e, i / 16) * s;
          c.drawLine(q - Offset(0, s * .025), q, peine);
        }
        _ojo(.33, .41, .03, const Color(0xFFFFD600));
        for (final (x, y) in const [(.6, .66), (.7, .69), (.78, .65)]) {
          c.drawCircle(o(x, y), s * .012, _r(const Color(0xFF4FC3F7)));
        }
        _halo(Rect.fromLTRB(s * .46, s * .5, s * .88, s * .64));
      case 'ardilla-pinar':
        _ov(.12, .44, .3, .74, const Color(0xFFBF5B2C));
        _ov(.3, .95, .54, .5, const Color(0xFFD9653B));
        _f(
          _poligono([(.28, .36), (.3, .12), (.42, .32)]),
          const Color(0xFFD9653B),
        );
        final pincel = _t(const Color(0xFF6D2E12), s * .012);
        for (final dx in const [-.02, 0.0, .02]) {
          c.drawLine(o(.3, .14), o(.3 + dx, .06), pincel);
        }
        _ov(.42, .52, .46, .4, const Color(0xFFD9653B));
        _ov(.64, .56, .24, .2, const Color(0xFFE07B4F));
        c.drawOval(
          Rect.fromCenter(center: o(.55, .64), width: s * .26, height: s * .1),
          _r(const Color(0xFFFFE0B2)),
        );
        _ojo(.5, .45, .045, const Color(0xFF3E2723));
        c.drawCircle(o(.75, .53), s * .022, _r(_tintaDieta));
        // Dos dientes delanteros largos y naranjas.
        _rr(.655, .63, .682, .76, .008, const Color(0xFFFFA726));
        _rr(.686, .63, .713, .76, .008, const Color(0xFFFFA726));
        _nuez(o(.7, .86), .12);
        _halo(Rect.fromLTRB(s * .62, s * .6, s * .75, s * .78));
      default:
        _agua(.8);
        _ov(.24, .94, .62, .52, const Color(0xFF5D4037));
        _ov(.28, .32, .1, .1, const Color(0xFF4E342E));
        _ov(.44, .5, .52, .44, const Color(0xFF6D4C41));
        _ov(.66, .57, .3, .23, const Color(0xFF8D6E63));
        _ojo(.48, .42, .03, const Color(0xFF212121));
        _ov(.78, .51, .08, .055, const Color(0xFF212121));
        final bigote = _t(_tintaDieta, s * .005);
        for (final dy in const [-.02, .01, .04]) {
          c.drawLine(o(.74, .58), o(.9, .56 + dy * 1.5), bigote);
        }
        // Dientes delanteros enormes y naranjas, como un cincel.
        _rr(.6, .66, .645, .79, .01, const Color(0xFFF57C00));
        _rr(.65, .66, .695, .79, .01, const Color(0xFFF57C00));
        _rr(.5, .84, .96, .9, .02, const Color(0xFF8D6E63));
        for (final x in const [.6, .64, .68]) {
          c.drawCircle(o(x, .84), s * .018, _r(const Color(0xFFFFE0B2)));
        }
        _halo(Rect.fromLTRB(s * .58, s * .64, s * .72, s * .8));
    }
  }

  void _garraSobreRama({required bool plumas}) {
    final piel = plumas ? const Color(0xFFEFE2D0) : const Color(0xFFFFC107);
    final pantalon = plumas ? const Color(0xFFEFE2D0) : const Color(0xFF6D4C41);
    degradado(const Color(0xFFE3F2FD), const Color(0xFFF1F8E9));
    _rama(.66, grosor: .12);
    _ov(.48, .14, .42, .46, pantalon);
    final pluma = _t(_tintaDieta.withValues(alpha: .5), s * .008);
    for (var i = 0; i < 4; i++) {
      c.drawArc(
        r(.3 + i * .09, .26, .39 + i * .09, .36),
        0,
        math.pi,
        false,
        pluma,
      );
    }
    _rr(.43, .3, .53, .62, .035, piel);
    if (plumas) {
      for (var y = .34; y < .6; y += .06) {
        c.drawArc(r(.44, y, .52, y + .05), 0, math.pi, false, pluma);
      }
    }
    final base = o(.48, .62);
    for (final (x, y, lado) in const [
      (.76, .64, 1.0),
      (.64, .66, 1.0),
      (.54, .67, 1.0),
      (.26, .65, -1.0),
    ]) {
      final fin = o(x, y);
      _trazo(base, fin, .06, piel);
      // Uña larga, curva y afilada que abraza la rama.
      c.drawPath(
        Path()
          ..moveTo(fin.dx, fin.dy)
          ..quadraticBezierTo(
            fin.dx + lado * s * .08,
            fin.dy + s * .01,
            fin.dx + lado * s * .05,
            fin.dy + s * .12,
          ),
        _t(const Color(0xFF212121), s * .034),
      );
    }
    _halo(Rect.fromLTRB(s * .26, s * .6, s * .84, s * .8));
  }

  void _patas(String id) {
    switch (id) {
      case 'aguila-real':
        _garraSobreRama(plumas: false);
      case 'buho-nocturno':
        _garraSobreRama(plumas: true);
      case 'garza-charca':
        degradado(const Color(0xFFE3F2FD), const Color(0xFFFFFFFF));
        c.drawRect(r(0, .5, 1, 1), _r(_aguaDieta));
        _ov(.5, .02, .62, .26, const Color(0xFFB0BEC5));
        for (final (x0, x1) in const [(.44, .4), (.56, .62)]) {
          _trazo(o(x0, .1), o(x1, .84), .02, const Color(0xFFA1887F));
          c.drawCircle(
            o((x0 + x1) / 2, .47),
            s * .018,
            _r(const Color(0xFF8D6E63)),
          );
          for (final (dx, dy) in const [
            (-.1, .06),
            (0.0, .09),
            (.1, .06),
            (-.05, -.03),
          ]) {
            _trazo(
              o(x1, .84),
              o(x1 + dx, .84 + dy),
              .01,
              const Color(0xFFA1887F),
            );
          }
        }
        c.drawRect(r(0, .5, 1, 1), _r(const Color(0x4481D4FA)));
        for (final x in const [.4, .6]) {
          c.drawOval(r(x - .06, .49, x + .06, .52), _t(Colors.white, s * .008));
        }
        _pez(o(.8, .72), .18, const Color(0xFF90A4AE));
        flecha(o(.18, .12), o(.18, .86), const Color(0xFFE65100), doble: true);
      case 'pato-cuchara':
        fondo(const Color(0xFFE3F2FD));
        _agua(.3);
        _rr(.46, -.05, .54, .42, .03, const Color(0xFFFF8F00));
        // Dedos unidos por una membrana.
        _f(
          Path()
            ..moveTo(s * .5, s * .4)
            ..lineTo(s * .2, s * .8)
            ..quadraticBezierTo(s * .36, s * .74, s * .5, s * .88)
            ..quadraticBezierTo(s * .64, s * .74, s * .8, s * .8)
            ..close(),
          const Color(0xFFFFA726),
        );
        for (final (x, y) in const [(.2, .8), (.5, .88), (.8, .8)]) {
          c.drawLine(o(.5, .41), o(x, y), _t(const Color(0xFFE65100), s * .02));
          c.drawCircle(o(x, y), s * .014, _r(_tintaDieta));
        }
        for (final (x, y, rr) in const [
          (.82, .5, .02),
          (.86, .42, .014),
          (.16, .5, .016),
        ]) {
          c.drawCircle(o(x, y), s * rr, _t(Colors.white, s * .006));
        }
        _halo(
          Rect.fromCenter(center: o(.5, .72), width: s * .5, height: s * .22),
        );
      case 'ardilla-pinar':
        degradado(const Color(0xFFFFF8E1), const Color(0xFFFFECB3));
        _pina(o(.5, .48), .48);
        for (final lado in const [-1.0, 1.0]) {
          _trazo(
            o(.5 + lado * .44, 1.02),
            o(.5 + lado * .2, .62),
            .1,
            const Color(0xFFD9653B),
          );
          _ov(.5 + lado * .18, .58, .12, .12, const Color(0xFFE07B4F));
          // Dedos ágiles que agarran la piña.
          for (var i = 0; i < 4; i++) {
            final y = .46 + i * .045;
            final inicio = o(.5 + lado * .16, y + .06);
            final fin = o(.5 + lado * .07, y);
            _trazo(inicio, fin, .018, const Color(0xFF8D6E63));
            c.drawCircle(fin, s * .008, _r(_tintaDieta));
          }
        }
        _halo(
          Rect.fromCenter(center: o(.5, .58), width: s * .5, height: s * .28),
        );
      default:
        fondo(const Color(0xFFF1F8E9));
        _agua(.5);
        // Mano que sujeta la rama.
        _trazo(o(.06, .36), o(.6, .14), .045, const Color(0xFF8D6E63));
        _hojaGrande(o(.62, .1), .14, -.5);
        _hojaGrande(o(.52, .08), .1, -1.2);
        _trazo(o(.08, .56), o(.28, .3), .07, const Color(0xFF5D4037));
        _ov(.3, .27, .12, .1, const Color(0xFF5D4037));
        for (var i = 0; i < 4; i++) {
          _trazo(
            o(.27 + i * .025, .24),
            o(.29 + i * .025, .2),
            .012,
            const Color(0xFF4E342E),
          );
        }
        // Pata de atrás palmeada, bajo el agua.
        const base = (.64, .5);
        const dedos = [
          (.42, .78),
          (.52, .85),
          (.64, .87),
          (.76, .85),
          (.86, .78),
        ];
        final web = Path()..moveTo(s * base.$1, s * base.$2);
        web.lineTo(s * dedos.first.$1, s * dedos.first.$2);
        for (var i = 1; i < dedos.length; i++) {
          final (xa, ya) = dedos[i - 1];
          final (xb, yb) = dedos[i];
          final mx = (xa + xb) / 2 * .8 + base.$1 * .2;
          final my = (ya + yb) / 2 * .8 + base.$2 * .2;
          web.quadraticBezierTo(s * mx, s * my, s * xb, s * yb);
        }
        web.close();
        _f(web, const Color(0xFF6D4C41));
        for (final (x, y) in dedos) {
          c.drawLine(o(base.$1, base.$2), o(x, y), _t(_tintaDieta, s * .016));
          c.drawCircle(o(x, y), s * .012, _r(const Color(0xFF212121)));
        }
        c.drawRect(r(0, .5, 1, 1), _r(const Color(0x3381D4FA)));
        _halo(
          Rect.fromCenter(center: o(.64, .76), width: s * .5, height: s * .24),
        );
    }
  }

  void _menuMedio(String id) => _plato(() {
    switch (id) {
      case 'aguila-real':
        _conejo(o(.38, .64), .3);
        _perdiz(o(.68, .62), .2);
      case 'buho-nocturno':
        _raton(o(.36, .58), .24);
        _raton(o(.66, .68), .2);
      case 'garza-charca':
        _pez(o(.4, .62), .38, const Color(0xFF90A4AE));
        _rana(o(.72, .6), .18);
      case 'pato-cuchara':
        // Agua con bichitos y semillas diminutos, vistos de cerca.
        ovalo(.5, .6, .6, .32, _aguaDieta);
        for (final (x, y, giro) in const [
          (.34, .56, .4),
          (.58, .66, -.6),
          (.66, .52, 1.2),
        ]) {
          c.save();
          c.translate(s * x, s * y);
          c.rotate(giro);
          c.drawPath(
            Path()
              ..moveTo(-s * .04, 0)
              ..quadraticBezierTo(0, -s * .03, s * .04, 0),
            _t(const Color(0xFF6D4C41), s * .014),
          );
          c.drawCircle(
            Offset(s * .04, 0),
            s * .01,
            _r(const Color(0xFF4E342E)),
          );
          c.restore();
        }
        for (final (x, y) in const [(.44, .66), (.6, .56)]) {
          _ov(x, y, .045, .035, const Color(0xFFE57373));
          c.drawLine(
            o(x - .01, y - .02),
            o(x - .03, y - .04),
            _t(_tintaDieta, s * .005),
          );
          c.drawLine(
            o(x + .01, y - .02),
            o(x + .03, y - .04),
            _t(_tintaDieta, s * .005),
          );
        }
        for (final (x, y) in const [
          (.3, .64),
          (.5, .58),
          (.72, .62),
          (.4, .52),
        ]) {
          _ov(x, y, .03, .02, const Color(0xFFD4A84F));
        }
      case 'ardilla-pinar':
        _pina(o(.3, .58), .3);
        _nuez(o(.5, .7), .16);
        _bellotaGrande(o(.56, .5), .16);
        _seta(o(.74, .64), .18);
      default:
        _trazo(o(.18, .74), o(.7, .48), .045, const Color(0xFF8D6E63));
        _hojaGrande(o(.5, .5), .16, -.9);
        _hojaGrande(o(.64, .58), .14, .6);
        for (final (x, y) in const [(.28, .52), (.36, .5)]) {
          _rr(x, y, x + .05, y + .14, .01, const Color(0xFF6D4C41));
        }
        _f(
          Path()
            ..moveTo(s * .72, s * .7)
            ..arcTo(
              Rect.fromCenter(
                center: o(.72, .7),
                width: s * .24,
                height: s * .16,
              ),
              -.3,
              math.pi * 2 - .6,
              false,
            )
            ..close(),
          const Color(0xFF43A047),
        );
    }
  });

  // ---------------------------------------------------------- Difícil

  void pataHuella(String id) {
    switch (id) {
      case 'cabra-montes':
        degradado(const Color(0xFFE3F2FD), const Color(0xFFCFD8DC));
        _f(
          _poligono([(0, .86), (.3, .8), (.6, .84), (1, .78), (1, 1), (0, 1)]),
          const Color(0xFF9E9E9E),
        );
        _rr(.4, -.05, .6, .5, .05, const Color(0xFFA1887F));
        // Espolones de atrás.
        for (final dx in const [-.09, .09]) {
          _ov(.5 + dx, .52, .05, .06, const Color(0xFF424242));
        }
        // Pezuña partida en dos dedos duros.
        for (final lado in const [-1.0, 1.0]) {
          _f(
            _poligono([
              (.5 + lado * .01, .5),
              (.5 + lado * .11, .5),
              (.5 + lado * .17, .8),
              (.5 + lado * .02, .8),
            ]),
            const Color(0xFF37474F),
          );
        }
        _halo(
          Rect.fromCenter(center: o(.5, .66), width: s * .44, height: s * .36),
        );
      case 'caballo-galope':
        degradado(const Color(0xFFE3F2FD), const Color(0xFFDCEDC8));
        c.drawRect(r(0, .84, 1, 1), _r(const Color(0xFF8BC34A)));
        _rr(.4, -.05, .6, .52, .05, const Color(0xFF6D4C41));
        // Mechón de pelo sobre el casco.
        _f(
          Path()
            ..moveTo(s * .36, s * .5)
            ..quadraticBezierTo(s * .5, s * .66, s * .64, s * .5)
            ..lineTo(s * .62, s * .58)
            ..quadraticBezierTo(s * .5, s * .7, s * .38, s * .58)
            ..close(),
          const Color(0xFF3E2723),
        );
        // Un solo dedo con un casco redondo.
        _f(
          _poligono([(.38, .58), (.62, .58), (.7, .86), (.3, .86)]),
          const Color(0xFF37474F),
        );
        _halo(
          Rect.fromCenter(center: o(.5, .72), width: s * .48, height: s * .34),
        );
      case 'nutria-huella':
        degradado(const Color(0xFFB3E5FC), const Color(0xFF4FC3F7));
        const dedos = [(.2, .4), (.33, .26), (.5, .21), (.67, .26), (.8, .4)];
        // Membrana entre los dedos, más clara.
        final web = Path()..moveTo(s * .5, s * .62);
        web.lineTo(s * dedos.first.$1, s * dedos.first.$2);
        for (var i = 1; i < dedos.length; i++) {
          final (xa, ya) = dedos[i - 1];
          final (xb, yb) = dedos[i];
          web.quadraticBezierTo(
            s * ((xa + xb) / 2 * .85 + .5 * .15),
            s * ((ya + yb) / 2 * .85 + .62 * .15),
            s * xb,
            s * yb,
          );
        }
        web.close();
        _f(web, const Color(0xFFBCAAA4));
        for (final (x, y) in dedos) {
          _trazo(o(.5, .6), o(x, y), .05, const Color(0xFF6D4C41));
          c.drawCircle(o(x, y), s * .03, _r(const Color(0xFF4E342E)));
        }
        _ov(.5, .66, .36, .3, const Color(0xFF6D4C41));
        _ov(.5, .68, .18, .13, const Color(0xFF4E342E));
        _halo(
          Rect.fromCenter(center: o(.5, .36), width: s * .62, height: s * .24),
        );
      default:
        pata(id);
    }
  }

  void terrenoHuella(String id) {
    const marca = Color(0xFF5D4037);
    switch (id) {
      case 'lobo-huella' || 'lince-huella':
        final nieve = id == 'lobo-huella';
        degradado(
          nieve ? const Color(0xFFECEFF1) : const Color(0xFFFFF3E0),
          nieve ? Colors.white : const Color(0xFFE6C88E),
        );
        for (final x in const [.12, .88]) {
          _f(
            _poligono([(x - .1, .5), (x, .12), (x + .1, .5)]),
            nieve ? const Color(0xFF2E7D32) : const Color(0xFF7C8F3A),
          );
        }
        // Un rastro en línea recta: pisa donde pisó. El lobo deja las uñas.
        for (var i = 0; i < 4; i++) {
          final x = .48 + (i.isEven ? -.05 : .05);
          final y = .9 - i * .19;
          ovalo(x, y, .09, .07, marca);
          for (final dx in const [-.04, -.014, .014, .04]) {
            final dedo = o(x + dx, y - .06 + dx.abs() * .4);
            c.drawCircle(dedo, s * .014, _r(marca));
            if (nieve) {
              c.drawLine(dedo, dedo - Offset(0, s * .03), _t(marca, s * .007));
            }
          }
        }
      case 'cabra-montes':
        terreno(id);
        // Huellas partidas en dos subiendo por la roca.
        for (final (x, y) in const [
          (.2, .76),
          (.36, .58),
          (.56, .46),
          (.72, .3),
        ]) {
          for (final dx in const [-.018, .018]) {
            ovalo(x + dx, y, .026, .06, const Color(0xFF424242));
          }
        }
      case 'nutria-huella':
        terreno(id);
        // Huellas de cinco dedos camino del río.
        for (final (x, y) in const [(.2, .82), (.3, .64), (.4, .46)]) {
          ovalo(x, y, .07, .05, marca);
          for (var i = 0; i < 5; i++) {
            final a = math.pi * (1.15 + i * .175);
            c.drawCircle(
              o(x + math.cos(a) * .06, y + math.sin(a) * .05),
              s * .011,
              _r(marca),
            );
          }
        }
      default:
        terreno(id);
    }
  }
}
