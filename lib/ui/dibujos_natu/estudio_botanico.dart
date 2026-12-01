part of '../dibujos_natu.dart';

/// Visor botánico interactivo para «Árbol, arbusto o hierba»:
/// muestra cómo el viento curva de forma distinta la copa de un árbol (tronco rígido),
/// las ramas bajas de un arbusto o el tallo entero de una hierba flexible, y dibuja
/// una lente macro sobre la corteza o el tallo tierno al activar la lupa.
class VisorBotanicoInteractivo extends StatelessWidget {
  const VisorBotanicoInteractivo({
    required this.especimenId,
    required this.lupaActiva,
    required this.vientoActivo,
    super.key,
  });

  final String especimenId;
  final bool lupaActiva;
  final bool vientoActivo;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: vientoActivo ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, factorViento, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: lupaActiva ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, factorLupa, _) {
            return CustomPaint(
              painter: _PintorEstudioBotanico(
                especimenId: especimenId,
                viento: factorViento.clamp(0.0, 1.2),
                lupa: factorLupa.clamp(0.0, 1.0),
              ),
              child: const SizedBox.expand(),
            );
          },
        );
      },
    );
  }
}

class _PintorEstudioBotanico extends CustomPainter {
  const _PintorEstudioBotanico({
    required this.especimenId,
    required this.viento,
    required this.lupa,
  });

  final String especimenId;
  final double viento;
  final double lupa;

  String get _porte => switch (especimenId) {
    'encina' || 'pino' || 'olivo' || 'manzano' || 'chopo' => 'arbol',
    'romero' || 'rosal' || 'lavanda' || 'tomillo' => 'arbusto',
    _ => 'hierba',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sueloY = h * 0.86;

    // Suelo botánico con estrato de tierra y hierba rasa
    final rSuelo = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, sueloY, w * 0.80, h * 0.11),
      const Radius.circular(8),
    );
    canvas.drawRRect(rSuelo, Paint()..color = const Color(0xFF854D0E));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, sueloY, w * 0.80, h * 0.035),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF4ADE80),
    );

    // Corrientes de aire si el viento está activo
    if (viento > 0.02) {
      final pAire = Paint()
        ..color = const Color(0xFF0284C7)
            .withValues(alpha: (0.55 * viento).clamp(0.0, 0.7))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      for (final yRel in [0.22, 0.42, 0.62]) {
        final path = Path()
          ..moveTo(w * 0.22, h * yRel)
          ..quadraticBezierTo(
            w * 0.48,
            h * (yRel - 0.05 * viento),
            w * 0.82,
            h * yRel,
          );
        canvas.drawPath(path, pAire);
      }
    }

    final cx = w * 0.56;
    final porte = _porte;

    if (porte == 'arbol') {
      _pintarArbol(canvas, w, h, cx, sueloY);
    } else if (porte == 'arbusto') {
      _pintarArbusto(canvas, w, h, cx, sueloY);
    } else {
      _pintarHierba(canvas, w, h, cx, sueloY);
    }

    // Lupa macro de tallo/corteza cuando está activa
    if (lupa > 0.02) {
      _pintarLenteMacro(canvas, w, h, cx, sueloY, porte);
    }
  }

  void _pintarArbol(
    Canvas canvas,
    double w,
    double h,
    double cx,
    double sueloY,
  ) {
    // El tronco leñoso NO se dobla con el viento; solo se mece la copa arriba
    final desplazamientoCopa = w * 0.045 * viento;
    final esChopo = especimenId == 'chopo';
    final colorCorteza = esChopo
        ? const Color(0xFF78716C)
        : const Color(0xFF78350F);
    final pTronco = Paint()..color = colorCorteza;
    final pBorde = Paint()
      ..color = const Color(0xFF451A03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final anchoBase = esChopo ? w * 0.055 : w * 0.085;
    final anchoAlto = esChopo ? w * 0.032 : w * 0.048;
    final altoTroncoY = esChopo ? h * 0.36 : h * 0.46;

    final tronco = Path()
      ..moveTo(cx - anchoBase, sueloY)
      ..quadraticBezierTo(
        cx - anchoAlto * 1.1,
        h * 0.64,
        cx - anchoAlto,
        altoTroncoY,
      )
      ..lineTo(cx + anchoAlto, altoTroncoY)
      ..quadraticBezierTo(
        cx + anchoAlto * 1.1,
        h * 0.64,
        cx + anchoBase,
        sueloY,
      )
      ..close();
    canvas.drawPath(tronco, pTronco);
    canvas.drawPath(tronco, pBorde);

    // Surcos de corteza leñosa
    final pSurco = Paint()
      ..color = const Color(0xFF451A03)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - w * 0.018, altoTroncoY + 8),
      Offset(cx - w * 0.025, sueloY - 4),
      pSurco,
    );
    canvas.drawLine(
      Offset(cx + w * 0.015, altoTroncoY + 6),
      Offset(cx + w * 0.022, sueloY - 6),
      pSurco,
    );

    // Ramas principales altas
    for (final dir in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(cx, altoTroncoY + 4),
        Offset(
          cx + dir * w * 0.11 + desplazamientoCopa * 0.5,
          altoTroncoY - h * 0.10,
        ),
        Paint()
          ..color = colorCorteza
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round,
      );
    }

    final copaCentro = Offset(cx + desplazamientoCopa, h * 0.28);
    if (especimenId == 'pino') {
      for (final (yCima, yBase, anchoPiso) in [
        (0.24, 0.48, 0.23),
        (0.15, 0.36, 0.18),
        (0.07, 0.25, 0.13),
      ]) {
        final piso = Path()
          ..moveTo(copaCentro.dx, h * yCima)
          ..lineTo(copaCentro.dx - w * anchoPiso, h * yBase)
          ..lineTo(copaCentro.dx + w * anchoPiso, h * yBase)
          ..close();
        canvas.drawPath(piso, Paint()..color = const Color(0xFF15803D));
        canvas.drawPath(
          piso,
          Paint()
            ..color = const Color(0xFF14532D)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
      }
      // Piñas marrones colgando
      for (final off in [
        Offset(-w * 0.09, h * 0.08),
        Offset(w * 0.08, h * 0.04),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: copaCentro + off, width: 6, height: 9),
          Paint()..color = const Color(0xFF78350F),
        );
      }
    } else if (esChopo) {
      // Copa piramidal alta y esbelta típica del chopo de ribera
      final copaChopo = Path()
        ..moveTo(copaCentro.dx, h * 0.06)
        ..quadraticBezierTo(
          copaCentro.dx + w * 0.18,
          h * 0.26,
          copaCentro.dx + w * 0.12,
          h * 0.46,
        )
        ..quadraticBezierTo(
          copaCentro.dx,
          h * 0.50,
          copaCentro.dx - w * 0.12,
          h * 0.46,
        )
        ..quadraticBezierTo(
          copaCentro.dx - w * 0.18,
          h * 0.26,
          copaCentro.dx,
          h * 0.06,
        )
        ..close();
      canvas.drawPath(copaChopo, Paint()..color = const Color(0xFF22C55E));
      canvas.drawPath(
        copaChopo,
        Paint()
          ..color = const Color(0xFF15803D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      // Volúmenes internos de hojas acorazonadas de chopo
      for (final dy in [0.18, 0.28, 0.38]) {
        canvas.drawCircle(
          Offset(copaCentro.dx - w * 0.04, h * dy),
          w * 0.055,
          Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.65),
        );
      }
    } else {
      // Copa frondosa multicapa (encina, manzano, olivo)
      final colorCopa = switch (especimenId) {
        'olivo' => const Color(0xFF4D7C0F),
        'manzano' => const Color(0xFF16A34A),
        _ => const Color(0xFF15803D),
      };
      final colorLuz = switch (especimenId) {
        'olivo' => const Color(0xFF84CC16),
        'manzano' => const Color(0xFF4ADE80),
        _ => const Color(0xFF22C55E),
      };
      for (final (ox, oy, r) in [
        (-0.14, 0.06, 0.11),
        (0.14, 0.06, 0.11),
        (-0.08, -0.04, 0.12),
        (0.08, -0.04, 0.12),
        (0.0, -0.09, 0.12),
        (0.0, 0.03, 0.13),
      ]) {
        final c = copaCentro + Offset(w * ox, h * oy);
        canvas.drawCircle(c, w * r, Paint()..color = colorCopa);
        canvas.drawCircle(
          c + const Offset(-2, -2),
          w * r * 0.65,
          Paint()..color = colorLuz.withValues(alpha: 0.38),
        );
      }
      if (especimenId == 'manzano') {
        // Manzanas rojas brillantes con hoja verde
        for (final off in [
          Offset(-w * 0.11, h * 0.04),
          Offset(w * 0.10, h * 0.05),
          Offset(-w * 0.03, -h * 0.05),
          Offset(w * 0.06, -h * 0.04),
          Offset(0, h * 0.07),
        ]) {
          final posM = copaCentro + off;
          canvas.drawCircle(
            posM,
            5.2,
            Paint()..color = const Color(0xFFEF4444),
          );
          canvas.drawCircle(
            posM,
            5.2,
            Paint()
              ..color = const Color(0xFF991B1B)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          );
          canvas.drawCircle(
            posM + const Offset(-1.5, -1.5),
            1.5,
            Paint()..color = const Color(0xFFFECACA),
          );
        }
      } else {
        // Bellotas o aceitunas
        final colorFruto = especimenId == 'olivo'
            ? const Color(0xFF365314)
            : const Color(0xFFB45309);
        for (final off in [
          Offset(-w * 0.09, h * 0.03),
          Offset(w * 0.09, -h * 0.01),
          Offset(0, h * 0.05),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: copaCentro + off, width: 6, height: 8),
            Paint()..color = colorFruto,
          );
        }
      }
    }
  }

  void _pintarArbusto(
    Canvas canvas,
    double w,
    double h,
    double cx,
    double sueloY,
  ) {
    // Mata leñosa baja cuyos tallos nacen directamente desde la tierra y están cubiertos de hojitas
    final inclinacion = w * 0.09 * viento;
    final esTomillo = especimenId == 'tomillo';
    final pRama = Paint()
      ..color = const Color(0xFF713F12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = esTomillo ? 2.4 : 3.2
      ..strokeCap = StrokeCap.round;

    // Almohadilla verde de base arbustiva para que parezca una mata real y no palos sueltos
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          cx + inclinacion * 0.4,
          sueloY - h * (esTomillo ? 0.12 : 0.18),
        ),
        width: w * 0.46,
        height: h * (esTomillo ? 0.24 : 0.34),
      ),
      Paint()..color = const Color(0xFF15803D).withValues(alpha: 0.45),
    );

    final angulos = [-0.22, -0.11, 0.0, 0.11, 0.22];
    for (final a in angulos) {
      final alturaTallo = esTomillo ? 0.56 : 0.42;
      final finX = cx + w * a + inclinacion;
      final finY = h * (alturaTallo + a.abs() * 0.28);
      final baseX = cx + w * a * 0.20;
      final ctrlX = cx + w * a * 0.65 + inclinacion * 0.4;
      final ctrlY = h * 0.68;

      final path = Path()
        ..moveTo(baseX, sueloY)
        ..quadraticBezierTo(ctrlX, ctrlY, finX, finY);
      canvas.drawPath(path, pRama);

      // Pares de hojitas a lo largo de todo el tallo leñoso
      for (final t in [0.30, 0.52, 0.74, 0.92]) {
        final px = baseX + (finX - baseX) * t;
        final py = sueloY + (finY - sueloY) * t;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px - 4.5, py),
            width: 7.5,
            height: 4.0,
          ),
          Paint()..color = const Color(0xFF16A34A),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px + 4.5, py),
            width: 7.5,
            height: 4.0,
          ),
          Paint()..color = const Color(0xFF22C55E),
        );
      }

      // Inflorescencia terminal según especie
      final colorFlor = switch (especimenId) {
        'rosal' => const Color(0xFFE11D48),
        'lavanda' => const Color(0xFF9333EA),
        'tomillo' => const Color(0xFFF472B6),
        _ => const Color(0xFF60A5FA),
      };
      for (final off in [
        const Offset(0, -4),
        const Offset(-4, 0),
        const Offset(4, 0),
      ]) {
        canvas.drawCircle(
          Offset(finX, finY) + off,
          3.6,
          Paint()..color = colorFlor,
        );
      }
      canvas.drawCircle(
        Offset(finX, finY - 2),
        1.8,
        Paint()..color = const Color(0xFFFEF08A),
      );
    }
  }

  void _pintarHierba(
    Canvas canvas,
    double w,
    double h,
    double cx,
    double sueloY,
  ) {
    final doblado = w * 0.24 * viento;

    if (especimenId == 'cesped') {
      // Mata densa de briznas de hierba finas y tiernas que se doblan todas juntas con el viento
      final desplazamientos = [
        -0.22,
        -0.17,
        -0.12,
        -0.07,
        -0.02,
        0.03,
        0.08,
        0.13,
        0.18,
        0.23,
      ];
      for (var i = 0; i < desplazamientos.length; i++) {
        final dxBase = cx + w * desplazamientos[i];
        final alt = h * (0.48 + (i % 3) * 0.06 + 0.08 * viento);
        final brizna = Path()
          ..moveTo(dxBase, sueloY)
          ..quadraticBezierTo(
            dxBase + doblado * 0.45,
            h * 0.68,
            dxBase + doblado + (i - 4.5) * 2.2,
            alt,
          );
        canvas.drawPath(
          brizna,
          Paint()
            ..color = i.isEven
                ? const Color(0xFF16A34A)
                : const Color(0xFF22C55E)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
      }
      return;
    }

    if (especimenId == 'tomatera') {
      // Tallo herbáceo verde jugoso con ramas laterales, hojas dentadas y tomates rojos brillantes
      final puntaX = cx + doblado * 0.85;
      final puntaY = h * (0.32 + 0.08 * viento);
      final pTallo = Paint()
        ..color = const Color(0xFF16A34A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round;

      final tallo = Path()
        ..moveTo(cx, sueloY)
        ..quadraticBezierTo(cx + doblado * 0.40, h * 0.58, puntaX, puntaY);
      canvas.drawPath(tallo, pTallo);

      // Ramas laterales con hojas verdes y tomates rojos maduros
      for (final (t, dir) in [(0.38, -1.0), (0.62, 1.0), (0.82, -1.0)]) {
        final rx = cx + (puntaX - cx) * t;
        final ry = sueloY + (puntaY - sueloY) * t;
        final finRx = rx + dir * w * 0.13 + doblado * 0.25;
        final finRy = ry - h * 0.04;
        canvas.drawLine(
          Offset(rx, ry),
          Offset(finRx, finRy),
          pTallo..strokeWidth = 2.8,
        );
        // Hoja compuesta
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(finRx, finRy - 4),
            width: 14,
            height: 7,
          ),
          Paint()..color = const Color(0xFF22C55E),
        );
        // Tomate rojo redondo con cáliz verde
        final posTomate = Offset(finRx - dir * 4, finRy + 7);
        canvas.drawCircle(
          posTomate,
          7.2,
          Paint()..color = const Color(0xFFEF4444),
        );
        canvas.drawCircle(
          posTomate,
          7.2,
          Paint()
            ..color = const Color(0xFF991B1B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        canvas.drawCircle(
          posTomate + const Offset(-2, -2),
          2.0,
          Paint()..color = const Color(0xFFFECACA),
        );
        canvas.drawCircle(
          posTomate + const Offset(0, -6.5),
          2.5,
          Paint()..color = const Color(0xFF15803D),
        );
      }
      // Florecilla amarilla apical de la tomatera
      canvas.drawCircle(
        Offset(puntaX, puntaY),
        4.5,
        Paint()..color = const Color(0xFFFACC15),
      );
      return;
    }

    // Tallo herbáceo verde/dorado, fino y muy flexible que se dobla entero con el viento
    final puntaX = cx + doblado;
    final puntaY = h * (0.38 + 0.10 * viento);

    final tallo = Path()
      ..moveTo(cx, sueloY)
      ..quadraticBezierTo(cx + doblado * 0.45, h * 0.60, puntaX, puntaY);
    canvas.drawPath(
      tallo,
      Paint()
        ..color = especimenId == 'trigo'
            ? const Color(0xFFCA8A04)
            : const Color(0xFF22C55E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    // Hojas basales tiernas en el tallo
    for (final dir in [-1.0, 1.0]) {
      final hoja = Path()
        ..moveTo(cx + doblado * 0.25, h * 0.68)
        ..quadraticBezierTo(
          cx + dir * w * 0.10 + doblado * 0.35,
          h * 0.60,
          cx + dir * w * 0.14 + doblado * 0.4,
          h * 0.65,
        )
        ..quadraticBezierTo(
          cx + dir * w * 0.08 + doblado * 0.3,
          h * 0.72,
          cx + doblado * 0.25,
          h * 0.68,
        );
      canvas.drawPath(
        hoja,
        Paint()
          ..color = especimenId == 'trigo'
              ? const Color(0xFFEAB308)
              : const Color(0xFF16A34A),
      );
    }

    if (especimenId == 'amapola') {
      // Flor de amapola silvestre con 4 grandes pétalos rojos sedosos superpuestos y centro negro con estambres
      final centroFlor = Offset(puntaX, puntaY);
      final pBordePetalo = Paint()
        ..color = const Color(0xFF991B1B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      for (final (ox, oy, rx, ry, tono) in [
        (-9.0, -2.0, 13.0, 11.0, const Color(0xFFDC2626)),
        (9.0, -2.0, 13.0, 11.0, const Color(0xFFDC2626)),
        (0.0, -9.0, 14.0, 11.5, const Color(0xFFEF4444)),
        (0.0, 6.0, 14.5, 11.5, const Color(0xFFF87171)),
      ]) {
        final rectPetalo = Rect.fromCenter(
          center: centroFlor + Offset(ox, oy),
          width: rx * 2,
          height: ry * 2,
        );
        canvas.drawOval(rectPetalo, Paint()..color = tono);
        canvas.drawOval(rectPetalo, pBordePetalo);
      }

      // Centro oscuro de la cápsula y corona de estambres
      canvas.drawCircle(
        centroFlor,
        6.2,
        Paint()..color = const Color(0xFF1E293B),
      );
      for (var i = 0; i < 8; i++) {
        final ang = i * math.pi / 4;
        canvas.drawCircle(
          centroFlor + Offset(math.cos(ang) * 7.8, math.sin(ang) * 7.8),
          1.4,
          Paint()..color = const Color(0xFFFEF08A),
        );
      }
      canvas.drawCircle(
        centroFlor,
        2.6,
        Paint()..color = const Color(0xFF4ADE80),
      );
    } else if (especimenId == 'trigo') {
      for (var i = 0; i < 5; i++) {
        final posGrano = Offset(puntaX - i * 2.0 * viento, puntaY + i * 5.2);
        canvas.drawOval(
          Rect.fromCenter(
            center: posGrano + const Offset(-3.5, 0),
            width: 7,
            height: 4.5,
          ),
          Paint()..color = const Color(0xFFEAB308),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: posGrano + const Offset(3.5, 0),
            width: 7,
            height: 4.5,
          ),
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    } else {
      // Trébol de 3 foliolos verdes acorazonados
      for (final off in [
        const Offset(-7, -3),
        const Offset(7, -3),
        const Offset(0, -10),
      ]) {
        canvas.drawCircle(
          Offset(puntaX, puntaY) + off,
          6.5,
          Paint()..color = const Color(0xFF16A34A),
        );
        canvas.drawCircle(
          Offset(puntaX, puntaY) + off,
          3.0,
          Paint()..color = const Color(0xFF86EFAC),
        );
      }
    }
  }

  void _pintarLenteMacro(
    Canvas canvas,
    double w,
    double h,
    double cx,
    double sueloY,
    String porte,
  ) {
    final centroLupa = Offset(cx + w * 0.14, h * 0.62);
    final radio = w * 0.18 * lupa;
    if (radio < 4) return;

    // Mango de la lupa
    canvas.drawLine(
      centroLupa + Offset(radio * 0.68, radio * 0.68),
      centroLupa + Offset(radio * 1.35, radio * 1.35),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );

    // Fondo interior de la lente macro
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centroLupa, radius: radio)),
    );
    canvas.drawCircle(
      centroLupa,
      radio,
      Paint()..color = const Color(0xFFFEFCE8),
    );

    if (porte == 'arbol') {
      // Textura macro de corteza rugosa y anillos de madera dura
      canvas.drawRect(
        Rect.fromCenter(
          center: centroLupa,
          width: radio * 1.3,
          height: radio * 2,
        ),
        Paint()..color = const Color(0xFF78350F),
      );
      final pGrieta = Paint()
        ..color = const Color(0xFF451A03)
        ..strokeWidth = 2.2;
      for (final dx in [-0.35, 0.0, 0.35]) {
        canvas.drawLine(
          Offset(centroLupa.dx + radio * dx, centroLupa.dy - radio),
          Offset(centroLupa.dx + radio * (dx * 0.8), centroLupa.dy + radio),
          pGrieta,
        );
      }
    } else if (porte == 'arbusto') {
      // Macro de varios tallos leñosos ramificando desde el cuello de la raíz
      final pRama = Paint()
        ..color = const Color(0xFF854D0E)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (final dx in [-0.55, -0.20, 0.20, 0.55]) {
        canvas.drawLine(
          Offset(centroLupa.dx, centroLupa.dy + radio * 0.85),
          Offset(centroLupa.dx + radio * dx, centroLupa.dy - radio * 0.75),
          pRama,
        );
      }
    } else {
      // Macro de tallo herbáceo verde tierno con haces vasculares y pelillos
      canvas.drawRect(
        Rect.fromCenter(
          center: centroLupa,
          width: radio * 0.72,
          height: radio * 2,
        ),
        Paint()..color = const Color(0xFF4ADE80),
      );
      canvas.drawLine(
        Offset(centroLupa.dx, centroLupa.dy - radio),
        Offset(centroLupa.dx, centroLupa.dy + radio),
        Paint()
          ..color = const Color(0xFF15803D)
          ..strokeWidth = 2.0,
      );
    }
    canvas.restore();

    // Aro dorado de la lupa y reflejo de cristal
    canvas.drawCircle(
      centroLupa,
      radio,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawArc(
      Rect.fromCircle(center: centroLupa, radius: radio * 0.78),
      -2.4,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorEstudioBotanico oldDelegate) =>
      oldDelegate.especimenId != especimenId ||
      oldDelegate.viento != viento ||
      oldDelegate.lupa != lupa;
}
