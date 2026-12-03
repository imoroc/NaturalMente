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

  /// Veces que ha crecido el tallo o se han contado burbujas: reinicia la
  /// animación.
  int _crecidas = 0;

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
      _elegida = null;
      _crecidas = 0;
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
          _elegida = null;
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
            'colocar' => _colocar(p),
            'medir' => _medir(p),
            'color' => _color(p),
            'camino' => _camino(p, ancho),
            'elodea' => _elodea(p),
            'fabricar' || 'productos' => _hoja(p),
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

  // Fácil.

  Widget _colocar(PartidaOscuras p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: _escena(PintorCuarto(sitios: p.sitios, seleccionada: _elegida)),
      ),
      const SizedBox(height: 12),
      for (final m in macetasLuz)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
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
              for (final sitio in sitiosLuz)
                ChoiceChip(
                  key: Key('maceta-$m-$sitio'),
                  avatar: Icon(
                    sitio == 'ventana'
                        ? Icons.wb_sunny_rounded
                        : Icons.door_back_door_rounded,
                    size: 18,
                  ),
                  label: Texto(sitio == 'ventana' ? 'Ventana' : 'Armario'),
                  selected: p.sitios[m] == sitio,
                  onSelected: (_) => _cambiar(() {
                    _elegida = m;
                    p.colocar(m, sitio);
                  }),
                ),
            ],
          ),
        ),
      const SizedBox(height: 4),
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

  /// Las dos plantas ordenadas: primero la de la ventana.
  List<(String, String, double, double)> _plantas(
    PartidaOscuras p, {
    double? avance,
  }) {
    final medir = p.nivel.retos.firstWhere((r) => r.tipo == 'medir');
    final t = avance ?? (p.reto.tipo == 'medir' ? p.dia / medir.dias : 1.0);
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

  Widget _medir(PartidaOscuras p) {
    final reto = p.reto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _banco(p),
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
                onChanged: p.hecho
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
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final sitio in sitiosLuz)
              OutlinedButton.icon(
                key: Key('alta-${p.macetaEn(sitio)}'),
                onPressed: p.diasCumplidos
                    ? () => _evaluar((p) => p.elegirAlta(p.macetaEn(sitio)))
                    : null,
                icon: const Icon(Icons.straighten_rounded),
                label: Texto('Maceta ${p.macetaEn(sitio).toUpperCase()}'),
              ),
          ],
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

  Widget _dibujoPregunta(PartidaOscuras p) {
    final escena = p.reto.escena;
    switch (escena) {
      case 'macetas':
        return _banco(p);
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
              child: Texto(
                o.nombre,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: activas ? null : const Color(0xFF94A3B8),
                ),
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

  Widget _camino(PartidaOscuras p, double ancho) {
    final caja = p.reto.caja!;
    final dibujo = _dibujoDe(caja);
    final rapido = MediaQuery.disableAnimationsOf(context);
    final alto = math.min(ancho * 1.05, 380.0);
    final camino = p.tallo ? caminoDelTallo(caja).camino : const <(int, int)>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, c) {
              final tamano = Size(c.maxWidth, alto);
              final g = GeometriaCaja(caja.columnas, caja.filas, tamano);
              return Stack(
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
                            onTap: () => _cambiar(
                              () => p.elegirHueco(tabique.fila, col),
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _boton(
          clave: const Key('luz-probar'),
          texto: 'Pasan los días',
          icono: Icons.wb_sunny_rounded,
          onPressed: p.huecosElegidos && !p.tallo
              ? () {
                  _crecidas++;
                  _evaluar((p) => p.probarCamino());
                }
              : null,
        ),
      ],
    );
  }

  // Difícil.

  Widget _elodea(PartidaOscuras p) {
    final reto = p.reto;
    final rapido = MediaQuery.disableAnimationsOf(context);
    final distancias = reto.burbujas.keys.toList()..sort();
    final ultima = p.medidas[p.distancia];
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            key: ValueKey('burbujas-$_crecidas'),
            tween: Tween(begin: 0, end: _crecidas == 0 ? 0 : 1),
            duration: Duration(milliseconds: rapido ? 0 : 2200),
            builder: (context, v, _) => _escena(
              PintorElodea(
                distancia: p.distancia,
                fase: v * 3 % 1,
                cuantas: v > 0 && v < 1 || rapido
                    ? ((reto.burbujas[p.distancia] ?? 0) / 3).round()
                    : 0,
              ),
              aspecto: .6,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final d in distancias)
              ChoiceChip(
                key: Key('lampara-$d'),
                avatar: const Icon(Icons.lightbulb_rounded, size: 16),
                label: Text('$d cm'),
                selected: p.distancia == d,
                onSelected: (_) => _cambiar(() => p.moverLampara(d)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _boton(
          clave: const Key('contar'),
          texto: 'Contar burbujas un minuto',
          icono: Icons.timer_rounded,
          onPressed: p.hecho
              ? null
              : () => _cambiar(() {
                  p.contar();
                  _crecidas++;
                }),
        ),
        if (ultima != null) ...[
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
        _opciones(p, activas: p.medidasSuficientes),
      ],
    );
  }

  Widget _graficaBurbujas(
    List<int> distancias,
    Map<int, int> medidas,
    ColoresNaturales colores,
  ) {
    const alto = 110.0;
    final maximo = 40;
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
                          Text('$d cm', style: const TextStyle(fontSize: 12)),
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

  Widget _hoja(PartidaOscuras p) {
    final reto = p.reto;
    final fabricar = reto.tipo == 'fabricar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: _escena(
            PintorHojaFabrica(encendida: !fabricar || p.fabricado),
            aspecto: .6,
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          fabricar ? 'Entra en la hoja' : 'Sale de la hoja',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final i in reto.ingredientes)
              FilterChip(
                key: Key('${fabricar ? 'ingrediente' : 'producto'}-${i.id}'),
                avatar: Icon(
                  _iconoIngrediente(i.id),
                  size: 18,
                  color: _colorIngrediente(i.id),
                ),
                label: Texto(i.nombre),
                selected: p.metidos.contains(i.id),
                onSelected: (_) => _cambiar(() => p.alternar(i.id)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _boton(
          clave: Key(fabricar ? 'fabricar' : 'comprobar-productos'),
          texto: fabricar ? 'Fabricar' : 'Comprobar',
          icono: fabricar ? Icons.factory_rounded : Icons.check_rounded,
          onPressed: p.metidos.isEmpty
              ? null
              : () => _evaluar((p) => p.probarHoja()),
        ),
      ],
    );
  }
}
