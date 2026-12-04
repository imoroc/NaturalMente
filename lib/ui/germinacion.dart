import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/germinacion.dart';
import 'package:naturalmente/reglas/germinacion.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_germinacion.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Laboratorio de germinación»: en Fácil se abre una judía para encontrar
/// la plantita que lleva dentro, en Medio se comparan botes para descubrir
/// qué necesita una semilla para germinar y en Difícil se decide a qué
/// profundidad se siembra cada semilla según la comida que lleva.
class GerminacionPage extends StatefulWidget {
  const GerminacionPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<GerminacionPage> createState() => _GerminacionPageState();
}

class _GerminacionPageState extends State<GerminacionPage>
    with FeedbackAcierto<GerminacionPage>, SingleTickerProviderStateMixin {
  PartidaSemilla? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// El brote que sube en Difícil.
  late final AnimationController _brote = AnimationController(vsync: this);

  /// Lo que se está viendo crecer en Difícil, antes de evaluarlo.
  SiembraSemilla? _simulacion;

  /// Si están pasando los días en un experimento de Medio.
  bool _animandoDias = false;

  /// Lo frotado sin contar todavía (para no avisar a cada píxel).
  double _frotado = 0;

  final Map<String, List<OpcionSemilla>> _orden = {};

  LaboratorioSemilla get _laboratorio => widget.actividad.germinacion!;

  @override
  void dispose() {
    _brote.dispose();
    super.dispose();
  }

  List<OpcionSemilla> _barajadas(RetoSemilla reto) =>
      _orden[reto.id] ??= BarajadorOpciones.barajarConRespuesta(
        clave: 'semilla-${reto.id}',
        opciones: reto.opciones,
        idDe: (o) => o.id,
        respuestaCorrecta: reto.respuesta,
      );

  void _empezar(NivelSemilla nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _brote.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSemilla(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      _simulacion = null;
      _animandoDias = false;
      _frotado = 0;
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

  /// Evalúa algo y muestra el resultado.
  void _evaluar(Resultado? Function(PartidaSemilla p) accion) {
    final p = _partida!;
    if (p.hecho || !iniciarPasoEvaluado()) return;
    _aplicar(p, accion);
  }

  /// Con el paso ya adquirido, hace la acción y reacciona al resultado.
  void _aplicar(
    PartidaSemilla p,
    Resultado? Function(PartidaSemilla p) accion,
  ) {
    Resultado? r;
    setState(() => r = accion(p));
    if (r == null) {
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(r!.acierto);
    if (!r!.acierto) {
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
        _simulacion = null;
        _brote.value = 0;
      },
    );
  }

  /// Un paso que no se evalúa (pelar, abrir, elegir el primer bote…).
  void _cambiar(VoidCallback cambio, {bool sonido = true}) {
    final p = _partida!;
    if (p.hecho || pasoBloqueado) return;
    final antes = p.indice;
    if (sonido) context.sonidoSeleccion();
    setState(cambio);
    // Se ha descubierto algo y empieza el reto siguiente.
    if (p.indice != antes) {
      _frotado = 0;
      context.sonidoDescubrimiento();
    }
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
    _brote.stop();
    setState(() {
      _partida = null;
      _simulacion = null;
      _animandoDias = false;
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
        _laboratorio.niveles,
        nivel,
        (nivel) => nivel.nombre,
        _empezar,
      ),
      resumen: ResumenPrecisionFinal(
        semillasGanadas: _semillasSesion,
        mejorComboSesion: _mejorComboSesion,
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
            builder: (context, constraints) => SingleChildScrollView(
              key: ValueKey('${p?.nivel.id ?? 'selector'}-$_vuelta'),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: p == null
                      ? _selector()
                      : _juego(p, math.min(constraints.maxWidth - 32, 640)),
                ),
              ),
            ),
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
          for (final (i, nivel) in _laboratorio.niveles.indexed) ...[
            Builder(
              builder: (context) {
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                final cromos = Progreso.fichasDeNivel(
                  widget.actividad.id,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF84CC16),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF4D7C0F),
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
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ExcludeSemantics(child: _miniatura(nivel.id)),
                            const SizedBox(width: 10),
                            Expanded(child: Texto(nivel.resumen)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final fichaId in cromos)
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

  Widget _miniatura(String nivel) {
    const alto = 54.0;
    final (pintor, aspecto) = switch (nivel) {
      'facil' => (
        const PintorJudia(abierto: 1, piel: true) as CustomPainter,
        aspectoJudia,
      ),
      'medio' => (
        PintorBote(bote: BoteSemilla.testigo, crecido: 1),
        1 / aspectoBote,
      ),
      _ => (
        const PintorSiembra(
          semilla: 'judia',
          tamano: 1.5,
          profundidad: 3.5,
          subido: 3.5,
          salio: true,
          hojas: 1,
          regla: false,
        ),
        1 / aspectoSiembra,
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: alto * aspecto,
        height: alto,
        child: CustomPaint(painter: pintor),
      ),
    );
  }

  // --- Partida ---

  Widget _juego(PartidaSemilla p, double ancho) {
    final nivel = p.nivel;
    final reto = p.reto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('semilla-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('semilla-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Pasos de la investigación'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.frase,
            gesto: p.resultado?.gesto ?? 'pensando',
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey('reto-${reto.id}'),
          child: switch (reto.tipo) {
            'remojar' => _remojar(p, ancho),
            'pelar' => _pelar(p, ancho),
            'abrir' => _abrir(p, ancho),
            'buscar' => _buscar(p),
            'experimento' => _experimento(p),
            'sembrar' || 'planificar' => _sembrar(p),
            _ => _pregunta(p, ancho),
          },
        ),
      ],
    );
  }

  Widget _marco(Widget hijo, {double aspecto = aspectoJudia}) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: AspectRatio(aspectRatio: aspecto, child: hijo),
  );

  Widget _indicacion(IconData icono, String texto) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icono, size: 20, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Flexible(
          child: Texto(
            texto,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
        ),
      ],
    ),
  );

  // Fácil.

  Widget _remojar(PartidaSemilla p, double ancho) {
    final reto = p.reto;
    final hecho = p.hecho;
    final lado = math.min(150.0, (ancho - 24) / 3);
    final judia = SizedBox(
      width: 86,
      height: 60,
      child: CustomPaint(painter: _PintorGranoSuelto(hinchada: false)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 76,
          child: Center(
            child: hecho
                ? const SizedBox.shrink()
                : Semantics(
                    label: context.traducir('Judía seca'),
                    child: Draggable<String>(
                      key: const Key('semilla'),
                      data: 'judia',
                      onDragStarted: context.sonidoSeleccion,
                      feedback: Material(
                        type: MaterialType.transparency,
                        child: judia,
                      ),
                      childWhenDragging: Opacity(opacity: .3, child: judia),
                      child: judia,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final o in _barajadas(reto))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: DragTarget<String>(
                  onAcceptWithDetails: (_) => _evaluar((p) => p.remojar(o.id)),
                  builder: (context, encima, _) {
                    final aqui = hecho && o.id == reto.respuesta;
                    final fallo = !hecho && p.remojo == o.id;
                    return Semantics(
                      button: true,
                      label: o.nombre,
                      child: GestureDetector(
                        key: Key('sitio-${o.id}'),
                        onTap: () => _evaluar((p) => p.remojar(o.id)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: lado,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              width: 3,
                              color: encima.isNotEmpty
                                  ? const Color(0xFF16A34A)
                                  : fallo
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFD6CFC0),
                            ),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(13),
                                ),
                                child: AspectRatio(
                                  aspectRatio: 1 / 1.1,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(end: aqui ? 1 : 0),
                                    duration: Duration(
                                      milliseconds:
                                          MediaQuery.disableAnimationsOf(
                                            context,
                                          )
                                          ? 0
                                          : 900,
                                    ),
                                    builder: (context, v, _) => CustomPaint(
                                      painter: PintorSitio(
                                        sitio: o.id,
                                        judia: aqui,
                                        hinchada: v > .5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: Texto(
                                  o.nombre,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        if (!hecho)
          _indicacion(
            Icons.swipe_rounded,
            'Arrastra la judía o toca un sitio.',
          ),
      ],
    );
  }

  /// Lo que avanza cada toque al pelar o abrir sin arrastrar.
  static const _porToque = .34;

  Widget _pelar(PartidaSemilla p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        button: true,
        label: context.traducir('Frotar la piel'),
        value: '${(p.pelado * 100).round()} %',
        child: GestureDetector(
          key: const Key('semilla-pelar'),
          onTap: () => _cambiar(() => p.pelar(_porToque)),
          onPanUpdate: (d) {
            _frotado += d.delta.distance / (ancho * 2.2);
            if (_frotado >= .05) {
              final cuanto = _frotado;
              _frotado = 0;
              _cambiar(() => p.pelar(cuanto), sonido: false);
            }
          },
          child: _marco(CustomPaint(painter: PintorJudia(pelado: p.pelado))),
        ),
      ),
      _indicacion(Icons.touch_app_rounded, 'Frota la judía con el dedo.'),
    ],
  );

  Widget _abrir(PartidaSemilla p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        button: true,
        label: context.traducir('Separar las dos mitades'),
        value: '${(p.abierto * 100).round()} %',
        child: GestureDetector(
          key: const Key('semilla-abrir'),
          onTap: () => _cambiar(() => p.abrir(_porToque)),
          onHorizontalDragUpdate: (d) => _cambiar(
            () => p.abrir(d.delta.dx.abs() / (ancho * .35)),
            sonido: false,
          ),
          child: _marco(
            CustomPaint(
              painter: PintorJudia(pelado: 1, abierto: p.abierto, piel: true),
            ),
          ),
        ),
      ),
      _indicacion(Icons.swap_horiz_rounded, 'Arrastra hacia un lado.'),
    ],
  );

  Widget _buscar(PartidaSemilla p) {
    final reto = p.reto;
    final nombres = {for (final o in reto.opciones) o.id: o.nombre};
    // La plantita va la última, encima de la mitad en la que está.
    const orden = ['cotiledon', 'cotiledon-2', 'piel', 'embrion'];
    return _marco(
      LayoutBuilder(
        builder: (context, c) {
          final s = c.maxWidth / 100;
          return Stack(
            children: [
              const Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: PintorJudia(pelado: 1, abierto: 1, piel: true),
                  ),
                ),
              ),
              for (final zona in orden)
                if (zonasSemilla[zona] case final r?)
                  Builder(
                    builder: (context) {
                      final parte = zona == 'cotiledon-2' ? 'cotiledon' : zona;
                      // Las zonas pequeñas se agrandan hasta un dedo.
                      final rect = Rect.fromCenter(
                        center: r.center * s,
                        width: math.max(r.width * s, 44),
                        height: math.max(r.height * s, 44),
                      );
                      return Positioned.fromRect(
                        rect: rect,
                        child: Semantics(
                          button: true,
                          label: nombres[parte] ?? parte,
                          child: GestureDetector(
                            key: zona == 'cotiledon-2'
                                ? null
                                : Key('parte-$parte'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _evaluar((p) => p.buscar(parte)),
                          ),
                        ),
                      );
                    },
                  ),
            ],
          );
        },
      ),
    );
  }

  // Medio.

  Widget _iconoFactor(String factor, bool si) {
    final (icono, color) = switch (factor) {
      'agua' => (Icons.water_drop_rounded, const Color(0xFF2563EB)),
      'aire' => (Icons.air_rounded, const Color(0xFF0EA5E9)),
      'calor' => (Icons.thermostat_rounded, const Color(0xFFEA580C)),
      _ => (Icons.wb_sunny_rounded, const Color(0xFFEAB308)),
    };
    return Semantics(
      label:
          '${context.traducir(_nombreFactor(factor))}: ${context.traducir(si ? 'sí' : 'no')}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icono,
                size: 20,
                color: si ? color : const Color(0xFFCBD5E1),
              ),
              if (!si)
                Transform.rotate(
                  angle: -.8,
                  child: Container(
                    width: 24,
                    height: 2.6,
                    color: const Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _nombreFactor(String factor) => switch (factor) {
    'agua' => 'Agua',
    'aire' => 'Aire',
    'calor' => 'Calor',
    _ => 'Luz',
  };

  /// Un bote con su nombre y lo que tiene: agua, aire, calor y luz.
  Widget _bote(
    BoteSemilla bote,
    String titulo, {
    double crecido = 0,
    int? dia,
  }) {
    final colores = context.coloresNaturales;
    return Container(
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 2, color: const Color(0xFFD6CFC0)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
            child: Texto(
              titulo,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          AspectRatio(
            aspectRatio: 1 / aspectoBote,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: PintorBote(bote: bote, crecido: crecido),
                    ),
                  ),
                ),
                if (dia != null)
                  Positioned(
                    left: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Texto(
                        'Día $dia',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final f in factoresBote)
                  _iconoFactor(f, bote.factores[f]!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Lo descubierto en los experimentos de Medio.
  Widget _cuadernoMedio(PartidaSemilla p) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFFCD34D))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Texto(
            'Mi cuaderno: ¿lo necesita para germinar?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final f in factoresBote)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colores.superficie(Colors.white),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _iconoFactor(f, true),
                      const SizedBox(width: 4),
                      Texto(
                        switch (p.conclusiones[f]) {
                          true => 'Sí',
                          false => 'No',
                          null => '¿?',
                        },
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: colores.contenido(switch (p.conclusiones[f]) {
                            true => const Color(0xFF15803D),
                            false => const Color(0xFFB91C1C),
                            null => const Color(0xFF64748B),
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _eleccion({
    required Key clave,
    required String texto,
    required IconData icono,
    required bool elegida,
    required VoidCallback? onTap,
  }) {
    final colores = context.coloresNaturales;
    return Semantics(
      button: true,
      selected: elegida,
      child: GestureDetector(
        key: clave,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: colores.superficie(
              elegida ? const Color(0xFFDCFCE7) : Colors.white,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: elegida ? 3 : 2,
              color: colores.borde(
                elegida ? const Color(0xFF16A34A) : const Color(0xFFD6CFC0),
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 20, color: const Color(0xFF475569)),
              const SizedBox(width: 6),
              Flexible(
                child: Texto(
                  texto,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _experimento(PartidaSemilla p) {
    final libre = !_animandoDias && !p.hecho;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cuadernoMedio(p),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: _brote,
          builder: (context, _) {
            final pasando = _animandoDias || p.hecho;
            final crecido = pasando ? _brote.value : 0.0;
            final dia = pasando ? 1 + (_brote.value * 4).round() : null;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _bote(
                    BoteSemilla.testigo,
                    'Testigo',
                    crecido: crecido,
                    dia: dia,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _bote(p.tuBote, 'Tu bote', crecido: crecido, dia: dia),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        const Texto(
          '¿Qué pones dentro de tu bote?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (id, texto, icono) in const [
              ('mojado', 'Algodón mojado', Icons.water_drop_outlined),
              ('seco', 'Algodón seco', Icons.cloud_outlined),
              ('lleno', 'Bote lleno de agua', Icons.waves_rounded),
            ])
              _eleccion(
                clave: Key('contenido-$id'),
                texto: texto,
                icono: icono,
                elegida: p.contenido == id,
                onTap: libre
                    ? () => _cambiar(() => p.elegirContenido(id))
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 10),
        const Texto(
          '¿Dónde lo pones?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (id, texto, icono) in const [
              ('ventana', 'Junto a la ventana', Icons.window_rounded),
              ('armario', 'Dentro del armario', Icons.door_sliding_rounded),
              ('balcon', 'En el balcón helado', Icons.ac_unit_rounded),
            ])
              _eleccion(
                clave: Key('lugar-$id'),
                texto: texto,
                icono: icono,
                elegida: p.sitio == id,
                onTap: libre ? () => _cambiar(() => p.elegirSitio(id)) : null,
              ),
          ],
        ),
        const SizedBox(height: 14),
        const Texto(
          '¿Qué crees que pasará en tu bote?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const Key('prediccion-si'),
              onPressed: libre ? () => _probar(p, germinara: true) : null,
              icon: const Icon(Icons.eco_rounded),
              label: const Texto('Germinará'),
            ),
            FilledButton.tonalIcon(
              key: const Key('prediccion-no'),
              onPressed: libre ? () => _probar(p, germinara: false) : null,
              icon: const Icon(Icons.block_rounded),
              label: const Texto('No germinará'),
            ),
          ],
        ),
      ],
    );
  }

  /// Si el experimento es justo, pasan cinco días con los dos botes y después
  /// se evalúa; si no, Natu explica qué falla sin esperar.
  Future<void> _probar(PartidaSemilla p, {required bool germinara}) async {
    if (p.hecho || _animandoDias) return;
    if (!p.experimentoJusto) {
      _evaluar((p) => p.probar(germinara: germinara));
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() => _animandoDias = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _brote.value = 1;
    } else {
      _brote.duration = const Duration(milliseconds: 2600);
      await _brote.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _animandoDias = false);
    _aplicar(p, (p) => p.probar(germinara: germinara));
  }

  // Difícil.

  String _numero(double n) {
    final texto = n == n.roundToDouble()
        ? '${n.round()}'
        : n.toStringAsFixed(1);
    return IdiomaScope.of(context)?.codigo == 'en'
        ? texto
        : texto.replaceAll('.', ',');
  }

  static const _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  /// La ficha de la semilla: lo que mide (con una regla) y lo que necesita.
  Widget _ficha(RetoSemilla reto) {
    final colores = context.coloresNaturales;
    final datos = [
      'Mide ${_numero(reto.tamano)} cm',
      if (reto.tipo == 'planificar')
        'Germina con la tierra entre ${reto.temperaturaMinima} y ${reto.temperaturaMaxima} °C',
      if (reto.luz) 'Necesita luz para germinar',
    ];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFD6CFC0))),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 96,
              height: 68,
              child: CustomPaint(
                painter: PintorFichaSemilla(
                  semilla: reto.semilla,
                  tamano: reto.tamano,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  reto.nombreSemilla,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                for (final d in datos)
                  Texto(d, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// La gráfica de la temperatura de la tierra; se toca un mes para elegirlo.
  Widget _grafica(PartidaSemilla p, {required bool activa}) {
    final temperaturas = p.nivel.temperaturas;
    final maxima = temperaturas.reduce(math.max);
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFD6CFC0))),
      ),
      child: Column(
        children: [
          const Texto(
            'Temperatura de la tierra (°C)',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 156,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var m = 1; m <= 12; m++)
                  Expanded(child: _barraMes(p, m, maxima, activa: activa)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barraMes(
    PartidaSemilla p,
    int m,
    int maxima, {
    required bool activa,
  }) {
    final t = p.temperaturaEn(m);
    final elegido = p.mes == m;
    final nombre = context.traducir(_meses[m - 1]);
    final verde = context.coloresNaturales.contenido(const Color(0xFF15803D));
    return Semantics(
      button: true,
      selected: elegido,
      label: '$nombre, $t °C',
      child: GestureDetector(
        key: Key('mes-$m'),
        behavior: HitTestBehavior.opaque,
        onTap: activa ? () => _cambiar(() => p.elegirMes(m)) : null,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '$t',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: elegido ? verde : null,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 8 + 82 * t / maxima,
                decoration: BoxDecoration(
                  color: Color.lerp(
                    const Color(0xFF60A5FA),
                    const Color(0xFFF97316),
                    t / maxima,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  border: elegido
                      ? Border.all(color: const Color(0xFF15803D), width: 3)
                      : null,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                nombre.substring(0, 3),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: elegido ? FontWeight.w900 : FontWeight.w600,
                  color: elegido ? verde : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Las pruebas apuntadas de la judía.
  Widget _cuadernoSiembras(PartidaSemilla p) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFFCD34D))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Texto(
            'Mi cuaderno de siembras',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          if (p.cuaderno.isEmpty)
            const Texto('Todavía no hay pruebas.')
          else
            for (final s in p.cuaderno)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(
                      s.salio
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 20,
                      color: s.salio
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 6),
                    Texto(
                      'A ${_numero(s.profundidad)} cm',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Texto(switch (s.motivo) {
                        'bien' => 'Salió a la luz',
                        'somera' => 'Se secó sin despertar',
                        _ => 'Se quedó sin comida bajo tierra',
                      }),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _sembrar(PartidaSemilla p) {
    final reto = p.reto;
    final animando = _simulacion != null;
    final planificar = reto.tipo == 'planificar';
    final listo = !animando && !p.hecho && (!planificar || p.mes != null);
    void mover(double cm) {
      final ahora = ((cm * 2).round() / 2).clamp(0.0, profundidadMaxima);
      if (ahora != p.profundidad) {
        _cambiar(() => p.enterrar(ahora), sonido: false);
        _brote.value = 0;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ficha(reto),
        const SizedBox(height: 10),
        if (planificar) ...[
          _grafica(p, activa: !animando),
          const SizedBox(height: 10),
        ],
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1 / aspectoSiembra,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final s = c.maxWidth / 100;
                    double cmEn(Offset local) =>
                        (local.dy / s - sueloEnSiembra) / cmEnSiembra;
                    return Semantics(
                      label: context.traducir('Tierra'),
                      value: '${_numero(p.profundidad)} cm',
                      child: GestureDetector(
                        key: const Key('siembra-tierra'),
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: animando
                            ? null
                            : (d) => mover(cmEn(d.localPosition)),
                        onVerticalDragUpdate: animando
                            ? null
                            : (d) => mover(cmEn(d.localPosition)),
                        child: AnimatedBuilder(
                          animation: _brote,
                          builder: (context, _) =>
                              CustomPaint(painter: _pintorSiembra(p)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              key: const Key('hondo-menos'),
              tooltip: context.traducir('Menos hondo'),
              onPressed: animando || p.profundidad <= 0
                  ? null
                  : () {
                      _cambiar(() => p.enterrar(p.profundidad - .5));
                      _brote.value = 0;
                    },
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
            const SizedBox(width: 12),
            Texto(
              '${_numero(p.profundidad)} cm',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 12),
            IconButton.filledTonal(
              key: const Key('hondo-mas'),
              tooltip: context.traducir('Más hondo'),
              onPressed: animando || p.profundidad >= profundidadMaxima
                  ? null
                  : () {
                      _cambiar(() => p.enterrar(p.profundidad + .5));
                      _brote.value = 0;
                    },
              icon: const Icon(Icons.arrow_downward_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: FilledButton.icon(
            key: const Key('sembrar'),
            onPressed: listo ? () => _sembrarYa(p) : null,
            icon: const Icon(Icons.fast_forward_rounded),
            label: Texto(
              planificar && p.mes == null
                  ? 'Elige antes el mes'
                  : 'Pasan los días',
            ),
          ),
        ),
        if (reto.tipo == 'sembrar') ...[
          const SizedBox(height: 12),
          _cuadernoSiembras(p),
        ],
      ],
    );
  }

  CustomPainter _pintorSiembra(PartidaSemilla p) {
    final reto = p.reto;
    final s = _simulacion ?? p.siembra;
    final v = s == null ? 0.0 : (_simulacion != null ? _brote.value : 1.0);
    // El brote sube en el 80 % del tiempo; luego abre las hojas.
    final subida = s == null ? 0.0 : s.subida * math.min(1, v / .8);
    return PintorSiembra(
      semilla: reto.semilla,
      tamano: reto.tamano,
      profundidad: p.profundidad,
      subido: subida,
      salio: s?.salio ?? false,
      seca: s != null && s.dormida && v > .4,
      helada: s?.motivo == 'frio' && v > .2,
      reserva: 1 - subida / reto.maximo,
      hojas: s != null && s.salio ? ((v - .8) / .2).clamp(0.0, 1.0) : 0,
    );
  }

  Future<void> _sembrarYa(PartidaSemilla p) async {
    final simulacion = p.prevision;
    if (p.hecho || _simulacion != null || simulacion == null) return;
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() => _simulacion = simulacion);
    if (MediaQuery.disableAnimationsOf(context)) {
      _brote.value = 1;
    } else {
      _brote.duration = Duration(
        milliseconds: 900 + (simulacion.subida * 260).round(),
      );
      await _brote.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _simulacion = null);
    _aplicar(p, (p) => p.sembrar());
  }

  // Preguntas.

  Widget _dibujoPregunta(PartidaSemilla p, double ancho) {
    switch (p.reto.escena) {
      case 'abierta':
        return _marco(
          const ExcludeSemantics(
            child: CustomPaint(
              painter: PintorJudia(pelado: 1, abierto: 1, piel: true),
            ),
          ),
        );
      case 'mitad':
        return _marco(
          const ExcludeSemantics(
            child: CustomPaint(painter: PintorMitadSembrada()),
          ),
          aspecto: 100 / 62,
        );
      case 'lleno' || 'testigo':
        final lleno = p.reto.escena == 'lleno';
        return Center(
          child: SizedBox(
            width: math.min(200, ancho * .5),
            child: _bote(
              lleno
                  ? BoteSemilla.preparado('lleno', 'ventana')
                  : BoteSemilla.testigo,
              lleno ? 'Bote lleno de agua' : 'Testigo',
              crecido: 1,
            ),
          ),
        );
      case 'cuaderno':
        final judia = p.nivel.retos.firstWhere((r) => r.tipo == 'sembrar');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ficha(judia),
            const SizedBox(height: 8),
            _cuadernoSiembras(p),
          ],
        );
      default:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: const AspectRatio(
                aspectRatio: 1 / aspectoSiembra,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: PintorSiembra(
                      semilla: 'judia',
                      tamano: 1.5,
                      profundidad: 3.5,
                      subido: 3.5,
                      salio: true,
                      hojas: 1,
                      reserva: 0,
                      regla: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    }
  }

  Widget _pregunta(PartidaSemilla p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _dibujoPregunta(p, ancho),
      const SizedBox(height: 12),
      for (final o in _barajadas(p.reto))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TarjetaJuego(
            claveAccion: Key('opcion-${o.id}'),
            borde: const Color(0xFFD6CFC0),
            onTap: () => _evaluar((p) => p.responder(o.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Texto(
                o.nombre,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _PintorGranoSuelto extends CustomPainter {
  const _PintorGranoSuelto({required this.hinchada});

  final bool hinchada;

  @override
  void paint(Canvas canvas, Size size) {
    pintarGrano(
      canvas,
      size.center(Offset.zero),
      size.width / 50,
      hinchada: hinchada,
    );
  }

  @override
  bool shouldRepaint(_PintorGranoSuelto old) => old.hinchada != hinchada;
}
