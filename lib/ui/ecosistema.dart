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
      _partida = switch (nivel.id) {
        'facil' => PartidaNecesidades(_ecosistema, nivel),
        'medio' => PartidaRed(_ecosistema, nivel),
        _ => PartidaEquilibrio(_ecosistema, nivel),
      };
      _guardando = false;
      _guardado = false;
      _origen = null;
      _contento = null;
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
  void _evaluar(void Function(PartidaClaro p) accion, {String? contento}) {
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
    setState(() => _contento = contento);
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
            conseguido ? Icons.auto_stories_rounded : Icons.lock_outline_rounded,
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
                  conseguido ? const Color(0xFF92400E) : const Color(0xFF475569),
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
      PartidaNecesidades(:final visitaActual?) => (visitaActual.llegada, 'pensando'),
      PartidaEquilibrio(:final sucesoActual?) when !p.viendo => (
        sucesoActual.descripcion,
        'pensando',
      ),
      _ => (nivel.intro, 'hola'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          style: Theme.of(context).textTheme.bodySmall,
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
        const SizedBox(height: 16),
        OutlinedButton(
          key: const Key('eco-cambiar-nivel'),
          style: EstilosJuego.accion,
          onPressed: _guardando ? null : _cambiarNivel,
          child: const Texto('Cambiar nivel'),
        ),
        TextButton(
          onPressed: _guardando ? null : () => Navigator.of(context).pop(),
          child: const Texto('Volver a La reserva'),
        ),
      ],
    );
  }

  // --- Fácil: lo que necesita cada ser vivo ---

  static const _posicionVisita = {
    'hierba': Offset(.2, .78),
    'conejo': Offset(.5, .7),
    'zorro': Offset(.8, .62),
  };

  List<Widget> _necesidades(PartidaNecesidades p, double ancho) {
    final alto = math.min(ancho * .62, 360.0);
    final visita = p.visitaActual;
    final tamano = math.max(64.0, math.min(96.0, ancho / 5));
    return [
      DragTarget<String>(
        onWillAcceptWithDetails: (_) => visita != null,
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
                      resaltado: candidatos.isNotEmpty,
                    ),
                  ),
                ),
                for (final ser in p.presentes)
                  _serEnClaro(p, ser, ancho, alto, tamano),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Texto(
        'Toca lo que necesita o arrástralo al claro.',
        style: Theme.of(context).textTheme.bodySmall,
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
    ];
  }

  void _dar(PartidaNecesidades p, String recurso) =>
      _evaluar((p) => (p as PartidaNecesidades).dar(recurso), contento: p.visitaActual?.ser);

  Widget _serEnClaro(
    PartidaNecesidades p,
    String ser,
    double ancho,
    double alto,
    double tamano,
  ) {
    final visita = p.visitaActual;
    final esperando = visita?.ser == ser && !p.visitaTerminada;
    final sitio = _posicionVisita[ser] ?? const Offset(.5, .7);
    final contento = _contento == ser;
    final dibujo = _ecosistema.ser(ser).dibujo;
    return Positioned(
      left: sitio.dx * ancho - tamano / 2,
      top: sitio.dy * alto - tamano * .8,
      width: tamano,
      height: tamano,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedScale(
            scale: contento ? 1.15 : 1,
            duration: Duration(milliseconds: _sinMovimiento ? 0 : 260),
            curve: Curves.easeOutBack,
            child: Semantics(
              label: context.traducir(_ecosistema.ser(ser).nombre),
              child: _DibujoSer(
                dibujo: dibujo,
                tamano: tamano,
                // La hierba sale pálida hasta que tiene luz y agua.
                vivo: ser != 'hierba' ||
                    (p.enElClaro.contains('sol') &&
                        p.enElClaro.contains('lluvia')),
              ),
            ),
          ),
          if (esperando)
            Positioned(
              right: -6,
              top: -10,
              child: _Bocadillo(
                // Un bocadillo por lo que aún le falta, sin decir qué es.
                pendientes: visita!.necesidades
                    .where((n) => !p.cubierta(n.recurso))
                    .length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _recurso(PartidaNecesidades p, RecursoClaro recurso, double ancho) {
    final dado = p.cubierta(recurso.id);
    final fallo =
        p.resultado?.acierto == false && _ultimoRecurso == recurso.id;
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: math.min(112, (ancho - 24) / 3),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          dado ? const Color(0xFFDCFCE7) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(16),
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
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconosRecurso[recurso.id] ?? Icons.help_outline_rounded,
            size: 30,
            color: context.coloresNaturales.contenido(
              _coloresRecurso[recurso.id] ?? const Color(0xFF4A2E1A),
            ),
          ),
          const SizedBox(height: 4),
          Texto(
            recurso.nombre,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      label: context.traducir(recurso.nombre),
      child: Draggable<String>(
        data: recurso.id,
        maxSimultaneousDrags: dado ? 0 : 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: () {
          context.sonidoSeleccion();
          _ultimoRecurso = recurso.id;
        },
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: const Offset(-24, -24),
            child: Icon(
              _iconosRecurso[recurso.id] ?? Icons.help_outline_rounded,
              size: 48,
              color: _coloresRecurso[recurso.id] ?? const Color(0xFF4A2E1A),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: .4, child: tarjeta),
        child: GestureDetector(
          key: Key('recurso-${recurso.id}'),
          onTap: dado
              ? null
              : () {
                  _ultimoRecurso = recurso.id;
                  _dar(p, recurso.id);
                },
          child: tarjeta,
        ),
      ),
    );
  }

  String? _ultimoRecurso;

  // --- Medio: la red de quién se come a quién ---

  List<Widget> _red(PartidaRed p, double ancho) {
    final alto = math.min(ancho * .8, 460.0);
    final tamano = math.max(54.0, math.min(78.0, ancho / 6.2));
    final nodos = {
      for (final n in p.nivel.nodos)
        n.ser: Offset(
          tamano * .65 + n.x * (ancho - tamano * 1.3),
          tamano * .55 + n.y * (alto - tamano * 1.4),
        ),
    };
    return [
      Texto(
        'Flechas: ${p.dibujadas.length} de ${p.nivel.relaciones.length}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        key: const Key('eco-red'),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(
                  painter: _PintorClaro(sol: true, charca: false),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _latido,
                  builder: (context, _) => CustomPaint(
                    painter: _PintorFlechas(
                      flechas: [
                        for (final r in p.dibujadas) (nodos[r.de]!, nodos[r.a]!),
                      ],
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
                  left: centro.dx - tamano * .65,
                  top: centro.dy - tamano * .55,
                  width: tamano * 1.3,
                  child: _nodo(p, ser, tamano),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Texto(
        'Arrastra desde un alimento hasta quien se lo come, o toca los dos.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }

  Widget _nodo(PartidaRed p, String ser, double tamano) {
    final datos = _ecosistema.ser(ser);
    final origen = _origen == ser;
    void tocar() {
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

    final circulo = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: tamano,
      height: tamano,
      padding: EdgeInsets.all(tamano * .08),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.coloresNaturales.superficie(
          origen ? const Color(0xFFFFF7ED) : const Color(0xF2FFFFFF),
        ),
        border: Border.all(
          color: context.coloresNaturales.borde(
            origen ? const Color(0xFFEA580C) : const Color(0xFF8D6E63),
          ),
          width: origen ? 4 : 2.5,
        ),
      ),
      child: _DibujoSer(dibujo: datos.dibujo, tamano: tamano * .84),
    );
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != ser,
      onAcceptWithDetails: (d) =>
          _evaluar((p) => (p as PartidaRed).unir(d.data, ser)),
      builder: (context, candidatos, _) => Semantics(
        button: true,
        selected: origen,
        label: context.traducir(datos.nombre),
        child: Draggable<String>(
          data: ser,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: () {
            context.sonidoSeleccion();
            setState(() => _origen = ser);
          },
          onDraggableCanceled: (_, _) => setState(() => _origen = null),
          feedback: Material(
            color: Colors.transparent,
            child: Transform.translate(
              offset: const Offset(-10, -10),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 40,
                color: context.coloresNaturales.contenido(
                  const Color(0xFFB45309),
                ),
              ),
            ),
          ),
          child: GestureDetector(
            key: Key('nodo-$ser'),
            onTap: tocar,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: candidatos.isNotEmpty ? 1.12 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: circulo,
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      const Color(0xE6FFFFFF),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Texto(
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Difícil: el equilibrio ---

  static const _coloresSer = {
    'hierba': Color(0xFF16A34A),
    'conejo': Color(0xFF92400E),
    'zorro': Color(0xFFEA580C),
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

  List<Widget> _equilibrio(PartidaEquilibrio p, double ancho) {
    final suceso = p.sucesoActual;
    if (suceso == null) return const [];
    final serie = SimulacionClaro.simular(suceso);
    final prediccion = p.prediccionActual;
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
            Icon(
              _iconosSuceso[suceso.id] ?? Icons.bolt_rounded,
              size: 40,
              color: context.coloresNaturales.contenido(
                const Color(0xFFC2410C),
              ),
            ),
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
          double ahora(String ser) =>
              serie[i].de(ser) + (serie[i + 1].de(ser) - serie[i].de(ser)) * f;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final ser in const ['hierba', 'conejo', 'zorro'])
                    Expanded(
                      child: _poblacion(
                        ser,
                        p.viendo
                            ? ahora(ser) / SimulacionClaro.equilibrio.de(ser)
                            : 1,
                        ancho,
                      ),
                    ),
                ],
              ),
              if (p.viendo) ...[
                const SizedBox(height: 12),
                Texto(
                  'Dos años en el claro',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 150,
                  child: CustomPaint(
                    key: const Key('eco-grafica'),
                    painter: _PintorGrafica(
                      serie: serie,
                      avance: avance,
                      colores: {
                        for (final MapEntry(:key, :value) in _coloresSer.entries)
                          key: context.coloresNaturales.contenido(value),
                      },
                      ejes: context.coloresNaturales.borde(
                        const Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  children: [
                    for (final ser in const ['hierba', 'conejo', 'zorro'])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 14,
                            height: 4,
                            color: context.coloresNaturales.contenido(
                              _coloresSer[ser]!,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Texto(
                            _ecosistema.ser(ser).nombre,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: 12),
      for (final hecha in p.acertadas)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: context.coloresNaturales.contenido(EstilosJuego.acierto),
              ),
              const SizedBox(width: 6),
              Expanded(
                // Cada parte se traduce por separado: «Hierba: Baja».
                child: Text(
                  '${context.traducir(_ecosistema.ser(hecha.ser).nombre)}: '
                  '${context.traducir(_nombreTendencia(hecha.respuesta))}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      if (prediccion != null) ...[
        Texto(
          _preguntaPrediccion(prediccion.ser),
          key: ValueKey('pregunta-${suceso.id}-${prediccion.ser}'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final tendencia in const ['sube', 'igual', 'baja']) ...[
              Expanded(
                child: FilledButton.tonal(
                  key: Key('tendencia-$tendencia'),
                  style: EstilosJuego.respuesta,
                  onPressed: () =>
                      _evaluar((p) => (p as PartidaEquilibrio).predecir(tendencia)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(switch (tendencia) {
                        'sube' => Icons.trending_up_rounded,
                        'baja' => Icons.trending_down_rounded,
                        _ => Icons.trending_flat_rounded,
                      }, size: 28),
                      Texto(
                        _nombreTendencia(tendencia),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              if (tendencia != 'baja') const SizedBox(width: 8),
            ],
          ],
        ),
      ],
      if (p.viendo) ...[
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: _tiempo,
          builder: (context, _) => FilledButton.icon(
            key: const Key('eco-siguiente-suceso'),
            style: EstilosJuego.accion,
            onPressed: _tiempo.value < 1 || pasoBloqueado ? null : _despuesDeVer,
            icon: Icon(
              p.completa ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            ),
            label: Texto(p.completa ? 'Terminar' : 'Siguiente suceso'),
          ),
        ),
      ],
    ];
  }

  Widget _poblacion(String ser, double relativo, double ancho) {
    // Cuántos se dibujan: tres en equilibrio, de uno a seis según cambie.
    final cuantos = (relativo * 3).round().clamp(0, 6);
    final tamano = math.min(30.0, (ancho / 3 - 16) / 3);
    final datos = _ecosistema.ser(ser);
    return Semantics(
      label: context.traducir(datos.nombre),
      value: '${(relativo * 100).round()} %',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFF0FDF4)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.coloresNaturales.borde(_coloresSer[ser]!),
            width: 2,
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
                color: context.coloresNaturales.contenido(_coloresSer[ser]!),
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
          ],
        ),
      ),
    );
  }
}

// --- Dibujos del claro ---

const _iconosRecurso = <String, IconData>{
  'sol': Icons.wb_sunny_rounded,
  'lluvia': Icons.water_drop_rounded,
  'charca': Icons.waves_rounded,
  'hierba': Icons.grass_rounded,
  'conejo': Icons.cruelty_free_rounded,
  'madriguera': Icons.cottage_rounded,
  'piedra': Icons.terrain_rounded,
  'patatas': Icons.fastfood_rounded,
};

const _coloresRecurso = <String, Color>{
  'sol': Color(0xFFF59E0B),
  'lluvia': Color(0xFF0284C7),
  'charca': Color(0xFF0369A1),
  'hierba': Color(0xFF16A34A),
  'conejo': Color(0xFF92400E),
  'madriguera': Color(0xFF78350F),
  'piedra': Color(0xFF57534E),
  'patatas': Color(0xFFDC2626),
};

const _iconosSuceso = <String, IconData>{
  'sequia': Icons.wb_sunny_rounded,
  'enfermedad': Icons.coronavirus_rounded,
  'mas-zorros': Icons.group_add_rounded,
  'sin-zorros': Icons.directions_walk_rounded,
};

/// Dibuja un ser vivo del claro según el catálogo: `animal:<id>` usa las
/// ilustraciones de animales, `juego:<id>` las de los juegos y `claro:<id>`
/// las pequeñas de este juego.
class _DibujoSer extends StatelessWidget {
  const _DibujoSer({required this.dibujo, required this.tamano, this.vivo = true});

  final String dibujo;
  final double tamano;
  final bool vivo;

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
        child: CustomPaint(painter: _PintorSerClaro(id, vivo: vivo)),
      ),
    };
  }
}

class _PintorSerClaro extends CustomPainter {
  const _PintorSerClaro(this.id, {this.vivo = true});

  final String id;
  final bool vivo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final trazo = Paint()
      ..color = const Color(0xFF4A2E1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, w * .03)
      ..strokeCap = StrokeCap.round;
    if (id == 'hojas') {
      for (final (x, y, giro, color) in const [
        (.3, .7, -.5, Color(0xFFD97706)),
        (.62, .74, .6, Color(0xFFB45309)),
        (.46, .56, .1, Color(0xFFCA8A04)),
      ]) {
        canvas.save();
        canvas.translate(w * x, h * y);
        canvas.rotate(giro);
        final hoja = Path()
          ..moveTo(-w * .2, 0)
          ..quadraticBezierTo(0, -h * .16, w * .2, 0)
          ..quadraticBezierTo(0, h * .16, -w * .2, 0)
          ..close();
        canvas.drawPath(hoja, Paint()..color = color);
        canvas.drawPath(hoja, trazo);
        canvas.drawLine(Offset(-w * .18, 0), Offset(w * .18, 0), trazo);
        canvas.restore();
      }
      return;
    }
    // Hierba: matas de hojas finas, verdes o pálidas.
    final color = vivo ? const Color(0xFF22C55E) : const Color(0xFFD9D38C);
    final oscuro = vivo ? const Color(0xFF15803D) : const Color(0xFFA8A060);
    for (var i = 0; i < 9; i++) {
      final x = w * (.15 + i * .088);
      final alto = h * (vivo ? .5 + (i % 3) * .1 : .3 + (i % 3) * .05);
      final hoja = Path()
        ..moveTo(x - w * .035, h * .9)
        ..quadraticBezierTo(
          x + (i.isEven ? 1 : -1) * w * .05,
          h * .9 - alto * .6,
          x + (i.isEven ? 1 : -1) * w * .03,
          h * .9 - alto,
        )
        ..quadraticBezierTo(x + w * .01, h * .9 - alto * .4, x + w * .035, h * .9)
        ..close();
      canvas.drawPath(hoja, Paint()..color = i.isEven ? color : oscuro);
    }
    canvas.drawLine(Offset(w * .1, h * .9), Offset(w * .9, h * .9), trazo);
  }

  @override
  bool shouldRepaint(_PintorSerClaro old) => old.id != id || old.vivo != vivo;
}

/// Bocadillo de «me falta algo»: un punto por cada cosa que aún necesita.
class _Bocadillo extends StatelessWidget {
  const _Bocadillo({required this.pendientes});

  final int pendientes;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: context.coloresNaturales.superficie(Colors.white),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: context.coloresNaturales.borde(const Color(0xFFEA580C)),
        width: 2,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Texto(
          '?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: context.coloresNaturales.contenido(const Color(0xFFC2410C)),
          ),
        ),
        for (var i = 0; i < pendientes; i++)
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Icon(
              Icons.circle,
              size: 7,
              color: context.coloresNaturales.contenido(const Color(0xFFEA580C)),
            ),
          ),
      ],
    ),
  );
}

/// El fondo del claro: cielo, suelo y lo que se le ha dado.
class _PintorClaro extends CustomPainter {
  const _PintorClaro({
    this.sol = false,
    this.lluvia = false,
    this.charca = false,
    this.madriguera = false,
    this.resaltado = false,
  });

  final bool sol, lluvia, charca, madriguera, resaltado;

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
              ? const [Color(0xFF9ED8FF), Color(0xFFE6F6FF)]
              : const [Color(0xFFB8C4CF), Color(0xFFDDE3E8)],
        ).createShader(rect),
    );
    if (sol) {
      final centro = Offset(w * .86, h * .16);
      canvas.drawCircle(centro, h * .11, Paint()..color = const Color(0x55FDE047));
      canvas.drawCircle(centro, h * .075, Paint()..color = const Color(0xFFFACC15));
    }
    if (lluvia) {
      final nube = Paint()..color = const Color(0xFFE2E8F0);
      for (final (x, r) in const [(.3, .07), (.37, .09), (.45, .07)]) {
        canvas.drawCircle(Offset(w * x, h * .14), h * r, nube);
      }
      final gota = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 6; i++) {
        final x = w * (.29 + i * .035);
        canvas.drawLine(
          Offset(x, h * (.25 + (i % 2) * .04)),
          Offset(x - w * .01, h * (.31 + (i % 2) * .04)),
          gota,
        );
      }
    }
    // Lomas y árboles lejanos.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .5)
        ..quadraticBezierTo(w * .3, h * .36, w * .6, h * .48)
        ..quadraticBezierTo(w * .8, h * .4, w, h * .46)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF86B96A),
    );
    for (final (x, y) in const [(.06, .44), (.64, .43), (.95, .42)]) {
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
        h * .065,
        Paint()..color = const Color(0xFF3F7F3A),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, h * .58, w, h * .42),
      Paint()..color = const Color(0xFFA3D17F),
    );
    if (charca) {
      final charcaRect = Rect.fromCenter(
        center: Offset(w * .62, h * .9),
        width: w * .26,
        height: h * .1,
      );
      canvas.drawOval(charcaRect, Paint()..color = const Color(0xFF38BDF8));
      canvas.drawOval(
        charcaRect.deflate(4),
        Paint()
          ..color = const Color(0x66FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (madriguera) {
      final boca = Rect.fromCenter(
        center: Offset(w * .93, h * .76),
        width: w * .12,
        height: h * .12,
      );
      canvas.drawArc(
        boca.inflate(6),
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFF8D6E63),
      );
      canvas.drawArc(boca, math.pi, math.pi, true, Paint()..color = const Color(0xFF3E2723));
    }
    if (resaltado) {
      canvas.drawRect(
        rect.deflate(3),
        Paint()
          ..color = const Color(0xFF22C55E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorClaro old) =>
      old.sol != sol ||
      old.lluvia != lluvia ||
      old.charca != charca ||
      old.madriguera != madriguera ||
      old.resaltado != resaltado;
}

/// Flechas del alimento a quien lo come, con un pulso de energía que viaja.
class _PintorFlechas extends CustomPainter {
  const _PintorFlechas({
    required this.flechas,
    required this.radio,
    required this.fase,
    required this.color,
  });

  final List<(Offset, Offset)> flechas;
  final double radio;

  /// Posición del pulso entre 0 y 1; sin movimiento reducido es null.
  final double? fase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final (de, a) in flechas) {
      final dir = a - de;
      final largo = dir.distance;
      if (largo < radio * 2) continue;
      final u = dir / largo;
      final ini = de + u * radio;
      final fin = a - u * (radio + 4);
      canvas.drawLine(ini, fin, linea);
      final normal = Offset(-u.dy, u.dx);
      canvas.drawPath(
        Path()
          ..moveTo(fin.dx + u.dx * 6, fin.dy + u.dy * 6)
          ..lineTo(
            fin.dx - u.dx * 12 + normal.dx * 9,
            fin.dy - u.dy * 12 + normal.dy * 9,
          )
          ..lineTo(
            fin.dx - u.dx * 12 - normal.dx * 9,
            fin.dy - u.dy * 12 - normal.dy * 9,
          )
          ..close(),
        Paint()..color = color,
      );
      final f = fase;
      if (f != null) {
        final punto = Offset.lerp(ini, fin, f)!;
        canvas.drawCircle(punto, 7, Paint()..color = const Color(0x66FACC15));
        canvas.drawCircle(punto, 4, Paint()..color = const Color(0xFFFACC15));
      }
    }
  }

  @override
  bool shouldRepaint(_PintorFlechas old) =>
      old.fase != fase || old.flechas.length != flechas.length;
}

/// Gráfica de las tres especies durante las ocho estaciones simuladas.
class _PintorGrafica extends CustomPainter {
  const _PintorGrafica({
    required this.serie,
    required this.avance,
    required this.colores,
    required this.ejes,
  });

  final List<PoblacionClaro> serie;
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
    // La línea discontinua es el claro en equilibrio.
    final medio = h * .5;
    for (var x = 0.0; x < w; x += 10) {
      canvas.drawLine(Offset(x, medio), Offset(x + 5, medio), eje);
    }
    final n = serie.length - 1;
    for (final MapEntry(key: ser, value: color) in colores.entries) {
      final base = SimulacionClaro.equilibrio.de(ser);
      Offset punto(int i) => Offset(
        w * i / n,
        (h - 4) - ((serie[i].de(ser) / base) / 2).clamp(0.0, 1.0) * (h - 8),
      );
      final camino = Path()..moveTo(punto(0).dx, punto(0).dy);
      final hasta = avance * n;
      for (var i = 1; i <= n; i++) {
        if (i <= hasta) {
          camino.lineTo(punto(i).dx, punto(i).dy);
        } else {
          final p = Offset.lerp(punto(i - 1), punto(i), hasta - (i - 1))!;
          if (hasta > i - 1) camino.lineTo(p.dx, p.dy);
          break;
        }
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorGrafica old) => old.avance != avance;
}
