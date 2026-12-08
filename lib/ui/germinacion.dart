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
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_germinacion.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Laboratorio de germinación»: en Fácil se abre una judía para encontrar
/// la plantita que lleva dentro, en Medio se investiga por qué no germinan
/// las macetas del huerto y se arreglan, y en Difícil se predice en un
/// germinador de cristal hacia dónde crece la raíz y para qué sirven los
/// cotiledones.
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

  /// Los días que pasan en Medio y Difícil, de 0 a 1.
  late final AnimationController _brote = AnimationController(vsync: this);

  /// Si están pasando los días, antes de evaluar.
  bool _animando = false;

  /// La herramienta que se está usando en la maceta de Medio.
  String? _usando;

  /// Si se mira bajo la tierra con la lupa en Medio.
  bool _lupa = false;

  /// Hacia dónde se predice que crecerá la raíz en Difícil.
  String? _rumbo;

  /// Lo arrastrado desde la raíz en Difícil.
  Offset _arrastreRaiz = Offset.zero;

  /// Lo frotado sin contar todavía (para no avisar a cada píxel).
  double _frotado = 0;

  final Map<String, List<OpcionSemilla>> _orden = {};

  LaboratorioSemilla get _laboratorio => widget.actividad.germinacion!;

  @override
  void dispose() {
    _brote.dispose();
    super.dispose();
  }

  List<OpcionSemilla> _barajadas(
    RetoSemilla reto, [
    List<OpcionSemilla>? opciones,
  ]) => _orden[reto.id] ??= BarajadorOpciones.ordenRespuestas(
    opciones: opciones ?? reto.opciones,
    idDe: (o) => o.id,
  );

  void _empezar(NivelSemilla nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _brote.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSemilla(
        nivel: nivel,
        retos: BarajadorOpciones.ordenPreguntas(
          clave: 'germinacion-${nivel.id}',
          preguntas: nivel.retos,
          desde: nivel.barajarDesde,
          hasta: nivel.barajarHasta,
        ),
      );
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
      _reiniciarPaso();
      _frotado = 0;
      _orden.clear();
    });
  }

  /// Deja como al empezar un reto lo que se ve en Medio y Difícil.
  void _reiniciarPaso() {
    _animando = false;
    _usando = null;
    _lupa = false;
    _rumbo = null;
    _arrastreRaiz = Offset.zero;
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
        _reiniciarPaso();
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
      _reiniciarPaso();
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
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: _selector(),
                      ),
                    ),
                  )
                : _juego(p, math.min(constraints.maxWidth - 32, 640)),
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
    final (dibujo, aspecto) = switch (nivel) {
      'facil' => (_judiaAbierta(1), aspectoJudia),
      'medio' => (
        const PintorMaceta(problema: 'pajaro', lupa: true).construirEscena(),
        1 / aspectoMaceta,
      ),
      _ => (
        const PintorGerminador(
          giro: 90,
          crecido: 1,
        ).construirEscena(_grano(hinchada: true)),
        1.0,
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(width: alto * aspecto, height: alto, child: dibujo),
    );
  }

  // --- Partida ---

  Widget _juego(PartidaSemilla p, double ancho) {
    final nivel = p.nivel;
    final reto = p.reto;
    return MarcoJuego(
      anchoMaximo: 640,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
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
              key: ValueKey('reto-${reto.id}'),
              child: switch (reto.tipo) {
                'remojar' => _remojar(p, ancho),
                'pelar' => _pelar(p, ancho),
                'abrir' => _abrir(p, ancho),
                'buscar' => _buscar(p),
                'detective' => _detective(p),
                'girar' => _girar(p),
                'cotiledones' => _experimentoCotiledones(p),
                _ => _pregunta(p),
              },
            ),
          ],
        );
      },
      abajo: const [],
    );
  }

  /// Alto de la franja del juego: la escena no pasa de casi la mitad,
  /// para que se vean debajo las herramientas.
  double? _altoCentro;
  double get _altoEscena =>
      _altoCentro == null ? double.infinity : math.max(180, _altoCentro! * .45);

  Widget _marco(Widget hijo, {double aspecto = aspectoJudia}) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: _altoEscena),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(aspectRatio: aspecto, child: hijo),
      ),
    ),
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

  Widget _grano({required bool hinchada, bool pelada = false}) =>
      IlustracionEstatica(
        grupo: 'germinacion',
        id: pelada
            ? 'judia-pelada'
            : (hinchada ? 'judia-hinchada' : 'judia-seca'),
        ajuste: BoxFit.contain,
        respaldo: CustomPaint(
          painter: _PintorGranoSuelto(hinchada: hinchada, pelada: pelada),
        ),
      );

  Widget _judiaParaPelar(double pelado, {bool pielEnPlato = false}) => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(painter: PintorPlatoJudia(piel: pielEnPlato)),
      Center(
        child: FractionallySizedBox(
          widthFactor: .79,
          heightFactor: .8,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (pelado > 0) _grano(hinchada: true, pelada: true),
              if (pelado < 1)
                ClipRect(
                  clipper: _PielRestante(pelado),
                  child: _grano(hinchada: true),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _judiaAbierta(double apertura) => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      Widget mitad({required bool embrion}) => Positioned(
        left: (28 + (embrion ? -22 : 22) * apertura) * s,
        top: 14 * s,
        width: 44 * s,
        height: 32 * s,
        child: IlustracionEstatica(
          grupo: 'germinacion',
          id: embrion ? 'cotiledon-izquierdo' : 'cotiledon-derecho',
          respaldo: CustomPaint(painter: PintorCotiledon(embrion: embrion)),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: PintorPlatoJudia(piel: true)),
          mitad(embrion: true),
          mitad(embrion: false),
        ],
      );
    },
  );

  Widget _remojar(PartidaSemilla p, double ancho) {
    final reto = p.reto;
    final hecho = p.hecho;
    final lado = math.min(150.0, (ancho - 24) / 3);
    final judia = SizedBox(
      width: 86,
      height: 60,
      child: _grano(hinchada: false),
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
                                    builder: (context, v, _) =>
                                        IlustracionEstatica(
                                          grupo: 'germinacion',
                                          id: 'sitio-${o.id}',
                                          respaldo: CustomPaint(
                                            painter: PintorSitio(
                                              sitio: o.id,
                                              judia: aqui,
                                              hinchada: v > .5,
                                            ),
                                          ),
                                          sobreImagen: aqui
                                              ? Align(
                                                  alignment: const Alignment(
                                                    0,
                                                    .66,
                                                  ),
                                                  child: FractionallySizedBox(
                                                    widthFactor: .31 + .07 * v,
                                                    heightFactor: .28,
                                                    child: Opacity(
                                                      opacity: .8,
                                                      child: _grano(
                                                        hinchada: v > .5,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : null,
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
          child: _marco(_judiaParaPelar(p.pelado)),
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
            p.abierto == 0
                ? _judiaParaPelar(1, pielEnPlato: true)
                : _judiaAbierta(p.abierto),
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
              Positioned.fill(child: ExcludeSemantics(child: _judiaAbierta(1))),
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

  static IconData _iconoHerramienta(String id) => switch (id) {
    'regar' => Icons.water_drop_rounded,
    'drenar' => Icons.filter_alt_rounded,
    'abrigar' => Icons.checkroom_rounded,
    'tapar' => Icons.landscape_rounded,
    'subir' => Icons.upload_rounded,
    _ => Icons.lightbulb_rounded,
  };

  /// La etiqueta del día que pasa en una animación.
  Widget _etiquetaDia(int dia) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
  );

  /// El día que va pasando: de 1 a [dias].
  Widget _contadorDias(int dias) => AnimatedBuilder(
    animation: _brote,
    builder: (context, _) =>
        _etiquetaDia(1 + (_brote.value * (dias - 1)).round()),
  );

  /// Lo que se ve en la maceta: el problema, la herramienta que se usa y, si
  /// la arregla, la plantita que sale.
  Widget _escenaMaceta(PartidaSemilla p) {
    final reto = p.reto;
    final usando = p.hecho ? reto.respuesta : _usando;
    return PintorMaceta(
      problema: reto.problema,
      lupa: _lupa,
      herramienta: usando,
      arregla: usando == reto.respuesta,
      t: p.hecho ? 1 : (_animando ? _brote.value : 0),
    ).construirEscena();
  }

  Widget _detective(PartidaSemilla p) {
    final reto = p.reto;
    final libre = !_animando && !p.hecho;
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            // Cabe en el hueco del móvil, con las herramientas debajo.
            constraints: BoxConstraints(
              maxWidth: math.min(360, _altoEscena * aspectoMaceta),
            ),
            child: DragTarget<String>(
              onWillAcceptWithDetails: (_) => libre,
              onAcceptWithDetails: (d) => _usar(p, d.data),
              builder: (context, encima, _) => AnimatedContainer(
                key: const Key('maceta-huerto'),
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    width: 3,
                    color: encima.isNotEmpty
                        ? const Color(0xFF16A34A)
                        : colores.borde(const Color(0xFFD6CFC0)),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: AspectRatio(
                    aspectRatio: 1 / aspectoMaceta,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Semantics(
                            image: true,
                            label: context.traducir('Maceta'),
                            child: AnimatedBuilder(
                              animation: _brote,
                              builder: (context, _) => _escenaMaceta(p),
                            ),
                          ),
                        ),
                        if (_animando)
                          Positioned(left: 8, top: 8, child: _contadorDias(10)),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: IconButton.filledTonal(
                            key: const Key('lupa'),
                            tooltip: context.traducir(
                              _lupa ? 'Quitar la lupa' : 'Mirar bajo la tierra',
                            ),
                            isSelected: _lupa,
                            onPressed: () {
                              context.sonidoSeleccion();
                              setState(() => _lupa = !_lupa);
                            },
                            icon: Icon(
                              _lupa
                                  ? Icons.zoom_out_rounded
                                  : Icons.search_rounded,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Dos columnas de igual ancho: ocupan menos alto que un Wrap y así
        // la maceta y las herramientas caben juntas en el móvil.
        LayoutBuilder(
          builder: (context, c) {
            final ancho = (c.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in _barajadas(reto, p.nivel.herramientas))
                  SizedBox(width: ancho, child: _herramienta(p, h, libre)),
              ],
            );
          },
        ),
        if (libre)
          _indicacion(
            Icons.swipe_rounded,
            'Arrastra una herramienta a la maceta o tócala.',
          ),
      ],
    );
  }

  Widget _herramienta(PartidaSemilla p, OpcionSemilla h, bool libre) {
    final colores = context.coloresNaturales;
    final usada = _usando == h.id || (p.hecho && p.reto.respuesta == h.id);
    final ficha = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: colores.superficie(
          usada ? const Color(0xFFDCFCE7) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: usada ? 3 : 2,
          color: colores.borde(
            usada ? const Color(0xFF16A34A) : const Color(0xFFD6CFC0),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 24,
            child: IlustracionEstatica(
              grupo: h.id == 'regar' || h.id == 'luz' ? 'luz' : 'germinacion',
              id: switch (h.id) {
                'regar' => 'regadera',
                'luz' => 'lampara',
                _ => 'herramienta-${h.id}',
              },
              ajuste: BoxFit.contain,
              respaldo: Icon(
                _iconoHerramienta(h.id),
                size: 22,
                color: const Color(0xFF475569),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Texto(
              h.nombre,
              maxLines: 2,
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.1),
            ),
          ),
        ],
      ),
    );
    final tocar = Semantics(
      button: true,
      child: GestureDetector(
        key: Key('herramienta-${h.id}'),
        onTap: libre ? () => _usar(p, h.id) : null,
        child: ficha,
      ),
    );
    if (!libre) return tocar;
    return Draggable<String>(
      data: h.id,
      onDragStarted: context.sonidoSeleccion,
      feedback: Material(
        type: MaterialType.transparency,
        child: CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFFDCFCE7),
          child: Icon(
            _iconoHerramienta(h.id),
            size: 30,
            color: const Color(0xFF166534),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .4, child: ficha),
      child: tocar,
    );
  }

  /// Usa la herramienta, pasan los días y después se evalúa.
  Future<void> _usar(PartidaSemilla p, String herramienta) async {
    if (p.hecho || _animando || !iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() {
      _animando = true;
      _usando = herramienta;
    });
    await _animar(const Duration(milliseconds: 2600));
    if (!mounted || !identical(p, _partida)) return;
    setState(() {
      _animando = false;
      if (herramienta != p.reto.respuesta) _usando = null;
    });
    _aplicar(p, (p) => p.usar(herramienta));
  }

  /// Hace avanzar [_brote] de 0 a 1, o lo pone al final si se reduce el
  /// movimiento.
  Future<void> _animar(Duration duracion) async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _brote.value = 1;
      return;
    }
    _brote.duration = duracion;
    await _brote.forward(from: 0).orCancel.catchError((_) {});
  }

  // Difícil.

  /// Hacia dónde apunta un arrastre, si es lo bastante largo.
  static String? _direccion(Offset d) {
    if (d.distance < 24) return null;
    if (d.dx.abs() > d.dy.abs()) return d.dx > 0 ? 'derecha' : 'izquierda';
    return d.dy > 0 ? 'abajo' : 'arriba';
  }

  Widget _girar(PartidaSemilla p) {
    final reto = p.reto;
    final libre = !_animando && !p.hecho;
    Widget flecha(String dir, IconData icono) => IconButton.filledTonal(
      key: Key('raiz-$dir'),
      tooltip: context.traducir(switch (dir) {
        'arriba' => 'Hacia arriba',
        'abajo' => 'Hacia abajo',
        'izquierda' => 'Hacia la izquierda',
        _ => 'Hacia la derecha',
      }),
      isSelected: _rumbo == dir,
      iconSize: 30,
      onPressed: libre ? () => _predecirRaiz(p, dir) : null,
      icon: Icon(icono),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            flecha('arriba', Icons.arrow_upward_rounded),
            const SizedBox(height: 4),
            Row(
              children: [
                flecha('izquierda', Icons.arrow_back_rounded),
                const SizedBox(width: 4),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Semantics(
                              image: true,
                              label: context.traducir('Germinador de cristal'),
                              // Arrastres verticales y horizontales (no
                              // `pan`), para ganarle el gesto al desplazamiento
                              // de la página al arrastrar hacia abajo.
                              child: GestureDetector(
                                key: const Key('germinador-cristal'),
                                onVerticalDragStart: libre
                                    ? (_) => _empezarArrastreRaiz()
                                    : null,
                                onVerticalDragUpdate: libre
                                    ? (d) => _arrastrarRaiz(d.delta)
                                    : null,
                                onVerticalDragEnd: libre
                                    ? (_) => _soltarRaiz(p)
                                    : null,
                                onHorizontalDragStart: libre
                                    ? (_) => _empezarArrastreRaiz()
                                    : null,
                                onHorizontalDragUpdate: libre
                                    ? (d) => _arrastrarRaiz(d.delta)
                                    : null,
                                onHorizontalDragEnd: libre
                                    ? (_) => _soltarRaiz(p)
                                    : null,
                                child: AnimatedBuilder(
                                  animation: _brote,
                                  builder: (context, _) => PintorGerminador(
                                    giro: reto.giro,
                                    crecido: p.hecho
                                        ? 1
                                        : (_animando ? _brote.value : 0),
                                  ).construirEscena(_grano(hinchada: true)),
                                ),
                              ),
                            ),
                          ),
                          if (_animando)
                            Positioned(
                              left: 8,
                              top: 8,
                              child: _contadorDias(5),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                flecha('derecha', Icons.arrow_forward_rounded),
              ],
            ),
            const SizedBox(height: 4),
            flecha('abajo', Icons.arrow_downward_rounded),
            if (libre)
              _indicacion(
                Icons.swipe_rounded,
                'Arrastra desde la raíz o toca una flecha.',
              ),
          ],
        ),
      ),
    );
  }

  void _empezarArrastreRaiz() => _arrastreRaiz = Offset.zero;

  void _arrastrarRaiz(Offset delta) => setState(() {
    _arrastreRaiz += delta;
    _rumbo = _direccion(_arrastreRaiz);
  });

  void _soltarRaiz(PartidaSemilla p) {
    final dir = _rumbo;
    setState(() => _rumbo = null);
    if (dir != null) _predecirRaiz(p, dir);
  }

  /// Si la predicción es buena, pasan los días y se ve crecer la raíz; si
  /// no, Natu lo dice sin enseñar lo que pasará.
  Future<void> _predecirRaiz(PartidaSemilla p, String dir) async {
    if (p.hecho || _animando) return;
    if (dir != PartidaSemilla.raizCreceHacia) {
      _evaluar((p) => p.predecirRaiz(dir));
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() {
      _animando = true;
      _rumbo = dir;
    });
    await _animar(const Duration(milliseconds: 2800));
    if (!mounted || !identical(p, _partida)) return;
    setState(() {
      _animando = false;
      _rumbo = null;
    });
    _aplicar(p, (p) => p.predecirRaiz(dir));
  }

  static const _cotiledones = {'dos': 2, 'uno': 1, 'cero': 0};

  static const _nombrePlantula = {
    'dos': 'Con sus 2 cotiledones',
    'uno': 'Con 1 cotiledón',
    'cero': 'Sin cotiledones',
  };

  /// Lo que mide ahora la plantita [id]: recién germinada al empezar y, al
  /// pasar los días, lo que crece de verdad.
  double _alturaPlantula(PartidaSemilla p, String id) {
    const inicio = .4;
    final real = PartidaSemilla.alturasReales[id]!.toDouble();
    final v = p.hecho ? 1.0 : (_animando ? _brote.value : 0.0);
    return inicio + (real - inicio) * v;
  }

  Widget _experimentoCotiledones(PartidaSemilla p) {
    final libre = !_animando && !p.hecho;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_animando || p.hecho)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: p.hecho ? _etiquetaDia(10) : _contadorDias(10),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, id) in plantulasCotiledones.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _plantula(p, id, libre)),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: FilledButton.icon(
            key: const Key('germinador-dias'),
            onPressed: libre ? () => _comprobarCotiledones(p) : null,
            icon: const Icon(Icons.fast_forward_rounded),
            label: const Texto('Pasan los días'),
          ),
        ),
        if (libre)
          _indicacion(
            Icons.swipe_vertical_rounded,
            'Sube o baja la marca de cada plantita.',
          ),
      ],
    );
  }

  Widget _plantula(PartidaSemilla p, String id, bool libre) {
    final colores = context.coloresNaturales;
    final prediccion = p.alturas[id]!;
    final nombre = _nombrePlantula[id]!;
    return Container(
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 2,
          color: colores.borde(const Color(0xFFD6CFC0)),
        ),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: AspectRatio(
              aspectRatio: 1 / aspectoPlantula,
              child: LayoutBuilder(
                builder: (context, c) {
                  final s = c.maxWidth / 100;
                  void marcar(Offset local) {
                    final n = ((alturaEnPlantula(0) - local.dy / s) / 28)
                        .round();
                    if (n != p.alturas[id]) {
                      _cambiar(() => p.predecirAltura(id, n), sonido: false);
                    }
                  }

                  return Semantics(
                    label: context.traducir(nombre),
                    value: '$prediccion',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: libre ? (d) => marcar(d.localPosition) : null,
                      onVerticalDragStart: libre
                          ? (d) => marcar(d.localPosition)
                          : null,
                      onVerticalDragUpdate: libre
                          ? (d) => marcar(d.localPosition)
                          : null,
                      child: AnimatedBuilder(
                        animation: _brote,
                        builder: (context, _) => PintorPlantula(
                          cotiledones: _cotiledones[id]!,
                          altura: _alturaPlantula(p, id),
                          prediccion: prediccion,
                        ).construirEscena(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: Key('altura-$id-menos'),
                tooltip: context.traducir('Más bajita'),
                onPressed: libre && prediccion > 0
                    ? () => _cambiar(() => p.predecirAltura(id, prediccion - 1))
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton(
                key: Key('altura-$id-mas'),
                tooltip: context.traducir('Más alta'),
                onPressed: libre && prediccion < PartidaSemilla.alturaMaxima
                    ? () => _cambiar(() => p.predecirAltura(id, prediccion + 1))
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Texto(
              nombre,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  /// Si las marcas están en buen orden, pasan los días y se ve crecer cada
  /// plantita; si no, Natu lo dice sin enseñar lo que pasará.
  Future<void> _comprobarCotiledones(PartidaSemilla p) async {
    if (p.hecho || _animando) return;
    if (!p.ordenCotiledones) {
      _evaluar((p) => p.comprobarCotiledones());
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() => _animando = true);
    await _animar(const Duration(milliseconds: 2800));
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _animando = false);
    _aplicar(p, (p) => p.comprobarCotiledones());
  }

  // Preguntas.

  Widget _cuadro(Widget dibujo, double aspecto, {double maximo = 360}) =>
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maximo),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: aspecto,
              child: ExcludeSemantics(child: dibujo),
            ),
          ),
        ),
      );

  Widget _fichaTamano(String semilla, double tamano, String nombre) {
    final colores = context.coloresNaturales;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colores.superficie(Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colores.borde(const Color(0xFFD6CFC0))),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 120,
              height: 70,
              child: ExcludeSemantics(
                child: PintorFichaSemilla(
                  semilla: semilla,
                  tamano: tamano,
                ).construirEscena(),
              ),
            ),
            const SizedBox(height: 4),
            Texto(
              nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dibujoPregunta(PartidaSemilla p) => switch (p.reto.escena) {
    'abierta' => _marco(ExcludeSemantics(child: _judiaAbierta(1))),
    'mitad' => _marco(
      const ExcludeSemantics(
        child: IlustracionEstatica(
          grupo: 'germinacion',
          id: 'mitad-sembrada',
          ajuste: BoxFit.cover,
          respaldo: CustomPaint(painter: PintorMitadSembrada()),
        ),
      ),
      aspecto: 100 / 62,
    ),
    'bajo-tierra' => _cuadro(
      const PintorMaceta(problema: 'bien', lupa: true).construirEscena(),
      1 / aspectoMaceta,
      maximo: 300,
    ),
    'desierto' => _cuadro(
      const IlustracionEstatica(
        grupo: 'germinacion',
        id: 'desierto',
        ajuste: BoxFit.cover,
        respaldo: CustomPaint(painter: PintorDesierto()),
      ),
      100 / 62,
    ),
    'surco' => _cuadro(
      const IlustracionEstatica(
        grupo: 'germinacion',
        id: 'surco',
        ajuste: BoxFit.cover,
        respaldo: CustomPaint(painter: PintorSurco()),
      ),
      100 / 50,
    ),
    'tamanos' => Row(
      children: [
        _fichaTamano('calabaza', 1.5, 'Pipa de calabaza'),
        const SizedBox(width: 10),
        _fichaTamano('zanahoria', .3, 'Semilla de zanahoria'),
      ],
    ),
    _ => _cuadro(
      const IlustracionEstatica(
        grupo: 'germinacion',
        id: 'corte-tierra',
        ajuste: BoxFit.cover,
        respaldo: CustomPaint(
          painter: PintorSiembra(
            semilla: 'judia',
            tamano: 1.5,
            profundidad: 3.5,
            subido: 3.5,
            salio: true,
            hojas: 1,
            reserva: 0,
          ),
        ),
      ),
      1 / aspectoSiembra,
    ),
  };

  Widget _pregunta(PartidaSemilla p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _dibujoPregunta(p),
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
  const _PintorGranoSuelto({required this.hinchada, this.pelada = false});

  final bool hinchada;
  final bool pelada;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    if (pelada) {
      final forma = rinon(centro, size.width * .94, size.height * .9);
      canvas.drawPath(forma, Paint()..color = const Color(0xFFF9E5BC));
      canvas.drawLine(
        centro - Offset(0, size.height * .25),
        centro + Offset(0, size.height * .44),
        Paint()
          ..color = const Color(0xFFC79D6B)
          ..strokeWidth = 2,
      );
      return;
    }
    pintarGrano(
      canvas,
      centro,
      math.min(size.width / 50, size.height / 34),
      hinchada: hinchada,
    );
  }

  @override
  bool shouldRepaint(_PintorGranoSuelto old) =>
      old.hinchada != hinchada || old.pelada != pelada;
}

class _PielRestante extends CustomClipper<Rect> {
  const _PielRestante(this.pelado);

  final double pelado;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * pelado, 0, size.width, size.height);

  @override
  bool shouldReclip(_PielRestante oldClipper) => oldClipper.pelado != pelado;
}
