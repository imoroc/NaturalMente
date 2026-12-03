import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/vivo.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_vivo.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «¿Vivo o no vivo?»: un detective de la vida que hace pruebas antes de
/// decidir.
class VivoPage extends StatefulWidget {
  const VivoPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<VivoPage> createState() => _VivoPageState();
}

class _VivoPageState extends State<VivoPage> with FeedbackAcierto<VivoPage> {
  PartidaVivo? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Fácil: cuánto tiempo ha pasado en el parque (0 hoy, 1 un mes).
  double _tiempo = 0;

  /// Difícil: el mando de enfoque, el aumento y si ya se ha mirado cómo
  /// se alimenta la muestra.
  double _enfoque = 0;
  bool _aumento100 = false;
  bool _alimentoVisto = false;

  Vivo get _vivo => widget.actividad.vivo!;

  void _empezar(NivelVivo nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaVivo(vivo: _vivo, nivel: nivel);
      _tiempo = 0;
      _reiniciarMicroscopio();
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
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

  void _reiniciarMicroscopio() {
    _enfoque = 0;
    _aumento100 = false;
    _alimentoVisto = false;
  }

  void _evaluar(void Function(PartidaVivo p) accion) {
    final p = _partida!;
    if (p.completa || !iniciarPasoEvaluado()) return;
    final anterior = p.resultado;
    setState(() => accion(p));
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
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    confirmarPaso(
      alContinuar: () {
        final otra = p.terminada;
        p.siguiente();
        if (otra) _reiniciarMicroscopio();
      },
      // En el parque se sigue buscando sobre la misma escena.
      conservarTablero: p.nivel.esParque,
    );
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
        _vivo.niveles,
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
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: p == null
                      ? _selector()
                      : _juego(p, math.min(constraints.maxWidth - 32, 720)),
                ),
              ),
            ),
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
          for (var i = 0; i < _vivo.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _vivo.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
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
                            DibujoVivo(
                              id: switch (nivel.id) {
                                'facil' => 'vivo-mariquita',
                                'medio' => 'vivo-semilla',
                                _ => 'vivo-paramecio',
                              },
                              tamano: 40,
                            ),
                            const SizedBox(width: 8),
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

  Widget _juego(PartidaVivo p, double ancho) {
    final nivel = p.nivel;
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
            key: const Key('vivo-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso del detective'),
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
          ),
        ),
        const SizedBox(height: 12),
        if (nivel.esParque) ..._parque(p, ancho),
        if (p.casoActual case final caso?) ..._ficha(p, caso, ancho),
        if (p.muestraActual case final muestra?) ..._muestra(p, muestra, ancho),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const Key('vivo-cambiar-nivel'),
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

  // --- Fácil: el parque a lo largo del tiempo ---

  List<Widget> _parque(PartidaVivo p, double ancho) {
    final alto = math.min(ancho * .78, 440.0);
    final tamano = math.max(50.0, math.min(78.0, ancho / 6));
    return [
      Texto(
        'Seres vivos encontrados: ${p.vivosEncontrados} de ${p.vivosEnParque}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        key: const Key('vivo-parque'),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _PintorParque(_tiempo)),
              ),
              for (final e in p.nivel.elementos)
                _elementoParque(p, e, ancho, alto, tamano),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Icon(
            Icons.schedule_rounded,
            color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Texto(
              'Pasa el tiempo',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          Texto(
            _tiempo < .34
                ? 'Hoy'
                : _tiempo < .67
                ? '1 semana'
                : '1 mes',
            key: const Key('vivo-cuando'),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
            ),
          ),
        ],
      ),
      Slider(
        key: const Key('vivo-tiempo'),
        value: _tiempo,
        divisions: 30,
        label: null,
        semanticFormatterCallback: (v) => context.traducir(
          v < .34
              ? 'Hoy'
              : v < .67
              ? '1 semana'
              : '1 mes',
        ),
        onChanged: (v) => setState(() => _tiempo = v),
      ),
    ];
  }

  Widget _elementoParque(
    PartidaVivo p,
    ElementoParque e,
    double ancho,
    double alto,
    double tamano,
  ) {
    final encontrado = p.encontrado(e.id);
    final fallo = p.resultado?.acierto == false && p.ultimaEleccion == e.id;
    final t = _tiempo;
    // Lo que el tiempo le hace a cada cosa.
    final escala = switch (e.cambio) {
      'crece' => .8 + t * .4,
      'evapora' => 1 - t * .6,
      'mas' || 'brota' => .9 + t * .2,
      _ => 1.0,
    };
    final desplazamiento = switch (e.cambio) {
      'viento' => Offset(t * ancho * .4, 0),
      'huevos' => Offset(-t * tamano * .6, -t * tamano * .2),
      _ => Offset.zero,
    };
    return Positioned(
      left: e.x * (ancho - tamano) + desplazamiento.dx,
      top: e.y * (alto - tamano) + desplazamiento.dy,
      width: tamano,
      height: tamano,
      child: Semantics(
        button: true,
        label: context.traducir(e.nombre),
        child: GestureDetector(
          key: Key('parque-${e.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _evaluar((p) => p.tocarElemento(e.id)),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (encontrado || fallo)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (encontrado
                              ? EstilosJuego.acierto
                              : EstilosJuego.fallo)
                          .withValues(alpha: .18),
                      border: Border.all(
                        color: context.coloresNaturales.borde(
                          encontrado ? EstilosJuego.acierto : EstilosJuego.fallo,
                        ),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              Center(
                child: Transform.scale(
                  scale: escala,
                  child: Opacity(
                    opacity: e.cambio == 'evapora' ? 1 - t * .5 : 1,
                    child: DibujoVivo(id: e.id, tamano: tamano * .9),
                  ),
                ),
              ),
              // Lo que aparece con el tiempo junto a lo vivo.
              if (t > .5 && e.cambio == 'crias')
                for (final (dx, dy) in const [(-.45, .45), (.5, .5)])
                  Positioned(
                    left: tamano * (.3 + dx),
                    top: tamano * (.3 + dy),
                    child: Opacity(
                      opacity: ((t - .5) * 4).clamp(0, 1),
                      child: DibujoVivo(id: e.id, tamano: tamano * .45),
                    ),
                  ),
              if (t > .5 && e.cambio == 'mas')
                Positioned(
                  left: tamano * .62,
                  top: tamano * .4,
                  child: Opacity(
                    opacity: ((t - .5) * 4).clamp(0, 1),
                    child: DibujoVivo(id: e.id, tamano: tamano * .55),
                  ),
                ),
              if (t > .4 && e.cambio == 'huevos')
                Positioned(
                  left: tamano * .75,
                  top: tamano * .75,
                  child: Opacity(
                    opacity: ((t - .4) * 4).clamp(0, 1),
                    child: CustomPaint(
                      size: Size(tamano * .4, tamano * .2),
                      painter: const _PintorHuevos(),
                    ),
                  ),
                ),
              if (t > .3 && e.cambio == 'brota')
                Positioned(
                  left: tamano * .2,
                  top: -tamano * (.2 + t * .5),
                  child: Opacity(
                    opacity: ((t - .3) * 3).clamp(0, 1),
                    child: DibujoVivo(
                      id: 'vivo-helecho',
                      tamano: tamano * (.4 + t * .4),
                    ),
                  ),
                ),
              if (encontrado)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 22,
                    color: context.coloresNaturales.contenido(
                      EstilosJuego.acierto,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Medio: adivinar con pocas pistas ---

  List<Widget> _ficha(PartidaVivo p, CasoVivo caso, double ancho) {
    final destapado = p.casoDestapado;
    final tamano = math.min(ancho * .32, 130.0);
    return [
      Row(
        children: [
          Expanded(
            child: Texto(
              'Caso ${p.indice + 1} de ${p.total}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Semantics(
            label: context.traducir('Estrellas de detective'),
            value: '${p.estrellas}',
            child: ExcludeSemantics(
              child: Row(
                key: const Key('vivo-estrellas'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFFF59E0B),
                    ),
                  ),
                  Text(
                    '${p.estrellas}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Container(
        key: ValueKey('mesa-${caso.id}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            destapado ? const Color(0xFFF0FDF4) : const Color(0xFF1E293B),
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(
              destapado ? EstilosJuego.acierto : const Color(0xFF475569),
            ),
            width: 2.5,
          ),
        ),
        child: Row(
          children: [
            // El caso está tapado hasta acertarlo.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (hijo, animacion) =>
                  ScaleTransition(scale: animacion, child: hijo),
              child: destapado
                  ? DibujoVivo(
                      key: const ValueKey('destapado'),
                      id: caso.id,
                      tamano: tamano,
                    )
                  : SizedBox.square(
                      key: const ValueKey('tapado'),
                      dimension: tamano,
                      child: Center(
                        child: Texto(
                          '?',
                          style: TextStyle(
                            fontSize: tamano * .6,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFFACC15),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: destapado
                  ? Texto(
                      caso.nombre,
                      style: Theme.of(context).textTheme.headlineSmall,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          'Si aciertas ahora',
                          style: const TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          key: const Key('vivo-en-juego'),
                          children: [
                            for (var i = 0; i < 3; i++)
                              Icon(
                                Icons.star_rounded,
                                size: 30,
                                color: i < p.estrellasEnJuego
                                    ? const Color(0xFFFACC15)
                                    : const Color(0xFF475569),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < caso.pistas.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _pista(i, caso.pistas[i], visible: i < p.pistasVistas || destapado),
        ),
      if (!destapado) ...[
        OutlinedButton.icon(
          key: const Key('ver-pista'),
          style: EstilosJuego.accion,
          onPressed: p.quedanPistas
              ? () {
                  context.sonidoSeleccion();
                  setState(p.verPista);
                }
              : null,
          icon: const Icon(Icons.lightbulb_outline_rounded),
          label: Texto(p.quedanPistas ? 'Ver otra pista' : 'No quedan más pistas'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final vivo in const [true, false]) ...[
              Expanded(
                child: FilledButton.icon(
                  key: Key(vivo ? 'veredicto-vivo' : 'veredicto-no-vivo'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: vivo
                        ? const Color(0xFF15803D)
                        : const Color(0xFF57534E),
                  ),
                  onPressed: () => _evaluar((p) => p.veredicto(vivo)),
                  icon: Icon(
                    vivo ? Icons.favorite_rounded : Icons.block_rounded,
                  ),
                  label: Texto(vivo ? 'Está vivo' : 'No está vivo'),
                ),
              ),
              if (vivo) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    ];
  }

  Widget _pista(int i, String texto, {required bool visible}) {
    return AnimatedContainer(
      key: ValueKey('pista-$i'),
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          visible ? const Color(0xFFFFFBEB) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.coloresNaturales.borde(
            visible ? const Color(0xFFFCD34D) : const Color(0xFFCBD5E1),
          ),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: context.coloresNaturales.superficie(
              visible ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
            ),
            child: visible
                ? Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  )
                : const Icon(Icons.lock_rounded, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: visible
                ? Texto(texto, style: const TextStyle(fontWeight: FontWeight.w700))
                : Text(
                    '${context.traducir('Pista')} ${i + 1}',
                    style: TextStyle(
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF94A3B8),
                      ),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // --- Difícil: el microscopio ---

  List<Widget> _muestra(PartidaVivo p, MuestraVivo muestra, double ancho) {
    final nitida = (_enfoque - muestra.enfoque).abs() < .06;
    final tamanoVisor = math.min(ancho * .7, 280.0);
    return [
      Container(
        key: ValueKey('mesa-${muestra.id}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFFCD34D)),
            width: 2.5,
          ),
        ),
        child: Row(
          children: [
            DibujoVivo(id: muestra.id, tamano: math.min(ancho * .22, 84)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Texto(
                    'Muestra ${p.indice + 1} de ${p.total}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Texto(
                    muestra.nombre,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: SizedBox.square(
          dimension: tamanoVisor,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: nitida ? 0 : (_enfoque - muestra.enfoque).abs() * 24,
              sigmaY: nitida ? 0 : (_enfoque - muestra.enfoque).abs() * 24,
            ),
            child: CustomPaint(
              key: const Key('vivo-microscopio'),
              painter: _PintorMicroscopio(muestra, cerca: _aumento100),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Icon(
            Icons.center_focus_strong_rounded,
            color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
          ),
          const SizedBox(width: 4),
          Texto('Enfoque', style: const TextStyle(fontWeight: FontWeight.w900)),
          Expanded(
            child: Slider(
              key: const Key('vivo-enfoque'),
              value: _enfoque,
              onChanged: (v) => setState(() => _enfoque = v),
            ),
          ),
        ],
      ),
      Center(
        child: SegmentedButton<bool>(
          key: const Key('vivo-aumento'),
          segments: const [
            ButtonSegment(value: false, label: Text('×10')),
            ButtonSegment(value: true, label: Text('×100')),
          ],
          selected: {_aumento100},
          onSelectionChanged: (s) => setState(() => _aumento100 = s.first),
        ),
      ),
      const SizedBox(height: 8),
      // Lo que se apunta en el cuaderno solo cuando la muestra está nítida;
      // el núcleo y los cloroplastos, solo a ×100.
      Wrap(
        key: const Key('vivo-observaciones'),
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: nitida
            ? [
                _dato('Células', switch (muestra.celulas) {
                  'una' => 'Una',
                  'muchas' => 'Muchas',
                  _ => 'Ninguna',
                }),
                if (muestra.celulas != 'ninguna' && _aumento100) ...[
                  _dato('Núcleo', muestra.nucleo ? 'Sí' : 'No'),
                  _dato('Cloroplastos', muestra.cloroplastos ? 'Sí' : 'No'),
                ],
              ]
            : [
                Texto(
                  'Mueve el enfoque hasta que se vea nítido.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
      ),
      const SizedBox(height: 10),
      TarjetaJuego(
        claveAccion: const Key('observar-alimento'),
        onTap: _alimentoVisto
            ? null
            : () {
                context.sonidoSeleccion();
                setState(() => _alimentoVisto = true);
              },
        radio: 16,
        borde: context.coloresNaturales.borde(const Color(0xFF7DD3FC)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(
                Icons.visibility_rounded,
                size: 26,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF0369A1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  _alimentoVisto
                      ? switch (muestra.alimento) {
                          'fabrica' => 'Fabrica su alimento con la luz.',
                          'come' => 'Se come a otros seres vivos.',
                          'absorbe' => 'Absorbe su alimento de lo que le rodea.',
                          _ => 'No se alimenta.',
                        }
                      : 'Ver cómo se alimenta',
                  key: const Key('vivo-alimento'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Texto(
        '¿De qué reino es?',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 6),
      GridView.count(
        crossAxisCount: ancho < 420 ? 2 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: ancho < 420 ? 1.7 : 1.6,
        children: [for (final reino in p.nivel.reinos) _reino(p, reino)],
      ),
    ];
  }

  Widget _dato(String nombre, String valor) => Chip(
    // Cada parte se traduce por separado: «Núcleo: Sí».
    label: Text(
      '${context.traducir(nombre)}: ${context.traducir(valor)}',
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
  );

  static (IconData, Color) _emblemaReino(String reino) => switch (reino) {
    'animales' => (Icons.pets_rounded, const Color(0xFFDC2626)),
    'plantas' => (Icons.wb_sunny_rounded, const Color(0xFF16A34A)),
    'hongos' => (Icons.recycling_rounded, const Color(0xFF92400E)),
    'protoctistas' => (Icons.water_drop_rounded, const Color(0xFF0284C7)),
    'bacterias' => (Icons.blur_on_rounded, const Color(0xFF7C3AED)),
    _ => (Icons.diamond_rounded, const Color(0xFF57534E)),
  };

  Widget _reino(PartidaVivo p, Opcion reino) {
    final (icono, color) = _emblemaReino(reino.id);
    final fallo = p.resultado?.acierto == false && p.ultimaEleccion == reino.id;
    return Semantics(
      button: true,
      label: context.traducir(reino.nombre),
      child: TarjetaJuego(
        claveAccion: Key('reino-${reino.id}'),
        onTap: () => _evaluar((p) => p.clasificar(reino.id)),
        borde: context.coloresNaturales.borde(
          fallo ? EstilosJuego.fallo : color,
        ),
        radio: 16,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: context.coloresNaturales.superficie(
                  color.withValues(alpha: .15),
                ),
                child: Icon(
                  icono,
                  color: context.coloresNaturales.contenido(color),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  reino.nombre,
                  maxLines: 2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El parque: cielo que se oscurece un poco con los días, césped y un
/// camino.
class _PintorParque extends CustomPainter {
  const _PintorParque(this.tiempo);

  final double tiempo;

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
          colors: [
            Color.lerp(const Color(0xFF9ED8FF), const Color(0xFFBFDBFE), tiempo)!,
            const Color(0xFFE6F6FF),
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * .34, w, h * .66),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB5DC8E), Color(0xFF9CCB72)],
        ).createShader(Rect.fromLTWH(0, h * .34, w, h * .66)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .36, h)
        ..quadraticBezierTo(w * .5, h * .6, w * .44, h * .34)
        ..lineTo(w * .54, h * .34)
        ..quadraticBezierTo(w * .62, h * .62, w * .58, h)
        ..close(),
      Paint()..color = const Color(0xFFE8D5B0),
    );
  }

  @override
  bool shouldRepaint(_PintorParque old) => old.tiempo != tiempo;
}

class _PintorHuevos extends CustomPainter {
  const _PintorHuevos();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final c = Offset(size.width * (.15 + i * .23), size.height * .5);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: size.width * .2, height: size.height * .7),
        Paint()..color = const Color(0xFFFDE68A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c, width: size.width * .2, height: size.height * .7),
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorHuevos old) => false;
}

/// Lo que se ve al microscopio: ninguna célula (cristales), una sola o
/// muchas. A ×10 se ven las células; a ×100, también el núcleo y los
/// cloroplastos.
class _PintorMicroscopio extends CustomPainter {
  const _PintorMicroscopio(this.muestra, {required this.cerca});

  final MuestraVivo muestra;
  final bool cerca;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final centro = Offset(w / 2, size.height / 2);
    final radio = w / 2 - 3;
    final campo = Path()..addOval(Rect.fromCircle(center: centro, radius: radio));
    canvas.drawPath(campo, Paint()..color = const Color(0xFFFEFCE8));
    canvas.save();
    canvas.clipPath(campo);
    final trazo = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final nucleo = Paint()..color = const Color(0xFF6D28D9);
    final verde = Paint()..color = const Color(0xFF22C55E);
    // A ×100 todo se ve más grande: menos células, con su interior.
    final zoom = cerca ? 1.8 : 1.0;
    switch (muestra.celulas) {
      case 'ninguna':
        for (final (x, y, l) in const [
          (.3, .35, .2),
          (.6, .55, .24),
          (.35, .68, .14),
          (.68, .28, .12),
        ]) {
          final r = Rect.fromCenter(
            center: centro + (Offset(w * x, w * y) - centro) * zoom,
            width: w * l * zoom,
            height: w * l * zoom,
          );
          canvas.drawRect(r, Paint()..color = const Color(0xFFE0F2FE));
          canvas.drawRect(r, trazo);
        }
      case 'una':
        if (!muestra.nucleo) {
          for (final (x, y, giro) in const [
            (.5, .5, .3),
            (.3, .32, -.5),
            (.7, .7, .9),
          ]) {
            canvas.save();
            canvas.translate(
              centro.dx + (w * x - centro.dx) * zoom,
              centro.dy + (w * y - centro.dy) * zoom,
            );
            canvas.rotate(giro);
            final r = RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: w * .3 * zoom,
                height: w * .1 * zoom,
              ),
              Radius.circular(w * .05 * zoom),
            );
            canvas.drawRRect(r, Paint()..color = const Color(0xFFDDD6FE));
            canvas.drawRRect(r, trazo);
            canvas.restore();
          }
        } else {
          final celula = Rect.fromCenter(
            center: centro,
            width: w * .5 * zoom,
            height: w * .36 * zoom,
          );
          canvas.drawOval(celula, Paint()..color = const Color(0xFFE0F2FE));
          canvas.drawOval(celula, trazo);
          if (cerca) {
            if (muestra.cloroplastos) {
              canvas.drawOval(
                Rect.fromCenter(
                  center: centro + Offset(w * .1, w * .05),
                  width: w * .3,
                  height: w * .18,
                ),
                verde,
              );
            }
            canvas.drawCircle(centro - Offset(w * .14, 0), w * .08, nucleo);
          }
        }
      default:
        final lado = w * .26 * zoom;
        for (var fila = -3; fila <= 3; fila++) {
          for (var col = -3; col <= 3; col++) {
            final c =
                centro +
                Offset(
                  col * lado + (fila.isOdd ? lado / 2 : 0),
                  fila * lado * .9,
                );
            final r = Rect.fromCenter(center: c, width: lado, height: lado * .9);
            canvas.drawRect(
              r,
              Paint()
                ..color = muestra.cloroplastos
                    ? const Color(0xFFECFCCB)
                    : const Color(0xFFFFE4E6),
            );
            canvas.drawRect(r, trazo);
            if (cerca) {
              if (muestra.cloroplastos) {
                for (final d in const [Offset(.25, .3), Offset(-.25, .25)]) {
                  canvas.drawCircle(c + d * lado, lado * .09, verde);
                }
              }
              canvas.drawCircle(c - Offset(0, lado * .1), lado * .12, nucleo);
            }
          }
        }
    }
    canvas.restore();
    canvas.drawCircle(
      centro,
      radio,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(_PintorMicroscopio old) =>
      old.muestra.id != muestra.id || old.cerca != cerca;
}
