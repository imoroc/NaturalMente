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

/// «Herbario desmontable»: Fácil monta plantas distintas pieza a pieza,
/// Medio compara sus partes en una tabla y Difícil prepara un pliego de
/// herbario como los científicos (recoger, prensar y etiquetar).
class HerbarioPage extends StatefulWidget {
  const HerbarioPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<HerbarioPage> createState() => _HerbarioPageState();
}

const _nombresLugar = {'raiz': 'Raíz', 'tallo': 'Tallo', 'hoja': 'Hojas'};

class _HerbarioPageState extends State<HerbarioPage>
    with FeedbackAcierto<HerbarioPage> {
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

  /// Hueco sobre el que se arrastra una pieza (Fácil).
  String? _sobreHueco;

  /// La muestra se mira con la lupa (Medio).
  bool _lupa = false;

  Herbario get _herbario => widget.actividad.herbario!;

  void _empezar(NivelHerbario nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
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
      _sobreHueco = null;
      _lupa = false;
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

  /// Evalúa una acción del niño: colocar, clasificar, recoger, prensar,
  /// etiquetar o responder.
  void _evaluar(void Function(PartidaHerbario partida) accion) {
    final partida = _partida;
    if (partida == null || !iniciarPasoEvaluado()) return;
    final antes = partida.resultado;
    setState(() {
      _sobreHueco = null;
      accion(partida);
    });
    final resultado = partida.resultado;
    if (identical(resultado, antes) || resultado == null) {
      // La acción no hacía nada (por ejemplo, una pieza ya colocada).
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
    final cambiaVista = partida.pendiente;
    confirmarPaso(
      conservarTablero: !cambiaVista,
      alContinuar: () {
        partida.avanzar();
        _lupa = false;
        if (partida.enPregunta) mostrarDestinoPaso(_pregunta);
      },
    );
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

  String _subtitulo(PartidaHerbario partida) => switch (partida.fase) {
    FaseMontar(:final plantas) =>
      context
          .traducir('Planta {0} de {1}')
          .replaceFirst('{0}', '${partida.indicePlanta + 1}')
          .replaceFirst('{1}', '${plantas.length}'),
    FaseComparar(:final rondas) =>
      context
          .traducir('Comparación {0} de {1}: {2}')
          .replaceFirst('{0}', '${partida.indiceRonda + 1}')
          .replaceFirst('{1}', '${rondas.length}')
          .replaceFirst('{2}', context.traducir(partida.ronda!.nombre)),
    FaseRecoger() => context.traducir('1. Recoger'),
    FasePrensar() => context.traducir('2. Prensar'),
    FaseEtiquetar() => context.traducir('3. Etiquetar'),
    null =>
      partida.completa
          ? context.traducir('¡Herbario completado!')
          : context.traducir('Pregunta final'),
  };

  Widget _juego(PartidaHerbario partida) {
    final nivel = partida.nivel;
    final tema = Theme.of(context).textTheme;
    return MarcoJuego(
      claveDesplazamiento: ValueKey(identityHashCode(partida)),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('herbario-cambiar-nivel'),
          onCambiarNivel: _guardando
              ? null
              : () {
                  context.sonidoToque();
                  ocultarAcierto();
                  setState(() => _partida = null);
                },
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
      centro: (context, ancho, alto) => switch (partida.fase) {
        FaseMontar() => _montar(partida, ancho, alto),
        FaseComparar() => _comparar(partida, ancho),
        FaseRecoger(:final enunciado, :final plantas) => _recoger(
          partida,
          enunciado,
          plantas,
          ancho,
        ),
        FasePrensar(:final enunciado, :final pasosPrensa) => _prensar(
          partida,
          enunciado,
          pasosPrensa,
          ancho,
        ),
        FaseEtiquetar() => _etiquetar(partida, ancho),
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
                frase: partida.resultado?.frase ?? nivel.intro,
                gesto: partida.resultado?.gesto ?? 'hola',
                compacta: true,
              ),
            ),
            if (partida.fase == null) ...[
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

  Widget _instruccion(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Texto(
      texto,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w900),
    ),
  );

  // ── Fácil: montar ──────────────────────────────────────────────────────

  Widget _montar(PartidaHerbario partida, double ancho, double? alto) {
    final planta = partida.planta!;
    final colores = context.coloresNaturales;
    final oscuro = colores.oscuro;
    // El pliego deja sitio debajo para una fila de piezas.
    final pieza = _ladoPieza(ancho);
    final lado = math.min(
      ancho,
      alto == null ? 340.0 : (alto - pieza - 96).clamp(240.0, 340.0),
    );
    final huecos = huecosPliego(planta.id);
    final colocadas = {
      for (final pieza in planta.piezas)
        if (partida.colocadas.contains(pieza.id)) pieza.lugar,
    };
    final seleccionada = partida.seleccionada;
    final bandeja = [
      for (final pieza in partida.bandeja)
        if (!partida.colocadas.contains(pieza.id)) pieza,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(planta.nombre),
        Center(
          child: SizedBox(
            width: lado,
            height: lado,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: PintorPliego(
                        planta: planta.id,
                        colocadas: colocadas,
                        oscuro: oscuro,
                        resaltado: _sobreHueco,
                      ),
                    ),
                  ),
                ),
                for (final MapEntry(key: lugar, value: hueco) in huecos.entries)
                  if (!colocadas.contains(lugar))
                    for (var i = 0; i < hueco.toque.length; i++)
                      Positioned.fromRect(
                        rect: Rect.fromLTRB(
                          hueco.toque[i].left * lado,
                          hueco.toque[i].top * lado,
                          hueco.toque[i].right * lado,
                          hueco.toque[i].bottom * lado,
                        ),
                        child: _hueco(partida, lugar, primero: i == 0),
                      ),
                for (final lugar in colocadas)
                  _rotuloHueco(lugar, huecos[lugar]!.dibujo, lado),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Texto(
          seleccionada == null
              ? 'Elige una pieza y toca su hueco, o arrástrala.'
              : 'Ahora toca el hueco donde va.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in bandeja) _pieza(p, seleccionada == p.id, pieza),
          ],
        ),
      ],
    );
  }

  Widget _hueco(
    PartidaHerbario partida,
    String lugar, {
    required bool primero,
  }) {
    return Semantics(
      button: true,
      label: context
          .traducir('Hueco: {0}')
          .replaceFirst('{0}', context.traducir(_nombresLugar[lugar]!)),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) {
          if (_sobreHueco != lugar) setState(() => _sobreHueco = lugar);
          return true;
        },
        onLeave: (_) {
          if (_sobreHueco == lugar) setState(() => _sobreHueco = null);
        },
        onAcceptWithDetails: (d) => _evaluar((p) => p.colocar(d.data, lugar)),
        builder: (context, _, _) => GestureDetector(
          key: primero ? Key('hueco-$lugar') : null,
          behavior: HitTestBehavior.opaque,
          onTap: () {
            final pieza = partida.seleccionada;
            if (pieza == null) {
              context.sonidoToque();
              return;
            }
            _evaluar((p) => p.colocar(pieza, lugar));
          },
        ),
      ),
    );
  }

  Widget _rotuloHueco(String lugar, Rect dibujo, double lado) {
    final colores = context.coloresNaturales;
    final x = (dibujo.right * lado + 4).clamp(0.0, lado - 70);
    final y = (dibujo.center.dy * lado - 12).clamp(0.0, lado - 24);
    return Positioned(
      left: x,
      top: y,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: colores.superficie(Colors.white).withValues(alpha: .92),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colores.borde(EstilosJuego.acierto)),
          ),
          child: Texto(
            _nombresLugar[lugar]!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: colores.contenido(const Color(0xFF166534)),
            ),
          ),
        ),
      ),
    );
  }

  /// Las cinco piezas caben en una fila.
  double _ladoPieza(double ancho) => ((ancho - 4 * 8) / 5).clamp(56.0, 92.0);

  Widget _pieza(PiezaHerbario pieza, bool seleccionada, double lado) {
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: lado,
      height: lado,
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        destacada: seleccionada,
        borde: seleccionada
            ? Theme.of(context).colorScheme.primary
            : EstilosJuego.borde,
        fondo: seleccionada
            ? Theme.of(context).colorScheme.primaryContainer
            : const Color(0xFFFFFDF6),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: CustomPaint(painter: PintorPieza(pieza.id)),
        ),
      ),
    );
    return Draggable<String>(
      data: pieza.id,
      onDragStarted: () {
        context.sonidoSeleccion();
        if (!pasoBloqueado) setState(() => _partida?.seleccionar(pieza.id));
      },
      onDragEnd: (_) {
        if (_sobreHueco != null) setState(() => _sobreHueco = null);
      },
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: .92,
          child: SizedBox(
            width: lado * 1.3,
            height: lado * 1.3,
            child: CustomPaint(painter: PintorPieza(pieza.id)),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        selected: seleccionada,
        label: context
            .traducir('Pieza: {0}')
            .replaceFirst('{0}', context.traducir(pieza.nombre)),
        child: Tooltip(
          message: context.traducir(pieza.nombre),
          child: tarjeta(
            clave: Key('pieza-${pieza.id}'),
            onTap: () {
              context.sonidoSeleccion();
              if (!pasoBloqueado) {
                setState(() => _partida?.seleccionar(pieza.id));
              }
            },
          ),
        ),
      ),
    );
  }

  // ── Medio: comparar ────────────────────────────────────────────────────

  Widget _comparar(PartidaHerbario partida, double ancho) {
    final ronda = partida.ronda!;
    final muestra = partida.muestra!;
    final colores = context.coloresNaturales;
    final colocada = partida.pendiente;
    final lado = math.min(ancho * .55, 190.0);
    final tarjetaMuestra = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: lado,
          height: lado,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colores.borde(const Color(0xFFD6CFC0)),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Semantics(
                      image: true,
                      label: context
                          .traducir('Muestra: {0}')
                          .replaceFirst(
                            '{0}',
                            context.traducir(muestra.nombre),
                          ),
                      child: CustomPaint(
                        key: Key('muestra-${ronda.id}-${muestra.id}'),
                        painter: PintorMuestra(
                          ronda: ronda.id,
                          planta: muestra.id,
                          oscuro: colores.oscuro,
                          lupa: _lupa,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 4,
                bottom: 4,
                child: IconButton.filledTonal(
                  key: const Key('lupa'),
                  tooltip: context.traducir(
                    _lupa ? 'Quitar la lupa' : 'Mirar con la lupa',
                  ),
                  onPressed: () {
                    context.sonidoToque();
                    setState(() => _lupa = !_lupa);
                  },
                  icon: Icon(
                    _lupa ? Icons.zoom_out_rounded : Icons.zoom_in_rounded,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          muestra.nombre,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(ronda.enunciado),
        Center(
          child: colocada
              ? Opacity(opacity: .5, child: tarjetaMuestra)
              : Draggable<String>(
                  data: muestra.id,
                  feedback: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: lado * .7,
                      height: lado * .7,
                      child: CustomPaint(
                        painter: PintorMuestra(
                          ronda: ronda.id,
                          planta: muestra.id,
                          oscuro: colores.oscuro,
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: .35,
                    child: tarjetaMuestra,
                  ),
                  child: tarjetaMuestra,
                ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < ronda.grupos.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: _grupo(partida, ronda.grupos[i])),
            ],
          ],
        ),
        const SizedBox(height: 4),
        _tabla(partida),
      ],
    );
  }

  Widget _grupo(PartidaHerbario partida, Opcion grupo) {
    final colores = context.coloresNaturales;
    final elegido = partida.ultimoGrupo == grupo.id;
    final bien = elegido && partida.resultado?.acierto == true;
    final mal = elegido && partida.resultado?.acierto == false;
    final colorBorde = bien
        ? EstilosJuego.acierto
        : mal
        ? const Color(0xFFF59E0B)
        : const Color(0xFF7DB86A);
    return DragTarget<String>(
      onAcceptWithDetails: (_) => _evaluar((p) => p.clasificar(grupo.id)),
      builder: (context, candidatos, _) => TarjetaJuego(
        claveAccion: Key('grupo-${grupo.id}'),
        borde: candidatos.isNotEmpty ? EstilosJuego.acierto : colorBorde,
        destacada: candidatos.isNotEmpty || bien,
        fondo: bien ? const Color(0xFFEFFAF1) : Colors.white,
        onTap: () => _evaluar((p) => p.clasificar(grupo.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: PintorEmblema(
                        grupo.id,
                        color: colores.contenido(const Color(0xFF3F6B2E)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Texto(
                  grupo.nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// La tabla del cuaderno: lo que se ha clasificado de cada planta. Al
  /// completarla se ve qué rasgos van juntos.
  Widget _tabla(PartidaHerbario partida) {
    final fase = partida.nivel.fases.whereType<FaseComparar>().first;
    final colores = context.coloresNaturales;
    final tabla = partida.tabla;
    final estilo = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 12,
      color: colores.contenido(const Color(0xFF334155)),
    );
    return Container(
      key: const Key('herbario-tabla'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFDF6)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFE2D6BC))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto('Cuaderno de campo', style: estilo.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {0: FlexColumnWidth(1.3)},
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final r in fase.rondas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Texto(
                        r.nombre,
                        textAlign: TextAlign.center,
                        style: estilo.copyWith(fontSize: 11),
                      ),
                    ),
                ],
              ),
              for (final planta in fase.plantas)
                TableRow(
                  children: [
                    Texto(planta.nombre, style: estilo),
                    for (final r in fase.rondas)
                      _celda(tabla[r.id]?[planta.id], r),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _celda(String? grupo, RondaComparar ronda) {
    final colores = context.coloresNaturales;
    if (grupo == null) {
      return SizedBox(
        height: 30,
        child: Center(
          child: Text(
            '·',
            style: TextStyle(color: colores.contenido(const Color(0xFF94A3B8))),
          ),
        ),
      );
    }
    final nombre = ronda.grupos.firstWhere((g) => g.id == grupo).nombre;
    return Tooltip(
      message: context.traducir(nombre),
      child: Semantics(
        label: context.traducir(nombre),
        child: SizedBox(
          height: 30,
          child: CustomPaint(
            painter: PintorEmblema(
              grupo,
              color: colores.contenido(
                grupo == ronda.grupos.first.id
                    ? const Color(0xFF7C2D12)
                    : const Color(0xFF1D4ED8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Difícil: recoger, prensar y etiquetar ───────────────────────────────

  Widget _recoger(
    PartidaHerbario partida,
    String enunciado,
    List<PlantaCampo> plantas,
    double ancho,
  ) {
    final columnas = ancho >= 560 ? 4 : 2;
    final hueco = 10.0;
    final anchoTarjeta = (ancho - hueco * (columnas - 1)) / columnas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(enunciado),
        Wrap(
          spacing: hueco,
          runSpacing: 0,
          children: [
            for (final planta in plantas)
              SizedBox(
                width: anchoTarjeta,
                child: _plantaCampo(partida, planta),
              ),
          ],
        ),
      ],
    );
  }

  Widget _plantaCampo(PartidaHerbario partida, PlantaCampo planta) {
    final colores = context.coloresNaturales;
    final recogida = partida.recogidas.contains(planta.id);
    final descartada = partida.descartadas.contains(planta.id);
    return TarjetaJuego(
      claveAccion: Key('planta-${planta.id}'),
      borde: recogida
          ? EstilosJuego.acierto
          : descartada
          ? const Color(0xFFF59E0B)
          : EstilosJuego.borde,
      destacada: recogida,
      onTap: recogida ? null : () => _evaluar((p) => p.recoger(planta.id)),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.25,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: PintorCampo(
                      planta: planta.id,
                      oscuro: colores.oscuro,
                      cortada: recogida,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Texto(
                    planta.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (recogida)
                  Icon(
                    Icons.shopping_basket_rounded,
                    size: 20,
                    color: colores.contenido(EstilosJuego.acierto),
                  )
                else if (descartada)
                  Icon(
                    Icons.do_not_touch_rounded,
                    size: 20,
                    color: colores.contenido(const Color(0xFFB45309)),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Texto(
              planta.cartel,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colores.contenido(const Color(0xFF475569)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _prensar(
    PartidaHerbario partida,
    String enunciado,
    List<PasoPrensa> pasos,
    double ancho,
  ) {
    final colores = context.coloresNaturales;
    final ordenados = BarajadorOpciones.ordenRespuestas<PasoPrensa>(
      opciones: pasos,
      idDe: (p) => p.id,
    );
    final dibujo = math.min(ancho, 340.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _instruccion(enunciado),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: dibujo,
              height: dibujo * .62,
              child: Semantics(
                image: true,
                label: context
                    .traducir('Pasos hechos: {0} de {1}')
                    .replaceFirst('{0}', '${partida.prensados}')
                    .replaceFirst('{1}', '${pasos.length}'),
                child: CustomPaint(
                  painter: PintorPrensa(
                    etapa: partida.prensados,
                    oscuro: colores.oscuro,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final paso in ordenados)
          Builder(
            builder: (context) {
              final orden = pasos.indexOf(paso);
              final hecho = orden < partida.prensados;
              return TarjetaJuego(
                claveAccion: Key('paso-${paso.id}'),
                borde: hecho ? EstilosJuego.acierto : EstilosJuego.borde,
                fondo: hecho ? const Color(0xFFEFFAF1) : Colors.white,
                onTap: hecho ? null : () => _evaluar((p) => p.prensar(paso.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colores.superficie(
                            hecho
                                ? EstilosJuego.acierto
                                : const Color(0xFFF1F5F9),
                          ),
                        ),
                        child: hecho
                            ? Text(
                                '${orden + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              )
                            : Icon(
                                Icons.touch_app_rounded,
                                size: 17,
                                color: colores.contenido(
                                  const Color(0xFF64748B),
                                ),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Texto(
                          paso.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _etiquetar(
    PartidaHerbario partida,
    double ancho, {
    FaseEtiquetar? terminada,
  }) {
    final fase = terminada ?? partida.fase! as FaseEtiquetar;
    final colores = context.coloresNaturales;
    final usados = partida.etiqueta.values.toSet();
    final ancha = ancho >= 520;
    final pliego = SizedBox(
      width: ancha ? 170 : math.min(ancho * .5, 150),
      height: ancha ? 210 : math.min(ancho * .5, 150) * 1.24,
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: PintorPliegoTerminado(oscuro: colores.oscuro),
        ),
      ),
    );
    final etiqueta = _etiqueta(partida, fase);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (terminada == null) _instruccion(fase.enunciado),
        if (ancha)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              pliego,
              const SizedBox(width: 12),
              Expanded(child: etiqueta),
            ],
          )
        else ...[
          Center(child: pliego),
          const SizedBox(height: 10),
          etiqueta,
        ],
        if (terminada == null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final dato in fase.datos)
                _dato(dato, usado: usados.contains(dato.id)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _etiqueta(PartidaHerbario partida, FaseEtiquetar fase) {
    final colores = context.coloresNaturales;
    final activo = partida.campo?.id;
    return Container(
      key: const Key('herbario-etiqueta'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF8F3E3)),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colores.borde(const Color(0xFFB8A98A)),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            'Herbario escolar · Pliego 1',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: .4,
              color: colores.contenido(const Color(0xFF78350F)),
            ),
          ),
          const Divider(height: 12),
          for (final campo in fase.campos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 104,
                    child: Texto(
                      campo.nombre,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: colores.contenido(const Color(0xFF57534E)),
                      ),
                    ),
                  ),
                  Expanded(child: _valorCampo(partida, fase, campo, activo)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _valorCampo(
    PartidaHerbario partida,
    FaseEtiquetar fase,
    CampoEtiqueta campo,
    String? activo,
  ) {
    final colores = context.coloresNaturales;
    final id = partida.etiqueta[campo.id];
    if (id != null) {
      final dato = fase.datos.firstWhere((d) => d.id == id);
      return Texto(
        dato.texto,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          color: colores.contenido(const Color(0xFF1E3A8A)),
        ),
      );
    }
    final esActivo = campo.id == activo;
    return Container(
      height: 24,
      decoration: BoxDecoration(
        color: esActivo
            ? colores.superficie(const Color(0xFFFEF3C7))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          bottom: BorderSide(
            color: colores.borde(
              esActivo ? const Color(0xFFF59E0B) : const Color(0xFFD6CBB0),
            ),
            width: esActivo ? 2.5 : 1.2,
          ),
        ),
      ),
      child: esActivo
          ? Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.edit_rounded,
                  size: 15,
                  color: colores.contenido(const Color(0xFFB45309)),
                ),
              ),
            )
          : null,
    );
  }

  Widget _dato(DatoEtiqueta dato, {required bool usado}) {
    final colores = context.coloresNaturales;
    return Opacity(
      opacity: usado ? .45 : 1,
      child: TarjetaJuego(
        claveAccion: Key('dato-${dato.id}'),
        radio: 999,
        borde: usado ? EstilosJuego.acierto : EstilosJuego.borde,
        onTap: usado ? null : () => _evaluar((p) => p.etiquetar(dato.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (usado) ...[
                Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: colores.contenido(EstilosJuego.acierto),
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Texto(
                  dato.texto,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Repaso antes de la pregunta final ──────────────────────────────────

  Widget _repaso(PartidaHerbario partida, double ancho) {
    final colores = context.coloresNaturales;
    final ultima = partida.nivel.fases.last;
    return switch (ultima) {
      FaseMontar(:final plantas) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final planta in plantas)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: math.min(120, (ancho - 16) / 3),
                  height: math.min(120, (ancho - 16) / 3),
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: PintorPliego(
                        planta: planta.id,
                        colocadas: Herbario.lugares.toSet(),
                        oscuro: colores.oscuro,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Texto(
                  planta.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
        ],
      ),
      FaseComparar() => _tabla(partida),
      final FaseEtiquetar fase => _etiquetar(partida, ancho, terminada: fase),
      _ => const SizedBox.shrink(),
    };
  }
}
