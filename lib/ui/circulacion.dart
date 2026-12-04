import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/circulacion.dart';
import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/reglas/circulacion.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_circulacion.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «El viaje de la sangre»: se escucha el corazón, se lleva un glóbulo rojo
/// por el circuito y se sigue a la sangre por los órganos que trabajan en
/// equipo para la nutrición.
class CirculacionPage extends StatefulWidget {
  const CirculacionPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<CirculacionPage> createState() => _CirculacionPageState();
}

/// Cómo se dibuja y se nombra cada sustancia.
const _simbolos = {
  'o2': ('O₂', Color(0xFF0284C7), Icons.air_rounded),
  'co2': ('CO₂', Color(0xFF64748B), Icons.cloud_rounded),
  'nutrientes': ('', Color(0xFFD97706), Icons.grain_rounded),
  'desechos': ('', Color(0xFF65A30D), Icons.blur_on_rounded),
};

const _nombresLatido = {
  'lento': 'Despacio',
  'normal': 'Normal',
  'rapido': 'Muy deprisa',
};

const _escenasActividad = {
  'dormir': (Icons.bedtime_rounded, 'Natu está durmiendo', Color(0xFF6366F1)),
  'andar': (
    Icons.directions_walk_rounded,
    'Natu está andando',
    Color(0xFF0D9488),
  ),
  'correr': (
    Icons.directions_run_rounded,
    'Natu está corriendo',
    Color(0xFFEA580C),
  ),
};

const _nombresZona = {
  'cabeza': 'Cabeza',
  'pecho': 'Pecho',
  'barriga': 'Barriga',
  'piernas': 'Piernas',
};

const _nombresLugar = {
  'corazon': 'Corazón',
  'pulmones': 'Pulmones',
  'musculo': 'Músculo',
  'intestino': 'Intestino delgado',
  'rinon': 'Riñón y vejiga',
};

class _CirculacionPageState extends State<CirculacionPage>
    with FeedbackAcierto<CirculacionPage>, SingleTickerProviderStateMixin {
  PartidaSangre? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// Lo que pasa al acertar (el viaje, el latido, el aire…), de 0 a 1.
  late final AnimationController _anim = AnimationController(vsync: this);

  /// Si se está viendo lo que pasa, antes de evaluar.
  bool _animando = false;

  /// Lo elegido mientras se anima.
  String? _eleccion;

  final Map<String, List<Opcion>> _orden = {};

  Circulacion get _circulacion => widget.actividad.circulacion!;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _empezar(NivelSangre nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _anim.value = 0;
    setState(() {
      _vuelta++;
      _partida = PartidaSangre(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      _animando = false;
      _eleccion = null;
      _orden.clear();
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

  /// Con el paso ya adquirido, hace la acción y reacciona al resultado.
  void _aplicar(PartidaSangre p, Resultado? Function(PartidaSangre p) accion) {
    Resultado? r;
    setState(() => r = accion(p));
    final resultado = r;
    if (resultado == null) {
      terminarIntentoConPista();
      return;
    }
    if (resultado.estado == 'parcial') {
      // Bien, pero falta algo más en la misma parada: todavía no es un paso.
      context.sonidoSeleccion();
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    if (!resultado.acierto) {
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
        p.siguiente();
        _anim.value = 0;
        _eleccion = null;
      },
    );
  }

  /// Evalúa sin animación (un fallo o un paso que no se anima).
  void _evaluar(Resultado? Function(PartidaSangre p) accion) {
    final p = _partida!;
    if (p.hecho || _animando || !iniciarPasoEvaluado()) return;
    _aplicar(p, accion);
  }

  /// Si es un acierto, primero se ve lo que pasa y después se evalúa; si no,
  /// Natu lo dice sin enseñar lo que pasaría.
  Future<void> _elegir(String opcion) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final paso = p.paso;
    final duracion = switch (paso.tipo) {
      'ruta' => const Duration(milliseconds: 1800),
      'diafragma' => const Duration(milliseconds: 2200),
      'ritmo' || 'buscar' => const Duration(milliseconds: 2000),
      _ => null,
    };
    if (opcion != paso.respuesta || duracion == null) {
      _evaluar((p) => p.responder(opcion));
      return;
    }
    await _animarYAplicar(p, opcion, duracion, (p) => p.responder(opcion));
  }

  /// Mueve una sustancia en una parada. Si con ella se completa, se ve el
  /// intercambio antes de evaluar.
  Future<void> _mover(String sustancia) async {
    final p = _partida!;
    if (p.hecho || _animando) return;
    final paso = p.paso;
    final completa =
        paso.respuestas.contains(sustancia) &&
        !p.movidas.contains(sustancia) &&
        p.movidas.length == paso.respuestas.length - 1;
    if (!completa) {
      _evaluar((p) => p.mover(sustancia));
      return;
    }
    await _animarYAplicar(
      p,
      sustancia,
      const Duration(milliseconds: 2200),
      (p) => p.mover(sustancia),
    );
  }

  Future<void> _animarYAplicar(
    PartidaSangre p,
    String eleccion,
    Duration duracion,
    Resultado? Function(PartidaSangre p) accion,
  ) async {
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    setState(() {
      _animando = true;
      _eleccion = eleccion;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else {
      _anim.duration = duracion;
      await _anim.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted || !identical(p, _partida)) return;
    setState(() => _animando = false);
    _aplicar(p, accion);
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
    _anim.stop();
    setState(() {
      _partida = null;
      _animando = false;
      _eleccion = null;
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
        _circulacion.niveles,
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
    const iconos = {
      'facil': 'corazon',
      'medio': 'pulmones',
      'dificil': 'rinon',
    };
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
          for (var i = 0; i < _circulacion.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _circulacion.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFFFB7185),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFFBE123C),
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
                            IconoLugarSangre(
                              lugar: iconos[nivel.id] ?? 'corazon',
                              tamano: 44,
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

  Widget _juego(PartidaSangre p, double ancho) {
    final nivel = p.nivel;
    final paso = p.paso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('sangre-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('sangre-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Paradas del viaje'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? paso.pregunta,
            gesto: p.resultado?.gesto ?? 'pensando',
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey('sangre-paso-${paso.id}'),
          child: switch (paso.tipo) {
            'buscar' => _buscar(p, ancho),
            'ritmo' => _ritmo(p, ancho),
            'ruta' => _ruta(p, ancho),
            'parada' => _parada(p, ancho),
            'diafragma' => _diafragma(p, ancho),
            'aparato' => _aparato(p, ancho),
            _ => _pregunta(p),
          },
        ),
      ],
    );
  }

  double get _t => _animando ? _anim.value : 0;

  Widget _animado(Widget Function() constructor) =>
      AnimatedBuilder(animation: _anim, builder: (context, _) => constructor());

  Color _bordeOpcion(PartidaSangre p, String id, Color normal) {
    final colores = context.coloresNaturales;
    if (p.ultimaEleccion == id && p.resultado?.estado == 'mal') {
      return colores.borde(EstilosJuego.fallo);
    }
    if ((p.hecho || _animando) && (_eleccion ?? p.ultimaEleccion) == id) {
      return colores.borde(EstilosJuego.acierto);
    }
    return colores.borde(normal);
  }

  Widget _instruccion(String texto) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Texto(
      texto,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall,
    ),
  );

  // Fácil: el fonendo.

  Widget _buscar(PartidaSangre p, double ancho) {
    final alto = math.min(ancho * aspectoEscenaLinterna * .8, 440.0);
    final anchoDibujo = alto / aspectoEscenaLinterna;
    final zona = _eleccion ?? p.ultimaEleccion;
    return Column(
      children: [
        _instruccion('Toca el cuerpo para poner el fonendo.'),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: anchoDibujo,
              height: alto,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: EscenaLinternaPintor('nino')),
                  ),
                  Positioned.fill(
                    child: _animado(
                      () => CustomPaint(
                        painter: PintorFonendo(
                          zona: zona,
                          corazon: _animando || p.hecho,
                          fase: _t,
                        ),
                      ),
                    ),
                  ),
                  for (final MapEntry(key: id, value: caja)
                      in PintorFonendo.cajas.entries)
                    Positioned(
                      left: caja.left / 300 * anchoDibujo,
                      top: caja.top / 400 * alto,
                      width: caja.width / 300 * anchoDibujo,
                      height: caja.height / 400 * alto,
                      child: Semantics(
                        button: true,
                        label: context.traducir(_nombresZona[id]!),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: Key('zona-$id'),
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _elegir(id),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Fácil: el ritmo.

  Widget _ritmo(PartidaSangre p, double ancho) {
    final (icono, nombre, color) = _escenasActividad[p.paso.actividad]!;
    final colores = context.coloresNaturales;
    final estrecha = ancho < 420;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colores.superficie(color.withValues(alpha: .1)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colores.borde(color), width: 3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, size: 56, color: colores.contenido(color)),
              const SizedBox(width: 10),
              Flexible(
                child: Texto(
                  nombre,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(color),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _instruccion('¿Cuál es su latido? Toca uno.'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, id) in latidosCorazon.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  button: true,
                  label: context.traducir(_nombresLatido[id]!),
                  child: TarjetaJuego(
                    claveAccion: Key('latido-$id'),
                    borde: _bordeOpcion(p, id, const Color(0xFFFDA4AF)),
                    destacada: (_eleccion ?? p.ultimaEleccion) == id,
                    onTap: p.hecho ? null : () => _elegir(id),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: _animado(
                              () => CustomPaint(
                                painter: PintorLatido(
                                  golpes: golpesLatido[id]!,
                                  fase: _eleccion == id ? _t : 0,
                                ),
                              ),
                            ),
                          ),
                          Texto(
                            _nombresLatido[id]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: estrecha ? 13 : 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Medio: el circuito.

  /// Cuánto oxígeno lleva el glóbulo rojo para pintarlo (0 o 1, o en medio
  /// mientras cambia de carga).
  double _oxigeno(PartidaSangre p) {
    final ahora = p.conOxigeno ? 1.0 : 0.0;
    if (!_animando || p.paso.tipo != 'parada') return ahora;
    final paso = p.paso;
    final tras = {...p.carga};
    if (paso.accion == 'dejar') {
      tras.removeAll(paso.respuestas);
    } else {
      tras.addAll(paso.respuestas);
    }
    tras
      ..removeAll(paso.suelta)
      ..addAll(paso.devuelve);
    final despues = tras.contains('o2') ? 1.0 : 0.0;
    return ahora + (despues - ahora) * _anim.value;
  }

  Widget _ruta(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho, 380.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: lado,
            height: lado * 1.1,
            child: _animado(
              () => CustomPaint(
                painter: PintorCircuito(
                  lugar: _animando ? paso.desde : p.lugar,
                  destino: _animando ? _eleccion : null,
                  t: _t,
                  oxigeno: _oxigeno(p),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _instruccion('Arrastra el glóbulo rojo o toca adónde va.'),
        Center(child: _globuloArrastrable(p)),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, o) in paso.opciones.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (d) => d.data == 'globulo',
                  onAcceptWithDetails: (_) => _elegir(o.id),
                  builder: (context, candidatos, _) => TarjetaJuego(
                    claveAccion: Key('ruta-${o.id}'),
                    borde: _bordeOpcion(p, o.id, const Color(0xFFFDA4AF)),
                    destacada: candidatos.isNotEmpty,
                    onTap: p.hecho ? null : () => _elegir(o.id),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          IconoLugarSangre(lugar: o.id, tamano: 40),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Texto(
                              o.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _globuloArrastrable(PartidaSangre p) {
    Widget globulo(double tamano) => SizedBox.square(
      dimension: tamano,
      child: CustomPaint(painter: _PintorGlobulo(oxigeno: _oxigeno(p))),
    );
    return Semantics(
      label: context.traducir('Glóbulo rojo'),
      child: Draggable<String>(
        key: const ValueKey('globulo'),
        data: 'globulo',
        maxSimultaneousDrags: p.hecho || _animando ? 0 : 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: context.sonidoSeleccion,
        feedback: Transform.translate(
          offset: const Offset(-28, -28),
          child: globulo(56),
        ),
        childWhenDragging: Opacity(opacity: .3, child: globulo(56)),
        child: globulo(56),
      ),
    );
  }

  // Paradas.

  Widget _parada(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final dejar = paso.accion == 'dejar';
    final colores = context.coloresNaturales;
    final ancha = ancho >= 520;
    final organo = DragTarget<String>(
      onWillAcceptWithDetails: (_) => dejar,
      onAcceptWithDetails: (d) => _mover(d.data),
      builder: (context, candidatos, _) => _panel(
        clave: 'organo-${paso.lugar}',
        titulo: _nombresLugar[paso.lugar]!,
        color: const Color(0xFFF472B6),
        destacado: candidatos.isNotEmpty,
        child: AspectRatio(
          aspectRatio: ancha ? 1.15 : 1.8,
          child: _animado(
            () => CustomPaint(
              painter: PintorParada(
                lugar: paso.lugar,
                t: _t,
                vejiga: paso.lugar == 'rinon'
                    ? (p.hecho ? 1 : (_animando ? _anim.value : .15))
                    : 0,
              ),
            ),
          ),
        ),
      ),
    );
    final sangre = DragTarget<String>(
      onWillAcceptWithDetails: (_) => !dejar,
      onAcceptWithDetails: (d) => _mover(d.data),
      builder: (context, candidatos, _) => _panel(
        clave: 'sangre-vaso',
        titulo: 'La sangre lleva',
        color: rojoVivo,
        destacado: candidatos.isNotEmpty,
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 2.6,
              child: _animado(
                () => CustomPaint(
                  painter: PintorVaso(oxigeno: _oxigeno(p), t: _t),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in p.nivel.sustancias)
                  if (p.carga.contains(s.id) && (!dejar || p.hecho))
                    _sustancia(s, pequena: true),
                if (p.carga.isEmpty || (dejar && !p.hecho))
                  const SizedBox(height: 30),
              ],
            ),
          ],
        ),
      ),
    );
    // Las fichas que se arrastran: lo que lleva la sangre si se deja, o todo
    // lo que hay alrededor si se recoge.
    final fichas = [
      for (final s in p.nivel.sustancias)
        if (dejar ? p.carga.contains(s.id) : !p.movidas.contains(s.id)) s,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ancha)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: organo),
                const SizedBox(width: 10),
                Expanded(child: sangre),
              ],
            ),
          )
        else ...[
          organo,
          const SizedBox(height: 8),
          sangre,
        ],
        const SizedBox(height: 8),
        _instruccion(
          dejar
              ? 'Arrastra al órgano lo que deja la sangre, o tócalo.'
              : 'Arrastra a la sangre lo que recoge, o tócalo.',
        ),
        if (!p.hecho)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFFF8FAFC)),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colores.borde(const Color(0xFFCBD5E1)),
                width: 2,
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in fichas)
                  _fichaSustancia(p, s, oculta: _animando && _eleccion == s.id),
              ],
            ),
          ),
      ],
    );
  }

  Widget _panel({
    required String clave,
    required String titulo,
    required Color color,
    required bool destacado,
    required Widget child,
  }) {
    final colores = context.coloresNaturales;
    return AnimatedContainer(
      key: ValueKey(clave),
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(
          color.withValues(alpha: destacado ? .22 : .07),
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colores.borde(color),
          width: destacado ? 4 : 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Texto(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: colores.contenido(color),
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Widget _sustancia(Opcion s, {bool pequena = false}) {
    final (simbolo, color, icono) = _simbolos[s.id]!;
    final colores = context.coloresNaturales;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: pequena ? 8 : 12,
        vertical: pequena ? 4 : 8,
      ),
      decoration: BoxDecoration(
        color: colores.superficie(color.withValues(alpha: .14)),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colores.borde(color), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: pequena ? 16 : 22, color: colores.contenido(color)),
          if (simbolo.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              simbolo,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: pequena ? 12 : 15,
                color: colores.contenido(color),
              ),
            ),
          ],
          const SizedBox(width: 6),
          Flexible(
            child: Texto(
              s.nombre,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: pequena ? 12 : 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fichaSustancia(PartidaSangre p, Opcion s, {bool oculta = false}) {
    final fallo = p.ultimaEleccion == s.id && p.resultado?.estado == 'mal';
    final ficha = Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('carga-${s.id}'),
        borderRadius: BorderRadius.circular(30),
        onTap: p.hecho ? null : () => _mover(s.id),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: fallo
                ? Border.all(
                    color: context.coloresNaturales.borde(EstilosJuego.fallo),
                    width: 3,
                  )
                : null,
          ),
          child: _sustancia(s),
        ),
      ),
    );
    return Opacity(
      opacity: oculta ? 0 : 1,
      child: Semantics(
        button: true,
        label: context.traducir(s.nombre),
        excludeSemantics: true,
        child: Draggable<String>(
          data: s.id,
          maxSimultaneousDrags: p.hecho || _animando ? 0 : 1,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: context.sonidoSeleccion,
          feedback: Material(
            color: Colors.transparent,
            child: Transform.translate(
              offset: const Offset(-30, -20),
              child: _sustancia(s),
            ),
          ),
          childWhenDragging: Opacity(opacity: .35, child: _sustancia(s)),
          child: ficha,
        ),
      ),
    );
  }

  // Medio: respira con Natu.

  Widget _diafragma(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final inspirar = paso.fase == 'inspirar';
    final lado = math.min(ancho * .8, 320.0);
    double llenado() {
      final antes = inspirar ? 0.0 : 1.0;
      final despues = inspirar ? 1.0 : 0.0;
      if (p.hecho) return despues;
      if (_animando) return antes + (despues - antes) * _anim.value;
      return antes;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            key: const ValueKey('pecho-natu'),
            onVerticalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() < 50) return;
              _elegir(v > 0 ? 'abajo' : 'arriba');
            },
            child: SizedBox(
              width: lado,
              height: lado * 1.05,
              child: _animado(
                () => CustomPaint(
                  painter: PintorDiafragma(
                    llenado: llenado(),
                    aire: _animando ? (inspirar ? 1 : -1) : 0,
                  ),
                ),
              ),
            ),
          ),
        ),
        _instruccion('Desliza el diafragma o toca una flecha.'),
        Row(
          children: [
            for (final (i, (id, icono, nombre)) in const [
              ('arriba', Icons.arrow_upward_rounded, 'Sube'),
              ('abajo', Icons.arrow_downward_rounded, 'Baja'),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: TarjetaJuego(
                  claveAccion: Key('diafragma-$id'),
                  borde: _bordeOpcion(p, id, const Color(0xFFE76F6F)),
                  onTap: p.hecho ? null : () => _elegir(id),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icono, size: 30),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Texto(
                            nombre,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Difícil: los aparatos.

  Widget _aparato(PartidaSangre p, double ancho) {
    final paso = p.paso;
    final lado = math.min(ancho * .5, 200.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: lado,
            height: lado,
            child: CustomPaint(
              painter: PintorParada(
                lugar: paso.lugar,
                vejiga: paso.lugar == 'rinon' ? 1 : 0,
              ),
            ),
          ),
        ),
        Texto(
          _nombresLugar[paso.lugar]!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 0,
          alignment: WrapAlignment.center,
          children: [
            for (final a in p.nivel.aparatos)
              SizedBox(
                width: (math.min(ancho, 560) - 8) / 2,
                child: TarjetaJuego(
                  claveAccion: Key('aparato-${a.id}'),
                  borde: _bordeOpcion(p, a.id, const Color(0xFFD6CFC0)),
                  onTap: p.hecho ? null : () => _elegir(a.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Texto(
                      a.nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // Preguntas.

  List<Opcion> _barajadas(PasoSangre paso) =>
      _orden[paso.id] ??= BarajadorOpciones.barajarConRespuesta(
        clave: 'sangre-${paso.id}',
        opciones: paso.opciones,
        idDe: (o) => o.id,
        respuestaCorrecta: paso.respuesta,
      );

  Widget _pregunta(PartidaSangre p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final o in _barajadas(p.paso))
        TarjetaJuego(
          claveAccion: Key('opcion-${o.id}'),
          borde: _bordeOpcion(p, o.id, const Color(0xFFD6CFC0)),
          onTap: p.hecho ? null : () => _elegir(o.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Texto(
              o.nombre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
    ],
  );
}

class _PintorGlobulo extends CustomPainter {
  const _PintorGlobulo({required this.oxigeno});

  final double oxigeno;

  @override
  void paint(Canvas canvas, Size size) => globuloRojo(
    canvas,
    size.center(Offset.zero),
    size.width * .42,
    colorSangre(oxigeno),
  );

  @override
  bool shouldRepaint(_PintorGlobulo old) => old.oxigeno != oxigeno;
}
