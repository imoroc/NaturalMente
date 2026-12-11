part of '../laboratorio_zona.dart';

// ============================================================================
// 3. NUESTRO CUERPO: EL ESCÁNER DEL CUERPO
// ============================================================================
//
// Un niño visto con un escáner en vivo. Se elige qué está haciendo el cuerpo
// (dormir, estar en reposo, haber comido o correr) y en el escáner cada
// órgano brilla según cuánto trabaja: apagado si trabaja poco, azul si
// trabaja como siempre y naranja si trabaja mucho. El corazón late y los
// pulmones respiran a su ritmo, y los medidores del propio escáner cuentan
// los latidos y las respiraciones por minuto.
//
// Debajo se puede ver un aparato entero: el escáner enseña solo sus partes,
// numeradas, y lo que viaja por él (la sangre, el aire, la comida, los
// mensajes de los nervios o la orina), al ritmo de lo que hace el cuerpo.
// El cuaderno apunta solo cada actividad que se prueba para compararlas.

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
  ('esqueleto', 'Músculos y huesos', 'locomotor'),
  ('rinones', 'Riñones', 'excretor'),
  ('pulmones', 'Pulmones', 'respiratorio'),
  ('intestinos', 'Intestinos', 'digestivo'),
  ('higado', 'Hígado', 'digestivo'),
  ('estomago', 'Estómago', 'digestivo'),
  ('corazon', 'Corazón', 'circulatorio'),
  ('cerebro', 'Cerebro', 'nervioso'),
];

/// Órganos que se pintan con código, en su sitio del lienzo.
const _organosPintados = {'esqueleto', 'rinones', 'higado'};

/// Los aparatos: (id, nombre corto, nombre completo, color).
const _aparatosCuerpo = [
  ('nervioso', 'Nervioso', 'Sistema nervioso', Color(0xFF7C3AED)),
  ('respiratorio', 'Respiratorio', 'Aparato respiratorio', Color(0xFF0284C7)),
  ('circulatorio', 'Circulatorio', 'Aparato circulatorio', Color(0xFFE11D48)),
  ('digestivo', 'Digestivo', 'Aparato digestivo', Color(0xFFD97706)),
  ('excretor', 'Excretor', 'Aparato excretor', Color(0xFF0D9488)),
  ('locomotor', 'Locomotor', 'Aparato locomotor', Color(0xFF475569)),
];

/// Cuánto trabaja cada órgano en cada actividad: 0 poco, 1 como siempre,
/// 2 mucho. Lo que cuenta es el esfuerzo de cada órgano comparado con su
/// trabajo normal, no cuánta energía gasta en total.
const _trabajoOrganos = <String, Map<String, int>>{
  'dormir': {
    'cerebro': 1,
    'corazon': 0,
    'pulmones': 0,
    'estomago': 0,
    'intestinos': 1,
    'higado': 1,
    'rinones': 0,
    'esqueleto': 0,
  },
  'reposo': {
    'cerebro': 1,
    'corazon': 1,
    'pulmones': 1,
    'estomago': 0,
    'intestinos': 1,
    'higado': 1,
    'rinones': 1,
    'esqueleto': 0,
  },
  'comer': {
    'cerebro': 1,
    'corazon': 1,
    'pulmones': 1,
    'estomago': 2,
    'intestinos': 2,
    'higado': 2,
    'rinones': 1,
    'esqueleto': 0,
  },
  'correr': {
    'cerebro': 1,
    'corazon': 2,
    'pulmones': 2,
    'estomago': 0,
    'intestinos': 0,
    'higado': 2,
    'rinones': 0,
    'esqueleto': 2,
  },
};

/// Nombre y color de cada nivel de trabajo.
const _nivelesTrabajo = [
  ('Poco', Color(0xFF64748B)),
  ('Normal', Color(0xFF22D3EE)),
  ('Mucho', Color(0xFFF97316)),
];

/// Las partes de cada aparato que se numeran en el escáner: (nombre, qué
/// hace, dónde está en el lienzo).
const _partesAparato = <String, List<(String, String, Offset)>>{
  'nervioso': [
    ('Cerebro', 'Piensa, recuerda y da las órdenes.', Offset(222, 40)),
    (
      'Médula espinal',
      'Va por dentro de la columna y lleva los mensajes entre el cerebro y el cuerpo.',
      Offset(200, 214),
    ),
    (
      'Nervios',
      'Llegan a todo el cuerpo, traen lo que notan los sentidos y llevan las órdenes a los músculos.',
      Offset(128, 214),
    ),
  ],
  'respiratorio': [
    ('Nariz', 'Calienta y limpia el aire que entra.', Offset(200, 80)),
    (
      'Tráquea',
      'El conducto que lleva el aire hasta los bronquios.',
      Offset(200, 116),
    ),
    (
      'Bronquios',
      'Se reparten por dentro de los pulmones como las ramas de un árbol.',
      Offset(176, 166),
    ),
    (
      'Pulmones',
      'En sus alvéolos el oxígeno pasa a la sangre.',
      Offset(236, 196),
    ),
    (
      'Diafragma',
      'El músculo de debajo. Al bajar entra el aire y al subir sale.',
      Offset(200, 244),
    ),
  ],
  'circulatorio': [
    ('Corazón', 'Bombea la sangre sin parar.', Offset(212, 196)),
    (
      'Arterias',
      'Llevan la sangre desde el corazón a todo el cuerpo, con oxígeno y nutrientes.',
      Offset(124, 206),
    ),
    (
      'Venas',
      'Devuelven la sangre al corazón, con lo que sobra de las células.',
      Offset(232, 380),
    ),
  ],
  'digestivo': [
    (
      'Boca',
      'Los dientes trocean la comida y la saliva la ablanda.',
      Offset(200, 92),
    ),
    (
      'Esófago',
      'El conducto musculoso que baja la comida al estómago.',
      Offset(203, 146),
    ),
    (
      'Estómago',
      'Bate la comida con sus jugos hasta hacer una papilla.',
      Offset(234, 252),
    ),
    (
      'Hígado',
      'Fabrica la bilis, que ayuda a digerir las grasas.',
      Offset(166, 240),
    ),
    (
      'Intestino delgado',
      'Los nutrientes de la comida pasan a la sangre.',
      Offset(204, 296),
    ),
    (
      'Intestino grueso',
      'Recoge el agua de lo que no se aprovecha.',
      Offset(160, 300),
    ),
  ],
  'excretor': [
    ('Riñones', 'Filtran la sangre y fabrican la orina.', Offset(160, 282)),
    (
      'Uréteres',
      'Llevan la orina de los riñones a la vejiga.',
      Offset(234, 302),
    ),
    ('Vejiga', 'Guarda la orina hasta que vas al baño.', Offset(200, 322)),
  ],
  'locomotor': [
    ('Huesos', 'Sostienen el cuerpo y protegen los órganos.', Offset(176, 344)),
    ('Músculos', 'Tiran de los huesos para moverlos.', Offset(272, 186)),
    (
      'Articulaciones',
      'Las uniones entre huesos, donde se dobla el cuerpo.',
      Offset(124, 222),
    ),
  ],
};

(String, String, String, Color) _aparatoDe(String organo) {
  final aparato = _organosEscaner.firstWhere((o) => o.$1 == organo).$3;
  return _datosAparato(aparato);
}

(String, String, String, Color) _datosAparato(String aparato) =>
    _aparatosCuerpo.firstWhere((a) => a.$1 == aparato);

String _nombreOrgano(String organo) =>
    _organosEscaner.firstWhere((o) => o.$1 == organo).$2;

int _trabajo(String actividad, String organo) =>
    _trabajoOrganos[actividad]![organo]!;

String _funcionOrgano(String organo) => switch (organo) {
  'cerebro' =>
    'Dirige el cuerpo, recibe lo que notan los sentidos y manda órdenes.',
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
    'No se apaga, sino que ordena lo que has aprendido y crea los sueños.',
  ('cerebro', 'correr') =>
    'Manda órdenes a los músculos y cuida de que no pierdas el equilibrio.',
  ('cerebro', _) => 'Recibe lo que notan tus sentidos y decide qué hacer.',
  ('pulmones', 'correr') =>
    'Respiras mucho más deprisa para meter más oxígeno.',
  ('pulmones', 'dormir') => 'Respiras despacio, sin darte cuenta.',
  ('pulmones', _) => 'Respiras tranquilo, sin pensar en ello.',
  ('corazon', 'correr') =>
    'Late muy deprisa para llevar más oxígeno a los músculos.',
  ('corazon', 'dormir') =>
    'Late más despacio, porque el cuerpo necesita menos oxígeno.',
  ('corazon', 'comer') =>
    'Late un poco más deprisa y manda más sangre al aparato digestivo.',
  ('corazon', _) => 'Late tranquilo, sin parar.',
  ('estomago', 'comer') =>
    'Se mueve y bate la comida con sus jugos, así que trabaja a tope.',
  ('estomago', 'correr') => 'Casi se para, porque la sangre se va a los músculos. Por eso no conviene correr nada más comer.',
  ('estomago', _) => 'Está casi vacío y se mueve poco.',
  ('intestinos', 'comer') =>
    'Los nutrientes de la comida pasan a la sangre poco a poco.',
  ('intestinos', 'correr') =>
    'La digestión espera, porque ahora la sangre hace falta en los músculos.',
  ('intestinos', _) =>
    'Siguen moviendo despacio lo que queda de la última comida.',
  ('higado', 'comer') =>
    'Manda bilis al intestino y guarda la energía que sobra.',
  ('higado', 'correr') =>
    'Suelta la energía que tenía guardada para que la usen los músculos.',
  ('higado', _) => 'Guarda reservas de energía para cuando las necesites.',
  ('rinones', 'correr') =>
    'Al sudar pierdes agua y fabrican menos orina. ¡Bebe agua después!',
  ('rinones', 'dormir') => 'De noche fabrican menos orina; por eso no sueles despertarte para ir al baño.',
  ('rinones', _) => 'Limpian la sangre sin parar y forman la orina.',
  (_, 'correr') => 'Los músculos de las piernas tiran de los huesos sin parar y piden mucho oxígeno.',
  (_, 'dormir') => 'Los músculos se relajan y se reparan.',
  _ => 'Descansan y solo trabajan un poco para mantenerte derecho.',
};

String _explicacionActividad(String actividad) => switch (actividad) {
  'dormir' => 'Durmiendo, el cuerpo necesita poca energía, y el corazón y la respiración van despacio. El cerebro, en cambio, sigue trabajando.',
  'comer' => 'Después de comer trabaja sobre todo el aparato digestivo, y le llega más sangre.',
  'correr' => 'Los músculos necesitan mucho oxígeno. Respiras más deprisa para tomarlo y el corazón late muy rápido para repartirlo. La digestión espera.',
  _ => 'Sentado y tranquilo, cada órgano hace su trabajo de siempre. Compáralo con las otras actividades.',
};

String _queHaceAparato(String aparato) => switch (aparato) {
  'nervioso' => 'Recoge lo que notan los sentidos, decide qué hacer y manda las órdenes por los nervios.',
  'respiratorio' => 'Mete el aire en los pulmones para tomar oxígeno y echa el dióxido de carbono.',
  'circulatorio' => 'La sangre da vueltas por todo el cuerpo y lleva oxígeno y nutrientes a cada célula.',
  'digestivo' => 'Deshace la comida en nutrientes tan pequeños que pueden pasar a la sangre.',
  'excretor' =>
    'Limpia la sangre de lo que sobra y lo saca del cuerpo con la orina.',
  _ => 'Los huesos y los músculos trabajan juntos para sostenernos y movernos.',
};

String _aparatoAhora(String aparato, String actividad) => switch ((
  aparato,
  actividad,
)) {
  ('circulatorio', 'correr') =>
    'La sangre corre mucho más deprisa, porque los músculos piden oxígeno.',
  ('circulatorio', 'dormir') => 'La sangre circula despacio.',
  ('circulatorio', _) => 'Mira cómo sale la sangre roja y vuelve la azul.',
  ('respiratorio', 'correr') => 'Entra y sale mucho más aire, y más deprisa.',
  ('respiratorio', 'dormir') => 'Respiras despacio y sin darte cuenta.',
  ('respiratorio', _) =>
    'Fíjate en el diafragma, que baja cuando entra el aire.',
  ('digestivo', 'comer') =>
    'La comida baja por el esófago y el estómago la bate.',
  ('digestivo', 'correr') => 'La digestión casi se para mientras corres.',
  ('digestivo', _) => 'Trabaja despacio con lo que queda de la última comida.',
  ('nervioso', 'correr') =>
    'Los mensajes van y vienen sin parar entre el cerebro y los músculos.',
  ('nervioso', 'dormir') =>
    'Los músculos descansan, pero el cerebro sigue trabajando.',
  ('nervioso', _) => 'Los mensajes viajan por los nervios en un instante.',
  ('excretor', 'correr') => 'Al sudar pierdes agua y se forma menos orina.',
  ('excretor', 'dormir') => 'De noche se forma menos orina.',
  ('excretor', _) => 'La orina baja poco a poco hasta la vejiga.',
  (_, 'correr') =>
    'Los músculos de las piernas se encogen y se estiran sin parar.',
  _ => 'Los músculos descansan y los huesos te sostienen.',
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

  /// 'todos' enseña el cuerpo entero; si no, el id del aparato que se ve.
  String _aparato = 'todos';

  /// Parte del aparato que se ha tocado, para señalarla en el escáner.
  int? _parte;
  final _probadas = <String>{'reposo'};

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

  void _elegirActividad(String id) => _cambiar(() {
    _actividad = id;
    _probadas.add(id);
  });

  void _elegirAparato(String id) => _cambiar(() {
    _aparato = id;
    _parte = null;
    if (id != 'todos' &&
        !_organosEscaner.any((o) => o.$1 == _organo && o.$3 == id)) {
      _organo = _organosEscaner.firstWhere((o) => o.$3 == id).$1;
    }
  });

  /// Lo que hay en el punto [p] del lienzo al tocar el escáner.
  void _tocarEscaner(Offset p) {
    if (_aparato != 'todos') {
      final partes = _partesAparato[_aparato]!;
      var mejor = -1;
      var distancia = 44.0;
      for (final (i, (_, _, punto)) in partes.indexed) {
        final d = (punto - p).distance;
        if (d < distancia) {
          distancia = d;
          mejor = i;
        }
      }
      if (mejor >= 0) _cambiar(() => _parte = mejor);
      return;
    }
    final organo = _organoEn(p);
    if (organo != null && organo != _organo) {
      _cambiar(() => _organo = organo);
    }
  }

  static String? _organoEn(Offset p) {
    for (final id in const [
      'corazon',
      'estomago',
      'higado',
      'cerebro',
      'intestinos',
      'pulmones',
      'rinones',
    ]) {
      if (sitioOrganoCuerpo(id)!.contains(p)) return id;
    }
    final brazos = (p.dx < 142 || p.dx > 258) && p.dy > 130 && p.dy < 320;
    final piernas = p.dy > 312 && p.dx > 140 && p.dx < 260;
    return brazos || piernas ? 'esqueleto' : null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelActividades(elegida: _actividad, onElegir: _elegirActividad),
          const SizedBox(height: 8),
          _visor(),
          const SizedBox(height: 8),
          _SelectorAparatos(elegido: _aparato, onElegir: _elegirAparato),
          const SizedBox(height: 8),
          if (_aparato == 'todos') ...[
            _FichaOrganoEscaner(organo: _organo, actividad: _actividad),
            const SizedBox(height: 8),
            _PanelTrabajo(
              actividad: _actividad,
              elegido: _organo,
              onElegir: (id) => _cambiar(() => _organo = id),
            ),
          ] else
            _PanelAparato(
              aparato: _aparato,
              actividad: _actividad,
              parte: _parte,
              onElegir: (i) => _cambiar(() => _parte = i),
            ),
          const SizedBox(height: 8),
          _CuadernoCuerpo(probadas: _probadas, actual: _actividad),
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
          380 / lienzoCuerpo.height,
        );
        final ancho = lienzoCuerpo.width * escala;
        final alto = lienzoCuerpo.height * escala;
        return Semantics(
          label: context.tr(
            'Escáner del cuerpo. Toca un órgano para saber qué hace.',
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
              child: Stack(
                children: [
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _tocarEscaner(d.localPosition / escala),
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
                  Positioned(
                    left: 8,
                    top: 8,
                    child: AnimatedBuilder(
                      animation: _reloj,
                      builder: (context, _) => _Medidor(
                        clave: const Key('medidor-latidos'),
                        icono: Icons.favorite_rounded,
                        valor: _datos.$4,
                        unidad: 'latidos por minuto',
                        color: const Color(0xFFFB7185),
                        escala:
                            1 +
                            .22 *
                                math.max(
                                  0,
                                  math.sin(
                                    (_reloj.value * _datos.$4 % 1) *
                                        2 *
                                        math.pi,
                                  ),
                                ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: AnimatedBuilder(
                      animation: _reloj,
                      builder: (context, _) => _Medidor(
                        clave: const Key('medidor-respiraciones'),
                        icono: Icons.air_rounded,
                        valor: _datos.$5,
                        unidad: 'respiraciones por minuto',
                        color: const Color(0xFF7DD3FC),
                        escala:
                            1 +
                            .14 *
                                math.sin(
                                  (_reloj.value * _datos.$5 % 1) * 2 * math.pi,
                                ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: _aparato == 'todos'
                        ? const _LeyendaTrabajo()
                        : _RotuloAparato(aparato: _aparato),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _escena(double escala) {
    final segundos = _reloj.value * 60;
    final (_, _, _, latidos, respiraciones) = _datos;
    final latido = (segundos * latidos / 60) % 1;
    final respiro = (segundos * respiraciones / 60) % 1;
    final todos = _aparato == 'todos';

    double opacidad(String id, String aparato) {
      if (!todos) return aparato == _aparato ? 1 : .1;
      return _trabajo(_actividad, id) == 0 ? .55 : 1;
    }

    double animacion(String id) => switch (id) {
      // El corazón se encoge un momento en cada latido.
      'corazon' => 1 + .09 * math.max(0, math.sin(latido * 2 * math.pi)),
      // Los pulmones se hinchan al coger aire y se deshinchan al soltarlo.
      'pulmones' => 1 + .06 * math.sin(respiro * 2 * math.pi),
      'estomago' when _actividad == 'comer' =>
        1 + .05 * math.sin(segundos * 2 * math.pi / 2.5),
      'intestinos' when _actividad == 'comer' =>
        1 + .03 * math.sin(segundos * 2 * math.pi / 3),
      _ => 1.0,
    };

    Widget organo(String id, String aparato) {
      final sitio = sitioOrganoCuerpo(id)!;
      final hijo = _organosPintados.contains(id)
          ? CustomPaint(
              size: lienzoCuerpo * escala,
              painter: _PintorOrganoLienzo(
                id: id,
                escala: escala,
                latido: id == 'esqueleto' && _actividad == 'correr'
                    ? (segundos * 2.6) % 1
                    : null,
              ),
            )
          : null;
      return Opacity(
        opacity: opacidad(id, aparato),
        child: hijo != null
            ? SizedBox.fromSize(size: lienzoCuerpo * escala, child: hijo)
            : Stack(
                children: [
                  Positioned(
                    left: sitio.left * escala,
                    top: sitio.top * escala,
                    width: sitio.width * escala,
                    height: sitio.height * escala,
                    child: Transform.scale(
                      scale: animacion(id),
                      child: IconoOrgano(
                        id: id,
                        size: math.max(sitio.width, sitio.height) * escala,
                      ),
                    ),
                  ),
                ],
              ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: const _PintorRejillaEscaner(),
            foregroundPainter: _PintorFondoEscaner(
              escala: escala,
              aparato: _aparato,
              trabajo: _trabajoOrganos[_actividad]!,
              segundos: segundos,
            ),
            child: IlustracionEstatica.pintada(
              grupo: 'cuerpo',
              id: 'laboratorio-silueta',
              ajuste: BoxFit.fill,
              pintor: const _PintorSiluetaEscaner(),
            ),
          ),
        ),
        for (final (id, _, aparato) in _organosEscaner)
          Positioned.fill(child: organo(id, aparato)),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _PintorFrenteEscaner(
                escala: escala,
                aparato: _aparato,
                actividad: _actividad,
                segundos: segundos,
                latidos: latidos,
                respiraciones: respiraciones,
                parte: _parte,
                elegido: todos ? _organo : null,
              ),
            ),
          ),
        ),
        if (todos)
          Positioned(
            left: 0,
            right: 0,
            top: _alturaRotulo(_organo) * escala,
            child: Center(child: _RotuloOrgano(texto: _nombreOrgano(_organo))),
          ),
      ],
    );
  }
}

/// Altura (en el lienzo) del rótulo con el nombre del órgano elegido.
double _alturaRotulo(String id) => switch (id) {
  'cerebro' => 92,
  'esqueleto' => 300,
  'rinones' => 334,
  'intestinos' => 330,
  _ => sitioOrganoCuerpo(id)!.bottom + 2,
};

/// Pinta un órgano dibujado con código en su sitio del lienzo. Los músculos
/// de las piernas, al correr, se encogen y estiran con cada zancada.
class _PintorOrganoLienzo extends CustomPainter {
  const _PintorOrganoLienzo({
    required this.id,
    required this.escala,
    this.latido,
  });

  final String id;
  final double escala;
  final double? latido;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(escala);
    if (latido case final fase?) {
      final sitio = sitioOrganoCuerpo(id)!;
      final s = 1 + .015 * math.sin(fase * 2 * math.pi);
      canvas.translate(sitio.center.dx, sitio.center.dy);
      canvas.scale(s, 1);
      canvas.translate(-sitio.center.dx, -sitio.center.dy);
    }
    pintarOrganoCuerpo(canvas, id);
  }

  @override
  bool shouldRepaint(_PintorOrganoLienzo old) =>
      old.id != id || old.escala != escala || old.latido != latido;
}

/// Puntos de brazos y piernas de la silueta, en el lienzo.
const _brazoEscaner = [Offset(152, 146), Offset(124, 222), Offset(110, 288)];
const _piernaEscaner = [Offset(178, 314), Offset(175, 368), Offset(172, 410)];

List<Offset> _espejoEscaner(List<Offset> puntos) => [
  for (final p in puntos) Offset(lienzoCuerpo.width - p.dx, p.dy),
];

/// La rejilla conserva el grosor y la separación en puntos de pantalla.
class _PintorRejillaEscaner extends CustomPainter {
  const _PintorRejillaEscaner();

  @override
  void paint(Canvas canvas, Size size) {
    final rejilla = Paint()
      ..color = const Color(0xFF10223F)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), rejilla);
    }
    for (var y = 0.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rejilla);
    }
  }

  @override
  bool shouldRepaint(_PintorRejillaEscaner oldDelegate) => false;
}

/// Huesos, halos de actividad y línea de barrido sobre la silueta.
class _PintorFondoEscaner extends CustomPainter {
  const _PintorFondoEscaner({
    required this.escala,
    required this.aparato,
    required this.trabajo,
    required this.segundos,
  });

  final double escala;
  final String aparato;
  final Map<String, int> trabajo;
  final double segundos;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(escala);
    _huesos(canvas, switch (aparato) {
      'todos' => .35,
      'locomotor' => .95,
      _ => .14,
    });
    if (aparato == 'todos') _brillos(canvas);
    canvas.restore();

    // La línea del escáner baja por el cuerpo una y otra vez.
    final y = (segundos / 4 % 1) * size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, y - 18, size.width, 18),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF38BDF8).withValues(alpha: 0),
            const Color(0xFF38BDF8).withValues(alpha: .16),
          ],
        ).createShader(Rect.fromLTWH(0, y - 18, size.width, 18)),
    );
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = const Color(0xFF7DD3FC).withValues(alpha: .55)
        ..strokeWidth = 1.2,
    );
  }

  /// Un halo detrás de cada órgano: más fuerte y más cálido cuanto más
  /// trabaja. Los que trabajan mucho laten.
  void _brillos(Canvas canvas) {
    final pulso = .5 + .5 * math.sin(segundos * 2 * math.pi / 1.2);
    for (final (id, _, _) in _organosEscaner) {
      final nivel = trabajo[id]!;
      if (nivel == 0) continue;
      final color = _nivelesTrabajo[nivel].$2;
      final alfa = nivel == 2 ? .5 + .25 * pulso : .32;
      final pincel = Paint()
        ..color = color.withValues(alpha: alfa)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, nivel == 2 ? 16 : 12);
      if (id == 'esqueleto') {
        pincel
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round;
        for (final puntos in [
          _brazoEscaner,
          _espejoEscaner(_brazoEscaner),
          _piernaEscaner,
          _espejoEscaner(_piernaEscaner),
        ]) {
          canvas.drawPath(Path()..addPolygon(puntos, false), pincel);
        }
        continue;
      }
      final sitio = sitioOrganoCuerpo(id)!;
      final centros = id == 'rinones'
          ? const [Offset(160, 282), Offset(240, 282)]
          : [sitio.center];
      final radio = id == 'rinones'
          ? 24.0
          : math.max(sitio.width, sitio.height) * .55;
      for (final c in centros) {
        canvas.drawCircle(c, radio + (nivel == 2 ? pulso * 6 : 0), pincel);
      }
    }
  }

  /// Cráneo, columna, costillas y pelvis.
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
    for (var y = 96.0; y < 318; y += 11) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(200, y), width: 14, height: 8),
          const Radius.circular(2.5),
        ),
        relleno,
      );
    }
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
      canvas.drawPath(
        Path()
          ..moveTo(200 + s * 8, 300)
          ..quadraticBezierTo(200 + s * 56, 280, 200 + s * 50, 322)
          ..quadraticBezierTo(200 + s * 34, 330, 200 + s * 14, 326),
        fino,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorFondoEscaner old) => true;
}

/// Silueta fija del escáner en las coordenadas del atlas.
class _PintorSiluetaEscaner extends CustomPainter {
  const _PintorSiluetaEscaner();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / lienzoCuerpo.width,
      size.height / lienzoCuerpo.height,
    );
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
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorSiluetaEscaner oldDelegate) => false;

  /// La silueta del niño: cabeza, cuello, tronco y extremidades.
  static Path _silueta() {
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
      (_brazoEscaner, 30.0),
      (_espejoEscaner(_brazoEscaner), 30.0),
      (_piernaEscaner, 42.0),
      (_espejoEscaner(_piernaEscaner), 42.0),
    ]) {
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
}

/// Lo que va encima de los órganos: los tubos y lo que viaja por cada
/// aparato, sus partes numeradas y el contorno del órgano elegido.
class _PintorFrenteEscaner extends CustomPainter {
  _PintorFrenteEscaner({
    required this.escala,
    required this.aparato,
    required this.actividad,
    required this.segundos,
    required this.latidos,
    required this.respiraciones,
    required this.parte,
    required this.elegido,
  });

  final double escala;
  final String aparato;
  final String actividad;
  final double segundos;
  final int latidos;
  final int respiraciones;
  final int? parte;
  final String? elegido;

  static const _rojo = Color(0xFFEF4444);
  static const _azul = Color(0xFF3B82F6);
  static const _amarillo = Color(0xFFFACC15);

  // Vasos sanguíneos: salen del corazón hacia la cabeza, los brazos y las
  // piernas. Las venas van al lado, de vuelta.
  static const _arteriaCabeza = [
    Offset(206, 182),
    Offset(204, 132),
    Offset(196, 100),
    Offset(194, 64),
  ];
  static const _arteriaBrazo = [
    Offset(206, 182),
    Offset(196, 138),
    Offset(158, 142),
    Offset(130, 218),
    Offset(114, 292),
  ];
  static const _arteriaPierna = [
    Offset(210, 214),
    Offset(204, 296),
    Offset(186, 318),
    Offset(180, 368),
    Offset(176, 418),
  ];
  // Nervios: la médula baja por la columna y de ella salen los nervios.
  static const _medula = [Offset(200, 84), Offset(200, 312)];
  static const _nervioBrazo = [
    Offset(200, 136),
    Offset(162, 146),
    Offset(130, 222),
    Offset(112, 298),
  ];
  static const _nervioPierna = [
    Offset(200, 306),
    Offset(184, 320),
    Offset(178, 370),
    Offset(173, 422),
  ];
  static const _traquea = [Offset(200, 86), Offset(200, 150)];
  static const _bronquio = [
    Offset(200, 150),
    Offset(180, 168),
    Offset(168, 192),
  ];
  static const _esofago = [
    Offset(200, 96),
    Offset(201, 140),
    Offset(206, 200),
    Offset(218, 236),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(escala);
    switch (aparato) {
      case 'circulatorio':
        _circulatorio(canvas);
      case 'respiratorio':
        _respiratorio(canvas);
      case 'digestivo':
        _digestivo(canvas);
      case 'nervioso':
        _nervioso(canvas);
      case 'excretor':
        _excretor(canvas);
      case 'locomotor':
        break;
    }
    if (_partesAparato[aparato] case final partes?) {
      for (final (i, (_, _, punto)) in partes.indexed) {
        _marca(canvas, punto, i + 1, i == parte);
      }
    }
    if (elegido case final id?) _contorno(canvas, id);
    canvas.restore();
  }

  /// Un tubo con borde, por los puntos dados.
  void _tubo(Canvas canvas, List<Offset> puntos, Color color, double ancho) {
    final camino = Path()..addPolygon(puntos, false);
    canvas.drawPath(
      camino,
      Paint()
        ..color = Color.lerp(color, Colors.black, .45)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = ancho + 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      camino,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ancho
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// El punto que está a la fracción [t] (de 0 a 1) del recorrido.
  static Offset _enCamino(List<Offset> puntos, double t) {
    var total = 0.0;
    for (var i = 0; i < puntos.length - 1; i++) {
      total += (puntos[i + 1] - puntos[i]).distance;
    }
    var falta = total * t.clamp(0.0, 1.0);
    for (var i = 0; i < puntos.length - 1; i++) {
      final tramo = (puntos[i + 1] - puntos[i]).distance;
      if (falta <= tramo) {
        return Offset.lerp(
          puntos[i],
          puntos[i + 1],
          tramo == 0 ? 0 : falta / tramo,
        )!;
      }
      falta -= tramo;
    }
    return puntos.last;
  }

  /// Bolitas que recorren [puntos] a [vueltas] recorridos por segundo.
  void _viajeros(
    Canvas canvas,
    List<Offset> puntos,
    Color color, {
    required double vueltas,
    int cuantos = 3,
    double radio = 3.4,
    bool alReves = false,
  }) {
    for (var k = 0; k < cuantos; k++) {
      var t = (segundos * vueltas + k / cuantos) % 1;
      if (alReves) t = 1 - t;
      final p = _enCamino(puntos, t);
      canvas.drawCircle(p, radio + 1.4, Paint()..color = Colors.white);
      canvas.drawCircle(p, radio, Paint()..color = color);
    }
  }

  List<List<Offset>> _simetricos(List<Offset> puntos) => [
    puntos,
    _espejoEscaner(puntos),
  ];

  void _circulatorio(Canvas canvas) {
    final vueltas = latidos / 60 * .22;
    final arterias = [
      _arteriaCabeza,
      ..._simetricos(_arteriaBrazo),
      ..._simetricos(_arteriaPierna),
    ];
    final venas = [
      for (final a in arterias) [for (final p in a) p.translate(7, 3)],
    ];
    for (final v in venas) {
      _tubo(canvas, v, _azul, 3.6);
    }
    for (final a in arterias) {
      _tubo(canvas, a, _rojo, 4.2);
    }
    for (final a in arterias) {
      _viajeros(canvas, a, const Color(0xFFFCA5A5), vueltas: vueltas);
    }
    for (final v in venas) {
      _viajeros(
        canvas,
        v,
        const Color(0xFF93C5FD),
        vueltas: vueltas,
        alReves: true,
      );
    }
  }

  void _respiratorio(Canvas canvas) {
    final fase = (segundos * respiraciones / 60) % 1;
    final dentro = math.sin(fase * 2 * math.pi);
    // Nariz y boca.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(200, 80), width: 14, height: 10),
      Paint()..color = const Color(0xFF7DD3FC),
    );
    _tubo(canvas, _traquea, const Color(0xFF7DD3FC), 7);
    for (final b in _simetricos(_bronquio)) {
      _tubo(canvas, b, const Color(0xAA7DD3FC), 3);
    }
    // El diafragma baja al coger aire.
    final y = 240 + 6 * dentro;
    canvas.drawPath(
      Path()
        ..moveTo(142, 246)
        ..quadraticBezierTo(200, y - 26, 258, 246),
      Paint()
        ..color = const Color(0xFFF472B6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    // El aire entra al inspirar y sale al espirar.
    final camino = [..._traquea, ..._bronquio.skip(1)];
    final avance = dentro >= 0 ? dentro : 1 + dentro;
    for (var k = 0; k < 3; k++) {
      final t = (avance - k * .18).clamp(0.0, 1.0);
      final p = _enCamino(camino, t);
      canvas.drawCircle(
        p,
        3.6,
        Paint()
          ..color = dentro >= 0
              ? const Color(0xFFE0F2FE)
              : const Color(0xFF94A3B8),
      );
    }
  }

  void _digestivo(Canvas canvas) {
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(200, 91), width: 22, height: 12),
      0,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFDA4AF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    _tubo(canvas, _esofago, const Color(0xFFFDA4AF), 6);
    // Un bocado baja por el esófago: a menudo tras comer, nunca al correr.
    final cada = switch (actividad) {
      'comer' => 3.0,
      'correr' => 0.0,
      _ => 7.0,
    };
    if (cada > 0) {
      final t = (segundos % cada) / 2.2;
      if (t <= 1) {
        final p = _enCamino(_esofago, t);
        canvas.drawCircle(p, 5.4, Paint()..color = const Color(0xFF92400E));
        canvas.drawCircle(p, 4, Paint()..color = const Color(0xFFF59E0B));
      }
    }
  }

  void _nervioso(Canvas canvas) {
    _tubo(canvas, _medula, _amarillo, 6);
    final nervios = [
      ..._simetricos(_nervioBrazo),
      ..._simetricos(_nervioPierna),
    ];
    for (final n in nervios) {
      _tubo(canvas, n, _amarillo, 2.6);
    }
    // Nervios pequeños entre las costillas.
    for (var y = 170.0; y < 300; y += 32) {
      for (final s in [-1.0, 1.0]) {
        _tubo(
          canvas,
          [Offset(200, y), Offset(200 + s * 34, y + 8)],
          _amarillo,
          1.6,
        );
      }
    }
    final vueltas = switch (actividad) {
      'correr' => .9,
      'dormir' => .2,
      _ => .45,
    };
    for (final n in nervios) {
      final camino = [const Offset(200, 84), ...n];
      _viajeros(
        canvas,
        camino,
        const Color(0xFFFEF08A),
        vueltas: vueltas,
        cuantos: 2,
        radio: 3,
      );
    }
  }

  void _excretor(Canvas canvas) {
    final cada = switch (actividad) {
      'correr' || 'dormir' => 5.0,
      _ => 2.5,
    };
    for (final lado in [-1.0, 1.0]) {
      final inicio = Offset(200 + lado * 32, 286);
      final fin = Offset(200 + lado * 8, 314);
      final t = (segundos / cada + (lado > 0 ? .5 : 0)) % 1;
      final p = Offset.lerp(inicio, fin, t)!;
      canvas.drawCircle(p, 4.4, Paint()..color = const Color(0xFF92400E));
      canvas.drawCircle(p, 3.2, Paint()..color = const Color(0xFFFDE047));
    }
  }

  /// Un círculo numerado sobre una parte del aparato.
  void _marca(Canvas canvas, Offset punto, int numero, bool elegida) {
    if (elegida) {
      final pulso = (segundos / 1.2) % 1;
      canvas.drawCircle(
        punto,
        12 + pulso * 14,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - pulso) * .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
    canvas.drawCircle(
      punto,
      10.5,
      Paint()..color = elegida ? Colors.white : const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      punto,
      10.5,
      Paint()
        ..color = elegida ? const Color(0xFF0F172A) : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final texto = TextPainter(
      text: TextSpan(
        text: '$numero',
        style: TextStyle(
          fontFamily: 'NunitoInicio',
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: elegida ? const Color(0xFF0F172A) : Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    texto.paint(canvas, punto - Offset(texto.width / 2, texto.height / 2));
  }

  /// Un contorno blanco discontinuo alrededor del órgano elegido.
  void _contorno(Canvas canvas, String id) {
    final rect = switch (id) {
      'esqueleto' => const Rect.fromLTWH(96, 136, 208, 290),
      'rinones' => const Rect.fromLTWH(140, 260, 120, 72),
      _ => sitioOrganoCuerpo(id)!.inflate(3),
    };
    final camino = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(14)));
    final pincel = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metrica in camino.computeMetrics()) {
      for (var d = 0.0; d < metrica.length; d += 12) {
        canvas.drawPath(metrica.extractPath(d, d + 6), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorFrenteEscaner old) => true;
}

class _RotuloOrgano extends StatelessWidget {
  const _RotuloOrgano({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFF0C4A6E),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white, width: 1.2),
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

/// Un medidor sobre el propio escáner: el icono late al ritmo que cuenta.
class _Medidor extends StatelessWidget {
  const _Medidor({
    required this.clave,
    required this.icono,
    required this.valor,
    required this.unidad,
    required this.color,
    required this.escala,
  });

  final Key clave;
  final IconData icono;
  final int valor;
  final String unidad;
  final Color color;
  final double escala;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$valor ${context.tr(unidad)}',
    child: ExcludeSemantics(
      child: Container(
        key: clave,
        width: 84,
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1A33).withValues(alpha: .88),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: .7), width: 1.4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Transform.scale(
                  scale: escala,
                  child: Icon(icono, size: 18, color: color),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        '$valor',
                        key: ValueKey(valor),
                        style: TextStyle(
                          fontSize: 22,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Texto(
              unidad,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 9.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: Color(0xFFCBD5E1),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LeyendaTrabajo extends StatelessWidget {
  const _LeyendaTrabajo();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1A33).withValues(alpha: .88),
        borderRadius: BorderRadius.circular(999),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Texto(
              'Cuánto trabaja:',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFFE2E8F0),
              ),
            ),
            for (final (nombre, color) in _nivelesTrabajo) ...[
              const SizedBox(width: 8),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: color, blurRadius: 5)],
                ),
              ),
              const SizedBox(width: 3),
              Texto(
                nombre,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _RotuloAparato extends StatelessWidget {
  const _RotuloAparato({required this.aparato});

  final String aparato;

  @override
  Widget build(BuildContext context) {
    final (_, _, nombre, color) = _datosAparato(aparato);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1A33).withValues(alpha: .88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color, width: 1.6),
        ),
        child: Texto(
          nombre,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const DibujoMascota(gesto: 'pista', tamano: 34, traje: 'doctor'),
            const SizedBox(width: 8),
            Expanded(
              child: Texto(
                '¿Qué está haciendo el cuerpo? Elige y mira qué órganos se encienden.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: colores.tinta,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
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
    );
  }
}

/// Ver todo el cuerpo o un solo aparato.
class _SelectorAparatos extends StatelessWidget {
  const _SelectorAparatos({required this.elegido, required this.onElegir});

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Texto(
          'Mira un aparato entero',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: colores.tinta,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            chip('todos', 'Todo el cuerpo', const Color(0xFF0F172A)),
            for (final (id, nombre, _, color) in _aparatosCuerpo)
              chip(id, nombre, color),
          ],
        ),
      ],
    );
  }
}

/// Qué hace el órgano elegido y qué está haciendo ahora.
class _FichaOrganoEscaner extends StatelessWidget {
  const _FichaOrganoEscaner({required this.organo, required this.actividad});

  final String organo;
  final String actividad;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (_, _, aparato, color) = _aparatoDe(organo);
    final (nivel, colorNivel) = _nivelesTrabajo[_trabajo(actividad, organo)];
    return Container(
      key: const Key('ficha-organo-escaner'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(color), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconoOrgano(id: organo, size: 52),
          const SizedBox(width: 10),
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
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: colores.tinta,
                      ),
                    ),
                    _Etiqueta(texto: aparato, color: color),
                  ],
                ),
                const SizedBox(height: 3),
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
                      colorNivel.withValues(alpha: .12),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _MedidorTrabajo(nivel: _trabajo(actividad, organo)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Texto(
                              switch (nivel) {
                                'Poco' => 'Ahora trabaja poco',
                                'Mucho' => 'Ahora trabaja mucho',
                                _ => 'Ahora trabaja como siempre',
                              },
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: colores.tinta,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Texto(
                        _organoAhora(organo, actividad),
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: colores.tinta,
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
        color: colores.superficie(color.withValues(alpha: .12)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Texto(
        texto,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: colores.contenido(color),
        ),
      ),
    );
  }
}

/// Tres rayitas que se encienden según lo que trabaja un órgano.
class _MedidorTrabajo extends StatelessWidget {
  const _MedidorTrabajo({required this.nivel});

  final int nivel;

  @override
  Widget build(BuildContext context) {
    final color = _nivelesTrabajo[nivel].$2;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 6,
            height: 8.0 + i * 4,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: i <= nivel
                  ? color
                  : context.coloresNaturales.superficie(
                      const Color(0xFFE2E8F0),
                    ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}

/// Todos los órganos con lo que trabajan ahora, y la comparación con el
/// reposo.
class _PanelTrabajo extends StatelessWidget {
  const _PanelTrabajo({
    required this.actividad,
    required this.elegido,
    required this.onElegir,
  });

  final String actividad;
  final String elegido;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final orden = [for (final (id, _, _) in _organosEscaner.reversed) id]
      ..sort((a, b) => _trabajo(actividad, b) - _trabajo(actividad, a));
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(const Color(0xFFE2E8F0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            '¿Quién trabaja más ahora?',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: colores.tinta,
            ),
          ),
          const SizedBox(height: 2),
          Texto(
            _explicacionActividad(actividad),
            style: TextStyle(
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: colores.tenue,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, restricciones) {
              final ancho = (restricciones.maxWidth - 6) / 2;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in orden)
                    SizedBox(
                      width: ancho,
                      child: _FilaTrabajo(
                        id: id,
                        actividad: actividad,
                        elegido: id == elegido,
                        alPulsar: () => onElegir(id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FilaTrabajo extends StatelessWidget {
  const _FilaTrabajo({
    required this.id,
    required this.actividad,
    required this.elegido,
    required this.alPulsar,
  });

  final String id;
  final String actividad;
  final bool elegido;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final nivel = _trabajo(actividad, id);
    final enReposo = _trabajo('reposo', id);
    final (flecha, colorFlecha) = nivel > enReposo
        ? (Icons.arrow_upward_rounded, const Color(0xFFEA580C))
        : nivel < enReposo
        ? (Icons.arrow_downward_rounded, const Color(0xFF64748B))
        : (null, null);
    return Semantics(
      button: true,
      selected: elegido,
      label:
          '${context.tr(_nombreOrgano(id))}: ${context.tr(_nivelesTrabajo[nivel].$1)}',
      child: Material(
        color: colores.superficie(
          elegido ? const Color(0xFFE0F2FE) : const Color(0xFFF8FAFC),
        ),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('organo-escaner-$id'),
          borderRadius: BorderRadius.circular(12),
          onTap: alPulsar,
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colores.borde(
                  elegido ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
                ),
                width: elegido ? 2 : 1,
              ),
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  IconoOrgano(id: id, size: 34),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Texto(
                      _nombreOrgano(id),
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                        color: colores.tinta,
                      ),
                    ),
                  ),
                  if (flecha != null)
                    Icon(
                      flecha,
                      size: 15,
                      color: colores.contenido(colorFlecha!),
                    ),
                  const SizedBox(width: 2),
                  _MedidorTrabajo(nivel: nivel),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El aparato elegido: para qué sirve, qué le pasa ahora y sus partes.
class _PanelAparato extends StatelessWidget {
  const _PanelAparato({
    required this.aparato,
    required this.actividad,
    required this.parte,
    required this.onElegir,
  });

  final String aparato;
  final String actividad;
  final int? parte;
  final ValueChanged<int> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (_, _, nombre, color) = _datosAparato(aparato);
    final icono = _actividadesCuerpo.firstWhere((a) => a.$1 == actividad).$3;
    return Container(
      key: const Key('panel-aparato'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.borde(color), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            nombre,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: colores.contenido(color),
            ),
          ),
          const SizedBox(height: 2),
          Texto(
            _queHaceAparato(aparato),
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
              color: colores.superficie(const Color(0xFFF1F5F9)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icono, size: 18, color: colores.contenido(color)),
                const SizedBox(width: 6),
                Expanded(
                  child: Texto(
                    _aparatoAhora(aparato, actividad),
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
          const SizedBox(height: 6),
          for (final (i, (parteNombre, funcion, _))
              in _partesAparato[aparato]!.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Material(
                color: colores.superficie(
                  parte == i ? color.withValues(alpha: .12) : Colors.white,
                ),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: Key('parte-aparato-$i'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onElegir(i),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: const Color(0xFF0F172A),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${context.tr(parteNombre)}. ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                TextSpan(text: context.tr(funcion)),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: colores.tinta,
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

/// Se apunta solo cada actividad que se prueba, para compararlas.
class _CuadernoCuerpo extends StatelessWidget {
  const _CuadernoCuerpo({required this.probadas, required this.actual});

  final Set<String> probadas;
  final String actual;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final comparadas =
        probadas.contains('dormir') && probadas.contains('correr');
    return Container(
      key: const Key('cuaderno-cuerpo'),
      padding: const EdgeInsets.all(10),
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
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: colores.tinta,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (id, _, _, _, _) in _actividadesCuerpo)
            Padding(
              key: Key('anotacion-cuerpo-$id'),
              padding: const EdgeInsets.only(bottom: 5),
              child: _FilaCuadernoCuerpo(
                actividad: id,
                probada: probadas.contains(id),
                actual: id == actual,
              ),
            ),
          const SizedBox(height: 2),
          Texto(
            comparadas
                ? 'Corriendo, el corazón late más del doble de veces que durmiendo, y respiras más del doble de veces. Así llega mucho más oxígeno a los músculos.'
                : 'Prueba a dormir y a correr. El cuaderno apunta cada actividad para que las compares.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: colores.contenido(
                comparadas ? const Color(0xFF166534) : const Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaCuadernoCuerpo extends StatelessWidget {
  const _FilaCuadernoCuerpo({
    required this.actividad,
    required this.probada,
    required this.actual,
  });

  final String actividad;
  final bool probada;
  final bool actual;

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: actual
            ? colores.superficie(const Color(0xFFFEF3C7))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icono,
            size: 20,
            color: colores.contenido(const Color(0xFFB45309)),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 86,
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
            child: probada
                ? Column(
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
                  )
                : Texto(
                    'Sin probar',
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
