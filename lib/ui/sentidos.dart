import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/sentidos.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/sentidos.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_laboratorio_sentidos.dart';
import 'package:naturalmente/ui/dibujos_sentidos.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/pregunta_primero.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Los cinco sentidos»: un laboratorio con pruebas de verdad.
class SentidosPage extends StatefulWidget {
  const SentidosPage({super.key, required this.actividad});

  final Actividad actividad;

  @override
  State<SentidosPage> createState() => _SentidosPageState();
}

const _nombresOrgano = {
  'ojos': 'Los ojos',
  'orejas': 'Las orejas',
  'nariz': 'La nariz',
  'boca': 'La boca',
  'mano': 'La mano',
};

const _nombresSentido = {
  'vista': 'Vista',
  'oido': 'Oído',
  'olfato': 'Olfato',
  'gusto': 'Gusto',
  'tacto': 'Tacto',
};

/// El dibujo del órgano de cada sentido, en su tarjeta.
const _dibujoSentido = {
  'vista': 'ojos',
  'oido': 'orejas',
  'olfato': 'nariz',
  'gusto': 'lengua',
  'tacto': 'piel',
};

const _nombresNodo = {
  'ojo': 'El ojo',
  'piel': 'La piel',
  'cerebro': 'El cerebro',
  'medula': 'La médula espinal',
  'musculo': 'Los músculos',
};

const _nombresZona = {
  'yema': 'La yema del dedo',
  'palma': 'La palma',
  'brazo': 'El brazo',
  'espalda': 'La espalda',
};

/// Mientras carga su ilustración, cada cosa se ve con un icono suyo. Nunca
/// con el dibujo del órgano que la nota: eso daría la respuesta.
const _iconosEstimulo = {
  'tambor': Icons.surround_sound_rounded,
  'jazmin': Icons.local_florist_rounded,
  'peluche': Icons.pets_rounded,
  'fresa': Icons.spa_rounded,
  'arcoiris': Icons.looks_rounded,
  'humo': Icons.cloud_rounded,
  'cazuela': Icons.soup_kitchen_rounded,
  'semaforo': Icons.traffic_rounded,
};

/// Cuánto dura lo que se ve al acertar, antes del check.
const _duraciones = {
  'organo': Duration(milliseconds: 1300),
  'camino': Duration(milliseconds: 1500),
};

/// Lo que dura la caída entera de la regla (50 cm), en segundos.
final _caidaEntera = tiempoCaida(PintorRegla.largo);

enum _EstadoRegla { quieta, esperando, cayendo, atrapada, escapada, adelantada }

class _SentidosPageState extends State<SentidosPage>
    with FeedbackAcierto<SentidosPage>, TickerProviderStateMixin {
  PartidaSentidos? _partida;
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

  /// La prueba de la regla: la espera y la caída.
  late final AnimationController _regla = AnimationController(vsync: this)
    ..addListener(_reglaMovida)
    ..addStatusListener(_reglaParada);

  /// Si se está viendo lo que pasa, antes de evaluar.
  bool _animando = false;

  /// Lo elegido mientras se anima.
  String? _eleccion;

  // Nariz tapada.
  bool _pinza = false;
  String? _mordisco;

  /// Lo último que se ha notado al morder: `manzana`, `patata` o `duda`.
  String? _sabor;
  final Set<String> _mordidos = {};

  // Compás: las puntas siempre a 1 cm.
  static const _milimetros = 10;
  final Map<String, int> _pruebasCompas = {};

  /// Dónde está apoyado ahora el compás.
  String? _compasEn;

  // Regla.
  final _azar = math.Random();
  _EstadoRegla _estadoRegla = _EstadoRegla.quieta;
  double _espera = 1.5;
  double _caida = 0;
  final List<double?> _intentos = [];

  final Map<String, List<Opcion>> _orden = {};

  LaboratorioSentidos get _sentidos => widget.actividad.sentidos!;

  @override
  void dispose() {
    _anim.dispose();
    _regla.dispose();
    super.dispose();
  }

  /// Deja las pruebas como al empezar un paso.
  void _limpiarPruebas() {
    _regla.stop();
    _regla.value = 0;
    _pinza = false;
    _mordisco = null;
    _sabor = null;
    _mordidos.clear();
    _pruebasCompas.clear();
    _compasEn = null;
    _estadoRegla = _EstadoRegla.quieta;
    _caida = 0;
    _intentos.clear();
  }

  void _empezar(NivelSentidos nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _anim.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSentidos(
        nivel: nivel,
        pasos: BarajadorOpciones.ordenPreguntas(
          clave: 'sentidos-${nivel.id}',
          preguntas: nivel.pasos,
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
      _animando = false;
      _eleccion = null;
      _orden.clear();
      _limpiarPruebas();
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
  void _aplicar(PartidaSentidos p, String opcion) {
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
        _eleccion = null;
        _limpiarPruebas();
      },
    );
  }

  /// Si la opción completa el paso, primero se ve lo que pasa y después se
  /// evalúa; si no, Natu lo dice sin enseñar lo que pasaría.
  Future<void> _elegir(String opcion) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final duracion = _duraciones[p.paso.tipo];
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

  /// Hacer una prueba no se evalúa: solo deja contestar.
  void _probar() {
    final p = _partida;
    if (p == null || !p.probar()) return;
    setState(() {});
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
      _limpiarPruebas();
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
        _sentidos.niveles,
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
          for (var i = 0; i < _sentidos.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _sentidos.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF7C9CF5),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF3B5BDB),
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
                                fondo: const Color(0xFFEEF2FF),
                                borde: const Color(0xFFC7D2FE),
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

  Widget _juego(PartidaSentidos p, double ancho) {
    final nivel = p.nivel;
    final paso = p.paso;
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('sentidos-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('sentidos-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Pasos de la prueba'),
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
          key: ValueKey('sentidos-paso-${paso.id}'),
          child: switch (paso.tipo) {
            'organo' => _organo(p, ancho),
            'camino' => _camino(p, ancho),
            'experimento' => _experimento(p, ancho),
            _ => _pregunta(p),
          },
        ),
        ],
      );
      },
      abajo: const [],
    );
  }

  double get _t => _animando ? _anim.value : 0;

  /// Cuánto se ha visto ya lo que pasa al acertar: 0 antes, 1 después.
  double _visto(PartidaSentidos p) => p.hecho ? 1 : _t;

  Widget _animado(Widget Function() constructor) =>
      AnimatedBuilder(animation: _anim, builder: (context, _) => constructor());

  Color _bordeOpcion(PartidaSentidos p, String id, Color normal) {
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
        color: colores.superficie(Colors.white.withValues(alpha: .92)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colores.borde(borde ?? const Color(0xFFCBD5E1)),
          width: borde == null ? 1 : 3,
        ),
      ),
      child: Texto(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
    );
  }

  // --- La cabeza: ¿con qué lo notas? ---

  Widget _organo(PartidaSentidos p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho, 360.0);
    final s = lado / 100;
    final alto = PintorCabeza.alto * s;
    final quieta = !p.hecho && !_animando;
    const tamano = 64.0;
    final elegido = _eleccion ?? (p.hecho ? paso.respuesta : null);

    Widget estimulo(double t) => SizedBox.square(
      dimension: tamano * (1 - .45 * t),
      child: IlustracionEstatica(
        grupo: 'sentidos',
        id: paso.estimulo,
        respaldo: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFFEDE9FE),
            shape: BoxShape.circle,
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                _iconosEstimulo[paso.estimulo] ?? Icons.help_rounded,
                color: const Color(0xFF6D28D9),
              ),
            ),
          ),
        ),
      ),
    );

    Widget destino(String id, Widget Function(bool encima) hijo) =>
        DragTarget<String>(
          onWillAcceptWithDetails: (d) => d.data == 'estimulo',
          onAcceptWithDetails: (_) => _elegir(id),
          builder: (context, candidatos, _) => hijo(candidatos.isNotEmpty),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (paso.antifaz)
          Center(
            child: _rotulo('Antifaz puesto', borde: const Color(0xFF1E40AF)),
          ),
        const SizedBox(height: 6),
        Center(
          child: SizedBox(
            width: lado,
            height: alto,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: _animado(
                    () => CustomPaint(
                      painter: PintorCabeza(
                        antifaz: paso.antifaz,
                        encendida: organoDeSentido[elegido],
                        t: _visto(p),
                      ),
                    ),
                  ),
                ),
                // Cada sentido se elige en su parte del cuerpo.
                for (final id in sentidosCuerpo)
                  for (final (i, zona)
                      in zonasCabeza[organoDeSentido[id]]!.indexed)
                    Positioned(
                      left: zona.left * s,
                      top: zona.top * s,
                      width: zona.width * s,
                      height: zona.height * s,
                      child: destino(
                        id,
                        (encima) => Semantics(
                          button: true,
                          label: i == 0
                              ? context.traducir(
                                  _nombresOrgano[organoDeSentido[id]]!,
                                )
                              : null,
                          child: Material(
                            color: encima
                                ? const Color(0xFFFACC15).withValues(alpha: .35)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              key: Key(
                                i == 0
                                    ? 'sentido-$id-zona'
                                    : 'sentido-$id-zona-$i',
                              ),
                              borderRadius: BorderRadius.circular(10),
                              onTap: quieta ? () => _elegir(id) : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                // Lo que se nota: se arrastra a una parte del cuerpo. Al
                // acertar, vuela hasta ella.
                _animado(() {
                  final t = Curves.easeInOut.transform(
                    _animando ? (_anim.value / .6).clamp(0.0, 1.0) : 0,
                  );
                  final destinoCentro = elegido == null
                      ? Offset.zero
                      : centrosCabeza[organoDeSentido[elegido]]! * s;
                  final origen = const Offset(tamano / 2 + 2, tamano / 2 + 2);
                  final centro = Offset.lerp(origen, destinoCentro, t)!;
                  final medida = tamano * (1 - .45 * t);
                  if (p.hecho) return const SizedBox.shrink();
                  return Positioned(
                    left: centro.dx - medida / 2,
                    top: centro.dy - medida / 2,
                    child: quieta
                        ? Semantics(
                            label: context.traducir('Lo que notas'),
                            child: Draggable<String>(
                              key: const ValueKey('estimulo'),
                              data: 'estimulo',
                              dragAnchorStrategy: pointerDragAnchorStrategy,
                              onDragStarted: context.sonidoSeleccion,
                              feedback: Transform.translate(
                                offset: const Offset(-tamano / 2, -tamano / 2),
                                child: estimulo(0),
                              ),
                              childWhenDragging: Opacity(
                                opacity: .3,
                                child: estimulo(0),
                              ),
                              child: estimulo(0),
                            ),
                          )
                        : estimulo(t),
                  );
                }),
              ],
            ),
          ),
        ),
        _instruccion(
          'Arrastra el dibujo hasta una parte de tu cuerpo, o toca un sentido.',
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, id) in sentidosCuerpo.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: destino(
                  id,
                  (encima) => TarjetaJuego(
                    claveAccion: Key('sentido-$id'),
                    borde: _bordeOpcion(p, id, const Color(0xFFBFD1FA)),
                    destacada: encima,
                    onTap: quieta ? () => _elegir(id) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          ExcludeSemantics(
                            child: Opacity(
                              opacity: paso.antifaz && id == 'vista' ? .4 : 1,
                              child: DibujoSentido(
                                id: _dibujoSentido[id]!,
                                tamano: 40,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Texto(
                            _nombresSentido[id]!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              height: 1.1,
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

  // --- El camino del aviso ---

  static double _area(Rect r) => r.width * r.height;

  Widget _camino(PartidaSentidos p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho * .8, 320.0);
    final s = lado / 100;
    final quieta = !p.hecho && !_animando;
    final encendidos = [
      ...p.tocadas,
      if (_animando && _eleccion != null) _eleccion!,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: lado,
            height: PintorNervios.alto * s,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: _animado(
                    () => CustomPaint(
                      painter: PintorNervios(
                        encendidos: p.hecho ? paso.orden : encendidos,
                        orden: paso.orden,
                        t: _visto(p),
                        estimulo: paso.estimulo,
                      ),
                    ),
                  ),
                ),
                // Las zonas pequeñas, encima de las grandes.
                for (final id in [...nodosNervios]..sort(
                    (a, b) => _area(zonasNervios[b]!).compareTo(
                      _area(zonasNervios[a]!),
                    ),
                  ))
                  Positioned.fromRect(
                    // Algo más holgada que lo dibujado, para el dedo.
                    rect: Rect.fromLTRB(
                      (zonasNervios[id]!.left - 2) * s,
                      (zonasNervios[id]!.top - 2) * s,
                      (zonasNervios[id]!.right + 2) * s,
                      (zonasNervios[id]!.bottom + 2) * s,
                    ),
                    child: Semantics(
                      button: true,
                      label: context.traducir(_nombresNodo[id]!),
                      child: Material(
                        color: Colors.transparent,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          key: Key('nodo-$id-zona'),
                          customBorder: const StadiumBorder(),
                          onTap: quieta && !p.tocadas.contains(id)
                              ? () => _elegir(id)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _instruccion('Toca, en orden, por dónde pasa el aviso.'),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in nodosNervios)
              SizedBox(
                width: 150,
                child: TarjetaJuego(
                  claveAccion: Key('nodo-$id'),
                  borde: _bordeOpcion(p, id, const Color(0xFFD6CFC0)),
                  onTap: quieta && !p.tocadas.contains(id)
                      ? () => _elegir(id)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        if (p.tocadas.contains(id))
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: CircleAvatar(
                              radius: 11,
                              backgroundColor: EstilosJuego.acierto,
                              child: Texto(
                                '${p.tocadas.indexOf(id) + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Texto(
                            _nombresNodo[id]!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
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
      ],
    );
  }

  // --- Las pruebas ---

  Widget _experimento(PartidaSentidos p, double ancho) {
    final paso = p.paso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (paso.prueba) {
          'nariz-tapada' => _narizTapada(p, ancho),
          'dos-puntos' => _compas(p, ancho),
          'regla' => _pruebaRegla(p, ancho),
          _ => _puntoCiego(p, ancho),
        },
        if (p.probado) ...[
          const SizedBox(height: 12),
          for (final o in _barajadas(paso)) _tarjetaTexto(p, o),
        ],
      ],
    );
  }

  // Nariz tapada.

  /// Lo que se nota al morder un trozo: con la pinza no se distingue.
  String _saborDe(String trozo, String modo) => modo == 'con'
      ? 'duda'
      : trozo == '1'
      ? 'manzana'
      : 'patata';

  void _morder(String trozo) {
    final p = _partida!;
    if (p.hecho) return;
    context.sonidoSeleccion();
    final modo = _pinza ? 'con' : 'sin';
    setState(() {
      _mordidos.add('$trozo-$modo');
      _sabor = _saborDe(trozo, modo);
      _mordisco = _pinza
          ? 'Crujiente y fresquito… ¡no sé qué es!'
          : trozo == '1'
          ? '¡Dulce y con olor a fruta! Es manzana.'
          : 'Huele a tierra y sabe a patata cruda.';
    });
    // Hay que comparar: con la nariz libre y con la pinza.
    if (_mordidos.any((m) => m.endsWith('con')) &&
        _mordidos.any((m) => m.endsWith('sin'))) {
      _probar();
    }
  }

  /// Un paso numerado de la prueba: se resalta el que toca y se marca el
  /// hecho.
  Widget _pasoPrueba(String numero, String texto, bool activo, bool hecho) {
    final colores = context.coloresNaturales;
    final color = hecho
        ? EstilosJuego.acierto
        : activo
        ? const Color(0xFF7C3AED)
        : const Color(0xFF94A3B8);
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: colores.superficie(
            activo ? const Color(0xFFF3E8FF) : Colors.white,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colores.borde(color), width: activo ? 2.5 : 1.5),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: colores.contenido(color),
              child: hecho
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : Text(
                      numero,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Texto(
                texto,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Una celda de la tabla de resultados: lo que se ha notado o un hueco.
  Widget _celdaSabor(String? sabor) {
    if (sabor == null) {
      return const Center(
        child: Texto(
          'Sin probar',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: 24,
          child: CustomPaint(painter: PintorSabor(sabor)),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Texto(
            switch (sabor) {
              'manzana' => 'Manzana',
              'patata' => 'Patata',
              _ => 'No lo sé',
            },
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  Widget _narizTapada(PartidaSentidos p, double ancho) {
    final lado = math.min(ancho * .6, 250.0);
    final colores = context.coloresNaturales;
    final libreHecho = _mordidos.any((m) => m.endsWith('sin'));
    final pinzaHecho = _mordidos.any((m) => m.endsWith('con'));
    String? sabor(String trozo, String modo) =>
        _mordidos.contains('$trozo-$modo') ? _saborDe(trozo, modo) : null;

    Widget trozo(String id) {
      final mordido = _mordidos.any((m) => m.startsWith('$id-'));
      return Expanded(
        child: TarjetaJuego(
          claveAccion: Key('trozo-$id'),
          borde: colores.borde(const Color(0xFFE5D3A1)),
          onTap: p.hecho ? null : () => _morder(id),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 48,
                  child: CustomPaint(painter: PintorTrozo(mordido: mordido)),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Texto(
                    'Trozo $id',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final indicacion = p.probado
        ? 'Mira la tabla: ¿qué cambia al ponerte la pinza?'
        : _pinza
        ? 'Con la pinza puesta, muerde otra vez un trozo.'
        : libreHecho
        ? 'Ahora ponte la pinza en la nariz y vuelve a morder.'
        : 'Con la nariz libre, toca un trozo para morderlo.';

    final tabla = Table(
      columnWidths: const {
        0: FlexColumnWidth(.8),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder.symmetric(
        inside: BorderSide(color: colores.borde(const Color(0xFFE2E8F0))),
      ),
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            for (final titulo in const ['Nariz libre', 'Con pinza'])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Texto(
                  titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                ),
              ),
          ],
        ),
        for (final id in const ['1', '2'])
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Texto(
                  'Trozo $id',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: _celdaSabor(sabor(id, 'sin')),
              ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: _celdaSabor(sabor(id, 'con')),
              ),
            ],
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _pasoPrueba('1', 'Nariz libre', !_pinza && !p.probado, libreHecho),
            const SizedBox(width: 8),
            _pasoPrueba('2', 'Con la pinza', _pinza && !p.probado, pinzaHecho),
          ],
        ),
        _instruccion(indicacion),
        // La cabeza mordiendo y, al lado, lo que notas en un bocadillo.
        Center(
          child: SizedBox(
            width: lado + 70,
            height: PintorCabeza.alto * lado / 100,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: lado,
                  height: PintorCabeza.alto * lado / 100,
                  child: CustomPaint(
                    painter: PintorCabeza(
                      antifaz: true,
                      pinza: _pinza,
                      mordiendo: _sabor != null,
                    ),
                  ),
                ),
                if (_sabor != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 68,
                      height: 68,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colores.superficie(Colors.white),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colores.borde(const Color(0xFF7C3AED)),
                          width: 2.5,
                        ),
                      ),
                      child: CustomPaint(painter: PintorSabor(_sabor!)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Lo que notas al morder. El hueco se guarda aunque no haya nada,
        // para que el dibujo no salte.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Center(
            child: _mordisco == null
                ? null
                : _rotulo(_mordisco!, borde: const Color(0xFF7C3AED)),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: FilledButton.tonalIcon(
            key: const Key('pinza'),
            style: FilledButton.styleFrom(
              backgroundColor: colores.superficie(
                _pinza ? const Color(0xFFFDE68A) : const Color(0xFFF3E8FF),
              ),
            ),
            onPressed: p.hecho
                ? null
                : () {
                    context.sonidoSeleccion();
                    setState(() {
                      _pinza = !_pinza;
                      _sabor = null;
                      _mordisco = null;
                    });
                  },
            icon: const SizedBox.square(
              dimension: 28,
              child: CustomPaint(painter: PintorPinza()),
            ),
            label: Texto(_pinza ? 'Quitar la pinza' : 'Poner la pinza'),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [trozo('1'), const SizedBox(width: 10), trozo('2')]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colores.superficie(Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colores.borde(const Color(0xFFCBD5E1))),
          ),
          child: tabla,
        ),
      ],
    );
  }

  // Compás.

  void _tocarZona(String zona) {
    final p = _partida!;
    if (p.hecho) return;
    context.sonidoSeleccion();
    setState(() {
      _pruebasCompas[zona] = puntasNotadas(zona, _milimetros);
      _compasEn = zona;
    });
    // Hay que comparar: un sitio donde se notan dos y otro donde solo una.
    if (_pruebasCompas.containsValue(1) && _pruebasCompas.containsValue(2)) {
      _probar();
    }
  }

  Widget _compas(PartidaSentidos p, double ancho) {
    final lado = math.min(ancho, 420.0);
    final s = lado / 100;
    final colores = context.coloresNaturales;
    const compas = SizedBox(
      width: 72,
      height: 40,
      child: CustomPaint(
        painter: PintorCompas(milimetros: _milimetros * 2.0, conMedida: true),
      ),
    );

    /// Uno o dos puntos rojos: lo que se nota.
    Widget puntas(int n, {double tamano = 9}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < n; i++)
          Container(
            width: tamano,
            height: tamano,
            margin: EdgeInsets.symmetric(horizontal: tamano * .25),
            decoration: const BoxDecoration(
              color: Color(0xFFDC2626),
              shape: BoxShape.circle,
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(
          p.probado
              ? 'Mira la tabla: ¿dónde notas dos puntas y dónde una?'
              : 'Apoya el compás en un sitio: arrástralo o toca el sitio.',
        ),
        Center(
          child: SizedBox(
            width: lado,
            height: PintorEspalda.alto * s,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: PintorEspalda(
                      probados: _pruebasCompas.keys.toSet(),
                      apoyado: _compasEn,
                    ),
                  ),
                ),
                for (final MapEntry(key: zona, value: c)
                    in sitiosCompas.entries) ...[
                  Positioned(
                    left: (c.dx - 7) * s,
                    top: (c.dy - 7) * s,
                    width: 14 * s,
                    height: 14 * s,
                    child: DragTarget<String>(
                      onWillAcceptWithDetails: (d) => d.data == 'compas',
                      onAcceptWithDetails: (_) => _tocarZona(zona),
                      builder: (context, candidatos, _) => Semantics(
                        button: true,
                        label: context.traducir(_nombresZona[zona]!),
                        child: Material(
                          color: candidatos.isNotEmpty
                              ? const Color(0xFF7C3AED).withValues(alpha: .25)
                              : Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: Key('zona-$zona'),
                            customBorder: const CircleBorder(),
                            onTap: p.hecho ? null : () => _tocarZona(zona),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                // Lo que notas donde está el compás, en un bocadillo grande.
                if (_compasEn case final zona?)
                  if (_pruebasCompas[zona] case final n?)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: 112,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: colores.superficie(Colors.white),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colores.borde(const Color(0xFF7C3AED)),
                              width: 2.5,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Texto(
                                _nombresZona[zona]!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 3),
                              puntas(n, tamano: 12),
                              const SizedBox(height: 2),
                              Texto(
                                n == 1 ? 'Una punta' : 'Dos puntas',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Semantics(
                label: context.traducir('Compás'),
                child: Draggable<String>(
                  key: const ValueKey('compas'),
                  data: 'compas',
                  onDragStarted: context.sonidoSeleccion,
                  feedback: const Material(
                    color: Colors.transparent,
                    child: compas,
                  ),
                  childWhenDragging: const Opacity(opacity: .3, child: compas),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colores.superficie(Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colores.borde(const Color(0xFF94A3B8)),
                        width: 2,
                      ),
                    ),
                    child: compas,
                  ),
                ),
              ),
              _rotulo('Puntas siempre a 1 cm'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // La tabla con los cuatro sitios: invita a probarlos todos y deja ver
        // la comparación de un vistazo. Cada fila también prueba su sitio.
        Container(
          decoration: BoxDecoration(
            color: colores.superficie(Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colores.borde(const Color(0xFFCBD5E1))),
          ),
          child: Column(
            children: [
              for (final (i, zona) in const [
                'yema',
                'palma',
                'brazo',
                'espalda',
              ].indexed)
                InkWell(
                  key: Key('fila-$zona'),
                  onTap: p.hecho ? null : () => _tocarZona(zona),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _compasEn == zona
                          ? colores.superficie(const Color(0xFFF3E8FF))
                          : null,
                      border: i == 0
                          ? null
                          : Border(
                              top: BorderSide(
                                color: colores.borde(const Color(0xFFE2E8F0)),
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Texto(
                            _nombresZona[zona]!,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (_pruebasCompas[zona] case final n?) ...[
                          puntas(n),
                          const SizedBox(width: 8),
                          Texto(
                            n == 1 ? 'Notas una punta' : 'Notas dos puntas',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ] else
                          const Texto(
                            'Sin probar',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Regla.

  double get _total => _espera + _caidaEntera + .05;

  void _soltarRegla() {
    if (_partida?.hecho ?? true) return;
    context.sonidoSeleccion();
    _espera = 1 + _azar.nextDouble() * 2;
    _regla.duration = Duration(milliseconds: (_total * 1000).round());
    setState(() {
      _estadoRegla = _EstadoRegla.esperando;
      _caida = 0;
    });
    _regla.forward(from: 0);
  }

  void _reglaMovida() {
    if (_estadoRegla != _EstadoRegla.esperando &&
        _estadoRegla != _EstadoRegla.cayendo) {
      return;
    }
    final pasado = _regla.value * _total;
    if (pasado < _espera) return;
    setState(() {
      _estadoRegla = _EstadoRegla.cayendo;
      _caida = math.min(caidaRegla(pasado - _espera), PintorRegla.largo);
    });
  }

  void _reglaParada(AnimationStatus estado) {
    if (estado != AnimationStatus.completed) return;
    if (_estadoRegla != _EstadoRegla.esperando &&
        _estadoRegla != _EstadoRegla.cayendo) {
      return;
    }
    setState(() {
      _estadoRegla = _EstadoRegla.escapada;
      _caida = PintorRegla.largo;
      _intentos.add(null);
    });
    _probar();
  }

  void _atrapar() {
    if (_estadoRegla == _EstadoRegla.esperando) {
      _regla.stop();
      setState(() => _estadoRegla = _EstadoRegla.adelantada);
      return;
    }
    if (_estadoRegla != _EstadoRegla.cayendo) return;
    _regla.stop();
    final caida = math.min(
      caidaRegla(_regla.value * _total - _espera),
      PintorRegla.largo,
    );
    context.sonidoSeleccion();
    setState(() {
      _estadoRegla = _EstadoRegla.atrapada;
      _caida = caida;
      _intentos.add(caida);
    });
    _probar();
  }

  /// Alto de la franja del juego, para que la regla quepa con sus botones.
  double? _altoCentro;

  Widget _pruebaRegla(PartidaSentidos p, double ancho) {
    final alto = _altoCentro;
    final lado = math.min(
      math.min(ancho * .55, 220.0),
      // Debajo van el botón para atraparla, el de empezar y el mensaje.
      alto == null ? 220.0 : math.max(110.0, (alto - 190) * 100 / PintorRegla.alto),
    );
    final enMarcha =
        _estadoRegla == _EstadoRegla.esperando ||
        _estadoRegla == _EstadoRegla.cayendo;
    final colores = context.coloresNaturales;
    final mensaje = switch (_estadoRegla) {
      _EstadoRegla.quieta => null,
      _EstadoRegla.esperando ||
      _EstadoRegla.cayendo => 'Espera… la regla caerá cuando menos lo esperes.',
      _EstadoRegla.adelantada =>
        '¡Te has adelantado! Espera a ver caer la regla.',
      _EstadoRegla.escapada => 'Se te ha escapado: ha caído entera.',
      _EstadoRegla.atrapada =>
        'La has atrapado a ${_caida.round()} cm: has tardado '
            '${(tiempoCaida(_caida) * 1000).round()} milisegundos.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primero se empieza y después se atrapa: el botón de empezar va
        // encima de la regla, y así los dos se ven a la vez.
        Center(
          child: FilledButton.icon(
            key: const Key('regla-soltar'),
            onPressed: enMarcha || p.hecho ? null : _soltarRegla,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Texto(
              _estadoRegla == _EstadoRegla.quieta
                  ? 'Preparado'
                  : 'Probar otra vez',
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Se atrapa al apoyar el dedo, sin esperar a levantarlo: así no se
        // suma tiempo a la reacción.
        Center(
          child: Listener(
            key: const Key('regla-atrapar'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: enMarcha ? (_) => _atrapar() : null,
            child: Column(
              children: [
                SizedBox(
                  width: lado,
                  height: PintorRegla.alto * lado / 100,
                  child: CustomPaint(
                    painter: PintorRegla(
                      caida: _caida,
                      cerrados: _estadoRegla == _EstadoRegla.atrapada,
                      soltada:
                          _estadoRegla != _EstadoRegla.quieta &&
                          _estadoRegla != _EstadoRegla.esperando &&
                          _estadoRegla != _EstadoRegla.adelantada,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: enMarcha ? 1 : .35,
                  duration: const Duration(milliseconds: 150),
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: colores.superficie(const Color(0xFFFEE2E2)),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: colores.borde(const Color(0xFFDC2626)),
                        width: 3,
                      ),
                    ),
                    child: const Texto(
                      '¡Atrápala!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (mensaje != null)
          Center(child: _rotulo(mensaje, borde: const Color(0xFFB45309))),
        if (_intentos.isNotEmpty) ...[
          const SizedBox(height: 8),
          Texto(
            'Tus intentos',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            children: [
              for (final (i, cm) in _intentos.indexed)
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Texto(
                    cm == null
                        ? 'Intento ${i + 1}: —'
                        : 'Intento ${i + 1}: ${cm.round()} cm',
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  // Punto ciego.

  Widget _puntoCiego(PartidaSentidos p, double ancho) {
    final lado = math.min(ancho, 380.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion('Tapa el ojo izquierdo y mira la cruz con el derecho.'),
        Center(
          child: Container(
            width: lado,
            height: 130,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              // Siempre blanco y negro: la prueba necesita contraste.
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ExcludeSemantics(
                  child: Text(
                    '+',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox.square(
                  dimension: 26,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (!p.probado)
          Center(
            child: FilledButton.tonalIcon(
              key: const Key('punto-ciego-hecho'),
              onPressed: _probar,
              icon: const Icon(Icons.visibility_rounded),
              label: const Texto('Ya lo he probado'),
            ),
          ),
      ],
    );
  }

  // --- Preguntas ---

  List<Opcion> _barajadas(PasoSentidos paso) =>
      _orden[paso.id] ??= BarajadorOpciones.ordenRespuestas(
        opciones: paso.opciones,
        idDe: (o) => o.id,
      );

  Widget _tarjetaTexto(PartidaSentidos p, Opcion o) => TarjetaJuego(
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

  /// La pregunta y sus respuestas, primero y enteras; debajo, un dibujo de
  /// lo que se pregunta, que no da la respuesta.
  Widget _pregunta(PartidaSentidos p) => PreguntaPrimero(
    altoDisponible: _altoCentro,
    altoMinimo: 130,
    pregunta: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final o in _barajadas(p.paso)) _tarjetaTexto(p, o)],
    ),
    dibujo: (context, alto) => Center(
      child: SizedBox(
        height: math.min(alto, 260.0),
        child: _dibujoPregunta(p.paso),
      ),
    ),
  );

  Widget _webpSentido(String id, double tamano) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'sentidos',
      id: id,
      respaldo: Icon(
        _iconosEstimulo[id] ?? Icons.help_rounded,
        size: tamano * .7,
        color: const Color(0xFF6D28D9),
      ),
    ),
  );

  Widget _dibujoPregunta(PasoSentidos paso) => LayoutBuilder(
    builder: (context, c) {
      final alto = c.maxHeight;
      return switch (paso.id) {
        // Tú con el antifaz, rodeado de lo que has descubierto sin ver.
        'sin-ver' => AspectRatio(
          aspectRatio: 1.25,
          child: Stack(
            children: [
              const Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30),
                  child: FittedBox(
                    child: SizedBox(
                      width: 100,
                      height: PintorCabeza.alto,
                      child: CustomPaint(
                        painter: PintorCabeza(antifaz: true),
                      ),
                    ),
                  ),
                ),
              ),
              for (final (id, alineacion) in const [
                ('tambor', Alignment.topLeft),
                ('jazmin', Alignment.bottomLeft),
                ('peluche', Alignment.topRight),
                ('fresa', Alignment.bottomRight),
              ])
                Align(
                  alignment: alineacion,
                  child: _webpSentido(id, alto * .3),
                ),
            ],
          ),
        ),
        // Una mano que va a tocar una cazuela recién salida del fuego.
        'dolor' => AspectRatio(
          aspectRatio: 1.5,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.bottomLeft,
                child: _webpSentido('cazuela', alto * .7),
              ),
              Align(
                alignment: Alignment.topRight,
                child: SizedBox.square(
                  dimension: alto * .62,
                  child: const CustomPaint(painter: PintorMano()),
                ),
              ),
            ],
          ),
        ),
        // El cuerpo con sus nervios y la cazuela que quema.
        'atajo' => const AspectRatio(
          aspectRatio: 100 / PintorNervios.alto,
          child: CustomPaint(
            painter: PintorNervios(
              encendidos: [],
              orden: [],
              estimulo: 'cazuela',
            ),
          ),
        ),
        _ => paso.estimulo.isEmpty
            ? const AspectRatio(
                aspectRatio: 100 / PintorCabeza.alto,
                child: CustomPaint(painter: PintorCabeza()),
              )
            : _webpSentido(paso.estimulo, alto),
      };
    },
  );
}

/// Dibujos de cada nivel para la tarjeta del selector: la cabeza con el
/// antifaz, la nariz tapada y el compás, y la regla que cae.
List<(CustomPainter, double)> _muestrasNivel(String nivelId) =>
    switch (nivelId) {
      'facil' => const [(PintorCabeza(antifaz: true), PintorCabeza.alto)],
      'medio' => const [
        (PintorCabeza(antifaz: true, pinza: true), PintorCabeza.alto),
        (PintorCompas(milimetros: 20), 53.0),
      ],
      _ => const [
        (
          PintorRegla(caida: 0, cerrados: false, soltada: false),
          PintorRegla.alto,
        ),
      ],
    };
