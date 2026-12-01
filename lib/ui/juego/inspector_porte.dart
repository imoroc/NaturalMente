part of '../juego.dart';

class _InspectorPorteBotanico extends StatefulWidget {
  const _InspectorPorteBotanico({
    required this.reto,
    required this.opciones,
    required this.retosNivel,
    required this.organosColocados,
    required this.sitioElegido,
    required this.lugarAcertado,
    required this.bloqueado,
    required this.onElegirSitio,
    required this.onSeleccionarReto,
  });

  final Reto reto;
  final List<Opcion> opciones;
  final List<Reto> retosNivel;
  final Set<String> organosColocados;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;
  final void Function(String sitio, {String? organoArrastrado}) onElegirSitio;
  final ValueChanged<String>? onSeleccionarReto;

  @override
  State<_InspectorPorteBotanico> createState() =>
      _InspectorPorteBotanicoState();
}

class _InspectorPorteBotanicoState extends State<_InspectorPorteBotanico> {
  bool _lupaCorteza = false;
  bool _pruebaViento = false;

  (String altura, String talloInfo, String resistenciaInfo, double escala)
  _fichaTecnica(String id) {
    return switch (id) {
      'manzano' => (
        '6 m',
        '1 tronco leñoso firme con copa redondeada y manzanas',
        'Su tronco de madera sostiene las ramas frente al viento',
        0.85,
      ),
      'chopo' => (
        '16 m',
        '1 tronco recto, alto y esbelto de corteza clara',
        'Tronco leñoso firme cuya copa se mece en lo alto',
        0.98,
      ),
      'tomillo' => (
        '0,4 m',
        'Muchos tallos leñosos finos que salen desde la tierra',
        'Ramas bajas y resistentes pegadas al suelo pedregoso',
        0.42,
      ),
      'cesped' => (
        '0,15 m',
        'Briznas verdes muy finas, tiernas y blandas',
        'Se dobla por completo con la brisa como una alfombra',
        0.22,
      ),
      'tomatera' => (
        '0,7 m',
        'Tallo verde, jugoso y tierno que da tomates rojos',
        'Su tallo herbáceo es blando y se inclina con el viento',
        0.38,
      ),
      'encina' => (
        '12 m',
        '1 tronco grueso con corteza rugosa',
        'No se dobla con el viento fuerte',
        1.0,
      ),
      'pino' => (
        '18 m',
        '1 tronco recto que ramifica arriba',
        'Tronco firme y rígido todo el año',
        1.0,
      ),
      'olivo' => (
        '8 m',
        '1 tronco grueso y retorcido de madera dura',
        'Madera muy resistente al viento',
        0.9,
      ),
      'romero' => (
        '1,2 m',
        'Varios tallos duros desde el suelo',
        'Ramas duras pero más bajas que una persona',
        0.52,
      ),
      'rosal' => (
        '1,4 m',
        'Tallos ramificados desde la base con espinas',
        'Se mece un poco pero sus ramas son firmes',
        0.55,
      ),
      'lavanda' => (
        '0,9 m',
        'Mata baja con muchos tallos desde la tierra',
        'Tallos duros en la base sin tronco único',
        0.48,
      ),
      'trigo' => (
        '0,6 m',
        'Tallo fino, hueco y flexible de color verde/dorado',
        'Se dobla suavemente con la brisa sin romperse',
        0.32,
      ),
      'amapola' => (
        '0,4 m',
        'Tallo verde, tierno y muy blando con pelillos',
        'Se inclina entera cuando sopla el viento',
        0.28,
      ),
      'trebol' => (
        '0,15 m',
        'Tallos verdes muy tiernos que crecen pegados al suelo',
        'Blanda y flexible como una alfombra verde',
        0.22,
      ),
      _ => (
        '1,0 m',
        'Observa si tiene tronco, ramas desde el suelo o tallo tierno',
        'Observa cómo reacciona al viento',
        0.5,
      ),
    };
  }

  // Las tarjetas llevan solo el nombre del grupo: si dijeran la regla
  // («Varios tallos duros desde el suelo») repetirían lo que muestra la lupa.

  IconData _iconoCategoria(String id) {
    return switch (id) {
      'arbol' => Icons.park_rounded,
      'arbusto' => Icons.forest_rounded,
      'hierba' => Icons.grass_rounded,
      _ => Icons.eco_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final (altura, talloInfo, resistenciaInfo, _) = _fichaTecnica(
      widget.reto.id,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(const Color(0xFFF0FDF4)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFFBBF7D0)),
              width: 1.5,
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Icon(
                  Icons.biotech_rounded,
                  size: 16,
                  color: context.coloresNaturales.contenido(Color(0xFF15803D)),
                ),
                const SizedBox(width: 6),
                Texto(
                  'Muestras:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF166534),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                for (var i = 0; i < widget.retosNivel.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Builder(
                    builder: (context) {
                      final r = widget.retosNivel[i];
                      final resuelto = widget.organosColocados.contains(r.id);
                      final activo = r.id == widget.reto.id;
                      return InkWell(
                        onTap: () => widget.onSeleccionarReto?.call(r.id),
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: duracionSeleccionPaso(context),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              activo
                                  ? const Color(0xFF16A34A)
                                  : (resuelto
                                        ? const Color(0xFFDCFCE7)
                                        : Colors.white),
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                activo
                                    ? const Color(0xFF15803D)
                                    : (resuelto
                                          ? const Color(0xFF4ADE80)
                                          : const Color(0xFFCBD5E1)),
                              ),
                              width: activo ? 2 : 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (resuelto) ...[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 13,
                                  color: context.coloresNaturales.contenido(
                                    activo
                                        ? Colors.white
                                        : const Color(0xFF16A34A),
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Texto(
                                r.nombre,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: context.coloresNaturales.contenido(
                                    activo
                                        ? Colors.white
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: ([
                  Color(0xFFE0F2FE),
                  Color(0xFFF0FDF4),
                ]).map(context.coloresNaturales.superficie).toList(),
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF86EFAC)),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 2,
                        top: 6,
                        bottom: 6,
                        child: Container(
                          width: 38,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              Colors.white.withValues(alpha: 0.85),
                            ),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                const Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                Icons.straighten_rounded,
                                size: 13,
                                color: context.coloresNaturales.contenido(
                                  Color(0xFF0369A1),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Texto(
                                  altura,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: context.coloresNaturales.contenido(
                                      Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ),
                              Texto(
                                '0 m',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.coloresNaturales.contenido(
                                    Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns:
                            _pruebaViento &&
                                !MediaQuery.disableAnimationsOf(context)
                            ? 0.035
                            : 0.0,
                        duration: duracionSeleccionPaso(context),
                        curve: Curves.easeInOut,
                        child: AnimatedScale(
                          scale:
                              _lupaCorteza &&
                                  !MediaQuery.disableAnimationsOf(context)
                              ? 1.18
                              : 1.0,
                          duration: duracionSeleccionPaso(context),
                          child: Draggable<String>(
                            data: widget.reto.id,
                            dragAnchorStrategy: pointerDragAnchorStrategy,
                            onDragStarted: () => context.sonidoSeleccion(),
                            feedback: Material(
                              color: context.coloresNaturales.superficie(
                                Colors.transparent,
                              ),
                              child: _Miniatura(id: widget.reto.id, tamano: 68),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 48),
                              child: SizedBox(
                                width: 170,
                                height: 130,
                                child: VisorBotanicoInteractivo(
                                  especimenId: widget.reto.id,
                                  lupaActiva: _lupaCorteza,
                                  vientoActivo: _pruebaViento,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                context.sonidoSeleccion();
                                setState(() => _lupaCorteza = !_lupaCorteza);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context.coloresNaturales.superficie(
                                    _lupaCorteza
                                        ? const Color(0xFFFEF3C7)
                                        : Colors.white,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: context.coloresNaturales.borde(
                                      _lupaCorteza
                                          ? const Color(0xFFD97706)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_rounded,
                                      size: 15,
                                      color: context.coloresNaturales.contenido(
                                        _lupaCorteza
                                            ? const Color(0xFFB45309)
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Flexible(
                                      child: Texto(
                                        'Lupa tallo',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                context.sonidoSeleccion();
                                setState(() => _pruebaViento = !_pruebaViento);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context.coloresNaturales.superficie(
                                    _pruebaViento
                                        ? const Color(0xFFE0F2FE)
                                        : Colors.white,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: context.coloresNaturales.borde(
                                      _pruebaViento
                                          ? const Color(0xFF0284C7)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.air_rounded,
                                      size: 15,
                                      color: context.coloresNaturales.contenido(
                                        _pruebaViento
                                            ? const Color(0xFF0369A1)
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Flexible(
                                      child: Texto(
                                        'Soplar aire',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.coloresNaturales.superficie(
                            Colors.white.withValues(alpha: 0.92),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.coloresNaturales.borde(
                              const Color(0xFFBBF7D0),
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Texto(
                              '• Tallo: $talloInfo',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: context.coloresNaturales.contenido(
                                  Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Texto(
                              '• Al viento: $resistenciaInfo',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: context.coloresNaturales.contenido(
                                  Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 4,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.opciones.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final o = widget.opciones[i];
                      final elegido = widget.sitioElegido == o.id;
                      final esCorrecto = elegido && widget.lugarAcertado;
                      final colorCat = _bordeSitio(o.id);
                      return DragTarget<String>(
                        onWillAcceptWithDetails: (_) => !widget.bloqueado,
                        onAcceptWithDetails: (_) => widget.onElegirSitio(o.id),
                        builder: (context, candidatos, _) {
                          final encima = candidatos.isNotEmpty;
                          return Material(
                            color: context.coloresNaturales.superficie(
                              esCorrecto
                                  ? const Color(0xFFDCFCE7)
                                  : (encima
                                        ? colorCat.withValues(alpha: 0.18)
                                        : Colors.white),
                            ),
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              key: Key('sitio-${o.id}'),
                              onTap: widget.bloqueado
                                  ? null
                                  : () => widget.onElegirSitio(o.id),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: context.coloresNaturales.borde(
                                      esCorrecto
                                          ? const Color(0xFF16A34A)
                                          : (elegido
                                                ? const Color(0xFFF59E0B)
                                                : colorCat),
                                    ),
                                    width: (esCorrecto || encima) ? 2.8 : 2.0,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _iconoCategoria(o.id),
                                      size: 26,
                                      color: context.coloresNaturales.contenido(
                                        colorCat,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Texto(
                                      o.nombre,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        color: context.coloresNaturales
                                            .contenido(Color(0xFF0F172A)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
