part of '../laboratorio_zona.dart';

// ============================================================================
// 2. INVERNADERO: LA FÁBRICA DE LA HOJA (SIMULADOR DE FOTOSÍNTESIS)
// ============================================================================
//
// Una planta bajo una campana de cristal y, al lado, su hoja vista por
// dentro. Se reparten tres ingredientes (luz, agua y dióxido de carbono) y se
// ve cuántas burbujas de oxígeno suelta por minuto. El que menos hay es el que
// frena la fábrica: se señala como «lo que falta». Cada resultado se puede
// anotar para comparar experimentos en una gráfica.

const _nivelesLuz = [
  ('apagada', 'Oscuridad', Icons.dark_mode_rounded, 0.0),
  ('baja', 'Nublado', Icons.cloud_rounded, .3),
  ('media', 'Sol suave', Icons.wb_cloudy_rounded, .65),
  ('intensa', 'Sol fuerte', Icons.wb_sunny_rounded, 1.0),
];

const _nivelesAgua = [
  ('seco', 'Tierra seca', Icons.grain_rounded, .15),
  ('optimo', 'Riego justo', Icons.water_drop_rounded, 1.0),
  ('exceso', 'Encharcada', Icons.tsunami_rounded, .5),
];

const _nivelesCo2 = [
  ('poco', 'Poco CO₂', Icons.air_rounded, .35),
  ('normal', 'CO₂ normal', Icons.cloud_queue_rounded, .8),
  ('mucho', 'Mucho CO₂', Icons.cloud_upload_rounded, 1.0),
];

/// Un experimento anotado en el cuaderno.
class _Anotacion {
  const _Anotacion(this.luz, this.agua, this.co2, this.burbujas);

  final int luz;
  final int agua;
  final int co2;
  final int burbujas;
}

class _SimuladorFotosintesis extends StatefulWidget {
  const _SimuladorFotosintesis();

  @override
  State<_SimuladorFotosintesis> createState() => _SimuladorFotosintesisState();
}

class _SimuladorFotosintesisState extends State<_SimuladorFotosintesis>
    with SingleTickerProviderStateMixin {
  late final AnimationController _vida = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  int _luz = 3;
  int _agua = 1;
  int _co2 = 1;
  bool _verSavia = true;
  final _anotaciones = <_Anotacion>[];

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

  double get _factorLuz => _nivelesLuz[_luz].$4;
  double get _factorAgua => _nivelesAgua[_agua].$4;
  double get _factorCo2 => _nivelesCo2[_co2].$4;

  /// Lo rápido que trabaja la hoja, de 0 a 1: manda el ingrediente que menos
  /// hay.
  double get _ritmo => math.min(_factorLuz, math.min(_factorAgua, _factorCo2));

  int get _burbujas => (_ritmo * 30).round();

  /// El ingrediente que frena la fábrica, o `null` si va a tope.
  String? get _limitante {
    if (_ritmo >= 1) return null;
    if (_factorLuz <= _factorAgua && _factorLuz <= _factorCo2) return 'luz';
    if (_factorAgua <= _factorCo2) return 'agua';
    return 'co2';
  }

  String get _explicacion {
    if (_luz == 0) {
      return 'Sin luz la hoja no tiene energía, así que no fabrica azúcar ni suelta oxígeno. Solo respira y gasta un poco del azúcar que guardó.';
    }
    return switch (_limitante) {
      'agua' when _agua == 0 => 'Con la tierra seca, la planta cierra los estomas para no perder agua. Así casi no entra CO₂ y la fábrica va muy lenta.',
      'agua' => 'La tierra encharcada no deja aire a las raíces, así que la planta sufre y la fábrica va más lenta.',
      'luz' => 'La luz es lo que falta. Con más luz, la hoja tendría más energía para fabricar azúcar.',
      'co2' => 'Hay luz y agua de sobra; ahora lo que falta es dióxido de carbono. Por eso en algunos invernaderos añaden CO₂ al aire.',
      _ => '¡La fábrica va a tope! Con luz, agua y CO₂, la hoja fabrica azúcar y suelta muchas burbujas de oxígeno.',
    };
  }

  void _anotar() {
    context.sonidoToque();
    setState(() {
      _anotaciones.add(_Anotacion(_luz, _agua, _co2, _burbujas));
      if (_anotaciones.length > 6) _anotaciones.removeAt(0);
    });
  }

  void _cambiar(VoidCallback cambio) {
    context.sonidoSeleccion();
    setState(cambio);
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final limitante = _limitante;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GuiaFabrica(ritmo: _ritmo, luz: _luz),
          const SizedBox(height: 10),
          _RecetaFotosintesis(ritmo: _ritmo),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, restricciones) {
              final ancho = restricciones.maxWidth;
              final alto = (ancho * .8).clamp(280.0, 460.0);
              return Container(
                key: const Key('visor-fotosintesis'),
                height: alto,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colores.borde(const Color(0xFF22C55E)),
                    width: 2.6,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedBuilder(
                    animation: _vida,
                    builder: (context, _) => CustomPaint(
                      painter: _PintorCieloFabrica(
                        luz: _factorLuz,
                        fase: _vida.value,
                      ),
                      foregroundPainter: _PintorFabricaHoja(
                        agua: _agua,
                        co2: _factorCo2,
                        ritmo: _ritmo,
                        verSavia: _verSavia,
                        fase: _vida.value,
                      ),
                      child: IlustracionEstatica.pintada(
                        grupo: 'luz',
                        id: 'laboratorio-mesa-maceta',
                        ajuste: BoxFit.fill,
                        pintor: const _PintorMesaMaceta(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          _MedidoresFabrica(
            burbujas: _burbujas,
            ritmo: _ritmo,
            limitante: limitante,
            explicacion: _explicacion,
            onAnotar: _anotar,
            aguaSeca: _agua == 0,
          ),
          const SizedBox(height: 12),
          _PanelIngredientes(
            titulo: 'Luz',
            icono: Icons.wb_sunny_rounded,
            color: const Color(0xFFEAB308),
            prefijo: 'luz-invernadero',
            niveles: [for (final n in _nivelesLuz) (n.$1, n.$2, n.$3)],
            elegido: _luz,
            frena: limitante == 'luz',
            onElegir: (i) => _cambiar(() => _luz = i),
          ),
          const SizedBox(height: 8),
          _PanelIngredientes(
            titulo: 'Agua en la tierra',
            icono: Icons.water_drop_rounded,
            color: const Color(0xFF0284C7),
            prefijo: 'riego-invernadero',
            niveles: [for (final n in _nivelesAgua) (n.$1, n.$2, n.$3)],
            elegido: _agua,
            frena: limitante == 'agua',
            onElegir: (i) => _cambiar(() => _agua = i),
          ),
          const SizedBox(height: 8),
          _PanelIngredientes(
            titulo: 'Dióxido de carbono (CO₂)',
            icono: Icons.bubble_chart_rounded,
            color: const Color(0xFF64748B),
            prefijo: 'co2-invernadero',
            niveles: [for (final n in _nivelesCo2) (n.$1, n.$2, n.$3)],
            elegido: _co2,
            frena: limitante == 'co2',
            onElegir: (i) => _cambiar(() => _co2 = i),
          ),
          const SizedBox(height: 4),
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              key: const Key('switch-lupa-savia'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              dense: true,
              title: Texto(
                'Ver los vasos del tallo: savia bruta (sube) y elaborada (baja)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: colores.tinta,
                ),
              ),
              value: _verSavia,
              onChanged: (v) => _cambiar(() => _verSavia = v),
            ),
          ),
          const SizedBox(height: 8),
          _CuadernoFotosintesis(anotaciones: _anotaciones),
        ],
      ),
    );
  }
}

class _GuiaFabrica extends StatelessWidget {
  const _GuiaFabrica({required this.ritmo, required this.luz});

  final double ritmo;
  final int luz;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFF86EFAC)),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          DibujoMascota(
            gesto: ritmo >= 1 ? 'feliz' : 'pista',
            tamano: 50,
            traje: 'botanico',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  'La fábrica de la hoja',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(const Color(0xFF14532D)),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  'Reparte luz, agua y CO₂ y cuenta las burbujas de oxígeno. ¿Qué ingrediente frena la fábrica?',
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

/// La receta de la fotosíntesis con dibujos: lo que entra y lo que sale.
class _RecetaFotosintesis extends StatelessWidget {
  const _RecetaFotosintesis({required this.ritmo});

  final double ritmo;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    Widget pieza(
      IconData icono,
      Color color,
      String texto, {
      bool sale = false,
    }) {
      final apagada = sale && ritmo == 0;
      return Opacity(
        opacity: apagada ? .35 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colores.superficie(color.withValues(alpha: .16)),
                border: Border.all(color: colores.borde(color), width: 1.6),
              ),
              child: Icon(icono, size: 19, color: colores.contenido(color)),
            ),
            const SizedBox(height: 2),
            Texto(
              texto,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: colores.tinta,
              ),
            ),
          ],
        ),
      );
    }

    Widget signo(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        s,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w900,
          color: colores.tenue,
        ),
      ),
    );

    return Container(
      key: const Key('receta-fotosintesis'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF0FDF4)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            pieza(Icons.water_drop_rounded, const Color(0xFF0284C7), 'Agua'),
            signo('+'),
            pieza(Icons.bubble_chart_rounded, const Color(0xFF64748B), 'CO₂'),
            signo('+'),
            pieza(Icons.wb_sunny_rounded, const Color(0xFFEAB308), 'Luz'),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: colores.contenido(const Color(0xFF16A34A)),
              ),
            ),
            const SizedBox(width: 4),
            pieza(
              Icons.hexagon_rounded,
              const Color(0xFFF59E0B),
              'Azúcar',
              sale: true,
            ),
            signo('+'),
            pieza(
              Icons.bubble_chart_outlined,
              const Color(0xFF06B6D4),
              'Oxígeno',
              sale: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Burbujas por minuto, azúcar fabricado y qué ingrediente frena.
class _MedidoresFabrica extends StatelessWidget {
  const _MedidoresFabrica({
    required this.burbujas,
    required this.ritmo,
    required this.limitante,
    required this.explicacion,
    required this.onAnotar,
    required this.aguaSeca,
  });

  final bool aguaSeca;
  final int burbujas;
  final double ritmo;
  final String? limitante;
  final String explicacion;
  final VoidCallback onAnotar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (nombreFalta, iconoFalta, colorFalta) = switch (limitante) {
      'luz' => ('Falta luz', Icons.wb_sunny_rounded, const Color(0xFFEAB308)),
      'agua' => (
        aguaSeca ? 'Falta agua' : 'Sobra agua',
        Icons.water_drop_rounded,
        const Color(0xFF0284C7),
      ),
      'co2' => (
        'Falta CO₂',
        Icons.bubble_chart_rounded,
        const Color(0xFF64748B),
      ),
      _ => ('¡A tope!', Icons.check_circle_rounded, const Color(0xFF16A34A)),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(const Color(0xFFBBF7D0)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$burbujas',
                          key: const Key('burbujas-fotosintesis'),
                          style: TextStyle(
                            fontSize: 32,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: colores.contenido(const Color(0xFF0891B2)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Texto(
                            'burbujas de oxígeno por minuto',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: colores.tenue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.hexagon_rounded,
                          size: 16,
                          color: colores.contenido(const Color(0xFFF59E0B)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ritmo,
                              minHeight: 10,
                              backgroundColor: colores.superficie(
                                const Color(0xFFFEF3C7),
                              ),
                              color: colores.contenido(const Color(0xFFF59E0B)),
                              semanticsLabel: context.tr('Azúcar fabricado'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                key: const Key('limitante-fotosintesis'),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                constraints: const BoxConstraints(maxWidth: 130),
                decoration: BoxDecoration(
                  color: colores.superficie(colorFalta.withValues(alpha: .14)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colores.borde(colorFalta),
                    width: 1.6,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconoFalta,
                      size: 18,
                      color: colores.contenido(colorFalta),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Texto(
                        nombreFalta,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: colores.tinta,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Texto(
            explicacion,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: colores.tinta,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('anotar-fotosintesis'),
            onPressed: onAnotar,
            icon: const Icon(Icons.edit_note_rounded),
            label: const Texto(
              'Anotar este resultado',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botones de un ingrediente, con aviso si es el que frena la fábrica.
class _PanelIngredientes extends StatelessWidget {
  const _PanelIngredientes({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.prefijo,
    required this.niveles,
    required this.elegido,
    required this.frena,
    required this.onElegir,
  });

  final String titulo;
  final IconData icono;
  final Color color;
  final String prefijo;
  final List<(String, String, IconData)> niveles;
  final int elegido;
  final bool frena;
  final ValueChanged<int> onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colores.borde(
            frena ? const Color(0xFFF97316) : const Color(0xFFE2E8F0),
          ),
          width: frena ? 2.2 : 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icono, size: 17, color: colores.contenido(color)),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  titulo,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: colores.tinta,
                  ),
                ),
              ),
              if (frena)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colores.superficie(const Color(0xFFFFEDD5)),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Texto(
                    'Frena la fábrica',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: colores.contenido(const Color(0xFFC2410C)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (i, (id, etiqueta, ic)) in niveles.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _BotonControlLaboratorio(
                      key: Key('$prefijo-$id'),
                      icono: ic,
                      etiqueta: context.tr(etiqueta),
                      activo: elegido == i,
                      colorActivo: color,
                      alPulsar: () => onElegir(i),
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

/// Los resultados anotados, como barras de burbujas por minuto.
class _CuadernoFotosintesis extends StatelessWidget {
  const _CuadernoFotosintesis({required this.anotaciones});

  final List<_Anotacion> anotaciones;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final lucesDistintas = anotaciones.map((a) => a.luz).toSet().length;
    return Container(
      key: const Key('cuaderno-fotosintesis'),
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
              'Cambia un solo ingrediente cada vez y anota el resultado. Así sabrás qué hace cada uno.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colores.tenue,
              ),
            )
          else
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, a) in anotaciones.indexed)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${a.burbujas}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: colores.contenido(
                                  const Color(0xFF0891B2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              key: Key('anotacion-$i'),
                              height: 4 + a.burbujas / 30 * 70,
                              decoration: BoxDecoration(
                                color: colores.superficie(
                                  const Color(0xFF67E8F9),
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                border: Border.all(
                                  color: colores.borde(const Color(0xFF0891B2)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              _nivelesLuz[a.luz].$3,
                              size: 15,
                              color: colores.contenido(const Color(0xFFCA8A04)),
                            ),
                            Icon(
                              _nivelesAgua[a.agua].$3,
                              size: 15,
                              color: colores.contenido(const Color(0xFF0284C7)),
                            ),
                            Icon(
                              _nivelesCo2[a.co2].$3,
                              size: 15,
                              color: colores.contenido(const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (lucesDistintas >= 3) ...[
            const SizedBox(height: 8),
            Container(
              key: const Key('conclusion-fotosintesis'),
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
                      'Compara tus barras. Con más luz hay más burbujas, pero solo hasta que se acaba otro ingrediente.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: colores.tinta,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PintorCieloFabrica extends CustomPainter {
  const _PintorCieloFabrica({required this.luz, required this.fase});

  final double luz;
  final double fase;

  @override
  void paint(Canvas canvas, Size size) {
    _fondo(canvas, size.width, size.height);
    _sol(canvas, size.width, size.height);
  }

  void _fondo(Canvas c, double w, double h) {
    final colores = [
      Color.lerp(const Color(0xFF0F172A), const Color(0xFF7DD3FC), luz)!,
      Color.lerp(const Color(0xFF1E293B), const Color(0xFFF0F9FF), luz)!,
    ];
    final r = Rect.fromLTWH(0, 0, w, h);
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colores,
        ).createShader(r),
    );
  }

  void _sol(Canvas c, double w, double h) {
    final centro = Offset(w * .1, h * .12);
    final radio = math.min(w, h) * .065;
    if (luz == 0) {
      c.drawCircle(
        centro,
        radio * .8,
        Paint()..color = const Color(0xFFFEF9C3),
      );
      c.drawCircle(
        centro + Offset(radio * .4, -radio * .2),
        radio * .7,
        Paint()..color = const Color(0xFF16203A),
      );
      return;
    }
    // Rayos hacia la planta: más y más largos con más luz.
    final rayos = (luz * 7).round();
    final pintura = Paint()
      ..color = const Color(0xFFFDE047).withValues(alpha: .55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < rayos; i++) {
      final a = .15 + i * .16;
      final avance = (fase + i * .13) % 1;
      final inicio = centro + Offset(math.cos(a), math.sin(a)) * radio * 1.4;
      final largo = radio * (1.2 + luz * 2.2);
      final p1 = inicio + Offset(math.cos(a), math.sin(a)) * largo * avance;
      final p2 =
          inicio + Offset(math.cos(a), math.sin(a)) * largo * (avance + .25);
      c.drawLine(p1, p2, pintura);
    }
    for (var i = 3; i > 0; i--) {
      c.drawCircle(
        centro,
        radio * (1 + i * .35 * luz),
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: .12),
      );
    }
    c.drawCircle(centro, radio, Paint()..color = const Color(0xFFFACC15));
    if (luz < .5) {
      // Nubes que tapan parte del sol.
      final nube = Paint()..color = const Color(0xFFE2E8F0);
      for (final (dx, dy, r) in const [
        (.3, .3, .7),
        (1.0, .4, .6),
        (-.4, .5, .55),
      ]) {
        c.drawCircle(centro + Offset(dx * radio, dy * radio), r * radio, nube);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorCieloFabrica old) =>
      luz != old.luz || fase != old.fase;
}

/// La mesa y la maceta comparten el encuadre con la tierra y las raíces.
class _PintorMesaMaceta extends CustomPainter {
  const _PintorMesaMaceta();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final suelo = h * .84;
    _mesa(canvas, w, h, suelo);
    final cx = w * .3;
    final maceta = Path()
      ..moveTo(cx - w * .1, suelo - h * .17)
      ..lineTo(cx + w * .1, suelo - h * .17)
      ..lineTo(cx + w * .075, suelo)
      ..lineTo(cx - w * .075, suelo)
      ..close();
    canvas.drawPath(maceta, Paint()..color = const Color(0xFFC2410C));
  }

  void _mesa(Canvas c, double w, double h, double suelo) {
    c.drawRect(
      Rect.fromLTWH(0, suelo, w, h - suelo),
      Paint()..color = const Color(0xFFD6A77A),
    );
    c.drawRect(
      Rect.fromLTWH(0, suelo, w, 4),
      Paint()..color = const Color(0xFFB07B4E),
    );
  }

  @override
  bool shouldRepaint(_PintorMesaMaceta oldDelegate) => false;
}

/// La planta bajo su campana de cristal y, a la derecha, la hoja por dentro.
class _PintorFabricaHoja extends CustomPainter {
  const _PintorFabricaHoja({
    required this.agua,
    required this.co2,
    required this.ritmo,
    required this.verSavia,
    required this.fase,
  });

  final int agua;
  final double co2;
  final double ritmo;
  final bool verSavia;
  final double fase;

  static const _verde = Color(0xFF16A34A);
  static const _verdeOscuro = Color(0xFF166534);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final suelo = h * .84;
    _planta(canvas, w, h, suelo);
    _campana(canvas, w, h, suelo);
    _zoom(canvas, w, h);
  }

  void _planta(Canvas c, double w, double h, double suelo) {
    final cx = w * .3;
    // Tierra vista en corte, con sus raíces.
    final tierra = Rect.fromLTRB(
      cx - w * .085,
      suelo - h * .165,
      cx + w * .085,
      suelo - h * .02,
    );
    c.drawRect(
      tierra,
      Paint()
        ..color = switch (agua) {
          0 => const Color(0xFFD6B58B),
          2 => const Color(0xFF3F2A1D),
          _ => const Color(0xFF6B4423),
        },
    );
    if (agua == 2) {
      c.drawRect(
        Rect.fromLTWH(tierra.left, tierra.top, tierra.width, h * .025),
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: .8),
      );
    }
    if (agua == 0) {
      final grieta = Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 3; i++) {
        final x = tierra.left + tierra.width * (.2 + i * .3);
        c.drawPath(
          Path()
            ..moveTo(x, tierra.top + 3)
            ..lineTo(x + 4, tierra.top + 10)
            ..lineTo(x - 2, tierra.top + 18),
          grieta,
        );
      }
    }
    final raiz = Paint()
      ..color = const Color(0xFFFDE68A)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final dx in const [-.06, -.03, 0.0, .03, .06]) {
      c.drawPath(
        Path()
          ..moveTo(cx, tierra.top + 4)
          ..quadraticBezierTo(
            cx + w * dx * .6,
            tierra.center.dy,
            cx + w * dx,
            tierra.bottom - 4,
          ),
        raiz,
      );
    }

    // Tallo y hojas. Con la tierra seca las hojas se caen; si la fábrica
    // trabaja, brillan un poco más.
    final arriba = suelo - h * .66;
    final tallo = Paint()
      ..color = _verdeOscuro
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(cx, tierra.top + 2), Offset(cx, arriba), tallo);
    final caida = agua == 0 ? .55 : (agua == 2 ? .25 : 0.0);
    final hoja = Color.lerp(
      agua == 2 ? const Color(0xFF84CC16) : const Color(0xFF15803D),
      const Color(0xFF22C55E),
      ritmo,
    )!;
    for (final (i, (y, lado)) in const [
      (.78, -1.0),
      (.62, 1.0),
      (.46, -1.0),
      (.32, 1.0),
    ].indexed) {
      final base = Offset(cx, tierra.top - (tierra.top - arriba) * (1 - y));
      final mecer = math.sin(fase * 2 * math.pi + i) * .04;
      _hoja(c, base, w * .13, lado, -.45 + caida + mecer, hoja);
    }
    // Brote de arriba.
    _hoja(c, Offset(cx, arriba), w * .07, 1, -1.35 + caida * .5, hoja);

    if (verSavia) {
      final altura = tierra.bottom - arriba;
      final xilema = Paint()
        ..color = const Color(0xFF0284C7)
        ..strokeWidth = 2;
      final floema = Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 2;
      c.drawLine(
        Offset(cx - 2, tierra.bottom - 6),
        Offset(cx - 2, arriba),
        xilema,
      );
      c.drawLine(Offset(cx + 2, arriba), Offset(cx + 2, tierra.top), floema);
      // Agua que sube (si hay) y azúcar que baja (si se fabrica).
      final gotas = agua == 0 ? 2 : 5;
      for (var i = 0; i < gotas; i++) {
        final t = (fase + i / gotas) % 1;
        c.drawCircle(
          Offset(cx - 2, tierra.bottom - 6 - altura * t),
          2.6,
          Paint()..color = const Color(0xFF7DD3FC),
        );
      }
      final azucar = (ritmo * 5).round();
      for (var i = 0; i < azucar; i++) {
        final t = (fase + i / math.max(azucar, 1)) % 1;
        c.drawCircle(
          Offset(cx + 2, arriba + (tierra.top - arriba) * t),
          2.6,
          Paint()..color = const Color(0xFFFCD34D),
        );
      }
    }

    // CO₂ que entra en las hojas y burbujas de O₂ que salen.
    final moleculas = (co2 * 7).round();
    for (var i = 0; i < moleculas; i++) {
      final t = (fase * .8 + i / moleculas) % 1;
      final desde = Offset(w * (.05 + (i % 3) * .03), h * (.3 + i * .07));
      final hasta = Offset(cx - w * .05, h * (.35 + (i % 4) * .08));
      final p = Offset.lerp(desde, hasta, t)!;
      c.drawCircle(p, 3.6, Paint()..color = const Color(0xFF94A3B8));
      c.drawCircle(
        p + const Offset(-4, 0),
        2.4,
        Paint()..color = const Color(0xFFEF4444),
      );
      c.drawCircle(
        p + const Offset(4, 0),
        2.4,
        Paint()..color = const Color(0xFFEF4444),
      );
    }
    final burbujas = (ritmo * 12).round();
    for (var i = 0; i < burbujas; i++) {
      final t = (fase * 1.3 + i / burbujas) % 1;
      final x0 = cx + w * (i.isEven ? .09 : -.09) * (1 + (i % 3) * .2);
      final y0 = h * (.32 + (i % 4) * .1);
      final p = Offset(x0 + math.sin(t * 6 + i) * 4, y0 - t * h * .3);
      final r = 3.0 + (i % 3);
      c.drawCircle(
        p,
        r,
        Paint()..color = const Color(0xFFCFFAFE).withValues(alpha: 1 - t * .7),
      );
      c.drawCircle(
        p,
        r,
        Paint()
          ..color = const Color(0xFF06B6D4).withValues(alpha: 1 - t * .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  void _hoja(
    Canvas c,
    Offset base,
    double largo,
    double lado,
    double angulo,
    Color color,
  ) {
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(lado, 1);
    c.rotate(angulo);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(largo * .5, -largo * .42, largo, 0)
      ..quadraticBezierTo(largo * .5, largo * .42, 0, 0);
    c.drawPath(path, Paint()..color = color);
    c.drawLine(
      Offset.zero,
      Offset(largo * .9, 0),
      Paint()
        ..color = _verdeOscuro.withValues(alpha: .6)
        ..strokeWidth = 1.4,
    );
    c.restore();
  }

  void _campana(Canvas c, double w, double h, double suelo) {
    final r = Rect.fromLTRB(w * .06, h * .2, w * .54, suelo);
    final path = Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, r.top + r.width * .4)
      ..arcToPoint(
        Offset(r.right, r.top + r.width * .4),
        radius: Radius.circular(r.width / 2),
      )
      ..lineTo(r.right, r.bottom);
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE0F2FE).withValues(alpha: .18)
        ..style = PaintingStyle.fill,
    );
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    c.drawArc(
      Rect.fromLTWH(r.left + 10, r.top + 10, r.width - 20, r.width * .8),
      math.pi * 1.1,
      math.pi * .3,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  /// La hoja por dentro: células con cloroplastos que se encienden con el
  /// ritmo de la fábrica.
  void _zoom(Canvas c, double w, double h) {
    final centro = Offset(w * .77, h * .44);
    final radio = math.min(w * .21, h * .34);
    // Línea de la lupa hasta una hoja.
    c.drawLine(
      Offset(w * .42, h * .4),
      centro - Offset(radio * .95, 0),
      Paint()
        ..color = const Color(0xFF334155).withValues(alpha: .6)
        ..strokeWidth = 2,
    );
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: radio)));
    c.drawCircle(centro, radio, Paint()..color = const Color(0xFFDCFCE7));
    final celda = radio * .52;
    for (var fila = -2; fila <= 2; fila++) {
      for (var col = -2; col <= 2; col++) {
        final o =
            centro +
            Offset(
              col * celda + (fila.isOdd ? celda / 2 : 0),
              fila * celda * .86,
            );
        final rr = RRect.fromRectAndRadius(
          Rect.fromCenter(center: o, width: celda * .92, height: celda * .8),
          Radius.circular(celda * .25),
        );
        c.drawRRect(rr, Paint()..color = const Color(0xFFBBF7D0));
        c.drawRRect(
          rr,
          Paint()
            ..color = _verde.withValues(alpha: .6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        for (final (dx, dy) in const [(-.22, -.15), (.2, -.12), (0.0, .18)]) {
          final p = o + Offset(dx * celda, dy * celda);
          if (ritmo > 0) {
            c.drawCircle(
              p,
              celda * .2,
              Paint()
                ..color = const Color(0xFFFDE047).withValues(
                  alpha:
                      .35 *
                      ritmo *
                      (.6 + .4 * math.sin(fase * 2 * math.pi * 2 + fila + col)),
                ),
            );
          }
          c.drawOval(
            Rect.fromCenter(center: p, width: celda * .26, height: celda * .16),
            Paint()
              ..color = Color.lerp(const Color(0xFF166534), _verde, ritmo)!,
          );
        }
      }
    }
    // Azúcar fabricado: hexágonos que salen de las células.
    final azucares = (ritmo * 6).round();
    for (var i = 0; i < azucares; i++) {
      final t = (fase + i / math.max(azucares, 1)) % 1;
      final a = i * 1.1;
      final p =
          centro + Offset(math.cos(a), math.sin(a)) * radio * (.2 + t * .7);
      _hexagono(c, p, 5.5, const Color(0xFFF59E0B));
    }
    c.restore();
    c.drawCircle(
      centro,
      radio,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    // Mango de la lupa.
    final mango = centro + Offset(radio * .72, radio * .72);
    c.drawLine(
      mango,
      mango + Offset(radio * .38, radio * .38),
      Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
  }

  void _hexagono(Canvas c, Offset o, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      final p = o + Offset(math.cos(a), math.sin(a)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    c.drawPath(path, Paint()..color = color);
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_PintorFabricaHoja old) =>
      old.agua != agua ||
      old.co2 != co2 ||
      old.ritmo != ritmo ||
      old.verSavia != verSavia ||
      old.fase != fase;
}
