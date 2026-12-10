part of '../laboratorio_zona.dart';

// ============================================================================
// 3. NUESTRO CUERPO: EL ESCÁNER DE RAYOS X
// ============================================================================
//
// Un niño visto con rayos X. Se elige qué está haciendo el cuerpo (dormir,
// estar en reposo, haber comido o correr) y se pasa la franja del escáner
// arriba y abajo: dentro de la franja se ven los órganos trabajando (el
// corazón late a su ritmo, los pulmones se llenan, el estómago bate la
// comida) y fuera solo se adivinan. Los medidores cuentan los latidos y las
// respiraciones por minuto, y cada resultado se puede anotar en el cuaderno
// para comparar actividades.

/// Lo que puede estar haciendo el cuerpo: (id, nombre, icono, latidos por
/// minuto, respiraciones por minuto). Valores típicos de un niño de primaria.
const _actividadesCuerpo = [
  ('dormir', 'Durmiendo', Icons.bedtime_rounded, 70, 16),
  ('reposo', 'En reposo', Icons.self_improvement_rounded, 85, 20),
  ('comer', 'Tras comer', Icons.restaurant_rounded, 95, 20),
  ('correr', 'Corriendo', Icons.directions_run_rounded, 150, 40),
];

/// Los órganos del escáner, del fondo al frente: (id, nombre, aparato).
const _organosEscaner = [
  ('esqueleto', 'Huesos y músculos', 'locomotor'),
  ('pulmones', 'Pulmones', 'respiratorio'),
  ('rinones', 'Riñones', 'excretor'),
  ('intestinos', 'Intestinos', 'digestivo'),
  ('higado', 'Hígado', 'digestivo'),
  ('estomago', 'Estómago', 'digestivo'),
  ('corazon', 'Corazón', 'circulatorio'),
  ('cerebro', 'Cerebro', 'nervioso'),
];

/// Los aparatos: (id, nombre corto, nombre completo, color).
const _aparatosCuerpo = [
  ('nervioso', 'Nervioso', 'Sistema nervioso', Color(0xFF7C3AED)),
  ('respiratorio', 'Respiratorio', 'Aparato respiratorio', Color(0xFF0284C7)),
  ('circulatorio', 'Circulatorio', 'Aparato circulatorio', Color(0xFFE11D48)),
  ('digestivo', 'Digestivo', 'Aparato digestivo', Color(0xFFD97706)),
  ('excretor', 'Excretor', 'Aparato excretor', Color(0xFF0D9488)),
  ('locomotor', 'Locomotor', 'Aparato locomotor', Color(0xFF475569)),
];

/// Los órganos que más trabajan en cada actividad.
const _trabajanMas = {
  'dormir': {'cerebro'},
  'reposo': <String>{},
  'comer': {'estomago', 'intestinos', 'higado'},
  'correr': {'corazon', 'pulmones', 'esqueleto'},
};

/// Alto de la franja del escáner, en puntos del lienzo del cuerpo.
const _altoFranja = 96.0;

(String, String, String, Color) _aparatoDe(String organo) {
  final aparato = _organosEscaner.firstWhere((o) => o.$1 == organo).$3;
  final datos = _aparatosCuerpo.firstWhere((a) => a.$1 == aparato);
  return (datos.$1, datos.$2, datos.$3, datos.$4);
}

String _nombreOrgano(String organo) =>
    _organosEscaner.firstWhere((o) => o.$1 == organo).$2;

String _funcionOrgano(String organo) => switch (organo) {
  'cerebro' =>
    'Dirige el cuerpo: recibe lo que notan los sentidos y manda órdenes.',
  'pulmones' => 'Toman el oxígeno del aire y echan el dióxido de carbono.',
  'corazon' => 'Es un músculo que bombea la sangre por todo el cuerpo.',
  'higado' =>
    'Fabrica la bilis, que ayuda a digerir las grasas, y guarda reservas.',
  'estomago' => 'Mezcla la comida con sus jugos hasta deshacerla en papilla.',
  'intestinos' =>
    'En el delgado, los nutrientes pasan a la sangre; el grueso recupera agua.',
  'rinones' => 'Limpian la sangre y fabrican la orina.',
  _ => 'Los huesos sostienen el cuerpo y los músculos tiran de ellos para moverlo.',
};

String _organoAhora(String organo, String actividad) => switch ((
  organo,
  actividad,
)) {
  ('cerebro', 'dormir') =>
    'No se apaga: ordena lo que has aprendido y crea los sueños.',
  ('cerebro', 'correr') =>
    'Manda órdenes a los músculos y cuida de que no pierdas el equilibrio.',
  ('cerebro', _) => 'Recibe lo que notan tus sentidos y decide qué hacer.',
  ('pulmones', 'correr') =>
    'Respiras mucho más deprisa para meter más oxígeno.',
  ('pulmones', 'dormir') => 'Respiras despacio, sin darte cuenta.',
  ('pulmones', _) => 'Respiras unas 20 veces por minuto sin pensar en ello.',
  ('corazon', 'correr') =>
    'Late muy deprisa para llevar más oxígeno a los músculos.',
  ('corazon', 'dormir') =>
    'Late más despacio: el cuerpo necesita menos oxígeno.',
  ('corazon', 'comer') =>
    'Late un poco más deprisa: manda más sangre al aparato digestivo.',
  ('corazon', _) => 'Late tranquilo, unas 85 veces por minuto.',
  ('estomago', 'comer') =>
    'Se mueve y bate la comida con sus jugos: trabaja a tope.',
  ('estomago', _) => 'Está casi vacío y se mueve poco.',
  ('intestinos', 'comer') =>
    'Los nutrientes de la comida pasan a la sangre poco a poco.',
  ('intestinos', _) =>
    'Siguen moviendo despacio lo que queda de la última comida.',
  ('higado', 'comer') => 'Manda bilis al intestino para digerir las grasas.',
  ('higado', _) => 'Guarda reservas de energía para cuando las necesites.',
  ('rinones', 'correr') =>
    'Al sudar pierdes agua y fabrican menos orina. ¡Bebe agua después!',
  ('rinones', _) => 'Limpian la sangre sin parar y forman la orina.',
  (_, 'correr') => 'Los músculos de las piernas tiran de los huesos sin parar y piden mucho oxígeno.',
  (_, 'dormir') => 'Los músculos se relajan y se reparan.',
  _ => 'Los huesos te sostienen y los músculos te mantienen derecho.',
};

String _explicacionActividad(String actividad) => switch (actividad) {
  'dormir' => 'Durmiendo, el cuerpo necesita poca energía: el corazón y la respiración van despacio. El cerebro, en cambio, sigue trabajando.',
  'comer' => 'Después de comer trabaja el aparato digestivo y le llega más sangre: el corazón late un poco más deprisa.',
  'correr' => 'Los músculos necesitan mucho oxígeno: respiras más deprisa para tomarlo y el corazón late muy rápido para repartirlo.',
  _ => 'Sentado y tranquilo, el corazón de un niño late unas 85 veces por minuto y respira unas 20 veces.',
};

class _LaboratorioRayosX extends StatefulWidget {
  const _LaboratorioRayosX();

  @override
  State<_LaboratorioRayosX> createState() => _LaboratorioRayosXState();
}

class _LaboratorioRayosXState extends State<_LaboratorioRayosX>
    with SingleTickerProviderStateMixin {
  /// Un reloj de un minuto: los latidos y las respiraciones se cuentan
  /// sobre él para que vayan a su ritmo de verdad.
  late final AnimationController _reloj = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  String _actividad = 'reposo';
  String _organo = 'corazon';
  String _aparato = 'todos';
  double _franjaY = 196;
  final _anotaciones = <String>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reloj.stop();
    } else if (!_reloj.isAnimating) {
      _reloj.repeat();
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  (String, String, IconData, int, int) get _datos =>
      _actividadesCuerpo.firstWhere((a) => a.$1 == _actividad);

  void _cambiar(VoidCallback cambio) {
    context.sonidoSeleccion();
    setState(cambio);
  }

  /// Elige el órgano [id] y lleva la franja hasta él.
  void _elegirOrgano(String id) {
    final sitio = sitioOrganoCuerpo(id)!;
    _cambiar(() {
      _organo = id;
      _franjaY = id == 'esqueleto' ? 330 : sitio.center.dy;
    });
  }

  /// Mueve la franja hasta [punto] (en el lienzo del cuerpo) y escanea el
  /// órgano que haya debajo.
  void _escanear(Offset punto, {bool sonar = false}) {
    final y = punto.dy.clamp(_altoFranja / 2, lienzoCuerpo.height - 30);
    String? encontrado;
    for (final (id, _, _) in _organosEscaner.reversed) {
      if (sitioOrganoCuerpo(id)!.contains(Offset(punto.dx, y))) {
        encontrado = id;
        break;
      }
    }
    if (sonar && encontrado != null && encontrado != _organo) {
      context.sonidoSeleccion();
    }
    setState(() {
      _franjaY = y;
      if (encontrado != null) _organo = encontrado;
    });
  }

  void _anotar() {
    context.sonidoToque();
    setState(() {
      _anotaciones.add(_actividad);
      if (_anotaciones.length > 6) _anotaciones.removeAt(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final datos = _datos;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _GuiaEscaner(),
          const SizedBox(height: 10),
          _PanelActividades(
            elegida: _actividad,
            onElegir: (id) => _cambiar(() => _actividad = id),
          ),
          const SizedBox(height: 10),
          _visor(),
          const SizedBox(height: 8),
          _ChipsOrganos(elegido: _organo, onElegir: _elegirOrgano),
          const SizedBox(height: 10),
          _FichaOrganoEscaner(
            organo: _organo,
            actividad: _actividad,
            trabajaMas: _trabajanMas[_actividad]!.contains(_organo),
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: _reloj,
            builder: (context, _) => _MedidoresCuerpo(
              latidos: datos.$4,
              respiraciones: datos.$5,
              segundos: _reloj.value * 60,
              explicacion: _explicacionActividad(_actividad),
              onAnotar: _anotar,
            ),
          ),
          const SizedBox(height: 10),
          _FiltroAparatos(
            elegido: _aparato,
            onElegir: (id) => _cambiar(() => _aparato = id),
          ),
          const SizedBox(height: 10),
          _CuadernoCuerpo(anotaciones: _anotaciones),
        ],
      ),
    );
  }

  Widget _visor() {
    final colores = context.coloresNaturales;
    return LayoutBuilder(
      builder: (context, restricciones) {
        final escala = math.min(
          (restricciones.maxWidth - 6) / lienzoCuerpo.width,
          520 / lienzoCuerpo.height,
        );
        final ancho = lienzoCuerpo.width * escala;
        final alto = lienzoCuerpo.height * escala;
        Offset aLienzo(Offset local) => Offset(
          (local.dx - (restricciones.maxWidth - ancho) / 2) / escala,
          local.dy / escala,
        );
        return Semantics(
          label: context.tr(
            'Escáner de rayos X. Arrastra la franja para mirar dentro del cuerpo.',
          ),
          child: Container(
            key: const Key('visor-rayos-x'),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFF071022)),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colores.borde(const Color(0xFF0284C7)),
                width: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) =>
                    _escanear(aLienzo(d.localPosition), sonar: true),
                onVerticalDragUpdate: (d) =>
                    _escanear(aLienzo(d.localPosition), sonar: true),
                child: Center(
                  child: SizedBox(
                    width: ancho,
                    height: alto,
                    child: AnimatedBuilder(
                      animation: _reloj,
                      builder: (context, _) => _escena(escala),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _escena(double escala) {
    final segundos = _reloj.value * 60;
    final datos = _datos;
    // Fase de 0 a 1 de cada latido y de cada respiración.
    final latido = (segundos * datos.$4 / 60) % 1;
    final respiro = (segundos * datos.$5 / 60) % 1;
    final franja = Rect.fromLTWH(
      0,
      (_franjaY - _altoFranja / 2) * escala,
      lienzoCuerpo.width * escala,
      _altoFranja * escala,
    );
    final trabajan = _trabajanMas[_actividad]!;
    // Los huesos ya los pinta la silueta: los demás órganos van encima.
    final dibujados = [
      for (final (id, _, _) in _organosEscaner)
        if (id != 'esqueleto') id,
    ];

    Widget organo(String id, {required bool dentro}) {
      final sitio = sitioOrganoCuerpo(id)!;
      final (aparato, _, _, _) = _aparatoDe(id);
      final apagado = _aparato != 'todos' && _aparato != aparato;
      final double escalaOrgano = switch (id) {
        // El corazón se encoge un momento en cada latido.
        'corazon' => 1 + .09 * math.max(0, math.sin(latido * 2 * math.pi)),
        // Los pulmones se hinchan al coger aire y se deshinchan al soltarlo.
        'pulmones' => 1 + .06 * math.sin(respiro * 2 * math.pi),
        'estomago' when _actividad == 'comer' =>
          1 + .04 * math.sin(segundos * 2 * math.pi / 2.5),
        'intestinos' when _actividad == 'comer' =>
          1 + .03 * math.sin(segundos * 2 * math.pi / 3),
        _ => 1.0,
      };
      return Positioned(
        left: sitio.left * escala,
        top: sitio.top * escala,
        width: sitio.width * escala,
        height: sitio.height * escala,
        child: Opacity(
          opacity: dentro ? (apagado ? .25 : 1) : (apagado ? .05 : .16),
          child: Transform.scale(
            scale: escalaOrgano,
            child: IconoOrgano(
              id: id,
              size: math.max(sitio.width, sitio.height) * escala,
            ),
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _PintorSiluetaRayos(franja: franja, escala: escala),
          ),
        ),
        for (final id in dibujados) organo(id, dentro: false),
        Positioned.fill(
          child: ClipRect(
            clipper: _RecorteFranja(franja),
            child: Stack(
              children: [for (final id in dibujados) organo(id, dentro: true)],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _PintorFranjaEscaner(
                franja: franja,
                escala: escala,
                elegido: _organo == 'esqueleto'
                    ? null
                    : sitioOrganoCuerpo(_organo)!,
                trabajan: [for (final id in trabajan) _insignia(id)],
                colorElegido: _aparatoDe(_organo).$4,
                pulso: (segundos / 1.4) % 1,
              ),
            ),
          ),
        ),
        Positioned(
          right: 6,
          top: (franja.top - 22).clamp(4.0, double.infinity),
          child: _RotuloFranja(texto: _nombreOrgano(_organo)),
        ),
      ],
    );
  }
}

/// Dónde va la insignia de «trabaja más» de cada órgano, en el lienzo.
Offset _insignia(String id) => id == 'esqueleto'
    ? const Offset(250, 372)
    : sitioOrganoCuerpo(id)!.topRight.translate(-6, 6);

class _RecorteFranja extends CustomClipper<Rect> {
  const _RecorteFranja(this.franja);

  final Rect franja;

  @override
  Rect getClip(Size size) => franja;

  @override
  bool shouldReclip(_RecorteFranja old) => old.franja != franja;
}

class _RotuloFranja extends StatelessWidget {
  const _RotuloFranja({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFF0C4A6E),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: const Color(0xFF7DD3FC), width: 1.2),
    ),
    child: Texto(
      texto,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w900,
        color: Colors.white,
      ),
    ),
  );
}

/// Natu con bata explica el experimento.
class _GuiaEscaner extends StatelessWidget {
  const _GuiaEscaner();

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFF7DD3FC)),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          const DibujoMascota(gesto: 'pista', tamano: 50, traje: 'doctor'),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  'El escáner del cuerpo',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(const Color(0xFF0C4A6E)),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  'Elige qué hace el cuerpo y pasa el escáner arriba y abajo. ¿Qué órganos trabajan más? ¿Cuándo late más deprisa el corazón?',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: colores.tenue,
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

class _PanelActividades extends StatelessWidget {
  const _PanelActividades({required this.elegida, required this.onElegir});

  final String elegida;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(const Color(0xFFE2E8F0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.accessibility_new_rounded,
                size: 18,
                color: colores.contenido(const Color(0xFFE11D48)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  '¿Qué está haciendo el cuerpo?',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: colores.tinta,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (id, nombre, icono, _, _) in _actividadesCuerpo)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    child: _BotonControlLaboratorio(
                      key: Key('accion-cuerpo-$id'),
                      icono: icono,
                      etiqueta: context.tr(nombre),
                      activo: elegida == id,
                      colorActivo: const Color(0xFFE11D48),
                      alPulsar: () => onElegir(id),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Los órganos en fila, para elegirlos sin tener que acertar en el dibujo.
class _ChipsOrganos extends StatelessWidget {
  const _ChipsOrganos({required this.elegido, required this.onElegir});

  final String elegido;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    const orden = [
      'cerebro',
      'pulmones',
      'corazon',
      'higado',
      'estomago',
      'intestinos',
      'rinones',
      'esqueleto',
    ];
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final id in orden)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Semantics(
                button: true,
                selected: id == elegido,
                label: context.tr(_nombreOrgano(id)),
                child: Material(
                  color: colores.superficie(
                    id == elegido ? const Color(0xFFE0F2FE) : Colors.white,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    key: Key('organo-escaner-$id'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onElegir(id),
                    child: Container(
                      width: 60,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colores.borde(
                            id == elegido
                                ? const Color(0xFF0284C7)
                                : const Color(0xFFE2E8F0),
                          ),
                          width: id == elegido ? 2.2 : 1.2,
                        ),
                      ),
                      child: ExcludeSemantics(
                        child: IconoOrgano(id: id, size: 52),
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
}

class _FichaOrganoEscaner extends StatelessWidget {
  const _FichaOrganoEscaner({
    required this.organo,
    required this.actividad,
    required this.trabajaMas,
  });

  final String organo;
  final String actividad;
  final bool trabajaMas;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (_, _, aparato, color) = _aparatoDe(organo);
    final icono = _actividadesCuerpo.firstWhere((a) => a.$1 == actividad).$3;
    return Container(
      key: const Key('ficha-organo-escaner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(color), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconoOrgano(id: organo, size: 60),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Texto(
                      _nombreOrgano(organo),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: colores.tinta,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colores.superficie(color.withValues(alpha: .12)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Texto(
                        aparato,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: colores.contenido(color),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Texto(
                  _funcionOrgano(organo),
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: colores.tenue,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colores.superficie(
                      trabajaMas
                          ? const Color(0xFFFFF1F2)
                          : const Color(0xFFF8FAFC),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        icono,
                        size: 18,
                        color: colores.contenido(
                          trabajaMas
                              ? const Color(0xFFE11D48)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Texto(
                          _organoAhora(organo, actividad),
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: colores.tinta,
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
      ),
    );
  }
}

/// Los latidos y las respiraciones por minuto, con un corazón que late y
/// unos pulmones que respiran a ese ritmo.
class _MedidoresCuerpo extends StatelessWidget {
  const _MedidoresCuerpo({
    required this.latidos,
    required this.respiraciones,
    required this.segundos,
    required this.explicacion,
    required this.onAnotar,
  });

  final int latidos;
  final int respiraciones;
  final double segundos;
  final String explicacion;
  final VoidCallback onAnotar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final latido = (segundos * latidos / 60) % 1;
    final respiro = (segundos * respiraciones / 60) % 1;
    Widget medidor({
      required Key clave,
      required IconData icono,
      required double escala,
      required int valor,
      required String unidad,
      required double maximo,
      required Color color,
    }) => Expanded(
      child: Container(
        key: clave,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colores.superficie(color.withValues(alpha: .07)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 30,
                  child: Transform.scale(
                    scale: escala,
                    child: Icon(
                      icono,
                      size: 26,
                      color: colores.contenido(color),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$valor',
                  style: TextStyle(
                    fontSize: 28,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Texto(
              unidad,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: colores.tenue,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: valor / maximo,
                minHeight: 7,
                color: colores.contenido(color),
                backgroundColor: colores.superficie(
                  color.withValues(alpha: .15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFFBAE6FD)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              medidor(
                clave: const Key('medidor-latidos'),
                icono: Icons.favorite_rounded,
                escala: 1 + .18 * math.max(0, math.sin(latido * 2 * math.pi)),
                valor: latidos,
                unidad: 'latidos por minuto',
                maximo: 170,
                color: const Color(0xFFE11D48),
              ),
              const SizedBox(width: 8),
              medidor(
                clave: const Key('medidor-respiraciones'),
                icono: Icons.air_rounded,
                escala: 1 + .12 * math.sin(respiro * 2 * math.pi),
                valor: respiraciones,
                unidad: 'respiraciones por minuto',
                maximo: 45,
                color: const Color(0xFF0284C7),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Texto(
            explicacion,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: colores.tinta,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('anotar-cuerpo'),
            onPressed: onAnotar,
            icon: const Icon(Icons.edit_note_rounded),
            label: Texto('Anotar este resultado'),
          ),
        ],
      ),
    );
  }
}

class _FiltroAparatos extends StatelessWidget {
  const _FiltroAparatos({required this.elegido, required this.onElegir});

  final String elegido;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    Widget chip(String id, String nombre, Color color) => ChoiceChip(
      key: Key('capa-rayos-$id'),
      avatar: CircleAvatar(
        backgroundColor: colores.contenido(color),
        radius: 6,
      ),
      label: Texto(nombre),
      selected: elegido == id,
      showCheckmark: false,
      selectedColor: colores.superficie(color.withValues(alpha: .18)),
      side: BorderSide(
        color: colores.borde(elegido == id ? color : const Color(0xFFE2E8F0)),
        width: elegido == id ? 2 : 1,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: colores.tinta,
      ),
      onSelected: (_) => onElegir(id),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(const Color(0xFFE2E8F0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Texto(
            'Ver un solo aparato',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: colores.tinta,
            ),
          ),
          const SizedBox(height: 2),
          Texto(
            'Los órganos que trabajan juntos forman un aparato. Elige uno y el escáner solo enseñará los suyos.',
            style: TextStyle(
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: colores.tenue,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              chip('todos', 'Todos', const Color(0xFF0F172A)),
              for (final (id, nombre, _, color) in _aparatosCuerpo)
                chip(id, nombre, color),
            ],
          ),
        ],
      ),
    );
  }
}

class _CuadernoCuerpo extends StatelessWidget {
  const _CuadernoCuerpo({required this.anotaciones});

  final List<String> anotaciones;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: const Key('cuaderno-cuerpo'),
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
                  'Cuaderno del experimento',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: colores.tinta,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (anotaciones.isEmpty)
            Texto(
              'Anota el resultado durmiendo y corriendo. ¿Cuántas veces más late el corazón al correr?',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colores.tenue,
              ),
            )
          else
            for (final (i, id) in anotaciones.indexed)
              Padding(
                key: Key('anotacion-cuerpo-$i'),
                padding: const EdgeInsets.only(bottom: 6),
                child: _FilaCuadernoCuerpo(actividad: id),
              ),
        ],
      ),
    );
  }
}

class _FilaCuadernoCuerpo extends StatelessWidget {
  const _FilaCuadernoCuerpo({required this.actividad});

  final String actividad;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (_, nombre, icono, latidos, respiraciones) = _actividadesCuerpo
        .firstWhere((a) => a.$1 == actividad);
    Widget barra(int valor, double maximo, Color color, IconData simbolo) =>
        Row(
          children: [
            Icon(simbolo, size: 13, color: colores.contenido(color)),
            const SizedBox(width: 4),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: valor / maximo,
                  child: Container(
                    height: 9,
                    decoration: BoxDecoration(
                      color: colores.contenido(color),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 30,
              child: Text(
                '$valor',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(color),
                ),
              ),
            ),
          ],
        );
    return Row(
      children: [
        Icon(
          icono,
          size: 20,
          color: colores.contenido(const Color(0xFFB45309)),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 96,
          child: Texto(
            nombre,
            maxLines: 2,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colores.tinta,
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              barra(
                latidos,
                170,
                const Color(0xFFE11D48),
                Icons.favorite_rounded,
              ),
              const SizedBox(height: 3),
              barra(
                respiraciones,
                45,
                const Color(0xFF0284C7),
                Icons.air_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Dibujos del escáner ---

/// El cuerpo visto con rayos X, en el lienzo [lienzoCuerpo]: la silueta
/// azul oscura y, dentro de la [franja], los huesos del tronco y la cabeza
/// brillando.
class _PintorSiluetaRayos extends CustomPainter {
  const _PintorSiluetaRayos({required this.franja, required this.escala});

  final Rect franja;
  final double escala;

  static const _brazo = [Offset(152, 146), Offset(124, 222), Offset(110, 288)];
  static const _pierna = [Offset(178, 314), Offset(175, 368), Offset(172, 410)];

  static List<Offset> _espejo(List<Offset> puntos) => [
    for (final p in puntos) Offset(lienzoCuerpo.width - p.dx, p.dy),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // La rejilla del monitor.
    final rejilla = Paint()
      ..color = const Color(0xFF10223F)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), rejilla);
    }
    for (var y = 0.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rejilla);
    }

    canvas.save();
    canvas.scale(escala);
    final silueta = _silueta();
    canvas.drawPath(
      silueta,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(silueta, Paint()..color = const Color(0xFF0D2140));
    canvas.drawPath(
      silueta,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Fuera de la franja los huesos apenas se adivinan; dentro, brillan.
    _huesos(canvas, .18);
    canvas.restore();

    canvas.save();
    canvas.clipRect(franja);
    canvas.drawRect(
      franja,
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: .08),
    );
    canvas.scale(escala);
    _huesos(canvas, .9);
    canvas.restore();
  }

  /// La silueta del niño: cabeza, cuello, tronco y extremidades.
  Path _silueta() {
    var silueta = Path()
      ..addOval(
        Rect.fromCenter(center: const Offset(200, 52), width: 116, height: 104),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(184, 92, 32, 36),
          const Radius.circular(8),
        ),
      );
    final tronco = Path()
      ..moveTo(176, 118)
      ..lineTo(224, 118)
      ..quadraticBezierTo(262, 120, 268, 150)
      ..quadraticBezierTo(266, 250, 256, 330)
      ..lineTo(144, 330)
      ..quadraticBezierTo(134, 250, 132, 150)
      ..quadraticBezierTo(138, 120, 176, 118)
      ..close();
    silueta = Path.combine(PathOperation.union, silueta, tronco);
    for (final (puntos, ancho) in [
      (_brazo, 30.0),
      (_espejo(_brazo), 30.0),
      (_pierna, 42.0),
      (_espejo(_pierna), 42.0),
    ]) {
      // Cada tramo del brazo o de la pierna es una cápsula.
      for (var i = 0; i < puntos.length - 1; i++) {
        silueta = Path.combine(
          PathOperation.union,
          silueta,
          _capsula(puntos[i], puntos[i + 1], ancho / 2),
        );
      }
    }
    for (final s in [-1.0, 1.0]) {
      silueta = Path.combine(
        PathOperation.union,
        silueta,
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(200 + s * 92, 300),
            width: 30,
            height: 34,
          ),
        ),
      );
    }
    return silueta;
  }

  static Path _capsula(Offset a, Offset b, double radio) {
    final d = b - a;
    final largo = d.distance;
    final angulo = math.atan2(d.dy, d.dx);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-radio, -radio, largo + radio * 2, radio * 2),
      Radius.circular(radio),
    );
    final matriz = Matrix4.identity()
      ..translateByDouble(a.dx, a.dy, 0, 1)
      ..rotateZ(angulo);
    return (Path()..addRRect(rect)).transform(matriz.storage);
  }

  void _huesos(Canvas canvas, double brillo) {
    final relleno = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: brillo);
    final trazo = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: brillo)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final fino = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: brillo * .9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    // Cráneo y mandíbula.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(200, 48), width: 104, height: 90),
      fino,
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(200, 70), width: 64, height: 50),
      .25,
      math.pi - .5,
      false,
      fino,
    );
    // Columna: una vértebra tras otra hasta la pelvis.
    for (var y = 96.0; y < 318; y += 11) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(200, y), width: 14, height: 8),
          const Radius.circular(2.5),
        ),
        relleno,
      );
    }
    // Clavículas y costillas.
    for (final s in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(200 + s * 10, 128),
        Offset(200 + s * 58, 132),
        trazo,
      );
      for (var i = 0; i < 7; i++) {
        final y = 142.0 + i * 14;
        final ancho = 52.0 - (i - 2).abs() * 3;
        canvas.drawPath(
          Path()
            ..moveTo(200 + s * 8, y)
            ..quadraticBezierTo(
              200 + s * (ancho + 8),
              y - 6,
              200 + s * ancho,
              y + 22,
            ),
          fino,
        );
      }
      // Pelvis.
      canvas.drawPath(
        Path()
          ..moveTo(200 + s * 8, 300)
          ..quadraticBezierTo(200 + s * 56, 280, 200 + s * 50, 322)
          ..quadraticBezierTo(200 + s * 34, 330, 200 + s * 14, 326),
        fino,
      );
    }
    // Huesos largos de brazos y piernas, con sus articulaciones.
    for (final puntos in [_brazo, _espejo(_brazo), _pierna, _espejo(_pierna)]) {
      for (var i = 0; i < puntos.length - 1; i++) {
        final a = Offset.lerp(puntos[i], puntos[i + 1], .1)!;
        final b = Offset.lerp(puntos[i], puntos[i + 1], .9)!;
        canvas.drawLine(a, b, trazo);
      }
      canvas.drawCircle(puntos[1], 5, relleno);
    }
  }

  @override
  bool shouldRepaint(_PintorSiluetaRayos old) =>
      old.franja != franja || old.escala != escala;
}

/// La franja del escáner con su luz, el órgano elegido rodeado y un pulso en
/// los órganos que más trabajan.
class _PintorFranjaEscaner extends CustomPainter {
  const _PintorFranjaEscaner({
    required this.franja,
    required this.escala,
    required this.elegido,
    required this.trabajan,
    required this.colorElegido,
    required this.pulso,
  });

  final Rect franja;
  final double escala;
  final Rect? elegido;
  final List<Offset> trabajan;
  final Color colorElegido;
  final double pulso;

  @override
  void paint(Canvas canvas, Size size) {
    // Bordes de la franja con un brillo de láser.
    for (final y in [franja.top, franja.bottom]) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: .45)
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = const Color(0xFFBAE6FD)
          ..strokeWidth = 1.6,
      );
    }
    // Asa para arrastrar la franja.
    final asa = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(18, franja.center.dy),
        width: 14,
        height: 40,
      ),
      const Radius.circular(7),
    );
    canvas.drawRRect(asa, Paint()..color = const Color(0xFF0284C7));
    for (final d in [-8.0, 0.0, 8.0]) {
      canvas.drawLine(
        Offset(14, franja.center.dy + d),
        Offset(22, franja.center.dy + d),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.save();
    canvas.scale(escala);
    // El órgano elegido, rodeado con el color de su aparato.
    if (elegido case final sitio?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(sitio.inflate(4), const Radius.circular(12)),
        Paint()
          ..color = colorElegido
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }
    // Los órganos que más trabajan llevan una insignia que late.
    for (final centro in trabajan) {
      canvas.drawCircle(
        centro,
        8 + pulso * 12,
        Paint()
          ..color = const Color(0xFFFB7185).withValues(alpha: (1 - pulso) * .6),
      );
      canvas.drawCircle(centro, 8, Paint()..color = const Color(0xFFE11D48));
      canvas.drawCircle(
        centro,
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      // Un rayo pequeño: «a tope».
      canvas.drawPath(
        Path()
          ..moveTo(centro.dx + 1.5, centro.dy - 5)
          ..lineTo(centro.dx - 3, centro.dy + 1)
          ..lineTo(centro.dx, centro.dy + 1)
          ..lineTo(centro.dx - 1.5, centro.dy + 5)
          ..lineTo(centro.dx + 3, centro.dy - 1)
          ..lineTo(centro.dx, centro.dy - 1)
          ..close(),
        Paint()..color = Colors.white,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorFranjaEscaner old) => true;
}
