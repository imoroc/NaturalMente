import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/reglas/linterna.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_brazo.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Explora el cuerpo»: un dibujo a oscuras que se explora moviendo la
/// luz. Arriba está la lista de lo que hay que encontrar, siempre en el mismo
/// orden; se toca el dibujo donde está lo que se busca.
class LinternaPage extends StatefulWidget {
  const LinternaPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<LinternaPage> createState() => _LinternaPageState();
}

class _LinternaPageState extends State<LinternaPage>
    with FeedbackAcierto<LinternaPage>, TickerProviderStateMixin {
  PartidaLinterna? _partida;

  /// Mueve el brazo al pulsar «Doblar» o «Estirar».
  late final AnimationController _brazo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..addListener(_alMoverBrazo);
  double _codoDesde = 0;
  double _codoHasta = 0;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;

  /// Dónde está la luz, de 0 a 1.

  /// Lo que dice Natu al tocar donde no hay nada o algo ya encontrado.
  String? _aviso;

  /// Dónde está el visor (lupa, rayos X o microscopio), de 0 a 1. Moverlo
  /// no se evalúa: sirve para mirar de cerca.
  Offset _visor = const Offset(.5, .5);

  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Linterna get _linterna => widget.actividad.linterna!;

  void _empezar(NivelLinterna nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta += 1;
      _partida = PartidaLinterna(nivel: nivel);
      _brazo.stop();
      _aviso = null;
      _visor = const Offset(.5, .5);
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

  bool get _quieta {
    final partida = _partida;
    return partida == null ||
        partida.completa ||
        partida.iluminada ||
        pasoBloqueado;
  }

  @override
  void dispose() {
    _brazo.dispose();
    super.dispose();
  }

  /// Mover el visor no se evalúa. En el brazo, arrastrar lo dobla o lo
  /// estira, y tampoco se evalúa.
  void _moverVisor(Offset local, Size size) {
    if (_quieta) return;
    final partida = _partida!;
    if (partida.escenaActual?.brazo ?? false) {
      _brazo.stop();
      final punto = Offset(
        local.dx / size.width * 300,
        local.dy / size.height * 400,
      );
      _ponerCodo(partida, codoHacia(punto));
      return;
    }
    setState(() => _visor = _normalizar(local, size));
  }

  void _ponerCodo(PartidaLinterna partida, double codo) {
    final postura = partida.postura;
    setState(() {
      partida.moverCodo(codo);
      _aviso = null;
    });
    // Al llegar a la postura, un sonido suave: no es un acierto.
    if (partida.postura != postura && partida.postura.isNotEmpty) {
      context.sonidoSeleccion();
    }
  }

  void _alMoverBrazo() {
    final partida = _partida;
    if (partida == null) return;
    final t = Curves.easeInOut.transform(_brazo.value);
    _ponerCodo(partida, _codoDesde + (_codoHasta - _codoDesde) * t);
  }

  /// Dobla (1) o estira (0) el brazo con un botón.
  void _moverBrazo(double hasta) {
    final partida = _partida;
    if (partida == null || _quieta) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ponerCodo(partida, hasta);
      return;
    }
    _codoDesde = partida.codo;
    _codoHasta = hasta;
    _brazo.forward(from: 0);
  }

  void _responder(String opcionId) {
    final partida = _partida;
    if (partida == null || !partida.enPregunta || _quieta) return;
    if (!iniciarPasoEvaluado()) return;
    final estabaCompleta = partida.completa;
    late ToqueLinterna toque;
    setState(() {
      _aviso = null;
      toque = partida.responder(opcionId);
    });
    switch (toque) {
      case ToqueLinterna.acierto:
        _registrarPasoPrecision(true);
        if (partida.completa && !estabaCompleta) {
          mostrarAcierto(finalDeNivel: true);
          _guardarSiCompleta();
        } else {
          confirmarPaso(alContinuar: _pasarEscena);
        }
      case ToqueLinterna.otro:
        _registrarPasoPrecision(false);
        terminarIntentoConPista();
        context.sonidoPista();
      default:
        terminarIntentoConPista();
    }
  }

  void _pasarEscena() {
    _partida?.siguiente();
    _brazo.stop();
    _aviso = null;
    _visor = const Offset(.5, .5);
  }

  /// La parte del dibujo que hay debajo del punto, por su forma real. Las
  /// partes pequeñas que están encima de otras se miran primero.
  ObjetivoLinterna? _queHay(EscenaLinterna escena, Offset local, Size size) {
    final punto = Offset(
      local.dx / size.width * 300,
      local.dy / size.height * 400,
    );
    int prioridad(ObjetivoLinterna o) {
      final i = prioridadObjetivosLinterna.indexOf(o.id);
      return i < 0 ? prioridadObjetivosLinterna.length : i;
    }

    final ordenados = [...escena.objetivos]
      ..sort((a, b) => prioridad(a).compareTo(prioridad(b)));
    final relativo = _normalizar(local, size);
    final codo = _partida?.codo ?? 0;
    for (final objetivo in ordenados) {
      final forma = formaObjetivoLinterna(
        escena.dibujo,
        objetivo.id,
        codo: codo,
      );
      final dentro = forma != null
          ? forma.contains(punto)
          : objetivo.zonas.any(
              (z) => z.distancia(relativo.dx, relativo.dy) <= 1,
            );
      if (dentro) return objetivo;
    }
    return null;
  }

  Offset _normalizar(Offset local, Size size) => Offset(
    (local.dx / size.width).clamp(0.0, 1.0),
    (local.dy / size.height).clamp(0.0, 1.0),
  );

  void _tocar(Offset local, Size size) {
    final partida = _partida;
    if (partida == null || _quieta) return;
    final escena = partida.escenaActual;
    if (escena == null || partida.enPregunta) return;
    if (!escena.brazo) setState(() => _visor = _normalizar(local, size));
    final debajo = _queHay(escena, local, size);
    if (debajo != null &&
        !partida.encontrado(debajo.id) &&
        !partida.posturaLista) {
      // Aún no se ha movido el brazo: se dice qué hacer, sin evaluar.
      context.sonidoToque();
      setState(() {
        partida.tocado = null;
        _aviso = _instruccionPostura(partida.buscado!.postura);
      });
      return;
    }
    if (debajo == null || partida.encontrado(debajo.id)) {
      context.sonidoToque();
      setState(() {
        partida.tocado = null;
        _aviso = debajo == null
            ? 'Ahí no hay nada de la lista. Prueba en otra parte del dibujo.'
            : 'Eso ya lo has encontrado. Busca lo siguiente de la lista.';
      });
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    final estabaCompleta = partida.completa;
    late ToqueLinterna toque;
    setState(() {
      _aviso = null;
      toque = partida.tocarObjetivo(debajo);
    });
    if (toque == ToqueLinterna.acierto) {
      _registrarPasoPrecision(true);
      if (partida.completa && !estabaCompleta) {
        mostrarAcierto(finalDeNivel: true);
        _guardarSiCompleta();
      } else if (partida.iluminada) {
        // Escena terminada: se pasa sola a la siguiente.
        confirmarPaso(alContinuar: _pasarEscena);
      } else {
        confirmarPaso(alContinuar: () {}, conservarTablero: true);
      }
    } else if (toque == ToqueLinterna.otro) {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    } else {
      terminarIntentoConPista();
    }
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
        await progreso.marcarNivelJuego(actividadGuardada, nivelGuardado);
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

  void _mostrarCuriosidad(NivelLinterna nivel) {
    context.sonidoDescubrimiento();
    final fichas = Progreso.fichasDeNivel(widget.actividad.id, nivel.id);
    final fichaId = fichas.isEmpty ? 'partes-del-cuerpo' : fichas.first;
    final titulo =
        Alcance.of(context).catalogo.fichas
            .where((f) => f.id == fichaId)
            .firstOrNull
            ?.titulo ??
        widget.actividad.titulo;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.coloresNaturales.superficie(
        const Color(0xFFFDFBF7),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IlustracionFicha(id: fichaId, alto: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          'CUADERNO DE NATU',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                            color: context.coloresNaturales.contenido(
                              const Color(0xFF15803D),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Texto(
                          titulo,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Burbuja(
                quien: 'Dato curioso de Natu',
                frase: nivel.curiosidad,
                gesto: 'feliz',
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('cerrar-curiosidad'),
                onPressed: () {
                  context.sonidoToque();
                  Navigator.of(context).pop();
                },
                child: const Texto('¡Qué interesante!'),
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
        _linterna.niveles,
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
          child: partida == null
              ? SingleChildScrollView(
                  key: ValueKey('selector-$_vuelta'),
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: _selector(),
                    ),
                  ),
                )
              : _juego(partida),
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
    final niveles = _linterna.niveles;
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
            _tarjetaNivel(
              niveles[i],
              estrellas: i + 1,
              hecho: progreso.nivelJuegoHecho(widget.actividad, niveles[i].id),
              progreso: progreso,
              fichasCatalogo: fichasCatalogo,
            ),
            const SizedBox(height: EstilosJuego.separacion + 4),
          ],
        ],
      ),
    );
  }

  Widget _tarjetaNivel(
    NivelLinterna nivel, {
    required int estrellas,
    required bool hecho,
    required Progreso progreso,
    required Map<String, String> fichasCatalogo,
  }) {
    final colores = context.coloresNaturales;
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
                for (var s = 0; s < estrellas; s++)
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: colores.contenido(
                      hecho ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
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
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colores.superficie(const Color(0xFF1E293B)),
                  ),
                  child: Icon(
                    iconoHerramienta(nivel.herramienta),
                    color: const Color(0xFFFDE68A),
                  ),
                ),
                const SizedBox(width: 6),
                MiniaturaLinterna(dibujo: nivel.escenas.first.dibujo),
                const SizedBox(width: 10),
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
                  _chipCromo(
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
  }

  Widget _chipCromo(String titulo, bool desbloqueado) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          desbloqueado ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.coloresNaturales.borde(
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
            color: context.coloresNaturales.contenido(
              desbloqueado ? const Color(0xFFB45309) : const Color(0xFF64748B),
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
                color: context.coloresNaturales.contenido(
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

  // --- La búsqueda ---

  Widget _juego(PartidaLinterna partida) {
    final nivel = partida.nivel;
    final escena = partida.escenaActual;
    final buscado = partida.buscado;
    return MarcoJuego(
      // La escena ya llena el hueco y la lista de lo que queda va debajo.
      ajustarCentro: false,
      anchoMaximo: 640,
      claveDesplazamiento: ValueKey('${nivel.id}-$_vuelta'),
      // Arriba, lo que hay que buscar; abajo, Natu. Siempre a la vista.
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('linterna-cambiar-nivel'),
          onCambiarNivel: _guardando
              ? null
              : () {
                  ocultarAcierto();
                  setState(() => _partida = null);
                },
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: ProgresoPaso(
                child: LinearProgressIndicator(
                  key: const Key('linterna-progreso'),
                  value: partida.progreso,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  semanticsLabel: context.traducir('Progreso de la búsqueda'),
                  semanticsValue: '${(partida.progreso * 100).round()} %',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Texto(
                'Escenas: ${partida.escenasHechas} de ${nivel.escenas.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        // Lo que hay que buscar ahora, siempre a la vista: la explicación
        // de lo encontrado va en la burbuja de Natu y no lo tapa.
        if (escena != null && buscado != null) ...[
          const SizedBox(height: 8),
          _mision(partida, buscado),
        ],
      ],
      centro: (context, ancho, alto) {
        if (escena == null) {
          return partida.completa
              ? _botonCuriosidad(nivel)
              : const SizedBox.shrink();
        }
        final lado = _ladoEscena(ancho, alto);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // La escena y el botón primero; la lista de lo que queda, debajo
            // (lo que se busca ahora ya está arriba).
            Center(child: _escena(partida, escena, lado)),
            const SizedBox(height: 10),
            if (escena.brazo)
              _botonesBrazo(partida)
            else
              Center(
                child: FilledButton.icon(
                  key: const Key('linterna-senalar'),
                  style: EstilosJuego.accion,
                  onPressed: _quieta
                      ? null
                      : () {
                          final size = Size(lado, lado * aspectoEscenaLinterna);
                          _tocar(
                            Offset(
                              _visor.dx * size.width,
                              _visor.dy * size.height,
                            ),
                            size,
                          );
                        },
                  icon: const Icon(Icons.my_location_rounded),
                  label: const Texto('Señalar aquí'),
                ),
              ),
            const SizedBox(height: 10),
            _lista(partida, escena),
            if (partida.completa) ...[
              const SizedBox(height: 12),
              _botonCuriosidad(nivel),
            ],
          ],
        );
      },
      abajo: [
        if (escena != null && partida.enPregunta) ...[
          _preguntaEscena(partida, escena.pregunta!),
          const SizedBox(height: 4),
        ],
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: _aviso ?? partida.resultado?.frase ?? nivel.intro,
            gesto: _aviso != null
                ? 'pensando'
                : partida.resultado?.gesto ?? 'hola',
            compacta: true,
          ),
        ),
      ],
    );
  }

  /// Ancho de la escena: lo que quepa en el hueco, sin bajar de 240 para que
  /// se pueda señalar con precisión.
  double _ladoEscena(double ancho, double? alto) {
    final maximo = math.min(ancho, 400.0);
    if (alto == null) return maximo;
    // Debajo de la escena va el botón (unos 70 px).
    final porAlto = (alto - 70) / aspectoEscenaLinterna;
    return math.min(maximo, math.max(240.0, porAlto));
  }

  Widget _botonCuriosidad(NivelLinterna nivel) => OutlinedButton.icon(
    key: const Key('curiosidad-linterna'),
    style: EstilosJuego.accion,
    onPressed: () => _mostrarCuriosidad(nivel),
    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
    label: const Texto('Ver curiosidad'),
  );

  String _instruccionPostura(String postura) => postura == 'doblado'
      ? 'Primero dobla el brazo: arrastra la mano hacia el hombro.'
      : 'Primero estira el brazo: arrastra la mano hacia abajo.';

  /// Los botones para doblar y estirar el brazo sin arrastrar.
  Widget _botonesBrazo(PartidaLinterna partida) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          key: const Key('brazo-doblado'),
          style: EstilosJuego.accion,
          onPressed: _quieta || partida.postura == 'doblado'
              ? null
              : () => _moverBrazo(1),
          icon: const Icon(Icons.fitness_center_rounded),
          label: const Texto('Doblar el brazo'),
        ),
        FilledButton.icon(
          key: const Key('brazo-estirado'),
          style: EstilosJuego.accion,
          onPressed: _quieta || partida.postura == 'estirado'
              ? null
              : () => _moverBrazo(0),
          icon: const Icon(Icons.south_rounded),
          label: const Texto('Estirar el brazo'),
        ),
      ],
    );
  }

  /// La pregunta que cierra la escena del brazo.
  Widget _preguntaEscena(PartidaLinterna partida, PreguntaExtra pregunta) {
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          pregunta.enunciado,
          key: const Key('linterna-pregunta'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 10),
        for (final opcion in pregunta.opciones) ...[
          OutlinedButton(
            key: Key('opcion-${opcion.id}'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              side: BorderSide(
                color: colores.borde(
                  partida.tocado == opcion.id
                      ? EstilosJuego.fallo
                      : const Color(0xFFE2DEC9),
                ),
                width: partida.tocado == opcion.id ? 3 : 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EstilosJuego.radio),
              ),
            ),
            onPressed: () => _responder(opcion.id),
            child: Texto(
              opcion.nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  /// La tarjeta con lo que hay que señalar ahora. Si la parte tiene
  /// pregunta, se pregunta; y si pide mover el brazo, primero se dice cómo.
  Widget _mision(PartidaLinterna partida, ObjetivoLinterna buscado) {
    final colores = context.coloresNaturales;
    final mover = !partida.posturaLista;
    final texto = mover
        ? context.traducir(_instruccionPostura(buscado.postura))
        : buscado.pregunta.isNotEmpty
        ? context.traducir(buscado.pregunta)
        : context
              .traducir('Busca: {0}')
              .replaceFirst('{0}', context.traducir(buscado.nombre));
    return AnimatedSwitcher(
      duration: duracionSeleccionPaso(context),
      child: Container(
        key: ValueKey('mision-${buscado.id}-$mover'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colores.superficie(const Color(0xFFFEF9C3)),
          borderRadius: BorderRadius.circular(EstilosJuego.radio),
          border: Border.all(
            color: colores.borde(const Color(0xFFF59E0B)),
            width: 2.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              mover ? Icons.pan_tool_alt_rounded : Icons.my_location_rounded,
              color: colores.contenido(const Color(0xFFB45309)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Texto(
                texto,
                key: const Key('linterna-pregunta'),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// La lista de lo que hay que buscar. Su orden no cambia nunca.
  Widget _lista(PartidaLinterna partida, EscenaLinterna escena) {
    final colores = context.coloresNaturales;
    final buscado = partida.buscado;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF8F5EC)),
        borderRadius: BorderRadius.circular(EstilosJuego.radio),
        border: Border.all(
          color: colores.borde(const Color(0xFFE2DEC9)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                iconoHerramienta(partida.nivel.herramienta),
                size: 16,
                color: colores.contenido(const Color(0xFFB45309)),
              ),
              const SizedBox(width: 6),
              Texto(
                escena.objetivos.any((o) => o.pregunta.isNotEmpty)
                    ? 'Por descubrir'
                    : 'Busca',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .6,
                  color: colores.contenido(const Color(0xFFB45309)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < escena.objetivos.length; i++)
                _chipObjetivo(
                  partida,
                  escena.objetivos[i],
                  i + 1,
                  actual: buscado?.id == escena.objetivos[i].id,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chipObjetivo(
    PartidaLinterna partida,
    ObjetivoLinterna objetivo,
    int numero, {
    required bool actual,
  }) {
    final colores = context.coloresNaturales;
    final hecho = partida.encontrado(objetivo.id);
    final tocado = partida.tocado == objetivo.id;
    final nombre = context.traducir(objetivo.nombre);
    // Lo que se descubre con una pregunta no se nombra hasta encontrarlo:
    // la lista no puede dar la respuesta.
    final oculto = !hecho && objetivo.pregunta.isNotEmpty;
    return Semantics(
      label: hecho
          ? context.traducir('Encontrado: {0}').replaceFirst('{0}', nombre)
          : oculto
          ? context
                .traducir('Por descubrir: {0}')
                .replaceFirst('{0}', '$numero')
          : actual
          ? context.traducir('Busca: {0}').replaceFirst('{0}', nombre)
          : nombre,
      excludeSemantics: true,
      child: AnimatedContainer(
        key: Key('objetivo-${objetivo.id}'),
        duration: duracionSeleccionPaso(context),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: colores.superficie(
            hecho
                ? const Color(0xFFECFDF3)
                : actual
                ? const Color(0xFFFEF9C3)
                : Colors.white,
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: colores.borde(
              hecho
                  ? EstilosJuego.acierto
                  : tocado
                  ? EstilosJuego.fallo
                  : actual
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFFE2DEC9),
            ),
            width: actual || hecho ? 3 : 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            hecho
                ? Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: colores.contenido(EstilosJuego.acierto),
                  )
                : Texto(
                    '$numero',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: colores.contenido(const Color(0xFF92400E)),
                    ),
                  ),
            const SizedBox(width: 6),
            Flexible(
              child: Texto(
                oculto ? '?' : objetivo.nombre,
                style: TextStyle(
                  fontWeight: actual ? FontWeight.w900 : FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _escena(PartidaLinterna partida, EscenaLinterna escena, double ancho) {
    final alto = ancho * aspectoEscenaLinterna;
    final size = Size(ancho, alto);
    final buscado = partida.buscado;
    final zonas = [
      for (final objetivo in escena.objetivos)
        for (var i = 0; i < objetivo.zonas.length; i++)
          (objetivo, i, objetivo.zonas[i]),
    ]..sort((a, b) => (a.$3.y - b.$3.y).sign.toInt());
    return Semantics(
      container: true,
      label: partida.iluminada || buscado == null
          ? context.traducir('Dibujo terminado.')
          : buscado.pregunta.isNotEmpty
          ? context
                .traducir('Dibujo. Toca la respuesta a: {0}')
                .replaceFirst('{0}', context.traducir(buscado.pregunta))
          : context
                .traducir('Dibujo. Toca para buscar {0}.')
                .replaceFirst('{0}', context.traducir(buscado.nombre)),
      child: GestureDetector(
        key: const Key('linterna-escena'),
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _tocar(d.localPosition, size),
        onPanStart: (d) => _moverVisor(d.localPosition, size),
        onPanUpdate: (d) => _moverVisor(d.localPosition, size),
        child: Container(
          width: ancho,
          height: alto,
          // El borde se pinta encima: así el dibujo ocupa todo el recuadro y
          // el punto tocado coincide con el del dibujo.
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: context.coloresNaturales.borde(
                partida.iluminada
                    ? EstilosJuego.acierto
                    : const Color(0xFF334155),
              ),
              width: 3,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: escena.brazo
                      ? PintorBrazo(codo: partida.codo)
                      : EscenaLinternaPintor(
                          escena.dibujo,
                          encontrados: partida.encontrados,
                        ),
                ),
              ),
              if (!escena.brazo) _lupa(escena, size),
              // Lo encontrado se rotula: el dibujo se va convirtiendo en un
              // esquema. En la radiografía, además, se abre una ventana a los
              // huesos.
              for (final objetivo in escena.objetivos)
                if (partida.encontrado(objetivo.id))
                  _marca(escena, objetivo, size),
              // Zonas para quien usa un lector de pantalla. El toque llega
              // siempre al dibujo, que decide por la posición.
              for (var n = 0; n < zonas.length; n++)
                _zonaAccesible(partida, zonas[n], n + 1, size),
            ],
          ),
        ),
      ),
    );
  }

  /// El visor que se arrastra por el dibujo: una lupa en Fácil, el escáner
  /// de rayos X en Medio y el objetivo del microscopio en Difícil. Amplía lo
  /// que hay debajo (el escáner, los huesos que hay bajo la piel) y marca con
  /// una cruz el punto que se señala.
  Widget _lupa(EscenaLinterna escena, Size size) {
    final lado = (size.width * .32).clamp(84.0, 128.0);
    final centro = Offset(_visor.dx * size.width, _visor.dy * size.height);
    final color = switch (_partida?.nivel.herramienta) {
      'rayos' => const Color(0xFF22D3EE),
      'microscopio' => const Color(0xFF8B5CF6),
      _ => const Color(0xFFF59E0B),
    };
    return Positioned(
      key: const Key('linterna-visor'),
      left: centro.dx - lado / 2,
      top: centro.dy - lado / 2,
      width: lado,
      height: lado,
      child: IgnorePointer(
        child: ExcludeSemantics(
          // El aro se pinta delante para que no lo tape lo ampliado.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 5),
            ),
            child: ClipOval(
              child: CustomPaint(
                painter: _PintorLupa(
                  dibujo: escena.dibujo,
                  visor: _visor,
                  escena: size,
                  color: color,
                  encontrados: _partida?.encontrados ?? const {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// El rótulo de una parte encontrada, sobre el punto que la representa.
  Widget _marca(EscenaLinterna escena, ObjetivoLinterna objetivo, Size size) {
    final rotulo = escena.brazo
        ? rotuloParteBrazo(objetivo.id, _partida?.codo ?? 0)
        : null;
    final centro = rotulo != null
        ? Offset(rotulo.dx / 300 * size.width, rotulo.dy / 400 * size.height)
        : _centroZona(escena, objetivo, objetivo.zonas.first, size);
    return Positioned(
      left: centro.dx,
      top: centro.dy,
      child: FractionalTranslation(
        translation: const Offset(-.5, -.5),
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .94),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: EstilosJuego.acierto, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: EstilosJuego.acierto,
                  ),
                  const SizedBox(width: 3),
                  Texto(
                    objetivo.nombre,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF14532D),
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

  /// El centro de una zona. En el brazo, las partes se mueven con el codo.
  Offset _centroZona(
    EscenaLinterna escena,
    ObjetivoLinterna objetivo,
    ZonaLinterna zona,
    Size size,
  ) {
    final enBrazo = escena.brazo
        ? centroParteBrazo(objetivo.id, _partida?.codo ?? 0)
        : null;
    if (enBrazo != null) {
      return Offset(
        enBrazo.dx / 300 * size.width,
        enBrazo.dy / 400 * size.height,
      );
    }
    return Offset(zona.x * size.width, zona.y * size.height);
  }

  Widget _zonaAccesible(
    PartidaLinterna partida,
    (ObjetivoLinterna, int, ZonaLinterna) entrada,
    int numero,
    Size size,
  ) {
    final (objetivo, indice, zona) = entrada;
    final lado = zona.r * size.width * 2;
    final centro = _centroZona(partida.escenaActual!, objetivo, zona, size);
    final hecho = partida.encontrado(objetivo.id);
    return Positioned(
      left: centro.dx - lado / 2,
      top: centro.dy - lado / 2,
      width: lado,
      height: lado,
      child: Semantics(
        key: Key('zona-${objetivo.id}-$indice'),
        container: true,
        button: !hecho,
        label: hecho
            ? context
                  .traducir('Zona {0}: {1}')
                  .replaceFirst('{0}', '$numero')
                  .replaceFirst('{1}', context.traducir(objetivo.nombre))
            : context.traducir('Zona {0}').replaceFirst('{0}', '$numero'),
        onTap: _quieta ? null : () => _tocar(centro, size),
        // Se deja tocar para que las pruebas lleguen aquí, pero el toque lo
        // recoge el dibujo, que está debajo.
        child: const Listener(
          behavior: HitTestBehavior.opaque,
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Lo que se ve dentro del visor: la escena ampliada alrededor del punto,
/// con una cruz en el centro.
class _PintorLupa extends CustomPainter {
  const _PintorLupa({
    required this.dibujo,
    required this.visor,
    required this.escena,
    required this.color,
    required this.encontrados,
  });

  final String dibujo;
  final Offset visor;
  final Size escena;
  final Color color;
  final Set<String> encontrados;

  static const _aumento = 2.2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Lleva el punto señalado al centro del visor y amplía.
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(_aumento);
    canvas.translate(-visor.dx * escena.width, -visor.dy * escena.height);
    EscenaLinternaPintor(
      dibujo,
      encontrados: encontrados,
      dentro: escenasRayosLinterna.contains(dibujo),
    ).paint(canvas, escena);
    canvas.restore();
    final cruz = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero);
    canvas.drawLine(c - const Offset(10, 0), c - const Offset(3, 0), cruz);
    canvas.drawLine(c + const Offset(3, 0), c + const Offset(10, 0), cruz);
    canvas.drawLine(c - const Offset(0, 10), c - const Offset(0, 3), cruz);
    canvas.drawLine(c + const Offset(0, 3), c + const Offset(0, 10), cruz);
  }

  @override
  bool shouldRepaint(_PintorLupa old) =>
      old.visor != visor ||
      old.dibujo != dibujo ||
      old.escena != escena ||
      old.encontrados.length != encontrados.length;
}
