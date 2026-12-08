import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/reglas/cuidados.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_defensas.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Las defensas del cuerpo»: buscar microbios, lavarse, curar una herida
/// por dentro y frenar un contagio en clase.
class CuidadosPage extends StatefulWidget {
  const CuidadosPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<CuidadosPage> createState() => _CuidadosPageState();
}

class _CuidadosPageState extends State<CuidadosPage>
    with FeedbackAcierto<CuidadosPage>, SingleTickerProviderStateMixin {
  PartidaDefensas? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;
  String? _aviso;

  /// Dónde está la lupa, de 0 a 1 dentro de la escena.
  Offset _lupa = const Offset(.5, .5);

  /// Lo que se está animando: `escena`, `contagio` o `cazar:<id>`.
  String? _animando;
  late final AnimationController _animacion = AnimationController(vsync: this)
    ..addListener(() => setState(() {}));

  /// Lo que se ha arrastrado al frotar desde el último frote.
  double _arrastre = 0;

  CuidadosCuerpo get _cuidados => widget.actividad.cuidados!;

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  void _empezar(NivelCuidados nivel) {
    ocultarAcierto();
    _animacion.stop();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaDefensas(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
      _aviso = null;
      _animando = null;
      _lupa = const Offset(.5, .5);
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

  /// Anima algo y, al acabar, sigue. Con el movimiento reducido, sigue ya.
  void _animar(String que, Duration duracion, VoidCallback alTerminar) {
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _animando = null);
      _animacion.value = 1;
      alTerminar();
      return;
    }
    final partida = _partida;
    setState(() => _animando = que);
    _animacion
      ..duration = duracion
      ..forward(from: 0).then((_) {
        if (!mounted || !identical(partida, _partida)) return;
        setState(() => _animando = null);
        alTerminar();
      });
  }

  /// Muestra el resultado de un paso evaluado.
  void _responder(PartidaDefensas p, Resultado? r) {
    if (r == null) {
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
    if (p.retoHecho) {
      confirmarPaso(
        alContinuar: () {
          p.siguiente();
          _aviso = null;
          _lupa = const Offset(.5, .5);
        },
      );
    } else {
      confirmarPaso(alContinuar: () {}, conservarTablero: true);
    }
  }

  void _tocar(String id) {
    final p = _partida!;
    if (p.retoHecho || _animando != null || !iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() {
      _aviso = null;
      r = p.tocar(id);
    });
    if (p.reto.tipo == 'cazar' && r?.acierto == true) {
      _animar('cazar:$id', const Duration(milliseconds: 550), () {
        _responder(p, r);
      });
      return;
    }
    _responder(p, r);
  }

  void _elegirHerramienta(String id) {
    final p = _partida!;
    if (p.retoHecho || pasoBloqueado) return;
    context.sonidoSeleccion();
    setState(() {
      _aviso = null;
      p.elegirHerramienta(id);
    });
  }

  void _frotar() {
    final p = _partida!;
    if (p.retoHecho || pasoBloqueado) return;
    if (p.herramienta == null) {
      context.sonidoToque();
      setState(() => _aviso = 'Primero toca con qué te lavas.');
      return;
    }
    if (!p.frotarEvalua) {
      context.sonidoToque();
      setState(() {
        _aviso = null;
        p.frotar();
      });
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() {
      _aviso = null;
      r = p.frotar();
    });
    _responder(p, r);
  }

  void _elegir(String id) {
    final p = _partida!;
    if (p.retoHecho || _animando != null || !iniciarPasoEvaluado()) return;
    final reto = p.reto;
    setState(() {
      _aviso = null;
      p.resultado = null;
      p.elegida = id;
    });
    if (reto.tipo == 'predecir') {
      setState(p.simular);
      _animar('contagio', const Duration(milliseconds: 2800), () {
        final r = p.elegir(id);
        setState(() {});
        _responder(p, r);
      });
      return;
    }
    if (reto.escena != null) {
      _animar('escena', const Duration(milliseconds: 700), () {
        final r = p.elegir(id);
        setState(() {});
        _responder(p, r);
      });
      return;
    }
    Resultado? r;
    setState(() => r = p.elegir(id));
    _responder(p, r);
  }

  void _paso(String id) {
    final p = _partida!;
    if (p.retoHecho || p.fase != 'pasos' || !iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() {
      _aviso = null;
      r = p.paso(id);
    });
    _responder(p, r);
  }

  /// Marcar una cifra o borrar no se evalúa.
  void _marcar(String? cifra) {
    final p = _partida!;
    if (p.retoHecho || p.fase != 'telefono' || pasoBloqueado) return;
    context.sonidoToque();
    setState(() {
      _aviso = null;
      cifra == null ? p.borrar() : p.marcar(cifra);
    });
  }

  void _llamar() {
    final p = _partida!;
    if (p.retoHecho || p.fase != 'telefono' || pasoBloqueado) return;
    if (p.marcado.isEmpty) {
      context.sonidoToque();
      setState(() => _aviso = 'Primero marca el número en el teclado.');
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() {
      _aviso = null;
      r = p.llamar();
    });
    _responder(p, r);
  }

  void _alternarMedida(String id) {
    final p = _partida!;
    if (p.retoHecho || pasoBloqueado || _animando != null) return;
    final lleno =
        !p.medidasElegidas.contains(id) &&
        p.medidasElegidas.length >= p.reto.maxMedidas;
    setState(() {
      p.alternarMedida(id);
      _aviso = lleno ? 'Ya tienes 3. Quita una para elegir otra.' : null;
    });
    context.sonidoSeleccion();
  }

  void _alternarVacuna(int mesa) {
    final p = _partida!;
    if (p.retoHecho || pasoBloqueado || _animando != null) return;
    if (mesa == p.nivel.clase!.cero) {
      context.sonidoToque();
      setState(
        () =>
            _aviso = 'Por esa mesa llega el virus: ya es tarde para vacunarla.',
      );
      return;
    }
    final lleno =
        !p.vacunados.contains(mesa) && p.vacunados.length >= p.reto.vacunas;
    setState(() {
      p.alternarVacuna(mesa);
      _aviso = lleno
          ? 'No quedan vacunas. Quita una para ponerla en otra mesa.'
          : null;
    });
    context.sonidoSeleccion();
  }

  void _pasarDias() {
    final p = _partida!;
    if (p.retoHecho || _animando != null) return;
    if (p.reto.tipo == 'medidas' && p.medidasElegidas.isEmpty) {
      context.sonidoToque();
      setState(() => _aviso = 'Elige antes alguna medida.');
      return;
    }
    if (p.reto.tipo == 'vacunas' && p.vacunados.isEmpty) {
      context.sonidoToque();
      setState(() => _aviso = 'Toca antes las mesas que vacunas.');
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    setState(() {
      _aviso = null;
      p.resultado = null;
      p.simular();
    });
    _animar('contagio', const Duration(milliseconds: 2800), () {
      final r = p.evaluarContagio();
      setState(() {});
      _responder(p, r);
    });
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
    _animacion.stop();
    setState(() {
      _partida = null;
      _animando = null;
    });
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
        _cuidados.niveles,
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
          for (var i = 0; i < _cuidados.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _cuidados.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF84CC16),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF4D7C0F),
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
                            _iconoNivel(nivel.id),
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

  Widget _iconoNivel(String nivelId) => switch (nivelId) {
    'facil' => const DibujoObjetoDefensa(id: 'manos', tamano: 48),
    'medio' => const DibujoCelulaDefensa(tipo: 'blanco', tamano: 48),
    _ => const DibujoAlumno(estado: 'vacunado', tamano: 48),
  };

  // --- Partida ---

  Widget _juego(PartidaDefensas p, double ancho) {
    final nivel = p.nivel;
    final reto = p.reto;
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('cuidados-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('cuidados-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Retos superados'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: _aviso ?? p.resultado?.frase ?? reto.intro,
            gesto: p.resultado?.gesto ?? 'pensando',
            compacta: true,
          ),
        ),
      ],
      centro: (context, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        const SizedBox(height: 8),
        Texto(
          'Reto ${p.indice + 1} de ${p.total}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        KeyedSubtree(
          key: ValueKey('reto-${reto.id}'),
          child: switch (reto.tipo) {
            'buscar' => _buscar(p, math.min(ancho, 520)),
            'lavar' => _lavar(p, math.min(ancho, 420)),
            'taponar' => _taponar(p, math.min(ancho, 460)),
            'cazar' => _cazar(p, math.min(ancho, 520)),
            'elegir' || 'predecir' => _pregunta(p, ancho),
            'emergencia' => _emergencia(p, math.min(ancho, 520)),
            _ => _contagio(p, ancho),
          },
        ),
        ],
      ),
      abajo: const [],
    );
  }

  // Buscar con la lupa.

  Widget _buscar(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final alto = ancho * .72;
    final lado = math.min(ancho * .2, 92.0);
    final radioLupa = lado * .8;
    final colores = context.coloresNaturales;
    Offset centro(ObjetoDefensa o) => Offset(o.x * ancho, o.y * alto);
    final lupa = Offset(_lupa.dx * ancho, _lupa.dy * alto);
    final conMicrobios = reto.objetos.where((o) => o.correcto).toList();
    return Column(
      children: [
        Center(
          child: GestureDetector(
            onPanUpdate: (d) => setState(
              () => _lupa = Offset(
                (d.localPosition.dx / ancho).clamp(0, 1),
                (d.localPosition.dy / alto).clamp(0, 1),
              ),
            ),
            child: SizedBox(
              width: ancho,
              height: alto,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colores.borde(const Color(0xFFFED7AA)),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: CustomPaint(painter: PintorFondoRecreo()),
                      ),
                    ),
                  ),
                  for (final o in reto.objetos)
                    Positioned(
                      left: centro(o).dx - lado / 2,
                      top: centro(o).dy - lado / 2,
                      width: lado,
                      child: Semantics(
                        button: true,
                        label: context.traducir(o.nombre),
                        child: GestureDetector(
                          key: Key('objeto-${o.id}'),
                          onTap: () => _tocar(o.id),
                          child: Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: p.encontrados.contains(o.id)
                                        ? EstilosJuego.acierto
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: DibujoObjetoDefensa(
                                  id: o.id,
                                  tamano: lado * .8,
                                ),
                              ),
                              Texto(
                                o.nombre,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Los microbios: se ven en los ya encontrados y bajo la lupa.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _PintorMicrobiosEscena(
                          centros: [
                            for (final o in conMicrobios)
                              centro(o) - Offset(0, lado * .1),
                          ],
                          visibles: [
                            for (final o in conMicrobios)
                              p.encontrados.contains(o.id),
                          ],
                          radio: lado * .45,
                          lupa: lupa,
                          radioLupa: radioLupa,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: lupa.dx - radioLupa,
                    top: lupa.dy - radioLupa,
                    child: IgnorePointer(child: _Lupa(radio: radioLupa)),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Texto(
          'Arrastra el dedo por la escena para mover la lupa.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // Lavarse las manos.

  Widget _lavar(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final alto = ancho * .8;
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final o in reto.opciones)
              ChoiceChip(
                key: Key('herramienta-${o.id}'),
                label: Texto(o.nombre),
                avatar: Icon(
                  o.quita >= 1 ? Icons.soap_rounded : Icons.water_drop_rounded,
                  size: 18,
                ),
                selected: p.herramienta == o.id,
                onSelected: (_) => _elegirHerramienta(o.id),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          label: context.traducir('Manos para frotar'),
          child: GestureDetector(
            onPanUpdate: (d) {
              _arrastre += d.delta.distance;
              if (_arrastre > 90) {
                _arrastre = 0;
                _frotar();
              }
            },
            child: SizedBox(
              width: ancho,
              height: alto,
              // Cada frote mueve las manos, el agua y la espuma un momento.
              child: TweenAnimationBuilder<double>(
                key: ValueKey('frote-${p.frotes}-${p.herramienta}'),
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 700),
                builder: (context, fase, _) => CustomPaint(
                  painter: PintorLavado(
                    microbios: p.microbios,
                    herramienta: p.herramienta,
                    frotes: p.frotes,
                    fase: fase,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                value: p.frotes / reto.frotes,
                strokeWidth: 6,
                color: EstilosJuego.acierto,
                backgroundColor: const Color(0xFFE2E8F0),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              key: const Key('frotar'),
              onPressed: _frotar,
              icon: const Icon(Icons.back_hand_rounded),
              label: const Texto('Frotar'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Texto(
          'Frota con el dedo sobre las manos o pulsa «Frotar».',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // Cerrar la herida.

  Widget _taponar(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final alto = ancho * .6;
    final lado = math.min(ancho * .2, 76.0);
    return Column(
      children: [
        DragTarget<String>(
          onAcceptWithDetails: (d) => _tocar(d.data),
          builder: (context, candidatos, _) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: candidatos.isNotEmpty
                    ? EstilosJuego.acierto
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: ancho,
                height: alto,
                // La última plaqueta baja hasta su sitio.
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('plaqueta-${p.colocadas}'),
                  tween: Tween(begin: p.colocadas == 0 ? 1 : 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  builder: (context, llegada, _) => CustomPaint(
                    painter: PintorCorte(
                      colocadas: p.colocadas,
                      huecos: reto.huecos,
                      llegada: llegada,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final o in reto.objetos)
              Draggable<String>(
                data: o.id,
                maxSimultaneousDrags: p.retoHecho ? 0 : 1,
                onDragStarted: context.sonidoSeleccion,
                feedback: DibujoCelulaDefensa(
                  tipo: tipoCelula(o.id),
                  tamano: lado,
                ),
                childWhenDragging: Opacity(opacity: .4, child: _pieza(o, lado)),
                child: Semantics(
                  button: true,
                  label: context.traducir(o.nombre),
                  child: GestureDetector(
                    key: Key('pieza-${o.id}'),
                    onTap: () => _tocar(o.id),
                    child: _pieza(o, lado),
                  ),
                ),
              ),
          ],
        ),
        Texto(
          'Piezas colocadas: ${p.colocadas} de ${reto.huecos}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _pieza(ObjetoDefensa o, double lado) => Container(
    width: lado * 1.4,
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: context.coloresNaturales.superficie(Colors.white),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: context.coloresNaturales.borde(const Color(0xFFFCA5A5)),
        width: 2,
      ),
    ),
    child: Column(
      children: [
        DibujoCelulaDefensa(tipo: tipoCelula(o.id), tamano: lado * .8),
        Texto(
          o.nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  // Cazar microbios.

  Widget _cazar(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final alto = ancho * .66;
    final lado = math.min(ancho * .15, 64.0);
    final cazando = _animando?.startsWith('cazar:') == true
        ? _animando!.substring('cazar:'.length)
        : null;
    final t = Curves.easeInOut.transform(_animacion.value);
    final total = reto.objetos.where((o) => o.correcto).length;
    return Column(
      children: [
        SizedBox(
          width: ancho,
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: PintorSangre())),
              for (final o in reto.objetos)
                if (!p.encontrados.contains(o.id) || o.id == cazando)
                  Positioned(
                    left: o.x * ancho - lado / 2,
                    top: o.y * alto - lado / 2,
                    child: Semantics(
                      button: true,
                      label: context.traducir(o.nombre),
                      child: GestureDetector(
                        key: Key('celula-${o.id}'),
                        onTap: () => _tocar(o.id),
                        child: o.id == cazando
                            ? _engullido(t, lado)
                            : DibujoCelulaDefensa(
                                tipo: tipoCelula(o.id),
                                tamano: lado,
                              ),
                      ),
                    ),
                  ),
              if (cazando != null)
                Builder(
                  builder: (context) {
                    final o = reto.objetos.firstWhere((o) => o.id == cazando);
                    // Sale del capilar (abajo a la izquierda) y llega en la
                    // primera mitad; en la segunda lo envuelve.
                    final desde = Offset(ancho * .12, alto * .86);
                    final hasta = Offset(o.x * ancho, o.y * alto);
                    final viaje = Curves.easeOut.transform(
                      (t / .6).clamp(0.0, 1.0),
                    );
                    final aqui = Offset.lerp(desde, hasta, viaje)!;
                    final crece = 1 + .25 * ((t - .6) / .4).clamp(0.0, 1.0);
                    return Positioned(
                      left: aqui.dx - lado * .6 * crece,
                      top: aqui.dy - lado * .6 * crece,
                      child: IgnorePointer(
                        child: DibujoCelulaDefensa(
                          tipo: 'blanco',
                          tamano: lado * 1.2 * crece,
                          fase: t,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          'Microbios cazados: ${p.encontrados.length} de $total',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  /// El microbio que se come el glóbulo blanco: se queda quieto hasta que
  /// llega y luego se encoge dentro de él.
  Widget _engullido(double t, double lado) {
    final dentro = ((t - .6) / .4).clamp(0.0, 1.0);
    return SizedBox.square(
      dimension: lado,
      child: Center(
        child: Opacity(
          opacity: 1 - dentro * .85,
          child: Transform.scale(
            scale: 1 - dentro * .6,
            child: DibujoCelulaDefensa(tipo: 'microbio', tamano: lado),
          ),
        ),
      ),
    );
  }

  // Preguntas.

  Widget _pregunta(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final escena = reto.escena;
    final colores = context.coloresNaturales;
    final viendo = _animando == 'escena';
    final anchoEscena = math.min(ancho, 420.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reto.tipo == 'predecir') ...[
          Center(child: _clase(p, math.min(ancho, 460))),
          const SizedBox(height: 12),
        ] else if (escena != null) ...[
          Center(
            child: SizedBox(
              width: anchoEscena,
              height: anchoEscena * .55,
              child: CustomPaint(
                painter: PintorEscenaDefensa(
                  escena: escena,
                  eleccion: p.elegida,
                  t: viendo ? _animacion.value : 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final o in reto.opciones)
          TarjetaJuego(
            claveAccion: Key('opcion-${o.id}'),
            destacada: p.elegida == o.id,
            borde: p.elegida == o.id
                ? (p.resultado?.acierto == true
                      ? EstilosJuego.acierto
                      : const Color(0xFFF59E0B))
                : const Color(0xFFD6CFC0),
            onTap: () => _elegir(o.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Texto(
                o.nombre,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: colores.contenido(const Color(0xFF1F2937)),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Una emergencia: proteger, avisar y socorrer, y llamar al 112.

  static const _iconosPaso = [
    Icons.health_and_safety_rounded,
    Icons.campaign_rounded,
    Icons.volunteer_activism_rounded,
  ];

  Widget _emergencia(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final colores = context.coloresNaturales;
    // Las tarjetas no salen en el orden en que se hacen.
    final visibles = [...reto.pasos.skip(1), reto.pasos.first];
    final anchoEscena = math.min(ancho, 360.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            key: const Key('escena-emergencia'),
            width: anchoEscena,
            height: anchoEscena * .5,
            child: CustomPaint(
              painter: PintorEscenaDefensa(escena: reto.escena ?? 'tobogan'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Texto(
          'Toca en orden lo que hay que hacer',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        const SizedBox(height: 8),
        for (final o in visibles)
          () {
            final numero = p.pasosHechos.indexOf(o.id) + 1;
            final hecho = numero > 0;
            final fallado =
                !hecho && p.resultado?.acierto == false && p.fase == 'pasos';
            return TarjetaJuego(
              claveAccion: Key('pas-${o.id}'),
              destacada: hecho,
              borde: hecho ? EstilosJuego.acierto : const Color(0xFFD6CFC0),
              onTap: hecho ? null : () => _paso(o.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: hecho
                          ? EstilosJuego.acierto
                          : colores.superficie(const Color(0xFFF1F5F9)),
                      child: hecho
                          ? Texto(
                              '$numero',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          : Icon(
                              _iconosPaso[reto.pasos.indexOf(o) %
                                  _iconosPaso.length],
                              size: 19,
                              color: colores.contenido(
                                fallado
                                    ? const Color(0xFF64748B)
                                    : const Color(0xFF334155),
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Texto(
                        o.nombre,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: colores.contenido(const Color(0xFF1F2937)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }(),
        if (p.fase != 'pasos') ...[
          const SizedBox(height: 6),
          Center(child: _telefono(p, math.min(ancho, 300))),
        ],
        if (p.fase == 'llamada') ...[
          const SizedBox(height: 14),
          Texto(
            reto.pregunta,
            key: const Key('llamada-pregunta'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 10),
          for (final o in reto.opciones)
            TarjetaJuego(
              claveAccion: Key('opcion-${o.id}'),
              destacada: p.elegida == o.id,
              borde: p.elegida == o.id
                  ? (p.resultado?.acierto == true
                        ? EstilosJuego.acierto
                        : const Color(0xFFF59E0B))
                  : const Color(0xFFD6CFC0),
              onTap: () => _elegir(o.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Texto(
                  o.nombre,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: colores.contenido(const Color(0xFF1F2937)),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  /// Un teléfono con su pantalla y su teclado.
  Widget _telefono(PartidaDefensas p, double ancho) {
    final llamando = p.fase == 'llamada';
    Widget tecla(
      String texto, {
      IconData? icono,
      Key? clave,
      VoidCallback? alTocar,
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        width: 64,
        height: 52,
        child: FilledButton(
          key: clave,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: color ?? const Color(0xFF334155),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: llamando ? null : alTocar,
          child: icono != null
              ? Icon(icono, size: 26, semanticLabel: context.traducir(texto))
              : Texto(
                  texto,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
    Widget cifra(String c) =>
        tecla(c, clave: Key('tecla-$c'), alTocar: () => _marcar(c));
    return Container(
      width: ancho,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFF475569), width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const Key('telefono-pantalla'),
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: llamando
                  ? const Color(0xFF14532D)
                  : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (llamando) ...[
                  const Icon(Icons.phone_in_talk_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                ],
                Texto(
                  p.marcado.isEmpty ? '· · ·' : p.marcado,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
          // Durante la llamada ya no hace falta el teclado.
          if (!llamando) ...[
            const SizedBox(height: 10),
            for (final fila in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [for (final c in fila) cifra(c)],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                tecla(
                  'Borrar',
                  icono: Icons.backspace_rounded,
                  clave: const Key('tecla-borrar'),
                  alTocar: () => _marcar(null),
                  color: const Color(0xFF64748B),
                ),
                cifra('0'),
                tecla(
                  'Llamar',
                  icono: Icons.call_rounded,
                  clave: const Key('tecla-llamar'),
                  alTocar: _llamar,
                  color: const Color(0xFF16A34A),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Contagio en clase.

  Widget _contagio(PartidaDefensas p, double ancho) {
    final reto = p.reto;
    final medidas = reto.tipo == 'medidas';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (medidas) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in reto.medidas)
                FilterChip(
                  key: Key('medida-${m.id}'),
                  label: Texto(m.nombre),
                  selected: p.medidasElegidas.contains(m.id),
                  onSelected: (_) => _alternarMedida(m.id),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Texto(
            'Medidas: ${p.medidasElegidas.length} de ${reto.maxMedidas}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ] else
          Texto(
            'Vacunas puestas: ${p.vacunados.length} de ${reto.vacunas}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        const SizedBox(height: 10),
        Center(child: _clase(p, math.min(ancho, 460))),
        const SizedBox(height: 10),
        Center(
          child: FilledButton.icon(
            key: const Key('contagio-empezar'),
            onPressed: _animando == null ? _pasarDias : null,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Texto('Ver qué ocurre'),
          ),
        ),
      ],
    );
  }

  Widget _clase(PartidaDefensas p, double ancho) {
    final clase = p.nivel.clase!;
    final lado = (ancho - 16) / clase.columnas;
    final dias = p.contagio;
    final viendo = _animando == 'contagio';
    final hoy = dias == null
        ? 0.0
        : viendo
        ? _animacion.value * clase.dias
        : clase.dias.toDouble();
    final vacunas = p.reto.tipo == 'vacunas';
    String estado(int i) {
      if (vacunas && p.vacunados.contains(i)) return 'vacunado';
      if (i == clase.cero) return 'cero';
      final d = dias?[i] ?? -1;
      if (d < 0 || d > hoy) return 'sano';
      return hoy - d < clase.diasContagio ? 'enfermo' : 'curado';
    }

    final enfermos = dias == null
        ? 1
        : dias.where((d) => d >= 0 && d <= hoy).length;
    final colores = context.coloresNaturales;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFF0FDF4)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colores.borde(const Color(0xFFBBF7D0)),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var f = 0; f < clase.filas; f++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var c = 0; c < clase.columnas; c++)
                      Builder(
                        builder: (context) {
                          final i = f * clase.columnas + c;
                          final dibujo = DibujoAlumno(
                            estado: estado(i),
                            tamano: lado,
                            variante: i,
                          );
                          if (!vacunas) return dibujo;
                          return Semantics(
                            button: true,
                            selected: p.vacunados.contains(i),
                            label: context.traducir('Mesa ${i + 1}'),
                            child: GestureDetector(
                              key: Key('alumno-$i'),
                              onTap: () => _alternarVacuna(i),
                              child: dibujo,
                            ),
                          );
                        },
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          'Día ${hoy.floor()} · Enfermos: $enfermos de ${clase.total}',
          key: const Key('contagio-enfermos'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        if (dias != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: ancho * .8,
            height: 70,
            child: CustomPaint(
              painter: PintorGraficaContagio(
                enfermos: enfermosPorDia(clase, dias),
                total: clase.total,
                hasta: hoy,
                meta: p.reto.tipo == 'predecir' ? null : p.reto.meta,
                colorLinea: const Color(0xFFDC2626),
                colorEjes: colores.contenido(const Color(0xFF64748B)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Lupa extends StatelessWidget {
  const _Lupa({required this.radio});

  final double radio;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: radio * 2.6,
    height: radio * 2.6,
    child: CustomPaint(painter: _PintorLupa(radio)),
  );
}

class _PintorLupa extends CustomPainter {
  _PintorLupa(this.radio);

  final double radio;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(radio, radio);
    canvas.drawLine(
      c + Offset(radio * .7, radio * .7),
      c + Offset(radio * 1.5, radio * 1.5),
      Paint()
        ..color = const Color(0xFF7C2D12)
        ..strokeWidth = radio * .28
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, radio, Paint()..color = const Color(0x2238BDF8));
    canvas.drawCircle(
      c,
      radio,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radio * .14
        ..color = const Color(0xFF475569),
    );
  }

  @override
  bool shouldRepaint(_PintorLupa old) => old.radio != radio;
}

class _PintorMicrobiosEscena extends CustomPainter {
  _PintorMicrobiosEscena({
    required this.centros,
    required this.visibles,
    required this.radio,
    required this.lupa,
    required this.radioLupa,
  });

  final List<Offset> centros;
  final List<bool> visibles;
  final double radio;
  final Offset lupa;
  final double radioLupa;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < centros.length; i++) {
      if (visibles[i]) pintarNubeMicrobios(canvas, centros[i], radio, 5);
    }
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: lupa, radius: radioLupa)),
    );
    for (var i = 0; i < centros.length; i++) {
      if (!visibles[i]) pintarNubeMicrobios(canvas, centros[i], radio, 5);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorMicrobiosEscena old) => true;
}
