import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/datos/registro_errores.dart';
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

part 'ecosistema/dibujos_claro.dart';
part 'ecosistema/escenas.dart';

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
      } catch (error, pila) {
        registrarError(error, pila, '_EcosistemaPageState._guardar');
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
  Widget construirPantalla(BuildContext context) {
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
