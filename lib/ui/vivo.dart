import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/vivo.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_vivo.dart';
import 'package:naturalmente/ui/escenas_vivo.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «¿Vivo o no vivo?»: un detective de la vida que hace pruebas antes de
/// decidir.
class VivoPage extends StatefulWidget {
  const VivoPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<VivoPage> createState() => _VivoPageState();
}

class _VivoPageState extends State<VivoPage> with FeedbackAcierto<VivoPage> {
  PartidaVivo? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Fácil: cuánto tiempo ha pasado en el parque (0 hoy, 1 un mes).
  double _tiempo = 0;

  /// Difícil: el mando de enfoque, el aumento y si ya se ha mirado cómo
  /// se alimenta la muestra.
  double _enfoque = 0;
  bool _aumento100 = false;
  bool _alimentoVisto = false;

  /// Medio: en cada caso, si «Está vivo» va a la izquierda. La mitad de
  /// las veces a cada lado, para que la posición no dé la respuesta.

  Vivo get _vivo => widget.actividad.vivo!;

  void _empezar(NivelVivo nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaVivo(
        vivo: _vivo,
        nivel: nivel,
        ordenCasos: nivel.esFicha
            ? BarajadorOpciones.barajarIds(
                clave: 'vivo-casos',
                ids: [for (final c in nivel.casos) c.id],
              )
            : null,
      );
      _tiempo = 0;
      _reiniciarMicroscopio();
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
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

  void _reiniciarMicroscopio() {
    _enfoque = 0;
    _aumento100 = false;
    _alimentoVisto = false;
  }

  void _evaluar(void Function(PartidaVivo p) accion) {
    final p = _partida!;
    if (p.completa || !iniciarPasoEvaluado()) return;
    final anterior = p.resultado;
    setState(() => accion(p));
    final r = p.resultado;
    if (r == null || identical(r, anterior)) {
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(r.acierto);
    if (!r.acierto) {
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
        final otra = p.terminada;
        p.siguiente();
        if (otra) _reiniciarMicroscopio();
      },
      // En el parque se sigue buscando sobre la misma escena.
      conservarTablero: p.nivel.esParque,
    );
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
    setState(() => _partida = null);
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
        _vivo.niveles,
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
          for (var i = 0; i < _vivo.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _vivo.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF4ADE80),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF15803D),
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
                            DibujoVivo(
                              id: switch (nivel.id) {
                                'facil' => 'vivo-mariquita',
                                'medio' => 'vivo-semilla',
                                _ => 'vivo-paramecio',
                              },
                              tamano: 40,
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

  Widget _juego(PartidaVivo p, double ancho) {
    final nivel = p.nivel;
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('vivo-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('vivo-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso del detective'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? nivel.intro,
            gesto: p.resultado?.gesto ?? 'pensando',
            compacta: true,
          ),
        ),
      ],
      centro: (context, _, alto) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        if (nivel.esParque) ..._parque(p, ancho),
        if (p.casoActual case final caso?) ..._ficha(p, caso, ancho),
        if (p.muestraActual case final muestra?) ..._muestra(p, muestra, ancho, alto),
        ],
      ),
      abajo: const [],
    );
  }

  // --- Fácil: el parque a lo largo del tiempo ---

  /// Lo grande que se ve cada cosa en el parque, respecto a las demás.
  static double _escalaParque(String id) => switch (id) {
    'vivo-arbol' => 1.75,
    'vivo-nube' => 1.3,
    'vivo-agua' => 1.25,
    'vivo-mariquita' || 'vivo-semilla' => .74,
    'vivo-piedra' => .85,
    _ => 1.0,
  };

  /// El sitio de cada cosa en el parque, antes de que pase el tiempo.
  static Rect _sitioParque(
    ElementoParque e,
    double ancho,
    double alto,
    double tamano,
  ) {
    final t = tamano * _escalaParque(e.id);
    return Rect.fromLTWH(e.x * (ancho - t), e.y * (alto - t), t, t);
  }

  List<Widget> _parque(PartidaVivo p, double ancho) {
    final alto = math.min(ancho * .92, 520.0);
    final tamano = math.max(50.0, math.min(78.0, ancho / 6));
    final sitios = {
      for (final e in p.nivel.elementos)
        e.id: _sitioParque(e, ancho, alto, tamano),
    };
    return [
      Texto(
        'Seres vivos encontrados: ${p.vivosEncontrados} de ${p.vivosEnParque}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        key: const Key('vivo-parque'),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IlustracionEstatica(
                  grupo: 'vivo',
                  id: 'parque',
                  respaldo: CustomPaint(
                    painter: PintorParqueVivo(tiempo: _tiempo, sitios: sitios),
                  ),
                  sobreImagen: CustomPaint(
                    painter: PintorParqueVivo(
                      tiempo: _tiempo,
                      sitios: sitios,
                      soloSitios: true,
                    ),
                  ),
                ),
              ),
              for (final e in p.nivel.elementos)
                _elementoParque(p, e, sitios[e.id]!, ancho),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Icon(
            Icons.schedule_rounded,
            color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Texto(
              'Pasa el tiempo',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          Texto(
            _tiempo < .34
                ? 'Hoy'
                : _tiempo < .67
                ? '1 semana'
                : '1 mes',
            key: const Key('vivo-cuando'),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
            ),
          ),
        ],
      ),
      Slider(
        key: const Key('vivo-tiempo'),
        value: _tiempo,
        divisions: 30,
        label: null,
        semanticFormatterCallback: (v) => context.traducir(
          v < .34
              ? 'Hoy'
              : v < .67
              ? '1 semana'
              : '1 mes',
        ),
        onChanged: (v) => setState(() => _tiempo = v),
      ),
    ];
  }

  Widget _elementoParque(
    PartidaVivo p,
    ElementoParque e,
    Rect sitio,
    double ancho,
  ) {
    final encontrado = p.encontrado(e.id);
    final fallo = p.resultado?.acierto == false && p.ultimaEleccion == e.id;
    final t = _tiempo;
    final tamano = sitio.width;
    double aparece(double desde) => ((t - desde) * 4).clamp(0, 1).toDouble();
    // Lo que el tiempo le hace a cada cosa.
    final escala = switch (e.cambio) {
      'crece' => .85 + t * .25,
      'mas' => .9 + t * .2,
      _ => 1.0,
    };
    final desplazamiento = switch (e.cambio) {
      'viento' => Offset(t * ancho * .3, 0),
      _ => Offset.zero,
    };
    final dibujo = e.id == 'vivo-agua'
        ? SizedBox.square(
            dimension: tamano,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.scale(
                  scale: 1 - t * .7,
                  alignment: const Alignment(0, .24),
                  child: IlustracionEstatica(
                    grupo: 'vivo',
                    id: 'parque-charco',
                    respaldo: const CustomPaint(painter: PintorCharco(0)),
                  ),
                ),
                CustomPaint(painter: PintorCharco(t, soloVapor: true)),
              ],
            ),
          )
        : DibujoVivo(id: e.id, tamano: tamano * .92);
    final brote = ((t - .2) / .8).clamp(0.0, 1.0);
    final flores = ((t - .3) / .7).clamp(0.0, 1.0);
    return Positioned.fromRect(
      rect: sitio.shift(desplazamiento),
      child: Semantics(
        button: true,
        label: context.traducir(e.nombre),
        child: GestureDetector(
          key: Key('parque-${e.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _evaluar((p) => p.tocarElemento(e.id)),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (encontrado || fallo)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (encontrado
                              ? EstilosJuego.acierto
                              : EstilosJuego.fallo)
                          .withValues(alpha: .18),
                      border: Border.all(
                        color: context.coloresNaturales.borde(
                          encontrado ? EstilosJuego.acierto : EstilosJuego.fallo,
                        ),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              // La semilla brota: la plantita sale por encima.
              if (e.cambio == 'brota' && brote > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: tamano * .45,
                  height: tamano * 1.2,
                  child: Transform.scale(
                    alignment: Alignment.bottomCenter,
                    scale: brote,
                    child: IlustracionEstatica(
                      grupo: 'germinacion',
                      id: 'plantula',
                      ajuste: BoxFit.contain,
                      respaldo: const CustomPaint(painter: PintorBrote(1)),
                    ),
                  ),
                ),
              Center(
                child: Transform.scale(
                  scale: escala,
                  alignment: Alignment.bottomCenter,
                  child: dibujo,
                ),
              ),
              // El árbol se llena de flores.
              if (e.cambio == 'crece' && flores > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Transform.scale(
                      scale: escala,
                      alignment: Alignment.bottomCenter,
                      child: FloresArbolVivo(cantidad: flores, tamano: tamano),
                    ),
                  ),
                ),
              // Lo que aparece con el tiempo junto a lo vivo.
              if (t > .5 && e.cambio == 'crias')
                for (final (dx, dy) in const [(-.4, .55), (.55, .58)])
                  Positioned(
                    left: tamano * (.3 + dx),
                    top: tamano * (.3 + dy),
                    child: Opacity(
                      opacity: aparece(.5),
                      child: DibujoVivo(id: e.id, tamano: tamano * .45),
                    ),
                  ),
              if (t > .5 && e.cambio == 'mas')
                Positioned(
                  left: tamano * .62,
                  top: tamano * .4,
                  child: Opacity(
                    opacity: aparece(.5),
                    child: DibujoVivo(id: e.id, tamano: tamano * .55),
                  ),
                ),
              if (t > .4 && e.cambio == 'huevos')
                Positioned(
                  left: -tamano * .45,
                  top: tamano * .85,
                  child: Opacity(
                    opacity: aparece(.4),
                    child: SizedBox(
                      width: tamano * .6,
                      height: tamano * .3,
                      child: IlustracionEstatica(
                        grupo: 'vivo',
                        id: 'parque-huevos',
                        ajuste: BoxFit.contain,
                        respaldo: const CustomPaint(painter: _PintorHuevos()),
                      ),
                    ),
                  ),
                ),
              if (encontrado)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 22,
                    color: context.coloresNaturales.contenido(
                      EstilosJuego.acierto,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Medio: cosas que despistan ---

  List<Widget> _ficha(PartidaVivo p, CasoVivo caso, double ancho) {
    final resuelto = p.casoResuelto;
    final tamano = math.min(ancho * .42, 170.0);
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: tamano + 40,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          resuelto ? const Color(0xFFF0FDF4) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.coloresNaturales.borde(
            resuelto ? EstilosJuego.acierto : const Color(0xFFE2DEC9),
          ),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(const Color(0xFFD6CFBD)),
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DibujoVivo(id: caso.id, tamano: tamano),
          const SizedBox(height: 6),
          Texto(
            caso.nombre,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
    return [
      Texto(
        'Caso ${p.indice + 1} de ${p.total}',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 8),
      Center(
        child: Draggable<bool>(
          key: ValueKey('mesa-${caso.id}'),
          data: true,
          maxSimultaneousDrags: resuelto ? 0 : 1,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: context.sonidoSeleccion,
          feedback: Material(
            color: Colors.transparent,
            child: Transform.translate(
              offset: Offset(-tamano * .3, -tamano * .3),
              child: DibujoVivo(id: caso.id, tamano: tamano * .6),
            ),
          ),
          childWhenDragging: Opacity(opacity: .35, child: tarjeta),
          child: tarjeta,
        ),
      ),
      const SizedBox(height: 14),
      if (!resuelto)
        Texto(
          'Arrastra la tarjeta o toca tu respuesta.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      const SizedBox(height: 8),
      // «Vivo» siempre a la izquierda: las respuestas no cambian de sitio.
      Row(
        children: [
          Expanded(child: _zonaVeredicto(p, true)),
          const SizedBox(width: 10),
          Expanded(child: _zonaVeredicto(p, false)),
        ],
      ),
    ];
  }

  Widget _zonaVeredicto(PartidaVivo p, bool vivo) {
    final color = vivo ? const Color(0xFF15803D) : const Color(0xFF57534E);
    final fallo =
        p.resultado?.acierto == false &&
        p.ultimaEleccion == (vivo ? 'vivo' : 'no-vivo');
    void responder() => _evaluar((p) => p.veredicto(vivo));
    return DragTarget<bool>(
      onWillAcceptWithDetails: (_) => !p.casoResuelto,
      onAcceptWithDetails: (_) => responder(),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return Semantics(
          button: true,
          label: context.traducir(vivo ? 'Está vivo' : 'No está vivo'),
          child: TarjetaJuego(
            claveAccion: Key(vivo ? 'veredicto-vivo' : 'veredicto-no-vivo'),
            onTap: p.casoResuelto ? null : responder,
            borde: context.coloresNaturales.borde(
              fallo ? EstilosJuego.fallo : color,
            ),
            fondo: context.coloresNaturales.superficie(
              color.withValues(alpha: encima ? .3 : .1),
            ),
            destacada: encima || fallo,
            radio: 20,
            child: SizedBox(
              height: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    vivo ? Icons.favorite_rounded : Icons.block_rounded,
                    size: 34,
                    color: context.coloresNaturales.contenido(color),
                  ),
                  const SizedBox(height: 4),
                  Texto(
                    vivo ? 'Está vivo' : 'No está vivo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: context.coloresNaturales.contenido(color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Difícil: el microscopio ---

  List<Widget> _muestra(
    PartidaVivo p,
    MuestraVivo muestra,
    double ancho,
    double? alto,
  ) {
    final distancia = (_enfoque - muestra.enfoque).abs();
    final nitida = distancia < .08;
    // En el móvil el visor deja sitio a los mandos y a las opciones.
    final tamanoVisor = math.min(
      math.min(ancho * .7, 260.0),
      alto == null ? double.infinity : math.max(140.0, alto * .38),
    );
    final azul = context.coloresNaturales.contenido(const Color(0xFF0369A1));
    // En el móvil, el visor va a la izquierda y la ficha y los mandos, a su
    // lado; así cabe todo sin bajar.
    final movil = ancho < 520;
    final lado = movil ? math.min(ancho * .5, tamanoVisor) : tamanoVisor;
    Widget fichaMuestra() => Container(
      key: ValueKey('mesa-${muestra.id}'),
      padding: EdgeInsets.all(movil ? 8 : 12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(movil ? 16 : 22),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFFCD34D)),
          width: 2.5,
        ),
      ),
      child: Row(
        children: [
          DibujoVivo(
            id: muestra.id,
            tamano: movil ? 40 : math.min(ancho * .22, 84),
          ),
          SizedBox(width: movil ? 6 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  'Muestra ${p.indice + 1} de ${p.total}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Texto(
                  muestra.nombre,
                  maxLines: 2,
                  style: movil
                      ? const TextStyle(
                          fontSize: 15,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        )
                      : Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    Widget visor() => SizedBox.square(
      dimension: lado,
      child: Stack(
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: nitida ? 0 : distancia * 20,
                sigmaY: nitida ? 0 : distancia * 20,
              ),
              child: ClipOval(
                key: const Key('vivo-microscopio'),
                child: IlustracionEstatica(
                  grupo: 'vivo',
                  id: 'microscopio-${muestra.id}-${_aumento100 ? 100 : 10}',
                  respaldo: CustomPaint(
                    painter: PintorMicroscopioVivo(
                      muestra.id,
                      cerca: _aumento100,
                    ),
                  ),
                  sobreImagen: CustomPaint(
                    painter: PintorMicroscopioVivo(
                      muestra.id,
                      cerca: _aumento100,
                      soloAro: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 4,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: nitida ? 1 : 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(
                    const Color(0xFFDCFCE7),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Texto(
                  '¡Nítido!',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFF15803D),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final enfoque = Row(
      children: [
        Icon(Icons.center_focus_strong_rounded, color: azul),
        if (!movil) ...[
          const SizedBox(width: 4),
          Texto('Enfoque', style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
        Expanded(
          child: Semantics(
            label: context.traducir('Enfoque'),
            child: Slider(
              key: const Key('vivo-enfoque'),
              value: _enfoque,
              onChanged: (v) => setState(() => _enfoque = v),
            ),
          ),
        ),
      ],
    );
    final aumento = SegmentedButton<bool>(
      key: const Key('vivo-aumento'),
      showSelectedIcon: !movil,
      segments: const [
        ButtonSegment(value: false, label: Text('×10')),
        ButtonSegment(value: true, label: Text('×100')),
      ],
      selected: {_aumento100},
      onSelectionChanged: (s) => setState(() => _aumento100 = s.first),
    );
    final aviso = Texto(
      'Mueve el enfoque hasta que se vea nítido.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall,
    );
    return [
      if (movil)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            visor(),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  fichaMuestra(),
                  const SizedBox(height: 4),
                  enfoque,
                  Center(child: aumento),
                  if (!nitida) ...[const SizedBox(height: 4), aviso],
                ],
              ),
            ),
          ],
        )
      else ...[
        fichaMuestra(),
        const SizedBox(height: 12),
        Center(child: visor()),
        const SizedBox(height: 8),
        enfoque,
        Center(child: aumento),
        if (!nitida) ...[const SizedBox(height: 6), aviso],
      ],
      const SizedBox(height: 10),
      TarjetaJuego(
        claveAccion: const Key('observar-alimento'),
        onTap: _alimentoVisto
            ? null
            : () {
                context.sonidoSeleccion();
                setState(() => _alimentoVisto = true);
              },
        radio: 16,
        borde: context.coloresNaturales.borde(const Color(0xFF7DD3FC)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              if (_alimentoVisto)
                SizedBox.square(
                  dimension: 40,
                  child: IlustracionEstatica(
                    grupo: 'vivo',
                    id: switch (muestra.alimento) {
                      'come' => 'reino-animales',
                      '' => 'alimento-ninguno',
                      final tipo => 'alimento-$tipo',
                    },
                    ajuste: BoxFit.contain,
                    respaldo: CustomPaint(
                      painter: PintorAlimentoVivo(muestra.alimento),
                    ),
                  ),
                )
              else
                Icon(Icons.visibility_rounded, size: 26, color: azul),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  _alimentoVisto
                      ? switch (muestra.alimento) {
                          'fabrica' => 'Fabrica su alimento con la luz.',
                          'come' => 'Se come a otros seres vivos.',
                          'absorbe' =>
                            'Absorbe su alimento de lo que le rodea.',
                          _ => 'No se alimenta.',
                        }
                      : 'Ver cómo se alimenta',
                  key: const Key('vivo-alimento'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _clave(muestra, nitida),
      const SizedBox(height: 12),
      Texto(
        '¿De qué reino es?',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 6),
      GridView.count(
        crossAxisCount: ancho < 420 ? 2 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: ancho < 420 ? 1.7 : 1.6,
        children: [for (final reino in p.nivel.reinos) _reino(p, reino)],
      ),
    ];
  }

  /// La clave del detective: las mismas preguntas para todas las muestras.
  /// Cada respuesta se rellena al observar; se lee de arriba abajo y la
  /// primera respuesta que sale hacia un emblema da el reino.
  Widget _clave(MuestraVivo m, bool nitida) {
    final conCelulas = m.celulas != 'ninguna';
    String? siNo(bool visto, bool valor) => visto ? (valor ? 'Sí' : 'No') : null;
    final filas = [
      (
        'celulas',
        '¿Se ven células?',
        'Enfoca el microscopio.',
        siNo(nitida, conCelulas),
        const [('No', 'no-vivo')],
      ),
      (
        'nucleo',
        '¿Tienen núcleo?',
        'Enfoca y pon el aumento ×100.',
        siNo(nitida && _aumento100, m.nucleo),
        const [('No', 'bacterias')],
      ),
      (
        'absorbe',
        '¿Absorbe su alimento?',
        'Mira cómo se alimenta.',
        siNo(_alimentoVisto, m.alimento == 'absorbe'),
        const [('Sí', 'hongos')],
      ),
      (
        'una',
        '¿Es una sola célula?',
        'Enfoca el microscopio.',
        siNo(nitida, m.celulas == 'una'),
        const [('Sí', 'protoctistas')],
      ),
      (
        'cloroplastos',
        '¿Tiene cloroplastos?',
        'Enfoca y pon el aumento ×100.',
        siNo(nitida && _aumento100, m.cloroplastos),
        const [('Sí', 'plantas'), ('No', 'animales')],
      ),
    ];
    final colores = context.coloresNaturales;
    return Container(
      key: const Key('vivo-clave'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFFCBD5E1)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_tree_rounded,
                color: colores.contenido(const Color(0xFF0369A1)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  'Clave del detective',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          Texto(
            'Lee de arriba abajo: la primera respuesta con flecha te lleva a su reino.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          for (final (i, (id, pregunta, ayuda, respuesta, salidas))
              in filas.indexed) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: colores.superficie(
                      const Color(0xFFE0F2FE),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        color: colores.contenido(const Color(0xFF0369A1)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          pregunta,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        if (respuesta == null)
                          Texto(
                            ayuda,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _respuestaClave(id, respuesta),
                  const SizedBox(width: 6),
                  for (final (rama, reino) in salidas) ...[
                    _salidaClave(rama, reino, respuesta),
                    const SizedBox(width: 2),
                  ],
                ],
              ),
            ),
            if (i < filas.length - 1)
              Divider(height: 1, color: colores.borde(const Color(0xFFE2E8F0))),
          ],
        ],
      ),
    );
  }

  Widget _respuestaClave(String id, String? respuesta) {
    final colores = context.coloresNaturales;
    final color = switch (respuesta) {
      'Sí' => const Color(0xFF15803D),
      'No' => const Color(0xFF57534E),
      _ => const Color(0xFF94A3B8),
    };
    return Container(
      constraints: const BoxConstraints(minWidth: 38),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colores.superficie(color.withValues(alpha: .12)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colores.borde(color), width: 1.5),
      ),
      child: Texto(
        respuesta ?? '?',
        key: Key('clave-$id'),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: colores.contenido(color),
        ),
      ),
    );
  }

  /// Una rama de la clave: «Sí» o «No», una flecha y el emblema del reino al
  /// que lleva. Se resalta si la respuesta observada va por ella.
  Widget _salidaClave(String rama, String reino, String? respuesta) {
    final activa = respuesta == rama;
    final color = EmblemaReino.color(reino);
    return Opacity(
      opacity: respuesta == null || activa ? 1 : .35,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.traducir(rama),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: context.coloresNaturales.contenido(color),
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            size: 14,
            color: context.coloresNaturales.contenido(color),
          ),
          EmblemaReino(id: reino, tamano: 30),
        ],
      ),
    );
  }

  Widget _reino(PartidaVivo p, Opcion reino) {
    final color = EmblemaReino.color(reino.id);
    final fallo = p.resultado?.acierto == false && p.ultimaEleccion == reino.id;
    return Semantics(
      button: true,
      label: context.traducir(reino.nombre),
      child: TarjetaJuego(
        claveAccion: Key('reino-${reino.id}'),
        onTap: () => _evaluar((p) => p.clasificar(reino.id)),
        borde: context.coloresNaturales.borde(
          fallo ? EstilosJuego.fallo : color,
        ),
        radio: 16,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              EmblemaReino(id: reino.id, tamano: 42),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  reino.nombre,
                  maxLines: 2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PintorHuevos extends CustomPainter {
  const _PintorHuevos();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final c = Offset(size.width * (.15 + i * .23), size.height * .5);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: size.width * .2, height: size.height * .7),
        Paint()..color = const Color(0xFFFDE68A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: size.width * .2, height: size.height * .7),
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorHuevos old) => false;
}
