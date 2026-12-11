part of '../dibujos_natu.dart';

/// Icono vectorial de Semilla de Sabiduría (sustituye cualquier emoji de bellota/semilla).
class IconoSemilla extends StatelessWidget {
  const IconoSemilla({this.tamano = 20, super.key});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: const IlustracionEstatica(
        grupo: 'insignias',
        id: 'semilla',
        respaldo: CustomPaint(painter: _PintorIconoSemilla()),
      ),
    );
  }
}

class _PintorIconoSemilla extends CustomPainter {
  const _PintorIconoSemilla();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Cuerpo de la semilla/bellota dorada
    final cuerpoPath = Path()
      ..moveTo(cx - w * 0.30, h * 0.42)
      ..cubicTo(cx - w * 0.34, h * 0.74, cx - w * 0.14, h * 0.92, cx, h * 0.96)
      ..cubicTo(
        cx + w * 0.14,
        h * 0.92,
        cx + w * 0.34,
        h * 0.74,
        cx + w * 0.30,
        h * 0.42,
      )
      ..close();

    canvas.drawPath(
      cuerpoPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF59E0B), Color(0xFFB45309)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(
      cuerpoPath,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.075,
    );

    // Brillo lateral de la semilla
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.11, h * 0.64),
        width: w * 0.11,
        height: h * 0.22,
      ),
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.75),
    );

    // Cúpula superior (sombrero de bellota)
    final cupulaRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.36),
        width: w * 0.74,
        height: h * 0.26,
      ),
      topLeft: Radius.circular(w * 0.24),
      topRight: Radius.circular(w * 0.24),
      bottomLeft: Radius.circular(w * 0.08),
      bottomRight: Radius.circular(w * 0.08),
    );
    canvas.drawRRect(cupulaRect, Paint()..color = const Color(0xFF78350F));
    canvas.drawRRect(
      cupulaRect,
      Paint()
        ..color = const Color(0xFF451A03)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.065,
    );

    // Textura reticulada de la cúpula
    final pRed = Paint()
      ..color = const Color(0xFF451A03).withValues(alpha: 0.45)
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - w * 0.18, h * 0.28),
      Offset(cx - w * 0.12, h * 0.44),
      pRed,
    );
    canvas.drawLine(Offset(cx, h * 0.26), Offset(cx, h * 0.45), pRed);
    canvas.drawLine(
      Offset(cx + w * 0.18, h * 0.28),
      Offset(cx + w * 0.12, h * 0.44),
      pRed,
    );

    // Tallo y hojita verde brotando arriba
    final tallo = Paint()
      ..color = const Color(0xFF451A03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, h * 0.23), Offset(cx, h * 0.08), tallo);

    final hoja = Path()
      ..moveTo(cx, h * 0.14)
      ..quadraticBezierTo(cx + w * 0.26, h * 0.02, cx + w * 0.32, h * 0.16)
      ..quadraticBezierTo(cx + w * 0.16, h * 0.24, cx, h * 0.14)
      ..close();
    canvas.drawPath(hoja, Paint()..color = const Color(0xFF22C55E));
    canvas.drawPath(
      hoja,
      Paint()
        ..color = const Color(0xFF15803D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Icono vectorial de Llama de Racha al estilo Duolingo.
class IconoLlamaRacha extends StatelessWidget {
  const IconoLlamaRacha({
    this.tamano = 22,
    this.activa = true,
    this.intensa = false,
    super.key,
  });

  final double tamano;
  final bool activa;
  final bool intensa;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: IlustracionEstatica.pintada(
        grupo: 'insignias',
        id: !activa ? 'llama-inactiva' : (intensa ? 'llama-intensa' : 'llama'),
        pintor: _PintorLlamaRacha(activa: activa, intensa: intensa),
      ),
    );
  }
}

class _PintorLlamaRacha extends CustomPainter {
  const _PintorLlamaRacha({required this.activa, required this.intensa});

  final bool activa;
  final bool intensa;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final colorExterior = !activa
        ? const Color(0xFF94A3B8)
        : (intensa ? const Color(0xFFEF4444) : const Color(0xFFF97316));
    final colorMedio = !activa
        ? const Color(0xFFCBD5E1)
        : (intensa ? const Color(0xFFF97316) : const Color(0xFFFBBF24));
    final colorNucleo = !activa
        ? const Color(0xFFF1F5F9)
        : const Color(0xFFFEF08A);

    // Llama exterior
    final ext = Path()
      ..moveTo(cx, h * 0.05)
      ..cubicTo(
        cx + w * 0.36,
        h * 0.28,
        cx + w * 0.44,
        h * 0.58,
        cx + w * 0.28,
        h * 0.84,
      )
      ..cubicTo(
        cx + w * 0.16,
        h * 0.96,
        cx - w * 0.16,
        h * 0.96,
        cx - w * 0.28,
        h * 0.84,
      )
      ..cubicTo(
        cx - w * 0.44,
        h * 0.58,
        cx - w * 0.32,
        h * 0.34,
        cx - w * 0.12,
        h * 0.22,
      )
      ..cubicTo(cx - w * 0.08, h * 0.32, cx - w * 0.02, h * 0.30, cx, h * 0.05)
      ..close();

    canvas.drawPath(ext, Paint()..color = colorExterior);
    canvas.drawPath(
      ext,
      Paint()
        ..color = !activa
            ? const Color(0xFF64748B)
            : (intensa ? const Color(0xFF991B1B) : const Color(0xFFC2410C))
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06,
    );

    // Llama intermedia
    final med = Path()
      ..moveTo(cx + w * 0.02, h * 0.28)
      ..cubicTo(
        cx + w * 0.24,
        h * 0.46,
        cx + w * 0.26,
        h * 0.70,
        cx + w * 0.16,
        h * 0.86,
      )
      ..cubicTo(
        cx + w * 0.06,
        h * 0.94,
        cx - w * 0.08,
        h * 0.94,
        cx - w * 0.16,
        h * 0.86,
      )
      ..cubicTo(
        cx - w * 0.26,
        h * 0.70,
        cx - w * 0.18,
        h * 0.46,
        cx + w * 0.02,
        h * 0.28,
      )
      ..close();
    canvas.drawPath(med, Paint()..color = colorMedio);

    // Núcleo incandescente
    final nuc = Path()
      ..moveTo(cx + w * 0.02, h * 0.52)
      ..cubicTo(cx + w * 0.14, h * 0.64, cx + w * 0.14, h * 0.80, cx, h * 0.90)
      ..cubicTo(
        cx - w * 0.14,
        h * 0.80,
        cx - w * 0.12,
        h * 0.64,
        cx + w * 0.02,
        h * 0.52,
      )
      ..close();
    canvas.drawPath(nuc, Paint()..color = colorNucleo);

    if (activa && intensa) {
      final chispa = Paint()..color = const Color(0xFFFDE047);
      canvas.drawCircle(Offset(w * 0.16, h * 0.22), w * 0.06, chispa);
      canvas.drawCircle(Offset(w * 0.84, h * 0.26), w * 0.055, chispa);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorLlamaRacha oldDelegate) =>
      oldDelegate.activa != activa || oldDelegate.intensa != intensa;
}

/// Pintor multi-ranura de alta calidad para los accesorios de Natu sobre DibujoMascota.
/// Soporta un único id ('botanico') o varios separados por comas ('botanico,doctor,guardian').
class PintorAccesorioNatu extends CustomPainter {
  const PintorAccesorioNatu({
    required this.traje,
    required this.enRacha,
    this.gesto = 'hola',
  });

  final String traje;
  final bool enRacha;
  final String gesto;

  Set<String> get _activos => traje
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty && s != 'ninguno')
      .toSet();

  void _conTransformacionRanura(
    Canvas canvas,
    double w,
    double h,
    String ranura,
    VoidCallback pintar,
  ) {
    if (gesto == 'icono') {
      pintar();
      return;
    }
    final (
      Offset destino,
      Offset pivoteOriginal,
      double escala,
      double rotacion,
    ) = switch ((ranura, gesto)) {
      // Ranura CABEZA (sombreros, cascos, coronas)
      ('cabeza', 'feliz' || 'racha') => (
        Offset(w * 0.54, h * 0.145),
        Offset(w * 0.50, h * 0.22),
        0.55,
        -0.04,
      ),
      ('cabeza', 'pensando') => (
        Offset(w * 0.61, h * 0.225),
        Offset(w * 0.50, h * 0.22),
        0.54,
        0.08,
      ),
      ('cabeza', 'estudio') => (
        Offset(w * 0.52, h * 0.145),
        Offset(w * 0.50, h * 0.22),
        0.55,
        0.0,
      ),
      ('cabeza', 'pista') => (
        Offset(w * 0.55, h * 0.155),
        Offset(w * 0.50, h * 0.22),
        0.55,
        -0.03,
      ),
      ('cabeza', _) => (
        Offset(w * 0.55, h * 0.16),
        Offset(w * 0.50, h * 0.22),
        0.56,
        -0.02,
      ),

      // Ranura OJOS (gafas, monóculo, visores)
      ('ojos', 'feliz' || 'racha') => (
        Offset(w * 0.55, h * 0.255),
        Offset(w * 0.50, h * 0.47),
        0.52,
        -0.03,
      ),
      ('ojos', 'pensando') => (
        Offset(w * 0.64, h * 0.34),
        Offset(w * 0.50, h * 0.47),
        0.52,
        0.07,
      ),
      ('ojos', 'estudio') => (
        Offset(w * 0.53, h * 0.265),
        Offset(w * 0.50, h * 0.47),
        0.52,
        0.0,
      ),
      ('ojos', 'pista') => (
        Offset(w * 0.57, h * 0.265),
        Offset(w * 0.50, h * 0.47),
        0.52,
        -0.02,
      ),
      ('ojos', _) => (
        Offset(w * 0.57, h * 0.275),
        Offset(w * 0.50, h * 0.47),
        0.52,
        0.0,
      ),

      // Ranura CUELLO (insignias, brújula, emblemas sobre el pañuelo naranja)
      ('cuello', 'feliz' || 'racha') => (
        Offset(w * 0.54, h * 0.49),
        Offset(w * 0.50, h * 0.79),
        0.54,
        0.0,
      ),
      ('cuello', 'pensando') => (
        Offset(w * 0.55, h * 0.55),
        Offset(w * 0.50, h * 0.79),
        0.52,
        0.06,
      ),
      ('cuello', 'estudio') => (
        Offset(w * 0.52, h * 0.48),
        Offset(w * 0.50, h * 0.79),
        0.50,
        0.0,
      ),
      ('cuello', 'pista') => (
        Offset(w * 0.55, h * 0.51),
        Offset(w * 0.50, h * 0.79),
        0.54,
        0.0,
      ),
      (_, _) => (
        Offset(w * 0.55, h * 0.52),
        Offset(w * 0.50, h * 0.79),
        0.55,
        0.0,
      ),
    };

    canvas.save();
    canvas.translate(destino.dx, destino.dy);
    if (rotacion != 0) {
      canvas.rotate(rotacion);
    }
    canvas.scale(escala, escala);
    canvas.translate(-pivoteOriginal.dx, -pivoteOriginal.dy);
    pintar();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final activos = _activos;

    if (enRacha || activos.contains('leyenda_natu')) {
      final pHalo = Paint()
        ..color = const Color(0xFFFFB703).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045;
      canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.46, pHalo);
      _pintarEstrellaDestello(canvas, Offset(w * 0.14, h * 0.18), w * 0.075);
      _pintarEstrellaDestello(canvas, Offset(w * 0.86, h * 0.20), w * 0.065);
    }

    // Un disfraz entero sustituye a los accesorios: no se combinan.
    for (final activo in activos) {
      if (esTrajeDisfraz(activo)) {
        PintorDisfrazNatu(
          id: idDeDisfraz(activo),
          gesto: gesto,
        ).paint(canvas, size);
        return;
      }
    }

    final tieneSombreroCabeza = activos.any(
      (id) =>
          id == 'explorador' ||
          id == 'botanico' ||
          id == 'nocturno' ||
          id == 'apicultor' ||
          id == 'polar' ||
          id == 'maestro_reserva' ||
          id == 'maestro_invernadero' ||
          id == 'birrete_aula',
    );

    // 1. Insignia / Cuello (sobre el nudo del pañuelo naranja de Natu)
    _conTransformacionRanura(canvas, w, h, 'cuello', () {
      if (activos.contains('leyenda_natu')) {
        _pintarMantoLeyenda(canvas, w, h, conCorona: false);
      } else if (activos.contains('medalla_aula')) {
        _pintarMedallaAula(canvas, w, h);
      } else if (activos.contains('racha_fuego')) {
        _pintarEmblemaRachaFuego(canvas, w, h);
      } else if (activos.contains('herbarioro')) {
        _pintarBrocheRobleDorado(canvas, w, h);
      } else if (activos.contains('brujula')) {
        _pintarBrujulaExpedicion(canvas, w, h);
      } else if (activos.contains('guardian')) {
        _pintarInsigniaGuardian(canvas, w, h, conCorona: false);
      }
    });

    // 2. Ojos / Visor (calibrados con los ojos ovalados de la tortuga Natu)
    _conTransformacionRanura(canvas, w, h, 'ojos', () {
      if (activos.contains('maestro_cuerpo')) {
        _pintarVisorBiomedico(canvas, w, h);
      } else if (activos.contains('lupas')) {
        _pintarMonoculoBotanico(canvas, w, h);
      } else if (activos.contains('aviador')) {
        _pintarGafasAviador(canvas, w, h);
      } else if (activos.contains('doctor')) {
        _pintarGafasDoctor(canvas, w, h);
      } else if (activos.contains('marino')) {
        _pintarVisorMarino(canvas, w, h);
      }
    });

    // 3. Cabeza / Sombrero (sobre la coronilla de la tortuga Natu)
    _conTransformacionRanura(canvas, w, h, 'cabeza', () {
      if (activos.contains('birrete_aula')) {
        _pintarBirreteAula(canvas, w, h);
      } else if (activos.contains('maestro_reserva')) {
        _pintarSombreroMaestroReserva(canvas, w, h);
      } else if (activos.contains('maestro_invernadero')) {
        _pintarCoronaMaestroInvernadero(canvas, w, h);
      } else if (activos.contains('polar')) {
        _pintarGorroPolar(canvas, w, h);
      } else if (activos.contains('apicultor')) {
        _pintarSombreroApicultor(canvas, w, h);
      } else if (activos.contains('explorador')) {
        _pintarSombreroExplorador(canvas, w, h);
      } else if (activos.contains('botanico')) {
        _pintarCoronaBotanica(canvas, w, h);
      } else if (activos.contains('nocturno')) {
        _pintarLinternaNocturna(canvas, w, h);
      } else if (!tieneSombreroCabeza && activos.contains('leyenda_natu')) {
        _pintarCoronaMaestroInvernadero(canvas, w, h);
      } else if (!tieneSombreroCabeza && activos.contains('guardian')) {
        _pintarCoronaBotanica(canvas, w, h);
      }
    });
  }

  /// Birrete de graduado: tablero, gorro y borla dorada.
  void _pintarBirreteAula(Canvas canvas, double w, double h) {
    final trazo = Paint()
      ..color = const Color(0xFF3B2314)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeJoin = StrokeJoin.round;
    final gorro = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.30, h * 0.10, w * 0.70, h * 0.23),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(gorro, Paint()..color = const Color(0xFF2B3F66));
    canvas.drawRRect(gorro, trazo);
    final tablero = Path()
      ..moveTo(w * 0.50, h * 0.00)
      ..lineTo(w * 0.94, h * 0.085)
      ..lineTo(w * 0.50, h * 0.17)
      ..lineTo(w * 0.06, h * 0.085)
      ..close();
    canvas.drawPath(tablero, Paint()..color = const Color(0xFF1F2D4D));
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50, h * 0.02)
        ..lineTo(w * 0.80, h * 0.08)
        ..lineTo(w * 0.50, h * 0.10)
        ..close(),
      Paint()..color = const Color(0x33FFFFFF),
    );
    canvas.drawPath(tablero, trazo);
    final oro = Paint()
      ..color = const Color(0xFFF5C518)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.085),
      Offset(w * 0.86, h * 0.10),
      oro,
    );
    canvas.drawLine(
      Offset(w * 0.86, h * 0.10),
      Offset(w * 0.87, h * 0.24),
      oro,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.87, h * 0.27),
          width: w * 0.06,
          height: h * 0.08,
        ),
        Radius.circular(w * 0.02),
      ),
      Paint()..color = const Color(0xFFF5C518),
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.085),
      w * 0.03,
      Paint()..color = const Color(0xFFF5C518),
    );
  }

  /// Medalla dorada con estrella, colgada de una cinta azul y roja.
  void _pintarMedallaAula(Canvas canvas, double w, double h) {
    final centro = Offset(w * 0.50, h * 0.84);
    final r = w * 0.085;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.40, h * 0.68)
        ..lineTo(w * 0.47, h * 0.68)
        ..lineTo(centro.dx, centro.dy - r * 0.6)
        ..lineTo(centro.dx - r * 0.5, centro.dy - r * 0.6)
        ..close(),
      Paint()..color = const Color(0xFF3B82F6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.60, h * 0.68)
        ..lineTo(w * 0.53, h * 0.68)
        ..lineTo(centro.dx, centro.dy - r * 0.6)
        ..lineTo(centro.dx + r * 0.5, centro.dy - r * 0.6)
        ..close(),
      Paint()..color = const Color(0xFFE5484D),
    );
    canvas.drawCircle(centro, r, Paint()..color = const Color(0xFFF5C518));
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..color = const Color(0xFF3B2314)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018,
    );
    canvas.drawCircle(
      centro,
      r * 0.72,
      Paint()..color = const Color(0xFFFFE07A),
    );
    final estrella = Path();
    for (var i = 0; i < 10; i++) {
      final radio = i.isEven ? r * 0.55 : r * 0.24;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = centro + Offset(math.cos(a), math.sin(a)) * radio;
      i == 0 ? estrella.moveTo(p.dx, p.dy) : estrella.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      estrella..close(),
      Paint()..color = const Color(0xFFE08E0B),
    );
  }

  void _pintarEstrellaDestello(Canvas canvas, Offset c, double r) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD166));
  }

  void _pintarSombreroExplorador(Canvas canvas, double w, double h) {
    const cTrazo = Color(0xFF3B2314);
    final pTrazo = Paint()
      ..color = cTrazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Ala curva del salacot de explorador (estilo lámina de diseño de Natu)
    final alaFondo = Path()
      ..moveTo(w * 0.08, h * 0.22)
      ..quadraticBezierTo(w * 0.50, h * 0.15, w * 0.92, h * 0.22)
      ..quadraticBezierTo(w * 0.50, h * 0.29, w * 0.08, h * 0.22)
      ..close();
    canvas.drawPath(alaFondo, Paint()..color = const Color(0xFFD6AD60));
    canvas.drawPath(alaFondo, pTrazo);

    // Cúpula redondeada beige arena con botón superior
    final copaPath = Path()
      ..moveTo(w * 0.20, h * 0.21)
      ..cubicTo(w * 0.20, h * 0.00, w * 0.80, h * 0.00, w * 0.80, h * 0.21)
      ..close();
    canvas.drawPath(copaPath, Paint()..color = const Color(0xFFE9C987));

    // Brillo lateral suave en la cúpula
    final brilloCopa = Path()
      ..moveTo(w * 0.28, h * 0.16)
      ..quadraticBezierTo(w * 0.38, h * 0.05, w * 0.52, h * 0.05)
      ..quadraticBezierTo(w * 0.38, h * 0.09, w * 0.28, h * 0.16)
      ..close();
    canvas.drawPath(
      brilloCopa,
      Paint()..color = const Color(0xFFF7E4B5).withValues(alpha: 0.85),
    );
    canvas.drawPath(copaPath, pTrazo);

    // Botón superior del salacot
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.045),
        width: w * 0.13,
        height: h * 0.045,
      ),
      Paint()..color = const Color(0xFFD6AD60),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.045),
        width: w * 0.13,
        height: h * 0.045,
      ),
      pTrazo,
    );

    // Cinta marrón cuero de explorador
    final cintaRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.19),
        width: w * 0.60,
        height: h * 0.058,
      ),
      Radius.circular(w * 0.025),
    );
    canvas.drawRRect(cintaRect, Paint()..color = const Color(0xFF8C5828));
    canvas.drawRRect(cintaRect, pTrazo);
  }

  void _pintarSombreroMaestroReserva(Canvas canvas, double w, double h) {
    // Sombrero de Guardabosques de Élite con pluma real y huella dorada
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.23),
        width: w * 0.84,
        height: h * 0.13,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.20),
    );

    // Copa con doble hendidura de guardabosques
    final copa = Path()
      ..moveTo(w * 0.22, h * 0.21)
      ..quadraticBezierTo(w * 0.26, h * 0.03, w * 0.40, h * 0.06)
      ..quadraticBezierTo(w * 0.50, h * 0.10, w * 0.60, h * 0.06)
      ..quadraticBezierTo(w * 0.74, h * 0.03, w * 0.78, h * 0.21)
      ..close();
    canvas.drawPath(
      copa,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF854D0E), Color(0xFF422006)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.24)),
    );
    canvas.drawPath(
      copa,
      Paint()
        ..color = const Color(0xFF271202)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );

    // Pluma de águila dorada y turquesa en el lateral
    final pluma = Path()
      ..moveTo(w * 0.68, h * 0.17)
      ..quadraticBezierTo(w * 0.88, h * 0.01, w * 0.84, h * 0.16)
      ..quadraticBezierTo(w * 0.76, h * 0.20, w * 0.68, h * 0.17)
      ..close();
    canvas.drawPath(pluma, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawPath(
      pluma,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022,
    );

    // Ala ancha rígida de guardabosques
    final ala = Path()
      ..moveTo(w * 0.08, h * 0.21)
      ..quadraticBezierTo(w * 0.50, h * 0.16, w * 0.92, h * 0.21)
      ..quadraticBezierTo(w * 0.50, h * 0.27, w * 0.08, h * 0.21)
      ..close();
    canvas.drawPath(ala, Paint()..color = const Color(0xFF713F12));
    canvas.drawPath(
      ala,
      Paint()
        ..color = const Color(0xFF271202)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );

    // Escudo dorado de huella de fauna en el centro
    final centro = Offset(w * 0.50, h * 0.14);
    canvas.drawCircle(
      centro,
      w * 0.055,
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawCircle(
      centro,
      w * 0.055,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.15),
      w * 0.022,
      Paint()..color = const Color(0xFF15803D),
    );
  }

  void _pintarCoronaBotanica(Canvas canvas, double w, double h) {
    final rama = Path()
      ..moveTo(w * 0.16, h * 0.25)
      ..quadraticBezierTo(w * 0.50, h * 0.14, w * 0.84, h * 0.25);
    canvas.drawPath(
      rama,
      Paint()
        ..color = const Color(0xFF15803D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055
        ..strokeCap = StrokeCap.round,
    );

    for (final (lx, ly, ang) in [
      (0.22, 0.22, -0.5),
      (0.38, 0.18, -0.2),
      (0.62, 0.18, 0.2),
      (0.78, 0.22, 0.5),
    ]) {
      canvas.save();
      canvas.translate(w * lx, h * ly);
      canvas.rotate(ang);
      final rHoja = Rect.fromCenter(
        center: Offset.zero,
        width: w * 0.13,
        height: h * 0.07,
      );
      canvas.drawOval(rHoja, Paint()..color = const Color(0xFF22C55E));
      canvas.drawOval(
        rHoja,
        Paint()
          ..color = const Color(0xFF14532D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02,
      );
      canvas.restore();
    }

    _pintarFlorCorona(
      canvas,
      Offset(w * 0.30, h * 0.19),
      w * 0.075,
      const Color(0xFFFB7185),
      const Color(0xFFFEF08A),
    );
    _pintarFlorCorona(
      canvas,
      Offset(w * 0.50, h * 0.16),
      w * 0.09,
      const Color(0xFFFBBF24),
      const Color(0xFF78350F),
    );
    _pintarFlorCorona(
      canvas,
      Offset(w * 0.70, h * 0.19),
      w * 0.075,
      const Color(0xFFC084FC),
      const Color(0xFFFEF08A),
    );
  }

  void _pintarCoronaMaestroInvernadero(Canvas canvas, double w, double h) {
    // Tiara de Cristal Botánico con flor de loto solar y hojas doradas
    final arco = Path()
      ..moveTo(w * 0.14, h * 0.24)
      ..quadraticBezierTo(w * 0.50, h * 0.10, w * 0.86, h * 0.24);
    canvas.drawPath(
      arco,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055
        ..strokeCap = StrokeCap.round,
    );

    for (final (lx, ly, ang) in [
      (0.22, 0.20, -0.45),
      (0.35, 0.16, -0.20),
      (0.65, 0.16, 0.20),
      (0.78, 0.20, 0.45),
    ]) {
      canvas.save();
      canvas.translate(w * lx, h * ly);
      canvas.rotate(ang);
      final rHoja = Rect.fromCenter(
        center: Offset.zero,
        width: w * 0.14,
        height: h * 0.075,
      );
      canvas.drawOval(rHoja, Paint()..color = const Color(0xFF10B981));
      canvas.drawOval(
        rHoja,
        Paint()
          ..color = const Color(0xFFFDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022,
      );
      canvas.restore();
    }

    // Flor de loto imperial en el centro
    final cx = w * 0.50;
    final cy = h * 0.14;
    for (final dx in [-0.08, 0.0, 0.08]) {
      final petalo = Path()
        ..moveTo(cx, cy + h * 0.05)
        ..quadraticBezierTo(
          cx + w * (dx * 1.6),
          cy - h * 0.06,
          cx + w * dx,
          cy - h * 0.10,
        )
        ..quadraticBezierTo(cx, cy - h * 0.04, cx, cy + h * 0.05)
        ..close();
      canvas.drawPath(
        petalo,
        Paint()
          ..color = dx == 0.0
              ? const Color(0xFFF43F5E)
              : const Color(0xFFFB7185),
      );
      canvas.drawPath(
        petalo,
        Paint()
          ..color = const Color(0xFFFDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018,
      );
    }
    canvas.drawCircle(
      Offset(cx, cy + h * 0.02),
      w * 0.04,
      Paint()..color = const Color(0xFFFACC15),
    );
  }

  void _pintarFlorCorona(
    Canvas canvas,
    Offset centro,
    double radio,
    Color colorPetalo,
    Color colorCentro,
  ) {
    final pPetalo = Paint()..color = colorPetalo;
    final pBorde = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radio * 0.18;
    for (var i = 0; i < 5; i++) {
      final ang = i * (2 * math.pi / 5) - math.pi / 2;
      final p = Offset(
        centro.dx + math.cos(ang) * radio * 0.55,
        centro.dy + math.sin(ang) * radio * 0.55,
      );
      canvas.drawCircle(p, radio * 0.48, pPetalo);
      canvas.drawCircle(p, radio * 0.48, pBorde);
    }
    canvas.drawCircle(centro, radio * 0.42, Paint()..color = colorCentro);
  }

  void _pintarGafasDoctor(Canvas canvas, double w, double h) {
    final cy = h * 0.47;
    final rLente = w * 0.145;
    final izq = Offset(w * 0.34, cy);
    final der = Offset(w * 0.66, cy);

    final pCristal = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    final pMonturaSombra = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;
    final pMontura = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.038
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.12, cy - h * 0.03),
      Offset(izq.dx - rLente, cy),
      pMonturaSombra,
    );
    canvas.drawLine(
      Offset(der.dx + rLente, cy),
      Offset(w * 0.88, cy - h * 0.03),
      pMonturaSombra,
    );

    canvas.drawCircle(izq, rLente, pCristal);
    canvas.drawCircle(der, rLente, pCristal);
    canvas.drawCircle(izq, rLente, pMonturaSombra);
    canvas.drawCircle(der, rLente, pMonturaSombra);
    canvas.drawCircle(izq, rLente, pMontura);
    canvas.drawCircle(der, rLente, pMontura);

    final puente = Path()
      ..moveTo(izq.dx + rLente * 0.85, cy)
      ..quadraticBezierTo(w * 0.50, cy - h * 0.05, der.dx - rLente * 0.85, cy);
    canvas.drawPath(puente, pMonturaSombra);
    canvas.drawPath(puente, pMontura);

    final pBrillo = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(izq.dx - rLente * 0.45, cy - rLente * 0.45),
      Offset(izq.dx - rLente * 0.10, cy - rLente * 0.10),
      pBrillo,
    );
    canvas.drawLine(
      Offset(der.dx - rLente * 0.45, cy - rLente * 0.45),
      Offset(der.dx - rLente * 0.10, cy - rLente * 0.10),
      pBrillo,
    );

    final esteto = Path()
      ..moveTo(w * 0.28, h * 0.72)
      ..quadraticBezierTo(w * 0.50, h * 0.88, w * 0.72, h * 0.72);
    canvas.drawPath(
      esteto,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.042
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(w * 0.60, h * 0.83),
      w * 0.055,
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawCircle(
      Offset(w * 0.60, h * 0.83),
      w * 0.055,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022,
    );
  }

  void _pintarVisorBiomedico(Canvas canvas, double w, double h) {
    // Visor Biomédico Holográfico con trazado de pulso vital ECG
    final cy = h * 0.46;
    final visor = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, cy),
        width: w * 0.72,
        height: h * 0.22,
      ),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      visor,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF06B6D4).withValues(alpha: 0.45),
            const Color(0xFF10B981).withValues(alpha: 0.40),
          ],
        ).createShader(visor.outerRect),
    );
    canvas.drawRRect(
      visor,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.048,
    );
    canvas.drawRRect(
      visor,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022,
    );

    // Onda ECG en el visor
    final ecg = Path()
      ..moveTo(w * 0.22, cy)
      ..lineTo(w * 0.36, cy)
      ..lineTo(w * 0.41, cy - h * 0.06)
      ..lineTo(w * 0.46, cy + h * 0.06)
      ..lineTo(w * 0.51, cy - h * 0.03)
      ..lineTo(w * 0.56, cy)
      ..lineTo(w * 0.78, cy);
    canvas.drawPath(
      ecg,
      Paint()
        ..color = const Color(0xFFA7F3D0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _pintarVisorMarino(Canvas canvas, double w, double h) {
    final cy = h * 0.46;
    final snorkelPath = Path()
      ..moveTo(w * 0.76, cy + h * 0.08)
      ..quadraticBezierTo(w * 0.92, cy + h * 0.08, w * 0.90, h * 0.18);
    canvas.drawPath(
      snorkelPath,
      Paint()
        ..color = const Color(0xFF9A3412)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.075
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      snorkelPath,
      Paint()
        ..color = const Color(0xFFFB923C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.048
        ..strokeCap = StrokeCap.round,
    );

    final visorRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, cy),
        width: w * 0.68,
        height: h * 0.25,
      ),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(
      visorRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF38BDF8).withValues(alpha: 0.45),
            const Color(0xFF0284C7).withValues(alpha: 0.35),
          ],
        ).createShader(visorRRect.outerRect),
    );
    canvas.drawRRect(
      visorRRect,
      Paint()
        ..color = const Color(0xFF0369A1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055,
    );
    canvas.drawRRect(
      visorRRect,
      Paint()
        ..color = const Color(0xFFFACC15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );

    canvas.drawLine(
      Offset(w * 0.26, cy - h * 0.05),
      Offset(w * 0.40, cy - h * 0.05),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = w * 0.028
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(w * 0.90, h * 0.09),
      w * 0.032,
      Paint()..color = const Color(0xFFBAE6FD),
    );
  }

  void _pintarLinternaNocturna(Canvas canvas, double w, double h) {
    final cy = h * 0.24;
    final correa = Path()
      ..moveTo(w * 0.15, cy + h * 0.02)
      ..quadraticBezierTo(w * 0.50, cy - h * 0.03, w * 0.85, cy + h * 0.02);
    canvas.drawPath(
      correa,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.075
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      correa,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.042
        ..strokeCap = StrokeCap.round,
    );

    final centroFoco = Offset(w * 0.50, cy - h * 0.01);
    canvas.drawCircle(
      centroFoco,
      w * 0.17,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
    );

    final carcasa = RRect.fromRectAndRadius(
      Rect.fromCenter(center: centroFoco, width: w * 0.24, height: h * 0.15),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(carcasa, Paint()..color = const Color(0xFF475569));
    canvas.drawRRect(
      carcasa,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );

    canvas.drawCircle(
      centroFoco,
      w * 0.075,
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.drawCircle(
      centroFoco,
      w * 0.075,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022,
    );
  }

  void _pintarInsigniaGuardian(
    Canvas canvas,
    double w,
    double h, {
    required bool conCorona,
  }) {
    final cinta = Path()
      ..moveTo(w * 0.30, h * 0.72)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.70, h * 0.72);
    canvas.drawPath(
      cinta,
      Paint()
        ..color = const Color(0xFF047857)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final centroMedalla = Offset(w * 0.50, h * 0.84);
    canvas.drawCircle(
      centroMedalla,
      w * 0.095,
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawCircle(
      centroMedalla,
      w * 0.095,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.024,
    );
    canvas.drawCircle(
      centroMedalla,
      w * 0.052,
      Paint()..color = const Color(0xFF10B981),
    );

    if (conCorona) {
      final path = Path()
        ..moveTo(w * 0.24, h * 0.22)
        ..lineTo(w * 0.27, h * 0.06)
        ..lineTo(w * 0.39, h * 0.15)
        ..lineTo(w * 0.50, h * 0.02)
        ..lineTo(w * 0.61, h * 0.15)
        ..lineTo(w * 0.73, h * 0.06)
        ..lineTo(w * 0.76, h * 0.22)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
          ).createShader(Rect.fromLTWH(0, 0, w, h * 0.25)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.03,
      );
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.14),
        w * 0.042,
        Paint()..color = const Color(0xFF10B981),
      );
    }
  }

  void _pintarMantoLeyenda(
    Canvas canvas,
    double w,
    double h, {
    required bool conCorona,
  }) {
    // Manto real esmeralda y oro en los hombros
    final manto = Path()
      ..moveTo(w * 0.16, h * 0.98)
      ..quadraticBezierTo(w * 0.18, h * 0.68, w * 0.34, h * 0.70)
      ..lineTo(w * 0.66, h * 0.70)
      ..quadraticBezierTo(w * 0.82, h * 0.68, w * 0.84, h * 0.98)
      ..close();
    canvas.drawPath(
      manto,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF047857), Color(0xFF064E3B)],
        ).createShader(Rect.fromLTWH(0, h * 0.68, w, h * 0.30)),
    );
    canvas.drawPath(
      manto,
      Paint()
        ..color = const Color(0xFFFBBF24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035,
    );

    // Gran medallón solar de Leyenda Natural
    final centro = Offset(w * 0.50, h * 0.83);
    canvas.drawCircle(
      centro,
      w * 0.11,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(
      centro,
      w * 0.11,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.026,
    );
    _pintarEstrellaDestello(canvas, centro, w * 0.075);

    if (conCorona) {
      _pintarInsigniaGuardian(canvas, w, h, conCorona: true);
    }
  }

  void _pintarSombreroApicultor(Canvas canvas, double w, double h) {
    final copa = Path()
      ..moveTo(w * 0.25, h * 0.21)
      ..quadraticBezierTo(w * 0.50, h * 0.02, w * 0.75, h * 0.21)
      ..close();
    canvas.drawPath(copa, Paint()..color = const Color(0xFFFDE047));
    canvas.drawPath(
      copa,
      Paint()
        ..color = const Color(0xFF854D0E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );
    final ala = Path()
      ..moveTo(w * 0.08, h * 0.22)
      ..quadraticBezierTo(w * 0.50, h * 0.16, w * 0.92, h * 0.22)
      ..quadraticBezierTo(w * 0.50, h * 0.27, w * 0.08, h * 0.22)
      ..close();
    canvas.drawPath(ala, Paint()..color = const Color(0xFFFACC15));
    canvas.drawPath(
      ala,
      Paint()
        ..color = const Color(0xFF854D0E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );
    // Abejita polinizadora posada sobre el sombrero
    final cAbeja = Offset(w * 0.74, h * 0.10);
    canvas.drawOval(
      Rect.fromCenter(center: cAbeja, width: w * 0.12, height: h * 0.08),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawLine(
      cAbeja + Offset(-w * 0.02, -h * 0.03),
      cAbeja + Offset(-w * 0.02, h * 0.03),
      Paint()
        ..color = const Color(0xFF0F172A)
        ..strokeWidth = w * 0.025,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: cAbeja + Offset(0, -h * 0.05),
        width: w * 0.08,
        height: h * 0.05,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  void _pintarGorroPolar(Canvas canvas, double w, double h) {
    final domo = Path()
      ..moveTo(w * 0.18, h * 0.24)
      ..cubicTo(w * 0.18, h * 0.02, w * 0.82, h * 0.02, w * 0.82, h * 0.24)
      ..close();
    canvas.drawPath(domo, Paint()..color = const Color(0xFF0284C7));
    canvas.drawPath(
      domo,
      Paint()
        ..color = const Color(0xFF0C4A6E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.032,
    );
    // Ribete de borreguito blanco polar y orejeras laterales
    final ribete = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.22),
        width: w * 0.70,
        height: h * 0.09,
      ),
      Radius.circular(w * 0.045),
    );
    canvas.drawRRect(ribete, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawRRect(
      ribete,
      Paint()
        ..color = const Color(0xFF0C4A6E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );
    for (final dx in [0.17, 0.83]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * dx, h * 0.29),
          width: w * 0.11,
          height: h * 0.15,
        ),
        Paint()..color = const Color(0xFFE0F2FE),
      );
    }
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.06),
      w * 0.055,
      Paint()..color = const Color(0xFFF8FAFC),
    );
  }

  void _pintarGafasAviador(Canvas canvas, double w, double h) {
    final cy = h * 0.46;
    final pCorrea = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.12, cy), Offset(w * 0.88, cy), pCorrea);
    for (final cxLente in [w * 0.34, w * 0.66]) {
      final r = Rect.fromCenter(
        center: Offset(cxLente, cy),
        width: w * 0.28,
        height: h * 0.21,
      );
      canvas.drawOval(
        r,
        Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.45),
      );
      canvas.drawOval(
        r,
        Paint()
          ..color = const Color(0xFF78350F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.042,
      );
      canvas.drawOval(
        r,
        Paint()
          ..color = const Color(0xFFFBBF24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018,
      );
    }
  }

  void _pintarMonoculoBotanico(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.66, h * 0.47);
    final r = w * 0.155;
    // Cadenita dorada colgante
    final cadena = Path()
      ..moveTo(c.dx + r * 0.85, c.dy + r * 0.3)
      ..quadraticBezierTo(w * 0.84, h * 0.66, w * 0.68, h * 0.78);
    canvas.drawPath(
      cadena,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()..color = const Color(0xFF6EE7B7).withValues(alpha: 0.32),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.048,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFFFDE047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
  }

  void _pintarBrujulaExpedicion(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.50, h * 0.83);
    canvas.drawCircle(c, w * 0.105, Paint()..color = const Color(0xFFFBBF24));
    canvas.drawCircle(
      c,
      w * 0.105,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.026,
    );
    canvas.drawCircle(c, w * 0.075, Paint()..color = const Color(0xFFFEF3C7));
    final agujaNorte = Path()
      ..moveTo(c.dx, c.dy - w * 0.065)
      ..lineTo(c.dx + w * 0.025, c.dy)
      ..lineTo(c.dx - w * 0.025, c.dy)
      ..close();
    canvas.drawPath(agujaNorte, Paint()..color = const Color(0xFFEF4444));
  }

  void _pintarBrocheRobleDorado(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.50, h * 0.83);
    for (final dir in [-1.0, 1.0]) {
      final hoja = Path()
        ..moveTo(c.dx, c.dy)
        ..quadraticBezierTo(
          c.dx + dir * w * 0.16,
          c.dy - h * 0.08,
          c.dx + dir * w * 0.18,
          c.dy + h * 0.02,
        )
        ..quadraticBezierTo(c.dx + dir * w * 0.08, c.dy + h * 0.07, c.dx, c.dy);
      canvas.drawPath(hoja, Paint()..color = const Color(0xFF16A34A));
      canvas.drawPath(
        hoja,
        Paint()
          ..color = const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02,
      );
    }
    canvas.drawCircle(c, w * 0.065, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      c,
      w * 0.065,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022,
    );
  }

  void _pintarEmblemaRachaFuego(Canvas canvas, double w, double h) {
    final c = Offset(w * 0.50, h * 0.83);
    canvas.drawCircle(c, w * 0.11, Paint()..color = const Color(0xFFEA580C));
    canvas.drawCircle(
      c,
      w * 0.11,
      Paint()
        ..color = const Color(0xFFFDE047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.028,
    );
    final llama = Path()
      ..moveTo(c.dx, c.dy - w * 0.075)
      ..quadraticBezierTo(c.dx + w * 0.065, c.dy, c.dx, c.dy + w * 0.07)
      ..quadraticBezierTo(c.dx - w * 0.065, c.dy, c.dx, c.dy - w * 0.075)
      ..close();
    canvas.drawPath(llama, Paint()..color = const Color(0xFFFEF08A));
  }

  @override
  bool shouldRepaint(covariant PintorAccesorioNatu oldDelegate) =>
      oldDelegate.traje != traje ||
      oldDelegate.enRacha != enRacha ||
      oldDelegate.gesto != gesto;
}

/// Vista previa centrada de cada accesorio para las tarjetas del Armario.
class IconoAccesorioNatu extends StatelessWidget {
  const IconoAccesorioNatu({required this.id, this.tamano = 64, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: IlustracionEstatica(
        grupo: 'accesorios',
        id: id,
        respaldo: CustomPaint(painter: _PintorIconoAccesorio(id: id)),
      ),
    );
  }
}

class _PintorIconoAccesorio extends CustomPainter {
  const _PintorIconoAccesorio({required this.id});

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.44,
      Paint()..color = const Color(0xFFFDF6E2),
    );

    canvas.save();
    switch (id) {
      case 'explorador':
      case 'botanico':
      case 'nocturno':
      case 'apicultor':
      case 'polar':
      case 'maestro_reserva':
      case 'maestro_invernadero':
      case 'birrete_aula':
        canvas.translate(0, h * 0.28);
        canvas.scale(1.0, 1.15);
        PintorAccesorioNatu(
          traje: id,
          enRacha: false,
          gesto: 'icono',
        ).paint(canvas, size);
      case 'doctor':
      case 'marino':
      case 'aviador':
      case 'lupas':
      case 'maestro_cuerpo':
        canvas.translate(0, h * 0.02);
        PintorAccesorioNatu(
          traje: id,
          enRacha: false,
          gesto: 'icono',
        ).paint(canvas, size);
      case 'guardian':
      case 'brujula':
      case 'herbarioro':
      case 'racha_fuego':
      case 'leyenda_natu':
      case 'medalla_aula':
        canvas.translate(0, -h * 0.24);
        canvas.scale(1.0, 1.12);
        PintorAccesorioNatu(
          traje: id,
          enRacha: true,
          gesto: 'icono',
        ).paint(canvas, size);
      default:
        final hoja = Path()
          ..moveTo(w * 0.5, h * 0.72)
          ..quadraticBezierTo(w * 0.20, h * 0.42, w * 0.5, h * 0.20)
          ..quadraticBezierTo(w * 0.80, h * 0.42, w * 0.5, h * 0.72)
          ..close();
        canvas.drawPath(hoja, Paint()..color = const Color(0xFF80B938));
        canvas.drawPath(
          hoja,
          Paint()
            ..color = const Color(0xFF3B2314)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.04,
        );
        canvas.drawLine(
          Offset(w * 0.5, h * 0.28),
          Offset(w * 0.5, h * 0.74),
          Paint()
            ..color = const Color(0xFF3B2314)
            ..strokeWidth = w * 0.04
            ..strokeCap = StrokeCap.round,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorIconoAccesorio oldDelegate) =>
      oldDelegate.id != id;
}

/// Logotipo ilustrado de `NaturalMente — Ciencias Naturales` con brotes y hojas
/// siguiendo el diseño de la lámina oficial de Natu.
class LogoNaturalMente extends StatelessWidget {
  const LogoNaturalMente({this.compacto = false, super.key});

  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final tamTitulo = compacto ? 20.0 : 23.0;
    final tamSubtitulo = compacto ? 10.5 : 11.5;
    final anchoHojas = compacto ? 24.0 : 30.0;
    final altoHojas = compacto ? 34.0 : 40.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: anchoHojas,
          height: altoHojas,
          child: const IlustracionEstatica(
            grupo: 'insignias',
            id: 'logo-hojas-izquierda',
            respaldo: CustomPaint(
              painter: _PintorHojasLogoNaturalMente(izquierda: true),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Texto(
                'NaturalMente',
                style: TextStyle(
                  fontSize: tamTitulo,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF3B2314),
                  ),
                  letterSpacing: -0.4,
                  height: 1.02,
                  shadows: [
                    Shadow(
                      color: context.coloresNaturales.sombra(
                        const Color(0xFFFDF6E2),
                      ),
                      offset: const Offset(0, 1.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: compacto ? 10 : 14,
                    height: 2,
                    decoration: BoxDecoration(
                      color: context.coloresNaturales.superficie(
                        const Color(0xFF72B034),
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Texto(
                      'Ciencias Naturales',
                      style: TextStyle(
                        fontSize: tamSubtitulo,
                        fontWeight: FontWeight.w800,
                        color: context.coloresNaturales.contenido(
                          const Color(0xFF54331D),
                        ),
                        letterSpacing: 0.3,
                        height: 1.05,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: compacto ? 10 : 14,
                    height: 2,
                    decoration: BoxDecoration(
                      color: context.coloresNaturales.superficie(
                        const Color(0xFF72B034),
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: anchoHojas,
          height: altoHojas,
          child: const IlustracionEstatica(
            grupo: 'insignias',
            id: 'logo-hojas-derecha',
            respaldo: CustomPaint(
              painter: _PintorHojasLogoNaturalMente(izquierda: false),
            ),
          ),
        ),
      ],
    );
  }
}

class _PintorHojasLogoNaturalMente extends CustomPainter {
  const _PintorHojasLogoNaturalMente({required this.izquierda});

  final bool izquierda;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pTrazo = Paint()
      ..color = const Color(0xFF3B2314)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    if (!izquierda) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    void pintarHoja(
      Offset base,
      Offset punta,
      Offset ctrlSup,
      Offset ctrlInf,
      Color color,
    ) {
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(ctrlSup.dx, ctrlSup.dy, punta.dx, punta.dy)
        ..quadraticBezierTo(ctrlInf.dx, ctrlInf.dy, base.dx, base.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(path, pTrazo);
      canvas.drawLine(
        base,
        Offset(
          base.dx + (punta.dx - base.dx) * 0.68,
          base.dy + (punta.dy - base.dy) * 0.68,
        ),
        Paint()
          ..color = const Color(0xFF3B2314)
          ..strokeWidth = w * 0.06
          ..strokeCap = StrokeCap.round,
      );
    }

    // Hoja superior inclinada hacia arriba
    pintarHoja(
      Offset(w * 0.88, h * 0.36),
      Offset(w * 0.22, h * 0.10),
      Offset(w * 0.64, h * 0.04),
      Offset(w * 0.38, h * 0.38),
      const Color(0xFF9BC53D),
    );
    // Hoja central principal
    pintarHoja(
      Offset(w * 0.90, h * 0.54),
      Offset(w * 0.08, h * 0.44),
      Offset(w * 0.42, h * 0.24),
      Offset(w * 0.42, h * 0.68),
      const Color(0xFF72B034),
    );
    // Hoja inferior redondeada
    pintarHoja(
      Offset(w * 0.88, h * 0.68),
      Offset(w * 0.26, h * 0.84),
      Offset(w * 0.44, h * 0.56),
      Offset(w * 0.66, h * 0.92),
      const Color(0xFF9BC53D),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorHojasLogoNaturalMente oldDelegate) =>
      oldDelegate.izquierda != izquierda;
}
