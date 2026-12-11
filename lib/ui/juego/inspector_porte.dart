part of '../juego.dart';

/// Herramientas para mirar la planta en «Árbol, arbusto o hierba».
enum _HerramientaPorte { lupa, corte, base, viento, anio }

/// «Árbol, arbusto o hierba»: la planta a su tamaño junto a un niño de
/// 1,3 m, con herramientas que se usan si se quiere (nunca hacen falta para
/// contestar) y que cambian con el nivel:
///
/// - Fácil: la lupa del tallo y el viento (¿madera o tallo blando?).
/// - Medio: además, mirar la base (¿un tronco o muchos tallos?).
/// - Difícil: el corte del tallo (los anillos de los años) y pasar un año
///   (las hierbas anuales se secan y dejan semillas).
class _InspectorPorteBotanico extends StatefulWidget {
  const _InspectorPorteBotanico({
    required this.reto,
    required this.nivel,
    required this.opciones,
    required this.retosNivel,
    required this.organosColocados,
    required this.sitioElegido,
    required this.lugarAcertado,
    required this.bloqueado,
    this.conGrupos = true,
    required this.onElegirSitio,
    required this.onSeleccionarReto,
  });

  final Reto reto;
  final String nivel;
  final List<Opcion> opciones;
  final List<Reto> retosNivel;
  final Set<String> organosColocados;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;

  /// Enseña las tarjetas de los grupos debajo (no mientras se contesta una
  /// pregunta sobre la planta ya colocada).
  final bool conGrupos;
  final void Function(String sitio, {String? organoArrastrado}) onElegirSitio;
  final ValueChanged<String>? onSeleccionarReto;

  @override
  State<_InspectorPorteBotanico> createState() =>
      _InspectorPorteBotanicoState();
}

class _InspectorPorteBotanicoState extends State<_InspectorPorteBotanico>
    with SingleTickerProviderStateMixin {
  DetallePorte? _detalle;
  bool _viento = false;
  bool _anio = false;
  late final AnimationController _rafaga = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didUpdateWidget(covariant _InspectorPorteBotanico old) {
    super.didUpdateWidget(old);
    if (old.reto.id != widget.reto.id) {
      _detalle = null;
      _viento = false;
      _anio = false;
      _rafaga.stop();
    }
  }

  @override
  void dispose() {
    _rafaga.dispose();
    super.dispose();
  }

  List<(_HerramientaPorte, IconData, String)> get _herramientas {
    final facil = widget.nivel == 'facil';
    final dificil = widget.nivel == 'dificil';
    return [
      if (dificil)
        (_HerramientaPorte.corte, Icons.content_cut_rounded, 'Corta el tallo')
      else
        (_HerramientaPorte.lupa, Icons.search_rounded, 'Lupa del tallo'),
      if (!facil)
        (
          _HerramientaPorte.base,
          Icons.filter_center_focus_rounded,
          'Mira la base',
        ),
      (_HerramientaPorte.viento, Icons.air_rounded, 'Sopla'),
      if (dificil)
        (_HerramientaPorte.anio, Icons.update_rounded, 'Pasa un año'),
    ];
  }

  DetallePorte? _detalleDe(_HerramientaPorte h) => switch (h) {
    _HerramientaPorte.lupa => DetallePorte.tallo,
    _HerramientaPorte.corte => DetallePorte.corte,
    _HerramientaPorte.base => DetallePorte.base,
    _ => null,
  };

  bool _activa(_HerramientaPorte h) => switch (h) {
    _HerramientaPorte.viento => _viento,
    _HerramientaPorte.anio => _anio,
    _ => _detalle == _detalleDe(h),
  };

  void _usar(_HerramientaPorte h) {
    context.sonidoSeleccion();
    final quieto = MediaQuery.disableAnimationsOf(context);
    setState(() {
      switch (h) {
        case _HerramientaPorte.viento:
          _viento = !_viento;
          if (_viento && !quieto) {
            _rafaga.repeat();
          } else {
            _rafaga.stop();
          }
        case _HerramientaPorte.anio:
          _anio = !_anio;
        default:
          final d = _detalleDe(h);
          _detalle = _detalle == d ? null : d;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _muestras(context),
        const SizedBox(height: 6),
        Expanded(child: _escena(context)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: Row(
            children: [
              for (final (h, icono, texto) in _herramientas)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _boton(context, h, icono, texto),
                  ),
                ),
            ],
          ),
        ),
        if (widget.conGrupos) ...[
          const SizedBox(height: 6),
          SizedBox(height: 70, child: _grupos(context)),
        ],
      ],
    );
  }

  Widget _muestras(BuildContext context) {
    return SizedBox(
      height: 30,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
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
                                activo ? Colors.white : const Color(0xFF16A34A),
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
                                activo ? Colors.white : const Color(0xFF1E293B),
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
    );
  }

  Widget _escena(BuildContext context) {
    final id = widget.reto.id;
    final ingles = IdiomaScope.of(context)?.codigo == 'en';
    final quieto = MediaQuery.disableAnimationsOf(context);
    final detalle = _detalle;
    return LayoutBuilder(
      builder: (context, c) {
        final lupa = (math.min(c.maxWidth, c.maxHeight) * .6).clamp(
          84.0,
          170.0,
        );
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFF86EFAC)),
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Draggable<String>(
                    data: id,
                    maxSimultaneousDrags: widget.bloqueado ? 0 : 1,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    onDragStarted: () => context.sonidoSeleccion(),
                    feedback: SizedBox.square(
                      dimension: 76,
                      child: IlustracionEstatica.pintada(
                        grupo: 'porte',
                        id: id,
                        pintor: PintorPortePlanta(id: id, retrato: true),
                      ),
                    ),
                    child: Semantics(
                      image: true,
                      label: context.tr(widget.reto.nombre),
                      child: AnimatedBuilder(
                        animation: _rafaga,
                        builder: (context, _) => CustomPaint(
                          painter: PintorPortePlanta(
                            id: id,
                            viento: _viento ? 1 : 0,
                            fase: quieto ? .25 : _rafaga.value,
                            anioDespues: _anio,
                            etiquetaNino: context.tr('Tú'),
                            estilo: DefaultTextStyle.of(context).style,
                            etiquetaAltura: textoAlturaPorte(
                              id,
                              ingles: ingles,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: AnimatedSwitcher(
                    duration: duracionSeleccionPaso(context),
                    transitionBuilder: (child, a) =>
                        ScaleTransition(scale: a, child: child),
                    child: detalle == null
                        ? const SizedBox.shrink()
                        : GestureDetector(
                            key: ValueKey('$id-${detalle.name}'),
                            onTap: () => setState(() => _detalle = null),
                            child: Container(
                              width: lupa,
                              height: lupa,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF334155),
                                  width: 5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x55000000),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: CustomPaint(
                                  painter: PintorDetallePorte(
                                    id: id,
                                    detalle: detalle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _boton(
    BuildContext context,
    _HerramientaPorte h,
    IconData icono,
    String texto,
  ) {
    final activa = _activa(h);
    final color = activa ? const Color(0xFF0369A1) : const Color(0xFF475569);
    return Semantics(
      button: true,
      toggled: activa,
      child: Material(
        color: context.coloresNaturales.superficie(
          activa ? const Color(0xFFE0F2FE) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('herramienta-${h.name}'),
          onTap: () => _usar(h),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  activa ? const Color(0xFF0284C7) : const Color(0xFFCBD5E1),
                ),
                width: activa ? 2 : 1.4,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icono,
                  size: 16,
                  color: context.coloresNaturales.contenido(color),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Texto(
                    texto,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      color: context.coloresNaturales.contenido(color),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grupos(BuildContext context) {
    return Row(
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
                          padding: const EdgeInsets.all(6),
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
                              SizedBox.square(
                                dimension: 30,
                                child: CustomPaint(
                                  painter: PintorGrupoPorte(
                                    o.id,
                                    color: colorCat,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Texto(
                                o.nombre,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: context.coloresNaturales.contenido(
                                    const Color(0xFF0F172A),
                                  ),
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
    );
  }
}
