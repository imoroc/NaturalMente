part of '../juego.dart';

class _CabeceraNivel extends StatelessWidget {
  const _CabeceraNivel({
    required this.nivel,
    required this.curso,
    this.onCambiarNivel,
  });

  final NivelLugar? nivel;
  final String curso;
  final VoidCallback? onCambiarNivel;

  @override
  Widget build(BuildContext context) {
    final texto = nivel != null
        ? '${nivel!.nombre} · Pensado para $curso. Puedes jugarlo igual.'
        : 'Pensado para $curso. Puedes jugarlo igual.';
    return Row(
      children: [
        Expanded(
          child: Texto(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.coloresNaturales.contenido(Color(0xFF64748B)),
            ),
          ),
        ),
        if (onCambiarNivel != null) ...[
          const SizedBox(width: 8),
          TextButton.icon(
            key: const Key('cambiar-nivel'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onCambiarNivel,
            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
            label: const Texto(
              'Cambiar nivel',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ],
    );
  }
}

class _TarjetaPreguntaExtra extends StatelessWidget {
  const _TarjetaPreguntaExtra({
    required this.etiquetaSuperior,
    required this.subtituloDerecho,
    required this.pregunta,
    required this.elegida,
    required this.prefijoKey,
    required this.onResponder,
  });

  final String etiquetaSuperior;
  final String subtituloDerecho;
  final PreguntaExtra pregunta;
  final String? elegida;
  final String prefijoKey;
  final ValueChanged<String> onResponder;

  @override
  Widget build(BuildContext context) => PreguntaTest(
    key: ValueKey('pregunta-test-$prefijoKey'),
    etiqueta: subtituloDerecho,
    contexto: etiquetaSuperior,
    enunciado: pregunta.enunciado,
    claveEnunciado: Key('pregunta-$prefijoKey'),
    opciones: [
      for (final opcion in pregunta.opciones)
        OpcionTest(id: opcion.id, texto: opcion.nombre),
    ],
    respuesta: pregunta.respuesta,
    elegida: elegida,
    claveOpcion: (id) => Key('$prefijoKey-$id'),
    onResponder: onResponder,
  );
}

class _Lugar extends StatelessWidget {
  const _Lugar({
    required this.actividad,
    required this.nivelActual,
    required this.curso,
    required this.opciones,
    required this.retosNivel,
    required this.organosColocados,
    required this.reto,
    this.ultimoRetoCompletado,
    required this.preguntaAdaptacion,
    required this.indice,
    required this.total,
    required this.sitioElegido,
    required this.lugarAcertado,
    required this.mostrarPreguntaAdaptacion,
    required this.adaptacionElegida,
    this.pasoAdaptacion = 0,
    this.totalAdaptacion = 1,
    required this.retoCompleto,
    required this.resultado,
    required this.pie,
    required this.onSalirNivel,
    required this.onSoltar,
    this.onSeleccionarReto,
    required this.onResponderAdaptacion,
    required this.onCuriosidad,
    required this.onPie,
    this.onOtraVez,
    this.progresoPresentado,
  });

  final Actividad actividad;
  final NivelLugar? nivelActual;
  final String curso;
  final List<Opcion> opciones;
  final List<Reto> retosNivel;
  final Set<String> organosColocados;
  final Reto reto;
  final Reto? ultimoRetoCompletado;
  final PreguntaExtra? preguntaAdaptacion;
  final int indice;
  final int total;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool mostrarPreguntaAdaptacion;
  final String? adaptacionElegida;

  /// Qué pregunta de las que siguen al reto se enseña, y cuántas hay.
  final int pasoAdaptacion;
  final int totalAdaptacion;
  final bool retoCompleto;
  final double? progresoPresentado;
  final Resultado? resultado;
  final String? pie;
  final VoidCallback? onSalirNivel;
  final void Function(String sitio, {String? organoArrastrado}) onSoltar;
  final ValueChanged<String>? onSeleccionarReto;
  final ValueChanged<String> onResponderAdaptacion;
  final VoidCallback onCuriosidad;
  final VoidCallback onPie;
  final VoidCallback? onOtraVez;

  @override
  Widget build(BuildContext context) {
    // El atlas del cuerpo es solo de «Cada pieza en su sitio».
    final esCuerpo = actividad.id == 'piezas';
    final esPortePlanta =
        actividad.id == 'porte-planta' || actividad.id == 'plantas';
    final esJuegoInspector = const {
      'dieta',
      'grupos',
      'polinizacion',
      'estaciones',
      'huerta',
    }.contains(actividad.id);
    final fraseInicial = actividad.intro.isNotEmpty
        ? actividad.intro
        : 'Arrastra cada figura a su lugar o toca directamente la tarjeta.';
    final nombreSitioCorrecto = opciones
        .firstWhere(
          (o) => o.id == reto.respuesta,
          orElse: () => Opcion(id: reto.respuesta, nombre: reto.respuesta),
        )
        .nombre;

    return LayoutBuilder(
      builder: (context, outerConstraints) {
        final escalaTexto = MediaQuery.textScalerOf(context).scale(1.0);
        // La pregunta (arriba) y Natu (abajo) se quedan siempre a la vista;
        // si el juego no cabe en medio, solo se desplaza el centro. Solo en
        // pantallas muy bajas (móvil en horizontal) se desplaza todo.
        final alto = outerConstraints.maxHeight;
        final pantallaBaja = alto < 460 || (escalaTexto > 1.6 && alto < 700);
        final centroConDesplazamiento = alto < 540 || escalaTexto > 1.25;
        // Móvil en vertical: cabecera y Natu más bajas.
        final compacto = outerConstraints.maxWidth < 560 && alto < 900;
        // En Difícil los órganos no llevan nombre ni dibujo hasta que se
        // ponen en su sitio: hay que reconocerlos por lo que hacen.
        final misterio = esCuerpo && nivelActual?.id == 'dificil';
        final ocultarActual = misterio && !lugarAcertado && !retoCompleto;
        final conLupa =
            esJuegoInspector &&
            LupaLaboratorio.tiene(actividad.id, nivelActual?.id ?? 'facil');
        final adaptacionVisible =
            mostrarPreguntaAdaptacion &&
            (preguntaAdaptacion ?? reto.adaptacion) != null;
        // Altura con la que el centro se ve bien. Si hay menos, se desplaza.
        final minimoCentro = adaptacionVisible
            ? 0.0
            : conLupa
            ? 350.0
            : (actividad.id == 'grupos' && nivelActual?.id == 'dificil')
            ? alturaMinimaTemperatura
            : (esJuegoInspector || esPortePlanta)
            ? 330.0
            : esCuerpo
            ? 320.0
            : 0.0;
        final progresoValor =
            progresoPresentado ??
            (organosColocados.length +
                (retoCompleto ? 0.0 : (lugarAcertado ? 0.65 : 0.25))) /
            total;

        Widget cabeceraReto() {
          // En «Cada uno a su hogar» el animal va sin subtítulo: las pistas
          // de los dibujos hablan de dientes o huesos, no de su hábitat.
          final pista = actividad.id == 'hogar' ? null : _pistaReto(reto.id);
          final etiquetaTipo = esCuerpo
              ? 'Pieza'
              : (actividad.id == 'sentidos'
                    ? 'Estímulo'
                    : ((esPortePlanta || esJuegoInspector) ? 'Espécimen' : 'Reto'));
          final retoCuriosidad = (retoCompleto || lugarAcertado) ? reto : null;
          return AnuncioPaso(
            anunciar: resultado?.acierto != false,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  retoCompleto ? const Color(0xFFF0FDF4) : Colors.white,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    retoCompleto
                        ? const Color(0xFF22C55E)
                        : const Color(0xFFE2DEC9),
                  ),
                  width: 2.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.coloresNaturales.sombra(
                      retoCompleto
                          ? const Color(0xFF86EFAC)
                          : const Color(0xFFD6CFC0),
                    ),
                    offset: const Offset(0, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Draggable<String>(
                    data: reto.id,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    onDragStarted: () => context.sonidoSeleccion(),
                    feedback: Material(
                      color: context.coloresNaturales.superficie(
                        Colors.transparent,
                      ),
                      child: _Miniatura(
                        id: reto.id,
                        oculta: ocultarActual,
                        huerto: actividad.id == 'huerta',
                        porte: esPortePlanta,
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.35,
                      child: _Miniatura(
                        id: reto.id,
                        oculta: ocultarActual,
                        tamano: 48,
                        huerto: actividad.id == 'huerta',
                        porte: esPortePlanta,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: context.coloresNaturales.superficie(
                          retoCompleto
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFF8FAFC),
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.coloresNaturales.borde(
                            retoCompleto
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                      child: _Miniatura(
                        id: reto.id,
                        oculta: ocultarActual,
                        tamano: compacto ? 40 : 48,
                        huerto: actividad.id == 'huerta',
                        porte: esPortePlanta,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.coloresNaturales.superficie(
                                  retoCompleto
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFE0F2FE),
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Texto(
                                key: Key('reto-actual-${reto.id}'),
                                retoCompleto
                                    ? '✓ ¡Muy bien! · ${reto.nombre}'
                                    : '$etiquetaTipo ${indice + 1} de $total · ${ocultarActual ? 'Órgano misterioso' : reto.nombre}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: context.coloresNaturales.contenido(
                                    retoCompleto
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFF0369A1),
                                  ),
                                ),
                              ),
                            ),
                            if (pista != null && !retoCompleto)
                              Texto(
                                pista,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.coloresNaturales.contenido(
                                    Color(0xFF64748B),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Texto(
                          reto.pregunta,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: esCuerpo || compacto ? 14.5 : null,
                                height: 1.15,
                              ),
                        ),
                        if (retoCuriosidad != null &&
                            retoCuriosidad.curiosidad.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          InkWell(
                            key: Key('curiosidad-${retoCuriosidad.id}'),
                            borderRadius: BorderRadius.circular(12),
                            onTap: onCuriosidad,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: context.coloresNaturales.superficie(
                                  const Color(0xFFFEF3C7),
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: context.coloresNaturales.borde(
                                    const Color(0xFFF59E0B),
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 15,
                                    color: context.coloresNaturales.contenido(
                                      Color(0xFFB45309),
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Flexible(
                                    child: Texto(
                                      'Ver curiosidad',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: context.coloresNaturales
                                            .contenido(Color(0xFF92400E)),
                                      ),
                                    ),
                                  ),
                                ],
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

        Widget zonaCentral({required bool usarAlturaFija}) {
          final adaptacion = preguntaAdaptacion ?? reto.adaptacion;
          if (mostrarPreguntaAdaptacion && adaptacion != null) {
            final tarjeta = _TarjetaPreguntaExtra(
              etiquetaSuperior: '✓ Lugar: $nombreSitioCorrecto',
              subtituloDerecho: totalAdaptacion > 1
                  ? context
                        .tr('Pregunta {0} de {1}')
                        .replaceAll('{0}', '${pasoAdaptacion + 1}')
                        .replaceAll('{1}', '$totalAdaptacion')
                  : '¡Pregunta extra!',
              pregunta: adaptacion,
              elegida: adaptacionElegida,
              prefijoKey: pasoAdaptacion == 0
                  ? 'adaptacion-${reto.id}'
                  : 'adaptacion${pasoAdaptacion + 1}-${reto.id}',
              onResponder: onResponderAdaptacion,
            );
            if (esPortePlanta || esCuerpo) {
              // La planta (o el cuerpo, con el órgano ya en su sitio) sigue
              // a la vista para poder mirarla otra vez antes de contestar.
              Widget planta(double alto) => esCuerpo
                  ? SizedBox(
                      height: alto,
                      child: _CuerpoDePregunta(
                        organosNivel: [for (final r in retosNivel) r.id],
                        colocados: {...organosColocados, reto.id},
                        organo: reto.id,
                        zona: reto.respuesta,
                      ),
                    )
                  : SizedBox(
                height: alto,
                child: _InspectorPorteBotanico(
                  reto: reto,
                  nivel: nivelActual?.id ?? 'facil',
                  opciones: opciones,
                  retosNivel: retosNivel,
                  organosColocados: organosColocados,
                  sitioElegido: sitioElegido,
                  lugarAcertado: lugarAcertado,
                  bloqueado: true,
                  conGrupos: false,
                  onElegirSitio: onSoltar,
                  onSeleccionarReto: onSeleccionarReto,
                ),
              );
              return LayoutBuilder(
                builder: (context, c) {
                  if (c.maxWidth >= 700) {
                    // Pantalla ancha: primero la pregunta y, a su lado, la
                    // planta. Las dos empiezan arriba, sin huecos.
                    final alto = usarAlturaFija || !c.hasBoundedHeight
                        ? 420.0
                        : c.maxHeight;
                    return SizedBox(
                      height: alto,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: SingleChildScrollView(child: tarjeta),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: planta(alto)),
                        ],
                      ),
                    );
                  }
                  // En el móvil, la pregunta y sus respuestas primero y
                  // enteras; la planta debajo, con el alto que sobre.
                  return PreguntaPrimero(
                    pregunta: tarjeta,
                    altoDisponible: usarAlturaFija || !c.hasBoundedHeight
                        ? null
                        : c.maxHeight,
                    altoMinimo: 200,
                    dibujo: (context, alto) => planta(math.min(alto, 340.0)),
                  );
                },
              );
            }
            // El resto de juegos enseña, bajo la pregunta, el dibujo del
            // reto que se acaba de colocar: ayuda a pensar y no da la
            // respuesta.
            Widget dibujoReto(BuildContext context, double alto) => Center(
              child: Container(
                key: const Key('dibujo-pregunta-extra'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: context.coloresNaturales.borde(
                      const Color(0xFFE2DEC9),
                    ),
                    width: 2,
                  ),
                ),
                child: _Miniatura(
                  id: reto.id,
                  tamano: math.max(60.0, math.min(alto - 24, 220.0)),
                  huerto: actividad.id == 'huerta',
                ),
              ),
            );
            return LayoutBuilder(
              builder: (context, c) => PreguntaPrimero(
                pregunta: tarjeta,
                altoDisponible: usarAlturaFija || !c.hasBoundedHeight
                    ? null
                    : c.maxHeight,
                altoMinimo: 120,
                dibujo: dibujoReto,
              ),
            );
          }

          if (actividad.id == 'sentidos') {
            final gridSentidos = LayoutBuilder(
              builder: (context, constraints) {
                const separacion = 10.0;
                final columnas =
                    constraints.maxWidth > 520 && opciones.length >= 4 ? 3 : 2;
                final filas = (opciones.length / columnas).ceil();
                final ancho =
                    (constraints.maxWidth - separacion * (columnas - 1)) /
                    columnas;
                final alto = usarAlturaFija
                    ? 94.0
                    : (constraints.maxHeight - separacion * (filas - 1)) /
                          filas;
                return GridView.count(
                  crossAxisCount: columnas,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: separacion,
                  crossAxisSpacing: separacion,
                  childAspectRatio: (ancho / alto).clamp(0.65, 4.5),
                  children: [
                    for (final opcion in opciones)
                      _Sitio(
                        opcion: opcion,
                        elegido: sitioElegido == opcion.id,
                        acierto: lugarAcertado && sitioElegido == opcion.id,
                        criatura: reto.id,
                        onElegir: () => onSoltar(opcion.id),
                      ),
                  ],
                );
              },
            );
            final bandejaSentidos = Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFF8FAFC),
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFBAE6FD),
                  ),
                  width: 1.5,
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final r in retosNivel) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          key: Key('estimulo-sentido-${r.id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onSeleccionarReto?.call(r.id),
                          child: AnimatedContainer(
                            duration: duracionSeleccionPaso(context),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                organosColocados.contains(r.id)
                                    ? const Color(0xFFDCFCE7)
                                    : (r.id == reto.id
                                          ? const Color(0xFFE0F2FE)
                                          : Colors.white),
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: context.coloresNaturales.borde(
                                  organosColocados.contains(r.id)
                                      ? const Color(0xFF22C55E)
                                      : (r.id == reto.id
                                            ? const Color(0xFF0284C7)
                                            : const Color(0xFFCBD5E1)),
                                ),
                                width: r.id == reto.id ? 2 : 1.3,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _Miniatura(id: r.id, tamano: 22),
                                const SizedBox(width: 5),
                                Texto(
                                  r.nombre,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: context.coloresNaturales.contenido(
                                      organosColocados.contains(r.id)
                                          ? const Color(0xFF15803D)
                                          : (r.id == reto.id
                                                ? const Color(0xFF0369A1)
                                                : const Color(0xFF334155)),
                                    ),
                                  ),
                                ),
                                if (organosColocados.contains(r.id)) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 14,
                                    color: context.coloresNaturales.contenido(
                                      Color(0xFF16A34A),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
            if (usarAlturaFija) {
              final filas = (opciones.length / 2).ceil();
              final alturaGrid = filas * 94.0 + (filas - 1) * 10.0;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  bandejaSentidos,
                  SizedBox(height: alturaGrid, child: gridSentidos),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bandejaSentidos,
                Expanded(child: gridSentidos),
              ],
            );
          }

          if (actividad.id == 'habitos') {
            final bandejaHabitos = BandejaHabitosInteractiva(
              retoActualId: reto.id,
              retosIds: [for (final r in retosNivel) r.id],
              retosNombres: [for (final r in retosNivel) r.nombre],
              resueltos: organosColocados,
              onSeleccionarReto: onSeleccionarReto,
            );
            final filaSitios = Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < opciones.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _Sitio(
                      opcion: opciones[i],
                      elegido: sitioElegido == opciones[i].id,
                      acierto: lugarAcertado && sitioElegido == opciones[i].id,
                      criatura: reto.id,
                      onElegir: () => onSoltar(opciones[i].id),
                    ),
                  ),
                ],
              ],
            );
            if (usarAlturaFija) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  bandejaHabitos,
                  SizedBox(height: 104, child: filaSitios),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bandejaHabitos,
                Expanded(child: filaSitios),
              ],
            );
          }

          if (esJuegoInspector) {
            final respuestasMapa = <String, String>{
              for (final r in retosNivel)
                if (organosColocados.contains(r.id)) r.id: r.respuesta,
            };
            // «Grupos de animales» Difícil: el diario de temperaturas.
            if (actividad.id == 'grupos' && nivelActual?.id == 'dificil') {
              final laboratorio = LaboratorioTemperatura(
                opciones: opciones,
                retos: retosNivel,
                respuestas: respuestasMapa,
                seleccionado: reto.id,
                sitioElegido: sitioElegido,
                lugarAcertado: lugarAcertado,
                bloqueado: lugarAcertado && !retoCompleto,
                alSeleccionar: (id) => onSeleccionarReto?.call(id),
                alAsignar: (retoId, sitioId) {
                  if (lugarAcertado && !retoCompleto) return;
                  if (retoId != reto.id) onSeleccionarReto?.call(retoId);
                  onSoltar(sitioId);
                },
              );
              return laboratorio;
            }
            // «Del huerto a la mesa»: la planta entera, y se toca la parte.
            if (actividad.id == 'huerta') {
              return HuertoPlantas(
                nivel: nivelActual?.id ?? 'facil',
                opciones: opciones,
                retos: retosNivel,
                respuestas: respuestasMapa,
                seleccionado: reto.id,
                sitioElegido: sitioElegido,
                lugarAcertado: lugarAcertado,
                bloqueado: lugarAcertado && !retoCompleto,
                alSeleccionar: (id) => onSeleccionarReto?.call(id),
                alAsignar: (retoId, sitioId) {
                  if (lugarAcertado && !retoCompleto) return;
                  if (retoId != reto.id) onSeleccionarReto?.call(retoId);
                  onSoltar(sitioId);
                },
              );
            }
            final inspector = InspectorInteractivoNuevoJuego(
              actividadId: actividad.id,
              nivel: nivelActual?.id ?? 'facil',
              opciones: opciones,
              retos: retosNivel,
              respuestas: respuestasMapa,
              seleccionado: reto.id,
              sitioElegido: sitioElegido,
              lugarAcertado: lugarAcertado,
              bloqueado: lugarAcertado && !retoCompleto,
              alSeleccionar: (id) => onSeleccionarReto?.call(id),
              alAsignar: (retoId, sitioId) {
                if (lugarAcertado && !retoCompleto) return;
                if (retoId != reto.id) {
                  onSeleccionarReto?.call(retoId);
                }
                onSoltar(sitioId);
              },
            );
            if (usarAlturaFija) {
              // Con lupa, más alto: el primer plano tiene que verse bien.
              final conLupa = LupaLaboratorio.tiene(
                actividad.id,
                nivelActual?.id ?? 'facil',
              );
              return SizedBox(height: conLupa ? 620 : 360, child: inspector);
            }
            return inspector;
          }

          if (esPortePlanta) {
            final inspector = _InspectorPorteBotanico(
              reto: reto,
              nivel: nivelActual?.id ?? 'facil',
              opciones: opciones,
              retosNivel: retosNivel,
              organosColocados: organosColocados,
              sitioElegido: sitioElegido,
              lugarAcertado: lugarAcertado,
              bloqueado: lugarAcertado && !retoCompleto,
              onElegirSitio: onSoltar,
              onSeleccionarReto: onSeleccionarReto,
            );
            if (usarAlturaFija) {
              return SizedBox(height: 360, child: inspector);
            }
            return inspector;
          }

          if (esCuerpo) {
            final tablero = _TableroCuerpoHerbario(
              opciones: opciones,
              retosNivel: retosNivel,
              organosColocados: organosColocados,
              organoActual: reto.id,
              misterio: misterio,
              sitioElegido: sitioElegido,
              lugarAcertado: lugarAcertado,
              bloqueado: lugarAcertado && !retoCompleto,
              onElegirSitio: onSoltar,
              onSeleccionarOrgano: onSeleccionarReto,
            );
            if (usarAlturaFija) {
              return SizedBox(height: 330, child: tablero);
            }
            return tablero;
          }

          Widget rejillaSitios() {
            if (usarAlturaFija) {
              final filas = (opciones.length / 2).ceil();
              final alturaGrid = filas * 96.0 + (filas - 1) * 10.0;
              return SizedBox(
                height: alturaGrid,
                child: GridView.count(
                  crossAxisCount: 2,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: (outerConstraints.maxWidth - 42) / 2 / 96.0,
                  children: [
                    for (final opcion in opciones)
                      _Sitio(
                        opcion: opcion,
                        elegido: sitioElegido == opcion.id,
                        acierto: lugarAcertado && sitioElegido == opcion.id,
                        criatura: reto.id,
                        onElegir: () => onSoltar(opcion.id),
                      ),
                  ],
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                const separacion = 10.0;
                final columnas =
                    constraints.maxWidth > 520 && opciones.length >= 4 ? 3 : 2;
                final filas = (opciones.length / columnas).ceil();
                final ancho =
                    (constraints.maxWidth - separacion * (columnas - 1)) /
                    columnas;
                final alto =
                    (constraints.maxHeight - separacion * (filas - 1)) / filas;
                return GridView.count(
                  crossAxisCount: columnas,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: separacion,
                  crossAxisSpacing: separacion,
                  childAspectRatio: (ancho / alto).clamp(0.6, 4.5),
                  children: [
                    for (final opcion in opciones)
                      _Sitio(
                        opcion: opcion,
                        elegido: sitioElegido == opcion.id,
                        acierto: lugarAcertado && sitioElegido == opcion.id,
                        criatura: reto.id,
                        onElegir: () => onSoltar(opcion.id),
                      ),
                  ],
                );
              },
            );
          }

          if (actividad.id == 'plato' && nivelActual?.id != 'dificil') {
            final bandejaPlato = BandejaPlato(
              nivel: nivelActual?.id ?? 'facil',
              retos: retosNivel,
              resueltos: organosColocados,
            );
            if (usarAlturaFija) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [bandejaPlato, rejillaSitios()],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bandejaPlato,
                Expanded(child: rejillaSitios()),
              ],
            );
          }

          return rejillaSitios();
        }

        final burbujaWidget = AnuncioPaso(
          anunciar: resultado?.acierto == false,
          child: Burbuja(
            quien: actividad.quien,
            frase: resultado?.frase ?? fraseInicial,
            gesto: resultado?.gesto ?? 'hola',
            compacta: compacto,
          ),
        );

        Widget botoneraPie(double alturaBoton) {
          if (onOtraVez != null) {
            return Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('otra-vez-lugar'),
                    onPressed: onOtraVez,
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(alturaBoton),
                    ),
                    child: const Texto('Otra vez'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const Key('boton-pie-lugar'),
                    onPressed: onPie,
                    style: FilledButton.styleFrom(
                      backgroundColor: context.coloresNaturales.superficie(
                        const Color(0xFF16A34A),
                      ),
                      minimumSize: Size.fromHeight(alturaBoton),
                    ),
                    child: Texto(pie!),
                  ),
                ),
              ],
            );
          }
          return FilledButton.icon(
            key: const Key('boton-pie-lugar'),
            onPressed: onPie,
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            style: FilledButton.styleFrom(
              backgroundColor: context.coloresNaturales.superficie(
                const Color(0xFF16A34A),
              ),
              minimumSize: Size.fromHeight(alturaBoton),
            ),
            label: Texto(pie!),
          );
        }

        if (pantallaBaja) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CabeceraNivel(
                  nivel: nivelActual,
                  curso: curso,
                  onCambiarNivel: onSalirNivel,
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ProgresoPaso(
                    child: LinearProgressIndicator(
                      value: progresoValor.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: context.coloresNaturales.superficie(
                        const Color(0xFFE5DFCF),
                      ),
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF2ECC71),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                cabeceraReto(),
                const SizedBox(height: 10),
                zonaCentral(usarAlturaFija: true),
                const SizedBox(height: 8),
                burbujaWidget,
                if (pie != null) ...[
                  const SizedBox(height: 8),
                  botoneraPie(50),
                ],
              ],
            ),
          );
        }

        Widget centro() {
          if (minimoCentro > 0) {
            return LayoutBuilder(
              builder: (context, r) {
                if (r.maxHeight >= minimoCentro) {
                  return zonaCentral(usarAlturaFija: false);
                }
                // Si no llega a su alto mínimo, el centro se encoge (hasta
                // escalaMinimaCentro) y solo se desplaza si ni así cabe.
                final escala = math.max(
                  escalaMinimaCentro,
                  r.maxHeight / minimoCentro,
                );
                final encogido = SizedBox(
                  width: r.maxWidth,
                  height: minimoCentro * escala,
                  child: FittedBox(
                    child: SizedBox(
                      width: r.maxWidth / escala,
                      height: minimoCentro,
                      child: zonaCentral(usarAlturaFija: false),
                    ),
                  ),
                );
                if (minimoCentro * escala <= r.maxHeight + .5) return encogido;
                return SingleChildScrollView(
                  key: const Key('centro-juego'),
                  child: encogido,
                );
              },
            );
          }
          if (centroConDesplazamiento && !adaptacionVisible) {
            return LayoutBuilder(
              builder: (context, r) => SingleChildScrollView(
                key: const Key('centro-juego'),
                child: CentroAjustable(
                  altoDisponible: r.maxHeight,
                  builder: (context, _, _) => zonaCentral(usarAlturaFija: true),
                ),
              ),
            );
          }
          return zonaCentral(usarAlturaFija: false);
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CabeceraNivel(
                nivel: nivelActual,
                curso: curso,
                onCambiarNivel: onSalirNivel,
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ProgresoPaso(
                  child: LinearProgressIndicator(
                    value: progresoValor.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: context.coloresNaturales.superficie(
                      const Color(0xFFE5DFCF),
                    ),
                    color: context.coloresNaturales.contenido(
                      const Color(0xFF2ECC71),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              cabeceraReto(),
              const SizedBox(height: 6),
              Expanded(child: centro()),
              const SizedBox(height: 6),
              burbujaWidget,
              if (pie != null) ...[const SizedBox(height: 6), botoneraPie(48)],
            ],
          ),
        );
      },
    );
  }
}

class _TableroCuerpoHerbario extends StatelessWidget {
  const _TableroCuerpoHerbario({
    required this.opciones,
    required this.retosNivel,
    required this.organosColocados,
    required this.organoActual,
    required this.sitioElegido,
    required this.lugarAcertado,
    required this.bloqueado,
    required this.onElegirSitio,
    this.onSeleccionarOrgano,
    this.misterio = false,
  });

  final List<Opcion> opciones;
  final List<Reto> retosNivel;
  final Set<String> organosColocados;
  final String organoActual;
  final bool misterio;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;
  final void Function(String sitio, {String? organoArrastrado}) onElegirSitio;
  final ValueChanged<String>? onSeleccionarOrgano;

  @override
  Widget build(BuildContext context) {
    final idsOrganos = [for (final r in retosNivel) r.id];

    return Container(
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFDFBF6)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFD6CBB5)),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(Color(0xFFD6CFC0)),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Lámina anatómica a ancho completo con zonas interactivas en el propio cuerpo
            Expanded(
              child: CuerpoHerbario(
                organosNivel: idsOrganos,
                colocados: organosColocados,
                zonaDestacada: sitioElegido,
                aciertoZona: lugarAcertado,
                opciones: opciones,
                bloqueado: bloqueado,
                onColocarEnZona: (zonaId, {organoArrastrado}) =>
                    onElegirSitio(zonaId, organoArrastrado: organoArrastrado),
              ),
            ),
            // Bandeja inferior de órganos arrastrables estilo Herbario
            Container(
              padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFF7F3E8).withValues(alpha: 0.96),
                ),
                border: Border(
                  top: BorderSide(
                    color: context.coloresNaturales.borde(Color(0xFFE2D9C5)),
                    width: 1.5,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Texto(
                        'BANDEJA DE ÓRGANOS · ARRÁSTRALOS AL CUERPO',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF5C4B3B),
                          ),
                        ),
                      ),
                      Texto(
                        '${organosColocados.length}/${retosNivel.length} en su sitio',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final r in retosNivel) ...[
                          _FichaMiniOrganoHerbario(
                            reto: r,
                            colocado: organosColocados.contains(r.id),
                            activo: r.id == organoActual,
                            bloqueado: bloqueado,
                            oculto: misterio &&
                                !organosColocados.contains(r.id) &&
                                !(r.id == organoActual && bloqueado),
                            numero: retosNivel.indexOf(r) + 1,
                            onTap: () => onSeleccionarOrgano?.call(r.id),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FichaMiniOrganoHerbario extends StatelessWidget {
  const _FichaMiniOrganoHerbario({
    required this.reto,
    required this.colocado,
    required this.activo,
    required this.bloqueado,
    this.onTap,
    this.oculto = false,
    this.numero = 1,
  });

  final Reto reto;
  final bool colocado;
  final bool activo;
  final bool bloqueado;

  /// En Difícil, sin nombre ni dibujo hasta ponerlo en su sitio.
  final bool oculto;
  final int numero;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badge = Material(
      color: context.coloresNaturales.superficie(Colors.transparent),
      child: InkWell(
        key: Key('pieza-cuerpo-${reto.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: (!colocado && !bloqueado) ? onTap : null,
        child: AnimatedContainer(
          duration: duracionSeleccionPaso(context),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(
              colocado
                  ? const Color(0xFFDCFCE7)
                  : (activo ? const Color(0xFFE0F2FE) : Colors.white),
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.coloresNaturales.borde(
                colocado
                    ? const Color(0xFF22C55E)
                    : (activo
                          ? const Color(0xFF0284C7)
                          : const Color(0xFFCBD5E1)),
              ),
              width: activo ? 2.2 : 1.4,
            ),
            boxShadow: activo && !colocado
                ? [
                    BoxShadow(
                      color: context.coloresNaturales.sombra(Color(0x330284C7)),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              oculto
                  ? const _OrganoMisterio(tamano: 24)
                  : IconoOrgano(id: reto.id, size: 24),
              const SizedBox(width: 5),
              Texto(
                oculto ? 'Pieza $numero' : reto.nombre,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    colocado
                        ? const Color(0xFF166534)
                        : (activo
                              ? const Color(0xFF0369A1)
                              : const Color(0xFF334155)),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              if (colocado)
                Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: context.coloresNaturales.contenido(Color(0xFF16A34A)),
                )
              else
                Icon(
                  Icons.open_with_rounded,
                  size: 13,
                  color: context.coloresNaturales.contenido(
                    activo ? const Color(0xFF0284C7) : const Color(0xFF94A3B8),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (colocado || bloqueado) {
      return AsentamientoPaso(confirmado: colocado, child: badge);
    }
    return Draggable<String>(
      data: reto.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: onTap,
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(
              Colors.white.withValues(alpha: 0.96),
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFF0284C7)),
              width: 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: context.coloresNaturales.sombra(Color(0x330F172A)),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              oculto
                  ? const _OrganoMisterio(tamano: 40)
                  : IconoOrgano(id: reto.id, size: 40),
              const SizedBox(width: 6),
              Texto(
                oculto ? 'Pieza $numero' : reto.nombre,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: badge),
      child: badge,
    );
  }
}

class _Sitio extends StatelessWidget {
  const _Sitio({
    required this.opcion,
    required this.elegido,
    required this.acierto,
    required this.criatura,
    required this.onElegir,
  });

  final Opcion opcion;
  final bool elegido;
  final bool acierto;
  final String criatura;
  final VoidCallback onElegir;

  @override
  Widget build(BuildContext context) {
    final colorFondo = _colorSitio(opcion.id);
    final colorBorde = elegido
        ? (acierto ? EstilosJuego.acierto : EstilosJuego.fallo)
        : _bordeSitio(opcion.id);
    final subtitulo = _subtituloSitio(opcion.id);

    return DragTarget<String>(
      onAcceptWithDetails: (_) => onElegir(),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return AsentamientoPaso(
          confirmado: acierto,
          child: TarjetaJuego(
            fondo: context.coloresNaturales.superficie(colorFondo),
            borde: context.coloresNaturales.borde(
              encima ? EstilosJuego.acierto : colorBorde,
            ),
            sombra: context.coloresNaturales.sombra(
              colorBorde.withValues(alpha: .55),
            ),
            destacada: encima || elegido,
            claveAccion: Key('sitio-${opcion.id}'),
            onTap: onElegir,
            // El contenido crece con la tarjeta: en un móvil vertical las
            // tarjetas son grandes y el dibujo no debe quedarse diminuto.
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -.35),
                  radius: .9,
                  colors: [
                    Colors.white.withValues(
                      alpha: context.coloresNaturales.oscuro ? .06 : .55,
                    ),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: LayoutBuilder(
                  builder: (context, medidas) {
                    final lado = medidas.hasBoundedHeight
                        ? math.min(medidas.maxWidth * .62, medidas.maxHeight * .46)
                              .clamp(44.0, 120.0)
                        : 62.0;
                    return Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: math.max(medidas.maxWidth, 110),
                          child: _ContenidoSitio(
                            opcion: opcion,
                            elegido: elegido,
                            acierto: acierto,
                            criatura: criatura,
                            subtitulo: subtitulo,
                            lado: lado,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContenidoSitio extends StatelessWidget {
  const _ContenidoSitio({
    required this.opcion,
    required this.elegido,
    required this.acierto,
    required this.criatura,
    required this.subtitulo,
    required this.lado,
  });

  final Opcion opcion;
  final bool elegido;
  final bool acierto;
  final String criatura;
  final String? subtitulo;

  /// Tamaño del dibujo, según el espacio de la tarjeta.
  final double lado;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (elegido)
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Miniatura(id: criatura, tamano: lado * .9),
              if (acierto)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colores.superficie(Colors.white),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: colores.contenido(const Color(0xFF16A34A)),
                      size: 22,
                    ),
                  ),
                ),
            ],
          )
        else if (!opcionSinDibujo(opcion.id))
          SizedBox.square(
            dimension: lado,
            child: FittedBox(child: IconoSitio(id: opcion.id)),
          ),
        const SizedBox(height: 6),
        Texto(
          opcion.nombre,
          maxLines: 3,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: opcionSinDibujo(opcion.id) && !elegido ? 19 : 16,
            height: 1.15,
            color: colores.contenido(const Color(0xFF1E293B)),
          ),
        ),
        if (subtitulo case final texto?) ...[
          const SizedBox(height: 3),
          Texto(
            texto,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
              color: colores.contenido(const Color(0xFF475569)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Un órgano que aún no se ha descubierto: una silueta con interrogación.
class _OrganoMisterio extends StatelessWidget {
  const _OrganoMisterio({required this.tamano});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      width: tamano,
      height: tamano,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colores.superficie(const Color(0xFFEDE9FE)),
        border: Border.all(
          color: colores.borde(const Color(0xFF8B5CF6)),
          width: tamano > 30 ? 2.2 : 1.4,
        ),
      ),
      child: Text(
        '?',
        style: TextStyle(
          fontSize: tamano * .55,
          height: 1,
          fontWeight: FontWeight.w900,
          color: colores.contenido(const Color(0xFF6D28D9)),
        ),
      ),
    );
  }
}

/// El cuerpo, solo para mirar, mientras se contesta la pregunta de un
/// órgano: con él ya puesto y resaltado.
class _CuerpoDePregunta extends StatelessWidget {
  const _CuerpoDePregunta({
    required this.organosNivel,
    required this.colocados,
    required this.organo,
    required this.zona,
  });

  final List<String> organosNivel;
  final Set<String> colocados;
  final String organo;
  final String zona;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: const Key('cuerpo-pregunta'),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFDFBF6)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colores.borde(const Color(0xFFD6CBB5)),
          width: 2.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: CuerpoHerbario(
          organosNivel: organosNivel,
          colocados: colocados,
          zonaDestacada: null,
          aciertoZona: true,
          bloqueado: true,
          etiquetas: false,
          resaltado: organo,
          enfoque: zona,
        ),
      ),
    );
  }
}
