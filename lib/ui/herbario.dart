import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/herbario.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_herbario.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Herbario desmontable»: plantas que se montan pieza a pieza para descubrir
/// para qué sirve cada raíz, tallo y hoja. Fácil pone a prueba una parte cada
/// vez, Medio diseña una planta entera para un sitio y Difícil investiga
/// plantas de verdad con truco.
class HerbarioPage extends StatefulWidget {
  const HerbarioPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<HerbarioPage> createState() => _HerbarioPageState();
}

const _nombresLugar = {'raiz': 'Raíz', 'tallo': 'Tallo', 'hojas': 'Hojas'};

/// Lo que dura la prueba de la planta.
/// Fácil enseña un suceso; Medio, un año entero con sus cuatro estaciones.
const _duracionPrueba = Duration(milliseconds: 3400);
const _duracionAno = Duration(milliseconds: 4200);

class _HerbarioPageState extends State<HerbarioPage>
    with FeedbackAcierto<HerbarioPage>, TickerProviderStateMixin {
  PartidaHerbario? _partida;
  final _pregunta = GlobalKey();
  bool _guardando = false;
  bool _guardado = false;
  List<Opcion> _opcionesFinal = const [];
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// La prueba de la planta (el viento, la cabra, pasa un año…).
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: _duracionPrueba,
  );
  bool _animando = false;

  /// Lo que decía Natu antes de probar: se mantiene hasta ver el resultado.
  Resultado? _previo;

  /// Sitio de la planta sobre el que se arrastra una pieza.
  String? _arrastrando;

  /// La parte de la planta de Difícil que se mira con la lupa.
  String? _observando;

  /// Las partes ya miradas, en orden, y el reto al que pertenecen.
  final List<String> _vistos = [];
  String? _retoVisto;

  Herbario get _herbario => widget.actividad.herbario!;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _olvidarObservaciones() {
    _observando = null;
    _vistos.clear();
    _retoVisto = null;
  }

  /// Mira de cerca una parte; si ya se estaba mirando, quita la lupa.
  void _observar(RetoMisterio reto, String lugar) {
    context.sonidoToque();
    setState(() {
      if (_retoVisto != reto.id) {
        _olvidarObservaciones();
        _retoVisto = reto.id;
      }
      if (_observando == lugar) {
        _observando = null;
        return;
      }
      _observando = lugar;
      if (!_vistos.contains(lugar)) _vistos.add(lugar);
    });
  }

  void _empezar(NivelHerbario nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _anim.stop();
    _anim.value = 0;
    setState(() {
      _partida = PartidaHerbario(
        nivel: nivel,
        barajar: (clave, ids) =>
            BarajadorOpciones.barajarIds(clave: clave, ids: ids),
      );
      _opcionesFinal = BarajadorOpciones.ordenRespuestas<Opcion>(
        opciones: nivel.pregunta.opciones,
        idDe: (o) => o.id,
      );
      _guardando = false;
      _guardado = false;
      _animando = false;
      _previo = null;
      _arrastrando = null;
      _olvidarObservaciones();
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
    });
  }

  void _cambiarNivel() {
    context.sonidoToque();
    ocultarAcierto();
    _anim.stop();
    setState(() {
      _partida = null;
      _animando = false;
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

  /// Evalúa una elección del niño: un sitio, una parte o la pregunta final.
  void _evaluar(void Function(PartidaHerbario partida) accion) {
    final partida = _partida;
    if (partida == null || _animando || !iniciarPasoEvaluado()) return;
    final antes = partida.resultado;
    setState(() => accion(partida));
    _reaccionar(partida, antes);
  }

  /// Después de una acción evaluada: precisión, sonido, acierto y avance.
  void _reaccionar(PartidaHerbario partida, Resultado? antes) {
    final resultado = partida.resultado;
    if (identical(resultado, antes) || resultado == null) {
      // La acción no hacía nada (por ejemplo, un sitio ya descartado).
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    if (!resultado.acierto) {
      terminarIntentoConPista();
      context.sonidoPista();
      return;
    }
    if (partida.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar(partida);
      return;
    }
    confirmarPaso(
      alContinuar: () {
        partida.avanzar();
        _anim.value = 0;
        // Lo mirado sigue sirviendo para buscar el truco de la misma planta.
        if (partida.reto?.id != _retoVisto) _olvidarObservaciones();
        if (partida.enPregunta) mostrarDestinoPaso(_pregunta);
      },
    );
  }

  /// Pone una pieza en la planta: todavía no se evalúa.
  void _poner(String pieza) {
    final partida = _partida;
    if (partida == null || _animando || pasoBloqueado) return;
    context.sonidoSeleccion();
    setState(() {
      _arrastrando = null;
      partida.poner(pieza);
    });
  }

  /// Pone a prueba la planta: primero se ve lo que pasa y después se evalúa.
  Future<void> _probar() async {
    final partida = _partida;
    if (partida == null || _animando || !partida.puedeProbar) return;
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    final antes = partida.resultado;
    setState(() {
      _previo = antes;
      _animando = true;
      partida.probar();
    });
    _anim.duration = partida.reto is RetoDiseno
        ? _duracionAno
        : _duracionPrueba;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else {
      await _anim.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(partida, _partida)) return;
    setState(() => _animando = false);
    _reaccionar(partida, antes);
  }

  Future<void> _guardar(PartidaHerbario partida) async {
    if (_guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividad = widget.actividad;
    final nivel = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelHerbario(actividad, nivel);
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

  @override
  DatosFinJuego? construirFinJuego() {
    if (!(_partida?.completa == true)) return null;
    final nivel = _partida!.nivel;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        _herbario.niveles,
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
      onCambiarNivel: () {
        ocultarAcierto();
        setState(() => _partida = null);
      },
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partida = _partida;
    return Scaffold(
      appBar: AppBar(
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
          child: partida == null
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: _selector(),
                    ),
                  ),
                )
              : _juego(partida),
        ),
      ),
    );
  }

  // ── Selector de nivel ──────────────────────────────────────────────────

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final colores = context.coloresNaturales;
    final fichasCatalogo = {
      for (final f in alcance.catalogo.fichas) f.id: f.titulo,
    };
    final niveles = _herbario.niveles;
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
          for (var i = 0; i < niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = niveles[i];
                final hecho = progreso.nivelHerbarioHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF38BDF8),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF0284C7),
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
                        Texto(
                          nivel.titulo,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Texto(nivel.resumen),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final fichaId in Progreso.fichasDeNivel(
                              widget.actividad.id,
                              nivel.id,
                            ))
                              _pastillaCromo(
                                fichasCatalogo[fichaId] ?? fichaId,
                                progreso.fichaDesbloqueada(fichaId),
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
            const SizedBox(height: EstilosJuego.separacion + 4),
          ],
        ],
      ),
    );
  }

  Widget _pastillaCromo(String titulo, bool desbloqueado) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(
          desbloqueado ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colores.borde(
            desbloqueado ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            desbloqueado
                ? Icons.auto_stories_rounded
                : Icons.lock_outline_rounded,
            size: 13,
            color: colores.contenido(
              desbloqueado ? const Color(0xFFB45309) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              context
                  .traducir('Cromo: {0}')
                  .replaceFirst('{0}', context.traducir(titulo)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: colores.contenido(
                  desbloqueado
                      ? const Color(0xFF92400E)
                      : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Partida ────────────────────────────────────────────────────────────

  String _subtitulo(PartidaHerbario partida) {
    final reto = partida.reto;
    String de(String plantilla) => context
        .traducir(plantilla)
        .replaceFirst('{0}', '${partida.indiceReto + 1}')
        .replaceFirst('{1}', '${partida.nivel.retos.length}');
    return switch (reto) {
      RetoMisterio() =>
        '${de('Planta {0} de {1}')} · ${context.traducir(partida.enTruco ? 'Su truco' : '¿Dónde vive?')}',
      RetoHerbario() => de('Reto {0} de {1}'),
      null =>
        partida.completa
            ? context.traducir('¡Herbario completado!')
            : context.traducir('Pregunta final'),
    };
  }

  Widget _juego(PartidaHerbario partida) {
    final nivel = partida.nivel;
    final tema = Theme.of(context).textTheme;
    final resultado = _animando ? _previo : partida.resultado;
    return MarcoJuego(
      claveDesplazamiento: ValueKey(identityHashCode(partida)),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('herbario-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 6),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 10,
          children: [
            Texto(nivel.titulo, style: tema.titleLarge),
            AnuncioPaso(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  _subtitulo(partida),
                  key: const Key('herbario-fase'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('herbario-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso del herbario'),
            semanticsValue: '${(partida.progreso * 100).round()} %',
          ),
        ),
      ],
      centro: (context, ancho, alto) => switch (partida.reto) {
        final RetoMisterio reto => _misterio(partida, reto, ancho),
        final RetoHerbario reto => _taller(partida, reto, ancho, alto),
        null => _repaso(partida, ancho),
      },
      abajo: [
        Column(
          key: _pregunta,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnuncioPaso(
              anunciar: true,
              child: Burbuja(
                quien: widget.actividad.quien,
                frase: resultado?.frase ?? nivel.intro,
                gesto: resultado?.gesto ?? 'hola',
                compacta: true,
              ),
            ),
            if (partida.reto == null) ...[
              const SizedBox(height: 12),
              PreguntaTest(
                key: ValueKey('pregunta-final-${identityHashCode(partida)}'),
                etiqueta: 'Pregunta final',
                enunciado: nivel.pregunta.enunciado,
                claveEnunciado: const Key('pregunta-herbario'),
                opciones: [
                  for (final opcion in _opcionesFinal)
                    OpcionTest(id: opcion.id, texto: opcion.nombre),
                ],
                respuesta: nivel.pregunta.respuesta,
                elegida: partida.elegida,
                claveOpcion: (id) => Key('final-herbario-$id'),
                onResponder: (opcion) => _evaluar((p) => p.responder(opcion)),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _instruccion(String texto, {Key? clave}) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Texto(
      texto,
      key: clave,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w900),
    ),
  );

  Widget _nota(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Texto(
      texto,
      textAlign: TextAlign.center,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );

  // ── Fácil y Medio: montar y probar ─────────────────────────────────────

  double get _tiempo {
    final p = _partida;
    if (_animando) return _anim.value;
    if (p != null && (p.superada || p.cambios.isNotEmpty)) return 1;
    return 0;
  }

  Widget _taller(
    PartidaHerbario partida,
    RetoHerbario reto,
    double ancho,
    double? alto,
  ) {
    final habitat = _herbario.habitat(reto.habitat);
    final colores = context.coloresNaturales;
    final lugares = partida.lugaresElegibles;
    final diseno = reto is RetoDiseno;
    // Deja sitio debajo para las piezas y el botón.
    final reservado = diseno ? 380.0 : 250.0;
    final anchoEscena = math.min(
      math.min(ancho, 520.0),
      alto == null
          ? 520.0
          : ((alto - reservado) * 100 / altoEscena).clamp(240.0, 520.0),
    );
    final escena = SizedBox(
      width: anchoEscena,
      height: anchoEscena * altoEscena / 100,
      child: DragTarget<String>(
        onWillAcceptWithDetails: (d) {
          final lugar = d.data.split('-').first;
          if (_arrastrando != lugar) setState(() => _arrastrando = lugar);
          return true;
        },
        onLeave: (_) {
          if (_arrastrando != null) setState(() => _arrastrando = null);
        },
        onAcceptWithDetails: (d) => _poner(d.data),
        builder: (context, _, _) => ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Semantics(
            image: true,
            label:
                '${context.traducir(habitat.nombre)}. ${context.traducir(habitat.descripcion)}',
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _anim,
                    builder: (context, _) => CustomPaint(
                      key: Key('escena-${reto.id}'),
                      painter: PintorEscena(
                        habitat: reto.habitat,
                        puestas: partida.puestas,
                        cambios: partida.cambios,
                        lugares: Herbario.lugares,
                        tiempo: _tiempo,
                        animando: _animando,
                        superada: partida.superada,
                        flor: reto is RetoDiseno ? reto.planta : '',
                        resaltado: _arrastrando,
                        oscuro: colores.oscuro,
                      ),
                    ),
                  ),
                ),
                if (diseno && _animando)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: AnimatedBuilder(
                      animation: _anim,
                      builder: (context, _) => _pastillaEstacion(_anim.value),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final puedeProbar = partida.puedeProbar && !_animando && !pasoBloqueado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(habitat.nombre, clave: Key('reto-${reto.id}')),
        _nota(habitat.descripcion),
        Center(child: escena),
        const SizedBox(height: 10),
        Texto(
          diseno
              ? 'Elige una raíz, un tallo y unas hojas, y deja pasar un año. Las piezas que aguantan se quedan puestas.'
              : 'Elige una pieza: tócala o arrástrala a la planta, y ponla a prueba.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (final lugar in lugares)
          _bandeja(partida, lugar, ancho, conRotulo: diseno),
        const SizedBox(height: 4),
        Center(
          child: FilledButton.icon(
            key: const Key('probar'),
            onPressed: puedeProbar ? _probar : null,
            icon: Icon(
              diseno ? Icons.update_rounded : Icons.play_arrow_rounded,
            ),
            label: Texto(switch (reto) {
              RetoPrueba(:final boton) => boton,
              _ => 'Que pase un año',
            }),
          ),
        ),
      ],
    );
  }

  Widget _pastillaEstacion(double t) {
    final estacion = estacionHerbario(t);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.traducir(estacion),
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }

  Widget _bandeja(
    PartidaHerbario partida,
    String lugar,
    double ancho, {
    required bool conRotulo,
  }) {
    final piezas = partida.bandeja(lugar);
    final fijo = partida.fijos.contains(lugar);
    final colores = context.coloresNaturales;
    final lado = ((ancho - 8.0 * (piezas.length - 1)) / piezas.length).clamp(
      80.0,
      132.0,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (conRotulo)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Texto(
                    _nombresLugar[lugar]!,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  if (fijo) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: colores.contenido(const Color(0xFF15803D)),
                    ),
                  ],
                ],
              ),
            ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final id in piezas)
                _pieza(
                  partida,
                  id,
                  lado: lado,
                  puesta: partida.puestas[lugar] == id,
                  fijo: fijo,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pieza(
    PartidaHerbario partida,
    String id, {
    required double lado,
    required bool puesta,
    required bool fijo,
  }) {
    final pieza = _herbario.pieza(id);
    final colores = context.coloresNaturales;
    final activa = !fijo && !partida.pendiente && !_animando;
    final probadaMal = puesta && partida.cambios.containsKey(pieza.lugar);
    final borde = fijo && puesta
        ? EstilosJuego.acierto
        : puesta
        ? (probadaMal
              ? const Color(0xFFF59E0B)
              : Theme.of(context).colorScheme.primary)
        : EstilosJuego.borde;
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: lado,
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        destacada: puesta,
        borde: borde,
        fondo: puesta
            ? (fijo
                  ? const Color(0xFFE9F8EE)
                  : Theme.of(context).colorScheme.primaryContainer)
            : const Color(0xFFFFFDF6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  SizedBox(
                    width: lado - 12,
                    height: (lado - 12) * .72,
                    child: CustomPaint(painter: PintorPieza(id)),
                  ),
                  if (fijo && puesta)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Icon(
                        Icons.lock_rounded,
                        size: 18,
                        color: colores.contenido(const Color(0xFF15803D)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Texto(
                pieza.nombre,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final etiqueta = context
        .traducir('Pieza: {0}')
        .replaceFirst('{0}', context.traducir(pieza.nombre));
    if (!activa) {
      return Semantics(
        selected: puesta,
        label: etiqueta,
        child: Opacity(
          opacity: fijo && !puesta ? .4 : 1,
          child: tarjeta(clave: Key('pieza-$id')),
        ),
      );
    }
    return Draggable<String>(
      data: id,
      onDragStarted: context.sonidoSeleccion,
      onDragEnd: (_) {
        if (_arrastrando != null) setState(() => _arrastrando = null);
      },
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: .92,
          child: SizedBox(
            width: lado,
            height: lado,
            child: CustomPaint(painter: PintorPieza(id)),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        selected: puesta,
        label: etiqueta,
        child: tarjeta(clave: Key('pieza-$id'), onTap: () => _poner(id)),
      ),
    );
  }

  // ── Difícil: plantas con truco ─────────────────────────────────────────

  Widget _misterio(PartidaHerbario partida, RetoMisterio reto, double ancho) {
    final colores = context.coloresNaturales;
    final descubierta = partida.enTruco && partida.pendiente;
    final lado = math.min(ancho, 320.0);
    final mios = _retoVisto == reto.id;
    final observando = mios ? _observando : null;
    final vistos = mios ? _vistos : const <String>[];
    final ejemplar = SizedBox(
      width: lado,
      height: lado,
      child: Semantics(
        image: true,
        label: context.traducir(
          descubierta ? reto.nombre : 'Una planta misteriosa',
        ),
        child: CustomPaint(
          key: Key('ejemplar-${reto.id}'),
          painter: PintorEjemplar(
            planta: reto.planta,
            observando: observando,
            parte: partida.enTruco ? partida.ultimaParte : null,
            oscuro: colores.oscuro,
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(
          partida.enTruco
              ? reto.truco.enunciado
              : '¿Dónde crees que vive esta planta?',
          clave: Key('reto-${reto.id}'),
        ),
        const SizedBox(height: 6),
        _botonesObservar(reto, observando),
        const SizedBox(height: 6),
        Center(child: ejemplar),
        const SizedBox(height: 6),
        Center(
          child: Texto(
            descubierta ? reto.nombre : 'Una planta misteriosa',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              fontStyle: descubierta ? FontStyle.normal : FontStyle.italic,
              color: colores.contenido(const Color(0xFF78350F)),
            ),
          ),
        ),
        if (vistos.isNotEmpty) ...[
          const SizedBox(height: 8),
          _cuaderno(reto, vistos, observando),
        ],
        const SizedBox(height: 10),
        if (partida.enTruco)
          _partes(partida, reto, ancho)
        else
          _sitios(partida, reto, ancho),
      ],
    );
  }

  /// Botones para mirar de cerca cada parte. Son voluntarios: se puede
  /// contestar sin usarlos.
  Widget _botonesObservar(RetoMisterio reto, String? observando) {
    const mirar = {
      'raiz': 'Mirar la raíz de cerca',
      'tallo': 'Mirar el tallo de cerca',
      'hojas': 'Mirar las hojas de cerca',
    };
    const compacto = VisualDensity(horizontal: -2, vertical: -1);
    return Column(
      children: [
        Texto(
          'Mira de cerca:',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final lugar in Herbario.lugares)
              Tooltip(
                message: context.traducir(mirar[lugar]!),
                excludeFromSemantics: true,
                child: Semantics(
                  label: context.traducir(mirar[lugar]!),
                  button: true,
                  selected: observando == lugar,
                  excludeSemantics: true,
                  child: observando == lugar
                      ? FilledButton.tonalIcon(
                          key: Key('observar-$lugar'),
                          style: FilledButton.styleFrom(
                            visualDensity: compacto,
                          ),
                          onPressed: () => _observar(reto, lugar),
                          icon: const Icon(Icons.zoom_out_rounded),
                          label: Texto(_nombresLugar[lugar]!),
                        )
                      : OutlinedButton.icon(
                          key: Key('observar-$lugar'),
                          style: OutlinedButton.styleFrom(
                            visualDensity: compacto,
                          ),
                          onPressed: () => _observar(reto, lugar),
                          icon: const Icon(Icons.search_rounded),
                          label: Texto(_nombresLugar[lugar]!),
                        ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Lo que se ha visto de cada parte, para razonar con todo a la vista.
  Widget _cuaderno(RetoMisterio reto, List<String> vistos, String? observando) {
    final colores = context.coloresNaturales;
    return Container(
      key: const Key('cuaderno-herbario'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colores.borde(const Color(0xFFFCD34D))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 20,
                color: colores.contenido(const Color(0xFFB45309)),
              ),
              const SizedBox(width: 6),
              Texto(
                'Lo que has visto',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF92400E)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final lugar in Herbario.lugares)
            if (vistos.contains(lugar))
              Padding(
                key: Key('nota-$lugar'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 30,
                      height: 24,
                      child: ExcludeSemantics(
                        child: CustomPaint(painter: PintorParte(lugar)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${context.traducir(_nombresLugar[lugar]!)}: ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            TextSpan(
                              text: context.traducir(reto.observa[lugar]!),
                              style: TextStyle(
                                // Lo que se está mirando ahora, en otro color.
                                color: observando == lugar
                                    ? colores.contenido(const Color(0xFF92400E))
                                    : null,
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
      ),
    );
  }

  Widget _sitios(PartidaHerbario partida, RetoMisterio reto, double ancho) {
    final colores = context.coloresNaturales;
    final porFila = ancho >= 560 ? 3 : 2;
    final lado = (ancho - 8.0 * (porFila - 1)) / porFila;
    final candidatos = BarajadorOpciones.ordenRespuestas<String>(
      opciones: reto.candidatos,
      idDe: (id) => id,
    );
    return Wrap(
      spacing: 8,
      children: [
        for (final id in candidatos)
          Builder(
            builder: (context) {
              final habitat = _herbario.habitat(id);
              final descartado = partida.descartados.contains(id);
              final elegido = partida.pendiente && id == reto.habitat;
              return SizedBox(
                width: lado,
                child: Opacity(
                  opacity: descartado ? .45 : 1,
                  child: TarjetaJuego(
                    claveAccion: Key('habitat-$id'),
                    borde: elegido ? EstilosJuego.acierto : EstilosJuego.borde,
                    destacada: elegido,
                    onTap: descartado || partida.pendiente
                        ? null
                        : () => _evaluar((p) => p.elegirHabitat(id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: AspectRatio(
                            aspectRatio: 100 / altoEscena,
                            child: ExcludeSemantics(
                              child: CustomPaint(
                                painter: PintorSitio(
                                  id,
                                  oscuro: colores.oscuro,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Texto(
                                habitat.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Texto(
                                habitat.descripcion,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _partes(PartidaHerbario partida, RetoMisterio reto, double ancho) {
    final lado = ((ancho - 16) / 3).clamp(84.0, 140.0);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        for (final lugar in Herbario.lugares)
          SizedBox(
            width: lado,
            child: TarjetaJuego(
              claveAccion: Key('parte-$lugar'),
              destacada: partida.ultimaParte == lugar,
              borde: partida.ultimaParte == lugar
                  ? (partida.pendiente
                        ? EstilosJuego.acierto
                        : const Color(0xFFF59E0B))
                  : EstilosJuego.borde,
              onTap: partida.pendiente
                  ? null
                  : () => _evaluar((p) => p.elegirParte(lugar)),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: lado - 30,
                      height: (lado - 30) * .8,
                      child: ExcludeSemantics(
                        child: CustomPaint(painter: PintorParte(lugar)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Texto(
                      _nombresLugar[lugar]!,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Repaso antes de la pregunta final ──────────────────────────────────

  Widget _repaso(PartidaHerbario partida, double ancho) {
    final colores = context.coloresNaturales;
    final retos = partida.nivel.retos;
    final lado = math.min(170.0, (ancho - 16) / 3);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final reto in retos)
          SizedBox(
            width: lado,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: lado,
                    height: reto is RetoMisterio
                        ? lado
                        : lado * altoEscena / 100,
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: switch (reto) {
                          RetoMisterio(:final planta) => PintorEjemplar(
                            planta: planta,
                            oscuro: colores.oscuro,
                          ),
                          RetoPrueba(:final fijas, :final eleccion) =>
                            PintorEscena(
                              habitat: reto.habitat,
                              puestas: {
                                for (final f in fijas) f.split('-').first: f,
                                eleccion.lugar: eleccion.respuesta,
                              },
                              cambios: const {},
                              lugares: const [],
                              tiempo: 1,
                              superada: true,
                              oscuro: colores.oscuro,
                            ),
                          RetoDiseno(:final elecciones, :final planta) =>
                            PintorEscena(
                              habitat: reto.habitat,
                              puestas: {
                                for (final e in elecciones)
                                  e.lugar: e.respuesta,
                              },
                              cambios: const {},
                              lugares: const [],
                              tiempo: 1,
                              superada: true,
                              flor: planta,
                              oscuro: colores.oscuro,
                            ),
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Texto(
                  switch (reto) {
                    RetoMisterio(:final nombre) => nombre,
                    _ => _herbario.habitat(reto.habitat).nombre,
                  },
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
