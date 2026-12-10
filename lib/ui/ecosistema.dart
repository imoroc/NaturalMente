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
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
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
      _fallidasPrediccion.clear();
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
      reiniciarPrecisionSesion();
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
          child: p == null
              ? SingleChildScrollView(
                  key: ValueKey('selector-$_vuelta'),
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: _selector(),
                    ),
                  ),
                )
              : _juego(p),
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
                        MuestrasYResumen(
                          muestras: _muestrasNivel(nivel.id),
                          resumen: Texto(nivel.resumen),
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

  Widget _juego(PartidaClaro p) {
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
    // Natu dice qué hacer y responde: va fijo arriba. Debajo, el claro.
    return MarcoJuego(
      claveDesplazamiento: ValueKey('${nivel.id}-$_vuelta'),
      controlador: _scroll,
      arriba: [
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
        const SizedBox(height: 8),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? instruccion,
            gesto: p.resultado?.gesto ?? gesto,
            compacta: true,
          ),
        ),
      ],
      centro: (context, ancho, alto) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...switch (p) {
            PartidaNecesidades() => _necesidades(p, ancho, alto),
            PartidaRed() => _red(p, ancho, alto),
            PartidaEquilibrio() => _equilibrio(p, ancho, alto),
            _ => const <Widget>[],
          },
        ],
      ),
      abajo: const [],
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

  List<Widget> _necesidades(
    PartidaNecesidades p,
    double ancho,
    double? disponible,
  ) {
    // El claro se ajusta al hueco para que quepan debajo las cosas que se
    // le dan, sin bajar de 220.
    final alto = math.min(
      math.min(ancho * .56, 340.0),
      disponible == null ? 340.0 : math.max(180.0, disponible * .36),
    );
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
                  child: IlustracionEstatica(
                    grupo: 'claro',
                    id: 'fondo',
                    tinte: p.enElClaro.contains('sol')
                        ? null
                        : const Color(0x353C5265),
                    respaldo: CustomPaint(
                      painter: _PintorClaro(
                        sol: p.enElClaro.contains('sol'),
                        lluvia: p.enElClaro.contains('lluvia'),
                        charca: p.enElClaro.contains('charca'),
                        madriguera: p.enElClaro.contains('madriguera'),
                      ),
                    ),
                    sobreImagen: Stack(
                      children: [
                        for (final (id, x, y, lado) in const [
                          ('sol', .86, .16, 62.0),
                          ('lluvia', .36, .20, 72.0),
                          ('charca', .66, .84, 76.0),
                          ('madriguera', .91, .79, 58.0),
                        ])
                          if (p.enElClaro.contains(id))
                            Align(
                              alignment: Alignment(x * 2 - 1, y * 2 - 1),
                              child: _DibujoRecurso(id: id, tamano: lado),
                            ),
                      ],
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
      const SizedBox(height: 8),
      Texto(
        esperando
            ? 'Toca lo que le falta o arrástralo hasta él.'
            : '¡Todos tienen lo que necesitan!',
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          for (final recurso in p.nivel.recursos) _recurso(p, recurso, ancho),
        ],
      ),
      const SizedBox(height: 10),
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
      width: math.min(104, (ancho - 18) / 4),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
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
              _DibujoRecurso(id: recurso.id, tamano: ancho < 420 ? 32 : 44),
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
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 11,
              height: 1.1,
            ),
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
      padding: const EdgeInsets.all(8),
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
                size: 18,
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
          const SizedBox(height: 6),
          // Las cuatro hojas en una fila, para que el cuaderno ocupe poco.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, (id, nombre)) in _categorias.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _hojaCuaderno(nombre, descubierto[id] ?? const []),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _hojaCuaderno(String nombre, List<(String, String)> quien) {
    final lleno = quien.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          ),
          const SizedBox(height: 2),
          // Quién lo necesita: cada ser vivo con lo que le dieron.
          SizedBox(
            height: 24,
            child: lleno
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        for (final (ser, recurso) in quien) ...[
                          _DibujoSer(
                            dibujo: _ecosistema.ser(ser).dibujo,
                            tamano: 24,
                          ),
                          _DibujoRecurso(id: recurso, tamano: 16),
                          const SizedBox(width: 2),
                        ],
                      ],
                    ),
                  )
                : Semantics(
                    label: context.traducir('¿Quién lo necesita?'),
                    child: Icon(
                      Icons.help_outline_rounded,
                      size: 20,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFFD6B656),
                      ),
                    ),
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

  List<Widget> _red(PartidaRed p, double ancho, double? disponible) {
    // La red se ajusta al hueco (menos el contador y los botones), sin
    // bajar de 380 para que los seres no se amontonen.
    final alto = math.min(
      math.min(ancho * 1.25, 640.0),
      disponible == null ? 640.0 : math.max(380.0, disponible - 90),
    );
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
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Texto(
            'Flechas: ${p.necesariasDibujadas} de ${p.necesarias.length}',
            key: const Key('eco-contador'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          // Las flechas ciertas que no hacen falta para terminar también
          // se cuentan, aparte, para que ninguna acertada se pierda.
          if (p.extras > 0)
            Container(
              key: const Key('eco-extras'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFFEF3C7),
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFF59E0B),
                  ),
                  width: 1.5,
                ),
              ),
              child: Texto(
                '+${p.extras} extra',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF92400E),
                  ),
                ),
              ),
            ),
        ],
      ),
      if (p.extras > 0)
        Texto(
          'Las flechas extra también son ciertas, pero no hacen falta para completar la red.',
          style: Theme.of(context).textTheme.bodySmall,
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
              Positioned.fill(
                child: IlustracionEstatica(
                  grupo: 'claro',
                  id: 'red',
                  respaldo: CustomPaint(
                    painter: _PintorEscenaRed(nodos: nodos, radio: tamano * .5),
                  ),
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
                  ? 'Elige un alimento. Tócalo o arrastra desde él.'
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
    'conejo': Color(0xFF2563EB),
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

  List<Widget> _equilibrio(
    PartidaEquilibrio p,
    double ancho,
    double? disponible,
  ) {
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
    // El suceso va en la propia escena (dibujo y nombre); su descripción la
    // dice Natu arriba y, al simular, queda escrita debajo del claro.
    return [
      AnimatedBuilder(
        animation: _tiempo,
        builder: (context, _) {
          final avance = p.viendo ? _tiempo.value : 0.0;
          final estacion = avance * SimulacionClaro.estaciones;
          final i = estacion.floor().clamp(0, SimulacionClaro.estaciones - 1);
          final f = estacion - i;
          // Antes de simular se ve el claro justo después del suceso.
          double valor(String ser) => p.viendo
              ? serie[i].de(ser) + (serie[i + 1].de(ser) - serie[i].de(ser)) * f
              : serie[0].de(ser);
          double relativo(String ser) {
            final base = ser == 'vison'
                ? suceso.invasores
                : SimulacionClaro.equilibrio.de(ser);
            return valor(ser) / base;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _escenaEquilibrio(
                suceso,
                relativo,
                ancho,
                estacion: p.viendo ? i : null,
                // En el móvil, más bajo: la predicción tiene que verse.
                altoMaximo: disponible == null ? null : disponible * .36,
              ),
              if (p.viendo) ...[
                const SizedBox(height: 4),
                Texto(
                  suceso.descripcion,
                  key: ValueKey('suceso-${suceso.id}'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final ser in seres)
                    _fichaEspecie(
                      ser,
                      relativo(ser),
                      viendo: p.viendo,
                      entra: suceso.afecta == ser ? suceso.id : null,
                      preguntando: prediccion?.ser == ser,
                      predicha: predichas[ser],
                    ),
                ],
              ),
              if (p.viendo) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF6D28D9),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        key: const Key('eco-tiempo'),
                        value: _tiempo.value,
                        onChanged: (v) {
                          _tiempo.stop();
                          _tiempo.value = v;
                        },
                      ),
                    ),
                  ],
                ),
                Texto(
                  'Arrastra el tiempo para ver el claro estación a estación.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (p.viendo) ...[
                const SizedBox(height: 14),
                Texto(
                  'Dos años en el claro',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                _grafica(serie, suceso, avance, seres),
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
                const SizedBox(height: 6),
                _leyendaGrafica(suceso, seres),
                const SizedBox(height: 6),
                Texto(
                  'Es un modelo sencillo, porque en un claro de verdad influyen muchas más cosas.',
                  key: const Key('eco-nota-modelo'),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      if (prediccion != null) _panelPrediccion(suceso, prediccion),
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

  /// Cuánto hay de [ser] en la estación [i] respecto a antes del suceso.
  static double _relativoEn(
    List<PoblacionClaro> serie,
    SucesoClaro suceso,
    String ser,
    double t,
  ) {
    final n = serie.length - 1;
    final i = t.floor().clamp(0, n - 1);
    final f = (t - i).clamp(0.0, 1.0);
    final v = serie[i].de(ser) + (serie[i + 1].de(ser) - serie[i].de(ser)) * f;
    return v / SimulacionClaro.base(suceso, ser);
  }

  /// La gráfica de los dos años. Cada línea termina en el dibujo de su
  /// especie, para que se sepa de un vistazo cuál es cuál.
  Widget _grafica(
    List<PoblacionClaro> serie,
    SucesoClaro suceso,
    double avance,
    List<String> seres,
  ) {
    const alto = 200.0;
    final n = serie.length - 1;
    var maximo = 2.0;
    for (final ser in seres) {
      for (var i = 0; i <= n; i++) {
        maximo = math.max(
          maximo,
          _relativoEn(serie, suceso, ser, i.toDouble()),
        );
      }
    }
    maximo = (maximo * 2).ceil() / 2;
    final colores = {
      for (final ser in seres)
        ser: context.coloresNaturales.contenido(_coloresSer[ser]!),
    };
    return LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = restricciones.maxWidth;
        final hasta = avance * n;
        Offset punto(String ser) => _PintorGrafica.punto(
          Size(ancho, alto),
          hasta / n,
          _relativoEn(serie, suceso, ser, hasta),
          maximo,
        );
        return SizedBox(
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  key: const Key('eco-grafica'),
                  painter: _PintorGrafica(
                    valores: {
                      for (final ser in seres)
                        ser: [
                          for (var i = 0; i <= n; i++)
                            _relativoEn(serie, suceso, ser, i.toDouble()),
                        ],
                    },
                    maximo: maximo,
                    avance: avance,
                    sequia: suceso.lluvia < 1 ? suceso.duracion : 0,
                    colores: colores,
                    ejes: context.coloresNaturales.borde(
                      const Color(0xFFCBD5E1),
                    ),
                  ),
                ),
              ),
              for (final ser in seres)
                Positioned(
                  left: punto(ser).dx - 15,
                  top: punto(ser).dy - 15,
                  child: Container(
                    width: 30,
                    height: 30,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.coloresNaturales.superficie(Colors.white),
                      border: Border.all(color: colores[ser]!, width: 2.5),
                    ),
                    child: _DibujoSer(
                      dibujo: _ecosistema.ser(ser).dibujo,
                      tamano: 22,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// La leyenda de la gráfica: cada especie con su dibujo y su color.
  Widget _leyendaGrafica(SucesoClaro suceso, List<String> seres) {
    Widget linea(Color color, {bool discontinua = false}) => SizedBox(
      width: 22,
      height: 6,
      child: discontinua
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(width: 5, height: 3, color: color),
              ],
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
    );
    final estilo = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final ser in seres)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              linea(context.coloresNaturales.contenido(_coloresSer[ser]!)),
              const SizedBox(width: 4),
              _DibujoSer(dibujo: _ecosistema.ser(ser).dibujo, tamano: 20),
              const SizedBox(width: 3),
              Texto(_ecosistema.ser(ser).nombre, style: estilo),
            ],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            linea(
              context.coloresNaturales.borde(const Color(0xFF94A3B8)),
              discontinua: true,
            ),
            const SizedBox(width: 4),
            Texto('Como antes', style: estilo),
          ],
        ),
        if (suceso.lluvia < 1)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 16, height: 12, color: const Color(0x55FB923C)),
              const SizedBox(width: 4),
              Texto('Sequía', style: estilo),
            ],
          ),
      ],
    );
  }

  /// Las respuestas fallidas de cada predicción, para tacharlas.
  final Map<String, Set<String>> _fallidasPrediccion = {};

  /// Difícil: la pregunta de qué le pasará a una especie, con su dibujo, y
  /// tres respuestas que se ven: más animales, los mismos o menos.
  Widget _panelPrediccion(SucesoClaro suceso, PrediccionClaro prediccion) {
    final clave = '${suceso.id}-${prediccion.ser}';
    final fallidas = _fallidasPrediccion[clave] ?? const <String>{};
    final datos = _ecosistema.ser(prediccion.ser);
    final elegida = _elegidas[clave];
    return Container(
      key: ValueKey('pregunta-test-$clave-$_vuelta'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFF38BDF8)),
          width: 2.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFFE0F2FE),
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Texto(
              'Predicción',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF0369A1),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _DibujoSer(dibujo: datos.dibujo, tamano: 40),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  _preguntaPrediccion(prediccion.ser),
                  key: ValueKey('pregunta-$clave'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tendencia in const ['sube', 'igual', 'baja'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _opcionTendencia(
                      tendencia,
                      datos.dibujo,
                      fallida: fallidas.contains(tendencia),
                      acertada:
                          elegida == tendencia &&
                          tendencia == prediccion.respuesta,
                      alTocar: () => _evaluar((p) {
                        _elegidas[clave] = tendencia;
                        final partida = p as PartidaEquilibrio;
                        partida.predecir(tendencia);
                        if (partida.resultado?.acierto != true) {
                          _fallidasPrediccion
                              .putIfAbsent(clave, () => {})
                              .add(tendencia);
                        }
                      }),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Una respuesta de la predicción: tres, dos o un dibujo de la especie y
  /// una flecha hacia arriba, igual o hacia abajo.
  Widget _opcionTendencia(
    String tendencia,
    String dibujo, {
    required bool fallida,
    required bool acertada,
    required VoidCallback alTocar,
  }) {
    final cuantos = switch (tendencia) {
      'sube' => 3,
      'igual' => 2,
      _ => 1,
    };
    final color = switch (tendencia) {
      'sube' => const Color(0xFF15803D),
      'baja' => const Color(0xFFB91C1C),
      _ => const Color(0xFF475569),
    };
    final borde = acertada
        ? EstilosJuego.acierto
        : fallida
        ? const Color(0xFFDC2626)
        : const Color(0xFFCBD5E1);
    return Semantics(
      button: true,
      enabled: !fallida,
      label: context.traducir(_nombreTendencia(tendencia)),
      child: Opacity(
        opacity: fallida ? .5 : 1,
        child: Material(
          color: context.coloresNaturales.superficie(
            acertada
                ? const Color(0xFFDCFCE7)
                : fallida
                ? const Color(0xFFFEE2E2)
                : const Color(0xFFF8FAFC),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: context.coloresNaturales.borde(borde),
              width: acertada || fallida ? 3 : 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('tendencia-$tendencia'),
            onTap: fallida ? null : alTocar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
              child: Column(
                children: [
                  SizedBox(
                    height: 24,
                    child: FittedBox(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var k = 0; k < cuantos; k++)
                            _DibujoSer(dibujo: dibujo, tamano: 24),
                        ],
                      ),
                    ),
                  ),
                  Icon(
                    switch (tendencia) {
                      'sube' => Icons.arrow_upward_rounded,
                      'baja' => Icons.arrow_downward_rounded,
                      _ => Icons.drag_handle_rounded,
                    },
                    size: 24,
                    color: context.coloresNaturales.contenido(color),
                  ),
                  SizedBox(
                    height: 34,
                    child: Center(
                      child: Texto(
                        _nombreTendencia(tendencia),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          height: 1.1,
                          color: context.coloresNaturales.contenido(color),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Dónde se ve cada animal en la escena del Difícil (centro, de 0 a 1).
  static const _sitiosConejo = [
    (.34, .58),
    (.5, .66),
    (.64, .55),
    (.42, .82),
    (.58, .84),
    (.7, .72),
    (.28, .76),
    (.46, .5),
    (.36, .92),
  ];
  static const _sitiosZorro = [
    (.08, .52),
    (.2, .58),
    (.1, .72),
    (.22, .8),
    (.08, .9),
    (.18, .44),
  ];
  static const _sitiosVison = [
    (.8, .56),
    (.76, .74),
    (.88, .66),
    (.84, .9),
    (.72, .9),
    (.9, .46),
  ];

  /// Difícil: el claro tal como está. Cuantos más conejos o zorros hay,
  /// más se ven; la hierba se espesa o se seca.
  Widget _escenaEquilibrio(
    SucesoClaro suceso,
    double Function(String ser) relativo,
    double ancho, {
    required int? estacion,
    double? altoMaximo,
  }) {
    final alto = math.min(
      (ancho * .62).clamp(220.0, 420.0),
      math.max(170.0, altoMaximo ?? 420.0),
    );
    final tamano = (ancho * .11).clamp(30.0, 56.0);
    // En equilibrio se ven cuatro conejos y dos zorros.
    final cuantos = {
      'conejo': (relativo('conejo') * 4).round().clamp(0, _sitiosConejo.length),
      'zorro': (relativo('zorro') * 2).round().clamp(0, _sitiosZorro.length),
      'vison': suceso.conInvasora
          ? (relativo('vison') * 2).round().clamp(0, _sitiosVison.length)
          : 0,
    };
    final hierba = relativo('hierba') * SimulacionClaro.equilibrio.hierba / 100;
    final animado = !_sinMovimiento;
    List<Widget> animales(String ser, List<(double, double)> sitios) => [
      for (var k = 0; k < sitios.length; k++)
        Positioned(
          left: sitios[k].$1 * ancho - tamano / 2,
          top: sitios[k].$2 * alto - tamano / 2,
          child: AnimatedOpacity(
            opacity: k < cuantos[ser]! ? 1 : 0,
            duration: animado
                ? const Duration(milliseconds: 350)
                : Duration.zero,
            child: AnimatedScale(
              scale: k < cuantos[ser]! ? 1 : .4,
              duration: animado
                  ? const Duration(milliseconds: 350)
                  : Duration.zero,
              child: _DibujoSer(
                dibujo: _ecosistema.ser(ser).dibujo,
                tamano: tamano,
              ),
            ),
          ),
        ),
    ];
    const nombresEstacion = ['Primavera', 'Verano', 'Otoño', 'Invierno'];
    final fase = estacion == null ? null : estacion % 4;
    final sequia = estacion == null
        ? suceso.lluvia < 1
        : suceso.sequiaEn(estacion);
    final lluvia =
        suceso.lluvia < 1 && estacion != null && estacion == suceso.duracion;
    final fondo = sequia
        ? 'equilibrio-sequia'
        : switch (fase) {
            1 => 'equilibrio-verano',
            2 => 'equilibrio-otono',
            3 => 'equilibrio-invierno',
            _ => 'equilibrio',
          };
    CustomPainter paisaje({bool soloCambios = false}) =>
        _PintorEscenaEquilibrio(
          hierba: hierba,
          sequia: sequia,
          lluvia: lluvia,
          rio: suceso.conInvasora && (!soloCambios || fondo != 'equilibrio'),
          estacion: fase,
          soloCambios: soloCambios,
        );
    return ClipRRect(
      key: const Key('eco-escena'),
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: ancho,
        height: alto,
        child: Stack(
          children: [
            Positioned.fill(
              child: IlustracionEstatica(
                grupo: 'claro',
                id: fondo,
                respaldo: CustomPaint(painter: paisaje()),
                sobreImagen: CustomPaint(painter: paisaje(soloCambios: true)),
              ),
            ),
            ...animales('zorro', _sitiosZorro),
            ...animales('conejo', _sitiosConejo),
            if (suceso.conInvasora) ...animales('vison', _sitiosVison),
            Positioned(
              left: 10,
              top: 10,
              right: 10,
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      const Color(0xEEFFFFFF),
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: context.coloresNaturales.borde(
                        const Color(0xFFFB923C),
                      ),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _IconoSuceso(id: suceso.id, tamano: 26),
                      const SizedBox(width: 6),
                      // Antes de simular, el nombre del suceso; después, la
                      // estación que se está viendo.
                      if (estacion == null)
                        Flexible(
                          child: Texto(
                            suceso.nombre,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
                            ),
                          ),
                        )
                      else
                        Flexible(
                          child: Texto(
                            'Año ${estacion ~/ 4 + 1} · '
                            '${nombresEstacion[estacion % 4]}',
                            key: const Key('eco-estacion'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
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
      ),
    );
  }

  /// Una especie del claro: cuántos hay respecto a antes, de quién se
  /// pregunta y qué se ha predicho.
  Widget _fichaEspecie(
    String ser,
    double relativo, {
    required bool viendo,
    required String? entra,
    required bool preguntando,
    required String? predicha,
  }) {
    final datos = _ecosistema.ser(ser);
    final color = _coloresSer[ser]!;
    final tendencia = relativo > 1.15
        ? 'sube'
        : relativo < .85
        ? 'baja'
        : 'igual';
    final colorTendencia = switch (tendencia) {
      'sube' => const Color(0xFF15803D),
      'baja' => const Color(0xFFB91C1C),
      _ => const Color(0xFF475569),
    };
    return Semantics(
      label: context.traducir(datos.nombre),
      value: '${(relativo * 100).round()} %',
      child: AnimatedContainer(
        key: Key('eco-especie-$ser'),
        duration: const Duration(milliseconds: 250),
        width: 104,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            preguntando ? const Color(0xFFFFF7ED) : Colors.white,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.coloresNaturales.borde(
              preguntando ? const Color(0xFFEA580C) : color,
            ),
            width: preguntando ? 4 : 2,
          ),
          boxShadow: preguntando
              ? [
                  BoxShadow(
                    color: const Color(0xFFFB923C).withValues(alpha: .45),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _DibujoSer(dibujo: datos.dibujo, tamano: 34),
                if (entra != null) ...[
                  const SizedBox(width: 2),
                  _IconoSuceso(id: entra, tamano: 22),
                ],
              ],
            ),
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
            SizedBox(
              height: 26,
              child: viendo
                  ? FittedBox(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _iconoTendencia(tendencia),
                            size: 20,
                            color: context.coloresNaturales.contenido(
                              colorTendencia,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Texto(
                            '${(relativo * 100).round()} %',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: context.coloresNaturales.contenido(
                                colorTendencia,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : predicha != null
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
    final (grupoArte, idArte) = switch (id) {
      'bellotas' => ('retos', 'encina-dehesa'),
      'piedra' => ('vivo', 'vivo-piedra'),
      'hierba' when !luz => ('claro', 'hierba-seca'),
      'hierba' when !agua => ('claro', 'hierba-baja'),
      'hierba' => ('plantas', 'hierba'),
      _ => ('claro', id),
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
        child: IlustracionEstatica(
          grupo: grupoArte,
          id: idArte,
          respaldo: CustomPaint(
            painter: _PintorDibujoClaro(id, luz: luz, agua: agua),
          ),
        ),
      ),
    };
  }
}

/// Dibujos de la tarjeta de cada nivel: lo que se hace en él.
List<Widget> _muestrasNivel(String nivelId) => switch (nivelId) {
  // Dar a cada ser vivo lo que necesita.
  'facil' => [
    dibujoSerClaro('animal:conejo', 38),
    dibujoSerClaro('lluvia', 38),
  ],
  // La red: quién se come a quién y los hongos que descomponen.
  'medio' => [dibujoSerClaro('animal:zorro', 38), dibujoSerClaro('setas', 38)],
  // Los sucesos que cambian el equilibrio.
  'dificil' => [
    const _IconoSuceso(id: 'sequia', tamano: 38),
    const _IconoSuceso(id: 'invasora', tamano: 38),
  ],
  _ => const [],
};

/// Un ser vivo o un recurso para una miniatura del claro.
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
    _ => _DibujoSer(dibujo: id, tamano: tamano),
  };
}

/// El dibujo de cada suceso: lo que pasa, con los animales del claro y una
/// señal (más, menos, enfermo, invasor).
class _IconoSuceso extends StatelessWidget {
  const _IconoSuceso({required this.id, required this.tamano});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    Widget animal(String dibujo, double t) =>
        _DibujoSer(dibujo: dibujo, tamano: t);
    Widget insignia(IconData icono, Color color) => Container(
      width: tamano * .46,
      height: tamano * .46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: tamano * .04),
      ),
      child: Icon(icono, size: tamano * .3, color: Colors.white),
    );
    Widget conInsignia(Widget fondo, Widget marca) => SizedBox.square(
      dimension: tamano,
      child: Stack(
        children: [
          Positioned.fill(child: fondo),
          Positioned(right: 0, bottom: 0, child: marca),
        ],
      ),
    );
    final respaldo = switch (id) {
      'enfermedad' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: animal('animal:conejo', tamano * .82),
        ),
        insignia(Icons.thermostat_rounded, const Color(0xFFDC2626)),
      ),
      'mas-zorros' => conInsignia(
        Stack(
          children: [
            Positioned(
              left: 0,
              top: tamano * .12,
              child: animal('animal:zorro', tamano * .62),
            ),
            Positioned(
              right: tamano * .04,
              top: 0,
              child: animal('animal:zorro', tamano * .62),
            ),
          ],
        ),
        insignia(Icons.add_rounded, const Color(0xFF16A34A)),
      ),
      'sin-zorros' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: Opacity(
            opacity: .4,
            child: animal('animal:zorro', tamano * .82),
          ),
        ),
        insignia(Icons.logout_rounded, const Color(0xFF57534E)),
      ),
      'invasora' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: animal('claro:vison', tamano * .86),
        ),
        insignia(Icons.priority_high_rounded, const Color(0xFFD97706)),
      ),
      _ => SizedBox.square(
        dimension: tamano,
        child: CustomPaint(painter: _PintorDibujoClaro('suceso-$id')),
      ),
    };
    return switch (id) {
      'sequia' || 'enfermedad' || 'invasora' => SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: 'claro',
          id: 'suceso-$id',
          respaldo: respaldo,
        ),
      ),
      _ => respaldo,
    };
  }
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
        final rayo = Paint()
          ..color = const Color(0xFFF97316)
          ..strokeWidth = math.max(1.6, w * .05)
          ..strokeCap = StrokeCap.round;
        final sol = Offset(w * .66, h * .3);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final u = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(sol + u * w * .2, sol + u * w * .28, rayo);
        }
        relleno(
          Path()..addOval(Rect.fromCircle(center: sol, radius: w * .15)),
          const Color(0xFFFB923C),
        );
        relleno(
          Path()..addRect(Rect.fromLTWH(w * .04, h * .7, w * .92, h * .24)),
          const Color(0xFFD6B57A),
        );
        for (final x in const [.2, .48, .76]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * x, h * .72)
              ..lineTo(w * (x + .05), h * .8)
              ..lineTo(w * (x + .02), h * .9),
            trazo,
          );
        }
        // Una planta mustia, con las hojas caídas.
        final tallo = Paint()
          ..color = const Color(0xFFA16207)
          ..strokeWidth = math.max(1.6, w * .05)
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawPath(
          Path()
            ..moveTo(w * .24, h * .7)
            ..quadraticBezierTo(w * .26, h * .44, w * .4, h * .48),
          tallo,
        );
        for (final (x, y) in const [(.2, .56), (.3, .62)]) {
          canvas.drawLine(
            Offset(w * (x + .04), h * (y - .04)),
            Offset(w * x, h * (y + .06)),
            tallo,
          );
        }
      case 'vison':
        // Provisional: un visón oscuro, alargado, de patas cortas y cola
        // larga.
        const pelo = Color(0xFF3F2A1E);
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
  });

  final bool sol, lluvia, charca, madriguera;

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
      old.madriguera != madriguera;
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

/// Gráfica de las especies durante las ocho estaciones simuladas, respecto
/// a cómo estaba el claro antes del suceso.
class _PintorGrafica extends CustomPainter {
  const _PintorGrafica({
    required this.valores,
    required this.maximo,
    required this.avance,
    required this.sequia,
    required this.colores,
    required this.ejes,
  });

  /// Para cada especie, cuánto hay en cada estación respecto a antes.
  final Map<String, List<double>> valores;

  /// El valor más alto que cabe en la gráfica (2 = el doble que antes).
  final double maximo;
  final double avance;

  /// Cuántas estaciones dura la sequía (0 si no hay).
  final int sequia;
  final Map<String, Color> colores;
  final Color ejes;

  /// Dónde cae un valor: [x] de 0 a 1 a lo ancho y [v] respecto a antes.
  static Offset punto(Size size, double x, double v, double maximo) => Offset(
    size.width * x,
    (size.height - 8) - (v / maximo).clamp(0.0, 1.0) * (size.height - 26),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final n = valores.values.first.length - 1;
    if (sequia > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w * sequia / n, h - 1),
        Paint()..color = const Color(0x33FB923C),
      );
    }
    final eje = Paint()
      ..color = ejes
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, h - 1), Offset(w, h - 1), eje);
    // Separación entre el año 1 y el año 2, y marcas de estación.
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), eje);
    for (var i = 0; i <= n; i++) {
      canvas.drawLine(Offset(w * i / n, h - 6), Offset(w * i / n, h), eje);
    }
    // La línea discontinua es el claro antes del suceso.
    final antes = punto(size, 0, 1, maximo).dy;
    final discontinua = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 2;
    for (var x = 0.0; x < w; x += 12) {
      canvas.drawLine(Offset(x, antes), Offset(x + 6, antes), discontinua);
    }
    final hasta = avance * n;
    for (final MapEntry(key: ser, value: serie) in valores.entries) {
      final camino = Path();
      final inicio = punto(size, 0, serie[0], maximo);
      camino.moveTo(inicio.dx, inicio.dy);
      for (var i = 1; i <= n; i++) {
        if (i <= hasta) {
          final p = punto(size, i / n, serie[i], maximo);
          camino.lineTo(p.dx, p.dy);
        } else {
          if (hasta > i - 1) {
            final f = hasta - (i - 1);
            final v = serie[i - 1] + (serie[i] - serie[i - 1]) * f;
            final p = punto(size, hasta / n, v, maximo);
            camino.lineTo(p.dx, p.dy);
          }
          break;
        }
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = colores[ser]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorGrafica old) =>
      old.avance != avance || old.maximo != maximo;
}

/// Un árbol de copa redonda, con el tronco y la copa del color de la
/// estación.
void _arbolClaro(
  Canvas canvas,
  Offset pie,
  double alto,
  Color copa, {
  bool desnudo = false,
}) {
  final tronco = Paint()..color = const Color(0xFF7A5230);
  canvas.drawRect(
    Rect.fromCenter(
      center: pie - Offset(0, alto * .25),
      width: alto * .12,
      height: alto * .5,
    ),
    tronco,
  );
  if (desnudo) {
    final rama = Paint()
      ..color = const Color(0xFF7A5230)
      ..strokeWidth = alto * .05
      ..strokeCap = StrokeCap.round;
    for (final (dx, dy) in [(-.25, -.85), (.22, -.9), (0.0, -1.0)]) {
      canvas.drawLine(
        pie - Offset(0, alto * .45),
        pie + Offset(dx * alto, dy * alto),
        rama,
      );
    }
    return;
  }
  final centro = pie - Offset(0, alto * .68);
  for (final (dx, dy, r) in [
    (-.18, .08, .26),
    (.18, .06, .26),
    (0.0, -.12, .3),
  ]) {
    canvas.drawCircle(
      centro + Offset(dx * alto, dy * alto),
      r * alto,
      Paint()..color = copa,
    );
  }
  canvas.drawCircle(
    centro + Offset(-alto * .08, -alto * .18),
    alto * .1,
    Paint()..color = Color.lerp(copa, Colors.white, .18)!,
  );
}

/// Una nube blanca hecha de tres bolas.
void _nubeClaro(Canvas canvas, Offset c, double r, {Color? color}) {
  final p = Paint()..color = color ?? const Color(0xF2FFFFFF);
  canvas.drawCircle(c, r * 1.3, p);
  canvas.drawCircle(c + Offset(-r * 1.4, r * .4), r, p);
  canvas.drawCircle(c + Offset(r * 1.4, r * .4), r, p);
  canvas.drawRect(
    Rect.fromLTRB(
      c.dx - r * 1.4,
      c.dy + r * .4,
      c.dx + r * 1.4,
      c.dy + r * 1.4,
    ),
    p,
  );
}

/// Una mata de hierba de [briznas] hojas.
void _mataClaro(Canvas canvas, Offset pie, double alto, Color color) {
  final p = Paint()
    ..color = color
    ..strokeWidth = math.max(1.6, alto * .09)
    ..strokeCap = StrokeCap.round;
  for (var k = -2; k <= 2; k++) {
    canvas.drawLine(
      pie + Offset(k * alto * .07, 0),
      pie + Offset(k * alto * .24, -alto * (1 - k.abs() * .14)),
      p,
    );
  }
}

/// La boca de una madriguera excavada en la tierra: un montón de tierra con
/// un agujero oscuro. [suelo] es la línea donde se apoya.
void _madrigueraClaro(Canvas canvas, Offset suelo, double ancho, Paint tinta) {
  final monton = Path()
    ..moveTo(suelo.dx - ancho * .75, suelo.dy)
    ..quadraticBezierTo(
      suelo.dx,
      suelo.dy - ancho * .75,
      suelo.dx + ancho * .75,
      suelo.dy,
    )
    ..close();
  canvas.drawPath(monton, Paint()..color = const Color(0xFFA47148));
  canvas.drawPath(monton, tinta);
  final agujero = Path()
    ..addArc(
      Rect.fromCenter(center: suelo, width: ancho * .62, height: ancho * .7),
      math.pi,
      math.pi,
    )
    ..close();
  canvas.drawPath(agujero, Paint()..color = const Color(0xFF2B1B10));
}

/// Medio: el claro con un sitio para cada ser vivo. Cada hábitat se coloca
/// junto a su ser: la ladera con la madriguera del zorro, la encina donde se
/// posa el búho, la madriguera del conejo, el agujero del ratón entre las
/// raíces, la hojarasca y, bajo tierra, los hilos del hongo que descompone.
class _PintorEscenaRed extends CustomPainter {
  const _PintorEscenaRed({required this.nodos, required this.radio});

  final Map<String, Offset> nodos;
  final double radio;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .4;
    final suelo = h * .8;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void relleno(Path p, Color c, {bool borde = true}) {
      canvas.drawPath(p, Paint()..color = c);
      if (borde) canvas.drawPath(p, tinta);
    }

    // Cielo, sol y nubes.
    final cielo = Rect.fromLTWH(0, 0, w, horizonte + 20);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7CC8F5), Color(0xFFDDF2FF)],
        ).createShader(cielo),
    );
    final sol = Offset(w * .42, h * .075);
    final rayo = Paint()
      ..color = const Color(0xFFFBBF24)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final u = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(sol + u * w * .07, sol + u * w * .095, rayo);
    }
    canvas.drawCircle(sol, w * .055, Paint()..color = const Color(0xFFFACC15));
    canvas.drawCircle(sol, w * .055, tinta);
    _nubeClaro(canvas, Offset(w * .22, h * .05), w * .035);

    // Lomas lejanas con un bosque al fondo.
    canvas.drawPath(
      Path()
        ..moveTo(0, horizonte)
        ..quadraticBezierTo(w * .25, horizonte - h * .06, w * .5, horizonte)
        ..quadraticBezierTo(
          w * .75,
          horizonte - h * .07,
          w,
          horizonte - h * .01,
        )
        ..lineTo(w, horizonte + 20)
        ..lineTo(0, horizonte + 20)
        ..close(),
      Paint()..color = const Color(0xFF9CC98A),
    );
    for (var i = 0; i < 6; i++) {
      _arbolClaro(
        canvas,
        Offset(w * (.36 + i * .05), horizonte + h * .005),
        h * .06,
        const Color(0xFF6FA35E),
      );
    }

    // La pradera.
    final prado = Rect.fromLTWH(0, horizonte, w, suelo - horizonte);
    canvas.drawRect(
      prado,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB4DD8C), Color(0xFF86BF5E)],
        ).createShader(prado),
    );

    // La ladera del zorro, apoyada en la pradera, con su madriguera
    // excavada en ella.
    final zorro = nodos['zorro'];
    if (zorro != null) {
      final cima = zorro.dy + radio * .85;
      final fin = zorro.dx + radio * 4.4;
      final pie = horizonte + h * .1;
      double alto(double x) {
        if (x <= zorro.dx) return cima;
        final t = ((x - zorro.dx) / (fin - zorro.dx)).clamp(0.0, 1.0);
        return cima + (pie - cima) * (t * t * (3 - 2 * t));
      }

      final contorno = Path()..moveTo(0, alto(0));
      for (var x = 4.0; x <= fin; x += 4) {
        contorno.lineTo(x, alto(x));
      }
      final ladera = Path.from(contorno)
        ..lineTo(fin, pie + 2)
        ..lineTo(0, pie + 2)
        ..close();
      relleno(ladera, const Color(0xFF8DB86A), borde: false);
      canvas.drawPath(contorno, tinta);
      // Algunas piedras y matas en la ladera.
      for (final (dx, r) in [(-.6, .2), (3.4, .16)]) {
        final x = zorro.dx + dx * radio;
        canvas.drawCircle(
          Offset(x, alto(x) + radio * .35),
          radio * r,
          Paint()..color = const Color(0xFFA8A29E),
        );
      }
      final xBoca = zorro.dx + radio * 2.5;
      _madrigueraClaro(
        canvas,
        Offset(xBoca, alto(xBoca) + radio * .75),
        radio * 1.3,
        tinta,
      );
    }

    // La encina: el búho en una rama y las bellotas en la copa.
    final buho = nodos['buho'];
    final encina = nodos['encina'];
    final raton = nodos['raton'];
    if (buho != null && encina != null) {
      final copa = Offset(
        (buho.dx + encina.dx) / 2 + radio * .3,
        (buho.dy + encina.dy) / 2 + radio * .5,
      );
      final r = math.max((encina - buho).distance / 2 + radio * .7, w * .18);
      final xTronco = copa.dx + radio * .4;
      final base = raton != null ? raton.dy + radio * .55 : horizonte + h * .2;
      relleno(
        Path()
          ..moveTo(xTronco - radio * .32, copa.dy + r * .3)
          ..lineTo(xTronco - radio * .45, base)
          ..quadraticBezierTo(
            xTronco - radio * .9,
            base + radio * .25,
            xTronco - radio * 1.1,
            base + radio * .3,
          )
          ..lineTo(xTronco + radio * 1.1, base + radio * .3)
          ..quadraticBezierTo(
            xTronco + radio * .9,
            base + radio * .25,
            xTronco + radio * .45,
            base,
          )
          ..lineTo(xTronco + radio * .32, copa.dy + r * .3)
          ..close(),
        const Color(0xFF7A5230),
      );
      var hojas = Path();
      for (final (dx, dy, k) in [
        (0.0, 0.0, .62),
        (-.55, .15, .5),
        (.55, .1, .52),
        (-.3, -.42, .5),
        (.35, -.4, .5),
        (.05, .42, .45),
      ]) {
        hojas = Path.combine(
          PathOperation.union,
          hojas,
          Path()..addOval(
            Rect.fromCircle(
              center: copa + Offset(dx * r, dy * r),
              radius: r * k,
            ),
          ),
        );
      }
      relleno(hojas, const Color(0xFF3F8A3A));
      for (var i = 0; i < 14; i++) {
        final a = i * 2.4;
        final p =
            copa + Offset(math.cos(a), math.sin(a)) * r * (.25 + (i % 4) * .17);
        canvas.drawCircle(p, r * .1, Paint()..color = const Color(0xFF56A84A));
      }
      // La rama donde se posa el búho.
      canvas.drawLine(
        Offset(xTronco, copa.dy + r * .1),
        Offset(buho.dx - radio * .6, buho.dy + radio * .65),
        Paint()
          ..color = const Color(0xFF7A5230)
          ..strokeWidth = radio * .2
          ..strokeCap = StrokeCap.round,
      );
      // El agujero del ratón entre las raíces.
      if (raton != null) {
        relleno(
          Path()
            ..addArc(
              Rect.fromCenter(
                center: Offset(xTronco - radio * .75, base + radio * .3),
                width: radio * .6,
                height: radio * .55,
              ),
              math.pi,
              math.pi,
            )
            ..close(),
          const Color(0xFF2B1B10),
        );
      }
    }

    // La madriguera del conejo, en la pradera.
    final conejo = nodos['conejo'];
    if (conejo != null) {
      _madrigueraClaro(
        canvas,
        conejo + Offset(radio * 1.45, radio * .75),
        radio * 1.1,
        tinta,
      );
    }

    // Matas de hierba alta junto a la hierba y por toda la pradera.
    final hierba = nodos['hierba'];
    if (hierba != null) {
      for (final (dx, dy) in [
        (-1.1, .7),
        (1.2, .8),
        (.2, 1.05),
        (-.4, 1.2),
        (1.6, 1.3),
      ]) {
        _mataClaro(
          canvas,
          hierba + Offset(dx * radio, dy * radio),
          radio * .7,
          const Color(0xFF3F8F2F),
        );
      }
    }
    for (var i = 0; i < 12; i++) {
      final p = Offset(
        w * ((i * .37 + .05) % 1),
        horizonte + (suelo - horizonte) * (.2 + (i * .29) % .75),
      );
      _mataClaro(canvas, p, radio * .3, const Color(0xFF3F8F2F));
      if (i.isEven) {
        canvas.drawCircle(
          p + Offset(radio * .3, -radio * .15),
          2.6,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          p + Offset(radio * .3, -radio * .15),
          1.1,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }

    // El suelo por dentro: tierra, piedras y una lombriz.
    final tierra = Rect.fromLTWH(0, suelo, w, h - suelo);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8B5E3C), Color(0xFF5D3A22)],
        ).createShader(tierra),
    );
    canvas.drawLine(
      Offset(0, suelo),
      Offset(w, suelo),
      Paint()
        ..color = const Color(0xFF4E7D2F)
        ..strokeWidth = 4,
    );
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
        Offset(
          w * ((i * .41 + .03) % 1),
          suelo + (h - suelo) * (.2 + (i * .37) % .7),
        ),
        i % 4 == 0 ? 4 : 1.8,
        Paint()
          ..color = i % 4 == 0
              ? const Color(0x66FFFFFF)
              : const Color(0x55000000),
      );
    }
    final lombriz = Path()
      ..moveTo(w * .5, suelo + (h - suelo) * .55)
      ..cubicTo(
        w * .53,
        suelo + (h - suelo) * .35,
        w * .56,
        suelo + (h - suelo) * .8,
        w * .6,
        suelo + (h - suelo) * .6,
      );
    canvas.drawPath(
      lombriz,
      Paint()
        ..color = const Color(0xFFF9A8D4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // La hojarasca: hojas caídas sobre el suelo.
    final hojas = nodos['hojas'];
    if (hojas != null) {
      for (var i = 0; i < 12; i++) {
        final p = Offset(
          hojas.dx + (i - 5.5) * radio * .32,
          suelo - 2 + (i % 3) * 3.0,
        );
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(i * .9);
        relleno(
          Path()..addOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: radio * .4,
              height: radio * .2,
            ),
          ),
          [
            const Color(0xFFD97706),
            const Color(0xFFB45309),
            const Color(0xFFCA8A04),
          ][i % 3],
        );
        canvas.restore();
      }
    }

    // Bajo las setas, los hilos blancos del hongo (el micelio) se extienden
    // por la tierra y llegan hasta las hojas caídas: así las descompone.
    final setas = nodos['setas'];
    if (setas != null) {
      final hilo = Paint()
        ..color = const Color(0xCCFFF7ED)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final raiz = Offset(setas.dx, suelo + (h - suelo) * .2);
      final destinos = [
        if (hojas != null) Offset(hojas.dx + radio * .6, suelo + 6),
        Offset(setas.dx + radio * 2.2, suelo + (h - suelo) * .3),
        Offset(setas.dx + radio * 1.4, suelo + (h - suelo) * .62),
        Offset(setas.dx - radio * 1.8, suelo + (h - suelo) * .55),
      ];
      for (final (k, fin) in destinos.indexed) {
        final medio =
            Offset.lerp(raiz, fin, .5)! + Offset(0, k.isEven ? 8 : -6);
        canvas.drawPath(
          Path()
            ..moveTo(raiz.dx, raiz.dy)
            ..quadraticBezierTo(medio.dx, medio.dy, fin.dx, fin.dy),
          hilo,
        );
        // Ramitas cortas que salen del hilo.
        for (final t in [.35, .7]) {
          final p = Offset.lerp(raiz, fin, t)!;
          canvas.drawLine(p, p + Offset(5, k.isEven ? 6 : -6), hilo);
        }
      }
      // Un tocón en la superficie, junto a las setas.
      final toco = Offset(setas.dx + radio * 1.6, suelo);
      relleno(
        Path()
          ..moveTo(toco.dx - radio * .5, suelo)
          ..lineTo(toco.dx - radio * .4, suelo - radio * .7)
          ..lineTo(toco.dx + radio * .4, suelo - radio * .7)
          ..lineTo(toco.dx + radio * .5, suelo)
          ..close(),
        const Color(0xFF8D6E63),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(toco.dx, suelo - radio * .7),
          width: radio * .8,
          height: radio * .26,
        ),
        Paint()..color = const Color(0xFFD7B98E),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(toco.dx, suelo - radio * .7),
          width: radio * .8,
          height: radio * .26,
        ),
        tinta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorEscenaRed old) =>
      old.radio != radio || old.nodos.length != nodos.length;
}

/// Difícil: el claro tal como está en cada momento. La hierba crece o se
/// seca, las estaciones cambian el color y los animales los pone la
/// pantalla encima.
class _PintorEscenaEquilibrio extends CustomPainter {
  const _PintorEscenaEquilibrio({
    required this.hierba,
    required this.sequia,
    required this.lluvia,
    required this.rio,
    required this.estacion,
    this.soloCambios = false,
  });

  /// Cuánta hierba hay, de 0 a 1.
  final double hierba;
  final bool sequia;

  /// Vuelve a llover tras la sequía.
  final bool lluvia;

  /// Un río a la derecha, por donde llega el visón.
  final bool rio;

  /// 0 primavera, 1 verano, 2 otoño, 3 invierno; null antes de simular.
  final int? estacion;
  final bool soloCambios;

  @override
  void paint(Canvas canvas, Size size) {
    if (!soloCambios) _pintarFondo(canvas, size);
    _pintarCambios(canvas, size);
  }

  void _pintarFondo(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .34;
    final invierno = estacion == 3;
    final otono = estacion == 2;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // El cielo: anaranjado con la sequía, gris en invierno o con lluvia.
    final cielo = Rect.fromLTWH(0, 0, w, horizonte + 10);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sequia
              ? const [Color(0xFFFFB45C), Color(0xFFFFEBC2)]
              : invierno || lluvia
              ? const [Color(0xFFA9BACB), Color(0xFFE2E8F0)]
              : const [Color(0xFF7CC8F5), Color(0xFFDDF2FF)],
        ).createShader(cielo),
    );
    final sol = Offset(w * .5, h * .11);
    if (sequia) {
      final rayo = Paint()
        ..color = const Color(0xFFF97316)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final u = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(sol + u * h * .1, sol + u * h * .14, rayo);
      }
      canvas.drawCircle(sol, h * .08, Paint()..color = const Color(0xFFF97316));
    } else if (!lluvia) {
      canvas.drawCircle(
        sol,
        h * .055,
        Paint()..color = const Color(0xFFFACC15),
      );
    }
    if (!sequia) {
      final gris = invierno || lluvia ? const Color(0xFFE5E7EB) : null;
      _nubeClaro(canvas, Offset(w * .24, h * .1), h * .035, color: gris);
      _nubeClaro(canvas, Offset(w * .74, h * .08), h * .03, color: gris);
    }
    // Montes lejanos y un bosque del color de la estación.
    canvas.drawPath(
      Path()
        ..moveTo(0, horizonte)
        ..lineTo(w * .2, horizonte - h * .12)
        ..lineTo(w * .38, horizonte - h * .03)
        ..lineTo(w * .55, horizonte - h * .14)
        ..lineTo(w * .78, horizonte - h * .02)
        ..lineTo(w, horizonte - h * .09)
        ..lineTo(w, horizonte)
        ..close(),
      Paint()
        ..color = sequia ? const Color(0xFFC9A77C) : const Color(0xFF94A3B8),
    );
    if (invierno) {
      for (final (x, y) in [(.2, .12), (.55, .14)]) {
        canvas.drawPath(
          Path()
            ..moveTo(w * x, horizonte - h * y)
            ..lineTo(w * (x - .04), horizonte - h * (y - .04))
            ..lineTo(w * (x + .04), horizonte - h * (y - .04))
            ..close(),
          Paint()..color = Colors.white,
        );
      }
    }
    final copa = sequia
        ? const Color(0xFFA3A35A)
        : otono
        ? const Color(0xFFD97706)
        : const Color(0xFF4D8F3F);
    for (var i = 0; i < 9; i++) {
      _arbolClaro(
        canvas,
        Offset(w * (.3 + i * .065), horizonte + h * .02),
        h * (.13 + (i % 3) * .02),
        i.isEven ? copa : Color.lerp(copa, Colors.black, .12)!,
        desnudo: invierno && i.isOdd,
      );
    }

    // La pradera.
    final colorPrado = sequia
        ? const Color(0xFFD9C27E)
        : switch (estacion) {
            1 => const Color(0xFFB9D873),
            2 => const Color(0xFFC5C97A),
            3 => const Color(0xFFD5DFCF),
            _ => const Color(0xFFA8D883),
          };
    final prado = Rect.fromLTWH(0, horizonte + h * .02, w, h);
    canvas.drawRect(
      prado,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorPrado, Color.lerp(colorPrado, Colors.black, .12)!],
        ).createShader(prado),
    );

    // La ladera de los zorros, con su madriguera excavada.
    final pieLadera = horizonte + h * .2;
    final ladera = Path()
      ..moveTo(0, horizonte - h * .02)
      ..quadraticBezierTo(w * .16, horizonte - h * .06, w * .3, pieLadera)
      ..lineTo(0, pieLadera)
      ..close();
    canvas.drawPath(
      ladera,
      Paint()
        ..color = sequia ? const Color(0xFFBFA76A) : const Color(0xFF7FAE5B),
    );
    canvas.drawPath(ladera, tinta);
    _madrigueraClaro(
      canvas,
      Offset(w * .13, horizonte + h * .1),
      h * .14,
      tinta,
    );
    for (final (x, y, r) in [(.05, .07, .025), (.22, .13, .02)]) {
      canvas.drawCircle(
        Offset(w * x, horizonte + h * y),
        h * r,
        Paint()..color = const Color(0xFFA8A29E),
      );
    }
    // Las madrigueras de los conejos, en el centro de la pradera.
    for (final (x, y) in [(.44, .62), (.62, .82)]) {
      _madrigueraClaro(canvas, Offset(w * x, h * y), h * .09, tinta);
    }

    if (sequia) {
      // Grietas en la tierra seca.
      final grieta = Paint()
        ..color = const Color(0x998A6A3A)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 8; i++) {
        final x = w * (.08 + i * .11);
        final y = h * (.6 + (i % 3) * .12);
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + w * .03, y + h * .03)
            ..lineTo(x + w * .02, y + h * .06)
            ..moveTo(x + w * .03, y + h * .03)
            ..lineTo(x + w * .06, y + h * .035),
          grieta,
        );
      }
    }
  }

  void _pintarCambios(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizonte = h * .34;
    final invierno = estacion == 3;
    final otono = estacion == 2;
    final tinta = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    if (lluvia) {
      final gota = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 18; i++) {
        final x = w * (.08 + (i * .37) % .9);
        final y = h * (.18 + (i * .23) % .7);
        canvas.drawLine(Offset(x, y), Offset(x - 3, y + 9), gota);
      }
    }

    if (rio) {
      final agua = Path()
        ..moveTo(w * .84, horizonte + h * .02)
        ..quadraticBezierTo(w * .78, h * .65, w * .88, h)
        ..lineTo(w, h)
        ..lineTo(w, horizonte + h * .02)
        ..close();
      canvas.drawPath(agua, Paint()..color = const Color(0xFF60A5FA));
      canvas.drawPath(agua, tinta);
      final brillo = Paint()
        ..color = const Color(0xAAFFFFFF)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final y = h * (.5 + i * .12);
        canvas.drawLine(Offset(w * .89, y), Offset(w * .95, y), brillo);
      }
    }

    // Las matas de hierba: más o menos, y más verdes o más secas.
    const huecos = 24;
    final matas = (hierba * huecos).round().clamp(0, huecos);
    final verde = Color.lerp(
      const Color(0xFFB08A4A),
      const Color(0xFF2F8F3A),
      sequia ? .2 : (invierno ? .55 : (otono ? .75 : 1)),
    )!;
    for (var i = 0; i < matas; i++) {
      final c = Offset(
        w * (.06 + ((i * .53) % 1) * .76),
        h * (.52 + ((i * .37) % 1) * .44),
      );
      _mataClaro(canvas, c, h * (.06 + (i % 3) * .015), verde);
      if (estacion == 0 && i % 3 == 0) {
        // En primavera, la hierba florece.
        canvas.drawCircle(
          c + Offset(0, -h * .06),
          2.8,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          c + Offset(0, -h * .06),
          1.2,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }
    if (invierno && !sequia) {
      for (var i = 0; i < 6; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * (.12 + i * .14), h * (.6 + (i % 2) * .22)),
            width: w * .09,
            height: h * .03,
          ),
          Paint()..color = const Color(0xDDFFFFFF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorEscenaEquilibrio old) =>
      old.hierba != hierba ||
      old.sequia != sequia ||
      old.lluvia != lluvia ||
      old.rio != rio ||
      old.estacion != estacion ||
      old.soloCambios != soloCambios;
}
