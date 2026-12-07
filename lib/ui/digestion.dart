import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/digestion.dart';
import 'package:naturalmente/reglas/digestion.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_digestion.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/pregunta_primero.dart';

class ViajePage extends StatefulWidget {
  const ViajePage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<ViajePage> createState() => _ViajePageState();
}

class _ViajePageState extends State<ViajePage> with FeedbackAcierto<ViajePage> {
  PartidaViaje? _partida;
  final _pregunta = GlobalKey();
  String? _preguntaPresentada;
  bool _finalPresentada = false;
  bool _guardando = false;
  bool _guardado = false;
  int _ronda = 0;
  List<String> _destinos = const [];
  final Map<String, List<Opcion>> _opciones = {};
  final Map<String, String> _elegidas = {};
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Viaje get _viaje => widget.actividad.viaje!;

  void _empezar(NivelViaje nivel) {
    ocultarAcierto();
    final opciones = <String, List<Opcion>>{};
    for (final parada in nivel.paradas) {
      final pregunta = parada.pregunta;
      if (pregunta == null) continue;
      opciones[parada.id] = BarajadorOpciones.ordenRespuestas<Opcion>(
        opciones: pregunta.opciones,
        idDe: (o) => o.id,
      );
    }
    final preguntaFinal = nivel.preguntaFinal;
    if (preguntaFinal != null) {
      opciones['final'] = BarajadorOpciones.ordenRespuestas<Opcion>(
        opciones: preguntaFinal.opciones,
        idDe: (o) => o.id,
      );
    }
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _ronda += 1;
      _elegidas.clear();
      _preguntaPresentada = null;
      _finalPresentada = false;
      _partida = PartidaViaje(viaje: _viaje, nivel: nivel);
      _destinos = BarajadorOpciones.barajarIds(
        clave: 'viaje-destinos-${nivel.id}',
        ids: [...nivel.ruta, ...nivel.despistes],
      );
      _opciones
        ..clear()
        ..addAll(opciones);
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

  void _cambiar(
    void Function(PartidaViaje partida) accion, {
    bool masticando = false,
  }) {
    final partida = _partida!;
    if (partida.completa || !iniciarPasoEvaluado()) return;
    final anterior = partida.resultado;
    setState(() => accion(partida));
    final resultado = partida.resultado;
    if (identical(anterior, resultado) || resultado == null) {
      terminarIntentoConPista();
      return;
    }
    if (masticando) {
      terminarIntentoConPista();
      context.sonidoPaso(partida.mordiscos);
      setState(_presentarPregunta);
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    if (partida.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardarSiCompleta();
    } else if (resultado.acierto) {
      confirmarPaso(alContinuar: _presentarPregunta, conservarTablero: true);
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  void _presentarPregunta() {
    _preguntaPresentada = _partida!.preguntaPendiente;
    _finalPresentada = _partida!.mostrarPreguntaFinal;
    if (_preguntaPresentada != null || _finalPresentada) {
      mostrarDestinoPaso(_pregunta);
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

  String _nombre(NivelViaje nivel, String id) => nivel.ruta.contains(id)
      ? nivel.parada(id).nombre
      : _viaje.despiste(id).nombre;

  void _mostrarCuriosidad(NivelViaje nivel) {
    context.sonidoDescubrimiento();
    final fichas = Progreso.fichasDeNivel(widget.actividad.id, nivel.id);
    final fichaId = fichas.isEmpty ? 'aparato-digestivo' : fichas.first;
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
                              Color(0xFF15803D),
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
        _viaje.niveles,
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
                  key: const ValueKey('selector'),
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
    final niveles = _viaje.niveles;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase: 'Elige un nivel. Cada dificultad desbloquea un cromo sobre cómo aprovecha el cuerpo la comida.',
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
    NivelViaje nivel, {
    required int estrellas,
    required bool hecho,
    required Progreso progreso,
    required Map<String, String> fichasCatalogo,
  }) {
    final (etiqueta, muestras) = switch (nivel.id) {
      'facil' => ('Boca y barriga, masticando', const ['boca', 'barriga']),
      'medio' => (
        'Cuatro paradas y una pregunta',
        const ['esofago', 'estomago'],
      ),
      _ => (
        'Cinco partes y qué pasa en cada una',
        const ['intestino-delgado', 'intestino-grueso'],
      ),
    };
    return TarjetaJuego(
      claveAccion: Key('nivel-${nivel.id}'),
      borde: context.coloresNaturales.borde(
        hecho ? EstilosJuego.acierto : const Color(0xFF38BDF8),
      ),
      sombra: context.coloresNaturales.sombra(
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
                for (var s = 0; s < estrellas; s++)
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: context.coloresNaturales.contenido(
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
                for (final id in muestras) ...[
                  IconoParada(id: id, tamano: 34),
                  const SizedBox(width: 6),
                ],
                const SizedBox(width: 2),
                Expanded(
                  child: Texto(
                    etiqueta,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (nivel.resumen.isNotEmpty) ...[
              const SizedBox(height: 6),
              Texto(nivel.resumen),
            ],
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
                  color: context.coloresNaturales.contenido(Color(0xFF15803D)),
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

  Widget _juego(PartidaViaje partida) {
    final nivel = partida.nivel;
    final pendiente = _preguntaPresentada;
    // Al terminar el nivel, la pregunta deja sitio al final del viaje.
    final hayPregunta =
        (pendiente != null || _finalPresentada) && !partida.completa;
    final activas = [...nivel.ruta, ...nivel.despistes];
    final libre = !partida.recorridoTerminado;
    return MarcoJuego(
      // Al cambiar de nivel o de ronda la pantalla vuelve arriba.
      claveDesplazamiento: ValueKey('${nivel.id}-$_ronda'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('viaje-cambiar-nivel'),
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
          hayPregunta
              ? 'Piensa y responde'
              : partida.recorridoTerminado
              ? '¡La manzana ha terminado su viaje!'
              : '¿Adónde va ahora la manzana?',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ProgresoPaso(
                child: LinearProgressIndicator(
                  key: const Key('viaje-progreso'),
                  value: partida.progreso,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  semanticsLabel: context.traducir(
                    'Progreso del viaje de la comida',
                  ),
                  semanticsValue: '${(partida.progreso * 100).round()} %',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              flex: 3,
              child: AnuncioPaso(
                child: Texto(
                  'Paradas recorridas: ${partida.paradasAlcanzadas} de ${nivel.ruta.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
      centro: (context, ancho, alto) {
        // Con una pregunta abierta, la pregunta y sus respuestas van primero
        // y enteras; debajo, el cuerpo con la manzana donde está, para mirarlo
        // mientras se piensa (sin paradas que tocar).
        if (hayPregunta) {
          return PreguntaPrimero(
            altoDisponible: alto,
            altoMinimo: 170,
            pregunta: KeyedSubtree(
              key: _pregunta,
              child: pendiente != null
                  ? _bloquePregunta(
                      etiqueta: 'Pregunta de la parada',
                      pregunta: nivel.parada(pendiente).pregunta!,
                      clave: pendiente,
                      opciones: _opciones[pendiente],
                      onResponder: (o) => _cambiar((p) {
                        _elegidas[pendiente] = o;
                        p.responder(o);
                      }),
                    )
                  : _bloquePregunta(
                      etiqueta: 'Pregunta final',
                      pregunta: nivel.preguntaFinal!,
                      clave: 'final',
                      opciones: _opciones['final'],
                      onResponder: (o) => _cambiar((p) {
                        _elegidas['final'] = o;
                        p.responderFinal(o);
                      }),
                    ),
            ),
            dibujo: (context, altoDibujo) {
              // El cuerpo llena el alto que sobra, sin pasarse del ancho.
              final anchoCuerpo = math.min(
                math.min(ancho * .62, 360.0),
                (altoDibujo - 21) * .75 + 21,
              );
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: anchoCuerpo,
                    child: _tarjetaDiagrama(partida, const []),
                  ),
                  // Con poco alto, solo el cuerpo: la manzana ya se ve en él.
                  if (altoDibujo >= 280 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 20) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: _tarjetaTransformacionBocado(
                          partida,
                          vertical: true,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        }
        // En el móvil la manzana se arrastra desde su tarjeta, junto al
        // cuerpo, y las paradas son píldoras bajas para que quepan debajo.
        final movil = alto != null && ancho < 560;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (movil)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: _anchoDiagrama(ancho, alto),
                    child: _tarjetaDiagrama(
                      partida,
                      libre ? activas : const [],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tarjetaTransformacionBocado(
                          partida,
                          arrastrable: libre,
                          vertical: true,
                        ),
                        // Junto a la manzana, para no empujar las paradas.
                        if (libre && partida.faltaMasticar) ...[
                          const SizedBox(height: 8),
                          _botonMasticar(partida),
                        ],
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              Center(
                child: SizedBox(
                  width: _anchoDiagrama(ancho, alto),
                  child: _tarjetaDiagrama(partida, libre ? activas : const []),
                ),
              ),
              const SizedBox(height: 10),
              _tarjetaTransformacionBocado(partida),
            ],
            if (libre) ...[
              if (!movil) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    _bocadoQueSeArrastra(partida),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Texto(
                        'Toca la siguiente parada en el cuerpo o en los botones, o arrastra la manzana.',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
              if (partida.faltaMasticar && !movil) ...[
                const SizedBox(height: 10),
                _botonMasticar(partida),
              ],
              SizedBox(height: movil ? 8 : 10),
              Wrap(
                spacing: movil ? 6 : 8,
                runSpacing: movil ? 6 : 8,
                children: [
                  for (final id in _destinos.isNotEmpty ? _destinos : activas)
                    _botonDestino(
                      id,
                      partida,
                      ancho,
                      compacto: movil,
                      // Con siete paradas, tres por fila para que quepan.
                      columnas: movil && activas.length > 6 ? 3 : 2,
                    ),
                ],
              ),
            ],
            if (partida.completa) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('curiosidad-viaje'),
                style: EstilosJuego.accion,
                onPressed: () => _mostrarCuriosidad(nivel),
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Texto('Ver curiosidad'),
              ),
              const SizedBox(height: 16),
              AnuncioPaso(
                child: Texto(
                  '¡Has completado el viaje de la comida!',
                  key: const Key('viaje-completo'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('viaje-otra-vez'),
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
        );
      },
      abajo: [
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            // Mientras hay una pregunta, Natu no pide la siguiente parada;
            // si la respuesta falla, sí se ve su explicación.
            frase: hayPregunta && (partida.resultado?.acierto ?? true)
                ? 'Fíjate en el dibujo para ver dónde estoy y elige la respuesta.'
                : partida.resultado?.frase ?? nivel.intro,
            gesto: partida.resultado?.gesto ?? 'hola',
            compacta: true,
          ),
        ),
      ],
    );
  }

  Widget _botonMasticar(PartidaViaje partida) {
    return FilledButton.icon(
      key: const Key('masticar'),
      style: EstilosJuego.accion,
      onPressed: () => _cambiar((p) => p.masticar(), masticando: true),
      icon: const Icon(Icons.restaurant_rounded),
      label: Texto('Masticar (${partida.mordiscos}/$mordiscosNecesarios)'),
    );
  }

  /// El cuerpo en su marco. Sin [activas] no se puede tocar ninguna parada.
  Widget _tarjetaDiagrama(PartidaViaje partida, List<String> activas) {
    final nivel = partida.nivel;
    final posicion = partida.posicion;
    return Container(
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFDFBF6)),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
          width: 2.5,
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: DiagramaDigestivo(
        key: const Key('diagrama-digestivo'),
        activas: activas,
        alcanzadas: partida.alcanzadas,
        posicion: posicion,
        estadoBocado: partida.estadoBocado,
        resaltado: partida.ultimoDestino,
        fallo: partida.falloDestino,
        etiqueta: context.traducir(
          'Cuerpo con el aparato digestivo. La manzana está en: ${posicion == null ? 'el plato' : _nombre(nivel, posicion)}',
        ),
        onElegir: (id) => _cambiar((p) => p.mover(id)),
      ),
    );
  }

  /// El cuerpo se encoge en el móvil para que quepan los botones debajo.
  double _anchoDiagrama(double ancho, double? alto) {
    final base = math.min(ancho, 270.0);
    if (alto == null) return base;
    // En el móvil comparte la fila con la tarjeta de la manzana.
    if (ancho < 560) return math.max(160.0, math.min(ancho * .6, alto * .5));
    // En tablet crece con el hueco que queda.
    return math.max(170.0, math.min(math.min(ancho * .55, 420.0), alto * .46));
  }

  Widget _tarjetaTransformacionBocado(
    PartidaViaje partida, {
    bool arrastrable = false,
    bool vertical = false,
  }) {
    final textos = [
      Texto(
        partida.nombreFaseBocado,
        textAlign: vertical ? TextAlign.center : null,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 13.5,
          color: context.coloresNaturales.contenido(Color(0xFF92400E)),
        ),
      ),
      const SizedBox(height: 2),
      Texto(
        partida.detalleFaseBocado,
        textAlign: vertical ? TextAlign.center : null,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.coloresNaturales.contenido(Color(0xFF78350F)),
        ),
      ),
    ];
    if (vertical) {
      // En el móvil, al lado del cuerpo: la manzana arriba y su estado debajo.
      return Container(
        key: const Key('estado-bocado'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFFDE68A)),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (arrastrable)
              _bocadoQueSeArrastra(partida)
            else
              DibujoBocado(estado: partida.estadoBocado, tamano: 52),
            const SizedBox(height: 6),
            ...textos,
          ],
        ),
      );
    }
    return Container(
      key: const Key('estado-bocado'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFFDE68A)),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          if (arrastrable)
            _bocadoQueSeArrastra(partida)
          else
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              shape: BoxShape.circle,
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFF59E0B)),
                width: 1.8,
              ),
            ),
            child: DibujoBocado(estado: partida.estadoBocado, tamano: 40),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  partida.nombreFaseBocado,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF92400E),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  partida.detalleFaseBocado,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF78350F),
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

  Widget _bocadoQueSeArrastra(PartidaViaje partida) {
    return Draggable<String>(
                data: 'bocado',
                dragAnchorStrategy: pointerDragAnchorStrategy,
                onDragStarted: () => context.sonidoSeleccion(),
                feedback: Material(
                  color: context.coloresNaturales.superficie(
                    Colors.transparent,
                  ),
                  child: Transform.translate(
                    offset: const Offset(-28, -28),
                    child: DibujoBocado(
                      estado: partida.estadoBocado,
                      tamano: 56,
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: .35,
                  child: _bocadoArrastrable(partida),
                ),
                child: Semantics(
                  label: context.traducir('Arrastra la manzana'),
                  child: _bocadoArrastrable(partida),
                ),
              );
  }

  Widget _bocadoArrastrable(PartidaViaje partida) {
    return Container(
      key: const Key('bocado'),
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        shape: BoxShape.circle,
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFF59E0B)),
          width: 2.5,
        ),
      ),
      child: DibujoBocado(estado: partida.estadoBocado, tamano: 44),
    );
  }

  Widget _botonDestino(
    String id,
    PartidaViaje partida,
    double disponible, {
    bool compacto = false,
    int columnas = 2,
  }) {
    final nivel = partida.nivel;
    final alcanzada = partida.alcanzadas.contains(id);
    final aqui = partida.posicion == id;
    final fallo = partida.falloDestino && partida.ultimoDestino == id;
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    final ancho = textoGrande
        ? math.min(340.0, disponible)
        : math.min(240.0, (disponible - 6 * (columnas - 1)) / columnas);
    final estrecho = columnas > 2 && !textoGrande;
    final nombre = _nombre(nivel, id);
    return SizedBox(
      width: ancho,
      child: DragTarget<String>(
        onWillAcceptWithDetails: (details) => details.data == 'bocado',
        onAcceptWithDetails: (_) => _cambiar((p) => p.mover(id)),
        builder: (context, candidatos, _) {
          final arrastrandoEncima = candidatos.isNotEmpty;
          return Semantics(
            button: true,
            label: context.traducir('Parada: $nombre'),
            child: TarjetaJuego(
              claveAccion: Key('destino-$id'),
              onTap: () => _cambiar((p) => p.mover(id)),
              borde: context.coloresNaturales.borde(
                arrastrandoEncima
                    ? const Color(0xFF0EA5E9)
                    : fallo
                    ? EstilosJuego.fallo
                    : alcanzada
                    ? EstilosJuego.acierto
                    : EstilosJuego.borde,
              ),
              fondo: context.coloresNaturales.superficie(
                arrastrandoEncima
                    ? const Color(0xFFE0F2FE)
                    : aqui
                    ? const Color(0xFFECFDF5)
                    : Colors.white,
              ),
              destacada: arrastrandoEncima || fallo || aqui,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: compacto ? 40 : 60),
                child: Padding(
                  padding: EdgeInsets.all(compacto ? 4 : 8),
                  child: Row(
                    children: [
                      IconoParada(
                        id: id,
                        tamano: estrecho ? 26 : (compacto ? 30 : 44),
                      ),
                      SizedBox(width: estrecho ? 4 : (compacto ? 6 : 8)),
                      Expanded(
                        child: Texto(
                          nombre,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: estrecho ? 12 : (compacto ? 13 : 14),
                            height: estrecho ? 1.1 : null,
                            color: context.coloresNaturales.contenido(
                              Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ),
                      // En tres columnas no cabe: lo marca el borde verde.
                      if (estrecho)
                        const SizedBox.shrink()
                      else if (alcanzada)
                        Icon(
                          Icons.check_circle_rounded,
                          color: context.coloresNaturales.contenido(
                            EstilosJuego.acierto,
                          ),
                          size: estrecho ? 16 : 20,
                        )
                      else if (fallo)
                        Icon(
                          Icons.replay_rounded,
                          color: context.coloresNaturales.contenido(
                            EstilosJuego.fallo,
                          ),
                          size: estrecho ? 16 : 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _bloquePregunta({
    required String etiqueta,
    required PreguntaExtra pregunta,
    required String clave,
    required List<Opcion>? opciones,
    required ValueChanged<String> onResponder,
  }) {
    return PreguntaTest(
        key: ValueKey('pregunta-test-$clave-$_ronda'),
        etiqueta: etiqueta,
        enunciado: pregunta.enunciado,
        claveEnunciado: Key('pregunta-$clave'),
        opciones: [
          for (final opcion in opciones ?? pregunta.opciones)
            OpcionTest(id: opcion.id, texto: opcion.nombre),
        ],
        respuesta: pregunta.respuesta,
        elegida: _elegidas[clave],
        claveOpcion: (id) => Key('respuesta-$clave-$id'),
        onResponder: onResponder,
      );
  }
}
