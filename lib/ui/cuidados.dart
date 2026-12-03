import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/reglas/cuidados.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

const _anchoDibujo = 300.0;
const _altoDibujo = _anchoDibujo * aspectoEscenaLinterna;

/// «¿Qué parte cuido?»: sale un hábito y se lleva a la parte del cuerpo que
/// cuida, sobre un cuerpo dibujado.
class CuidadosPage extends StatefulWidget {
  const CuidadosPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<CuidadosPage> createState() => _CuidadosPageState();
}

class _CuidadosPageState extends State<CuidadosPage>
    with FeedbackAcierto<CuidadosPage> {
  PartidaCuidados? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  /// La vista del cuerpo que se ve (en Difícil se cambia con un botón).
  String _vista = 'nino';

  /// Para pasar a coordenadas del dibujo lo que se suelta encima.
  final _claveCuerpo = GlobalKey();

  CuidadosCuerpo get _cuidados => widget.actividad.cuidados!;

  void _empezar(NivelCuidados nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaCuidados(nivel: nivel);
      _vista = nivel.vistas.first;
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

  void _elegir(String zonaId) {
    final p = _partida!;
    if (p.completa || p.resuelto || !iniciarPasoEvaluado()) return;
    setState(() {
      _aviso = null;
      p.elegirZona(zonaId);
    });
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
    confirmarPaso(alContinuar: p.siguiente, conservarTablero: true);
  }

  /// La parte del cuerpo de la vista actual que hay en ese punto (en
  /// coordenadas del dibujo), o null.
  ZonaCuidado? _zonaEn(NivelCuidados nivel, Offset punto) {
    for (final zona in nivel.zonas.where((z) => z.dibujo == _vista)) {
      for (final parte in zona.partes) {
        final forma = formaObjetivoLinterna(zona.dibujo, parte);
        if (forma != null && forma.contains(punto)) return zona;
      }
    }
    return null;
  }

  void _soltarEn(Offset local, Size size) {
    final p = _partida!;
    if (p.resuelto || p.completa) return;
    final punto = Offset(
      local.dx / size.width * _anchoDibujo,
      local.dy / size.height * _altoDibujo,
    );
    final zona = _zonaEn(p.nivel, punto);
    if (zona == null) {
      context.sonidoToque();
      setState(() {
        p.resultado = null;
        p.ultimaZona = null;
        _aviso = 'Ahí no hay ninguna parte de la lista. Prueba en otro sitio del cuerpo.';
      });
      return;
    }
    _aviso = null;
    _elegir(zona.id);
  }

  String? _aviso;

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
        _cuidados.niveles,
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
                    hecho ? EstilosJuego.acierto : const Color(0xFFF472B6),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFFBE185D),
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
                            for (final vista in nivel.vistas)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: MiniaturaLinterna(
                                    dibujo: vista,
                                    alto: 48,
                                  ),
                                ),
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

  Widget _juego(PartidaCuidados p, double ancho) {
    final nivel = p.nivel;
    final habito = p.habitoActual!;
    final ancha = ancho >= 560;
    final cuerpo = _cuerpo(p, math.min(ancha ? ancho * .52 : ancho, 380));
    final tarjeta = _tarjetaHabito(p, habito, ancho);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            semanticsLabel: context.traducir('Hábitos colocados'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: _aviso ?? p.resultado?.frase ?? nivel.intro,
            gesto: p.resultado?.gesto ?? 'pensando',
          ),
        ),
        const SizedBox(height: 12),
        if (ancha)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tarjeta),
              const SizedBox(width: 12),
              cuerpo,
            ],
          )
        else ...[
          tarjeta,
          const SizedBox(height: 12),
          Center(child: cuerpo),
        ],
      ],
    );
  }

  Widget _tarjetaHabito(PartidaCuidados p, HabitoCuidado habito, double ancho) {
    final resuelto = p.resuelto;
    final tamano = math.min(ancho * .26, 96.0);
    final colores = context.coloresNaturales;
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(
          resuelto ? const Color(0xFFF0FDF4) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colores.borde(
            resuelto ? EstilosJuego.acierto : const Color(0xFFF9A8D4),
          ),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: colores.sombra(const Color(0xFFFBCFE8)),
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          DibujoHabitoCuidado(id: habito.id, tamano: tamano),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  'Hábito ${p.indice + 1} de ${p.total}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Texto(
                  habito.nombre,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Texto(habito.situacion, key: const Key('cuidados-situacion')),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: context.traducir(habito.nombre),
          child: Draggable<String>(
            key: ValueKey('mesa-${habito.id}'),
            data: habito.id,
            maxSimultaneousDrags: resuelto ? 0 : 1,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            onDragStarted: context.sonidoSeleccion,
            feedback: Material(
              color: Colors.transparent,
              child: Transform.translate(
                offset: Offset(-tamano * .35, -tamano * .35),
                child: Opacity(
                  opacity: .9,
                  child: DibujoHabitoCuidado(
                    id: habito.id,
                    tamano: tamano * .7,
                  ),
                ),
              ),
            ),
            childWhenDragging: Opacity(opacity: .4, child: tarjeta),
            child: tarjeta,
          ),
        ),
        const SizedBox(height: 10),
        Texto(
          '¿Qué parte del cuerpo cuida? Arrastra la tarjeta hasta ella o toca su nombre.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }

  Widget _cuerpo(PartidaCuidados p, double ancho) {
    final nivel = p.nivel;
    final size = Size(ancho, ancho * aspectoEscenaLinterna);
    final zonas = nivel.zonas.where((z) => z.dibujo == _vista).toList();
    final ultima = p.ultimaZona;
    final fallo = p.resultado?.acierto == false;
    return SizedBox(
      width: ancho,
      child: Column(
        children: [
          if (nivel.vistas.length > 1) ...[
            SegmentedButton<String>(
              key: const Key('cuidados-vistas'),
              segments: [
                for (final vista in nivel.vistas)
                  ButtonSegment(
                    value: vista,
                    label: Text(
                      context.traducir(switch (vista) {
                        'esqueleto' => 'Esqueleto',
                        'por-dentro' => 'Órganos',
                        _ => 'Por fuera',
                      }),
                      key: Key('vista-$vista'),
                    ),
                  ),
              ],
              selected: {_vista},
              onSelectionChanged: (s) => setState(() {
                _vista = s.first;
                _aviso = null;
              }),
            ),
            const SizedBox(height: 8),
          ],
          DragTarget<String>(
            onWillAcceptWithDetails: (_) => !p.resuelto,
            onAcceptWithDetails: (d) {
              final caja =
                  _claveCuerpo.currentContext?.findRenderObject() as RenderBox?;
              if (caja == null) return;
              _soltarEn(caja.globalToLocal(d.offset), size);
            },
            builder: (context, candidatos, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    candidatos.isNotEmpty
                        ? EstilosJuego.acierto
                        : const Color(0xFFE2DEC9),
                  ),
                  width: candidatos.isNotEmpty ? 4 : 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: GestureDetector(
                  key: const Key('cuidados-cuerpo'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => _soltarEn(d.localPosition, size),
                  child: SizedBox.fromSize(
                    key: _claveCuerpo,
                    size: size,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: EscenaLinternaPintor(_vista),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey(
                                '${p.indice}-${p.resuelto}-$ultima-$_vista',
                              ),
                              tween: Tween(
                                begin: MediaQuery.disableAnimationsOf(context)
                                    ? 1
                                    : 0,
                                end: 1,
                              ),
                              duration: const Duration(milliseconds: 900),
                              builder: (context, t, _) => CustomPaint(
                                painter: _PintorZonas(
                                  zonas: zonas,
                                  cuidadas: {
                                    for (final z in zonas)
                                      if (p.cuidadas(z.id).isNotEmpty) z.id,
                                  },
                                  marcada: ultima,
                                  fallo: fallo,
                                  t: t,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(painter: _PintorLineas(zonas)),
                          ),
                        ),
                        for (final zona in zonas)
                          _rotulo(p, zona, size, ultima == zona.id && fallo),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// El nombre de la parte, sobre ella. También sirve para elegirla.
  Widget _rotulo(PartidaCuidados p, ZonaCuidado zona, Size size, bool fallo) {
    final centro = _centroZona(zona);
    final x = (zona.x ?? centro.dx) / _anchoDibujo * size.width;
    final y = (zona.y ?? centro.dy) / _altoDibujo * size.height;
    final cuidada = p.cuidadas(zona.id).isNotEmpty;
    final color = fallo
        ? EstilosJuego.fallo
        : cuidada
        ? EstilosJuego.acierto
        : const Color(0xFF475569);
    return Positioned(
      left: x,
      top: y,
      child: FractionalTranslation(
        translation: const Offset(-.5, -.5),
        child: Semantics(
          button: true,
          label: context.traducir(zona.nombre),
          child: Material(
            color: Colors.white.withValues(alpha: .94),
            shape: StadiumBorder(side: BorderSide(color: color, width: 2)),
            child: InkWell(
              key: Key('zona-${zona.id}'),
              customBorder: const StadiumBorder(),
              onTap: p.resuelto ? null : () => _elegir(zona.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (cuidada) ...[
                      const Icon(
                        Icons.favorite_rounded,
                        size: 12,
                        color: EstilosJuego.acierto,
                      ),
                      const SizedBox(width: 3),
                    ],
                    Texto(
                      zona.nombre,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: color == const Color(0xFF475569)
                            ? const Color(0xFF1E293B)
                            : color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un hábito, con su ilustración.
class DibujoHabitoCuidado extends StatelessWidget {
  const DibujoHabitoCuidado({required this.id, this.tamano = 88, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'habitos',
      id: id,
      respaldo: CustomPaint(
        painter: PintorHabitoCartoon(id: id, color: const Color(0xFF0D9488)),
      ),
    ),
  );
}

/// Colorea las partes ya cuidadas y hace latir la que se acaba de elegir.
class _PintorZonas extends CustomPainter {
  const _PintorZonas({
    required this.zonas,
    required this.cuidadas,
    required this.marcada,
    required this.fallo,
    required this.t,
  });

  final List<ZonaCuidado> zonas;
  final Set<String> cuidadas;
  final String? marcada;
  final bool fallo;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _anchoDibujo, size.height / _altoDibujo);
    for (final zona in zonas) {
      final marcadaAhora = zona.id == marcada;
      if (!marcadaAhora && !cuidadas.contains(zona.id)) continue;
      final color = marcadaAhora && fallo
          ? EstilosJuego.fallo
          : EstilosJuego.acierto;
      for (final parte in zona.partes) {
        final forma = formaObjetivoLinterna(zona.dibujo, parte);
        if (forma == null) continue;
        canvas.save();
        if (marcadaAhora && !fallo) {
          // Late una vez: crece y vuelve, como un corazón.
          final c = forma.getBounds().center;
          final s = 1 + .14 * math.sin(t * math.pi * 2).abs();
          canvas.translate(c.dx, c.dy);
          canvas.scale(s);
          canvas.translate(-c.dx, -c.dy);
        }
        canvas.drawPath(
          forma,
          Paint()..color = color.withValues(alpha: marcadaAhora ? .45 : .28),
        );
        canvas.drawPath(
          forma,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorZonas old) =>
      old.t != t ||
      old.marcada != marcada ||
      old.fallo != fallo ||
      old.cuidadas.length != cuidadas.length ||
      old.zonas != zonas;
}

/// El centro de la primera forma de una parte (para los pulmones, el
/// izquierdo), en puntos del dibujo.
Offset _centroZona(ZonaCuidado zona) {
  final forma = formaObjetivoLinterna(zona.dibujo, zona.partes.first);
  if (forma == null) return const Offset(150, 200);
  final contornos = forma.computeMetrics().toList();
  if (contornos.isEmpty) return forma.getBounds().center;
  final primero = contornos.first;
  return primero.extractPath(0, primero.length).getBounds().center;
}

/// Las líneas que unen cada rótulo, a un lado del cuerpo, con su parte.
class _PintorLineas extends CustomPainter {
  const _PintorLineas(this.zonas);

  final List<ZonaCuidado> zonas;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _anchoDibujo, size.height / _altoDibujo);
    final fondo = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final linea = Paint()
      ..color = const Color(0xFF475569)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final zona in zonas) {
      if (zona.x == null || zona.y == null) continue;
      final desde = Offset(zona.x!, zona.y!);
      final hasta = _centroZona(zona);
      canvas.drawLine(desde, hasta, fondo);
      canvas.drawLine(desde, hasta, linea);
      canvas.drawCircle(hasta, 4, Paint()..color = Colors.white);
      canvas.drawCircle(hasta, 2.6, Paint()..color = const Color(0xFF475569));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorLineas old) => old.zonas != zonas;
}
