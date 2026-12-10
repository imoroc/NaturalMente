part of 'lupa_laboratorio.dart';

// Primeros planos de «Los árboles y las estaciones» (`estaciones`):
// - Fácil: el árbol de cada especie en primavera, otoño e invierno.
// - Medio: la hoja y el fruto con la lupa, la hoja al sol del verano y la
//   ramita en invierno.
// - Difícil: el climograma, la corteza junto a la hoja y la estación más dura
//   de su bosque.
// Los dibujos enseñan lo que pasa, sin marcas ni rótulos: el grupo lo deduce
// quien juega. Todo en coordenadas de 0 a 1 dentro de la lupa.

/// Especie de árbol de cada reto de «Los árboles y las estaciones».
String especieArbol(String id) => switch (id) {
  'haya-otono' || 'hayedo-niebla' => 'haya',
  'roble-bosque' || 'roble-lobulada' || 'robledal-humedo' => 'roble',
  'cerezo-valle' => 'cerezo',
  'pino-verde' || 'pino-acicula' => 'pino',
  'pinar-cumbre' => 'pino-negro',
  'encina-dehesa' || 'encina-coriacea' || 'encinar-seco' => 'encina',
  'alcornocal-corcho' => 'alcornoque',
  'olivo-campo' || 'olivo-lanceolada' => 'olivo',
  'castano-aserrada' => 'castano',
  'cedro-aguja' => 'cedro',
  _ => 'abeto',
};

bool _caduco(String especie) =>
    const {'haya', 'roble', 'cerezo', 'castano'}.contains(especie);

bool _conifera(String especie) =>
    const {'pino', 'pino-negro', 'cedro', 'abeto'}.contains(especie);

/// Clima del bosque de cada reto de Difícil.
String _climaBosque(String especie) => switch (especie) {
  'haya' || 'roble' => 'humedo',
  'encina' || 'alcornoque' => 'seco',
  _ => 'frio',
};

extension _LupaEstaciones on _L {
  Color get _lineaE => _tintaDieta.withValues(alpha: .8);

  // ------------------------------------------------------------ Árboles

  void _ramas(
    Offset p,
    double ang,
    double largo,
    double grosor,
    int nivel,
    Color color, {
    bool nieve = false,
  }) {
    final q = p + Offset(math.sin(ang), -math.cos(ang)) * largo;
    c.drawLine(
      p,
      q,
      _t(_lineaE, grosor + s * .008)..strokeCap = StrokeCap.round,
    );
    c.drawLine(p, q, _t(color, grosor)..strokeCap = StrokeCap.round);
    if (nieve && ang.abs() > .25) {
      c.drawLine(
        p - Offset(0, grosor * .5),
        q - Offset(0, grosor * .5),
        _t(Colors.white, grosor * .55)..strokeCap = StrokeCap.round,
      );
    }
    if (nivel == 0) return;
    _ramas(
      q,
      ang - .45,
      largo * .72,
      grosor * .62,
      nivel - 1,
      color,
      nieve: nieve,
    );
    _ramas(
      q,
      ang + .4,
      largo * .7,
      grosor * .62,
      nivel - 1,
      color,
      nieve: nieve,
    );
  }

  /// Copa de cada árbol de hoja ancha: círculos (x, y, radio) en unidades de
  /// la altura del árbol, medidos desde la base.
  List<(double, double, double)> _copa(String e) => switch (e) {
    'haya' => const [
      (0, -.72, .2),
      (-.17, -.6, .15),
      (.17, -.6, .15),
      (-.1, -.86, .14),
      (.1, -.86, .14),
      (0, -.52, .14),
      (-.22, -.76, .11),
      (.22, -.76, .11),
    ],
    'roble' || 'castano' => const [
      (0, -.66, .2),
      (-.24, -.6, .16),
      (.24, -.6, .16),
      (-.12, -.82, .15),
      (.14, -.8, .15),
      (-.34, -.7, .1),
      (.34, -.68, .1),
    ],
    'cerezo' => const [
      (0, -.66, .2),
      (-.19, -.6, .14),
      (.19, -.6, .14),
      (-.08, -.8, .14),
      (.1, -.8, .14),
    ],
    'olivo' => const [
      (-.16, -.62, .13),
      (.12, -.66, .14),
      (0, -.8, .12),
      (.27, -.54, .09),
      (-.29, -.52, .09),
    ],
    _ => const [
      (0, -.6, .2),
      (-.22, -.55, .16),
      (.22, -.55, .16),
      (-.1, -.74, .15),
      (.12, -.74, .15),
      (-.35, -.5, .1),
      (.35, -.5, .1),
    ],
  };

  Color _verdeCopa(String e, String estacion) {
    if (_caduco(e) && estacion == 'primavera') {
      return const Color(0xFF8BC34A);
    }
    if (estacion == 'otono' && _caduco(e)) {
      return switch (e) {
        'haya' => const Color(0xFFC56A2B),
        'roble' => const Color(0xFFB5832F),
        'cerezo' => const Color(0xFFD9542B),
        _ => const Color(0xFFD4A22B),
      };
    }
    return switch (e) {
      'encina' => const Color(0xFF3B6B35),
      'alcornoque' => const Color(0xFF44703A),
      'olivo' => const Color(0xFF8FAE7A),
      'roble' || 'castano' => const Color(0xFF4E9A3E),
      _ => const Color(0xFF5DAE48),
    };
  }

  Color _colorTronco(String e) => switch (e) {
    'haya' => const Color(0xFFA8A8A0),
    'cerezo' => const Color(0xFF7B4A3A),
    'olivo' => const Color(0xFF8D8478),
    'alcornoque' => const Color(0xFFB0703A),
    'encina' => const Color(0xFF5D4A3E),
    _ => const Color(0xFF6D4C41),
  };

  /// El árbol de la especie [e] en la [estacion] (primavera, otono o
  /// invierno), con la base en ([x], [y]) y [alto] de altura.
  void _arbol(
    String e,
    double x,
    double y,
    double alto,
    String estacion, {
    bool nieve = true,
  }) {
    if (_conifera(e)) {
      _arbolConifera(e, x, y, alto, invierno: estacion == 'invierno' && nieve);
      return;
    }
    final tronco = _colorTronco(e);
    final corto = e == 'encina' || e == 'alcornoque' || e == 'olivo';
    final arriba = y - alto * (corto ? .32 : .42);
    final ancho = alto * (corto ? .065 : .05);
    if (e == 'olivo') {
      // Tronco retorcido, con dos brazos.
      _f(
        Path()
          ..moveTo(s * (x - ancho * 1.4), s * y)
          ..cubicTo(
            s * (x + ancho),
            s * (y - alto * .1),
            s * (x - ancho * 1.5),
            s * (y - alto * .22),
            s * (x - ancho * .2),
            s * arriba,
          )
          ..lineTo(s * (x + ancho * .8), s * arriba)
          ..cubicTo(
            s * (x - ancho * .2),
            s * (y - alto * .2),
            s * (x + ancho * 2),
            s * (y - alto * .1),
            s * (x + ancho * 1.4),
            s * y,
          )
          ..close(),
        tronco,
      );
    } else {
      _f(
        Path()
          ..moveTo(s * (x - ancho), s * y)
          ..quadraticBezierTo(
            s * (x - ancho * .5),
            s * (y + arriba) / 2,
            s * (x - ancho * .45),
            s * arriba,
          )
          ..lineTo(s * (x + ancho * .45), s * arriba)
          ..quadraticBezierTo(
            s * (x + ancho * .5),
            s * (y + arriba) / 2,
            s * (x + ancho),
            s * y,
          )
          ..close(),
        tronco,
      );
      if (e == 'alcornoque') {
        // La parte baja, sin corcho, rojiza.
        c.drawRect(
          Rect.fromLTRB(
            s * (x - ancho * .9),
            s * (y - alto * .14),
            s * (x + ancho * .9),
            s * (y - .005),
          ),
          _r(const Color(0xCCB4482A)),
        );
      }
      if (e == 'cerezo') {
        for (var k = 1; k < 5; k++) {
          final yy = y - (y - arriba) * k / 5;
          c.drawLine(
            o(x - ancho * .4, yy),
            o(x + ancho * .3, yy),
            _t(const Color(0x88D7A88E), s * .004),
          );
        }
      }
    }
    final desnudo = _caduco(e) && estacion == 'invierno';
    final otono = _caduco(e) && estacion == 'otono';
    for (final ang in const [-.55, .05, .5]) {
      _ramas(
        o(x, arriba),
        ang,
        s * alto * (desnudo ? .26 : (otono ? .22 : .16)),
        s * alto * .03,
        desnudo ? 3 : (otono ? 2 : 1),
        tronco,
        nieve: desnudo && nieve,
      );
    }
    if (desnudo) {
      return;
    }
    var bolas = [
      for (final (dx, dy, rr) in _copa(e))
        (x + dx * alto, y + dy * alto, rr * alto),
    ];
    if (otono) {
      // Ya se le han caído muchas hojas: la copa está más clara y se ven
      // las ramas.
      bolas = [
        for (var i = 0; i < bolas.length; i++)
          if (i.isEven) bolas[i],
      ];
    }
    final copa = _bolas(bolas);
    final verde = _verdeCopa(e, estacion);
    final florido = e == 'cerezo' && estacion == 'primavera';
    _f(copa, florido ? const Color(0xFFFBE3EC) : verde);
    c.save();
    c.clipPath(copa);
    // Matices de la copa.
    for (final (bx, by, br) in bolas) {
      c.drawArc(
        Rect.fromCircle(center: o(bx, by), radius: s * br * .7),
        math.pi * 1.1,
        math.pi * .7,
        false,
        _t(Colors.white.withValues(alpha: .25), s * .012),
      );
    }
    final siembra = (x * 1000).round();
    for (var i = 0; i < 26; i++) {
      final (bx, by, br) = bolas[i % bolas.length];
      final a = (siembra + i * 47) % 360 * math.pi / 180;
      final d = br * (.2 + (i * 31 % 70) / 100);
      final p = o(bx + math.cos(a) * d, by + math.sin(a) * d);
      if (florido) {
        for (var k = 0; k < 5; k++) {
          final ak = k * 2 * math.pi / 5;
          c.drawCircle(
            p + Offset(math.cos(ak), math.sin(ak)) * s * .008,
            s * .007,
            _r(const Color(0xFFF8BBD0)),
          );
        }
        c.drawCircle(p, s * .004, _r(const Color(0xFFFFD54F)));
      } else {
        c.drawCircle(
          p,
          s * .01,
          _r(Color.lerp(verde, Colors.black, .18)!.withValues(alpha: .6)),
        );
      }
    }
    c.restore();
    if (estacion == 'invierno' && nieve) {
      for (final (bx, by, br) in bolas) {
        c.drawArc(
          Rect.fromCircle(center: o(bx, by), radius: s * br),
          math.pi * 1.2,
          math.pi * .6,
          false,
          _t(Colors.white, s * .022)..strokeCap = StrokeCap.round,
        );
      }
    }
    // Frutos de cada estación.
    void frutos(Color color, double radio, int n) {
      for (var i = 0; i < n; i++) {
        final (bx, by, br) = bolas[(i * 3) % bolas.length];
        final a = (i * 73 + 20) % 360 * math.pi / 180;
        final p = o(bx + math.cos(a) * br * .55, by + math.sin(a) * br * .55);
        c.drawCircle(p, s * radio, _r(color));
        c.drawCircle(p, s * radio, _t(_lineaE, s * .004));
      }
    }

    if (e == 'cerezo' && estacion == 'verano') {
      frutos(const Color(0xFFC62828), .014, 9);
    }
    if (e == 'olivo' && estacion != 'primavera') {
      frutos(const Color(0xFF4A3B52), .011, 8);
    }
    if ((e == 'encina' || e == 'alcornoque') && estacion == 'otono') {
      frutos(const Color(0xFFB08A55), .011, 7);
    }
  }

  void _arbolConifera(
    String e,
    double x,
    double y,
    double alto, {
    required bool invierno,
  }) {
    if (e == 'pino') {
      // Tronco alto y anaranjado arriba, con la copa en lo alto.
      _f(
        Path()
          ..moveTo(s * (x - alto * .035), s * y)
          ..lineTo(s * (x - alto * .018), s * (y - alto * .8))
          ..lineTo(s * (x + alto * .018), s * (y - alto * .8))
          ..lineTo(s * (x + alto * .035), s * y)
          ..close(),
        const Color(0xFFB86B3E),
      );
      for (final (dx, dy) in const [
        (-.16, -.62),
        (.17, -.66),
        (-.12, -.78),
        (.12, -.8),
      ]) {
        c.drawLine(
          o(x, y + dy * alto + .02),
          o(x + dx * alto, y + dy * alto),
          _t(const Color(0xFF8D5A3A), s * alto * .018),
        );
      }
      final bolas = [
        for (final (dx, dy, rr) in const [
          (0, -.86, .12),
          (-.16, -.78, .1),
          (.17, -.8, .1),
          (-.07, -.96, .09),
          (.09, -.95, .08),
          (-.22, -.64, .07),
          (.22, -.67, .07),
        ])
          (x + dx * alto, y + dy * alto, rr * alto),
      ];
      final copa = _bolas(bolas);
      _f(copa, const Color(0xFF2E6B3A));
      c.save();
      c.clipPath(copa);
      for (var i = 0; i < 40; i++) {
        final (bx, by, br) = bolas[i % bolas.length];
        final a = i * 2.4;
        final p = o(bx + math.cos(a) * br * .6, by + math.sin(a) * br * .6);
        c.drawLine(
          p,
          p + Offset(s * .012, -s * .018),
          _t(const Color(0xFF5E9A5E), s * .005),
        );
      }
      c.restore();
      for (final (dx, dy) in const [(-.1, -.8), (.12, -.84)]) {
        c.drawOval(
          Rect.fromCenter(
            center: o(x + dx * alto, y + dy * alto + .02),
            width: s * .02,
            height: s * .03,
          ),
          _r(const Color(0xFF8D5A32)),
        );
      }
      if (invierno) {
        for (final (bx, by, br) in bolas) {
          c.drawArc(
            Rect.fromCircle(center: o(bx, by), radius: s * br),
            math.pi * 1.2,
            math.pi * .6,
            false,
            _t(Colors.white, s * .02)..strokeCap = StrokeCap.round,
          );
        }
      }
      return;
    }
    // Pino negro, cedro y abeto: copa en cono, en pisos.
    final color = switch (e) {
      'cedro' => const Color(0xFF5E8C7A),
      'pino-negro' => const Color(0xFF26503A),
      _ => const Color(0xFF1B5E20),
    };
    _tronco(x, y, y - alto * .2, alto * .03);
    final pisos = e == 'cedro' ? 4 : 5;
    for (var i = 0; i < pisos; i++) {
      final arriba = y - alto + i * alto * (.8 / pisos);
      final abajo = arriba + alto * (e == 'cedro' ? .2 : .26);
      final ancho = alto * (.08 + i * (e == 'cedro' ? .09 : .06));
      final p = e == 'cedro'
          ? (Path()..addOval(
              Rect.fromLTRB(
                s * (x - ancho),
                s * (abajo - alto * .08),
                s * (x + ancho),
                s * abajo,
              ),
            ))
          : (Path()
              ..moveTo(s * x, s * arriba)
              ..lineTo(s * (x + ancho * .55), s * (abajo - alto * .1))
              ..lineTo(s * (x + ancho * .5), s * (abajo - alto * .08))
              ..lineTo(s * (x + ancho), s * abajo)
              ..quadraticBezierTo(
                s * x,
                s * (abajo - alto * .05),
                s * (x - ancho),
                s * abajo,
              )
              ..lineTo(s * (x - ancho * .5), s * (abajo - alto * .08))
              ..lineTo(s * (x - ancho * .55), s * (abajo - alto * .1))
              ..close());
      _f(p, color);
      if (invierno) {
        c.drawPath(
          Path()
            ..moveTo(s * (x - ancho * .6), s * (abajo - alto * .07))
            ..quadraticBezierTo(
              s * x,
              s * (abajo - alto * .13),
              s * (x + ancho * .6),
              s * (abajo - alto * .07),
            ),
          _t(Colors.white, s * .014)..strokeCap = StrokeCap.round,
        );
      }
    }
    if (e == 'cedro') {
      // La guía de arriba, un poco caída.
      c.drawPath(
        Path()
          ..moveTo(s * x, s * (y - alto * .82))
          ..quadraticBezierTo(
            s * x,
            s * (y - alto * 1.02),
            s * (x + alto * .06),
            s * (y - alto * .98),
          ),
        _t(color, s * .012),
      );
    }
  }

  // ------------------------------------------------------------ Escenas

  void _cielo(String estacion) {
    switch (estacion) {
      case 'otono':
        degradado(const Color(0xFFB8C9DC), const Color(0xFFF6E8D2));
        _nube(.72, .18, .9);
      case 'invierno':
        degradado(const Color(0xFFA9B8C2), const Color(0xFFE7EDF0));
      case 'verano':
        degradado(const Color(0xFF7FC8F2), const Color(0xFFFFF1D0));
        _sol(.8, .17);
      default:
        degradado(const Color(0xFF9FD8F5), const Color(0xFFE6F5FC));
        _sol(.8, .17);
    }
  }

  void _sueloEstacion(String estacion, double y) {
    switch (estacion) {
      case 'otono':
        _suelo(y, const Color(0xFFB9A46A));
      case 'invierno':
        _suelo(y, const Color(0xFFF7FAFC));
      default:
        _suelo(y, const Color(0xFFA5D46A));
        for (final (fx, fy) in const [
          (.18, .06),
          (.3, .1),
          (.7, .08),
          (.82, .05),
        ]) {
          c.drawCircle(o(fx, y + fy), s * .009, _r(Colors.white));
          c.drawCircle(o(fx, y + fy), s * .004, _r(const Color(0xFFFFD54F)));
        }
    }
  }

  void _copos(int n, {double tam = .008}) {
    for (var i = 0; i < n; i++) {
      final x = (i * 37 % 100) / 100;
      final y = .05 + (i * 61 % 90) / 100;
      c.drawCircle(o(x, y), s * tam * (1 + (i % 3) * .3), _r(Colors.white));
    }
  }

  void _hojaSuelta(Offset p, double giro, Color color, {double t = 1}) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(giro);
    final h = Path()
      ..moveTo(-s * .022 * t, 0)
      ..quadraticBezierTo(0, -s * .016 * t, s * .022 * t, 0)
      ..quadraticBezierTo(0, s * .016 * t, -s * .022 * t, 0)
      ..close();
    c.drawPath(h, _r(color));
    c.drawPath(h, _t(_lineaE, s * .004));
    c.restore();
  }

  Color _colorOtono(String e) => _verdeCopa(e, 'otono');

  // --------------------------------------------------------------- Fácil

  void estacionFacil(String id, int modo) {
    final e = especieArbol(id);
    final estacion = switch (modo) {
      0 => 'primavera',
      1 => 'otono',
      _ => 'invierno',
    };
    _cielo(estacion);
    _sueloEstacion(estacion, .82);
    if (estacion == 'otono' && _caduco(e)) {
      // Hojas caídas al pie del árbol.
      for (var i = 0; i < 16; i++) {
        final x = .28 + (i * 37 % 100) / 100 * .44;
        final y = .82 + (i * 53 % 100) / 1000;
        _hojaSuelta(o(x, y), i * .7, _colorOtono(e));
      }
    }
    _arbol(
      e,
      .5,
      .86,
      _conifera(e) ? .62 : .6,
      estacion == 'primavera' && e == 'cerezo' ? 'primavera' : estacion,
    );
    if (estacion == 'otono') {
      // El viento de otoño.
      for (final y in const [.3, .42]) {
        c.drawPath(
          Path()
            ..moveTo(s * .08, s * y)
            ..quadraticBezierTo(s * .2, s * (y - .03), s * .3, s * y),
          _t(const Color(0xAAFFFFFF), s * .01)..strokeCap = StrokeCap.round,
        );
      }
      if (_caduco(e)) {
        for (final (x, y, g) in const [
          (.2, .5, .4),
          (.78, .42, 1.2),
          (.84, .62, 2.1),
          (.16, .7, .9),
          (.68, .74, 2.6),
        ]) {
          _hojaSuelta(o(x, y), g, _colorOtono(e), t: 1.3);
        }
      }
    }
    if (estacion == 'invierno') {
      _copos(34);
    }
  }

  // --------------------------------------------------------------- Hojas

  /// Contorno de la hoja de [e] en unidades: base abajo (0, .5) y punta
  /// arriba (0, -.5).
  Path _contornoHoja(String e) {
    double ancho(double u) {
      final s1 = math.sin(math.pi * u);
      return switch (e) {
        'roble' =>
          .32 *
              math.pow(s1, .8) *
              (.6 + .4 * math.cos(math.pi * 4.5 * u).abs()),
        'castano' => .17 * math.pow(s1, .7) * (1 + .1 * ((u * 16) % 1)),
        'haya' =>
          .27 * math.pow(s1, .6) * (1 + .04 * math.sin(2 * math.pi * 6 * u)),
        'encina' || 'alcornoque' =>
          .26 *
              math.pow(s1, .6) *
              (1 +
                  .14 *
                      math.pow(math.max(0, math.sin(2 * math.pi * 4 * u)), 4)),
        _ => .1 * math.pow(s1, .8),
      }.toDouble();
    }

    final largo = switch (e) {
      'encina' || 'alcornoque' => .7,
      _ => 1.0,
    };
    final p = Path()..moveTo(0, largo / 2);
    const n = 90;
    for (var i = 1; i <= n; i++) {
      final u = i / n;
      p.lineTo(ancho(u), largo / 2 - u * largo);
    }
    for (var i = n - 1; i >= 0; i--) {
      final u = i / n;
      p.lineTo(-ancho(u), largo / 2 - u * largo);
    }
    return p..close();
  }

  /// Hoja (o agujas) de [e], en [centro], a escala [t] y girada [giro].
  /// Con [enves] se ve por debajo.
  void _hoja(
    String e,
    Offset centro,
    double t,
    double giro, {
    bool enves = false,
    Color? tinte,
    bool escarcha = false,
  }) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    c.translate(-centro.dx, -centro.dy);
    _pieza(centro, t, (b) {
      final linea = _lineaE;
      if (_conifera(e)) {
        switch (e) {
          case 'cedro':
            c.drawLine(
              const Offset(0, .5),
              const Offset(0, .2),
              _t(const Color(0xFF6D4C41), .05),
            );
            for (var i = 0; i < 19; i++) {
              final a = -math.pi / 2 + (i - 9) * .15;
              final fin =
                  const Offset(0, .2) +
                  Offset(math.cos(a), math.sin(a)) * (.26 + (i % 3) * .03);
              c.drawLine(const Offset(0, .2), fin, _t(linea, .03));
              c.drawLine(
                const Offset(0, .2),
                fin,
                _t(tinte ?? const Color(0xFF5E8C7A), .018),
              );
            }
          case 'abeto':
            c.drawLine(
              const Offset(0, .5),
              const Offset(0, -.5),
              _t(const Color(0xFF6D4C41), .04),
            );
            for (var y = -.44; y < .46; y += .06) {
              for (final lado in const [-1.0, 1.0]) {
                final hoja = Path()
                  ..addRRect(
                    RRect.fromRectAndRadius(
                      Rect.fromLTWH(lado > 0 ? .01 : -.19, y - .016, .18, .032),
                      const Radius.circular(.016),
                    ),
                  );
                c.drawPath(hoja, _r(tinte ?? const Color(0xFF2E6B3A)));
                c.drawPath(hoja, _t(linea, .006));
                if (enves) {
                  for (final dy in const [-.006, .006]) {
                    c.drawLine(
                      Offset(lado * .04, y + dy),
                      Offset(lado * .16, y + dy),
                      _t(Colors.white, .005),
                    );
                  }
                }
              }
            }
          default:
            // Dos agujas largas que salen de una vaina.
            final largo = e == 'pino-negro' ? .7 : .9;
            for (final lado in const [-1.0, 1.0]) {
              final aguja = Path()
                ..moveTo(0, .4)
                ..quadraticBezierTo(
                  lado * .1,
                  .4 - largo * .5,
                  lado * .14,
                  .4 - largo,
                );
              c.drawPath(aguja, _t(linea, .05)..strokeCap = StrokeCap.round);
              c.drawPath(
                aguja,
                _t(tinte ?? const Color(0xFF2E7D32), .032)
                  ..strokeCap = StrokeCap.round,
              );
            }
            _f(
              Path()..addRRect(
                RRect.fromRectAndRadius(
                  const Rect.fromLTRB(-.03, .36, .03, .5),
                  const Radius.circular(.01),
                ),
              ),
              const Color(0xFF8D6E63),
              borde: b,
            );
        }
        if (escarcha) {
          c.drawLine(
            const Offset(-.2, -.1),
            const Offset(.2, -.14),
            _t(Colors.white, .05)..strokeCap = StrokeCap.round,
          );
        }
        return;
      }
      final contorno = _contornoHoja(e);
      final arriba = switch (e) {
        'roble' => const Color(0xFF6DAF4B),
        'castano' => const Color(0xFF5EA548),
        'haya' => const Color(0xFF7CB342),
        'olivo' => const Color(0xFF5F7F4A),
        _ => const Color(0xFF3F6E3A),
      };
      final abajo = switch (e) {
        'olivo' => const Color(0xFFC8D3C4),
        'encina' || 'alcornoque' => const Color(0xFFD2D8C8),
        _ => Color.lerp(arriba, Colors.white, .3)!,
      };
      final color = tinte ?? (enves ? abajo : arriba);
      if (escarcha) {
        c.drawPath(contorno, _t(Colors.white, .05));
      }
      _f(contorno, color, borde: b);
      // Nervios.
      final largo = e == 'encina' || e == 'alcornoque' ? .7 : 1.0;
      c.drawLine(
        Offset(0, largo / 2 + .06),
        Offset(0, -largo / 2 + .04),
        _t(Color.lerp(color, Colors.black, .25)!, .014),
      );
      if (e != 'olivo') {
        for (var k = 1; k < (e == 'castano' ? 14 : 7); k++) {
          final y = largo / 2 - k * largo / (e == 'castano' ? 14 : 7);
          for (final lado in const [-1.0, 1.0]) {
            c.drawLine(
              Offset(0, y),
              Offset(lado * .12, y - .07),
              _t(Color.lerp(color, Colors.black, .18)!, .006),
            );
          }
        }
      }
      if (enves && e != 'haya') {
        // Pelusilla o brillo plateado del envés.
        for (var i = 0; i < 24; i++) {
          final y = -largo / 2 + (i * 37 % 100) / 100 * largo;
          final x = ((i * 53 % 100) / 100 - .5) * .1;
          c.drawCircle(Offset(x, y), .008, _r(const Color(0xAAFFFFFF)));
        }
      }
      if (!enves && (e == 'encina' || e == 'olivo' || e == 'alcornoque')) {
        // Brillo de la cera.
        c.drawLine(
          Offset(-.04, -largo * .3),
          Offset(-.06, largo * .1),
          _t(const Color(0x66FFFFFF), .02)..strokeCap = StrokeCap.round,
        );
      }
    });
    c.restore();
  }

  void _fruto(String e, Offset centro, double t) {
    switch (e) {
      case 'roble' || 'encina' || 'alcornoque':
        semilla('bellota-ardilla', centro, t * 1.1);
      case 'castano':
        _pieza(centro, t, (b) {
          for (var i = 0; i < 26; i++) {
            final a = i * 2 * math.pi / 26;
            final d = Offset(math.cos(a), math.sin(a));
            c.drawLine(d * .1, d * .17, _t(const Color(0xFF8BAA3A), .01));
          }
          _f(
            Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: .11)),
            const Color(0xFFA5C04A),
            borde: b,
          );
          // Se abre y asoman las castañas.
          _f(
            Path()
              ..moveTo(-.07, -.06)
              ..quadraticBezierTo(0, -.12, .07, -.06)
              ..quadraticBezierTo(0, .02, -.07, -.06)
              ..close(),
            const Color(0xFF6D4C41),
            borde: b,
          );
          c.drawCircle(
            const Offset(-.02, -.07),
            .012,
            _r(const Color(0x66FFFFFF)),
          );
        });
      case 'olivo':
        _pieza(centro, t, (b) {
          c.drawLine(
            const Offset(0, -.12),
            const Offset(0, .02),
            _t(const Color(0xFF6D7F4A), .012),
          );
          for (final (x, y) in const [(-.05, .04), (.05, .05), (0.0, .1)]) {
            _f(
              Path()..addOval(
                Rect.fromCenter(center: Offset(x, y), width: .06, height: .085),
              ),
              const Color(0xFF4A3B52),
              borde: b * .7,
            );
            c.drawCircle(
              Offset(x - .012, y - .02),
              .008,
              _r(const Color(0x77FFFFFF)),
            );
          }
        });
      case 'cedro':
        _pieza(centro, t, (b) {
          _f(
            Path()..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: .14, height: .2),
                const Radius.circular(.06),
              ),
            ),
            const Color(0xFF9C8A6A),
            borde: b,
          );
          for (var y = -.07; y < .09; y += .04) {
            c.drawLine(
              Offset(-.06, y),
              Offset(.06, y),
              _t(const Color(0x885D4037), .006),
            );
          }
        });
      default:
        _pina(centro, t * .32);
    }
  }

  // --------------------------------------------------------------- Medio

  /// Cómo es la hoja: ancha y fina, dura con cera o en aguja.
  String _tipoHoja(String e) => switch (e) {
    'roble' || 'castano' || 'haya' => 'ancha',
    'encina' || 'olivo' || 'alcornoque' => 'dura',
    _ => 'aguja',
  };

  void hojaMedio(String id, int modo) {
    final e = especieArbol(id);
    switch (modo) {
      case 0:
        _lupaHoja(e);
      case 1:
        _calorHoja(e);
      default:
        _frioRamita(e);
    }
  }

  void _lupaHoja(String e) {
    if (!conFondo) {
      if (e != 'olivo') _fruto(e, o(.7, .72), .85);
      return;
    }
    degradado(const Color(0xFFF6FBEF), const Color(0xFFE5F1D8));
    if (_tipoHoja(e) == 'dura') {
      // Por arriba y por debajo.
      _hoja(e, o(.36, .44), .55, -.35);
      _hoja(e, o(.62, .42), .55, .3, enves: true);
    } else if (e == 'cedro' || e == 'pino') {
      _hoja(e, o(.42, .46), .62, -.2);
    } else {
      _hoja(e, o(.44, .46), .62, -.35);
    }
    _fruto(e, o(.7, .72), .85);
  }

  void _calorHoja(String e) {
    degradado(const Color(0xFFFFD98A), const Color(0xFFFFF4DC));
    // Sol fuerte.
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawLine(
        o(.22, .2) + Offset(math.cos(a), math.sin(a)) * s * .1,
        o(.22, .2) + Offset(math.cos(a), math.sin(a)) * s * .15,
        _t(const Color(0xFFFFB300), s * .012)..strokeCap = StrokeCap.round,
      );
    }
    c.drawCircle(o(.22, .2), s * .08, _r(const Color(0xFFFFCA28)));
    c.drawCircle(o(.22, .2), s * .08, _t(const Color(0xFFF9A825), s * .008));
    // Termómetro muy alto.
    _rr(.8, .3, .86, .72, .03, Colors.white);
    c.drawRect(r(.815, .36, .845, .7), _r(const Color(0xFFE53935)));
    _ov(.83, .74, .08, .08, const Color(0xFFE53935));
    final tipo = _tipoHoja(e);
    final centro = o(.5, .62);
    if (tipo == 'ancha') {
      // Hoja blanda: se arruga y amarillea.
      _hoja(
        e,
        centro,
        .5,
        -.9,
        tinte: Color.lerp(
          _verdeCopa(e, 'verano'),
          const Color(0xFFC0A040),
          .45,
        ),
      );
    } else {
      _hoja(e, centro, .5, -.4);
    }
    // El vapor de agua que pierde.
    final vapores = switch (tipo) {
      'ancha' => const [
        (.34, .44),
        (.44, .38),
        (.54, .42),
        (.62, .36),
        (.4, .5),
        (.58, .5),
      ],
      'dura' => const [(.5, .44)],
      _ => const <(double, double)>[],
    };
    for (final (x, y) in vapores) {
      c.drawPath(
        Path()
          ..moveTo(s * x, s * y)
          ..quadraticBezierTo(
            s * (x - .025),
            s * (y - .04),
            s * x,
            s * (y - .08),
          )
          ..quadraticBezierTo(
            s * (x + .025),
            s * (y - .12),
            s * x,
            s * (y - .16),
          ),
        _t(const Color(0xCC90CAF9), s * .012)..strokeCap = StrokeCap.round,
      );
    }
    if (tipo == 'dura') {
      // El sol rebota en la cera.
      for (final (x, y) in const [(.4, .5), (.6, .56)]) {
        c.drawLine(
          o(x, y),
          o(x - .05, y - .07),
          _t(Colors.white, s * .01)..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _frioRamita(String e) {
    degradado(const Color(0xFFA9B8C2), const Color(0xFFE7EDF0));
    _suelo(.8, const Color(0xFFF7FAFC));
    _copos(30);
    // La ramita, de lado a lado.
    _trazo(o(.04, .44), o(.96, .38), .03, const Color(0xFF6D4C41));
    c.drawLine(o(.04, .425), o(.96, .365), _t(Colors.white, s * .012));
    final tipo = _tipoHoja(e);
    if (tipo == 'ancha') {
      // Sin hojas: solo yemas cerradas, y la hoja seca en el suelo.
      for (final x in const [.2, .4, .6, .8]) {
        final y = .44 - (x - .04) * .065;
        _f(
          Path()
            ..moveTo(s * (x - .015), s * y)
            ..quadraticBezierTo(s * x, s * (y - .06), s * (x + .015), s * y)
            ..close(),
          const Color(0xFF8D5A3A),
        );
      }
      _hoja(e, o(.56, .82), .3, 1.4, tinte: const Color(0xFFA0764A));
    } else if (tipo == 'dura') {
      for (final (x, g) in const [
        (.2, -.9),
        (.34, .8),
        (.5, -.8),
        (.64, .9),
        (.8, -.85),
      ]) {
        final y = .44 - (x - .04) * .065;
        _hoja(
          e,
          o(x, y + (g > 0 ? .07 : -.07)),
          .22,
          g > 0 ? math.pi - .4 : .4,
          escarcha: true,
        );
      }
    } else {
      for (final x in const [.18, .34, .5, .66, .82]) {
        final y = .44 - (x - .04) * .065;
        if (e == 'cedro') {
          _hoja(e, o(x, y - .1), .4, 0, escarcha: true);
        } else {
          _hoja(e, o(x - .03, y - .08), .2, -.7, escarcha: true);
          _hoja(e, o(x + .04, y - .07), .2, .5, escarcha: true);
        }
      }
    }
  }

  // ------------------------------------------------------------- Difícil

  void bosqueDificil(String id, int modo) {
    final e = especieArbol(id);
    switch (modo) {
      case 0:
        _climograma(id);
      case 1:
        _cortezaYHoja(e);
      default:
        _estacionCritica(e);
    }
  }

  void _climograma(String id) {
    final (lluvia, temperatura) = switch (id) {
      'hayedo-niebla' => (
        const [150, 130, 120, 110, 100, 80, 60, 70, 100, 140, 160, 170],
        const [6, 7, 9, 10, 13, 16, 18, 18, 16, 13, 9, 7],
      ),
      'robledal-humedo' => (
        const [130, 115, 110, 100, 90, 70, 50, 60, 90, 120, 140, 150],
        const [7, 8, 10, 11, 14, 17, 19, 19, 17, 14, 10, 8],
      ),
      'encinar-seco' => (
        const [50, 45, 40, 45, 40, 20, 5, 8, 30, 55, 60, 55],
        const [7, 8, 11, 13, 17, 22, 26, 26, 21, 16, 11, 8],
      ),
      'alcornocal-corcho' => (
        const [80, 70, 60, 50, 40, 15, 3, 5, 25, 70, 90, 90],
        const [9, 10, 12, 14, 17, 21, 25, 25, 22, 17, 13, 10],
      ),
      'pinar-cumbre' => (
        const [110, 100, 110, 120, 130, 100, 80, 90, 100, 120, 120, 110],
        const [-6, -5, -2, 1, 5, 9, 12, 12, 8, 3, -2, -5],
      ),
      _ => (
        const [120, 110, 110, 110, 120, 100, 80, 90, 100, 120, 130, 130],
        const [-3, -2, 1, 4, 8, 12, 15, 15, 11, 7, 2, -2],
      ),
    };
    fondo(const Color(0xFFFDFCF6));
    const base = .72;
    const izquierda = .17;
    const paso = .055;
    double yT(int t) => base - (t + 10) * .0125;
    // Rejilla y ejes.
    for (var t = -10; t <= 30; t += 10) {
      c.drawLine(
        o(izquierda - .01, yT(t)),
        o(.84, yT(t)),
        _t(const Color(0x22000000), s * .003),
      );
    }
    // La línea de 0 °C, discontinua.
    for (var x = izquierda; x < .84; x += .03) {
      c.drawLine(
        o(x, yT(0)),
        o(x + .015, yT(0)),
        _t(const Color(0xFF90A4AE), s * .006),
      );
    }
    c.drawLine(
      o(izquierda - .01, .22),
      o(izquierda - .01, base),
      _t(_lineaE, s * .008),
    );
    c.drawLine(o(izquierda - .01, base), o(.84, base), _t(_lineaE, s * .008));
    for (var m = 0; m < 12; m++) {
      final x = izquierda + m * paso;
      final alto = lluvia[m] * .0022;
      final nieve = temperatura[m] <= 0;
      final barra = Rect.fromLTRB(
        s * (x + .006),
        s * (base - alto),
        s * (x + paso - .006),
        s * base,
      );
      c.drawRect(barra, _r(nieve ? Colors.white : const Color(0xFF42A5F5)));
      c.drawRect(barra, _t(const Color(0xFF1565C0), s * .004));
      if (nieve) {
        final p = o(x + paso / 2, base - alto - .025);
        for (var k = 0; k < 3; k++) {
          final a = k * math.pi / 3;
          c.drawLine(
            p - Offset(math.cos(a), math.sin(a)) * s * .012,
            p + Offset(math.cos(a), math.sin(a)) * s * .012,
            _t(const Color(0xFF64B5F6), s * .004),
          );
        }
      }
    }
    // Temperatura.
    final linea = Path();
    for (var m = 0; m < 12; m++) {
      final p = o(izquierda + m * paso + paso / 2, yT(temperatura[m]));
      m == 0 ? linea.moveTo(p.dx, p.dy) : linea.lineTo(p.dx, p.dy);
    }
    c.drawPath(
      linea,
      _t(const Color(0xFFE53935), s * .012)..strokeJoin = StrokeJoin.round,
    );
    for (var m = 0; m < 12; m++) {
      final p = o(izquierda + m * paso + paso / 2, yT(temperatura[m]));
      c.drawCircle(p, s * .01, _r(Colors.white));
      c.drawCircle(p, s * .01, _t(const Color(0xFFE53935), s * .006));
    }
    // Las estaciones, debajo: invierno, primavera, verano y otoño.
    const colores = [
      Color(0xFF90CAF9),
      Color(0xFFA5D6A7),
      Color(0xFFFFE082),
      Color(0xFFFFB74D),
    ];
    for (var k = 0; k < 4; k++) {
      final desde = izquierda + (k * 3 - 1).clamp(0, 12) * paso;
      final hasta = izquierda + (k * 3 + 2).clamp(0, 12) * paso;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            s * (desde + .004),
            s * (base + .025),
            s * (hasta - .004),
            s * (base + .055),
          ),
          Radius.circular(s * .01),
        ),
        _r(colores[k]),
      );
    }
    // Diciembre vuelve a ser invierno.
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          s * (izquierda + 11 * paso + .004),
          s * (base + .025),
          s * (izquierda + 12 * paso - .004),
          s * (base + .055),
        ),
        Radius.circular(s * .01),
      ),
      _r(colores[0]),
    );
    // Iconos de las estaciones.
    final yi = base + .095;
    final xs = [
      izquierda + .5 * paso,
      izquierda + 3.5 * paso,
      izquierda + 6.5 * paso,
      izquierda + 9.5 * paso,
    ];
    // Copo.
    for (var k = 0; k < 3; k++) {
      final a = k * math.pi / 3;
      c.drawLine(
        o(xs[0], yi) - Offset(math.cos(a), math.sin(a)) * s * .02,
        o(xs[0], yi) + Offset(math.cos(a), math.sin(a)) * s * .02,
        _t(const Color(0xFF1E88E5), s * .006),
      );
    }
    // Flor.
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * math.pi / 5;
      c.drawCircle(
        o(xs[1], yi) + Offset(math.cos(a), math.sin(a)) * s * .012,
        s * .01,
        _r(const Color(0xFFF48FB1)),
      );
    }
    c.drawCircle(o(xs[1], yi), s * .007, _r(const Color(0xFFFFD54F)));
    // Sol.
    c.drawCircle(o(xs[2], yi), s * .017, _r(const Color(0xFFFFCA28)));
    c.drawCircle(o(xs[2], yi), s * .017, _t(const Color(0xFFF9A825), s * .005));
    // Hoja de otoño.
    _hojaSuelta(o(xs[3], yi), -.6, const Color(0xFFE0822B), t: 1.2);
    // Leyenda: gota (lluvia) y termómetro (temperatura), arriba.
    c.drawPath(
      Path()
        ..moveTo(s * .3, s * .14)
        ..quadraticBezierTo(s * .275, s * .18, s * .3, s * .19)
        ..quadraticBezierTo(s * .325, s * .18, s * .3, s * .14)
        ..close(),
      _r(const Color(0xFF42A5F5)),
    );
    c.drawLine(o(.33, .17), o(.4, .17), _t(const Color(0xFF42A5F5), s * .02));
    _rr(.58, .13, .6, .19, .01, Colors.white);
    c.drawCircle(o(.59, .195), s * .014, _r(const Color(0xFFE53935)));
    c.drawLine(o(.63, .17), o(.7, .17), _t(const Color(0xFFE53935), s * .008));
  }

  void _cortezaYHoja(String e) {
    // A la izquierda, la corteza de cerca.
    c.save();
    c.clipRect(r(0, 0, .5, 1));
    final corteza = switch (e) {
      'haya' => const Color(0xFFB4B6AE),
      'roble' => const Color(0xFF6D5040),
      'encina' => const Color(0xFF4A4038),
      'alcornoque' => const Color(0xFFB98A5A),
      'pino-negro' => const Color(0xFF7A5A4A),
      _ => const Color(0xFF9EA3A6),
    };
    fondo(corteza);
    final oscuro = Color.lerp(corteza, Colors.black, .4)!;
    switch (e) {
      case 'haya':
        for (var i = 0; i < 8; i++) {
          final y = .1 + i * .11;
          c.drawLine(
            o(.08, y),
            o(.2 + (i % 3) * .06, y),
            _t(const Color(0x33000000), s * .006),
          );
        }
        for (final (x, y, w) in const [
          (.24, .3, .1),
          (.36, .66, .08),
          (.16, .78, .06),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: o(x, y), width: s * w, height: s * w * .7),
            _r(const Color(0xAA9CCC65)),
          );
        }
      case 'roble':
        for (var i = 0; i < 6; i++) {
          final x = .06 + i * .08;
          c.drawPath(
            Path()
              ..moveTo(s * x, 0)
              ..cubicTo(
                s * (x + .03),
                s * .3,
                s * (x - .03),
                s * .6,
                s * (x + .02),
                s,
              ),
            _t(oscuro, s * .02),
          );
        }
      case 'encina':
        for (var y = 0.0; y < 1; y += .07) {
          c.drawLine(o(0, y), o(.5, y), _t(oscuro, s * .008));
          for (var x = (y * 10).round().isEven ? 0.0 : .05; x < .5; x += .1) {
            c.drawLine(o(x, y), o(x, y + .07), _t(oscuro, s * .008));
          }
        }
      case 'alcornoque':
        for (var i = 0; i < 7; i++) {
          final x = .04 + i * .07;
          c.drawPath(
            Path()
              ..moveTo(s * x, 0)
              ..lineTo(s * (x + .03), s * .25)
              ..lineTo(s * (x - .02), s * .45)
              ..lineTo(s * (x + .02), s * .62),
            _t(oscuro, s * .025),
          );
        }
        // Donde se ha sacado el corcho, rojizo y liso.
        c.drawRect(r(0, .66, .5, 1), _r(const Color(0xFFB4482A)));
        c.drawLine(o(0, .66), o(.5, .66), _t(oscuro, s * .02));
      case 'pino-negro':
        for (var i = 0; i < 14; i++) {
          final x = (i * 37 % 100) / 100 * .5;
          final y = (i * 53 % 100) / 100;
          _f(
            _poligono([
              (x - .07, y),
              (x, y - .05),
              (x + .08, y - .01),
              (x + .05, y + .05),
              (x - .05, y + .05),
            ]),
            Color.lerp(corteza, const Color(0xFF9E9E9E), (i % 3) * .2)!,
          );
        }
      default:
        for (final (x, y) in const [
          (.15, .2),
          (.32, .38),
          (.2, .6),
          (.38, .78),
          (.12, .86),
        ]) {
          _ov(x, y, .06, .045, const Color(0xFFBFC5C8));
          c.drawCircle(
            o(x - .01, y - .006),
            s * .007,
            _r(const Color(0xCCFFF8E1)),
          );
        }
    }
    c.restore();
    // A la derecha, la hoja.
    c.save();
    c.clipRect(r(.5, 0, 1, 1));
    degradado(const Color(0xFFF6FBEF), const Color(0xFFE5F1D8));
    c.restore();
    c.drawLine(o(.5, 0), o(.5, 1), _t(Colors.white, s * .02));
    if (e == 'abeto') {
      _hoja(e, o(.74, .5), .6, 0, enves: true);
    } else if (e == 'encina' || e == 'alcornoque') {
      _hoja(e, o(.7, .38), .42, -.25);
      _hoja(e, o(.76, .66), .42, .4, enves: true);
    } else {
      _hoja(e, o(.74, .5), e == 'pino-negro' ? .6 : .55, -.15);
    }
  }

  void _estacionCritica(String e) {
    switch (_climaBosque(e)) {
      case 'humedo':
        // Invierno entre la niebla: sin hojas y con mucha hojarasca.
        degradado(const Color(0xFFB7C2C8), const Color(0xFFE3E7E8));
        _suelo(.8, const Color(0xFF7A5A3A));
        for (var i = 0; i < 40; i++) {
          final x = .1 + (i * 37 % 100) / 100 * .8;
          final y = .8 + (i * 53 % 100) / 1000;
          _hojaSuelta(
            o(x, y),
            i * .8,
            i.isEven ? const Color(0xFFB5832F) : const Color(0xFF9C5A2B),
          );
        }
        _arbol(e, .5, .84, .56, 'invierno', nieve: false);
        for (final (y, a) in const [(.36, .55), (.56, .45), (.7, .6)]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              r(-.05, y, 1.05, y + .07),
              Radius.circular(s * .035),
            ),
            _r(Colors.white.withValues(alpha: a)),
          );
        }
        for (final x in const [.24, .74]) {
          _rr(x - .008, .8, x + .008, .84, .004, const Color(0xFFF5F0E6));
          _f(
            Path()..addArc(
              Rect.fromCenter(
                center: o(x, .805),
                width: s * .06,
                height: s * .05,
              ),
              math.pi,
              math.pi,
            ),
            const Color(0xFFC0582E),
          );
        }
      case 'seco':
        // Pleno verano: suelo seco y agrietado, raíces muy hondas.
        degradado(const Color(0xFF8FD0F2), const Color(0xFFFFE7B8));
        _sol(.8, .14);
        c.drawRect(r(0, .62, 1, 1), _r(const Color(0xFFB98B5E)));
        c.drawRect(r(0, .9, 1, 1), _r(const Color(0xFF64B5F6)));
        c.drawLine(o(0, .9), o(1, .9), _t(const Color(0xFF1E88E5), s * .006));
        _f(
          _poligono([(-.02, .6), (1.02, .6), (1.02, .64), (-.02, .64)]),
          const Color(0xFFE6C46A),
        );
        for (final (x, w) in const [
          (.14, .05),
          (.3, .04),
          (.72, .05),
          (.86, .04),
        ]) {
          c.drawPath(
            Path()
              ..moveTo(s * x, s * .64)
              ..lineTo(s * (x + w * .3), s * .69)
              ..lineTo(s * (x - w * .2), s * .73)
              ..lineTo(s * (x + w * .1), s * .78),
            _t(const Color(0xFF6D4C41), s * .008),
          );
        }
        // Raíces que bajan hasta el agua.
        for (final (dx, prof) in const [
          (-.12, .82),
          (0.0, .93),
          (.1, .86),
          (.04, .92),
        ]) {
          c.drawPath(
            Path()
              ..moveTo(s * .5, s * .64)
              ..quadraticBezierTo(
                s * (.5 + dx),
                s * (.64 + prof) / 2,
                s * (.5 + dx * 1.4),
                s * prof,
              ),
            _t(const Color(0xFF8D6E4A), s * .014)..strokeCap = StrokeCap.round,
          );
        }
        _arbol(e, .5, .64, .5, 'verano');
      default:
        // Ventisca en la montaña: la nieve resbala por la copa en cono.
        degradado(const Color(0xFF8FA3B0), const Color(0xFFDDE5EA));
        _f(
          _poligono([(-.02, .7), (1.02, .9), (1.02, 1.02), (-.02, 1.02)]),
          const Color(0xFFF7FAFC),
        );
        _arbolConifera(e, .5, .86, .7, invierno: true);
        // Pegotes de nieve cayendo de las puntas de las ramas.
        for (final (x, y) in const [
          (.28, .66),
          (.72, .7),
          (.25, .76),
          (.76, .58),
        ]) {
          _ov(x, y, .035, .025, Colors.white);
        }
        for (var i = 0; i < 22; i++) {
          final x = (i * 37 % 100) / 100;
          final y = .05 + (i * 61 % 90) / 100;
          c.drawLine(
            o(x, y),
            o(x + .05, y + .02),
            _t(const Color(0xCCFFFFFF), s * .008)..strokeCap = StrokeCap.round,
          );
        }
    }
  }
}
