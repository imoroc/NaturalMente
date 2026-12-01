import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ecosistema.dart';
import 'package:naturalmente/reglas/ecosistema.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/escena_ecosistema.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/texto.dart';

class EcosistemaPage extends StatefulWidget {
  const EcosistemaPage({required this.actividad, super.key});
  final Actividad actividad;
  @override
  State<EcosistemaPage> createState() => _EcosistemaPageState();
}

class _EcosistemaPageState extends State<EcosistemaPage>
    with FeedbackAcierto<EcosistemaPage> {
  PartidaEcosistema? _partida;
  final ScrollController _scroll = ScrollController();
  final Map<String, List<OpcionEcosistema>> _opciones = {};
  bool _guardando = false, _guardado = false;
  bool _permitirSalir = false;
  bool _verAntes = false;
  bool _comparacionVisible = false;
  String? _instruccionConfirmada;
  String? _inspeccionado;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;
  Ecosistema get _ecosistema => widget.actividad.ecosistema!;
  Duration _duracion(int ms) =>
      Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : ms);

  static const _ordenBandeja = ['hierba', 'conejo', 'zorro'];

  static String _puestoTitulo(String id) => switch (id) {
    'hierba' => '1 · Suelo al sol',
    'conejo' => '2 · Pradera',
    _ => '3 · Árboles',
  };

  static String _rolCorto(String id) => switch (id) {
    'hierba' => 'Planta',
    'conejo' => 'Herbívoro',
    _ => 'Cazador',
  };

  static IconData _iconoPuesto(String id) => switch (id) {
    'hierba' => Icons.wb_sunny_rounded,
    'conejo' => Icons.eco_rounded,
    _ => Icons.forest_rounded,
  };

  static String _curiosidadElemento(String id) => switch (id) {
    'hierba' =>
      'Sus raíces sujetan la tierra húmeda y sirven de refugio a pequeños insectos del claro.',
    'conejo' =>
      'Si detecta peligro, golpea el suelo con sus patas traseras para avisar a los demás conejos.',
    _ =>
      'Además de cazar pequeños animales, en otoño también se alimenta de moras y frutos del bosque.',
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _empezar(NivelEcosistema nivel) {
    ocultarAcierto();
    _opciones.clear();
    for (final reto in nivel.retos) {
      _opciones[reto.id] =
          BarajadorOpciones.barajarConRespuesta<OpcionEcosistema>(
            clave: 'ecosistemas-${nivel.id}-${reto.id}',
            opciones: reto.opciones,
            idDe: (o) => o.id,
            respuestaCorrecta: reto.respuesta,
          );
    }
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _comparacionVisible = false;
      _instruccionConfirmada = null;
      _partida = PartidaEcosistema(_ecosistema, nivel);
      _guardando = false;
      _guardando = false;
      _guardado = false;
      _verAntes = false;
      _inspeccionado = null;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
    });
    // Una preferencia fallida no impide jugar ni altera las estrellas.
    Alcance.of(context).progreso.recordarNivelEcosistema(nivel.id);
    _arriba();
  }

  void _arriba() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        if (MediaQuery.disableAnimationsOf(context)) {
          _scroll.jumpTo(0);
        } else {
          _scroll.animateTo(
            0,
            duration: _duracion(240),
            curve: Curves.easeOutCubic,
          );
        }
      }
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
    final p = _partida!;
    if (p.completa || p.confirmado || !iniciarPasoEvaluado()) return;
    final instruccion = p.elementoActual?.instruccion;
    setState(() {
      p.colocar(pieza, destino);
      _instruccionConfirmada = instruccion;
      _inspeccionado = destino;
    });
    _confirmarEcosistema();
  }

  void _responderEco(String opcion) {
    final p = _partida!;
    if (p.completa || p.confirmado || !iniciarPasoEvaluado()) return;
    final instruccion = p.retoActual?.pregunta;
    setState(() {
      p.responder(opcion);
      _instruccionConfirmada = instruccion;
    });
    _confirmarEcosistema();
  }

  void _confirmarEcosistema() {
    final p = _partida!;
    final acierto = p.acierto == true;
    _registrarPasoPrecision(acierto);
    if (!acierto) {
      _instruccionConfirmada = null;
      terminarIntentoConPista();
      context.sonidoPista();
      return;
    }
    if (p.ultimoPaso && p.cambio == null) {
      p.completa = true;
      mostrarAcierto(finalDeNivel: true);
      _guardar();
    } else {
      confirmarPaso(
        alContinuar: () {
          _instruccionConfirmada = null;
          _verAntes = false;
          if (p.cambio != null) {
            _comparacionVisible = true;
          } else {
            p.seguir();
          }
        },
        conservarTablero: true,
      );
    }
  }

  void _seguir() {
    if (pasoBloqueado || !_partida!.confirmado) return;
    setState(() {
      _verAntes = false;
      _comparacionVisible = false;
      _instruccionConfirmada = null;
      _partida!.seguir();
    });
    if (_partida!.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
    } else {
      context.sonidoToque();
    }
    _arriba();
  }

  Future<void> _guardar() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = widget.actividad;
    final nivelGuardado = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelEcosistema(actividadGuardada, nivelGuardado);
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

  Future<bool> _confirmarSalida() async {
    if (_partida == null || _partida!.completa) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Texto('¿Dejamos el claro por ahora?'),
            content: const Texto(
              'Las estrellas que ya tienes se guardan. Este intento empezará de nuevo.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  context.sonidoToque();
                  Navigator.pop(context, false);
                },
                child: const Texto('Seguir jugando'),
              ),
              FilledButton(
                onPressed: () {
                  context.sonidoToque();
                  Navigator.pop(context, true);
                },
                child: const Texto('Salir'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _salir() async {
    if (!await _confirmarSalida() || !mounted) return;
    setState(() => _permitirSalir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _cambiarNivel() async {
    context.sonidoToque();
    if (!await _confirmarSalida() || !mounted) return;
    ocultarAcierto();
    setState(() => _partida = null);
    _arriba();
  }

  void _ayuda() {
    context.sonidoDescubrimiento();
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
                'Así damos vida al claro',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 150, child: DibujoEcosistema()),
              const SizedBox(height: 16),
              const Texto(
                '1. Lee la pista de Natu y elige el ser vivo en la bandeja.',
              ),
              const SizedBox(height: 8),
              const Texto(
                '2. Toca su puesto en el claro (Suelo al sol, Pradera o Árboles) o arrástralo.',
              ),
              const SizedBox(height: 12),
              const Texto(
                'Las flechas van del alimento a quien lo come: hierba → conejo → zorro.',
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  context.sonidoToque();
                  Navigator.pop(context);
                },
                style: EstilosJuego.accion,
                child: const Texto('¡Vamos a jugar!'),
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
        _ecosistema.niveles,
        nivel,
        (nivel) => nivel.nombre,
        _empezar,
      ),
      resumen: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ResumenPrecisionFinal(
            semillasGanadas: _semillasSesion,
            mejorComboSesion: _mejorComboSesion,
            sinPistas: _pistasSesion == 0,
          ),
          const SizedBox(height: 8),
          const Texto(
            'Tu cromo del bosque está en el álbum de Natu.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      onRepetir: () => _empezar(nivel),
      onCambiarNivel: () {
        _cambiarNivel();
      },
      onVolver: () {
        _salir();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _partida;
    return PopScope(
      canPop: _permitirSalir || p == null || p.completa,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _salir();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Texto(
            p == null || p.completa
                ? widget.actividad.titulo
                : '${widget.actividad.titulo} · ${math.min(p.pasos + 1, p.total)} de ${p.total}',
          ),
          leading: BackButton(onPressed: _salir),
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
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: p == null ? _selector() : _juego(p),
                ),
              ),
            ),
          ),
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
    final colores = context.coloresNaturales;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase:
                'Elige un nivel. Cada dificultad enseña nuevos retos y desbloquea sus propios cromos del cuaderno.',
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _ecosistema.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _ecosistema.niveles[i];
                final hecho = progreso.nivelEcosistemaHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFF38BDF8),
                  ),
                  sombra: colores.sombra(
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
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: colores.contenido(
                                    const Color(0xFF1B3022),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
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
                          ],
                        ),
                        Texto('Pensado para ${nivel.curso}'),
                        EtiquetaRecomendado(nivelId: nivel.id),
                        if (nivel.resumen.isNotEmpty) ...[
                          const SizedBox(height: 4),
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
                              _etiquetaCromo(
                                progreso.fichaDesbloqueada(fichaId),
                                fichasCatalogo[fichaId] ?? fichaId,
                              ),
                          ],
                        ),
                        if (progreso.ultimoNivelEcosistema == nivel.id) ...[
                          const SizedBox(height: 6),
                          const Texto('Tu último nivel'),
                        ],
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

  Widget _etiquetaCromo(bool conseguido, String titulo) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colores.superficie(
          conseguido ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colores.borde(
            conseguido ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            conseguido ? Icons.auto_stories_rounded : Icons.lock_outline_rounded,
            size: 13,
            color: colores.contenido(
              conseguido ? const Color(0xFFB45309) : const Color(0xFF64748B),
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
                color: colores.contenido(
                  conseguido ? const Color(0xFF92400E) : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _juego(PartidaEcosistema p) {
    final instruccion =
        _instruccionConfirmada ??
        (p.completa
            ? '¡El claro está lleno de conexiones!'
            : p.confirmado
            ? '¡Un nuevo descubrimiento!'
            : p.elementoActual?.instruccion ?? p.retoActual!.pregunta);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cabeceraNivel(p),
        const SizedBox(height: 4),
        Semantics(
          label: context.traducir('Descubrimientos: ${p.pasos} de ${p.total}'),
          child: ProgresoPaso(
            child: LinearProgressIndicator(
              value: p.pasos / p.total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _tarjetaReto(p, instruccion),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final escena = _escena(p);
            final controles = _controles(p);
            if (constraints.maxWidth >= 720 &&
                MediaQuery.textScalerOf(context).scale(16) <= 24) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: escena),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: controles),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [escena, const SizedBox(height: 14), controles],
            );
          },
        ),
      ],
    );
  }

  Widget _cabeceraNivel(PartidaEcosistema p) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Texto(
          '${p.nivel.nombre} · Pensado para ${p.nivel.curso}. Puedes jugarlo igual.',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.coloresNaturales.contenido(const Color(0xFF64748B)),
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              key: const Key('eco-ayuda'),
              tooltip: context.traducir('Ver cómo'),
              onPressed: _ayuda,
              icon: const Icon(Icons.help_outline_rounded, size: 20),
            ),
            if (!p.completa)
              TextButton.icon(
                key: const Key('eco-cambiar-nivel'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: _cambiarNivel,
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Texto(
                  'Cambiar nivel',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tarjetaReto(PartidaEcosistema p, String instruccion) {
    final colores = context.coloresNaturales;
    final bien = p.completa || (p.confirmado && p.acierto == true);
    final paso = math.min(p.pasos + 1, p.total);
    return AnuncioPaso(
      anunciar: p.acierto != false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: colores.superficie(
            bien ? const Color(0xFFF0FDF4) : Colors.white,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colores.borde(
              bien ? const Color(0xFF22C55E) : const Color(0xFFE2DEC9),
            ),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: colores.sombra(
                bien ? const Color(0xFF86EFAC) : const Color(0xFFD6CFC0),
              ),
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colores.superficie(
                  bien ? const Color(0xFFDCFCE7) : const Color(0xFFF8FAFC),
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colores.borde(
                    bien ? const Color(0xFF4ADE80) : const Color(0xFFE2E8F0),
                  ),
                ),
              ),
              child: Icon(
                bien ? Icons.check_circle_rounded : Icons.forest_rounded,
                size: 30,
                color: colores.contenido(
                  bien ? const Color(0xFF15803D) : const Color(0xFF1F8A4C),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colores.superficie(
                        bien ? const Color(0xFFDCFCE7) : const Color(0xFFE0F2FE),
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Texto(
                      bien
                          ? '✓ ¡Muy bien! · ${p.nivel.nombre}'
                          : 'Reto $paso de ${p.total} · ${p.nivel.nombre}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: colores.contenido(
                          bien ? const Color(0xFF15803D) : const Color(0xFF0369A1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Semantics(
                    header: true,
                    child: Texto(
                      instruccion,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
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

  Widget _escena(PartidaEcosistema p) {
    final cambioVisual = p.cambio != null && !_verAntes ? p.cambio : null;
    final mostrarCadena =
        p.colocados.length >= 2 ||
        p.relaciones > 0 ||
        (p.completa && p.nivel.id != 'facil');
    final elementoInspeccion = _inspeccionado != null &&
            p.colocados.contains(_inspeccionado)
        ? _ecosistema.elementos.firstWhere((e) => e.id == _inspeccionado)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 600 / 360,
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                Positioned.fill(
                  child: DibujoEcosistema(
                    colocados: const {},
                    cambio: cambioVisual,
                  ),
                ),
                for (final elemento in _ecosistema.elementos)
                  _destino(p, elemento, constraints, cambioVisual),
              ],
            ),
          ),
        ),
        if (mostrarCadena) ...[
          const SizedBox(height: 10),
          Semantics(
            label: context.traducir(
              p.relaciones > 1 || p.colocados.length == 3
                  ? 'La hierba alimenta al conejo y el conejo puede alimentar al zorro.'
                  : 'La hierba alimenta al conejo.',
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFF4F8EC),
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFD5E3C3),
                  ),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          _eslabonCadena(p, _ecosistema.elementos[i]),
                          if (i < 2)
                            TweenAnimationBuilder<double>(
                              key: ValueKey(
                                'flecha-$i-${p.relaciones}-${p.colocados.length}',
                              ),
                              tween: Tween(
                                begin: 0,
                                end:
                                    (p.relaciones > i ||
                                        p.colocados.contains(
                                          _ecosistema.elementos[i + 1].id,
                                        ))
                                    ? 1
                                    : 0.25,
                              ),
                              duration: _duracion(420),
                              builder: (_, value, child) =>
                                  Opacity(opacity: value, child: child),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: context.coloresNaturales.contenido(
                                  p.relaciones > i
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF65A30D),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Texto(
                    'La flecha va del alimento a quien lo come.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF3F6212),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (elementoInspeccion != null && !p.confirmado) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFFFFFDF7),
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
                width: 1.8,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _iconoPuesto(elementoInspeccion.id),
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF1F8A4C),
                  ),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Texto(
                        '${elementoInspeccion.nombre} · ${_rolCorto(elementoInspeccion.id)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF1B3022),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Texto(
                        _curiosidadElemento(elementoInspeccion.id),
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.25,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _eslabonCadena(PartidaEcosistema p, ElementoEcosistema e) {
    final colocado = p.colocados.contains(e.id);
    final activo = _inspeccionado == e.id;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: colocado
          ? () => setState(() {
              context.sonidoSeleccion();
              _inspeccionado = _inspeccionado == e.id ? null : e.id;
            })
          : null,
      child: AnimatedContainer(
        duration: _duracion(180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            colocado
                ? (activo ? const Color(0xFFDCFCE7) : Colors.white)
                : const Color(0xFFE2E8F0).withValues(alpha: 0.6),
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.coloresNaturales.borde(
              colocado
                  ? (activo ? const Color(0xFF15803D) : const Color(0xFF86EFAC))
                  : const Color(0xFFCBD5E1),
            ),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colocado)
              SizedBox(
                width: 32,
                height: 32,
                child: DibujoEcosistema(elemento: e.id),
              )
            else
              Icon(
                _iconoPuesto(e.id),
                size: 18,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF64748B),
                ),
              ),
            const SizedBox(width: 6),
            Texto(
              colocado ? e.nombre : _rolCorto(e.id),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: context.coloresNaturales.contenido(
                  colocado ? const Color(0xFF1B3022) : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destino(
    PartidaEcosistema p,
    ElementoEcosistema e,
    BoxConstraints constraints,
    String? cambioVisual,
  ) {
    final r = zonaElemento(e.id);
    final colocado = p.colocados.contains(e.id);
    final fallido = p.ultimoDestino == e.id && p.acierto == false;
    final disponible = !p.confirmado && p.montando && !colocado;
    final compacto = constraints.maxWidth < 380;
    return Positioned(
      left: r.left * constraints.maxWidth,
      top: r.top * constraints.maxHeight,
      width: math.max(48, r.width * constraints.maxWidth),
      height: math.max(48, r.height * constraints.maxHeight),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (d) => disponible,
        onAcceptWithDetails: (d) => _colocar(d.data, e.id),
        builder: (context, candidatos, _) {
          final pistaActiva = p.intentos > 1 && p.elementoActual?.id == e.id;
          final destacado = candidatos.isNotEmpty || fallido || pistaActiva;
          final esperandoToque = disponible && p.seleccion != null;
          return Semantics(
            label: context.traducir(
              colocado ? '${e.nombre}, colocado' : 'Lugar de ${e.nombre}',
            ),
            button: disponible || colocado,
            enabled: disponible || colocado,
            child: Material(
              color: context.coloresNaturales.superficie(Colors.transparent),
              child: InkWell(
                key: Key('eco-destino-${e.id}'),
                borderRadius: BorderRadius.circular(20),
                onTap: disponible
                    ? () {
                        if (p.seleccion != null) {
                          _colocar(p.seleccion!, e.id);
                        } else {
                          context.sonidoPista();
                          setState(
                            () => p.frase =
                                'Primero toca un dibujo de la bandeja.',
                          );
                        }
                      }
                    : colocado
                    ? () => setState(() {
                        context.sonidoSeleccion();
                        _inspeccionado = _inspeccionado == e.id
                            ? null
                            : e.id;
                      }
                      )
                    : null,
                child: AnimatedContainer(
                  duration: _duracion(160),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: context.coloresNaturales.superficie(
                      destacado
                          ? EstilosJuego.fallo.withValues(alpha: .18)
                          : esperandoToque
                          ? const Color(0xFFDCFCE7).withValues(alpha: .38)
                          : Colors.transparent,
                    ),
                    border: destacado
                        ? Border.all(
                            color: context.coloresNaturales.borde(
                              EstilosJuego.fallo,
                            ),
                            width: 3,
                          )
                        : esperandoToque
                        ? Border.all(
                            color: context.coloresNaturales.borde(
                              const Color(0xFF1F8A4C),
                            ),
                            width: 2.2,
                          )
                        : null,
                  ),
                  child: Stack(
                    children: [
                      if (!colocado)
                        Center(
                          child: Container(
                            margin: EdgeInsets.all(compacto ? 2 : 4),
                            padding: EdgeInsets.symmetric(
                              horizontal: compacto ? 4 : 10,
                              vertical: compacto ? 3 : 8,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                const Color(0xFFFFFDF7).withValues(alpha: 0.92),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: context.coloresNaturales.borde(
                                  fallido
                                      ? const Color(0xFFB96517)
                                      : const Color(0xFF1F8A4C),
                                ),
                                width: 1.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.coloresNaturales.sombra(
                                    Color(0x22000000),
                                  ),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _iconoPuesto(e.id),
                                  size: compacto ? 15 : 24,
                                  color: context.coloresNaturales.contenido(
                                    fallido
                                        ? const Color(0xFFB96517)
                                        : const Color(0xFF1F8A4C),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Flexible(
                                  child: Texto(
                                    _puestoTitulo(e.id),
                                    textAlign: TextAlign.center,
                                    maxLines: compacto ? 1 : 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: compacto ? 9.5 : 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: context.coloresNaturales.contenido(
                                        const Color(0xFF1B3022),
                                      ),
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                                if (!compacto) ...[
                                  const SizedBox(height: 2),
                                  Flexible(
                                    child: Texto(
                                      _rolCorto(e.id),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: context.coloresNaturales
                                            .contenido(Color(0xFF475569)),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      if (colocado)
                        Positioned.fill(
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey('colocado-${e.id}'),
                            tween: Tween(begin: .88, end: 1),
                            duration: _duracion(280),
                            curve: Curves.easeOutCubic,
                            builder: (_, value, child) =>
                                Transform.scale(scale: value, child: child),
                            child: DibujoEcosistema(
                              elemento: e.id,
                              cambio: cambioVisual,
                            ),
                          ),
                        ),
                      if (colocado)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                const Color(0xFFFFFDF7).withValues(alpha: 0.94),
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: context.coloresNaturales.borde(
                                  const Color(0xFF1F8A4C),
                                ),
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: context.coloresNaturales.contenido(
                                    Color(0xFF1F8A4C),
                                  ),
                                  size: 14,
                                ),
                                if (!compacto) ...[
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Texto(
                                      _rolCorto(e.id),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: context.coloresNaturales
                                            .contenido(Color(0xFF1B3022)),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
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

  List<ElementoEcosistema> _elementosBandeja(PartidaEcosistema p) {
    final porId = {for (final e in _ecosistema.elementos) e.id: e};
    return [
      for (final id in _ordenBandeja)
        if (porId.containsKey(id) && !p.colocados.contains(id)) porId[id]!,
    ];
  }

  Widget _controles(PartidaEcosistema p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!p.completa && p.montando && !p.confirmado) ...[
        LayoutBuilder(
          builder: (context, c) => Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (final e in _elementosBandeja(p))
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(16) > 24
                      ? c.maxWidth
                      : (c.maxWidth - 20) / 3,
                  child: _pieza(p, e),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (p.frase == null)
          Burbuja(
            quien: widget.actividad.quien,
            frase: 'Toca un dibujo y después su lugar. También puedes arrastrarlo.',
            gesto: 'pensando',
          ),
      ],
      if (!p.completa &&
          !p.montando &&
          (!p.confirmado || fasePaso == FasePaso.confirmando)) ...[
        for (final o in _opciones[p.retoActual!.id]!) ...[
          FilledButton.tonal(
            key: Key('eco-respuesta-${o.id}'),
            style: EstilosJuego.respuesta,
            onPressed: () => _responderEco(o.id),
            child: Row(
              children: [
                if (const ['hierba', 'conejo', 'zorro'].contains(o.id)) ...[
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: DibujoEcosistema(elemento: o.id),
                  ),
                  const SizedBox(width: 12),
                ],
                if (o.id == 'agua') ...[
                  const Icon(Icons.water_drop_outlined),
                  const SizedBox(width: 12),
                ],
                Expanded(child: Texto(o.nombre)),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
      if (p.frase != null)
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: p.frase!,
            gesto: p.acierto == true
                ? 'feliz'
                : p.intentos > 1
                ? 'pista'
                : 'pensando',
          ),
        ),
      if (p.cambio != null && _comparacionVisible) ...[
        const SizedBox(height: 14),
        const Texto(
          'Así podría cambiar el claro',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          key: ValueKey(p.cambio),
          tween: Tween(begin: 0, end: 1),
          duration: _duracion(500),
          builder: (_, value, child) => Opacity(opacity: value, child: child),
          child: _comparacion(p.cambio!),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('eco-restaurar'),
          style: EstilosJuego.accion,
          onPressed: _seguir,
          icon: const Icon(Icons.restore_rounded),
          label: const Texto('Restaurar el claro'),
        ),
      ],
      if (p.completa) ..._final(p),
    ],
  );

  Widget _comparacion(String cambio) {
    final id = cambio == 'menos-hierba' ? 'hierba' : 'conejo';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFEAF3DE)),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFBCD49B)),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Texto(
            'Imaginamos este cambio:',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Texto('Después: hay menos'),
                selected: !_verAntes,
                onSelected: (_) {
                  context.sonidoSeleccion();
                  setState(() => _verAntes = false);
                },
              ),
              ChoiceChip(
                label: const Texto('Antes: hay más'),
                selected: _verAntes,
                onSelected: (_) {
                  context.sonidoSeleccion();
                  setState(() => _verAntes = true);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < (_verAntes ? 3 : 1); i++)
                  SizedBox(
                    width: 56,
                    height: 64,
                    child: DibujoEcosistema(elemento: id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Solo se puede coger la pieza que toca ahora (hierba, conejo, zorro).
  /// Las demás se ven en gris, con candado, y no responden.
  static const _filtroGris = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  Widget _pieza(PartidaEcosistema p, ElementoEcosistema e) {
    final bloqueada = p.elementoActual?.id != e.id;
    final tarjeta = TarjetaJuego(
      claveAccion: Key('eco-pieza-${e.id}'),
      borde: context.coloresNaturales.borde(
        p.seleccion == e.id ? const Color(0xFF1F8A4C) : EstilosJuego.borde,
      ),
      destacada: p.seleccion == e.id,
      onTap: bloqueada
          ? null
          : () {
              context.sonidoSeleccion();
              if (!pasoBloqueado) setState(() => p.seleccionar(e.id));
            },
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            SizedBox(height: 76, child: DibujoEcosistema(elemento: e.id)),
            Texto(
              e.nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            if (bloqueada)
              Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF64748B),
                ),
              )
            else if (p.seleccion == e.id)
              Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: context.coloresNaturales.contenido(Color(0xFF1F8A4C)),
              ),
          ],
        ),
      ),
    );
    if (bloqueada) {
      return Semantics(
        enabled: false,
        child: ColorFiltered(
          colorFilter: _filtroGris,
          child: Opacity(opacity: .5, child: tarjeta),
        ),
      );
    }
    return Semantics(
      selected: p.seleccion == e.id,
      child: Draggable<String>(
        data: e.id,
        maxSimultaneousDrags: 1,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: () => context.sonidoSeleccion(),
        feedback: Transform.translate(
          offset: const Offset(-45, -100),
          child: _dibujoArrastre(e.id),
        ),
        childWhenDragging: Opacity(opacity: .3, child: tarjeta),
        child: tarjeta,
      ),
    );
  }

  Widget _dibujoArrastre(String id) => Material(
    color: context.coloresNaturales.superficie(Colors.transparent),
    child: SizedBox(
      width: 100,
      height: 110,
      child: DibujoEcosistema(elemento: id),
    ),
  );

  List<Widget> _final(PartidaEcosistema p) => [
    Burbuja(
      quien: widget.actividad.quien,
      frase: p.nivel.id == 'facil'
          ? '¡Has dado vida al claro! Las plantas y los animales están conectados.'
          : '¡Has descubierto conexiones del bosque! En la naturaleza hay muchas más.',
      gesto: 'feliz',
    ),
    const SizedBox(height: 12),
    FilledButton(
      key: const Key('eco-otra-vez'),
      style: EstilosJuego.accion,
      onPressed: _guardando || !_guardado
          ? null
          : () {
              context.sonidoToque();
              _empezar(p.nivel);
            },
      child: const Texto('Otra vez'),
    ),
    const SizedBox(height: 8),
    OutlinedButton(
      key: const Key('eco-cambiar-nivel'),
      style: EstilosJuego.accion,
      onPressed: _guardando || !_guardado ? null : _cambiarNivel,
      child: const Texto('Cambiar nivel'),
    ),
    const SizedBox(height: 8),
    TextButton(
      onPressed: () {
        context.sonidoToque();
        _salir();
      },
      child: const Texto('Volver a La reserva'),
    ),
  ];
}
