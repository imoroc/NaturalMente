import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';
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

  /// Cuenta las pruebas hechas, para que la cosa reaccione a cada una.
  int _reacciones = 0;
  final Map<String, List<Opcion>> _porques = {};

  Vivo get _vivo => widget.actividad.vivo!;
  bool get _sinMovimiento => MediaQuery.disableAnimationsOf(context);

  void _empezar(NivelVivo nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaVivo(vivo: _vivo, nivel: nivel);
      _porques
        ..clear()
        ..addAll({
          for (final cosa in nivel.cosas)
            if (cosa.porque case final porque?)
              cosa.id: BarajadorOpciones.barajarConRespuesta<Opcion>(
                clave: 'vivo-${cosa.id}-porque',
                opciones: porque.opciones,
                idDe: (o) => o.id,
                respuestaCorrecta: porque.respuesta,
              ),
        });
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

  /// Hacer una prueba no es una respuesta: solo descubre algo.
  void _probar(String prueba) {
    final p = _partida!;
    if (p.hecha(prueba) || pasoBloqueado) return;
    context.sonidoSeleccion();
    setState(() {
      p.probar(prueba);
      _reacciones++;
    });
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
      alContinuar: p.siguiente,
      // Tras decidir, en Medio aún falta el porqué: la cosa se queda.
      conservarTablero: !p.terminada,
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
    final cosa = p.cosaActual;
    final muestra = p.muestraActual;
    final instruccion = p.preguntandoPorque
        ? cosa!.porque!.enunciado
        : p.puedeDecidir
        ? (nivel.esReinos
              ? 'Ya tienes las pistas. ¿De qué reino es?'
              : 'Ya tienes las pistas. ¿Está vivo?')
        : nivel.intro;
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
            frase: p.resultado?.frase ?? instruccion,
            gesto: p.resultado?.gesto ?? 'pensando',
          ),
        ),
        const SizedBox(height: 12),
        if (cosa != null) ..._cosa(p, cosa, ancho),
        if (muestra != null) ..._muestra(p, muestra, ancho),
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

  /// La cosa o muestra en la mesa del detective; da un saltito con cada
  /// prueba.
  Widget _mesa(String id, String nombre, double ancho, String cuenta) {
    final tamano = math.min(ancho * .36, 150.0);
    return Container(
      key: ValueKey('mesa-$id'),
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
          TweenAnimationBuilder<double>(
            key: ValueKey('reaccion-$_reacciones'),
            tween: Tween(begin: _sinMovimiento ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 600),
            builder: (context, t, hijo) => Transform.translate(
              offset: Offset(0, -math.sin(t * math.pi) * 10),
              child: hijo,
            ),
            child: DibujoVivo(id: id, tamano: tamano),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  cuenta,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Texto(nombre, style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Fácil y Medio: pruebas y decisión ---

  static IconData _iconoPrueba(String prueba) => switch (prueba) {
    'comer' => Icons.restaurant_rounded,
    'reaccionar' => Icons.back_hand_rounded,
    'crecer' => Icons.hourglass_bottom_rounded,
    'celulas' => Icons.biotech_rounded,
    'microscopio' => Icons.biotech_rounded,
    _ => Icons.eco_rounded,
  };

  static String _preguntaPrueba(String prueba) => switch (prueba) {
    'comer' => '¿Se alimenta?',
    'reaccionar' => '¿Reacciona?',
    'crecer' => '¿Crece o tiene crías?',
    _ => '¿Tiene células?',
  };

  List<Widget> _cosa(PartidaVivo p, CosaVivo cosa, double ancho) {
    return [
      _mesa(
        cosa.id,
        cosa.nombre,
        ancho,
        'Caso ${p.indice + 1} de ${p.total}',
      ),
      const SizedBox(height: 12),
      Texto(
        'Cuaderno de pruebas',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 6),
      for (final prueba in p.pruebas)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _filaPrueba(
            prueba,
            p.hecha(prueba) ? cosa.resultados[prueba] : null,
          ),
        ),
      const SizedBox(height: 4),
      if (p.preguntandoPorque)
        ..._porque(p, cosa)
      else
        _decision(p),
    ];
  }

  Widget _filaPrueba(String prueba, ResultadoPrueba? resultado) {
    final hecha = resultado != null;
    final (icono, color) = switch (resultado?.valor) {
      'si' => (Icons.check_circle_rounded, EstilosJuego.acierto),
      'no' => (Icons.cancel_rounded, const Color(0xFF94A3B8)),
      'parece' => (Icons.help_rounded, const Color(0xFFF59E0B)),
      _ => (Icons.touch_app_rounded, const Color(0xFF0284C7)),
    };
    return Semantics(
      button: !hecha,
      label: context.traducir(_vivo.prueba(prueba).nombre),
      child: TarjetaJuego(
        claveAccion: Key('prueba-$prueba'),
        onTap: hecha ? null : () => _probar(prueba),
        borde: context.coloresNaturales.borde(
          hecha ? color : const Color(0xFF7DD3FC),
        ),
        fondo: context.coloresNaturales.superficie(
          hecha ? Colors.white : const Color(0xFFF0F9FF),
        ),
        radio: 16,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(
                _iconoPrueba(prueba),
                size: 28,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF0369A1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      hecha ? _preguntaPrueba(prueba) : _vivo.prueba(prueba).nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    if (hecha) Texto(resultado.frase),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                icono,
                size: 26,
                color: context.coloresNaturales.contenido(color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decision(PartidaVivo p) {
    final listo = p.puedeDecidir;
    Widget boton(bool vivo) => Expanded(
      child: FilledButton.icon(
        key: Key(vivo ? 'decision-vivo' : 'decision-no-vivo'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: vivo
              ? const Color(0xFF15803D)
              : const Color(0xFF57534E),
        ),
        onPressed: listo ? () => _evaluar((p) => p.decidir(vivo)) : null,
        icon: Icon(vivo ? Icons.favorite_rounded : Icons.block_rounded),
        label: Texto(vivo ? 'Está vivo' : 'No está vivo'),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!listo)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Texto(
              'Haz todas las pruebas para poder decidir.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Row(children: [boton(true), const SizedBox(width: 10), boton(false)]),
      ],
    );
  }

  List<Widget> _porque(PartidaVivo p, CosaVivo cosa) {
    final porque = cosa.porque!;
    return [
      Texto(
        porque.enunciado,
        key: ValueKey('porque-${cosa.id}'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      for (final opcion in _porques[cosa.id] ?? porque.opciones) ...[
        FilledButton.tonal(
          key: Key('porque-${opcion.id}'),
          style: EstilosJuego.respuesta,
          onPressed: () => _evaluar((p) => p.responderPorque(opcion.id)),
          child: Texto(opcion.nombre),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  // --- Difícil: microscopio y reinos ---

  List<Widget> _muestra(PartidaVivo p, MuestraVivo muestra, double ancho) {
    final microscopio = p.hecha('microscopio');
    final alimento = p.hecha('alimento');
    return [
      _mesa(
        muestra.id,
        muestra.nombre,
        ancho,
        'Muestra ${p.indice + 1} de ${p.total}',
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _observacion(
              clave: 'microscopio',
              titulo: 'Mirar al microscopio',
              hecha: microscopio,
              icono: Icons.biotech_rounded,
              resultado: microscopio
                  ? Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: CustomPaint(
                            key: const Key('vivo-microscopio'),
                            painter: _PintorMicroscopio(muestra),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _dato('Células', switch (muestra.celulas) {
                          'una' => 'Una',
                          'muchas' => 'Muchas',
                          _ => 'Ninguna',
                        }),
                        if (muestra.celulas != 'ninguna') ...[
                          _dato('Núcleo', muestra.nucleo ? 'Sí' : 'No'),
                          _dato(
                            'Cloroplastos',
                            muestra.cloroplastos ? 'Sí' : 'No',
                          ),
                        ],
                      ],
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _observacion(
              clave: 'alimento',
              titulo: 'Ver cómo se alimenta',
              hecha: alimento,
              icono: Icons.restaurant_rounded,
              resultado: alimento
                  ? Texto(
                      switch (muestra.alimento) {
                        'fabrica' => 'Fabrica su alimento con la luz.',
                        'come' => 'Se come a otros seres vivos.',
                        'absorbe' => 'Absorbe su alimento de lo que le rodea.',
                        _ => 'No se alimenta.',
                      },
                      key: const Key('vivo-alimento'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    )
                  : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (!p.puedeDecidir)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Texto(
            'Observa las dos cosas para poder clasificar.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      GridView.count(
        crossAxisCount: ancho < 420 ? 2 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: ancho < 420 ? 1.7 : 1.6,
        children: [
          for (final reino in p.nivel.reinos) _reino(p, reino),
        ],
      ),
    ];
  }

  Widget _dato(String nombre, String valor) => Padding(
    padding: const EdgeInsets.only(top: 2),
    // Cada parte se traduce por separado: «Núcleo: Sí».
    child: Text(
      '${context.traducir(nombre)}: ${context.traducir(valor)}',
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
  );

  Widget _observacion({
    required String clave,
    required String titulo,
    required bool hecha,
    required IconData icono,
    required Widget? resultado,
  }) {
    return TarjetaJuego(
      claveAccion: Key('observar-$clave'),
      onTap: hecha ? null : () => _probar(clave),
      borde: context.coloresNaturales.borde(
        hecha ? const Color(0xFF0284C7) : const Color(0xFF7DD3FC),
      ),
      fondo: context.coloresNaturales.superficie(
        hecha ? Colors.white : const Color(0xFFF0F9FF),
      ),
      radio: 16,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Icon(
              icono,
              size: 30,
              color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
            ),
            Texto(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            if (resultado != null) ...[const SizedBox(height: 6), resultado],
          ],
        ),
      ),
    );
  }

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
    final fallo =
        p.resultado?.acierto == false && p.ultimaEleccion == reino.id;
    return Semantics(
      button: true,
      enabled: p.puedeDecidir,
      label: context.traducir(reino.nombre),
      child: Opacity(
        opacity: p.puedeDecidir ? 1 : .55,
        child: TarjetaJuego(
          claveAccion: Key('reino-${reino.id}'),
          onTap: p.puedeDecidir
              ? () => _evaluar((p) => p.clasificar(reino.id))
              : null,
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
      ),
    );
  }
}

/// Lo que se ve al microscopio: ninguna célula (cristales), una sola
/// (con núcleo o, si es una bacteria, sin él) o muchas, con sus
/// cloroplastos si los tiene.
class _PintorMicroscopio extends CustomPainter {
  const _PintorMicroscopio(this.muestra);

  final MuestraVivo muestra;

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
    switch (muestra.celulas) {
      case 'ninguna':
        // Cubitos de cristal, sin nada dentro.
        for (final (x, y, l) in const [
          (.3, .35, .2),
          (.6, .55, .24),
          (.35, .68, .14),
          (.68, .28, .12),
        ]) {
          final r = Rect.fromCenter(
            center: Offset(w * x, w * y),
            width: w * l,
            height: w * l,
          );
          canvas.drawRect(r, Paint()..color = const Color(0xFFE0F2FE));
          canvas.drawRect(r, trazo);
        }
      case 'una':
        if (!muestra.nucleo) {
          // Bacterias: bastoncitos sin núcleo.
          for (final (x, y, giro) in const [
            (.5, .5, .3),
            (.3, .32, -.5),
            (.7, .7, .9),
          ]) {
            canvas.save();
            canvas.translate(w * x, w * y);
            canvas.rotate(giro);
            final r = RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: w * .3, height: w * .1),
              Radius.circular(w * .05),
            );
            canvas.drawRRect(r, Paint()..color = const Color(0xFFDDD6FE));
            canvas.drawRRect(r, trazo);
            canvas.restore();
          }
        } else {
          final celula = Rect.fromCenter(
            center: centro,
            width: w * .66,
            height: w * .48,
          );
          canvas.drawOval(celula, Paint()..color = const Color(0xFFE0F2FE));
          canvas.drawOval(celula, trazo);
          if (muestra.cloroplastos) {
            canvas.drawOval(
              Rect.fromCenter(
                center: centro + Offset(w * .08, w * .04),
                width: w * .26,
                height: w * .16,
              ),
              verde,
            );
          }
          canvas.drawCircle(centro - Offset(w * .12, 0), w * .07, nucleo);
        }
      default:
        // Muchas células, como baldosas.
        final lado = w * .26;
        for (var fila = -2; fila <= 2; fila++) {
          for (var col = -2; col <= 2; col++) {
            final c = centro +
                Offset(col * lado + (fila.isOdd ? lado / 2 : 0), fila * lado * .9);
            final r = Rect.fromCenter(center: c, width: lado, height: lado * .9);
            canvas.drawRect(
              r,
              Paint()
                ..color = muestra.cloroplastos
                    ? const Color(0xFFECFCCB)
                    : const Color(0xFFFFE4E6),
            );
            canvas.drawRect(r, trazo);
            if (muestra.cloroplastos) {
              for (final d in const [Offset(.25, .3), Offset(-.25, .25)]) {
                canvas.drawCircle(c + d * lado, lado * .09, verde);
              }
            }
            canvas.drawCircle(c - Offset(0, lado * .1), lado * .12, nucleo);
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
  bool shouldRepaint(_PintorMicroscopio old) => old.muestra.id != muestra.id;
}
