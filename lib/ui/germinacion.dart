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
        PintorBote(bote: _botes.isEmpty ? _boteMuestra : _botes[1], crecido: 1),
        1 / aspectoBote,
      ),
      _ => (
        const PintorSiembra(
          semilla: 'judia',
          tamano: 1.4,
          profundidad: 3,
          subido: 3,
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

  static const _boteMuestra = BoteSemilla(
    id: 'muestra',
    nombre: '',
    factores: {'agua': true, 'aire': true, 'calor': true, 'luz': true},
  );

  List<BoteSemilla> get _botes =>
      _laboratorio.niveles.expand((n) => n.botes).toList();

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
            'esperar' => _esperar(p, ancho),
            'pareja' => _pareja(p, ancho),
            'sembrar' => _sembrar(p),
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
    final nombre = switch (factor) {
      'agua' => 'Agua',
      'aire' => 'Aire',
      'calor' => 'Calor',
      _ => 'Luz',
    };
    return Semantics(
      label:
          '${context.traducir(nombre)}: ${context.traducir(si ? 'sí' : 'no')}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 22,
          height: 22,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icono,
                size: 19,
                color: si ? color : const Color(0xFFCBD5E1),
              ),
              if (!si)
                Transform.rotate(
                  angle: -.8,
                  child: Container(
                    width: 22,
                    height: 2.4,
                    color: const Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bote(
    BoteSemilla bote,
    double ancho, {
    double crecido = 0,
    bool elegido = false,
    VoidCallback? onTap,
  }) {
    final contenido = Container(
      width: ancho,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: elegido ? 4 : 2,
          color: elegido ? const Color(0xFFF59E0B) : const Color(0xFFD6CFC0),
        ),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
            child: AspectRatio(
              aspectRatio: 1 / aspectoBote,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: PintorBote(bote: bote, crecido: crecido),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
            child: Texto(
              bote.nombre,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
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
    if (onTap == null) return contenido;
    return Semantics(
      button: true,
      selected: elegido,
      child: GestureDetector(
        key: Key('bote-${bote.id}'),
        onTap: onTap,
        child: contenido,
      ),
    );
  }

  Widget _botesEn(
    PartidaSemilla p,
    double ancho, {
    double crecido = 1,
    bool tocar = false,
  }) {
    final columnas = ancho < 420 ? 3 : 5;
    final lado = (ancho - 8 * (columnas - 1)) / columnas;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final b in p.nivel.botes)
          _bote(
            b,
            lado,
            crecido: crecido,
            elegido: p.elegidos.contains(b.id),
            onTap: tocar ? () => _tocarBote(p, b.id) : null,
          ),
      ],
    );
  }

  void _tocarBote(PartidaSemilla p, String id) {
    if (p.elegidos.length == 1 && !p.elegidos.contains(id)) {
      _evaluar((p) => p.tocarBote(id));
    } else {
      _cambiar(() => p.tocarBote(id));
    }
  }

  Widget _esperar(PartidaSemilla p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _botesEn(p, ancho, crecido: 0),
      const SizedBox(height: 12),
      Center(
        child: FilledButton.icon(
          key: const Key('pasan-dias'),
          onPressed: () => _cambiar(p.pasarDias),
          icon: const Icon(Icons.fast_forward_rounded),
          label: const Texto('Pasan cinco días'),
        ),
      ),
    ],
  );

  Widget _pareja(PartidaSemilla p, double ancho) {
    // Al llegar de «esperar», los brotes terminan de crecer.
    final primera = p.nivel.retos.indexWhere((r) => r.tipo == 'pareja');
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: p.indice == primera ? 0 : 1, end: 1),
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 1600,
      ),
      curve: Curves.easeOut,
      builder: (context, v, _) => _botesEn(p, ancho, crecido: v, tocar: true),
    );
  }

  // Difícil.

  Widget _sembrar(PartidaSemilla p) {
    final reto = p.reto;
    final animando = _simulacion != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                    void mover(Offset local) {
                      final cm = (local.dy / s - sueloEnSiembra) / cmEnSiembra;
                      final antes = p.profundidad;
                      final ahora = ((cm * 2).round() / 2).clamp(
                        0.0,
                        profundidadMaxima,
                      );
                      if (ahora != antes) {
                        _cambiar(() => p.enterrar(ahora), sonido: false);
                        _brote.value = 0;
                      }
                    }

                    return Semantics(
                      label: context.traducir('Tierra'),
                      value: '${_cm(p.profundidad)} cm',
                      child: GestureDetector(
                        key: const Key('siembra-tierra'),
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: animando
                            ? null
                            : (d) => mover(d.localPosition),
                        onVerticalDragUpdate: animando
                            ? null
                            : (d) => mover(d.localPosition),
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
              '${_cm(p.profundidad)} cm',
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
            onPressed: animando ? null : () => _sembrarYa(p, reto),
            icon: const Icon(Icons.fast_forward_rounded),
            label: const Texto('Pasan los días'),
          ),
        ),
      ],
    );
  }

  static String _cm(double cm) =>
      cm == cm.roundToDouble() ? '${cm.round()}' : cm.toStringAsFixed(1);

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
      seca: s != null && s.subida == 0 && v > .4,
      reserva: 1 - subida / reto.maximo,
      hojas: s != null && s.salio ? ((v - .8) / .2).clamp(0.0, 1.0) : 0,
    );
  }

  Future<void> _sembrarYa(PartidaSemilla p, RetoSemilla reto) async {
    if (p.hecho || _simulacion != null || !iniciarPasoEvaluado()) return;
    final simulacion = PartidaSemilla.simular(reto, p.profundidad);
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
      case 'botes':
        return _botesEn(p, ancho);
      case 'brotes':
        final siembras = p.nivel.retos.where((r) => r.tipo == 'sembrar');
        return ExcludeSemantics(
          child: Row(
            children: [
              for (final r in siembras)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 1 / aspectoSiembra,
                            child: CustomPaint(
                              painter: PintorSiembra(
                                semilla: r.semilla,
                                tamano: r.tamano,
                                profundidad: _bien(r),
                                subido: _bien(r),
                                salio: true,
                                hojas: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Texto(
                          r.nombreSemilla,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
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
                      tamano: 1.4,
                      profundidad: 3,
                      subido: 3,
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

  /// Una profundidad a la que sale bien, para los dibujos de las preguntas.
  static double _bien(RetoSemilla r) =>
      (((r.minimo + r.maximo) / 2) * 2).floor() / 2;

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
