import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/zona.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/explorar/lugares_explorar.dart';
import 'package:naturalmente/ui/explorar/mapa_explorar.dart';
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

/// Nivel de un cromo por su curso: 0 Fácil, 1 Medio, 2 Difícil.
int nivelDeCromo(Ficha ficha) => ficha.curso.startsWith('1')
    ? 0
    : ficha.curso.startsWith('3')
    ? 1
    : 2;

const _nombresNivel = ['Fácil', 'Medio', 'Difícil'];
const _coloresNivel = [Color(0xFF22C55E), Color(0xFFF59E0B), Color(0xFF8B5CF6)];

/// Paisaje de Explorar: cada juego del mundo despierta a un habitante.
///
/// Arriba, cuántos cromos hay de cada dificultad. En el mapa, cada habitante
/// en su sitio, con un punto por cromo de color de su nivel; los que faltan
/// se ven como siluetas. Al tocar uno se ve su cromo, los demás del juego y un
/// botón para jugar. Debajo, la guía de campo con todos los juegos en lista,
/// para buscarlos sin tener que acertar en el mapa.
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
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _rebote = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  final _claveMapa = GlobalKey();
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

  void _tocarHabitante(Habitante h, {bool desdeGuia = false}) {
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
    final reducido = MediaQuery.disableAnimationsOf(context);
    if (h.descubierto && !reducido) {
      _rebote.forward(from: 0);
    }
    if (desdeGuia && _claveMapa.currentContext != null) {
      Scrollable.ensureVisible(
        _claveMapa.currentContext!,
        duration: Duration(milliseconds: reducido ? 0 : 350),
        curve: Curves.easeOutCubic,
      );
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
    final seleccionado = todos.where((h) => h.clave == _seleccion).firstOrNull;
    final estilo = _EstiloMundo.de(zonaId);
    final colores = context.coloresNaturales;

    return Container(
      key: Key('explorar-$zonaId'),
      padding: const EdgeInsets.all(12),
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
            fichas: fichasZona,
            conseguida: progreso.fichaDesbloqueada,
            ambiente: _ambiente,
            onAccion: _accionGlobal,
            onAmbiente: zonaId == 'cuerpo'
                ? null
                : () {
                    context.sonidoSeleccion();
                    setState(() => _ambiente = (_ambiente + 1) % 4);
                  },
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            key: _claveMapa,
            builder: (context, restricciones) {
              final ancho = restricciones.maxWidth;
              final alto = (ancho * (zonaId == 'cuerpo' ? 1.15 : .88)).clamp(
                280.0,
                zonaId == 'cuerpo' ? 640.0 : 560.0,
              );
              final lado = (ancho * (zonaId == 'cuerpo' ? .10 : .12)).clamp(
                40.0,
                64.0,
              );
              return ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: alto,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_vida, _rebote]),
                    builder: (context, _) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: IlustracionEstatica(
                            grupo: 'explorar',
                            id: zonaId,
                            tinte: const [
                              null,
                              Color(0x38FB923C),
                              Color(0x7017203F),
                              Color(0x30FBBF92),
                            ][_ambiente],
                            sobreImagen: CustomPaint(
                              painter: PintorBiomasSantuarioDetallado(
                                zonaId: zonaId,
                                progresoAnim: _vida.value,
                                efectoActivo: _efecto,
                                modoAmbiente: _ambiente,
                                conexiones: conexionesCuerpo,
                                soloAnimacion: true,
                              ),
                            ),
                            respaldo: CustomPaint(
                              painter: zonaId == 'cuerpo'
                                  ? PintorBiomasSantuarioDetallado(
                                      zonaId: zonaId,
                                      progresoAnim: _vida.value,
                                      efectoActivo: _efecto,
                                      modoAmbiente: _ambiente,
                                      conexiones: conexionesCuerpo,
                                    )
                                  : PintorMapaExplorar(
                                      zonaId: zonaId,
                                      t: _vida.value,
                                      momento: const [1, 2, 3, 0][_ambiente],
                                      fiesta: _efecto,
                                    ),
                            ),
                          ),
                        ),
                        for (final (i, h) in habitantes.indexed)
                          _colocar(h, i, ancho, alto, lado, estilo.color),
                        if (seleccionado != null &&
                            habitantes.contains(seleccionado))
                          _rotulo(seleccionado, ancho, alto, lado),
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
                  SizedBox.square(
                    dimension: 46,
                    child: _Medallon(
                      key: Key('habitante-${h.clave}'),
                      habitante: h,
                      lado: 46,
                      color: estilo.color,
                      seleccionado: h.clave == _seleccion,
                      onTap: () => _tocarHabitante(h),
                    ),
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
                    onCerrar: () {
                      context.sonidoToque();
                      setState(() => _seleccion = null);
                    },
                    onJugar: () {
                      context.sonidoToque();
                      widget.abrirJuego(seleccionado.actividad);
                    },
                  ),
          ),
          const SizedBox(height: 14),
          _GuiaCampo(
            habitantes: todos,
            fichasZona: fichasZona,
            color: estilo.color,
            tinta: estilo.tinta,
            seleccion: seleccionado?.actividad.id,
            conseguida: progreso.fichaDesbloqueada,
            onTap: (h) => _tocarHabitante(h, desdeGuia: true),
          ),
        ],
      ),
    );
  }

  Offset _movimiento(Habitante h, int i) {
    var desplazamiento = Offset.zero;
    if (h.descubierto && _vida.isAnimating) {
      final fase = ((_vida.value * 2 + i * .17) % 1) * 2 * math.pi;
      final amplitud = _efecto ? 1.5 : 1.0;
      desplazamiento = switch (h.lugar.movimiento) {
        Movimiento.vuelo =>
          Offset(math.sin(fase) * 8, math.cos(fase * 2) * 4) * amplitud,
        Movimiento.nado =>
          Offset(math.cos(fase) * 9, math.sin(fase * 2) * 3) * amplitud,
        Movimiento.salto =>
          Offset(math.sin(fase) * 5, -math.sin(fase * 2).abs() * 8) * amplitud,
        Movimiento.paso =>
          Offset(math.sin(fase) * 6, -math.sin(fase * 3).abs() * 2.5) *
              amplitud,
        Movimiento.latido ||
        Movimiento.quieto => Offset(0, math.sin(fase) * 1.5),
      };
    }
    if (_rebotando == h.clave && _rebote.isAnimating) {
      desplazamiento += Offset(0, -math.sin(_rebote.value * math.pi) * 12);
    }
    return desplazamiento;
  }

  Widget _colocar(
    Habitante h,
    int i,
    double ancho,
    double alto,
    double lado,
    Color color,
  ) {
    var escala = 1.0;
    if (h.lugar.movimiento == Movimiento.latido &&
        h.descubierto &&
        _vida.isAnimating) {
      final fase = ((_vida.value * 2 + i * .17) % 1) * 2 * math.pi;
      escala = 1 + math.pow(math.sin(fase * 2).abs(), 6) * .08;
    }
    return Positioned(
      left: h.lugar.x * ancho - lado / 2,
      top: h.lugar.y * alto - lado / 2,
      width: lado,
      height: lado,
      child: Transform.translate(
        offset: _movimiento(h, i),
        child: Transform.scale(
          scale: escala,
          child: _Medallon(
            key: Key('habitante-${h.clave}'),
            habitante: h,
            lado: lado,
            color: color,
            seleccionado: h.clave == _seleccion,
            onTap: () => _tocarHabitante(h),
          ),
        ),
      ),
    );
  }

  /// El nombre del habitante elegido, encima de él en el mapa.
  Widget _rotulo(Habitante h, double ancho, double alto, double lado) {
    final colores = context.coloresNaturales;
    const anchoRotulo = 150.0;
    final x = (h.lugar.x * ancho - anchoRotulo / 2).clamp(
      4.0,
      ancho - anchoRotulo - 4,
    );
    final arriba = h.lugar.y > .2;
    final y = arriba
        ? h.lugar.y * alto - lado / 2 - 30
        : h.lugar.y * alto + lado / 2 + 10;
    return Positioned(
      left: x,
      top: y,
      width: anchoRotulo,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFF0F172A)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Texto(
              h.descubierto ? h.destacada.titulo : h.lugar.lugar,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: colores.contenido(Colors.white),
              ),
            ),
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
    required this.iconoMundo,
    required this.color,
    required this.tinta,
  });

  final String titulo;
  final String subtitulo;
  final String accion;
  final IconData icono;
  final IconData iconoMundo;
  final Color color;
  final Color tinta;

  static _EstiloMundo de(String zonaId) => switch (zonaId) {
    'reserva' => const _EstiloMundo(
      titulo: 'La reserva viva',
      subtitulo: 'Cada juego despierta a un habitante. Tócalo para conocerlo.',
      accion: 'Alimentar',
      icono: Icons.restaurant_rounded,
      iconoMundo: Icons.pets_rounded,
      color: Color(0xFF10B981),
      tinta: Color(0xFF065F46),
    ),
    'invernadero' => const _EstiloMundo(
      titulo: 'El jardín del invernadero',
      subtitulo: 'Cada juego hace crecer algo nuevo. Tócalo para conocerlo.',
      accion: 'Regar',
      icono: Icons.water_drop_rounded,
      iconoMundo: Icons.local_florist_rounded,
      color: Color(0xFF16A34A),
      tinta: Color(0xFF14532D),
    ),
    _ => const _EstiloMundo(
      titulo: 'El cuerpo por dentro',
      subtitulo:
          'Cada juego enciende una parte del cuerpo. Tócala para conocerla.',
      accion: 'Impulso',
      icono: Icons.bolt_rounded,
      iconoMundo: Icons.favorite_rounded,
      color: Color(0xFF0284C7),
      tinta: Color(0xFF0C4A6E),
    ),
  };
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({
    required this.estilo,
    required this.fichas,
    required this.conseguida,
    required this.ambiente,
    required this.onAccion,
    required this.onAmbiente,
  });

  final _EstiloMundo estilo;
  final List<Ficha> fichas;
  final bool Function(String) conseguida;
  final int ambiente;
  final VoidCallback onAccion;
  final VoidCallback? onAmbiente;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tinta = colores.contenido(estilo.tinta);
    final conseguidas = fichas.where((f) => conseguida(f.id)).length;
    final total = fichas.length;
    final porNivel = [
      for (var n = 0; n < 3; n++)
        (
          fichas.where((f) => nivelDeCromo(f) == n && conseguida(f.id)).length,
          fichas.where((f) => nivelDeCromo(f) == n).length,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colores.superficie(estilo.color.withValues(alpha: .14)),
              ),
              child: Icon(estilo.iconoMundo, color: tinta, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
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
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : conseguidas / total,
                  minHeight: 10,
                  backgroundColor: colores.superficie(
                    estilo.color.withValues(alpha: .14),
                  ),
                  color: colores.contenido(estilo.color),
                  semanticsLabel: context.tr('Cromos conseguidos'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              key: const Key('explorar-contador'),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var n = 0; n < 3; n++)
              _ChipNivel(
                key: Key('explorar-nivel-$n'),
                nivel: n,
                conseguidas: porNivel[n].$1,
                total: porNivel[n].$2,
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
                  const [
                    Icons.wb_sunny_rounded,
                    Icons.brightness_6_rounded,
                    Icons.dark_mode_rounded,
                    Icons.wb_twilight_rounded,
                  ][ambiente],
                  size: 16,
                ),
                label: Texto(
                  const [
                    'Mediodía',
                    'Atardecer',
                    'Noche',
                    'Amanecer',
                  ][ambiente],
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

/// Cuántos cromos de una dificultad se tienen, con sus estrellas.
class _ChipNivel extends StatelessWidget {
  const _ChipNivel({
    required this.nivel,
    required this.conseguidas,
    required this.total,
    super.key,
  });

  final int nivel;
  final int conseguidas;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = _coloresNivel[nivel];
    final completo = total > 0 && conseguidas == total;
    return Semantics(
      label:
          '${context.tr(_nombresNivel[nivel])}: '
          '${context.tr('{0}/{1} cromos').replaceFirst('{0}', '$conseguidas').replaceFirst('{1}', '$total')}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colores.superficie(
              completo ? color.withValues(alpha: .22) : const Color(0xFFF8FAFC),
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colores.borde(color)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var s = 0; s <= nivel; s++)
                Icon(
                  Icons.star_rounded,
                  size: 12,
                  color: colores.contenido(color),
                ),
              const SizedBox(width: 3),
              Text(
                '$conseguidas/$total',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: colores.tinta,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El habitante en el mapa: su dibujo si ya se tiene y, si no, su silueta.
/// Debajo, un punto por cromo del sitio, del color de su dificultad.
class _Medallon extends StatelessWidget {
  const _Medallon({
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
          scale: seleccionado ? 1.16 : 1,
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 160,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Sombra en el suelo.
              Positioned(
                left: lado * .15,
                right: lado * .15,
                bottom: -lado * .08,
                height: lado * .16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(lado),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: descubierto
                          ? [
                              colores.superficie(Colors.white),
                              colores.superficie(color.withValues(alpha: .18)),
                            ]
                          : [
                              colores.superficie(const Color(0xFFF1F5F9)),
                              colores.superficie(const Color(0xFFCBD5E1)),
                            ],
                    ),
                    border: Border.all(
                      color: colores.borde(aro),
                      width: seleccionado ? 3.2 : 2.2,
                    ),
                    boxShadow: [
                      if (seleccionado)
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(alpha: .55),
                          blurRadius: 10,
                        ),
                    ],
                  ),
                  child: Center(
                    child: _Retrato(habitante: h, lado: lado),
                  ),
                ),
              ),
              Positioned(
                left: -8,
                right: -8,
                bottom: -lado * .2,
                child: _Puntos(habitante: h, tamano: lado * .16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El dibujo de un habitante, o su silueta si todavía no se ha descubierto.
class _Retrato extends StatelessWidget {
  const _Retrato({required this.habitante, required this.lado});

  final Habitante habitante;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final ficha = habitante.destacada;
    final dibujo = SpriteEspecieSantuario(id: ficha.id, alto: lado * .74);
    if (habitante.descubierto) return dibujo;
    if (hayCromoWebp(ficha.id)) {
      return Opacity(
        opacity: .7,
        child: ColorFiltered(
          colorFilter: const ColorFilter.mode(
            Color(0xFF334155),
            BlendMode.srcIn,
          ),
          child: dibujo,
        ),
      );
    }
    return Icon(
      Icons.help_outline_rounded,
      size: lado * .45,
      color: const Color(0xFF64748B),
    );
  }
}

/// Un punto por cromo, del color de su dificultad: lleno si ya se tiene.
class _Puntos extends StatelessWidget {
  const _Puntos({required this.habitante, required this.tamano});

  final Habitante habitante;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final lado = tamano.clamp(7.0, 11.0);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final f in habitante.fichas)
            Container(
              width: lado,
              height: lado,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: habitante.conseguidas.contains(f.id)
                    ? _coloresNivel[nivelDeCromo(f)]
                    : Colors.white,
                border: Border.all(
                  color: _coloresNivel[nivelDeCromo(f)],
                  width: 1.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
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
          Icon(
            Icons.touch_app_rounded,
            size: 20,
            color: colores.contenido(color),
          ),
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
    required this.onCerrar,
    required this.onJugar,
    super.key,
  });

  final Habitante habitante;
  final List<Ficha> cromos;
  final String fichaVista;
  final Color color;
  final Progreso progreso;
  final ValueChanged<String> onVerCromo;
  final VoidCallback onCerrar;
  final VoidCallback onJugar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final ficha =
        cromos.where((f) => f.id == fichaVista).firstOrNull ??
        habitante.destacada;
    final tiene = progreso.fichaDesbloqueada(ficha.id);
    final nivel = nivelDeCromo(ficha);
    final acento = tiene ? color : _coloresNivel[nivel];
    final tinta = colores.tinta;
    return Container(
      key: const Key('detalle-habitante'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(
          tiene ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(acento), width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colores.superficie(Colors.white),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colores.borde(acento), width: 1.6),
                ),
                child: tiene
                    ? IlustracionFicha(id: ficha.id, alto: 70)
                    : hayCromoWebp(ficha.id)
                    ? ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF334155),
                          BlendMode.srcIn,
                        ),
                        child: IlustracionFicha(id: ficha.id, alto: 70),
                      )
                    : Icon(
                        Icons.lock_outline_rounded,
                        size: 34,
                        color: colores.contenido(const Color(0xFFD97706)),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Texto(
                            tiene ? ficha.titulo : '¿Quién será?',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: tinta,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('detalle-cerrar'),
                          onPressed: onCerrar,
                          visualDensity: VisualDensity.compact,
                          tooltip: context.tr('Cerrar'),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Etiqueta(
                          texto: _nombresNivel[nivel],
                          color: _coloresNivel[nivel],
                        ),
                        Texto(
                          habitante.lugar.lugar,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: colores.tenue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Texto(
                      tiene
                          ? ficha.frase
                          : Progreso.pistaDesbloqueoFicha(ficha.id),
                      style: TextStyle(
                        fontSize: 13,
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
                    onTap: () => onVerCromo(c.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('explorar-jugar'),
            onPressed: onJugar,
            style: FilledButton.styleFrom(
              backgroundColor: colores.superficie(color),
              foregroundColor: colores.contenido(Colors.white),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Texto(
              'Jugar a «${habitante.actividad.titulo}»',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colores.superficie(color.withValues(alpha: .16)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.borde(color)),
      ),
      child: Texto(
        texto,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: colores.tinta,
        ),
      ),
    );
  }
}

class _MiniCromo extends StatelessWidget {
  const _MiniCromo({
    required this.ficha,
    required this.tiene,
    required this.activo,
    required this.onTap,
    super.key,
  });

  final Ficha ficha;
  final bool tiene;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = _coloresNivel[nivelDeCromo(ficha)];
    return Semantics(
      button: true,
      selected: activo,
      label: tiene
          ? context.tr(ficha.titulo)
          : context.tr('Cromo por descubrir'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colores.superficie(
                  tiene ? Colors.white : const Color(0xFFE2E8F0),
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colores.borde(
                    activo ? const Color(0xFFF59E0B) : color,
                  ),
                  width: activo ? 2.6 : 1.6,
                ),
              ),
              child: ExcludeSemantics(
                child: tiene
                    ? IlustracionFicha(id: ficha.id, alto: 42)
                    : Icon(
                        Icons.lock_rounded,
                        size: 18,
                        color: colores.contenido(const Color(0xFF64748B)),
                      ),
              ),
            ),
            const SizedBox(height: 3),
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var s = 0; s <= nivelDeCromo(ficha); s++)
                    Icon(
                      Icons.star_rounded,
                      size: 11,
                      color: colores.contenido(color),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Todos los juegos del mundo en lista, con sus cromos por dificultad.
class _GuiaCampo extends StatelessWidget {
  const _GuiaCampo({
    required this.habitantes,
    required this.fichasZona,
    required this.color,
    required this.tinta,
    required this.seleccion,
    required this.conseguida,
    required this.onTap,
  });

  final List<Habitante> habitantes;
  final List<Ficha> fichasZona;
  final Color color;
  final Color tinta;
  final String? seleccion;
  final bool Function(String) conseguida;
  final void Function(Habitante) onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    // Un juego por fila aunque tenga varios sitios (los animales del hogar):
    // se elige el sitio de su cromo más avanzado.
    final porJuego = <String, Habitante>{};
    for (final h in habitantes) {
      final previo = porJuego[h.actividad.id];
      if (previo == null || (!previo.descubierto && h.descubierto)) {
        porJuego[h.actividad.id] = h;
      }
    }
    return Column(
      key: const Key('explorar-guia'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.menu_book_rounded,
              size: 18,
              color: colores.contenido(tinta),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Texto(
                'Guía de campo',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(tinta),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, restricciones) {
            final letra = MediaQuery.textScalerOf(context).scale(10) / 10;
            final columnas = restricciones.maxWidth / letra >= 560
                ? 3
                : restricciones.maxWidth / letra >= 330
                ? 2
                : 1;
            final ancho =
                (restricciones.maxWidth - 8 * (columnas - 1)) / columnas;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in porJuego.values)
                  SizedBox(
                    width: ancho,
                    child: _EntradaGuia(
                      key: Key('guia-${h.actividad.id}'),
                      habitante: h,
                      cromos: h.cromosDelJuego(fichasZona),
                      conseguida: conseguida,
                      color: color,
                      seleccionada: seleccion == h.actividad.id,
                      onTap: () => onTap(h),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _EntradaGuia extends StatelessWidget {
  const _EntradaGuia({
    required this.habitante,
    required this.cromos,
    required this.conseguida,
    required this.color,
    required this.seleccionada,
    required this.onTap,
    super.key,
  });

  final Habitante habitante;
  final List<Ficha> cromos;
  final bool Function(String) conseguida;
  final Color color;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tiene = cromos.where((f) => conseguida(f.id)).length;
    final completo = tiene == cromos.length;
    return Material(
      color: colores.superficie(
        seleccionada
            ? const Color(0xFFFEF3C7)
            : completo
            ? color.withValues(alpha: .10)
            : const Color(0xFFF8FAFC),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colores.borde(
            seleccionada ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
          ),
          width: seleccionada ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 40,
                child: Center(child: _Retrato(habitante: habitante, lado: 44)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      habitante.actividad.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        color: colores.tinta,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final f in cromos)
                          Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: Icon(
                              conseguida(f.id)
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 15,
                              color: colores.contenido(
                                _coloresNivel[nivelDeCromo(f)],
                              ),
                            ),
                          ),
                        const SizedBox(width: 2),
                        Text(
                          '$tiene/${cromos.length}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: colores.tenue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
