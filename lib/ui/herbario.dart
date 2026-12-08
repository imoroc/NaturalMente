import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/herbario.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
import 'package:naturalmente/ui/planta.dart';
import 'package:naturalmente/ui/texto.dart';

class HerbarioPage extends StatefulWidget {
  const HerbarioPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<HerbarioPage> createState() => _HerbarioPageState();
}

class _HerbarioPageState extends State<HerbarioPage>
    with FeedbackAcierto<HerbarioPage> {
  PartidaHerbario? _partida;
  final _pregunta = GlobalKey();
  String? _preguntaPresentada;
  bool _guardando = false;
  bool _guardado = false;
  List<String> _partesBandeja = const [];
  final Map<String, List<Opcion>> _opcionesFuncion = {};
  final Map<String, String> _elegidas = {};
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Herbario get _herbario => widget.actividad.herbario!;

  void _empezar(NivelHerbario nivel) {
    ocultarAcierto();
    final opcionesPorParte = <String, List<Opcion>>{};
    for (final id in nivel.partes) {
      final pregunta = _herbario.parte(id).pregunta;
      opcionesPorParte[id] = BarajadorOpciones.ordenRespuestas<Opcion>(
        opciones: pregunta.opciones,
        idDe: (o) => o.id,
      );
    }
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _preguntaPresentada = null;
      _partida = PartidaHerbario(herbario: _herbario, nivel: nivel);
      _partesBandeja = BarajadorOpciones.barajarIds(
        clave: 'herbario-bandeja-${nivel.id}',
        ids: nivel.partes,
      );
      _opcionesFuncion
        ..clear()
        ..addAll(opcionesPorParte);
      _elegidas.clear();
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

  void _colocar(String pieza, String destino) {
    final partida = _partida!;
    if (partida.colocadas.contains(pieza) || !iniciarPasoEvaluado()) return;
    setState(() => partida.colocar(pieza, destino));
    final acierto = partida.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto) {
      if (partida.completa) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          alContinuar: () {
            _preguntaPresentada = partida.preguntaActual;
            _mostrarPregunta();
          },
          conservarTablero: true,
        );
      }
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
    if (partida.puedeConsultar(destino)) {
      final progreso = Alcance.of(context).progreso;
      registrarGuardadoIntermedio('ficha/$destino', () async {
        await progreso.desbloquearFicha(destino);
        return true;
      });
    }
    _guardarSiCompleta();
  }

  void _responder(String parte, String opcion) {
    final partida = _partida!;
    if (partida.preguntaActual != parte || !iniciarPasoEvaluado()) return;
    setState(() {
      _elegidas[parte] = opcion;
      partida.responder(opcion);
    });
    final acierto = partida.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto) {
      if (partida.completa) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          alContinuar: () {
            _preguntaPresentada = partida.preguntaActual;
            _mostrarPregunta();
          },
          conservarTablero: true,
        );
      }
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
    if (partida.puedeConsultar(parte)) {
      final progreso = Alcance.of(context).progreso;
      registrarGuardadoIntermedio('ficha/$parte', () async {
        await progreso.desbloquearFicha(parte);
        return true;
      });
    }
    _guardarSiCompleta();
  }

  void _mostrarPregunta() {
    if (_preguntaPresentada != null) mostrarDestinoPaso(_pregunta);
  }

  Future<void> _guardarSiCompleta() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = widget.actividad;
    final nivelGuardado = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelHerbario(actividadGuardada, nivelGuardado);
        if (mounted && identical(partida, _partida)) setState(() => _guardado = true);
        return true;
      } catch (_) {
        return false;
      } finally {
        if (mounted && identical(partida, _partida)) setState(() => _guardando = false);
      }
    });
    if (mounted && identical(partida, _partida)) setState(() => _guardando = false);
  }

  void _consultar(String id) {
    final partida = _partida!;
    if (!partida.puedeConsultar(id)) {
      context.sonidoPista();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Texto('Primero descubre para qué sirve esta parte.'),
        ),
      );
      return;
    }
    context.sonidoDescubrimiento();
    final parte = _herbario.parte(id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Texto(
                parte.nombre,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Texto(parte.funcion),
              const SizedBox(height: 12),
              Texto(parte.curiosidad),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('cerrar-ficha'),
                onPressed: () {
                  context.sonidoToque();
                  Navigator.of(context).pop();
                },

                child: const Texto('Seguir jugando'),
              ),
            ],
          ),
        ),
      ),
    );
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

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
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
            frase: 'Elige un nivel. Cada dificultad desbloquea nuevos cromos de las partes de la planta.',
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < niveles.length; i++) ...[
            TarjetaJuego(
              claveAccion: Key('nivel-${niveles[i].id}'),
              borde: context.coloresNaturales.borde(
                progreso.nivelHerbarioHecho(widget.actividad, niveles[i].id)
                    ? EstilosJuego.acierto
                    : const Color(0xFF38BDF8),
              ),
              sombra: context.coloresNaturales.sombra(
                progreso.nivelHerbarioHecho(widget.actividad, niveles[i].id)
                    ? const Color(0xFF239E56)
                    : const Color(0xFF0284C7),
              ),
              radio: 20,
              onTap: () => _empezar(niveles[i]),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Texto(
                            niveles[i].nombre,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var s = 0; s <= i; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: context.coloresNaturales.contenido(
                                  progreso.nivelHerbarioHecho(
                                        widget.actividad,
                                        niveles[i].id,
                                      )
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    Texto(
                      'Pensado para ${niveles[i].curso}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    EtiquetaRecomendado(nivelId: niveles[i].id),
                    const SizedBox(height: 8),
                    MuestrasYResumen(
                      muestras: [
                        MuestraNivelLugar(
                          id: switch (niveles[i].id) {
                            'medio' => 'cromos/flor',
                            'dificil' => 'cromos/hoja',
                            _ => 'cromos/raiz',
                          },
                        ),
                      ],
                      resumen: Texto(
                        niveles[i].preguntaFunciones
                            ? 'Cinco rótulos y sus funciones'
                            : '${niveles[i].partes.length == 3 ? 'Tres' : 'Cinco'} partes con dibujo',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final fichaId in Progreso.fichasDeNivel(
                          widget.actividad.id,
                          niveles[i].id,
                        ))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                progreso.fichaDesbloqueada(fichaId)
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFF1F5F9),
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: context.coloresNaturales.borde(
                                  progreso.fichaDesbloqueada(fichaId)
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  progreso.fichaDesbloqueada(fichaId)
                                      ? Icons.auto_stories_rounded
                                      : Icons.lock_outline_rounded,
                                  size: 13,
                                  color: context.coloresNaturales.contenido(
                                    progreso.fichaDesbloqueada(fichaId)
                                        ? const Color(0xFFB45309)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Texto(
                                    'Cromo: ${fichasCatalogo[fichaId] ?? fichaId}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: context.coloresNaturales.contenido(
                                        progreso.fichaDesbloqueada(fichaId)
                                            ? const Color(0xFF92400E)
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (progreso.nivelHerbarioHecho(
                      widget.actividad,
                      niveles[i].id,
                    )) ...[
                      const SizedBox(height: 6),
                      Texto(
                        '✓ Nivel superado',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: EstilosJuego.separacion + 4),
          ],
        ],
      ),
    );
  }

  Widget _juego(PartidaHerbario partida) {
    final nivel = partida.nivel;
    final idPregunta = _preguntaPresentada;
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
        const SizedBox(height: 8),
        Texto(
          (partida.colocacionTerminada &&
                  (_preguntaPresentada != null || partida.completa))
              ? (partida.completa
                    ? '¡Todas las partes descubiertas!'
                    : 'Ahora descubre para qué sirve cada parte.')
              : 'Construye la planta, pieza a pieza.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        // La barra y los contadores en una fila, para dejar sitio a la planta.
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ProgresoPaso(
                child: LinearProgressIndicator(
                  key: const Key('herbario-progreso'),
                  value: partida.progreso,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  semanticsLabel: context.traducir('Progreso del herbario'),
                  semanticsValue: '${(partida.progreso * 100).round()} %',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AnuncioPaso(
                    child: Texto(
                      'Partes colocadas: ${partida.colocadas.length} de ${nivel.partes.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  if (nivel.preguntaFunciones)
                    Texto(
                      'Funciones descubiertas: ${partida.funcionesAcertadas} de ${nivel.partes.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
],
centro: (context, ancho, alto) => Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
        Center(
          child: SizedBox(
            // Se ajusta al hueco, pero sin bajar de 290: por debajo, los
            // huecos de la planta serían menores que un dedo (48 px).
            width: alto == null
                ? math.min(440, ancho)
                : math.min(ancho, math.max(290, math.min(440, alto * .6))),
            child: PlantaHerbario(
              nombres: {
                for (final id in nivel.partes) id: _herbario.parte(id).nombre,
              },
              colocadas: partida.colocadas,
              seleccionada: partida.seleccionada,
              ultimoDestino: partida.ultimoDestino,
              falloColocacion: partida.falloColocacion,
              consultables: {
                for (final id in nivel.partes)
                  if (partida.puedeConsultar(id)) id,
              },
              onColocar: _colocar,
              onConsultar: _consultar,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!partida.colocacionTerminada) ...[
          Texto(
            partida.seleccionada == null
                ? 'Elige una pieza y toca su sitio, o arrástrala.'
                : 'Seleccionada: ${_herbario.parte(partida.seleccionada!).nombre}. Toca su sitio.',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id
                  in _partesBandeja.isNotEmpty ? _partesBandeja : nivel.partes)
                if (!partida.colocadas.contains(id))
                  _pieza(_herbario.parte(id), partida, ancho),
            ],
          ),
        ] else if (!partida.completa)
          const Texto(
            'Las piezas están colocadas. Ahora descubre sus funciones.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        if (partida.colocadas.any(partida.puedeConsultar)) ...[
          const SizedBox(height: 12),
          const Texto('Consulta las partes que has descubierto:'),
          Wrap(
            spacing: 8,
            children: [
              for (final id in nivel.partes)
                if (partida.puedeConsultar(id))
                  TextButton.icon(
                    key: Key('ficha-$id'),
                    onPressed: () => _consultar(id),
                    icon: const Icon(Icons.info_outline),
                    label: Texto(_herbario.parte(id).nombre),
                  ),
            ],
          ),
        ],
        if (partida.completa) ...[
          const SizedBox(height: 16),
          AnuncioPaso(
            child: Texto(
              '¡Has completado el herbario!',
              key: const Key('herbario-completo'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('herbario-otra-vez'),
            style: EstilosJuego.accion,
            onPressed: _guardando
                ? null
                : () {
                    context.sonidoToque();
                    _empezar(nivel);
                  },
            child: const Texto('Otra vez'),
          ),
        ],
],
),
abajo: [
        Column(
          key: _pregunta,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnuncioPaso(
              anunciar: true,
              child: Burbuja(
                quien: widget.actividad.quien,
                frase: partida.resultado?.frase ?? widget.actividad.intro,
                gesto: partida.resultado?.gesto ?? 'hola',
 compacta: true,
              ),
            ),
            if (idPregunta != null) ...[
              const SizedBox(height: 16),
              PreguntaTest(
                key: ValueKey(
                  'pregunta-test-$idPregunta-${identityHashCode(partida)}',
                ),
                etiqueta: 'Pregunta de la pieza',
                enunciado: _herbario.parte(idPregunta).pregunta.enunciado,
                claveEnunciado: Key('pregunta-$idPregunta'),
                opciones: [
                  for (final opcion
                      in _opcionesFuncion[idPregunta] ??
                          _herbario.parte(idPregunta).pregunta.opciones)
                    OpcionTest(id: opcion.id, texto: opcion.nombre),
                ],
                respuesta: _herbario.parte(idPregunta).pregunta.respuesta,
                elegida: _elegidas[idPregunta],
                claveOpcion: (id) => Key('funcion-$idPregunta-$id'),
                onResponder: (opcion) => _responder(idPregunta, opcion),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _pieza(PartePlanta parte, PartidaHerbario partida, double disponible) {
    final seleccionada = partida.seleccionada == parte.id;
    final rotulo = partida.nivel.preguntaFunciones;
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    final ancho = textoGrande
        ? math.min(340.0, disponible)
        : math.min(240.0, (disponible - 8) / 2);
    // En el móvil, piezas más bajas para que quepan bajo la planta.
    final compacta = disponible < 560;
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: ancho,
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        borde: context.coloresNaturales.borde(
          seleccionada
              ? Theme.of(context).colorScheme.primary
              : EstilosJuego.borde,
        ),
        fondo: context.coloresNaturales.superficie(
          seleccionada
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.white,
        ),
        destacada: seleccionada,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: compacta ? 44 : 56),
          child: Padding(
            padding: EdgeInsets.all(compacta ? 7 : 12),
            child: Row(
              children: [
                if (!rotulo) ...[
                  IconoParte(id: parte.id, size: compacta ? 34 : 48),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Texto(
                        parte.nombre,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (seleccionada)
                        Texto(
                          'Seleccionada',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  seleccionada ? Icons.check_circle : Icons.touch_app_outlined,
                  color: context.coloresNaturales.contenido(
                    Theme.of(context).colorScheme.primary,
                  ),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Draggable<String>(
      data: parte.id,
      dragAnchorStrategy: rotulo
          ? childDragAnchorStrategy
          : pointerDragAnchorStrategy,
      onDragStarted: () {
        context.sonidoSeleccion();
        if (!pasoBloqueado) setState(() => partida.seleccionar(parte.id));
      },
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: rotulo
            ? tarjeta()
            : Transform.translate(
                offset: const Offset(-64, -64),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      Colors.white.withValues(alpha: .94),
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: context.coloresNaturales.sombra(
                          Color(0x25344E41),
                        ),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: IconoParte(id: parte.id, size: 104),
                ),
              ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        selected: seleccionada,
        label: context.traducir('Pieza ${parte.nombre}'),
        child: tarjeta(
          clave: Key('pieza-${parte.id}'),
          onTap: () {
            context.sonidoSeleccion();
            if (!pasoBloqueado) setState(() => partida.seleccionar(parte.id));
          },
        ),
      ),
    );
  }
}
