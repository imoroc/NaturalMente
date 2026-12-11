part of '../laboratorio_zona.dart';

// ============================================================================
// 1. RESERVA DE ANIMALES: EXPEDICIÓN DÍA Y NOCHE
// ============================================================================
//
// El paisaje es el mismo mapa de Explorar. Se elige una hora (amanecer,
// mediodía, atardecer o noche) y se observa quién está despierto; de noche
// solo se ve lo que alumbra la linterna, y los ojos que brillan en la
// oscuridad son de animales despiertos. Cada observación se apunta en el
// cuaderno de campo y, al ver a un animal a las cuatro horas, el cuaderno
// dice si es diurno, nocturno, crepuscular o activo día y noche.

const _momentosReserva = ['Amanecer', 'Mediodía', 'Atardecer', 'Noche'];
const _iconosMomento = [
  Icons.wb_twilight_rounded,
  Icons.light_mode_rounded,
  Icons.brightness_6_rounded,
  Icons.dark_mode_rounded,
];
const _coloresMomento = [
  Color(0xFFF472B6),
  Color(0xFFFACC15),
  Color(0xFFF97316),
  Color(0xFF818CF8),
];

class _AnimalReservaInfo {
  const _AnimalReservaInfo({
    required this.id,
    required this.nombre,
    required this.habitat,
    required this.posicion,
    required this.activo,
    required this.conducta,
    required this.porque,
  });

  final String id;
  final String nombre;
  final String habitat;

  /// Sitio en el mapa de la reserva, de 0 a 1.
  final Offset posicion;

  /// Si está despierto al amanecer, a mediodía, al atardecer y de noche.
  final List<bool> activo;

  /// Qué hace a cada una de las cuatro horas.
  final List<String> conducta;
  final String porque;

  String get patron => switch ((activo[1], activo[3])) {
    (true, true) => 'Activo día y noche',
    (true, false) => 'Diurno',
    (false, true) => 'Nocturno',
    (false, false) => 'Crepuscular',
  };
}

const _patronesReserva = {
  'Diurno': 'Despierto con la luz del sol; duerme de noche.',
  'Nocturno': 'Duerme de día y sale cuando oscurece.',
  'Crepuscular': 'Se mueve sobre todo al amanecer y al atardecer.',
  'Activo día y noche': 'Nunca duerme del todo, sino que descansa a ratos.',
};

const _animalesReserva = <_AnimalReservaInfo>[
  _AnimalReservaInfo(
    id: 'tucan',
    nombre: 'Tucán',
    habitat: 'Copa de la selva',
    posicion: Offset(.11, .22),
    activo: [true, true, true, false],
    conducta: [
      'Se despierta con la primera luz y llama a su grupo.',
      'Salta de rama en rama y coge la fruta con su pico largo y ligero.',
      'Come las últimas frutas antes de volver a su hueco del árbol.',
      'Duerme en un hueco del tronco con el pico apoyado en la espalda.',
    ],
    porque: 'Su comida, la fruta, se encuentra mirando, por eso la busca cuando hay luz.',
  ),
  _AnimalReservaInfo(
    id: 'aguila',
    nombre: 'Águila real',
    habitat: 'Riscos de la montaña',
    posicion: Offset(.55, .17),
    activo: [false, true, true, false],
    conducta: [
      'Espera posada en el risco, porque el aire aún está frío y no la sube.',
      'El sol calienta el aire, que sube y la eleva sin batir las alas.',
      'Da una última vuelta de caza mirando el suelo desde lo alto.',
      'Duerme posada en una repisa del risco, lejos de todo.',
    ],
    porque: 'Caza con la vista y planea sobre el aire caliente que sube cuando el sol calienta el suelo.',
  ),
  _AnimalReservaInfo(
    id: 'pinguino',
    nombre: 'Pingüino',
    habitat: 'Costa helada',
    posicion: Offset(.87, .25),
    activo: [true, true, true, false],
    conducta: [
      'Sale de la colonia y camina en fila hacia el agua.',
      'Se zambulle y «vuela» bajo el agua con sus alas en forma de aleta.',
      'Vuelve a la orilla con el estómago lleno para sus crías.',
      'Duerme apretado contra los demás para no perder calor.',
    ],
    porque: 'Busca peces con la vista, y bajo el agua se ve mejor cuando entra la luz del sol.',
  ),
  _AnimalReservaInfo(
    id: 'zorro',
    nombre: 'Zorro',
    habitat: 'Claro del bosque',
    posicion: Offset(.30, .40),
    activo: [true, false, true, true],
    conducta: [
      'Vuelve a su madriguera después de cazar toda la noche.',
      'Duerme enroscado, tapándose el hocico con la cola.',
      'Sale de la madriguera y empieza a buscar ratones.',
      'Caza a oscuras, porque oye a un ratón moverse bajo la hierba.',
    ],
    porque: 'Caza ratones, que salen de noche; su oído fino y sus ojos le dejan cazar a oscuras.',
  ),
  _AnimalReservaInfo(
    id: 'mariposa',
    nombre: 'Mariposa',
    habitat: 'Pradera florida',
    posicion: Offset(.52, .41),
    activo: [false, true, true, false],
    conducta: [
      'Abre las alas al sol, porque todavía está fría y no puede volar.',
      'Vuela de flor en flor y chupa el néctar con su trompa.',
      'Se posa en una flor alta para aprovechar el último sol.',
      'Duerme con las alas cerradas bajo una hoja.',
    ],
    porque: 'Su cuerpo no produce calor, así que necesita el sol para calentarse antes de volar.',
  ),
  _AnimalReservaInfo(
    id: 'raton',
    nombre: 'Ratón de campo',
    habitat: 'Prado de la montaña',
    posicion: Offset(.73, .39),
    activo: [false, false, false, true],
    conducta: [
      'Ya está en su agujero bajo tierra, listo para dormir.',
      'Duerme en su nido de hierba, bajo tierra.',
      'Sigue escondido, porque aún hay luz y las águilas lo verían.',
      'Sale a buscar semillas guiado por sus ojos grandes y sus bigotes.',
    ],
    porque: 'De noche no lo ven las aves que cazan de día; sus ojos grandes y sus bigotes le guían.',
  ),
  _AnimalReservaInfo(
    id: 'camello',
    nombre: 'Camello',
    habitat: 'Desierto',
    posicion: Offset(.11, .58),
    activo: [true, true, true, false],
    conducta: [
      'Come las pocas plantas que hay, aún frescas por el rocío.',
      'Camina con calor, guarda grasa en la joroba y aguanta días sin beber.',
      'Sigue buscando hojas espinosas que otros animales no comen.',
      'Se tumba sobre las rodillas a descansar; la noche del desierto es fría.',
    ],
    porque: 'Su cuerpo aguanta el calor y la sed, así que puede moverse de día cuando otros se esconden.',
  ),
  _AnimalReservaInfo(
    id: 'oso',
    nombre: 'Oso pardo',
    habitat: 'Bosque',
    posicion: Offset(.31, .61),
    activo: [true, false, true, false],
    conducta: [
      'Recorre el bosque buscando bayas, bellotas y raíces.',
      'Descansa tumbado en un rincón fresco y escondido.',
      'Vuelve a buscar comida, porque es cuando más se mueve.',
      'Duerme en una cama de hojas entre los arbustos.',
    ],
    porque: 'Al amanecer y al atardecer hace menos calor y hay menos personas en el bosque.',
  ),
  _AnimalReservaInfo(
    id: 'rana',
    nombre: 'Rana',
    habitat: 'Charca',
    posicion: Offset(.67, .58),
    activo: [false, false, true, true],
    conducta: [
      'Se esconde entre los juncos antes de que el sol caliente.',
      'Descansa en el agua o a la sombra para que su piel no se seque.',
      'Empieza a croar para llamar a otras ranas.',
      'Caza insectos al vuelo con su lengua pegajosa.',
    ],
    porque: 'Su piel fina tiene que estar húmeda; de noche hace menos calor y hay más insectos.',
  ),
  _AnimalReservaInfo(
    id: 'delfin',
    nombre: 'Delfín',
    habitat: 'Mar abierto',
    posicion: Offset(.17, .86),
    activo: [true, true, true, true],
    conducta: [
      'Nada con su grupo y se comunica con silbidos.',
      'Persigue bancos de peces y salta fuera del agua.',
      'Caza en equipo rodeando a los peces.',
      'Descansa con medio cerebro dormido y el otro medio despierto.',
    ],
    porque: 'Tiene que subir a respirar aire, así que nunca se duerme del todo, ni de noche.',
  ),
  _AnimalReservaInfo(
    id: 'pulpo',
    nombre: 'Pulpo',
    habitat: 'Arrecife',
    posicion: Offset(.85, .86),
    activo: [false, false, true, true],
    conducta: [
      'Vuelve a su cueva de roca y tapa la entrada con piedras.',
      'Se esconde y cambia de color para parecer una roca.',
      'Sale de la cueva palpando el fondo con sus ocho brazos.',
      'Caza cangrejos y conchas a oscuras.',
    ],
    porque: 'De noche lo ven peor los peces grandes, y él encuentra la comida tocando.',
  ),
];

class _SimuladorLinternaReserva extends StatefulWidget {
  const _SimuladorLinternaReserva();

  @override
  State<_SimuladorLinternaReserva> createState() =>
      _SimuladorLinternaReservaState();
}

class _SimuladorLinternaReservaState extends State<_SimuladorLinternaReserva>
    with SingleTickerProviderStateMixin {
  late final AnimationController _vida = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  final _claveEscena = GlobalKey();
  int _momento = 3;
  String? _seleccion;
  Offset _foco = const Offset(.5, .55);

  /// Observaciones hechas, como `id/momento`.
  final _vistas = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _vida.stop();
    } else if (!_vida.isAnimating) {
      _vida.repeat();
    }
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  bool get _noche => _momento == 3;

  double get _radioFoco => .2;

  bool _alumbrado(_AnimalReservaInfo a) =>
      !_noche || (a.posicion - _foco).distance < _radioFoco;

  void _observar(_AnimalReservaInfo a) {
    context.sonidoSeleccion();
    setState(() {
      _seleccion = a.id;
      if (_noche) _foco = a.posicion;
      _vistas.add('${a.id}/$_momento');
    });
  }

  void _moverFoco(Offset local, Size size) {
    final foco = Offset(
      (local.dx / size.width).clamp(.04, .96),
      (local.dy / size.height).clamp(.06, .94),
    );
    _AnimalReservaInfo? cercano;
    var mejor = _radioFoco * .6;
    for (final a in _animalesReserva) {
      final d = (a.posicion - foco).distance;
      if (d < mejor) {
        mejor = d;
        cercano = a;
      }
    }
    setState(() {
      _foco = foco;
      if (cercano != null) {
        _seleccion = cercano.id;
        _vistas.add('${cercano.id}/$_momento');
      }
    });
  }

  void _cambiarMomento(int m) {
    if (m == _momento) return;
    context.sonidoToque();
    setState(() {
      _momento = m;
      final a = _animalesReserva.where((a) => a.id == _seleccion).firstOrNull;
      if (a != null) {
        _foco = a.posicion;
        _vistas.add('${a.id}/$m');
      }
    });
  }

  void _elegirDesdeCuaderno(_AnimalReservaInfo a) {
    _observar(a);
    final escena = _claveEscena.currentContext;
    if (escena != null) {
      Scrollable.ensureVisible(
        escena,
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 300,
        ),
        alignment: .1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final seleccionado = _animalesReserva
        .where((a) => a.id == _seleccion)
        .firstOrNull;
    final vistosAhora = _animalesReserva
        .where((a) => _vistas.contains('${a.id}/$_momento'))
        .length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GuiaExpedicion(momento: _momento),
          const SizedBox(height: 10),
          _RelojMomentos(momento: _momento, onCambiar: _cambiarMomento),
          const SizedBox(height: 10),
          LayoutBuilder(
            key: _claveEscena,
            builder: (context, restricciones) {
              final ancho = restricciones.maxWidth;
              final alto = (ancho * .9).clamp(300.0, 560.0);
              final size = Size(ancho, alto);
              final lado = (ancho * .14).clamp(44.0, 72.0);
              return Container(
                key: const Key('visor-linterna-reserva'),
                height: alto,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colores.borde(_coloresMomento[_momento]),
                    width: 2.6,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _noche
                        ? (d) => _moverFoco(d.localPosition, size)
                        : null,
                    onPanStart: _noche
                        ? (d) => _moverFoco(d.localPosition, size)
                        : null,
                    onPanUpdate: _noche
                        ? (d) => _moverFoco(d.localPosition, size)
                        : null,
                    child: AnimatedBuilder(
                      animation: _vida,
                      builder: (context, _) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: PintorCapaReserva(
                                CapaReserva.cielo,
                                fase: _vida.value,
                                momento: _momento,
                              ),
                              foregroundPainter: PintorCapaReserva(
                                CapaReserva.ambiente,
                                fase: _vida.value,
                                momento: _momento,
                              ),
                              child: IlustracionEstatica.pintada(
                                grupo: 'reserva',
                                id: 'laboratorio-terreno',
                                ajuste: BoxFit.fill,
                                pintor: const PintorCapaReserva(
                                  CapaReserva.terreno,
                                ),
                              ),
                            ),
                          ),
                          for (final a in _animalesReserva)
                            _AnimalEnEscena(
                              key: Key('foco-animal-${a.id}'),
                              animal: a,
                              despierto: a.activo[_momento],
                              visible: _alumbrado(a),
                              seleccionado: a.id == _seleccion,
                              fase: _vida.value,
                              size: size,
                              lado: lado,
                              onTap: () => _observar(a),
                            ),
                          if (_noche)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _PintorLinternaNoche(
                                    foco: _foco,
                                    radio: _radioFoco,
                                    fase: _vida.value,
                                    ojos: [
                                      for (final a in _animalesReserva)
                                        if (a.activo[3] && !_alumbrado(a))
                                          a.posicion,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            left: 8,
                            top: 8,
                            child: _PildoraEscena(
                              icono: _iconosMomento[_momento],
                              color: _coloresMomento[_momento],
                              texto: _momentosReserva[_momento],
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: _PildoraEscena(
                              key: const Key('vistos-reserva'),
                              icono: Icons.visibility_rounded,
                              color: const Color(0xFF34D399),
                              texto:
                                  '$vistosAhora/${_animalesReserva.length} vistos',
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
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: Duration(
              milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
            ),
            child: seleccionado == null
                ? _AvisoExpedicion(noche: _noche)
                : _FichaAnimalReserva(
                    key: ValueKey('ficha-${seleccionado.id}-$_momento'),
                    animal: seleccionado,
                    momento: _momento,
                    completo: _completo(seleccionado),
                  ),
          ),
          const SizedBox(height: 14),
          _CuadernoCampo(
            vistas: _vistas,
            seleccion: _seleccion,
            momento: _momento,
            onElegir: _elegirDesdeCuaderno,
          ),
        ],
      ),
    );
  }

  bool _completo(_AnimalReservaInfo a) =>
      [for (var m = 0; m < 4; m++) _vistas.contains('${a.id}/$m')]
          .every((v) => v);
}

/// Natu explica qué hacer a cada hora.
class _GuiaExpedicion extends StatelessWidget {
  const _GuiaExpedicion({required this.momento});

  final int momento;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final noche = momento == 3;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFF1E293B)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          DibujoMascota(
            gesto: 'pista',
            tamano: 50,
            traje: noche ? 'nocturno' : 'explorador',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  '¿Quién está despierto?',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(Colors.white),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  noche
                      ? 'Arrastra la linterna por la reserva. Los ojos que brillan en la oscuridad son de animales despiertos.'
                      : 'Elige una hora y toca a cada animal para ver qué hace. Lo que veas se apunta en tu cuaderno.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: colores.contenido(const Color(0xFFCBD5E1)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Las cuatro horas del día, como un reloj de botones.
class _RelojMomentos extends StatelessWidget {
  const _RelojMomentos({required this.momento, required this.onCambiar});

  final int momento;
  final ValueChanged<int> onCambiar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFF1E293B)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var m = 0; m < 4; m++)
            Expanded(
              child: Semantics(
                button: true,
                selected: m == momento,
                child: InkWell(
                  key: Key('momento-reserva-$m'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onCambiar(m),
                  child: AnimatedContainer(
                    duration: Duration(
                      milliseconds: MediaQuery.disableAnimationsOf(context)
                          ? 0
                          : 180,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: m == momento
                          ? colores.superficie(_coloresMomento[m])
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconosMomento[m],
                          size: 22,
                          color: colores.contenido(
                            m == momento
                                ? const Color(0xFF0F172A)
                                : _coloresMomento[m],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Texto(
                          _momentosReserva[m],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: colores.contenido(
                              m == momento
                                  ? const Color(0xFF0F172A)
                                  : Colors.white,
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
      ),
    );
  }
}

class _PildoraEscena extends StatelessWidget {
  const _PildoraEscena({
    required this.icono,
    required this.color,
    required this.texto,
    super.key,
  });

  final IconData icono;
  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: colores.superficie(
            const Color(0xFF0F172A).withValues(alpha: .78),
          ),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 14, color: colores.contenido(color)),
            const SizedBox(width: 4),
            Texto(
              texto,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: colores.contenido(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un animal en el paisaje: despierto se mueve; dormido se queda quieto,
/// más apagado y con sus «Zzz».
class _AnimalEnEscena extends StatelessWidget {
  const _AnimalEnEscena({
    required this.animal,
    required this.despierto,
    required this.visible,
    required this.seleccionado,
    required this.fase,
    required this.size,
    required this.lado,
    required this.onTap,
    super.key,
  });

  final _AnimalReservaInfo animal;
  final bool despierto;
  final bool visible;
  final bool seleccionado;
  final double fase;
  final Size size;
  final double lado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final angulo = (fase * 2 + animal.posicion.dx * 3) * 2 * math.pi;
    final mover = despierto
        ? Offset(math.sin(angulo) * 4, -math.sin(angulo * 2).abs() * 4)
        : Offset(0, math.sin(angulo / 2) * .8);
    final x = animal.posicion.dx * size.width - lado / 2;
    final y = animal.posicion.dy * size.height - lado / 2;
    return Positioned(
      left: x,
      top: y,
      width: lado,
      height: lado,
      child: Semantics(
        button: true,
        selected: seleccionado,
        label: context.tr(animal.nombre),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Sombra en el suelo y aro si está elegido.
              Positioned(
                left: lado * .1,
                right: lado * .1,
                bottom: -lado * .02,
                height: lado * .2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: seleccionado
                        ? const Color(0xFFFDE047).withValues(alpha: .55)
                        : Colors.black.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(lado),
                    border: seleccionado
                        ? Border.all(color: const Color(0xFFFDE047), width: 2)
                        : null,
                  ),
                ),
              ),
              Positioned.fill(
                child: Transform.translate(
                  offset: mover,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: visible ? (despierto ? 1 : .72) : 0,
                    child: ColorFiltered(
                      colorFilter: despierto
                          ? const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.dst,
                            )
                          : const ColorFilter.matrix([
                              .5, .3, .1, 0, 10, //
                              .2, .55, .15, 0, 10,
                              .2, .3, .45, 0, 20,
                              0, 0, 0, 1, 0,
                            ]),
                      child: Center(
                        child: SpriteEspecieSantuario(
                          id: animal.id,
                          alto: lado * .9,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (visible && !despierto)
                Positioned(
                  right: -4,
                  top: -6 - math.sin(angulo / 2).abs() * 4,
                  child: IgnorePointer(
                    child: Text(
                      'z Z',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: colores.contenido(const Color(0xFF93C5FD)),
                        shadows: const [
                          Shadow(color: Color(0xFF0F172A), blurRadius: 3),
                        ],
                      ),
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

/// La oscuridad de la noche con el haz de la linterna. Los animales
/// despiertos que quedan fuera del haz enseñan solo el brillo de sus ojos.
class _PintorLinternaNoche extends CustomPainter {
  const _PintorLinternaNoche({
    required this.foco,
    required this.radio,
    required this.fase,
    required this.ojos,
  });

  final Offset foco;
  final double radio;
  final double fase;
  final List<Offset> ojos;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = Offset(foco.dx * w, foco.dy * h);
    final r = radio * w;
    final origen = Offset(w * .5, h + 12);

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xE6040814),
    );
    final angulo = math.atan2(centro.dy - origen.dy, centro.dx - origen.dx);
    final perp = Offset(
      math.cos(angulo + math.pi / 2),
      math.sin(angulo + math.pi / 2),
    );
    final cono = Path()
      ..moveTo(origen.dx - 14, origen.dy)
      ..lineTo(centro.dx - perp.dx * r * .85, centro.dy - perp.dy * r * .85)
      ..lineTo(centro.dx + perp.dx * r * .85, centro.dy + perp.dy * r * .85)
      ..lineTo(origen.dx + 14, origen.dy)
      ..close();
    canvas.drawPath(
      cono,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = const Color(0x55000000),
    );
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = const RadialGradient(
          colors: [Color(0xFF000000), Color(0xF0000000), Color(0x00000000)],
          stops: [0, .7, 1],
        ).createShader(Rect.fromCircle(center: centro, radius: r)),
    );
    canvas.restore();

    // Luz cálida del haz.
    canvas.drawCircle(
      centro,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFEF08A).withValues(alpha: .16),
            const Color(0xFFFEF08A).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centro, radius: r)),
    );

    // Ojos que brillan en la oscuridad, con un parpadeo de vez en cuando.
    for (final (i, o) in ojos.indexed) {
      final c = Offset(o.dx * w, o.dy * h);
      final parpadeo = ((fase * 3 + i * .37) % 1) < .06;
      if (parpadeo) continue;
      for (final dx in const [-4.5, 4.5]) {
        canvas.drawCircle(
          c + Offset(dx, 0),
          5,
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: .25),
        );
        canvas.drawCircle(
          c + Offset(dx, 0),
          2.4,
          Paint()..color = const Color(0xFFFEF08A),
        );
      }
    }

    // Luciérnagas.
    for (var i = 0; i < 7; i++) {
      final a = fase * 2 * math.pi + i * 1.3;
      final p = Offset(
        w * (.1 + i * .13 + .02 * math.sin(a)),
        h * (.45 + (i % 3) * .12 + .03 * math.cos(a)),
      );
      canvas.drawCircle(
        p,
        4,
        Paint()..color = const Color(0xFFBEF264).withValues(alpha: .25),
      );
      canvas.drawCircle(p, 1.8, Paint()..color = const Color(0xFFD9F99D));
    }
  }

  @override
  bool shouldRepaint(_PintorLinternaNoche old) =>
      old.foco != foco || old.fase != fase || old.ojos.length != ojos.length;
}

class _AvisoExpedicion extends StatelessWidget {
  const _AvisoExpedicion({required this.noche});

  final bool noche;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: const ValueKey('aviso-reserva'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFF1E293B)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            noche ? Icons.flashlight_on_rounded : Icons.touch_app_rounded,
            color: colores.contenido(const Color(0xFFFDE047)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Texto(
              noche
                  ? 'Mueve la luz hasta un animal para observarlo.'
                  : 'Toca a un animal del paisaje para observarlo.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: colores.contenido(const Color(0xFFE2E8F0)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lo que hace el animal elegido a esta hora y, cuando se ha visto a las
/// cuatro, por qué vive con ese horario.
class _FichaAnimalReserva extends StatelessWidget {
  const _FichaAnimalReserva({
    required this.animal,
    required this.momento,
    required this.completo,
    super.key,
  });

  final _AnimalReservaInfo animal;
  final int momento;
  final bool completo;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final despierto = animal.activo[momento];
    final acento = despierto
        ? const Color(0xFF34D399)
        : const Color(0xFF93C5FD);
    return Container(
      key: const Key('ficha-animal-reserva'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFF1E293B)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(acento), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 74,
                height: 74,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colores.superficie(const Color(0xFF0F172A)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: SpriteEspecieSantuario(id: animal.id, alto: 64),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      animal.nombre,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: colores.contenido(Colors.white),
                      ),
                    ),
                    Texto(
                      animal.habitat,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colores.contenido(const Color(0xFF94A3B8)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _EtiquetaReserva(
                          icono: _iconosMomento[momento],
                          texto: _momentosReserva[momento],
                          color: _coloresMomento[momento],
                        ),
                        _EtiquetaReserva(
                          icono: despierto
                              ? Icons.visibility_rounded
                              : Icons.bedtime_rounded,
                          texto: despierto ? 'Despierto' : 'Durmiendo',
                          color: acento,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Texto(
            animal.conducta[momento],
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: colores.contenido(const Color(0xFFF1F5F9)),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFF0F172A)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: completo
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_rounded,
                        size: 18,
                        color: colores.contenido(const Color(0xFFFDE047)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Texto(
                              animal.patron,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: colores.contenido(
                                  const Color(0xFFFDE047),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Texto(
                              animal.porque,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: colores.contenido(
                                  const Color(0xFFE2E8F0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 18,
                        color: colores.contenido(const Color(0xFF94A3B8)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Texto(
                          'Obsérvalo a las cuatro horas para descubrir su horario.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colores.contenido(const Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaReserva extends StatelessWidget {
  const _EtiquetaReserva({
    required this.icono,
    required this.texto,
    required this.color,
  });

  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(color.withValues(alpha: .18)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.borde(color)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 13, color: colores.contenido(color)),
          const SizedBox(width: 4),
          Texto(
            texto,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: colores.contenido(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// El cuaderno de campo: una fila por animal y una casilla por hora. Se
/// rellena al observar y, completa la fila, dice el horario del animal.
class _CuadernoCampo extends StatelessWidget {
  const _CuadernoCampo({
    required this.vistas,
    required this.seleccion,
    required this.momento,
    required this.onElegir,
  });

  final Set<String> vistas;
  final String? seleccion;
  final int momento;
  final ValueChanged<_AnimalReservaInfo> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final total = _animalesReserva.length * 4;
    final hechas = vistas.length;
    final tinta = colores.contenido(const Color(0xFF0F172A));
    return Container(
      key: const Key('cuaderno-reserva'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFFFCD34D)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: colores.contenido(const Color(0xFFB45309)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  'Cuaderno de campo',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: tinta,
                  ),
                ),
              ),
              Texto(
                '$hechas/$total',
                key: const Key('cuaderno-contador'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFFB45309)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: hechas / total,
              minHeight: 8,
              backgroundColor: colores.superficie(const Color(0xFFFDE68A)),
              color: colores.contenido(const Color(0xFFF59E0B)),
            ),
          ),
          const SizedBox(height: 10),
          // Cabecera con las horas.
          Row(
            children: [
              const Expanded(child: SizedBox()),
              for (var m = 0; m < 4; m++)
                SizedBox(
                  width: 32,
                  child: Tooltip(
                    message: context.tr(_momentosReserva[m]),
                    child: Icon(
                      _iconosMomento[m],
                      size: 18,
                      color: colores.contenido(
                        m == momento
                            ? const Color(0xFFB45309)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (final a in _animalesReserva)
            _FilaCuaderno(
              animal: a,
              vistas: vistas,
              elegida: a.id == seleccion,
              momento: momento,
              onTap: () => onElegir(a),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final MapEntry(key: patron, value: explicacion)
                  in _patronesReserva.entries)
                Tooltip(
                  message: context.tr(explicacion),
                  child: _PatronChip(patron: patron),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilaCuaderno extends StatelessWidget {
  const _FilaCuaderno({
    required this.animal,
    required this.vistas,
    required this.elegida,
    required this.momento,
    required this.onTap,
  });

  final _AnimalReservaInfo animal;
  final Set<String> vistas;
  final bool elegida;
  final int momento;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final completo = [
      for (var m = 0; m < 4; m++) vistas.contains('${animal.id}/$m'),
    ].every((v) => v);
    return Material(
      color: elegida
          ? colores.superficie(const Color(0xFFFEF3C7))
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: Key('cuaderno-${animal.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 30,
                child: Center(
                  child: SpriteEspecieSantuario(id: animal.id, alto: 28),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      animal.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                        color: colores.contenido(const Color(0xFF0F172A)),
                      ),
                    ),
                    if (completo)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: _PatronChip(
                          patron: animal.patron,
                          pequeno: true,
                        ),
                      ),
                  ],
                ),
              ),
              for (var m = 0; m < 4; m++)
                SizedBox(
                  width: 32,
                  child: Center(
                    child: _CasillaCuaderno(
                      vista: vistas.contains('${animal.id}/$m'),
                      despierto: animal.activo[m],
                      ahora: m == momento,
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

class _CasillaCuaderno extends StatelessWidget {
  const _CasillaCuaderno({
    required this.vista,
    required this.despierto,
    required this.ahora,
  });

  final bool vista;
  final bool despierto;
  final bool ahora;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = !vista
        ? const Color(0xFFE2E8F0)
        : despierto
        ? const Color(0xFF34D399)
        : const Color(0xFF93C5FD);
    return Semantics(
      label: !vista
          ? context.tr('Sin observar')
          : context.tr(despierto ? 'Despierto' : 'Durmiendo'),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: colores.superficie(color.withValues(alpha: vista ? .3 : 1)),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colores.borde(ahora ? const Color(0xFFB45309) : color),
            width: ahora ? 2 : 1.2,
          ),
        ),
        child: !vista
            ? null
            : Icon(
                despierto ? Icons.visibility_rounded : Icons.bedtime_rounded,
                size: 15,
                color: colores.contenido(
                  despierto ? const Color(0xFF047857) : const Color(0xFF1D4ED8),
                ),
              ),
      ),
    );
  }
}

class _PatronChip extends StatelessWidget {
  const _PatronChip({required this.patron, this.pequeno = false});

  final String patron;
  final bool pequeno;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (icono, color) = switch (patron) {
      'Diurno' => (Icons.light_mode_rounded, const Color(0xFFF59E0B)),
      'Nocturno' => (Icons.dark_mode_rounded, const Color(0xFF6366F1)),
      'Crepuscular' => (Icons.wb_twilight_rounded, const Color(0xFFEC4899)),
      _ => (Icons.all_inclusive_rounded, const Color(0xFF0EA5E9)),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: pequeno ? 5 : 8,
        vertical: pequeno ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: colores.superficie(color.withValues(alpha: .16)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.borde(color)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: pequeno ? 11 : 14, color: colores.contenido(color)),
          const SizedBox(width: 3),
          Flexible(
            child: Texto(
              patron,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: pequeno ? 9.5 : 11.5,
                fontWeight: FontWeight.w900,
                color: colores.contenido(const Color(0xFF0F172A)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
