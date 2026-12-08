part of '../dibujos_natu.dart';

class PintorBiomasSantuarioDetallado extends CustomPainter {
  const PintorBiomasSantuarioDetallado({
    required this.zonaId,
    required this.progresoAnim,
    required this.efectoActivo,
    required this.modoAmbiente,
    this.conexiones = const [],
    this.soloDetalles = false,
  });

  final String zonaId;
  final double progresoAnim;
  final bool efectoActivo;
  final int modoAmbiente;
  final bool soloDetalles;

  /// En el cuerpo, las líneas entre cada panel y su parte del cuerpo, con
  /// coordenadas de 0 a 1: (sitio del panel, punto del cuerpo).
  final List<(Offset, Offset)> conexiones;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    if (zonaId == 'reserva') {
      if (!soloDetalles) _pintarSantuarioReserva(canvas, w, h, rect);
      _pintarDetallesReserva(canvas, w, h);
    } else if (zonaId == 'invernadero') {
      if (!soloDetalles) _pintarMapaBotanicoTerrenos(canvas, w, h, rect);
      _pintarDetallesBotanicos(canvas, w, h);
    } else {
      if (!soloDetalles) _pintarEstacionAnatomicaCuerpo(canvas, w, h, rect);
      _pintarConexionesCuerpo(canvas, w, h);
    }
  }

  void _pintarSantuarioReserva(Canvas canvas, double w, double h, Rect rect) {
    // 1. Cielo panorámico con degradado atmosférico
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: modoAmbiente == 0
              ? const [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFDCFCE7)]
              : const [Color(0xFFF59E0B), Color(0xFFFDE68A), Color(0xFFDCFCE7)],
        ).createShader(rect),
    );

    final solPos = Offset(w * 0.50, h * 0.11);
    canvas.drawCircle(
      solPos,
      26,
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.45),
    );
    canvas.drawCircle(solPos, 15, Paint()..color = const Color(0xFFFACC15));

    // Cordillera montañosa lejana (hábitat de las rapaces y cumbres)
    final montanas = Path()
      ..moveTo(w * 0.22, h * 0.42)
      ..lineTo(w * 0.38, h * 0.14)
      ..lineTo(w * 0.50, h * 0.30)
      ..lineTo(w * 0.62, h * 0.12)
      ..lineTo(w * 0.78, h * 0.42)
      ..close();
    canvas.drawPath(
      montanas,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF64748B), Color(0xFF94A3B8)],
        ).createShader(montanas.getBounds()),
    );
    final nieveCumbre = Path()
      ..moveTo(w * 0.34, h * 0.21)
      ..lineTo(w * 0.38, h * 0.14)
      ..lineTo(w * 0.42, h * 0.21)
      ..close();
    canvas.drawPath(nieveCumbre, Paint()..color = Colors.white);

    // 2. BIOMA SELVA TROPICAL (arriba-izquierda): dosel frondoso, tronco, rama y lianas
    final copaSelva = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.36, 0)
      ..quadraticBezierTo(w * 0.34, h * 0.28, w * 0.18, h * 0.33)
      ..quadraticBezierTo(w * 0.08, h * 0.36, 0, h * 0.31)
      ..close();
    canvas.drawPath(
      copaSelva,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF14532D), Color(0xFF16A34A)],
        ).createShader(copaSelva.getBounds()),
    );
    final ramaSelva = Path()
      ..moveTo(0, h * 0.28)
      ..quadraticBezierTo(w * 0.15, h * 0.24, w * 0.29, h * 0.27);
    canvas.drawPath(
      ramaSelva,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.0
        ..strokeCap = StrokeCap.round,
    );

    // 3. BIOMA GLACIAR Y COSTA HELADA (arriba-derecha): témpanos y plataforma de hielo
    final glaciar = Path()
      ..moveTo(w * 0.70, h * 0.36)
      ..lineTo(w * 0.78, h * 0.10)
      ..lineTo(w * 0.86, h * 0.20)
      ..lineTo(w * 0.94, h * 0.07)
      ..lineTo(w, h * 0.18)
      ..lineTo(w, h * 0.38)
      ..close();
    canvas.drawPath(
      glaciar,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFBAE6FD)],
        ).createShader(glaciar.getBounds()),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.85, h * 0.35),
        width: w * 0.28,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFFE0F2FE),
    );

    // 4. VALLE CENTRAL: Colinas verdes del bosque templado con cueva del oso y pinos
    final colinaBosque = Path()
      ..moveTo(0, h * 0.36)
      ..quadraticBezierTo(w * 0.35, h * 0.29, w * 0.68, h * 0.35)
      ..quadraticBezierTo(w * 0.85, h * 0.38, w, h * 0.36)
      ..lineTo(w, h * 0.70)
      ..lineTo(0, h * 0.70)
      ..close();
    canvas.drawPath(
      colinaBosque,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF86EFAC), Color(0xFF4ADE80), Color(0xFF22C55E)],
        ).createShader(colinaBosque.getBounds()),
    );

    // Cueva rocosa del bosque templado (hogar del oso)
    final cueva = Path()
      ..moveTo(w * 0.33, h * 0.56)
      ..quadraticBezierTo(w * 0.40, h * 0.36, w * 0.47, h * 0.56)
      ..close();
    canvas.drawPath(cueva, Paint()..color = const Color(0xFF64748B));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.40, h * 0.52),
        width: w * 0.07,
        height: h * 0.08,
      ),
      Paint()..color = const Color(0xFF1E293B),
    );

    // Pinos del bosque templado
    for (final tx in [0.31, 0.48, 0.55]) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(w * tx, h * 0.47), width: 6, height: 18),
        Paint()..color = const Color(0xFF78350F),
      );
      final copaPino = Path()
        ..moveTo(w * tx, h * 0.31)
        ..lineTo(w * tx - 14, h * 0.45)
        ..lineTo(w * tx + 14, h * 0.45)
        ..close();
      canvas.drawPath(copaPino, Paint()..color = const Color(0xFF15803D));
    }

    // BIOMA DESIERTO DE DUNAS CÁLIDAS (izquierda-media) con dunas curvas y cactus saguaro
    final dunas = Path()
      ..moveTo(0, h * 0.43)
      ..quadraticBezierTo(w * 0.16, h * 0.36, w * 0.30, h * 0.54)
      ..quadraticBezierTo(w * 0.22, h * 0.67, 0, h * 0.69)
      ..close();
    canvas.drawPath(
      dunas,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDE68A), Color(0xFFF59E0B)],
        ).createShader(dunas.getBounds()),
    );
    final pCactus = Paint()
      ..color = const Color(0xFF15803D)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.06, h * 0.48),
      Offset(w * 0.06, h * 0.62),
      pCactus,
    );
    canvas.drawLine(
      Offset(w * 0.035, h * 0.54),
      Offset(w * 0.085, h * 0.54),
      pCactus,
    );

    // BIOMA CHARCA Y HUMEDAL DULCE (derecha-media) con juncos y nenúfares
    final charca = Rect.fromCenter(
      center: Offset(w * 0.72, h * 0.56),
      width: w * 0.42,
      height: h * 0.20,
    );
    canvas.drawOval(
      charca,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF7DD3FC), Color(0xFF0284C7)],
        ).createShader(charca),
    );
    for (final (nx, ny) in [(0.64, 0.56), (0.76, 0.58), (0.84, 0.54)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * nx, h * ny), width: 20, height: 10),
        Paint()..color = const Color(0xFF22C55E),
      );
    }

    // 5. BIOMA OCÉANO Y ARRECIFE DE CORAL (franja inferior curva con olas y corales)
    final marPath = Path()
      ..moveTo(0, h * 0.69)
      ..quadraticBezierTo(w * 0.25, h * 0.65, w * 0.50, h * 0.69)
      ..quadraticBezierTo(w * 0.75, h * 0.73, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      marPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0EA5E9), Color(0xFF0369A1), Color(0xFF1E3A8A)],
        ).createShader(Rect.fromLTWH(0, h * 0.66, w, h * 0.34)),
    );
    // Arrecife de coral, algas marinas y cueva submarina del pulpo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.54, h * 0.95),
        width: 78,
        height: 28,
      ),
      Paint()..color = const Color(0xFF334155),
    );
    for (final (ax, colorCoral) in [
      (0.12, const Color(0xFF10B981)),
      (0.44, const Color(0xFFF43F5E)),
      (0.66, const Color(0xFFF59E0B)),
      (0.88, const Color(0xFF10B981)),
    ]) {
      final alga = Path()
        ..moveTo(w * ax, h)
        ..quadraticBezierTo(w * ax - 6, h * 0.88, w * ax + 4, h * 0.80);
      canvas.drawPath(
        alga,
        Paint()
          ..color = colorCoral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round,
      );
    }

  }

  void _pintarDetallesReserva(Canvas canvas, double w, double h) {
    final pOla = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final olaPath = Path();
    for (var i = 0; i <= 24; i++) {
      final ox = (i / 24.0) * w;
      final oy =
          h * (soloDetalles ? 0.80 : 0.71) + math.sin((i * 0.6) + progresoAnim * 2 * math.pi) * 3.2;
      if (i == 0) {
        olaPath.moveTo(ox, oy);
      } else {
        olaPath.lineTo(ox, oy);
      }
    }
    canvas.drawPath(olaPath, pOla);

    // Acción «Alimentar»: comida reconocible en cada bioma (bayas, bellotas, hojas, pececillos) y corazones ♥
    if (efectoActivo) {
      final rebote = math.sin(progresoAnim * 4 * math.pi) * 3.5;

      // Bayas tropicales rojas en la rama de la selva (para el tucán)
      for (final (bx, by) in [(0.14, 0.25), (0.16, 0.27), (0.22, 0.26)]) {
        final c = Offset(w * bx, h * by + rebote * 0.5);
        canvas.drawCircle(c, 5.2, Paint()..color = const Color(0xFFEF4444));
        canvas.drawCircle(
          c,
          5.2,
          Paint()
            ..color = const Color(0xFF7F1D1D)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        canvas.drawCircle(
          c + const Offset(-1.5, -1.5),
          1.4,
          Paint()..color = Colors.white,
        );
      }

      // Bellotas y miel dorada en el bosque templado (para el oso y el zorro)
      for (final (ax, ay) in [(0.36, 0.55), (0.49, 0.56), (0.58, 0.42)]) {
        final c = Offset(w * ax, h * ay + rebote * 0.4);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 9, height: 11),
          Paint()..color = const Color(0xFFD97706),
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: c + const Offset(0, -3),
            width: 11,
            height: 7,
          ),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFF78350F),
        );
      }

      // Brotes verdes tiernos en el desierto y la charca
      for (final (hx, hy) in [(0.19, 0.57), (0.66, 0.53), (0.78, 0.59)]) {
        final c = Offset(w * hx, h * hy + rebote * 0.4);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 11, height: 6),
          Paint()..color = const Color(0xFF22C55E),
        );
      }

      // Pececillos plateados en el hielo y el mar (para pingüino, delfín y pulpo)
      for (final (px, py) in [
        (0.82, 0.34),
        (0.28, 0.82),
        (0.56, 0.85),
        (0.78, 0.83),
      ]) {
        final c = Offset(w * px + rebote, h * py);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 13, height: 6.5),
          Paint()..color = const Color(0xFFE2E8F0),
        );
        final colaPez = Path()
          ..moveTo(c.dx - 6, c.dy)
          ..lineTo(c.dx - 11, c.dy - 4)
          ..lineTo(c.dx - 11, c.dy + 4)
          ..close();
        canvas.drawPath(colaPez, Paint()..color = const Color(0xFF94A3B8));
        canvas.drawCircle(
          c + const Offset(3.5, -0.5),
          1.1,
          Paint()..color = const Color(0xFF0F172A),
        );
      }

      // Corazones de bienestar animal ascendiendo suavemente
      for (final (cxHeart, cyBase) in [
        (0.15, 0.16),
        (0.42, 0.42),
        (0.72, 0.46),
        (0.86, 0.20),
        (0.32, 0.74),
        (0.68, 0.76),
      ]) {
        final dyFlotante = ((progresoAnim * 1.5 + cxHeart) % 1.0) * 18.0;
        _pintarCorazonMini(
          canvas,
          Offset(w * cxHeart, h * cyBase - dyFlotante),
          6.5,
          const Color(0xFFF43F5E),
        );
      }
    }
  }

  void _pintarMapaBotanicoTerrenos(
    Canvas canvas,
    double w,
    double h,
    Rect rect,
  ) {
    // 1. Cielo luminoso y cálido con sol radiante y haces de luz
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: modoAmbiente == 0
              ? const [Color(0xFF7DD3FC), Color(0xFFE0F2FE), Color(0xFFFEF9C3)]
              : const [Color(0xFFFDE047), Color(0xFFFEF3C7), Color(0xFFDCFCE7)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45)),
    );

    final sol = Offset(w * 0.48, h * 0.09);
    for (var i = 0; i < 7; i++) {
      final ang = (i / 6.0) * math.pi;
      final rayo = Path()
        ..moveTo(sol.dx, sol.dy)
        ..lineTo(
          sol.dx + math.cos(ang) * w * 0.45,
          sol.dy + math.sin(ang) * h * 0.45,
        )
        ..lineTo(
          sol.dx + math.cos(ang + 0.12) * w * 0.45,
          sol.dy + math.sin(ang + 0.12) * h * 0.45,
        )
        ..close();
      canvas.drawPath(
        rayo,
        Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.18),
      );
    }
    canvas.drawCircle(
      sol,
      22,
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.55),
    );
    canvas.drawCircle(sol, 13, Paint()..color = const Color(0xFFFACC15));

    // 2. TERRENO 1 (Arriba-Izquierda): DEHESA Y BOSQUE MEDITERRÁNEO (para la Encina)
    final dehesa = Path()
      ..moveTo(0, h * 0.18)
      ..quadraticBezierTo(w * 0.18, h * 0.13, w * 0.36, h * 0.24)
      ..lineTo(w * 0.36, h * 0.48)
      ..lineTo(0, h * 0.48)
      ..close();
    canvas.drawPath(
      dehesa,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF86EFAC), Color(0xFF15803D)],
        ).createShader(dehesa.getBounds()),
    );

    // 3. TERRENO 2 (Arriba-Centro): PRADERA FLORIDA CON COLMENA (para la Flor y Fotosíntesis)
    final praderaFlorida = Path()
      ..moveTo(w * 0.32, h * 0.22)
      ..quadraticBezierTo(w * 0.50, h * 0.16, w * 0.70, h * 0.24)
      ..lineTo(w * 0.70, h * 0.48)
      ..lineTo(w * 0.32, h * 0.48)
      ..close();
    canvas.drawPath(
      praderaFlorida,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBEF264), Color(0xFF4ADE80)],
        ).createShader(praderaFlorida.getBounds()),
    );

    // Colmena de madera tradicional en la pradera para que las abejas polinicen
    final colmenaPos = Offset(w * 0.61, h * 0.23);
    canvas.drawRect(
      Rect.fromCenter(
        center: colmenaPos + const Offset(0, 10),
        width: 4,
        height: 10,
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: colmenaPos + Offset(0, (2 - i) * 4.5 - 3),
            width: 18.0 - i * 3.0,
            height: 5.5,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFF59E0B),
      );
    }
    canvas.drawCircle(
      colmenaPos,
      2.2,
      Paint()..color = const Color(0xFF451A03),
    );

    // 4. TERRENO 3 (Arriba-Derecha): MONTE BAJO PEDREGOSO Y SOLEADO (para el Romero)
    final laderaRocosa = Path()
      ..moveTo(w * 0.66, h * 0.22)
      ..quadraticBezierTo(w * 0.84, h * 0.13, w, h * 0.19)
      ..lineTo(w, h * 0.48)
      ..lineTo(w * 0.66, h * 0.48)
      ..close();
    canvas.drawPath(
      laderaRocosa,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDE68A), Color(0xFFD97706)],
        ).createShader(laderaRocosa.getBounds()),
    );
    // Rocas calizas del matorral mediterráneo
    for (final (rx, ry, rw, rh) in [
      (0.75, 0.30, 22.0, 12.0),
      (0.91, 0.33, 26.0, 14.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * rx, h * ry), width: rw, height: rh),
        Paint()..color = const Color(0xFFCBD5E1),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * rx, h * ry), width: rw, height: rh),
        Paint()
          ..color = const Color(0xFF64748B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // 5. TERRENO 4 (Media-Izquierda): RIBERA HÚMEDA Y ARROYO CRISTALINO (para Hoja y Tallo)
    final ribera = Path()
      ..moveTo(0, h * 0.44)
      ..quadraticBezierTo(w * 0.20, h * 0.41, w * 0.40, h * 0.46)
      ..lineTo(w * 0.40, h * 0.72)
      ..lineTo(0, h * 0.72)
      ..close();
    canvas.drawPath(
      ribera,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
        ).createShader(ribera.getBounds()),
    );
    // Arroyo serpenteante de agua dulce
    final arroyo = Path()
      ..moveTo(0, h * 0.56)
      ..quadraticBezierTo(w * 0.14, h * 0.50, w * 0.26, h * 0.58)
      ..quadraticBezierTo(w * 0.34, h * 0.63, w * 0.40, h * 0.60);
    canvas.drawPath(
      arroyo,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      arroyo,
      Paint()
        ..color = const Color(0xFFBAE6FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round,
    );

    // 6. TERRENO 5 (Media-Centro): VERGEL Y HUERTA DE CULTIVO CON SURCOS (para Fruto, Semilla y Huerto)
    final huerta = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.37, h * 0.46, w * 0.31, h * 0.25),
      const Radius.circular(12),
    );
    canvas.drawRRect(huerta, Paint()..color = const Color(0xFF92400E));
    canvas.drawRRect(
      huerta,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Surcos de tierra fértil labrada
    for (var i = 1; i <= 3; i++) {
      final sy = h * (0.46 + i * 0.06);
      canvas.drawLine(
        Offset(w * 0.39, sy),
        Offset(w * 0.66, sy),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // 7. TERRENO 6 (Media-Derecha): CAMPIÑA DORADA DE SECANO (para el Trigo)
    final campina = Path()
      ..moveTo(w * 0.66, h * 0.45)
      ..quadraticBezierTo(w * 0.84, h * 0.42, w, h * 0.46)
      ..lineTo(w, h * 0.72)
      ..lineTo(w * 0.66, h * 0.72)
      ..close();
    canvas.drawPath(
      campina,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFDE047), Color(0xFFEAB308)],
        ).createShader(campina.getBounds()),
    );

    // 8. TERRENO 7 (Franja Inferior): CORTE DEL SUBSUELO MINERAL Y ACUÍFERO (para la Raíz y Semilla)
    final subsuelo = Path()
      ..moveTo(0, h * 0.70)
      ..quadraticBezierTo(w * 0.25, h * 0.67, w * 0.50, h * 0.70)
      ..quadraticBezierTo(w * 0.75, h * 0.73, w, h * 0.69)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      subsuelo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF78350F), Color(0xFF5C2D0C), Color(0xFF3B1A06)],
        ).createShader(Rect.fromLTWH(0, h * 0.67, w, h * 0.33)),
    );
    // Venas de agua subterránea y sales minerales brillantes
    final pVenaAgua = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.08, h * 0.86)
        ..quadraticBezierTo(w * 0.28, h * 0.80, w * 0.46, h * 0.88)
        ..quadraticBezierTo(w * 0.68, h * 0.94, w * 0.90, h * 0.85),
      pVenaAgua,
    );

  }

  void _pintarDetallesBotanicos(Canvas canvas, double w, double h) {
    // 9. ELEMENTOS DINÁMICOS DEL ECOSISTEMA BOTÁNICO (Viento suave, abejas polinizadoras y mariposa)
    final ang = progresoAnim * 2 * math.pi;
    final pBrisa = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final (bx, by) in [(0.16, 0.12), (0.64, 0.11), (0.76, 0.52)]) {
      final dxBrisa = math.sin(ang + bx * 5) * 10.0;
      final brisa = Path()
        ..moveTo(w * bx + dxBrisa, h * by)
        ..quadraticBezierTo(
          w * (bx + 0.06) + dxBrisa,
          h * (by - 0.02),
          w * (bx + 0.12) + dxBrisa,
          h * by,
        );
      canvas.drawPath(brisa, pBrisa);
    }

    // 2 Abejas melíferas animadas volando entre la colmena, la flor y el romero
    final abeja1 = Offset(
      w * 0.46 + math.cos(ang) * w * 0.12,
      h * 0.24 + math.sin(ang * 2) * h * 0.05,
    );
    final abeja2 = Offset(
      w * 0.74 + math.sin(ang) * w * 0.10,
      h * 0.27 + math.cos(ang * 2) * h * 0.04,
    );
    _pintarAbejaMini(canvas, abeja1);
    _pintarAbejaMini(canvas, abeja2);

    // Acción «Regar»: lluvia azul diagonal, ondas de agua en los terrenos y polen dorado (nunca bolas blancas)
    if (efectoActivo) {
      final pGota = Paint()
        ..color = const Color(0xFF0284C7)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      final pOnda = Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      for (var i = 0; i < 16; i++) {
        final gx = ((i * 61) % 94 + 3) / 100.0 * w;
        final gy = (((i * 37) % 100) / 100.0 + progresoAnim * 0.9) % 0.82 * h;
        canvas.drawLine(Offset(gx, gy), Offset(gx - 3.5, gy + 9.0), pGota);
        if (i.isEven) {
          final ry = h * (0.42 + (i % 4) * 0.11);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(gx, ry), width: 14, height: 5),
            pOnda,
          );
        }
      }
      // Polen dorado flotando entre las flores
      for (var i = 0; i < 8; i++) {
        final px = w * (0.34 + (i * 0.07)) + math.sin(ang + i) * 6.0;
        final py = h * (0.24 + (i % 3) * 0.06) + math.cos(ang + i) * 4.0;
        canvas.drawCircle(
          Offset(px, py),
          2.6,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }
  }

  void _pintarEstacionAnatomicaCuerpo(
    Canvas canvas,
    double w,
    double h,
    Rect rect,
  ) {
    // 1. Fondo clínico-científico cálido con cuadrícula de atlas biomédico
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: modoAmbiente == 0
              ? const [Color(0xFFF8FAFC), Color(0xFFEFF6FF), Color(0xFFF0FDF4)]
              : const [Color(0xFFFAF5FF), Color(0xFFEFF6FF), Color(0xFFECFDF5)],
        ).createShader(rect),
    );

    final pGrid = Paint()
      ..color = const Color(0xFFCBD5E1).withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    for (var x = 24.0; x < w; x += 24.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), pGrid);
    }
    for (var y = 24.0; y < h; y += 24.0) {
      canvas.drawLine(Offset(0, y), Offset(w, y), pGrid);
    }

    // 2. Tres paneles científicos estructurados:
    // Panel Izquierdo: Relación, Sentidos y Locomotor (x: 0.02..0.28)
    final panelIzq = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.02, h * 0.04, w * 0.26, h * 0.92),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      panelIzq,
      Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.65),
    );
    canvas.drawRRect(
      panelIzq,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Panel Derecho: Nutrición Celular, Desarrollo y Hábitos (x: 0.72..0.98)
    final panelDer = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.72, h * 0.04, w * 0.26, h * 0.92),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      panelDer,
      Paint()..color = const Color(0xFFDCFCE7).withValues(alpha: 0.65),
    );
    canvas.drawRRect(
      panelDer,
      Paint()
        ..color = const Color(0xFF22C55E).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // 3. Figura humana anatómica amplia y proporcionada en el Panel Central (x: 0.31..0.69)
    final cx = w * 0.50;
    final pPiel = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFDE68A), Color(0xFFFDBA74)],
      ).createShader(Rect.fromLTWH(w * 0.32, h * 0.04, w * 0.36, h * 0.94));
    final pBordeCuerpo = Paint()
      ..color = const Color(0xFF9A3412)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Cabeza amplia para alojar cerebro (0.13) y boca/dientes (0.28) sin solaparse
    final rectCabeza = Rect.fromCenter(
      center: Offset(cx, h * 0.20),
      width: w * 0.20,
      height: h * 0.28,
    );
    canvas.drawOval(rectCabeza, pPiel);
    canvas.drawOval(rectCabeza, pBordeCuerpo);

    // Cavidad craneal translúcida superior
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.135),
        width: w * 0.15,
        height: h * 0.12,
      ),
      Paint()..color = const Color(0xFFFFF1F2).withValues(alpha: 0.85),
    );

    // Cuello, hombros, brazos, torso amplio y piernas
    final siluetaCuerpo = Path()
      ..moveTo(cx - w * 0.04, h * 0.33)
      ..lineTo(cx + w * 0.04, h * 0.33)
      ..lineTo(cx + w * 0.15, h * 0.37)
      ..quadraticBezierTo(cx + w * 0.18, h * 0.40, cx + w * 0.18, h * 0.66)
      ..lineTo(cx + w * 0.14, h * 0.66)
      ..lineTo(cx + w * 0.13, h * 0.44)
      ..lineTo(cx + w * 0.12, h * 0.86)
      ..lineTo(cx + w * 0.10, h * 0.97)
      ..lineTo(cx + w * 0.03, h * 0.97)
      ..lineTo(cx + w * 0.02, h * 0.88)
      ..lineTo(cx - w * 0.02, h * 0.88)
      ..lineTo(cx - w * 0.03, h * 0.97)
      ..lineTo(cx - w * 0.10, h * 0.97)
      ..lineTo(cx - w * 0.12, h * 0.86)
      ..lineTo(cx - w * 0.13, h * 0.44)
      ..lineTo(cx - w * 0.14, h * 0.66)
      ..lineTo(cx - w * 0.18, h * 0.66)
      ..quadraticBezierTo(cx - w * 0.18, h * 0.40, cx - w * 0.15, h * 0.37)
      ..close();
    canvas.drawPath(siluetaCuerpo, pPiel);
    canvas.drawPath(siluetaCuerpo, pBordeCuerpo);

    // Ventana anatómica torácica y abdominal amplia (aloja pulmones/corazón, digestivo/estómago e intestinos)
    final cavidadTorso = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.63),
        width: w * 0.24,
        height: h * 0.48,
      ),
      const Radius.circular(22),
    );
    canvas.drawRRect(
      cavidadTorso,
      Paint()..color = const Color(0xFFFFF7ED).withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      cavidadTorso,
      Paint()
        ..color = const Color(0xFFEA580C).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Diafragma separando tórax (y=0.45) y abdomen (y=0.63..0.82)
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.54),
        width: w * 0.21,
        height: h * 0.05,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFE11D48).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Guías anatómicas internas sutiles: eje medular cervical y hueso femoral
    canvas.drawLine(
      Offset(cx, h * 0.31),
      Offset(cx, h * 0.39),
      Paint()
        ..color = const Color(0xFF0284C7).withValues(alpha: 0.35)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(cx - w * 0.07, h * 0.83),
      Offset(cx - w * 0.07, h * 0.94),
      Paint()
        ..color = const Color(0xFF64748B).withValues(alpha: 0.40)
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

  }

  void _pintarConexionesCuerpo(Canvas canvas, double w, double h) {
    // 4. Líneas guía entre cada panel y su parte del cuerpo. Las de la
    // izquierda llevan avisos al cuerpo; las de la derecha salen de él.
    Offset aPx(Offset o) => Offset(o.dx * w, o.dy * h);
    final conexionesIzq = <(Offset nodo, Offset cuerpo)>[
      for (final (nodo, cuerpo) in conexiones)
        if (nodo.dx < .5) (aPx(nodo), aPx(cuerpo)),
    ];
    final pNervio = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final pPuntoNervio = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.78);

    for (final (origen, destino) in conexionesIzq) {
      final midX = (origen.dx + destino.dx) * 0.5;
      final rutaIzq = Path()
        ..moveTo(origen.dx, origen.dy)
        ..cubicTo(midX, origen.dy, midX, destino.dy, destino.dx, destino.dy);
      canvas.drawPath(rutaIzq, pNervio);
      canvas.drawCircle(origen, 2.8, pPuntoNervio);
      canvas.drawCircle(destino, 3.2, pPuntoNervio);
    }

    final conexionesDer = <(Offset cuerpo, Offset nodo)>[
      for (final (nodo, cuerpo) in conexiones)
        if (nodo.dx >= .5) (aPx(cuerpo), aPx(nodo)),
    ];
    final pArteria = Paint()
      ..color = const Color(0xFF16A34A).withValues(alpha: 0.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final pPuntoArteria = Paint()
      ..color = const Color(0xFF16A34A).withValues(alpha: 0.78);

    for (final (origen, destino) in conexionesDer) {
      final midX = (origen.dx + destino.dx) * 0.5;
      final rutaDer = Path()
        ..moveTo(origen.dx, origen.dy)
        ..cubicTo(midX, origen.dy, midX, destino.dy, destino.dx, destino.dy);
      canvas.drawPath(rutaDer, pArteria);
      canvas.drawCircle(origen, 3.2, pPuntoArteria);
      canvas.drawCircle(destino, 2.8, pPuntoArteria);
    }

    // 5. Acción «Impulso»: impulsos nerviosos dorados y señales vitales viajando por cada línea anatómica
    if (efectoActivo) {
      final t = progresoAnim;
      final cCorazon = Offset(w * 0.59, h * 0.45);
      for (var i = 0; i < 3; i++) {
        final faseOnda = (t + i / 3.0) % 1.0;
        canvas.drawCircle(
          cCorazon,
          12.0 + faseOnda * 56.0,
          Paint()
            ..color = const Color(0xFFE11D48)
                .withValues(alpha: (1.0 - faseOnda) * 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
      }

      for (var i = 0; i < conexionesIzq.length; i++) {
        final (origen, destino) = conexionesIzq[i];
        final avance = (t * 1.6 + i * 0.25) % 1.0;
        final px = origen.dx + (destino.dx - origen.dx) * avance;
        final py = origen.dy + (destino.dy - origen.dy) * avance;
        canvas.drawCircle(
          Offset(px, py),
          5.5,
          Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.45),
        );
        canvas.drawCircle(
          Offset(px, py),
          3.0,
          Paint()..color = const Color(0xFFFEF08A),
        );
      }

      for (var i = 0; i < conexionesDer.length; i++) {
        final (origen, destino) = conexionesDer[i];
        final avance = (t * 1.4 + i * 0.22) % 1.0;
        final px = origen.dx + (destino.dx - origen.dx) * avance;
        final py = origen.dy + (destino.dy - origen.dy) * avance;
        canvas.drawCircle(
          Offset(px, py),
          3.5,
          Paint()..color = const Color(0xFF10B981),
        );
      }
    }
  }

  void _pintarAbejaMini(Canvas canvas, Offset c) {
    // Alitas translúcidas superiores
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(-2, -4), width: 6, height: 4),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(2, -4), width: 6, height: 4),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    // Cuerpo amarillo con rayas negras
    final rCuerpo = Rect.fromCenter(center: c, width: 10, height: 6.5);
    canvas.drawOval(rCuerpo, Paint()..color = const Color(0xFFFACC15));
    canvas.drawOval(
      rCuerpo,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      c + const Offset(-1, -2.8),
      c + const Offset(-1, 2.8),
      Paint()
        ..color = const Color(0xFF0F172A)
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      c + const Offset(2, -2.5),
      c + const Offset(2, 2.5),
      Paint()
        ..color = const Color(0xFF0F172A)
        ..strokeWidth = 1.5,
    );
  }

  void _pintarCorazonMini(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.65)
      ..cubicTo(
        c.dx - r * 1.1,
        c.dy + r * 0.1,
        c.dx - r * 0.9,
        c.dy - r * 0.7,
        c.dx - r * 0.4,
        c.dy - r * 0.7,
      )
      ..cubicTo(
        c.dx - r * 0.1,
        c.dy - r * 0.7,
        c.dx,
        c.dy - r * 0.35,
        c.dx,
        c.dy - r * 0.2,
      )
      ..cubicTo(
        c.dx,
        c.dy - r * 0.35,
        c.dx + r * 0.1,
        c.dy - r * 0.7,
        c.dx + r * 0.4,
        c.dy - r * 0.7,
      )
      ..cubicTo(
        c.dx + r * 0.9,
        c.dy - r * 0.7,
        c.dx + r * 1.1,
        c.dy + r * 0.1,
        c.dx,
        c.dy + r * 0.65,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant PintorBiomasSantuarioDetallado oldDelegate) {
    return oldDelegate.progresoAnim != progresoAnim ||
        oldDelegate.efectoActivo != efectoActivo ||
        oldDelegate.modoAmbiente != modoAmbiente ||
        oldDelegate.zonaId != zonaId ||
        oldDelegate.soloDetalles != soloDetalles ||
        oldDelegate.conexiones != conexiones;
  }
}
