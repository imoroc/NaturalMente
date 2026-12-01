part of '../dibujos_natu.dart';

class DibujoAnimalDetallado extends StatelessWidget {
  const DibujoAnimalDetallado({
    required this.id,
    this.ancho = 70,
    this.alto = 60,
    this.sinFondo = false,
    super.key,
  });

  final String id;
  final double ancho;
  final double alto;
  final bool sinFondo;

  @override
  Widget build(BuildContext context) {
    if (hayArteWebp(id)) {
      return SizedBox(
        width: ancho,
        height: alto,
        child: arteWebp(id, ancho: ancho, alto: alto),
      );
    }
    return SizedBox(
      width: ancho,
      height: alto,
      child: IlustracionEstatica(
        grupo: sinFondo ? 'animales-sin-fondo' : 'animales',
        id: id,
        respaldo: CustomPaint(
          painter: PintorAnimalDetallado(id: id, sinFondo: sinFondo),
        ),
      ),
    );
  }
}

class PintorAnimalDetallado extends CustomPainter {
  const PintorAnimalDetallado({required this.id, this.sinFondo = false});

  final String id;
  final bool sinFondo;

  void _sombraSuelo(
    Canvas canvas,
    Size size, {
    double y = 0.90,
    double ancho = 0.62,
  }) {
    if (!sinFondo) return;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * y),
        width: size.width * ancho,
        height: size.height * 0.11,
      ),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.18),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    switch (id) {
      case 'rana':
        _pintarRana(canvas, size);
      case 'tucan':
        _pintarTucan(canvas, size);
      case 'delfin':
        _pintarDelfin(canvas, size);
      case 'pinguino':
        _pintarPinguino(canvas, size);
      case 'oso':
        _pintarOso(canvas, size);
      case 'pulpo':
        _pintarPulpo(canvas, size);
      case 'mariposa':
        _pintarMariposa(canvas, size);
      case 'renacuajo':
        _pintarRenacuajo(canvas, size);
      case 'huevo':
        _pintarHuevo(canvas, size);
      case 'aguila':
        _pintarAguila(canvas, size);
      case 'serpiente':
        _pintarSerpiente(canvas, size);
      case 'raton':
        _pintarRaton(canvas, size);
      case 'zorro':
        _pintarZorro(canvas, size);
      case 'conejo':
        _pintarConejo(canvas, size);
      default:
        _pintarCamello(canvas, size);
    }
  }

  void _pintarRana(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pBorde = Paint()
      ..color = const Color(0xFF14532D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!sinFondo) {
      final nenufar = Rect.fromCenter(
        center: Offset(cx, h * 0.86),
        width: w * 0.88,
        height: h * 0.22,
      );
      canvas.drawArc(
        nenufar,
        0.25,
        math.pi * 2 - 0.5,
        true,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF22C55E), Color(0xFF15803D)],
          ).createShader(nenufar),
      );
      canvas.drawArc(nenufar, 0.25, math.pi * 2 - 0.5, true, pBorde);
    } else {
      _sombraSuelo(canvas, size, y: 0.88, ancho: 0.68);
    }

    // Ancas traseras musculosas en Z listas para saltar y pies palmeados
    for (final signo in [-1.0, 1.0]) {
      final muslo = Rect.fromCenter(
        center: Offset(cx + signo * w * 0.27, h * 0.67),
        width: w * 0.24,
        height: h * 0.28,
      );
      canvas.drawOval(muslo, Paint()..color = const Color(0xFF16A34A));
      canvas.drawOval(muslo, pBorde);

      final pie = Path()
        ..moveTo(cx + signo * w * 0.20, h * 0.79)
        ..lineTo(cx + signo * w * 0.40, h * 0.83)
        ..lineTo(cx + signo * w * 0.34, h * 0.87)
        ..lineTo(cx + signo * w * 0.28, h * 0.85)
        ..lineTo(cx + signo * w * 0.22, h * 0.88)
        ..lineTo(cx + signo * w * 0.16, h * 0.84)
        ..close();
      canvas.drawPath(pie, Paint()..color = const Color(0xFF4ADE80));
      canvas.drawPath(pie, pBorde);
    }

    // Cuerpo rechoncho de rana arborícola/charca con brillo húmedo
    final rectCuerpo = Rect.fromCenter(
      center: Offset(cx, h * 0.57),
      width: w * 0.56,
      height: h * 0.48,
    );
    canvas.drawOval(
      rectCuerpo,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          colors: [Color(0xFF86EFAC), Color(0xFF22C55E), Color(0xFF15803D)],
        ).createShader(rectCuerpo),
    );
    canvas.drawOval(rectCuerpo, pBorde);

    // Saco vocal / vientre crema amarillento con pliegues suaves
    final garganta = Rect.fromCenter(
      center: Offset(cx, h * 0.62),
      width: w * 0.38,
      height: h * 0.29,
    );
    canvas.drawOval(garganta, Paint()..color = const Color(0xFFFEF08A));
    canvas.drawArc(
      garganta,
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = const Color(0xFFCA8A04).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Patitas delanteras apoyadas con deditos redondeados
    for (final signo in [-1.0, 1.0]) {
      final brazo = Path()
        ..moveTo(cx + signo * w * 0.14, h * 0.68)
        ..quadraticBezierTo(
          cx + signo * w * 0.20,
          h * 0.78,
          cx + signo * w * 0.15,
          h * 0.85,
        );
      canvas.drawPath(
        brazo,
        Paint()
          ..color = const Color(0xFF14532D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        brazo,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Grandes ojos saltones superiores con iris dorado/ámbar y pupila horizontal
    for (final signo in [-1.0, 1.0]) {
      final cOjo = Offset(cx + signo * w * 0.16, h * 0.29);
      canvas.drawCircle(
        cOjo,
        w * 0.115,
        Paint()..color = const Color(0xFF22C55E),
      );
      canvas.drawCircle(cOjo, w * 0.115, pBorde);
      canvas.drawCircle(
        cOjo,
        w * 0.082,
        Paint()..color = const Color(0xFFFDE047),
      );
      canvas.drawOval(
        Rect.fromCenter(center: cOjo, width: w * 0.085, height: w * 0.052),
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawCircle(
        cOjo + Offset(-w * 0.025, -w * 0.025),
        1.5,
        Paint()..color = Colors.white,
      );
    }

    // Mofletes sonrojados y sonrisa ancha simpática
    for (final signo in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + signo * w * 0.20, h * 0.47),
          width: w * 0.08,
          height: h * 0.05,
        ),
        Paint()..color = const Color(0xFFF43F5E).withValues(alpha: 0.35),
      );
    }
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.47),
        width: w * 0.36,
        height: h * 0.13,
      ),
      0.12,
      math.pi - 0.24,
      false,
      pBorde,
    );
  }

  void _pintarTucan(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pBorde = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!sinFondo) {
      canvas.drawLine(
        Offset(w * 0.06, h * 0.86),
        Offset(w * 0.78, h * 0.82),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round,
      );
      final hojaRama = Path()
        ..moveTo(w * 0.72, h * 0.82)
        ..quadraticBezierTo(w * 0.86, h * 0.70, w * 0.92, h * 0.82)
        ..quadraticBezierTo(w * 0.82, h * 0.90, w * 0.72, h * 0.82);
      canvas.drawPath(hojaRama, Paint()..color = const Color(0xFF16A34A));
      canvas.drawPath(hojaRama, pBorde);
    } else {
      _sombraSuelo(canvas, size, y: 0.89, ancho: 0.52);
    }

    // Cola larga escalonada con base roja carmesí
    final cola = Path()
      ..moveTo(w * 0.22, h * 0.66)
      ..lineTo(w * 0.05, h * 0.82)
      ..lineTo(w * 0.16, h * 0.89)
      ..lineTo(w * 0.29, h * 0.73)
      ..close();
    canvas.drawPath(cola, Paint()..color = const Color(0xFF1E293B));
    canvas.drawPath(cola, pBorde);

    // Cuerpo estilizado de tucán toco negro azabache con reflejo azulado
    final rectCuerpo = Rect.fromCenter(
      center: Offset(w * 0.34, h * 0.54),
      width: w * 0.35,
      height: h * 0.58,
    );
    canvas.drawOval(
      rectCuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(rectCuerpo),
    );
    canvas.drawOval(rectCuerpo, pBorde);

    // Babero / garganta amarillo sol con franja pectoral carmesí
    final rectPecho = Rect.fromCenter(
      center: Offset(w * 0.41, h * 0.45),
      width: w * 0.21,
      height: h * 0.33,
    );
    canvas.drawOval(rectPecho, Paint()..color = const Color(0xFFFACC15));
    canvas.drawArc(
      rectPecho,
      0.25,
      math.pi - 0.5,
      false,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Ala negra con plumas marcadas
    final ala = Path()
      ..moveTo(w * 0.24, h * 0.44)
      ..quadraticBezierTo(w * 0.15, h * 0.62, w * 0.30, h * 0.75)
      ..quadraticBezierTo(w * 0.37, h * 0.58, w * 0.24, h * 0.44);
    canvas.drawPath(ala, Paint()..color = const Color(0xFF1E293B));
    canvas.drawPath(ala, pBorde);

    // Gran pico icónico de tucán con degradado amarillo-naranja y mancha negra en la punta
    final pico = Path()
      ..moveTo(w * 0.45, h * 0.23)
      ..quadraticBezierTo(w * 0.78, h * 0.18, w * 0.94, h * 0.38)
      ..quadraticBezierTo(w * 0.74, h * 0.45, w * 0.45, h * 0.42)
      ..close();
    canvas.drawPath(
      pico,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF97316), Color(0xFFEA580C)],
        ).createShader(pico.getBounds()),
    );
    final puntaPico = Path()
      ..moveTo(w * 0.81, h * 0.26)
      ..quadraticBezierTo(w * 0.90, h * 0.31, w * 0.94, h * 0.38)
      ..lineTo(w * 0.80, h * 0.41)
      ..close();
    canvas.drawPath(puntaPico, Paint()..color = const Color(0xFF0F172A));
    canvas.drawPath(pico, pBorde);
    canvas.drawLine(
      Offset(w * 0.46, h * 0.35),
      Offset(w * 0.91, h * 0.37),
      Paint()
        ..color = const Color(0xFF7C2D12)
        ..strokeWidth = 1.6,
    );

    // Ojo vivo con anillo periorbital azul eléctrico
    final cOjo = Offset(w * 0.38, h * 0.33);
    canvas.drawCircle(cOjo, 5.6, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawCircle(cOjo, 3.0, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(
      cOjo + const Offset(-1.0, -1.0),
      1.1,
      Paint()..color = Colors.white,
    );

    // Patas celestes zigodáctilas
    for (final gx in [0.31, 0.39]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * gx, h * 0.83),
          width: 6.8,
          height: 4.8,
        ),
        Paint()..color = const Color(0xFF0284C7),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * gx, h * 0.83),
          width: 6.8,
          height: 4.8,
        ),
        pBorde,
      );
    }
  }

  void _pintarCamello(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pBorde = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!sinFondo) {
      final duna = Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.88,
        height: h * 0.18,
      );
      canvas.drawOval(
        duna,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFDE68A), Color(0xFFF59E0B)],
          ).createShader(duna),
      );
    } else {
      _sombraSuelo(canvas, size, y: 0.90, ancho: 0.68);
    }

    // Cola con mechón oscuro
    final cola = Path()
      ..moveTo(w * 0.18, h * 0.48)
      ..quadraticBezierTo(w * 0.10, h * 0.56, w * 0.12, h * 0.68);
    canvas.drawPath(
      cola,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.12, h * 0.70), width: 5, height: 8),
      Paint()..color = const Color(0xFF451A03),
    );

    // 4 patas largas con rodillas callosas y pezuñas anchas almohadilladas
    for (final (lx, colorPata) in [
      (0.24, const Color(0xFF92400E)),
      (0.34, const Color(0xFFD97706)),
      (0.55, const Color(0xFF92400E)),
      (0.65, const Color(0xFFD97706)),
    ]) {
      canvas.drawLine(
        Offset(w * lx, h * 0.56),
        Offset(w * lx, h * 0.87),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 6.8
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(w * lx, h * 0.56),
        Offset(w * lx, h * 0.87),
        Paint()
          ..color = colorPata
          ..strokeWidth = 4.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(w * lx, h * 0.72),
        2.6,
        Paint()..color = const Color(0xFF78350F),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * lx + 1.2, h * 0.88),
          width: 7.5,
          height: 4.0,
        ),
        Paint()..color = const Color(0xFF451A03),
      );
    }

    // Cuerpo robusto con dos jorobas bien definidas y pelaje lanoso en las cimas
    final cuerpo = Path()
      ..moveTo(w * 0.17, h * 0.58)
      ..quadraticBezierTo(w * 0.15, h * 0.36, w * 0.27, h * 0.36)
      ..quadraticBezierTo(w * 0.36, h * 0.11, w * 0.46, h * 0.34)
      ..quadraticBezierTo(w * 0.56, h * 0.13, w * 0.65, h * 0.38)
      ..quadraticBezierTo(w * 0.74, h * 0.52, w * 0.68, h * 0.62)
      ..quadraticBezierTo(w * 0.44, h * 0.67, w * 0.17, h * 0.58)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFFB45309)],
        ).createShader(cuerpo.getBounds()),
    );
    for (final hx in [0.36, 0.56]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * hx, h * 0.23),
          width: w * 0.12,
          height: h * 0.08,
        ),
        Paint()..color = const Color(0xFF92400E).withValues(alpha: 0.65),
      );
    }
    canvas.drawPath(cuerpo, pBorde);

    // Cuello curvado en S característico del camello
    final cuello = Path()
      ..moveTo(w * 0.64, h * 0.50)
      ..quadraticBezierTo(w * 0.77, h * 0.48, w * 0.79, h * 0.24);
    canvas.drawPath(
      cuello,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      cuello,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.4
        ..strokeCap = StrokeCap.round,
    );

    // Cabeza expresiva con hocico alargado, oreja redondeada y pestañas largas
    final rectCabeza = Rect.fromCenter(
      center: Offset(w * 0.83, h * 0.22),
      width: w * 0.24,
      height: h * 0.16,
    );
    canvas.drawOval(rectCabeza, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawOval(rectCabeza, pBorde);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.75, h * 0.13),
        width: 6.0,
        height: 8.5,
      ),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.75, h * 0.13),
        width: 6.0,
        height: 8.5,
      ),
      pBorde,
    );
    canvas.drawCircle(
      Offset(w * 0.82, h * 0.20),
      2.7,
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawCircle(
      Offset(w * 0.814, h * 0.19),
      1.0,
      Paint()..color = Colors.white,
    );
    // Nariz y sonrisa tranquila
    canvas.drawCircle(
      Offset(w * 0.91, h * 0.21),
      1.4,
      Paint()..color = const Color(0xFF451A03),
    );
  }

  void _pintarDelfin(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pBorde = Paint()
      ..color = const Color(0xFF0C4A6E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!sinFondo) {
      // Olas marinas y espuma donde salta el delfín
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.86),
          width: w * 0.88,
          height: h * 0.18,
        ),
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.55),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.88),
          width: w * 0.68,
          height: h * 0.10,
        ),
        Paint()..color = const Color(0xFFE0F2FE),
      );
    }

    // 1. Aleta pectoral trasera (más oscura para dar volumen 3D)
    final aletaTrasera = Path()
      ..moveTo(w * 0.62, h * 0.51)
      ..quadraticBezierTo(w * 0.68, h * 0.66, w * 0.58, h * 0.67)
      ..quadraticBezierTo(w * 0.57, h * 0.58, w * 0.58, h * 0.51)
      ..close();
    canvas.drawPath(aletaTrasera, Paint()..color = const Color(0xFF0369A1));
    canvas.drawPath(aletaTrasera, pBorde);

    // 2. Aleta dorsal falcada (curvada hacia atrás con punta redondeada, nunca triangular)
    final dorsal = Path()
      ..moveTo(w * 0.54, h * 0.25)
      ..cubicTo(w * 0.51, h * 0.08, w * 0.36, h * 0.07, w * 0.34, h * 0.14)
      ..quadraticBezierTo(w * 0.41, h * 0.19, w * 0.40, h * 0.27)
      ..close();
    canvas.drawPath(dorsal, Paint()..color = const Color(0xFF0284C7));
    canvas.drawPath(dorsal, pBorde);

    // 3. Aleta caudal horizontal (dos lóbulos simétricos con escotadura central)
    final cola = Path()
      ..moveTo(w * 0.17, h * 0.64)
      ..cubicTo(w * 0.08, h * 0.52, w * 0.01, h * 0.56, w * 0.04, h * 0.65)
      ..quadraticBezierTo(w * 0.09, h * 0.69, w * 0.12, h * 0.70)
      ..quadraticBezierTo(w * 0.08, h * 0.74, w * 0.05, h * 0.80)
      ..cubicTo(w * 0.04, h * 0.88, w * 0.17, h * 0.83, w * 0.20, h * 0.71)
      ..close();
    canvas.drawPath(cola, Paint()..color = const Color(0xFF0284C7));
    canvas.drawPath(cola, pBorde);

    // 4. Cuerpo arqueado de delfín mular (Tursiops truncatus):
    // Frente abombada redonda (melón) + surco bien marcado + pico redondeado en botella (rostro)
    final cuerpo = Path()
      ..moveTo(w * 0.15, h * 0.66)
      // Dorso arqueado suave y elegante
      ..cubicTo(w * 0.24, h * 0.24, w * 0.52, h * 0.17, w * 0.70, h * 0.27)
      // Frente abombada redonda (melón característico del delfín)
      ..cubicTo(w * 0.79, h * 0.31, w * 0.82, h * 0.37, w * 0.81, h * 0.41)
      // Pico / rostro alargado y redondeado ("pico de botella")
      ..cubicTo(w * 0.91, h * 0.42, w * 0.97, h * 0.45, w * 0.95, h * 0.49)
      ..cubicTo(w * 0.93, h * 0.53, w * 0.84, h * 0.53, w * 0.76, h * 0.52)
      // Garganta, pecho y vientre curvo hasta el pedúnculo caudal
      ..cubicTo(w * 0.64, h * 0.54, w * 0.52, h * 0.49, w * 0.38, h * 0.49)
      ..cubicTo(w * 0.28, h * 0.50, w * 0.22, h * 0.60, w * 0.18, h * 0.71)
      ..close();

    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
        ).createShader(cuerpo.getBounds()),
    );

    // 5. Vientre y garganta blanco-crema nacarado (bicolor clásico del delfín)
    final vientre = Path()
      ..moveTo(w * 0.20, h * 0.67)
      ..cubicTo(w * 0.27, h * 0.46, w * 0.44, h * 0.41, w * 0.62, h * 0.44)
      ..cubicTo(w * 0.73, h * 0.46, w * 0.82, h * 0.46, w * 0.93, h * 0.49)
      ..cubicTo(w * 0.90, h * 0.53, w * 0.82, h * 0.53, w * 0.76, h * 0.52)
      ..cubicTo(w * 0.64, h * 0.54, w * 0.52, h * 0.49, w * 0.38, h * 0.49)
      ..cubicTo(w * 0.28, h * 0.50, w * 0.23, h * 0.59, w * 0.20, h * 0.67)
      ..close();
    canvas.drawPath(vientre, Paint()..color = const Color(0xFFF0F9FF));

    // Brillo especular húmedo en el lomo
    final brilloLomo = Path()
      ..moveTo(w * 0.32, h * 0.33)
      ..quadraticBezierTo(w * 0.50, h * 0.22, w * 0.68, h * 0.30);
    canvas.drawPath(
      brilloLomo,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(cuerpo, pBorde);

    // 6. Aleta pectoral delantera curva
    final aletaDelantera = Path()
      ..moveTo(w * 0.55, h * 0.47)
      ..cubicTo(w * 0.54, h * 0.63, w * 0.44, h * 0.69, w * 0.39, h * 0.64)
      ..quadraticBezierTo(w * 0.43, h * 0.54, w * 0.48, h * 0.46)
      ..close();
    canvas.drawPath(aletaDelantera, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawPath(aletaDelantera, pBorde);

    // 7. Sonrisa amigable en el pico, mejilla rosada y gran ojo expresivo
    final sonrisa = Path()
      ..moveTo(w * 0.94, h * 0.48)
      ..quadraticBezierTo(w * 0.84, h * 0.50, w * 0.76, h * 0.45);
    canvas.drawPath(sonrisa, pBorde);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.74, h * 0.44),
        width: w * 0.06,
        height: h * 0.04,
      ),
      Paint()..color = const Color(0xFFFB7185).withValues(alpha: 0.45),
    );

    // Ojo grande y simpático
    canvas.drawCircle(
      Offset(w * 0.73, h * 0.38),
      3.8,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.735, h * 0.38),
      2.5,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(w * 0.725, h * 0.37),
      1.1,
      Paint()..color = Colors.white,
    );

    // 8. Espiráculo en la parte superior de la cabeza con chorrito de agua alegre
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.67, h * 0.27),
        width: w * 0.06,
        height: h * 0.03,
      ),
      0.2,
      math.pi * 0.7,
      false,
      pBorde,
    );
    final pChorro = Paint()
      ..color = const Color(0xFF38BDF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final chorroIzq = Path()
      ..moveTo(w * 0.67, h * 0.25)
      ..quadraticBezierTo(w * 0.65, h * 0.14, w * 0.59, h * 0.16);
    final chorroDer = Path()
      ..moveTo(w * 0.68, h * 0.25)
      ..quadraticBezierTo(w * 0.71, h * 0.14, w * 0.76, h * 0.16);
    canvas.drawPath(chorroIzq, pChorro);
    canvas.drawPath(chorroDer, pChorro);
    canvas.drawCircle(
      Offset(w * 0.58, h * 0.18),
      1.8,
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawCircle(
      Offset(w * 0.77, h * 0.18),
      1.8,
      Paint()..color = const Color(0xFF38BDF8),
    );
  }

  void _pintarPinguino(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pBorde = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!sinFondo) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.91),
          width: w * 0.78,
          height: h * 0.14,
        ),
        Paint()..color = const Color(0xFFBAE6FD),
      );
    } else {
      _sombraSuelo(canvas, size, y: 0.91, ancho: 0.56);
    }

    final pNaranja = Paint()..color = const Color(0xFFF97316);
    for (final dx in [-w * 0.14, w * 0.14]) {
      final rPie = Rect.fromCenter(
        center: Offset(cx + dx, h * 0.87),
        width: w * 0.22,
        height: h * 0.11,
      );
      canvas.drawOval(rPie, pNaranja);
      canvas.drawOval(rPie, pBorde);
    }

    for (final (dx, ang) in [(-w * 0.28, 0.28), (w * 0.28, -0.28)]) {
      canvas.save();
      canvas.translate(cx + dx, h * 0.54);
      canvas.rotate(ang);
      final rAla = Rect.fromCenter(
        center: Offset.zero,
        width: w * 0.16,
        height: h * 0.38,
      );
      canvas.drawOval(rAla, Paint()..color = const Color(0xFF1E293B));
      canvas.drawOval(rAla, pBorde);
      canvas.restore();
    }

    final rectCuerpo = Rect.fromCenter(
      center: Offset(cx, h * 0.50),
      width: w * 0.58,
      height: h * 0.76,
    );
    canvas.drawOval(
      rectCuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(rectCuerpo),
    );
    canvas.drawOval(rectCuerpo, pBorde);

    // Manchas auriculares amarillo dorado de pingüino emperador y barriga blanca
    for (final signo in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + signo * w * 0.14, h * 0.34),
          width: w * 0.11,
          height: h * 0.13,
        ),
        Paint()..color = const Color(0xFFFDE047),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.60),
        width: w * 0.40,
        height: h * 0.48,
      ),
      Paint()..color = Colors.white,
    );

    for (final dx in [-w * 0.10, w * 0.10]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.28),
        3.8,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + dx, h * 0.28),
        2.3,
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawCircle(
        Offset(cx + dx - 0.8, h * 0.27),
        0.9,
        Paint()..color = Colors.white,
      );
    }

    final pico = Path()
      ..moveTo(cx - w * 0.09, h * 0.33)
      ..lineTo(cx + w * 0.09, h * 0.33)
      ..lineTo(cx, h * 0.43)
      ..close();
    canvas.drawPath(pico, pNaranja);
    canvas.drawPath(pico, pBorde);
  }

  void _pintarOso(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    _sombraSuelo(canvas, size, y: 0.91, ancho: 0.72);

    final pPelajeOscuro = Paint()..color = const Color(0xFF78350F);
    final pPelaje = Paint()..color = const Color(0xFF92400E);
    final pClaro = Paint()..color = const Color(0xFFFDE68A);
    final pBorde = Paint()
      ..color = const Color(0xFF451A03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Patas traseras con almohadillas plantígradas
    for (final signo in [-1.0, 1.0]) {
      final pata = Rect.fromCenter(
        center: Offset(cx + signo * w * 0.26, h * 0.82),
        width: w * 0.20,
        height: h * 0.20,
      );
      canvas.drawOval(pata, pPelajeOscuro);
      canvas.drawOval(pata, pBorde);
      canvas.drawCircle(
        Offset(cx + signo * w * 0.26, h * 0.84),
        w * 0.05,
        pClaro,
      );
    }

    // Cuerpo robusto de oso pardo
    final rectCuerpo = Rect.fromCenter(
      center: Offset(cx, h * 0.68),
      width: w * 0.68,
      height: h * 0.46,
    );
    canvas.drawOval(rectCuerpo, pPelajeOscuro);
    canvas.drawOval(rectCuerpo, pBorde);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.71),
        width: w * 0.38,
        height: h * 0.26,
      ),
      pClaro,
    );

    // Orejas redondas de oso
    for (final dx in [-w * 0.22, w * 0.22]) {
      canvas.drawCircle(Offset(cx + dx, h * 0.21), w * 0.12, pPelajeOscuro);
      canvas.drawCircle(Offset(cx + dx, h * 0.21), w * 0.12, pBorde);
      canvas.drawCircle(Offset(cx + dx, h * 0.21), w * 0.06, pClaro);
    }

    // Cabeza redonda y expresiva
    final rectCabeza = Rect.fromCircle(
      center: Offset(cx, h * 0.39),
      radius: w * 0.27,
    );
    canvas.drawOval(rectCabeza, pPelaje);
    canvas.drawOval(rectCabeza, pBorde);

    // Hocico crema, trufa oscura triangular y sonrisa
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.45),
        width: w * 0.25,
        height: h * 0.19,
      ),
      pClaro,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.41),
        width: w * 0.11,
        height: h * 0.075,
      ),
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawLine(Offset(cx, h * 0.44), Offset(cx, h * 0.49), pBorde);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.48),
        width: w * 0.14,
        height: h * 0.06,
      ),
      0.1,
      math.pi - 0.2,
      false,
      pBorde,
    );
    for (final dx in [-w * 0.11, w * 0.11]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.34),
        3.2,
        Paint()..color = const Color(0xFF1E293B),
      );
      canvas.drawCircle(
        Offset(cx + dx - 0.9, h * 0.33),
        1.1,
        Paint()..color = Colors.white,
      );
    }
  }

  void _pintarPulpo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pTentaculoBorde = Paint()
      ..color = const Color(0xFF701A75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.4
      ..strokeCap = StrokeCap.round;
    final pTentaculo = Paint()
      ..color = const Color(0xFFC026D3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round;
    final pVentosa = Paint()..color = const Color(0xFFF5D0FE);

    final tentaculos = [
      (
        Offset(cx - 10, h * 0.50),
        Offset(w * 0.10, h * 0.62),
        Offset(w * 0.08, h * 0.80),
      ),
      (
        Offset(cx - 7, h * 0.54),
        Offset(w * 0.22, h * 0.78),
        Offset(w * 0.18, h * 0.92),
      ),
      (
        Offset(cx - 3, h * 0.56),
        Offset(w * 0.36, h * 0.84),
        Offset(w * 0.34, h * 0.95),
      ),
      (
        Offset(cx - 1, h * 0.56),
        Offset(w * 0.46, h * 0.82),
        Offset(w * 0.45, h * 0.94),
      ),
      (
        Offset(cx + 1, h * 0.56),
        Offset(w * 0.54, h * 0.82),
        Offset(w * 0.55, h * 0.94),
      ),
      (
        Offset(cx + 3, h * 0.56),
        Offset(w * 0.64, h * 0.84),
        Offset(w * 0.66, h * 0.95),
      ),
      (
        Offset(cx + 7, h * 0.54),
        Offset(w * 0.78, h * 0.78),
        Offset(w * 0.82, h * 0.92),
      ),
      (
        Offset(cx + 10, h * 0.50),
        Offset(w * 0.90, h * 0.62),
        Offset(w * 0.92, h * 0.80),
      ),
    ];

    for (final t in tentaculos) {
      final path = Path()
        ..moveTo(t.$1.dx, t.$1.dy)
        ..quadraticBezierTo(t.$2.dx, t.$2.dy, t.$3.dx, t.$3.dy);
      canvas.drawPath(path, pTentaculoBorde);
      canvas.drawPath(path, pTentaculo);
      canvas.drawCircle(
        Offset((t.$2.dx + t.$3.dx) / 2, (t.$2.dy + t.$3.dy) / 2),
        1.8,
        pVentosa,
      );
    }

    final manto = Rect.fromCenter(
      center: Offset(cx, h * 0.34),
      width: w * 0.54,
      height: h * 0.48,
    );
    canvas.drawOval(
      manto,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE879F9), Color(0xFFA21CAF)],
        ).createShader(manto),
    );
    canvas.drawOval(
      manto,
      Paint()
        ..color = const Color(0xFF701A75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    for (final dx in [-7.0, 7.0]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.38),
        4.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + dx, h * 0.38),
        2.3,
        Paint()..color = const Color(0xFF1E1B4B),
      );
      canvas.drawCircle(
        Offset(cx + dx - 0.8, h * 0.37),
        0.9,
        Paint()..color = Colors.white,
      );
    }
  }

  void _pintarMariposa(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.52;
    final pBorde = Paint()
      ..color = const Color(0xFF431407)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    for (final s in [-1.0, 1.0]) {
      final alaSup = Path()
        ..moveTo(cx, cy - h * 0.06)
        ..cubicTo(
          cx + s * w * 0.42,
          h * 0.04,
          cx + s * w * 0.48,
          h * 0.48,
          cx,
          cy + h * 0.04,
        )
        ..close();
      canvas.drawPath(
        alaSup,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFF97316), Color(0xFFFACC15)],
          ).createShader(alaSup.getBounds()),
      );
      canvas.drawPath(alaSup, pBorde);
      canvas.drawCircle(
        Offset(cx + s * w * 0.24, h * 0.32),
        w * 0.055,
        Paint()..color = const Color(0xFFFEF08A),
      );

      final alaInf = Path()
        ..moveTo(cx, cy + h * 0.02)
        ..cubicTo(
          cx + s * w * 0.38,
          h * 0.50,
          cx + s * w * 0.32,
          h * 0.88,
          cx,
          cy + h * 0.24,
        )
        ..close();
      canvas.drawPath(alaInf, Paint()..color = const Color(0xFFFB923C));
      canvas.drawPath(alaInf, pBorde);
    }

    // Cuerpo y antenas en espiral
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + h * 0.05),
          width: w * 0.09,
          height: h * 0.46,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.26),
      w * 0.06,
      Paint()..color = const Color(0xFF1E293B),
    );
    for (final s in [-1.0, 1.0]) {
      final antena = Path()
        ..moveTo(cx, h * 0.23)
        ..quadraticBezierTo(
          cx + s * w * 0.14,
          h * 0.08,
          cx + s * w * 0.18,
          h * 0.14,
        );
      canvas.drawPath(antena, pBorde);
    }
  }

  void _pintarRenacuajo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h * 0.52;
    final pBorde = Paint()
      ..color = const Color(0xFF14532D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    // Aleta caudal translúcida para nadar
    final aleta = Path()
      ..moveTo(w * 0.44, cy - h * 0.18)
      ..quadraticBezierTo(w * 0.14, cy - h * 0.24, w * 0.06, cy)
      ..quadraticBezierTo(w * 0.14, cy + h * 0.24, w * 0.44, cy + h * 0.18)
      ..close();
    canvas.drawPath(
      aleta,
      Paint()..color = const Color(0xFF86EFAC).withValues(alpha: 0.65),
    );
    canvas.drawPath(aleta, pBorde);

    // Cabeza/cuerpo globular verde oliva con branquias externas y ojo vivo
    final cuerpo = Rect.fromCenter(
      center: Offset(w * 0.62, cy),
      width: w * 0.46,
      height: h * 0.42,
    );
    canvas.drawOval(
      cuerpo,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF4ADE80), Color(0xFF15803D)],
        ).createShader(cuerpo),
    );
    canvas.drawOval(cuerpo, pBorde);
    canvas.drawCircle(
      Offset(w * 0.72, cy - h * 0.05),
      4.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.73, cy - h * 0.05),
      2.1,
      Paint()..color = const Color(0xFF0F172A),
    );
  }

  void _pintarHuevo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final pBorde = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // Nido de ramitas entrelazadas
    final nido = Rect.fromCenter(
      center: Offset(cx, h * 0.78),
      width: w * 0.80,
      height: h * 0.26,
    );
    canvas.drawOval(nido, Paint()..color = const Color(0xFF92400E));
    canvas.drawOval(nido, pBorde);

    // Huevo abriéndose con polluelo asomando
    final huevo = Path()
      ..moveTo(cx - w * 0.24, h * 0.72)
      ..quadraticBezierTo(cx - w * 0.26, h * 0.18, cx, h * 0.16)
      ..quadraticBezierTo(cx + w * 0.26, h * 0.18, cx + w * 0.24, h * 0.72)
      ..close();
    canvas.drawPath(huevo, Paint()..color = const Color(0xFFFEF9C3));
    canvas.drawPath(huevo, pBorde);

    // Grieta en zigzag
    final grieta = Path()
      ..moveTo(cx - w * 0.22, h * 0.48)
      ..lineTo(cx - w * 0.08, h * 0.42)
      ..lineTo(cx + w * 0.02, h * 0.50)
      ..lineTo(cx + w * 0.12, h * 0.41)
      ..lineTo(cx + w * 0.22, h * 0.47);
    canvas.drawPath(grieta, pBorde);
  }

  void _pintarAguila(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final pBorde = Paint()
      ..color = const Color(0xFF451A03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Cola en abanico marrón con banda clara
    final cola = Path()
      ..moveTo(cx - w * 0.10, h * 0.68)
      ..lineTo(cx - w * 0.22, h * 0.90)
      ..quadraticBezierTo(cx, h * 0.95, cx + w * 0.22, h * 0.90)
      ..lineTo(cx + w * 0.10, h * 0.68)
      ..close();
    canvas.drawPath(cola, Paint()..color = const Color(0xFF78350F));
    canvas.drawPath(cola, pBorde);

    // Alas desplegadas majestuosas con rémiges primarias marcadas
    for (final s in [-1.0, 1.0]) {
      final ala = Path()
        ..moveTo(cx, h * 0.44)
        ..cubicTo(
          cx + s * w * 0.28,
          h * 0.14,
          cx + s * w * 0.48,
          h * 0.18,
          cx + s * w * 0.49,
          h * 0.36,
        )
        ..lineTo(cx + s * w * 0.43, h * 0.42)
        ..lineTo(cx + s * w * 0.46, h * 0.48)
        ..quadraticBezierTo(cx + s * w * 0.28, h * 0.60, cx, h * 0.58)
        ..close();
      canvas.drawPath(
        ala,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF92400E), Color(0xFF78350F)],
          ).createShader(ala.getBounds()),
      );
      canvas.drawPath(ala, pBorde);
    }

    // Cuerpo robusto, garras amarillas y cabeza dorada con pico ganchudo
    final cuerpo = Rect.fromCenter(
      center: Offset(cx, h * 0.56),
      width: w * 0.30,
      height: h * 0.36,
    );
    canvas.drawOval(cuerpo, Paint()..color = const Color(0xFF92400E));
    canvas.drawOval(cuerpo, pBorde);

    // Garras prensiles amarillas
    for (final s in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(cx + s * w * 0.08, h * 0.74),
        3.2,
        Paint()..color = const Color(0xFFF59E0B),
      );
      canvas.drawCircle(Offset(cx + s * w * 0.08, h * 0.74), 3.2, pBorde);
    }

    // Cabeza parda con la nuca dorada, como las águilas de la península
    // (la cabeza blanca es del pigargo americano).
    final cabeza = Path()
      ..moveTo(cx - w * 0.14, h * 0.40)
      ..quadraticBezierTo(cx - w * 0.16, h * 0.18, cx, h * 0.18)
      ..quadraticBezierTo(cx + w * 0.16, h * 0.18, cx + w * 0.14, h * 0.40)
      ..lineTo(cx + w * 0.08, h * 0.44)
      ..lineTo(cx, h * 0.41)
      ..lineTo(cx - w * 0.08, h * 0.44)
      ..close();
    canvas.drawPath(
      cabeza,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF2C46D), Color(0xFFB7791F)],
        ).createShader(cabeza.getBounds()),
    );
    canvas.drawPath(cabeza, pBorde);

    // Pico rapaz curvado amarillo intenso
    final pico = Path()
      ..moveTo(cx - w * 0.05, h * 0.33)
      ..quadraticBezierTo(cx + w * 0.06, h * 0.33, cx + w * 0.05, h * 0.40)
      ..lineTo(cx + w * 0.01, h * 0.46)
      ..quadraticBezierTo(cx - w * 0.04, h * 0.41, cx - w * 0.05, h * 0.33)
      ..close();
    canvas.drawPath(pico, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawPath(pico, pBorde);

    // Ojos penetrantes con ceja rapaz
    for (final s in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(cx + s * w * 0.065, h * 0.30),
        2.5,
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawLine(
        Offset(cx + s * w * 0.02, h * 0.27),
        Offset(cx + s * w * 0.11, h * 0.26),
        pBorde,
      );
    }
  }

  void _pintarSerpiente(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sombraSuelo(canvas, size, y: 0.88, ancho: 0.76);
    final pBorde = Paint()
      ..color = const Color(0xFF14532D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final serpentina = Path()
      ..moveTo(w * 0.12, h * 0.78)
      ..cubicTo(w * 0.28, h * 0.88, w * 0.32, h * 0.52, w * 0.52, h * 0.64)
      ..cubicTo(w * 0.72, h * 0.74, w * 0.60, h * 0.34, w * 0.76, h * 0.30);
    canvas.drawPath(
      serpentina,
      Paint()
        ..color = const Color(0xFF14532D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      serpentina,
      Paint()
        ..color = const Color(0xFF22C55E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.2
        ..strokeCap = StrokeCap.round,
    );
    // Vientre escamado amarillo verdoso claro
    canvas.drawPath(
      serpentina,
      Paint()
        ..color = const Color(0xFFBEF264)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    // Cabeza diferenciada y lengua bífida roja
    final cabeza = Rect.fromCenter(
      center: Offset(w * 0.78, h * 0.29),
      width: w * 0.22,
      height: h * 0.16,
    );
    canvas.drawOval(cabeza, Paint()..color = const Color(0xFF16A34A));
    canvas.drawOval(cabeza, pBorde);
    canvas.drawCircle(
      Offset(w * 0.80, h * 0.27),
      3.2,
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawCircle(
      Offset(w * 0.805, h * 0.27),
      1.8,
      Paint()..color = const Color(0xFF0F172A),
    );
    final lengua = Path()
      ..moveTo(w * 0.89, h * 0.30)
      ..lineTo(w * 0.95, h * 0.30)
      ..lineTo(w * 0.98, h * 0.27)
      ..moveTo(w * 0.95, h * 0.30)
      ..lineTo(w * 0.98, h * 0.33);
    canvas.drawPath(
      lengua,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _pintarRaton(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sombraSuelo(canvas, size, y: 0.88, ancho: 0.66);
    final pBorde = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Cola larga rosada curvada
    final cola = Path()
      ..moveTo(w * 0.24, h * 0.68)
      ..cubicTo(w * 0.04, h * 0.68, w * 0.04, h * 0.42, w * 0.16, h * 0.38);
    canvas.drawPath(
      cola,
      Paint()
        ..color = const Color(0xFFF472B6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Oreja trasera
    canvas.drawCircle(
      Offset(w * 0.56, h * 0.38),
      w * 0.11,
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawCircle(Offset(w * 0.56, h * 0.38), w * 0.11, pBorde);

    // Cuerpo redondeado de ratón de campo con hocico afilado y patitas rosadas
    final cuerpo = Path()
      ..moveTo(w * 0.24, h * 0.72)
      ..cubicTo(w * 0.20, h * 0.44, w * 0.52, h * 0.40, w * 0.68, h * 0.48)
      ..quadraticBezierTo(w * 0.84, h * 0.55, w * 0.88, h * 0.64)
      ..quadraticBezierTo(w * 0.76, h * 0.76, w * 0.58, h * 0.76)
      ..lineTo(w * 0.30, h * 0.76)
      ..close();
    canvas.drawPath(cuerpo, Paint()..color = const Color(0xFF94A3B8));
    // Barriguita gris perla
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.70),
        width: w * 0.36,
        height: h * 0.12,
      ),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawPath(cuerpo, pBorde);

    // Patitas rosadas
    for (final px in [0.34, 0.64]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * px, h * 0.79),
          width: w * 0.12,
          height: h * 0.07,
        ),
        Paint()..color = const Color(0xFFF9A8D4),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * px, h * 0.79),
          width: w * 0.12,
          height: h * 0.07,
        ),
        pBorde,
      );
    }

    // Gran oreja delantera redonda con interior rosado
    canvas.drawCircle(
      Offset(w * 0.64, h * 0.42),
      w * 0.125,
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawCircle(Offset(w * 0.64, h * 0.42), w * 0.125, pBorde);
    canvas.drawCircle(
      Offset(w * 0.64, h * 0.42),
      w * 0.078,
      Paint()..color = const Color(0xFFF9A8D4),
    );

    // Ojo negro brillante, bigotes y naricita rosada
    canvas.drawCircle(
      Offset(w * 0.75, h * 0.56),
      3.0,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.55),
      1.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.88, h * 0.63),
      3.4,
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawLine(
      Offset(w * 0.80, h * 0.64),
      Offset(w * 0.72, h * 0.62),
      pBorde,
    );
    canvas.drawLine(
      Offset(w * 0.80, h * 0.66),
      Offset(w * 0.72, h * 0.68),
      pBorde,
    );
  }

  void _pintarZorro(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sombraSuelo(canvas, size, y: 0.90, ancho: 0.76);
    final pBorde = Paint()
      ..color = const Color(0xFF431407)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 1. Gran cola tupida de zorro rojo (Vulpes vulpes) erguida con punta blanca en zigzag
    final cola = Path()
      ..moveTo(w * 0.28, h * 0.64)
      ..cubicTo(w * 0.08, h * 0.64, w * 0.01, h * 0.36, w * 0.11, h * 0.22)
      ..cubicTo(w * 0.19, h * 0.14, w * 0.30, h * 0.28, w * 0.33, h * 0.54)
      ..close();
    canvas.drawPath(
      cola,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFB923C), Color(0xFFEA580C)],
        ).createShader(cola.getBounds()),
    );
    // Punta blanca esponjosa característica de la cola del zorro
    final puntaBlancaCola = Path()
      ..moveTo(w * 0.05, h * 0.37)
      ..cubicTo(w * 0.04, h * 0.26, w * 0.08, h * 0.19, w * 0.13, h * 0.21)
      ..quadraticBezierTo(w * 0.21, h * 0.24, w * 0.23, h * 0.35)
      ..lineTo(w * 0.17, h * 0.33)
      ..lineTo(w * 0.14, h * 0.39)
      ..lineTo(w * 0.10, h * 0.34)
      ..close();
    canvas.drawPath(puntaBlancaCola, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(cola, pBorde);

    // 2. Cuatro patas esbeltas con "calcetines" oscuros (negro-marrón) en los pies
    void pintarPataZorro(double xBase, double yTop, bool trasera) {
      final colorSup = trasera
          ? const Color(0xFFC2410C)
          : const Color(0xFFEA580C);
      final pata = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * xBase - 4.0, h * yTop, 8.0, h * (0.88 - yTop)),
        const Radius.circular(4),
      );
      canvas.drawRRect(pata, Paint()..color = colorSup);
      // Calcetín oscuro inferior típico del zorro rojo
      final calcetin = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * xBase - 4.0, h * 0.75, 8.0, h * 0.13),
        const Radius.circular(4),
      );
      canvas.drawRRect(calcetin, Paint()..color = const Color(0xFF271206));
      canvas.drawRRect(pata, pBorde);
    }

    pintarPataZorro(0.32, 0.64, true);
    pintarPataZorro(0.54, 0.64, true);
    pintarPataZorro(0.39, 0.64, false);
    pintarPataZorro(0.62, 0.64, false);

    // 3. Cuerpo ágil y estilizado naranja rojizo con vientre y pechera crema-blanca
    final cuerpo = Path()
      ..moveTo(w * 0.26, h * 0.60)
      ..cubicTo(w * 0.26, h * 0.45, w * 0.54, h * 0.44, w * 0.67, h * 0.48)
      ..quadraticBezierTo(w * 0.72, h * 0.62, w * 0.62, h * 0.70)
      ..quadraticBezierTo(w * 0.45, h * 0.72, w * 0.28, h * 0.68)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF97316), Color(0xFFEA580C)],
        ).createShader(cuerpo.getBounds()),
    );

    // Pechera y vientre blanco-crema esponjoso
    final pechera = Path()
      ..moveTo(w * 0.58, h * 0.48)
      ..quadraticBezierTo(w * 0.72, h * 0.56, w * 0.64, h * 0.69)
      ..quadraticBezierTo(w * 0.48, h * 0.71, w * 0.36, h * 0.67)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.58, h * 0.48)
      ..close();
    canvas.drawPath(pechera, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(cuerpo, pBorde);

    // 4. Orejas puntiagudas grandes con puntas oscuras y pelaje interior crema
    for (final (ox, oy, esTrasera) in [
      (0.58, 0.28, true),
      (0.68, 0.29, false),
    ]) {
      final oreja = Path()
        ..moveTo(w * (ox - 0.05), h * oy)
        ..quadraticBezierTo(
          w * (ox - 0.02),
          h * 0.09,
          w * (ox + 0.04),
          h * 0.11,
        )
        ..quadraticBezierTo(
          w * (ox + 0.09),
          h * 0.20,
          w * (ox + 0.06),
          h * (oy + 0.03),
        )
        ..close();
      canvas.drawPath(
        oreja,
        Paint()
          ..color = esTrasera
              ? const Color(0xFFC2410C)
              : const Color(0xFFEA580C),
      );
      // Punta negra de la oreja
      final punta = Path()
        ..moveTo(w * (ox - 0.01), h * 0.17)
        ..quadraticBezierTo(
          w * (ox + 0.01),
          h * 0.10,
          w * (ox + 0.04),
          h * 0.11,
        )
        ..quadraticBezierTo(
          w * (ox + 0.06),
          h * 0.15,
          w * (ox + 0.05),
          h * 0.18,
        )
        ..close();
      canvas.drawPath(punta, Paint()..color = const Color(0xFF271206));
      if (!esTrasera) {
        final interior = Path()
          ..moveTo(w * (ox - 0.02), h * (oy - 0.01))
          ..quadraticBezierTo(
            w * (ox + 0.02),
            h * 0.16,
            w * (ox + 0.04),
            h * (oy + 0.01),
          )
          ..close();
        canvas.drawPath(interior, Paint()..color = const Color(0xFFFFFBEB));
      }
      canvas.drawPath(oreja, pBorde);
    }

    // 5. Cabeza esculpida de zorro con hocico alargado fino y mejillas blancas
    final cabeza = Path()
      ..moveTo(w * 0.54, h * 0.38)
      ..cubicTo(w * 0.54, h * 0.24, w * 0.75, h * 0.23, w * 0.81, h * 0.35)
      // Hocico fino proyectado hacia la derecha
      ..quadraticBezierTo(w * 0.90, h * 0.39, w * 0.95, h * 0.43)
      ..quadraticBezierTo(w * 0.94, h * 0.50, w * 0.82, h * 0.51)
      // Mejilla peluda con patilla lateral
      ..lineTo(w * 0.68, h * 0.55)
      ..lineTo(w * 0.53, h * 0.49)
      ..close();
    canvas.drawPath(cabeza, Paint()..color = const Color(0xFFF97316));

    // Máscara blanca de las mejillas y mandíbula inferior del zorro
    final mejillaBlanca = Path()
      ..moveTo(w * 0.55, h * 0.46)
      ..quadraticBezierTo(w * 0.67, h * 0.41, w * 0.77, h * 0.43)
      ..lineTo(w * 0.94, h * 0.45)
      ..quadraticBezierTo(w * 0.92, h * 0.50, w * 0.82, h * 0.51)
      ..lineTo(w * 0.68, h * 0.55)
      ..lineTo(w * 0.54, h * 0.49)
      ..close();
    canvas.drawPath(mejillaBlanca, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(cabeza, pBorde);

    // 6. Ojo expresivo ámbar/oscuro con brillo, trufa negra brillante y sonrisa
    canvas.drawCircle(
      Offset(w * 0.75, h * 0.37),
      3.6,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.755, h * 0.37),
      2.3,
      Paint()..color = const Color(0xFF271206),
    );
    canvas.drawCircle(
      Offset(w * 0.745, h * 0.36),
      0.9,
      Paint()..color = Colors.white,
    );

    // Trufa negra en la punta del hocico
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.94, h * 0.43),
        width: 6.2,
        height: 4.8,
      ),
      Paint()..color = const Color(0xFF1E1B4B),
    );
    canvas.drawCircle(
      Offset(w * 0.935, h * 0.42),
      1.0,
      Paint()..color = Colors.white,
    );

    // Sonrisa astuta y amigable
    final sonrisa = Path()
      ..moveTo(w * 0.89, h * 0.47)
      ..quadraticBezierTo(w * 0.82, h * 0.49, w * 0.77, h * 0.45);
    canvas.drawPath(sonrisa, pBorde);
  }

  void _pintarConejo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    _sombraSuelo(canvas, size, y: 0.89, ancho: 0.62);
    final pBorde = Paint()
      ..color = const Color(0xFF475569)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Orejas largas erguidas con interior rosado suave
    for (final (dx, rot) in [(-0.04, -0.15), (0.08, 0.08)]) {
      canvas.save();
      canvas.translate(cx + w * dx, h * 0.25);
      canvas.rotate(rot);
      final oreja = Rect.fromCenter(
        center: Offset.zero,
        width: w * 0.13,
        height: h * 0.34,
      );
      canvas.drawOval(oreja, Paint()..color = const Color(0xFFF8FAFC));
      canvas.drawOval(oreja, pBorde);
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(0, 2),
          width: w * 0.065,
          height: h * 0.22,
        ),
        Paint()..color = const Color(0xFFF9A8D4),
      );
      canvas.restore();
    }

    // Rabito algodón esponjoso detrás
    canvas.drawCircle(
      Offset(cx - w * 0.25, h * 0.70),
      w * 0.09,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(Offset(cx - w * 0.25, h * 0.70), w * 0.09, pBorde);

    // Cuerpo regordete y patas traseras fuertes para saltar
    final cuerpo = Rect.fromCenter(
      center: Offset(cx - w * 0.02, h * 0.66),
      width: w * 0.46,
      height: h * 0.36,
    );
    canvas.drawOval(cuerpo, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawOval(cuerpo, pBorde);

    // Pata trasera de salto y patita delantera
    final pataTrasera = Rect.fromCenter(
      center: Offset(cx - w * 0.08, h * 0.81),
      width: w * 0.22,
      height: h * 0.11,
    );
    canvas.drawOval(pataTrasera, Paint()..color = Colors.white);
    canvas.drawOval(pataTrasera, pBorde);
    final pataDelantera = Rect.fromCenter(
      center: Offset(cx + w * 0.14, h * 0.81),
      width: w * 0.12,
      height: h * 0.10,
    );
    canvas.drawOval(pataDelantera, Paint()..color = Colors.white);
    canvas.drawOval(pataDelantera, pBorde);

    // Cabeza con mofletes esponjosos, ojo vivo, bigotes y nariz rosada
    final cabeza = Rect.fromCenter(
      center: Offset(cx + w * 0.10, h * 0.48),
      width: w * 0.34,
      height: h * 0.29,
    );
    canvas.drawOval(cabeza, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawOval(cabeza, pBorde);
    canvas.drawCircle(
      Offset(cx + w * 0.15, h * 0.45),
      3.0,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(cx + w * 0.14, h * 0.44),
      1.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.25, h * 0.49),
      3.0,
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.16, h * 0.52),
        width: w * 0.08,
        height: h * 0.045,
      ),
      Paint()..color = const Color(0xFFF9A8D4).withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant PintorAnimalDetallado oldDelegate) =>
      oldDelegate.id != id || oldDelegate.sinFondo != sinFondo;
}
