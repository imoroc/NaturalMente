part of '../laboratorio_zona.dart';

// ============================================================================
// 2. INVERNADERO BOTÁNICO: REACTOR DE FOTOSÍNTESIS Y MICROSCOPIO DE ESTOMAS
// ============================================================================

class _SimuladorFotosintesis extends StatefulWidget {
  const _SimuladorFotosintesis();

  @override
  State<_SimuladorFotosintesis> createState() => _SimuladorFotosintesisState();
}

class _SimuladorFotosintesisState extends State<_SimuladorFotosintesis>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reactorCtrl;
  String _nivelLuz = 'intensa'; // 'apagada', 'media', 'intensa'
  String _nivelAgua = 'optimo'; // 'seco', 'optimo', 'exceso'
  bool _verSavia = true;

  @override
  void initState() {
    super.initState();
    _reactorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _reactorCtrl.dispose();
    super.dispose();
  }

  int get _rendimientoFotosintesis {
    if (_nivelLuz == 'apagada' || _nivelAgua == 'seco') return 0;
    if (_nivelAgua == 'exceso') return 35;
    if (_nivelLuz == 'media') return 65;
    return 100;
  }

  String get _diagnosticoBotanico {
    if (_nivelLuz == 'apagada') {
      return 'Sin luz, la hoja no dispone de la energía luminosa que necesita para realizar la fotosíntesis y fabricar azúcares.';
    }
    if (_nivelAgua == 'seco') {
      return 'La tierra está seca: las raíces no absorben suficiente agua y sales minerales. La planta puede cerrar los estomas para reducir la pérdida de agua, y la fotosíntesis disminuye.';
    }
    if (_nivelAgua == 'exceso') {
      return 'Demasiada agua encharca la tierra y desplaza el aire de sus huecos; las raíces reciben menos oxígeno y la fotosíntesis puede disminuir.';
    }
    if (_nivelLuz == 'media') {
      return 'Con luz moderada, la fotosíntesis ocurre a un ritmo menor. El agua y las sales minerales ascienden por el xilema y las hojas liberan oxígeno.';
    }
    return '¡Fotosíntesis en marcha! Las raíces absorben agua y sales minerales; el dióxido de carbono entra por los estomas y, con la energía de la luz, las hojas fabrican azúcares y liberan oxígeno.';
  }

  @override
  Widget build(BuildContext context) {
    final rendimiento = _rendimientoFotosintesis;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF86EFAC)),
                width: 2.2,
              ),
            ),
            child: Row(
              children: [
                DibujoMascota(
                  gesto: rendimiento == 100 ? 'feliz' : 'pista',
                  tamano: 54,
                  traje: 'botanico',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr(
                                'Laboratorio Vascular y Microscopio de Hoja',
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: context.coloresNaturales.contenido(
                                  Color(0xFF14532D),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                rendimiento >= 65
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFFEF3C7),
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              context.tr('O₂: $rendimiento %'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: context.coloresNaturales.contenido(
                                  rendimiento >= 65
                                      ? const Color(0xFF166534)
                                      : const Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(_diagnosticoBotanico),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF334155),
                          ),
                          height: 1.22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            key: const Key('visor-fotosintesis'),
            height: 325,
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF22C55E)),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.coloresNaturales.sombra(Color(0x2215803D)),
                  offset: Offset(0, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: AnimatedBuilder(
                animation: _reactorCtrl,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _PintorReactorFotosintesis(
                      colores: context.coloresNaturales,
                      nivelLuz: _nivelLuz,
                      nivelAgua: _nivelAgua,
                      verSavia: _verSavia,
                      rendimiento: rendimiento,
                      fase: _reactorCtrl.value,
                    ),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _EtiquetaLeyendaBotanica(
                color: const Color(0xFF0284C7),
                texto: context.tr('↑ Savia bruta (Xilema: Agua + Sales)'),
              ),
              _EtiquetaLeyendaBotanica(
                color: const Color(0xFFF59E0B),
                texto: context.tr('↓ Savia elaborada (Floema: Alimento)'),
              ),
              _EtiquetaLeyendaBotanica(
                color: const Color(0xFF64748B),
                texto: context.tr('→ Entrada de CO₂ (Estomas)'),
              ),
              _EtiquetaLeyendaBotanica(
                color: const Color(0xFF06B6D4),
                texto: context.tr('↑ Burbujas de Oxígeno (O₂)'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFBBF7D0)),
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('1. Energía Luminosa (Sol)'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF14532D),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final (id, label, icon) in [
                      ('apagada', 'Sin luz', Icons.nightlight_round),
                      ('media', 'Sol suave', Icons.wb_cloudy_rounded),
                      ('intensa', 'Sol radiante', Icons.wb_sunny_rounded),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _BotonControlLaboratorio(
                            key: Key('luz-invernadero-$id'),
                            icono: icon,
                            etiqueta: context.tr(label),
                            activo: _nivelLuz == id,
                            colorActivo: const Color(0xFFEAB308),
                            alPulsar: () => setState(() => _nivelLuz = id),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    '2. Absorción en la Raíz (Agua y Sales Minerales)',
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF14532D),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final (id, label, icon) in [
                      ('seco', 'Suelo seco', Icons.grain_rounded),
                      ('optimo', 'Humedad ideal', Icons.water_drop_rounded),
                      ('exceso', 'Encharcado', Icons.tsunami_rounded),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _BotonControlLaboratorio(
                            key: Key('riego-invernadero-$id'),
                            icono: icon,
                            etiqueta: context.tr(label),
                            activo: _nivelAgua == id,
                            colorActivo: const Color(0xFF0284C7),
                            alPulsar: () => setState(() => _nivelAgua = id),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    key: const Key('switch-lupa-savia'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                    title: Text(
                      context.tr(
                        'Activar Rayos X de vasos conductores (Savia bruta y elaborada)',
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    value: _verSavia,
                    onChanged: (v) => setState(() => _verSavia = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaLeyendaBotanica extends StatelessWidget {
  const _EtiquetaLeyendaBotanica({required this.color, required this.texto});

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.coloresNaturales.borde(color.withValues(alpha: 0.6)),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(color),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: context.coloresNaturales.contenido(Color(0xFF1E293B)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PintorReactorFotosintesis extends CustomPainter {
  final ColoresNaturales colores;
  const _PintorReactorFotosintesis({
    required this.colores,
    required this.nivelLuz,
    required this.nivelAgua,
    required this.verSavia,
    required this.rendimiento,
    required this.fase,
  });

  final String nivelLuz;
  final String nivelAgua;
  final bool verSavia;
  final int rendimiento;
  final double fase;

  void _dibujarEtiquetaQuimica(
    Canvas canvas,
    String texto,
    Offset centro,
    Color fondo,
    Color colorTexto,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w900,
          color: colores.contenido(colorTexto),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: centro,
        width: tp.width + 8,
        height: tp.height + 3,
      ),
      const Radius.circular(999),
    );
    canvas.drawRRect(r, Paint()..color = colores.superficie(fondo));
    tp.paint(
      canvas,
      Offset(centro.dx - tp.width / 2, centro.dy - tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sueloY = h * 0.70;
    final plantaX = w * 0.28;

    // 1. Cielo dinámico según nivel de luz
    final gradCielo = switch (nivelLuz) {
      'apagada' => const [Color(0xFF0F172A), Color(0xFF1E293B)],
      'media' => const [Color(0xFFBAE6FD), Color(0xFFE0F2FE)],
      _ => const [Color(0xFF7DD3FC), Color(0xFFFEF9C3)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, sueloY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradCielo,
        ).createShader(Rect.fromLTWH(0, 0, w, sueloY)),
    );

    // 2. Sol, nubes o luna + haces de fotones hacia las hojas
    final solPos = Offset(w * 0.10, h * 0.14);
    if (nivelLuz == 'apagada') {
      // Luna y estrellas cuando no hay luz solar
      canvas.drawCircle(solPos, 16, Paint()..color = const Color(0xFFFEF08A));
      canvas.drawCircle(
        solPos.translate(6, -4),
        14,
        Paint()..color = const Color(0xFF0F172A),
      );
      for (final (sx, sy) in [(0.22, 0.09), (0.38, 0.08), (0.52, 0.12)]) {
        canvas.drawCircle(
          Offset(w * sx, h * sy),
          2.0,
          Paint()..color = Colors.white70,
        );
      }
    } else {
      final esIntensa = nivelLuz == 'intensa';
      final radioSol = esIntensa ? 24.0 : 18.0;
      // Haz diagonal de energía solar sobre la planta
      final hazLuz = Path()
        ..moveTo(solPos.dx, solPos.dy)
        ..lineTo(plantaX - 80, h * 0.56)
        ..lineTo(plantaX + 85, h * 0.36)
        ..close();
      canvas.drawPath(
        hazLuz,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFDE047)
                  .withValues(alpha: esIntensa ? 0.32 : 0.15),
              const Color(0xFFFDE047).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, w * 0.55, sueloY)),
      );
      canvas.drawCircle(
        solPos,
        radioSol * 1.45,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        solPos,
        radioSol,
        Paint()..color = const Color(0xFFFACC15),
      );
      if (!esIntensa) {
        // Nube tamizando el sol en modo luz media
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: solPos.translate(14, 10),
              width: 44,
              height: 18,
            ),
            const Radius.circular(10),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.90),
        );
      }
      // Fotones animados viajando del sol a los cloroplastos de las hojas
      for (var i = 0; i < (esIntensa ? 5 : 3); i++) {
        final t = (fase + i * 0.20) % 1.0;
        final fx = solPos.dx + (plantaX - 28 - solPos.dx) * t;
        final fy = solPos.dy + (h * 0.42 - solPos.dy) * t;
        canvas.drawCircle(
          Offset(fx, fy),
          4.0,
          Paint()..color = const Color(0xFFF59E0B),
        );
      }
    }

    // 3. Corte estratificado del suelo (mantillo, humus y subsuelo mineral)
    final coloresSuelo = switch (nivelAgua) {
      'seco' => const [Color(0xFFB45309), Color(0xFF92400E)],
      'exceso' => const [Color(0xFF1E3A8A), Color(0xFF172554)],
      _ => const [Color(0xFF5C3A21), Color(0xFF3E2723)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, sueloY, w, h - sueloY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: coloresSuelo,
        ).createShader(Rect.fromLTWH(0, sueloY, w, h - sueloY)),
    );
    // Franja de césped superficial
    canvas.drawRect(
      Rect.fromLTWH(0, sueloY - 4, w, 8),
      Paint()
        ..color = nivelAgua == 'seco'
            ? const Color(0xFFA16207)
            : const Color(0xFF16A34A),
    );

    if (nivelAgua == 'seco') {
      // Grietas de sequía en el terreno
      final pGrieta = Paint()
        ..color = const Color(0xFF451A03)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      for (final gx in [0.08, 0.44, 0.78]) {
        final g = Path()
          ..moveTo(w * gx, sueloY + 4)
          ..lineTo(w * gx - 8, sueloY + 26)
          ..lineTo(w * gx + 5, sueloY + 48);
        canvas.drawPath(g, pGrieta);
      }
    } else if (nivelAgua == 'exceso') {
      // Nivel freático encharcado cubriendo las raíces
      canvas.drawRect(
        Rect.fromLTWH(0, sueloY + 2, w, h - sueloY),
        Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.45),
      );
    }

    // 4. Sistema radicular ramificado con pelos absorbentes
    final pRaiz = Paint()
      ..color = const Color(0xFFFDE68A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    final pPeloAbsorbente = Paint()
      ..color = const Color(0xFFFEF08A).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (final (dx, dy) in [
      (-62.0, 56.0),
      (-32.0, 76.0),
      (0.0, 82.0),
      (34.0, 74.0),
      (64.0, 54.0),
    ]) {
      final finX = plantaX + dx;
      final finY = sueloY + dy;
      final ctrlX = plantaX + dx * 0.48;
      final ctrlY = sueloY + dy * 0.55;
      final path = Path()
        ..moveTo(plantaX, sueloY)
        ..quadraticBezierTo(ctrlX, ctrlY, finX, finY);
      canvas.drawPath(path, pRaiz);
      // Pelos absorbentes finos a los lados de cada raíz
      canvas.drawLine(
        Offset(ctrlX, ctrlY),
        Offset(ctrlX + (dx < 0 ? -10 : 10), ctrlY + 8),
        pPeloAbsorbente,
      );
      canvas.drawLine(
        Offset(finX * 0.85 + plantaX * 0.15, finY * 0.85 + sueloY * 0.15),
        Offset(finX + (dx < 0 ? -8 : 8), finY - 4),
        pPeloAbsorbente,
      );
    }

    // Gotas de agua (H2O) y sales minerales entrando hacia la raíz
    if (nivelAgua != 'seco') {
      for (var i = 0; i < 6; i++) {
        final t = (fase + i * 0.16) % 1.0;
        final ang = (i / 5.0) * math.pi;
        final dist = (1.0 - t) * 68.0;
        final gx = plantaX + math.cos(ang) * dist;
        final gy = sueloY + 12 + math.sin(ang) * dist * 0.85;
        canvas.drawCircle(
          Offset(gx, gy),
          3.8,
          Paint()..color = const Color(0xFF38BDF8),
        );
      }
      _dibujarEtiquetaQuimica(
        canvas,
        'H₂O + Sales',
        Offset(plantaX, h * 0.93),
        const Color(0xFF0284C7),
        Colors.white,
      );
    }

    // 5. Hojas botánicas con pecíolo, nervio central y nervios secundarios
    final decaimiento = nivelAgua == 'seco' ? 18.0 : 0.0;
    final colorHoja = rendimiento == 0
        ? const Color(0xFF84CC16)
        : const Color(0xFF16A34A);

    void pintarHojaBotanica({
      required double yUnion,
      required double dir, // -1 izquierda, 1 derecha
      required double escala,
    }) {
      final xUnion = plantaX + dir * 9;
      final xPunta = plantaX + dir * (98 * escala);
      final yPunta = yUnion - (16 * escala) + decaimiento;
      final hojaPath = Path()
        ..moveTo(xUnion, yUnion)
        ..cubicTo(
          xUnion + dir * (38 * escala),
          yUnion - (42 * escala) + decaimiento * 0.4,
          xPunta - dir * (16 * escala),
          yPunta - (24 * escala),
          xPunta,
          yPunta,
        )
        ..cubicTo(
          xPunta - dir * (18 * escala),
          yPunta + (28 * escala),
          xUnion + dir * (34 * escala),
          yUnion + (26 * escala) + decaimiento * 0.5,
          xUnion,
          yUnion + 5,
        )
        ..close();

      canvas.drawPath(hojaPath, Paint()..color = colorHoja);
      canvas.drawPath(
        hojaPath,
        Paint()
          ..color = const Color(0xFF14532D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      // Nervio central y nervaduras secundarias
      final pNervio = Paint()
        ..color = const Color(0xFFBBF7D0).withValues(alpha: 0.85)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(xUnion, yUnion + 2),
        Offset(xPunta - dir * 8, yPunta),
        pNervio,
      );
      for (final f in [0.35, 0.62]) {
        final nx = xUnion + (xPunta - xUnion) * f;
        final ny = yUnion + (yPunta - yUnion) * f;
        canvas.drawLine(
          Offset(nx, ny),
          Offset(nx + dir * 12 * escala, ny - 10 * escala),
          pNervio,
        );
        canvas.drawLine(
          Offset(nx, ny),
          Offset(nx + dir * 10 * escala, ny + 9 * escala),
          pNervio,
        );
      }
    }

    // 2 pares de hojas (inferiores grandes y superiores medianas, dejando espacio amplio a la gran flor apical)
    pintarHojaBotanica(yUnion: h * 0.55, dir: -1, escala: 1.0);
    pintarHojaBotanica(yUnion: h * 0.52, dir: 1, escala: 1.0);
    pintarHojaBotanica(yUnion: h * 0.39, dir: -1, escala: 0.78);
    pintarHojaBotanica(yUnion: h * 0.37, dir: 1, escala: 0.78);

    // 6. Tallo botánico estilizado con corte anatómico de Xilema y Floema
    final talloPath = Path()
      ..moveTo(plantaX - 9.5, sueloY)
      ..quadraticBezierTo(plantaX - 7.5, h * 0.48, plantaX - 6.0, h * 0.20)
      ..lineTo(plantaX + 6.0, h * 0.20)
      ..quadraticBezierTo(plantaX + 7.5, h * 0.48, plantaX + 9.5, sueloY)
      ..close();
    canvas.drawPath(
      talloPath,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF15803D), Color(0xFF22C55E), Color(0xFF166534)],
            ).createShader(
              Rect.fromLTWH(plantaX - 10, h * 0.20, 20, sueloY - h * 0.20),
            ),
    );
    canvas.drawPath(
      talloPath,
      Paint()
        ..color = const Color(0xFF14532D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    if (verSavia) {
      // Conductos paralelos visibles en Rayos X: Xilema (izq, azul) y Floema (der, ámbar)
      canvas.drawLine(
        Offset(plantaX - 3.2, sueloY - 4),
        Offset(plantaX - 2.6, h * 0.22),
        Paint()
          ..color = const Color(0xFF0284C7).withValues(alpha: 0.55)
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(plantaX + 3.2, sueloY - 4),
        Offset(plantaX + 2.6, h * 0.22),
        Paint()
          ..color = const Color(0xFFF59E0B).withValues(alpha: 0.55)
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round,
      );

      if (nivelAgua != 'seco') {
        for (var i = 0; i < 6; i++) {
          final tSubida = (fase + i * 0.16) % 1.0;
          final ySubida = sueloY - tSubida * (sueloY - h * 0.22);
          canvas.drawCircle(
            Offset(plantaX - 3.0, ySubida),
            3.2,
            Paint()..color = const Color(0xFF38BDF8),
          );

          if (rendimiento > 0) {
            final tBajada = (fase + i * 0.16) % 1.0;
            final yBajada = h * 0.22 + tBajada * (sueloY - h * 0.22);
            canvas.drawCircle(
              Offset(plantaX + 3.0, yBajada),
              3.2,
              Paint()..color = const Color(0xFFFBBF24),
            );
          }
        }
      }
    }

    // 7. Gran flor botánica apical proporcionada (~76 px de diámetro) con cáliz verde, doble corola y disco floral
    final florCentro = Offset(plantaX, h * 0.165);
    final aperturaFlor = rendimiento > 0 ? 1.0 : 0.80;
    final balanceo = math.sin(fase * math.pi * 2) * 0.04;

    // Sépalos verdes amplios del cáliz abrazando la base de la flor
    for (final dir in [-1.0, 1.0]) {
      final sepalo = Path()
        ..moveTo(florCentro.dx, florCentro.dy + 12)
        ..quadraticBezierTo(
          florCentro.dx + dir * 24,
          florCentro.dy + 26,
          florCentro.dx + dir * 36,
          florCentro.dy + 8,
        )
        ..quadraticBezierTo(
          florCentro.dx + dir * 18,
          florCentro.dy + 2,
          florCentro.dx,
          florCentro.dy + 12,
        );
      canvas.drawPath(sepalo, Paint()..color = const Color(0xFF15803D));
      canvas.drawPath(
        sepalo,
        Paint()
          ..color = const Color(0xFF14532D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Corola exterior (8 grandes pétalos en rosa carmín) e interior (8 pétalos en rosa coral luminoso)
    for (var capa = 0; capa < 2; capa++) {
      const numPetalos = 8;
      final desfase = capa == 0 ? 0.0 : math.pi / numPetalos;
      final largoPetalo = (capa == 0 ? 31.0 : 26.0) * aperturaFlor;
      final anchoPetalo = (capa == 0 ? 17.5 : 14.5) * aperturaFlor;
      final colorPetalo = capa == 0
          ? const Color(0xFFE11D48)
          : const Color(0xFFFB7185);

      for (var i = 0; i < numPetalos; i++) {
        final ang = i * (math.pi * 2 / numPetalos) + desfase + balanceo;
        canvas.save();
        canvas.translate(florCentro.dx, florCentro.dy);
        canvas.rotate(ang);
        final rectPetalo = Rect.fromCenter(
          center: Offset(largoPetalo * 0.72, 0),
          width: largoPetalo,
          height: anchoPetalo,
        );
        canvas.drawOval(rectPetalo, Paint()..color = colorPetalo);
        canvas.drawOval(
          rectPetalo,
          Paint()
            ..color = const Color(0xFF881337)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        // Nervadura central luminosa del pétalo
        canvas.drawLine(
          Offset(largoPetalo * 0.35, 0),
          Offset(largoPetalo * 0.98, 0),
          Paint()
            ..color = const Color(0xFFFFE4E6).withValues(alpha: 0.70)
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
      }
    }

    // Corona de 12 estambres de polen y gran botón floral dorado central
    for (var i = 0; i < 12; i++) {
      final ang = i * (math.pi / 6) + balanceo;
      final pEstambre =
          florCentro + Offset(math.cos(ang) * 17.5, math.sin(ang) * 17.5);
      canvas.drawLine(
        florCentro + Offset(math.cos(ang) * 12.0, math.sin(ang) * 12.0),
        pEstambre,
        Paint()
          ..color = const Color(0xFFB45309)
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(
        pEstambre,
        2.6,
        Paint()..color = const Color(0xFFFEF08A),
      );
    }
    canvas.drawCircle(
      florCentro,
      14.5,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      florCentro,
      10.0,
      Paint()..color = const Color(0xFFFEF08A),
    );
    for (final off in [
      const Offset(-4, -3),
      const Offset(4, -3),
      const Offset(0, 4),
      const Offset(-4, 3),
      const Offset(4, 3),
      Offset.zero,
    ]) {
      canvas.drawCircle(
        florCentro + off,
        1.4,
        Paint()..color = const Color(0xFFD97706),
      );
    }
    canvas.drawCircle(
      florCentro,
      14.5,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 8. LUPA MICROSCÓPICA CELULAR A LA DERECHA (Tejido epidérmico, Cloroplastos, Estoma, CO2 y O2)
    final lupaCentro = Offset(w * 0.73, h * 0.37);
    final lupaRadio = math.min(w * 0.21, h * 0.31);

    // Cono óptico desde la hoja derecha hacia el microscopio
    final conoLupa = Path()
      ..moveTo(plantaX + 56, h * 0.44)
      ..lineTo(
        lupaCentro.dx - lupaRadio * 0.65,
        lupaCentro.dy - lupaRadio * 0.75,
      )
      ..lineTo(
        lupaCentro.dx - lupaRadio * 0.65,
        lupaCentro.dy + lupaRadio * 0.75,
      )
      ..close();
    canvas.drawPath(
      conoLupa,
      Paint()..color = const Color(0xFF22C55E).withValues(alpha: 0.20),
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: lupaCentro, radius: lupaRadio)),
    );

    // Fondo celular vegetal
    canvas.drawCircle(
      lupaCentro,
      lupaRadio,
      Paint()..color = const Color(0xFFDCFCE7),
    );

    // Paredes celulares hexagonales del tejido de la hoja
    final pParedCelular = Paint()
      ..color = const Color(0xFF86EFAC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (var dy = -lupaRadio; dy <= lupaRadio; dy += 28) {
      for (var dx = -lupaRadio; dx <= lupaRadio; dx += 32) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: lupaCentro.translate(dx, dy),
              width: 28,
              height: 24,
            ),
            const Radius.circular(6),
          ),
          pParedCelular,
        );
      }
    }

    // Cloroplastos con discos de tilacoides (grana) ricos en clorofila
    for (final (dx, dy) in [
      (-0.48, -0.36),
      (0.46, -0.34),
      (-0.50, 0.34),
      (0.44, 0.36),
      (0.0, -0.56),
      (0.0, 0.56),
    ]) {
      final cPos = Offset(
        lupaCentro.dx + lupaRadio * dx,
        lupaCentro.dy + lupaRadio * dy,
      );
      canvas.drawOval(
        Rect.fromCenter(center: cPos, width: 26, height: 15),
        Paint()..color = const Color(0xFF16A34A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: cPos, width: 26, height: 15),
        Paint()
          ..color = const Color(0xFF14532D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      // Discos de clorofila dentro del cloroplasto
      for (final gx in [-5.0, 0.0, 5.0]) {
        canvas.drawCircle(
          cPos.translate(gx, 0),
          2.6,
          Paint()..color = const Color(0xFF86EFAC),
        );
      }
    }

    // Estoma central (células oclusivas arriñonadas + ostiolo)
    final estomaAbierto = rendimiento > 0;
    final apertura = estomaAbierto ? 11.0 : 2.2;
    final pCelulaOclusiva = Paint()..color = const Color(0xFF15803D);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(lupaCentro.dx - apertura, lupaCentro.dy),
        width: 18,
        height: 42,
      ),
      pCelulaOclusiva,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(lupaCentro.dx + apertura, lupaCentro.dy),
        width: 18,
        height: 42,
      ),
      pCelulaOclusiva,
    );
    canvas.drawOval(
      Rect.fromCenter(center: lupaCentro, width: apertura * 1.35, height: 26),
      Paint()..color = const Color(0xFF052E16),
    );

    canvas.restore();

    // Moléculas etiquetadas de CO2 (entrando) y O2 (saliendo) cuando el estoma está abierto
    if (estomaAbierto) {
      for (var i = 0; i < 3; i++) {
        final t = (fase + i * 0.33) % 1.0;
        final co2Pos = Offset(
          lupaCentro.dx - lupaRadio * 0.90 * (1 - t),
          lupaCentro.dy + 10 * math.sin(t * math.pi),
        );
        _dibujarEtiquetaQuimica(
          canvas,
          'CO₂',
          co2Pos,
          const Color(0xFF475569),
          Colors.white,
        );

        final o2Pos = Offset(
          lupaCentro.dx + 16 * math.cos(t * 2 * math.pi + i),
          lupaCentro.dy - lupaRadio * 0.95 * t,
        );
        _dibujarEtiquetaQuimica(
          canvas,
          'O₂',
          o2Pos,
          const Color(0xFF0891B2),
          Colors.white,
        );
      }
    }

    // Marco metálico del microscopio + etiqueta de estado del estoma
    canvas.drawCircle(
      lupaCentro,
      lupaRadio,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );
    _dibujarEtiquetaQuimica(
      canvas,
      estomaAbierto ? 'ESTOMA ABIERTO' : 'ESTOMA CERRADO',
      Offset(lupaCentro.dx, lupaCentro.dy + lupaRadio + 12),
      estomaAbierto ? const Color(0xFF15803D) : const Color(0xFFB45309),
      Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorReactorFotosintesis oldDelegate) =>
      oldDelegate.colores != colores ||
      oldDelegate.nivelLuz != nivelLuz ||
      oldDelegate.nivelAgua != nivelAgua ||
      oldDelegate.verSavia != verSavia ||
      oldDelegate.fase != fase;
}
