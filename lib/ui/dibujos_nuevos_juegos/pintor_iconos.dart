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
  }) => Paint()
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
  }) => Paint()
    ..shader = LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
    ).createShader(rect)
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  void _sombraSuelo(
    Canvas c, [
    double cx = 50,
    double cy = 87,
    double rx = 31,
    double ry = 6.5,
  ]) {
    final rect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rx * 2,
      height: ry * 2,
    );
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
    c.drawCircle(
      Offset(x + r * 0.14, y),
      r * 0.86,
      _fill(const Color(0xFF0F172A)),
    );
    c.drawCircle(
      Offset(x - r * 0.26, y - r * 0.3),
      r * 0.36,
      _fill(Colors.white),
    );
  }

  void _moflete(
    Canvas c,
    double x,
    double y, [
    double rx = 4.2,
    double ry = 2.6,
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      _fill(const Color(0xFFFB7185).withValues(alpha: 0.34)),
    );
  }

  void _delegarAnimalDetallado(Canvas c, String idAnimal) {
    PintorAnimalDetallado(
      id: idAnimal,
      sinFondo: true,
    ).paint(c, const Size(100, 100));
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
        Rect.fromLTRB(
          x - ancho * .22,
          abajo - alto,
          x + ancho * .22,
          abajo + 2,
        ),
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
    if (_iconoCuerpoYCromos(c, id) ||
        _iconoAnimalesDieta(c, id) ||
        _iconoAnimalesGrupos(c, id) ||
        _iconoPolinizacion(c, id) ||
        _iconoEstaciones(c, id) ||
        _dibujarAnimalHogar(c, id)) {
      return;
    }
    // Ningún dibujo propio: un círculo verde neutro.
    c.drawCircle(const Offset(50, 50), 36, _fill(const Color(0xFFDCFCE7)));
    c.drawCircle(const Offset(50, 50), 36, _stroke(const Color(0xFF16A34A), 3));
  }

  @override
  bool shouldRepaint(covariant _PintorNuevoJuego oldDelegate) =>
      oldDelegate.id != id;
}
