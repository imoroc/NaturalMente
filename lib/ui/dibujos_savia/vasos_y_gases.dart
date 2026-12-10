part of '../dibujos_savia.dart';

// --- Difícil: los dos vasos ---

/// Dónde está cada sitio de la planta (en un cuadro de 100 × 110) y dónde se
/// une al tallo.
const sitiosPlantaSavia = {
  'raiz': (Offset(50, 104), 96.0),
  'hojas': (Offset(24, 36), 40.0),
  'fruto': (Offset(76, 62), 58.0),
  'brote': (Offset(50, 10), 16.0),
};

/// El camino de la savia de [desde] a [hacia] por el lado de [vaso] del
/// tallo (el xilema a la izquierda, el floema a la derecha).
Path caminoSavia(String desde, String hacia, String vaso, double s) {
  final lado = vaso == 'xilema' ? -2.6 : 2.6;
  final (a, ya) = sitiosPlantaSavia[desde]!;
  final (b, yb) = sitiosPlantaSavia[hacia]!;
  return Path()
    ..moveTo(a.dx * s, a.dy * s)
    ..lineTo((50 + lado) * s, ya * s)
    ..lineTo((50 + lado) * s, yb * s)
    ..lineTo(b.dx * s, b.dy * s);
}

/// Un tubo de savia de [a] a [b]: el xilema con anillos (es leñoso) y el
/// floema con tabiques de cribas.
void _tubo(
  Canvas canvas,
  Offset a,
  Offset b,
  double g,
  Color color, {
  required bool xilema,
}) {
  final d = b - a;
  final largo = d.distance;
  final u = d / largo;
  final n = Offset(-u.dy, u.dx);
  canvas.drawLine(a, b, _trazo(_oscuro(color, .35), g * 1.35));
  canvas.drawLine(a, b, _trazo(_claro(color, .55), g));
  canvas.drawLine(
    a - n * g * .2,
    b - n * g * .2,
    _trazo(Colors.white.withValues(alpha: .5), g * .25),
  );
  final paso = g * (xilema ? 1.1 : 2.6);
  final marca = _trazo(_oscuro(color, .1).withValues(alpha: .8), g * .22);
  for (var k = paso / 2; k < largo; k += paso) {
    final o = a + u * k;
    if (xilema) {
      canvas.drawLine(
        o - n * g * .45 - u * g * .2,
        o + n * g * .45 + u * g * .2,
        marca,
      );
    } else {
      canvas.drawLine(o - n * g * .5, o + n * g * .5, marca);
      for (final f in const [-.25, .25]) {
        canvas.drawCircle(o + n * g * f, g * .08, _relleno(_oscuro(color, .3)));
      }
    }
  }
}

/// La planta con sus dos redes de vasos. Mientras [t] va de 0 a 1, la gota
/// de [carga] viaja de [desde] a [hacia] por [vaso].
class PintorVasos extends CustomPainter {
  const PintorVasos({
    required this.carga,
    required this.desde,
    required this.hacia,
    this.vaso,
    this.t = 0,
  });

  final String carga;
  final String desde;
  final String hacia;
  final String? vaso;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    // El suelo, cortado.
    final suelo = Rect.fromLTRB(0, 92 * s, 100 * s, 110 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFFD9BA8C), Color(0xFFB48C5E)]),
    );
    final rnd = math.Random(2);
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        p(rnd.nextDouble() * 100, 94 + rnd.nextDouble() * 16),
        (.4 + rnd.nextDouble() * .6) * s,
        _relleno(const Color(0x40765A36)),
      );
    }
    canvas.drawLine(
      p(0, 92),
      p(100, 92),
      _trazo(const Color(0xFF7A5A33), .8 * s),
    );
    for (var x = 4.0; x < 100; x += 7) {
      if ((x - 50).abs() < 8) continue;
      for (final d in const [-1.0, 0.0, 1.0]) {
        canvas.drawLine(
          p(x, 92),
          p(x + d * 1.2, 89.5 - d.abs() * .6),
          _trazo(const Color(0xFF6FA34A), .6 * s),
        );
      }
    }
    // Las raíces.
    for (final (b, g) in const [
      (Offset(50, 109), 3.0),
      (Offset(38, 108), 2.2),
      (Offset(62, 108), 2.2),
      (Offset(30, 101), 1.6),
      (Offset(70, 101), 1.6),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(50 * s, 95 * s)
          ..quadraticBezierTo(
            (50 + (b.dx - 50) * .3) * s,
            (b.dy - 4) * s,
            b.dx * s,
            b.dy * s,
          ),
        g * s,
        .6 * s,
        const Color(0xFFD8BE96),
        borde: const Color(0xFF8C6A42),
      );
    }

    // El tallo y las ramas, verdes.
    const verde = Color(0xFF8DB86B);
    for (final (a, b) in const [
      (Offset(50, 41), Offset(27, 36)),
      (Offset(50, 58), Offset(72, 60)),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(a.dx * s, a.dy * s)
          ..lineTo(b.dx * s, b.dy * s),
        6 * s,
        4.6 * s,
        verde,
        brillo: false,
      );
    }
    final tallo = RRect.fromLTRBR(
      45 * s,
      12 * s,
      55 * s,
      98 * s,
      Radius.circular(4 * s),
    );
    canvas.drawRRect(
      tallo,
      _degradado(
        tallo.outerRect,
        const [Color(0xFFB5D896), verde, Color(0xFF5E8F3F)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(tallo, _trazo(const Color(0xFF4F7A33), .8 * s));
    // La ventana: el tallo abierto para ver los vasos.
    final ventana = RRect.fromLTRBR(
      46.2 * s,
      14 * s,
      53.8 * s,
      96 * s,
      Radius.circular(3 * s),
    );
    canvas.drawRRect(ventana, _relleno(const Color(0xFFEFF7E2)));
    canvas.drawRRect(ventana, _trazo(const Color(0xFF6E9A4E), .5 * s));
    // La madera por dentro y la corteza por fuera, con sus vasos, del mismo
    // color: lo que viaja por ellos se ve al moverse.
    canvas.drawRRect(
      RRect.fromLTRBR(46.2 * s, 14 * s, 50 * s, 96 * s, Radius.circular(3 * s)),
      _relleno(const Color(0xFFF3E3BC)),
    );
    _tubo(
      canvas,
      p(47.4, 15),
      p(47.4, 96),
      1.8 * s,
      colorVasoLenoso,
      xilema: true,
    );
    _tubo(
      canvas,
      p(52.6, 15),
      p(52.6, 96),
      1.8 * s,
      colorVasoLiberiano,
      xilema: false,
    );
    for (final (dy, color, xil) in const [
      (-1.0, colorVasoLenoso, true),
      (1.0, colorVasoLiberiano, false),
    ]) {
      _tubo(
        canvas,
        p(47.4, 40 + dy),
        p(28, 36 + dy),
        1.1 * s,
        color,
        xilema: xil,
      );
      _tubo(
        canvas,
        p(52.6, 58 + dy),
        p(72, 60 + dy),
        1.1 * s,
        color,
        xilema: xil,
      );
    }

    // Hojas, fruto y brote.
    for (final (x, y, a, l) in const [
      (27.0, 36.0, math.pi + .3, 19.0),
      (27.0, 36.0, math.pi - .65, 17.0),
      (29.0, 37.0, math.pi + 1.05, 15.0),
    ]) {
      _hoja(canvas, p(x, y), l * s, a);
    }
    // Un tomate con su cáliz verde y brillo.
    final fruto = p(76, 66);
    canvas.drawLine(
      p(72, 60),
      p(75.5, 59.5),
      _trazo(const Color(0xFF5E8F3F), 1.4 * s),
    );
    canvas.drawOval(
      Rect.fromCenter(center: fruto, width: 15.5 * s, height: 13.5 * s),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.4, -.45),
          colors: [Color(0xFFFF7A6B), Color(0xFFE53935), Color(0xFFA51B1B)],
          stops: [0, .55, 1],
        ).createShader(Rect.fromCircle(center: fruto, radius: 7.5 * s)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: fruto, width: 15.5 * s, height: 13.5 * s),
      _trazo(const Color(0xFF8E1B1B), .6 * s),
    );
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * math.pi * 2 / 5;
      canvas.drawLine(
        fruto - Offset(0, 6 * s),
        fruto -
            Offset(0, 6 * s) +
            Offset(math.cos(a), math.sin(a) * .5) * 3.6 * s,
        _trazo(const Color(0xFF3F7A2A), 1.1 * s),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: fruto + Offset(-3 * s, -2.4 * s),
        width: 3 * s,
        height: 2 * s,
      ),
      _relleno(Colors.white.withValues(alpha: .6)),
    );
    // El brote: dos hojitas tiernas plegadas.
    for (final a in const [-math.pi / 2 - .45, -math.pi / 2 + .45]) {
      _hoja(
        canvas,
        p(50, 13),
        8.5 * s,
        a,
        color: const Color(0xFFA6D86E),
        anchura: .32,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: p(50, 11), width: 3 * s, height: 5 * s),
      _relleno(const Color(0xFF8BC34A)),
    );

    // La gota de savia.
    final color = carga == 'agua' ? _agua : _azucar;
    final v = vaso;
    Offset donde;
    if (v != null && t > 0 && carga == 'agua') {
      // Arriba, el agua se evapora por las hojas y tira de la de abajo.
      for (final (x, y) in const [(12.0, 30.0), (16.0, 44.0), (8.0, 37.0)]) {
        final f = (_ease(t) * 1.6 + x / 20) % 1;
        canvas.drawCircle(
          p(x - f * 6, y - f * 5),
          (1.2 + f * 1.4) * s,
          _relleno(Colors.white.withValues(alpha: .85 * (1 - f))),
        );
      }
    }
    if (v != null && t > 0 && carga == 'azucar') {
      // El azúcar entra en el vaso desde las hojas, y el agua tras él.
      for (var k = 0; k < 3; k++) {
        final f = (_ease(t) + k / 3) % 1;
        canvas.drawRect(
          Rect.fromCenter(
            center: p(30 + f * 18, 38 + f * 2),
            width: 1.6 * s,
            height: 1.6 * s,
          ),
          _relleno(_azucar),
        );
      }
    }
    if (v != null && t > 0) {
      final m = caminoSavia(desde, hacia, v, s).computeMetrics().first;
      donde = m.getTangentForOffset(m.length * _ease(t))!.position;
      final hecho = m.extractPath(0, m.length * _ease(t));
      canvas.drawPath(
        hecho,
        _trazo(Colors.white.withValues(alpha: .8), 3.6 * s),
      );
      canvas.drawPath(hecho, _trazo(color, 2.2 * s));
    } else {
      donde = sitiosPlantaSavia[desde]!.$1 * s;
    }
    // El destino, marcado con un aro de puntos.
    final destino = sitiosPlantaSavia[hacia]!.$1 * s;
    canvas.drawCircle(
      destino,
      8 * s,
      _relleno(Colors.white.withValues(alpha: .25)),
    );
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi * 2 / 16;
      canvas.drawArc(
        Rect.fromCircle(center: destino, radius: 8 * s),
        a,
        math.pi / 16,
        false,
        _trazo(const Color(0xFF0F172A).withValues(alpha: .6), 1 * s),
      );
    }
    canvas.drawCircle(
      donde + Offset(.4 * s, .6 * s),
      4.4 * s,
      _relleno(const Color(0x33000000)),
    );
    canvas.drawCircle(
      donde,
      4.2 * s,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.4),
          colors: [_claro(color, .5), color, _oscuro(color, .2)],
        ).createShader(Rect.fromCircle(center: donde, radius: 4.2 * s)),
    );
    canvas.drawCircle(donde, 4.2 * s, _trazo(Colors.white, 1 * s));
    canvas.drawCircle(
      donde - Offset(1.4 * s, 1.4 * s),
      1 * s,
      _relleno(Colors.white.withValues(alpha: .8)),
    );
  }

  @override
  bool shouldRepaint(PintorVasos old) =>
      old.carga != carga ||
      old.desde != desde ||
      old.hacia != hacia ||
      old.vaso != vaso ||
      old.t != t;
}

// --- Difícil: el anillado ---

/// Un arbolito con un anillo de corteza quitado a media altura.
///
/// [resultado] es cómo queda unas semanas después (`abultada`, `seca` o
/// `igual`), o null recién anillado; [progreso] va de 0 a 1 hasta él.
class PintorAnillado extends CustomPainter {
  const PintorAnillado({this.resultado, this.progreso = 1});

  final String? resultado;
  final double progreso;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final t = resultado == null ? 0.0 : _ease(progreso);
    final seca = resultado == 'seca' ? t : 0.0;
    final bulto = resultado == 'abultada' ? t : 0.0;
    // El suelo, con hierba.
    final suelo = Rect.fromLTRB(0, 98 * s, 100 * s, 112 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, [
        Color.lerp(const Color(0xFFB9D58A), const Color(0xFFD6C79A), seca)!,
        Color.lerp(const Color(0xFF94B865), const Color(0xFFC2AE7C), seca)!,
      ]),
    );
    for (var x = 3.0; x < 100; x += 6) {
      if ((x - 50).abs() < 9) continue;
      for (final d in const [-1.0, 0.0, 1.0]) {
        canvas.drawLine(
          p(x, 99),
          p(x + d * 1.4, 96 - d.abs() * .8),
          _trazo(
            Color.lerp(const Color(0xFF6FA34A), const Color(0xFFB09A6A), seca)!,
            .7 * s,
          ),
        );
      }
    }
    const corteza = Color(0xFF8D6E63);
    // Las ramas de la copa, por detrás de las hojas.
    for (final (a, b) in const [
      (Offset(50, 34), Offset(32, 24)),
      (Offset(50, 32), Offset(68, 22)),
      (Offset(50, 30), Offset(50, 12)),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(a.dx * s, a.dy * s)
          ..lineTo(b.dx * s, b.dy * s),
        3.4 * s,
        1.4 * s,
        corteza,
        brillo: false,
      );
    }
    // El tronco, con el pie ensanchado y el bulto justo encima del anillo.
    final tronco = Path()
      ..moveTo(40 * s, 100 * s)
      ..quadraticBezierTo(45 * s, 97 * s, 45 * s, 90 * s)
      ..lineTo(45 * s, 74 * s)
      ..lineTo(45 * s, 66 * s)
      ..quadraticBezierTo((45 - 6 * bulto) * s, 61 * s, 45 * s, 54 * s)
      ..lineTo(46 * s, 30 * s)
      ..lineTo(54 * s, 30 * s)
      ..lineTo(55 * s, 54 * s)
      ..quadraticBezierTo((55 + 6 * bulto) * s, 61 * s, 55 * s, 66 * s)
      ..lineTo(55 * s, 90 * s)
      ..quadraticBezierTo(55 * s, 97 * s, 60 * s, 100 * s)
      ..close();
    canvas.drawPath(
      tronco,
      _degradado(
        Rect.fromLTRB(39 * s, 30 * s, 61 * s, 100 * s),
        const [Color(0xFFB0907E), corteza, Color(0xFF5D4037)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.save();
    canvas.clipPath(tronco);
    // Grietas de la corteza.
    final grieta = _trazo(const Color(0xFF4E342E), .5 * s);
    final rnd = math.Random(8);
    for (var i = 0; i < 14; i++) {
      final x = 45.5 + rnd.nextDouble() * 9;
      final y = 32 + rnd.nextDouble() * 64;
      canvas.drawPath(
        Path()
          ..moveTo(x * s, y * s)
          ..quadraticBezierTo((x + .8) * s, (y + 3) * s, x * s, (y + 6) * s),
        grieta,
      );
    }
    // El bulto: la corteza hinchada, más clara y con su brillo.
    if (bulto > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50, 60.5),
          width: (10 + 11 * bulto) * s,
          height: 11 * s,
        ),
        _relleno(const Color(0xFFA1887F).withValues(alpha: .6 * bulto)),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: p(48, 60.5),
          width: (8 + 9 * bulto) * s,
          height: 8 * s,
        ),
        math.pi * .8,
        math.pi * .5,
        false,
        _trazo(Colors.white.withValues(alpha: .35 * bulto), .9 * s),
      );
    }
    canvas.restore();
    canvas.drawPath(tronco, _trazo(const Color(0xFF4E342E), .7 * s));
    // El anillo sin corteza: se ve la madera, con sus vetas.
    final anillo = RRect.fromLTRBR(
      44.6 * s,
      66 * s,
      55.4 * s,
      74 * s,
      Radius.circular(.8 * s),
    );
    canvas.drawRRect(
      anillo,
      _degradado(
        anillo.outerRect,
        const [Color(0xFFFFF1D6), Color(0xFFF3DFC1), Color(0xFFD9BE96)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    for (final x in const [47.0, 49.4, 51.6, 53.6]) {
      canvas.drawLine(
        p(x, 66.6),
        p(x + .3, 73.4),
        _trazo(const Color(0xFFC9A77A), .4 * s),
      );
    }
    // Los bordes de la corteza cortada.
    for (final y in const [66.0, 74.0]) {
      canvas.drawLine(
        p(44.6, y),
        p(55.4, y),
        _trazo(const Color(0xFF3E2723), 1 * s),
      );
    }
    // La copa: grupos de hojas con luz y sombra.
    final hoja = Color.lerp(_verde, const Color(0xFFB08850), seca)!;
    final encoge = 1 - .15 * seca;
    const grupos = [
      (32.0, 30.0, 14.0),
      (68.0, 30.0, 14.0),
      (50.0, 20.0, 18.0),
      (40.0, 12.0, 12.0),
      (60.0, 12.0, 12.0),
    ];
    for (final (x, y, r) in grupos) {
      canvas.drawCircle(
        p(x, y + 4 * seca),
        (r * encoge + .9) * s,
        _relleno(_oscuro(hoja, .45)),
      );
    }
    for (final (x, y, r) in grupos) {
      final o = p(x, y + 4 * seca);
      canvas.drawCircle(
        o,
        r * s * encoge,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.35, -.45),
            colors: [_claro(hoja, .25), hoja, _oscuro(hoja, .25)],
          ).createShader(Rect.fromCircle(center: o, radius: r * s)),
      );
    }
    // Hojitas sueltas sobre la copa.
    final rnd2 = math.Random(4);
    for (final (x, y, r) in grupos) {
      for (var k = 0; k < 6; k++) {
        final a = rnd2.nextDouble() * math.pi * 2;
        final d = math.sqrt(rnd2.nextDouble()) * r * .7 * encoge;
        final o = p(x + math.cos(a) * d, y + 4 * seca + math.sin(a) * d);
        canvas.drawOval(
          Rect.fromCenter(center: o, width: 3 * s, height: 1.8 * s),
          _relleno(
            (math.sin(a) < 0 ? _claro(hoja, .35) : _oscuro(hoja, .2))
                .withValues(alpha: .8),
          ),
        );
      }
    }
    // Hojas secas caídas en el suelo.
    if (seca > 0) {
      for (final (x, a) in const [
        (20.0, .3),
        (34.0, -.4),
        (66.0, .5),
        (80.0, -.2),
      ]) {
        _hoja(
          canvas,
          p(x, 103),
          7 * s * seca,
          a,
          color: const Color(0xFFB08850),
          nervio: const Color(0xFF8D6E63),
          rizo: .5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorAnillado old) =>
      old.resultado != resultado || old.progreso != progreso;
}

// --- Difícil: los gases de la hoja ---

/// El corte de una hoja, de día o de noche: arriba el cielo, en medio las
/// células con sus cloroplastos y los huecos de aire, y abajo un estoma
/// abierto. Los gases ya tocados ([gases]) se ven entrando o saliendo por
/// el estoma; [nuevo] es el que está pasando, con su [t].
class PintorHojaGases extends CustomPainter {
  const PintorHojaGases({
    required this.momento,
    this.gases = const {},
    this.nuevo,
    this.t = 0,
  });

  final String momento;
  final Set<String> gases;
  final String? nuevo;
  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 66.0;

  /// Por dónde pasa cada gas, de fuera adentro: desde el aire de abajo,
  /// por el estoma, hasta un hueco de la hoja.
  static List<Offset> _camino(String gas) {
    final o2 = gas.startsWith('o2');
    final x = o2 ? 30.0 : 70.0;
    return [
      Offset(x, 63),
      Offset((x + 50) / 2, 58),
      const Offset(50, 50.5),
      Offset(o2 ? 41 : 59, 44),
      Offset(o2 ? 34 : 66, 40),
    ];
  }

  static Offset _en(List<Offset> pts, double f) {
    final tramos = pts.length - 1;
    final x = (f.clamp(0.0, 1.0) * tramos);
    final i = math.min(x.floor(), tramos - 1);
    return Offset.lerp(pts[i], pts[i + 1], x - i)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final dia = momento == 'dia';
    final marco = RRect.fromLTRBR(
      0,
      0,
      100 * s,
      alto * s,
      Radius.circular(6 * s),
    );
    canvas.save();
    canvas.clipRRect(marco);
    // Cielo arriba y aire abajo.
    final cielo = Rect.fromLTRB(0, 0, 100 * s, 20 * s);
    canvas.drawRect(
      cielo,
      _degradado(
        cielo,
        dia
            ? const [Color(0xFF8ECDF7), Color(0xFFD6EEFD)]
            : const [Color(0xFF0B1226), Color(0xFF22345A)],
      ),
    );
    final abajo = Rect.fromLTRB(0, 52 * s, 100 * s, alto * s);
    canvas.drawRect(
      abajo,
      _degradado(
        abajo,
        dia
            ? const [Color(0xFFE6F4FC), Color(0xFFCFE8F8)]
            : const [Color(0xFF1B2A48), Color(0xFF111B33)],
      ),
    );
    if (dia) {
      final sol = p(88, 8);
      canvas.drawCircle(
        sol,
        12 * s,
        _relleno(const Color(0xFFFFF3B0).withValues(alpha: .5)),
      );
      canvas.drawCircle(
        sol,
        6 * s,
        _degradado(Rect.fromCircle(center: sol, radius: 6 * s), const [
          Color(0xFFFFE066),
          Color(0xFFF59E0B),
        ]),
      );
      // Rayos que entran en la hoja.
      for (final x in const [20.0, 42.0, 64.0]) {
        canvas.drawPath(
          Path()
            ..moveTo((x + 10) * s, 0)
            ..lineTo((x + 14) * s, 0)
            ..lineTo((x + 4) * s, 30 * s)
            ..lineTo(x * s, 30 * s)
            ..close(),
          _relleno(const Color(0x33FFF3B0)),
        );
      }
    } else {
      final o = p(88, 9);
      final luna = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: o, radius: 5 * s)),
        Path()..addOval(
          Rect.fromCircle(
            center: o + Offset(2.2 * s, -1.8 * s),
            radius: 4.4 * s,
          ),
        ),
      );
      canvas.drawPath(luna, _relleno(const Color(0xFFFFF7D6)));
      for (final (x, y) in const [
        (10.0, 6.0),
        (30.0, 12.0),
        (54.0, 5.0),
        (72.0, 14.0),
      ]) {
        canvas.drawCircle(
          p(x, y),
          .55 * s,
          _relleno(Colors.white.withValues(alpha: .8)),
        );
      }
    }
    // La hoja, por dentro.
    final hoja = Rect.fromLTRB(0, 20 * s, 100 * s, 52 * s);
    canvas.drawRect(
      hoja,
      _relleno(dia ? const Color(0xFFCFE3B0) : const Color(0xFF7E9670)),
    );
    final pared = _trazo(
      dia ? const Color(0xFF6E9A4E) : const Color(0xFF3F5A3A),
      .4 * s,
    );
    final cloro = dia ? const Color(0xFF2E9E3E) : const Color(0xFF2F5E36);
    // Piel de arriba.
    for (var x = 0.0; x < 100; x += 6) {
      final r = Rect.fromLTRB(x * s, 20 * s, (x + 6) * s, 23 * s);
      canvas.drawRect(
        r,
        _relleno(dia ? const Color(0xFFEFF7E2) : const Color(0xFFA9B8A0)),
      );
      canvas.drawRect(r, pared);
    }
    // Células en empalizada, llenas de cloroplastos.
    for (var x = .5; x < 100; x += 4.4) {
      final r = RRect.fromLTRBR(
        x * s,
        23.4 * s,
        (x + 3.8) * s,
        33.4 * s,
        Radius.circular(1.6 * s),
      );
      canvas.drawRRect(
        r,
        _relleno(dia ? const Color(0xFFB9DA8E) : const Color(0xFF6F8A60)),
      );
      canvas.drawRRect(r, pared);
      for (var k = 0; k < 4; k++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: p(x + (k.isEven ? 1.2 : 2.6), 25.2 + k * 2.3),
            width: 1.6 * s,
            height: 1.1 * s,
          ),
          _relleno(cloro),
        );
      }
    }
    // Células esponjosas con huecos de aire entre ellas.
    final rnd = math.Random(4);
    for (var i = 0; i < 26; i++) {
      final q = p(
        2 + (i % 13) * 7.8 + (i ~/ 13) * 3.6,
        37.5 + (i ~/ 13) * 6.4 + rnd.nextDouble(),
      );
      if ((q.dx / s - 50).abs() < 5 && q.dy / s > 41) continue;
      canvas.drawOval(
        Rect.fromCenter(center: q, width: 5.6 * s, height: 4.2 * s),
        _relleno(dia ? const Color(0xFFB2D38A) : const Color(0xFF6A8460)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: q, width: 5.6 * s, height: 4.2 * s),
        pared,
      );
      canvas.drawCircle(q + Offset(.8 * s, 0), .55 * s, _relleno(cloro));
      canvas.drawCircle(q - Offset(1 * s, .6 * s), .55 * s, _relleno(cloro));
    }
    // Piel de abajo, con el estoma en medio.
    for (var x = 0.0; x < 100; x += 6) {
      if ((x + 3 - 50).abs() < 6) continue;
      final r = Rect.fromLTRB(x * s, 49 * s, (x + 6) * s, 52 * s);
      canvas.drawRect(
        r,
        _relleno(dia ? const Color(0xFFEFF7E2) : const Color(0xFFA9B8A0)),
      );
      canvas.drawRect(r, pared);
    }
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50 + lado * 2.6, 50.5),
          width: 4 * s,
          height: 3.6 * s,
        ),
        _relleno(dia ? const Color(0xFF7CB342) : const Color(0xFF4F7A3A)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50 + lado * 2.6, 50.5),
          width: 4 * s,
          height: 3.6 * s,
        ),
        _trazo(const Color(0xFF2E5A1C), .4 * s),
      );
    }
    canvas.restore();
    canvas.drawRRect(marco, _trazo(const Color(0x33000000), .5 * s));

    // Los gases: un rastro de puntos por su camino y la molécula.
    void gas(String id, double f) {
      final pts = [for (final q in _camino(id)) q * s];
      final entra = id.endsWith('entra');
      final rastro = _trazo(
        (dia ? const Color(0xFF334155) : Colors.white).withValues(alpha: .55),
        .45 * s,
      );
      const n = 18;
      for (var k = 0; k < n; k++) {
        final g = k / (n - 1);
        if (g > f) break;
        final at = entra ? g : 1 - g;
        canvas.drawCircle(_en(pts, at), .35 * s, _relleno(rastro.color));
      }
      // Una flecha en el rastro dice hacia dónde va.
      if (f > .3) {
        final a = _en(pts, entra ? .18 : .3);
        final b = _en(pts, entra ? .3 : .18);
        final d = (b - a) / (b - a).distance;
        final n = Offset(-d.dy, d.dx);
        canvas.drawPath(
          Path()
            ..moveTo(
              (b - d * 2 * s + n * 1.6 * s).dx,
              (b - d * 2 * s + n * 1.6 * s).dy,
            )
            ..lineTo(b.dx, b.dy)
            ..lineTo(
              (b - d * 2 * s - n * 1.6 * s).dx,
              (b - d * 2 * s - n * 1.6 * s).dy,
            ),
          _trazo(rastro.color, .6 * s),
        );
      }
      final donde = _en(pts, entra ? f : 1 - f);
      moleculaGas(canvas, donde, 3.4 * s, co2: id.startsWith('co2'));
    }

    for (final g in gases) {
      gas(g, 1);
    }
    final n = nuevo;
    if (n != null && !gases.contains(n)) gas(n, _ease(t));
  }

  @override
  bool shouldRepaint(PintorHojaGases old) =>
      old.momento != momento ||
      old.gases.length != gases.length ||
      old.nuevo != nuevo ||
      old.t != t;
}
