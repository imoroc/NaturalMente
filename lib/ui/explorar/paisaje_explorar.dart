import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/zona.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/explorar/lugares_explorar.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Un sitio del paisaje ya resuelto con el catálogo y el progreso.
class Habitante {
  const Habitante({
    required this.lugar,
    required this.actividad,
    required this.fichas,
    required this.conseguidas,
  });

  final LugarExplorar lugar;
  final Actividad actividad;

  /// Los cromos que se ven en este sitio: uno si el sitio es de un cromo y
  /// todos los del juego si es de un juego.
  final List<Ficha> fichas;
  final Set<String> conseguidas;

  String get clave => lugar.cromo ?? lugar.juego!;
  bool get descubierto => fichas.any((f) => conseguidas.contains(f.id));

  /// El cromo que se enseña: el más avanzado que ya se tiene o, si no hay
  /// ninguno, el primero que se puede conseguir.
  Ficha get destacada => fichas.lastWhere(
    (f) => conseguidas.contains(f.id),
    orElse: () => fichas.first,
  );

  /// Todos los cromos del juego, para el detalle.
  List<Ficha> cromosDelJuego(List<Ficha> fichasZona) => fichasZona
      .where((f) => f.juego == actividad.titulo)
      .toList(growable: false);
}

/// Junta los sitios de [lugaresExplorar] con el catálogo. Los juegos con
/// cromos que no tienen sitio en el dibujo se devuelven aparte, para que un
/// juego nuevo se vea aunque todavía no se le haya buscado un lugar.
({List<Habitante> habitantes, List<Habitante> sinSitio}) resolverHabitantes({
  required String zonaId,
  required List<Actividad> actividades,
  required List<Ficha> fichasZona,
  required bool Function(String fichaId) conseguida,
}) {
  final porId = {for (final a in actividades) a.id: a};
  final porTitulo = {for (final a in actividades) a.titulo: a};
  final fichaPorId = {for (final f in fichasZona) f.id: f};
  final conseguidas = {
    for (final f in fichasZona)
      if (conseguida(f.id)) f.id,
  };
  List<Ficha> deJuego(Actividad a) =>
      fichasZona.where((f) => f.juego == a.titulo).toList(growable: false);

  final habitantes = <Habitante>[];
  final juegosConSitio = <String>{};
  for (final lugar in lugaresExplorar[zonaId] ?? const <LugarExplorar>[]) {
    final Actividad? actividad;
    final List<Ficha> fichas;
    if (lugar.juego case final juego?) {
      actividad = porId[juego];
      fichas = actividad == null ? const [] : deJuego(actividad);
    } else {
      final ficha = fichaPorId[lugar.cromo];
      actividad = ficha == null ? null : porTitulo[ficha.juego];
      fichas = ficha == null ? const [] : [ficha];
    }
    if (actividad == null || fichas.isEmpty) continue;
    juegosConSitio.add(actividad.id);
    habitantes.add(
      Habitante(
        lugar: lugar,
        actividad: actividad,
        fichas: fichas,
        conseguidas: conseguidas,
      ),
    );
  }
  final sinSitio = <Habitante>[
    for (final a in actividades)
      if (!juegosConSitio.contains(a.id) && deJuego(a).isNotEmpty)
        Habitante(
          lugar: LugarExplorar.juego(a.id, 0, 0, a.titulo),
          actividad: a,
          fichas: deJuego(a),
          conseguidas: conseguidas,
        ),
  ];
  return (habitantes: habitantes, sinSitio: sinSitio);
}

/// Paisaje de Explorar: cada juego del mundo despierta a un habitante.
///
/// Los cromos que faltan se ven como siluetas. Al tocar un habitante se ve su
/// cromo, para qué sirve, cómo conseguir los demás y un botón para jugar.
class PaisajeExplorar extends StatefulWidget {
  const PaisajeExplorar({
    required this.zona,
    required this.abrirJuego,
    super.key,
  });

  final Zona zona;
  final ValueChanged<Actividad> abrirJuego;

  @override
  State<PaisajeExplorar> createState() => _PaisajeExplorarState();
}

class _PaisajeExplorarState extends State<PaisajeExplorar>
    with TickerProviderStateMixin {
  late final AnimationController _vida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final AnimationController _rebote = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  String? _seleccion;
  String? _fichaVista;
  String? _rebotando;
  bool _efecto = false;
  int _ambiente = 0;

  /// En las pruebas los bucles infinitos no dejan terminar `pumpAndSettle`.
  bool get _animarSinFin => WidgetsBinding.instance is WidgetsFlutterBinding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducido = MediaQuery.disableAnimationsOf(context);
    if (reducido) {
      _vida.stop();
    } else if (_animarSinFin && !_vida.isAnimating) {
      _vida.repeat();
    }
  }

  @override
  void dispose() {
    _vida.dispose();
    _rebote.dispose();
    super.dispose();
  }

  void _tocarHabitante(Habitante h) {
    if (h.descubierto) {
      context.sonidoAcierto();
    } else {
      context.sonidoSeleccion();
    }
    setState(() {
      _seleccion = h.clave;
      _fichaVista = h.destacada.id;
      _rebotando = h.descubierto ? h.clave : null;
    });
    if (h.descubierto && !MediaQuery.disableAnimationsOf(context)) {
      _rebote.forward(from: 0);
    }
  }

  void _accionGlobal() {
    context.sonidoCelebracion();
    setState(() => _efecto = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _efecto = false);
      return;
    }
    final seguir = _vida.isAnimating;
    _vida.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _efecto = false);
      if (seguir) _vida.repeat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final zonaId = widget.zona.id;
    final fichasZona = alcance.catalogo.fichas
        .where((f) => f.zona == zonaId)
        .toList(growable: false);
    final (:habitantes, :sinSitio) = resolverHabitantes(
      zonaId: zonaId,
      actividades: alcance.catalogo.actividadesDe(zonaId),
      fichasZona: fichasZona,
      conseguida: progreso.fichaDesbloqueada,
    );
    final todos = [...habitantes, ...sinSitio];
    final seleccionado = todos
        .where((h) => h.clave == _seleccion)
        .firstOrNull;
    final conseguidas = fichasZona
        .where((f) => progreso.fichaDesbloqueada(f.id))
        .length;
    final estilo = _EstiloMundo.de(zonaId);
    final colores = context.coloresNaturales;

    return Container(
      key: Key('explorar-$zonaId'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colores.borde(estilo.color), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: colores.sombra(estilo.color.withValues(alpha: .18)),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Cabecera(
            estilo: estilo,
            conseguidas: conseguidas,
            total: fichasZona.length,
            ambiente: _ambiente,
            onAccion: _accionGlobal,
            onAmbiente: zonaId == 'cuerpo'
                ? null
                : () {
                    context.sonidoSeleccion();
                    setState(() => _ambiente = (_ambiente + 1) % 2);
                  },
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, restricciones) {
              final ancho = restricciones.maxWidth;
              final alto = (ancho * (zonaId == 'cuerpo' ? .98 : .80))
                  .clamp(260.0, 520.0);
              final lado = (ancho * (zonaId == 'cuerpo' ? .10 : .115))
                  .clamp(38.0, 62.0);
              return ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: alto,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_vida, _rebote]),
                    builder: (context, _) => Stack(
                      children: [
                        Positioned.fill(
                          child: _fondoDelMapa(zonaId),
                        ),
                        for (final (i, h) in habitantes.indexed)
                          _colocar(h, i, ancho, alto, lado),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (sinSitio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in sinSitio)
                  _Disco(
                    key: Key('habitante-${h.clave}'),
                    habitante: h,
                    lado: 46,
                    color: estilo.color,
                    seleccionado: h.clave == _seleccion,
                    onTap: () => _tocarHabitante(h),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: Duration(
              milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220,
            ),
            child: seleccionado == null
                ? _Pista(color: estilo.color)
                : _Detalle(
                    key: ValueKey('detalle-${seleccionado.clave}'),
                    habitante: seleccionado,
                    cromos: seleccionado.cromosDelJuego(fichasZona),
                    fichaVista: _fichaVista ?? seleccionado.destacada.id,
                    color: estilo.color,
                    progreso: progreso,
                    onVerCromo: (id) {
                      context.sonidoToque();
                      setState(() => _fichaVista = id);
                    },
                    onJugar: () {
                      context.sonidoToque();
                      widget.abrirJuego(seleccionado.actividad);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _fondoDelMapa(String zonaId) {
    CustomPainter paisaje({bool soloDetalles = false}) =>
        PintorBiomasSantuarioDetallado(
          zonaId: zonaId,
          progresoAnim: _vida.value,
          efectoActivo: _efecto,
          modoAmbiente: _ambiente,
          conexiones: zonaId == 'cuerpo' ? conexionesCuerpo : const [],
          soloDetalles: soloDetalles,
        );
    return IlustracionEstatica(
      grupo: 'explorar',
      id: zonaId,
      respaldo: CustomPaint(painter: paisaje()),
      sobreImagen: Stack(
        fit: StackFit.expand,
        children: [
          if (_ambiente == 1)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99E99146), Color(0x00E99146)],
                  stops: [0, .66],
                ),
              ),
            ),
          CustomPaint(painter: paisaje(soloDetalles: true)),
        ],
      ),
    );
  }

  Widget _colocar(Habitante h, int i, double ancho, double alto, double lado) {
    var desplazamiento = Offset.zero;
    var escala = 1.0;
    if (h.descubierto && _vida.isAnimating) {
      final fase = ((_vida.value + i * .17) % 1) * 2 * math.pi;
      final amplitud = _efecto ? 1.4 : 1.0;
      (desplazamiento, escala) = switch (h.lugar.movimiento) {
        Movimiento.vuelo => (
          Offset(math.sin(fase) * 9, math.cos(fase * 2) * 4) * amplitud,
          1.0,
        ),
        Movimiento.nado => (
          Offset(math.cos(fase) * 10, math.sin(fase * 2) * 3) * amplitud,
          1.0,
        ),
        Movimiento.salto => (
          Offset(math.sin(fase) * 6, -math.sin(fase * 2).abs() * 8) *
              amplitud,
          1.0,
        ),
        Movimiento.paso => (
          Offset(math.sin(fase) * 7, -math.sin(fase * 3).abs() * 2.5) *
              amplitud,
          1.0,
        ),
        Movimiento.latido => (
          Offset.zero,
          1 + math.pow(math.sin(fase * 2).abs(), 6) * .08 * amplitud,
        ),
        Movimiento.quieto => (Offset(0, math.sin(fase) * 1.5), 1.0),
      };
    }
    if (_rebotando == h.clave && _rebote.isAnimating) {
      desplazamiento += Offset(0, -math.sin(_rebote.value * math.pi) * 12);
    }
    return Positioned(
      left: h.lugar.x * ancho - lado / 2,
      top: h.lugar.y * alto - lado / 2,
      width: lado,
      height: lado,
      child: Transform.translate(
        offset: desplazamiento,
        child: Transform.scale(
          scale: escala,
          child: _Disco(
            key: Key('habitante-${h.clave}'),
            habitante: h,
            lado: lado,
            color: _EstiloMundo.de(widget.zona.id).color,
            seleccionado: h.clave == _seleccion,
            onTap: () => _tocarHabitante(h),
          ),
        ),
      ),
    );
  }
}

class _EstiloMundo {
  const _EstiloMundo({
    required this.titulo,
    required this.subtitulo,
    required this.accion,
    required this.icono,
    required this.color,
    required this.tinta,
  });

  final String titulo;
  final String subtitulo;
  final String accion;
  final IconData icono;
  final Color color;
  final Color tinta;

  static _EstiloMundo de(String zonaId) => switch (zonaId) {
    'reserva' => const _EstiloMundo(
      titulo: 'La reserva viva',
      subtitulo: 'Cada juego despierta a un habitante. Tócalo para conocerlo.',
      accion: 'Alimentar',
      icono: Icons.restaurant_rounded,
      color: Color(0xFF10B981),
      tinta: Color(0xFF065F46),
    ),
    'invernadero' => const _EstiloMundo(
      titulo: 'El jardín del invernadero',
      subtitulo: 'Cada juego hace crecer algo nuevo. Tócalo para conocerlo.',
      accion: 'Regar',
      icono: Icons.water_drop_rounded,
      color: Color(0xFF16A34A),
      tinta: Color(0xFF14532D),
    ),
    _ => const _EstiloMundo(
      titulo: 'El cuerpo por dentro',
      subtitulo: 'Cada juego enciende una parte del cuerpo. Tócala para conocerla.',
      accion: 'Impulso',
      icono: Icons.bolt_rounded,
      color: Color(0xFF0284C7),
      tinta: Color(0xFF0C4A6E),
    ),
  };
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({
    required this.estilo,
    required this.conseguidas,
    required this.total,
    required this.ambiente,
    required this.onAccion,
    required this.onAmbiente,
  });

  final _EstiloMundo estilo;
  final int conseguidas;
  final int total;
  final int ambiente;
  final VoidCallback onAccion;
  final VoidCallback? onAmbiente;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tinta = colores.contenido(estilo.tinta);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Texto(
          estilo.titulo,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: tinta,
          ),
        ),
        Texto(
          estilo.subtitulo,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: colores.tenue,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              key: const Key('explorar-contador'),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: colores.superficie(estilo.color.withValues(alpha: .14)),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 14, color: tinta),
                  const SizedBox(width: 4),
                  Texto(
                    '$conseguidas/$total cromos',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: tinta,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('explorar-accion'),
              onPressed: onAccion,
              style: FilledButton.styleFrom(
                backgroundColor: colores.superficie(estilo.color),
                foregroundColor: colores.contenido(Colors.white),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              icon: Icon(estilo.icono, size: 16),
              label: Texto(
                estilo.accion,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (onAmbiente != null)
              OutlinedButton.icon(
                key: const Key('explorar-clima'),
                onPressed: onAmbiente,
                style: OutlinedButton.styleFrom(
                  foregroundColor: tinta,
                  side: BorderSide(color: colores.borde(estilo.color)),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  ambiente == 0
                      ? Icons.wb_sunny_rounded
                      : Icons.wb_twilight_rounded,
                  size: 16,
                ),
                label: Texto(
                  ambiente == 0 ? 'Mediodía' : 'Atardecer',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// El habitante en el dibujo: su cromo si ya se tiene y, si no, su silueta.
class _Disco extends StatelessWidget {
  const _Disco({
    required this.habitante,
    required this.lado,
    required this.color,
    required this.seleccionado,
    required this.onTap,
    super.key,
  });

  final Habitante habitante;
  final double lado;
  final Color color;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final h = habitante;
    final ficha = h.destacada;
    final descubierto = h.descubierto;
    final aro = seleccionado
        ? const Color(0xFFF59E0B)
        : descubierto
        ? color
        : Colors.white;
    final dibujo = SpriteEspecieSantuario(id: ficha.id, alto: lado * .78);
    final varios = h.fichas.length > 1;
    final conseguidas = h.fichas.where((f) => h.conseguidas.contains(f.id));
    return Semantics(
      button: true,
      selected: seleccionado,
      label: descubierto
          ? context.tr(ficha.titulo)
          : context.tr('Cromo por descubrir'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: seleccionado ? 1.14 : 1,
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 160,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: descubierto
                        ? colores.superficie(
                            Colors.white.withValues(alpha: .82),
                          )
                        : colores.superficie(
                            const Color(0xFFE2E8F0).withValues(alpha: .88),
                          ),
                    border: Border.all(
                      color: colores.borde(aro),
                      width: seleccionado ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .18),
                        offset: const Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Center(
                    child: descubierto
                        ? dibujo
                        : hayCromoWebp(ficha.id)
                        ? Opacity(
                            opacity: .75,
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF334155),
                                BlendMode.srcIn,
                              ),
                              child: dibujo,
                            ),
                          )
                        : Icon(
                            Icons.help_outline_rounded,
                            size: lado * .45,
                            color: const Color(0xFF64748B),
                          ),
                  ),
                ),
              ),
              if (!descubierto && hayCromoWebp(ficha.id))
                Positioned(
                  right: -2,
                  top: -2,
                  child: _Chapa(
                    texto: '?',
                    fondo: const Color(0xFF334155),
                    tinta: Colors.white,
                  ),
                ),
              if (varios)
                Positioned(
                  right: -6,
                  bottom: -4,
                  child: _Chapa(
                    texto: '${conseguidas.length}/${h.fichas.length}',
                    fondo: conseguidas.length == h.fichas.length
                        ? const Color(0xFFF59E0B)
                        : Colors.white,
                    tinta: const Color(0xFF0F172A),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chapa extends StatelessWidget {
  const _Chapa({required this.texto, required this.fondo, required this.tinta});

  final String texto;
  final Color fondo;
  final Color tinta;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: fondo,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: const Color(0xFF0F172A).withValues(alpha: .25)),
    ),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 9.5,
        height: 1.2,
        fontWeight: FontWeight.w900,
        color: tinta,
      ),
    ),
  );
}

class _Pista extends StatelessWidget {
  const _Pista({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: const ValueKey('explorar-pista'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Icon(Icons.touch_app_rounded, size: 20, color: colores.contenido(color)),
          const SizedBox(width: 8),
          Expanded(
            child: Texto(
              'Toca a cualquier habitante para conocerlo. Las siluetas son cromos que aún puedes conseguir.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colores.tenue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle({
    required this.habitante,
    required this.cromos,
    required this.fichaVista,
    required this.color,
    required this.progreso,
    required this.onVerCromo,
    required this.onJugar,
    super.key,
  });

  final Habitante habitante;
  final List<Ficha> cromos;
  final String fichaVista;
  final Color color;
  final Progreso progreso;
  final ValueChanged<String> onVerCromo;
  final VoidCallback onJugar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final ficha = cromos.where((f) => f.id == fichaVista).firstOrNull ??
        habitante.destacada;
    final tiene = progreso.fichaDesbloqueada(ficha.id);
    final acento = tiene ? color : const Color(0xFFF59E0B);
    final tinta = colores.tinta;
    return Container(
      key: const Key('detalle-habitante'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(
          tiene ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colores.borde(acento), width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colores.superficie(Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colores.borde(acento)),
                ),
                child: tiene
                    ? IlustracionFicha(id: ficha.id, alto: 54)
                    : hayCromoWebp(ficha.id)
                    ? ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF334155),
                          BlendMode.srcIn,
                        ),
                        child: IlustracionFicha(id: ficha.id, alto: 54),
                      )
                    : Icon(
                        Icons.lock_outline_rounded,
                        size: 30,
                        color: colores.contenido(const Color(0xFFD97706)),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      tiene ? ficha.titulo : '¿Quién será?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: tinta,
                      ),
                    ),
                    Texto(
                      '${habitante.lugar.lugar} · ${habitante.actividad.titulo}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: colores.contenido(acento),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Texto(
                      tiene
                          ? ficha.frase
                          : Progreso.pistaDesbloqueoFicha(ficha.id),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: colores.tenue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (tiene && ficha.curiosidad.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: colores.superficie(Colors.white),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 18,
                    color: colores.contenido(const Color(0xFFF59E0B)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Texto(
                      ficha.curiosidad,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tinta,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (cromos.length > 1) ...[
            const SizedBox(height: 10),
            Texto(
              'Cromos de este juego',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: colores.tenue,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in cromos)
                  _MiniCromo(
                    key: Key('explorar-cromo-${c.id}'),
                    ficha: c,
                    tiene: progreso.fichaDesbloqueada(c.id),
                    activo: c.id == ficha.id,
                    color: color,
                    onTap: () => onVerCromo(c.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const Key('explorar-jugar'),
              onPressed: onJugar,
              style: FilledButton.styleFrom(
                backgroundColor: colores.superficie(color),
                foregroundColor: colores.contenido(Colors.white),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Texto(
                'Jugar a «${habitante.actividad.titulo}»',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCromo extends StatelessWidget {
  const _MiniCromo({
    required this.ficha,
    required this.tiene,
    required this.activo,
    required this.color,
    required this.onTap,
    super.key,
  });

  final Ficha ficha;
  final bool tiene;
  final bool activo;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Semantics(
      button: true,
      selected: activo,
      label: tiene ? context.tr(ficha.titulo) : context.tr('Cromo por descubrir'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colores.superficie(
              tiene ? Colors.white : const Color(0xFFE2E8F0),
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colores.borde(
                activo ? const Color(0xFFF59E0B) : color.withValues(alpha: .4),
              ),
              width: activo ? 2.4 : 1.4,
            ),
          ),
          child: ExcludeSemantics(
            child: tiene
                ? IlustracionFicha(id: ficha.id, alto: 36)
                : Icon(
                    Icons.lock_rounded,
                    size: 18,
                    color: colores.contenido(const Color(0xFF64748B)),
                  ),
          ),
        ),
      ),
    );
  }
}
