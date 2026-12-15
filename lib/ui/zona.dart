import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/curiosidades.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/zona.dart';
import 'package:naturalmente/ui/accion_natu.dart';
import 'package:naturalmente/ui/adivinanza.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/carrera.dart';
import 'package:naturalmente/ui/circulacion.dart';
import 'package:naturalmente/ui/cromos_zona.dart';
import 'package:naturalmente/ui/cuidados.dart';
import 'package:naturalmente/ui/dia_natu.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/digestion.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/explorar/paisaje_explorar.dart';
import 'package:naturalmente/ui/germinacion.dart';
import 'package:naturalmente/ui/herbario.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:naturalmente/ui/laboratorio_zona.dart';
import 'package:naturalmente/ui/linterna.dart';
import 'package:naturalmente/ui/memoria.dart';
import 'package:naturalmente/ui/nacimiento.dart';
import 'package:naturalmente/ui/oscuras.dart';
import 'package:naturalmente/ui/pelicula.dart';
import 'package:naturalmente/ui/plato.dart';
import 'package:naturalmente/ui/rescate.dart';
import 'package:naturalmente/ui/respiracion.dart';
import 'package:naturalmente/ui/savia.dart';
import 'package:naturalmente/ui/sentidos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/vida.dart';
import 'package:naturalmente/ui/vivo.dart';

/// Abre el juego de [actividad]. Con [reemplazar], ocupa el sitio del juego
/// actual (al recomendar otro desde el cierre), sin volver a sonar.
void abrirActividad(
  BuildContext context,
  Actividad actividad, {
  bool reemplazar = false,
}) {
  if (!reemplazar) context.sonidoToque();
  final navegador = Navigator.of(context);
  final ruta = MaterialPageRoute<void>(
    builder: (_) => paginaDeActividad(actividad),
  );
  if (reemplazar) {
    navegador.pushReplacement(ruta);
  } else {
    navegador.push(ruta);
  }
}

/// La pantalla del juego de [actividad], según su tipo.
Widget paginaDeActividad(Actividad actividad) => switch (actividad.tipo) {
  'ecosistema' => EcosistemaPage(actividad: actividad),
  'herbario' => HerbarioPage(actividad: actividad),
  'nacimiento' => NacimientoPage(actividad: actividad),
  'viaje' => ViajePage(actividad: actividad),
  'rescate' => RescatePage(actividad: actividad),
  'carrera' => CarreraPage(actividad: actividad),
  'linterna' => LinternaPage(actividad: actividad),
  'pelicula' => PeliculaPage(actividad: actividad),
  'oscuras' => OscurasPage(actividad: actividad),
  'germinacion' => GerminacionPage(actividad: actividad),
  'memoria' => MemoriaPage(actividad: actividad),
  'adivinanza' => AdivinanzaPage(actividad: actividad),
  'vivo' => VivoPage(actividad: actividad),
  'respiracion' => RespiracionPage(actividad: actividad),
  'cuidados' => CuidadosPage(actividad: actividad),
  'dia' => DiaNatuPage(actividad: actividad),
  'circulacion' => CirculacionPage(actividad: actividad),
  'savia' => SaviaPage(actividad: actividad),
  'sentidos' => SentidosPage(actividad: actividad),
  'vida' => VidaPage(actividad: actividad),
  'plato' => PlatoPage(actividad: actividad),
  _ => JuegoPage(actividad: actividad),
};

const _destacadosReserva = [
  'hogar',
  'nacimiento',
  'ecosistemas',
  'cuida-reserva',
];

/// Los juegos de un mundo en el orden en que se enseñan. En la reserva van
/// primero los destacados.
List<Actividad> ordenarActividadesMundo(
  String zona,
  List<Actividad> actividades,
) {
  if (zona != 'reserva') return actividades;
  return [
    for (final id in _destacadosReserva)
      ...actividades.where((actividad) => actividad.id == id),
    ...actividades.where(
      (actividad) => !_destacadosReserva.contains(actividad.id),
    ),
  ];
}

class ZonaPage extends StatefulWidget {
  const ZonaPage({required this.zona, this.primeraVisita = true, super.key});

  final bool primeraVisita;

  final Zona zona;

  @override
  State<ZonaPage> createState() => _ZonaPageState();
}

class _ZonaPageState extends State<ZonaPage>
    with SingleTickerProviderStateMixin {
  static const _duracionCambio = Duration(milliseconds: 180);
  static const _paso = Duration(milliseconds: 90);
  static const _aparicion = Duration(milliseconds: 420);
  late final _entrada = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.primeraVisita || MediaQuery.disableAnimationsOf(context)) {
      _entrada.value = 1;
    } else if (_entrada.isDismissed) {
      final total = Alcance.of(context).catalogo
          .actividadesDe(widget.zona.id)
          .length;
      _entrada.duration = _aparicion + _paso * (total - 1);
      _entrada.forward();
    }
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  // Un único reloj para todas las tarjetas, en el mismo orden que el Wrap.
  Animation<double> _aparicionJuego(int indice) {
    final total = _entrada.duration!.inMilliseconds;
    final inicio = _paso.inMilliseconds * indice;
    return _entrada.drive(
      CurveTween(
        curve: Interval(
          inicio / total,
          (inicio + _aparicion.inMilliseconds) / total,
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  bool _explorar = false;
  bool _haCambiadoPestana = false;

  void _seleccionar(bool explorar) {
    if (_explorar == explorar) return;
    _entrada.value = 1;
    context.sonidoToque();
    setState(() {
      _explorar = explorar;
      _haCambiadoPestana = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final zona = widget.zona;
    final alcance = Alcance.of(context);
    final colores = context.coloresNaturales;
    final reducido = MediaQuery.disableAnimationsOf(context);
    final duracion = reducido ? Duration.zero : _duracionCambio;
    final animarContenido = _haCambiadoPestana && !reducido;
    final actividades = ordenarActividadesMundo(
      zona.id,
      alcance.catalogo.actividadesDe(zona.id),
    );
    final fichas = alcance.catalogo.fichasDe(zona.id);

    return Scaffold(
      backgroundColor: colores.oscuro ? colores.fondo : const Color(0xFFFAF5EC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: LayoutBuilder(
              builder: (context, medidas) {
                final ilustracionAlta = (medidas.maxWidth / 3.55).clamp(
                  42.0,
                  medidas.maxHeight < 520 ? 58.0 : 146.0,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                      child: CabeceraMundo(titulo: zona.nombre),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: _ArteMundo(
                        'paisaje-${zona.id}',
                        alto: ilustracionAlta,
                        fit: zona.id == 'reserva'
                            ? BoxFit.cover
                            : BoxFit.contain,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 9, 12, 7),
                      child: _PestanasMundo(
                        explorar: _explorar,
                        duracion: duracion,
                        seleccionar: _seleccionar,
                      ),
                    ),
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_explorar),
                        tween: Tween(begin: animarContenido ? 0 : 1, end: 1),
                        duration: animarContenido ? duracion : Duration.zero,
                        curve: Curves.easeOutCubic,
                        builder: (context, avance, child) => Opacity(
                          opacity: avance,
                          child: Transform.translate(
                            offset: Offset(0, (1 - avance) * 6),
                            transformHitTests: false,
                            child: child,
                          ),
                        ),
                        child: _ContenidoMundo(
                          zona: zona,
                          explorar: _explorar,
                          actividades: actividades,
                          entrada: _entrada.isCompleted
                              ? null
                              : _aparicionJuego,
                          fichas: fichas,
                          progreso: alcance.progreso,
                          abrirJuego: (actividad) {
                            _entrada.value = 1;
                            abrirActividad(context, actividad);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Navegación y rótulo de las pantallas de los mundos y de los cromos.
class CabeceraMundo extends StatelessWidget {
  const CabeceraMundo({
    required this.titulo,
    this.tamano = 34,
    this.mostrarVolver = true,
    this.sobreFondo = false,
    super.key,
  });

  final String titulo;
  final double tamano;
  final bool mostrarVolver;

  /// Sobre un fondo oscuro a pantalla completa: título blanco y botón de
  /// volver de papel con canto de latón, como el marco de los cromos.
  final bool sobreFondo;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Row(
      children: [
        if (mostrarVolver) ...[
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            style: IconButton.styleFrom(
              backgroundColor: sobreFondo
                  ? const Color(0xFFFBF2DA)
                  : colores.fondoAcierto,
              foregroundColor: sobreFondo
                  ? const Color(0xFF6B4A12)
                  : colores.acierto,
              side: BorderSide(
                color: sobreFondo ? const Color(0xFFC9973E) : colores.acierto,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 25),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Texto(
              titulo,
              style: _estiloMundo(
                sobreFondo ? Colors.white : colores.tinta,
                tamano,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

TextStyle _estiloMundo(Color color, double tamano) => TextStyle(
  fontFamily: 'NunitoInicio',
  color: color,
  fontSize: tamano,
  fontWeight: FontWeight.w900,
  height: 1.12,
);

class _PestanasMundo extends StatelessWidget {
  const _PestanasMundo({
    required this.explorar,
    required this.duracion,
    required this.seleccionar,
  });

  final bool explorar;
  final Duration duracion;
  final ValueChanged<bool> seleccionar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colores.contorno, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, medidas) => Stack(
            children: [
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: explorar
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  duration: duracion,
                  curve: Curves.easeOutCubic,
                  child: SizedBox(
                    width: medidas.maxWidth / 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colores.fondoAcierto,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: colores.acierto, width: 2),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 2),
                            color: colores.sombra(colores.acierto),
                          ),
                        ],
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (id, titulo, esExplorar) in [
                    ('jugar', 'Jugar', false),
                    ('explorar', 'Explorar', true),
                  ])
                    Expanded(
                      child: Semantics(
                        selected: explorar == esExplorar,
                        button: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: Key('mundo-$id'),
                            borderRadius: BorderRadius.circular(17),
                            onTap: () => seleccionar(esExplorar),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 7,
                                horizontal: 5,
                              ),
                              child: Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.center,
                                  spacing: 7,
                                  runSpacing: 3,
                                  children: [
                                    _ArteMundo(id, ancho: 48, alto: 43),
                                    Texto(
                                      titulo,
                                      style: _estiloMundo(colores.tinta, 21),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContenidoMundo extends StatelessWidget {
  const _ContenidoMundo({
    required this.zona,
    required this.explorar,
    required this.actividades,
    required this.entrada,
    required this.fichas,
    required this.progreso,
    required this.abrirJuego,
  });

  final Zona zona;
  final bool explorar;
  final List<Actividad> actividades;
  final Animation<double> Function(int)? entrada;
  final List<Ficha> fichas;
  final Progreso progreso;
  final ValueChanged<Actividad> abrirJuego;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return SingleChildScrollView(
      key: PageStorageKey(
        'mundo-${zona.id}-${explorar ? 'explorar' : 'jugar'}',
      ),
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
      child: ListenableBuilder(
        listenable: progreso,
        builder: (context, _) => explorar
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Texto('Explorar', style: _estiloMundo(colores.tinta, 23)),
                  const SizedBox(height: 8),
                  PaisajeExplorar(zona: zona, abrirJuego: abrirJuego),
                  const SizedBox(height: 12),
                  TarjetaAccesoLaboratorio(zona: zona),
                  const SizedBox(height: 12),
                  ResumenCromosZona(
                    zona: zona,
                    fichas: fichas,
                    progreso: progreso,
                  ),
                ],
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 14),
                    child: Wrap(
                      spacing: 22,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: [
                        _IndicadorMundo(
                          icono: Icons.star_rounded,
                          color: const Color(0xFFD9A21B),
                          texto:
                              'Estrellas: ${progreso.totalNivelesSuperados(actividades)}/${progreso.totalMaxNiveles(actividades)}',
                        ),
                        _IndicadorMundo(
                          icono: Icons.flag_rounded,
                          color: colores.acierto,
                          texto:
                              'Misiones: ${actividades.where(progreso.actividadHecha).length}/${actividades.length}',
                        ),
                      ],
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, medidas) {
                      const hueco = 9.0;
                      final escala = MediaQuery.textScalerOf(context).scale(17);
                      final unaColumna = medidas.maxWidth < 285 || escala > 25;
                      final ancho = unaColumna
                          ? medidas.maxWidth
                          : (medidas.maxWidth - hueco) / 2;
                      final arte = (ancho * .49).clamp(74.0, 130.0);
                      // Nombre y dibujo no cambian de alto: las estrellas van debajo.
                      final alto = arte + escala * 2.65 + 15 + _altoEstrellas;
                      return Wrap(
                        spacing: hueco,
                        runSpacing: 11,
                        children: [
                          for (var i = 0; i < actividades.length; i++)
                            SizedBox(
                              width: ancho,
                              height: alto,
                              child: _TarjetaJuegoMundo(
                                entrada: entrada?.call(i),
                                actividad: actividades[i],
                                orden: i,
                                altoArte: arte,
                                nivelesHechos: progreso.nivelesHechosDe(
                                  actividades[i],
                                ),
                                onTap: () => abrirJuego(actividades[i]),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Texto(
                    'Cambia entre Jugar y Explorar cuando quieras.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colores.tenue, fontSize: 13),
                  ),
                ],
              ),
      ),
    );
  }
}

class _IndicadorMundo extends StatelessWidget {
  const _IndicadorMundo({
    required this.icono,
    required this.color,
    required this.texto,
  });

  final IconData icono;
  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: color, size: 19),
        const SizedBox(width: 4),
        Flexible(
          child: Texto(
            texto,
            style: TextStyle(
              color: context.coloresNaturales.tenue,
              fontFamily: 'NunitoInicio',
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _TarjetaJuegoMundo extends StatefulWidget {
  const _TarjetaJuegoMundo({
    required this.entrada,
    required this.actividad,
    required this.orden,
    required this.altoArte,
    required this.nivelesHechos,
    required this.onTap,
  });

  final Actividad actividad;
  final Animation<double>? entrada;
  final int orden;
  final double altoArte;

  /// Un valor por nivel (Fácil, Medio, Difícil): true si ya está superado.
  final List<bool> nivelesHechos;
  final VoidCallback onTap;

  @override
  State<_TarjetaJuegoMundo> createState() => _TarjetaJuegoMundoState();
}

class _TarjetaJuegoMundoState extends State<_TarjetaJuegoMundo> {
  int? _puntero;
  Offset _inicio = Offset.zero;

  void _presionar(PointerDownEvent evento) {
    if (_puntero != null || evento.buttons != kPrimaryButton) return;
    _inicio = evento.position;
    setState(() => _puntero = evento.pointer);
  }

  void _soltar(PointerEvent evento) {
    if (_puntero == evento.pointer) setState(() => _puntero = null);
  }

  void _desplazar(PointerMoveEvent evento) {
    if ((evento.position - _inicio).distanceSquared > kTouchSlop * kTouchSlop) {
      _soltar(evento);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final reducido = MediaQuery.disableAnimationsOf(context);
    final pulsada = _puntero != null;
    const paletas = [
      (Color(0xFFE1F3D7), Color(0xFF29B45B)),
      (Color(0xFFFFE8CA), Color(0xFFF69A3B)),
      (Color(0xFFD8F0FC), Color(0xFF36B6F5)),
      (Color(0xFFEAF2CD), Color(0xFF9ABC36)),
    ];
    final (fondo, borde) = paletas[widget.orden % paletas.length];
    final radio = BorderRadius.circular(20);
    const recorrido = 3.0;
    final tarjeta = Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          top: recorrido,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colores.sombra(
                Color.alphaBlend(const Color(0x38000000), borde),
              ),
              borderRadius: radio,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: recorrido),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: pulsada && !reducido ? recorrido : 0),
            duration: reducido
                ? Duration.zero
                : Duration(milliseconds: pulsada ? 65 : 100),
            curve: Curves.easeOutCubic,
            builder: (context, distancia, child) => Transform.translate(
              offset: Offset(0, distancia),
              transformHitTests: false,
              child: child,
            ),
            child: Material(
              color: colores.superficie(fondo),
              shape: RoundedRectangleBorder(
                borderRadius: radio,
                side: BorderSide(color: colores.borde(borde), width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Listener(
                onPointerDown: _presionar,
                onPointerMove: _desplazar,
                onPointerUp: _soltar,
                onPointerCancel: _soltar,
                child: InkWell(
                  key: Key('juego-${widget.actividad.id}'),
                  onTap: widget.onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ArteMundo(widget.actividad.id, alto: widget.altoArte),
                        Expanded(
                          child: Center(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: colores.tarjeta.withValues(alpha: .65),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 3,
                              ),
                              child: Texto(
                                widget.actividad.titulo,
                                textAlign: TextAlign.center,
                                style: _estiloMundo(colores.tinta, 17),
                              ),
                            ),
                          ),
                        ),
                        _EstrellasNiveles(
                          key: Key('estrellas-${widget.actividad.id}'),
                          hechos: widget.nivelesHechos,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    final entrada = widget.entrada;
    if (entrada == null) return tarjeta;
    return FadeTransition(
      key: Key('entrada-juego-${widget.actividad.id}'),
      opacity: entrada,
      alwaysIncludeSemantics: true,
      child: SlideTransition(
        position: entrada.drive(
          Tween(begin: const Offset(0, .085), end: Offset.zero),
        ),
        transformHitTests: false,
        child: tarjeta,
      ),
    );
  }
}

class _ArteMundo extends StatelessWidget {
  const _ArteMundo(
    this.id, {
    this.ancho,
    required this.alto,
    this.fit = BoxFit.contain,
  });

  final String id;
  final double? ancho;
  final double alto;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/mundos/$id.webp',
    height: alto,
    width: ancho,
    fit: fit,
    excludeFromSemantics: true,
    frameBuilder: aparicionSuave,
  );
}

/// Alto que ocupa la fila de estrellas bajo el nombre del juego.
const _altoEstrellas = 24.0;

/// Una estrella por nivel (Fácil, Medio, Difícil) justo debajo del nombre de
/// cada juego: amarilla si el nivel está superado y gris si no.
class _EstrellasNiveles extends StatelessWidget {
  const _EstrellasNiveles({required this.hechos, super.key});

  final List<bool> hechos;

  @override
  Widget build(BuildContext context) {
    final superados = hechos.where((hecho) => hecho).length;
    return Semantics(
      label:
          '${context.traducir('Niveles superados')}: $superados/${hechos.length}',
      excludeSemantics: true,
      child: SizedBox(
        height: _altoEstrellas,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final hecho in hechos)
              Icon(
                Icons.star_rounded,
                size: 20,
                // Colores fijos: el tema oscuro aclararía el gris y el dorado.
                color: hecho
                    ? const Color(0xFFD9A21B)
                    : const Color(0xFF898989),
              ),
          ],
        ),
      ),
    );
  }
}

void mostrarDetalleFicha(
  BuildContext context,
  Ficha ficha, {
  required bool desbloqueada,
}) {
  if (desbloqueada) {
    context.sonidoDescubrimiento();
  } else {
    context.sonidoPista();
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.coloresNaturales.superficie(
      const Color(0xFFFDFBF7),
    ),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      desbloqueada
                          ? const Color(0xFFFFFBEB)
                          : const Color(0xFFE2E8F0),
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: context.coloresNaturales.borde(
                        desbloqueada
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFFCBD5E1),
                      ),
                      width: 2,
                    ),
                  ),
                  child: desbloqueada
                      ? IlustracionFicha(id: ficha.id, alto: 54)
                      : Icon(
                          Icons.lock_rounded,
                          size: 34,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF64748B),
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Texto(
                        desbloqueada
                            ? 'CROMO DESBLOQUEADO · ${ficha.curso.toUpperCase()}'
                            : 'CROMO POR DESCUBRIR · ${ficha.curso.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontFamily: 'NunitoInicio',
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                          color: context.coloresNaturales.contenido(
                            desbloqueada
                                ? const Color(0xFF15803D)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Texto(
                        ficha.titulo,
                        style: _estiloMundo(context.coloresNaturales.tinta, 26),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (desbloqueada) ...[
              TarjetaFichaEnciclopedica(fichaId: ficha.id),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(Colors.white),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: context.coloresNaturales.borde(
                      const Color(0xFFE2DEC9),
                    ),
                    width: 2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF16A34A),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Texto(
                        ficha.frase,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF1E293B),
                          ),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Burbuja(
                quien: 'Dato curioso de Natu',
                frase: ficha.curiosidad,
                gesto: 'feliz',
              ),
              _CuriosidadesJugando(fichaId: ficha.id),
            ] else
              Burbuja(
                quien: 'Pista de Natu',
                frase:
                    '¡Aún no tienes este cromo! ${Progreso.pistaDesbloqueoFicha(ficha.id)}',
                gesto: 'pista',
              ),
            const SizedBox(height: 16),
            AccionNatu(
              key: const Key('cerrar-detalle-ficha'),
              icono: Icons.check_rounded,
              titulo: desbloqueada ? '¡Genial!' : '¡Voy a descubrirlo!',
              onTap: () {
                context.sonidoToque();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Las curiosidades que se han ido descubriendo en el juego de este cromo.
class _CuriosidadesJugando extends StatelessWidget {
  const _CuriosidadesJugando({required this.fichaId});

  final String fichaId;

  @override
  Widget build(BuildContext context) {
    final curiosidades = curiosidadesDeFicha(
      Alcance.of(context).catalogo,
      fichaId,
    );
    if (curiosidades.isEmpty) return const SizedBox.shrink();
    final colores = context.coloresNaturales;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        key: const Key('curiosidades-jugando'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        decoration: BoxDecoration(
          color: colores.superficie(const Color(0xFFFFFBEB)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colores.borde(const Color(0xFFF59E0B)),
            width: 1.6,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: colores.contenido(const Color(0xFFB45309)),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Texto(
                    'Lo que has descubierto jugando',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: colores.contenido(const Color(0xFF92400E)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final curiosidad in curiosidades)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (curiosidad.titulo.isNotEmpty)
                      Texto(
                        curiosidad.titulo,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: colores.tinta,
                        ),
                      ),
                    Texto(
                      curiosidad.texto,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: colores.contenido(const Color(0xFF334155)),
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
}
