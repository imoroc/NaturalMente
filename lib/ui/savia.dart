import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/savia.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/savia.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_savia.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/pregunta_primero.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «El viaje de la savia»: experimentos para ver cómo viajan el agua y el
/// alimento por dentro de la planta.
class SaviaPage extends StatefulWidget {
  const SaviaPage({super.key, required this.actividad});

  final Actividad actividad;

  @override
  State<SaviaPage> createState() => _SaviaPageState();
}

const _nombresParte = {
  'hojas': 'Las hojas',
  'tallo': 'El tallo',
  'tierra': 'La tierra',
  'raiz': 'La raíz',
};

const _nombresColorante = {'azul': 'Azul', 'rojo': 'Rojo', 'morado': 'Morado'};

const _nombresBolsa = {
  'sol': 'Al sol',
  'sombra': 'A la sombra',
  'sin-hojas': 'Sin hojas',
};

const _nombresVaso = {'xilema': 'Vasos leñosos', 'floema': 'Vasos liberianos'};

const _nombresSitio = {
  'raiz': 'Raíz',
  'hojas': 'Hojas',
  'fruto': 'Fruto',
  'brote': 'Brote',
};

const _nombresCarga = {'agua': 'Agua y sales', 'azucar': 'Azúcar'};

const _nombresTejido = {
  'corteza': 'Corteza',
  'madera': 'Madera',
  'medula': 'Médula',
};

/// Dónde está cada tipo de vaso, debajo de su nombre.
const _dondeVaso = {'xilema': 'En la madera', 'floema': 'En la corteza'};

/// Cuánto dura lo que se ve al acertar, antes del check.
const _duraciones = {
  'regar': Duration(milliseconds: 2600),
  'camino': Duration(milliseconds: 1400),
  'prediccion': Duration(milliseconds: 2200),
  'bolsas': Duration(milliseconds: 2600),
  'vasos': Duration(milliseconds: 2000),
  'gases': Duration(milliseconds: 1400),
  'tejido': Duration(milliseconds: 2400),
};

/// Las preguntas cuyo dibujo cambia al acertar: el agua que sube por el
/// tallo y los estomas que se cierran.
const _escenasAnimadas = {'tiron', 'estomas'};

Duration? _duracion(PasoSavia paso) => paso.tipo == 'pregunta'
    ? (_escenasAnimadas.contains(paso.escena)
          ? const Duration(milliseconds: 2200)
          : null)
    : _duraciones[paso.tipo];

class _SaviaPageState extends State<SaviaPage>
    with FeedbackAcierto<SaviaPage>, TickerProviderStateMixin {
  PartidaSavia? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Lo que pasa al acertar, de 0 a 1.
  late final AnimationController _anim = AnimationController(vsync: this);

  /// El colorante subiendo por el apio durante la noche.
  late final AnimationController _subida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  /// El tallo de apio separándose al cortarlo.
  late final AnimationController _corte = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  /// Si se está viendo lo que pasa, antes de evaluar.
  bool _animando = false;

  /// Lo elegido mientras se anima.
  String? _eleccion;

  /// El colorante del clavel de Fácil.
  String _colorante = 'azul';

  /// Por dónde va el dedo al cortar el apio (null si no está cortando).
  double? _cuchillo;
  double _inicioCorte = 0;

  final Map<String, List<Opcion>> _orden = {};

  LaboratorioSavia get _savia => widget.actividad.savia!;

  @override
  void dispose() {
    _anim.dispose();
    _subida.dispose();
    _corte.dispose();
    super.dispose();
  }

  void _empezar(NivelSavia nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _anim.value = 0;
    _subida.value = 0;
    _corte.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSavia(nivel: nivel);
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
      _cuchillo = null;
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

  /// Con el paso ya adquirido, responde y reacciona al resultado.
  void _aplicar(PartidaSavia p, String opcion) {
    Resultado? r;
    setState(() => r = p.responder(opcion));
    final resultado = r;
    if (resultado == null) {
      terminarIntentoConPista();
      return;
    }
    if (resultado.estado == 'parcial') {
      // Bien, pero falta otro toque en el mismo paso: todavía no es un paso.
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
        _subida.value = 0;
        _corte.value = 0;
        _eleccion = null;
        _cuchillo = null;
      },
    );
  }

  /// Si la opción completa el paso, primero se ve lo que pasa y después se
  /// evalúa; si no, Natu lo dice sin enseñar lo que pasaría.
  Future<void> _elegir(String opcion) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final duracion = _duracion(p.paso);
    if (duracion == null || !p.completaria(opcion)) {
      if (!iniciarPasoEvaluado()) return;
      _aplicar(p, opcion);
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() {
      _animando = true;
      _eleccion = opcion;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else {
      _anim.duration = duracion;
      await _anim.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _animando = false);
    _aplicar(p, opcion);
  }

  /// Deja pasar la noche: el colorante sube por el apio. No se evalúa.
  void _esperar() {
    final p = _partida!;
    if (!p.esperar()) return;
    context.sonidoSeleccion();
    setState(() {});
    if (MediaQuery.disableAnimationsOf(context)) {
      _subida.value = 1;
    } else {
      _subida.forward(from: 0).orCancel.catchError((_) {});
    }
  }

  /// Corta el apio: no se evalúa, solo deja ver el tallo por dentro.
  void _cortar() {
    final p = _partida!;
    if (!p.cortar()) return;
    context.sonidoSeleccion();
    setState(() => _cuchillo = null);
    if (MediaQuery.disableAnimationsOf(context)) {
      _corte.value = 1;
    } else {
      _corte.forward(from: 0).orCancel.catchError((_) {});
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
        _savia.niveles,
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
          for (var i = 0; i < _savia.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _savia.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF66BB6A),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF2E7D32),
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
                            for (final (pintor, alto) in _muestrasNivel(
                              nivel.id,
                            )) ...[
                              MiniaturaPintor(
                                pintor: pintor,
                                alto: alto,
                                tamano: 40,
                              ),
                              const SizedBox(width: 4),
                            ],
                            const SizedBox(width: 4),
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

  Widget _juego(PartidaSavia p, double ancho) {
    final nivel = p.nivel;
    final paso = p.paso;
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('savia-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('savia-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Pasos del experimento'),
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
      centro: (context, _, alto) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyedSubtree(
            key: ValueKey('savia-paso-${paso.id}'),
            child: switch (paso.tipo) {
              'regar' => _regar(p, ancho),
              'camino' => _camino(p, ancho),
              'prediccion' => _prediccion(p, ancho),
              'corte' => _cortarApio(p, ancho),
              'bolsas' => _bolsas(p, ancho),
              'vasos' => _vasos(p, ancho),
              'gases' => _gases(p, ancho),
              'tejido' => _tejido(p, ancho),
              _ => _pregunta(p, ancho, alto),
            },
          ),
        ],
      ),
      abajo: const [],
    );
  }

  double get _t => _animando ? _anim.value : 0;

  /// Cuánto se ha visto ya lo que pasa al acertar: 0 antes, 1 después.
  double _visto(PartidaSavia p) => p.hecho ? 1 : _t;

  Widget _animado(Widget Function() constructor) => AnimatedBuilder(
    animation: Listenable.merge([_anim, _subida, _corte]),
    builder: (context, _) => constructor(),
  );

  Color _bordeOpcion(PartidaSavia p, String id, Color normal) {
    final colores = context.coloresNaturales;
    if (p.ultimaEleccion == id && p.resultado?.estado == 'mal') {
      return colores.borde(EstilosJuego.fallo);
    }
    final hecha =
        p.tocadas.contains(id) ||
        ((p.hecho || _animando) && (_eleccion ?? p.ultimaEleccion) == id);
    if (hecha) return colores.borde(EstilosJuego.acierto);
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

  /// Un rótulo pequeño sobre un dibujo.
  Widget _rotulo(String texto, {Color? borde}) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white.withValues(alpha: .9)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colores.borde(borde ?? const Color(0xFFCBD5E1)),
          width: borde == null ? 1 : 3,
        ),
      ),
      child: Texto(
        texto,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
    );
  }

  // --- Fácil: regar y seguir al agua ---

  /// Dónde va el rótulo de cada parte, fuera del dibujo para no taparlo.
  static const _anclasRotulo = {
    'hojas': Offset(68, 22),
    'tallo': Offset(57, 69),
    'tierra': Offset(73, 95),
    'raiz': Offset(73, 95),
  };

  /// La planta en su maceta con una zona tocable por cada parte. Los
  /// rótulos van al lado y también se pueden tocar.
  Widget _planta(
    PartidaSavia p,
    double ancho, {
    required List<String> partes,
    required String prefijo,
    required CustomPainter Function() pintor,
    Widget? regadera,
  }) {
    final lado = math.min(ancho * .74, 320.0);
    final s = lado / 100;
    final alto = PintorPlantaMaceta.alto * s;
    final activa = !p.hecho && !_animando;
    Color? bordeRotulo(String id) {
      if (p.tocadas.contains(id)) return EstilosJuego.acierto;
      if (p.ultimaEleccion == id && p.resultado?.estado == 'mal') {
        return EstilosJuego.fallo;
      }
      return null;
    }

    // Con la regadera, cada parte (y su rótulo) acepta que se la suelten.
    Widget objetivo(String id, Widget Function(bool encima) hijo) =>
        regadera == null
        ? hijo(false)
        : DragTarget<String>(
            onWillAcceptWithDetails: (d) => d.data == 'regadera',
            onAcceptWithDetails: (_) => _elegir(id),
            builder: (context, candidatos, _) => hijo(candidatos.isNotEmpty),
          );

    return Align(
      alignment: const Alignment(-.6, 0),
      child: SizedBox(
        width: lado,
        height: alto,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: _animado(() => CustomPaint(painter: pintor())),
            ),
            // Las hojas, que ocupan más, van debajo para que el tallo se
            // pueda tocar entre ellas.
            for (final id in [
              ...partes.where((id) => id == 'hojas'),
              ...partes.where((id) => id != 'hojas'),
            ])
              Builder(
                builder: (context) {
                  final zona = PintorPlantaMaceta.zona(id);
                  Widget tocable(bool encima) => Semantics(
                    button: true,
                    label: context.traducir(_nombresParte[id]!),
                    child: Material(
                      color: encima
                          ? const Color(0xFF60A5FA).withValues(alpha: .25)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        key: Key('$prefijo-$id-zona'),
                        borderRadius: BorderRadius.circular(18),
                        onTap: activa ? () => _elegir(id) : null,
                      ),
                    ),
                  );
                  return Positioned(
                    left: zona.left * s,
                    top: zona.top * s,
                    width: zona.width * s,
                    height: zona.height * s,
                    child: objetivo(id, tocable),
                  );
                },
              ),
            for (final id in partes)
              Positioned(
                left: _anclasRotulo[id]!.dx * s,
                top: _anclasRotulo[id]!.dy * s,
                // El rótulo queda siempre a la vista, fuera del dibujo: es el
                // sitio seguro para tocar cada parte.
                child: ExcludeSemantics(
                  child: objetivo(
                    id,
                    (encima) => GestureDetector(
                      key: Key('$prefijo-$id'),
                      onTap: activa ? () => _elegir(id) : null,
                      child: _rotulo(
                        _nombresParte[id]!,
                        borde: encima
                            ? const Color(0xFF60A5FA)
                            : bordeRotulo(id),
                      ),
                    ),
                  ),
                ),
              ),
            if (regadera != null) Positioned(left: 0, top: 0, child: regadera),
          ],
        ),
      ),
    );
  }

  Widget _regar(PartidaSavia p, double ancho) {
    const regadera = SizedBox.square(
      dimension: 72,
      child: CustomPaint(painter: PintorRegadera()),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(
          'Coge la regadera y llévala adonde quieras regar, o toca ese sitio.',
        ),
        const SizedBox(height: 8),
        _planta(
          p,
          ancho,
          partes: zonasRiego,
          prefijo: 'riego',
          regadera: !p.hecho && !_animando
              ? Semantics(
                  label: context.traducir('Regadera'),
                  child: Draggable<String>(
                    key: const ValueKey('regadera'),
                    data: 'regadera',
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    onDragStarted: context.sonidoSeleccion,
                    feedback: Transform.translate(
                      offset: const Offset(-40, -40),
                      child: const SizedBox.square(
                        dimension: 80,
                        child: CustomPaint(
                          painter: PintorRegadera(inclinada: 1),
                        ),
                      ),
                    ),
                    childWhenDragging: const Opacity(
                      opacity: .3,
                      child: regadera,
                    ),
                    child: regadera,
                  ),
                )
              : const SizedBox.shrink(),
          pintor: () {
            final t = _visto(p);
            return PintorPlantaMaceta(
              mustia: 1 - _tramoUi(t, .65, 1),
              riego: _animando ? _tramoUi(t, 0, .4) : 0,
              mojada: _tramoUi(t, .1, .45),
              agua: _tramoUi(t, .3, .9),
            );
          },
        ),
      ],
    );
  }

  Widget _camino(PartidaSavia p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _instruccion('Toca las partes de la planta en orden.'),
      _planta(
        p,
        ancho,
        partes: partesPlanta,
        prefijo: 'parte',
        pintor: () => PintorPlantaMaceta(
          mojada: 1,
          encendidas: {
            ...p.tocadas,
            if (_animando && _eleccion != null) _eleccion!,
          },
          agua: _visto(p),
        ),
      ),
    ],
  );

  // --- Predicciones con dibujos ---

  List<Opcion> _barajadas(PasoSavia paso) =>
      _orden[paso.id] ??= BarajadorOpciones.ordenRespuestas(
        opciones: paso.opciones,
        idDe: (o) => o.id,
      );

  CustomPainter _pintorPrediccion(
    String escena,
    String? resultado,
    double progreso,
  ) => switch (escena) {
    'anillado' => PintorAnillado(resultado: resultado, progreso: progreso),
    'solo-hojas' => PintorSoloHojas(resultado: resultado, progreso: progreso),
    _ => PintorClavel(
      escena: escena,
      color: colorantesSavia[_colorante]!,
      resultado: resultado,
      progreso: progreso,
    ),
  };

  Widget _prediccion(PartidaSavia p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho * .62, 260.0);
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (paso.escena == 'clavel') ...[
          Texto(
            'Elige el colorante:',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final MapEntry(key: id, value: color)
                  in colorantesSavia.entries)
                ChoiceChip(
                  key: Key('colorante-$id'),
                  selected: _colorante == id,
                  avatar: CircleAvatar(backgroundColor: color, radius: 9),
                  label: Texto(_nombresColorante[id]!),
                  onSelected: p.hecho || _animando
                      ? null
                      : (_) {
                          context.sonidoSeleccion();
                          setState(() => _colorante = id);
                        },
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Center(
          child: SizedBox(
            width: lado,
            height: lado * 1.12,
            child: _animado(() {
              final elegido = _eleccion ?? (p.hecho ? paso.respuesta : null);
              return CustomPaint(
                painter: _pintorPrediccion(paso.escena, elegido, _visto(p)),
              );
            }),
          ),
        ),
        _instruccion('Toca el dibujo que crees que verás.'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, o) in _barajadas(paso).indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: TarjetaJuego(
                  claveAccion: Key('prediccion-${o.id}'),
                  borde: _bordeOpcion(p, o.id, const Color(0xFFA5D6A7)),
                  onTap: p.hecho ? null : () => _elegir(o.id),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1 / 1.12,
                          child: CustomPaint(
                            painter: _pintorPrediccion(paso.escena, o.id, 1),
                          ),
                        ),
                        Texto(
                          o.nombre,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: colores.contenido(const Color(0xFF1F2937)),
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

  // --- Medio: el apio ---

  Widget _cortarApio(PartidaSavia p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho, 420.0);
    final s = lado / 100;
    final color = colorantesSavia['rojo']!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!p.esperado)
          _instruccion(
            'Toca «Esperar a mañana» y mira por dónde sube el color.',
          )
        else if (!p.cortado)
          _instruccion(
            'Desliza el dedo de lado a lado por el tallo para cortarlo, o toca las tijeras.',
          ),
        Center(
          child: SizedBox(
            width: lado,
            height: lado * .9,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _animado(
                    () => CustomPaint(
                      painter: PintorApio(
                        color: color,
                        cortado: p.cortado ? _corte.value : 0,
                        cuchillo: _cuchillo,
                        subida: p.esperado ? _subida.value : 0,
                      ),
                    ),
                  ),
                ),
                // Se corta deslizando el dedo por la línea de puntos.
                Positioned(
                  left: 8 * s,
                  top: (PintorApio.yCorte - 12) * s,
                  width: 44 * s,
                  height: 24 * s,
                  child: Semantics(
                    label: context.traducir('Corte del tallo'),
                    child: GestureDetector(
                      key: const ValueKey('apio'),
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: p.cortado || !p.esperado
                          ? null
                          : (d) {
                              _inicioCorte = d.localPosition.dx;
                              setState(() => _cuchillo = 0);
                            },
                      onHorizontalDragUpdate: p.cortado || !p.esperado
                          ? null
                          : (d) {
                              final k =
                                  (d.localPosition.dx - _inicioCorte).abs() /
                                  (24 * s);
                              setState(() => _cuchillo = k.clamp(0, 1));
                              if (k >= 1) _cortar();
                            },
                      onHorizontalDragEnd: (_) =>
                          setState(() => _cuchillo = null),
                      onHorizontalDragCancel: () =>
                          setState(() => _cuchillo = null),
                    ),
                  ),
                ),
                if (p.cortado)
                  Positioned(
                    left: 50 * s,
                    top: 4 * s,
                    width: 46 * s,
                    child: Center(child: _rotulo('El corte, visto de cerca')),
                  ),
              ],
            ),
          ),
        ),
        if (!p.esperado)
          Center(
            child: FilledButton.tonalIcon(
              key: const Key('esperar'),
              onPressed: _esperar,
              icon: const Icon(Icons.bedtime_rounded),
              label: const Texto('Esperar a mañana'),
            ),
          )
        else if (!p.cortado)
          Center(
            child: _animado(
              () => FilledButton.tonalIcon(
                key: const Key('cortar'),
                onPressed: _subida.isAnimating ? null : _cortar,
                icon: const Icon(Icons.content_cut_rounded),
                label: const Texto('Cortar'),
              ),
            ),
          )
        else ...[
          const SizedBox(height: 8),
          for (final o in _barajadas(paso)) _tarjetaTexto(p, o),
        ],
      ],
    );
  }

  // --- Medio: las bolsas ---

  Widget _bolsas(PartidaSavia p, double ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _instruccion('Toca la planta que elijas.'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, id) in plantasBolsa.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TarjetaJuego(
                claveAccion: Key('bolsa-$id'),
                borde: _bordeOpcion(p, id, const Color(0xFFA5D6A7)),
                onTap: p.hecho ? null : () => _elegir(id),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 100 / 130,
                        child: _animado(
                          () => CustomPaint(
                            painter: PintorBolsa(planta: id, gotas: _visto(p)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Texto(
                        _nombresBolsa[id]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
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

  // --- Difícil: los vasos ---

  Widget _vasos(PartidaSavia p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho * .8, 320.0);
    final s = lado / 100;
    final quieta = !p.hecho && !_animando;
    final color = paso.carga == 'agua' ? colorXilema : colorFloema;
    final (origen, _) = sitiosPlantaSavia[paso.desde]!;
    const gota = 44.0;

    Widget gotaSavia(double tamano) => Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6)],
      ),
      child: Icon(
        paso.carga == 'agua' ? Icons.water_drop_rounded : Icons.grain_rounded,
        color: Colors.white,
        size: tamano * .5,
      ),
    );

    Widget destinoVaso(String vaso, Widget Function(bool encima) hijo) =>
        DragTarget<String>(
          onWillAcceptWithDetails: (d) => d.data == 'savia',
          onAcceptWithDetails: (_) => _elegir(vaso),
          builder: (context, candidatos, _) => hijo(candidatos.isNotEmpty),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              gotaSavia(22),
              _rotulo(_nombresCarga[paso.carga]!),
              const Icon(Icons.arrow_forward_rounded),
              _rotulo(_nombresSitio[paso.hacia]!),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
                      painter: PintorVasos(
                        carga: paso.carga,
                        desde: paso.desde,
                        hacia: paso.hacia,
                        vaso: _eleccion ?? (p.hecho ? paso.respuesta : null),
                        t: _visto(p),
                      ),
                    ),
                  ),
                ),
                // Cada lado del tallo recibe la gota.
                for (final (vaso, x) in const [
                  ('xilema', 38.0),
                  ('floema', 50.0),
                ])
                  Positioned(
                    left: x * s,
                    top: 14 * s,
                    width: 12 * s,
                    height: 82 * s,
                    child: destinoVaso(
                      vaso,
                      (encima) => AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: encima
                              ? const Color(0xFF60A5FA).withValues(alpha: .3)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                if (quieta)
                  Positioned(
                    left: origen.dx * s - gota / 2,
                    top: origen.dy * s - gota / 2,
                    child: Semantics(
                      label: context.traducir(_nombresCarga[paso.carga]!),
                      child: Draggable<String>(
                        key: const ValueKey('gota-savia'),
                        data: 'savia',
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        onDragStarted: context.sonidoSeleccion,
                        feedback: Transform.translate(
                          offset: const Offset(-gota / 2, -gota / 2),
                          child: gotaSavia(gota),
                        ),
                        childWhenDragging: Opacity(
                          opacity: .3,
                          child: gotaSavia(gota),
                        ),
                        child: gotaSavia(gota),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _instruccion('Arrastra la gota hasta unos vasos o tócalos.'),
        Row(
          children: [
            for (final (i, vaso) in vasosPlanta.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: destinoVaso(
                  vaso,
                  (encima) => TarjetaJuego(
                    claveAccion: Key('vaso-$vaso'),
                    borde: _bordeOpcion(p, vaso, const Color(0xFFD6CFC0)),
                    destacada: encima,
                    onTap: p.hecho ? null : () => _elegir(vaso),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            height: 40,
                            child: CustomPaint(
                              painter: PintorTuboVaso(xilema: vaso == 'xilema'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Texto(
                                  _nombresVaso[vaso]!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                Texto(
                                  _dondeVaso[vaso]!,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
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

  // --- Difícil: el corte de la rama ---

  Widget _tejido(PartidaSavia p, double ancho) {
    final lado = math.min(ancho, 460.0);
    final alto = lado * PintorCorteRama.alto / 100;
    final activa = !p.hecho && !_animando;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion('Toca una parte del corte o su nombre.'),
        Center(
          child: SizedBox(
            width: lado,
            height: alto,
            child: GestureDetector(
              key: const Key('corte-rama'),
              behavior: HitTestBehavior.opaque,
              onTapUp: activa
                  ? (d) {
                      final parte = PintorCorteRama.parteEn(
                        d.localPosition,
                        Size(lado, alto),
                      );
                      if (parte != null) _elegir(parte);
                    }
                  : null,
              child: _animado(
                () => CustomPaint(
                  painter: PintorCorteRama(
                    elegido: _eleccion ?? (p.hecho ? p.paso.respuesta : null),
                    t: _visto(p),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (i, parte) in partesTallo.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: TarjetaJuego(
                  claveAccion: Key('tejido-$parte'),
                  borde: _bordeOpcion(p, parte, const Color(0xFFD6CFC0)),
                  onTap: activa ? () => _elegir(parte) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Texto(
                      _nombresTejido[parte]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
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

  // --- Difícil: los gases ---

  Widget _gases(PartidaSavia p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho, 460.0);
    final dia = paso.momento == 'dia';
    final colores = context.coloresNaturales;

    Widget boton(String gas) {
      final co2 = gas.startsWith('co2');
      return TarjetaJuego(
        claveAccion: Key('gas-$gas'),
        borde: _bordeOpcion(p, gas, const Color(0xFFD6CFC0)),
        onTap: p.hecho || p.tocadas.contains(gas) ? null : () => _elegir(gas),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 22,
                child: CustomPaint(painter: PintorMolecula(co2: co2)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  co2 ? 'Dióxido de carbono' : 'Oxígeno',
                  maxLines: 2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget columna(String titulo, IconData icono, List<String> ids) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icono,
                size: 20,
                color: colores.contenido(const Color(0xFF334155)),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Texto(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final id in ids) boton(id),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: _rotulo(
            dia ? 'De día' : 'De noche',
            borde: dia ? const Color(0xFFF59E0B) : const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: lado,
            height: lado * PintorHojaGases.alto / 100,
            child: _animado(
              () => CustomPaint(
                painter: PintorHojaGases(
                  momento: paso.momento,
                  gases: p.tocadas.toSet(),
                  nuevo: _animando ? _eleccion : null,
                  t: _t,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            columna('Entra en la hoja', Icons.arrow_upward_rounded, const [
              'o2-entra',
              'co2-entra',
            ]),
            const SizedBox(width: 10),
            columna('Sale de la hoja', Icons.arrow_downward_rounded, const [
              'o2-sale',
              'co2-sale',
            ]),
          ],
        ),
      ],
    );
  }

  // --- Preguntas ---

  Widget _tarjetaTexto(PartidaSavia p, Opcion o) => TarjetaJuego(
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
  );

  /// El dibujo de lo que se acaba de hacer, debajo de una pregunta, con su
  /// proporción (alto por cada 100 de ancho).
  (CustomPainter, double)? _dibujoPregunta(PartidaSavia p) {
    final t = _visto(p);
    return switch (p.paso.escena) {
      'clavel' => (
        PintorClavel(
          escena: 'clavel',
          color: colorantesSavia[_colorante]!,
          resultado: 'tenido',
        ),
        112.0,
      ),
      'bolsa' => (const PintorBolsa(planta: 'sol', gotas: 1), 130.0),
      'tiron' => (PintorTiron(t: t), PintorTiron.alto),
      'estomas' => (PintorEstomas(t: t), PintorEstomas.alto),
      'dormitorio' => (const PintorDormitorio(), PintorDormitorio.alto),
      _ => null,
    };
  }

  Widget _pregunta(PartidaSavia p, double ancho, double? alto) {
    final opciones = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final o in _barajadas(p.paso)) _tarjetaTexto(p, o)],
    );
    if (_dibujoPregunta(p) == null) return opciones;
    // Primero la pregunta y sus respuestas; el dibujo, con lo que sobre.
    return PreguntaPrimero(
      altoDisponible: alto,
      pregunta: opciones,
      dibujo: (context, disponible) => Center(
        child: _animado(() {
          final (pintor, proporcion) = _dibujoPregunta(p)!;
          final w = math.min(
            math.min(ancho, 420.0),
            disponible * 100 / proporcion,
          );
          return SizedBox(
            width: w,
            height: w * proporcion / 100,
            child: CustomPaint(painter: pintor),
          );
        }),
      ),
    );
  }
}

double _tramoUi(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Dos dibujos de lo que se hace en cada nivel, para la tarjeta del
/// selector: la planta mustia y la regadera, el clavel y el apio teñidos, y
/// el corte de la rama y la hoja que respira.
List<(CustomPainter, double)> _muestrasNivel(String nivelId) =>
    switch (nivelId) {
      'facil' => const [
        (PintorPlantaMaceta(mustia: .7), 120.0),
        (PintorRegadera(), 100.0),
      ],
      'medio' => [
        (
          PintorClavel(
            escena: 'clavel',
            color: colorantesSavia.values.first,
            resultado: 'tenido',
          ),
          112.0,
        ),
        (const PintorApio(), 90.0),
      ],
      _ => const [
        (PintorCorteRama(), PintorCorteRama.alto),
        (PintorHojaGases(momento: 'dia'), PintorHojaGases.alto),
      ],
    };
