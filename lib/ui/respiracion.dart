import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/respiracion.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/respiracion.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_respiracion.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «¿Cómo respira?»: sale un animal cada vez, con la lupa siempre a la
/// vista, y se lleva a su forma de respirar.
class RespiracionPage extends StatefulWidget {
  const RespiracionPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<RespiracionPage> createState() => _RespiracionPageState();
}

class _RespiracionPageState extends State<RespiracionPage>
    with FeedbackAcierto<RespiracionPage> {
  PartidaRespira? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Respiracion get _respiracion => widget.actividad.respiracion!;

  void _empezar(NivelRespira nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaRespira(
        nivel: nivel,
        orden: BarajadorOpciones.barajarIds(
          clave: 'respira-${nivel.id}',
          ids: [for (final a in nivel.animales) a.id],
        ),
      );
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

  void _responder(String formaId) {
    final p = _partida!;
    if (p.completa || p.resuelto || !iniciarPasoEvaluado()) return;
    setState(() => p.responder(formaId));
    final r = p.resultado;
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
    confirmarPaso(alContinuar: p.siguiente);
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
        _respiracion.niveles,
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
          for (var i = 0; i < _respiracion.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _respiracion.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF38BDF8),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFF0369A1),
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
                            for (final id in _muestrasNivel(nivel.id))
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: DibujoAnimalRespira(id: id, tamano: 38),
                              ),
                            const SizedBox(width: 6),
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

  Widget _juego(PartidaRespira p, double ancho) {
    final nivel = p.nivel;
    final animal = p.animalActual!;
    final tarjeta = _tarjetaAnimal(p, animal, ancho);
    final lupa = _panelLupa(animal, ancho);
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${p.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('respira-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('respira-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Animales colocados'),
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
      centro: (context, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tarjeta),
              const SizedBox(width: 10),
              Expanded(child: lupa),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _observacion(animal),
        const SizedBox(height: 14),
        Texto(
          '¿Cómo respira? Arrastra el animal a su caja o toca la caja.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ..._cajas(p, ancho),
        ],
      ),
      abajo: const [],
    );
  }

  Widget _tarjetaAnimal(PartidaRespira p, AnimalRespira animal, double ancho) {
    final resuelto = p.resuelto;
    final tamano = math.min(ancho * .34, 160.0);
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          resuelto ? const Color(0xFFF0FDF4) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.coloresNaturales.borde(
            resuelto ? EstilosJuego.acierto : const Color(0xFFBAE6FD),
          ),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(const Color(0xFFBAE6FD)),
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Texto(
            'Animal ${p.indice + 1} de ${p.total}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          DibujoAnimalRespira(id: animal.id, tamano: tamano),
          Texto(
            animal.nombre,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
    return Semantics(
      label: context.traducir(animal.nombre),
      child: Draggable<String>(
        key: ValueKey('mesa-${animal.id}'),
        data: animal.id,
        maxSimultaneousDrags: resuelto ? 0 : 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: context.sonidoSeleccion,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: Offset(-tamano * .3, -tamano * .3),
            child: DibujoAnimalRespira(id: animal.id, tamano: tamano * .6),
          ),
        ),
        childWhenDragging: Opacity(opacity: .35, child: tarjeta),
        child: tarjeta,
      ),
    );
  }

  /// La lupa, siempre a la vista: enseña por dónde respira el animal.
  Widget _panelLupa(AnimalRespira animal, double ancho) {
    final colores = context.coloresNaturales;
    final tamano = math.min(ancho * .4, 190.0);
    return Container(
      key: const Key('respira-lupa-abierta'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colores.borde(const Color(0xFFF59E0B)),
          width: 3,
        ),
      ),
      child: Center(
        child: LupaRespira(
          key: ValueKey('lupa-${animal.id}'),
          organo: animal.organo,
          animal: animal.id,
          tamano: tamano,
        ),
      ),
    );
  }

  /// Lo que se ve con la lupa, contado.
  Widget _observacion(AnimalRespira animal) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 26,
            color: colores.contenido(const Color(0xFFB45309)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Texto(
              animal.lupa,
              key: const Key('respira-observacion'),
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _cajas(PartidaRespira p, double ancho) {
    final formas = p.nivel.formas;
    final columnas = formas.length == 6 && ancho >= 560 ? 3 : 2;
    return [
      for (var i = 0; i < formas.length; i += columnas) ...[
        if (i > 0) const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = i; j < i + columnas; j++) ...[
                if (j > i) const SizedBox(width: 10),
                Expanded(
                  child: j < formas.length
                      ? _caja(p, formas[j])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ];
  }

  Widget _caja(PartidaRespira p, Opcion forma) {
    final color = colorFormaRespira(forma.id);
    final fallo = p.resultado?.acierto == false && p.ultimaEleccion == forma.id;
    final acierto = p.resuelto && p.ultimaEleccion == forma.id;
    final colocados = p.colocados(forma.id);
    final colores = context.coloresNaturales;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !p.resuelto,
      onAcceptWithDetails: (_) => _responder(forma.id),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return Semantics(
          button: true,
          label: context.traducir(forma.nombre),
          child: TarjetaJuego(
            claveAccion: Key('forma-${forma.id}'),
            onTap: p.resuelto ? null : () => _responder(forma.id),
            borde: colores.borde(
              fallo
                  ? EstilosJuego.fallo
                  : acierto
                  ? EstilosJuego.acierto
                  : color,
            ),
            fondo: colores.superficie(
              color.withValues(alpha: encima ? .28 : .08),
            ),
            destacada: encima || fallo || acierto,
            radio: 18,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconoFormaRespira(forma: forma.id, tamano: 40),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Texto(
                          forma.nombre,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: colores.contenido(color),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (colocados.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    ExcludeSemantics(
                      child: Wrap(
                        spacing: 2,
                        runSpacing: 2,
                        children: [
                          for (final id in colocados)
                            DibujoAnimalRespira(id: id, tamano: 30),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Dos animales que solo salen en cada nivel, para la tarjeta del selector.
List<String> _muestrasNivel(String nivelId) => switch (nivelId) {
  'facil' => const ['ballena', 'sardina-banco'],
  'medio' => const ['abeja-colmena', 'cangrejo-playa'],
  _ => const ['rana-charca', 'medusa-mar'],
};
