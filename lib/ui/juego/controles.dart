part of '../juego.dart';

class _Controles extends StatelessWidget {
  const _Controles({
    required this.actividad,
    required this.nivelActual,
    required this.curso,
    required this.controles,
    required this.valores,
    required this.etapaActual,
    required this.resultado,
    required this.baseCompletada,
    required this.frase,
    required this.mostrarPreguntaFinal,
    required this.preguntaFinal,
    required this.preguntaFinalElegida,
    required this.onSalirNivel,
    required this.onElegir,
    required this.onAvanzar,
    required this.onReiniciarBote,
    required this.onResponderFinal,
    required this.onCuriosidad,
    required this.onOtraVez,
    required this.onVolver,
  });

  final Actividad actividad;
  final NivelLugar? nivelActual;
  final String curso;
  final List<Control> controles;
  final Map<String, String> valores;
  final int etapaActual;
  final Resultado? resultado;
  final bool baseCompletada;
  final String? frase;
  final bool mostrarPreguntaFinal;
  final PreguntaExtra? preguntaFinal;
  final String? preguntaFinalElegida;
  final VoidCallback? onSalirNivel;
  final void Function(String control, String opcion) onElegir;
  final VoidCallback onAvanzar;
  final VoidCallback onReiniciarBote;
  final ValueChanged<String> onResponderFinal;
  final VoidCallback? onCuriosidad;
  final VoidCallback? onOtraVez;
  final VoidCallback onVolver;

  String _textoBotonAvance() {
    return switch (etapaActual) {
      1 => 'Pasar al Día 3 · Ver si sale raíz',
      2 => 'Pasar al Día 5 · Ver si sube el tallo',
      3 => 'Pasar al Día 7 · Ver abrir las hojas',
      _ =>
        valores['luz'] == 'poca'
            ? 'Terminar en oscuridad (o abre antes el sol)'
            : 'Completar experimento del Día 7',
    };
  }

  String _etiquetaProgreso(bool nivelCompletado) {
    if (nivelCompletado) return '✓ ¡Experimento de 7 días completado!';
    if (mostrarPreguntaFinal) return '✓ Día 7 alcanzado · Pregunta final';
    return switch (etapaActual) {
      1 => 'Día 1 de 7 · Siembra e hidratación',
      2 => 'Día 3 de 7 · La raíz absorbe agua',
      3 => 'Día 5 de 7 · El tallo busca la luz',
      _ => 'Día 7 de 7 · Primeras hojas',
    };
  }

  @override
  Widget build(BuildContext context) {
    final finalActual = preguntaFinal ?? nivelActual?.preguntaFinal;
    final nivelCompletado = onOtraVez != null;
    final progresoEtapa = baseCompletada
        ? 1.0
        : ((etapaActual - 1) / 3.0).clamp(0.08, 0.92);
    final estadoTerrario = resultado == null || resultado!.estado == 'falta'
        ? (etapaActual > 1
              ? (valores['luz'] == 'poca' && etapaActual >= 3
                    ? 'palida'
                    : 'brote')
              : 'esperando')
        : resultado!.estado;

    Control? buscarControl(String id) {
      for (final c in controles) {
        if (c.id == id) return c;
      }
      return null;
    }

    final controlSuelo = buscarControl('suelo');
    final controlAgua = buscarControl('agua');
    final controlLuz = buscarControl('luz');
    final controlTemperatura = buscarControl('temperatura');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CabeceraNivel(
                nivel: nivelActual,
                curso: curso,
                onCambiarNivel: onSalirNivel,
              ),
              _BarraProgreso(
                progreso: progresoEtapa,
                etiqueta: _etiquetaProgreso(nivelCompletado),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CabeceraTerrario(
                        sujeto: actividad.sujeto,
                        estado: estadoTerrario,
                        etapaActual: etapaActual,
                        agua: valores['agua'],
                        luz: valores['luz'],
                        suelo: valores['suelo'],
                        temperatura: valores['temperatura'],
                        baseCompletada: baseCompletada,
                        onAplicarHerramienta: onElegir,
                        onReiniciarBote:
                            (!baseCompletada &&
                                (valores.isNotEmpty || etapaActual > 1))
                            ? onReiniciarBote
                            : null,
                        onCuriosidad: baseCompletada ? onCuriosidad : null,
                      ),
                      const SizedBox(height: 10),
                      if (mostrarPreguntaFinal && finalActual != null)
                        _TarjetaPreguntaExtra(
                          etiquetaSuperior: '✓ Día 7 completado',
                          subtituloDerecho: '¡Pregunta extra!',
                          pregunta: finalActual,
                          elegida: preguntaFinalElegida,
                          prefijoKey: 'final-${actividad.id}',
                          onResponder: onResponderFinal,
                        )
                      else ...[
                        if (controlSuelo != null) ...[
                          _EstacionSustrato(
                            control: controlSuelo,
                            sueloElegido: valores['suelo'],
                            etapaActual: etapaActual,
                            onElegirSuelo: (id) => onElegir('suelo', id),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (controlAgua != null) ...[
                          _EstacionRiegoInteractiva(
                            control: controlAgua,
                            aguaElegida: valores['agua'],
                            etapaActual: etapaActual,
                            onElegirAgua: (id) => onElegir('agua', id),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (controlLuz != null) ...[
                          _EstacionVentanaLaboratorio(
                            control: controlLuz,
                            luzElegida: valores['luz'],
                            etapaActual: etapaActual,
                            onElegirLuz: (id) => onElegir('luz', id),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (controlTemperatura != null) ...[
                          _EstacionTermostatoLaboratorio(
                            control: controlTemperatura,
                            temperaturaElegida: valores['temperatura'],
                            onElegirTemperatura: (id) =>
                                onElegir('temperatura', id),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              if (frase != null) ...[
                const SizedBox(height: 6),
                Burbuja(
                  quien: actividad.quien,
                  frase: frase!,
                  gesto: resultado?.gesto ?? 'hola',
                ),
              ],
              if (!mostrarPreguntaFinal) ...[
                const SizedBox(height: 8),
                if (nivelCompletado)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('otra-vez'),
                          onPressed: onOtraVez,
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          label: const Texto('Otra vez'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('volver-controles'),
                          onPressed: onVolver,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          label: const Texto('Volver'),
                        ),
                      ),
                    ],
                  )
                else
                  FilledButton.icon(
                    key: const Key('avanzar'),
                    onPressed: onAvanzar,
                    icon: const Icon(Icons.fast_forward_rounded, size: 22),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    label: Texto(
                      _textoBotonAvance(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AccionHerramienta {
  const _AccionHerramienta({
    required this.controlId,
    required this.opcionId,
    required this.etiqueta,
    required this.icono,
    required this.color,
  });

  final String controlId;
  final String opcionId;
  final String etiqueta;
  final IconData icono;
  final Color color;
}

class _BarraProgreso extends StatelessWidget {
  const _BarraProgreso({required this.progreso, required this.etiqueta});

  final double progreso;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final porcentaje = progreso.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Texto(
                etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: context.coloresNaturales.contenido(Color(0xFF475569)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Texto(
              '${(porcentaje * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: context.coloresNaturales.contenido(Color(0xFF15803D)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: ProgresoPaso(
            child: LinearProgressIndicator(
              value: porcentaje,
              minHeight: 7,
              backgroundColor: context.coloresNaturales.superficie(
                const Color(0xFFE2E8F0),
              ),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF22C55E),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CabeceraTerrario extends StatefulWidget {
  const _CabeceraTerrario({
    required this.sujeto,
    required this.estado,
    required this.etapaActual,
    required this.agua,
    required this.luz,
    required this.suelo,
    required this.temperatura,
    required this.baseCompletada,
    required this.onAplicarHerramienta,
    required this.onReiniciarBote,
    required this.onCuriosidad,
  });

  final String sujeto;
  final String estado;
  final int etapaActual;
  final String? agua;
  final String? luz;
  final String? suelo;
  final String? temperatura;
  final bool baseCompletada;
  final void Function(String controlId, String opcionId) onAplicarHerramienta;
  final VoidCallback? onReiniciarBote;
  final VoidCallback? onCuriosidad;

  @override
  State<_CabeceraTerrario> createState() => _CabeceraTerrarioState();
}

class _CabeceraTerrarioState extends State<_CabeceraTerrario> {
  late int _etapaVista = widget.etapaActual;

  static const _fasesGerminacion = [
    (
      1,
      'Día 1 · Siembra',
      'La semilla bebe agua del bote, se hincha y despierta.',
    ),
    (
      2,
      'Día 3 · Raíz',
      'Se abre la cáscara y baja la primera raíz para sujetarse y beber agua.',
    ),
    (
      3,
      'Día 5 · Tallo',
      'El tallo sube hacia arriba usando el alimento guardado en la semilla.',
    ),
    (
      4,
      'Día 7 · Hojas',
      'Se abren las primeras hojas verdes que fabrican su propio alimento con la luz del sol.',
    ),
  ];

  @override
  void didUpdateWidget(covariant _CabeceraTerrario oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.etapaActual != oldWidget.etapaActual ||
        widget.baseCompletada != oldWidget.baseCompletada) {
      _etapaVista = widget.etapaActual;
    }
  }

  String _resumenSuelo() {
    return switch (widget.suelo) {
      'algodon' => '☁️ Algodón',
      'huerto' => '🌱 Tierra',
      'arena' => '🏖️ Arena',
      'piedras' => '🪨 Piedras',
      _ => 'Sin base',
    };
  }

  String _resumenAgua() {
    return switch (widget.agua) {
      'poca' => '🌵 Sin regar',
      'justa' => '💧 Riego suave',
      'mucha' => '🌊 Demasiada agua',
      _ => 'Sin regar',
    };
  }

  String _resumenLuz() {
    return switch (widget.luz) {
      'poca' => '🌙 A oscuras',
      'justa' => '☀️ Luz del sol',
      'excesiva' || 'mucha' => '🔥 Sol abrasador',
      _ => 'Sin elegir luz',
    };
  }

  @override
  Widget build(BuildContext context) {
    final maxEtapaDesbloqueada = widget.baseCompletada ? 4 : widget.etapaActual;
    final descripcionEtapa = _fasesGerminacion
        .firstWhere(
          (f) => f.$1 == _etapaVista,
          orElse: () => _fasesGerminacion.first,
        )
        .$3;

    return DragTarget<_AccionHerramienta>(
      key: const Key('maceta-terrario'),
      onAcceptWithDetails: (details) {
        final accion = details.data;
        widget.onAplicarHerramienta(accion.controlId, accion.opcionId);
      },
      builder: (context, candidatos, _) {
        final arrastrandoEncima = candidatos.isNotEmpty;
        final colorBorde = arrastrandoEncima
            ? const Color(0xFF0284C7)
            : widget.baseCompletada
            ? const Color(0xFF22C55E)
            : const Color(0xFFCBD5E1);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(
              arrastrandoEncima
                  ? const Color(0xFFF0F9FF)
                  : widget.baseCompletada
                  ? const Color(0xFFF0FDF4)
                  : Colors.white,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: context.coloresNaturales.borde(colorBorde),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: context.coloresNaturales.sombra(
                  colorBorde.withValues(alpha: 0.35),
                ),
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < _fasesGerminacion.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: InkWell(
                        key: Key(
                          'etapa-germinacion-${_fasesGerminacion[i].$1}',
                        ),
                        borderRadius: BorderRadius.circular(10),
                        onTap: _fasesGerminacion[i].$1 <= maxEtapaDesbloqueada
                            ? () {
                                context.sonidoSeleccion();
                                setState(
                                  () => _etapaVista = _fasesGerminacion[i].$1,
                                );
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              _etapaVista == _fasesGerminacion[i].$1
                                  ? const Color(0xFF15803D)
                                  : _fasesGerminacion[i].$1 <=
                                        maxEtapaDesbloqueada
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFF1F5F9),
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                _etapaVista == _fasesGerminacion[i].$1
                                    ? const Color(0xFF166534)
                                    : _fasesGerminacion[i].$1 <=
                                          maxEtapaDesbloqueada
                                    ? const Color(0xFF86EFAC)
                                    : const Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_fasesGerminacion[i].$1 >
                                  maxEtapaDesbloqueada) ...[
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 11,
                                  color: context.coloresNaturales.contenido(
                                    Color(0xFF94A3B8),
                                  ),
                                ),
                                const SizedBox(width: 2),
                              ],
                              Flexible(
                                child: Texto(
                                  _fasesGerminacion[i].$2,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: context.coloresNaturales.contenido(
                                      _etapaVista == _fasesGerminacion[i].$1
                                          ? Colors.white
                                          : _fasesGerminacion[i].$1 <=
                                                maxEtapaDesbloqueada
                                          ? const Color(0xFF166534)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 122,
                    height: 112,
                    child: Maceta(
                      estado: widget.estado,
                      agua: widget.agua,
                      luz: widget.luz,
                      suelo: widget.suelo,
                      temperatura: widget.temperatura,
                      etapa: _etapaVista,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Texto(
                                widget.sujeto.isEmpty
                                    ? 'Bote de germinación'
                                    : 'Bote: ${widget.sujeto}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  color: context.coloresNaturales.contenido(
                                    Color(0xFF1B3022),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.onReiniciarBote != null)
                              InkWell(
                                key: const Key('reiniciar-maceta'),
                                borderRadius: BorderRadius.circular(8),
                                onTap: widget.onReiniciarBote,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.restart_alt_rounded,
                                        size: 14,
                                        color: context.coloresNaturales
                                            .contenido(Color(0xFF64748B)),
                                      ),
                                      SizedBox(width: 2),
                                      Texto(
                                        'Reiniciar',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: context.coloresNaturales
                                              .contenido(Color(0xFF64748B)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Texto(
                          descripcionEtapa,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: context.coloresNaturales.contenido(
                              Color(0xFF334155),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            _InsigniaEstadoBote(texto: _resumenSuelo()),
                            _InsigniaEstadoBote(texto: _resumenAgua()),
                            _InsigniaEstadoBote(texto: _resumenLuz()),
                          ],
                        ),
                        if (widget.onCuriosidad != null) ...[
                          const SizedBox(height: 6),
                          InkWell(
                            key: const Key('curiosidad-germinacion'),
                            borderRadius: BorderRadius.circular(10),
                            onTap: widget.onCuriosidad,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: context.coloresNaturales.superficie(
                                  const Color(0xFFFEF3C7),
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: context.coloresNaturales.borde(
                                    const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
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
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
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
            ],
          ),
        );
      },
    );
  }
}

class _InsigniaEstadoBote extends StatelessWidget {
  const _InsigniaEstadoBote({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2E8F0)),
        ),
      ),
      child: Texto(
        texto,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: context.coloresNaturales.contenido(Color(0xFF475569)),
        ),
      ),
    );
  }
}

class _EstacionSustrato extends StatelessWidget {
  const _EstacionSustrato({
    required this.control,
    required this.sueloElegido,
    required this.etapaActual,
    required this.onElegirSuelo,
  });

  final Control control;
  final String? sueloElegido;
  final int etapaActual;
  final ValueChanged<String> onElegirSuelo;

  String _pistaSustrato(String id) {
    return switch (id) {
      'algodon' => 'Guarda el agua',
      'huerto' => 'Agua y nutrientes',
      'arena' => 'Escurre el agua',
      'piedras' => 'Duras y secas',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const colorPrincipal = Color(0xFF78350F);
    const colorFondo = Color(0xFFFEFCE8);
    return _ContenedorEstacion(
      icono: Icons.science_rounded,
      colorPrincipal: colorPrincipal,
      colorFondo: colorFondo,
      titulo: etapaActual == 1
          ? '1. ¿Dónde pones la semilla? (Toca o arrastra al bote)'
          : '1. Base del bote (puedes cambiarla si no guarda el agua)',
      subtitulo:
          'Elige un suelo esponjoso que mantenga la humedad alrededor de la semilla.',
      child: Row(
        children: [
          for (var i = 0; i < control.opciones.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _OpcionControl(
                key: Key('control-suelo-${control.opciones[i].id}'),
                controlId: 'suelo',
                opcionId: control.opciones[i].id,
                nombre: control.opciones[i].nombre,
                subtitulo: _pistaSustrato(control.opciones[i].id),
                colorAcento: colorPrincipal,
                colorFondo: colorFondo,
                elegido: sueloElegido == control.opciones[i].id,
                onTap: () => onElegirSuelo(control.opciones[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EstacionRiegoInteractiva extends StatelessWidget {
  const _EstacionRiegoInteractiva({
    required this.control,
    required this.aguaElegida,
    required this.etapaActual,
    required this.onElegirAgua,
  });

  final Control control;
  final String? aguaElegida;
  final int etapaActual;
  final ValueChanged<String> onElegirAgua;

  String _pistaAgua(String id) {
    return switch (id) {
      'poca' => 'Tierra seca',
      'justa' => 'Húmeda y con aire',
      'mucha' => 'Ahoga sin aire',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const colorAgua = Color(0xFF0284C7);
    const colorFondo = Color(0xFFF0F9FF);
    final dia = switch (etapaActual) {
      1 => 1,
      2 => 3,
      3 => 5,
      _ => 7,
    };

    return _ContenedorEstacion(
      icono: Icons.water_drop_rounded,
      colorPrincipal: colorAgua,
      colorFondo: colorFondo,
      titulo: '2. ¿Cuánta agua le echas en el Día $dia?',
      subtitulo: etapaActual == 1
          ? 'La semilla necesita humedad para despertar, pero también aire para respirar.'
          : '¡Al crecer la planta se bebió el agua! Elige «Riego suave» para regarla hoy.',
      child: Row(
        children: [
          for (var i = 0; i < control.opciones.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _OpcionControl(
                key: Key('control-agua-${control.opciones[i].id}'),
                controlId: 'agua',
                opcionId: control.opciones[i].id,
                nombre: control.opciones[i].nombre,
                subtitulo: _pistaAgua(control.opciones[i].id),
                colorAcento: colorAgua,
                colorFondo: colorFondo,
                elegido: aguaElegida == control.opciones[i].id,
                onTap: () => onElegirAgua(control.opciones[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EstacionVentanaLaboratorio extends StatelessWidget {
  const _EstacionVentanaLaboratorio({
    required this.control,
    required this.luzElegida,
    required this.etapaActual,
    required this.onElegirLuz,
  });

  final Control control;
  final String? luzElegida;
  final int etapaActual;
  final ValueChanged<String> onElegirLuz;

  String _pistaLuz(String id) {
    return switch (id) {
      'poca' => 'Sin luz del sol',
      'justa' => 'Luz suave ideal',
      'excesiva' || 'mucha' => 'Calienta y seca',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const colorLuz = Color(0xFFD97706);
    const colorFondo = Color(0xFFFFFBEB);
    return _ContenedorEstacion(
      icono: Icons.wb_sunny_rounded,
      colorPrincipal: colorLuz,
      colorFondo: colorFondo,
      titulo: '3. ¿Qué luz entra por la ventana?',
      subtitulo: etapaActual < 3
          ? 'Mientras está bajo tierra no usa la luz, pero cuando asome el tallo necesitará sol.'
          : '¡Ya tiene tallo! Con «Luz del sol» sus hojas serán verdes; a oscuras saldrán amarillas.',
      child: Row(
        children: [
          for (var i = 0; i < control.opciones.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _OpcionControl(
                key: Key('control-luz-${control.opciones[i].id}'),
                controlId: 'luz',
                opcionId: control.opciones[i].id,
                nombre: control.opciones[i].nombre,
                subtitulo: _pistaLuz(control.opciones[i].id),
                colorAcento: colorLuz,
                colorFondo: colorFondo,
                elegido: luzElegida == control.opciones[i].id,
                onTap: () => onElegirLuz(control.opciones[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EstacionTermostatoLaboratorio extends StatelessWidget {
  const _EstacionTermostatoLaboratorio({
    required this.control,
    required this.temperaturaElegida,
    required this.onElegirTemperatura,
  });

  final Control control;
  final String? temperaturaElegida;
  final ValueChanged<String> onElegirTemperatura;

  String _pistaTemperatura(String id) {
    return switch (id) {
      'fria' => 'Frío de nevera',
      'templada' => 'Templado ideal',
      'calor' => 'Seca la maceta',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const colorTemp = Color(0xFF0D9488);
    const colorFondo = Color(0xFFF0FDFA);
    return _ContenedorEstacion(
      icono: Icons.thermostat_rounded,
      colorPrincipal: colorTemp,
      colorFondo: colorFondo,
      titulo: '4. ¿Qué temperatura hace en el invernadero?',
      subtitulo:
          'Con mucho frío la semilla sigue dormida y con demasiado calor se seca el agua.',
      child: Row(
        children: [
          for (var i = 0; i < control.opciones.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _OpcionControl(
                key: Key('control-temperatura-${control.opciones[i].id}'),
                controlId: 'temperatura',
                opcionId: control.opciones[i].id,
                nombre: control.opciones[i].nombre,
                subtitulo: _pistaTemperatura(control.opciones[i].id),
                colorAcento: colorTemp,
                colorFondo: colorFondo,
                elegido: temperaturaElegida == control.opciones[i].id,
                onTap: () => onElegirTemperatura(control.opciones[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContenedorEstacion extends StatelessWidget {
  const _ContenedorEstacion({
    required this.icono,
    required this.colorPrincipal,
    required this.colorFondo,
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  final IconData icono;
  final Color colorPrincipal;
  final Color colorFondo;
  final String titulo;
  final String subtitulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(
            colorPrincipal.withValues(alpha: 0.4),
          ),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(
              colorPrincipal.withValues(alpha: 0.16),
            ),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(colorFondo),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: context.coloresNaturales.borde(
                      colorPrincipal.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: Icon(
                  icono,
                  size: 18,
                  color: context.coloresNaturales.contenido(colorPrincipal),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                        color: context.coloresNaturales.contenido(
                          colorPrincipal,
                        ),
                      ),
                    ),
                    Texto(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _InsigniaHerramientaArrastre extends StatelessWidget {
  const _InsigniaHerramientaArrastre({required this.accion});

  final _AccionHerramienta accion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(accion.color),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(
              Colors.black.withValues(alpha: 0.2),
            ),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            accion.icono,
            size: 18,
            color: context.coloresNaturales.contenido(Colors.white),
          ),
          const SizedBox(width: 6),
          Texto(
            accion.etiqueta,
            style: TextStyle(
              color: context.coloresNaturales.contenido(Colors.white),
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcionControl extends StatelessWidget {
  const _OpcionControl({
    super.key,
    required this.controlId,
    required this.opcionId,
    required this.nombre,
    this.subtitulo = '',
    required this.colorAcento,
    required this.colorFondo,
    required this.elegido,
    required this.onTap,
  });

  final String controlId;
  final String opcionId;
  final String nombre;
  final String subtitulo;
  final Color colorAcento;
  final Color colorFondo;
  final bool elegido;
  final VoidCallback onTap;

  IconData _iconoOpcion() {
    return switch ((controlId, opcionId)) {
      ('agua', 'poca') => Icons.water_drop_outlined,
      ('agua', 'justa') => Icons.water_drop_rounded,
      ('agua', 'mucha') => Icons.waves_rounded,
      ('luz', 'poca') => Icons.nightlight_round,
      ('luz', 'justa') => Icons.wb_sunny_rounded,
      ('luz', 'mucha') => Icons.wb_sunny_outlined,
      ('luz', 'excesiva') => Icons.flare_rounded,
      ('suelo', 'piedras') => Icons.grain_rounded,
      ('suelo', 'arena') => Icons.hourglass_bottom_rounded,
      ('suelo', 'algodon') => Icons.cloud_rounded,
      ('suelo', 'huerto') => Icons.spa_rounded,
      ('temperatura', 'fria') => Icons.ac_unit_rounded,
      ('temperatura', 'templada') => Icons.thermostat_rounded,
      ('temperatura', 'calor') => Icons.local_fire_department_rounded,
      _ => Icons.circle_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final icono = _iconoOpcion();
    final accion = _AccionHerramienta(
      controlId: controlId,
      opcionId: opcionId,
      etiqueta: nombre,
      icono: icono,
      color: colorAcento,
    );
    final tarjeta = Material(
      color: context.coloresNaturales.superficie(
        elegido ? colorAcento : colorFondo,
      ),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.coloresNaturales.borde(
                elegido ? colorAcento : colorAcento.withValues(alpha: 0.28),
              ),
              width: elegido ? 2 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icono,
                size: 18,
                color: context.coloresNaturales.contenido(
                  elegido ? Colors.white : colorAcento,
                ),
              ),
              const SizedBox(height: 2),
              Texto(
                nombre,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  color: context.coloresNaturales.contenido(
                    elegido ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ),
              if (subtitulo.isNotEmpty) ...[
                const SizedBox(height: 1),
                Texto(
                  subtitulo,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: context.coloresNaturales.contenido(
                      elegido
                          ? Colors.white.withValues(alpha: 0.9)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return LongPressDraggable<_AccionHerramienta>(
      data: accion,
      delay: const Duration(milliseconds: 180),
      onDragStarted: () {
        context.sonidoSeleccion();
        final scrollable = Scrollable.maybeOf(context);
        if (scrollable != null && scrollable.position.pixels > 0) {
          scrollable.position.animateTo(
            0.0,
            duration: duracionSeleccionPaso(context),
            curve: Curves.easeOutCubic,
          );
        }
      },
      onDragUpdate: (details) {
        if (details.globalPosition.dy < 280) {
          final scrollable = Scrollable.maybeOf(context);
          if (scrollable != null && scrollable.position.pixels > 0) {
            scrollable.position.jumpTo(
              (scrollable.position.pixels - 18).clamp(
                0.0,
                scrollable.position.maxScrollExtent,
              ),
            );
          }
        }
      },
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: _InsigniaHerramientaArrastre(accion: accion),
      ),
      childWhenDragging: Opacity(opacity: 0.45, child: tarjeta),
      child: tarjeta,
    );
  }
}
