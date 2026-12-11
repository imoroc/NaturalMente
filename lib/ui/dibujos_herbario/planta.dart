part of '../dibujos_herbario.dart';

// ── La planta que se monta ───────────────────────────────────────────────

class _Ancla {
  const _Ancla(this.p, this.ang);

  final Offset p;
  final double ang;
}

class _Tallo {
  const _Tallo(this.pintar, this.anclas, this.cima, this.zona);

  final void Function(Canvas c) pintar;
  final List<_Ancla> anclas;
  final Offset cima;
  final Rect zona;
}

const _verdeTallo = Color(0xFF6BA34A);

_Tallo _tallo(String id, Offset b, {bool enAgua = false}) {
  switch (id) {
    case 'tallo-pinchos':
      final pts = [
        b,
        b + const Offset(.5, -10),
        b + const Offset(-.4, -20),
        b + const Offset(.2, -28),
      ];
      return _Tallo(
        (c) {
          _rama(c, pts, 3.2, 1.6, const Color(0xFF5E8F3E));
          final pincho = _r(const Color(0xFFB45309));
          final borde = _t(const Color(0xFF7C2D12), .18);
          for (var i = 0; i < 8; i++) {
            final y = b.dy - 3 - i * 3.1;
            final lado = i.isEven ? 1.0 : -1.0;
            final x = b.dx + .1 + lado * (1.5 - i * .1);
            final p = Path()
              ..moveTo(x, y + .6)
              ..lineTo(x + lado * 2.2, y - 1)
              ..lineTo(x, y - .6)
              ..close();
            c.drawPath(p, pincho);
            c.drawPath(p, borde);
          }
        },
        [
          for (var i = 0; i < 4; i++)
            _Ancla(Offset(b.dx, b.dy - 9 - i * 5), i.isEven ? -.5 : -_pi + .5),
        ],
        pts.last,
        Rect.fromLTRB(b.dx - 5, b.dy - 30, b.dx + 5, b.dy),
      );
    case 'tallo-gordo':
      final cuerpo = Path()
        ..moveTo(b.dx - 6.6, b.dy)
        ..cubicTo(
          b.dx - 7.6,
          b.dy - 8,
          b.dx - 7.8,
          b.dy - 18,
          b.dx - 6.4,
          b.dy - 22,
        )
        ..cubicTo(
          b.dx - 4.6,
          b.dy - 25.6,
          b.dx + 4.6,
          b.dy - 25.6,
          b.dx + 6.4,
          b.dy - 22,
        )
        ..cubicTo(b.dx + 7.8, b.dy - 18, b.dx + 7.6, b.dy - 8, b.dx + 6.6, b.dy)
        ..close();
      return _Tallo(
        (c) {
          final zona = Rect.fromLTRB(b.dx - 8, b.dy - 25, b.dx + 8, b.dy);
          c.drawPath(
            cuerpo,
            _g(
              zona,
              const [Color(0xFF8CCB6A), Color(0xFF5FA046), Color(0xFF3E7A30)],
              desde: Alignment.centerLeft,
              hasta: Alignment.centerRight,
            ),
          );
          c.save();
          c.clipPath(cuerpo);
          final costilla = _t(const Color(0x553A6B2A), .45);
          for (final x in [-3.8, 0.0, 3.8]) {
            c.drawPath(
              Path()
                ..moveTo(b.dx + x * .9, b.dy)
                ..quadraticBezierTo(
                  b.dx + x * 1.15,
                  b.dy - 13,
                  b.dx + x * .6,
                  b.dy - 25,
                ),
              costilla,
            );
          }
          c.restore();
          c.drawPath(cuerpo, _t(const Color(0xFF2F5E25), .4));
        },
        [
          _Ancla(Offset(b.dx - 7.4, b.dy - 7), _pi + .2),
          _Ancla(Offset(b.dx + 7.5, b.dy - 10), -.2),
          _Ancla(Offset(b.dx - 7.6, b.dy - 15), _pi + .35),
          _Ancla(Offset(b.dx + 7.6, b.dy - 18), -.35),
          _Ancla(Offset(b.dx - 4, b.dy - 23.8), -_pi / 2 - .7),
          _Ancla(Offset(b.dx + 4, b.dy - 23.8), -_pi / 2 + .7),
          _Ancla(Offset(b.dx, b.dy - 24.8), -_pi / 2),
        ],
        Offset(b.dx, b.dy - 25),
        Rect.fromLTRB(b.dx - 9, b.dy - 27, b.dx + 9, b.dy),
      );
    case 'tallo-largo':
      if (enAgua) {
        final h = b.dy - _aguaCharca;
        final tallos = [
          [
            b,
            b + Offset(-2, -h * .3),
            b + Offset(3, -h * .65),
            Offset(b.dx + 2, _aguaCharca),
          ],
          [
            b,
            b + Offset(-3, -h * .3),
            b + Offset(-9, -h * .7),
            Offset(b.dx - 15, _aguaCharca),
          ],
          [
            b,
            b + Offset(3, -h * .25),
            b + Offset(11, -h * .62),
            Offset(b.dx + 17, _aguaCharca),
          ],
        ];
        return _Tallo(
          (c) {
            for (final pts in tallos) {
              _rama(c, pts, 1.4, 1, const Color(0xFF86C06A), brillo: false);
            }
          },
          [for (final pts in tallos) _Ancla(pts.last, -_pi / 2)],
          tallos.first.last,
          Rect.fromLTRB(b.dx - 17, _aguaCharca, b.dx + 19, b.dy),
        );
      }
      final pts = [
        b,
        b + const Offset(1, -12),
        b + const Offset(3, -24),
        b + const Offset(8, -32),
        b + const Offset(14, -33.5),
      ];
      return _Tallo(
        (c) {
          _rama(c, pts, 2.2, 1.3, const Color(0xFF86C06A));
          c.drawPath(_linea(pts), _t(const Color(0x66E8F5D8), .5));
        },
        [_Ancla(pts[2], -_pi + .6), _Ancla(pts[3], -.5), _Ancla(pts.last, -.1)],
        pts.last,
        Rect.fromLTRB(b.dx - 4, b.dy - 36, b.dx + 17, b.dy),
      );
    case 'tallo-cojin':
      final bolitas = <Offset>[
        for (var fila = 0; fila < 4; fila++)
          for (var i = 0; i <= 6 - fila; i++)
            Offset(b.dx - (6 - fila) * 1.8 + i * 3.6, b.dy - 1.6 - fila * 2.2),
      ];
      return _Tallo(
        (c) {
          final cojin = Rect.fromCenter(center: b, width: 26, height: 17);
          final domo = Path()..addArc(cojin, _pi, _pi);
          c.drawPath(domo, _r(const Color(0xFF5E8A45)));
          for (final q in bolitas) {
            final zona = Rect.fromCircle(center: q, radius: 1.9);
            c.drawCircle(
              q,
              1.9,
              _g(
                zona,
                const [Color(0xFF9CCB7A), Color(0xFF4F7F3A)],
                desde: Alignment.topLeft,
                hasta: Alignment.bottomRight,
              ),
            );
          }
          c.drawPath(domo, _t(const Color(0xFF2F5224), .4));
        },
        [
          for (var i = 0; i < 7; i++)
            () {
              final a = -_pi + .35 + i * (_pi - .7) / 6;
              return _Ancla(b + Offset(math.cos(a) * 12, math.sin(a) * 8), a);
            }(),
        ],
        Offset(b.dx, b.dy - 8.5),
        Rect.fromLTRB(b.dx - 14, b.dy - 10, b.dx + 14, b.dy),
      );
    default: // tallo-liso
      final pts = [
        b,
        b + const Offset(.6, -10),
        b + const Offset(-.4, -20),
        b + const Offset(.3, -28),
      ];
      return _Tallo(
        (c) => _rama(c, pts, 2.4, 1.1, _verdeTallo),
        [
          for (var i = 0; i < 4; i++)
            _Ancla(Offset(b.dx, b.dy - 9 - i * 5), i.isEven ? -.5 : -_pi + .5),
        ],
        pts.last,
        Rect.fromLTRB(b.dx - 4, b.dy - 30, b.dx + 4, b.dy),
      );
  }
}

/// Una hoja de tipo [id] en [a]. [caida] la dobla hacia abajo.
void _hoja(
  Canvas c,
  String id,
  _Ancla a, {
  bool enAgua = false,
  double escala = 1,
  double caida = 0,
}) {
  final derecha = math.cos(a.ang) >= 0;
  final ang = a.ang + (derecha ? caida : -caida);
  if (id == 'hojas-flotantes' && enAgua) {
    _hojaFlotante(c, a.p + const Offset(0, .5), escala);
    return;
  }
  c.save();
  c.translate(a.p.dx, a.p.dy);
  c.rotate(ang);
  c.scale(escala);
  switch (id) {
    case 'hojas-grandes':
      c.drawLine(Offset.zero, const Offset(2.6, 0), _t(_verdeTallo, .6));
      final p = _lanza(
        const Offset(2.4, 0),
        const Offset(16, 0),
        6,
        hombro: .42,
      );
      c.drawPath(
        p,
        _g(const Rect.fromLTWH(2, -6, 14, 12), const [
          Color(0xFFA6DD85),
          Color(0xFF5DAE47),
        ]),
      );
      final nervio = _t(const Color(0x88E9F7DD), .3);
      c.drawLine(const Offset(2.6, 0), const Offset(15, 0), nervio);
      for (final x in [5.5, 8.5, 11.5]) {
        c.drawLine(Offset(x, 0), Offset(x + 2.4, -3), nervio);
        c.drawLine(Offset(x, 0), Offset(x + 2.4, 3), nervio);
      }
      c.drawPath(p, _t(const Color(0xFF3A7A2C), .3));
    case 'hojas-espinas':
      c.drawCircle(Offset.zero, .9, _r(const Color(0xFFF5F5F4)));
      final espina = _t(const Color(0xFFFFF5D1), .45);
      final sombra = _t(const Color(0xFF9C8A5E), .7);
      for (final d in [-.5, 0.0, .5]) {
        final fin = _polar(d, 4.4);
        c.drawLine(Offset.zero, fin, sombra);
        c.drawLine(Offset.zero, fin, espina);
      }
    case 'hojas-flotantes':
      c.drawLine(Offset.zero, const Offset(3, 0), _t(_verdeTallo, .6));
      _hojaRedonda(c, const Offset(7.2, 0), 4.4, 0);
    case 'hojas-pelos':
      final p = _lanza(Offset.zero, const Offset(7.5, 0), 2.4);
      c.drawPath(p, _r(const Color(0xFFC6D3C0)));
      // Pelillos blancos alrededor.
      final pelo = _t(const Color(0xFFFFFFFF), .3);
      for (final m in p.computeMetrics()) {
        for (var d = .3; d < m.length; d += .55) {
          final tg = m.getTangentForOffset(d);
          if (tg == null) continue;
          final n = Offset(-tg.vector.dy, tg.vector.dx);
          c.drawLine(tg.position, tg.position + n * .9, pelo);
        }
      }
      c.drawPath(p, _t(const Color(0xEEFFFFFF), .5));
    default: // hojas-pequenas
      final p = _lanza(Offset.zero, const Offset(5.2, 0), 1.8);
      c.drawPath(
        p,
        _g(const Rect.fromLTWH(0, -2, 5.2, 4), const [
          Color(0xFF86C963),
          Color(0xFF4C9A38),
        ]),
      );
      c.drawLine(
        Offset.zero,
        const Offset(4.6, 0),
        _t(const Color(0x77E9F7DD), .2),
      );
      c.drawPath(p, _t(const Color(0xFF2F6B25), .25));
  }
  c.restore();
}

/// Hoja redonda con cera y una muesca, mirando hacia [ang].
void _hojaRedonda(Canvas c, Offset o, double r, double ang) {
  final p = Path()
    ..moveTo(o.dx, o.dy)
    ..arcTo(
      Rect.fromCircle(center: o, radius: r),
      ang + _pi + .28,
      2 * _pi - .56,
      false,
    )
    ..close();
  c.drawPath(
    p,
    _g(
      Rect.fromCircle(center: o, radius: r),
      const [Color(0xFF5FBF5A), Color(0xFF2E8A3E)],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
  );
  c.drawOval(
    Rect.fromCenter(
      center: o + Offset(-r * .3, -r * .35),
      width: r * .9,
      height: r * .45,
    ),
    _r(const Color(0x55FFFFFF)),
  );
  c.drawPath(p, _t(const Color(0xFF1F6B2E), .3));
}

void _hojaFlotante(Canvas c, Offset o, double e) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(e, e * .32);
  _hojaRedonda(c, Offset.zero, 8, -_pi / 2);
  c.restore();
}

const _colorRaiz = Color(0xFFD9B98A);
const _bordeRaiz = Color(0xFF8A6A3F);

/// La raíz [id] que sale de [b]. Si hay [roca], no la atraviesa.
void _raiz(Canvas c, String id, Offset b, {double? roca}) {
  void raicilla(List<Offset> pts, double g0, double g1, [Color? color]) =>
      _rama(
        c,
        pts,
        g0,
        g1,
        color ?? _colorRaiz,
        borde: _bordeRaiz,
        brillo: g0 > 1.5,
      );

  switch (id) {
    case 'raiz-larga':
      final fondo = b.dy + 22;
      if (roca != null && fondo > roca) {
        final y = roca - .9;
        raicilla(
          [
            b,
            b + Offset(.6, (y - b.dy) * .5),
            Offset(b.dx, y),
            Offset(b.dx + 6, y + .2),
          ],
          2.6,
          1,
        );
      } else {
        raicilla(
          [
            b,
            b + const Offset(.8, 8),
            b + const Offset(-.6, 16),
            b + const Offset(.4, 22),
          ],
          2.6,
          .5,
        );
      }
      for (final (y, dx) in [
        (5.0, -4.0),
        (8.0, 4.5),
        (12.0, -3.5),
        (16.0, 3.0),
      ]) {
        if (roca != null && b.dy + y + 2 > roca) continue;
        final o = b + Offset(0, y);
        raicilla([o, o + Offset(dx * .5, 1.2), o + Offset(dx, 2.6)], .8, .3);
      }
    case 'raiz-ancha':
      for (final dx in [-21.0, -14.0, -7.0, 7.0, 14.0, 21.0]) {
        raicilla(
          [
            b,
            b + Offset(dx * .4, 1.6 + dx.abs() * .04),
            b + Offset(dx, 3 + dx.abs() * .1),
          ],
          1.4,
          .35,
        );
      }
      for (final dx in [-3.0, 3.0]) {
        raicilla([b, b + Offset(dx, 3), b + Offset(dx * 1.4, 5)], 1, .3);
      }
    case 'raiz-aire':
      for (final dx in [-6.0, -3.0, 0.0, 3.0, 6.0]) {
        final pts = [
          b,
          b + Offset(dx * .4, 4),
          b + Offset(dx, 10 - dx.abs() * .2),
        ];
        raicilla(pts, 2.4, 1.3, const Color(0xFFEFE6D4));
        // Huecos con aire.
        final s = _muestrear(pts, pasos: 3);
        for (var i = 1; i < s.length - 1; i++) {
          c.drawCircle(s[i], .45, _r(const Color(0xFFFFFFFF)));
          c.drawCircle(s[i], .45, _t(const Color(0xFFB7A88C), .15));
        }
      }
    default: // raiz-corta
      for (final dx in [-5.0, -2.5, 0.0, 2.5, 5.0]) {
        raicilla(
          [b, b + Offset(dx * .5, 3), b + Offset(dx, 6.4 - dx.abs() * .15)],
          1,
          .3,
        );
      }
  }
}

Rect _zonaRaiz(Offset b) =>
    Rect.fromLTRB(b.dx - 23, b.dy + .5, b.dx + 23, b.dy + 25);

/// Huecos de las piezas que faltan, con línea discontinua.
void _hueco(Canvas c, String lugar, Offset b, _Tallo tallo) {
  final raya = _t(const Color(0xCC475569), .45);
  final fondo = _r(const Color(0x33FFFFFF));
  switch (lugar) {
    case 'raiz':
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: b + const Offset(0, 8), width: 22, height: 14),
        const Radius.circular(4),
      );
      c.drawRRect(r, fondo);
      _discontinua(c, Path()..addRRect(r), raya);
    case 'tallo':
      final r = RRect.fromRectAndRadius(
        Rect.fromLTRB(b.dx - 3, b.dy - 26, b.dx + 3, b.dy),
        const Radius.circular(3),
      );
      c.drawRRect(r, fondo);
      _discontinua(c, Path()..addRRect(r), raya);
    case 'hojas':
      for (final a in tallo.anclas.take(4)) {
        c.save();
        c.translate(a.p.dx, a.p.dy);
        c.rotate(a.ang);
        final p = _lanza(Offset.zero, const Offset(7, 0), 2.6);
        c.drawPath(p, fondo);
        _discontinua(c, p, raya, raya: 1);
        c.restore();
      }
  }
}

/// Colores de cada flor: capullo, pétalo de la base y de la punta.
(Color, List<Color>) _coloresFlor(String tipo) => switch (tipo) {
  'cactus' => (
    const Color(0xFFF472B6),
    const [Color(0xFFFFE4EC), Color(0xFFF43F72)],
  ),
  'nenufar' => (
    const Color(0xFFFBCFE8),
    const [Color(0xFFFFFFFF), Color(0xFFF9A8D4)],
  ),
  'edelweiss' => (
    const Color(0xFFE2E8DF),
    const [Color(0xFFF8FAFC), Color(0xFFD6DDD3)],
  ),
  _ => (const Color(0xFFFDE047), const [Color(0xFFFEF9C3), Color(0xFFFACC15)]),
};

/// Flor que sale al superar la prueba: primero asoma el capullo ([capullo])
/// y después se abren los pétalos ([abre]).
void _flor(
  Canvas c,
  String tipo,
  Offset o, {
  double capullo = 1,
  double abre = 1,
}) {
  if (capullo <= 0) return;
  final (colorCapullo, colores) = _coloresFlor(tipo);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(_suaveT(capullo));
  // Sépalos verdes.
  for (final d in [-.7, .7]) {
    _petalo(c, Offset.zero, -_pi / 2 + d * (1 + abre * .6), 2.4, .8, const [
      Color(0xFF8BC56A),
      Color(0xFF4E8A38),
    ], agudo: true);
  }
  if (abre <= .02) {
    final p = _lanza(const Offset(0, .4), const Offset(0, -4.6), 1.7);
    c.drawPath(
      p,
      _g(const Rect.fromLTRB(-2, -5, 2, 1), [
        colorCapullo,
        const Color(0xFF6DAA4E),
      ]),
    );
    c.drawPath(p, _t(_osc(colorCapullo, .4), .2));
    c.restore();
    return;
  }
  final k = _suaveT(abre);
  // Cada pétalo sale cerrado hacia arriba y se abre hasta su sitio.
  void corona(int n, double largo, double ancho, {bool agudo = false}) {
    for (var i = 0; i < n; i++) {
      final fin = tipo == 'edelweiss' || tipo == ''
          ? i * 2 * _pi / n - _pi / 2
          : -_pi / 2 + (i - (n - 1) / 2) * (2.6 / (n - 1));
      final a = -_pi / 2 + (fin + _pi / 2) * (.12 + .88 * k);
      _petalo(
        c,
        Offset.zero,
        a,
        largo * (.55 + .45 * k),
        ancho,
        colores,
        agudo: agudo,
      );
    }
  }

  switch (tipo) {
    case 'cactus':
      corona(9, 6, 1.6);
      c.drawCircle(const Offset(0, -1), 1.3 * k, _r(const Color(0xFFFDE047)));
    case 'nenufar':
      c.scale(1, .72);
      corona(12, 6.4, 1.5, agudo: true);
      c.drawCircle(const Offset(0, -1.4), 1.6 * k, _r(const Color(0xFFFACC15)));
    case 'edelweiss':
      corona(8, 4.8, 1.3, agudo: true);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(_polar(i * 1.26, 1), .8 * k, _r(const Color(0xFFF4EDC6)));
      }
    default:
      corona(5, 4, 2);
      c.drawCircle(Offset.zero, 1.2 * k, _r(const Color(0xFFEA8A0C)));
  }
  c.restore();
}

/// Cuándo se estropea cada parte mientras se prueba.
double _dano(String cambio, String habitat, double t) =>
    _suaveT(switch ((cambio, habitat)) {
      ('arranca', 'viento') => _tramo(t, .2, 1),
      ('arranca', _) => _tramo(t, .47, .66),
      ('come', _) => _tramo(t, .42, .88),
      ('palida', _) => _tramo(t, .12, 1),
      ('seca', _) => _tramo(t, .38, .8),
      ('pudre', _) => _tramo(t, .25, .75),
      ('hunde', _) => _tramo(t, .08, .5),
      ('hiela', _) => _tramo(t, .68, .86),
      ('rompe', _) => _tramo(t, .48, .6),
      _ => t,
    });

/// La planta arrancada por el viento: se tambalea, sale del suelo con su
/// raíz y cae tumbada. Devuelve el giro, lo que se aparta y lo que se alza.
(double, double, double) _poseArranca(double d) {
  if (d < .35) {
    final u = d / .35;
    return (.28 * u + math.sin(u * _pi * 6) * .1 * u, 0, 0);
  }
  if (d < .72) {
    final u = _suaveT((d - .35) / .37);
    return (.28 + 1.0 * u, 13 * u, 7 * math.sin(u * _pi * .85));
  }
  final u = _suaveT((d - .72) / .28);
  final alto = 7 * math.sin(.85 * _pi);
  return (1.28 + .27 * u, 13 + 7 * u, alto + (1.6 - alto) * u);
}

/// Cuánto se mece cada tallo con el viento.
double _flexible(String? tallo) => switch (tallo) {
  'tallo-largo' => .3,
  'tallo-liso' => .17,
  'tallo-pinchos' => .12,
  'tallo-gordo' => .025,
  'tallo-cojin' => .02,
  _ => .15,
};
