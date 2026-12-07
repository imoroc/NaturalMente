part of '../juego.dart';

class _Orden extends StatefulWidget {
  const _Orden({
    required this.actividad,
    required this.nivelActual,
    required this.curso,
    required this.pasosTotales,
    required this.pasosDisponibles,
    required this.respuestaCorrecta,
    required this.orden,
    required this.resultado,
    required this.baseCompletada,
    required this.mostrarPreguntaFinal,
    required this.preguntaFinal,
    required this.preguntaFinalElegida,
    required this.onSalirNivel,
    required this.onAnadir,
    required this.onColocarEnHueco,
    required this.onQuitar,
    required this.onComprobar,
    required this.onResponderFinal,
    required this.onOtraVez,
    required this.onVolver,
    this.onCuriosidad,
  });

  final Actividad actividad;
  final NivelLugar? nivelActual;
  final String curso;
  final List<Opcion> pasosTotales;
  final List<Opcion> pasosDisponibles;
  final List<String> respuestaCorrecta;
  final List<String> orden;
  final Resultado? resultado;
  final bool baseCompletada;
  final bool mostrarPreguntaFinal;
  final PreguntaExtra? preguntaFinal;
  final String? preguntaFinalElegida;
  final VoidCallback? onSalirNivel;
  final ValueChanged<String> onAnadir;
  final void Function(String pasoId, int indice) onColocarEnHueco;
  final ValueChanged<int> onQuitar;
  final VoidCallback onComprobar;
  final ValueChanged<String> onResponderFinal;
  final VoidCallback onOtraVez;
  final VoidCallback onVolver;
  final VoidCallback? onCuriosidad;

  @override
  State<_Orden> createState() => _OrdenState();
}

class _OrdenState extends State<_Orden> {
  String? _etapaFoco;
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant _Orden oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nivelActual?.id != widget.nivelActual?.id) {
      _etapaFoco = null;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actividad = widget.actividad;
    final nivelActual = widget.nivelActual;
    final pasosNivel = widget.pasosTotales.isNotEmpty
        ? widget.pasosTotales
        : actividad.pasos;
    final totalPasos = pasosNivel.length;
    final orden = widget.orden;
    String nombre(String id) => pasosNivel
        .firstWhere(
          (paso) => paso.id == id,
          orElse: () => actividad.pasos.firstWhere(
            (p) => p.id == id,
            orElse: () => Opcion(id: id, nombre: id),
          ),
        )
        .nombre;
    final introNivel = nivelActual?.intro ?? '';
    final fraseInicial = introNivel.isNotEmpty
        ? introNivel
        : (actividad.intro.isNotEmpty
              ? actividad.intro
              : 'Explora el laboratorio arriba y ordena las etapas de la vida.');
    final finalActual = widget.preguntaFinal ?? nivelActual?.preguntaFinal;
    final idsPasosNivel = {for (final p in pasosNivel) p.id};
    // Al empezar se enseña la primera tarjeta barajada, no el primer paso de
    // la historia: eso ya sería la respuesta.
    final etapaPorDefecto = widget.pasosDisponibles.isNotEmpty
        ? widget.pasosDisponibles.first.id
        : (pasosNivel.isNotEmpty ? pasosNivel.first.id : 'celulas');
    final focoValido =
        (_etapaFoco != null && idsPasosNivel.contains(_etapaFoco))
        ? _etapaFoco
        : null;
    final etapaActiva =
        focoValido ?? (orden.isNotEmpty ? orden.last : etapaPorDefecto);
    final compacto = totalPasos > 4;
    final altoCasilla = compacto ? 42.0 : 46.0;

    Widget casillaHistoria(int i) {
      final ocupada = i < orden.length;
      return DragTarget<String>(
        onAcceptWithDetails: (details) {
          setState(() => _etapaFoco = details.data);
          widget.onColocarEnHueco(details.data, i);
        },
        builder: (context, candidatos, _) {
          final encima = candidatos.isNotEmpty;
          if (ocupada) {
            final pasoId = orden[i];
            final revisado = widget.resultado != null;
            final enSitioCorrecto =
                widget.baseCompletada ||
                (revisado &&
                    i < widget.respuestaCorrecta.length &&
                    widget.respuestaCorrecta[i] == pasoId);
            final mostrarPistaCambio = revisado && !enSitioCorrecto;
            final colorFondo = encima
                ? const Color(0xFFE0F2FE)
                : mostrarPistaCambio
                ? const Color(0xFFFEF3C7)
                : const Color(0xFFECFDF5);
            final colorBorde = encima
                ? const Color(0xFF0284C7)
                : mostrarPistaCambio
                ? const Color(0xFFF59E0B)
                : const Color(0xFF10B981);

            final casilla = Material(
              color: context.coloresNaturales.superficie(colorFondo),
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                key: Key('hueco-$i'),
                borderRadius: BorderRadius.circular(13),
                onTap: () {
                  setState(() => _etapaFoco = pasoId);
                  if (!widget.baseCompletada) {
                    widget.onQuitar(i);
                  }
                },
                child: Container(
                  height: altoCasilla,
                  padding: EdgeInsets.symmetric(
                    horizontal: compacto ? 5 : 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: context.coloresNaturales.borde(colorBorde),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      DibujoPasoVida(id: pasoId, tamano: compacto ? 26 : 30),
                      SizedBox(width: compacto ? 4 : 6),
                      Expanded(
                        child: Texto(
                          '${i + 1}. ${nombre(pasoId)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compacto ? 10.2 : 11.2,
                            fontWeight: FontWeight.w900,
                            height: 1.08,
                            color: context.coloresNaturales.contenido(
                              mostrarPistaCambio
                                  ? const Color(0xFF92400E)
                                  : const Color(0xFF065F46),
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        enSitioCorrecto
                            ? Icons.check_circle_rounded
                            : mostrarPistaCambio
                            ? Icons.swap_horiz_rounded
                            : Icons.close_rounded,
                        size: compacto ? 14 : 16,
                        color: context.coloresNaturales.contenido(
                          mostrarPistaCambio
                              ? const Color(0xFFD97706)
                              : const Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );

            if (widget.baseCompletada) return casilla;
            return Draggable<String>(
              data: pasoId,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              onDragStarted: () => context.sonidoSeleccion(),
              feedback: Material(
                color: context.coloresNaturales.superficie(Colors.transparent),
                child: DibujoPasoVida(id: pasoId, tamano: 52),
              ),
              childWhenDragging: Opacity(opacity: 0.4, child: casilla),
              child: casilla,
            );
          }

          final esSiguiente = i == orden.length;
          return Container(
            key: Key('hueco-$i'),
            height: altoCasilla,
            padding: EdgeInsets.symmetric(
              horizontal: compacto ? 6 : 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                encima
                    ? const Color(0xFFE0F2FE)
                    : esSiguiente
                    ? const Color(0xFFF0F9FF)
                    : Colors.white,
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  encima || esSiguiente
                      ? const Color(0xFF0284C7)
                      : const Color(0xFFCBD5E1),
                ),
                width: esSiguiente ? 2 : 1.6,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: compacto ? 20 : 23,
                  height: compacto ? 20 : 23,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      esSiguiente
                          ? const Color(0xFF0284C7)
                          : const Color(0xFFF1F5F9),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Texto(
                    '${i + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: compacto ? 10.5 : 11.5,
                      color: context.coloresNaturales.contenido(
                        esSiguiente ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: compacto ? 5 : 7),
                Expanded(
                  child: Texto(
                    esSiguiente ? 'Pon aquí el ${i + 1}º' : 'Paso ${i + 1}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compacto ? 10.5 : 11.2,
                      fontWeight: FontWeight.w800,
                      color: context.coloresNaturales.contenido(
                        esSiguiente
                            ? const Color(0xFF0284C7)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    Widget flechaPaso() => Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Icon(
        Icons.arrow_forward_rounded,
        size: 13,
        color: context.coloresNaturales.contenido(Color(0xFF64748B)),
      ),
    );

    Widget muralPasos() {
      Widget contenido;
      if (totalPasos == 5) {
        contenido = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: casillaHistoria(0)),
                flechaPaso(),
                Expanded(child: casillaHistoria(1)),
                flechaPaso(),
                Expanded(child: casillaHistoria(2)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(child: casillaHistoria(3)),
                flechaPaso(),
                Expanded(child: casillaHistoria(4)),
              ],
            ),
          ],
        );
      } else if (totalPasos >= 6) {
        contenido = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: casillaHistoria(0)),
                flechaPaso(),
                Expanded(child: casillaHistoria(1)),
                flechaPaso(),
                Expanded(child: casillaHistoria(2)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(child: casillaHistoria(3)),
                flechaPaso(),
                Expanded(child: casillaHistoria(4)),
                flechaPaso(),
                Expanded(child: casillaHistoria(5)),
              ],
            ),
          ],
        );
      } else {
        contenido = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: casillaHistoria(0)),
                flechaPaso(),
                Expanded(child: casillaHistoria(1)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(child: casillaHistoria(2)),
                flechaPaso(),
                Expanded(child: casillaHistoria(3)),
              ],
            ),
          ],
        );
      }

      return Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 7),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2E8F0)),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Texto(
                    'HISTORIA PASO A PASO · TOCA O ARRASTRA EN ORDEN',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF0369A1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Texto(
                  '${orden.length}/$totalPasos',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            contenido,
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CabeceraNivel(
            nivel: nivelActual,
            curso: widget.curso,
            onCambiarNivel: widget.onSalirNivel,
          ),
          const SizedBox(height: 4),
          if (widget.mostrarPreguntaFinal && finalActual != null)
            Expanded(
              child: LayoutBuilder(
                // Debajo, la historia que se acaba de ordenar, solo con
                // dibujos, para repasarla antes de contestar.
                builder: (context, c) => PreguntaPrimero(
                  pregunta: _TarjetaPreguntaExtra(
                    etiquetaSuperior: '✓ Ciclo ordenado',
                    subtituloDerecho: '¡Pregunta extra!',
                    pregunta: finalActual,
                    elegida: widget.preguntaFinalElegida,
                    prefijoKey: 'final-${actividad.id}',
                    onResponder: widget.onResponderFinal,
                  ),
                  altoDisponible: c.maxHeight,
                  altoMinimo: 90,
                  dibujo: (context, alto) => _HistoriaOrdenada(
                    key: const Key('dibujo-pregunta-extra'),
                    pasos: orden.isNotEmpty
                        ? orden
                        : [for (final p in pasosNivel) p.id],
                    alto: math.min(alto, 150.0),
                  ),
                ),
              ),
            )
          else ...[
            muralPasos(),
            const SizedBox(height: 5),
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                // Si la lista no cabe, se encoge un poco antes de
                // desplazarse (ver CentroAjustable).
                child: LayoutBuilder(
                  builder: (context, r) => SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(right: 6, bottom: 8),
                    child: CentroAjustable(
                      altoDisponible: r.maxHeight - 8,
                      builder: (context, _, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          EscenaVidaInteractiva(
                            etapaActiva: etapaActiva,
                            nivelId: nivelActual?.id ?? 'facil',
                            onSeleccionarEtapa: (id) {
                              context.sonidoSeleccion();
                              setState(() => _etapaFoco = id);
                            },
                          ),
                          const SizedBox(height: 6),
                          if (orden.length == totalPasos)
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: context.coloresNaturales.superficie(
                                  widget.baseCompletada
                                      ? const Color(0xFFF0FDF4)
                                      : Colors.white,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: context.coloresNaturales.borde(
                                    widget.baseCompletada
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFBAE6FD),
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Texto(
                                    widget.baseCompletada
                                        ? '✓ ¡Historia de la vida completada! Toca cualquier viñeta o pestaña superior para explorar.'
                                        : '¡Las $totalPasos viñetas están colocadas! Pulsa «${actividad.boton}» o toca una viñeta si quieres cambiarla.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: context.coloresNaturales.contenido(
                                        Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  if (widget.baseCompletada &&
                                      widget.onCuriosidad != null) ...[
                                    const SizedBox(height: 6),
                                    OutlinedButton.icon(
                                      key: const Key('curiosidad-vida'),
                                      onPressed: widget.onCuriosidad,
                                      icon: const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 16,
                                      ),
                                      label: const Texto('Ver curiosidad'),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          else ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.swipe_vertical_rounded,
                                    size: 14,
                                    color: context.coloresNaturales.contenido(
                                      Color(0xFF0284C7),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Texto(
                                      'Desliza para ver todas las viñetas (${widget.pasosDisponibles.length - orden.length} por colocar)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: context.coloresNaturales.contenido(
                                          Color(0xFF0369A1),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (final paso in widget.pasosDisponibles)
                              if (!orden.contains(paso.id)) ...[
                                LongPressDraggable<String>(
                                  data: paso.id,
                                  delay: const Duration(milliseconds: 220),
                                  dragAnchorStrategy: pointerDragAnchorStrategy,
                                  onDragStarted: () => context.sonidoSeleccion(),
                                  feedback: Material(
                                    color: context.coloresNaturales.superficie(
                                      Colors.transparent,
                                    ),
                                    child: DibujoPasoVida(id: paso.id, tamano: 52),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.4,
                                    child: _TarjetaPasoVida(
                                      paso: paso,
                                      numeroDestino: orden.length + 1,
                                      explicacion: _explicacionPasoVida(
                                        paso.id,
                                        nivelActual?.id,
                                      ),
                                      onTap: () {
                                        setState(() => _etapaFoco = paso.id);
                                        widget.onAnadir(paso.id);
                                      },
                                    ),
                                  ),
                                  child: _TarjetaPasoVida(
                                    key: Key('paso-${paso.id}'),
                                    paso: paso,
                                    numeroDestino: orden.length + 1,
                                    explicacion: _explicacionPasoVida(
                                      paso.id,
                                      nivelActual?.id,
                                    ),
                                    onTap: () {
                                      setState(() => _etapaFoco = paso.id);
                                      widget.onAnadir(paso.id);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 5),
                              ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Burbuja(
            quien: actividad.quien,
            frase: widget.resultado?.frase ?? fraseInicial,
            gesto: widget.resultado?.gesto ?? 'hola',
          ),
          if (!widget.mostrarPreguntaFinal) ...[
            const SizedBox(height: 6),
            if (widget.baseCompletada)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('otra-vez-orden'),
                      onPressed: widget.onOtraVez,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Texto('Otra vez'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: const Key('volver-orden'),
                      onPressed: widget.onVolver,
                      style: FilledButton.styleFrom(
                        backgroundColor: context.coloresNaturales.superficie(
                          const Color(0xFF16A34A),
                        ),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Texto('Volver'),
                    ),
                  ),
                ],
              )
            else
              FilledButton(
                key: const Key('comprobar'),
                onPressed: widget.onComprobar,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Texto(actividad.boton),
              ),
          ],
        ],
      ),
    );
  }
}

class _TarjetaPasoVida extends StatelessWidget {
  const _TarjetaPasoVida({
    super.key,
    required this.paso,
    required this.numeroDestino,
    required this.explicacion,
    required this.onTap,
  });

  final Opcion paso;
  final int numeroDestino;
  final String explicacion;
  final VoidCallback onTap;

  Widget _envolverArrastreRapido(BuildContext context, Widget hijo) {
    return Draggable<String>(
      data: paso.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: () => context.sonidoSeleccion(),
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: DibujoPasoVida(id: paso.id, tamano: 52),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: hijo),
      child: hijo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final miniatura = Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFF0F9FF)),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
        ),
      ),
      child: DibujoPasoVida(id: paso.id, tamano: 36),
    );

    final insigniaPaso = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFE0F2FE)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_circle_rounded,
            color: context.coloresNaturales.contenido(Color(0xFF0284C7)),
            size: 15,
          ),
          const SizedBox(width: 3),
          Texto(
            'Paso $numeroDestino',
            style: TextStyle(
              fontSize: 10.2,
              fontWeight: FontWeight.w900,
              color: context.coloresNaturales.contenido(Color(0xFF0369A1)),
            ),
          ),
        ],
      ),
    );

    return Material(
      color: context.coloresNaturales.superficie(Colors.white),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: context.coloresNaturales.sombra(Color(0xFFE2E8F0)),
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              _envolverArrastreRapido(context, miniatura),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      paso.nombre,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.8,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 1.5),
                    Texto(
                      explicacion,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.8,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _envolverArrastreRapido(context, insigniaPaso),
            ],
          ),
        ),
      ),
    );
  }
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({
    required this.id,
    this.tamano = 64,
    this.huerto = false,
    this.porte = false,
    this.oculta = false,
  });

  final String id;
  final double tamano;

  /// Un órgano todavía sin descubrir (Difícil de «Cada pieza en su sitio»).
  final bool oculta;

  /// En «Del huerto a la mesa» se dibuja lo que va a la mesa, no la planta.
  final bool huerto;

  /// En «Árbol, arbusto o hierba», la misma planta que se ve en la escena.
  final bool porte;

  @override
  Widget build(BuildContext context) {
    if (oculta) return _OrganoMisterio(tamano: tamano);
    return SizedBox(
      width: tamano,
      height: tamano,
      child: huerto
          ? CustomPaint(painter: PintorAlimentoHuerto(id))
          : porte
          ? CustomPaint(painter: PintorPortePlanta(id: id, retrato: true))
          : FittedBox(fit: BoxFit.contain, child: Criatura(id: id)),
    );
  }
}


/// Los pasos de la historia en orden, solo con sus dibujos y unidos por
/// flechas, para la pregunta final.
class _HistoriaOrdenada extends StatelessWidget {
  const _HistoriaOrdenada({
    required this.pasos,
    required this.alto,
    super.key,
  });

  final List<String> pasos;
  final double alto;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      height: alto,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
          width: 2,
        ),
      ),
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < pasos.length; i++) ...[
              if (i > 0)
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 22,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF94A3B8),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: DibujoPasoVida(id: pasos[i], tamano: 72),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
