part of '../dibujos_herbario.dart';

/// Escena de un sitio con la planta que se está montando.
///
/// [tiempo] va de 0 a 1 mientras se prueba la planta (y se queda en 1 si ya
/// se ha probado); [animando] enseña el viento, la cabra o lo que toque.
class PintorEscena extends CustomPainter {
  const PintorEscena({
    required this.habitat,
    required this.puestas,
    required this.cambios,
    required this.lugares,
    this.tiempo = 0,
    this.animando = false,
    this.superada = false,
    this.flor = '',
    this.resaltado,
    this.oscuro = false,
  });

  final String habitat;

  /// Pieza puesta en cada sitio (`raiz`, `tallo`, `hojas`).
  final Map<String, String> puestas;

  /// Cómo se estropea cada sitio.
  final Map<String, String> cambios;

  /// Sitios de la planta que se dibujan (los que faltan salen como hueco).
  final List<String> lugares;
  final double tiempo;
  final bool animando;
  final bool superada;
  final String flor;
  final String? resaltado;
  final bool oscuro;

  /// En Medio pasa un año entero.
  bool get _medio => const {'desierto', 'charca', 'montana'}.contains(habitat);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = canvas;
    final t = tiempo;
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(s);
    _fondo(c, habitat);
    if (animando) _eventoDetras(c, habitat, t, medio: _medio);
    if (oscuro) {
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(const Color(0x2E000000)),
      );
    }

    final estropea = cambios.isNotEmpty;
    final b = Offset(50, _suelo(habitat));
    final enAgua = habitat == 'charca';
    // La planta se ve más grande, salvo en la charca, donde el tallo tiene
    // que llegar justo a la superficie.
    final e = enAgua ? 1.0 : 1.25;
    final idRaiz = puestas['raiz'];
    final idTallo = puestas['tallo'];
    final idHojas = puestas['hojas'];
    final tallo = _tallo(idTallo ?? 'tallo-liso', b, enAgua: enAgua);

    double danoDe(String lugar) {
      final cambio = cambios[lugar];
      return cambio == null ? 0 : _dano(cambio, habitat, t);
    }

    final dRaiz = danoDe('raiz');
    final dTallo = danoDe('tallo');
    final dHojas = danoDe('hojas');
    final seca = [
      for (final l in const ['raiz', 'tallo', 'hojas'])
        if (cambios[l] == 'seca') danoDe(l),
    ].fold(0.0, math.max);

    // Lo que se ve en el suelo mientras pasa el año.
    if (animando && habitat == 'desierto') {
      // La lluvia moja solo la arena de arriba y enseguida se seca.
      final moja =
          7 * _suaveT(_tramo(t, .08, .2)) * (1 - _suaveT(_tramo(t, .28, .55)));
      if (moja > 0) {
        final p = Path()..moveTo(0, b.dy + 1);
        for (var x = 0.0; x <= 100; x += 5) {
          p.lineTo(x, b.dy + moja + math.sin(x * .3) * .8);
        }
        p
          ..lineTo(100, b.dy + 1)
          ..close();
        c.drawPath(p, _r(const Color(0x553B82F6)));
      }
    }
    if (animando && habitat == 'montana') {
      final nieve =
          1.8 *
          _suaveT(_tramo(t, .66, .84)) *
          (1 - _suaveT(_tramo(t, .86, .95)));
      if (nieve > 0) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-2, b.dy - nieve - 1.2, 104, nieve + 1.4),
            const Radius.circular(1),
          ),
          _r(const Color(0xF2F8FAFC)),
        );
      }
    }
    // Sombra de la planta en el suelo.
    if (!enAgua && puestas.isNotEmpty && cambios['raiz'] != 'arranca') {
      c.drawOval(
        Rect.fromCenter(
          center: b + const Offset(1.5, .3),
          width: 18,
          height: 2.4,
        ),
        _r(const Color(0x2E000000)),
      );
    }

    // Cómo se tiñe cada parte.
    Color? tinte(String lugar) {
      final propio = cambios[lugar];
      if (propio == 'pudre') return const Color(0xFF3B3424);
      if (propio == 'hiela') return const Color(0xFFCFE8FF);
      if (seca > 0) return const Color(0xFF9C7A4A);
      if (cambios['hojas'] == 'palida' && lugar != 'raiz') {
        return const Color(0xFFEDE7A6);
      }
      if (cambios['tallo'] == 'hunde' && lugar == 'hojas') {
        return const Color(0xFF2F4A3A);
      }
      return null;
    }

    double cuanto(String lugar) {
      final propio = cambios[lugar];
      if (propio == 'pudre') return .75 * danoDe(lugar);
      if (propio == 'hiela') return .6 * danoDe(lugar);
      if (seca > 0) return .72 * seca;
      if (cambios['hojas'] == 'palida') {
        return (lugar == 'hojas' ? .7 : .4) * dHojas;
      }
      if (cambios['tallo'] == 'hunde') return .55 * dTallo;
      return 0;
    }

    final caida = math.max(
      switch (cambios['hojas']) {
            'pudre' || 'hiela' || 'palida' => .55,
            _ => 0.0,
          } *
          dHojas,
      .75 * seca,
    );
    final double arrugadas =
        1 -
        math.max(.35 * seca, cambios['hojas'] == 'palida' ? .2 * dHojas : 0.0);

    // En el bosque oscuro la planta crece mientras pasan las semanas.
    final probada = superada || estropea || animando;
    final crece = habitat != 'sombra'
        ? 1.0
        : probada
        ? .55 + .45 * _suaveT(t) - (estropea ? .17 * dHojas : 0)
        : .55;

    // El viento la mece: más cuanto más largo y blando es el tallo.
    final racha = !animando
        ? 0.0
        : switch (habitat) {
            'viento' => _racha(t),
            'montana' => _racha(t, desde: .45, hasta: .66),
            _ => 0.0,
          };
    final mece =
        racha *
        _flexible(idTallo) *
        (.55 + .45 * math.sin(t * 2 * _pi * (habitat == 'viento' ? 6 : 3)));

    // Flor: capullo y pétalos que se abren; después llega una abeja.
    final (desdeFlor, abreFlor, abejaFlor) = _medio
        ? (.86, .9, .94)
        : (.6, .7, .82);
    final capullo = superada ? _tramo(t, desdeFlor, desdeFlor + .08) : 0.0;
    final abre = superada
        ? _tramo(t, abreFlor, math.min(1, abreFlor + .12))
        : 0.0;

    void pintarRaiz() {
      if (idRaiz == null) return;
      _conTinte(c, tinte('raiz'), cuanto('raiz'), () {
        _raiz(
          c,
          idRaiz,
          b,
          roca: habitat == 'desierto'
              ? b.dy + (_rocaDesierto - b.dy) / e
              : null,
        );
      });
      // El agua de la lluvia sube por las raíces que la recogen.
      if (animando && habitat == 'desierto' && cambios['raiz'] == null) {
        final sube = _tramo(t, .12, .34);
        if (sube > 0 && sube < 1) {
          for (var i = 0; i < 8; i++) {
            final lado = i.isEven ? -1.0 : 1.0;
            final u = (sube * 2.2 + i * .13) % 1;
            final inicio = b + Offset(lado * (8 + (i % 4) * 3.5), 3);
            final q = u < .55
                ? Offset.lerp(inicio, b, u / .55)!
                : Offset.lerp(b, b + const Offset(0, -16), (u - .55) / .45)!;
            c.drawCircle(q, .65, _r(const Color(0xDD3B82F6)));
            c.drawCircle(q - const Offset(.2, .2), .2, _r(Colors.white));
          }
        }
      }
    }

    void pintarArriba() {
      c.save();
      c.translate(b.dx, b.dy);
      c.rotate(mece);
      c.scale(crece);
      c.translate(-b.dx, -b.dy);
      if (idTallo != null) {
        _conTinte(c, tinte('tallo'), cuanto('tallo'), () => tallo.pintar(c));
      }
      if (idHojas != null) {
        _conTinte(c, tinte('hojas'), cuanto('hojas'), () {
          var i = 0;
          for (final a in tallo.anclas) {
            // Con el viento, cada hoja se agita un poco.
            final agita = racha * .25 * math.sin(t * 60 + i++ * 1.7);
            _hoja(
              c,
              idHojas,
              _Ancla(a.p, a.ang + agita),
              enAgua: enAgua && idTallo == 'tallo-largo',
              escala: arrugadas,
              caida: caida,
            );
          }
        });
      }
      // Manchas de podrido y escarcha.
      if (cambios['hojas'] == 'pudre' && dHojas > .2) {
        final rnd = math.Random(8);
        for (final a in tallo.anclas) {
          c.drawCircle(
            a.p + _polar(a.ang, 3 + rnd.nextDouble() * 3),
            .7 * dHojas,
            _r(const Color(0xAA1C1917)),
          );
        }
      }
      if (cambios['tallo'] == 'hiela' || cambios['hojas'] == 'hiela') {
        final hielo = math.max(
          cambios['tallo'] == 'hiela' ? dTallo : 0.0,
          cambios['hojas'] == 'hiela' ? dHojas : 0.0,
        );
        final escarcha = _t(Colors.white.withValues(alpha: .95 * hielo), .3);
        final rnd = math.Random(2);
        for (var i = 0; i < 18; i++) {
          final q = Offset(
            tallo.zona.left + rnd.nextDouble() * tallo.zona.width,
            tallo.zona.top + rnd.nextDouble() * tallo.zona.height,
          );
          final r = .5 + .5 * hielo;
          for (var k = 0; k < 3; k++) {
            final d = _polar(k * _pi / 3, r);
            c.drawLine(q - d, q + d, escarcha);
          }
        }
      }
      _flor(c, flor, tallo.cima, capullo: capullo, abre: abre);
      c.restore();
    }

    // La cabra se come la planta de arriba abajo.
    final corte = cambios['tallo'] == 'come'
        ? tallo.cima.dy - 6 + dTallo * (b.dy - tallo.cima.dy + 3)
        : null;
    // El viento rompe el tallo por la mitad.
    final rompe = cambios['tallo'] == 'rompe' ? dTallo : 0.0;

    void pintarPlanta() {
      pintarRaiz();
      if (corte != null) {
        c.save();
        c.clipRect(Rect.fromLTRB(-50, corte, 150, altoEscena + 40));
        pintarArriba();
        c.restore();
        if (dTallo > .05) {
          // Mordisco en lo que queda.
          c.drawOval(
            Rect.fromCenter(center: Offset(b.dx, corte), width: 2.6, height: 1),
            _r(const Color(0xFFE7D9B0)),
          );
        }
      } else if (rompe > 0) {
        final y = b.dy - (b.dy - tallo.cima.dy) * .45;
        c.save();
        c.clipRect(Rect.fromLTRB(-50, y, 150, altoEscena + 40));
        pintarArriba();
        c.restore();
        c.save();
        c.translate(b.dx, y);
        // Si además la arranca, la punta rota se dobla hacia arriba para no
        // hundirse en el suelo al caer tumbada.
        c.rotate((cambios['raiz'] == 'arranca' ? -.55 : 1.45) * rompe);
        c.translate(-b.dx, -y);
        c.clipRect(Rect.fromLTRB(-50, -40, 150, y));
        pintarArriba();
        c.restore();
        // Astillas en la rotura.
        final astilla = _t(const Color(0xFFDCE8C8), .35);
        for (final d in [-.8, 0.0, .8]) {
          c.drawLine(
            Offset(b.dx + d * .6, y),
            Offset(b.dx + d * 1.2, y - 1.2),
            astilla,
          );
        }
      } else {
        pintarArriba();
      }
    }

    c.save();
    c.translate(b.dx, b.dy);
    c.scale(e);
    c.translate(-b.dx, -b.dy);
    if (cambios['raiz'] == 'arranca') {
      final (giro, aparta, alza) = _poseArranca(dRaiz);
      if (dRaiz > .35) {
        // El hoyo que deja en el suelo.
        c.drawOval(
          Rect.fromCenter(
            center: b + const Offset(0, .6),
            width: 8,
            height: 2.4,
          ),
          _r(const Color(0xFF3B2A1D)),
        );
      }
      c.save();
      c.translate(b.dx + aparta, b.dy - alza);
      c.rotate(giro);
      c.translate(-b.dx, -b.dy);
      pintarPlanta();
      c.restore();
      // Terrones que salen volando.
      final vuelo = _tramo(dRaiz, .35, .75);
      if (animando && vuelo > 0 && vuelo < 1) {
        for (var i = 0; i < 8; i++) {
          final v = Offset(-6 + i * 2.2, -9 - (i % 3) * 3);
          final q = b + v * vuelo + Offset(0, 22 * vuelo * vuelo);
          c.drawCircle(q, .7 + (i % 3) * .25, _r(const Color(0xFF7A5232)));
        }
      }
    } else {
      pintarPlanta();
    }

    // Hojas secas o trocitos que caen mientras se prueba.
    if (animando) {
      final caen = <(double, Color)>[
        if (corte != null) (.45, const Color(0xFF6BA34A)),
        if (seca > .5) (.6, const Color(0xFFB08A50)),
      ];
      for (final (desde, color) in caen) {
        for (var i = 0; i < 5; i++) {
          final u = _tramo(t, desde + i * .06, desde + i * .06 + .3);
          if (u <= 0 || u >= 1) continue;
          final arriba = corte ?? tallo.cima.dy + 6;
          final q = Offset(
            b.dx + math.sin(i * 2.1) * 6 + math.sin(u * 8 + i) * 1.5,
            arriba + u * (b.dy - arriba),
          );
          c.save();
          c.translate(q.dx, q.dy);
          c.rotate(u * 7 + i);
          c.drawPath(
            _lanza(const Offset(-1.3, 0), const Offset(1.3, 0), .7),
            _r(color.withValues(alpha: 1 - u * .4)),
          );
          c.restore();
        }
      }
    }

    // Nieve encima de la planta en invierno.
    if (animando && habitat == 'montana') {
      final copo =
          _suaveT(_tramo(t, .7, .84)) * (1 - _suaveT(_tramo(t, .86, .95)));
      if (copo > 0 && cambios['tallo'] != 'rompe') {
        c.drawOval(
          Rect.fromCenter(
            center: tallo.cima + const Offset(0, .6),
            width: 8 + 6 * copo,
            height: 1.6 * copo,
          ),
          _r(const Color(0xF2FFFFFF)),
        );
      }
    }

    // Lo que aún falta por poner.
    for (final lugar in lugares) {
      if (!puestas.containsKey(lugar)) _hueco(c, lugar, b, tallo);
    }

    if (enAgua) {
      // El agua por delante de lo sumergido.
      c.drawRect(
        Rect.fromLTRB(-50, _aguaCharca + .6, 150, b.dy),
        _r(const Color(0x1F2B7AA3)),
      );
    }

    final r = resaltado;
    if (r != null) {
      final zona = switch (r) {
        'raiz' => _zonaRaiz(b),
        'tallo' => tallo.zona.inflate(2),
        _ => Rect.fromLTRB(b.dx - 26, tallo.cima.dy - 9, b.dx + 26, b.dy - 3),
      };
      final rr = RRect.fromRectAndRadius(zona, const Radius.circular(4));
      c.drawRRect(rr, _r(const Color(0x40FDE047)));
      c.drawRRect(rr, _t(const Color(0xFFF59E0B), .7));
    }

    // La abeja llega a la flor.
    final abeja = superada ? _tramo(t, abejaFlor, 1) : 0.0;
    if (abeja > 0) {
      final destino = tallo.cima + const Offset(3.4, -4);
      final q =
          Offset.lerp(const Offset(118, -4), destino, _suaveT(abeja))! +
          Offset(0, math.sin(t * 30) * .6);
      _abeja(c, q, t);
    }
    c.restore();

    if (animando) {
      _eventoDelante(c, habitat, t, estropea: estropea, medio: _medio);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(PintorEscena old) =>
      old.habitat != habitat ||
      !_mismo(old.puestas, puestas) ||
      !_mismo(old.cambios, cambios) ||
      old.lugares.join() != lugares.join() ||
      old.tiempo != tiempo ||
      old.animando != animando ||
      old.superada != superada ||
      old.flor != flor ||
      old.resaltado != resaltado ||
      old.oscuro != oscuro;
}

bool _mismo(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Una pieza suelta de la bandeja, en un cuadro.
class PintorPieza extends CustomPainter {
  const PintorPieza(this.pieza);

  final String pieza;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final lado = math.min(size.width, size.height);
    c.save();
    c.translate((size.width - lado) / 2, (size.height - lado) / 2);
    c.scale(lado / 46);
    final lugar = pieza.split('-').first;
    switch (lugar) {
      case 'raiz':
        // Un poco de tierra arriba, para ver que va debajo.
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6, 4, 34, 4),
            const Radius.circular(2),
          ),
          _r(const Color(0xFFB58A5E)),
        );
        final e = switch (pieza) {
          'raiz-corta' => 2.6,
          'raiz-aire' => 2.2,
          'raiz-larga' => 1.4,
          _ => 1.0,
        };
        c.save();
        c.translate(23, 7);
        c.scale(e);
        c.translate(-23, -7);
        _raiz(c, pieza, const Offset(23, 7));
        c.restore();
      case 'tallo':
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 41, 26, 3),
            const Radius.circular(1.5),
          ),
          _r(const Color(0xFFB58A5E)),
        );
        final e = switch (pieza) {
          'tallo-cojin' => 1.5,
          'tallo-gordo' => 1.4,
          'tallo-largo' => 1.05,
          _ => 1.3,
        };
        final b = Offset(pieza == 'tallo-largo' ? 15 : 23, 42);
        c.save();
        c.translate(b.dx, b.dy);
        c.scale(e);
        c.translate(-b.dx, -b.dy);
        _tallo(pieza, b).pintar(c);
        c.restore();
      default:
        // Una ramita con tres hojas.
        const o = Offset(23, 34);
        c.drawLine(o + const Offset(0, 8), o, _t(_verdeTallo, .9));
        final e = switch (pieza) {
          'hojas-grandes' => 1.1,
          'hojas-flotantes' => 1.6,
          'hojas-pelos' => 2.4,
          _ => 2.8,
        };
        for (final a in [
          const _Ancla(o, -_pi / 2),
          _Ancla(o + const Offset(0, 3), -_pi + .6),
          _Ancla(o + const Offset(0, 3), -.6),
        ]) {
          _hoja(c, pieza, a, escala: e);
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(PintorPieza old) => old.pieza != pieza;
}

/// Un sitio en pequeño, para elegir dónde vive una planta.
class PintorSitio extends CustomPainter {
  const PintorSitio(this.habitat, {this.oscuro = false});

  final String habitat;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final s = size.width / 100;
    canvas.scale(s);
    canvas.translate(0, (size.height / s - altoEscena) / 2);
    _fondo(canvas, habitat);
    if (oscuro) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, altoEscena),
        _r(const Color(0x2E000000)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorSitio old) =>
      old.habitat != habitat || old.oscuro != oscuro;
}

// ── Plantas de Difícil ───────────────────────────────────────────────────

/// Zona de cada parte de las plantas de Difícil, en un cuadro de 100 × 100.
Map<String, Rect> zonasEjemplar(String planta) => switch (planta) {
  'drosera' => const {
    'hojas': Rect.fromLTRB(16, 28, 84, 76),
    'tallo': Rect.fromLTRB(46, 14, 60, 34),
    'raiz': Rect.fromLTRB(40, 76, 60, 88),
  },
  'salicornia' => const {
    'tallo': Rect.fromLTRB(24, 12, 76, 66),
    'hojas': Rect.fromLTRB(32, 24, 68, 52),
    'raiz': Rect.fromLTRB(34, 66, 66, 88),
  },
  _ => const {
    'tallo': Rect.fromLTRB(18, 4, 82, 40),
    'hojas': Rect.fromLTRB(26, 10, 74, 34),
    'raiz': Rect.fromLTRB(42, 40, 58, 98),
  },
};

/// Una planta de verdad, prensada en su pliego. Con [observando] se mira de
/// cerca esa parte (raíz, tallo u hojas) con la lupa; [parte] la resalta.
class PintorEjemplar extends CustomPainter {
  const PintorEjemplar({
    required this.planta,
    this.observando,
    this.parte,
    this.oscuro = false,
  });

  final String planta;
  final String? observando;
  final String? parte;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final lado = math.min(size.width, size.height);
    c.save();
    c.translate((size.width - lado) / 2, (size.height - lado) / 2);
    c.scale(lado / 100);
    // El pliego: papel grueso con fibras, alguna mancha de los años y su
    // etiqueta en una esquina.
    final hoja = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 2, 94, 96),
      const Radius.circular(2.5),
    );
    c.drawRRect(hoja.shift(const Offset(.8, 1)), _r(const Color(0x33000000)));
    c.drawRRect(
      hoja,
      _g(
        hoja.outerRect,
        oscuro
            ? const [Color(0xFFEDE5D0), Color(0xFFDCD2B8)]
            : const [Color(0xFFFDF9EE), Color(0xFFF3EAD3)],
        desde: Alignment.topLeft,
        hasta: Alignment.bottomRight,
      ),
    );
    final rnd = math.Random(planta.length * 31);
    final fibra = _t(const Color(0x14806A3F), .25);
    for (var i = 0; i < 46; i++) {
      final q = Offset(5 + rnd.nextDouble() * 90, 4 + rnd.nextDouble() * 92);
      c.drawLine(
        q,
        q + _polar(rnd.nextDouble() * _pi, 1.5 + rnd.nextDouble() * 2),
        fibra,
      );
    }
    for (final (q, r) in [
      (const Offset(12, 90), 1.6),
      (const Offset(88, 12), 1.1),
      (const Offset(20, 10), .8),
    ]) {
      c.drawCircle(q, r, _r(const Color(0x14A16207)));
    }
    c.drawRRect(hoja, _t(const Color(0xFFD6CBB0), .5));
    _etiqueta(c);
    switch (planta) {
      case 'drosera':
        _drosera(c);
      case 'salicornia':
        _salicornia(c);
      default:
        _retama(c);
    }
    final p = parte;
    if (p != null) {
      final zona = zonasEjemplar(planta)[p];
      if (zona != null) {
        final rr = RRect.fromRectAndRadius(zona, const Radius.circular(4));
        c.drawRRect(rr, _r(const Color(0x33FDE047)));
        _discontinua(
          c,
          Path()..addRRect(rr),
          _t(const Color(0xFFD97706), .8),
          raya: 2.2,
        );
      }
    }
    final mirando = observando;
    if (mirando != null) _lupa(c, mirando);
    c.restore();
  }

  void _celo(Canvas c, Offset o, double ang) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ang);
    c.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 9, height: 3),
      _r(const Color(0x88F5EFD8)),
    );
    c.restore();
  }

  /// Etiqueta del pliego, con renglones (sin texto que dé pistas).
  void _etiqueta(Canvas c) {
    const zona = Rect.fromLTWH(68, 85, 25, 10);
    c.drawRect(zona.shift(const Offset(.4, .5)), _r(const Color(0x22000000)));
    c.drawRect(zona, _r(const Color(0xFFFFFDF7)));
    c.drawRect(zona, _t(const Color(0xFF9C8B6A), .3));
    c.drawLine(
      const Offset(68, 88),
      const Offset(93, 88),
      _t(const Color(0xFF9C8B6A), .25),
    );
    final renglon = _t(const Color(0x667C6A4A), .45);
    for (final (y, largo) in [(86.6, 14.0), (90.0, 20.0), (92.8, 12.0)]) {
      c.drawLine(Offset(70, y), Offset(70 + largo, y), renglon);
    }
  }

  /// Hoja de drosera: un rabillo y una cuchara cubierta de pelillos con
  /// gotas pegajosas.
  void _hojaDrosera(
    Canvas c,
    Offset base,
    double ang,
    double largo, {
    bool mosquito = false,
  }) {
    final cuello = base + _polar(ang, largo);
    _rama(
      c,
      [
        base,
        base + _polar(ang, largo * .5) + _polar(ang + _pi / 2, .4),
        cuello,
      ],
      .9,
      .6,
      const Color(0xFF9DB45A),
      brillo: false,
    );
    c.save();
    c.translate(cuello.dx, cuello.dy);
    c.rotate(ang);
    const centro = Offset(2.6, 0);
    // Pelillos del borde, largos, con su gota en la punta.
    for (var i = 0; i < 18; i++) {
      final a = -_pi * .85 + i * (_pi * 1.7) / 17;
      final borde = centro + Offset(math.cos(a) * 3, math.sin(a) * 2.3);
      final fin = borde + _polar(a, 1.6 + (i % 2) * .5);
      c.drawLine(borde, fin, _t(const Color(0xFFC81E1E), .3));
      c.drawCircle(fin, .5, _r(const Color(0xCCDFF3FF)));
      c.drawCircle(fin, .5, _t(const Color(0x669AC7E6), .1));
      c.drawCircle(
        fin - const Offset(.16, .16),
        .16,
        _r(const Color(0xFFFFFFFF)),
      );
    }
    // La cuchara.
    final cuchara = Rect.fromCenter(center: centro, width: 6.2, height: 4.8);
    c.drawOval(
      cuchara,
      _g(
        cuchara,
        const [Color(0xFFB9C862), Color(0xFFD0603A), Color(0xFFA8281E)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawOval(cuchara, _t(const Color(0xFF7F1D1D), .2));
    // Pelillos cortos por encima de la cuchara.
    for (final (dx, dy) in [
      (1.4, -1.0),
      (2.6, -1.4),
      (3.8, -.8),
      (1.6, .9),
      (2.8, 1.2),
      (3.9, .5),
      (2.4, 0.0),
    ]) {
      final q = Offset(dx, dy);
      c.drawCircle(q, .38, _r(const Color(0xFFB91C1C)));
      c.drawCircle(q, .26, _r(const Color(0xCCE0F2FE)));
    }
    c.restore();
    if (mosquito) _mosquito(c, cuello + _polar(ang, 2.8), .9);
  }

  void _mosquito(Canvas c, Offset o, double e) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(e);
    c.drawOval(
      Rect.fromCenter(center: const Offset(-1.6, -1.2), width: 3, height: 1.4),
      _r(const Color(0x99E0F2FE)),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(1.6, -1.2), width: 3, height: 1.4),
      _r(const Color(0x99E0F2FE)),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 1.2, height: 3.4),
      _r(const Color(0xFF374151)),
    );
    final pata = _t(const Color(0xFF374151), .18);
    for (final d in [-1.0, 1.0]) {
      c.drawLine(const Offset(0, .3), Offset(d * 2.2, 1.6), pata);
      c.drawLine(const Offset(0, -.2), Offset(d * 2.4, .2), pata);
    }
    c.restore();
  }

  /// Florecilla de cinco pétalos.
  void _florecilla(Canvas c, Offset o, double r, Color color) {
    for (var i = 0; i < 5; i++) {
      final p = o + _polar(i * 1.257 - _pi / 2, r * .9);
      c.drawCircle(p, r * .75, _r(color));
      c.drawCircle(p, r * .75, _t(const Color(0x33A8A29E), .12));
    }
    c.drawCircle(o, r * .45, _r(const Color(0xFFFDE68A)));
  }

  void _drosera(Canvas c) {
    const base = Offset(50, 62);
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(1.6);
    c.translate(-base.dx, -base.dy);
    // Un poco del musgo empapado en el que vivía.
    _musgo(c, base + const Offset(0, 5.4), 22, 3.4, const Color(0xFF93B552));
    // Raíces cortas, finas y oscuras.
    for (final (dx, largo) in [
      (-5.0, 12.0),
      (-2.4, 15.0),
      (.6, 13.0),
      (3.4, 15.0),
      (6.0, 11.0),
    ]) {
      _rama(
        c,
        [
          base + const Offset(0, 3),
          base + Offset(dx * .4, largo * .55),
          base + Offset(dx, largo),
        ],
        .7,
        .25,
        const Color(0xFF5B3A22),
        brillo: false,
      );
    }
    // Tallito de la flor, que se enrolla en la punta.
    _rama(
      c,
      [
        base,
        base + const Offset(1, -12),
        base + const Offset(3, -23),
        base + const Offset(5.4, -26),
      ],
      1,
      .6,
      const Color(0xFF9DB45A),
    );
    for (final (dx, dy, abierta) in [
      (1.6, -15.5, true),
      (2.2, -19.5, true),
      (3.4, -23.4, false),
      (5.4, -26.2, false),
    ]) {
      final o = base + Offset(dx, dy);
      if (abierta) {
        _florecilla(c, o + const Offset(1.3, 0), 1, const Color(0xFFFFF5F7));
      } else {
        c.drawOval(
          Rect.fromCenter(
            center: o + const Offset(.8, 0),
            width: 1.4,
            height: 1.9,
          ),
          _r(const Color(0xFFC3D08E)),
        );
      }
    }
    // Las hojas en corro, extendidas sobre el papel.
    for (var i = 0; i < 9; i++) {
      final ang = -_pi + .2 + i * (_pi - .4) / 8;
      _hojaDrosera(c, base, ang, 7 + (i % 2) * 3.4, mosquito: i == 6);
    }
    _hojaDrosera(c, base, .45, 6.4);
    _hojaDrosera(c, base, _pi - .45, 6.4);
    _celo(c, base + const Offset(0, 7), .1);
    c.restore();
  }

  /// Trocito carnoso de salicornia, de [a] a [b] y de grosor [g].
  void _artejo(Canvas c, Offset a, Offset b, double g, Color color) {
    final eje = b - a;
    final largo = eje.distance;
    c.save();
    c.translate(a.dx, a.dy);
    c.rotate(math.atan2(eje.dy, eje.dx) + _pi / 2);
    // Ahora el trozo va de (0, 0) hacia arriba, a (0, -largo).
    final cuerpo = Path()
      ..moveTo(-g * .42, 0)
      ..cubicTo(-g * .62, -largo * .3, -g * .62, -largo * .7, -g * .5, -largo)
      ..lineTo(g * .5, -largo)
      ..cubicTo(g * .62, -largo * .7, g * .62, -largo * .3, g * .42, 0)
      ..close();
    c.drawPath(
      cuerpo,
      _g(
        Rect.fromLTRB(-g * .6, -largo, g * .6, 0),
        [Color.lerp(color, Colors.white, .3)!, color, _osc(color, .25)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    c.drawPath(cuerpo, _t(_osc(color, .45), .2));
    // Brillo de algo lleno de agua.
    c.drawLine(
      Offset(-g * .28, -largo * .2),
      Offset(-g * .3, -largo * .75),
      _t(const Color(0x77FFFFFF), g * .14),
    );
    // Junta con dos escamitas: lo que queda de sus hojas.
    final junta = _osc(color, .35);
    c.drawLine(Offset(-g * .5, -largo), Offset(g * .5, -largo), _t(junta, .3));
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(d * g * .5, -largo + .2)
          ..lineTo(d * (g * .5 + .7), -largo - .9)
          ..lineTo(d * g * .3, -largo - .2)
          ..close(),
        _r(junta),
      );
    }
    c.restore();
  }

  /// Rama de salicornia hecha de artejos que se afinan.
  void _segmentos(Canvas c, List<Offset> pts, double g0, double g1) {
    for (var i = 0; i < pts.length - 1; i++) {
      final t = i / (pts.length - 1);
      final g = g0 + (g1 - g0) * t;
      final color = Color.lerp(
        const Color(0xFFA8473A),
        t > .6 ? const Color(0xFF8CC255) : const Color(0xFF6DB54A),
        math.min(1, t * 2.2),
      )!;
      _artejo(c, pts[i], pts[i + 1], g, color);
    }
  }

  void _salicornia(Canvas c) {
    const base = Offset(50, 68);
    // Barro con costra de sal entre las raíces.
    final barro = Rect.fromCenter(
      center: base + const Offset(0, 9),
      width: 32,
      height: 15,
    );
    c.drawOval(barro, _g(barro, const [Color(0xFF8A8478), Color(0xFF55504A)]));
    _grano(
      c,
      barro.deflate(3),
      const [Color(0x33000000), Color(0x22FFFFFF)],
      n: 30,
      semilla: 61,
      tam: .3,
    );
    for (final (dx, dy, w) in [
      (-8.0, 4.0, 7.0),
      (5.0, 3.4, 9.0),
      (-2.0, 12.0, 6.0),
      (9.0, 10.0, 5.0),
    ]) {
      final q = base + Offset(dx, dy);
      c.drawPath(
        _cerrada([
          q + Offset(-w / 2, 0),
          q + Offset(-w / 5, -.8),
          q + Offset(w / 3, -.6),
          q + Offset(w / 2, .2),
          q + const Offset(0, .8),
        ]),
        _r(const Color(0xEEFFFFFF)),
      );
    }
    for (final dx in [-7.0, -3.0, 1.0, 4.0, 7.0]) {
      _rama(
        c,
        [base, base + Offset(dx * .5, 6), base + Offset(dx, 13)],
        1,
        .35,
        _colorRaiz,
        borde: _bordeRaiz,
        brillo: false,
      );
    }
    // Tallo principal y ramas, hechos de trocitos.
    final principal = [
      for (var i = 0; i <= 9; i++)
        base + Offset(math.sin(i * .5) * .8, -i * 5.4),
    ];
    for (final (desde, lado, n) in [
      (2, -1.0, 5),
      (3, 1.0, 5),
      (5, -1.0, 4),
      (6, 1.0, 3),
      (7, -1.0, 2),
    ]) {
      final o = principal[desde];
      final pts = [
        for (var i = 0; i <= n; i++)
          o +
              Offset(
                lado * (i * 3.3 - i * i * .12),
                -i * 3.6 - math.max(0, i - 1) * .8,
              ),
      ];
      _segmentos(c, pts, 3.4, 2.1);
    }
    _segmentos(c, principal, 4.6, 2.6);
    _celo(c, base + const Offset(0, -12), -.15);
  }

  void _retama(Canvas c) {
    const base = Offset(50, 42);
    // Raíz muy larga, con raicillas, que sigue fuera del pliego.
    _rama(
      c,
      [
        base,
        base + const Offset(.8, 18),
        base + const Offset(-.6, 38),
        base + const Offset(.3, 55),
      ],
      3.2,
      1.2,
      _colorRaiz,
      borde: _bordeRaiz,
    );
    for (final (y, dx) in [
      (6.0, -6.0),
      (11.0, 5.0),
      (19.0, -5.0),
      (27.0, 4.0),
      (36.0, -3.5),
      (45.0, 3.0),
    ]) {
      final o = base + Offset(0, y);
      _rama(
        c,
        [o, o + Offset(dx * .5, 1.6), o + Offset(dx, 3.6)],
        .9,
        .25,
        _colorRaiz,
        borde: _bordeRaiz,
        brillo: false,
      );
      final pelo = _t(const Color(0x88A0805A), .12);
      for (var k = 1; k <= 3; k++) {
        final q = o + Offset(dx * k / 4, 1.6 * k / 2);
        c.drawLine(q, q + const Offset(0, .9), pelo);
      }
    }
    // Cepa leñosa.
    _rama(
      c,
      [base + const Offset(0, 2), base + const Offset(.3, -3)],
      3.6,
      3,
      const Color(0xFF7C5A3A),
      brillo: false,
    );
    // Varas finas, verdes y largas, con estrías.
    for (var i = 0; i < 13; i++) {
      final k = (i - 6) / 6;
      final a = -_pi / 2 + k * .62;
      final largo = 37 - k.abs() * 9;
      final fin = base + _polar(a, largo) + Offset(k * 3, k.abs() * 4);
      final medio = base + _polar(a, largo * .55) + Offset(k * .6, 0);
      final inicio = base + const Offset(0, -2.6);
      final verde = Color.lerp(
        const Color(0xFF7FA650),
        const Color(0xFF94B865),
        (i % 3) / 2,
      )!;
      _rama(c, [inicio, medio, fin], 1.3, .5, verde, brillo: false);
      c.drawPath(_linea([inicio, medio, fin]), _t(_osc(verde, .3), .15));
      // Alguna hojita diminuta y racimos de flores blancas.
      if (i % 4 == 1) {
        final q = Offset.lerp(medio, fin, .2)!;
        c.drawOval(
          Rect.fromCenter(
            center: q + const Offset(1, 0),
            width: 1.8,
            height: .8,
          ),
          _r(const Color(0xFF8DBF5E)),
        );
      }
      if (i.isEven) {
        for (final f in [.62, .78]) {
          final q = Offset.lerp(medio, fin, f)!;
          _florRetama(c, q + Offset(k >= 0 ? .9 : -.9, 0), k >= 0);
        }
      }
    }
    _celo(c, base + const Offset(0, -10), .2);
    // Doblez: la raíz sigue más abajo.
    _discontinua(
      c,
      Path()
        ..moveTo(50.3, 96)
        ..lineTo(50.3, 99),
      _t(const Color(0xFF8A6A3F), .5),
      raya: .8,
    );
  }

  /// Flor de retama: blanca, con forma de mariposa.
  void _florRetama(Canvas c, Offset o, bool derecha) {
    final d = derecha ? 1.0 : -1.0;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(1.5);
    c.translate(-o.dx, -o.dy);
    c.drawCircle(o + Offset(-d * .5, .2), .45, _r(const Color(0xFF8A6A3F)));
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .2, -.4), width: 1.6, height: 1.8),
      _r(const Color(0xFFFFFFFF)),
    );
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .6, .4), width: 1.6, height: .9),
      _r(const Color(0xFFF5F5F4)),
    );
    c.drawOval(
      Rect.fromCenter(center: o + Offset(d * .2, -.4), width: 1.6, height: 1.8),
      _t(const Color(0x55A8A29E), .12),
    );
    c.restore();
  }

  /// Dónde se pone la lupa y qué punto de la planta mira, para cada parte.
  static (Offset, Offset) _sitioLupa(String planta, String lugar) =>
      switch ((planta, lugar)) {
        ('drosera', 'raiz') => (const Offset(79, 79), const Offset(50, 82)),
        ('drosera', 'tallo') => (const Offset(22, 21), const Offset(54, 25)),
        ('drosera', _) => (const Offset(79, 21), const Offset(67, 47)),
        ('salicornia', 'raiz') => (const Offset(79, 79), const Offset(57, 79)),
        ('salicornia', 'tallo') => (const Offset(21, 22), const Offset(49, 45)),
        ('salicornia', _) => (const Offset(80, 22), const Offset(60, 37)),
        (_, 'raiz') => (const Offset(78, 70), const Offset(51, 80)),
        (_, 'tallo') => (const Offset(22, 70), const Offset(38, 18)),
        _ => (const Offset(78, 70), const Offset(56, 22)),
      };

  void _lupa(Canvas c, String lugar) {
    final (centro, mira) = _sitioLupa(planta, lugar);
    const r = 17.0;
    // Círculo en la parte que se mira y cordón hasta la lupa.
    c.drawCircle(mira, 4.2, _r(const Color(0x33FDE047)));
    c.drawCircle(mira, 4.2, _t(const Color(0xFFD97706), .7));
    final dir = centro - mira;
    final unidad = dir / dir.distance;
    c.drawLine(
      mira + unidad * 4.2,
      centro - unidad * r,
      _t(const Color(0x99475569), .5),
    );
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: r)));
    c.drawCircle(centro, r, _r(const Color(0xFFFFFDF6)));
    c.translate(centro.dx, centro.dy);
    switch ((planta, lugar)) {
      case ('drosera', 'raiz'):
        _cercaRaizDrosera(c, r);
      case ('drosera', 'tallo'):
        _cercaTalloDrosera(c, r);
      case ('drosera', _):
        _cercaHojaDrosera(c, r);
      case ('salicornia', 'raiz'):
        _cercaRaizSalicornia(c, r);
      case ('salicornia', 'tallo'):
        _cercaTalloSalicornia(c, r);
      case ('salicornia', _):
        _cercaHojasSalicornia(c, r);
      case (_, 'raiz'):
        _cercaRaizRetama(c, r);
      case (_, 'tallo'):
        _cercaTalloRetama(c, r);
      default:
        _cercaHojasRetama(c, r);
    }
    c.restore();
    // Reflejo del cristal y aro de la lupa.
    c.drawArc(
      Rect.fromCircle(center: centro, radius: r - 3),
      3.6,
      .9,
      false,
      _t(const Color(0x88FFFFFF), 1.4),
    );
    c.drawCircle(centro, r, _t(const Color(0xFF334155), 1.8));
    c.drawCircle(centro, r - 1.1, _t(const Color(0x55FFFFFF), .6));
    final mango = centro + _polar(.8, r + .8);
    c.drawLine(
      mango,
      mango + _polar(.8, 7),
      _t(const Color(0xFF334155), 3)..strokeCap = StrokeCap.round,
    );
  }

  // ── Vistas de cerca (centradas en 0,0, radio r) ──────────────────────────

  void _cercaRaizDrosera(Canvas c, double r) {
    // Musgo empapado: cabecitas en estrella con agua brillando entre ellas.
    c.drawCircle(Offset.zero, r, _r(const Color(0xFF3F6A2C)));
    final rnd = math.Random(4);
    for (var i = 0; i < 26; i++) {
      final q = Offset(rnd.nextDouble() * 36 - 18, rnd.nextDouble() * 36 - 18);
      final rr = 2.2 + rnd.nextDouble() * 1.6;
      final tono = Color.lerp(
        const Color(0xFF7FA84A),
        const Color(0xFFC2CF72),
        rnd.nextDouble(),
      )!;
      for (var k = 0; k < 6; k++) {
        final a = k * _pi / 3 + rnd.nextDouble() * .3;
        c.drawPath(
          _lanza(q, q + _polar(a, rr), rr * .28),
          _r(k.isEven ? tono : _osc(tono, .12)),
        );
      }
      c.drawCircle(q, rr * .25, _r(_osc(tono, .25)));
    }
    for (final (q, rr) in [
      (const Offset(-7, 6), 1.5),
      (const Offset(5, -2), 1.2),
      (const Offset(9, 9), 1.4),
      (const Offset(-2, 12), 1.0),
      (const Offset(-10, -6), 1.1),
      (const Offset(2, 4), .9),
    ]) {
      c.drawCircle(q, rr, _r(const Color(0xCC7DD3FC)));
      c.drawCircle(q, rr, _t(const Color(0x880284C7), .15));
      c.drawCircle(
        q - Offset(rr * .35, rr * .35),
        rr * .3,
        _r(const Color(0xFFFFFFFF)),
      );
    }
    // Unas pocas raíces finas y cortas.
    for (final dx in [-4.0, 1.0, 5.0]) {
      _rama(
        c,
        [Offset(dx * .3, -r), Offset(dx * .7, -6), Offset(dx, 3)],
        .9,
        .3,
        const Color(0xFF5B3A22),
        brillo: false,
      );
    }
  }

  void _cercaTalloDrosera(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF1F7E6)));
    c.scale(1.7);
    c.translate(0, 2);
    // Un rabillo fino con capullos y flores blancas.
    _rama(
      c,
      const [Offset(-2, 18), Offset(-1, 4), Offset(2, -8)],
      1.2,
      .9,
      const Color(0xFF8FB04A),
    );
    for (final (q, abierta) in [
      (const Offset(2.4, -9), true),
      (const Offset(-2.6, -3), true),
      (const Offset(3.6, 2), false),
    ]) {
      if (abierta) {
        for (var i = 0; i < 5; i++) {
          final p = q + _polar(i * 1.257 - _pi / 2, 2.1);
          c.drawCircle(p, 1.7, _r(const Color(0xFFFFFFFF)));
          c.drawCircle(p, 1.7, _t(const Color(0xFFD6D3D1), .2));
        }
        c.drawCircle(q, 1, _r(const Color(0xFFFDE68A)));
      } else {
        c.drawOval(
          Rect.fromCenter(center: q, width: 2, height: 3),
          _r(const Color(0xFFB5C98A)),
        );
      }
    }
  }

  void _cercaHojaDrosera(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFEFF6E4)));
    c.scale(2.3);
    c.translate(-.6, 1);
    // El rabillo que llega desde abajo.
    _rama(
      c,
      const [Offset(-4, 9), Offset(-2.4, 5), Offset(-1.4, 2.6)],
      1.1,
      .9,
      const Color(0xFF9DB45A),
      brillo: false,
    );
    const centro = Offset(.4, -.6);
    // Pelillos largos: los de cerca del mosquito se doblan hacia él.
    for (var i = 0; i < 20; i++) {
      final a = i * _pi / 10;
      final borde = centro + Offset(math.cos(a) * 3.4, math.sin(a) * 2.8);
      final fuera = borde + _polar(a, 2.6);
      final cerca = (a - 5.2).abs() < 1.1 || (a - 5.2 + 2 * _pi).abs() < 1.1;
      final fin = cerca ? Offset.lerp(fuera, centro, .55)! : fuera;
      final pelo = Path()
        ..moveTo(borde.dx, borde.dy)
        ..quadraticBezierTo(fuera.dx, fuera.dy, fin.dx, fin.dy);
      c.drawPath(pelo, _t(const Color(0xFFC81E1E), .32));
      c.drawCircle(fin, .62, _r(const Color(0xCCDFF3FF)));
      c.drawCircle(fin, .62, _t(const Color(0x669AC7E6), .1));
      c.drawCircle(fin - const Offset(.2, .2), .2, _r(const Color(0xFFFFFFFF)));
    }
    final cuchara = Rect.fromCenter(center: centro, width: 7, height: 5.8);
    c.drawOval(
      cuchara,
      _g(cuchara, const [
        Color(0xFFB9C862),
        Color(0xFFD0603A),
        Color(0xFFA8281E),
      ]),
    );
    c.drawOval(cuchara, _t(const Color(0xFF7F1D1D), .15));
    for (var i = 0; i < 9; i++) {
      final q = centro + _polar(i * 2.4, 1 + (i % 3) * .7);
      c.drawCircle(q, .34, _r(const Color(0xFFB91C1C)));
      c.drawCircle(q, .22, _r(const Color(0xCCE0F2FE)));
    }
    _mosquito(c, centro + const Offset(1.2, -1), 1.1);
  }

  void _cercaRaizSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFF7A7468)));
    // Grietas del barro al secarse.
    final grieta = _t(const Color(0xFF57534E), .5);
    c.drawPath(
      Path()
        ..moveTo(-r, 4)
        ..lineTo(-6, 2)
        ..lineTo(-2, 8)
        ..lineTo(6, 6)
        ..lineTo(r, 10),
      grieta,
    );
    final rnd = math.Random(9);
    for (var i = 0; i < 24; i++) {
      final q = Offset(rnd.nextDouble() * 30 - 15, rnd.nextDouble() * 30 - 15);
      final l = 1.2 + rnd.nextDouble() * 1.6;
      c.save();
      c.translate(q.dx, q.dy);
      c.rotate(rnd.nextDouble());
      final cubo = Rect.fromCenter(center: Offset.zero, width: l, height: l);
      c.drawRect(cubo, _r(const Color(0xFFFFFFFF)));
      c.drawRect(cubo, _t(const Color(0xFFCBD5E1), .2));
      c.restore();
    }
    _rama(
      c,
      const [Offset(-4, -16), Offset(-2, -4), Offset(2, 10)],
      2.6,
      1.4,
      _colorRaiz,
      borde: _bordeRaiz,
    );
  }

  void _cercaTalloSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF3F7EC)));
    // Trocitos gordos y brillantes, uno encima de otro.
    for (var i = 0; i < 4; i++) {
      final y = 12 - i * 8.5;
      final caja = Rect.fromCenter(center: Offset(0, y), width: 12, height: 8);
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(3.5)),
        _g(
          caja,
          const [Color(0xFF8FCB63), Color(0xFF4E8F35)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(3.5)),
        _t(const Color(0xFF3F6E2A), .4),
      );
      c.drawLine(
        Offset(-3.6, y - 2.4),
        Offset(-3.6, y + 2),
        _t(const Color(0x88FFFFFF), .9),
      );
    }
    // Una gota de agua que sale al apretarlo.
    final gota = Path()
      ..moveTo(7, -1)
      ..quadraticBezierTo(11, 2, 10.4, 4.6)
      ..arcToPoint(const Offset(7.4, 4), radius: const Radius.circular(1.6))
      ..close();
    c.drawPath(gota, _r(const Color(0xDD7DD3FC)));
    c.drawCircle(const Offset(9.2, 3.4), .45, _r(const Color(0xFFFFFFFF)));
    // Dedos que lo aprietan.
    for (final d in [-1.0, 1.0]) {
      final dedo = Rect.fromCenter(
        center: Offset(d * 11, -6),
        width: 7,
        height: 9,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(dedo, const Radius.circular(3.5)),
        _r(const Color(0xFFF2C6A0)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(dedo, const Radius.circular(3.5)),
        _t(const Color(0xFFC58B63), .4),
      );
    }
  }

  void _cercaHojasSalicornia(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF3F7EC)));
    c.scale(1.35);
    // Una junta del tallo, muy aumentada: solo escamitas, ninguna hoja.
    for (final (y, alto) in [(-9.0, 14.0), (6.0, 14.0)]) {
      final caja = Rect.fromCenter(
        center: Offset(0, y),
        width: 13,
        height: alto,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(caja, const Radius.circular(4)),
        _g(
          caja,
          const [Color(0xFF8FCB63), Color(0xFF4E8F35)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
    }
    for (final d in [-1.0, 1.0]) {
      final escama = Path()
        ..moveTo(d * 6.4, -1.6)
        ..quadraticBezierTo(d * 9.4, -3.2, d * 8.2, -6.4)
        ..quadraticBezierTo(d * 6.6, -4.2, d * 5.8, -1.6)
        ..close();
      c.drawPath(escama, _r(const Color(0xFF6E9E45)));
      c.drawPath(escama, _t(const Color(0xFF3F6E2A), .35));
    }
    c.drawLine(
      const Offset(-6.5, -1.4),
      const Offset(6.5, -1.4),
      _t(const Color(0xFF3F6E2A), .5),
    );
  }

  void _cercaRaizRetama(Canvas c, double r) {
    // La raíz atraviesa capas de tierra hasta el agua de abajo.
    for (var i = 0; i < 4; i++) {
      c.drawRect(
        Rect.fromLTWH(-r, -r + i * 7, 2 * r, 7),
        _r(
          Color.lerp(const Color(0xFFC49A6C), const Color(0xFF8A5A33), i / 3)!,
        ),
      );
    }
    c.drawRect(
      Rect.fromLTWH(-r, -r + 28, 2 * r, 8),
      _r(const Color(0xFF5FA4D3)),
    );
    _rama(
      c,
      [
        const Offset(0, -18),
        const Offset(1, -4),
        const Offset(-1, 8),
        const Offset(0, 12),
      ],
      2.4,
      1.2,
      _colorRaiz,
      borde: _bordeRaiz,
    );
    final regla = _t(const Color(0xFF334155), .35);
    for (var y = -r + 2; y < r; y += 4) {
      c.drawLine(Offset(-r + 3, y), Offset(-r + 6, y), regla);
    }
  }

  void _cercaTalloRetama(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF5F2E6)));
    // Varas verdes con estrías, casi paralelas.
    for (final (x, ang) in [(-7.0, -.12), (0.0, .02), (7.0, .14)]) {
      c.save();
      c.translate(x, 0);
      c.rotate(ang);
      final vara = Rect.fromCenter(center: Offset.zero, width: 4, height: 40);
      c.drawRRect(
        RRect.fromRectAndRadius(vara, const Radius.circular(2)),
        _g(
          vara,
          const [Color(0xFF94BC62), Color(0xFF5E8A3A)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      for (final d in [-.8, .8]) {
        c.drawLine(
          Offset(d, -20),
          Offset(d, 20),
          _t(const Color(0xFF4A7330), .3),
        );
      }
      c.restore();
    }
  }

  void _cercaHojasRetama(Canvas c, double r) {
    c.drawCircle(Offset.zero, r, _r(const Color(0xFFF5F2E6)));
    c.scale(1.6);
    c.translate(-1, 0);
    // Una vara con una hojita diminuta, la marca de otra que se cayó y una
    // que va cayendo.
    final vara = Rect.fromCenter(center: Offset.zero, width: 4.2, height: 40);
    c.drawRRect(
      RRect.fromRectAndRadius(vara, const Radius.circular(2)),
      _g(
        vara,
        const [Color(0xFF94BC62), Color(0xFF5E8A3A)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    final hojita = Path()
      ..moveTo(2, -6)
      ..quadraticBezierTo(5.5, -8.5, 7.5, -7)
      ..quadraticBezierTo(5, -5, 2, -5.4)
      ..close();
    c.drawPath(hojita, _r(const Color(0xFF7DB352)));
    c.drawPath(hojita, _t(const Color(0xFF4A7330), .3));
    c.drawOval(
      Rect.fromCenter(center: const Offset(-2.1, 5), width: 1.4, height: 1),
      _r(const Color(0xFF8A6A3F)),
    );
    c.save();
    c.translate(-8, 10);
    c.rotate(.9);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 4, height: 1.6),
      _r(const Color(0xFFC9B26A)),
    );
    c.restore();
    final cae = _t(const Color(0x88A8A29E), .3);
    _discontinua(
      c,
      Path()
        ..moveTo(-3, 5.5)
        ..quadraticBezierTo(-7, 6, -7.6, 9),
      cae,
      raya: .8,
    );
  }

  @override
  bool shouldRepaint(PintorEjemplar old) =>
      old.planta != planta ||
      old.observando != observando ||
      old.parte != parte ||
      old.oscuro != oscuro;
}

/// Icono de una parte (raíz, tallo u hojas) para elegir el truco.
class PintorParte extends CustomPainter {
  const PintorParte(this.lugar);

  final String lugar;

  @override
  void paint(Canvas canvas, Size size) => PintorPieza(switch (lugar) {
    'raiz' => 'raiz-larga',
    'tallo' => 'tallo-liso',
    _ => 'hojas-grandes',
  }).paint(canvas, size);

  @override
  bool shouldRepaint(PintorParte old) => old.lugar != lugar;
}
