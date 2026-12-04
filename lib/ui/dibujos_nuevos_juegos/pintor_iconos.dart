part of '../dibujos_nuevos_juegos.dart';

class _PintorNuevoJuego extends CustomPainter {
  const _PintorNuevoJuego([this.id = '']);

  final String id;

  Paint _fill(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  Paint _stroke(Color c, [double w = 2.1]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  Paint _grad(
    Rect rect,
    Color arriba,
    Color abajo, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) =>
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: [arriba, abajo],
        ).createShader(rect)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

  Paint _fillGrad(
    Rect rect,
    List<Color> colors, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) =>
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: colors,
        ).createShader(rect)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

  void _sombraSuelo(Canvas c, [double cx = 50, double cy = 87, double rx = 31, double ry = 6.5]) {
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);
    c.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF0F172A).withValues(alpha: 0.22),
            const Color(0xFF0F172A).withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
  }

  void _ojo(Canvas c, double x, double y, [double r = 3.2]) {
    c.drawCircle(Offset(x, y), r * 1.32, _fill(Colors.white));
    c.drawCircle(Offset(x, y), r * 1.32, _stroke(const Color(0xFF1E293B), 1.0));
    c.drawCircle(Offset(x + r * 0.14, y), r * 0.86, _fill(const Color(0xFF0F172A)));
    c.drawCircle(Offset(x - r * 0.26, y - r * 0.3), r * 0.36, _fill(Colors.white));
  }

  void _moflete(Canvas c, double x, double y, [double rx = 4.2, double ry = 2.6]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      _fill(const Color(0xFFFB7185).withValues(alpha: 0.34)),
    );
  }

  void _delegarAnimalDetallado(Canvas c, String idAnimal) {
    PintorAnimalDetallado(id: idAnimal, sinFondo: true).paint(c, const Size(100, 100));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100.0, size.height / 100.0);
    _dibujarIcono(canvas, id);
    canvas.restore();
  }

  /// Un termómetro de pie: el tubo va de [arriba] a [abajo] y [nivel]
  /// (de 0 a 1) dice hasta dónde sube el líquido.
  void _termometro(
    Canvas c,
    double x,
    double arriba,
    double abajo,
    double nivel,
    Color liquido, [
    double ancho = 12,
  ]) {
    final tubo = RRect.fromRectAndRadius(
      Rect.fromLTRB(x - ancho / 2, arriba, x + ancho / 2, abajo),
      Radius.circular(ancho / 2),
    );
    final bulbo = Offset(x, abajo + ancho * .2);
    c.drawRRect(tubo, _fill(Colors.white));
    c.drawCircle(bulbo, ancho * .85, _fill(liquido));
    final alto = (abajo - arriba - ancho * .4) * nivel.clamp(0.0, 1.0);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(x - ancho * .22, abajo - alto, x + ancho * .22, abajo + 2),
        Radius.circular(ancho * .22),
      ),
      _fill(liquido),
    );
    c.drawRRect(tubo, _stroke(const Color(0xFF334155), 2.0));
    c.drawCircle(bulbo, ancho * .85, _stroke(const Color(0xFF334155), 2.0));
    for (var i = 1; i <= 4; i++) {
      final y = arriba + (abajo - arriba) * i / 5;
      c.drawLine(
        Offset(x + ancho / 2, y),
        Offset(x + ancho / 2 + 4, y),
        _stroke(const Color(0xFF334155), 1.4),
      );
    }
  }

  void _solito(Canvas c, Offset centro, double r) {
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(
        centro + Offset(math.cos(a), math.sin(a)) * (r + 2),
        centro + Offset(math.cos(a), math.sin(a)) * (r + 6),
        _stroke(const Color(0xFFF59E0B), 2.0),
      );
    }
    c.drawCircle(centro, r, _fill(const Color(0xFFFACC15)));
  }

  void _lunita(Canvas c, Offset centro, double r) {
    final luna = Path()
      ..addOval(Rect.fromCircle(center: centro, radius: r))
      ..addOval(
        Rect.fromCircle(center: centro + Offset(r * .55, -r * .35), radius: r),
      )
      ..fillType = PathFillType.evenOdd;
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: r)));
    c.drawPath(luna, _fill(const Color(0xFF6366F1)));
    c.restore();
  }

  void _flecha(Canvas c, Offset desde, Offset hasta, Color color) {
    c.drawLine(desde, hasta, _stroke(color, 3.0));
    final d = (hasta - desde) / (hasta - desde).distance;
    final n = Offset(-d.dy, d.dx);
    c.drawPath(
      Path()
        ..moveTo(hasta.dx + d.dx * 3, hasta.dy + d.dy * 3)
        ..lineTo(hasta.dx - d.dx * 6 + n.dx * 5, hasta.dy - d.dy * 6 + n.dy * 5)
        ..lineTo(hasta.dx - d.dx * 6 - n.dx * 5, hasta.dy - d.dy * 6 - n.dy * 5)
        ..close(),
      _fill(color),
    );
  }

  void _dibujarIcono(Canvas c, String id) {
    switch (id) {
      // ==================== TEMPERATURA DEL CUERPO ====================
      case 'temp-sangre':
        // Los dos a la vez: el cuerpo caliente siempre y el que cambia.
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFF1F2), const Color(0xFFBFDBFE),
              begin: Alignment.centerLeft, end: Alignment.centerRight),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF475569), 2.2));
        _solito(c, const Offset(50, 20), 6);
        _termometro(c, 32, 26, 70, .78, const Color(0xFFDC2626), 11);
        _termometro(c, 66, 26, 70, .35, const Color(0xFF2563EB), 11);
        _flecha(c, const Offset(80, 56), const Offset(80, 40), const Color(0xFFEA580C));
        break;

      // ==================== CROMOS Y DIETAS ====================
      case 'herbivoro':
      case 'diente-herbivoro':
      case 'dieta-herbivoro':
        // Emblema detallado: hoja de roble lobulada + muela ancha de corona estriada con raíces
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFECFDF5), const Color(0xFFBBF7D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF16A34A), 2.2));
        final hojaRoble = Path()
          ..moveTo(16, 72)
          ..quadraticBezierTo(16, 46, 30, 38)
          ..quadraticBezierTo(26, 24, 42, 22)
          ..quadraticBezierTo(52, 14, 62, 24)
          ..quadraticBezierTo(72, 30, 60, 44)
          ..quadraticBezierTo(48, 66, 16, 72)
          ..close();
        c.drawPath(
          hojaRoble,
          _grad(const Rect.fromLTWH(16, 16, 56, 56), const Color(0xFF4ADE80), const Color(0xFF15803D)),
        );
        c.drawPath(hojaRoble, _stroke(const Color(0xFF14532D), 2.0));
        c.drawLine(const Offset(18, 70), const Offset(54, 26), _stroke(const Color(0xFFBBF7D0), 1.8));
        // Muela molar herbívora con raíces y crestas de esmalte
        final raizMuela = Path()
          ..moveTo(46, 58)
          ..lineTo(43, 81)
          ..quadraticBezierTo(48, 84, 52, 66)
          ..lineTo(60, 66)
          ..quadraticBezierTo(64, 84, 69, 81)
          ..lineTo(66, 58)
          ..close();
        c.drawPath(raizMuela, _fill(const Color(0xFFFDE68A)));
        c.drawPath(raizMuela, _stroke(const Color(0xFF475569), 2.0));
        final coronaMuela = RRect.fromRectAndRadius(
          const Rect.fromLTWH(38, 36, 38, 25),
          const Radius.circular(8),
        );
        c.drawRRect(
          coronaMuela,
          _grad(const Rect.fromLTWH(38, 36, 38, 25), Colors.white, const Color(0xFFFEF3C7)),
        );
        c.drawRRect(coronaMuela, _stroke(const Color(0xFF334155), 2.2));
        for (final y in [43.0, 50.0]) {
          c.drawLine(Offset(44, y), Offset(70, y), _stroke(const Color(0xFF94A3B8), 2.0));
        }
        break;

      case 'boca-herbivoro':
        // Cráneo/mandíbula lateral de herbívoro: incisivos delanteros, diastema ancho y fila de muelas planas
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _grad(const Rect.fromLTWH(8, 12, 84, 76), const Color(0xFF0F172A), const Color(0xFF1E293B)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _stroke(const Color(0xFF38BDF8), 2.0),
        );
        // Hueso mandibular inferior con rama ascendente
        final mandHerb = Path()
          ..moveTo(14, 62)
          ..lineTo(68, 62)
          ..quadraticBezierTo(82, 62, 84, 30)
          ..lineTo(74, 28)
          ..quadraticBezierTo(70, 50, 58, 52)
          ..lineTo(14, 54)
          ..close();
        c.drawPath(mandHerb, _fill(const Color(0xFF38BDF8).withValues(alpha: 0.25)));
        c.drawPath(mandHerb, _stroke(const Color(0xFF38BDF8), 2.2));
        // Incisivos cortantes delanteros
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(15, 42, 7, 13), const Radius.circular(2)),
          _fill(Colors.white),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(23, 43, 6, 12), const Radius.circular(2)),
          _fill(const Color(0xFFE0F2FE)),
        );
        // Muelas anchas estriadas tras el diastema (hueco sin colmillos)
        for (double x = 40; x <= 64; x += 11) {
          final m = RRect.fromRectAndRadius(Rect.fromLTWH(x, 40, 10, 13), const Radius.circular(2.5));
          c.drawRRect(m, _fill(Colors.white));
          c.drawRRect(m, _stroke(const Color(0xFF0284C7), 1.4));
          c.drawLine(Offset(x + 2, 44), Offset(x + 8, 44), _stroke(const Color(0xFF0284C7), 1.2));
        }
        break;

      case 'dieta-carnivoro':
        // Emblema detallado: gran colmillo curvo de marfil + muela carnicera en punta
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFF1F2), const Color(0xFFFECDD3)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFE11D48), 2.2));
        // Encía superior
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(22, 18, 56, 14), const Radius.circular(7)),
          _grad(const Rect.fromLTWH(22, 18, 56, 14), const Color(0xFFFB7185), const Color(0xFFBE123C)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(22, 18, 56, 14), const Radius.circular(7)),
          _stroke(const Color(0xFF881337), 2.0),
        );
        // Colmillo largo afilado
        final colmillo = Path()
          ..moveTo(27, 29)
          ..quadraticBezierTo(30, 68, 42, 82)
          ..quadraticBezierTo(48, 60, 45, 29)
          ..close();
        c.drawPath(
          colmillo,
          _grad(const Rect.fromLTWH(27, 29, 20, 54), Colors.white, const Color(0xFFFEF3C7)),
        );
        c.drawPath(colmillo, _stroke(const Color(0xFF334155), 2.2));
        // Muela carnicera tricúspide
        final carnicera = Path()
          ..moveTo(49, 29)
          ..lineTo(54, 48)
          ..lineTo(61, 37)
          ..lineTo(68, 54)
          ..lineTo(75, 29)
          ..close();
        c.drawPath(
          carnicera,
          _grad(const Rect.fromLTWH(49, 29, 26, 26), Colors.white, const Color(0xFFFEF3C7)),
        );
        c.drawPath(carnicera, _stroke(const Color(0xFF334155), 2.2));
        break;

      case 'boca-carnivoro':
        // Rayos X de mandíbula carnívora con grandes caninos curvos y muelas carniceras afiladas
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _grad(const Rect.fromLTWH(8, 12, 84, 76), const Color(0xFF0F172A), const Color(0xFF1E293B)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _stroke(const Color(0xFFFB7185), 2.0),
        );
        final mandCarn = Path()
          ..moveTo(14, 66)
          ..lineTo(74, 66)
          ..quadraticBezierTo(84, 64, 84, 36)
          ..lineTo(74, 36)
          ..quadraticBezierTo(70, 54, 60, 56)
          ..lineTo(14, 56)
          ..close();
        c.drawPath(mandCarn, _fill(const Color(0xFFFB7185).withValues(alpha: 0.25)));
        c.drawPath(mandCarn, _stroke(const Color(0xFFFB7185), 2.2));
        // Gran colmillo canino curvo
        final caninoRx = Path()
          ..moveTo(18, 56)
          ..quadraticBezierTo(20, 26, 30, 22)
          ..quadraticBezierTo(32, 42, 30, 56)
          ..close();
        c.drawPath(caninoRx, _fill(Colors.white));
        c.drawPath(caninoRx, _stroke(const Color(0xFFF43F5E), 1.5));
        // Muelas carniceras en sierra
        for (double x = 35; x <= 63; x += 13) {
          final mCarn = Path()
            ..moveTo(x, 56)
            ..lineTo(x + 4, 38)
            ..lineTo(x + 8, 47)
            ..lineTo(x + 11, 36)
            ..lineTo(x + 13, 56)
            ..close();
          c.drawPath(mCarn, _fill(Colors.white));
          c.drawPath(mCarn, _stroke(const Color(0xFFF43F5E), 1.3));
        }
        break;

      case 'dieta-omnivoro':
        // Emblema detallado: bellota de bosque + trucha plateada + muela mixta redondeada
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFD97706), 2.2));
        // Bellota con cúpula texturizada
        c.drawOval(
          const Rect.fromLTWH(18, 38, 24, 30),
          _grad(const Rect.fromLTWH(18, 38, 24, 30), const Color(0xFFD97706), const Color(0xFF92400E)),
        );
        c.drawOval(const Rect.fromLTWH(18, 38, 24, 30), _stroke(const Color(0xFF451A03), 2.0));
        c.drawArc(
          const Rect.fromLTWH(16, 30, 28, 20),
          math.pi,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawArc(
          const Rect.fromLTWH(16, 30, 28, 20),
          math.pi,
          math.pi,
          true,
          _stroke(const Color(0xFF451A03), 2.0),
        );
        c.drawLine(const Offset(30, 30), const Offset(30, 22), _stroke(const Color(0xFF451A03), 2.5));
        // Pez fresco azulado a la derecha
        final colaO = Path()
          ..moveTo(80, 54)
          ..lineTo(89, 45)
          ..lineTo(89, 63)
          ..close();
        c.drawPath(colaO, _fill(const Color(0xFF0284C7)));
        c.drawPath(colaO, _stroke(const Color(0xFF0C4A6E), 1.8));
        final cuerpoPezO = Path()
          ..moveTo(45, 54)
          ..quadraticBezierTo(62, 38, 81, 54)
          ..quadraticBezierTo(62, 70, 45, 54)
          ..close();
        c.drawPath(
          cuerpoPezO,
          _grad(const Rect.fromLTWH(45, 40, 36, 28), const Color(0xFF7DD3FC), const Color(0xFF0284C7)),
        );
        c.drawPath(cuerpoPezO, _stroke(const Color(0xFF0C4A6E), 2.0));
        c.drawCircle(const Offset(53, 52), 2.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'boca-omnivoro':
        // Rayos X de mandíbula omnívora: incisivos, canino moderado y molares redondeados
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _grad(const Rect.fromLTWH(8, 12, 84, 76), const Color(0xFF0F172A), const Color(0xFF1E293B)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(14)),
          _stroke(const Color(0xFFFBBF24), 2.0),
        );
        final mandOmn = Path()
          ..moveTo(14, 64)
          ..lineTo(72, 64)
          ..quadraticBezierTo(84, 62, 84, 34)
          ..lineTo(74, 34)
          ..quadraticBezierTo(70, 52, 60, 54)
          ..lineTo(14, 54)
          ..close();
        c.drawPath(mandOmn, _fill(const Color(0xFFFBBF24).withValues(alpha: 0.25)));
        c.drawPath(mandOmn, _stroke(const Color(0xFFFBBF24), 2.2));
        // Incisivo
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(16, 42, 7, 12), const Radius.circular(2)),
          _fill(Colors.white),
        );
        // Colmillo medio
        final colmOmn = Path()
          ..moveTo(26, 54)
          ..lineTo(31, 33)
          ..lineTo(37, 54)
          ..close();
        c.drawPath(colmOmn, _fill(const Color(0xFFFEF08A)));
        // Muelas bunodontas redondeadas
        for (final x in [41.0, 55.0]) {
          final mOmn = RRect.fromRectAndRadius(Rect.fromLTWH(x, 42, 12, 12), const Radius.circular(4));
          c.drawRRect(mOmn, _fill(Colors.white));
          c.drawRRect(mOmn, _stroke(const Color(0xFFD97706), 1.4));
        }
        break;

      case 'pico-garra':
      case 'adaptacion-desgarrar':
        // Emblema detallado: pico ganchudo de rapaz + garra curva prensil
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFB45309), 2.2));
        // Cera y pico curvado hacia abajo
        final picoRapaz = Path()
          ..moveTo(20, 28)
          ..quadraticBezierTo(68, 20, 76, 58)
          ..quadraticBezierTo(62, 46, 46, 46)
          ..lineTo(20, 46)
          ..close();
        c.drawPath(
          picoRapaz,
          _grad(const Rect.fromLTWH(20, 20, 58, 40), const Color(0xFFFACC15), const Color(0xFFD97706)),
        );
        c.drawPath(picoRapaz, _stroke(const Color(0xFF78350F), 2.3));
        // Punta oscura del gancho
        final puntaNegra = Path()
          ..moveTo(64, 38)
          ..quadraticBezierTo(74, 44, 76, 58)
          ..quadraticBezierTo(67, 49, 59, 47)
          ..close();
        c.drawPath(puntaNegra, _fill(const Color(0xFF1E293B)));
        // Garra curvada inferior
        final garraCurva = Path()
          ..moveTo(28, 66)
          ..quadraticBezierTo(50, 58, 60, 80)
          ..quadraticBezierTo(44, 68, 28, 74)
          ..close();
        c.drawPath(garraCurva, _fill(const Color(0xFF1E293B)));
        c.drawPath(garraCurva, _stroke(const Color(0xFF0F172A), 1.8));
        break;

      case 'adaptacion-filtrar-pescar':
        // Emblema detallado: pico acuático con laminillas filtradoras y ondas de charca
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        final picoAcuatico = Path()
          ..moveTo(16, 36)
          ..lineTo(72, 34)
          ..quadraticBezierTo(86, 44, 72, 54)
          ..lineTo(16, 50)
          ..close();
        c.drawPath(
          picoAcuatico,
          _grad(const Rect.fromLTWH(16, 34, 70, 22), const Color(0xFFFBBF24), const Color(0xFFD97706)),
        );
        c.drawPath(picoAcuatico, _stroke(const Color(0xFF78350F), 2.2));
        for (double x = 24; x <= 68; x += 6.5) {
          c.drawLine(Offset(x, 38), Offset(x, 51), _stroke(const Color(0xFF78350F), 1.8));
        }
        final onda1 = Path()
          ..moveTo(18, 66)
          ..quadraticBezierTo(34, 58, 50, 66)
          ..quadraticBezierTo(66, 74, 82, 66);
        final onda2 = Path()
          ..moveTo(24, 76)
          ..quadraticBezierTo(38, 70, 52, 76)
          ..quadraticBezierTo(66, 82, 78, 76);
        c.drawPath(onda1, _stroke(const Color(0xFF0284C7), 2.8));
        c.drawPath(onda2, _stroke(const Color(0xFF38BDF8), 2.2));
        break;

      case 'adaptacion-triturar-roer':
        // Emblema detallado: par de incisivos en cincel de esmalte naranja + avellana leñosa
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFECFDF5), const Color(0xFFA7F3D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF059669), 2.2));
        for (final x in [33.0, 51.0]) {
          final inc = RRect.fromRectAndRadius(Rect.fromLTWH(x, 16, 15, 34), const Radius.circular(3.5));
          c.drawRRect(
            inc,
            _grad(Rect.fromLTWH(x, 16, 15, 34), const Color(0xFFFB923C), const Color(0xFFEA580C)),
          );
          c.drawRRect(inc, _stroke(const Color(0xFF7C2D12), 2.1));
          // Bisel cortante blanco en el filo inferior
          c.drawRect(Rect.fromLTWH(x + 2, 44, 11, 5), _fill(const Color(0xFFFFFBEB)));
        }
        // Fruto seco de cáscara dura debajo
        c.drawOval(
          const Rect.fromLTWH(30, 56, 40, 28),
          _grad(const Rect.fromLTWH(30, 56, 40, 28), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(30, 56, 40, 28), _stroke(const Color(0xFF451A03), 2.2));
        c.drawLine(const Offset(50, 56), const Offset(46, 69), _stroke(const Color(0xFFFEF08A), 2.2));
        c.drawLine(const Offset(46, 69), const Offset(53, 82), _stroke(const Color(0xFFFEF08A), 2.2));
        break;

      case 'branquias':
      case 'huella-garra':
        // Emblema de huella digitígrada con almohadilla plantar y 4 dedos
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFB45309), 2.2));
        final cojinete = Path()
          ..moveTo(34, 68)
          ..quadraticBezierTo(32, 52, 50, 50)
          ..quadraticBezierTo(68, 52, 66, 68)
          ..quadraticBezierTo(58, 76, 50, 72)
          ..quadraticBezierTo(42, 76, 34, 68)
          ..close();
        c.drawPath(cojinete, _fill(const Color(0xFF44403C)));
        c.drawPath(cojinete, _stroke(const Color(0xFF1C1917), 2.0));
        for (final pos in [
          const Offset(27, 43),
          const Offset(42, 33),
          const Offset(58, 33),
          const Offset(73, 43),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: pos, width: 12, height: 16),
            _fill(const Color(0xFF44403C)),
          );
          c.drawOval(
            Rect.fromCenter(center: pos, width: 12, height: 16),
            _stroke(const Color(0xFF1C1917), 1.8),
          );
          final una = Path()
            ..moveTo(pos.dx - 3, pos.dy - 10)
            ..lineTo(pos.dx, pos.dy - 18)
            ..lineTo(pos.dx + 3, pos.dy - 10)
            ..close();
          c.drawPath(una, _fill(const Color(0xFF1C1917)));
        }
        break;

      case 'lobo-huella':
      case 'lobo-iberico':
        // Lobo ibérico detallado con pelaje en capas, pecho crema, cola tupida y mirada expresiva
        _sombraSuelo(c, 50, 87, 32, 6.5);
        // Cola tupida en dos tonos
        final colaLobo = Path()
          ..moveTo(22, 54)
          ..quadraticBezierTo(6, 56, 9, 72)
          ..quadraticBezierTo(18, 70, 26, 60)
          ..close();
        c.drawPath(
          colaLobo,
          _grad(const Rect.fromLTWH(6, 54, 22, 20), const Color(0xFF64748B), const Color(0xFF334155)),
        );
        c.drawPath(colaLobo, _stroke(const Color(0xFF1E293B), 2.0));
        // Patas traseras (plano posterior más oscuro)
        for (final x in [25.0, 52.0]) {
          final pTras = RRect.fromRectAndRadius(Rect.fromLTWH(x, 62, 7.5, 23), const Radius.circular(3.5));
          c.drawRRect(pTras, _fill(const Color(0xFF475569)));
          c.drawRRect(pTras, _stroke(const Color(0xFF1E293B), 1.9));
        }
        // Cuerpo musculoso con lomo gris pizarra
        final cuerpoLobo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 44, 46, 24),
          const Radius.circular(12),
        );
        c.drawRRect(
          cuerpoLobo,
          _grad(const Rect.fromLTWH(20, 44, 46, 24), const Color(0xFF94A3B8), const Color(0xFF475569)),
        );
        // Pecho y vientre claros
        c.drawOval(const Rect.fromLTWH(28, 55, 34, 12), _fill(const Color(0xFFE2E8F0)));
        c.drawRRect(cuerpoLobo, _stroke(const Color(0xFF1E293B), 2.1));
        // Patas delanteras (primer plano)
        for (final x in [32.0, 59.0]) {
          final pDel = RRect.fromRectAndRadius(Rect.fromLTWH(x, 63, 7.5, 23), const Radius.circular(3.5));
          c.drawRRect(pDel, _fill(const Color(0xFF64748B)));
          c.drawRRect(pDel, _stroke(const Color(0xFF1E293B), 1.9));
        }
        // Cuello tupido y cabeza
        final orejaTrasL = Path()
          ..moveTo(54, 30)
          ..lineTo(57, 13)
          ..lineTo(64, 27)
          ..close();
        c.drawPath(orejaTrasL, _fill(const Color(0xFF334155)));
        c.drawPath(orejaTrasL, _stroke(const Color(0xFF1E293B), 1.9));
        c.drawCircle(
          const Offset(63, 39),
          14.5,
          _grad(const Rect.fromLTWH(48, 24, 30, 30), const Color(0xFF94A3B8), const Color(0xFF475569)),
        );
        // Hocico alargado bicolor
        final hocicoL = RRect.fromRectAndRadius(
          const Rect.fromLTWH(68, 35, 21, 12),
          const Radius.circular(5.5),
        );
        c.drawRRect(hocicoL, _fill(const Color(0xFF64748B)));
        c.drawOval(const Rect.fromLTWH(66, 41, 21, 7), _fill(const Color(0xFFF1F5F9)));
        c.drawRRect(hocicoL, _stroke(const Color(0xFF1E293B), 2.0));
        c.drawCircle(const Offset(63, 39), 14.5, _stroke(const Color(0xFF1E293B), 2.1));
        // Oreja delantera con interior rosado
        final orejaDelL = Path()
          ..moveTo(60, 29)
          ..lineTo(65, 13)
          ..lineTo(72, 29)
          ..close();
        c.drawPath(orejaDelL, _fill(const Color(0xFF64748B)));
        c.drawPath(orejaDelL, _stroke(const Color(0xFF1E293B), 1.9));
        final orejaIntL = Path()
          ..moveTo(62, 27)
          ..lineTo(65, 17)
          ..lineTo(69, 27)
          ..close();
        c.drawPath(orejaIntL, _fill(const Color(0xFFFDA4AF)));
        _ojo(c, 68, 35, 2.8);
        c.drawCircle(const Offset(87, 38), 3.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'lince-huella':
      case 'lince-cazador':
        // Lince ibérico detallado: pelaje ocre moteado, patillas blancas y pinceles negros en las orejas
        _sombraSuelo(c, 50, 87, 31, 6.5);
        // Cola corta con borla negra característica del lince
        final colaLince = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 50, 14, 7),
          const Radius.circular(3.5),
        );
        c.drawRRect(colaLince, _fill(const Color(0xFFD97706)));
        c.drawCircle(const Offset(12, 53.5), 4.0, _fill(const Color(0xFF0F172A)));
        c.drawRRect(colaLince, _stroke(const Color(0xFF451A03), 1.9));
        // Patas traseras
        for (final x in [24.0, 52.0]) {
          final pTras = RRect.fromRectAndRadius(Rect.fromLTWH(x, 62, 7.5, 23), const Radius.circular(3.5));
          c.drawRRect(pTras, _fill(const Color(0xFFB45309)));
          c.drawRRect(pTras, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuerpo ocre leonado con vientre crema y motas oscuras
        final cuerpoLince = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 45, 45, 23),
          const Radius.circular(11.5),
        );
        c.drawRRect(
          cuerpoLince,
          _grad(const Rect.fromLTWH(20, 45, 45, 23), const Color(0xFFFBBF24), const Color(0xFFD97706)),
        );
        c.drawOval(const Rect.fromLTWH(27, 57, 31, 10), _fill(const Color(0xFFFFFBEB)));
        c.drawRRect(cuerpoLince, _stroke(const Color(0xFF451A03), 2.1));
        for (final m in [
          const Offset(30, 52),
          const Offset(38, 49),
          const Offset(44, 54),
          const Offset(52, 50),
          const Offset(35, 57),
        ]) {
          c.drawCircle(m, 2.2, _fill(const Color(0xFF451A03)));
        }
        // Patas delanteras
        for (final x in [31.0, 58.0]) {
          final pDel = RRect.fromRectAndRadius(Rect.fromLTWH(x, 63, 7.5, 23), const Radius.circular(3.5));
          c.drawRRect(pDel, _fill(const Color(0xFFF59E0B)));
          c.drawRRect(pDel, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cabeza con patillas blancas (barba de lince) y pinceles negros
        final patillas = Path()
          ..moveTo(52, 42)
          ..lineTo(47, 54)
          ..lineTo(60, 52)
          ..lineTo(75, 54)
          ..lineTo(78, 42)
          ..close();
        c.drawPath(patillas, _fill(const Color(0xFFFFFBEB)));
        c.drawPath(patillas, _stroke(const Color(0xFF451A03), 1.8));
        c.drawCircle(
          const Offset(64, 39),
          14.0,
          _grad(const Rect.fromLTWH(50, 25, 28, 28), const Color(0xFFFBBF24), const Color(0xFFD97706)),
        );
        c.drawCircle(const Offset(64, 39), 14.0, _stroke(const Color(0xFF451A03), 2.1));
        for (final ox in [56.0, 68.0]) {
          final oreja = Path()
            ..moveTo(ox - 4, 28)
            ..lineTo(ox, 16)
            ..lineTo(ox + 5, 28)
            ..close();
          c.drawPath(oreja, _fill(const Color(0xFFD97706)));
          c.drawPath(oreja, _stroke(const Color(0xFF451A03), 1.9));
          // Pincel negro corto y espeso en la punta de la oreja.
          final pincel = Path()
            ..moveTo(ox - 1.6, 17)
            ..lineTo(ox + .6, 10)
            ..lineTo(ox + 2.2, 17)
            ..close();
          c.drawPath(pincel, _fill(const Color(0xFF0F172A)));
        }
        // Rayas oscuras en las patillas, como en el lince de verdad.
        for (final (a, b) in [
          (const Offset(50, 47), const Offset(55, 49.5)),
          (const Offset(52, 51), const Offset(57, 52)),
          (const Offset(76, 46), const Offset(72, 48.5)),
          (const Offset(75, 50.5), const Offset(70, 51.5)),
        ]) {
          c.drawLine(a, b, _stroke(const Color(0xFF451A03), 1.5));
        }
        // Motas también en las patas.
        for (final m in [
          const Offset(34.5, 70),
          const Offset(34.5, 77),
          const Offset(61.5, 71),
          const Offset(27.5, 68),
          const Offset(55.5, 69),
        ]) {
          c.drawCircle(m, 1.5, _fill(const Color(0xFF451A03)));
        }
        _ojo(c, 67, 37, 2.8);
        c.drawCircle(const Offset(75.5, 41.5), 2.0, _fill(const Color(0xFF7C2D12)));
        final boca = Path()
          ..moveTo(75.5, 43.5)
          ..quadraticBezierTo(74, 46, 71, 45.5);
        c.drawPath(boca, _stroke(const Color(0xFF451A03), 1.2));
        break;

      case 'huella-pezuna':
        // Emblema detallado de pezuña hendida simétrica
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF92400E), 2.2));
        final pezIzq = Path()
          ..moveTo(46, 20)
          ..quadraticBezierTo(22, 36, 28, 76)
          ..quadraticBezierTo(38, 78, 46, 70)
          ..close();
        final pezDer = Path()
          ..moveTo(54, 20)
          ..quadraticBezierTo(78, 36, 72, 76)
          ..quadraticBezierTo(62, 78, 54, 70)
          ..close();
        c.drawPath(
          pezIzq,
          _grad(const Rect.fromLTWH(24, 20, 24, 58), const Color(0xFF57534E), const Color(0xFF292524)),
        );
        c.drawPath(
          pezDer,
          _grad(const Rect.fromLTWH(52, 20, 24, 58), const Color(0xFF57534E), const Color(0xFF292524)),
        );
        c.drawPath(pezIzq, _stroke(const Color(0xFF0F172A), 2.2));
        c.drawPath(pezDer, _stroke(const Color(0xFF0F172A), 2.2));
        break;

      case 'huella-palmeada':
        // Emblema detallado de huella palmeada con membrana interdigital
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        final memb = Path()
          ..moveTo(50, 78)
          ..lineTo(22, 42)
          ..quadraticBezierTo(34, 34, 38, 27)
          ..quadraticBezierTo(45, 32, 50, 23)
          ..quadraticBezierTo(55, 32, 62, 27)
          ..quadraticBezierTo(66, 34, 78, 42)
          ..close();
        c.drawPath(memb, _fill(const Color(0xFF38BDF8).withValues(alpha: 0.65)));
        c.drawPath(memb, _stroke(const Color(0xFF0284C7), 2.2));
        for (final dest in [
          const Offset(22, 42),
          const Offset(38, 27),
          const Offset(50, 23),
          const Offset(62, 27),
          const Offset(78, 42),
        ]) {
          c.drawLine(const Offset(50, 76), dest, _stroke(const Color(0xFF78350F), 3.2));
          c.drawCircle(dest, 3.6, _fill(const Color(0xFF451A03)));
        }
        break;

      case 'nutria-huella':
        // Nutria de río detallada con cuerpo hidrodinámico, garganta crema y bigotes sensoriales
        _sombraSuelo(c, 50, 85, 34, 6.0);
        // Ondas suaves de río
        c.drawArc(const Rect.fromLTWH(12, 68, 76, 14), 0, math.pi, false, _stroke(const Color(0xFF38BDF8), 3.0));
        final colaNutria = Path()
          ..moveTo(24, 56)
          ..quadraticBezierTo(6, 60, 8, 72)
          ..quadraticBezierTo(20, 68, 28, 61)
          ..close();
        c.drawPath(colaNutria, _fill(const Color(0xFF78350F)));
        c.drawPath(colaNutria, _stroke(const Color(0xFF451A03), 2.0));
        final cuerpoNutria = RRect.fromRectAndRadius(
          const Rect.fromLTWH(21, 45, 48, 22),
          const Radius.circular(11),
        );
        c.drawRRect(
          cuerpoNutria,
          _grad(const Rect.fromLTWH(21, 45, 48, 22), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(30, 55, 36, 11), _fill(const Color(0xFFFEF3C7)));
        c.drawRRect(cuerpoNutria, _stroke(const Color(0xFF451A03), 2.1));
        c.drawCircle(
          const Offset(69, 41),
          12.5,
          _grad(const Rect.fromLTWH(56, 28, 26, 26), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawCircle(const Offset(69, 41), 12.5, _stroke(const Color(0xFF451A03), 2.1));
        c.drawCircle(const Offset(61, 31), 4.2, _fill(const Color(0xFF78350F)));
        c.drawCircle(const Offset(61, 31), 4.2, _stroke(const Color(0xFF451A03), 1.8));
        c.drawOval(const Rect.fromLTWH(69, 41, 15, 9), _fill(const Color(0xFFFFFBEB)));
        c.drawOval(const Rect.fromLTWH(69, 41, 15, 9), _stroke(const Color(0xFF451A03), 1.7));
        c.drawCircle(const Offset(81, 43), 2.5, _fill(const Color(0xFF0F172A)));
        c.drawLine(const Offset(75, 46), const Offset(88, 44), _stroke(const Color(0xFF475569), 1.6));
        c.drawLine(const Offset(75, 48), const Offset(88, 50), _stroke(const Color(0xFF475569), 1.6));
        _ojo(c, 71, 37, 2.5);
        break;

      // ==================== ANIMALES DIETA ====================
      case 'ciervo-bellota':
        // Ciervo ibérico detallado con pelaje leonado, pecho crema y gran cornamenta ramificada
        _sombraSuelo(c, 50, 88, 31, 6.5);
        // Patas traseras
        for (final x in [24.0, 50.0]) {
          final p = RRect.fromRectAndRadius(Rect.fromLTWH(x, 62, 6.5, 25), const Radius.circular(3));
          c.drawRRect(p, _fill(const Color(0xFF78350F)));
          c.drawRRect(p, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuerpo y cuello esbelto
        final cuerpoCiervo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 46, 44, 22),
          const Radius.circular(11),
        );
        c.drawRRect(
          cuerpoCiervo,
          _grad(const Rect.fromLTWH(20, 46, 44, 22), const Color(0xFFD97706), const Color(0xFF92400E)),
        );
        c.drawOval(const Rect.fromLTWH(26, 57, 32, 10), _fill(const Color(0xFFFEF3C7)));
        c.drawRRect(cuerpoCiervo, _stroke(const Color(0xFF451A03), 2.1));
        // Patas delanteras
        for (final x in [31.0, 56.0]) {
          final p = RRect.fromRectAndRadius(Rect.fromLTWH(x, 63, 6.5, 25), const Radius.circular(3));
          c.drawRRect(p, _fill(const Color(0xFFB45309)));
          c.drawRRect(p, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuernas ramificadas
        final cuerna = _stroke(const Color(0xFF78350F), 3.0);
        c.drawLine(const Offset(60, 32), const Offset(48, 10), cuerna);
        c.drawLine(const Offset(54, 21), const Offset(41, 17), cuerna);
        c.drawLine(const Offset(57, 26), const Offset(63, 12), cuerna);
        c.drawLine(const Offset(66, 32), const Offset(72, 12), cuerna);
        c.drawLine(const Offset(69, 22), const Offset(79, 17), cuerna);
        // Cabeza
        final cabCiervo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(54, 31, 26, 17),
          const Radius.circular(8.5),
        );
        c.drawRRect(
          cabCiervo,
          _grad(const Rect.fromLTWH(54, 31, 26, 17), const Color(0xFFD97706), const Color(0xFF92400E)),
        );
        c.drawRRect(cabCiervo, _stroke(const Color(0xFF451A03), 2.1));
        c.drawOval(const Rect.fromLTWH(49, 31, 10, 6), _fill(const Color(0xFFB45309)));
        c.drawOval(const Rect.fromLTWH(49, 31, 10, 6), _stroke(const Color(0xFF451A03), 1.7));
        _ojo(c, 66, 38, 2.7);
        _moflete(c, 65, 43, 3.5, 2.2);
        c.drawCircle(const Offset(78, 39), 3.0, _fill(const Color(0xFF1E293B)));
        break;

      case 'conejo-prado':
        _delegarAnimalDetallado(c, 'conejo');
        break;

      case 'jabali-bosque':
        // Jabalí ibérico detallado con crin dorsal erizada, pelaje pardo oscuro y jeta rosada
        _sombraSuelo(c, 50, 88, 32, 6.5);
        for (final x in [24.0, 52.0]) {
          final p = RRect.fromRectAndRadius(Rect.fromLTWH(x, 65, 7.5, 22), const Radius.circular(3.5));
          c.drawRRect(p, _fill(const Color(0xFF44403C)));
          c.drawRRect(p, _stroke(const Color(0xFF1C1917), 1.9));
        }
        // Crin dorsal oscura
        final crinJ = Path()
          ..moveTo(22, 46)
          ..lineTo(30, 36)
          ..lineTo(36, 43)
          ..lineTo(44, 34)
          ..lineTo(50, 42)
          ..lineTo(58, 35)
          ..lineTo(64, 44)
          ..close();
        c.drawPath(crinJ, _fill(const Color(0xFF292524)));
        c.drawPath(crinJ, _stroke(const Color(0xFF1C1917), 1.8));
        // Cuerpo robusto
        final cuerpoJab = RRect.fromRectAndRadius(
          const Rect.fromLTWH(16, 42, 52, 30),
          const Radius.circular(15),
        );
        c.drawRRect(
          cuerpoJab,
          _grad(const Rect.fromLTWH(16, 42, 52, 30), const Color(0xFF78716C), const Color(0xFF44403C)),
        );
        c.drawRRect(cuerpoJab, _stroke(const Color(0xFF1C1917), 2.1));
        for (final x in [31.0, 58.0]) {
          final p = RRect.fromRectAndRadius(Rect.fromLTWH(x, 66, 7.5, 22), const Radius.circular(3.5));
          c.drawRRect(p, _fill(const Color(0xFF57534E)));
          c.drawRRect(p, _stroke(const Color(0xFF1C1917), 1.9));
        }
        // Cabeza cónica y jeta
        final cabJab = Path()
          ..moveTo(54, 40)
          ..lineTo(84, 47)
          ..lineTo(84, 62)
          ..lineTo(54, 68)
          ..close();
        c.drawPath(
          cabJab,
          _grad(const Rect.fromLTWH(54, 40, 30, 28), const Color(0xFF78716C), const Color(0xFF44403C)),
        );
        c.drawPath(cabJab, _stroke(const Color(0xFF1C1917), 2.1));
        c.drawOval(const Rect.fromLTWH(79, 46, 8, 16), _fill(const Color(0xFFFDA4AF)));
        c.drawOval(const Rect.fromLTWH(79, 46, 8, 16), _stroke(const Color(0xFF9F1239), 1.8));
        c.drawCircle(const Offset(83, 51), 1.4, _fill(const Color(0xFF881337)));
        c.drawCircle(const Offset(83, 57), 1.4, _fill(const Color(0xFF881337)));
        // Pequeño colmillo natural discreto
        final colmJ = Path()
          ..moveTo(73, 61)
          ..quadraticBezierTo(78, 53, 75, 48)
          ..quadraticBezierTo(71, 54, 69, 60)
          ..close();
        c.drawPath(colmJ, _fill(const Color(0xFFFFFBEB)));
        c.drawPath(colmJ, _stroke(const Color(0xFF44403C), 1.6));
        _ojo(c, 66, 49, 2.7);
        break;

      case 'oso-pardo':
        _delegarAnimalDetallado(c, 'oso');
        break;

      case 'aguila-real':
        _delegarAnimalDetallado(c, 'aguila');
        break;

      case 'aguila-imperial':
        // El águila imperial ibérica se reconoce por las manchas blancas de
        // los hombros.
        _delegarAnimalDetallado(c, 'aguila');
        for (final x in [38.0, 62.0]) {
          final hombro = Rect.fromCenter(center: Offset(x, 46), width: 9, height: 6);
          c.drawOval(hombro, _fill(Colors.white));
          c.drawOval(hombro, _stroke(const Color(0xFF451A03), 1.4));
        }
        break;

      case 'buho-nocturno':
        // Búho real detallado sobre rama con disco facial, penachos, plumaje moteado y grandes ojos ámbar
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(16, 80, 68, 8), const Radius.circular(4)),
          _grad(const Rect.fromLTWH(16, 80, 68, 8), const Color(0xFF92400E), const Color(0xFF451A03)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(16, 80, 68, 8), const Radius.circular(4)),
          _stroke(const Color(0xFF292524), 2.0),
        );
        c.drawOval(
          const Rect.fromLTWH(27, 38, 46, 44),
          _grad(const Rect.fromLTWH(27, 38, 46, 44), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(34, 46, 32, 32), _fill(const Color(0xFFFEF3C7)));
        for (final p in [
          const Offset(42, 54),
          const Offset(50, 54),
          const Offset(58, 54),
          const Offset(45, 63),
          const Offset(55, 63),
        ]) {
          c.drawArc(
            Rect.fromCenter(center: p, width: 6, height: 5),
            0,
            math.pi,
            false,
            _stroke(const Color(0xFF78350F), 1.8),
          );
        }
        c.drawOval(const Rect.fromLTWH(27, 38, 46, 44), _stroke(const Color(0xFF451A03), 2.1));
        // Cabeza y penachos auriculares
        final penIzq = Path()
          ..moveTo(33, 24)
          ..lineTo(24, 11)
          ..lineTo(42, 20)
          ..close();
        final penDer = Path()
          ..moveTo(67, 24)
          ..lineTo(76, 11)
          ..lineTo(58, 20)
          ..close();
        c.drawPath(penIzq, _fill(const Color(0xFF78350F)));
        c.drawPath(penDer, _fill(const Color(0xFF78350F)));
        c.drawPath(penIzq, _stroke(const Color(0xFF451A03), 1.9));
        c.drawPath(penDer, _stroke(const Color(0xFF451A03), 1.9));
        c.drawCircle(
          const Offset(50, 34),
          19,
          _grad(const Rect.fromLTWH(31, 15, 38, 38), const Color(0xFFD97706), const Color(0xFF92400E)),
        );
        c.drawCircle(const Offset(50, 34), 19, _stroke(const Color(0xFF451A03), 2.1));
        c.drawCircle(const Offset(42, 34), 8.2, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(58, 34), 8.2, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(42, 34), 6.5, _fill(const Color(0xFFFACC15)));
        c.drawCircle(const Offset(58, 34), 6.5, _fill(const Color(0xFFFACC15)));
        c.drawCircle(const Offset(42, 34), 6.5, _stroke(const Color(0xFF78350F), 1.5));
        c.drawCircle(const Offset(58, 34), 6.5, _stroke(const Color(0xFF78350F), 1.5));
        c.drawCircle(const Offset(42, 34), 3.3, _fill(const Color(0xFF0F172A)));
        c.drawCircle(const Offset(58, 34), 3.3, _fill(const Color(0xFF0F172A)));
        c.drawCircle(const Offset(40.5, 32.5), 1.3, _fill(Colors.white));
        c.drawCircle(const Offset(56.5, 32.5), 1.3, _fill(Colors.white));
        final picoBuho = Path()
          ..moveTo(47, 39)
          ..lineTo(53, 39)
          ..lineTo(50, 47)
          ..close();
        c.drawPath(picoBuho, _fill(const Color(0xFF334155)));
        c.drawPath(picoBuho, _stroke(const Color(0xFF0F172A), 1.6));
        break;

      case 'garza-charca':
        // Garza real detallada: plumaje gris azulado, penacho nucal negro, cuello en S y patas largas en el agua
        c.drawArc(const Rect.fromLTWH(16, 80, 68, 12), 0, math.pi, false, _stroke(const Color(0xFF38BDF8), 2.8));
        c.drawLine(const Offset(39, 64), const Offset(39, 88), _stroke(const Color(0xFFD97706), 2.8));
        c.drawLine(const Offset(48, 64), const Offset(50, 88), _stroke(const Color(0xFFD97706), 2.8));
        final cuelloG = Path()
          ..moveTo(52, 52)
          ..quadraticBezierTo(66, 36, 54, 22);
        c.drawPath(cuelloG, _stroke(const Color(0xFFCBD5E1), 7.5));
        c.drawPath(cuelloG, _stroke(const Color(0xFF475569), 2.0));
        c.drawOval(
          const Rect.fromLTWH(23, 45, 38, 22),
          _grad(const Rect.fromLTWH(23, 45, 38, 22), const Color(0xFFCBD5E1), const Color(0xFF64748B)),
        );
        c.drawOval(const Rect.fromLTWH(23, 45, 38, 22), _stroke(const Color(0xFF334155), 2.1));
        c.drawOval(const Rect.fromLTWH(28, 49, 26, 13), _fill(const Color(0xFF94A3B8)));
        c.drawOval(const Rect.fromLTWH(28, 49, 26, 13), _stroke(const Color(0xFF334155), 1.7));
        c.drawCircle(const Offset(55, 20), 7.5, _fill(const Color(0xFFF8FAFC)));
        c.drawCircle(const Offset(55, 20), 7.5, _stroke(const Color(0xFF334155), 2.0));
        c.drawLine(const Offset(49, 16), const Offset(38, 19), _stroke(const Color(0xFF0F172A), 2.6));
        final picoGarza = Path()
          ..moveTo(61, 17)
          ..lineTo(88, 21)
          ..lineTo(61, 24)
          ..close();
        c.drawPath(picoGarza, _fill(const Color(0xFFF59E0B)));
        c.drawPath(picoGarza, _stroke(const Color(0xFF92400E), 1.8));
        _ojo(c, 56, 19, 2.2);
        break;

      case 'pato-cuchara':
        // Pato cuchara detallado nadando: cabeza verde tornasolada, pecho blanco, flanco castaño y pico espatulado
        c.drawArc(const Rect.fromLTWH(12, 68, 76, 14), 0, math.pi, false, _stroke(const Color(0xFF38BDF8), 3.0));
        final cuerpoPato = Path()
          ..moveTo(16, 56)
          ..quadraticBezierTo(20, 44, 46, 46)
          ..quadraticBezierTo(64, 46, 64, 60)
          ..quadraticBezierTo(42, 70, 16, 56)
          ..close();
        c.drawPath(
          cuerpoPato,
          _grad(const Rect.fromLTWH(16, 44, 48, 26), const Color(0xFFF8FAFC), const Color(0xFFCBD5E1)),
        );
        c.drawPath(cuerpoPato, _stroke(const Color(0xFF334155), 2.1));
        c.drawOval(
          const Rect.fromLTWH(26, 51, 28, 14),
          _grad(const Rect.fromLTWH(26, 51, 28, 14), const Color(0xFFD97706), const Color(0xFF92400E)),
        );
        c.drawOval(const Rect.fromLTWH(26, 51, 28, 14), _stroke(const Color(0xFF451A03), 1.8));
        c.drawCircle(
          const Offset(59, 36),
          11.5,
          _grad(const Rect.fromLTWH(47, 24, 24, 24), const Color(0xFF22C55E), const Color(0xFF14532D)),
        );
        c.drawCircle(const Offset(59, 36), 11.5, _stroke(const Color(0xFF052E16), 2.1));
        final picoEspatula = Path()
          ..moveTo(68, 33)
          ..lineTo(87, 31)
          ..quadraticBezierTo(93, 37, 87, 43)
          ..lineTo(68, 40)
          ..close();
        c.drawPath(picoEspatula, _fill(const Color(0xFF475569)));
        c.drawPath(picoEspatula, _stroke(const Color(0xFF1E293B), 1.9));
        _ojo(c, 61, 34, 2.4);
        break;

      case 'ardilla-pinar':
        // Ardilla roja detallada con gran cola esponjosa en S, pecho crema y pinceles en las orejas (sin piña spoiler)
        _sombraSuelo(c, 50, 86, 26, 6.0);
        final colaArd = Path()
          ..moveTo(34, 68)
          ..quadraticBezierTo(8, 64, 14, 34)
          ..quadraticBezierTo(18, 14, 34, 20)
          ..quadraticBezierTo(44, 26, 36, 48)
          ..close();
        c.drawPath(
          colaArd,
          _grad(const Rect.fromLTWH(10, 14, 34, 56), const Color(0xFFFB923C), const Color(0xFFC2410C)),
        );
        c.drawPath(colaArd, _stroke(const Color(0xFF7C2D12), 2.1));
        c.drawOval(
          const Rect.fromLTWH(33, 44, 28, 34),
          _grad(const Rect.fromLTWH(33, 44, 28, 34), const Color(0xFFF97316), const Color(0xFFC2410C)),
        );
        c.drawOval(const Rect.fromLTWH(44, 49, 15, 24), _fill(const Color(0xFFFFFBEB)));
        c.drawOval(const Rect.fromLTWH(33, 44, 28, 34), _stroke(const Color(0xFF7C2D12), 2.1));
        c.drawOval(const Rect.fromLTWH(36, 72, 16, 9), _fill(const Color(0xFFEA580C)));
        c.drawOval(const Rect.fromLTWH(36, 72, 16, 9), _stroke(const Color(0xFF7C2D12), 1.9));
        // Uñas curvas y afiladas para trepar (se ven con la lupa de la carrera).
        for (var i = 0; i < 3; i++) {
          final dx = 44.0 + i * 3.6;
          final una = Path()
            ..moveTo(dx, 79)
            ..quadraticBezierTo(dx + 3.2, 82, dx + 1.4, 86.5);
          c.drawPath(una, _stroke(const Color(0xFF1E293B), 1.5));
        }
        c.drawCircle(
          const Offset(53, 35),
          12.0,
          _grad(const Rect.fromLTWH(41, 23, 24, 24), const Color(0xFFFB923C), const Color(0xFFEA580C)),
        );
        c.drawCircle(const Offset(53, 35), 12.0, _stroke(const Color(0xFF7C2D12), 2.1));
        final orejaArd = Path()
          ..moveTo(47, 25)
          ..lineTo(49, 13)
          ..lineTo(55, 24)
          ..close();
        c.drawPath(orejaArd, _fill(const Color(0xFFEA580C)));
        c.drawPath(orejaArd, _stroke(const Color(0xFF7C2D12), 1.8));
        _ojo(c, 57, 33, 2.6);
        _moflete(c, 56, 38, 3.2, 2.0);
        c.drawCircle(const Offset(64, 36), 2.3, _fill(const Color(0xFF1E293B)));
        break;

      case 'castor-ribera':
        // Castor europeo detallado con cola plana reticulada, pelaje castaño brillante y hocico rechoncho
        _sombraSuelo(c, 50, 86, 33, 6.5);
        // Cola plana escamosa característica
        final colaCastor = RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 56, 26, 13),
          const Radius.circular(6.5),
        );
        c.drawRRect(
          colaCastor,
          _grad(const Rect.fromLTWH(8, 56, 26, 13), const Color(0xFF57534E), const Color(0xFF292524)),
        );
        c.drawRRect(colaCastor, _stroke(const Color(0xFF1C1917), 2.0));
        c.drawLine(const Offset(14, 58), const Offset(26, 67), _stroke(const Color(0xFF1C1917), 1.3));
        c.drawLine(const Offset(20, 58), const Offset(30, 67), _stroke(const Color(0xFF1C1917), 1.3));
        // Cuerpo redondeado
        c.drawOval(
          const Rect.fromLTWH(28, 40, 42, 36),
          _grad(const Rect.fromLTWH(28, 40, 42, 36), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(38, 50, 26, 22), _fill(const Color(0xFFFEF3C7).withValues(alpha: 0.45)));
        c.drawOval(const Rect.fromLTWH(28, 40, 42, 36), _stroke(const Color(0xFF451A03), 2.1));
        // Cabeza
        c.drawCircle(
          const Offset(65, 42),
          13.5,
          _grad(const Rect.fromLTWH(51, 28, 28, 28), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawCircle(const Offset(65, 42), 13.5, _stroke(const Color(0xFF451A03), 2.1));
        c.drawCircle(const Offset(58, 31), 4.0, _fill(const Color(0xFF78350F)));
        c.drawCircle(const Offset(58, 31), 4.0, _stroke(const Color(0xFF451A03), 1.8));
        c.drawOval(const Rect.fromLTWH(67, 42, 13, 9), _fill(const Color(0xFFFDE68A)));
        c.drawOval(const Rect.fromLTWH(67, 42, 13, 9), _stroke(const Color(0xFF451A03), 1.7));
        c.drawCircle(const Offset(78, 44), 2.6, _fill(const Color(0xFF1E293B)));
        _ojo(c, 67, 38, 2.5);
        break;

      case 'cabra-montes':
        // Cabra montés detallada sobre risco de montaña con grandes cuernos anillados en arco
        final risco = Path()
          ..moveTo(14, 90)
          ..lineTo(28, 68)
          ..lineTo(74, 68)
          ..lineTo(86, 90)
          ..close();
        c.drawPath(
          risco,
          _grad(const Rect.fromLTWH(14, 68, 72, 22), const Color(0xFFCBD5E1), const Color(0xFF64748B)),
        );
        c.drawPath(risco, _stroke(const Color(0xFF334155), 2.1));
        for (final x in [33.0, 56.0]) {
          c.drawLine(Offset(x, 58), Offset(x, 71), _stroke(const Color(0xFF451A03), 4.2));
        }
        final cuerpoCabra = RRect.fromRectAndRadius(
          const Rect.fromLTWH(28, 41, 38, 20),
          const Radius.circular(10),
        );
        c.drawRRect(
          cuerpoCabra,
          _grad(const Rect.fromLTWH(28, 41, 38, 20), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(34, 52, 26, 8), _fill(const Color(0xFFFEF3C7)));
        c.drawRRect(cuerpoCabra, _stroke(const Color(0xFF451A03), 2.1));
        final cuernoC = Path()
          ..moveTo(61, 27)
          ..quadraticBezierTo(42, 6, 24, 22);
        c.drawPath(cuernoC, _stroke(const Color(0xFF292524), 4.5));
        c.drawCircle(
          const Offset(64, 34),
          10.5,
          _grad(const Rect.fromLTWH(53, 23, 22, 22), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawCircle(const Offset(64, 34), 10.5, _stroke(const Color(0xFF451A03), 2.0));
        _ojo(c, 67, 33, 2.4);
        break;

      case 'caballo-galope':
      case 'caballo-prado':
        // Caballo alazán anatómico: silueta orgánica en curvas Bézier, patas en 2 planos con articulaciones y cascos, crin al viento y lucero blanco
        _sombraSuelo(c, 50, 89, 34, 6.0);
        // Cola larga y ondulada en mechas
        final colaCab = Path()
          ..moveTo(22, 47)
          ..cubicTo(10, 46, 5, 58, 8, 75)
          ..cubicTo(13, 73, 17, 63, 20, 56)
          ..cubicTo(16, 64, 15, 72, 19, 77)
          ..cubicTo(24, 68, 25, 56, 24, 50)
          ..close();
        c.drawPath(
          colaCab,
          _grad(const Rect.fromLTWH(5, 46, 20, 32), const Color(0xFF451A03), const Color(0xFF1C1917)),
        );
        c.drawPath(colaCab, _stroke(const Color(0xFF0F172A), 2.0));
        // Patas traseras (plano lejano, tono más oscuro)
        for (final x in [24.0, 53.0]) {
          final pataLejana = Path()
            ..moveTo(x - 3, 58)
            ..quadraticBezierTo(x - 5, 70, x - 3, 83)
            ..lineTo(x + 4, 83)
            ..quadraticBezierTo(x + 3, 70, x + 5, 58)
            ..close();
          c.drawPath(pataLejana, _fill(const Color(0xFF78350F)));
          c.drawPath(pataLejana, _stroke(const Color(0xFF451A03), 1.9));
          final cascoLej = RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, 82, 8.5, 5.0), const Radius.circular(2));
          c.drawRRect(cascoLej, _fill(const Color(0xFF1C1917)));
          c.drawRRect(cascoLej, _stroke(const Color(0xFF0F172A), 1.5));
        }
        // Cuerpo musculoso unido orgánicamente al cuello esbelto
        final cuerpoCab = Path()
          ..moveTo(20, 52)
          ..cubicTo(18, 42, 30, 41, 44, 43)
          ..cubicTo(52, 44, 57, 34, 62, 20)
          ..lineTo(70, 21)
          ..cubicTo(72, 34, 69, 48, 65, 58)
          ..cubicTo(56, 65, 34, 65, 22, 60)
          ..close();
        c.drawPath(
          cuerpoCab,
          _grad(const Rect.fromLTWH(18, 20, 54, 46), const Color(0xFFEA580C), const Color(0xFF9A3412)),
        );
        // Brillo dorsal y vientre sombreado
        final brilloDorso = Path()
          ..moveTo(25, 46)
          ..quadraticBezierTo(40, 44, 54, 46)
          ..quadraticBezierTo(40, 50, 25, 49)
          ..close();
        c.drawPath(brilloDorso, _fill(const Color(0xFFFDBA74).withValues(alpha: 0.45)));
        c.drawPath(cuerpoCab, _stroke(const Color(0xFF451A03), 2.2));
        // Patas delanteras (primer plano con cuartilla blanca y casco)
        for (final x in [31.0, 60.0]) {
          final pataCercana = Path()
            ..moveTo(x - 3.5, 58)
            ..quadraticBezierTo(x - 2, 71, x - 3, 84)
            ..lineTo(x + 4.5, 84)
            ..quadraticBezierTo(x + 4, 71, x + 5.5, 58)
            ..close();
          c.drawPath(
            pataCercana,
            _grad(Rect.fromLTWH(x - 4, 58, 10, 26), const Color(0xFFD97706), const Color(0xFF92400E)),
          );
          c.drawRect(Rect.fromLTWH(x - 3, 78, 7.2, 6), _fill(const Color(0xFFFEF3C7)));
          c.drawPath(pataCercana, _stroke(const Color(0xFF451A03), 2.0));
          final cascoCer = RRect.fromRectAndRadius(Rect.fromLTWH(x - 3.8, 83, 8.8, 5.2), const Radius.circular(2));
          c.drawRRect(cascoCer, _fill(const Color(0xFF292524)));
          c.drawRRect(cascoCer, _stroke(const Color(0xFF0F172A), 1.6));
        }
        // Crin oscura escalonada a lo largo del cuello
        final crinCab = Path()
          ..moveTo(52, 43)
          ..quadraticBezierTo(51, 31, 61, 18)
          ..lineTo(65, 21)
          ..quadraticBezierTo(59, 33, 57, 44)
          ..close();
        c.drawPath(crinCab, _fill(const Color(0xFF292524)));
        c.drawPath(crinCab, _stroke(const Color(0xFF0F172A), 1.8));
        // Orejas erguidas
        for (final ox in [62.0, 67.0]) {
          final orejaCab = Path()
            ..moveTo(ox, 21)
            ..lineTo(ox + 2, 11)
            ..lineTo(ox + 6, 20)
            ..close();
          c.drawPath(orejaCab, _fill(const Color(0xFFB45309)));
          c.drawPath(orejaCab, _stroke(const Color(0xFF451A03), 1.8));
        }
        // Cabeza alargada con hocico aterciopelado y lucero blanco
        final cabezaCab = Path()
          ..moveTo(61, 20)
          ..quadraticBezierTo(73, 18, 84, 28)
          ..quadraticBezierTo(87, 33, 82, 37)
          ..quadraticBezierTo(73, 37, 65, 31)
          ..close();
        c.drawPath(
          cabezaCab,
          _grad(const Rect.fromLTWH(61, 18, 26, 20), const Color(0xFFEA580C), const Color(0xFF9A3412)),
        );
        final hocicoCab = Path()
          ..moveTo(77, 25)
          ..quadraticBezierTo(86, 28, 83, 36)
          ..quadraticBezierTo(78, 37, 75, 34)
          ..close();
        c.drawPath(hocicoCab, _fill(const Color(0xFFFEF3C7)));
        c.drawPath(cabezaCab, _stroke(const Color(0xFF451A03), 2.1));
        c.drawCircle(const Offset(81, 31), 1.8, _fill(const Color(0xFF1C1917)));
        _ojo(c, 69, 25, 2.6);
        break;

      // ==================== ANIMALES GRUPOS ====================
      case 'vertebrado':
      case 'grupo-vertebrado':
        // Emblema de radiografía con columna vertebral articulada, cráneo y costillas brillantes
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(10, 14, 80, 72), const Radius.circular(16)),
          _grad(const Rect.fromLTWH(10, 14, 80, 72), const Color(0xFF0F172A), const Color(0xFF1E293B)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(10, 14, 80, 72), const Radius.circular(16)),
          _stroke(const Color(0xFF38BDF8), 2.4),
        );
        c.drawLine(const Offset(18, 50), const Offset(68, 50), _stroke(const Color(0xFF38BDF8), 4.5));
        for (double x = 24; x <= 60; x += 9.0) {
          c.drawOval(
            Rect.fromCenter(center: Offset(x, 50), width: 6.5, height: 28),
            _stroke(const Color(0xFFBAE6FD), 2.2),
          );
          c.drawCircle(Offset(x, 50), 3.0, _fill(Colors.white));
        }
        c.drawOval(const Rect.fromLTWH(64, 39, 18, 22), _fill(const Color(0xFFE0F2FE)));
        c.drawOval(const Rect.fromLTWH(64, 39, 18, 22), _stroke(const Color(0xFF38BDF8), 2.0));
        c.drawCircle(const Offset(75, 47), 3.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'grupo-invertebrado':
      case 'artropodo':
      case 'inv-artropodo':
        // Emblema detallado de coraza de quitina segmentada y patas articuladas con bisagras visibles
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFF7ED), const Color(0xFFFED7AA)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFEA580C), 2.2));
        for (final sign in [-1.0, 1.0]) {
          for (final dy in [-10.0, 4.0]) {
            final pArt = Path()
              ..moveTo(50 + sign * 18, 46 + dy)
              ..lineTo(50 + sign * 33, 36 + dy)
              ..lineTo(50 + sign * 38, 60 + dy);
            c.drawPath(pArt, _stroke(const Color(0xFF7C2D12), 3.6));
            c.drawCircle(Offset(50 + sign * 33, 36 + dy), 3.2, _fill(const Color(0xFFFACC15)));
            c.drawCircle(Offset(50 + sign * 33, 36 + dy), 3.2, _stroke(const Color(0xFF7C2D12), 1.5));
          }
        }
        final escudoQuitina = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(74, 24, 70, 60)
          ..quadraticBezierTo(50, 82, 30, 60)
          ..quadraticBezierTo(26, 24, 50, 18)
          ..close();
        c.drawPath(
          escudoQuitina,
          _grad(const Rect.fromLTWH(26, 18, 48, 64), const Color(0xFFFB923C), const Color(0xFFC2410C)),
        );
        c.drawPath(escudoQuitina, _stroke(const Color(0xFF7C2D12), 2.2));
        c.drawLine(const Offset(33, 38), const Offset(67, 38), _stroke(const Color(0xFFFEF3C7), 2.2));
        c.drawLine(const Offset(31, 52), const Offset(69, 52), _stroke(const Color(0xFFFEF3C7), 2.2));
        break;

      case 'cangrejo-rio':
      case 'cangrejo-playa':
        // Cangrejo detallado con caparazón festoneado, 8 patas marchadoras articuladas, 2 grandes pinzas dentadas y ojos pedunculados
        _sombraSuelo(c, 50, 85, 36, 6.5);
        // 4 pares de patas marchadoras articuladas con rodilla marcada
        for (final sign in [-1.0, 1.0]) {
          for (int i = 0; i < 4; i++) {
            final yBase = 48.0 + i * 6.5;
            final xKnee = 50 + sign * (30 + (2 - i) * 3);
            final yKnee = yBase - 5 + i * 2;
            final xTip = 50 + sign * (40 - i * 2);
            final yTip = yBase + 11;
            final pataCang = Path()
              ..moveTo(50 + sign * 20, yBase)
              ..lineTo(xKnee, yKnee)
              ..lineTo(xTip, yTip);
            c.drawPath(pataCang, _stroke(const Color(0xFF7F1D1D), 5.2));
            c.drawPath(pataCang, _stroke(const Color(0xFFDC2626), 3.0));
            c.drawCircle(Offset(xKnee, yKnee), 2.3, _fill(const Color(0xFFFCA5A5)));
          }
        }
        // Brazos quelípedos y grandes pinzas abiertas en tenaza
        for (final sign in [-1.0, 1.0]) {
          final brazoPinza = Path()
            ..moveTo(50 + sign * 16, 42)
            ..quadraticBezierTo(50 + sign * 30, 32, 50 + sign * 26, 22);
          c.drawPath(brazoPinza, _stroke(const Color(0xFF7F1D1D), 6.5));
          c.drawPath(brazoPinza, _stroke(const Color(0xFFEF4444), 4.0));
          final pinza = Path()
            ..moveTo(50 + sign * 26, 26)
            ..cubicTo(50 + sign * 38, 22, 50 + sign * 38, 9, 50 + sign * 25, 11)
            ..lineTo(50 + sign * 27, 18)
            ..lineTo(50 + sign * 20, 13)
            ..cubicTo(50 + sign * 15, 17, 50 + sign * 18, 26, 50 + sign * 26, 26)
            ..close();
          c.drawPath(
            pinza,
            _grad(Rect.fromLTWH(50 + sign * 18 - 10, 9, 26, 18), const Color(0xFFF87171), const Color(0xFFB91C1C)),
          );
          c.drawPath(pinza, _stroke(const Color(0xFF7F1D1D), 2.0));
        }
        // Caparazón ancho esculpido con relieves branquiales
        final caparazonCang = Path()
          ..moveTo(23, 52)
          ..cubicTo(20, 36, 36, 33, 50, 34)
          ..cubicTo(64, 33, 80, 36, 77, 52)
          ..cubicTo(74, 69, 62, 74, 50, 74)
          ..cubicTo(38, 74, 26, 69, 23, 52)
          ..close();
        c.drawPath(
          caparazonCang,
          _grad(const Rect.fromLTWH(21, 33, 58, 42), const Color(0xFFFB7185), const Color(0xFFB91C1C)),
        );
        c.drawOval(
          const Rect.fromLTWH(32, 40, 22, 10),
          _fill(Colors.white.withValues(alpha: 0.25)),
        );
        c.drawPath(caparazonCang, _stroke(const Color(0xFF7F1D1D), 2.3));
        // Surcos anatómicos y sonrisa
        c.drawArc(const Rect.fromLTWH(38, 52, 24, 14), 0.2, math.pi - 0.4, false, _stroke(const Color(0xFF7F1D1D), 2.0));
        // Ojos pedunculados sobresaliendo del borde frontal
        for (final ox in [41.0, 59.0]) {
          c.drawLine(Offset(ox, 36), Offset(ox, 28), _stroke(const Color(0xFF991B1B), 3.6));
          _ojo(c, ox, 27, 3.2);
        }
        break;

      case 'escarabajo-corteza':
        // Escarabajo ciervo detallado: élitros abombados de quitina caoba, pronoto esculpido, 6 patas con tarsos y grandes mandíbulas ramificadas
        _sombraSuelo(c, 50, 86, 28, 6.0);
        // 3 pares de patas articuladas con fémur, tibia y tarso
        for (final sign in [-1.0, 1.0]) {
          for (final (y0, yKnee, yTip) in [(42.0, 34.0, 26.0), (54.0, 52.0, 58.0), (66.0, 72.0, 82.0)]) {
            final pataEsc = Path()
              ..moveTo(50 + sign * 15, y0)
              ..lineTo(50 + sign * 29, yKnee)
              ..lineTo(50 + sign * 35, yTip);
            c.drawPath(pataEsc, _stroke(const Color(0xFF1C1917), 4.2));
            c.drawPath(pataEsc, _stroke(const Color(0xFF78350F), 2.2));
            c.drawCircle(Offset(50 + sign * 29, yKnee), 2.0, _fill(const Color(0xFFD97706)));
          }
        }
        // Grandes mandíbulas de ciervo volante con puntas internas
        for (final sign in [-1.0, 1.0]) {
          final mandEsc = Path()
            ..moveTo(50 + sign * 6, 23)
            ..cubicTo(50 + sign * 20, 18, 50 + sign * 22, 8, 50 + sign * 10, 5)
            ..lineTo(50 + sign * 8, 9)
            ..lineTo(50 + sign * 13, 12)
            ..lineTo(50 + sign * 8, 15)
            ..quadraticBezierTo(50 + sign * 12, 19, 50 + sign * 4, 22)
            ..close();
          c.drawPath(
            mandEsc,
            _grad(const Rect.fromLTWH(28, 5, 44, 20), const Color(0xFF92400E), const Color(0xFF451A03)),
          );
          c.drawPath(mandEsc, _stroke(const Color(0xFF1C1917), 1.9));
          // Antena acodada
          c.drawLine(Offset(50 + sign * 10, 24), Offset(50 + sign * 22, 19), _stroke(const Color(0xFF1C1917), 2.0));
        }
        // Cabeza y pronoto torácico ancho
        final pronoto = RRect.fromRectAndRadius(
          const Rect.fromLTWH(33, 27, 34, 16),
          const Radius.circular(7),
        );
        c.drawRRect(
          pronoto,
          _grad(const Rect.fromLTWH(33, 27, 34, 16), const Color(0xFF57534E), const Color(0xFF1C1917)),
        );
        c.drawRRect(pronoto, _stroke(const Color(0xFF0F172A), 2.1));
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(38, 19, 24, 11), const Radius.circular(5)),
          _fill(const Color(0xFF292524)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(38, 19, 24, 11), const Radius.circular(5)),
          _stroke(const Color(0xFF0F172A), 2.0),
        );
        _ojo(c, 41, 24, 2.2);
        _ojo(c, 59, 24, 2.2);
        // Abdomen cubierto por élitros brillantes con escudete triangular y sutura central
        final elitro = RRect.fromRectAndCorners(
          const Rect.fromLTWH(31, 41, 38, 41),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
          bottomLeft: const Radius.circular(20),
          bottomRight: const Radius.circular(20),
        );
        c.drawRRect(
          elitro,
          _grad(const Rect.fromLTWH(31, 41, 38, 41), const Color(0xFFD97706), const Color(0xFF451A03)),
        );
        c.drawOval(
          const Rect.fromLTWH(36, 46, 10, 24),
          _fill(Colors.white.withValues(alpha: 0.25)),
        );
        c.drawRRect(elitro, _stroke(const Color(0xFF1C1917), 2.2));
        final escudete = Path()
          ..moveTo(45, 41)
          ..lineTo(55, 41)
          ..lineTo(50, 48)
          ..close();
        c.drawPath(escudete, _fill(const Color(0xFF1C1917)));
        c.drawLine(const Offset(50, 47), const Offset(50, 81), _stroke(const Color(0xFF1C1917), 2.2));
        break;

      case 'vert-ave':
        // Emblema detallado de pluma de vuelo con raquis y barbas suaves
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        final pluma = Path()
          ..moveTo(22, 76)
          ..quadraticBezierTo(28, 32, 76, 22)
          ..quadraticBezierTo(66, 66, 22, 76)
          ..close();
        c.drawPath(
          pluma,
          _grad(const Rect.fromLTWH(22, 22, 54, 54), const Color(0xFF38BDF8), const Color(0xFF0284C7)),
        );
        c.drawPath(pluma, _stroke(const Color(0xFF0C4A6E), 2.2));
        c.drawLine(const Offset(18, 80), const Offset(72, 26), _stroke(Colors.white, 3.0));
        break;

      case 'ciguena-nido':
        // Cigüeña blanca detallada: largas patas rojas zancudas, cuello esbelto en S, plumaje blanco con rémiges negras y largo pico rojo
        _sombraSuelo(c, 48, 90, 26, 5.0);
        // Patas largas rojas con articulación tibial y dedos
        for (final (xTop, xKnee, xFoot) in [(41.0, 39.0, 37.0), (50.0, 52.0, 54.0)]) {
          final pataCig = Path()
            ..moveTo(xTop, 60)
            ..lineTo(xKnee, 74)
            ..lineTo(xFoot, 88);
          c.drawPath(pataCig, _stroke(const Color(0xFFDC2626), 3.0));
          c.drawCircle(Offset(xKnee, 74), 2.0, _fill(const Color(0xFFEF4444)));
          c.drawLine(Offset(xFoot - 4, 88), Offset(xFoot + 6, 88), _stroke(const Color(0xFFDC2626), 2.4));
        }
        // Cuerpo estilizado y cuello largo en S
        final cuerpoCig = Path()
          ..moveTo(16, 54)
          ..cubicTo(20, 40, 42, 38, 56, 44)
          ..cubicTo(60, 34, 56, 24, 60, 16)
          ..cubicTo(65, 12, 72, 14, 71, 22)
          ..cubicTo(68, 30, 69, 44, 64, 56)
          ..cubicTo(52, 64, 30, 62, 16, 54)
          ..close();
        c.drawPath(
          cuerpoCig,
          _grad(const Rect.fromLTWH(16, 12, 56, 52), Colors.white, const Color(0xFFE2E8F0)),
        );
        c.drawPath(cuerpoCig, _stroke(const Color(0xFF1E293B), 2.1));
        // Ala plegada bicolor con plumas remeras negras escalonadas
        final alaCig = Path()
          ..moveTo(28, 45)
          ..cubicTo(42, 42, 54, 46, 56, 54)
          ..lineTo(14, 58)
          ..cubicTo(16, 50, 22, 46, 28, 45)
          ..close();
        c.drawPath(
          alaCig,
          _grad(const Rect.fromLTWH(14, 42, 42, 16), const Color(0xFF334155), const Color(0xFF0F172A)),
        );
        c.drawPath(alaCig, _stroke(const Color(0xFF0F172A), 1.9));
        // Pico largo cónico rojo intenso
        final picoCig = Path()
          ..moveTo(70, 17)
          ..lineTo(94, 22)
          ..lineTo(70, 24)
          ..close();
        c.drawPath(
          picoCig,
          _grad(const Rect.fromLTWH(70, 17, 24, 7), const Color(0xFFEF4444), const Color(0xFFB91C1C)),
        );
        c.drawPath(picoCig, _stroke(const Color(0xFF7F1D1D), 1.8));
        _ojo(c, 65, 19, 2.3);
        break;

      case 'gorrion-rama':
        // Gorrión común detallado posado en rama: píleo castaño, babero negro, pecho crema esponjoso, ala listada y pico granívoro cónico
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(14, 80, 72, 6.5), const Radius.circular(3.2)),
          _grad(const Rect.fromLTWH(14, 80, 72, 6.5), const Color(0xFF92400E), const Color(0xFF451A03)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(14, 80, 72, 6.5), const Radius.circular(3.2)),
          _stroke(const Color(0xFF292524), 1.9),
        );
        // Hoja brotando en la rama
        final hojaRama = Path()
          ..moveTo(22, 80)
          ..quadraticBezierTo(12, 70, 18, 62)
          ..quadraticBezierTo(28, 68, 22, 80)
          ..close();
        c.drawPath(hojaRama, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaRama, _stroke(const Color(0xFF14532D), 1.7));
        // Cola ahorquillada parda
        final colaGor = Path()
          ..moveTo(28, 56)
          ..lineTo(10, 64)
          ..lineTo(14, 71)
          ..lineTo(32, 63)
          ..close();
        c.drawPath(colaGor, _fill(const Color(0xFF78350F)));
        c.drawPath(colaGor, _stroke(const Color(0xFF451A03), 1.9));
        // Patitas agarrando la rama
        c.drawLine(const Offset(45, 68), const Offset(43, 81), _stroke(const Color(0xFFD97706), 2.8));
        c.drawLine(const Offset(55, 68), const Offset(57, 81), _stroke(const Color(0xFFD97706), 2.8));
        // Cuerpo rechoncho con vientre crema y dorso pardo cálido
        final cuerpoGor = Path()
          ..moveTo(25, 54)
          ..cubicTo(26, 40, 44, 38, 56, 42)
          ..cubicTo(68, 46, 68, 66, 52, 70)
          ..cubicTo(38, 72, 26, 66, 25, 54)
          ..close();
        c.drawPath(
          cuerpoGor,
          _grad(const Rect.fromLTWH(25, 38, 44, 34), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(38, 49, 26, 20), _fill(const Color(0xFFFEF3C7)));
        c.drawPath(cuerpoGor, _stroke(const Color(0xFF451A03), 2.1));
        // Ala plegada con franja alar blanca y plumas escalonadas
        final alaGor = Path()
          ..moveTo(31, 46)
          ..quadraticBezierTo(49, 44, 53, 57)
          ..quadraticBezierTo(38, 63, 28, 56)
          ..close();
        c.drawPath(
          alaGor,
          _grad(const Rect.fromLTWH(28, 44, 26, 19), const Color(0xFF92400E), const Color(0xFF451A03)),
        );
        c.drawLine(const Offset(34, 51), const Offset(48, 53), _stroke(const Color(0xFFFEF3C7), 2.4));
        c.drawPath(alaGor, _stroke(const Color(0xFF292524), 1.9));
        // Cabeza con píleo castaño, mejilla clara y babero negro
        c.drawCircle(
          const Offset(59, 36),
          12.5,
          _grad(const Rect.fromLTWH(46, 23, 26, 26), const Color(0xFFB45309), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(53, 35, 11, 8), _fill(const Color(0xFFF8FAFC)));
        final babero = Path()
          ..moveTo(64, 41)
          ..quadraticBezierTo(70, 48, 62, 53)
          ..quadraticBezierTo(56, 48, 64, 41)
          ..close();
        c.drawPath(babero, _fill(const Color(0xFF1E293B)));
        c.drawCircle(const Offset(59, 36), 12.5, _stroke(const Color(0xFF451A03), 2.1));
        final picoGor = Path()
          ..moveTo(69, 33)
          ..lineTo(81, 37)
          ..lineTo(69, 41)
          ..close();
        c.drawPath(picoGor, _fill(const Color(0xFF334155)));
        c.drawPath(picoGor, _stroke(const Color(0xFF0F172A), 1.8));
        _ojo(c, 62, 33, 2.5);
        break;

      case 'vert-pez':
        // Emblema detallado de escamas imbricadas, aleta caudal y arcos branquiales
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        for (final cx in [36.0, 53.0, 70.0]) {
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, 40), width: 18, height: 20),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF0369A1), 3.0),
          );
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, 60), width: 18, height: 20),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF0369A1), 3.0),
          );
        }
        c.drawArc(const Rect.fromLTWH(16, 30, 12, 40), -math.pi * 0.5, math.pi, false, _stroke(const Color(0xFFEF4444), 3.8));
        break;

      case 'sardina-banco':
      case 'atun-oceano':
        // Pez pelágico hidrodinámico: aleta caudal en media luna, dorsal falciforme, dorso azul metálico, vientre plateado, línea lateral y opérculo
        final colaPez = Path()
          ..moveTo(25, 50)
          ..cubicTo(16, 42, 10, 32, 7, 27)
          ..quadraticBezierTo(16, 44, 16, 50)
          ..quadraticBezierTo(16, 56, 7, 73)
          ..cubicTo(10, 68, 16, 58, 25, 50)
          ..close();
        c.drawPath(
          colaPez,
          _grad(const Rect.fromLTWH(7, 27, 18, 46), const Color(0xFF0284C7), const Color(0xFF0C4A6E)),
        );
        c.drawPath(colaPez, _stroke(const Color(0xFF0F172A), 2.0));
        // Aletas dorsal y ventral con radios
        final aletaDorsal = Path()
          ..moveTo(40, 36)
          ..quadraticBezierTo(45, 19, 56, 22)
          ..quadraticBezierTo(54, 30, 60, 36)
          ..close();
        c.drawPath(aletaDorsal, _fill(const Color(0xFF0284C7)));
        c.drawPath(aletaDorsal, _stroke(const Color(0xFF0F172A), 1.9));
        final aletaVentral = Path()
          ..moveTo(44, 63)
          ..lineTo(38, 74)
          ..lineTo(52, 64)
          ..close();
        c.drawPath(aletaVentral, _fill(const Color(0xFF38BDF8)));
        c.drawPath(aletaVentral, _stroke(const Color(0xFF0F172A), 1.8));
        // Cuerpo fusiforme en doble capa (dorso azul profundo + flanco plateado)
        final cuerpoPez = Path()
          ..moveTo(22, 50)
          ..cubicTo(30, 31, 64, 30, 88, 50)
          ..cubicTo(64, 70, 30, 69, 22, 50)
          ..close();
        c.drawPath(
          cuerpoPez,
          _grad(const Rect.fromLTWH(22, 32, 66, 36), const Color(0xFF0284C7), const Color(0xFFE0F2FE)),
        );
        final vientrePez = Path()
          ..moveTo(24, 51)
          ..quadraticBezierTo(55, 47, 86, 51)
          ..cubicTo(64, 69, 32, 68, 24, 51)
          ..close();
        c.drawPath(vientrePez, _fill(const Color(0xFFF8FAFC).withValues(alpha: 0.78)));
        c.drawPath(cuerpoPez, _stroke(const Color(0xFF0C4A6E), 2.2));
        // Línea lateral, opérculo branquial y aleta pectoral
        c.drawArc(const Rect.fromLTWH(61, 38, 10, 24), math.pi * 0.5, math.pi, false, _stroke(const Color(0xFF0369A1), 2.4));
        final aletaPec = Path()
          ..moveTo(60, 53)
          ..lineTo(48, 59)
          ..lineTo(53, 50)
          ..close();
        c.drawPath(aletaPec, _fill(const Color(0xFF38BDF8)));
        c.drawPath(aletaPec, _stroke(const Color(0xFF0C4A6E), 1.7));
        _ojo(c, 75, 46, 2.8);
        break;

      case 'salmon-rio':
      case 'trucha-arroyo':
        // Salmón / trucha de río detallado: dorso verdoso moteado, franja lateral asalmonada, aleta adiposa y ondas de corriente fluvial
        c.drawArc(const Rect.fromLTWH(14, 76, 72, 10), 0, math.pi, false, _stroke(const Color(0xFF38BDF8), 2.6));
        final colaSal = Path()
          ..moveTo(24, 49)
          ..lineTo(8, 33)
          ..lineTo(14, 49)
          ..lineTo(8, 65)
          ..close();
        c.drawPath(colaSal, _fill(const Color(0xFF0F766E)));
        c.drawPath(colaSal, _stroke(const Color(0xFF134E4A), 2.0));
        final dorsalSal = Path()
          ..moveTo(42, 35)
          ..lineTo(48, 22)
          ..lineTo(58, 35)
          ..close();
        c.drawPath(dorsalSal, _fill(const Color(0xFF14B8A6)));
        c.drawPath(dorsalSal, _stroke(const Color(0xFF134E4A), 1.9));
        final cuerpoSalm = Path()
          ..moveTo(21, 49)
          ..cubicTo(30, 30, 64, 30, 88, 49)
          ..cubicTo(64, 68, 30, 68, 21, 49)
          ..close();
        c.drawPath(
          cuerpoSalm,
          _grad(const Rect.fromLTWH(21, 31, 67, 36), const Color(0xFF0D9488), const Color(0xFFFEF2F2)),
        );
        // Franja lateral asalmonada / coral y motas oscuras
        final franjaCoral = Path()
          ..moveTo(25, 49)
          ..quadraticBezierTo(55, 45, 84, 49)
          ..quadraticBezierTo(55, 54, 25, 50)
          ..close();
        c.drawPath(franjaCoral, _fill(const Color(0xFFFB7185).withValues(alpha: 0.75)));
        for (final p in [
          const Offset(36, 42),
          const Offset(46, 40),
          const Offset(56, 41),
          const Offset(65, 43),
        ]) {
          c.drawCircle(p, 1.6, _fill(const Color(0xFF134E4A)));
        }
        c.drawPath(cuerpoSalm, _stroke(const Color(0xFF134E4A), 2.2));
        c.drawArc(const Rect.fromLTWH(62, 37, 10, 24), math.pi * 0.5, math.pi, false, _stroke(const Color(0xFF0F766E), 2.4));
        _ojo(c, 75, 45, 2.7);
        break;

      case 'caballito-mar':
        // Caballito de mar detallado: coronilla, hocico tubular, placas anulares dérmicas, aleta dorsal en abanico y cola prensil en espiral
        // Aleta dorsal traslúcida con radios
        final aletaCab = Path()
          ..moveTo(39, 41)
          ..cubicTo(22, 36, 20, 56, 39, 55)
          ..close();
        c.drawPath(aletaCab, _fill(const Color(0xFFFEF08A)));
        c.drawPath(aletaCab, _stroke(const Color(0xFFB45309), 1.8));
        c.drawLine(const Offset(38, 45), const Offset(26, 44), _stroke(const Color(0xFFD97706), 1.4));
        c.drawLine(const Offset(38, 50), const Offset(26, 51), _stroke(const Color(0xFFD97706), 1.4));
        // Cuerpo curvado en S y cola prensil enrollada
        final cuerpoCabM = Path()
          ..moveTo(48, 26)
          ..cubicTo(34, 34, 32, 54, 46, 64)
          ..cubicTo(56, 72, 52, 86, 41, 86)
          ..cubicTo(32, 86, 31, 75, 39, 73)
          ..cubicTo(45, 72, 46, 78, 41, 79)
          ..cubicTo(46, 79, 47, 71, 39, 68)
          ..cubicTo(54, 62, 62, 44, 54, 29)
          ..close();
        c.drawPath(
          cuerpoCabM,
          _grad(const Rect.fromLTWH(31, 26, 31, 60), const Color(0xFFFBBF24), const Color(0xFFD97706)),
        );
        c.drawPath(cuerpoCabM, _stroke(const Color(0xFF78350F), 2.1));
        // Anillos óseos transversales en el tronco
        for (final y in [36.0, 43.0, 50.0, 57.0]) {
          c.drawLine(Offset(38, y), Offset(54, y + 1), _stroke(const Color(0xFF92400E), 1.7));
        }
        // Cabeza equina con coronilla superior y hocico tubular
        final cabHip = Path()
          ..moveTo(44, 26)
          ..lineTo(45, 13)
          ..lineTo(50, 17)
          ..lineTo(55, 12)
          ..lineTo(58, 18)
          ..lineTo(75, 20)
          ..lineTo(75, 26)
          ..lineTo(58, 27)
          ..close();
        c.drawPath(
          cabHip,
          _grad(const Rect.fromLTWH(44, 12, 31, 16), const Color(0xFFFDE047), const Color(0xFFD97706)),
        );
        c.drawPath(cabHip, _stroke(const Color(0xFF78350F), 2.0));
        _ojo(c, 53, 21, 2.3);
        break;

      case 'pulpo-roca':
        _delegarAnimalDetallado(c, 'pulpo');
        break;

      case 'mariposa-flor':
        _delegarAnimalDetallado(c, 'mariposa');
        break;

      case 'vert-mamifero-ave':
      case 'vert-mamifero':
        // Emblema detallado de mamífero/ave de sangre caliente: gota de leche materna y pelaje cálido
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFD97706), 2.2));
        final gotaLeche = Path()
          ..moveTo(36, 22)
          ..quadraticBezierTo(54, 48, 49, 68)
          ..quadraticBezierTo(36, 81, 23, 68)
          ..quadraticBezierTo(18, 48, 36, 22)
          ..close();
        c.drawPath(gotaLeche, _fill(Colors.white));
        c.drawPath(gotaLeche, _stroke(const Color(0xFFB45309), 2.3));
        for (final x in [57.0, 67.0, 76.0]) {
          c.drawLine(Offset(x, 72), Offset(x + 4, 28), _stroke(const Color(0xFF92400E), 3.4));
        }
        break;

      case 'murcielago-cueva':
      case 'murcielago-noche':
        // Murciélago detallado en vuelo: patagio festoneado con falanges alares visibles, pulgar con uña, pelaje suave, pies prensiles y grandes orejas
        for (final sign in [-1.0, 1.0]) {
          final ala = Path()
            ..moveTo(50 + sign * 10, 44)
            ..lineTo(50 + sign * 26, 26)
            ..lineTo(50 + sign * 46, 30)
            ..quadraticBezierTo(50 + sign * 40, 44, 50 + sign * 39, 56)
            ..quadraticBezierTo(50 + sign * 30, 50, 50 + sign * 25, 62)
            ..quadraticBezierTo(50 + sign * 18, 56, 50 + sign * 10, 64)
            ..close();
          c.drawPath(
            ala,
            _grad(const Rect.fromLTWH(4, 24, 92, 42), const Color(0xFF475569), const Color(0xFF1E293B)),
          );
          c.drawPath(ala, _stroke(const Color(0xFF0F172A), 2.1));
          // Huesos largos de los dedos sosteniendo la membrana de piel
          c.drawLine(Offset(50 + sign * 26, 26), Offset(50 + sign * 26, 21), _stroke(const Color(0xFFCBD5E1), 2.0));
          c.drawLine(Offset(50 + sign * 26, 26), Offset(50 + sign * 39, 55), _stroke(const Color(0xFF94A3B8), 1.8));
          c.drawLine(Offset(50 + sign * 26, 26), Offset(50 + sign * 25, 61), _stroke(const Color(0xFF94A3B8), 1.8));
          // Patitas inferiores
          c.drawLine(Offset(50 + sign * 6, 66), Offset(50 + sign * 8, 76), _stroke(const Color(0xFF334155), 2.4));
        }
        // Cuerpo peludo marrón/grisáceo con pecho afelpado
        c.drawOval(
          const Rect.fromLTWH(37, 38, 26, 31),
          _grad(const Rect.fromLTWH(37, 38, 26, 31), const Color(0xFF64748B), const Color(0xFF334155)),
        );
        c.drawOval(const Rect.fromLTWH(42, 44, 16, 18), _fill(const Color(0xFF94A3B8).withValues(alpha: 0.45)));
        c.drawOval(const Rect.fromLTWH(37, 38, 26, 31), _stroke(const Color(0xFF0F172A), 2.1));
        // Grandes orejas de ecolocalización
        for (final sign in [-1.0, 1.0]) {
          final orejaMur = Path()
            ..moveTo(50 + sign * 4, 29)
            ..quadraticBezierTo(50 + sign * 16, 12, 50 + sign * 13, 33)
            ..close();
          c.drawPath(orejaMur, _fill(const Color(0xFF334155)));
          c.drawPath(orejaMur, _stroke(const Color(0xFF0F172A), 1.9));
          c.drawOval(
            Rect.fromCenter(center: Offset(50 + sign * 9, 25), width: 4.5, height: 10),
            _fill(const Color(0xFFFDA4AF)),
          );
        }
        // Cabeza redondeada, nariz de herradura y colmillitos
        c.drawCircle(
          const Offset(50, 35),
          11.0,
          _grad(const Rect.fromLTWH(39, 24, 22, 22), const Color(0xFF64748B), const Color(0xFF334155)),
        );
        c.drawCircle(const Offset(50, 35), 11.0, _stroke(const Color(0xFF0F172A), 2.0));
        _ojo(c, 45, 34, 2.3);
        _ojo(c, 55, 34, 2.3);
        c.drawOval(const Rect.fromLTWH(47, 37, 6, 4.5), _fill(const Color(0xFFFDA4AF)));
        break;

      case 'vert-reptil-anfibio':
      case 'vert-reptil':
        // Emblema detallado de mosaico de escamas epidérmicas verdes
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFECFDF5), const Color(0xFFBBF7D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF16A34A), 2.2));
        for (final pos in [
          const Offset(34, 40),
          const Offset(50, 40),
          const Offset(66, 40),
          const Offset(42, 58),
          const Offset(58, 58),
        ]) {
          final escama = Path()
            ..moveTo(pos.dx, pos.dy - 11)
            ..lineTo(pos.dx + 10, pos.dy)
            ..lineTo(pos.dx, pos.dy + 11)
            ..lineTo(pos.dx - 10, pos.dy)
            ..close();
          c.drawPath(
            escama,
            _grad(Rect.fromCenter(center: pos, width: 20, height: 22), const Color(0xFF4ADE80), const Color(0xFF15803D)),
          );
          c.drawPath(escama, _stroke(const Color(0xFF14532D), 2.0));
        }
        break;

      case 'lagartija-sol':
      case 'lagartija-muro':
        // Lagartija ibérica tomando el sol sobre piedra cálida: cuerpo escamoso verde esmeralda, 4 patas con deditos largos y cola larga afilada
        // Piedra soleada de apoyo
        final rocaSol = Path()
          ..moveTo(12, 84)
          ..quadraticBezierTo(20, 66, 52, 68)
          ..quadraticBezierTo(82, 70, 88, 84)
          ..close();
        c.drawPath(
          rocaSol,
          _grad(const Rect.fromLTWH(12, 66, 76, 18), const Color(0xFFE7E5E4), const Color(0xFFA8A29E)),
        );
        c.drawPath(rocaSol, _stroke(const Color(0xFF57534E), 2.0));
        // Patas traseras y delanteras con rodilla y dedos extendidos
        for (final (x0, y0, x1, y1, x2, y2) in [
          (34.0, 58.0, 26.0, 68.0, 31.0, 76.0),
          (42.0, 52.0, 35.0, 42.0, 42.0, 38.0),
          (58.0, 55.0, 54.0, 67.0, 62.0, 74.0),
          (62.0, 47.0, 56.0, 37.0, 64.0, 34.0),
        ]) {
          final pataLag = Path()
            ..moveTo(x0, y0)
            ..lineTo(x1, y1)
            ..lineTo(x2, y2);
          c.drawPath(pataLag, _stroke(const Color(0xFF14532D), 4.4));
          c.drawPath(pataLag, _stroke(const Color(0xFF22C55E), 2.4));
        }
        // Cola larga curvada y cuerpo fusiforme escamoso
        final cuerpoLag = Path()
          ..moveTo(10, 74)
          ..cubicTo(12, 54, 24, 52, 42, 49)
          ..cubicTo(54, 47, 64, 42, 72, 39)
          ..cubicTo(72, 46, 60, 56, 44, 59)
          ..cubicTo(28, 61, 18, 62, 10, 74)
          ..close();
        c.drawPath(
          cuerpoLag,
          _grad(const Rect.fromLTWH(10, 39, 64, 36), const Color(0xFF4ADE80), const Color(0xFF15803D)),
        );
        c.drawPath(cuerpoLag, _stroke(const Color(0xFF14532D), 2.1));
        // Escamas dorsales y banda lateral ocelada
        for (final (sx, sy) in [(36.0, 53.0), (45.0, 51.0), (54.0, 49.0), (62.0, 46.0)]) {
          c.drawCircle(Offset(sx, sy), 1.8, _fill(const Color(0xFFFEF08A)));
        }
        // Cabeza triangular de reptil con placas cefálicas
        final cabLag = Path()
          ..moveTo(66, 39)
          ..quadraticBezierTo(78, 35, 88, 41)
          ..quadraticBezierTo(82, 50, 68, 49)
          ..close();
        c.drawPath(
          cabLag,
          _grad(const Rect.fromLTWH(66, 35, 22, 15), const Color(0xFF4ADE80), const Color(0xFF16A34A)),
        );
        c.drawPath(cabLag, _stroke(const Color(0xFF14532D), 2.0));
        _ojo(c, 76, 41, 2.3);
        break;

      case 'salamandra-musgo':
      case 'triton-charca':
        // Salamandra común / tritón jaspeado: piel húmeda brillante con manchas gualdas/naranjas, 4 patas sin uñas y cresta dorsal en el tritón
        _sombraSuelo(c, 50, 84, 35, 6.0);
        final esTriton = id == 'triton-charca';
        if (esTriton) {
          // Cresta dorsal ondulada característica del tritón en época acuática
          final cresta = Path()
            ..moveTo(22, 62)
            ..quadraticBezierTo(34, 40, 46, 46)
            ..quadraticBezierTo(56, 34, 66, 38)
            ..lineTo(44, 56)
            ..close();
          c.drawPath(cresta, _fill(const Color(0xFFF59E0B).withValues(alpha: 0.85)));
          c.drawPath(cresta, _stroke(const Color(0xFF78350F), 1.7));
        }
        // 4 patas anfibias articuladas
        for (final (x0, y0, x1, y1) in [
          (34.0, 58.0, 24.0, 46.0),
          (40.0, 63.0, 48.0, 77.0),
          (56.0, 45.0, 48.0, 31.0),
          (62.0, 50.0, 72.0, 65.0),
        ]) {
          c.drawLine(Offset(x0, y0), Offset(x1, y1), _stroke(const Color(0xFF0F172A), 6.0));
          c.drawLine(Offset(x0, y0), Offset(x1, y1), _stroke(const Color(0xFF334155), 3.4));
          c.drawCircle(Offset(x1, y1), 2.5, _fill(const Color(0xFFFACC15)));
        }
        // Cuerpo sinuoso en S con brillo húmedo
        final cuerpoAnf = Path()
          ..moveTo(12, 75)
          ..cubicTo(18, 60, 32, 52, 48, 46)
          ..cubicTo(58, 42, 66, 36, 72, 33)
          ..cubicTo(76, 40, 66, 50, 52, 56)
          ..cubicTo(36, 63, 24, 69, 12, 75)
          ..close();
        c.drawPath(
          cuerpoAnf,
          _grad(const Rect.fromLTWH(12, 33, 64, 42), const Color(0xFF334155), const Color(0xFF0F172A)),
        );
        c.drawPath(cuerpoAnf, _stroke(const Color(0xFF020617), 2.1));
        // Cabeza redondeada de anfibio con ojos saltones
        c.drawOval(
          const Rect.fromLTWH(64, 25, 21, 17),
          _grad(const Rect.fromLTWH(64, 25, 21, 17), const Color(0xFF334155), const Color(0xFF0F172A)),
        );
        c.drawOval(const Rect.fromLTWH(64, 25, 21, 17), _stroke(const Color(0xFF020617), 2.0));
        // Manchas amarillas intensas y línea de brillo mucoso
        for (final (mx, my, mw, mh) in [
          (25.0, 64.0, 7.0, 4.5),
          (37.0, 56.0, 8.5, 5.5),
          (50.0, 49.0, 9.0, 5.5),
          (62.0, 41.0, 8.0, 5.0),
          (70.0, 33.0, 6.5, 4.5),
        ]) {
          c.drawOval(Rect.fromCenter(center: Offset(mx, my), width: mw, height: mh), _fill(const Color(0xFFFACC15)));
        }
        c.drawLine(const Offset(30, 58), const Offset(58, 43), _stroke(Colors.white.withValues(alpha: 0.45), 1.8));
        _ojo(c, 77, 30, 2.7);
        break;

      case 'anfibio':
      case 'vert-anfibio':
        // Emblema de metamorfosis y gotas de agua sobre hoja húmeda
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBBF7D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        c.drawCircle(const Offset(34, 38), 9, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(34, 38), 9, _stroke(const Color(0xFF0369A1), 2.0));
        c.drawCircle(const Offset(66, 38), 9, _fill(const Color(0xFF22C55E)));
        c.drawCircle(const Offset(66, 38), 9, _stroke(const Color(0xFF15803D), 2.0));
        c.drawArc(const Rect.fromLTWH(26, 36, 48, 34), 0, math.pi, false, _stroke(const Color(0xFF0284C7), 3.5));
        break;

      case 'renacuajo-charca':
        _delegarAnimalDetallado(c, 'renacuajo');
        break;

      case 'rana-charca':
        _delegarAnimalDetallado(c, 'rana');
        break;

      case 'saltamontes-prado':
        // Saltamontes detallado con fémures traseros saltadores, tórax verde en capas y antenas
        _sombraSuelo(c, 50, 86, 32, 5.5);
        // Gran pata trasera saltadora
        final musloSalt = Path()
          ..moveTo(42, 56)
          ..lineTo(22, 26)
          ..lineTo(28, 24)
          ..lineTo(48, 54)
          ..close();
        c.drawPath(musloSalt, _fill(const Color(0xFF15803D)));
        c.drawPath(musloSalt, _stroke(const Color(0xFF052E16), 2.0));
        c.drawLine(const Offset(24, 26), const Offset(16, 78), _stroke(const Color(0xFF15803D), 3.5));
        // Patas delanteras y medias
        c.drawLine(const Offset(48, 62), const Offset(44, 80), _stroke(const Color(0xFF15803D), 3.0));
        c.drawLine(const Offset(62, 62), const Offset(66, 80), _stroke(const Color(0xFF15803D), 3.0));
        // Abdomen y ala plegada
        final cuerpoSalt = RRect.fromRectAndRadius(
          const Rect.fromLTWH(24, 44, 48, 20),
          const Radius.circular(10),
        );
        c.drawRRect(
          cuerpoSalt,
          _grad(const Rect.fromLTWH(24, 44, 48, 20), const Color(0xFF4ADE80), const Color(0xFF16A34A)),
        );
        c.drawRRect(cuerpoSalt, _stroke(const Color(0xFF052E16), 2.1));
        c.drawCircle(
          const Offset(71, 49),
          10.5,
          _grad(const Rect.fromLTWH(60, 38, 22, 22), const Color(0xFF4ADE80), const Color(0xFF15803D)),
        );
        c.drawCircle(const Offset(71, 49), 10.5, _stroke(const Color(0xFF052E16), 2.1));
        c.drawLine(const Offset(75, 40), const Offset(87, 22), _stroke(const Color(0xFF052E16), 2.2));
        c.drawLine(const Offset(78, 43), const Offset(90, 28), _stroke(const Color(0xFF052E16), 2.0));
        _ojo(c, 74, 47, 2.5);
        break;

      case 'abeja-colmena':
      case 'abeja-polen':
        // Abeja melífera anatómica: 3 regiones diferenciadas (cabeza, tórax afelpado y abdomen listado), 6 patas articuladas con cestillo de polen, 2 antenas acodadas y 4 alas venadas
        _sombraSuelo(c, 50, 86, 30, 5.5);
        // 3 pares de patas articuladas (delantera, media y trasera con corbícula)
        for (final (xBase, xKnee, xFoot) in [
          (60.0, 66.0, 62.0),
          (48.0, 46.0, 42.0),
          (37.0, 30.0, 26.0),
        ]) {
          final pataAb = Path()
            ..moveTo(xBase, 59)
            ..lineTo(xKnee, 70)
            ..lineTo(xFoot, 80);
          c.drawPath(pataAb, _stroke(const Color(0xFF1E293B), 3.0));
          c.drawCircle(Offset(xKnee, 70), 1.8, _fill(const Color(0xFFF59E0B)));
        }
        // Par de alas anteriores y posteriores translúcidas con nervaduras
        for (final (cx, cy, w, h, ang) in [
          (42.0, 27.0, 17.0, 28.0, -0.35),
          (53.0, 26.0, 20.0, 32.0, 0.15),
        ]) {
          c.save();
          c.translate(cx, cy);
          c.rotate(ang);
          final rAla = Rect.fromCenter(center: Offset.zero, width: w, height: h);
          c.drawOval(rAla, _fill(const Color(0xFFE0F2FE).withValues(alpha: 0.88)));
          c.drawOval(rAla, _stroke(const Color(0xFF0284C7), 1.8));
          c.drawLine(const Offset(0, 10), const Offset(0, -10), _stroke(const Color(0xFF38BDF8), 1.3));
          c.restore();
        }
        // Abdomen ovalado con franjas doradas y negras curvadas + aguijón discreto
        final aguijon = Path()
          ..moveTo(18, 52)
          ..lineTo(10, 54)
          ..lineTo(18, 56)
          ..close();
        c.drawPath(aguijon, _fill(const Color(0xFF0F172A)));
        final abdRect = const Rect.fromLTWH(16, 39, 34, 26);
        c.save();
        c.clipPath(Path()..addOval(abdRect));
        c.drawOval(
          abdRect,
          _grad(abdRect, const Color(0xFFFDE047), const Color(0xFFF59E0B)),
        );
        for (final x in [22.0, 32.0, 42.0]) {
          c.drawArc(
            Rect.fromLTWH(x, 36, 9, 32),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF1E293B), 5.5),
          );
        }
        c.restore();
        c.drawOval(abdRect, _stroke(const Color(0xFF0F172A), 2.2));
        // Tórax velludo ámbar oscuro
        c.drawOval(
          const Rect.fromLTWH(45, 38, 22, 24),
          _grad(const Rect.fromLTWH(45, 38, 22, 24), const Color(0xFFD97706), const Color(0xFF78350F)),
        );
        c.drawOval(const Rect.fromLTWH(45, 38, 22, 24), _stroke(const Color(0xFF451A03), 2.1));
        // Cabeza redondeada con ojo compuesto y 2 antenas acodadas
        c.drawCircle(
          const Offset(70, 49),
          11.0,
          _grad(const Rect.fromLTWH(59, 38, 22, 22), const Color(0xFF334155), const Color(0xFF0F172A)),
        );
        c.drawCircle(const Offset(70, 49), 11.0, _stroke(const Color(0xFF020617), 2.0));
        final ant1 = Path()
          ..moveTo(73, 40)
          ..lineTo(78, 28)
          ..lineTo(86, 26);
        final ant2 = Path()
          ..moveTo(76, 43)
          ..lineTo(83, 33)
          ..lineTo(90, 32);
        c.drawPath(ant1, _stroke(const Color(0xFF0F172A), 2.2));
        c.drawPath(ant2, _stroke(const Color(0xFF0F172A), 2.2));
        _ojo(c, 73, 47, 3.0);
        _moflete(c, 71, 53, 3.2, 2.0);
        break;

      case 'arana-tela':
        // Araña de jardín detallada: hilo de seda, 8 patas articuladas (4 pares) naciendo del cefalotórax, abdomen globoso con dibujo dorsal y quelíceros
        // Hilo de seda vertical y radios sutiles de telaraña
        c.drawLine(const Offset(50, 6), const Offset(50, 32), _stroke(const Color(0xFFCBD5E1), 2.0));
        c.drawArc(const Rect.fromLTWH(20, 12, 60, 40), 0, math.pi, false, _stroke(const Color(0xFFE2E8F0), 1.5));
        _sombraSuelo(c, 50, 88, 34, 5.5);
        // 4 pares de patas articuladas (8 en total) con fémur, patela y tibia
        for (final sign in [-1.0, 1.0]) {
          for (final (yBase, xKnee, yKnee, xTip, yTip) in [
            (40.0, 24.0, 22.0, 12.0, 16.0),
            (44.0, 20.0, 36.0, 8.0, 40.0),
            (48.0, 20.0, 52.0, 9.0, 64.0),
            (52.0, 24.0, 66.0, 15.0, 82.0),
          ]) {
            final pataAr = Path()
              ..moveTo(50 + sign * 9, yBase)
              ..lineTo(50 + sign * (50 - xKnee), yKnee)
              ..lineTo(50 + sign * (50 - xTip), yTip);
            c.drawPath(pataAr, _stroke(const Color(0xFF1E293B), 3.4));
            c.drawPath(pataAr, _stroke(const Color(0xFF64748B), 1.6));
            c.drawCircle(Offset(50 + sign * (50 - xKnee), yKnee), 2.0, _fill(const Color(0xFFD97706)));
          }
        }
        // Abdomen (opistosoma) globoso con marca dorsal clara en cruz
        c.drawOval(
          const Rect.fromLTWH(33, 49, 34, 34),
          _grad(const Rect.fromLTWH(33, 49, 34, 34), const Color(0xFF475569), const Color(0xFF0F172A)),
        );
        c.drawOval(const Rect.fromLTWH(33, 49, 34, 34), _stroke(const Color(0xFF020617), 2.2));
        for (final o in [
          const Offset(50, 59),
          const Offset(50, 66),
          const Offset(44, 63),
          const Offset(56, 63),
          const Offset(50, 73),
        ]) {
          c.drawCircle(o, 2.3, _fill(const Color(0xFFFEF3C7)));
        }
        // Cefalotórax (prosoma) anterior y pedipalpos
        c.drawOval(
          const Rect.fromLTWH(39, 31, 22, 21),
          _grad(const Rect.fromLTWH(39, 31, 22, 21), const Color(0xFF334155), const Color(0xFF0F172A)),
        );
        c.drawOval(const Rect.fromLTWH(39, 31, 22, 21), _stroke(const Color(0xFF020617), 2.1));
        c.drawLine(const Offset(45, 32), const Offset(42, 25), _stroke(const Color(0xFF1E293B), 2.6));
        c.drawLine(const Offset(55, 32), const Offset(58, 25), _stroke(const Color(0xFF1E293B), 2.6));
        _ojo(c, 46, 37, 2.2);
        _ojo(c, 54, 37, 2.2);
        c.drawCircle(const Offset(42, 39), 1.3, _fill(const Color(0xFFEF4444)));
        c.drawCircle(const Offset(58, 39), 1.3, _fill(const Color(0xFFEF4444)));
        break;

      case 'inv-molusco':
        // Emblema detallado de valva marina acanalada nacarada
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFD97706), 2.2));
        final valva = Path()
          ..moveTo(50, 76)
          ..lineTo(22, 42)
          ..quadraticBezierTo(50, 18, 78, 42)
          ..close();
        c.drawPath(
          valva,
          _grad(const Rect.fromLTWH(22, 18, 56, 58), const Color(0xFFFBBF24), const Color(0xFFB45309)),
        );
        c.drawPath(valva, _stroke(const Color(0xFF78350F), 2.3));
        for (final dx in [-14.0, 0.0, 14.0]) {
          c.drawLine(const Offset(50, 74), Offset(50 + dx, 31), _stroke(const Color(0xFFFFFBEB), 2.0));
        }
        break;

      case 'caracol-huerta':
        // Caracol de huerta detallado: pie musculoso húmedo sin patas, cabeza con 4 tentáculos (2 oculares largos y 2 táctiles cortos) y concha calcárea en espiral
        _sombraSuelo(c, 50, 84, 38, 5.5);
        // Rastro plateado húmedo y pie musculoso ondulado
        final pieCar = Path()
          ..moveTo(10, 76)
          ..cubicTo(18, 68, 42, 66, 66, 66)
          ..cubicTo(74, 65, 80, 56, 86, 58)
          ..cubicTo(91, 61, 89, 76, 80, 80)
          ..cubicTo(60, 83, 24, 83, 10, 76)
          ..close();
        c.drawPath(
          pieCar,
          _grad(const Rect.fromLTWH(10, 56, 80, 27), const Color(0xFFBEF264), const Color(0xFF65A30D)),
        );
        c.drawPath(pieCar, _stroke(const Color(0xFF365314), 2.1));
        // Tentáculos oculares superiores y tentáculos sensoriales inferiores
        c.drawLine(const Offset(77, 60), const Offset(81, 40), _stroke(const Color(0xFF4D7C0F), 3.0));
        c.drawLine(const Offset(83, 61), const Offset(90, 43), _stroke(const Color(0xFF4D7C0F), 3.0));
        c.drawLine(const Offset(86, 68), const Offset(93, 66), _stroke(const Color(0xFF4D7C0F), 2.2));
        _ojo(c, 81, 39, 2.3);
        _ojo(c, 90, 42, 2.3);
        // Concha calcárea redondeada con bandas y espiral logarítmica
        c.drawCircle(
          const Offset(43, 47),
          23,
          _grad(const Rect.fromLTWH(20, 24, 46, 46), const Color(0xFFFBBF24), const Color(0xFF92400E)),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 30, 18, 10),
          _fill(Colors.white.withValues(alpha: 0.28)),
        );
        c.drawCircle(const Offset(43, 47), 23, _stroke(const Color(0xFF451A03), 2.3));
        // Espiral continua y estrías de crecimiento
        final espiral = Path()
          ..moveTo(43, 47)
          ..quadraticBezierTo(48, 42, 50, 47)
          ..quadraticBezierTo(51, 55, 42, 56)
          ..quadraticBezierTo(31, 56, 31, 45)
          ..quadraticBezierTo(32, 32, 46, 32)
          ..quadraticBezierTo(60, 33, 60, 49)
          ..quadraticBezierTo(59, 64, 43, 66);
        c.drawPath(espiral, _stroke(const Color(0xFF451A03), 2.5));
        break;

      case 'medusa-costa':
      case 'medusa-mar':
        // Medusa acampanada marina: umbrela gelatinosa translúcida con reflejos de agua, brazos orales rizados y tentáculos largos urticantes
        // Brazos orales centrales suaves y tentáculos periféricos ondulantes
        for (final (x, amp, col, w) in [
          (26.0, -7.0, const Color(0xFFF472B6), 2.6),
          (36.0, 6.0, const Color(0xFFEC4899), 3.0),
          (45.0, -5.0, const Color(0xFFDB2777), 3.8),
          (55.0, 5.0, const Color(0xFFDB2777), 3.8),
          (64.0, -6.0, const Color(0xFFEC4899), 3.0),
          (74.0, 7.0, const Color(0xFFF472B6), 2.6),
        ]) {
          final tent = Path()
            ..moveTo(x, 48)
            ..cubicTo(x + amp, 60, x - amp, 74, x + amp * 0.5, 88);
          c.drawPath(tent, _stroke(col, w));
        }
        // Campana / umbrela gelatinosa con borde festoneado en lóbulos
        final umbrela = Path()
          ..moveTo(16, 48)
          ..cubicTo(16, 16, 84, 16, 84, 48)
          ..quadraticBezierTo(73, 54, 62, 47)
          ..quadraticBezierTo(50, 54, 38, 47)
          ..quadraticBezierTo(27, 54, 16, 48)
          ..close();
        c.drawPath(
          umbrela,
          _grad(const Rect.fromLTWH(16, 16, 68, 38), const Color(0xFFFBCFE8), const Color(0xFFDB2777)),
        );
        // Brillo translúcido en la cúpula de gelatina
        c.drawOval(
          const Rect.fromLTWH(28, 22, 28, 12),
          _fill(Colors.white.withValues(alpha: 0.45)),
        );
        c.drawPath(umbrela, _stroke(const Color(0xFF831843), 2.2));
        _ojo(c, 41, 36, 2.5);
        _ojo(c, 59, 36, 2.5);
        _moflete(c, 37, 41, 3.2, 2.0);
        _moflete(c, 63, 41, 3.2, 2.0);
        break;

      case 'inv-anelido-cnidario':
        // Emblema detallado de anillos metaméricos blandos y tentáculos urticantes
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFF1F2), const Color(0xFFFECDD3)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFE11D48), 2.2));
        for (double y = 28; y <= 64; y += 12) {
          final rAnillo = RRect.fromRectAndRadius(Rect.fromLTWH(25, y, 50, 9), const Radius.circular(4.5));
          c.drawRRect(
            rAnillo,
            _grad(Rect.fromLTWH(25, y, 50, 9), const Color(0xFFFB7185), const Color(0xFFE11D48)),
          );
          c.drawRRect(rAnillo, _stroke(const Color(0xFF881337), 1.8));
        }
        break;

      case 'lombriz-humeda':
      case 'lombriz-galeria':
      case 'lombriz-tierra':
        // Lombriz de tierra detallada asomando de la tierra húmeda: cuerpo cilíndrico blando en S dividido en anillos (metámeros), clitelo engrosado y piel brillante
        // Montículo de tierra húmeda de jardín con terrones
        final tierra = Path()
          ..moveTo(10, 84)
          ..quadraticBezierTo(28, 66, 52, 70)
          ..quadraticBezierTo(74, 66, 90, 84)
          ..close();
        c.drawPath(
          tierra,
          _grad(const Rect.fromLTWH(10, 66, 80, 18), const Color(0xFF78350F), const Color(0xFF451A03)),
        );
        c.drawPath(tierra, _stroke(const Color(0xFF292524), 2.0));
        // Cuerpo blando ondulado en S compuesto por anillos sucesivos
        final ejeLombriz = Path()
          ..moveTo(22, 74)
          ..cubicTo(14, 52, 42, 58, 48, 40)
          ..cubicTo(54, 22, 78, 22, 78, 36);
        c.drawPath(ejeLombriz, _stroke(const Color(0xFF881337), 17.5));
        c.drawPath(ejeLombriz, _stroke(const Color(0xFFF43F5E), 13.5));
        c.drawPath(ejeLombriz, _stroke(const Color(0xFFFDA4AF), 6.0));
        // Clitelo (anillo glandular más grueso y rosado intenso característico de la lombriz)
        final clitelo = Path()
          ..moveTo(43, 47)
          ..quadraticBezierTo(48, 39, 54, 32);
        c.drawPath(clitelo, _stroke(const Color(0xFF881337), 20.0));
        c.drawPath(clitelo, _stroke(const Color(0xFFFB7185), 16.0));
        // Líneas divisorias de los anillos metaméricos a lo largo del cuerpo
        for (final (x1, y1, x2, y2) in [
          (16.0, 66.0, 28.0, 64.0),
          (20.0, 56.0, 31.0, 59.0),
          (29.0, 50.0, 37.0, 59.0),
          (37.0, 46.0, 46.0, 53.0),
          (52.0, 26.0, 58.0, 36.0),
          (61.0, 22.0, 65.0, 33.0),
          (70.0, 23.0, 69.0, 34.0),
        ]) {
          c.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(const Color(0xFF9F1239), 1.8));
        }
        // Extremo anterior redondeado con ojos simpáticos y brillo húmedo
        c.drawCircle(const Offset(77, 35), 8.2, _fill(const Color(0xFFF43F5E)));
        c.drawCircle(const Offset(77, 35), 8.2, _stroke(const Color(0xFF881337), 2.0));
        _ojo(c, 75, 33, 2.1);
        _ojo(c, 81, 34, 2.1);
        c.drawArc(const Rect.fromLTWH(74, 36, 6, 4), 0, math.pi, false, _stroke(const Color(0xFF881337), 1.5));
        break;

      // ==================== POLINIZACIÓN Y SEMILLAS ====================
      case 'flor-caliz-corola':
        // Emblema botánico de la envoltura floral: copa protectora (cáliz) y abanico de pétalos (corola)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFDA4AF), 2));
        // Abanico de 3 pétalos superiores con degradado y venas
        for (final (dx, dy, ang) in [(-15.0, -4.0, -0.42), (15.0, -4.0, 0.42), (0.0, -10.0, 0.0)]) {
          c.save();
          c.translate(50 + dx, 46 + dy);
          c.rotate(ang);
          final pet = Path()
            ..moveTo(0, 14)
            ..cubicTo(-18, 4, -16, -20, 0, -24)
            ..cubicTo(16, -20, 18, 4, 0, 14)
            ..close();
          c.drawPath(
            pet,
            _fillGrad(
              const Rect.fromLTWH(-18, -24, 36, 38),
              const [Color(0xFFFB7185), Color(0xFFE11D48)],
            ),
          );
          c.drawPath(pet, _stroke(const Color(0xFF9F1239), 1.8));
          c.drawLine(const Offset(0, 10), const Offset(0, -16), _stroke(const Color(0xFFFFE4E6), 1.4));
          c.restore();
        }
        // Copa verde inferior del cáliz abrazando la corola
        final copaCaliz = Path()
          ..moveTo(50, 74)
          ..quadraticBezierTo(26, 68, 22, 46)
          ..quadraticBezierTo(36, 56, 50, 58)
          ..quadraticBezierTo(64, 56, 78, 46)
          ..quadraticBezierTo(74, 68, 50, 74)
          ..close();
        c.drawPath(copaCaliz, _fill(const Color(0xFF16A34A)));
        c.drawPath(copaCaliz, _stroke(const Color(0xFF14532D), 2.0));
        c.drawLine(const Offset(50, 74), const Offset(50, 86), _stroke(const Color(0xFF15803D), 4.5));
        break;

      case 'petalo-color':
      case 'petalos-colores':
        // Dos láminas de pétalos aterciopelados aislados con guías de néctar y gotitas aromáticas
        _sombraSuelo(c, 50, 84, 52, 8);
        for (final (cx, cy, ang, col1, col2) in [
          (38.0, 50.0, -0.28, const Color(0xFFF472B6), const Color(0xFFDB2777)),
          (60.0, 48.0, 0.24, const Color(0xFFFB7185), const Color(0xFFE11D48)),
        ]) {
          c.save();
          c.translate(cx, cy);
          c.rotate(ang);
          final lamina = Path()
            ..moveTo(0, 28)
            ..cubicTo(-24, 14, -26, -18, -8, -28)
            ..quadraticBezierTo(0, -22, 8, -28)
            ..cubicTo(26, -18, 24, 14, 0, 28)
            ..close();
          c.drawPath(
            lamina,
            _fillGrad(
              const Rect.fromLTWH(-26, -28, 52, 56),
              [col1, col2],
            ),
          );
          c.drawPath(lamina, _stroke(const Color(0xFF881337), 2.2));
          // Uña basal clara y venas guía de néctar
          c.drawOval(const Rect.fromLTWH(-6, 14, 12, 12), _fill(const Color(0xFFFEF08A)));
          for (final vx in [-10.0, -4.0, 0.0, 4.0, 10.0]) {
            c.drawLine(
              Offset(vx * 0.3, 18),
              Offset(vx, -14),
              _stroke(const Color(0xFFFFE4E6).withValues(alpha: 0.75), 1.6),
            );
          }
          c.restore();
        }
        // Ondas de aroma suave arriba
        c.drawArc(const Rect.fromLTWH(38, 10, 14, 10), math.pi, math.pi, false, _stroke(const Color(0xFFF472B6), 2.0));
        c.drawArc(const Rect.fromLTWH(54, 12, 14, 10), math.pi, math.pi, false, _stroke(const Color(0xFFF472B6), 2.0));
        break;

      case 'sepalo-verde':
      case 'sepalos-verdes':
        // Capullo floral arropado por las hojitas verdes (sépalos) con gotas de rocío
        _sombraSuelo(c, 50, 88, 36, 7);
        c.drawLine(const Offset(50, 64), const Offset(50, 88), _stroke(const Color(0xFF15803D), 6));
        // Receptáculo engrosado en la base
        c.drawOval(const Rect.fromLTWH(38, 58, 24, 12), _fill(const Color(0xFF166534)));
        // Capullo cerrado asomando apenas en la punta
        final capullo = Path()
          ..moveTo(50, 16)
          ..cubicTo(68, 26, 66, 52, 50, 62)
          ..cubicTo(34, 52, 32, 26, 50, 16)
          ..close();
        c.drawPath(capullo, _fill(const Color(0xFFFBCFE8)));
        c.drawPath(capullo, _stroke(const Color(0xFFBE185D), 2.0));
        // Sépalos verdes puntiagudos con nervios abrazando el capullo
        final sepIzq = Path()
          ..moveTo(50, 64)
          ..cubicTo(22, 58, 18, 32, 34, 18)
          ..quadraticBezierTo(40, 42, 50, 60)
          ..close();
        final sepDer = Path()
          ..moveTo(50, 64)
          ..cubicTo(78, 58, 82, 32, 66, 18)
          ..quadraticBezierTo(60, 42, 50, 60)
          ..close();
        final sepCen = Path()
          ..moveTo(50, 64)
          ..quadraticBezierTo(42, 44, 50, 24)
          ..quadraticBezierTo(58, 44, 50, 64)
          ..close();
        c.drawPath(sepIzq, _fill(const Color(0xFF16A34A)));
        c.drawPath(sepDer, _fill(const Color(0xFF16A34A)));
        c.drawPath(sepCen, _fill(const Color(0xFF22C55E)));
        c.drawPath(sepIzq, _stroke(const Color(0xFF14532D), 2.2));
        c.drawPath(sepDer, _stroke(const Color(0xFF14532D), 2.2));
        c.drawPath(sepCen, _stroke(const Color(0xFF14532D), 2.0));
        // Gotita de rocío resbalando por el sépalo exterior
        c.drawCircle(const Offset(26, 42), 3.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(25, 41), 1.2, _fill(Colors.white));
        break;

      case 'flor-estambres':
        // Emblema del androceo (órgano masculino): abanico de 3 estambres esbeltos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF9C3)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFDE047), 2));
        for (final (xTop, yTop) in [(30.0, 34.0), (50.0, 26.0), (70.0, 34.0)]) {
          final fil = Path()
            ..moveTo(50, 78)
            ..quadraticBezierTo((50 + xTop) / 2, 56, xTop, yTop);
          c.drawPath(fil, _stroke(const Color(0xFF65A30D), 3.5));
          c.drawOval(Rect.fromCenter(center: Offset(xTop - 4, yTop), width: 10, height: 14), _fill(const Color(0xFFF59E0B)));
          c.drawOval(Rect.fromCenter(center: Offset(xTop + 4, yTop), width: 10, height: 14), _fill(const Color(0xFFF59E0B)));
          c.drawOval(Rect.fromCenter(center: Offset(xTop - 4, yTop), width: 10, height: 14), _stroke(const Color(0xFFB45309), 1.8));
          c.drawOval(Rect.fromCenter(center: Offset(xTop + 4, yTop), width: 10, height: 14), _stroke(const Color(0xFFB45309), 1.8));
        }
        break;

      case 'antena-polen':
      case 'filamento-antera':
        // Pareja de filamentos flexibles sosteniendo anteras bilobuladas con su surco central
        _sombraSuelo(c, 50, 86, 40, 7);
        for (final (bx, tx, ty) in [(44.0, 36.0, 30.0), (56.0, 62.0, 24.0)]) {
          final fil = Path()
            ..moveTo(bx, 84)
            ..quadraticBezierTo(bx + (tx - bx) * 0.4, 54, tx, ty);
          c.drawPath(fil, _stroke(const Color(0xFF84CC16), 4.5));
          c.drawPath(fil, _stroke(const Color(0xFF3F6212), 1.4));
          // Dos tecas (bolsitas) unidas en la punta
          c.drawOval(Rect.fromCenter(center: Offset(tx - 6, ty), width: 13, height: 20), _fill(const Color(0xFFFBBF24)));
          c.drawOval(Rect.fromCenter(center: Offset(tx + 6, ty), width: 13, height: 20), _fill(const Color(0xFFF59E0B)));
          c.drawOval(Rect.fromCenter(center: Offset(tx - 6, ty), width: 13, height: 20), _stroke(const Color(0xFF92400E), 2.0));
          c.drawOval(Rect.fromCenter(center: Offset(tx + 6, ty), width: 13, height: 20), _stroke(const Color(0xFF92400E), 2.0));
          c.drawLine(Offset(tx - 6, ty - 6), Offset(tx - 6, ty + 6), _stroke(const Color(0xFFB45309), 1.5));
          c.drawLine(Offset(tx + 6, ty - 6), Offset(tx + 6, ty + 6), _stroke(const Color(0xFFB45309), 1.5));
        }
        break;

      case 'saco-polinico':
      case 'granos-polen':
        // Corte de un saco polínico abierto soltando granos microscópicos de polen con relieve
        _sombraSuelo(c, 50, 86, 48, 7);
        // Saco abierto en dos valvas en la parte inferior
        final saco = Path()
          ..moveTo(20, 64)
          ..quadraticBezierTo(34, 82, 50, 74)
          ..quadraticBezierTo(66, 82, 80, 64)
          ..quadraticBezierTo(68, 48, 50, 56)
          ..quadraticBezierTo(32, 48, 20, 64)
          ..close();
        c.drawPath(saco, _fill(const Color(0xFFD97706)));
        c.drawPath(saco, _stroke(const Color(0xFF78350F), 2.4));
        c.drawOval(const Rect.fromLTWH(28, 56, 20, 12), _fill(const Color(0xFFFEF08A)));
        c.drawOval(const Rect.fromLTWH(52, 56, 20, 12), _fill(const Color(0xFFFEF08A)));
        // Granos de polen esféricos con textura microscópica flotando arriba
        for (final (gx, gy, r) in [
          (32.0, 36.0, 7.5),
          (50.0, 24.0, 9.0),
          (68.0, 34.0, 7.5),
          (44.0, 46.0, 6.0),
          (58.0, 48.0, 6.0),
        ]) {
          for (int i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            c.drawLine(
              Offset(gx + math.cos(a) * (r - 1), gy + math.sin(a) * (r - 1)),
              Offset(gx + math.cos(a) * (r + 2.5), gy + math.sin(a) * (r + 2.5)),
              _stroke(const Color(0xFFD97706), 1.8),
            );
          }
          c.drawCircle(Offset(gx, gy), r, _fill(const Color(0xFFFACC15)));
          c.drawCircle(Offset(gx, gy), r, _stroke(const Color(0xFFB45309), 1.8));
          c.drawCircle(Offset(gx - r * 0.3, gy - r * 0.3), r * 0.28, _fill(Colors.white.withValues(alpha: 0.7)));
        }
        break;

      case 'flor-pistilo':
        // Emblema del gineceo (órgano femenino central) con estigma trilobulado, estilo y ovario
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF86EFAC), 2));
        final embPistilo = Path()
          ..moveTo(45, 24)
          ..lineTo(45, 44)
          ..cubicTo(28, 52, 28, 76, 50, 78)
          ..cubicTo(72, 76, 72, 52, 55, 44)
          ..lineTo(55, 24)
          ..close();
        c.drawPath(
          embPistilo,
          _fillGrad(
            const Rect.fromLTWH(28, 22, 44, 58),
            const [Color(0xFF4ADE80), Color(0xFF16A34A)],
          ),
        );
        c.drawPath(embPistilo, _stroke(const Color(0xFF14532D), 2.5));
        c.drawOval(const Rect.fromLTWH(38, 18, 24, 9), _fill(const Color(0xFF86EFAC)));
        c.drawOval(const Rect.fromLTWH(38, 18, 24, 9), _stroke(const Color(0xFF14532D), 2.0));
        break;

      case 'ovario-flor':
      case 'ovario-fruto':
        // Cámara basal abombada en corte longitudinal mostrando la placenta central y los óvulos perlados
        _sombraSuelo(c, 50, 88, 42, 7);
        c.drawLine(const Offset(50, 78), const Offset(50, 90), _stroke(const Color(0xFF15803D), 6));
        // Pared externa e interna de la cámara
        c.drawOval(const Rect.fromLTWH(22, 26, 56, 54), _fill(const Color(0xFF16A34A)));
        c.drawOval(const Rect.fromLTWH(22, 26, 56, 54), _stroke(const Color(0xFF14532D), 2.6));
        c.drawOval(const Rect.fromLTWH(30, 34, 40, 38), _fill(const Color(0xFFF0FDF4)));
        c.drawOval(const Rect.fromLTWH(30, 34, 40, 38), _stroke(const Color(0xFF86EFAC), 1.8));
        // Tabique central y 6 óvulos nacarados unidos por su funículo
        c.drawLine(const Offset(50, 35), const Offset(50, 71), _stroke(const Color(0xFF4ADE80), 3.0));
        for (final y in [43.0, 53.0, 63.0]) {
          c.drawLine(Offset(50, y), Offset(41, y), _stroke(const Color(0xFF22C55E), 1.8));
          c.drawLine(Offset(50, y), Offset(59, y), _stroke(const Color(0xFF22C55E), 1.8));
          c.drawOval(Rect.fromCenter(center: Offset(40, y), width: 10, height: 7), _fill(const Color(0xFFFEF9C3)));
          c.drawOval(Rect.fromCenter(center: Offset(60, y), width: 10, height: 7), _fill(const Color(0xFFFEF9C3)));
          c.drawOval(Rect.fromCenter(center: Offset(40, y), width: 10, height: 7), _stroke(const Color(0xFFD97706), 1.5));
          c.drawOval(Rect.fromCenter(center: Offset(60, y), width: 10, height: 7), _stroke(const Color(0xFFD97706), 1.5));
        }
        break;

      case 'estigma-cuello':
        // Cuello estilizado (estilo) y cabeza lobulada pegajosa (estigma) atrapando polen con tubo polínico
        _sombraSuelo(c, 50, 88, 34, 6);
        final cuello = Path()
          ..moveTo(41, 84)
          ..quadraticBezierTo(44, 56, 43, 30)
          ..lineTo(57, 30)
          ..quadraticBezierTo(56, 56, 59, 84)
          ..close();
        c.drawPath(
          cuello,
          _fillGrad(
            const Rect.fromLTWH(40, 30, 20, 54),
            const [Color(0xFF86EFAC), Color(0xFF22C55E)],
          ),
        );
        c.drawPath(cuello, _stroke(const Color(0xFF15803D), 2.4));
        // Tres lóbulos superiores del estigma con gotitas brillantes
        for (final (lx, ly) in [(36.0, 26.0), (64.0, 26.0), (50.0, 22.0)]) {
          c.drawOval(Rect.fromCenter(center: Offset(lx, ly), width: 22, height: 14), _fill(const Color(0xFF4ADE80)));
          c.drawOval(Rect.fromCenter(center: Offset(lx, ly), width: 22, height: 14), _stroke(const Color(0xFF14532D), 2.2));
        }
        // Tubo polínico dorado bajando por el interior del estilo desde un grano de polen
        c.drawLine(const Offset(50, 20), const Offset(50, 76), _stroke(const Color(0xFFFACC15), 2.5));
        for (final p in [const Offset(36, 21), const Offset(50, 17), const Offset(63, 22)]) {
          c.drawCircle(p, 4.2, _fill(const Color(0xFFFACC15)));
          c.drawCircle(p, 4.2, _stroke(const Color(0xFFB45309), 1.5));
        }
        break;

      case 'semilla-viajera':
      case 'viaje-viento':
        // Emblema de ráfagas de viento arremolinadas en el cielo
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        for (final y in [34.0, 50.0, 66.0]) {
          final rafaga = Path()
            ..moveTo(20, y)
            ..quadraticBezierTo(50, y - 8, 74, y)
            ..quadraticBezierTo(82, y + 4, 72, y + 8);
          c.drawPath(rafaga, _stroke(const Color(0xFF0284C7), 3.5));
        }
        break;

      case 'diente-leon':
        // Semilla de diente de león con paracaídas blanco
        c.drawCircle(const Offset(50, 50), 40, _fill(const Color(0xFFBAE6FD)));
        c.drawOval(const Rect.fromLTWH(46, 68, 8, 14), _fill(const Color(0xFF78350F)));
        c.drawLine(const Offset(50, 68), const Offset(50, 40), _stroke(const Color(0xFF64748B), 2.2));
        for (double a = -math.pi * 0.85; a <= -math.pi * 0.15; a += 0.22) {
          final dest = Offset(50 + math.cos(a) * 26, 40 + math.sin(a) * 24);
          c.drawLine(const Offset(50, 40), dest, _stroke(Colors.white, 2.2));
          c.drawCircle(dest, 2.5, _fill(Colors.white));
        }
        break;

      case 'samara-arce':
        // Sámara alada de arce (helicóptero)
        final alaArce = Path()
          ..moveTo(32, 64)
          ..quadraticBezierTo(44, 24, 82, 26)
          ..quadraticBezierTo(78, 54, 32, 64);
        c.drawPath(alaArce, _fill(const Color(0xFFF59E0B)));
        c.drawPath(alaArce, _stroke(const Color(0xFF92400E), 2.5));
        c.drawCircle(const Offset(30, 64), 8, _fill(const Color(0xFF78350F)));
        break;

      case 'viaje-agua':
        // Emblema de olas de río y mar en movimiento
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        for (final y in [38.0, 54.0, 70.0]) {
          final ola = Path()
            ..moveTo(18, y)
            ..quadraticBezierTo(34, y - 12, 50, y)
            ..quadraticBezierTo(66, y + 12, 82, y);
          c.drawPath(ola, _stroke(const Color(0xFF0284C7), 4));
        }
        break;

      case 'coco-costa':
      case 'coco-playa':
        // Coco fibroso marrón con sus tres poros germinativos
        c.drawCircle(const Offset(50, 50), 26, _fill(const Color(0xFF78350F)));
        c.drawCircle(const Offset(50, 50), 26, _stroke(const Color(0xFF451A03), 3));
        c.drawCircle(const Offset(43, 42), 3, _fill(const Color(0xFF292524)));
        c.drawCircle(const Offset(53, 40), 3, _fill(const Color(0xFF292524)));
        c.drawCircle(const Offset(48, 50), 3, _fill(const Color(0xFF292524)));
        break;

      case 'nenufar-semilla':
      case 'nenufar-charca':
        // Hoja flotante de nenúfar con semilla en el agua
        c.drawOval(const Rect.fromLTWH(16, 44, 68, 32), _fill(const Color(0xFF22C55E)));
        c.drawCircle(const Offset(50, 54), 9, _fill(const Color(0xFFFDE047)));
        break;

      case 'viaje-animal':
        // Emblema de ave y pelaje dispersando semillas (distinto de las cerezas)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawOval(const Rect.fromLTWH(24, 42, 34, 24), _fill(const Color(0xFFE11D48)));
        c.drawCircle(const Offset(58, 38), 11, _fill(const Color(0xFFE11D48)));
        final picoDisp = Path()
          ..moveTo(68, 35)
          ..lineTo(82, 39)
          ..lineTo(68, 43)
          ..close();
        c.drawPath(picoDisp, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(78, 46), 4, _fill(const Color(0xFF16A34A)));
        _ojo(c, 60, 36, 2.2);
        break;

      case 'cereza-pajaro':
      case 'cereza-ave':
        // Dos cerezas rojas brillantes con rabito y hoja
        c.drawLine(const Offset(36, 62), const Offset(52, 22), _stroke(const Color(0xFF15803D), 3));
        c.drawLine(const Offset(66, 62), const Offset(52, 22), _stroke(const Color(0xFF15803D), 3));
        c.drawCircle(const Offset(34, 66), 14, _fill(const Color(0xFFE11D48)));
        c.drawCircle(const Offset(66, 66), 14, _fill(const Color(0xFFE11D48)));
        c.drawCircle(const Offset(30, 62), 3, _fill(Colors.white.withValues(alpha: 0.7)));
        c.drawCircle(const Offset(62, 62), 3, _fill(Colors.white.withValues(alpha: 0.7)));
        break;

      case 'cadillo-pelo':
      case 'cadillo-gancho':
        // Cadillo espinoso con ganchitos tipo velcro
        c.drawCircle(const Offset(50, 52), 20, _fill(const Color(0xFF65A30D)));
        for (int i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          final p1 = Offset(50 + math.cos(a) * 20, 52 + math.sin(a) * 20);
          final p2 = Offset(50 + math.cos(a) * 32, 52 + math.sin(a) * 32);
          c.drawLine(p1, p2, _stroke(const Color(0xFF3F6212), 2.8));
          c.drawCircle(p2, 2.5, _fill(const Color(0xFF3F6212)));
        }
        break;

      case 'planta-angiosperma':
        // Emblema de flor vistosa + fruto protegiendo semillas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawCircle(const Offset(36, 46), 16, _fill(const Color(0xFFF43F5E)));
        c.drawCircle(const Offset(36, 46), 6, _fill(const Color(0xFFFACC15)));
        c.drawCircle(const Offset(64, 54), 16, _fill(const Color(0xFFEF4444)));
        c.drawOval(const Rect.fromLTWH(56, 46, 16, 16), _fill(const Color(0xFFFEF9C3)));
        c.drawCircle(const Offset(64, 54), 3, _fill(const Color(0xFF451A03)));
        break;

      case 'manzano-flor':
      case 'manzano-fruto':
        // Rama de manzano con hojas verdes y manzanas madurando
        c.drawLine(const Offset(16, 44), const Offset(84, 34), _stroke(const Color(0xFF78350F), 5));
        c.drawOval(const Rect.fromLTWH(24, 22, 22, 12), _fill(const Color(0xFF22C55E)));
        c.drawOval(const Rect.fromLTWH(58, 18, 22, 12), _fill(const Color(0xFF22C55E)));
        c.drawCircle(const Offset(46, 60), 20, _fill(const Color(0xFFEF4444)));
        c.drawCircle(const Offset(40, 54), 4, _fill(Colors.white.withValues(alpha: 0.5)));
        break;

      case 'planta-gimnosperma':
        // Emblema de escama leñosa con piñón alado desnudo (sin fruto)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        final escamaPina = Path()
          ..moveTo(24, 70)
          ..quadraticBezierTo(50, 20, 76, 70)
          ..close();
        c.drawPath(escamaPina, _fill(const Color(0xFF92400E)));
        c.drawOval(const Rect.fromLTWH(42, 46, 16, 20), _fill(const Color(0xFFFDE68A)));
        break;

      case 'pino-pina':
      case 'pino-pinonero':
        // Piña leñosa de escamas con agujas de pino
        c.drawLine(const Offset(50, 18), const Offset(22, 30), _stroke(const Color(0xFF15803D), 3));
        c.drawLine(const Offset(50, 18), const Offset(78, 30), _stroke(const Color(0xFF15803D), 3));
        c.drawOval(const Rect.fromLTWH(30, 26, 40, 56), _fill(const Color(0xFF92400E)));
        for (double y = 36; y <= 70; y += 11) {
          c.drawArc(Rect.fromLTWH(32, y - 6, 36, 12), 0, math.pi, false, _stroke(const Color(0xFF451A03), 2.5));
        }
        break;

      case 'abeto-cono':
      case 'abeto-montana':
        // Rama de abeto con cono erguido hacia arriba y acículas verdes
        c.drawLine(const Offset(18, 72), const Offset(82, 72), _stroke(const Color(0xFF15803D), 5));
        c.drawOval(const Rect.fromLTWH(34, 20, 32, 52), _fill(const Color(0xFF78350F)));
        for (double y = 30; y <= 60; y += 10) {
          c.drawLine(Offset(36, y), Offset(64, y), _stroke(const Color(0xFF451A03), 2.5));
        }
        break;

      case 'helecho-espora':
      case 'planta-esporas':
        // Emblema de cápsula esporangio liberando esporas microscópicas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(38, 54), 14, _fill(const Color(0xFFD97706)));
        for (final p in [
          const Offset(58, 36),
          const Offset(70, 44),
          const Offset(64, 58),
          const Offset(74, 64),
        ]) {
          c.drawCircle(p, 4, _fill(const Color(0xFFF59E0B)));
        }
        break;

      case 'helecho-soros':
      case 'helecho-sombra':
        // Hoja de helecho con fila de soros naranjas de esporas
        c.drawLine(const Offset(24, 84), const Offset(76, 20), _stroke(const Color(0xFF15803D), 4));
        for (int i = 1; i <= 5; i++) {
          final t = i / 6.0;
          final cx = 24 + (76 - 24) * t;
          final cy = 84 + (20 - 84) * t;
          c.drawOval(Rect.fromCenter(center: Offset(cx - 12, cy - 4), width: 20, height: 9), _fill(const Color(0xFF22C55E)));
          c.drawOval(Rect.fromCenter(center: Offset(cx + 12, cy + 4), width: 20, height: 9), _fill(const Color(0xFF22C55E)));
          c.drawCircle(Offset(cx - 10, cy - 4), 2.3, _fill(const Color(0xFFD97706)));
          c.drawCircle(Offset(cx + 10, cy + 4), 2.3, _fill(const Color(0xFFD97706)));
        }
        break;

      case 'musgo-capsula':
      case 'musgo-roca':
        // Roca gris con alfombra de musgo verde y cápsulas de esporas
        c.drawOval(const Rect.fromLTWH(16, 56, 68, 28), _fill(const Color(0xFF64748B)));
        c.drawOval(const Rect.fromLTWH(20, 48, 60, 20), _fill(const Color(0xFF22C55E)));
        for (final x in [32.0, 50.0, 68.0]) {
          c.drawLine(Offset(x, 50), Offset(x, 24), _stroke(const Color(0xFF65A30D), 2.2));
          c.drawOval(Rect.fromCenter(center: Offset(x, 22), width: 8, height: 11), _fill(const Color(0xFFD97706)));
        }
        break;

      // ==================== ESTACIONES Y HUERTO ====================
      case 'hoja-caduca':
      case 'arbol-caduco':
      case 'arbol-caduca':
        // Emblema estacional de árbol caducifolio: mitad primavera verde, mitad otoño ocre con caída de hoja
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFFFBEB), const Color(0xFFFED7AA)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFEA580C), 2.2));
        final hojaCadIzq = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(18, 36, 32, 70)
          ..lineTo(50, 70)
          ..close();
        final hojaCadDer = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(82, 36, 68, 70)
          ..lineTo(50, 70)
          ..close();
        c.drawPath(hojaCadIzq, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaCadDer, _fill(const Color(0xFFEA580C)));
        c.drawPath(hojaCadIzq, _stroke(const Color(0xFF15803D), 2.0));
        c.drawPath(hojaCadDer, _stroke(const Color(0xFF9A3412), 2.0));
        c.drawLine(const Offset(50, 18), const Offset(50, 84), _stroke(const Color(0xFF78350F), 3.2));
        c.drawLine(const Offset(50, 44), const Offset(36, 34), _stroke(const Color(0xFF15803D), 1.8));
        c.drawLine(const Offset(50, 44), const Offset(64, 34), _stroke(const Color(0xFF9A3412), 1.8));
        break;

      case 'haya-otono':
      case 'haya-bosque':
      case 'hayedo-niebla':
        // Haya común: tronco esbelto gris plateado liso con lenticelas y copa ovalada frondosa en capas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        final troncoHaya = Path()
          ..moveTo(43, 86)
          ..quadraticBezierTo(46, 68, 46, 48)
          ..lineTo(54, 48)
          ..quadraticBezierTo(54, 68, 57, 86)
          ..close();
        c.drawPath(
          troncoHaya,
          _grad(const Rect.fromLTWH(43, 48, 14, 38), const Color(0xFF94A3B8), const Color(0xFF64748B)),
        );
        c.drawPath(troncoHaya, _stroke(const Color(0xFF334155), 1.9));
        for (final y in [58.0, 66.0, 74.0]) {
          c.drawLine(Offset(46, y), Offset(52, y), _stroke(const Color(0xFFCBD5E1), 1.4));
        }
        for (final (cx, cy, r, col) in [
          (34.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (66.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (50.0, 32.0, 22.0, const Color(0xFF22C55E)),
          (42.0, 28.0, 13.0, const Color(0xFF4ADE80)),
          (58.0, 30.0, 12.0, const Color(0xFF4ADE80)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
        }
        c.drawArc(
          const Rect.fromLTWH(26, 12, 48, 42),
          math.pi * 0.9,
          math.pi * 1.2,
          false,
          _stroke(const Color(0xFF14532D), 2.2),
        );
        break;

      case 'roble-bosque':
      case 'roble-lobulada':
      case 'robledal-humedo':
        // Roble: tronco robusto agrietado con raíces marcadas, copa lobulada vigorosa y bellotas
        _sombraSuelo(c, 50, 86, 30, 6.0);
        final troncoRoble = Path()
          ..moveTo(39, 86)
          ..quadraticBezierTo(44, 72, 43, 48)
          ..lineTo(57, 48)
          ..quadraticBezierTo(56, 72, 61, 86)
          ..close();
        c.drawPath(
          troncoRoble,
          _grad(const Rect.fromLTWH(39, 48, 22, 38), const Color(0xFF78350F), const Color(0xFF451A03)),
        );
        c.drawPath(troncoRoble, _stroke(const Color(0xFF292524), 2.0));
        c.drawLine(const Offset(48, 54), const Offset(47, 82), _stroke(const Color(0xFF451A03), 1.6));
        for (final (cx, cy, r, col) in [
          (31.0, 43.0, 16.0, const Color(0xFF15803D)),
          (69.0, 43.0, 16.0, const Color(0xFF15803D)),
          (50.0, 34.0, 22.0, const Color(0xFF16A34A)),
          (38.0, 29.0, 14.0, const Color(0xFF22C55E)),
          (62.0, 29.0, 14.0, const Color(0xFF22C55E)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
          c.drawCircle(Offset(cx, cy), r, _stroke(const Color(0xFF14532D), 1.6));
        }
        for (final (bx, by) in [(35.0, 42.0), (60.0, 38.0)]) {
          c.drawOval(Rect.fromLTWH(bx, by, 6.5, 9.5), _fill(const Color(0xFFD97706)));
          c.drawOval(Rect.fromLTWH(bx, by, 6.5, 9.5), _stroke(const Color(0xFF451A03), 1.4));
          c.drawArc(Rect.fromLTWH(bx - 1, by - 3, 8.5, 6), math.pi, math.pi, true, _fill(const Color(0xFF78350F)));
        }
        break;

      case 'roble-otono':
        // Árbol caducifolio en otoño de copa cobriza/dorada con hojas desprendiéndose
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(const Rect.fromLTWH(44, 52, 12, 34), _fill(const Color(0xFF78350F)));
        c.drawRect(const Rect.fromLTWH(44, 52, 12, 34), _stroke(const Color(0xFF451A03), 1.8));
        c.drawCircle(const Offset(34, 42), 16, _fill(const Color(0xFFD97706)));
        c.drawCircle(const Offset(66, 42), 16, _fill(const Color(0xFFEA580C)));
        c.drawCircle(const Offset(50, 34), 22, _fill(const Color(0xFFF59E0B)));
        c.drawOval(const Rect.fromLTWH(20, 68, 9, 5.5), _fill(const Color(0xFFEA580C)));
        c.drawOval(const Rect.fromLTWH(70, 72, 9, 5.5), _fill(const Color(0xFFF59E0B)));
        break;

      case 'cerezo-valle':
        // Cerezo en verano: tronco rojizo anillado, copa verde fresca y parejas de cerezas rojas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(const Rect.fromLTWH(44, 50, 12, 36), _fill(const Color(0xFF7C2D12)));
        c.drawRect(const Rect.fromLTWH(44, 50, 12, 36), _stroke(const Color(0xFF451A03), 1.9));
        for (final y in [58.0, 68.0, 76.0]) {
          c.drawLine(Offset(45, y), Offset(55, y), _stroke(const Color(0xFFB45309), 1.4));
        }
        for (final (cx, cy, r, col) in [
          (34.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (66.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (50.0, 32.0, 21.0, const Color(0xFF22C55E)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
          c.drawCircle(Offset(cx, cy), r, _stroke(const Color(0xFF14532D), 1.7));
        }
        for (final (px, py) in [(36.0, 36.0), (58.0, 34.0)]) {
          c.drawLine(Offset(px, py), Offset(px - 4, py + 8), _stroke(const Color(0xFF14532D), 1.5));
          c.drawLine(Offset(px, py), Offset(px + 4, py + 8), _stroke(const Color(0xFF14532D), 1.5));
          c.drawCircle(Offset(px - 4, py + 9), 3.6, _fill(const Color(0xFFE11D48)));
          c.drawCircle(Offset(px + 4, py + 9), 3.6, _fill(const Color(0xFFBE123C)));
        }
        break;

      case 'cerezo-flor':
        // Cerezo en floración primaveral: copa cubierta de flores rosadas y blancas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(const Rect.fromLTWH(44, 52, 12, 34), _fill(const Color(0xFF7C2D12)));
        c.drawCircle(const Offset(34, 42), 16, _fill(const Color(0xFFF9A8D4)));
        c.drawCircle(const Offset(66, 42), 16, _fill(const Color(0xFFF472B6)));
        c.drawCircle(const Offset(50, 34), 22, _fill(const Color(0xFFFBCFE8)));
        for (final (fx, fy) in [(38.0, 34.0), (52.0, 26.0), (62.0, 38.0), (44.0, 44.0)]) {
          c.drawCircle(Offset(fx, fy), 3.5, _fill(Colors.white));
          c.drawCircle(Offset(fx, fy), 1.5, _fill(const Color(0xFFE11D48)));
        }
        break;

      case 'arbol-perenne':
        // Emblema de árbol perenne: hoja verde constante durante las 4 estaciones junto a copo invernal
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFECFDF5), const Color(0xFFBBF7D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF16A34A), 2.2));
        final hojaPer = Path()
          ..moveTo(28, 72)
          ..quadraticBezierTo(28, 26, 74, 24)
          ..quadraticBezierTo(70, 68, 28, 72)
          ..close();
        c.drawPath(hojaPer, _fill(const Color(0xFF15803D)));
        c.drawPath(hojaPer, _stroke(const Color(0xFF14532D), 2.2));
        c.drawLine(const Offset(28, 72), const Offset(66, 30), _stroke(const Color(0xFF86EFAC), 2.2));
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          c.drawLine(
            Offset(32 + math.cos(a) * 9, 32 + math.sin(a) * 9),
            Offset(32 - math.cos(a) * 9, 32 - math.sin(a) * 9),
            _stroke(const Color(0xFF0284C7), 2.2),
          );
        }
        break;

      case 'pino-verde':
      case 'pino-acicula':
      case 'pinar-cumbre':
        // Pino de porte cónico/aparasolado en pisos de acículas verdes y piñas colgantes
        _sombraSuelo(c, 50, 86, 26, 5.5);
        c.drawRect(const Rect.fromLTWH(44, 58, 12, 28), _fill(const Color(0xFF78350F)));
        c.drawRect(const Rect.fromLTWH(44, 58, 12, 28), _stroke(const Color(0xFF451A03), 1.9));
        for (final (y, w) in [(48.0, 30.0), (35.0, 24.0), (22.0, 17.0)]) {
          final copa = Path()
            ..moveTo(50, y - 11)
            ..lineTo(50 - w, y + 15)
            ..quadraticBezierTo(50, y + 19, 50 + w, y + 15)
            ..close();
          c.drawPath(
            copa,
            _grad(Rect.fromLTWH(50 - w, y - 11, w * 2, 30), const Color(0xFF22C55E), const Color(0xFF15803D)),
          );
          c.drawPath(copa, _stroke(const Color(0xFF14532D), 1.9));
        }
        for (final (px, py) in [(34.0, 50.0), (62.0, 44.0)]) {
          c.drawOval(Rect.fromLTWH(px, py, 6.5, 10.5), _fill(const Color(0xFF92400E)));
          c.drawOval(Rect.fromLTWH(px, py, 6.5, 10.5), _stroke(const Color(0xFF451A03), 1.4));
        }
        break;

      case 'encina-dehesa':
      case 'encina-coriacea':
      case 'encinar-seco':
        // Encina mediterránea: tronco oscuro bifurcado y densa copa redondeada verde encina con bellotas
        _sombraSuelo(c, 50, 86, 30, 6.0);
        final troncoEncina = Path()
          ..moveTo(41, 86)
          ..quadraticBezierTo(44, 68, 42, 50)
          ..lineTo(58, 50)
          ..quadraticBezierTo(56, 68, 59, 86)
          ..close();
        c.drawPath(troncoEncina, _fill(const Color(0xFF44403C)));
        c.drawPath(troncoEncina, _stroke(const Color(0xFF1C1917), 2.0));
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 38),
          _grad(const Rect.fromLTWH(16, 20, 68, 38), const Color(0xFF15803D), const Color(0xFF14532D)),
        );
        c.drawOval(const Rect.fromLTWH(16, 20, 68, 38), _stroke(const Color(0xFF052E16), 2.2));
        c.drawOval(const Rect.fromLTWH(26, 25, 46, 18), _fill(const Color(0xFF166534)));
        c.drawOval(const Rect.fromLTWH(47, 38, 6.5, 10), _fill(const Color(0xFF92400E)));
        c.drawArc(const Rect.fromLTWH(46, 35, 8.5, 6), math.pi, math.pi, true, _fill(const Color(0xFF57534E)));
        break;

      case 'olivo-campo':
      case 'olivo-lanceolada':
        // Olivo mediterráneo de tronco retorcido centenario y copa verde plateada con aceitunas
        _sombraSuelo(c, 50, 86, 29, 5.8);
        final troncoOlivo = Path()
          ..moveTo(38, 86)
          ..quadraticBezierTo(47, 68, 41, 50)
          ..lineTo(57, 50)
          ..quadraticBezierTo(53, 68, 62, 86)
          ..close();
        c.drawPath(
          troncoOlivo,
          _grad(const Rect.fromLTWH(38, 50, 24, 36), const Color(0xFF78716C), const Color(0xFF44403C)),
        );
        c.drawPath(troncoOlivo, _stroke(const Color(0xFF292524), 2.0));
        c.drawLine(const Offset(45, 82), const Offset(48, 56), _stroke(const Color(0xFF292524), 1.5));
        c.drawOval(
          const Rect.fromLTWH(18, 22, 64, 34),
          _grad(const Rect.fromLTWH(18, 22, 64, 34), const Color(0xFF84CC16), const Color(0xFF4D7C0F)),
        );
        c.drawOval(const Rect.fromLTWH(18, 22, 64, 34), _stroke(const Color(0xFF365314), 2.1));
        c.drawOval(const Rect.fromLTWH(28, 26, 44, 15), _fill(const Color(0xFFA3E635).withValues(alpha: 0.45)));
        for (final (ox, oy) in [(36.0, 36.0), (58.0, 38.0)]) {
          c.drawOval(Rect.fromLTWH(ox, oy, 5.5, 8), _fill(const Color(0xFF365314)));
          c.drawOval(Rect.fromLTWH(ox, oy, 5.5, 8), _stroke(const Color(0xFF1A2E05), 1.3));
        }
        break;

      case 'formas-hoja':
      case 'hoja-aguja':
        // Emblema conceptual de resistencia invernal: cristal de escarcha y gota de resina protectora (sin dibujar la hoja del reto)
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF0284C7), 2.2));
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          c.drawLine(
            Offset(38 + math.cos(a) * 16, 46 + math.sin(a) * 16),
            Offset(38 - math.cos(a) * 16, 46 - math.sin(a) * 16),
            _stroke(const Color(0xFF0284C7), 2.8),
          );
        }
        final gotaResina = Path()
          ..moveTo(68, 30)
          ..quadraticBezierTo(82, 52, 68, 70)
          ..quadraticBezierTo(54, 52, 68, 30)
          ..close();
        c.drawPath(
          gotaResina,
          _grad(const Rect.fromLTWH(54, 30, 28, 40), const Color(0xFFFACC15), const Color(0xFFD97706)),
        );
        c.drawPath(gotaResina, _stroke(const Color(0xFF78350F), 2.0));
        break;

      case 'hoja-lobulada-aserrada':
        // Emblema conceptual de reposo otoñal: ráfaga de viento de otoño y yema invernal protegida (sin dibujar la hoja del reto)
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFFEF3C7), const Color(0xFFFDE68A)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFFD97706), 2.2));
        for (final y in [34.0, 48.0]) {
          final rafa = Path()
            ..moveTo(18, y)
            ..quadraticBezierTo(42, y - 8, 62, y)
            ..quadraticBezierTo(74, y + 5, 78, y - 3);
          c.drawPath(rafa, _stroke(const Color(0xFFEA580C), 3.0));
        }
        c.drawLine(const Offset(24, 72), const Offset(58, 58), _stroke(const Color(0xFF78350F), 5.0));
        final yema = Path()
          ..moveTo(54, 58)
          ..quadraticBezierTo(68, 46, 76, 54)
          ..quadraticBezierTo(68, 66, 54, 58)
          ..close();
        c.drawPath(yema, _fill(const Color(0xFFB45309)));
        c.drawPath(yema, _stroke(const Color(0xFF451A03), 2.0));
        break;

      case 'hoja-entera-dura':
        // Emblema conceptual de resistencia a la sequía: sol estival y escudo ceroso reteniendo una gota de agua
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(const Rect.fromLTWH(7, 7, 86, 86), const Color(0xFFECFDF5), const Color(0xFFA7F3D0)),
        );
        c.drawCircle(const Offset(50, 50), 43, _stroke(const Color(0xFF059669), 2.2));
        c.drawCircle(const Offset(30, 30), 9, _fill(const Color(0xFFF59E0B)));
        c.drawArc(
          const Rect.fromLTWH(28, 34, 46, 44),
          math.pi * 1.1,
          math.pi * 0.85,
          false,
          _stroke(const Color(0xFFD97706), 3.5),
        );
        final gotaAgua = Path()
          ..moveTo(56, 44)
          ..quadraticBezierTo(70, 62, 56, 74)
          ..quadraticBezierTo(42, 62, 56, 44)
          ..close();
        c.drawPath(gotaAgua, _fill(const Color(0xFF38BDF8)));
        c.drawPath(gotaAgua, _stroke(const Color(0xFF0284C7), 2.0));
        break;

      case 'cedro-aguja':
        // Cedro de porte piramidal escalonado en pisos horizontales con piñas erguidas en barril
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(const Rect.fromLTWH(45, 58, 10, 28), _fill(const Color(0xFF57534E)));
        c.drawRect(const Rect.fromLTWH(45, 58, 10, 28), _stroke(const Color(0xFF292524), 1.9));
        for (final r in [
          const Rect.fromLTWH(18, 48, 64, 13),
          const Rect.fromLTWH(26, 34, 48, 13),
          const Rect.fromLTWH(34, 20, 32, 13),
        ]) {
          final rr = RRect.fromRectAndRadius(r, const Radius.circular(6.5));
          c.drawRRect(rr, _grad(r, const Color(0xFF14B8A6), const Color(0xFF0F766E)));
          c.drawRRect(rr, _stroke(const Color(0xFF115E59), 1.9));
        }
        c.drawOval(const Rect.fromLTWH(34, 41, 6.5, 9), _fill(const Color(0xFFB45309)));
        c.drawOval(const Rect.fromLTWH(59, 27, 6.5, 9), _fill(const Color(0xFFB45309)));
        break;

      case 'castano-aserrada':
        // Castaño de copa amplia con erizos espinosos de castaña
        _sombraSuelo(c, 50, 86, 30, 6.0);
        c.drawRect(const Rect.fromLTWH(43, 52, 14, 34), _fill(const Color(0xFF6B4226)));
        c.drawRect(const Rect.fromLTWH(43, 52, 14, 34), _stroke(const Color(0xFF451A03), 1.9));
        c.drawOval(
          const Rect.fromLTWH(16, 18, 68, 40),
          _grad(const Rect.fromLTWH(16, 18, 68, 40), const Color(0xFF22C55E), const Color(0xFF15803D)),
        );
        c.drawOval(const Rect.fromLTWH(16, 18, 68, 40), _stroke(const Color(0xFF14532D), 2.2));
        for (final cx in [36.0, 62.0]) {
          c.drawCircle(Offset(cx, 40), 7.5, _fill(const Color(0xFF84CC16)));
          c.drawCircle(Offset(cx, 40), 7.5, _stroke(const Color(0xFF365314), 1.5));
          c.drawCircle(Offset(cx, 40), 3.8, _fill(const Color(0xFF78350F)));
        }
        break;

      case 'bosque-clima':
      case 'bosque-atlantico':
        // Emblema de bosque atlántico húmedo: valle templado con lluvia constante todo el año
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF16A34A), 2.2));
        c.drawOval(const Rect.fromLTWH(26, 20, 48, 20), _fill(const Color(0xFF93C5FD)));
        for (final x in [36.0, 50.0, 64.0]) {
          c.drawLine(Offset(x, 42), Offset(x - 3, 50), _stroke(const Color(0xFF0284C7), 2.5));
        }
        c.drawRect(const Rect.fromLTWH(46, 64, 8, 18), _fill(const Color(0xFF78350F)));
        c.drawCircle(const Offset(50, 58), 14, _fill(const Color(0xFF22C55E)));
        break;

      case 'bosque-mediterraneo':
        // Emblema de bosque mediterráneo soleado y seco con veranos calurosos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFD97706), 2.2));
        c.drawCircle(const Offset(32, 30), 10, _fill(const Color(0xFFF59E0B)));
        c.drawArc(const Rect.fromLTWH(16, 66, 68, 24), math.pi, math.pi, true, _fill(const Color(0xFFD97706)));
        c.drawRect(const Rect.fromLTWH(52, 54, 8, 18), _fill(const Color(0xFF57534E)));
        c.drawOval(const Rect.fromLTWH(38, 38, 36, 22), _fill(const Color(0xFF166534)));
        break;

      case 'bosque-montana':
        // Emblema de bosque de alta montaña con cumbres frías y nevadas invernales
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF0284C7), 2.2));
        final cumbre = Path()
          ..moveTo(16, 76)
          ..lineTo(44, 26)
          ..lineTo(72, 76)
          ..close();
        c.drawPath(cumbre, _fill(const Color(0xFF94A3B8)));
        final nieveCumbre = Path()
          ..moveTo(35, 42)
          ..lineTo(44, 26)
          ..lineTo(53, 42)
          ..close();
        c.drawPath(nieveCumbre, _fill(Colors.white));
        final abeto = Path()
          ..moveTo(64, 36)
          ..lineTo(50, 74)
          ..lineTo(78, 74)
          ..close();
        c.drawPath(abeto, _fill(const Color(0xFF15803D)));
        break;

      case 'alcornocal-corcho':
        // Alcornoque: tronco con corcho rugoso gris arriba y saca rojiza de corcho abajo, sin suelo coloreado spoiler
        _sombraSuelo(c, 50, 86, 30, 6.0);
        c.drawRect(const Rect.fromLTWH(42, 48, 16, 16), _fill(const Color(0xFF78716C)));
        c.drawRect(const Rect.fromLTWH(42, 62, 16, 24), _fill(const Color(0xFFC2410C)));
        c.drawRect(const Rect.fromLTWH(42, 48, 16, 38), _stroke(const Color(0xFF431407), 2.0));
        c.drawLine(const Offset(42, 62), const Offset(58, 62), _stroke(const Color(0xFF431407), 1.8));
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 34),
          _grad(const Rect.fromLTWH(16, 20, 68, 34), const Color(0xFF16A34A), const Color(0xFF166534)),
        );
        c.drawOval(const Rect.fromLTWH(16, 20, 68, 34), _stroke(const Color(0xFF14532D), 2.2));
        break;

      case 'abetal-nieve':
        // Abeto blanco piramidal de tronco recto grisáceo, agujas verde-azuladas y piñas erguidas hacia arriba (sin suelo spoiler)
        _sombraSuelo(c, 50, 86, 26, 5.5);
        c.drawRect(const Rect.fromLTWH(45, 60, 10, 26), _fill(const Color(0xFF64748B)));
        c.drawRect(const Rect.fromLTWH(45, 60, 10, 26), _stroke(const Color(0xFF334155), 1.9));
        for (final (y, w) in [(48.0, 26.0), (34.0, 20.0), (20.0, 14.0)]) {
          final piso = Path()
            ..moveTo(50, y - 9)
            ..lineTo(50 - w, y + 15)
            ..lineTo(50 + w, y + 15)
            ..close();
          c.drawPath(piso, _grad(Rect.fromLTWH(50 - w, y - 9, w * 2, 24), const Color(0xFF0D9488), const Color(0xFF115E59)));
          c.drawPath(piso, _stroke(const Color(0xFF134E4A), 1.8));
        }
        // Piñas cilíndricas erguidas (rasgo distintivo del abeto frente al pino)
        c.drawOval(const Rect.fromLTWH(38, 25, 4.5, 9), _fill(const Color(0xFFB45309)));
        c.drawOval(const Rect.fromLTWH(57, 38, 4.5, 9), _fill(const Color(0xFFB45309)));
        break;

      case 'huerta-organos':
      case 'huerta-raiz':
        // Emblema de suelo fértil del huerto con raíz pivotante, pelitos absorbentes y gotas de agua
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFCD34D), 2));
        c.drawArc(const Rect.fromLTWH(10, 14, 80, 74), 0, math.pi, true, _fill(const Color(0xFF78350F)));
        c.drawLine(const Offset(12, 50), const Offset(88, 50), _stroke(const Color(0xFF451A03), 2.5));
        // Brote verde superior y raíz ramificada bajo tierra
        c.drawLine(const Offset(50, 50), const Offset(42, 34), _stroke(const Color(0xFF16A34A), 3.2));
        c.drawLine(const Offset(50, 50), const Offset(58, 34), _stroke(const Color(0xFF16A34A), 3.2));
        final raizEmb = Path()
          ..moveTo(45, 50)
          ..lineTo(55, 50)
          ..lineTo(50, 82)
          ..close();
        c.drawPath(raizEmb, _fill(const Color(0xFFFDE68A)));
        c.drawPath(raizEmb, _stroke(const Color(0xFFD97706), 1.8));
        for (final (y, dx) in [(58.0, -14.0), (64.0, 14.0), (70.0, -10.0), (74.0, 10.0)]) {
          c.drawLine(Offset(50, y), Offset(50 + dx, y + 6), _stroke(const Color(0xFFFEF08A), 2.2));
        }
        c.drawCircle(const Offset(28, 64), 3.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(72, 66), 3.5, _fill(const Color(0xFF38BDF8)));
        break;

      case 'huerta-hoja':
        // Emblema de par de hojas frescas con nervadura al sol
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF86EFAC), 2));
        c.drawCircle(const Offset(28, 28), 8, _fill(const Color(0xFFFACC15)));
        final hojaHuerto = Path()
          ..moveTo(28, 76)
          ..cubicTo(20, 42, 42, 22, 74, 24)
          ..cubicTo(74, 56, 54, 76, 28, 76)
          ..close();
        c.drawPath(
          hojaHuerto,
          _fillGrad(
            const Rect.fromLTWH(22, 22, 54, 56),
            const [Color(0xFF4ADE80), Color(0xFF16A34A)],
          ),
        );
        c.drawPath(hojaHuerto, _stroke(const Color(0xFF14532D), 2.4));
        c.drawLine(const Offset(26, 78), const Offset(66, 30), _stroke(const Color(0xFFDCFCE7), 2.6));
        for (final (x1, y1, x2, y2) in [
          (40.0, 62.0, 32.0, 46.0),
          (46.0, 54.0, 62.0, 56.0),
          (54.0, 44.0, 46.0, 32.0),
        ]) {
          c.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(const Color(0xFFDCFCE7), 1.8));
        }
        break;

      case 'huerta-fruto':
        // Emblema de flor fecundada transformándose en fruto jugoso con semillas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFE4E6)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFDA4AF), 2));
        for (int i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5;
          c.drawCircle(Offset(28 + math.cos(a) * 7, 36 + math.sin(a) * 7), 5, _fill(Colors.white));
        }
        c.drawCircle(const Offset(28, 36), 4, _fill(const Color(0xFFFACC15)));
        c.drawLine(const Offset(40, 42), const Offset(50, 48), _stroke(const Color(0xFFE11D48), 2.8));
        c.drawCircle(const Offset(64, 58), 18, _fill(const Color(0xFFEF4444)));
        c.drawCircle(const Offset(64, 58), 18, _stroke(const Color(0xFF991B1B), 2.2));
        c.drawCircle(const Offset(64, 58), 12, _fill(const Color(0xFFFCA5A5)));
        for (final p in [const Offset(59, 54), const Offset(69, 54), const Offset(59, 63), const Offset(69, 63)]) {
          c.drawOval(Rect.fromCenter(center: p, width: 4, height: 6), _fill(const Color(0xFFFEF08A)));
        }
        break;

      case 'rabano-raiz':
        // Rábano rojo carmesí con punta inferior blanca, raíz fina con pelitos y hojas verdes anchas arriba
        _sombraSuelo(c, 50, 90, 36, 6);
        // Tres hojas espatuladas verdes en abanico con su nervio central
        for (final (dx, ang, col) in [
          (-14.0, -0.45, const Color(0xFF16A34A)),
          (14.0, 0.45, const Color(0xFF16A34A)),
          (0.0, 0.0, const Color(0xFF22C55E)),
        ]) {
          c.save();
          c.translate(50 + dx * 0.3, 32);
          c.rotate(ang);
          final hojaRab = Path()
            ..moveTo(0, 4)
            ..quadraticBezierTo(-11, -10, -7, -22)
            ..quadraticBezierTo(0, -28, 7, -22)
            ..quadraticBezierTo(11, -10, 0, 4)
            ..close();
          c.drawPath(hojaRab, _fill(col));
          c.drawPath(hojaRab, _stroke(const Color(0xFF14532D), 1.8));
          c.drawLine(const Offset(0, 4), const Offset(0, -20), _stroke(const Color(0xFFBBF7D0), 1.8));
          c.restore();
        }
        // Cuerpo globoso del rábano (rojo carmesí arriba y punta blanca abajo)
        final cuerpoRab = Path()
          ..moveTo(50, 28)
          ..cubicTo(76, 28, 78, 60, 56, 72)
          ..lineTo(50, 88)
          ..lineTo(44, 72)
          ..cubicTo(22, 60, 24, 28, 50, 28)
          ..close();
        c.drawPath(
          cuerpoRab,
          _fillGrad(
            const Rect.fromLTWH(24, 28, 52, 60),
            const [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFF9F1239)],
          ),
        );
        // Base blanca típica del rábano y raicillas absorbentes
        final puntaBlanca = Path()
          ..moveTo(35, 63)
          ..quadraticBezierTo(50, 58, 65, 63)
          ..lineTo(56, 72)
          ..lineTo(50, 88)
          ..lineTo(44, 72)
          ..close();
        c.drawPath(puntaBlanca, _fill(const Color(0xFFFFF1F2)));
        c.drawPath(cuerpoRab, _stroke(const Color(0xFF881337), 2.4));
        c.drawOval(const Rect.fromLTWH(35, 36, 9, 14), _fill(Colors.white.withValues(alpha: 0.45)));
        c.drawLine(const Offset(45, 74), const Offset(34, 80), _stroke(const Color(0xFFFDA4AF), 1.8));
        c.drawLine(const Offset(55, 76), const Offset(66, 82), _stroke(const Color(0xFFFDA4AF), 1.8));
        break;

      case 'espinaca-hoja':
        // Manojo atado de hojas tiernas y abullonadas de espinaca con peciolos claros y nervadura ramificada
        _sombraSuelo(c, 50, 88, 42, 7);
        for (final (dx, ang, col1, col2) in [
          (-14.0, -0.32, const Color(0xFF22C55E), const Color(0xFF15803D)),
          (14.0, 0.32, const Color(0xFF22C55E), const Color(0xFF15803D)),
          (0.0, 0.0, const Color(0xFF4ADE80), const Color(0xFF16A34A)),
        ]) {
          c.save();
          c.translate(50 + dx * 0.35, 74);
          c.rotate(ang);
          // Peciolo (rabillo) verde claro
          c.drawLine(const Offset(0, 10), const Offset(0, -10), _stroke(const Color(0xFF86EFAC), 5.0));
          final esp = Path()
            ..moveTo(0, -8)
            ..cubicTo(-22, -14, -24, -42, -10, -54)
            ..quadraticBezierTo(0, -62, 10, -54)
            ..cubicTo(24, -42, 22, -14, 0, -8)
            ..close();
          c.drawPath(
            esp,
            _fillGrad(const Rect.fromLTWH(-22, -60, 44, 54), [col1, col2]),
          );
          c.drawPath(esp, _stroke(const Color(0xFF14532D), 2.2));
          // Nervio central y nervios secundarios
          c.drawLine(const Offset(0, -8), const Offset(0, -50), _stroke(const Color(0xFFBBF7D0), 2.4));
          for (final y in [-20.0, -32.0, -42.0]) {
            c.drawLine(Offset(0, y), Offset(-10, y - 6), _stroke(const Color(0xFF86EFAC), 1.6));
            c.drawLine(Offset(0, y), Offset(10, y - 6), _stroke(const Color(0xFF86EFAC), 1.6));
          }
          c.restore();
        }
        // Cinta de rafia atando los peciolos abajo
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(41, 72, 18, 6), const Radius.circular(3)),
          _fill(const Color(0xFFD97706)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(41, 72, 18, 6), const Radius.circular(3)),
          _stroke(const Color(0xFF78350F), 1.5),
        );
        break;

      case 'fresa-fruto':
        // Fresa roja acorazonada con relieve 3D, cáliz frondoso arriba y aquenios dorados en hoyuelos
        _sombraSuelo(c, 50, 86, 40, 7);
        final fresa = Path()
          ..moveTo(50, 84)
          ..cubicTo(18, 66, 18, 34, 36, 28)
          ..quadraticBezierTo(50, 32, 64, 28)
          ..cubicTo(82, 34, 82, 66, 50, 84)
          ..close();
        c.drawPath(
          fresa,
          _fillGrad(
            const Rect.fromLTWH(20, 26, 60, 58),
            const [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFF9F1239)],
          ),
        );
        c.drawPath(fresa, _stroke(const Color(0xFF881337), 2.5));
        c.drawOval(const Rect.fromLTWH(31, 36, 9, 16), _fill(Colors.white.withValues(alpha: 0.38)));
        for (final p in [
          const Offset(36, 42),
          const Offset(50, 44),
          const Offset(64, 42),
          const Offset(32, 54),
          const Offset(44, 56),
          const Offset(56, 56),
          const Offset(68, 54),
          const Offset(42, 68),
          const Offset(58, 68),
          const Offset(50, 75),
        ]) {
          c.drawOval(Rect.fromCenter(center: Offset(p.dx, p.dy + 1), width: 4.5, height: 6), _fill(const Color(0xFF881337)));
          c.drawOval(Rect.fromCenter(center: p, width: 3.2, height: 4.8), _fill(const Color(0xFFFEF08A)));
        }
        // Pedúnculo y corona estrellada de sépalos verdes
        c.drawLine(const Offset(50, 12), const Offset(50, 26), _stroke(const Color(0xFF15803D), 4.5));
        for (final (dx, dy) in [(-18.0, 32.0), (-9.0, 35.0), (0.0, 36.0), (9.0, 35.0), (18.0, 32.0)]) {
          final sep = Path()
            ..moveTo(50, 23)
            ..quadraticBezierTo(50 + dx * 0.6, 23, 50 + dx, dy)
            ..quadraticBezierTo(50 + dx * 0.3, 30, 50, 27)
            ..close();
          c.drawPath(sep, _fill(const Color(0xFF22C55E)));
          c.drawPath(sep, _stroke(const Color(0xFF14532D), 1.5));
        }
        break;

      case 'recursos-plantas':
      case 'recurso-tuberculo-raiz':
        // Emblema de despensa subterránea: tubérculo de almidón y raíz azucarera bajo tierra
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFE4E6)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFDA4AF), 2));
        c.drawArc(const Rect.fromLTWH(10, 14, 80, 74), 0, math.pi, true, _fill(const Color(0xFF78350F)));
        c.drawLine(const Offset(12, 48), const Offset(88, 48), _stroke(const Color(0xFF451A03), 2.5));
        c.drawOval(const Rect.fromLTWH(22, 54, 28, 20), _fill(const Color(0xFFFBBF24)));
        c.drawOval(const Rect.fromLTWH(22, 54, 28, 20), _stroke(const Color(0xFF92400E), 2.0));
        c.drawCircle(const Offset(66, 62), 11, _fill(const Color(0xFFBE123C)));
        c.drawCircle(const Offset(66, 62), 11, _stroke(const Color(0xFF4C0519), 2.0));
        c.drawLine(const Offset(36, 48), const Offset(36, 30), _stroke(const Color(0xFF16A34A), 3.2));
        c.drawLine(const Offset(66, 48), const Offset(66, 30), _stroke(const Color(0xFF16A34A), 3.2));
        break;

      case 'recurso-bulbo-cereal':
        // Emblema de bulbo laminado en capas y espiga dorada de cereal
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFCD34D), 2));
        c.drawCircle(const Offset(36, 56), 16, _fill(Colors.white));
        for (final r in [16.0, 11.0, 6.0]) {
          c.drawCircle(const Offset(36, 56), r, _stroke(const Color(0xFFD97706), 2.2));
        }
        c.drawLine(const Offset(66, 76), const Offset(66, 24), _stroke(const Color(0xFFB45309), 3.2));
        for (final y in [32.0, 42.0, 52.0, 62.0]) {
          c.drawOval(Rect.fromCenter(center: Offset(61, y), width: 9, height: 6), _fill(const Color(0xFFFACC15)));
          c.drawOval(Rect.fromCenter(center: Offset(71, y), width: 9, height: 6), _fill(const Color(0xFFFACC15)));
          c.drawOval(Rect.fromCenter(center: Offset(61, y), width: 9, height: 6), _stroke(const Color(0xFFB45309), 1.3));
          c.drawOval(Rect.fromCenter(center: Offset(71, y), width: 9, height: 6), _stroke(const Color(0xFFB45309), 1.3));
        }
        break;

      case 'recurso-fibra-aceite':
        // Emblema de bobina textil de algodón y gota dorada de aceite de oliva
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF86EFAC), 2));
        // Bobina de madera e hilo blanco
        c.drawRect(const Rect.fromLTWH(22, 30, 24, 5), _fill(const Color(0xFF92400E)));
        c.drawRect(const Rect.fromLTWH(22, 65, 24, 5), _fill(const Color(0xFF92400E)));
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(24, 35, 20, 30), const Radius.circular(4)),
          _fill(Colors.white),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(24, 35, 20, 30), const Radius.circular(4)),
          _stroke(const Color(0xFF64748B), 2.0),
        );
        for (final y in [42.0, 50.0, 58.0]) {
          c.drawLine(Offset(25, y), Offset(43, y), _stroke(const Color(0xFFCBD5E1), 1.8));
        }
        final gotaAceite = Path()
          ..moveTo(68, 26)
          ..cubicTo(84, 48, 82, 70, 68, 72)
          ..cubicTo(54, 70, 52, 48, 68, 26)
          ..close();
        c.drawPath(
          gotaAceite,
          _fillGrad(const Rect.fromLTWH(52, 26, 32, 46), const [Color(0xFFFACC15), Color(0xFF84CC16)]),
        );
        c.drawPath(gotaAceite, _stroke(const Color(0xFF4D7C0F), 2.2));
        c.drawCircle(const Offset(63, 56), 3.5, _fill(Colors.white.withValues(alpha: 0.6)));
        break;

      case 'patata-tuberculo':
        // Patata arriñonada de piel ocre con sus yemas ("ojos") y media patata cortada delante mostrando el almidón
        _sombraSuelo(c, 50, 84, 62, 9);
        final patata = Path()
          ..moveTo(16, 52)
          ..cubicTo(14, 28, 42, 20, 62, 26)
          ..cubicTo(82, 30, 86, 56, 70, 68)
          ..cubicTo(52, 76, 18, 72, 16, 52)
          ..close();
        c.drawPath(
          patata,
          _fillGrad(
            const Rect.fromLTWH(14, 22, 72, 54),
            const [Color(0xFFFDE68A), Color(0xFFD97706), Color(0xFFB45309)],
          ),
        );
        c.drawPath(patata, _stroke(const Color(0xFF78350F), 2.6));
        c.drawOval(const Rect.fromLTWH(28, 30, 18, 9), _fill(Colors.white.withValues(alpha: 0.35)));
        // Ojos (yemas) del tubérculo con pequeño brote
        for (final (ox, oy) in [(32.0, 44.0), (54.0, 36.0), (44.0, 56.0), (66.0, 48.0)]) {
          c.drawArc(
            Rect.fromCenter(center: Offset(ox, oy), width: 9, height: 5),
            0,
            math.pi,
            false,
            _stroke(const Color(0xFF78350F), 2.2),
          );
          c.drawCircle(Offset(ox, oy - 1.5), 1.8, _fill(const Color(0xFFFEF08A)));
        }
        // Rodaja/mitad delantera mostrando la pulpa blanca amarillenta rica en almidón
        c.drawOval(const Rect.fromLTWH(48, 54, 34, 24), _fill(const Color(0xFF92400E)));
        c.drawOval(const Rect.fromLTWH(50, 55, 30, 21), _fill(const Color(0xFFFEF9C3)));
        c.drawOval(const Rect.fromLTWH(48, 54, 34, 24), _stroke(const Color(0xFF78350F), 2.2));
        break;

      case 'remolacha-raiz':
        // Remolacha morada con hojas verdes de nervios carmesí y rodaja mostrando sus anillos concéntricos
        _sombraSuelo(c, 50, 88, 52, 7);
        // Penacho de 3 hojas verdes con peciolos y venas de color rojo remolacha
        for (final (dx, ang) in [(-14.0, -0.4), (14.0, 0.4), (0.0, 0.0)]) {
          c.save();
          c.translate(46 + dx * 0.3, 32);
          c.rotate(ang);
          final hojaRem = Path()
            ..moveTo(0, 4)
            ..cubicTo(-12, -8, -12, -22, 0, -25)
            ..cubicTo(12, -22, 12, -8, 0, 4)
            ..close();
          c.drawPath(hojaRem, _fill(const Color(0xFF15803D)));
          c.drawPath(hojaRem, _stroke(const Color(0xFF14532D), 1.8));
          c.drawLine(const Offset(0, 6), const Offset(0, -21), _stroke(const Color(0xFFF43F5E), 2.4));
          c.restore();
        }
        // Raíz globosa morada terminada en cola fina
        final raizRem = Path()
          ..moveTo(46, 30)
          ..cubicTo(72, 30, 74, 62, 52, 72)
          ..lineTo(46, 88)
          ..lineTo(40, 72)
          ..cubicTo(18, 62, 20, 30, 46, 30)
          ..close();
        c.drawPath(
          raizRem,
          _fillGrad(
            const Rect.fromLTWH(20, 30, 52, 58),
            const [Color(0xFFBE123C), Color(0xFF881337), Color(0xFF4C0519)],
          ),
        );
        c.drawPath(raizRem, _stroke(const Color(0xFF4C0519), 2.5));
        c.drawOval(const Rect.fromLTWH(31, 38, 8, 12), _fill(Colors.white.withValues(alpha: 0.28)));
        // Rodaja cortada a la derecha mostrando los anillos concéntricos morados y rosas
        c.drawCircle(const Offset(68, 66), 15, _fill(const Color(0xFF881337)));
        c.drawCircle(const Offset(68, 66), 15, _stroke(const Color(0xFF4C0519), 2.2));
        c.drawCircle(const Offset(68, 66), 11, _stroke(const Color(0xFFFDA4AF), 2.0));
        c.drawCircle(const Offset(68, 66), 6, _stroke(const Color(0xFFFDA4AF), 1.8));
        c.drawCircle(const Offset(68, 66), 2, _fill(const Color(0xFFFDA4AF)));
        break;

      case 'cebolla-bulbo':
        // Bulbo de cebolla dorada con túnicas papiráceas, cuello seco, raicillas y corte en capas blancas
        _sombraSuelo(c, 50, 88, 52, 7);
        // Brotes tubulares verdes asomando del cuello superior
        c.drawLine(const Offset(46, 24), const Offset(40, 10), _stroke(const Color(0xFF16A34A), 3.8));
        c.drawLine(const Offset(48, 24), const Offset(52, 8), _stroke(const Color(0xFF22C55E), 4.0));
        final bulbo = Path()
          ..moveTo(46, 20)
          ..cubicTo(52, 30, 76, 40, 72, 66)
          ..quadraticBezierTo(62, 78, 46, 78)
          ..quadraticBezierTo(30, 78, 20, 66)
          ..cubicTo(16, 40, 40, 30, 46, 20)
          ..close();
        c.drawPath(
          bulbo,
          _fillGrad(
            const Rect.fromLTWH(18, 20, 56, 58),
            const [Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFF92400E)],
          ),
        );
        c.drawPath(bulbo, _stroke(const Color(0xFF78350F), 2.5));
        // Líneas curvas meridianas de la túnica seca y cabellera de raíces en la base
        for (final dx in [-14.0, -6.0, 4.0, 12.0]) {
          final nerv = Path()
            ..moveTo(46, 23)
            ..quadraticBezierTo(46 + dx * 1.6, 52, 46 + dx * 0.5, 77);
          c.drawPath(nerv, _stroke(const Color(0xFF92400E), 1.6));
        }
        for (final dx in [-10.0, -5.0, 0.0, 5.0, 10.0]) {
          c.drawLine(Offset(46 + dx * 0.6, 78), Offset(46 + dx, 87), _stroke(const Color(0xFF78350F), 1.8));
        }
        // Media cebolla cortada delante enseñando las capas blancas concéntricas
        c.drawCircle(const Offset(68, 66), 15, _fill(const Color(0xFFD97706)));
        c.drawCircle(const Offset(68, 66), 13.5, _fill(const Color(0xFFFFFBEB)));
        c.drawCircle(const Offset(68, 66), 15, _stroke(const Color(0xFF78350F), 2.0));
        c.drawCircle(const Offset(68, 66), 9.5, _stroke(const Color(0xFFF59E0B), 1.8));
        c.drawCircle(const Offset(68, 66), 5.0, _stroke(const Color(0xFFF59E0B), 1.8));
        break;

      case 'trigo-harina':
        // Dos espigas doradas de trigo trenzado con aristas (barbillas) y montoncito de harina blanca en la base
        _sombraSuelo(c, 50, 88, 54, 7);
        for (final (bx, ang) in [(36.0, -0.16), (52.0, 0.05)]) {
          c.save();
          c.translate(bx, 84);
          c.rotate(ang);
          c.drawLine(const Offset(0, 0), const Offset(0, -64), _stroke(const Color(0xFFB45309), 3.4));
          // Hoja envainadora dorada en el tallo
          final hojaTrigo = Path()
            ..moveTo(0, -18)
            ..quadraticBezierTo(-16, -32, -18, -46)
            ..quadraticBezierTo(-8, -34, 0, -24);
          c.drawPath(hojaTrigo, _fill(const Color(0xFFF59E0B)));
          // Barbillas (aristas) superiores
          for (final y in [-60.0, -50.0, -40.0, -30.0]) {
            c.drawLine(Offset(-6, y), Offset(-14, y - 12), _stroke(const Color(0xFFD97706), 1.3));
            c.drawLine(Offset(6, y), Offset(14, y - 12), _stroke(const Color(0xFFD97706), 1.3));
            c.drawOval(Rect.fromCenter(center: Offset(-5, y), width: 11, height: 7), _fill(const Color(0xFFFACC15)));
            c.drawOval(Rect.fromCenter(center: Offset(5, y), width: 11, height: 7), _fill(const Color(0xFFFACC15)));
            c.drawOval(Rect.fromCenter(center: Offset(-5, y), width: 11, height: 7), _stroke(const Color(0xFF92400E), 1.4));
            c.drawOval(Rect.fromCenter(center: Offset(5, y), width: 11, height: 7), _stroke(const Color(0xFF92400E), 1.4));
          }
          c.drawOval(Rect.fromCenter(center: const Offset(0, -66), width: 8, height: 11), _fill(const Color(0xFFFACC15)));
          c.drawOval(Rect.fromCenter(center: const Offset(0, -66), width: 8, height: 11), _stroke(const Color(0xFF92400E), 1.4));
          c.restore();
        }
        // Cuenco/montón de harina blanca recién molida a la derecha
        final harina = Path()
          ..moveTo(52, 82)
          ..quadraticBezierTo(68, 58, 84, 82)
          ..close();
        c.drawPath(harina, _fill(const Color(0xFFFFFBEB)));
        c.drawPath(harina, _stroke(const Color(0xFFD97706), 2.0));
        break;

      case 'algodon-fibra':
        // Cápsula leñosa abierta en estrella sosteniendo un copo blanco esponjoso de algodón
        _sombraSuelo(c, 50, 88, 44, 7);
        c.drawLine(const Offset(50, 86), const Offset(50, 58), _stroke(const Color(0xFF57534E), 4.5));
        // Brácteas/valvas leñosas marrones abiertas en la base de la cápsula
        for (final (dx, dy) in [(-24.0, 52.0), (24.0, 52.0), (-14.0, 68.0), (14.0, 68.0)]) {
          final valva = Path()
            ..moveTo(50, 60)
            ..quadraticBezierTo(50 + dx * 0.5, 66, 50 + dx, dy)
            ..quadraticBezierTo(50 + dx * 0.6, 54, 50, 56)
            ..close();
          c.drawPath(valva, _fill(const Color(0xFF78350F)));
          c.drawPath(valva, _stroke(const Color(0xFF451A03), 1.8));
        }
        // Cuatro lóbulos blancos esponjosos de fibra de algodón con volumen suave
        for (final (cx, cy, r) in [
          (36.0, 44.0, 15.0),
          (64.0, 44.0, 15.0),
          (50.0, 30.0, 16.0),
          (50.0, 48.0, 15.0),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(Colors.white));
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 2),
            -math.pi * 0.8,
            math.pi * 1.3,
            false,
            _stroke(const Color(0xFF94A3B8), 2.2),
          );
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, cy + 2), width: r * 1.4, height: r * 1.2),
            0.2,
            math.pi * 0.6,
            false,
            _stroke(const Color(0xFFE2E8F0), 2.5),
          );
        }
        break;

      case 'aceituna-aceite':
        // Rama de olivo con hojas verde-plateadas, aceitunas brillantes y gota de aceite de oliva
        _sombraSuelo(c, 50, 88, 54, 7);
        c.drawLine(const Offset(14, 28), const Offset(84, 38), _stroke(const Color(0xFF78350F), 4.2));
        // Hojas lanceoladas de olivo (haz verde y envés plateado)
        for (final (ox, oy, ang, col) in [
          (28.0, 22.0, -0.45, const Color(0xFF4D7C0F)),
          (52.0, 24.0, -0.35, const Color(0xFF65A30D)),
          (72.0, 28.0, -0.25, const Color(0xFF94A3B8)),
        ]) {
          c.save();
          c.translate(ox, oy);
          c.rotate(ang);
          c.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 9), _fill(col));
          c.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 9), _stroke(const Color(0xFF365314), 1.6));
          c.restore();
        }
        // Tres aceitunas colgando (dos verdes y una morada en envero)
        for (final (ax, ay, col1, col2) in [
          (30.0, 56.0, const Color(0xFF84CC16), const Color(0xFF4D7C0F)),
          (52.0, 60.0, const Color(0xFF65A30D), const Color(0xFF365314)),
          (72.0, 56.0, const Color(0xFF701A75), const Color(0xFF3B0764)),
        ]) {
          c.drawLine(Offset(ax, 33), Offset(ax, ay - 10), _stroke(const Color(0xFF65A30D), 2.2));
          final rectAc = Rect.fromCenter(center: Offset(ax, ay), width: 18, height: 24);
          c.drawOval(rectAc, _fillGrad(rectAc, [col1, col2]));
          c.drawOval(rectAc, _stroke(const Color(0xFF1A2E05), 2.2));
          c.drawOval(Rect.fromCenter(center: Offset(ax - 3.5, ay - 4), width: 4, height: 7), _fill(Colors.white.withValues(alpha: 0.45)));
        }
        // Gotita dorada de aceite bajo la aceituna central
        final gotaOliva = Path()
          ..moveTo(52, 74)
          ..quadraticBezierTo(58, 82, 52, 86)
          ..quadraticBezierTo(46, 82, 52, 74)
          ..close();
        c.drawPath(gotaOliva, _fill(const Color(0xFFFACC15)));
        c.drawPath(gotaOliva, _stroke(const Color(0xFFB45309), 1.5));
        break;

      case 'partes-comestibles':
      case 'huerto-raiz-tallo':
        // Emblema partido de raíz subterránea con pelos absorbentes y tallo aéreo con nudos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFCD34D), 2));
        c.drawArc(const Rect.fromLTWH(10, 14, 80, 74), 0, math.pi, true, _fill(const Color(0xFF78350F)));
        c.drawLine(const Offset(12, 50), const Offset(88, 50), _stroke(const Color(0xFF451A03), 2.5));
        // Tallo verde con nudos arriba y raíz ramificada abajo
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(44, 18, 12, 32), const Radius.circular(4)),
          _fill(const Color(0xFF16A34A)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(44, 18, 12, 32), const Radius.circular(4)),
          _stroke(const Color(0xFF14532D), 2.0),
        );
        c.drawLine(const Offset(44, 30), const Offset(56, 30), _stroke(const Color(0xFF86EFAC), 2.0));
        c.drawLine(const Offset(44, 40), const Offset(56, 40), _stroke(const Color(0xFF86EFAC), 2.0));
        c.drawLine(const Offset(50, 50), const Offset(50, 80), _stroke(const Color(0xFFFDE68A), 4.5));
        c.drawLine(const Offset(50, 60), const Offset(34, 74), _stroke(const Color(0xFFFDE68A), 3.0));
        c.drawLine(const Offset(50, 64), const Offset(66, 76), _stroke(const Color(0xFFFDE68A), 3.0));
        break;

      case 'zanahoria-raiz':
        // Zanahoria naranja con hombros redondeados, hojas plumosas verdes arriba y pelitos absorbentes laterales
        _sombraSuelo(c, 50, 90, 34, 6);
        // Frondes verdes divididas (hojas plumosas típicas de la zanahoria)
        for (final (dx, dy) in [(-12.0, 10.0), (0.0, 6.0), (12.0, 10.0)]) {
          c.drawLine(const Offset(50, 28), Offset(50 + dx, dy), _stroke(const Color(0xFF15803D), 3.5));
          for (final t in [0.45, 0.75, 1.0]) {
            final px = 50 + dx * t;
            final py = 28 + (dy - 28) * t;
            c.drawOval(Rect.fromCenter(center: Offset(px - 4, py), width: 7, height: 4), _fill(const Color(0xFF22C55E)));
            c.drawOval(Rect.fromCenter(center: Offset(px + 4, py), width: 7, height: 4), _fill(const Color(0xFF22C55E)));
          }
        }
        // Raíz principal cónica redondeada con degradado naranja
        final zan = Path()
          ..moveTo(32, 32)
          ..quadraticBezierTo(50, 24, 68, 32)
          ..cubicTo(70, 44, 58, 72, 50, 88)
          ..cubicTo(42, 72, 30, 44, 32, 32)
          ..close();
        c.drawPath(
          zan,
          _fillGrad(
            const Rect.fromLTWH(30, 26, 40, 62),
            const [Color(0xFFFB923C), Color(0xFFEA580C), Color(0xFFC2410C)],
          ),
        );
        c.drawPath(zan, _stroke(const Color(0xFF9A3412), 2.5));
        // Brillo vertical, surcos transversales y pelitos absorbentes laterales
        c.drawLine(const Offset(39, 34), const Offset(46, 72), _stroke(const Color(0xFFFED7AA).withValues(alpha: 0.65), 3.0));
        for (final (y, w) in [(42.0, 10.0), (54.0, 8.0), (66.0, 6.0), (76.0, 4.0)]) {
          c.drawLine(Offset(50 - w, y), Offset(50 + w * 0.6, y), _stroke(const Color(0xFF9A3412), 1.8));
        }
        c.drawLine(const Offset(35, 48), const Offset(25, 52), _stroke(const Color(0xFFFDBA74), 1.8));
        c.drawLine(const Offset(63, 56), const Offset(73, 60), _stroke(const Color(0xFFFDBA74), 1.8));
        c.drawLine(const Offset(40, 68), const Offset(30, 73), _stroke(const Color(0xFFFDBA74), 1.8));
        break;

      case 'esparrago-tallo':
        // Manojo de 3 espárragos verdes (turiones) con nudos escamosos, yema apical imbricada y cinta de rafia
        _sombraSuelo(c, 50, 88, 46, 7);
        for (final (x, yTop, h) in [(35.0, 22.0, 62.0), (65.0, 22.0, 62.0), (50.0, 14.0, 70.0)]) {
          final rectTallo = Rect.fromLTWH(x - 6.5, yTop + 12, 13, h - 12);
          c.drawRRect(
            RRect.fromRectAndRadius(rectTallo, const Radius.circular(5)),
            _fillGrad(rectTallo, const [Color(0xFF4ADE80), Color(0xFF16A34A), Color(0xFF15803D)]),
          );
          // Base blanquecina tierna del corte inferior
          c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, yTop + h - 8, 12, 8), const Radius.circular(3)),
            _fill(const Color(0xFFDCFCE7)),
          );
          c.drawRRect(
            RRect.fromRectAndRadius(rectTallo, const Radius.circular(5)),
            _stroke(const Color(0xFF14532D), 2.0),
          );
          // Escamitas triangulares en los nudos del tallo
          for (final ny in [yTop + 26, yTop + 42]) {
            final escama = Path()
              ..moveTo(x - 6, ny)
              ..lineTo(x, ny - 6)
              ..lineTo(x + 6, ny)
              ..close();
            c.drawPath(escama, _fill(const Color(0xFF166534)));
          }
          // Yema apical en punta con escamas superpuestas verde-moradas
          final yema = Path()
            ..moveTo(x, yTop)
            ..cubicTo(x + 10, yTop + 6, x + 9, yTop + 16, x + 6.5, yTop + 16)
            ..lineTo(x - 6.5, yTop + 16)
            ..cubicTo(x - 9, yTop + 16, x - 10, yTop + 6, x, yTop)
            ..close();
          c.drawPath(yema, _fill(const Color(0xFF14532D)));
          c.drawPath(yema, _stroke(const Color(0xFF052E16), 2.0));
          for (final sy in [yTop + 5, yTop + 10, yTop + 14]) {
            c.drawLine(Offset(x - 5, sy), Offset(x, sy - 4), _stroke(const Color(0xFF86EFAC), 1.5));
            c.drawLine(Offset(x + 5, sy), Offset(x, sy - 4), _stroke(const Color(0xFF86EFAC), 1.5));
          }
        }
        // Cinta de rafia ocre atando el manojo por la mitad
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(26, 56, 48, 7), const Radius.circular(3.5)),
          _fill(const Color(0xFFF59E0B)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(26, 56, 48, 7), const Radius.circular(3.5)),
          _stroke(const Color(0xFF92400E), 1.8),
        );
        c.drawOval(const Rect.fromLTWH(44, 54, 12, 11), _fill(const Color(0xFFD97706)));
        c.drawOval(const Rect.fromLTWH(44, 54, 12, 11), _stroke(const Color(0xFF78350F), 1.6));
        break;

      case 'huerto-hoja-flor':
        // Emblema de lámina foliar con nervios y capullo floral cerrado de brácteas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFF86EFAC), 2));
        final lamHoja = Path()
          ..moveTo(20, 72)
          ..cubicTo(16, 40, 32, 24, 54, 28)
          ..cubicTo(52, 54, 40, 70, 20, 72)
          ..close();
        c.drawPath(lamHoja, _fill(const Color(0xFF22C55E)));
        c.drawPath(lamHoja, _stroke(const Color(0xFF14532D), 2.0));
        c.drawLine(const Offset(20, 72), const Offset(48, 32), _stroke(const Color(0xFFDCFCE7), 2.0));
        // Capullo floral escamoso a la derecha
        c.drawLine(const Offset(68, 62), const Offset(68, 76), _stroke(const Color(0xFF15803D), 4.0));
        for (final (dx, dy) in [(-8.0, 50.0), (8.0, 50.0), (0.0, 42.0)]) {
          final brac = Path()
            ..moveTo(68 + dx, dy - 12)
            ..quadraticBezierTo(68 + dx + 8, dy, 68 + dx, dy + 10)
            ..quadraticBezierTo(68 + dx - 8, dy, 68 + dx, dy - 12)
            ..close();
          c.drawPath(brac, _fill(const Color(0xFF16A34A)));
          c.drawPath(brac, _stroke(const Color(0xFF14532D), 1.6));
        }
        break;

      case 'lechuga-hoja':
        // Cogollo fresco de lechuga con hojas exteriores rizadas y nervios blancos crujientes desde el tronco
        _sombraSuelo(c, 50, 86, 58, 8);
        // Corona exterior de hojas anchas y onduladas verde intenso
        for (final (cx, cy, r) in [
          (28.0, 48.0, 18.0),
          (72.0, 48.0, 18.0),
          (36.0, 32.0, 17.0),
          (64.0, 32.0, 17.0),
          (50.0, 26.0, 18.0),
          (26.0, 64.0, 16.0),
          (74.0, 64.0, 16.0),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(const Color(0xFF16A34A)));
          c.drawCircle(Offset(cx, cy), r, _stroke(const Color(0xFF14532D), 2.0));
        }
        // Capa intermedia de hojas rizadas verde vivo
        for (final (cx, cy, r) in [
          (36.0, 48.0, 16.0),
          (64.0, 48.0, 16.0),
          (50.0, 36.0, 17.0),
          (38.0, 64.0, 15.0),
          (62.0, 64.0, 15.0),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(const Color(0xFF4ADE80)));
          c.drawCircle(Offset(cx, cy), r, _stroke(const Color(0xFF15803D), 1.8));
        }
        // Cogollo tierno central verde claro con pencas/nervios blancos ramificados
        final cogollo = Path()
          ..moveTo(50, 82)
          ..cubicTo(28, 78, 28, 40, 50, 34)
          ..cubicTo(72, 40, 72, 78, 50, 82)
          ..close();
        c.drawPath(cogollo, _fill(const Color(0xFF86EFAC)));
        c.drawPath(cogollo, _stroke(const Color(0xFF15803D), 2.0));
        // Troncho blanco en la base y nervios blancos en abanico
        final penca = Path()
          ..moveTo(43, 82)
          ..lineTo(47, 42)
          ..lineTo(53, 42)
          ..lineTo(57, 82)
          ..close();
        c.drawPath(penca, _fill(const Color(0xFFF0FDF4)));
        for (final (x2, y2) in [(32.0, 48.0), (68.0, 48.0), (36.0, 34.0), (64.0, 34.0), (26.0, 62.0), (74.0, 62.0)]) {
          c.drawLine(const Offset(50, 74), Offset(x2, y2), _stroke(const Color(0xFFDCFCE7), 2.6));
        }
        break;

      case 'alcachofa-flor':
        // Alcachofa reconocible con tallo estriado, hojas arqueadas en la base y filas de brácteas puntiagudas superpuestas
        _sombraSuelo(c, 50, 88, 42, 7);
        // Tallo grueso estriado y dos hojas lobuladas en la base
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(44, 62, 12, 26), const Radius.circular(4)),
          _fill(const Color(0xFF15803D)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(44, 62, 12, 26), const Radius.circular(4)),
          _stroke(const Color(0xFF14532D), 2.0),
        );
        final hojaIzq = Path()
          ..moveTo(45, 76)
          ..quadraticBezierTo(20, 72, 16, 56)
          ..quadraticBezierTo(28, 62, 45, 68)
          ..close();
        final hojaDer = Path()
          ..moveTo(55, 76)
          ..quadraticBezierTo(80, 72, 84, 56)
          ..quadraticBezierTo(72, 62, 55, 68)
          ..close();
        c.drawPath(hojaIzq, _fill(const Color(0xFF16A34A)));
        c.drawPath(hojaDer, _fill(const Color(0xFF16A34A)));
        c.drawPath(hojaIzq, _stroke(const Color(0xFF14532D), 1.8));
        c.drawPath(hojaDer, _stroke(const Color(0xFF14532D), 1.8));

        // Función local para dibujar cada bráctea (escama puntiaguda de la alcachofa)
        void dibujarBractea(double cx, double cy, double w, double h, Color col, {double ang = 0}) {
          c.save();
          c.translate(cx, cy);
          c.rotate(ang);
          final b = Path()
            ..moveTo(0, -h * 0.55)
            ..cubicTo(w * 0.65, -h * 0.15, w * 0.6, h * 0.45, 0, h * 0.5)
            ..cubicTo(-w * 0.6, h * 0.45, -w * 0.65, -h * 0.15, 0, -h * 0.55)
            ..close();
          c.drawPath(b, _fill(col));
          // Toque morado suave en la puntita superior típico de muchas alcachofas
          final puntaMorada = Path()
            ..moveTo(0, -h * 0.55)
            ..quadraticBezierTo(w * 0.22, -h * 0.3, 0, -h * 0.25)
            ..quadraticBezierTo(-w * 0.22, -h * 0.3, 0, -h * 0.55)
            ..close();
          c.drawPath(puntaMorada, _fill(const Color(0xFF7E22CE).withValues(alpha: 0.45)));
          c.drawPath(b, _stroke(const Color(0xFF14532D), 2.0));
          c.restore();
        }

        // Corona superior (punta cerrada del capullo)
        dibujarBractea(42, 26, 16, 22, const Color(0xFF86EFAC), ang: -0.18);
        dibujarBractea(58, 26, 16, 22, const Color(0xFF86EFAC), ang: 0.18);
        dibujarBractea(50, 22, 18, 24, const Color(0xFF4ADE80));
        // Fila media-alta de brácteas imbricadas
        dibujarBractea(32, 36, 18, 24, const Color(0xFF22C55E), ang: -0.28);
        dibujarBractea(68, 36, 18, 24, const Color(0xFF22C55E), ang: 0.28);
        dibujarBractea(41, 36, 19, 25, const Color(0xFF4ADE80), ang: -0.10);
        dibujarBractea(59, 36, 19, 25, const Color(0xFF4ADE80), ang: 0.10);
        // Fila media-baja
        dibujarBractea(28, 48, 19, 24, const Color(0xFF16A34A), ang: -0.35);
        dibujarBractea(72, 48, 19, 24, const Color(0xFF16A34A), ang: 0.35);
        dibujarBractea(39, 49, 20, 25, const Color(0xFF22C55E), ang: -0.14);
        dibujarBractea(61, 49, 20, 25, const Color(0xFF22C55E), ang: 0.14);
        dibujarBractea(50, 46, 21, 26, const Color(0xFF4ADE80));
        // Fila basal de brácteas exteriores abrazando el receptáculo
        dibujarBractea(34, 58, 18, 20, const Color(0xFF15803D), ang: -0.32);
        dibujarBractea(66, 58, 18, 20, const Color(0xFF15803D), ang: 0.32);
        dibujarBractea(44, 60, 18, 20, const Color(0xFF16A34A), ang: -0.1);
        dibujarBractea(56, 60, 18, 20, const Color(0xFF16A34A), ang: 0.1);
        break;

      case 'huerto-fruto-semilla':
        // Emblema de gajo de fruto jugoso y vaina con semillas redondas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFE4E6)));
        c.drawCircle(const Offset(50, 50), 42, _stroke(const Color(0xFFFDA4AF), 2));
        c.drawArc(const Rect.fromLTWH(16, 20, 44, 38), 0, math.pi, true, _fill(const Color(0xFFEF4444)));
        c.drawArc(const Rect.fromLTWH(16, 20, 44, 38), 0, math.pi, true, _stroke(const Color(0xFF991B1B), 2.0));
        c.drawCircle(const Offset(32, 46), 3, _fill(const Color(0xFFFEF08A)));
        c.drawCircle(const Offset(44, 46), 3, _fill(const Color(0xFFFEF08A)));
        final miniVaina = Path()
          ..moveTo(36, 72)
          ..quadraticBezierTo(58, 50, 82, 58)
          ..quadraticBezierTo(62, 82, 36, 72)
          ..close();
        c.drawPath(miniVaina, _fill(const Color(0xFF16A34A)));
        c.drawPath(miniVaina, _stroke(const Color(0xFF14532D), 2.0));
        for (final (px, py) in [(50.0, 67.0), (60.0, 64.0), (70.0, 61.0)]) {
          c.drawCircle(Offset(px, py), 4.5, _fill(const Color(0xFF86EFAC)));
        }
        break;

      case 'tomate-fruto':
        // Tomate rojo acharolado con gajos suaves, brillo y cáliz estrellado verde con rabillo
        _sombraSuelo(c, 50, 86, 52, 8);
        final rectTom = const Rect.fromLTWH(18, 28, 64, 54);
        c.drawOval(
          rectTom,
          _fillGrad(
            rectTom,
            const [Color(0xFFF87171), Color(0xFFEF4444), Color(0xFFB91C1C)],
          ),
        );
        c.drawOval(rectTom, _stroke(const Color(0xFF7F1D1D), 2.6));
        // Surcos suaves de los gajos y brillo especular blanco
        c.drawArc(const Rect.fromLTWH(32, 30, 36, 50), -math.pi * 0.4, math.pi * 0.8, false, _stroke(const Color(0xFFDC2626), 1.8));
        c.drawOval(const Rect.fromLTWH(27, 38, 12, 18), _fill(Colors.white.withValues(alpha: 0.45)));
        // Pedúnculo verde curvado y cáliz estrellado de 5 sépalos largos
        c.drawPath(
          Path()
            ..moveTo(50, 31)
            ..quadraticBezierTo(52, 18, 58, 14),
          _stroke(const Color(0xFF15803D), 4.5),
        );
        for (final (dx, dy) in [(-22.0, 36.0), (-12.0, 42.0), (0.0, 44.0), (12.0, 42.0), (22.0, 36.0)]) {
          final sepTom = Path()
            ..moveTo(50, 28)
            ..quadraticBezierTo(50 + dx * 0.5, 26, 50 + dx, dy)
            ..quadraticBezierTo(50 + dx * 0.4, 34, 50, 32)
            ..close();
          c.drawPath(sepTom, _fill(const Color(0xFF16A34A)));
          c.drawPath(sepTom, _stroke(const Color(0xFF14532D), 1.6));
        }
        break;

      case 'guisante-vaina':
      case 'guisante-semilla':
        // Vaina verde curvada con su cáliz y rabillo, abierta mostrando 5 semillas esféricas brillantes
        _sombraSuelo(c, 50, 84, 60, 8);
        // Rabillo y pequeño cáliz en el extremo izquierdo
        c.drawLine(const Offset(10, 56), const Offset(18, 60), _stroke(const Color(0xFF15803D), 4.0));
        // Valva trasera e interior de la vaina abierta
        final vainaFondo = Path()
          ..moveTo(16, 60)
          ..cubicTo(36, 22, 66, 18, 88, 32)
          ..cubicTo(72, 68, 44, 78, 16, 60)
          ..close();
        c.drawPath(vainaFondo, _fill(const Color(0xFF15803D)));
        c.drawPath(vainaFondo, _stroke(const Color(0xFF14532D), 2.5));
        final cavidad = Path()
          ..moveTo(22, 58)
          ..cubicTo(38, 30, 64, 26, 82, 35)
          ..cubicTo(68, 60, 44, 68, 22, 58)
          ..close();
        c.drawPath(cavidad, _fill(const Color(0xFFDCFCE7)));
        // Fila de 5 guisantes redondos en 3D dentro de la vaina
        for (final (gx, gy, r) in [
          (30.0, 54.0, 6.8),
          (41.0, 50.0, 7.6),
          (53.0, 46.0, 8.0),
          (65.0, 42.0, 7.4),
          (75.0, 38.0, 6.2),
        ]) {
          final rectG = Rect.fromCircle(center: Offset(gx, gy), radius: r);
          c.drawCircle(Offset(gx, gy), r, _fillGrad(rectG, const [Color(0xFF86EFAC), Color(0xFF16A34A)]));
          c.drawCircle(Offset(gx, gy), r, _stroke(const Color(0xFF14532D), 1.8));
          c.drawCircle(Offset(gx - r * 0.3, gy - r * 0.3), r * 0.28, _fill(Colors.white.withValues(alpha: 0.65)));
        }
        // Borde inferior de la valva delantera abrazando los guisantes
        final valvaDelantera = Path()
          ..moveTo(16, 60)
          ..quadraticBezierTo(48, 60, 88, 32)
          ..cubicTo(72, 72, 44, 80, 16, 60)
          ..close();
        c.drawPath(
          valvaDelantera,
          _fillGrad(
            const Rect.fromLTWH(16, 32, 72, 48),
            const [Color(0xFF4ADE80), Color(0xFF16A34A)],
          ),
        );
        c.drawPath(valvaDelantera, _stroke(const Color(0xFF14532D), 2.4));
        break;

      case 'savia-planta':
      case 'proceso-savia-bruta':
      case 'savia-bruta':
        // Emblema de gota azul con sales minerales y flecha ascendente
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        final gotaBruta = Path()
          ..moveTo(50, 22)
          ..quadraticBezierTo(72, 50, 66, 70)
          ..quadraticBezierTo(50, 84, 34, 70)
          ..quadraticBezierTo(28, 50, 50, 22);
        c.drawPath(gotaBruta, _fill(const Color(0xFF38BDF8)));
        c.drawLine(const Offset(50, 68), const Offset(50, 38), _stroke(Colors.white, 3.5));
        break;

      case 'absorcion-raiz':
        // Pelos absorbentes de la raíz tomando agua bajo tierra
        c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(16, 36, 68, 48), const Radius.circular(12)),
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(const Offset(50, 18), const Offset(50, 74), _stroke(const Color(0xFFFDE68A), 6));
        c.drawLine(const Offset(50, 48), const Offset(28, 64), _stroke(const Color(0xFFFDE68A), 3.5));
        c.drawLine(const Offset(50, 54), const Offset(72, 70), _stroke(const Color(0xFFFDE68A), 3.5));
        c.drawCircle(const Offset(26, 52), 4.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(72, 54), 4.5, _fill(const Color(0xFF38BDF8)));
        break;

      case 'subida-xilema':
      case 'ascenso-tallo':
        // Tallo verde cortado mostrando los conductos azules del xilema subiendo
        c.drawRect(const Rect.fromLTWH(34, 18, 32, 66), _fill(const Color(0xFF16A34A)));
        c.drawLine(const Offset(44, 78), const Offset(44, 24), _stroke(const Color(0xFF38BDF8), 4));
        c.drawLine(const Offset(56, 78), const Offset(56, 24), _stroke(const Color(0xFF38BDF8), 4));
        break;

      case 'proceso-fotosintesis':
      case 'fotosintesis-hoja':
        // Emblema de fábrica solar en la hoja
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF9C3)));
        c.drawCircle(const Offset(32, 32), 11, _fill(const Color(0xFFFACC15)));
        c.drawOval(const Rect.fromLTWH(38, 44, 38, 24), _fill(const Color(0xFF22C55E)));
        break;

      case 'captura-luz-sol':
      case 'clorofila-sol':
        // Rayos de sol incidiendo sobre los cloroplastos verdes de la hoja
        c.drawCircle(const Offset(26, 26), 12, _fill(const Color(0xFFFACC15)));
        c.drawLine(const Offset(38, 38), const Offset(56, 54), _stroke(const Color(0xFFF59E0B), 3));
        final hojaFoto = Path()
          ..moveTo(32, 76)
          ..quadraticBezierTo(38, 36, 82, 34)
          ..quadraticBezierTo(74, 76, 32, 76);
        c.drawPath(hojaFoto, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaFoto, _stroke(const Color(0xFF15803D), 2.5));
        break;

      case 'entrada-co2-hoja':
      case 'estomas-aire':
        // Poros microscópicos (estomas) abriéndose en el envés de la hoja
        c.drawCircle(const Offset(50, 50), 36, _fill(const Color(0xFF4ADE80)));
        c.drawArc(const Rect.fromLTWH(30, 34, 40, 32), math.pi * 0.5, math.pi, false, _stroke(const Color(0xFF15803D), 6));
        c.drawArc(const Rect.fromLTWH(30, 34, 40, 32), -math.pi * 0.5, math.pi, false, _stroke(const Color(0xFF15803D), 6));
        c.drawOval(const Rect.fromLTWH(42, 40, 16, 20), _fill(const Color(0xFFE0F2FE)));
        break;

      case 'proceso-savia-elaborada':
      case 'savia-elaborada':
        // Emblema de gota dorada nutritiva con flechas de reparto
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 16, _fill(const Color(0xFFF59E0B)));
        c.drawLine(const Offset(50, 20), const Offset(50, 80), _stroke(const Color(0xFFB45309), 3.5));
        break;

      case 'reparto-floema':
      case 'reparto-planta':
        // Vasos del floema repartiendo gotas doradas de alimento por el tallo
        c.drawRect(const Rect.fromLTWH(40, 18, 20, 66), _fill(const Color(0xFF16A34A)));
        c.drawCircle(const Offset(50, 32), 6.5, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(50, 52), 6.5, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(50, 72), 6.5, _fill(const Color(0xFFF59E0B)));
        break;

      default:
        c.drawCircle(const Offset(50, 50), 36, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(50, 50), 36, _stroke(const Color(0xFF16A34A), 3));
    }
  }

  @override
  bool shouldRepaint(covariant _PintorNuevoJuego oldDelegate) =>
      oldDelegate.id != id;
}
