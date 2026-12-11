part of '../dibujos_savia.dart';

// --- Fácil: solo las hojas ---

/// La planta de la maceta a la que solo se le mojan las hojas: la tierra
/// sigue seca y las hojas, con gotas. Con [resultado] (`seca`, `crece` o
/// `igual`) se ve cómo está una semana después, según [progreso].
class PintorSoloHojas extends CustomPainter {
  const PintorSoloHojas({this.resultado, this.progreso = 1});

  final String? resultado;
  final double progreso;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 112.0;

  @override
  void paint(Canvas canvas, Size size) {
    final r = resultado;
    final t = r == null ? 0.0 : _ease(progreso);
    final k = math.min(size.width / 100, size.height / PintorPlantaMaceta.alto);
    canvas.save();
    canvas.translate(
      (size.width - 100 * k) / 2,
      size.height - PintorPlantaMaceta.alto * k,
    );
    if (r == 'crece') {
      // Crece desde el pie de la maceta.
      final pie = Offset(50 * k, PintorPlantaMaceta.alto * k);
      canvas.translate(pie.dx, pie.dy);
      canvas.scale(1 + .14 * t);
      canvas.translate(-pie.dx, -pie.dy);
    }
    final lienzo = Size(100 * k, PintorPlantaMaceta.alto * k);
    PintorPlantaMaceta(mustia: r == 'seca' ? t : 0).paint(canvas, lienzo);
    // Gotas sobre las hojas, que resbalan y se van al pasar los días.
    final hojas = PintorPlantaMaceta.zona('hojas');
    final quedan = r == null ? 1.0 : 1 - t;
    if (quedan > 0) {
      final rnd = math.Random(5);
      for (var i = 0; i < 9; i++) {
        final q = Offset(
          hojas.left + 8 + rnd.nextDouble() * (hojas.width - 16),
          hojas.top + 6 + rnd.nextDouble() * (hojas.height - 14),
        );
        _gota(
          canvas,
          (q + Offset(0, 6 * (1 - quedan))) * k,
          4.2 * k,
          _agua.withValues(alpha: .85 * quedan),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorSoloHojas old) =>
      old.resultado != resultado || old.progreso != progreso;
}

// --- Medio: el tirón del agua ---

/// Una planta con su tallo abierto para ver un vaso lleno de agua. Arriba,
/// las hojas sueltan vapor. Al acertar ([t] de 0 a 1), el agua del vaso
/// sube y entra más por la raíz.
class PintorTiron extends CustomPainter {
  const PintorTiron({this.t = 0});

  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 80.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final u = _ease(t);
    // Aire y suelo.
    final aire = Rect.fromLTRB(0, 0, 100 * s, 58 * s);
    canvas.drawRect(
      aire,
      _degradado(aire, const [Color(0xFFDDF1FD), Color(0xFFF4FBFF)]),
    );
    final suelo = Rect.fromLTRB(0, 58 * s, 100 * s, 80 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFF8D6E4F), Color(0xFF5D4330)]),
    );
    final rnd = math.Random(3);
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        p(rnd.nextDouble() * 100, 60 + rnd.nextDouble() * 20),
        (.3 + rnd.nextDouble() * .5) * s,
        _relleno(const Color(0x33000000)),
      );
    }
    // Agua entre la tierra, que la raíz va bebiendo.
    for (final (x, y) in const [
      (30.0, 66.0),
      (66.0, 70.0),
      (42.0, 75.0),
      (58.0, 64.0),
    ]) {
      _gota(canvas, p(x, y), 3.2 * s, _agua.withValues(alpha: .75));
    }
    // Raíces.
    for (final (b, g) in const [
      (Offset(50, 78), 2.6),
      (Offset(38, 74), 1.8),
      (Offset(62, 75), 1.8),
      (Offset(30, 68), 1.2),
      (Offset(70, 67), 1.2),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(50 * s, 60 * s)
          ..quadraticBezierTo(
            (50 + (b.dx - 50) * .3) * s,
            (b.dy - 3) * s,
            b.dx * s,
            b.dy * s,
          ),
        g * s,
        .5 * s,
        const Color(0xFFD8BE96),
        borde: const Color(0xFF8C6A42),
      );
    }
    // Hojas.
    for (final (x, y, a, l) in const [
      (48.0, 18.0, math.pi + .35, 20.0),
      (52.0, 14.0, -.35, 20.0),
      (48.0, 30.0, math.pi - .25, 17.0),
      (52.0, 26.0, .2, 17.0),
    ]) {
      _hoja(canvas, p(x, y), l * s, a);
    }
    // Tallo con una ventana para ver el vaso.
    final tallo = RRect.fromLTRBR(
      45 * s,
      10 * s,
      55 * s,
      62 * s,
      Radius.circular(4 * s),
    );
    canvas.drawRRect(
      tallo,
      _degradado(
        tallo.outerRect,
        const [Color(0xFFB5D896), _tallo, Color(0xFF4F7A33)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(tallo, _trazo(const Color(0xFF4F7A33), .6 * s));
    final vaso = RRect.fromLTRBR(
      47.6 * s,
      12 * s,
      52.4 * s,
      66 * s,
      Radius.circular(2.4 * s),
    );
    canvas.drawRRect(vaso, _relleno(const Color(0xFFF1F7EA)));
    canvas.save();
    canvas.clipRRect(vaso);
    // El agua del vaso, en una columna que sube sin romperse.
    canvas.drawRect(
      Rect.fromLTRB(47.6 * s, 12 * s, 52.4 * s, 66 * s),
      _relleno(_agua.withValues(alpha: .55)),
    );
    for (var k = 0; k < 9; k++) {
      final y = 64 - ((k * 6 + u * 24) % 54);
      _gota(canvas, p(50, y), 2.8 * s, _claro(_agua, .35));
    }
    canvas.restore();
    // Anillos del vaso.
    for (var y = 14.0; y < 64; y += 2.4) {
      canvas.drawLine(
        p(47.8, y),
        p(52.2, y + .5),
        _trazo(const Color(0x55385C2A), .35 * s),
      );
    }
    canvas.drawRRect(vaso, _trazo(const Color(0xFF6E9A4E), .5 * s));
    // Vapor que sale de las hojas, en volutas que se alejan.
    for (final (x, y, dir) in const [
      (22.0, 14.0, -1.0),
      (30.0, 26.0, -1.0),
      (78.0, 8.0, 1.0),
      (70.0, 22.0, 1.0),
    ]) {
      for (var k = 0; k < 2; k++) {
        final f = (k * .5 + u) % 1;
        final o = p(x + dir * f * 6, y - f * 7);
        final alfa = (1 - f) * .75;
        canvas.drawCircle(
          o,
          (1.4 + f * 1.6) * s,
          _relleno(Colors.white.withValues(alpha: alfa)),
        );
        canvas.drawCircle(
          o,
          (1.4 + f * 1.6) * s,
          _trazo(const Color(0xFF94A3B8).withValues(alpha: alfa * .6), .3 * s),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorTiron old) => old.t != t;
}

// --- Medio: los estomas con calor ---

/// Una planta al sol en tierra seca y cuarteada y, en una lupa, la piel de
/// su hoja con dos estomas abiertos que sueltan vapor. Al acertar ([t] de
/// 0 a 1), los estomas se cierran.
class PintorEstomas extends CustomPainter {
  const PintorEstomas({this.t = 0});

  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 70.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final u = _ease(t);
    final cielo = Rect.fromLTRB(0, 0, 100 * s, 52 * s);
    canvas.drawRect(
      cielo,
      _degradado(cielo, const [Color(0xFFFDE7B0), Color(0xFFFFF7E6)]),
    );
    // Sol fuerte.
    final sol = p(14, 12);
    canvas.drawCircle(
      sol,
      13 * s,
      _relleno(const Color(0xFFFDE047).withValues(alpha: .25)),
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        sol + d * 7.5 * s,
        sol + d * 10.5 * s,
        _trazo(const Color(0xFFF59E0B), 1.1 * s),
      );
    }
    canvas.drawCircle(
      sol,
      6 * s,
      _degradado(Rect.fromCircle(center: sol, radius: 6 * s), const [
        Color(0xFFFFE066),
        Color(0xFFF59E0B),
      ]),
    );
    // Tierra seca, cuarteada.
    final suelo = Rect.fromLTRB(0, 52 * s, 100 * s, 70 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFFD4B483), Color(0xFFB08A58)]),
    );
    final grieta = _trazo(const Color(0xFF7A5A33), .45 * s);
    for (final x in const [6.0, 18.0, 30.0, 44.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x * s, 53 * s)
          ..lineTo((x + 2) * s, 58 * s)
          ..lineTo((x + .5) * s, 64 * s)
          ..moveTo((x + 2) * s, 58 * s)
          ..lineTo((x + 5) * s, 60 * s),
        grieta,
      );
    }
    // La planta.
    _rama(
      canvas,
      Path()
        ..moveTo(26 * s, 53 * s)
        ..quadraticBezierTo(25 * s, 40 * s, 27 * s, 28 * s),
      2.6 * s,
      1.8 * s,
      _tallo,
    );
    for (final (y, a) in const [
      (42.0, math.pi + .5),
      (38.0, -.5),
      (32.0, math.pi + .2),
      (29.0, -.2),
    ]) {
      _hoja(canvas, p(26.4, y), 12 * s, a, rizo: .15);
    }
    // La lupa sobre la piel de la hoja.
    final centro = p(70, 34);
    final radio = 27 * s;
    canvas.drawLine(
      p(31, 33),
      centro - Offset(radio, 0),
      _trazo(const Color(0xFF94A3B8), .7 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centro, radius: radio)),
    );
    canvas.drawCircle(centro, radio, _relleno(const Color(0xFFDDEFC6)));
    // Células de la piel, como piezas de puzle.
    final celda = _trazo(const Color(0xFF8DB36A), .45 * s);
    for (var fila = -3; fila <= 3; fila++) {
      for (var col = -3; col <= 3; col++) {
        final o =
            centro +
            Offset((col * 9 + (fila.isEven ? 0 : 4)) * s, fila * 8 * s);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 4.5 * s, o.dy - 4 * s)
            ..quadraticBezierTo(
              o.dx,
              o.dy - 5.4 * s,
              o.dx + 4.5 * s,
              o.dy - 4 * s,
            )
            ..quadraticBezierTo(
              o.dx + 5.6 * s,
              o.dy,
              o.dx + 4.5 * s,
              o.dy + 4 * s,
            )
            ..quadraticBezierTo(
              o.dx,
              o.dy + 2.8 * s,
              o.dx - 4.5 * s,
              o.dy + 4 * s,
            )
            ..quadraticBezierTo(
              o.dx - 3.4 * s,
              o.dy,
              o.dx - 4.5 * s,
              o.dy - 4 * s,
            ),
          celda,
        );
      }
    }
    // Dos estomas: células oclusivas como alubias alrededor del poro.
    final abierto = 1 - u;
    for (final o in [
      centro + Offset(-8 * s, -4 * s),
      centro + Offset(9 * s, 8 * s),
    ]) {
      final ancho = 6.6 * s;
      final hueco = (.4 + 2 * abierto) * s;
      for (final lado in const [-1.0, 1.0]) {
        final celula = Path()
          ..moveTo(o.dx - ancho, o.dy)
          ..quadraticBezierTo(
            o.dx,
            o.dy + lado * (hueco + 7 * s),
            o.dx + ancho,
            o.dy,
          )
          ..quadraticBezierTo(o.dx, o.dy + lado * hueco, o.dx - ancho, o.dy)
          ..close();
        canvas.drawPath(celula, _relleno(const Color(0xFF7CB342)));
        canvas.drawPath(celula, _trazo(const Color(0xFF33691E), .4 * s));
        for (final f in const [-.4, 0.0, .4]) {
          canvas.drawCircle(
            o + Offset(f * ancho, lado * (hueco + 2.2 * s)),
            .7 * s,
            _relleno(const Color(0xFF2E7D32)),
          );
        }
      }
      canvas.drawOval(
        Rect.fromCenter(center: o, width: ancho * 1.3, height: hueco * 1.6),
        _relleno(const Color(0xFF1B3A12)),
      );
      // Vapor que escapa mientras está abierto.
      if (abierto > .05) {
        for (var k = 0; k < 3; k++) {
          final q = o + Offset((k - 1) * 2 * s, -(3 + k * 2.6) * s);
          canvas.drawCircle(
            q,
            (1 + k * .4) * s,
            _relleno(Colors.white.withValues(alpha: .8 * abierto)),
          );
        }
      }
    }
    canvas.restore();
    canvas.drawCircle(centro, radio, _trazo(const Color(0xFF334155), 1.8 * s));
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio * .84),
      math.pi * 1.1,
      math.pi * .3,
      false,
      _trazo(Colors.white.withValues(alpha: .7), 1.2 * s),
    );
  }

  @override
  bool shouldRepaint(PintorEstomas old) => old.t != t;
}

// --- Difícil: el corte de una rama ---

/// El corte de una rama, de fuera adentro: corteza (con los vasos
/// liberianos por dentro), madera (con los leñosos) y médula. Si se ha
/// [elegido] una parte, al lado aparece una lupa con sus vasos vistos a lo
/// largo y lo que viaja por ellos, según [t].
class PintorCorteRama extends CustomPainter {
  const PintorCorteRama({this.elegido, this.t = 0});

  final String? elegido;
  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 62.0;

  static const _centro = Offset(30, 31);

  /// Radios donde acaba cada parte, de dentro afuera.
  static const _medula = 6.0;
  static const _madera = 21.0;
  static const _corteza = 27.0;

  /// Qué parte hay en [local] (en píxeles, en un dibujo de tamaño [size]),
  /// o null si se toca fuera de la rama.
  static String? parteEn(Offset local, Size size) {
    final s = size.width / 100;
    final r = (local / s - _centro).distance;
    if (r <= _medula) return 'medula';
    if (r <= _madera) return 'madera';
    if (r <= _corteza + 1.5) return 'corteza';
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = _centro * s;
    final u = _ease(t);
    // Corteza: por fuera, dura y agrietada; por dentro, los vasos
    // liberianos, vivos.
    canvas.drawCircle(c, _corteza * s, _relleno(const Color(0xFF6D4C35)));
    canvas.drawCircle(
      c,
      (_corteza - 2.2) * s,
      _relleno(const Color(0xFF9C8455)),
    );
    final rnd = math.Random(9);
    for (var i = 0; i < 54; i++) {
      final a = i * math.pi * 2 / 54 + rnd.nextDouble() * .05;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawCircle(
        c + d * (_madera + 1.4 + rnd.nextDouble() * 2.6) * s,
        .55 * s,
        _relleno(const Color(0xFFC8B57A)),
      );
    }
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14 + .1;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * (_corteza - .2) * s,
        c + d * (_corteza - 2) * s,
        _trazo(const Color(0xFF3E2A1C), .5 * s),
      );
    }
    // Madera: anillos de crecimiento, radios y los poros de los vasos.
    canvas.drawCircle(
      c,
      _madera * s,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFF3DFAE), Color(0xFFE2C487)],
        ).createShader(Rect.fromCircle(center: c, radius: _madera * s)),
    );
    for (final r in const [9.5, 13.0, 16.5, 19.6]) {
      canvas.drawCircle(c, r * s, _trazo(const Color(0x66A07A3E), .5 * s));
    }
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * _medula * s,
        c + d * _madera * s,
        _trazo(const Color(0x33A07A3E), .35 * s),
      );
    }
    for (var i = 0; i < 70; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final r = _medula + 1.5 + rnd.nextDouble() * (_madera - _medula - 2.5);
      final q = c + Offset(math.cos(a), math.sin(a)) * r * s;
      canvas.drawCircle(
        q,
        (.45 + rnd.nextDouble() * .4) * s,
        _relleno(const Color(0xFF8A6A3A)),
      );
    }
    // Médula blanda.
    canvas.drawCircle(c, _medula * s, _relleno(const Color(0xFFFBF5E4)));
    for (var i = 0; i < 9; i++) {
      final q =
          c +
          Offset((rnd.nextDouble() - .5) * 7, (rnd.nextDouble() - .5) * 7) * s;
      canvas.drawCircle(q, 1.1 * s, _trazo(const Color(0x55B8A57A), .3 * s));
    }
    canvas.drawCircle(c, _medula * s, _trazo(const Color(0x88A07A3E), .4 * s));
    canvas.drawCircle(c, _madera * s, _trazo(const Color(0xFF7A5A2E), .5 * s));
    canvas.drawCircle(c, _corteza * s, _trazo(const Color(0xFF3E2A1C), .8 * s));

    final e = elegido;
    if (e == null || u <= 0) return;
    // La parte elegida, resaltada.
    final (r0, r1) = switch (e) {
      'medula' => (0.0, _medula),
      'madera' => (_medula, _madera),
      _ => (_madera, _corteza),
    };
    final anillo = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r1 * s))
      ..addOval(Rect.fromCircle(center: c, radius: r0 * s))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      anillo,
      _relleno(const Color(0xFFFDE047).withValues(alpha: .35 * u)),
    );
    if (e == 'medula') return;
    // La lupa: los vasos vistos a lo largo.
    final madera = e == 'madera';
    final lupa = const Offset(79, 31) * s;
    final radio = 19 * s * u;
    final desde = c + Offset((r0 + r1) / 2 * s, 0);
    canvas.drawLine(
      desde,
      lupa - Offset(radio, 0),
      _trazo(const Color(0xFF94A3B8), .7 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: lupa, radius: radio)),
    );
    canvas.drawCircle(
      lupa,
      radio,
      _relleno(madera ? const Color(0xFFF3DFAE) : const Color(0xFFE9EFD6)),
    );
    final carga = madera ? _agua : _azucar;
    for (final dx in const [-9.0, 0.0, 9.0]) {
      final x = lupa.dx + dx * s;
      final tubo = Rect.fromLTRB(
        x - 3 * s,
        lupa.dy - 20 * s,
        x + 3 * s,
        lupa.dy + 20 * s,
      );
      canvas.drawRect(
        tubo,
        _relleno(madera ? const Color(0xFFFFFBF0) : const Color(0xFFF6FAEC)),
      );
      canvas.drawLine(
        tubo.topLeft,
        tubo.bottomLeft,
        _trazo(const Color(0xFF8A6A3A), .5 * s),
      );
      canvas.drawLine(
        tubo.topRight,
        tubo.bottomRight,
        _trazo(const Color(0xFF8A6A3A), .5 * s),
      );
      if (madera) {
        // Tubo hueco con refuerzos en espiral y el agua subiendo dentro.
        final nivel = lupa.dy + 20 * s - 40 * s * u;
        canvas.drawRect(
          Rect.fromLTRB(tubo.left, nivel, tubo.right, tubo.bottom),
          _relleno(carga.withValues(alpha: .55)),
        );
        for (var y = tubo.top; y < tubo.bottom; y += 2.2 * s) {
          canvas.drawLine(
            Offset(tubo.left, y),
            Offset(tubo.right, y + 1.2 * s),
            _trazo(const Color(0x998A6A3A), .4 * s),
          );
        }
      } else {
        // Células vivas en fila, con tabiques como coladores, y el azúcar
        // pasando de una a otra.
        for (var y = tubo.top + 6 * s; y < tubo.bottom; y += 9 * s) {
          canvas.drawLine(
            Offset(tubo.left, y),
            Offset(tubo.right, y),
            _trazo(const Color(0xFF8A6A3A), .5 * s),
          );
          for (final f in const [-.5, 0.0, .5]) {
            canvas.drawCircle(
              Offset(x + f * 3.4 * s, y),
              .35 * s,
              _relleno(const Color(0xFFF6FAEC)),
            );
          }
        }
        for (var k = 0; k < 5; k++) {
          final y = tubo.bottom - ((k * 8 + u * 30 + dx) % 40) * s;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(x, y),
              width: 1.6 * s,
              height: 1.6 * s,
            ),
            _relleno(carga),
          );
        }
      }
    }
    canvas.restore();
    canvas.drawCircle(lupa, radio, _trazo(const Color(0xFF334155), 1.6 * s));
  }

  @override
  bool shouldRepaint(PintorCorteRama old) =>
      old.elegido != elegido || old.t != t;
}

// --- Difícil: el dormitorio de noche ---

/// Una habitación de noche: un niño dormido y una planta en la mesilla.
class PintorDormitorio extends CustomPainter {
  const PintorDormitorio();

  /// Alto del dibujo para un ancho de 100.
  static const alto = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final pared = Rect.fromLTRB(0, 0, 100 * s, 50 * s);
    canvas.drawRect(
      pared,
      _degradado(pared, const [Color(0xFF1E2B4A), Color(0xFF2E3D63)]),
    );
    final suelo = Rect.fromLTRB(0, 50 * s, 100 * s, 64 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFF4A3B33), Color(0xFF2F2620)]),
    );
    // Ventana con la luna y estrellas.
    final ventana = RRect.fromLTRBR(
      62 * s,
      6 * s,
      90 * s,
      30 * s,
      Radius.circular(1.5 * s),
    );
    canvas.drawRRect(
      ventana,
      _degradado(ventana.outerRect, const [
        Color(0xFF0B1026),
        Color(0xFF1F2F5C),
      ]),
    );
    final luna = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: p(82, 13), radius: 4 * s)),
      Path()..addOval(Rect.fromCircle(center: p(84, 11.6), radius: 3.6 * s)),
    );
    canvas.drawPath(luna, _relleno(const Color(0xFFFFF4C2)));
    for (final (x, y) in const [
      (67.0, 11.0),
      (72.0, 22.0),
      (86.0, 25.0),
      (70.0, 16.0),
    ]) {
      canvas.drawCircle(p(x, y), .5 * s, _relleno(Colors.white));
    }
    canvas.drawRRect(ventana, _trazo(const Color(0xFFB7A48A), 1.2 * s));
    canvas.drawLine(
      p(76, 6),
      p(76, 30),
      _trazo(const Color(0xFFB7A48A), .8 * s),
    );
    canvas.drawLine(
      p(62, 18),
      p(90, 18),
      _trazo(const Color(0xFFB7A48A), .8 * s),
    );
    // Luz de luna en el suelo.
    canvas.drawPath(
      Path()
        ..moveTo(62 * s, 30 * s)
        ..lineTo(90 * s, 30 * s)
        ..lineTo(80 * s, 64 * s)
        ..lineTo(48 * s, 64 * s)
        ..close(),
      _relleno(const Color(0x14FFF4C2)),
    );
    // La cama.
    final cabecero = RRect.fromLTRBR(
      4 * s,
      26 * s,
      9 * s,
      52 * s,
      Radius.circular(1.5 * s),
    );
    canvas.drawRRect(cabecero, _relleno(const Color(0xFF8B5E3C)));
    final colchon = RRect.fromLTRBR(
      6 * s,
      40 * s,
      52 * s,
      50 * s,
      Radius.circular(2 * s),
    );
    canvas.drawRRect(colchon, _relleno(const Color(0xFFE8E2D6)));
    canvas.drawRect(
      Rect.fromLTRB(8 * s, 50 * s, 50 * s, 53 * s),
      _relleno(const Color(0xFF6E4A30)),
    );
    // Almohada y niño dormido.
    canvas.drawOval(
      Rect.fromLTRB(9 * s, 34 * s, 22 * s, 42 * s),
      _relleno(Colors.white),
    );
    canvas.drawCircle(p(17, 36), 4.2 * s, _relleno(const Color(0xFFE9B68C)));
    canvas.drawArc(
      Rect.fromCircle(center: p(16.6, 34.6), radius: 4.4 * s),
      math.pi * .95,
      math.pi * 1.1,
      true,
      _relleno(const Color(0xFF4A2F1E)),
    );
    for (final dx in const [-1.4, 1.6]) {
      canvas.drawArc(
        Rect.fromCenter(
          center: p(17.6 + dx, 37),
          width: 1.6 * s,
          height: 1 * s,
        ),
        0,
        math.pi,
        false,
        _trazo(const Color(0xFF4A2F1E), .4 * s),
      );
    }
    // Manta.
    final manta = Path()
      ..moveTo(19 * s, 38 * s)
      ..quadraticBezierTo(30 * s, 33 * s, 50 * s, 38 * s)
      ..lineTo(51 * s, 49 * s)
      ..lineTo(18 * s, 49 * s)
      ..close();
    canvas.drawPath(
      manta,
      _degradado(manta.getBounds(), const [
        Color(0xFF5B8DEF),
        Color(0xFF3A63B8),
      ]),
    );
    for (var x = 24.0; x < 50; x += 6) {
      canvas.drawLine(
        p(x, 37),
        p(x + 1, 49),
        _trazo(const Color(0x33FFFFFF), .6 * s),
      );
    }
    // Mesilla con la planta.
    final mesa = RRect.fromLTRBR(
      54 * s,
      40 * s,
      66 * s,
      52 * s,
      Radius.circular(1 * s),
    );
    canvas.drawRRect(mesa, _relleno(const Color(0xFF9A6B45)));
    canvas.drawLine(
      p(55, 46),
      p(65, 46),
      _trazo(const Color(0xFF6E4A30), .5 * s),
    );
    final maceta = Path()
      ..moveTo(56.5 * s, 33 * s)
      ..lineTo(63.5 * s, 33 * s)
      ..lineTo(62.5 * s, 40 * s)
      ..lineTo(57.5 * s, 40 * s)
      ..close();
    canvas.drawPath(maceta, _relleno(_barro));
    canvas.drawPath(maceta, _trazo(_barroOscuro, .4 * s));
    for (final (a, l) in const [
      (-math.pi / 2 - .9, 8.0),
      (-math.pi / 2 - .35, 10.0),
      (-math.pi / 2 + .3, 9.5),
      (-math.pi / 2 + .9, 7.5),
    ]) {
      _hoja(
        canvas,
        p(60, 33),
        l * s,
        a,
        color: const Color(0xFF3F7D46),
        nervio: const Color(0xFF8DB68F),
      );
    }
    // Penumbra de la noche.
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0x22000814)));
  }

  @override
  bool shouldRepaint(PintorDormitorio old) => false;
}

// --- Difícil: moléculas de los gases ---

/// Una molécula de oxígeno (O₂) o de dióxido de carbono (CO₂), de radio
/// [r] alrededor de [o].
void moleculaGas(Canvas canvas, Offset o, double r, {required bool co2}) {
  void bola(Offset q, double radio, Color color) {
    canvas.drawCircle(
      q,
      radio,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.4),
          colors: [_claro(color, .45), color, _oscuro(color, .3)],
        ).createShader(Rect.fromCircle(center: q, radius: radio)),
    );
    canvas.drawCircle(q, radio, _trazo(_oscuro(color, .5), radio * .12));
  }

  const rojo = Color(0xFFE53935);
  if (co2) {
    bola(o - Offset(r * .62, 0), r * .42, rojo);
    bola(o + Offset(r * .62, 0), r * .42, rojo);
    bola(o, r * .5, const Color(0xFF374151));
  } else {
    bola(o - Offset(r * .34, 0), r * .46, rojo);
    bola(o + Offset(r * .34, 0), r * .46, rojo);
  }
}

/// Una molécula sola, para los botones de los gases.
class PintorMolecula extends CustomPainter {
  const PintorMolecula({required this.co2});

  final bool co2;

  @override
  void paint(Canvas canvas, Size size) => moleculaGas(
    canvas,
    size.center(Offset.zero),
    math.min(size.width / 2, size.height) * .9,
    co2: co2,
  );

  @override
  bool shouldRepaint(PintorMolecula old) => old.co2 != co2;
}

/// Un trozo de vaso, vacío, para los botones de los vasos.
class PintorTuboVaso extends CustomPainter {
  const PintorTuboVaso({required this.xilema});

  final bool xilema;

  @override
  void paint(Canvas canvas, Size size) => _tubo(
    canvas,
    Offset(size.width / 2, 2),
    Offset(size.width / 2, size.height - 2),
    size.width * .62,
    xilema ? colorVasoLenoso : colorVasoLiberiano,
    xilema: xilema,
  );

  @override
  bool shouldRepaint(PintorTuboVaso old) => old.xilema != xilema;
}
