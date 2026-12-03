import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/reglas/oscuras.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_oscuras.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

IconData _iconoIngrediente(String id) => switch (id) {
  'tierra' => Icons.terrain_rounded,
  'luz' => Icons.wb_sunny_rounded,
  'azucar' => Icons.view_in_ar_rounded,
  'agua' => Icons.water_drop_rounded,
  'co2' => Icons.air_rounded,
  'oxigeno' => Icons.bubble_chart_rounded,
  _ => Icons.circle_outlined,
};

Color _colorIngrediente(String id) => switch (id) {
  'tierra' => const Color(0xFF8B5A2B),
  'luz' => const Color(0xFFEAB308),
  'azucar' => const Color(0xFFDB2777),
  'agua' => const Color(0xFF2563EB),
  'co2' => const Color(0xFF64748B),
  'oxigeno' => const Color(0xFF0EA5E9),
  _ => const Color(0xFF475569),
};

CajaDibujo _dibujoDe(CajaLuz caja) => CajaDibujo(
  columnas: caja.columnas,
  filas: caja.filas,
  tabiques: [for (final t in caja.tabiques) (t.fila, t.huecos)],
  lado: caja.lado,
  salida: caja.salida,
);

/// «El laboratorio de la luz»: experimentos con plantas y luz. En Fácil se
/// comparan dos macetas, en Medio se predice el camino del tallo en una caja
/// laberinto y en Difícil se cuentan las burbujas de una planta de agua y se
/// mira por dentro la hoja.
class OscurasPage extends StatefulWidget {
  const OscurasPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<OscurasPage> createState() => _OscurasPageState();
}

class _OscurasPageState extends State<OscurasPage>
    with FeedbackAcierto<OscurasPage> {
  PartidaOscuras? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// La maceta que se acaba de tocar en el cuarto, para marcarla.
  String? _elegida;

  /// Si se ha tocado la regadera: la próxima maceta que se toque se riega.
  bool _regando = false;

  /// Veces que ha crecido el tallo o se ha empezado a contar: reinicia la
  /// animación.
  int _crecidas = 0;

  /// El camino que dibuja el dedo en la caja y si atravesaba el cartón.
  List<Offset> _trazo = const [];
  bool _trazoMalo = false;

  /// Si están saliendo burbujas para contar, y cuáles se han tocado ya.
  bool _contando = false;
  final Set<int> _tocadas = {};

  /// La ficha que se ha tocado en la fábrica de la hoja.
  String? _ficha;

  final Map<String, List<OpcionLuz>> _orden = {};

  Oscuras get _oscuras => widget.actividad.oscuras!;

  List<OpcionLuz> _barajadas(RetoOscuras reto) =>
      _orden[reto.id] ??= BarajadorOpciones.barajarConRespuesta(
        clave: 'luz-${reto.id}',
        opciones: reto.opciones,
        idDe: (o) => o.id,
        respuestaCorrecta: reto.respuesta,
      );

  void _empezar(NivelOscuras nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaOscuras(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      _crecidas = 0;
      _orden.clear();
      _limpiar();
    });
  }

  /// Olvida lo que se estaba tocando en el reto actual.
  void _limpiar() {
    _elegida = null;
    _regando = false;
    _trazo = const [];
    _trazoMalo = false;
    _contando = false;
    _tocadas.clear();
    _ficha = null;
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

  /// Evalúa algo y muestra el resultado.
  void _evaluar(Resultado? Function(PartidaOscuras p) accion) {
    final p = _partida!;
    if (p.hecho || !iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() => r = accion(p));
    if (r == null) {
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(r!.acierto);
    if (!r!.acierto) {
      terminarIntentoConPista();
      context.sonidoPista();
      return;
    }
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    if (p.hecho) {
      confirmarPaso(
        alContinuar: () {
          p.siguiente();
          _limpiar();
        },
      );
    } else {
      confirmarPaso(alContinuar: () {}, conservarTablero: true);
    }
  }

  void _cambiar(VoidCallback cambio, {bool sonido = true}) {
    final p = _partida!;
    if (p.hecho || pasoBloqueado) return;
    if (sonido) context.sonidoSeleccion();
    setState(cambio);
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
        _oscuras.niveles,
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
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: p == null
                      ? _selector()
                      : _juego(p, math.min(constraints.maxWidth - 32, 640)),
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
          for (final (i, nivel) in _oscuras.niveles.indexed) ...[
            Builder(
              builder: (context) {
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                final cromos = Progreso.fichasDeNivel(
                  widget.actividad.id,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFFF59E0B),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFFB45309),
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
                        Row(
                          children: [
                            if (cromos.isNotEmpty)
                              ExcludeSemantics(
                                child: MiniaturaOscuras(
                                  cromo: cromos.first,
                                  alto: 54,
                                ),
                              ),
                            const SizedBox(width: 10),
                            Expanded(child: Texto(nivel.resumen)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final fichaId in cromos)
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

  Widget _juego(PartidaOscuras p, double ancho) {
    final nivel = p.nivel;
    final reto = p.reto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('luz-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('luz-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Pasos del experimento'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.resultado?.frase ?? reto.pregunta,
            gesto: p.resultado?.gesto ?? 'pensando',
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey('reto-${reto.id}'),
          child: switch (reto.tipo) {
            'hipotesis' => _hipotesis(p),
            'colocar' => _colocar(p),
            'medir' => _medir(p),
            'color' => _color(p),
            'camino' => _camino(p, ancho),
            'elodea' => _elodea(p),
            'fotosintesis' => _fabrica(p),
            _ => _pregunta(p),
          },
        ),
      ],
    );
  }

  Widget _escena(CustomPainter pintor, {double aspecto = .75}) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: AspectRatio(
      aspectRatio: 1 / aspecto,
      child: CustomPaint(painter: pintor),
    ),
  );

  Widget _boton({
    required Key clave,
    required String texto,
    required IconData icono,
    required VoidCallback? onPressed,
  }) => Center(
    child: FilledButton.icon(
      key: clave,
      onPressed: onPressed,
      icon: Icon(icono),
      label: Texto(texto),
    ),
  );

  Widget _tarjetaFicha({
    required IconData icono,
    required Color color,
    required String texto,
    bool elegida = false,
  }) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colores.superficie(
          elegida ? const Color(0xFFFEF3C7) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colores.borde(
            elegida ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
          width: elegida ? 3 : 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, color: colores.contenido(color), size: 22),
          const SizedBox(width: 6),
          Flexible(
            child: Texto(
              texto,
              maxLines: 2,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  // Fácil.

  Widget _hipotesis(PartidaOscuras p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: _escena(const PintorCuarto(sitios: {'a': 'armario', 'b': null})),
      ),
      const SizedBox(height: 12),
      for (final o in p.reto.opciones)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TarjetaJuego(
            claveAccion: Key('hipotesis-${o.id}'),
            borde: const Color(0xFFD6CFC0),
            onTap: () => _cambiar(() {
              p.predecir(o.id);
              _limpiar();
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(switch (o.id) {
                    'mas' => Icons.north_rounded,
                    'menos' => Icons.south_rounded,
                    _ => Icons.drag_handle_rounded,
                  }, color: const Color(0xFFB45309)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Texto(
                      o.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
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

  void _tocarMaceta(PartidaOscuras p, String m) => _cambiar(() {
    if (_regando) {
      p.regar(m);
      _regando = false;
    } else {
      _elegida = _elegida == m ? null : m;
    }
  });

  void _tocarSitio(PartidaOscuras p, String sitio) {
    final m = _elegida;
    if (m == null) return;
    _cambiar(() {
      p.colocar(m, sitio);
      _elegida = null;
    });
  }

  Widget _colocar(PartidaOscuras p) {
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 100 / 75,
            child: LayoutBuilder(
              builder: (context, c) {
                final s = c.maxWidth / 100;
                Rect escalar(Rect r) => Rect.fromLTWH(
                  r.left * s,
                  r.top * s,
                  r.width * s,
                  r.height * s,
                );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          painter: PintorCuarto(
                            sitios: p.sitios,
                            seleccionada: _elegida,
                            regadas: p.regadas,
                          ),
                        ),
                      ),
                    ),
                    for (final (sitio, zona) in const [
                      ('ventana', Rect.fromLTWH(0, 0, 48, 75)),
                      ('armario', Rect.fromLTWH(56, 0, 44, 75)),
                    ])
                      Positioned.fromRect(
                        rect: escalar(zona),
                        child: DragTarget<String>(
                          onWillAcceptWithDetails: (d) =>
                              d.data.startsWith('maceta:'),
                          onAcceptWithDetails: (d) => _cambiar(() {
                            p.colocar(d.data.substring(7), sitio);
                            _elegida = null;
                          }),
                          builder: (context, encima, _) => Semantics(
                            button: true,
                            label: context.traducir(
                              sitio == 'ventana' ? 'Ventana' : 'Armario',
                            ),
                            child: GestureDetector(
                              key: Key('sitio-$sitio'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _tocarSitio(p, sitio),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: encima.isNotEmpty || _elegida != null
                                      ? Border.all(
                                          color: const Color(0xCCF59E0B),
                                          width: 3,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    for (final m in macetasLuz)
                      Builder(
                        builder: (context) {
                          final base = baseMacetaCuarto(
                            m,
                            p.sitios[m],
                            p.sitios,
                          );
                          final zona = escalar(
                            Rect.fromCenter(
                              center: base.translate(0, -8),
                              width: 18,
                              height: 22,
                            ),
                          );
                          final sitio = p.sitios[m];
                          return Positioned.fromRect(
                            rect: zona,
                            child: DragTarget<String>(
                              onWillAcceptWithDetails: (d) =>
                                  d.data == 'regadera',
                              onAcceptWithDetails: (_) =>
                                  _cambiar(() => p.regar(m)),
                              builder: (context, encima, _) => Semantics(
                                button: true,
                                selected: _elegida == m,
                                label: context.traducir(
                                  'Maceta ${m.toUpperCase()}',
                                ),
                                value: [
                                  if (sitio != null)
                                    context.traducir(
                                      sitio == 'ventana'
                                          ? 'Ventana'
                                          : 'Armario',
                                    ),
                                  if (p.regadas.contains(m))
                                    context.traducir('Regada'),
                                ].join(', '),
                                child: Draggable<String>(
                                  data: 'maceta:$m',
                                  feedback: _arrastrada(
                                    Icons.local_florist_rounded,
                                    m.toUpperCase(),
                                  ),
                                  childWhenDragging: const SizedBox.shrink(),
                                  child: GestureDetector(
                                    key: Key('maceta-$m'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _tocarMaceta(p, m),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: encima.isNotEmpty
                                            ? Border.all(
                                                color: const Color(0xFF38BDF8),
                                                width: 3,
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Semantics(
            button: true,
            selected: _regando,
            label: context.traducir('Regadera'),
            child: Draggable<String>(
              data: 'regadera',
              feedback: _arrastrada(Icons.water_drop_rounded, null),
              child: GestureDetector(
                key: const Key('regadera'),
                onTap: () => _cambiar(() {
                  _regando = !_regando;
                  _elegida = null;
                }),
                child: ExcludeSemantics(
                  child: _tarjetaFicha(
                    icono: Icons.water_drop_rounded,
                    color: const Color(0xFF0284C7),
                    texto: 'Regadera',
                    elegida: _regando,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Texto(
          'Agua: ${p.regadas.length} de ${macetasLuz.length}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: colores.contenido(const Color(0xFF0369A1)),
          ),
        ),
        const SizedBox(height: 10),
        _boton(
          clave: const Key('luz-empezar'),
          texto: 'Empezar',
          icono: Icons.science_rounded,
          onPressed: p.colocadas
              ? () => _evaluar((p) => p.empezarExperimento())
              : null,
        ),
      ],
    );
  }

  Widget _arrastrada(IconData icono, String? letra) => Material(
    color: Colors.transparent,
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .92),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF59E0B), width: 3),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icono, color: const Color(0xFF15803D), size: 30),
          if (letra != null)
            Positioned(
              right: 8,
              bottom: 4,
              child: Text(
                letra,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
        ],
      ),
    ),
  );

  /// Las dos plantas ordenadas: primero la de la ventana.
  List<(String, String, double, double)> _plantas(PartidaOscuras p) {
    final medir = p.nivel.retos.firstWhere((r) => r.tipo == 'medir');
    final t = p.reto.tipo == 'medir' ? p.dia / medir.dias : 1.0;
    return [
      for (final sitio in sitiosLuz)
        (
          p.macetaEn(sitio).toUpperCase(),
          sitio,
          p.alturaDe(p.macetaEn(sitio)),
          sitio == 'armario' ? math.min(1.0, t * 1.4) : 0.0,
        ),
    ];
  }

  Widget _banco(PartidaOscuras p) =>
      ExcludeSemantics(child: _escena(PintorBanco(plantas: _plantas(p))));

  void _marcarEn(PartidaOscuras p, Offset punto, Size tamano) {
    final sitio = punto.dx < tamano.width / 2 ? sitiosLuz[0] : sitiosLuz[1];
    final cm = PintorBanco.cmEn(punto.dy, tamano.height).round();
    _cambiar(() => p.moverMarca(p.macetaEn(sitio), cm), sonido: false);
  }

  Widget _medir(PartidaOscuras p) {
    final reto = p.reto;
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 100 / 75,
            child: LayoutBuilder(
              builder: (context, c) {
                final tamano = Size(c.maxWidth, c.maxHeight);
                return GestureDetector(
                  onTapDown: p.diasCumplidos
                      ? (d) => _marcarEn(p, d.localPosition, tamano)
                      : null,
                  onVerticalDragUpdate: p.diasCumplidos
                      ? (d) => _marcarEn(p, d.localPosition, tamano)
                      : null,
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: tamano,
                      painter: PintorBanco(
                        plantas: _plantas(p),
                        marcas: p.diasCumplidos
                            ? [
                                for (final sitio in sitiosLuz)
                                  (
                                    p.marcas[p.macetaEn(sitio)]!,
                                    p.anotadas.containsKey(p.macetaEn(sitio)),
                                  ),
                              ]
                            : const [],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Texto(
          'Día ${p.dia} de ${reto.dias}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                key: const Key('dias-slider'),
                value: p.dia.toDouble(),
                max: reto.dias.toDouble(),
                divisions: reto.dias,
                label: '${p.dia}',
                semanticFormatterCallback: (v) =>
                    context.traducir('Día ${v.round()} de ${reto.dias}'),
                onChanged: p.hecho || p.diasCumplidos
                    ? null
                    : (v) =>
                          _cambiar(() => p.pasarDias(v.round()), sonido: false),
              ),
            ),
            IconButton.filledTonal(
              key: const Key('dia-mas'),
              tooltip: context.traducir('Un día más'),
              onPressed: p.dia < reto.dias
                  ? () => _cambiar(() => p.pasarDias(p.dia + 1))
                  : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (p.diasCumplidos)
          for (final sitio in sitiosLuz)
            Builder(
              builder: (context) {
                final m = p.macetaEn(sitio);
                final anotada = p.anotadas[m];
                final marca = p.marcas[m]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Texto(
                        'Maceta ${m.toUpperCase()}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      if (anotada != null)
                        Texto(
                          '✓ $anotada cm',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: colores.contenido(const Color(0xFF15803D)),
                          ),
                        )
                      else ...[
                        IconButton.outlined(
                          key: Key('medida-$m-menos'),
                          tooltip: context.traducir('Bajar la marca'),
                          onPressed: marca > 0
                              ? () => _cambiar(() => p.moverMarca(m, marca - 1))
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        SizedBox(
                          width: 68,
                          child: Text(
                            '$marca cm',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        IconButton.outlined(
                          key: Key('medida-$m-mas'),
                          tooltip: context.traducir('Subir la marca'),
                          onPressed: marca < p.largoRegla
                              ? () => _cambiar(() => p.moverMarca(m, marca + 1))
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                        FilledButton.tonalIcon(
                          key: Key('anotar-$m'),
                          onPressed: () => _evaluar((p) => p.anotar(m)),
                          icon: const Icon(Icons.edit_note_rounded),
                          label: const Texto('Anotar'),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
      ],
    );
  }

  Widget _color(PartidaOscuras p) {
    final reto = p.reto;
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _banco(p),
        const SizedBox(height: 12),
        for (final sitio in sitiosLuz)
          Builder(
            builder: (context) {
              final m = p.macetaEn(sitio);
              final bien = p.colores[m];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Texto(
                      'Maceta ${m.toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    for (final c in reto.colores)
                      Semantics(
                        button: true,
                        selected: bien == c.id,
                        label: context.traducir(c.nombre),
                        child: InkWell(
                          key: Key('color-$m-${c.id}'),
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => _evaluar((p) => p.elegirColor(m, c.id)),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Color(c.color),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: bien == c.id
                                    ? EstilosJuego.acierto
                                    : colores.borde(const Color(0xFFCBD5E1)),
                                width: bien == c.id ? 4 : 2,
                              ),
                            ),
                            child: bien == c.id
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // Preguntas.

  Widget _animada(
    double fin,
    Widget Function(double v) dibujo, {
    double inicio = 0,
  }) {
    final rapido = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: inicio, end: fin),
      duration: Duration(milliseconds: rapido ? 0 : 1200),
      curve: Curves.easeInOut,
      builder: (context, v, _) => dibujo(v),
    );
  }

  Widget _dibujoPregunta(PartidaOscuras p) {
    final reto = p.reto;
    final escena = reto.escena;
    switch (escena) {
      case 'macetas':
        return _banco(p);
      case 'recuperar':
        return ExcludeSemantics(
          child: _animada(
            p.hecho ? 0 : 1,
            inicio: 1,
            (v) => _escena(PintorVentana(palidez: v)),
          ),
        );
      case 'girar':
        return ExcludeSemantics(
          child: _animada(
            p.hecho ? -1 : 1,
            inicio: 1,
            (v) => _escena(PintorVentana(curva: v, girada: true)),
          ),
        );
      case 'grafica':
        final elodea = p.nivel.retos.firstWhere((r) => r.tipo == 'elodea');
        final distancias = elodea.burbujas.keys.toList()..sort();
        return _graficaBurbujas(
          distancias,
          p.medidas,
          context.coloresNaturales,
          buscada: p.hecho ? null : reto.distancia,
        );
      case 'caja' || 'caja-cerrada':
        final caja = p.nivel.retos
            .where((r) => r.caja != null)
            .lastOrNull
            ?.caja;
        if (caja == null) return const SizedBox.shrink();
        final cerrada = escena == 'caja-cerrada';
        return ExcludeSemantics(
          child: SizedBox(
            height: 220,
            child: CustomPaint(
              painter: PintorCaja(
                caja: _dibujoDe(caja),
                camino: cerrada ? const [] : caminoDelTallo(caja).camino,
                t: cerrada ? (p.hecho ? 1 : 0) : 1,
                cerrada: cerrada,
              ),
            ),
          ),
        );
      case 'elodea' || 'elodea-apagada':
        return ExcludeSemantics(
          child: _escena(
            PintorElodea(
              distancia: 20,
              encendida: escena == 'elodea',
              fase: .4,
              cuantas: escena == 'elodea' ? 8 : 0,
            ),
            aspecto: .6,
          ),
        );
      default:
        return ExcludeSemantics(
          child: _escena(const PintorHojaFabrica(encendida: true), aspecto: .6),
        );
    }
  }

  Widget? _dibujoOpcion(String? dibujo) {
    final curva = switch (dibujo) {
      'fuera' => -1.0,
      'dentro' => 1.0,
      'recta' => 0.0,
      _ => null,
    };
    if (curva == null) return null;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 72,
          height: 54,
          child: CustomPaint(painter: PintorVentana(curva: curva, solo: true)),
        ),
      ),
    );
  }

  Widget _opciones(PartidaOscuras p, {bool activas = true}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final o in _barajadas(p.reto))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TarjetaJuego(
            claveAccion: Key('opcion-${o.id}'),
            borde: const Color(0xFFD6CFC0),
            onTap: activas ? () => _evaluar((p) => p.responder(o.id)) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  if (_dibujoOpcion(o.dibujo) case final dibujo?) ...[
                    dibujo,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Texto(
                      o.nombre,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: activas ? null : const Color(0xFF94A3B8),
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

  Widget _pregunta(PartidaOscuras p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [_dibujoPregunta(p), const SizedBox(height: 12), _opciones(p)],
  );

  // Medio.

  /// Las casillas por las que pasa el dedo, sin saltos ni diagonales: si el
  /// dedo sube en diagonal, primero va de lado y luego sube.
  List<(int, int)> _casillas(List<Offset> puntos, GeometriaCaja g) {
    final celdas = <(int, int)>[];
    for (final punto in puntos) {
      final f = ((g.caja.bottom - punto.dy) / g.celda).floor().clamp(
        0,
        g.filas - 1,
      );
      final c = ((punto.dx - g.caja.left) / g.celda).floor().clamp(
        0,
        g.columnas - 1,
      );
      if (celdas.isEmpty) {
        celdas.add((f, c));
        continue;
      }
      var (f0, c0) = celdas.last;
      while (c0 != c) {
        c0 += c > c0 ? 1 : -1;
        celdas.add((f0, c0));
      }
      while (f0 != f) {
        f0 += f > f0 ? 1 : -1;
        celdas.add((f0, c0));
      }
    }
    return celdas;
  }

  Widget _camino(PartidaOscuras p, double ancho) {
    final caja = p.reto.caja!;
    final dibujo = _dibujoDe(caja);
    final rapido = MediaQuery.disableAnimationsOf(context);
    final alto = math.min(ancho * 1.05, 380.0);
    final camino = p.tallo ? caminoDelTallo(caja).camino : const <(int, int)>[];
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, c) {
              final tamano = Size(c.maxWidth, alto);
              final g = GeometriaCaja(caja.columnas, caja.filas, tamano);
              return GestureDetector(
                onPanStart: p.hecho
                    ? null
                    : (d) => setState(() {
                        _trazo = [d.localPosition];
                        _trazoMalo = false;
                      }),
                onPanUpdate: p.hecho
                    ? null
                    : (d) =>
                          setState(() => _trazo = [..._trazo, d.localPosition]),
                onPanEnd: p.hecho
                    ? null
                    : (_) {
                        final celdas = _casillas(_trazo, g);
                        _cambiar(() {
                          _trazoMalo = !p.trazar(celdas);
                          if (_trazoMalo) _trazo = const [];
                        });
                      },
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('tallo-$_crecidas'),
                        tween: Tween(begin: p.tallo && !rapido ? 0 : 1, end: 1),
                        duration: Duration(milliseconds: rapido ? 0 : 1100),
                        curve: Curves.easeInOut,
                        builder: (context, t, _) => CustomPaint(
                          painter: PintorCaja(
                            caja: dibujo,
                            elegidos: p.huecos,
                            camino: camino,
                            t: t,
                            trazo: p.tallo ? const [] : _trazo,
                          ),
                        ),
                      ),
                    ),
                    for (final tabique in caja.tabiques)
                      for (final col in tabique.huecos)
                        Positioned.fromRect(
                          rect: g.hueco(tabique.fila, col).inflate(6),
                          child: Semantics(
                            button: true,
                            selected: p.huecos[tabique.fila] == col,
                            label: context.traducir(
                              'Hueco ${col + 1} del tabique ${tabique.fila + 1}',
                            ),
                            child: GestureDetector(
                              key: Key('hueco-${tabique.fila}-$col'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _cambiar(() {
                                p.elegirHueco(tabique.fila, col);
                                _trazo = const [];
                                _trazoMalo = false;
                              }),
                            ),
                          ),
                        ),
                  ],
                ),
              );
            },
          ),
        ),
        if (_trazoMalo) ...[
          const SizedBox(height: 6),
          Texto(
            '¡Por ahí hay cartón! El tallo solo pasa por los huecos.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: colores.contenido(const Color(0xFFB45309)),
            ),
          ),
        ],
        const SizedBox(height: 10),
        _boton(
          clave: const Key('luz-probar'),
          texto: 'Pasan los días',
          icono: Icons.wb_sunny_rounded,
          onPressed: p.huecosElegidos && !p.tallo
              ? () {
                  _crecidas++;
                  _trazo = const [];
                  _evaluar((p) => p.probarCamino());
                }
              : null,
        ),
      ],
    );
  }

  // Difícil.

  /// Las burbujas que ya han salido en el conteo, según el avance [v].
  int _salidas(double v, int total) =>
      MediaQuery.disableAnimationsOf(context) ? total : (v * total).ceil();

  void _tocarBurbuja(PartidaOscuras p, int i, int total) => _cambiar(() {
    _tocadas.add(i);
    if (_tocadas.length >= total) {
      p.anotarBurbujas();
      _contando = false;
    }
  });

  Widget _elodea(PartidaOscuras p) {
    final reto = p.reto;
    final rapido = MediaQuery.disableAnimationsOf(context);
    final distancias = reto.burbujas.keys.toList()..sort();
    final ultima = p.medidas[p.distancia];
    final colores = context.coloresNaturales;
    final total = p.burbujasAhora;
    return TweenAnimationBuilder<double>(
      key: ValueKey('burbujas-$_crecidas'),
      tween: Tween(begin: 0, end: _contando ? 1 : 0),
      duration: Duration(milliseconds: rapido ? 0 : 350 * total),
      builder: (context, v, _) {
        final salidas = _contando ? _salidas(v, total) : 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: _escena(
                PintorElodea(
                  distancia: p.distancia,
                  fase: v * 6 % 1,
                  cuantas: _contando && v < 1 ? math.min(4, total) : 0,
                ),
                aspecto: .6,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final d in reto.medibles)
                  ChoiceChip(
                    key: Key('lampara-$d'),
                    avatar: Icon(
                      p.medidas.containsKey(d)
                          ? Icons.check_circle_rounded
                          : Icons.lightbulb_rounded,
                      size: 16,
                    ),
                    label: Text('$d cm'),
                    selected: p.distancia == d,
                    onSelected: _contando
                        ? null
                        : (_) => _cambiar(() => p.moverLampara(d)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_contando)
              _tubo(p, salidas, total, colores)
            else
              _boton(
                clave: const Key('contar'),
                texto: 'Contar burbujas un minuto',
                icono: Icons.timer_rounded,
                onPressed: p.hecho
                    ? null
                    : () => _cambiar(() {
                        _tocadas.clear();
                        _contando = true;
                        _crecidas++;
                      }),
              ),
            if (ultima != null && !_contando) ...[
              const SizedBox(height: 6),
              Texto(
                'A ${p.distancia} cm: $ultima burbujas en un minuto',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
            const SizedBox(height: 10),
            _graficaBurbujas(distancias, p.medidas, colores),
            const SizedBox(height: 12),
            if (!p.medidasSuficientes)
              Texto(
                'Faltan ${reto.medidasMinimas - p.medidas.length} medidas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            _opciones(p, activas: p.medidasSuficientes && !_contando),
          ],
        );
      },
    );
  }

  /// El tubo donde se recogen las burbujas: se cuentan tocándolas.
  Widget _tubo(
    PartidaOscuras p,
    int salidas,
    int total,
    ColoresNaturales colores,
  ) {
    const porFila = 6;
    const lado = 44.0;
    final filas = (total / porFila).ceil().clamp(1, 4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          'Has contado ${_tocadas.length}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Container(
          height: filas * (lado + 8) + 12,
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFE0F2FE)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colores.borde(const Color(0xFF7DD3FC))),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final hueco = c.maxWidth / porFila;
              return Stack(
                children: [
                  for (var i = 0; i < salidas; i++)
                    if (!_tocadas.contains(i))
                      Positioned(
                        left:
                            (i % porFila) * hueco +
                            (hueco - lado) / 2 +
                            ((i * 7) % 5 - 2) * 2,
                        top: 6 + (i ~/ porFila) * (lado + 8),
                        width: lado,
                        height: lado,
                        child: Semantics(
                          button: true,
                          label: context.traducir('Burbuja'),
                          child: GestureDetector(
                            key: Key('burbuja-$i'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _tocarBurbuja(p, i, total),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: .7),
                                border: Border.all(
                                  color: const Color(0xFF0EA5E9),
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _graficaBurbujas(
    List<int> distancias,
    Map<int, int> medidas,
    ColoresNaturales colores, {
    int? buscada,
  }) {
    const alto = 110.0;
    final maximo = math.max(
      12,
      medidas.values.fold(0, (a, b) => math.max(a, b)),
    );
    return Semantics(
      label: [
        for (final d in distancias)
          if (medidas[d] != null) '$d cm: ${medidas[d]}',
      ].join(', '),
      child: ExcludeSemantics(
        child: Column(
          children: [
            Texto(
              'Burbujas en un minuto',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: alto + 48,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in distancias)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (medidas[d] != null)
                            Text(
                              '${medidas[d]}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          else if (d == buscada)
                            Text(
                              '?',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: colores.contenido(
                                  const Color(0xFFF97316),
                                ),
                              ),
                            ),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            height: alto * (medidas[d] ?? 0) / maximo,
                            decoration: BoxDecoration(
                              color: colores.contenido(const Color(0xFF0EA5E9)),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          Container(
                            height: 2,
                            color: colores.borde(const Color(0xFF94A3B8)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$d cm',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: d == buscada
                                  ? FontWeight.w900
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _llevar(String ingrediente, String ranura) {
    _ficha = null;
    _evaluar((p) => p.llevar(ingrediente, ranura));
  }

  Widget _ranura(PartidaOscuras p, RanuraLuz r) {
    final colores = context.coloresNaturales;
    final puesto = p.colocados[r.id];
    final entra = r.lado == 'entra';
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => puesto == null,
      onAcceptWithDetails: (d) => _llevar(d.data, r.id),
      builder: (context, encima, _) => Semantics(
        button: true,
        label: context.traducir(r.nombre),
        value: puesto == null
            ? null
            : context.traducir(
                p.reto.ingredientes.firstWhere((i) => i.id == puesto).nombre,
              ),
        child: InkWell(
          key: Key('ranura-${r.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: puesto == null && _ficha != null
              ? () => _llevar(_ficha!, r.id)
              : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colores.superficie(
                puesto != null
                    ? const Color(0xFFDCFCE7)
                    : encima.isNotEmpty || _ficha != null
                    ? const Color(0xFFFEF3C7)
                    : Colors.white,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colores.borde(
                  puesto != null
                      ? EstilosJuego.acierto
                      : const Color(0xFFCBD5E1),
                ),
                width: 2,
              ),
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    entra
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 18,
                    color: colores.contenido(const Color(0xFF64748B)),
                  ),
                  Texto(
                    r.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (puesto != null)
                    Icon(
                      _iconoIngrediente(puesto),
                      color: colores.contenido(_colorIngrediente(puesto)),
                      size: 28,
                    )
                  else
                    Icon(
                      Icons.help_outline_rounded,
                      size: 28,
                      color: colores.contenido(const Color(0xFFCBD5E1)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filaRanuras(PartidaOscuras p, String lado) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, r)
          in p.reto.ranuras.where((r) => r.lado == lado).indexed) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(child: _ranura(p, r)),
      ],
    ],
  );

  Widget _fabrica(PartidaOscuras p) {
    final reto = p.reto;
    final completa = p.colocados.length == reto.ranuras.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _filaRanuras(p, 'entra'),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: _escena(PintorHojaFabrica(encendida: completa), aspecto: .45),
        ),
        const SizedBox(height: 8),
        _filaRanuras(p, 'sale'),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final i in reto.ingredientes)
              if (!p.colocados.containsValue(i.id))
                Semantics(
                  button: true,
                  selected: _ficha == i.id,
                  label: context.traducir(i.nombre),
                  child: Draggable<String>(
                    data: i.id,
                    onDragStarted: () => setState(() => _ficha = null),
                    feedback: Material(
                      color: Colors.transparent,
                      child: _fichaDe(i),
                    ),
                    childWhenDragging: Opacity(opacity: .3, child: _fichaDe(i)),
                    child: GestureDetector(
                      key: Key('ficha-${i.id}'),
                      onTap: () =>
                          _cambiar(() => _ficha = _ficha == i.id ? null : i.id),
                      child: ExcludeSemantics(
                        child: _fichaDe(i, elegida: _ficha == i.id),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }

  Widget _fichaDe(IngredienteLuz i, {bool elegida = false}) => _tarjetaFicha(
    icono: _iconoIngrediente(i.id),
    color: _colorIngrediente(i.id),
    texto: i.nombre,
    elegida: elegida,
  );
}
