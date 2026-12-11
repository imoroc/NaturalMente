part of '../ecosistema.dart';

/// Flechas del alimento a quien lo come, con un pulso de energía que viaja,
/// y la flecha elástica que sigue al dedo mientras se arrastra.
class _PintorFlechas extends CustomPainter {
  const _PintorFlechas({
    required this.flechas,
    required this.radio,
    required this.fase,
    required this.color,
    this.provisional,
  });

  final List<(Offset, Offset)> flechas;
  final (Offset, Offset)? provisional;
  final double radio;

  /// Posición del pulso entre 0 y 1; null cuando no se anima.
  final double? fase;
  final Color color;

  void _flecha(
    Canvas canvas,
    Offset de,
    Offset a,
    Paint linea, {
    double fin = 4,
  }) {
    final dir = a - de;
    final largo = dir.distance;
    if (largo < radio * 1.2) return;
    final u = dir / largo;
    final ini = de + u * radio;
    final punta = a - u * fin;
    canvas.drawLine(ini, punta, linea);
    final normal = Offset(-u.dy, u.dx);
    canvas.drawPath(
      Path()
        ..moveTo(punta.dx + u.dx * 6, punta.dy + u.dy * 6)
        ..lineTo(
          punta.dx - u.dx * 12 + normal.dx * 9,
          punta.dy - u.dy * 12 + normal.dy * 9,
        )
        ..lineTo(
          punta.dx - u.dx * 12 - normal.dx * 9,
          punta.dy - u.dy * 12 - normal.dy * 9,
        )
        ..close(),
      Paint()..color = linea.color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = color
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    for (final (de, a) in flechas) {
      _flecha(canvas, de, a, linea, fin: radio + 4);
      final f = fase;
      if (f != null) {
        final u = (a - de) / (a - de).distance;
        final punto = Offset.lerp(de + u * radio, a - u * (radio + 4), f)!;
        canvas.drawCircle(punto, 8, Paint()..color = const Color(0x66FACC15));
        canvas.drawCircle(punto, 4.5, Paint()..color = const Color(0xFFFACC15));
      }
    }
    final p = provisional;
    if (p != null) {
      _flecha(
        canvas,
        p.$1,
        p.$2,
        Paint()
          ..color = color.withValues(alpha: .55)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
        fin: 0,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorFlechas old) =>
      old.fase != fase ||
      old.flechas.length != flechas.length ||
      old.provisional != provisional;
}

/// Gráfica de las especies durante las ocho estaciones simuladas, respecto
/// a cómo estaba el claro antes del suceso.
class _PintorGrafica extends CustomPainter {
  const _PintorGrafica({
    required this.valores,
    required this.maximo,
    required this.avance,
    required this.sequia,
    required this.colores,
    required this.ejes,
  });

  /// Para cada especie, cuánto hay en cada estación respecto a antes.
  final Map<String, List<double>> valores;

  /// El valor más alto que cabe en la gráfica (2 = el doble que antes).
  final double maximo;
  final double avance;

  /// Cuántas estaciones dura la sequía (0 si no hay).
  final int sequia;
  final Map<String, Color> colores;
  final Color ejes;

  /// Dónde cae un valor: [x] de 0 a 1 a lo ancho y [v] respecto a antes.
  static Offset punto(Size size, double x, double v, double maximo) => Offset(
    size.width * x,
    (size.height - 8) - (v / maximo).clamp(0.0, 1.0) * (size.height - 26),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final n = valores.values.first.length - 1;
    if (sequia > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w * sequia / n, h - 1),
        Paint()..color = const Color(0x33FB923C),
      );
    }
    final eje = Paint()
      ..color = ejes
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, h - 1), Offset(w, h - 1), eje);
    // Separación entre el año 1 y el año 2, y marcas de estación.
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), eje);
    for (var i = 0; i <= n; i++) {
      canvas.drawLine(Offset(w * i / n, h - 6), Offset(w * i / n, h), eje);
    }
    // La línea discontinua es el claro antes del suceso.
    final antes = punto(size, 0, 1, maximo).dy;
    final discontinua = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 2;
    for (var x = 0.0; x < w; x += 12) {
      canvas.drawLine(Offset(x, antes), Offset(x + 6, antes), discontinua);
    }
    final hasta = avance * n;
    for (final MapEntry(key: ser, value: serie) in valores.entries) {
      final camino = Path();
      final inicio = punto(size, 0, serie[0], maximo);
      camino.moveTo(inicio.dx, inicio.dy);
      for (var i = 1; i <= n; i++) {
        if (i <= hasta) {
          final p = punto(size, i / n, serie[i], maximo);
          camino.lineTo(p.dx, p.dy);
        } else {
          if (hasta > i - 1) {
            final f = hasta - (i - 1);
            final v = serie[i - 1] + (serie[i] - serie[i - 1]) * f;
            final p = punto(size, hasta / n, v, maximo);
            camino.lineTo(p.dx, p.dy);
          }
          break;
        }
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = colores[ser]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorGrafica old) =>
      old.avance != avance || old.maximo != maximo;
}

/// Un árbol de copa redonda, con el tronco y la copa del color de la
/// estación.
void _arbolClaro(
  Canvas canvas,
  Offset pie,
  double alto,
  Color copa, {
  bool desnudo = false,
}) {
  final tronco = Paint()..color = const Color(0xFF7A5230);
  canvas.drawRect(
    Rect.fromCenter(
      center: pie - Offset(0, alto * .25),
      width: alto * .12,
      height: alto * .5,
    ),
    tronco,
  );
  if (desnudo) {
    final rama = Paint()
      ..color = const Color(0xFF7A5230)
      ..strokeWidth = alto * .05
      ..strokeCap = StrokeCap.round;
    for (final (dx, dy) in [(-.25, -.85), (.22, -.9), (0.0, -1.0)]) {
      canvas.drawLine(
        pie - Offset(0, alto * .45),
        pie + Offset(dx * alto, dy * alto),
        rama,
      );
    }
    return;
  }
  final centro = pie - Offset(0, alto * .68);
  for (final (dx, dy, r) in [
    (-.18, .08, .26),
    (.18, .06, .26),
    (0.0, -.12, .3),
  ]) {
    canvas.drawCircle(
      centro + Offset(dx * alto, dy * alto),
      r * alto,
      Paint()..color = copa,
    );
  }
  canvas.drawCircle(
    centro + Offset(-alto * .08, -alto * .18),
    alto * .1,
    Paint()..color = Color.lerp(copa, Colors.white, .18)!,
  );
}

/// Una nube blanca hecha de tres bolas.
void _nubeClaro(Canvas canvas, Offset c, double r, {Color? color}) {
  final p = Paint()..color = color ?? const Color(0xF2FFFFFF);
  canvas.drawCircle(c, r * 1.3, p);
  canvas.drawCircle(c + Offset(-r * 1.4, r * .4), r, p);
  canvas.drawCircle(c + Offset(r * 1.4, r * .4), r, p);
  canvas.drawRect(
    Rect.fromLTRB(
      c.dx - r * 1.4,
      c.dy + r * .4,
      c.dx + r * 1.4,
      c.dy + r * 1.4,
    ),
    p,
  );
}

/// Una mata de hierba de [briznas] hojas.
void _mataClaro(Canvas canvas, Offset pie, double alto, Color color) {
  final p = Paint()
    ..color = color
    ..strokeWidth = math.max(1.6, alto * .09)
    ..strokeCap = StrokeCap.round;
  for (var k = -2; k <= 2; k++) {
    canvas.drawLine(
      pie + Offset(k * alto * .07, 0),
      pie + Offset(k * alto * .24, -alto * (1 - k.abs() * .14)),
      p,
    );
  }
}

/// La boca de una madriguera excavada en la tierra: un montón de tierra con
/// un agujero oscuro. [suelo] es la línea donde se apoya.
void _madrigueraClaro(Canvas canvas, Offset suelo, double ancho, Paint tinta) {
  final monton = Path()
    ..moveTo(suelo.dx - ancho * .75, suelo.dy)
    ..quadraticBezierTo(
      suelo.dx,
      suelo.dy - ancho * .75,
      suelo.dx + ancho * .75,
      suelo.dy,
    )
    ..close();
  canvas.drawPath(monton, Paint()..color = const Color(0xFFA47148));
  canvas.drawPath(monton, tinta);
  final agujero = Path()
    ..addArc(
      Rect.fromCenter(center: suelo, width: ancho * .62, height: ancho * .7),
      math.pi,
      math.pi,
    )
    ..close();
  canvas.drawPath(agujero, Paint()..color = const Color(0xFF2B1B10));
}

/// Medio: el claro con un sitio para cada ser vivo. Cada hábitat se coloca
/// junto a su ser: la ladera con la madriguera del zorro, la encina donde se
/// posa el búho, la madriguera del conejo, el agujero del ratón entre las
/// raíces, la hojarasca y, bajo tierra, los hilos del hongo que descompone.
class _PintorEscenaRed extends CustomPainter {
  const _PintorEscenaRed({required this.nodos, required this.radio});

  final Map<String, Offset> nodos;
  final double radio;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .4;
    final suelo = h * .8;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void relleno(Path p, Color c, {bool borde = true}) {
      canvas.drawPath(p, Paint()..color = c);
      if (borde) canvas.drawPath(p, tinta);
    }

    // Cielo, sol y nubes.
    final cielo = Rect.fromLTWH(0, 0, w, horizonte + 20);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7CC8F5), Color(0xFFDDF2FF)],
        ).createShader(cielo),
    );
    final sol = Offset(w * .42, h * .075);
    final rayo = Paint()
      ..color = const Color(0xFFFBBF24)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final u = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(sol + u * w * .07, sol + u * w * .095, rayo);
    }
    canvas.drawCircle(sol, w * .055, Paint()..color = const Color(0xFFFACC15));
    canvas.drawCircle(sol, w * .055, tinta);
    _nubeClaro(canvas, Offset(w * .22, h * .05), w * .035);

    // Lomas lejanas con un bosque al fondo.
    canvas.drawPath(
      Path()
        ..moveTo(0, horizonte)
        ..quadraticBezierTo(w * .25, horizonte - h * .06, w * .5, horizonte)
        ..quadraticBezierTo(
          w * .75,
          horizonte - h * .07,
          w,
          horizonte - h * .01,
        )
        ..lineTo(w, horizonte + 20)
        ..lineTo(0, horizonte + 20)
        ..close(),
      Paint()..color = const Color(0xFF9CC98A),
    );
    for (var i = 0; i < 6; i++) {
      _arbolClaro(
        canvas,
        Offset(w * (.36 + i * .05), horizonte + h * .005),
        h * .06,
        const Color(0xFF6FA35E),
      );
    }

    // La pradera.
    final prado = Rect.fromLTWH(0, horizonte, w, suelo - horizonte);
    canvas.drawRect(
      prado,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB4DD8C), Color(0xFF86BF5E)],
        ).createShader(prado),
    );

    // La ladera del zorro, apoyada en la pradera, con su madriguera
    // excavada en ella.
    final zorro = nodos['zorro'];
    if (zorro != null) {
      final cima = zorro.dy + radio * .85;
      final fin = zorro.dx + radio * 4.4;
      final pie = horizonte + h * .1;
      double alto(double x) {
        if (x <= zorro.dx) return cima;
        final t = ((x - zorro.dx) / (fin - zorro.dx)).clamp(0.0, 1.0);
        return cima + (pie - cima) * (t * t * (3 - 2 * t));
      }

      final contorno = Path()..moveTo(0, alto(0));
      for (var x = 4.0; x <= fin; x += 4) {
        contorno.lineTo(x, alto(x));
      }
      final ladera = Path.from(contorno)
        ..lineTo(fin, pie + 2)
        ..lineTo(0, pie + 2)
        ..close();
      relleno(ladera, const Color(0xFF8DB86A), borde: false);
      canvas.drawPath(contorno, tinta);
      // Algunas piedras y matas en la ladera.
      for (final (dx, r) in [(-.6, .2), (3.4, .16)]) {
        final x = zorro.dx + dx * radio;
        canvas.drawCircle(
          Offset(x, alto(x) + radio * .35),
          radio * r,
          Paint()..color = const Color(0xFFA8A29E),
        );
      }
      final xBoca = zorro.dx + radio * 2.5;
      _madrigueraClaro(
        canvas,
        Offset(xBoca, alto(xBoca) + radio * .75),
        radio * 1.3,
        tinta,
      );
    }

    // La encina: el búho en una rama y las bellotas en la copa.
    final buho = nodos['buho'];
    final encina = nodos['encina'];
    final raton = nodos['raton'];
    if (buho != null && encina != null) {
      final copa = Offset(
        (buho.dx + encina.dx) / 2 + radio * .3,
        (buho.dy + encina.dy) / 2 + radio * .5,
      );
      final r = math.max((encina - buho).distance / 2 + radio * .7, w * .18);
      final xTronco = copa.dx + radio * .4;
      final base = raton != null ? raton.dy + radio * .55 : horizonte + h * .2;
      relleno(
        Path()
          ..moveTo(xTronco - radio * .32, copa.dy + r * .3)
          ..lineTo(xTronco - radio * .45, base)
          ..quadraticBezierTo(
            xTronco - radio * .9,
            base + radio * .25,
            xTronco - radio * 1.1,
            base + radio * .3,
          )
          ..lineTo(xTronco + radio * 1.1, base + radio * .3)
          ..quadraticBezierTo(
            xTronco + radio * .9,
            base + radio * .25,
            xTronco + radio * .45,
            base,
          )
          ..lineTo(xTronco + radio * .32, copa.dy + r * .3)
          ..close(),
        const Color(0xFF7A5230),
      );
      var hojas = Path();
      for (final (dx, dy, k) in [
        (0.0, 0.0, .62),
        (-.55, .15, .5),
        (.55, .1, .52),
        (-.3, -.42, .5),
        (.35, -.4, .5),
        (.05, .42, .45),
      ]) {
        hojas = Path.combine(
          PathOperation.union,
          hojas,
          Path()..addOval(
            Rect.fromCircle(
              center: copa + Offset(dx * r, dy * r),
              radius: r * k,
            ),
          ),
        );
      }
      relleno(hojas, const Color(0xFF3F8A3A));
      for (var i = 0; i < 14; i++) {
        final a = i * 2.4;
        final p =
            copa + Offset(math.cos(a), math.sin(a)) * r * (.25 + (i % 4) * .17);
        canvas.drawCircle(p, r * .1, Paint()..color = const Color(0xFF56A84A));
      }
      // La rama donde se posa el búho.
      canvas.drawLine(
        Offset(xTronco, copa.dy + r * .1),
        Offset(buho.dx - radio * .6, buho.dy + radio * .65),
        Paint()
          ..color = const Color(0xFF7A5230)
          ..strokeWidth = radio * .2
          ..strokeCap = StrokeCap.round,
      );
      // El agujero del ratón entre las raíces.
      if (raton != null) {
        relleno(
          Path()
            ..addArc(
              Rect.fromCenter(
                center: Offset(xTronco - radio * .75, base + radio * .3),
                width: radio * .6,
                height: radio * .55,
              ),
              math.pi,
              math.pi,
            )
            ..close(),
          const Color(0xFF2B1B10),
        );
      }
    }

    // La madriguera del conejo, en la pradera.
    final conejo = nodos['conejo'];
    if (conejo != null) {
      _madrigueraClaro(
        canvas,
        conejo + Offset(radio * 1.45, radio * .75),
        radio * 1.1,
        tinta,
      );
    }

    // Matas de hierba alta junto a la hierba y por toda la pradera.
    final hierba = nodos['hierba'];
    if (hierba != null) {
      for (final (dx, dy) in [
        (-1.1, .7),
        (1.2, .8),
        (.2, 1.05),
        (-.4, 1.2),
        (1.6, 1.3),
      ]) {
        _mataClaro(
          canvas,
          hierba + Offset(dx * radio, dy * radio),
          radio * .7,
          const Color(0xFF3F8F2F),
        );
      }
    }
    for (var i = 0; i < 12; i++) {
      final p = Offset(
        w * ((i * .37 + .05) % 1),
        horizonte + (suelo - horizonte) * (.2 + (i * .29) % .75),
      );
      _mataClaro(canvas, p, radio * .3, const Color(0xFF3F8F2F));
      if (i.isEven) {
        canvas.drawCircle(
          p + Offset(radio * .3, -radio * .15),
          2.6,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          p + Offset(radio * .3, -radio * .15),
          1.1,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }

    // El suelo por dentro: tierra, piedras y una lombriz.
    final tierra = Rect.fromLTWH(0, suelo, w, h - suelo);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8B5E3C), Color(0xFF5D3A22)],
        ).createShader(tierra),
    );
    canvas.drawLine(
      Offset(0, suelo),
      Offset(w, suelo),
      Paint()
        ..color = const Color(0xFF4E7D2F)
        ..strokeWidth = 4,
    );
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
        Offset(
          w * ((i * .41 + .03) % 1),
          suelo + (h - suelo) * (.2 + (i * .37) % .7),
        ),
        i % 4 == 0 ? 4 : 1.8,
        Paint()
          ..color = i % 4 == 0
              ? const Color(0x66FFFFFF)
              : const Color(0x55000000),
      );
    }
    final lombriz = Path()
      ..moveTo(w * .5, suelo + (h - suelo) * .55)
      ..cubicTo(
        w * .53,
        suelo + (h - suelo) * .35,
        w * .56,
        suelo + (h - suelo) * .8,
        w * .6,
        suelo + (h - suelo) * .6,
      );
    canvas.drawPath(
      lombriz,
      Paint()
        ..color = const Color(0xFFF9A8D4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // La hojarasca: hojas caídas sobre el suelo.
    final hojas = nodos['hojas'];
    if (hojas != null) {
      for (var i = 0; i < 12; i++) {
        final p = Offset(
          hojas.dx + (i - 5.5) * radio * .32,
          suelo - 2 + (i % 3) * 3.0,
        );
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(i * .9);
        relleno(
          Path()..addOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: radio * .4,
              height: radio * .2,
            ),
          ),
          [
            const Color(0xFFD97706),
            const Color(0xFFB45309),
            const Color(0xFFCA8A04),
          ][i % 3],
        );
        canvas.restore();
      }
    }

    // Bajo las setas, los hilos blancos del hongo (el micelio) se extienden
    // por la tierra y llegan hasta las hojas caídas: así las descompone.
    final setas = nodos['setas'];
    if (setas != null) {
      final hilo = Paint()
        ..color = const Color(0xCCFFF7ED)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final raiz = Offset(setas.dx, suelo + (h - suelo) * .2);
      final destinos = [
        if (hojas != null) Offset(hojas.dx + radio * .6, suelo + 6),
        Offset(setas.dx + radio * 2.2, suelo + (h - suelo) * .3),
        Offset(setas.dx + radio * 1.4, suelo + (h - suelo) * .62),
        Offset(setas.dx - radio * 1.8, suelo + (h - suelo) * .55),
      ];
      for (final (k, fin) in destinos.indexed) {
        final medio =
            Offset.lerp(raiz, fin, .5)! + Offset(0, k.isEven ? 8 : -6);
        canvas.drawPath(
          Path()
            ..moveTo(raiz.dx, raiz.dy)
            ..quadraticBezierTo(medio.dx, medio.dy, fin.dx, fin.dy),
          hilo,
        );
        // Ramitas cortas que salen del hilo.
        for (final t in [.35, .7]) {
          final p = Offset.lerp(raiz, fin, t)!;
          canvas.drawLine(p, p + Offset(5, k.isEven ? 6 : -6), hilo);
        }
      }
      // Un tocón en la superficie, junto a las setas.
      final toco = Offset(setas.dx + radio * 1.6, suelo);
      relleno(
        Path()
          ..moveTo(toco.dx - radio * .5, suelo)
          ..lineTo(toco.dx - radio * .4, suelo - radio * .7)
          ..lineTo(toco.dx + radio * .4, suelo - radio * .7)
          ..lineTo(toco.dx + radio * .5, suelo)
          ..close(),
        const Color(0xFF8D6E63),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(toco.dx, suelo - radio * .7),
          width: radio * .8,
          height: radio * .26,
        ),
        Paint()..color = const Color(0xFFD7B98E),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(toco.dx, suelo - radio * .7),
          width: radio * .8,
          height: radio * .26,
        ),
        tinta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorEscenaRed old) =>
      old.radio != radio || old.nodos.length != nodos.length;
}

/// Difícil: el claro tal como está en cada momento. La hierba crece o se
/// seca, las estaciones cambian el color y los animales los pone la
/// pantalla encima.
class _PintorEscenaEquilibrio extends CustomPainter {
  const _PintorEscenaEquilibrio({
    required this.hierba,
    required this.sequia,
    required this.lluvia,
    required this.rio,
    required this.estacion,
    this.soloCambios = false,
  });

  /// Cuánta hierba hay, de 0 a 1.
  final double hierba;
  final bool sequia;

  /// Vuelve a llover tras la sequía.
  final bool lluvia;

  /// Un río a la derecha, por donde llega el visón.
  final bool rio;

  /// 0 primavera, 1 verano, 2 otoño, 3 invierno; null antes de simular.
  final int? estacion;
  final bool soloCambios;

  @override
  void paint(Canvas canvas, Size size) {
    if (!soloCambios) _pintarFondo(canvas, size);
    _pintarCambios(canvas, size);
  }

  void _pintarFondo(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .34;
    final invierno = estacion == 3;
    final otono = estacion == 2;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // El cielo: anaranjado con la sequía, gris en invierno o con lluvia.
    final cielo = Rect.fromLTWH(0, 0, w, horizonte + 10);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sequia
              ? const [Color(0xFFFFB45C), Color(0xFFFFEBC2)]
              : invierno || lluvia
              ? const [Color(0xFFA9BACB), Color(0xFFE2E8F0)]
              : const [Color(0xFF7CC8F5), Color(0xFFDDF2FF)],
        ).createShader(cielo),
    );
    final sol = Offset(w * .5, h * .11);
    if (sequia) {
      final rayo = Paint()
        ..color = const Color(0xFFF97316)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final u = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(sol + u * h * .1, sol + u * h * .14, rayo);
      }
      canvas.drawCircle(sol, h * .08, Paint()..color = const Color(0xFFF97316));
    } else if (!lluvia) {
      canvas.drawCircle(
        sol,
        h * .055,
        Paint()..color = const Color(0xFFFACC15),
      );
    }
    if (!sequia) {
      final gris = invierno || lluvia ? const Color(0xFFE5E7EB) : null;
      _nubeClaro(canvas, Offset(w * .24, h * .1), h * .035, color: gris);
      _nubeClaro(canvas, Offset(w * .74, h * .08), h * .03, color: gris);
    }
    // Montes lejanos y un bosque del color de la estación.
    canvas.drawPath(
      Path()
        ..moveTo(0, horizonte)
        ..lineTo(w * .2, horizonte - h * .12)
        ..lineTo(w * .38, horizonte - h * .03)
        ..lineTo(w * .55, horizonte - h * .14)
        ..lineTo(w * .78, horizonte - h * .02)
        ..lineTo(w, horizonte - h * .09)
        ..lineTo(w, horizonte)
        ..close(),
      Paint()
        ..color = sequia ? const Color(0xFFC9A77C) : const Color(0xFF94A3B8),
    );
    if (invierno) {
      for (final (x, y) in [(.2, .12), (.55, .14)]) {
        canvas.drawPath(
          Path()
            ..moveTo(w * x, horizonte - h * y)
            ..lineTo(w * (x - .04), horizonte - h * (y - .04))
            ..lineTo(w * (x + .04), horizonte - h * (y - .04))
            ..close(),
          Paint()..color = Colors.white,
        );
      }
    }
    final copa = sequia
        ? const Color(0xFFA3A35A)
        : otono
        ? const Color(0xFFD97706)
        : const Color(0xFF4D8F3F);
    for (var i = 0; i < 9; i++) {
      _arbolClaro(
        canvas,
        Offset(w * (.3 + i * .065), horizonte + h * .02),
        h * (.13 + (i % 3) * .02),
        i.isEven ? copa : Color.lerp(copa, Colors.black, .12)!,
        desnudo: invierno && i.isOdd,
      );
    }

    // La pradera.
    final colorPrado = sequia
        ? const Color(0xFFD9C27E)
        : switch (estacion) {
            1 => const Color(0xFFB9D873),
            2 => const Color(0xFFC5C97A),
            3 => const Color(0xFFD5DFCF),
            _ => const Color(0xFFA8D883),
          };
    final prado = Rect.fromLTWH(0, horizonte + h * .02, w, h);
    canvas.drawRect(
      prado,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorPrado, Color.lerp(colorPrado, Colors.black, .12)!],
        ).createShader(prado),
    );

    // La ladera de los zorros, con su madriguera excavada.
    final pieLadera = horizonte + h * .2;
    final ladera = Path()
      ..moveTo(0, horizonte - h * .02)
      ..quadraticBezierTo(w * .16, horizonte - h * .06, w * .3, pieLadera)
      ..lineTo(0, pieLadera)
      ..close();
    canvas.drawPath(
      ladera,
      Paint()
        ..color = sequia ? const Color(0xFFBFA76A) : const Color(0xFF7FAE5B),
    );
    canvas.drawPath(ladera, tinta);
    _madrigueraClaro(
      canvas,
      Offset(w * .13, horizonte + h * .1),
      h * .14,
      tinta,
    );
    for (final (x, y, r) in [(.05, .07, .025), (.22, .13, .02)]) {
      canvas.drawCircle(
        Offset(w * x, horizonte + h * y),
        h * r,
        Paint()..color = const Color(0xFFA8A29E),
      );
    }
    // Las madrigueras de los conejos, en el centro de la pradera.
    for (final (x, y) in [(.44, .62), (.62, .82)]) {
      _madrigueraClaro(canvas, Offset(w * x, h * y), h * .09, tinta);
    }

    if (sequia) {
      // Grietas en la tierra seca.
      final grieta = Paint()
        ..color = const Color(0x998A6A3A)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 8; i++) {
        final x = w * (.08 + i * .11);
        final y = h * (.6 + (i % 3) * .12);
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + w * .03, y + h * .03)
            ..lineTo(x + w * .02, y + h * .06)
            ..moveTo(x + w * .03, y + h * .03)
            ..lineTo(x + w * .06, y + h * .035),
          grieta,
        );
      }
    }
  }

  void _pintarCambios(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .34;
    final invierno = estacion == 3;
    final otono = estacion == 2;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    if (lluvia) {
      final gota = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 18; i++) {
        final x = w * (.08 + (i * .37) % .9);
        final y = h * (.18 + (i * .23) % .7);
        canvas.drawLine(Offset(x, y), Offset(x - 3, y + 9), gota);
      }
    }

    if (rio) {
      final agua = Path()
        ..moveTo(w * .84, horizonte + h * .02)
        ..quadraticBezierTo(w * .78, h * .65, w * .88, h)
        ..lineTo(w, h)
        ..lineTo(w, horizonte + h * .02)
        ..close();
      canvas.drawPath(agua, Paint()..color = const Color(0xFF60A5FA));
      canvas.drawPath(agua, tinta);
      final brillo = Paint()
        ..color = const Color(0xAAFFFFFF)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final y = h * (.5 + i * .12);
        canvas.drawLine(Offset(w * .89, y), Offset(w * .95, y), brillo);
      }
    }

    // Las matas de hierba: más o menos, y más verdes o más secas.
    const huecos = 24;
    final matas = (hierba * huecos).round().clamp(0, huecos);
    final verde = Color.lerp(
      const Color(0xFFB08A4A),
      const Color(0xFF2F8F3A),
      sequia ? .2 : (invierno ? .55 : (otono ? .75 : 1)),
    )!;
    for (var i = 0; i < matas; i++) {
      final c = Offset(
        w * (.06 + ((i * .53) % 1) * .76),
        h * (.52 + ((i * .37) % 1) * .44),
      );
      _mataClaro(canvas, c, h * (.06 + (i % 3) * .015), verde);
      if (estacion == 0 && i % 3 == 0) {
        // En primavera, la hierba florece.
        canvas.drawCircle(
          c + Offset(0, -h * .06),
          2.8,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          c + Offset(0, -h * .06),
          1.2,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }
    if (invierno && !sequia) {
      for (var i = 0; i < 6; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * (.12 + i * .14), h * (.6 + (i % 2) * .22)),
            width: w * .09,
            height: h * .03,
          ),
          Paint()..color = const Color(0xDDFFFFFF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorEscenaEquilibrio old) =>
      old.hierba != hierba ||
      old.sequia != sequia ||
      old.lluvia != lluvia ||
      old.rio != rio ||
      old.estacion != estacion ||
      old.soloCambios != soloCambios;
}
