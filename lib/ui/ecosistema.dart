import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ecosistema.dart';
import 'package:naturalmente/reglas/ecosistema.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Monta el ecosistema»: un claro del bosque que se monta y se ve funcionar.
class EcosistemaPage extends StatefulWidget {
  const EcosistemaPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<EcosistemaPage> createState() => _EcosistemaPageState();
}

class _EcosistemaPageState extends State<EcosistemaPage>
    with FeedbackAcierto<EcosistemaPage>, TickerProviderStateMixin {
  PartidaClaro? _partida;
  final ScrollController _scroll = ScrollController();
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  final Map<String, String> _elegidas = {};
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Medio: el alimento tocado, a la espera de tocar a quien se lo come.
  String? _origen;

  /// Ser vivo que acaba de recibir algo, para animarlo.
  String? _contento;

  /// Pulsos de energía por las flechas y avance de la simulación.
  late final AnimationController _latido = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final AnimationController _tiempo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  Ecosistema get _ecosistema => widget.actividad.ecosistema!;
  bool get _sinMovimiento => MediaQuery.disableAnimationsOf(context);

  @override
  void dispose() {
    _latido.dispose();
    _tiempo.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _empezar(NivelEcosistema nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _elegidas.clear();
      _partida = switch (nivel.id) {
        'facil' => PartidaNecesidades(_ecosistema, nivel),
        'medio' => PartidaRed(_ecosistema, nivel),
        _ => PartidaEquilibrio(_ecosistema, nivel),
      };
      _guardando = false;
      _guardado = false;
      _origen = null;
      _dedo = null;
      _contento = null;
      _recibido.clear();
      _tiempo.value = 0;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
    });
    // Una preferencia fallida no impide jugar ni altera las estrellas.
    Alcance.of(context).progreso.recordarNivelEcosistema(nivel.id);
    _arriba();
  }

  void _arriba() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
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

  /// Toda respuesta pasa por aquí: las reglas deciden y la pantalla celebra.
  void _evaluar(
    void Function(PartidaClaro p) accion, {
    String? contento,
    VoidCallback? alAcertar,
  }) {
    final p = _partida!;
    if (p.completa || !iniciarPasoEvaluado()) return;
    final anterior = p.resultado;
    setState(() {
      accion(p);
      _origen = null;
    });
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
    setState(() {
      _contento = contento;
      alAcertar?.call();
    });
    // La energía recorre las flechas unas vueltas tras cada flecha nueva.
    if (p is PartidaRed && !_sinMovimiento) _latido.repeat(count: 3);
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    confirmarPaso(
      conservarTablero: true,
      alContinuar: () {
        p.siguiente();
        _contento = null;
        if (p is PartidaEquilibrio && p.viendo) {
          _tiempo.value = 0;
          if (_sinMovimiento) {
            _tiempo.value = 1;
          } else {
            _tiempo.forward();
          }
        }
      },
    );
  }

  /// Difícil: tras ver la simulación, el siguiente suceso o el final.
  void _despuesDeVer() {
    final p = _partida;
    if (p is! PartidaEquilibrio || !p.viendo || pasoBloqueado) return;
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    context.sonidoToque();
    setState(() {
      p.otroSuceso();
      _tiempo.value = 0;
    });
    _arriba();
  }

  Future<void> _guardar() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = widget.actividad;
    final nivelGuardado = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelEcosistema(actividadGuardada, nivelGuardado);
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
    _arriba();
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
        _ecosistema.niveles,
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
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: p == null
                      ? _selector()
                      : _juego(p, math.min(constraints.maxWidth - 32, 780)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Selector de nivel ---

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichasCatalogo = {
      for (final f in alcance.catalogo.fichas) f.id: f.titulo,
    };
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
          for (var i = 0; i < _ecosistema.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _ecosistema.niveles[i];
                final hecho = progreso.nivelEcosistemaHecho(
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
                        const SizedBox(height: 6),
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
                              _etiquetaCromo(
                                progreso.fichaDesbloqueada(fichaId),
                                fichasCatalogo[fichaId] ?? fichaId,
                              ),
                          ],
                        ),
                        if (progreso.ultimoNivelEcosistema == nivel.id) ...[
                          const SizedBox(height: 6),
                          const Texto('Tu último nivel'),
                        ],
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

  Widget _etiquetaCromo(bool conseguido, String titulo) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colores.superficie(
          conseguido ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colores.borde(
            conseguido ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            conseguido
                ? Icons.auto_stories_rounded
                : Icons.lock_outline_rounded,
            size: 13,
            color: colores.contenido(
              conseguido ? const Color(0xFFB45309) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Texto(
              'Cromo: $titulo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: colores.contenido(
                  conseguido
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

  // --- Partida ---

  Widget _juego(PartidaClaro p, double ancho) {
    final nivel = p.nivel;
    final (instruccion, gesto) = switch (p) {
      PartidaNecesidades(:final visitaActual?) => (
        visitaActual.llegada,
        'pensando',
      ),
      PartidaEquilibrio(:final sucesoActual?) when !p.viendo => (
        sucesoActual.descripcion,
        'pensando',
      ),
      _ => (nivel.intro, 'hola'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('eco-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('eco-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso del claro'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? instruccion,
            gesto: p.resultado?.gesto ?? gesto,
          ),
        ),
        const SizedBox(height: 12),
        ...switch (p) {
          PartidaNecesidades() => _necesidades(p, ancho),
          PartidaRed() => _red(p, ancho),
          PartidaEquilibrio() => _equilibrio(p, ancho),
          _ => const <Widget>[],
        },
      ],
    );
  }

  // --- Fácil: lo que necesita cada ser vivo ---

  /// Dónde está cada ser vivo según lo último que ha recibido: el conejo va
  /// a comer a la hierba o a beber a la charca; el zorro, a su madriguera.
  static const _sitioPorDefecto = {
    'hierba': Offset(.2, .8),
    'conejo': Offset(.48, .7),
    'zorro': Offset(.78, .6),
  };
  static const _sitioTrasRecibir = {
    ('conejo', 'hierba'): Offset(.34, .76),
    ('conejo', 'charca'): Offset(.48, .86),
    ('zorro', 'conejo'): Offset(.64, .64),
    ('zorro', 'madriguera'): Offset(.84, .7),
  };

  /// Las cuatro cosas que necesita un ser vivo, en el cuaderno.
  static const _categorias = [
    ('luz', 'Luz'),
    ('agua', 'Agua'),
    ('alimento', 'Alimento'),
    ('refugio', 'Refugio'),
  ];
  static const _categoriaRecurso = {
    'sol': 'luz',
    'lluvia': 'agua',
    'charca': 'agua',
    'hierba': 'alimento',
    'conejo': 'alimento',
    'madriguera': 'refugio',
  };

  /// Lo último que recibió cada ser vivo, para colocarlo y para el «regalo»
  /// que aparece a su lado.
  final Map<String, String> _recibido = {};
  int _regalos = 0;

  List<Widget> _necesidades(PartidaNecesidades p, double ancho) {
    final alto = math.min(ancho * .64, 380.0);
    final visita = p.visitaActual;
    final tamano = math.max(64.0, math.min(104.0, ancho / 4.6));
    final esperando = visita != null && !p.visitaTerminada;
    return [
      DragTarget<String>(
        onWillAcceptWithDetails: (_) => esperando,
        onAcceptWithDetails: (d) => _dar(p, d.data),
        builder: (context, candidatos, _) => ClipRRect(
          key: const Key('eco-claro'),
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: alto,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PintorClaro(
                      sol: p.enElClaro.contains('sol'),
                      lluvia: p.enElClaro.contains('lluvia'),
                      charca: p.enElClaro.contains('charca'),
                      madriguera: p.enElClaro.contains('madriguera'),
                    ),
                  ),
                ),
                for (final ser in p.presentes)
                  _serEnClaro(
                    p,
                    ser,
                    ancho,
                    alto,
                    tamano,
                    resaltado: candidatos.isNotEmpty && visita?.ser == ser,
                  ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Texto(
        esperando
            ? 'Toca lo que le falta o arrástralo hasta él.'
            : '¡Todos tienen lo que necesitan!',
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final recurso in p.nivel.recursos) _recurso(p, recurso, ancho),
        ],
      ),
      const SizedBox(height: 14),
      _cuaderno(p),
    ];
  }

  void _dar(PartidaNecesidades p, String recurso) {
    final ser = p.visitaActual?.ser;
    _ultimoRecurso = recurso;
    _evaluar(
      (p) => (p as PartidaNecesidades).dar(recurso),
      contento: ser,
      alAcertar: () {
        if (ser == null) return;
        _recibido[ser] = recurso;
        _regalos++;
      },
    );
  }

  Widget _serEnClaro(
    PartidaNecesidades p,
    String ser,
    double ancho,
    double alto,
    double tamano, {
    required bool resaltado,
  }) {
    final visita = p.visitaActual;
    final esperando = visita?.ser == ser && !p.visitaTerminada;
    final recibido = _recibido[ser];
    final sitio =
        _sitioTrasRecibir[(ser, recibido)] ??
        _sitioPorDefecto[ser] ??
        const Offset(.5, .7);
    final grande = ser == 'hierba' ? tamano * 1.25 : tamano;
    final pendientes = visita == null
        ? 0
        : visita.necesidades.where((n) => !p.cubierta(n.recurso)).length;
    final mover = Duration(milliseconds: _sinMovimiento ? 0 : 650);
    return AnimatedPositioned(
      duration: mover,
      curve: Curves.easeInOutCubic,
      left: sitio.dx * ancho - grande / 2,
      top: sitio.dy * alto - grande * .85,
      width: grande,
      height: grande,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Un halo bajo el ser vivo que espera, más fuerte al arrastrar.
          if (esperando)
            Positioned(
              left: grande * .05,
              right: grande * .05,
              bottom: -grande * .02,
              height: grande * .22,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(grande),
                  color:
                      (resaltado
                              ? const Color(0xFF22C55E)
                              : const Color(0xFFFACC15))
                          .withValues(alpha: resaltado ? .7 : .45),
                ),
              ),
            ),
          AnimatedScale(
            scale: _contento == ser ? 1.12 : 1,
            duration: Duration(milliseconds: _sinMovimiento ? 0 : 260),
            curve: Curves.easeOutBack,
            child: Semantics(
              label: context.traducir(_ecosistema.ser(ser).nombre),
              child: _DibujoSer(
                dibujo: _ecosistema.ser(ser).dibujo,
                tamano: grande,
                luz: p.enElClaro.contains('sol'),
                agua: p.enElClaro.contains('lluvia'),
              ),
            ),
          ),
          if (esperando)
            Positioned(
              left: grande * .45,
              bottom: grande * .92,
              child: _Bocadillo(
                texto: pendientes >= 2
                    ? 'Me faltan dos cosas'
                    : 'Me falta una cosa',
              ),
            ),
          if (recibido != null && _contento == ser && !_sinMovimiento)
            Positioned(
              right: -grande * .2,
              top: -grande * .1,
              child: TweenAnimationBuilder<double>(
                key: ValueKey('regalo-$_regalos'),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                builder: (context, t, hijo) => Transform.scale(
                  scale: t,
                  child: Opacity(opacity: t.clamp(0, 1), child: hijo),
                ),
                child: _DibujoRecurso(id: recibido, tamano: grande * .5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _recurso(PartidaNecesidades p, RecursoClaro recurso, double ancho) {
    final dado = p.enElClaro.contains(recurso.id);
    final fallo = p.resultado?.acierto == false && _ultimoRecurso == recurso.id;
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: math.min(104, (ancho - 32) / 4),
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          dado ? const Color(0xFFDCFCE7) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(
            fallo
                ? EstilosJuego.fallo
                : dado
                ? EstilosJuego.acierto
                : const Color(0xFFE2DEC9),
          ),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(const Color(0xFFD6CFBD)),
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _DibujoRecurso(id: recurso.id, tamano: 48),
              if (dado)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: context.coloresNaturales.contenido(
                      EstilosJuego.acierto,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Texto(
            recurso.nombre,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: !dado,
      label: context.traducir(recurso.nombre),
      child: Draggable<String>(
        data: recurso.id,
        maxSimultaneousDrags: dado ? 0 : 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: context.sonidoSeleccion,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: const Offset(-32, -32),
            child: _DibujoRecurso(id: recurso.id, tamano: 64),
          ),
        ),
        childWhenDragging: Opacity(opacity: .4, child: tarjeta),
        child: GestureDetector(
          key: Key('recurso-${recurso.id}'),
          onTap: dado ? null : () => _dar(p, recurso.id),
          child: tarjeta,
        ),
      ),
    );
  }

  String? _ultimoRecurso;

  /// Lo aprendido hasta ahora: qué necesita cada ser vivo, por tipos.
  Widget _cuaderno(PartidaNecesidades p) {
    final descubierto = <String, List<(String, String)>>{};
    for (final visita in p.nivel.visitas) {
      for (final n in visita.necesidades) {
        if (!p.enElClaro.contains(n.recurso)) continue;
        final categoria = _categoriaRecurso[n.recurso];
        if (categoria == null) continue;
        descubierto.putIfAbsent(categoria, () => []).add((
          visita.ser,
          n.recurso,
        ));
      }
    }
    return Container(
      key: const Key('eco-cuaderno'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFFCD34D)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 20,
                color: context.coloresNaturales.contenido(
                  const Color(0xFFB45309),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  'Lo que necesitan los seres vivos',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, nombre) in _categorias)
                _hojaCuaderno(nombre, descubierto[id] ?? const []),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hojaCuaderno(String nombre, List<(String, String)> quien) {
    final lleno = quien.isNotEmpty;
    return Container(
      width: 136,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          lleno ? Colors.white : const Color(0xFFFEF3C7),
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.coloresNaturales.borde(
            lleno ? EstilosJuego.acierto : const Color(0xFFE5D4A1),
          ),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Texto(
            nombre,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 34,
            child: lleno
                ? Row(
                    children: [
                      for (final (ser, recurso) in quien) ...[
                        _DibujoSer(
                          dibujo: _ecosistema.ser(ser).dibujo,
                          tamano: 30,
                        ),
                        _DibujoRecurso(id: recurso, tamano: 22),
                        const SizedBox(width: 4),
                      ],
                    ],
                  )
                : Texto(
                    '¿Quién lo necesita?',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
          ),
        ],
      ),
    );
  }

  // --- Medio: la red de quién se come a quién ---

  /// Punto donde está el dedo mientras se arrastra una flecha, en
  /// coordenadas del tablero de la red.
  Offset? _dedo;
  final GlobalKey _claveRed = GlobalKey();

  static const _coloresPapel = {
    'productor': Color(0xFF16A34A),
    'primario': Color(0xFFD97706),
    'secundario': Color(0xFFDC2626),
    'descomponedor': Color(0xFF7C2D12),
    'restos': Color(0xFF78716C),
  };

  static String _nombrePapel(String papel) => switch (papel) {
    'productor' => 'Productor',
    'primario' => 'Consumidor primario',
    'secundario' => 'Consumidor secundario',
    'descomponedor' => 'Descomponedor',
    _ => 'Restos',
  };

  List<Widget> _red(PartidaRed p, double ancho) {
    final alto = math.min(ancho * 1.25, 640.0);
    final tamano = math.max(52.0, math.min(76.0, ancho / 6.4));
    final nodos = {
      for (final n in p.nivel.nodos)
        n.ser: Offset(
          tamano * .7 + n.x * (ancho - tamano * 1.4),
          tamano * .6 + n.y * (alto - tamano * 1.55),
        ),
    };
    final conocidos = {
      for (final r in p.dibujadas) ...[r.de, r.a],
    };
    final origen = _origen;
    return [
      Texto(
        'Flechas: ${p.necesariasDibujadas} de ${p.necesarias.length}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        key: const Key('eco-red'),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: Stack(
            key: _claveRed,
            children: [
              const Positioned.fill(
                child: CustomPaint(
                  painter: _PintorClaro(sol: true, suelo: true),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _latido,
                  builder: (context, _) => CustomPaint(
                    painter: _PintorFlechas(
                      flechas: [
                        for (final r in p.dibujadas)
                          (nodos[r.de]!, nodos[r.a]!),
                      ],
                      provisional: origen != null && _dedo != null
                          ? (nodos[origen]!, _dedo!)
                          : null,
                      radio: tamano * .5,
                      fase: _latido.isAnimating ? _latido.value : null,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ),
              ),
              for (final MapEntry(key: ser, value: centro) in nodos.entries)
                Positioned(
                  left: centro.dx - tamano * .7,
                  top: centro.dy - tamano * .55,
                  width: tamano * 1.4,
                  child: _nodo(
                    ser,
                    tamano,
                    elegido: origen == ser,
                    conocido: conocidos.contains(ser),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Icon(
            origen == null
                ? Icons.touch_app_rounded
                : Icons.arrow_forward_rounded,
            size: 20,
            color: context.coloresNaturales.contenido(const Color(0xFFB45309)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Texto(
              origen == null
                  ? 'Elige un alimento: tócalo o arrastra desde él.'
                  : 'Ahora toca a quien se lo come.',
              key: const Key('eco-guia-red'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      _leyendaPapeles(conocidos),
      if (p.dibujadas.isNotEmpty) ...[const SizedBox(height: 10), _cadenas(p)],
    ];
  }

  void _tocarNodo(String ser) {
    final desde = _origen;
    if (desde == null) {
      context.sonidoSeleccion();
      setState(() => _origen = ser);
    } else if (desde == ser) {
      setState(() => _origen = null);
    } else {
      _evaluar((p) => (p as PartidaRed).unir(desde, ser));
    }
  }

  Widget _nodo(
    String ser,
    double tamano, {
    required bool elegido,
    required bool conocido,
  }) {
    final datos = _ecosistema.ser(ser);
    final colorPapel = context.coloresNaturales.borde(
      _coloresPapel[datos.papel]!,
    );
    final contenido = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedScale(
          scale: elegido ? 1.12 : 1,
          duration: const Duration(milliseconds: 160),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: tamano,
            height: tamano,
            padding: EdgeInsets.all(tamano * .07),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.coloresNaturales.superficie(
                elegido ? const Color(0xFFFFF7ED) : const Color(0xF7FFFFFF),
              ),
              border: Border.all(
                color: elegido
                    ? context.coloresNaturales.borde(const Color(0xFFEA580C))
                    : conocido
                    ? colorPapel
                    : context.coloresNaturales.borde(const Color(0xFFA1887F)),
                width: elegido || conocido ? 4 : 2.5,
              ),
              boxShadow: elegido
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFB923C).withValues(alpha: .5),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: _DibujoSer(dibujo: datos.dibujo, tamano: tamano * .86),
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(
              conocido
                  ? _coloresPapel[datos.papel]!.withValues(alpha: .18)
                  : const Color(0xE6FFFFFF),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Texto(
                datos.nombre,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (conocido)
                Texto(
                  _nombrePapel(datos.papel),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      _coloresPapel[datos.papel]!,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != ser,
      onAcceptWithDetails: (d) =>
          _evaluar((p) => (p as PartidaRed).unir(d.data, ser)),
      builder: (context, candidatos, _) => Semantics(
        button: true,
        selected: elegido,
        label: context.traducir(datos.nombre),
        child: Draggable<String>(
          data: ser,
          // La flecha elástica hace de arrastre: no hace falta otra figura.
          feedback: const SizedBox.shrink(),
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: () {
            context.sonidoSeleccion();
            setState(() => _origen = ser);
          },
          onDragUpdate: (d) {
            final tablero =
                _claveRed.currentContext?.findRenderObject() as RenderBox?;
            if (tablero == null) return;
            setState(() => _dedo = tablero.globalToLocal(d.globalPosition));
          },
          onDragEnd: (_) => setState(() => _dedo = null),
          onDraggableCanceled: (_, _) => setState(() {
            _origen = null;
            _dedo = null;
          }),
          child: GestureDetector(
            key: Key('nodo-$ser'),
            // Todo el ser vivo responde, también el hueco bajo el dibujo.
            behavior: HitTestBehavior.opaque,
            onTap: () => _tocarNodo(ser),
            child: AnimatedScale(
              scale: candidatos.isNotEmpty ? 1.1 : 1,
              duration: const Duration(milliseconds: 150),
              child: contenido,
            ),
          ),
        ),
      ),
    );
  }

  Widget _leyendaPapeles(Set<String> conocidos) {
    final descubiertos = {
      for (final ser in conocidos) _ecosistema.ser(ser).papel,
    };
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final papel in const [
          'productor',
          'primario',
          'secundario',
          'descomponedor',
        ])
          AnimatedOpacity(
            opacity: descubiertos.contains(papel) ? 1 : .35,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: context.coloresNaturales.superficie(
                  _coloresPapel[papel]!.withValues(alpha: .14),
                ),
                border: Border.all(
                  color: context.coloresNaturales.borde(_coloresPapel[papel]!),
                  width: 1.5,
                ),
              ),
              child: Texto(
                _nombrePapel(papel),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    _coloresPapel[papel]!,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Las cadenas que salen de las flechas dibujadas: «Hierba → Conejo → Zorro».
  Widget _cadenas(PartidaRed p) {
    final salen = <String, List<String>>{};
    final entran = <String>{};
    for (final r in p.dibujadas) {
      salen.putIfAbsent(r.de, () => []).add(r.a);
      entran.add(r.a);
    }
    final cadenas = <List<String>>[];
    void seguir(List<String> camino) {
      final siguientes = salen[camino.last] ?? const [];
      if (siguientes.isEmpty) {
        cadenas.add(camino);
        return;
      }
      for (final s in siguientes) {
        if (!camino.contains(s)) seguir([...camino, s]);
      }
    }

    for (final inicio in salen.keys.where((s) => !entran.contains(s))) {
      seguir([inicio]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Texto(
          'Cadenas que has formado',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        for (final cadena in cadenas)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < cadena.length; i++) ...[
                  if (i > 0)
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFFB45309),
                      ),
                    ),
                  _DibujoSer(
                    dibujo: _ecosistema.ser(cadena[i]).dibujo,
                    tamano: 30,
                  ),
                  Texto(
                    _ecosistema.ser(cadena[i]).nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  // --- Difícil: el equilibrio ---

  static const _coloresSer = {
    'hierba': Color(0xFF16A34A),
    'conejo': Color(0xFF92400E),
    'zorro': Color(0xFFEA580C),
    'vison': Color(0xFF7C3AED),
  };

  static String _preguntaPrediccion(String ser) => switch (ser) {
    'hierba' => '¿Qué crees que le pasará a la hierba?',
    'conejo' => '¿Qué crees que les pasará a los conejos?',
    _ => '¿Qué crees que les pasará a los zorros?',
  };

  static String _nombreTendencia(String tendencia) => switch (tendencia) {
    'sube' => 'Sube',
    'baja' => 'Baja',
    _ => 'Se queda igual',
  };

  static IconData _iconoTendencia(String tendencia) => switch (tendencia) {
    'sube' => Icons.trending_up_rounded,
    'baja' => Icons.trending_down_rounded,
    _ => Icons.trending_flat_rounded,
  };

  List<Widget> _equilibrio(PartidaEquilibrio p, double ancho) {
    final suceso = p.sucesoActual;
    if (suceso == null) return const [];
    final serie = SimulacionClaro.simular(suceso);
    final seres = [
      'hierba',
      'conejo',
      'zorro',
      if (suceso.conInvasora) 'vison',
    ];
    final prediccion = p.prediccionActual;
    final predichas = {for (final a in p.acertadas) a.ser: a.respuesta};
    return [
      Container(
        key: ValueKey('suceso-${suceso.id}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFFF7ED)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFFB923C)),
            width: 2.5,
          ),
        ),
        child: Row(
          children: [
            _IconoSuceso(id: suceso.id, tamano: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Texto(
                    suceso.nombre,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Texto(suceso.descripcion),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AnimatedBuilder(
        animation: _tiempo,
        builder: (context, _) {
          final avance = p.viendo ? _tiempo.value : 0.0;
          final estacion = avance * SimulacionClaro.estaciones;
          final i = estacion.floor().clamp(0, SimulacionClaro.estaciones - 1);
          final f = estacion - i;
          double relativo(String ser) {
            if (!p.viendo) return 1;
            final v =
                serie[i].de(ser) +
                (serie[i + 1].de(ser) - serie[i].de(ser)) * f;
            return v / SimulacionClaro.base(suceso, ser);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Texto(
                'La cadena del claro',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final ser in seres) ...[
                    if (ser != 'hierba')
                      Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Icon(
                          // El visón llega de fuera: no es un eslabón más de
                          // la cadena, sino otro cazador de conejos.
                          ser == 'vison'
                              ? Icons.add_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFFB45309),
                          ),
                        ),
                      ),
                    Expanded(
                      child: _eslabon(
                        ser,
                        relativo(ser),
                        ancho,
                        entra: suceso.afecta == ser ? suceso.id : null,
                        preguntando: prediccion?.ser == ser,
                        predicha: predichas[ser],
                        eslabones: seres.length,
                      ),
                    ),
                  ],
                ],
              ),
              if (p.viendo) ...[
                const SizedBox(height: 14),
                Texto(
                  'Dos años en el claro',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 170,
                  child: CustomPaint(
                    key: const Key('eco-grafica'),
                    painter: _PintorGrafica(
                      serie: serie,
                      suceso: suceso,
                      avance: avance,
                      colores: {
                        for (final ser in seres)
                          ser: context.coloresNaturales.contenido(
                            _coloresSer[ser]!,
                          ),
                      },
                      ejes: context.coloresNaturales.borde(
                        const Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Texto(
                        'Año 1',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Texto(
                        'Año 2',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    for (final ser in seres)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 5,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              color: context.coloresNaturales.contenido(
                                _coloresSer[ser]!,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Texto(
                              _ecosistema.ser(ser).nombre,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Texto(
                          '- - -',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Texto(
                            'Como antes',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Texto(
                  'Es un modelo sencillo: en un claro de verdad influyen muchas más cosas.',
                  key: const Key('eco-nota-modelo'),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: 12),
      if (prediccion != null)
        PreguntaTest(
          key: ValueKey(
            'pregunta-test-${suceso.id}-${prediccion.ser}-$_vuelta',
          ),
          etiqueta: 'Predicción',
          enunciado: _preguntaPrediccion(prediccion.ser),
          claveEnunciado: ValueKey('pregunta-${suceso.id}-${prediccion.ser}'),
          enFila: true,
          opciones: [
            for (final tendencia in const ['sube', 'igual', 'baja'])
              OpcionTest(
                id: tendencia,
                texto: _nombreTendencia(tendencia),
                icono: _iconoTendencia(tendencia),
              ),
          ],
          respuesta: prediccion.respuesta,
          elegida: _elegidas['${suceso.id}-${prediccion.ser}'],
          claveOpcion: (tendencia) => Key('tendencia-$tendencia'),
          onResponder: (tendencia) => _evaluar((p) {
            _elegidas['${suceso.id}-${prediccion.ser}'] = tendencia;
            (p as PartidaEquilibrio).predecir(tendencia);
          }),
        ),
      if (p.viendo) ...[
        const SizedBox(height: 4),
        AnimatedBuilder(
          animation: _tiempo,
          builder: (context, _) => FilledButton.icon(
            key: const Key('eco-siguiente-suceso'),
            style: EstilosJuego.accion,
            onPressed: _tiempo.value < 1 || pasoBloqueado
                ? null
                : _despuesDeVer,
            icon: Icon(
              p.completa ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            ),
            label: Texto(p.completa ? 'Terminar' : 'Siguiente suceso'),
          ),
        ),
      ],
    ];
  }

  /// Un eslabón de la cadena: cuántos hay, por dónde entra el suceso, de
  /// quién se pregunta y qué se ha predicho.
  Widget _eslabon(
    String ser,
    double relativo,
    double ancho, {
    required String? entra,
    required bool preguntando,
    required String? predicha,
    int eslabones = 3,
  }) {
    // Tres en equilibrio, de ninguno a seis según cambie.
    final cuantos = (relativo * 3).round().clamp(0, 6);
    final tamano = math.min(28.0, (ancho / eslabones - 26) / 3);
    final datos = _ecosistema.ser(ser);
    final color = _coloresSer[ser]!;
    return Semantics(
      label: context.traducir(datos.nombre),
      value: '${(relativo * 100).round()} %',
      child: Column(
        children: [
          SizedBox(
            height: 30,
            child: entra == null ? null : _IconoSuceso(id: entra, tamano: 28),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                preguntando ? const Color(0xFFFFF7ED) : const Color(0xFFF0FDF4),
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  preguntando ? const Color(0xFFEA580C) : color,
                ),
                width: preguntando ? 4 : 2,
              ),
            ),
            child: Column(
              children: [
                Texto(
                  datos.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: context.coloresNaturales.contenido(color),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: tamano * 2 + 4,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 2,
                    runSpacing: 2,
                    children: [
                      for (var i = 0; i < cuantos; i++)
                        _DibujoSer(dibujo: datos.dibujo, tamano: tamano),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  height: 24,
                  child: predicha != null
                      ? Icon(
                          _iconoTendencia(predicha),
                          size: 24,
                          color: context.coloresNaturales.contenido(
                            EstilosJuego.acierto,
                          ),
                        )
                      : preguntando
                      ? Texto(
                          '?',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: context.coloresNaturales.contenido(
                              const Color(0xFFEA580C),
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Dibujos del claro ---

/// Dibuja un ser vivo del claro según el catálogo: `animal:<id>` usa las
/// ilustraciones de animales, `juego:<id>` las de los juegos y `claro:<id>`
/// las pequeñas de este juego.
class _DibujoSer extends StatelessWidget {
  const _DibujoSer({
    required this.dibujo,
    required this.tamano,
    this.luz = true,
    this.agua = true,
  });

  final String dibujo;
  final double tamano;

  /// Solo para la hierba: sin luz sale pálida y sin agua, bajita.
  final bool luz;
  final bool agua;

  @override
  Widget build(BuildContext context) {
    final (tipo, id) = switch (dibujo.split(':')) {
      [final t, final i] => (t, i),
      _ => ('claro', dibujo),
    };
    return switch (tipo) {
      'animal' => DibujoAnimalDetallado(
        id: id,
        ancho: tamano,
        alto: tamano,
        sinFondo: true,
      ),
      'juego' => DibujoNuevoJuego(id: id, tamano: tamano),
      _ => SizedBox.square(
        dimension: tamano,
        child: CustomPaint(
          painter: _PintorDibujoClaro(id, luz: luz, agua: agua),
        ),
      ),
    };
  }
}

/// Un ser vivo del claro dibujado suelto (para los cromos provisionales).
Widget dibujoSerClaro(String dibujo, double tamano) =>
    _DibujoSer(dibujo: dibujo, tamano: tamano);

/// Un recurso de la bandeja, con el mismo trazo que el claro.
class _DibujoRecurso extends StatelessWidget {
  const _DibujoRecurso({required this.id, required this.tamano});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => switch (id) {
    'conejo' => DibujoAnimalDetallado(
      id: 'conejo',
      ancho: tamano,
      alto: tamano,
      sinFondo: true,
    ),
    _ => SizedBox.square(
      dimension: tamano,
      child: CustomPaint(painter: _PintorDibujoClaro(id)),
    ),
  };
}

class _IconoSuceso extends StatelessWidget {
  const _IconoSuceso({required this.id, required this.tamano});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: CustomPaint(painter: _PintorDibujoClaro('suceso-$id')),
  );
}

const _trazoClaro = Color(0xFF4A2E1A);

/// Los dibujos pequeños del claro: hierba, bellotas, hojas, los recursos y
/// los sucesos. Contorno marrón como el resto de ilustraciones.
class _PintorDibujoClaro extends CustomPainter {
  const _PintorDibujoClaro(this.id, {this.luz = true, this.agua = true});

  final String id;
  final bool luz;
  final bool agua;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final trazo = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, w * .035)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void relleno(Path camino, Color color) {
      canvas.drawPath(camino, Paint()..color = color);
      canvas.drawPath(camino, trazo);
    }

    switch (id) {
      case 'hierba':
        _hierba(canvas, size, trazo);
      case 'bellotas':
        for (final (x, y, giro) in const [(.38, .58, -.35), (.64, .6, .3)]) {
          canvas.save();
          canvas.translate(w * x, h * y);
          canvas.rotate(giro);
          relleno(
            Path()..addOval(
              Rect.fromCenter(
                center: Offset(0, h * .06),
                width: w * .26,
                height: h * .34,
              ),
            ),
            const Color(0xFFB45309),
          );
          relleno(
            Path()..addArc(
              Rect.fromCenter(
                center: Offset(0, -h * .06),
                width: w * .3,
                height: h * .2,
              ),
              math.pi,
              math.pi,
            ),
            const Color(0xFF78716C),
          );
          canvas.drawLine(
            Offset(0, -h * .16),
            Offset(w * .02, -h * .22),
            trazo,
          );
          canvas.restore();
        }
        // Una hoja de encina, dentada.
        final hoja = Path()
          ..moveTo(w * .5, h * .18)
          ..quadraticBezierTo(w * .74, h * .14, w * .82, h * .3)
          ..quadraticBezierTo(w * .66, h * .34, w * .5, h * .18)
          ..close();
        relleno(hoja, const Color(0xFF4D7C0F));
      case 'setas':
        // Dos setas sobre la hojarasca: hongos que descomponen restos.
        for (final (x, alto, ancho) in const [
          (.36, .5, .34),
          (.66, .36, .26),
        ]) {
          relleno(
            Path()..addRect(
              Rect.fromLTWH(w * (x - .05), h * (.9 - alto), w * .1, h * alto),
            ),
            const Color(0xFFF5F0E6),
          );
          relleno(
            Path()..addArc(
              Rect.fromCenter(
                center: Offset(w * x, h * (.92 - alto)),
                width: w * ancho,
                height: h * ancho * .9,
              ),
              math.pi,
              math.pi,
            ),
            const Color(0xFFB45309),
          );
        }
        canvas.drawLine(Offset(w * .1, h * .9), Offset(w * .9, h * .9), trazo);
      case 'hojas':
        for (final (x, y, giro, color) in const [
          (.3, .66, -.5, Color(0xFFD97706)),
          (.66, .7, .6, Color(0xFFB45309)),
          (.48, .5, .1, Color(0xFFCA8A04)),
        ]) {
          canvas.save();
          canvas.translate(w * x, h * y);
          canvas.rotate(giro);
          final hoja = Path()
            ..moveTo(-w * .22, 0)
            ..quadraticBezierTo(0, -h * .18, w * .22, 0)
            ..quadraticBezierTo(0, h * .18, -w * .22, 0)
            ..close();
          relleno(hoja, color);
          canvas.drawLine(Offset(-w * .2, 0), Offset(w * .2, 0), trazo);
          canvas.restore();
        }
      case 'sol':
        final centro = Offset(w * .5, h * .5);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            centro + Offset(math.cos(a), math.sin(a)) * w * .3,
            centro + Offset(math.cos(a), math.sin(a)) * w * .44,
            trazo..color = const Color(0xFFF59E0B),
          );
        }
        trazo.color = _trazoClaro;
        relleno(
          Path()..addOval(Rect.fromCircle(center: centro, radius: w * .24)),
          const Color(0xFFFACC15),
        );
      case 'lluvia':
        final nube = Path()
          ..addOval(Rect.fromLTWH(w * .12, h * .22, w * .36, h * .3))
          ..addOval(Rect.fromLTWH(w * .32, h * .12, w * .38, h * .36))
          ..addOval(Rect.fromLTWH(w * .54, h * .24, w * .32, h * .28));
        relleno(nube, const Color(0xFFE2E8F0));
        final gota = Paint()
          ..color = const Color(0xFF0EA5E9)
          ..strokeWidth = math.max(2, w * .05)
          ..strokeCap = StrokeCap.round;
        for (final x in const [.28, .48, .68]) {
          canvas.drawLine(
            Offset(w * x, h * .62),
            Offset(w * (x - .04), h * .8),
            gota,
          );
        }
      case 'charca':
        relleno(
          Path()..addOval(Rect.fromLTWH(w * .08, h * .42, w * .84, h * .4)),
          const Color(0xFF38BDF8),
        );
        canvas.drawArc(
          Rect.fromLTWH(w * .3, h * .52, w * .3, h * .14),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        for (final x in const [.18, .26]) {
          canvas.drawLine(
            Offset(w * x, h * .5),
            Offset(w * x, h * .2),
            trazo..color = const Color(0xFF4D7C0F),
          );
        }
        trazo.color = _trazoClaro;
      case 'madriguera':
        relleno(
          Path()
            ..moveTo(w * .08, h * .82)
            ..quadraticBezierTo(w * .5, h * .02, w * .92, h * .82)
            ..close(),
          const Color(0xFFA1887F),
        );
        relleno(
          Path()
            ..moveTo(w * .3, h * .82)
            ..quadraticBezierTo(w * .5, h * .38, w * .7, h * .82)
            ..close(),
          const Color(0xFF3E2723),
        );
      case 'piedra':
        relleno(
          Path()
            ..moveTo(w * .14, h * .78)
            ..quadraticBezierTo(w * .18, h * .36, w * .5, h * .32)
            ..quadraticBezierTo(w * .86, h * .34, w * .88, h * .78)
            ..close(),
          const Color(0xFFA8A29E),
        );
      case 'patatas':
        relleno(
          Path()
            ..moveTo(w * .24, h * .16)
            ..lineTo(w * .76, h * .16)
            ..lineTo(w * .82, h * .86)
            ..lineTo(w * .18, h * .86)
            ..close(),
          const Color(0xFFEF4444),
        );
        relleno(
          Path()..addOval(Rect.fromLTWH(w * .36, h * .4, w * .28, h * .2)),
          const Color(0xFFFDE68A),
        );
      case 'suceso-sequia':
        relleno(
          Path()..addRect(Rect.fromLTWH(w * .08, h * .62, w * .84, h * .26)),
          const Color(0xFFD6B57A),
        );
        for (final x in const [.3, .5, .7]) {
          canvas.drawLine(
            Offset(w * x, h * .66),
            Offset(w * (x + .06), h * .84),
            trazo,
          );
        }
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .5, h * .3), radius: w * .18),
          ),
          const Color(0xFFF97316),
        );
      case 'suceso-enfermedad':
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .3),
          ),
          const Color(0xFFFECACA),
        );
        final cruz = Paint()
          ..color = const Color(0xFFDC2626)
          ..strokeWidth = w * .1
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * .5, h * .34), Offset(w * .5, h * .66), cruz);
        canvas.drawLine(Offset(w * .34, h * .5), Offset(w * .66, h * .5), cruz);
      case 'suceso-mas-zorros':
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .32),
          ),
          const Color(0xFFFED7AA),
        );
        final mas = Paint()
          ..color = const Color(0xFFEA580C)
          ..strokeWidth = w * .1
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * .5, h * .32), Offset(w * .5, h * .68), mas);
        canvas.drawLine(Offset(w * .32, h * .5), Offset(w * .68, h * .5), mas);
      case 'vison':
        // Provisional: un visón oscuro, alargado, de patas cortas y cola
        // larga.
        final pelo = const Color(0xFF3F2A1E);
        relleno(
          Path()
            ..moveTo(w * .9, h * .62)
            ..quadraticBezierTo(w * .98, h * .4, w * .86, h * .3)
            ..quadraticBezierTo(w * .9, h * .48, w * .78, h * .6)
            ..close(),
          pelo,
        );
        relleno(
          Path()..addRRect(
            RRect.fromLTRBR(
              w * .2,
              h * .46,
              w * .82,
              h * .7,
              Radius.circular(h * .12),
            ),
          ),
          pelo,
        );
        for (final x in const [.26, .4, .64, .76]) {
          relleno(
            Path()..addRRect(
              RRect.fromLTRBR(
                w * x,
                h * .64,
                w * (x + .07),
                h * .8,
                Radius.circular(w * .03),
              ),
            ),
            pelo,
          );
        }
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .2, h * .48), radius: w * .13),
          ),
          pelo,
        );
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .15, h * .36), radius: w * .045),
          ),
          pelo,
        );
        // La mancha blanca de la barbilla.
        relleno(
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(w * .12, h * .56),
              width: w * .1,
              height: h * .06,
            ),
          ),
          Colors.white,
        );
        canvas.drawCircle(
          Offset(w * .15, h * .46),
          w * .022,
          Paint()..color = Colors.white,
        );
      case 'suceso-invasora':
        // Una jaula de granja con la puerta abierta.
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .32),
          ),
          const Color(0xFFEDE9FE),
        );
        final reja = Paint()
          ..color = const Color(0xFF6D28D9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .05
          ..strokeCap = StrokeCap.round;
        canvas.drawRect(Rect.fromLTRB(w * .3, h * .32, w * .62, h * .68), reja);
        canvas.drawLine(
          Offset(w * .41, h * .32),
          Offset(w * .41, h * .68),
          reja,
        );
        canvas.drawLine(
          Offset(w * .51, h * .32),
          Offset(w * .51, h * .68),
          reja,
        );
        // La puerta, abierta hacia fuera.
        canvas.drawLine(
          Offset(w * .62, h * .32),
          Offset(w * .76, h * .4),
          reja,
        );
        canvas.drawLine(
          Offset(w * .76, h * .4),
          Offset(w * .76, h * .74),
          reja,
        );
      case 'suceso-sin-zorros':
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .32),
          ),
          const Color(0xFFE7E5E4),
        );
        canvas.drawLine(
          Offset(w * .32, h * .5),
          Offset(w * .68, h * .5),
          Paint()
            ..color = const Color(0xFF57534E)
            ..strokeWidth = w * .1
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void _hierba(Canvas canvas, Size size, Paint trazo) {
    final w = size.width, h = size.height;
    // Sin luz, amarillenta; sin agua, bajita.
    final claro = luz ? const Color(0xFF4ADE80) : const Color(0xFFE5DE9A);
    final oscuro = luz ? const Color(0xFF16A34A) : const Color(0xFFB8AE62);
    final altura = agua ? .62 : .32;
    for (var i = 0; i < 11; i++) {
      final x = w * (.12 + i * .072);
      final alto = h * altura * (.75 + (i * 37 % 10) / 30);
      final lado = i.isEven ? 1 : -1;
      final hoja = Path()
        ..moveTo(x - w * .03, h * .9)
        ..quadraticBezierTo(
          x + lado * w * .06,
          h * .9 - alto * .55,
          x + lado * w * .05,
          h * .9 - alto,
        )
        ..quadraticBezierTo(
          x + w * .01,
          h * .9 - alto * .45,
          x + w * .03,
          h * .9,
        )
        ..close();
      canvas.drawPath(hoja, Paint()..color = i % 3 == 0 ? oscuro : claro);
    }
    canvas.drawLine(Offset(w * .08, h * .9), Offset(w * .92, h * .9), trazo);
    if (luz && agua) {
      // Con todo lo que necesita, florece.
      for (final (x, y) in const [(.3, .42), (.66, .36)]) {
        canvas.drawCircle(
          Offset(w * x, h * y),
          w * .05,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(w * x, h * y),
          w * .022,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDibujoClaro old) =>
      old.id != id || old.luz != luz || old.agua != agua;
}

/// Bocadillo con lo que dice el ser vivo que espera.
class _Bocadillo extends StatelessWidget {
  const _Bocadillo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 150),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: context.coloresNaturales.superficie(Colors.white),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(14),
        topRight: Radius.circular(14),
        bottomRight: Radius.circular(14),
        bottomLeft: Radius.circular(3),
      ),
      border: Border.all(
        color: context.coloresNaturales.borde(const Color(0xFFEA580C)),
        width: 2,
      ),
      boxShadow: const [
        BoxShadow(color: Color(0x33000000), offset: Offset(0, 2)),
      ],
    ),
    child: Texto(
      texto,
      key: const Key('eco-bocadillo'),
      style: TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 12,
        color: context.coloresNaturales.contenido(const Color(0xFF9A3412)),
      ),
    ),
  );
}

/// El fondo del claro: cielo, lomas, pradera y lo que se le ha dado.
class _PintorClaro extends CustomPainter {
  const _PintorClaro({
    this.sol = false,
    this.lluvia = false,
    this.charca = false,
    this.madriguera = false,
    this.suelo = false,
  });

  final bool sol, lluvia, charca, madriguera;

  /// Medio: una franja de tierra abajo, donde viven los descomponedores.
  final bool suelo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sol
              ? const [Color(0xFF8FD3FF), Color(0xFFE6F6FF)]
              : const [Color(0xFFB8C4CF), Color(0xFFDDE3E8)],
        ).createShader(rect),
    );
    if (sol) {
      final centro = Offset(w * .88, h * .14);
      canvas.drawCircle(
        centro,
        h * .12,
        Paint()..color = const Color(0x44FDE047),
      );
      canvas.drawCircle(
        centro,
        h * .075,
        Paint()..color = const Color(0xFFFACC15),
      );
    }
    if (lluvia) {
      final nube = Paint()..color = const Color(0xFFF1F5F9);
      for (final (x, r) in const [(.3, .065), (.37, .085), (.45, .065)]) {
        canvas.drawCircle(Offset(w * x, h * .13), h * r, nube);
      }
      final gota = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 6; i++) {
        final x = w * (.29 + i * .035);
        canvas.drawLine(
          Offset(x, h * (.24 + (i % 2) * .04)),
          Offset(x - w * .01, h * (.3 + (i % 2) * .04)),
          gota,
        );
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .48)
        ..quadraticBezierTo(w * .3, h * .34, w * .6, h * .46)
        ..quadraticBezierTo(w * .8, h * .38, w, h * .44)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF86B96A),
    );
    for (final (x, y) in const [(.05, .42), (.6, .41), (.96, .4)]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(w * x, h * (y + .07)),
          width: w * .015,
          height: h * .1,
        ),
        Paint()..color = const Color(0xFF795548),
      );
      canvas.drawCircle(
        Offset(w * x, h * y),
        h * .06,
        Paint()..color = const Color(0xFF3F7F3A),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, h * .56, w, h * .44),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB5DC8E), Color(0xFF9CCB72)],
        ).createShader(Rect.fromLTWH(0, h * .56, w, h * .44)),
    );
    // Florecillas de la pradera.
    for (final (x, y) in const [(.12, .66), (.42, .62), (.74, .7), (.9, .64)]) {
      canvas.drawCircle(
        Offset(w * x, h * y),
        2.5,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
    if (suelo) {
      final tierra = Rect.fromLTWH(0, h * .84, w, h * .16);
      canvas.drawRect(tierra, Paint()..color = const Color(0xFF8D6E63));
      canvas.drawLine(
        Offset(0, h * .84),
        Offset(w, h * .84),
        Paint()
          ..color = const Color(0xFF5D4037)
          ..strokeWidth = 2,
      );
    }
    if (charca) {
      final charcaRect = Rect.fromCenter(
        center: Offset(w * .64, h * .9),
        width: w * .26,
        height: h * .1,
      );
      canvas.drawOval(charcaRect, Paint()..color = const Color(0xFF38BDF8));
      canvas.drawOval(
        charcaRect,
        Paint()
          ..color = _trazoClaro
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (madriguera) {
      final boca = Rect.fromCenter(
        center: Offset(w * .94, h * .78),
        width: w * .12,
        height: h * .12,
      );
      canvas.drawArc(
        boca.inflate(7),
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFFA1887F),
      );
      canvas.drawArc(
        boca,
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFF3E2723),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorClaro old) =>
      old.sol != sol ||
      old.lluvia != lluvia ||
      old.charca != charca ||
      old.madriguera != madriguera ||
      old.suelo != suelo;
}

/// Flechas del alimento a quien lo come, con un pulso de energía que viaja,
/// y la flecha elástica que sigue al dedo mientras se arrastra.
class _PintorFlechas extends CustomPainter {
  const _PintorFlechas({
    required this.flechas,
    required this.radio,
    required this.fase,
    required this.color,
    this.provisional,
  });

  final List<(Offset, Offset)> flechas;
  final (Offset, Offset)? provisional;
  final double radio;

  /// Posición del pulso entre 0 y 1; null cuando no se anima.
  final double? fase;
  final Color color;

  void _flecha(
    Canvas canvas,
    Offset de,
    Offset a,
    Paint linea, {
    double fin = 4,
  }) {
    final dir = a - de;
    final largo = dir.distance;
    if (largo < radio * 1.2) return;
    final u = dir / largo;
    final ini = de + u * radio;
    final punta = a - u * fin;
    canvas.drawLine(ini, punta, linea);
    final normal = Offset(-u.dy, u.dx);
    canvas.drawPath(
      Path()
        ..moveTo(punta.dx + u.dx * 6, punta.dy + u.dy * 6)
        ..lineTo(
          punta.dx - u.dx * 12 + normal.dx * 9,
          punta.dy - u.dy * 12 + normal.dy * 9,
        )
        ..lineTo(
          punta.dx - u.dx * 12 - normal.dx * 9,
          punta.dy - u.dy * 12 - normal.dy * 9,
        )
        ..close(),
      Paint()..color = linea.color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = color
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    for (final (de, a) in flechas) {
      _flecha(canvas, de, a, linea, fin: radio + 4);
      final f = fase;
      if (f != null) {
        final u = (a - de) / (a - de).distance;
        final punto = Offset.lerp(de + u * radio, a - u * (radio + 4), f)!;
        canvas.drawCircle(punto, 8, Paint()..color = const Color(0x66FACC15));
        canvas.drawCircle(punto, 4.5, Paint()..color = const Color(0xFFFACC15));
      }
    }
    final p = provisional;
    if (p != null) {
      _flecha(
        canvas,
        p.$1,
        p.$2,
        Paint()
          ..color = color.withValues(alpha: .55)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
        fin: 0,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorFlechas old) =>
      old.fase != fase ||
      old.flechas.length != flechas.length ||
      old.provisional != provisional;
}

/// Gráfica de las tres especies durante las ocho estaciones simuladas.
class _PintorGrafica extends CustomPainter {
  const _PintorGrafica({
    required this.serie,
    required this.suceso,
    required this.avance,
    required this.colores,
    required this.ejes,
  });

  final List<PoblacionClaro> serie;
  final SucesoClaro suceso;
  final double avance;
  final Map<String, Color> colores;
  final Color ejes;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final eje = Paint()
      ..color = ejes
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, h - 1), Offset(w, h - 1), eje);
    // Separación entre el año 1 y el año 2, y marcas de estación.
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), eje);
    final n = serie.length - 1;
    for (var i = 0; i <= n; i++) {
      canvas.drawLine(Offset(w * i / n, h - 6), Offset(w * i / n, h), eje);
    }
    // La línea discontinua es el claro antes del suceso.
    final medio = h * .5;
    for (var x = 0.0; x < w; x += 10) {
      canvas.drawLine(Offset(x, medio), Offset(x + 5, medio), eje);
    }
    for (final MapEntry(key: ser, value: color) in colores.entries) {
      final base = SimulacionClaro.base(suceso, ser);
      Offset punto(int i) => Offset(
        w * i / n,
        (h - 6) - ((serie[i].de(ser) / base) / 2).clamp(0.0, 1.0) * (h - 12),
      );
      final camino = Path()..moveTo(punto(0).dx, punto(0).dy);
      final hasta = avance * n;
      var ultimo = punto(0);
      for (var i = 1; i <= n; i++) {
        if (i <= hasta) {
          ultimo = punto(i);
          camino.lineTo(ultimo.dx, ultimo.dy);
        } else {
          if (hasta > i - 1) {
            ultimo = Offset.lerp(punto(i - 1), punto(i), hasta - (i - 1))!;
            camino.lineTo(ultimo.dx, ultimo.dy);
          }
          break;
        }
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      // Un punto marca dónde va cada especie ahora.
      canvas.drawCircle(ultimo, 6, Paint()..color = Colors.white);
      canvas.drawCircle(ultimo, 4.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_PintorGrafica old) => old.avance != avance;
}
