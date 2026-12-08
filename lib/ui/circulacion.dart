import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/circulacion.dart';
import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/reglas/circulacion.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_circulacion.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/pregunta_primero.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «El viaje de la sangre»: se escucha el corazón, se lleva un glóbulo rojo
/// por el circuito y se sigue a la sangre por los órganos que trabajan en
/// equipo para la nutrición.
class CirculacionPage extends StatefulWidget {
  const CirculacionPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<CirculacionPage> createState() => _CirculacionPageState();
}

/// Cómo se dibuja y se nombra cada sustancia.
const _simbolos = {
  'o2': ('O₂', Color(0xFF0284C7), Icons.air_rounded),
  'co2': ('CO₂', Color(0xFF64748B), Icons.cloud_rounded),
  'nutrientes': ('', Color(0xFFD97706), Icons.grain_rounded),
  'desechos': ('', Color(0xFF65A30D), Icons.blur_on_rounded),
};

const _nombresLatido = {
  'lento': 'Despacio',
  'normal': 'Normal',
  'rapido': 'Muy deprisa',
};

const _escenasActividad = {
  'dormir': (Icons.bedtime_rounded, 'Durmiendo', Color(0xFF6366F1)),
  'andar': (Icons.directions_walk_rounded, 'Andando', Color(0xFF0D9488)),
  'correr': (Icons.directions_run_rounded, 'Corriendo', Color(0xFFEA580C)),
};

const _nombresZona = {
  'cabeza': 'Cabeza',
  'pecho': 'Pecho',
  'barriga': 'Barriga',
  'piernas': 'Piernas',
};

/// Lo que hay al otro lado de la pared en cada parada.
const _ladoOrgano = {
  'pulmones': 'Aire de los pulmones',
  'intestino': 'Comida digerida',
  'rinon': 'Riñón',
  'musculo': 'Músculo',
  'corazon': 'Corazón',
};

const _nombresLugar = {
  'corazon': 'Corazón',
  'pulmones': 'Pulmones',
  'musculo': 'Músculo',
  'intestino': 'Intestino delgado',
  'rinon': 'Riñón y vejiga',
};

class _CirculacionPageState extends State<CirculacionPage>
    with FeedbackAcierto<CirculacionPage>, TickerProviderStateMixin {
  PartidaSangre? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Lo que pasa al acertar (el viaje, el latido, el aire…), de 0 a 1.
  late final AnimationController _anim = AnimationController(vsync: this);

  /// Si se está viendo lo que pasa, antes de evaluar.
  bool _animando = false;

  /// Lo elegido mientras se anima.
  String? _eleccion;

  /// Lo que se ha desplazado con el dedo cada burbuja de una parada.
  final Map<String, double> _arrastres = {};

  /// Lo que se ha desplazado el diafragma con el dedo.
  double _dyDiafragma = 0;

  /// Los corazones laten unos segundos al aparecer, para oír su ritmo.
  late final AnimationController _pulso = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  final Map<String, List<Opcion>> _orden = {};

  Circulacion get _circulacion => widget.actividad.circulacion!;

  @override
  void dispose() {
    _anim.dispose();
    _pulso.dispose();
    super.dispose();
  }

  void _empezar(NivelSangre nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _anim.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSangre(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
      _animando = false;
      _eleccion = null;
      _orden.clear();
    });
  }

  void _registrarPasoPrecision(bool acierto) {
    final prog = Alcance.maybeOf(context)?.progreso;
    final baseCombo = prog?.comboActual ?? _comboActual;
    if (acierto) {
      final aLaPrimera = !_pistaEnPaso;
      final nuevoCombo = aLaPrimera ? baseCombo + 1 : 1;
      final ganadas = aLaPrimera
          ? (nuevoCombo >= 3 ? 3 : (nuevoCombo == 2 ? 2 : 1))
          : 1;
      setState(() {
        _comboActual = nuevoCombo;
        if (nuevoCombo > _mejorComboSesion) _mejorComboSesion = nuevoCombo;
        _semillasSesion += ganadas;
        _pistaEnPaso = false;
      });
      guardarPrecisionPaso(
        acierto: true,
        aLaPrimera: aLaPrimera,
        comboActual: nuevoCombo,
      );
    } else {
      setState(() {
        _comboActual = 0;
        _pistaEnPaso = true;
        _pistasSesion++;
      });
      guardarPrecisionPaso(acierto: false);
    }
  }

  /// Con el paso ya adquirido, hace la acción y reacciona al resultado.
  void _aplicar(PartidaSangre p, Resultado? Function(PartidaSangre p) accion) {
    Resultado? r;
    setState(() => r = accion(p));
    final resultado = r;
    if (resultado == null) {
      terminarIntentoConPista();
      return;
    }
    if (resultado.estado == 'parcial') {
      // Bien, pero falta algo más en la misma parada: todavía no es un paso.
      context.sonidoSeleccion();
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    if (!resultado.acierto) {
      terminarIntentoConPista();
      context.sonidoPista();
      return;
    }
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    confirmarPaso(
      alContinuar: () {
        p.siguiente();
        _anim.value = 0;
        _eleccion = null;
        _arrastres.clear();
        _dyDiafragma = 0;
        _escucharLatidos(p);
      },
    );
  }

  /// En los pasos de ritmo, los tres corazones laten unos segundos.
  void _escucharLatidos(PartidaSangre p) {
    if (p.paso.tipo != 'ritmo') return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _pulso.forward(from: 0).orCancel.catchError((_) {});
  }

  /// Evalúa sin animación (un fallo o un paso que no se anima).
  void _evaluar(Resultado? Function(PartidaSangre p) accion) {
    final p = _partida!;
    if (p.hecho || _animando || !iniciarPasoEvaluado()) return;
    _aplicar(p, accion);
  }

  /// Si es un acierto, primero se ve lo que pasa y después se evalúa; si no,
  /// Natu lo dice sin enseñar lo que pasaría.
  Future<void> _elegir(String opcion) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final paso = p.paso;
    final duracion = switch (paso.tipo) {
      'ruta' => const Duration(milliseconds: 1800),
      'diafragma' => const Duration(milliseconds: 2200),
      // Lo mismo que dura el latido al escucharlo, para que el corazón y el
      // niño sigan al mismo ritmo al elegir.
      'ritmo' => const Duration(seconds: 4),
      'buscar' => const Duration(milliseconds: 2000),
      _ => null,
    };
    if (opcion != paso.respuesta || duracion == null) {
      _evaluar((p) => p.responder(opcion));
      return;
    }
    // El niño de la escena sigue andando o corriendo igual mientras late.
    if (paso.tipo == 'ritmo' &&
        !_pulso.isAnimating &&
        !MediaQuery.disableAnimationsOf(context)) {
      _pulso.forward(from: 0).orCancel.catchError((_) {});
    }
    await _animarYAplicar(p, opcion, duracion, (p) => p.responder(opcion));
  }

  /// Pasa una sustancia al otro lado de la pared. Si con ella se completa
  /// la parada, se ve el intercambio antes de evaluar.
  Future<void> _mover(String sustancia) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final completa =
        p.cruza(sustancia) &&
        !p.movidas.contains(sustancia) &&
        p.movidas.length == p.paso.cruces - 1;
    if (!completa) {
      _evaluar((p) => p.mover(sustancia));
      return;
    }
    await _animarYAplicar(
      p,
      sustancia,
      const Duration(milliseconds: 2200),
      (p) => p.mover(sustancia),
    );
  }

  Future<void> _animarYAplicar(
    PartidaSangre p,
    String eleccion,
    Duration duracion,
    Resultado? Function(PartidaSangre p) accion,
  ) async {
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() {
      _animando = true;
      _eleccion = eleccion;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else {
      _anim.duration = duracion;
      await _anim.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _animando = false);
    _aplicar(p, accion);
  }

  Future<void> _guardar() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividad = widget.actividad;
    final nivel = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelJuego(actividad, nivel);
        if (mounted && identical(partida, _partida)) {
          setState(() => _guardado = true);
        }
        return true;
      } catch (_) {
        return false;
      } finally {
        if (mounted && identical(partida, _partida)) {
          setState(() => _guardando = false);
        }
      }
    });
    if (mounted && identical(partida, _partida)) {
      setState(() => _guardando = false);
    }
  }

  void _cambiarNivel() {
    ocultarAcierto();
    _anim.stop();
    setState(() {
      _partida = null;
      _animando = false;
      _eleccion = null;
    });
  }

  @override
  DatosFinJuego? construirFinJuego() {
    final p = _partida;
    if (p == null || !p.completa) return null;
    final nivel = p.nivel;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        _circulacion.niveles,
        nivel,
        (nivel) => nivel.nombre,
        _empezar,
      ),
      resumen: ResumenPrecisionFinal(
        semillasGanadas: _semillasSesion,
        mejorComboSesion: _mejorComboSesion,
        aciertosALaPrimera: aciertosALaPrimeraSesion,
        totalPasos: pasosSesion,
        sinPistas: _pistasSesion == 0,
      ),
      onRepetir: () => _empezar(nivel),
      onCambiarNivel: _cambiarNivel,
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _partida;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Texto(
          widget.actividad.titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          InsigniaPrecisionAppBar(
            combo: presentarCombo(_comboActual),
            discreta: true,
            semillasSesion: _semillasSesion,
          ),
        ],
      ),
      body: construirContenidoPaso(
        SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) => p == null
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _selector(),
                      ),
                    ),
                  )
                : _juego(p, math.min(constraints.maxWidth - 32, 720)),
          ),
        ),
      ),
    );
  }

  // --- Selector ---

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichas = {for (final f in alcance.catalogo.fichas) f.id: f.titulo};
    final colores = context.coloresNaturales;
    const iconos = {
      'facil': 'corazon',
      'medio': 'pulmones',
      'dificil': 'rinon',
    };
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase: widget.actividad.intro,
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _circulacion.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _circulacion.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFFFB7185),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFFBE123C),
                  ),
                  radio: 20,
                  onTap: () => _empezar(nivel),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Texto(
                                nivel.nombre,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            for (var s = 0; s <= i; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: colores.contenido(
                                  hecho
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                          ],
                        ),
                        Texto(
                          'Pensado para ${nivel.curso}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        EtiquetaRecomendado(nivelId: nivel.id),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            IconoLugarSangre(
                              lugar: iconos[nivel.id] ?? 'corazon',
                              tamano: 44,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Texto(nivel.resumen)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final fichaId in Progreso.fichasDeNivel(
                              widget.actividad.id,
                              nivel.id,
                            ))
                              Texto(
                                'Cromo: ${fichas[fichaId] ?? fichaId}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: colores.contenido(
                                    progreso.fichaDesbloqueada(fichaId)
                                        ? const Color(0xFF92400E)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (hecho) ...[
                          const SizedBox(height: 6),
                          Texto(
                            '✓ Nivel superado',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: colores.contenido(const Color(0xFF15803D)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // --- Partida ---

  Widget _juego(PartidaSangre p, double ancho) {
    final nivel = p.nivel;
    final paso = p.paso;
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('sangre-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('sangre-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Paradas del viaje'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? paso.pregunta,
            gesto: p.resultado?.gesto ?? 'pensando',
            compacta: true,
          ),
        ),
      ],
      centro: (context, _, alto) {
        _altoCentro = alto;
        return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        KeyedSubtree(
          key: ValueKey('sangre-paso-${paso.id}'),
          child: switch (paso.tipo) {
            'buscar' => _buscar(p, ancho),
            'ritmo' => _ritmo(p, ancho),
            'ruta' => _ruta(p, ancho),
            'parada' => _parada(p, ancho),
            'diafragma' => _diafragma(p, ancho),
            'aparato' => _aparato(p, ancho),
            _ => _pregunta(p, ancho),
          },
        ),
        ],
      );
      },
      abajo: const [],
    );
  }

  double get _t => _animando ? _anim.value : 0;

  Widget _animado(Widget Function() constructor) => AnimatedBuilder(
    animation: Listenable.merge([_anim, _pulso]),
    builder: (context, _) => constructor(),
  );

  Color _bordeOpcion(PartidaSangre p, String id, Color normal) {
    final colores = context.coloresNaturales;
    if (p.ultimaEleccion == id && p.resultado?.estado == 'mal') {
      return colores.borde(EstilosJuego.fallo);
    }
    if ((p.hecho || _animando) && (_eleccion ?? p.ultimaEleccion) == id) {
      return colores.borde(EstilosJuego.acierto);
    }
    return colores.borde(normal);
  }

  Widget _instruccion(String texto) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Texto(
      texto,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall,
    ),
  );

  // Fácil: el fonendo.

  Widget _buscar(PartidaSangre p, double ancho) {
    final alto = math.min(ancho * aspectoEscenaLinterna * .8, 440.0);
    final anchoDibujo = alto / aspectoEscenaLinterna;
    final zona = _eleccion ?? p.ultimaEleccion;
    return Column(
      children: [
        _instruccion('Toca el cuerpo para poner el fonendo.'),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: anchoDibujo,
              height: alto,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: PintorNinoFonendo()),
                  ),
                  Positioned.fill(
                    child: _animado(
                      () => CustomPaint(
                        painter: PintorFonendo(
                          zona: zona,
                          corazon: _animando || p.hecho,
                          fase: _t,
                        ),
                      ),
                    ),
                  ),
                  for (final MapEntry(key: id, value: caja)
                      in PintorFonendo.cajas.entries)
                    Positioned(
                      left: caja.left / 300 * anchoDibujo,
                      top: caja.top / 400 * alto,
                      width: caja.width / 300 * anchoDibujo,
                      height: caja.height / 400 * alto,
                      child: Semantics(
                        button: true,
                        label: context.traducir(_nombresZona[id]!),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: Key('zona-$id'),
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _elegir(id),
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
    );
  }

  // Fácil: el ritmo.

  Widget _ritmo(PartidaSangre p, double ancho) {
    final (icono, nombre, color) = _escenasActividad[p.paso.actividad]!;
    final colores = context.coloresNaturales;
    final estrecha = ancho < 420;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colores.superficie(color.withValues(alpha: .1)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colores.borde(color), width: 3),
          ),
          child: Column(
            children: [
              // La escena de lo que se está haciendo; el niño se mueve
              // mientras se escuchan los latidos.
              AspectRatio(
                aspectRatio: 200 / 80,
                child: _animado(
                  () => CustomPaint(
                    painter: PintorEscenaActividad(
                      actividad: p.paso.actividad,
                      fase: _pulso.value,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icono, size: 26, color: colores.contenido(color)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Texto(
                      nombre,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: colores.contenido(color),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _instruccion('¿Cuál es su latido? Toca uno.'),
        Center(
          child: TextButton.icon(
            key: const Key('latidos-escuchar'),
            onPressed: p.hecho || _animando
                ? null
                : () {
                    context.sonidoSeleccion();
                    _pulso.forward(from: 0).orCancel.catchError((_) {});
                  },
            icon: const Icon(Icons.hearing_rounded),
            label: const Texto('Escuchar otra vez'),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, id) in latidosCorazon.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  button: true,
                  label: context.traducir(_nombresLatido[id]!),
                  child: TarjetaJuego(
                    claveAccion: Key('latido-$id'),
                    borde: _bordeOpcion(p, id, const Color(0xFFFDA4AF)),
                    destacada: (_eleccion ?? p.ultimaEleccion) == id,
                    onTap: p.hecho ? null : () => _elegir(id),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: _animado(
                              () => CustomPaint(
                                painter: PintorLatido(
                                  golpes: golpesLatido[id]!,
                                  fase: _eleccion == id
                                      ? _t
                                      : (_animando ? 0 : _pulso.value),
                                ),
                              ),
                            ),
                          ),
                          Texto(
                            _nombresLatido[id]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: estrecha ? 13 : 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Medio: el circuito.

  /// Cuánto oxígeno lleva el glóbulo rojo (0 o 1). Mientras cruza el
  /// oxígeno, ya se pinta como quedará.
  double _oxigeno(PartidaSangre p) {
    final lleva = p.conOxigeno;
    if (_animando && _eleccion == 'o2') return lleva ? 0 : 1;
    return lleva ? 1 : 0;
  }

  /// El glóbulo rojo cambia de color poco a poco.
  Widget _colorSangre(
    PartidaSangre p,
    Widget Function(double oxigeno) constructor,
  ) => TweenAnimationBuilder<double>(
    tween: Tween(end: _oxigeno(p)),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    builder: (context, oxigeno, _) => constructor(oxigeno),
  );

  /// Alto de la franja del juego, para que el mapa quepa con sus botones.
  double? _altoCentro;

  Widget _ruta(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final alto = _altoCentro;
    final lado = math.min(
      math.min(ancho, 380.0),
      alto == null ? 380.0 : math.max(240.0, (alto - 130) / 1.1),
    );
    final s = lado / 100;
    final quieto = !_animando && !p.hecho;
    // El glóbulo descansa junto al sitio donde está, sobre el propio mapa.
    final globulo = math.max(16 * s, 48.0);
    final junto =
        (sitiosCircuito[p.lugar]! + const Offset(9, -6)) * s -
        Offset(globulo / 2, globulo / 2);
    final destino = 30 * s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: lado,
            height: lado * 1.1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: _animado(
                    () => CustomPaint(
                      painter: PintorCircuito(
                        lugar: _animando ? paso.desde : p.lugar,
                        destino: _animando ? _eleccion : null,
                        t: _t,
                        oxigeno: _oxigeno(p),
                        conGlobulo: !quieto,
                      ),
                    ),
                  ),
                ),
                // Cada destino del mapa recibe el glóbulo y se puede tocar.
                for (final o in paso.opciones)
                  Positioned(
                    left: sitiosCircuito[o.id]!.dx * s - destino / 2,
                    top: sitiosCircuito[o.id]!.dy * s - destino / 2,
                    width: destino,
                    height: destino,
                    child: _destinoMapa(p, o),
                  ),
                if (quieto)
                  Positioned(
                    left: junto.dx,
                    top: junto.dy,
                    child: _globuloArrastrable(p, globulo),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _instruccion('Arrastra el glóbulo rojo por el mapa o toca adónde va.'),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final (i, o) in paso.opciones.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (d) => d.data == 'globulo',
                  onAcceptWithDetails: (_) => _elegir(o.id),
                  builder: (context, candidatos, _) => TarjetaJuego(
                    claveAccion: Key('ruta-${o.id}'),
                    borde: _bordeOpcion(p, o.id, const Color(0xFFFDA4AF)),
                    destacada: candidatos.isNotEmpty,
                    onTap: p.hecho ? null : () => _elegir(o.id),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          IconoLugarSangre(lugar: o.id, tamano: 40),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Texto(
                              o.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Un sitio del mapa al que puede ir el glóbulo: un aro que se ilumina al
  /// acercarlo y que también se toca.
  Widget _destinoMapa(PartidaSangre p, Opcion o) {
    final reducido = MediaQuery.disableAnimationsOf(context);
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data == 'globulo',
      onAcceptWithDetails: (_) => _elegir(o.id),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        final fallo = p.ultimaEleccion == o.id && p.resultado?.estado == 'mal';
        return Semantics(
          button: true,
          label: context.traducir(o.nombre),
          child: GestureDetector(
            key: Key('mapa-${o.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: p.hecho || _animando ? null : () => _elegir(o.id),
            child: AnimatedContainer(
              duration: reducido
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: encima
                    ? const Color(0xFFFDE047).withValues(alpha: .35)
                    : Colors.transparent,
                border: Border.all(
                  color: fallo
                      ? const Color(0xFFDC2626)
                      : encima
                      ? const Color(0xFFF59E0B)
                      : Colors.white.withValues(alpha: .9),
                  width: encima ? 4 : 2.5,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _globuloArrastrable(PartidaSangre p, double tamano) {
    Widget globulo(double t) => SizedBox.square(
      dimension: t,
      child: CustomPaint(painter: _PintorGlobulo(oxigeno: _oxigeno(p))),
    );
    return Semantics(
      label: context.traducir('Glóbulo rojo'),
      child: Draggable<String>(
        key: const ValueKey('globulo'),
        data: 'globulo',
        maxSimultaneousDrags: p.hecho || _animando ? 0 : 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: context.sonidoSeleccion,
        feedback: Transform.translate(
          offset: Offset(-tamano * .6, -tamano * .6),
          child: globulo(tamano * 1.2),
        ),
        childWhenDragging: Opacity(opacity: .3, child: globulo(tamano)),
        child: globulo(tamano),
      ),
    );
  }

  // Paradas: el intercambio a través de la pared.

  /// Si una sustancia se ve en la sangre (mientras cruza, ya en su destino).
  bool _enSangre(PartidaSangre p, String id) {
    final ahora = p.carga.contains(id);
    return _animando && _eleccion == id ? !ahora : ahora;
  }

  Widget _parada(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final alto = math.min(ancho * .95, 380.0);
    const tam = 84.0;
    final visibles = [
      for (final s in p.nivel.sustancias)
        if (p.carga.contains(s.id) || p.enOrgano.contains(s.id)) s,
    ];
    final arriba = [
      for (final s in visibles)
        if (!_enSangre(p, s.id)) s.id,
    ];
    final abajo = [
      for (final s in visibles)
        if (_enSangre(p, s.id)) s.id,
    ];
    Offset sitio(String id) {
      final fila = abajo.contains(id) ? abajo : arriba;
      final x = (fila.indexOf(id) + .5) / fila.length * ancho - tam / 2;
      final y = abajo.contains(id) ? alto * .56 : alto * .1;
      return Offset(x, y);
    }

    final colores = context.coloresNaturales;
    Widget rotulo(String texto, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white.withValues(alpha: .85)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Texto(
        texto,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 13,
          color: colores.contenido(color),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            key: const ValueKey('pared-intercambio'),
            width: ancho,
            height: alto,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _colorSangre(
                    p,
                    (oxigeno) => _animado(
                      () => CustomPaint(
                        painter: PintorIntercambio(
                          lugar: paso.lugar,
                          oxigeno: oxigeno,
                          t: _t,
                          vejiga: paso.lugar == 'rinon'
                              ? (p.hecho ? 1 : (_animando ? _anim.value : .1))
                              : 0,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 8,
                  child: rotulo(
                    _ladoOrgano[paso.lugar]!,
                    const Color(0xFF9D174D),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 8,
                  child: rotulo('Sangre', const Color(0xFFBE123C)),
                ),
                for (final s in visibles)
                  AnimatedPositioned(
                    key: ValueKey('burbuja-${s.id}'),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 500),
                    curve: Curves.easeInOutCubic,
                    left: sitio(s.id).dx,
                    top: sitio(s.id).dy,
                    width: tam,
                    child: _burbuja(p, s, enSangre: _enSangre(p, s.id)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        _instruccion('Toca lo que cruza la pared, o deslízalo al otro lado.'),
      ],
    );
  }

  /// Una sustancia: se toca o se desliza hacia el otro lado de la pared.
  Widget _burbuja(PartidaSangre p, Opcion s, {required bool enSangre}) {
    final (simbolo, color, _) = _simbolos[s.id]!;
    final colores = context.coloresNaturales;
    final fallo = p.ultimaEleccion == s.id && p.resultado?.estado == 'mal';
    final cruzada =
        p.movidas.contains(s.id) || (_animando && _eleccion == s.id);
    final libre = !p.hecho && !_animando && !cruzada;
    final dy = _arrastres[s.id] ?? 0;
    return Semantics(
      button: libre,
      label: context.traducir(s.nombre),
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('carga-${s.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: libre ? () => _mover(s.id) : null,
        onVerticalDragUpdate: libre
            ? (d) => setState(
                () => _arrastres[s.id] = (dy + d.delta.dy).clamp(-90.0, 90.0),
              )
            : null,
        onVerticalDragEnd: libre
            ? (_) {
                final hacia = _arrastres[s.id] ?? 0;
                setState(() => _arrastres.remove(s.id));
                // Hacia abajo entra en la sangre; hacia arriba sale de ella.
                if (enSangre ? hacia < -36 : hacia > 36) _mover(s.id);
              }
            : null,
        onVerticalDragCancel: () => setState(() => _arrastres.remove(s.id)),
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colores.superficie(
                    Color.lerp(Colors.white, color, .22)!,
                  ),
                  border: Border.all(
                    color: colores.borde(
                      fallo
                          ? EstilosJuego.fallo
                          : cruzada
                          ? EstilosJuego.acierto
                          : color,
                    ),
                    width: fallo || cruzada ? 4 : 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colores.sombra(color.withValues(alpha: .35)),
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 26,
                      child: CustomPaint(painter: PintorSustancia(s.id)),
                    ),
                    if (simbolo.isNotEmpty)
                      Text(
                        simbolo,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          height: 1,
                          color: colores.contenido(color),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Texto(
                s.nombre,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Medio: respirar moviendo el diafragma.

  Widget _diafragma(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final inspirar = paso.fase == 'inspirar';
    final lado = math.min(ancho * .8, 320.0);
    double llenado() {
      final antes = inspirar ? 0.0 : 1.0;
      final despues = inspirar ? 1.0 : 0.0;
      if (p.hecho) return despues;
      if (_animando) return antes + (despues - antes) * _anim.value;
      return antes;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            key: const ValueKey('pecho-diafragma'),
            // El diafragma sigue al dedo; al soltarlo, se evalúa hacia dónde.
            onVerticalDragUpdate: p.hecho || _animando
                ? null
                : (d) => setState(
                    () => _dyDiafragma = (_dyDiafragma + d.delta.dy).clamp(
                      -lado * .12,
                      lado * .12,
                    ),
                  ),
            onVerticalDragEnd: p.hecho || _animando
                ? null
                : (_) {
                    final dy = _dyDiafragma;
                    setState(() => _dyDiafragma = 0);
                    if (dy.abs() >= lado * .05) {
                      _elegir(dy > 0 ? 'abajo' : 'arriba');
                    }
                  },
            onVerticalDragCancel: () => setState(() => _dyDiafragma = 0),
            child: SizedBox(
              width: lado,
              height: lado * 1.05,
              child: _animado(
                () => CustomPaint(
                  painter: PintorDiafragma(
                    llenado: llenado(),
                    aire: _animando ? (inspirar ? 1 : -1) : 0,
                    desplazamiento: _dyDiafragma / lado,
                    asa: !p.hecho && !_animando,
                  ),
                ),
              ),
            ),
          ),
        ),
        _instruccion('Desliza el diafragma o toca una flecha.'),
        Row(
          children: [
            for (final (i, (id, icono, nombre)) in const [
              ('arriba', Icons.arrow_upward_rounded, 'Sube'),
              ('abajo', Icons.arrow_downward_rounded, 'Baja'),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: TarjetaJuego(
                  claveAccion: Key('diafragma-$id'),
                  borde: _bordeOpcion(p, id, const Color(0xFFE76F6F)),
                  onTap: p.hecho ? null : () => _elegir(id),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icono, size: 30),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Texto(
                            nombre,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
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
      ],
    );
  }

  // Difícil: los aparatos.

  Widget _aparato(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho * .8, 330.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Dónde está el órgano dentro del cuerpo.
        Center(
          child: SizedBox(
            key: const Key('sangre-dibujo-aparato'),
            width: lado,
            height: lado * .6,
            child: CustomPaint(
              painter: PintorReferenciaSangre('cuerpo-${paso.lugar}'),
            ),
          ),
        ),
        Texto(
          _nombresLugar[paso.lugar]!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 0,
          alignment: WrapAlignment.center,
          children: [
            for (final a in p.nivel.aparatos)
              SizedBox(
                width: (math.min(ancho, 560) - 8) / 2,
                child: TarjetaJuego(
                  claveAccion: Key('aparato-${a.id}'),
                  borde: _bordeOpcion(p, a.id, const Color(0xFFD6CFC0)),
                  onTap: p.hecho ? null : () => _elegir(a.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Texto(
                      a.nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // Preguntas.

  List<Opcion> _barajadas(PasoSangre paso) =>
      _orden[paso.id] ??= BarajadorOpciones.ordenRespuestas(
        opciones: paso.opciones,
        idDe: (o) => o.id,
      );

  /// La imagen de referencia de cada pregunta: lo que hay que mirar para
  /// pensarla, sin nada que delate la respuesta.
  String _referenciaPregunta(PasoSangre paso) => switch (paso.id) {
    'por-que-deprisa' => 'actividad-correr',
    'trabajo-corazon' => 'corazon-dentro',
    'sin-rinones' => 'riñones',
    'sudor' => 'sudor',
    _ when paso.lugar.isNotEmpty => 'cuerpo-${paso.lugar}',
    _ => 'corazon-dentro',
  };

  Widget _pregunta(PartidaSangre p, double ancho) => PreguntaPrimero(
    altoDisponible: _altoCentro,
    altoMinimo: 120,
    pregunta: _opcionesPregunta(p),
    dibujo: (context, alto) {
      // Apaisada (5:3), tan grande como deje el hueco.
      final a = math.min(math.min(ancho, 380.0), alto * 5 / 3);
      return Center(
        child: SizedBox(
          key: const Key('sangre-dibujo-pregunta'),
          width: a,
          height: a * .6,
          child: CustomPaint(
            painter: PintorReferenciaSangre(_referenciaPregunta(p.paso)),
          ),
        ),
      );
    },
  );

  Widget _opcionesPregunta(PartidaSangre p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final o in _barajadas(p.paso))
        TarjetaJuego(
          claveAccion: Key('opcion-${o.id}'),
          borde: _bordeOpcion(p, o.id, const Color(0xFFD6CFC0)),
          onTap: p.hecho ? null : () => _elegir(o.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Texto(
              o.nombre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
    ],
  );
}

class _PintorGlobulo extends CustomPainter {
  const _PintorGlobulo({required this.oxigeno});

  final double oxigeno;

  @override
  void paint(Canvas canvas, Size size) => globuloRojo(
    canvas,
    size.center(Offset.zero),
    size.width * .42,
    colorSangre(oxigeno),
  );

  @override
  bool shouldRepaint(_PintorGlobulo old) => old.oxigeno != oxigeno;
}
