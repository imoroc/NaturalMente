part of '../dibujos.dart';

class DibujoSemilla extends StatelessWidget {
  const DibujoSemilla({
    required this.estado,
    this.agua,
    this.luz,
    this.suelo,
    this.temperatura,
    this.etapaGerminacion = 4,
    this.compacto = false,
    super.key,
  });

  final String estado;
  final String? agua;
  final String? luz;
  final String? suelo;
  final String? temperatura;
  final int etapaGerminacion;
  final bool compacto;

  (String, IconData, Color, Color) _infoEstado() {
    final etiquetaFase = switch (etapaGerminacion) {
      1 => 'Día 1 · Semilla en la maceta',
      2 => 'Día 3 · Asoma la primera raíz (radícula)',
      3 => 'Día 5 · Sube el talluelo a la superficie',
      _ => 'Día 7 · Planta crecida con hojas',
    };
    return switch (estado) {
      'brote' => (
        switch (etapaGerminacion) {
          1 => 'Día 1 · La semilla se hincha con el agua',
          2 => 'Día 3 · Asoma la raíz blanca hacia abajo',
          3 => 'Día 5 · Sube el tallo buscando la luz',
          _ => 'Día 7 · ¡Planta fuerte en tierra de jardín!',
        },
        Icons.eco_rounded,
        const Color(0xFF15803D),
        const Color(0xFFDCFCE7),
      ),
      'broteAlgodon' => (
        'Día 7 · ¡Germinó en el algodón húmedo!',
        Icons.cloud_done_rounded,
        const Color(0xFF0369A1),
        const Color(0xFFE0F2FE),
      ),
      'ahogada' => (
        '$etiquetaFase · Demasiada agua (sin aire)',
        Icons.water_drop_rounded,
        const Color(0xFF0369A1),
        const Color(0xFFE0F2FE),
      ),
      'sinAgarre' => (
        '$etiquetaFase · Entre piedras se escapa el agua',
        Icons.grain_rounded,
        const Color(0xFF57534E),
        const Color(0xFFF5F5F4),
      ),
      'sedienta' => (
        'Día 3 · La arena deja escapar el agua de la raíz',
        Icons.hourglass_bottom_rounded,
        const Color(0xFFB45309),
        const Color(0xFFFEF3C7),
      ),
      'seca' => (
        '$etiquetaFase · Falta darle un riego suave hoy',
        Icons.opacity_rounded,
        const Color(0xFF9A3412),
        const Color(0xFFFFEDD5),
      ),
      'palida' => (
        etapaGerminacion >= 4
            ? 'Día 7 · Creció alta pero amarilla sin sol'
            : 'Día 5 · Tallo pálido por tener la cortina cerrada',
        Icons.wb_twilight_rounded,
        const Color(0xFFA16207),
        const Color(0xFFFEF9C3),
      ),
      'helada' => (
        '$etiquetaFase · A 4 °C el frío frena la planta',
        Icons.ac_unit_rounded,
        const Color(0xFF0284C7),
        const Color(0xFFE0F2FE),
      ),
      'achicharrada' => (
        '$etiquetaFase · Demasiado calor evapora el agua',
        Icons.wb_sunny_rounded,
        const Color(0xFFC2410C),
        const Color(0xFFFFEDD5),
      ),
      _ => (
        etiquetaFase,
        Icons.biotech_rounded,
        const Color(0xFF15803D),
        const Color(0xFFDCFCE7),
      ),
    };
  }

  String? _medidorAgua() {
    return switch (agua) {
      'poca' => 'Sin regar',
      'justa' => 'Riego suave',
      'mucha' => 'Demasiada agua',
      _ => null,
    };
  }

  String? _medidorTemp() {
    return switch (temperatura) {
      'fria' => '4 °C',
      'templada' => '20 °C',
      'calor' => '42 °C',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (compacto) {
      return SizedBox(
        width: 96,
        height: 96,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(const Color(0xFFF0FDF4)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFF86EFAC)),
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: CustomPaint(
              painter: _PintorTerrarioSemilla(
                estado: estado,
                agua: agua ?? 'justa',
                luz: luz ?? 'justa',
                suelo: suelo ?? 'huerto',
                temperatura: temperatura ?? 'templada',
                etapaGerminacion: etapaGerminacion,
              ),
            ),
          ),
        ),
      );
    }

    final (etiqueta, icono, colorTexto, colorFondo) = _infoEstado();
    final textoAgua = _medidorAgua();
    final textoTemp = _medidorTemp();
    final colorBorde = switch (estado) {
      'brote' || 'broteAlgodon' => const Color(0xFF22C55E),
      'ahogada' || 'helada' => const Color(0xFF38BDF8),
      'palida' || 'sedienta' => const Color(0xFFFBBF24),
      'seca' || 'achicharrada' => const Color(0xFFFB923C),
      'sinAgarre' => const Color(0xFFA8A29E),
      _ => const Color(0xFF86EFAC),
    };

    return Container(
      height: 162,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.coloresNaturales.borde(colorBorde),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(
              colorBorde.withValues(alpha: 0.28),
            ),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _PintorTerrarioSemilla(
                estado: estado,
                agua: agua,
                luz: luz,
                suelo: suelo,
                temperatura: temperatura,
                etapaGerminacion: etapaGerminacion,
              ),
            ),
            Positioned(
              top: 8,
              left: 10,
              right: 10,
              child: Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.coloresNaturales.superficie(
                          colorFondo.withValues(alpha: 0.94),
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: context.coloresNaturales.borde(
                            colorTexto.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icono,
                            size: 15,
                            color: context.coloresNaturales.contenido(
                              colorTexto,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Texto(
                              etiqueta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: context.coloresNaturales.contenido(
                                  colorTexto,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (textoAgua != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.coloresNaturales.superficie(
                          const Color(0xFFE0F2FE).withValues(alpha: 0.94),
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: context.coloresNaturales.borde(
                            const Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                      child: Texto(
                        textoAgua,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF0369A1),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (textoTemp != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.coloresNaturales.superficie(
                          const Color(0xFFF0FDFA).withValues(alpha: 0.94),
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: context.coloresNaturales.borde(
                            const Color(0xFF2DD4BF),
                          ),
                        ),
                      ),
                      child: Texto(
                        textoTemp,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PintorTerrarioSemilla extends CustomPainter {
  const _PintorTerrarioSemilla({
    required this.estado,
    this.agua,
    this.luz,
    this.suelo,
    this.temperatura,
    this.etapaGerminacion = 4,
  });

  final String estado;
  final String? agua;
  final String? luz;
  final String? suelo;
  final String? temperatura;
  final int etapaGerminacion;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sueloY = h * 0.58;

    final luzEfectiva = switch (estado) {
      'palida' => 'poca',
      'achicharrada' => luz == 'excesiva' ? 'excesiva' : (luz ?? 'justa'),
      'brote' || 'broteAlgodon' => luz ?? 'justa',
      _ => luz ?? 'justa',
    };
    final aguaEfectiva = switch (estado) {
      'ahogada' => 'mucha',
      'seca' => 'poca',
      'brote' || 'broteAlgodon' => 'justa',
      _ => agua,
    };
    final sueloEfectivo = switch (estado) {
      'sinAgarre' => 'piedras',
      'sedienta' => 'arena',
      'broteAlgodon' => 'algodon',
      _ => suelo ?? 'huerto',
    };
    final tempEfectiva = switch (estado) {
      'helada' => 'fria',
      'achicharrada' =>
        temperatura == 'calor' ? 'calor' : (temperatura ?? 'templada'),
      _ => temperatura,
    };

    // 1. Cielo / fondo del invernadero según la luz y temperatura
    final coloresCielo = switch ((luzEfectiva, tempEfectiva)) {
      ('poca', _) => [const Color(0xFF1E293B), const Color(0xFF334155)],
      (_, 'fria') => [const Color(0xFFBAE6FD), const Color(0xFFE0F2FE)],
      ('excesiva', _) ||
      (_, 'calor') => [const Color(0xFFFED7AA), const Color(0xFFFEF3C7)],
      _ => [const Color(0xFFDCFCE7), const Color(0xFFF0FDF4)],
    };

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, sueloY + 4),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: coloresCielo,
        ).createShader(Rect.fromLTWH(0, 0, w, sueloY + 4)),
    );

    // Estructura sutil de cristal de invernadero
    final pCristal = Paint()
      ..color = Colors.white.withValues(
        alpha: luzEfectiva == 'poca' ? 0.08 : 0.45,
      )
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.22, 0), Offset(w * 0.22, sueloY), pCristal);
    canvas.drawLine(Offset(w * 0.78, 0), Offset(w * 0.78, sueloY), pCristal);

    // 2. Efecto de iluminación arriba a la derecha
    final solCentro = Offset(w * 0.84, h * 0.24);
    if (luzEfectiva == 'poca') {
      canvas.drawCircle(
        solCentro,
        14,
        Paint()..color = const Color(0xFF64748B).withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        solCentro.translate(4, -3),
        12,
        Paint()..color = const Color(0xFF1E293B),
      );
    } else if (luzEfectiva == 'excesiva' || tempEfectiva == 'calor') {
      canvas.drawCircle(
        solCentro,
        28,
        Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        solCentro,
        16,
        Paint()..color = const Color(0xFFEA580C),
      );
    } else {
      final haz = Path()
        ..moveTo(solCentro.dx - 12, solCentro.dy)
        ..lineTo(solCentro.dx + 12, solCentro.dy)
        ..lineTo(w * 0.62, sueloY)
        ..lineTo(w * 0.36, sueloY)
        ..close();
      canvas.drawPath(
        haz,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        solCentro,
        20,
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        solCentro,
        12,
        Paint()..color = const Color(0xFFEAB308),
      );
    }

    // 3. Corte transversal del sustrato (algodón, tierra de jardín, arena o piedras)
    final colorSueloTop = switch (sueloEfectivo) {
      'piedras' => const Color(0xFF78716C),
      'arena' => const Color(0xFFEAB308),
      'algodon' =>
        aguaEfectiva == 'poca'
            ? const Color(0xFFF8FAFC)
            : const Color(0xFFE0F2FE),
      _ =>
        aguaEfectiva == 'poca'
            ? const Color(0xFF8C6239)
            : const Color(0xFF5C3A21),
    };
    final colorSueloFondo = switch (sueloEfectivo) {
      'piedras' => const Color(0xFF57534E),
      'arena' => const Color(0xFFCA8A04),
      'algodon' =>
        aguaEfectiva == 'poca'
            ? const Color(0xFFE2E8F0)
            : const Color(0xFFBAE6FD),
      _ =>
        aguaEfectiva == 'poca'
            ? const Color(0xFF6B4423)
            : const Color(0xFF3E2723),
    };

    canvas.drawRect(
      Rect.fromLTWH(0, sueloY, w, h - sueloY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorSueloTop, colorSueloFondo],
        ).createShader(Rect.fromLTWH(0, sueloY, w, h - sueloY)),
    );

    // Texturas del sustrato elegido
    if (sueloEfectivo == 'algodon') {
      final pCopo = Paint()..color = Colors.white.withValues(alpha: 0.92);
      final pBordeCopo = Paint()
        ..color = const Color(0xFF94A3B8).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (final (cxCopo, cyCopo, rCopo) in [
        (0.15, 0.66, 22.0),
        (0.28, 0.63, 24.0),
        (0.42, 0.65, 25.0),
        (0.58, 0.64, 25.0),
        (0.72, 0.63, 24.0),
        (0.85, 0.66, 22.0),
        (0.22, 0.80, 26.0),
        (0.40, 0.82, 28.0),
        (0.60, 0.82, 28.0),
        (0.78, 0.80, 26.0),
      ]) {
        final centro = Offset(w * cxCopo, h * cyCopo);
        canvas.drawCircle(centro, rCopo, pCopo);
        canvas.drawCircle(centro, rCopo, pBordeCopo);
      }
    } else if (sueloEfectivo == 'piedras') {
      final pPiedra = Paint()..color = const Color(0xFFA8A29E);
      final pPiedraOsc = Paint()..color = const Color(0xFF44403C);
      for (final (rx, ry, rw, rh) in [
        (0.14, 0.68, 28.0, 18.0),
        (0.28, 0.78, 34.0, 20.0),
        (0.45, 0.84, 30.0, 18.0),
        (0.64, 0.72, 32.0, 19.0),
        (0.80, 0.80, 28.0, 17.0),
        (0.36, 0.66, 22.0, 15.0),
        (0.60, 0.85, 26.0, 16.0),
      ]) {
        final rect = Rect.fromCenter(
          center: Offset(w * rx, h * ry),
          width: rw,
          height: rh,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          pPiedraOsc,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(1.5), const Radius.circular(7)),
          pPiedra,
        );
      }
    } else if (sueloEfectivo == 'arena') {
      final pGrano = Paint()
        ..color = const Color(0xFFFEF08A).withValues(alpha: 0.65);
      for (var i = 0; i < 24; i++) {
        final gx = w * (0.08 + (i * 0.038) % 0.84);
        final gy = sueloY + 8 + ((i * 17) % (h - sueloY - 14));
        canvas.drawCircle(Offset(gx, gy), 1.8, pGrano);
      }
      if (aguaEfectiva == 'justa' || estado == 'sedienta') {
        final pFuga = Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: 0.75);
        for (final dx in [0.42, 0.50, 0.58]) {
          canvas.drawCircle(Offset(w * dx, h * 0.90), 3.0, pFuga);
        }
      }
    } else {
      final pHumus = Paint()
        ..color = const Color(0xFF27170E).withValues(alpha: 0.45);
      for (final (hx, hy, r) in [
        (0.18, 0.70, 3.0),
        (0.32, 0.82, 2.5),
        (0.68, 0.74, 3.2),
        (0.76, 0.86, 2.4),
        (0.24, 0.88, 2.8),
        (0.84, 0.68, 2.6),
      ]) {
        canvas.drawCircle(Offset(w * hx, h * hy), r, pHumus);
      }
    }

    // Grietas si falta agua en tierra
    if (sueloEfectivo != 'algodon' &&
        (aguaEfectiva == 'poca' ||
            estado == 'seca' ||
            estado == 'achicharrada')) {
      final pGrieta = Paint()
        ..color = const Color(0xFF27170E).withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final grieta1 = Path()
        ..moveTo(w * 0.25, sueloY)
        ..lineTo(w * 0.22, sueloY + 14)
        ..lineTo(w * 0.27, sueloY + 26);
      final grieta2 = Path()
        ..moveTo(w * 0.74, sueloY)
        ..lineTo(w * 0.77, sueloY + 15)
        ..lineTo(w * 0.72, sueloY + 28);
      canvas.drawPath(grieta1, pGrieta);
      canvas.drawPath(grieta2, pGrieta);
    }

    // 4. Efecto de agua (chorritos o encharcamiento)
    if (aguaEfectiva == 'mucha' || estado == 'ahogada') {
      canvas.drawRect(
        Rect.fromLTWH(0, sueloY - 12, w, h - sueloY + 12),
        Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.42),
      );
      final pBurbuja = Paint()
        ..color = const Color(0xFFE0F2FE).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset(w * 0.44, sueloY + 10), 3.5, pBurbuja);
      canvas.drawCircle(Offset(w * 0.56, sueloY + 4), 2.5, pBurbuja);
    } else if (aguaEfectiva == 'justa') {
      final pGota = Paint()..color = const Color(0xFF0EA5E9);
      for (final (gx, gy) in [
        (0.45, sueloY - 16),
        (0.50, sueloY - 10),
        (0.55, sueloY - 18),
      ]) {
        canvas.drawCircle(Offset(w * gx, gy), 2.6, pGota);
      }
    }

    // Escarcha si la temperatura es helada
    if (tempEfectiva == 'fria' || estado == 'helada') {
      canvas.drawRect(
        Rect.fromLTWH(0, sueloY - 3, w, 6),
        Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.85),
      );
    }

    // 5. La semilla o la planta en la etapa alcanzada (1, 2, 3 o 4)
    final cx = w * 0.5;
    final semillaY = sueloY + (h - sueloY) * 0.36;

    if (etapaGerminacion >= 4 &&
        (estado == 'palida' || luzEfectiva == 'poca')) {
      _pintarPlantulaPalida(canvas, cx, sueloY, semillaY);
    } else if (etapaGerminacion >= 2) {
      _pintarPlantulaPorEtapa(canvas, cx, sueloY, semillaY, h);
    } else if (estado == 'brote' || estado == 'broteAlgodon') {
      _pintarPlantulaPorEtapa(canvas, cx, sueloY, semillaY, h);
    } else {
      _pintarSemilla(canvas, cx, semillaY, estado);
    }
  }

  void _pintarSemilla(
    Canvas canvas,
    double cx,
    double cy,
    String estadoActual,
  ) {
    final pSombra = Paint()..color = Colors.black.withValues(alpha: 0.22);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 9), width: 28, height: 10),
      pSombra,
    );

    final colorSemilla = switch (estadoActual) {
      'ahogada' => const Color(0xFF64748B),
      'helada' => const Color(0xFF93C5FD),
      'achicharrada' => const Color(0xFF7C2D12),
      _ => const Color(0xFFD97706),
    };
    final rectSemilla = Rect.fromCenter(
      center: Offset(cx, cy),
      width: 26,
      height: 17,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rectSemilla, const Radius.circular(10)),
      Paint()..color = colorSemilla,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rectSemilla, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy - 2), width: 8, height: 3.5),
      Paint()..color = const Color(0xFFFEF3C7),
    );
  }

  void _pintarPlantulaPalida(
    Canvas canvas,
    double cx,
    double sueloY,
    double semillaY,
  ) {
    final pRaiz = Paint()
      ..color = const Color(0xFFD6D3D1)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, semillaY), Offset(cx - 8, semillaY + 16), pRaiz);
    canvas.drawLine(Offset(cx, semillaY), Offset(cx + 6, semillaY + 14), pRaiz);

    final pTallo = Paint()
      ..color = const Color(0xFFFDE047)
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final tallo = Path()
      ..moveTo(cx, semillaY)
      ..quadraticBezierTo(cx - 16, sueloY - 22, cx + 18, sueloY - 44);
    canvas.drawPath(tallo, pTallo);

    final pHoja = Paint()..color = const Color(0xFFFEF08A);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + 22, sueloY - 44),
        width: 16,
        height: 9,
      ),
      pHoja,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + 8, sueloY - 46),
        width: 14,
        height: 8,
      ),
      pHoja,
    );
  }

  void _pintarPlantulaPorEtapa(
    Canvas canvas,
    double cx,
    double sueloY,
    double semillaY,
    double h,
  ) {
    if (etapaGerminacion == 1) {
      final rectHinchada = Rect.fromCenter(
        center: Offset(cx, semillaY),
        width: 32,
        height: 21,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rectHinchada, const Radius.circular(12)),
        Paint()..color = const Color(0xFFEAB308),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rectHinchada, const Radius.circular(12)),
        Paint()
          ..color = const Color(0xFF854D0E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      final pGrietaSemilla = Paint()
        ..color = const Color(0xFFFEF9C3)
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx + 5, semillaY - 2),
        Offset(cx + 13, semillaY + 4),
        pGrietaSemilla,
      );
      return;
    }

    if (etapaGerminacion == 2) {
      _pintarSemilla(canvas, cx, semillaY, estado);
      final colorRaiz = (estado == 'seca' || estado == 'sedienta')
          ? const Color(0xFFFDE68A)
          : const Color(0xFFF5F5F4);
      final pRadicula = Paint()
        ..color = colorRaiz
        ..strokeWidth = 4.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final radicula = Path()
        ..moveTo(cx + 8, semillaY + 4)
        ..quadraticBezierTo(cx + 12, semillaY + 14, cx + 2, h - 8);
      canvas.drawPath(radicula, pRadicula);
      return;
    }

    final pRaiz = Paint()
      ..color = const Color(0xFF78350F).withValues(alpha: 0.75)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final pRaizSec = Paint()
      ..color = const Color(0xFF92400E).withValues(alpha: 0.65)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final raizPrincipal = Path()
      ..moveTo(cx, sueloY + 4)
      ..quadraticBezierTo(cx + 3, semillaY + 8, cx - 2, h - 8);
    canvas.drawPath(raizPrincipal, pRaiz);

    for (final (ox, oy, dx, dy) in [
      (cx, sueloY + 14, cx - 22, sueloY + 26),
      (cx + 1, sueloY + 20, cx + 24, sueloY + 32),
      (cx - 1, sueloY + 30, cx - 18, h - 10),
      (cx + 1, sueloY + 34, cx + 19, h - 12),
    ]) {
      canvas.drawLine(Offset(ox, oy), Offset(dx, dy), pRaizSec);
    }

    if (etapaGerminacion == 3) {
      final esPalida = estado == 'palida' || luz == 'poca';
      final pTalluelo = Paint()
        ..color = esPalida ? const Color(0xFFFACC15) : const Color(0xFF4ADE80)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final arco = Path()
        ..moveTo(cx, sueloY + 6)
        ..quadraticBezierTo(cx - 10, sueloY - 26, cx + 8, sueloY - 18);
      canvas.drawPath(arco, pTalluelo);

      final pCotiledon = Paint()
        ..color = esPalida ? const Color(0xFFFDE047) : const Color(0xFF84CC16);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + 11, sueloY - 18),
          width: 16,
          height: 11,
        ),
        pCotiledon,
      );
      return;
    }

    final topeTalloY = sueloY - 50;
    final pTallo = Paint()
      ..color = const Color(0xFF16A34A)
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final tallo = Path()
      ..moveTo(cx, sueloY + 6)
      ..quadraticBezierTo(cx - 3, sueloY - 22, cx, topeTalloY);
    canvas.drawPath(tallo, pTallo);

    // Cotiledones abiertos junto a la base del tallo
    final pCotiledon = Paint()..color = const Color(0xFF65A30D);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - 9, sueloY - 12),
        width: 12,
        height: 7,
      ),
      pCotiledon,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + 9, sueloY - 12),
        width: 12,
        height: 7,
      ),
      pCotiledon,
    );

    // Dos hojas verdes grandes fabricando alimento con la luz
    _pintarHoja(
      canvas,
      origen: Offset(cx - 2, topeTalloY + 8),
      punta: Offset(cx - 34, topeTalloY - 8),
      controlSup: Offset(cx - 18, topeTalloY - 18),
      controlInf: Offset(cx - 20, topeTalloY + 14),
    );
    _pintarHoja(
      canvas,
      origen: Offset(cx + 2, topeTalloY + 6),
      punta: Offset(cx + 34, topeTalloY - 10),
      controlSup: Offset(cx + 18, topeTalloY - 20),
      controlInf: Offset(cx + 20, topeTalloY + 12),
    );
  }

  void _pintarHoja(
    Canvas canvas, {
    required Offset origen,
    required Offset punta,
    required Offset controlSup,
    required Offset controlInf,
  }) {
    final hoja = Path()
      ..moveTo(origen.dx, origen.dy)
      ..quadraticBezierTo(controlSup.dx, controlSup.dy, punta.dx, punta.dy)
      ..quadraticBezierTo(controlInf.dx, controlInf.dy, origen.dx, origen.dy)
      ..close();
    canvas.drawPath(hoja, Paint()..color = const Color(0xFF22C55E));
    canvas.drawPath(
      hoja,
      Paint()
        ..color = const Color(0xFF15803D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawLine(
      origen,
      Offset((origen.dx + punta.dx) * 0.5, (origen.dy + punta.dy) * 0.5),
      Paint()
        ..color = const Color(0xFFBBF7D0)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorTerrarioSemilla oldDelegate) {
    return oldDelegate.estado != estado ||
        oldDelegate.agua != agua ||
        oldDelegate.luz != luz ||
        oldDelegate.suelo != suelo ||
        oldDelegate.temperatura != temperatura ||
        oldDelegate.etapaGerminacion != etapaGerminacion;
  }
}
