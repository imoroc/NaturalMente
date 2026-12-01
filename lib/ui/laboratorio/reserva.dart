part of '../laboratorio_zona.dart';

// ============================================================================
// 1. RESERVA DE ANIMALES: EXPEDICIÓN DÍA Y NOCHE CON LINTERNA INTERACTIVA
// ============================================================================

class _AnimalReservaInfo {
  const _AnimalReservaInfo({
    required this.id,
    required this.nombre,
    required this.habitat,
    required this.posicionRelativa,
    required this.activoDeNoche,
    required this.conductaDia,
    required this.conductaNoche,
  });

  final String id;
  final String nombre;
  final String habitat;
  final Offset posicionRelativa;
  final bool activoDeNoche;
  final String conductaDia;
  final String conductaNoche;
}

const _animalesReserva = <_AnimalReservaInfo>[
  _AnimalReservaInfo(
    id: 'tucan',
    nombre: 'Tucán de la selva',
    habitat: 'Copa del bosque',
    posicionRelativa: Offset(0.11, 0.25),
    activoDeNoche: false,
    conductaDia: 'De día está muy activo: salta entre las ramas altas y usa su gran pico ligero para alcanzar frutos maduros.',
    conductaNoche: 'De noche apoya el pico sobre su espalda, pliega la cola y duerme camuflado en los huecos altos del árbol.',
  ),
  _AnimalReservaInfo(
    id: 'aguila',
    nombre: 'Águila real',
    habitat: 'Cumbres rocosas',
    posicionRelativa: Offset(0.25, 0.16),
    activoDeNoche: false,
    conductaDia: 'Aprovecha las corrientes de aire caliente del día para planear desde las alturas con su vista agudísima.',
    conductaNoche: 'Cuando se oculta el sol regresa a su nido en los riscos altos de la montaña para descansar segura.',
  ),
  _AnimalReservaInfo(
    id: 'oso',
    nombre: 'Oso pardo',
    habitat: 'Cueva del bosque',
    posicionRelativa: Offset(0.13, 0.67),
    activoDeNoche: false,
    conductaDia: 'Recorre el bosque buscando bayas, bellotas, raíces tiernas y truchas frescas en la orilla del río.',
    conductaNoche: 'Al caer la noche se refugia en el interior de su osera de piedra para dormir resguardado del frío.',
  ),
  _AnimalReservaInfo(
    id: 'zorro',
    nombre: 'Zorro rojo',
    habitat: 'Sotobosque',
    posicionRelativa: Offset(0.27, 0.56),
    activoDeNoche: true,
    conductaDia: 'Durante las horas de más sol descansa enroscado en su madriguera cubriéndose el hocico con su cola tupida.',
    conductaNoche: '¡Cazador crepuscular y nocturno! Se orienta en la oscuridad gracias a su oído fino y sus bigotes táctiles.',
  ),
  _AnimalReservaInfo(
    id: 'mariposa',
    nombre: 'Mariposa diurna',
    habitat: 'Ribera florida',
    posicionRelativa: Offset(0.38, 0.34),
    activoDeNoche: false,
    conductaDia: 'Calienta sus alas al sol y vuela de flor en flor junto al río libando néctar con su espiritrompa.',
    conductaNoche: 'De noche pliega sus alas en vertical bajo las hojas de la ribera para pasar inadvertida.',
  ),
  _AnimalReservaInfo(
    id: 'rana',
    nombre: 'Rana verde',
    habitat: 'Río y charca dulce',
    posicionRelativa: Offset(0.42, 0.66),
    activoDeNoche: true,
    conductaDia: 'Bajo el sol permanece quieta entre los juncos húmedos de la charca para que su piel desnuda no se seque.',
    conductaNoche: '¡Muy activa de noche! Croa en la charca de agua dulce y atrapa insectos al vuelo con su lengua pegajosa.',
  ),
  _AnimalReservaInfo(
    id: 'renacuajo',
    nombre: 'Renacuajo',
    habitat: 'Pozas del río dulce',
    posicionRelativa: Offset(0.49, 0.83),
    activoDeNoche: false,
    conductaDia: 'Nada en las aguas dulces templadas por el sol respirando por branquias y alimentándose de microalgas.',
    conductaNoche: 'Por la noche se esconde bajo los guijarros y tallos sumergidos del fondo de la charca.',
  ),
  _AnimalReservaInfo(
    id: 'camello',
    nombre: 'Camello bactriano',
    habitat: 'Dunas costeras',
    posicionRelativa: Offset(0.62, 0.44),
    activoDeNoche: false,
    conductaDia: 'Camina firme sobre la arena gracias a sus almohadillas anchas y sus largas pestañas que frenan el viento.',
    conductaNoche: 'Cuando refresca la arena por la noche se tumba en grupo sobre las dunas para rumiar y descansar.',
  ),
  _AnimalReservaInfo(
    id: 'delfin',
    nombre: 'Delfín mular',
    habitat: 'Océano abierto',
    posicionRelativa: Offset(0.77, 0.54),
    activoDeNoche: false,
    conductaDia: 'Nada en manada por el océano salado, se comunica con chasquidos y salta para respirar por su espiráculo.',
    conductaNoche: 'Duerme con la mitad de su cerebro despierta (sueño unihemisférico) para seguir subiendo a respirar aire.',
  ),
  _AnimalReservaInfo(
    id: 'pulpo',
    nombre: 'Pulpo de arrecife',
    habitat: 'Fondo del océano',
    posicionRelativa: Offset(0.81, 0.83),
    activoDeNoche: true,
    conductaDia: 'Durante el día se oculta en su cueva del arrecife marino imitando el color y la textura de las rocas.',
    conductaNoche: '¡Explorador nocturno del océano! Sale a buscar cangrejos y moluscos palpando el fondo con sus ocho brazos.',
  ),
  _AnimalReservaInfo(
    id: 'pinguino',
    nombre: 'Pingüino marino',
    habitat: 'Costa rocosa helada',
    posicionRelativa: Offset(0.92, 0.39),
    activoDeNoche: false,
    conductaDia: 'De día se zambulle desde los bloques de hielo al océano usando sus alas como potentes aletas.',
    conductaNoche: 'Pasa la noche en tierra firme agrupado en colonia sobre el roquedo costero para conservar el calor.',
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
  late final AnimationController _ambienteCtrl;
  bool _esNoche = true;
  String _animalSeleccionado = 'rana';
  Offset _focoRelativo = const Offset(0.42, 0.66);

  @override
  void initState() {
    super.initState();
    _ambienteCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ambienteCtrl.dispose();
    super.dispose();
  }

  _AnimalReservaInfo get _infoActual => _animalesReserva.firstWhere(
    (a) => a.id == _animalSeleccionado,
    orElse: () => _animalesReserva.first,
  );

  void _moverLinterna(Offset localPos, Size size) {
    final dx = (localPos.dx / size.width).clamp(0.05, 0.95);
    final dy = (localPos.dy / size.height).clamp(0.08, 0.92);
    final nuevoFoco = Offset(dx, dy);

    String? cercano;
    double mejorDist = 0.13;
    for (final a in _animalesReserva) {
      final d = (a.posicionRelativa - nuevoFoco).distance;
      if (d < mejorDist) {
        mejorDist = d;
        cercano = a.id;
      }
    }

    setState(() {
      _focoRelativo = nuevoFoco;
      if (cercano != null) {
        _animalSeleccionado = cercano;
      }
    });
  }

  void _enfocarAnimal(_AnimalReservaInfo animal) {
    setState(() {
      _animalSeleccionado = animal.id;
      _focoRelativo = animal.posicionRelativa;
    });
  }

  @override
  Widget build(BuildContext context) {
    final actual = _infoActual;
    final despierto = _esNoche ? actual.activoDeNoche : !actual.activoDeNoche;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFF1E293B),
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  _esNoche ? const Color(0xFF38BDF8) : const Color(0xFFFBBF24),
                ),
                width: 2.2,
              ),
            ),
            child: Row(
              children: [
                DibujoMascota(
                  gesto: 'pista',
                  tamano: 52,
                  traje: _esNoche ? 'nocturno' : 'explorador',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _esNoche
                            ? context.tr('Modo Noche · Linterna Científica')
                            : context.tr('Modo Día · Observación Solar'),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _esNoche
                            ? context.tr(
                                'Mueve el haz de la linterna por el bosque, el río de agua dulce, las dunas y el océano para descubrir quién está activo de noche.',
                              )
                            : context.tr(
                                'De día observas los 4 ecosistemas completos: Bosque, Río y Charca dulce, Dunas y Océano salado.',
                              ),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: context.coloresNaturales.contenido(
                            Color(0xFFCBD5E1),
                          ),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const Key('toggle-dia-noche-reserva'),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.coloresNaturales.superficie(
                      _esNoche
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF312E81),
                    ),
                    foregroundColor: context.coloresNaturales.contenido(
                      _esNoche ? const Color(0xFF0F172A) : Colors.white,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => setState(() => _esNoche = !_esNoche),
                  icon: Icon(
                    _esNoche ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                    size: 18,
                  ),
                  label: Text(
                    _esNoche
                        ? context.tr('Ver de Día')
                        : context.tr('Ver de Noche'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            key: const Key('visor-linterna-reserva'),
            height: 350,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  _esNoche ? const Color(0xFF38BDF8) : const Color(0xFF10B981),
                ),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.coloresNaturales.sombra(Color(0x55000000)),
                  offset: Offset(0, 6),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return MouseRegion(
                    cursor: SystemMouseCursors.precise,
                    onHover: (e) {
                      if (_esNoche) _moverLinterna(e.localPosition, size);
                    },
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => _moverLinterna(d.localPosition, size),
                      onPanStart: (d) => _moverLinterna(d.localPosition, size),
                      onPanUpdate: (d) => _moverLinterna(d.localPosition, size),
                      child: AnimatedBuilder(
                        animation: _ambienteCtrl,
                        builder: (context, _) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(
                                painter: _PintorPaisajeReserva(
                                  esNoche: _esNoche,
                                  faseAnim: _ambienteCtrl.value,
                                ),
                              ),
                              for (final animal in _animalesReserva)
                                _MarcadorAnimalEcosistema(
                                  key: Key('foco-animal-${animal.id}'),
                                  animal: animal,
                                  esNoche: _esNoche,
                                  seleccionado:
                                      _animalSeleccionado == animal.id,
                                  distanciaAlFoco:
                                      (animal.posicionRelativa - _focoRelativo)
                                          .distance,
                                  faseAnim: _ambienteCtrl.value,
                                  sizeEscena: size,
                                  alTocar: () => _enfocarAnimal(animal),
                                ),
                              if (_esNoche)
                                IgnorePointer(
                                  child: CustomPaint(
                                    painter: _PintorHazLinternaNocturna(
                                      focoRelativo: _focoRelativo,
                                      faseAnim: _ambienteCtrl.value,
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 10,
                                left: 12,
                                child: IgnorePointer(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.coloresNaturales
                                          .superficie(
                                            Colors.black.withValues(
                                              alpha: 0.70,
                                            ),
                                          ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: context.coloresNaturales.borde(
                                          _esNoche
                                              ? const Color(0xFFFDE047)
                                              : const Color(0xFF38BDF8),
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _esNoche
                                              ? Icons.highlight_rounded
                                              : Icons.wb_sunny_rounded,
                                          size: 15,
                                          color: context.coloresNaturales
                                              .contenido(
                                                const Color(0xFFFDE047),
                                              ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${context.tr(actual.nombre)} · ${context.tr(actual.habitat)}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w900,
                                            color: context.coloresNaturales
                                                .contenido(Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final animal in _animalesReserva)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(context.tr(animal.nombre)),
                      selected: _animalSeleccionado == animal.id,
                      selectedColor: context.coloresNaturales.contenido(
                        const Color(0xFF10B981),
                      ),
                      backgroundColor: context.coloresNaturales.superficie(
                        const Color(0xFF1E293B),
                      ),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        color: context.coloresNaturales.contenido(
                          _animalSeleccionado == animal.id
                              ? const Color(0xFF052E16)
                              : Colors.white,
                        ),
                      ),
                      onSelected: (_) => _enfocarAnimal(animal),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFF1E293B),
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(
                  despierto ? const Color(0xFF10B981) : const Color(0xFF60A5FA),
                ),
                width: 2.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      const Color(0xFF0F172A),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: context.coloresNaturales.borde(
                        despierto
                            ? const Color(0xFF10B981)
                            : const Color(0xFF475569),
                      ),
                      width: 2,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SpriteEspecieSantuario(id: actual.id, tamano: 58),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            context.tr(actual.nombre),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: context.coloresNaturales.contenido(
                                Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                despierto
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF1E3A8A),
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              despierto
                                  ? context.tr('¡DESPIERTO Y ACTIVO!')
                                  : context.tr('DURMIENDO / OCULTO'),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                color: context.coloresNaturales.contenido(
                                  despierto
                                      ? const Color(0xFF6EE7B7)
                                      : const Color(0xFF93C5FD),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        context.tr(
                          '${_esNoche ? actual.conductaNoche : actual.conductaDia} • ${DatosEnciclopedicosFicha.de(actual.id).locomocionOFuncion}.',
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.coloresNaturales.contenido(
                            Color(0xFFE2E8F0),
                          ),
                          height: 1.28,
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
    );
  }
}

class _MarcadorAnimalEcosistema extends StatelessWidget {
  const _MarcadorAnimalEcosistema({
    required this.animal,
    required this.esNoche,
    required this.seleccionado,
    required this.distanciaAlFoco,
    required this.faseAnim,
    required this.sizeEscena,
    required this.alTocar,
    super.key,
  });

  final _AnimalReservaInfo animal;
  final bool esNoche;
  final bool seleccionado;
  final double distanciaAlFoco;
  final double faseAnim;
  final Size sizeEscena;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final iluminado = !esNoche || distanciaAlFoco < 0.22;
    final despierto = esNoche ? animal.activoDeNoche : !animal.activoDeNoche;
    final dyOscilacion = despierto
        ? math.sin(faseAnim * 2 * math.pi + animal.posicionRelativa.dx * 8) *
              3.0
        : 0.0;

    final (offsetReal, _, _) = calcularLocomocionRealEspecie(
      id: animal.id,
      fase: (faseAnim + animal.posicionRelativa.dx) % 1.0,
      activo: despierto,
      amplitud: 0.85,
    );
    final left =
        (animal.posicionRelativa.dx * sizeEscena.width) - 34 + offsetReal.dx;
    final top =
        (animal.posicionRelativa.dy * sizeEscena.height) - 34 + dyOscilacion;

    return Positioned(
      left: left.clamp(4.0, sizeEscena.width - 72),
      top: top.clamp(4.0, sizeEscena.height - 72),
      width: 68,
      height: 68,
      child: GestureDetector(
        onTap: alTocar,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (seleccionado || (esNoche && iluminado))
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.coloresNaturales.superficie(
                    esNoche
                        ? const Color(0xFFFDE047).withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.32),
                  ),
                  border: Border.all(
                    color: context.coloresNaturales.borde(
                      seleccionado ? const Color(0xFFFDE047) : Colors.white54,
                    ),
                    width: seleccionado ? 2.4 : 1.4,
                  ),
                ),
              ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: iluminado ? 1.0 : 0.14,
              child: Transform.scale(
                scale: seleccionado ? 1.08 : 0.94,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SpriteEspecieSantuario(id: animal.id, tamano: 58),
                ),
              ),
            ),
            if (esNoche && !iluminado)
              despierto
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.5,
                          height: 6.5,
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              Color(0xFFFDE047),
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: context.coloresNaturales.sombra(
                                  Color(0xFFF59E0B),
                                ),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 6.5,
                          height: 6.5,
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              Color(0xFFFDE047),
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: context.coloresNaturales.sombra(
                                  Color(0xFFF59E0B),
                                ),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Zzz',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF93C5FD),
                        ),
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}

class _PintorPaisajeReserva extends CustomPainter {
  const _PintorPaisajeReserva({required this.esNoche, required this.faseAnim});

  final bool esNoche;
  final double faseAnim;

  void _etiquetaBioma(Canvas canvas, String texto, Offset pos, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: 9.0,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: pos, width: tp.width + 12, height: tp.height + 5),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      r,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.65),
    );
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Cielo diurno o nocturno
    final coloresCielo = esNoche
        ? const [Color(0xFF070B14), Color(0xFF1E293B), Color(0xFF0F172A)]
        : const [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFE0F2FE)];
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: coloresCielo,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 2. Sol o Luna + Estrellas
    if (esNoche) {
      final pEstrella = Paint()..color = const Color(0xFFFEF08A);
      for (final (sx, sy, r) in [
        (0.07, 0.09, 1.8),
        (0.19, 0.07, 2.2),
        (0.35, 0.11, 1.7),
        (0.49, 0.06, 2.4),
        (0.64, 0.10, 1.9),
        (0.76, 0.08, 2.1),
      ]) {
        final parpadeo = 0.5 + 0.5 * math.sin(faseAnim * 2 * math.pi + sx * 12);
        canvas.drawCircle(
          Offset(w * sx, h * sy),
          r * (0.8 + 0.4 * parpadeo),
          pEstrella,
        );
      }
      canvas.drawCircle(
        Offset(w * 0.88, h * 0.13),
        19,
        Paint()..color = const Color(0xFFFEF9C3),
      );
      canvas.drawCircle(
        Offset(w * 0.90, h * 0.11),
        16,
        Paint()..color = const Color(0xFF0D1526),
      );
    } else {
      final solPos = Offset(w * 0.86, h * 0.14);
      canvas.drawCircle(
        solPos,
        28,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
      );
      canvas.drawCircle(solPos, 19, Paint()..color = const Color(0xFFFACC15));
    }

    // 3. Cordillera montañosa al fondo con cumbres nevadas (donde nace el río dulce)
    final montanas = Path()
      ..moveTo(0, h * 0.50)
      ..lineTo(w * 0.12, h * 0.28)
      ..lineTo(w * 0.25, h * 0.18)
      ..lineTo(w * 0.36, h * 0.38)
      ..lineTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.58, h * 0.44)
      ..lineTo(w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      montanas,
      Paint()
        ..color = esNoche
            ? const Color(0xFF1E293B)
            : const Color(0xFF64748B).withValues(alpha: 0.65),
    );
    // Cumbre nevada donde nace el río de montaña
    final nieveCumbre = Path()
      ..moveTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.42, h * 0.31)
      ..lineTo(w * 0.46, h * 0.29)
      ..lineTo(w * 0.50, h * 0.31)
      ..close();
    canvas.drawPath(
      nieveCumbre,
      Paint()
        ..color = esNoche ? const Color(0xFF94A3B8) : const Color(0xFFF8FAFC),
    );

    // 4. BIOMA 1 (Izquierda, 0.00..0.34): BOSQUE Y MONTAÑA
    final praderaBosque = Path()
      ..moveTo(0, h * 0.44)
      ..quadraticBezierTo(w * 0.18, h * 0.40, w * 0.35, h * 0.48)
      ..lineTo(w * 0.34, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      praderaBosque,
      Paint()
        ..color = esNoche ? const Color(0xFF064E3B) : const Color(0xFF22C55E),
    );

    // Gran árbol del dosel (Tucán) + madriguera del zorro + osera de roca (Oso)
    canvas.drawRect(
      Rect.fromLTWH(w * 0.09, h * 0.24, w * 0.045, h * 0.34),
      Paint()
        ..color = esNoche ? const Color(0xFF451A03) : const Color(0xFF78350F),
    );
    for (final (cx, cy, r) in [
      (0.11, 0.22, 36.0),
      (0.06, 0.26, 28.0),
      (0.16, 0.26, 30.0),
    ]) {
      canvas.drawCircle(
        Offset(w * cx, h * cy),
        r,
        Paint()
          ..color = esNoche ? const Color(0xFF065F46) : const Color(0xFF15803D),
      );
    }

    // Cueva rocosa del oso pardo y madriguera del zorro
    final cuevaOso = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(w * 0.13, h * 0.72),
        width: w * 0.14,
        height: h * 0.22,
      ),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
    );
    canvas.drawRRect(
      cuevaOso,
      Paint()
        ..color = esNoche ? const Color(0xFF334155) : const Color(0xFF64748B),
    );
    canvas.drawRRect(
      cuevaOso.deflate(7),
      Paint()..color = const Color(0xFF0F172A),
    );

    // 5. BIOMA 2 (Centro-Izquierda, 0.34..0.55): RÍO Y CHARCA DE AGUA DULCE
    // Ribera herbosa esmeralda que rodea el río y la charca dulce
    final riberaDulce = Path()
      ..moveTo(w * 0.33, h * 0.48)
      ..quadraticBezierTo(w * 0.44, h * 0.45, w * 0.56, h * 0.49)
      ..lineTo(w * 0.56, h)
      ..lineTo(w * 0.32, h)
      ..close();
    canvas.drawPath(
      riberaDulce,
      Paint()
        ..color = esNoche ? const Color(0xFF065F46) : const Color(0xFF4ADE80),
    );

    // Cascada y curso alto del río bajando desde la montaña nevada hasta la charca
    final rioDulce = Path()
      ..moveTo(w * 0.45, h * 0.30)
      ..quadraticBezierTo(w * 0.43, h * 0.42, w * 0.44, h * 0.54)
      ..lineTo(w * 0.48, h * 0.54)
      ..quadraticBezierTo(w * 0.47, h * 0.42, w * 0.47, h * 0.30)
      ..close();
    canvas.drawPath(
      rioDulce,
      Paint()
        ..color = esNoche ? const Color(0xFF0284C7) : const Color(0xFF38BDF8),
    );

    // Charca de agua dulce turquesa (completamente separada del mar por las dunas y rocas)
    final charcaRect = Rect.fromCenter(
      center: Offset(w * 0.45, h * 0.74),
      width: w * 0.21,
      height: h * 0.38,
    );
    canvas.drawOval(
      charcaRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: esNoche
              ? const [Color(0xFF0E7490), Color(0xFF155E75)]
              : const [Color(0xFF67E8F9), Color(0xFF06B6D4)],
        ).createShader(charcaRect),
    );
    // Borde de guijarros de río y espadañas/juncos alrededor de la charca dulce
    for (final (gx, gy) in [
      (0.35, 0.64),
      (0.36, 0.78),
      (0.54, 0.66),
      (0.54, 0.80),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * gx, h * gy), width: 14, height: 8),
        Paint()..color = const Color(0xFF94A3B8),
      );
    }
    // Nenúfares de la rana en la charca dulce
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.42, h * 0.70),
        width: 44,
        height: 15,
      ),
      Paint()
        ..color = esNoche ? const Color(0xFF15803D) : const Color(0xFF22C55E),
    );

    // 6. BIOMA 3 (Centro-Derecha, 0.55..0.69): DUNAS Y BARRERA COSTERA
    // Separa físicamente el agua dulce continental del océano salado
    final dunas = Path()
      ..moveTo(w * 0.55, h * 0.50)
      ..quadraticBezierTo(w * 0.62, h * 0.35, w * 0.70, h * 0.48)
      ..lineTo(w * 0.69, h)
      ..lineTo(w * 0.55, h)
      ..close();
    canvas.drawPath(
      dunas,
      Paint()
        ..color = esNoche ? const Color(0xFF92400E) : const Color(0xFFFBBF24),
    );

    // 7. BIOMA 4 (Derecha, 0.69..1.00): OCÉANO PROFUNDO, ARRECIFE Y COSTA HELADA
    final oceano = Path()
      ..moveTo(w * 0.69, h * 0.46)
      ..quadraticBezierTo(w * 0.84, h * 0.44, w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(w * 0.68, h)
      ..close();
    canvas.drawPath(
      oceano,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: esNoche
              ? const [Color(0xFF1E3A8A), Color(0xFF0F172A)]
              : const [Color(0xFF0284C7), Color(0xFF1E3A8A)],
        ).createShader(Rect.fromLTWH(w * 0.68, h * 0.44, w * 0.32, h * 0.56)),
    );

    // Olas blancas del océano salado
    final pOla = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final ox = w * (0.72 + i * 0.08);
      final oy = h * (0.50 + (i % 2) * 0.09);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(ox, oy), width: 22, height: 8),
        math.pi,
        math.pi,
        false,
        pOla,
      );
    }

    // Bloque glaciar costero arriba a la derecha para el pingüino
    final glaciar = Path()
      ..moveTo(w * 0.85, h * 0.47)
      ..lineTo(w * 0.89, h * 0.33)
      ..lineTo(w * 0.96, h * 0.31)
      ..lineTo(w, h * 0.36)
      ..lineTo(w, h * 0.48)
      ..close();
    canvas.drawPath(
      glaciar,
      Paint()
        ..color = esNoche ? const Color(0xFF93C5FD) : const Color(0xFFE0F2FE),
    );

    // Arrecife de coral y cueva submarina del pulpo en el fondo del océano
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.81, h * 0.86),
        width: 58,
        height: 28,
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
    // Corales marinos junto a la cueva del pulpo
    final pCoral = Paint()
      ..color = const Color(0xFFF43F5E)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.73, h * 0.92),
      Offset(w * 0.72, h * 0.83),
      pCoral,
    );
    canvas.drawLine(
      Offset(w * 0.73, h * 0.87),
      Offset(w * 0.75, h * 0.84),
      pCoral,
    );

    // Etiquetas claras de cada ecosistema para distinguir Río/Charca vs Océano
    _etiquetaBioma(
      canvas,
      'BOSQUE',
      Offset(w * 0.16, h * 0.94),
      const Color(0xFF86EFAC),
    );
    _etiquetaBioma(
      canvas,
      'RÍO Y CHARCA DULCE',
      Offset(w * 0.44, h * 0.94),
      const Color(0xFF67E8F9),
    );
    _etiquetaBioma(
      canvas,
      'DUNAS',
      Offset(w * 0.62, h * 0.94),
      const Color(0xFFFDE047),
    );
    _etiquetaBioma(
      canvas,
      'OCÉANO Y COSTA',
      Offset(w * 0.84, h * 0.94),
      const Color(0xFF93C5FD),
    );
  }

  @override
  bool shouldRepaint(covariant _PintorPaisajeReserva oldDelegate) =>
      oldDelegate.esNoche != esNoche || oldDelegate.faseAnim != faseAnim;
}

class _PintorHazLinternaNocturna extends CustomPainter {
  const _PintorHazLinternaNocturna({
    required this.focoRelativo,
    required this.faseAnim,
  });

  final Offset focoRelativo;
  final double faseAnim;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centroFoco = Offset(w * focoRelativo.dx, h * focoRelativo.dy);
    final origenLinterna = Offset(w * 0.50, h + 10);
    final radioFoco = math.min(w, h) * 0.25;

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xCC050811),
    );

    final angulo = math.atan2(
      centroFoco.dy - origenLinterna.dy,
      centroFoco.dx - origenLinterna.dx,
    );
    final perp = angulo + math.pi / 2;
    final p1 = Offset(
      centroFoco.dx + math.cos(perp) * radioFoco * 0.88,
      centroFoco.dy + math.sin(perp) * radioFoco * 0.88,
    );
    final p2 = Offset(
      centroFoco.dx - math.cos(perp) * radioFoco * 0.88,
      centroFoco.dy - math.sin(perp) * radioFoco * 0.88,
    );
    final conoPath = Path()
      ..moveTo(origenLinterna.dx - 16, origenLinterna.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(origenLinterna.dx + 16, origenLinterna.dy)
      ..close();

    canvas.drawPath(
      conoPath,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = Colors.black.withValues(alpha: 0.55),
    );

    canvas.drawCircle(
      centroFoco,
      radioFoco,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = RadialGradient(
          colors: [
            Colors.black,
            Colors.black.withValues(alpha: 0.85),
            Colors.transparent,
          ],
          stops: const [0.0, 0.68, 1.0],
        ).createShader(Rect.fromCircle(center: centroFoco, radius: radioFoco)),
    );
    canvas.restore();

    canvas.drawPath(
      conoPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFFFDE047).withValues(alpha: 0.25),
            const Color(0xFFFDE047).withValues(alpha: 0.06),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      centroFoco,
      radioFoco * 0.92,
      Paint()
        ..color = const Color(0xFFFDE047).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final pLuciernaga = Paint()..color = const Color(0xFFBEF264);
    for (var i = 0; i < 6; i++) {
      final fx =
          (0.12 + i * 0.15 + 0.03 * math.sin(faseAnim * 2 * math.pi + i));
      final fy =
          (0.35 + (i % 3) * 0.16 + 0.04 * math.cos(faseAnim * 2 * math.pi + i));
      canvas.drawCircle(Offset(w * fx, h * fy), 2.5, pLuciernaga);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorHazLinternaNocturna oldDelegate) =>
      oldDelegate.focoRelativo != focoRelativo ||
      oldDelegate.faseAnim != faseAnim;
}
