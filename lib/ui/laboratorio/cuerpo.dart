part of '../laboratorio_zona.dart';

// ============================================================================
// 3. NUESTRO CUERPO: ESCÁNER DE RAYOS X EN VIVO CON FISIOLOGÍA ANIMADA
// ============================================================================

class _LaboratorioRayosX extends StatefulWidget {
  const _LaboratorioRayosX();

  @override
  State<_LaboratorioRayosX> createState() => _LaboratorioRayosXState();
}

class _LaboratorioRayosXState extends State<_LaboratorioRayosX>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fisioCtrl;
  String _estadoCuerpo = 'reposo'; // 'reposo', 'comer', 'correr', 'estudiar'
  String _capaSistema =
      'todos'; // 'todos', 'circulatorio', 'digestivo', 'nervioso', 'excretor'
  String _organoInspeccionado = 'corazon';
  double _scannerYRelativo = 0.36;

  @override
  void initState() {
    super.initState();
    _fisioCtrl = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _fisioCtrl.dispose();
    super.dispose();
  }

  int get _pulsacionesPorMinuto => switch (_estadoCuerpo) {
    'correr' => 145,
    'comer' => 86,
    'estudiar' => 76,
    _ => 68,
  };

  int get _respiracionesPorMinuto => switch (_estadoCuerpo) {
    'correr' => 34,
    'comer' => 17,
    'estudiar' => 16,
    _ => 14,
  };

  int get _saturacionOxigeno => switch (_estadoCuerpo) {
    'correr' => 97,
    _ => 99,
  };

  String get _temperaturaCorporal => switch (_estadoCuerpo) {
    'correr' => '37.4 °C',
    'comer' => '36.8 °C',
    _ => '36.6 °C',
  };

  int get _glucosaSangre => switch (_estadoCuerpo) {
    'comer' => 128,
    'correr' => 82,
    'estudiar' => 88,
    _ => 92,
  };

  int get _filtradoRenal => switch (_estadoCuerpo) {
    'correr' => 45,
    'comer' => 65,
    _ => 60,
  };

  (String, String) _infoOrganoEnVivo(String id) {
    return switch ((id, _estadoCuerpo)) {
      ('corazon', 'correr') => (
        'Corazón (145 latidos/min)',
        '¡Bombeo máximo! Al correr, tus músculos necesitan mucho más oxígeno y nutrientes, por lo que el miocardio impulsa la sangre a gran velocidad',
      ),
      ('corazon', _) => (
        'Corazón ($_pulsacionesPorMinuto latidos/min)',
        'Órgano muscular con cuatro cavidades (aurículas y ventrículos) que impulsa la sangre por arterias, capilares y venas',
      ),
      ('pulmones', 'correr') => (
        'Pulmones y Diafragma (34 resp/min)',
        'Los bronquios y millones de alvéolos pulmonares aceleran el intercambio de gases: entra O₂ a la sangre y sale CO₂',
      ),
      ('pulmones', _) => (
        'Pulmones y árbol bronquial ($_respiracionesPorMinuto resp/min)',
        'El aire baja por la tráquea y los bronquios hasta los alvéolos. El músculo diafragma sube y baja para ventilar el pecho',
      ),
      ('higado', 'comer') => (
        'Hígado y Páncreas (Glándulas digestivas)',
        'El hígado produce bilis, que la vesícula almacena y libera; el páncreas vierte jugo pancreático al duodeno, donde ayudan a digerir grasas y carbohidratos',
      ),
      ('higado', _) => (
        'Hígado, Vesícula y Páncreas (Órganos accesorios)',
        'El hígado produce bilis, almacena glucógeno y procesa nutrientes; el páncreas libera enzimas digestivas y hormonas como la insulina',
      ),
      ('estomago', 'comer') => (
        'Estómago (Quimo gástrico en acción)',
        'Las paredes musculares del estómago baten el bolo alimenticio con los jugos gástricos hasta convertirlo en quimo',
      ),
      ('estomago', _) => (
        'Esófago y Estómago',
        'El esófago conduce el bolo alimenticio hasta el estómago, donde la digestión continúa con los jugos gástricos',
      ),
      ('intestinos', 'comer') => (
        'Intestino Delgado y Grueso (Absorbiendo nutrientes)',
        'Las vellosidades del intestino delgado pasan glucosa y aminoácidos a la sangre ($glucosaTexto mg/dL); el colon absorbe el agua',
      ),
      ('intestinos', _) => (
        'Intestino Delgado (7 m) e Intestino Grueso',
        'La mayor parte de los nutrientes se absorbe en el intestino delgado y pasa a la sangre; el intestino grueso recupera parte del agua y ayuda a formar las heces.',
      ),
      ('rinones', _) => (
        'Riñones y Aparato Excretor ($_filtradoRenal mL/h)',
        'Los dos riñones filtran la sangre continuamente para limpiar las sustancias de desecho y formar la orina que baja por los uréteres a la vejiga',
      ),
      ('cerebro', 'estudiar') => (
        'Cerebro, Cerebelo y Médula Espinal',
        '¡Neuronas a pleno rendimiento! La corteza cerebral procesa la atención, la memoria y el razonamiento consumiendo glucosa y oxígeno',
      ),
      ('cerebro', _) => (
        'Cerebro, Cerebelo y Médula Espinal',
        'El cerebro dirige los pensamientos y sentidos, el cerebelo coordina el equilibrio y la médula espinal transmite impulsos nerviosos',
      ),
      _ => (
        'Esqueleto, Articulaciones y Musculatura',
        'Los huesos, unidos por articulaciones y movidos por los músculos esqueléticos, sostienen el cuerpo y protegen los órganos vitales',
      ),
    };
  }

  String get glucosaTexto => '$_glucosaSangre';

  void _actualizarEscannerPorPosicion(Offset localPos, Size size) {
    final ry = (localPos.dy / size.height).clamp(0.10, 0.90);
    final rx = localPos.dx / size.width;
    String organoDetectado = _organoInspeccionado;
    if (ry < 0.22) {
      organoDetectado = 'cerebro';
    } else if (ry < 0.42) {
      organoDetectado = rx < 0.42 ? 'pulmones' : 'corazon';
    } else if (ry < 0.54) {
      organoDetectado = rx < 0.40 ? 'higado' : 'estomago';
    } else if (ry < 0.63) {
      organoDetectado = 'rinones';
    } else if (ry < 0.74) {
      organoDetectado = 'intestinos';
    } else {
      organoDetectado = 'esqueleto';
    }
    setState(() {
      _scannerYRelativo = ry;
      _organoInspeccionado = organoDetectado;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (tituloOrgano, detalleOrgano) = _infoOrganoEnVivo(
      _organoInspeccionado,
    );
    final idEnciclopedia = switch (_organoInspeccionado) {
      'higado' => 'aparato-digestivo',
      'rinones' => 'nutrientes',
      _ => _organoInspeccionado,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Monitor biomédico multiparamétrico con 6 constantes fisiológicas en vivo
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFF0F172A),
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF38BDF8)),
                width: 2.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const DibujoMascota(
                      gesto: 'hola',
                      tamano: 50,
                      traje: 'doctor',
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(
                              'Monitor Biomédico y Fluoroscopia de 6.º Primaria',
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: context.coloresNaturales.contenido(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(
                              'Desliza el haz de rayos X o selecciona un órgano para inspeccionar la nutrición, relación y locomoción en vivo.',
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: context.coloresNaturales.contenido(
                                Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _ChipConstanteVital(
                      texto: '♥ $_pulsacionesPorMinuto LPM',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF881337),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFFFDA4AF),
                      ),
                    ),
                    _ChipConstanteVital(
                      texto: '≈ $_respiracionesPorMinuto RPM',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF0C4A6E),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFF7DD3FC),
                      ),
                    ),
                    _ChipConstanteVital(
                      texto: 'O₂ $_saturacionOxigeno %',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF064E3B),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFF6EE7B7),
                      ),
                    ),
                    _ChipConstanteVital(
                      texto: '🌡️ $_temperaturaCorporal',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF78350F),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFFFDE68A),
                      ),
                    ),
                    _ChipConstanteVital(
                      texto: '⚡ Glucosa $_glucosaSangre mg/dL',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF4C1D95),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFFDDD6FE),
                      ),
                    ),
                    _ChipConstanteVital(
                      texto: '💧 Riñón $_filtradoRenal mL/h',
                      fondo: context.coloresNaturales.superficie(
                        const Color(0xFF1E3A8A),
                      ),
                      colorTexto: context.coloresNaturales.contenido(
                        const Color(0xFF93C5FD),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Escáner anatómico interactivo en tiempo real
          Container(
            key: const Key('visor-rayos-x'),
            height: 365,
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFF071022),
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF0284C7)),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.coloresNaturales.sombra(Color(0x330284C7)),
                  offset: Offset(0, 5),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _actualizarEscannerPorPosicion(d.localPosition, size),
                    onPanUpdate: (d) =>
                        _actualizarEscannerPorPosicion(d.localPosition, size),
                    child: AnimatedBuilder(
                      animation: _fisioCtrl,
                      builder: (context, _) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(
                              painter: _PintorEscannerRayosXVivo(
                                estadoCuerpo: _estadoCuerpo,
                                capaSistema: _capaSistema,
                                organoActivo: _organoInspeccionado,
                                scannerYRelativo: _scannerYRelativo,
                                fase: _fisioCtrl.value,
                              ),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              bottom: 8,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (final (id, nombre) in [
                                    ('cerebro', 'Cerebro'),
                                    ('pulmones', 'Pulmones'),
                                    ('corazon', 'Corazón'),
                                    ('higado', 'Hígado'),
                                    ('estomago', 'Estómago'),
                                    ('rinones', 'Riñones'),
                                    ('intestinos', 'Intestinos'),
                                    ('esqueleto', 'Esqueleto'),
                                  ])
                                    _BotonOrganoEscanner(
                                      id: id,
                                      etiqueta: context.tr(nombre),
                                      activo: _organoInspeccionado == id,
                                      alTocar: () => setState(() {
                                        _organoInspeccionado = id;
                                        _scannerYRelativo = switch (id) {
                                          'cerebro' => 0.14,
                                          'pulmones' => 0.33,
                                          'corazon' => 0.37,
                                          'higado' => 0.47,
                                          'estomago' => 0.49,
                                          'rinones' => 0.57,
                                          'intestinos' => 0.65,
                                          _ => 0.80,
                                        };
                                      }),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Tarjeta de inspección del órgano enfocado
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF38BDF8)),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                IconoOrgano(id: _organoInspeccionado, size: 54),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(tituloOrgano),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${context.tr(detalleOrgano)} • ${DatosEnciclopedicosFicha.de(idEnciclopedia).datoCientifico}',
                        style: TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF334155),
                          ),
                          height: 1.24,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Controles de actividad física y filtro de aparatos del cuerpo
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('1. ¿Qué está haciendo el cuerpo ahora?'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF0C4A6E),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final (id, label, icon) in [
                      ('reposo', 'En reposo', Icons.self_improvement_rounded),
                      ('comer', 'Digiriendo', Icons.restaurant_rounded),
                      ('correr', 'Corriendo', Icons.directions_run_rounded),
                      ('estudiar', 'Estudiando', Icons.psychology_rounded),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: _BotonControlLaboratorio(
                            key: Key('accion-cuerpo-$id'),
                            icono: icon,
                            etiqueta: context.tr(label),
                            activo: _estadoCuerpo == id,
                            colorActivo: const Color(0xFFE11D48),
                            alPulsar: () => setState(() => _estadoCuerpo = id),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('2. Filtro de Aparatos y Sistemas del Cuerpo'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF0C4A6E),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final (id, label) in [
                      ('todos', 'Todos los sistemas'),
                      ('circulatorio', 'Respiratorio y Circulatorio'),
                      ('digestivo', 'Digestivo y Glándulas'),
                      ('excretor', 'Aparato Excretor'),
                      ('nervioso', 'Nervioso y Locomotor'),
                    ])
                      ChoiceChip(
                        key: Key('capa-rayos-$id'),
                        label: Text(context.tr(label)),
                        selected: _capaSistema == id,
                        selectedColor: context.coloresNaturales.contenido(
                          const Color(0xFF0284C7),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            _capaSistema == id
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                        ),
                        onSelected: (_) => setState(() => _capaSistema = id),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipConstanteVital extends StatelessWidget {
  const _ChipConstanteVital({
    required this.texto,
    required this.fondo,
    required this.colorTexto,
  });

  final String texto;
  final Color fondo;
  final Color colorTexto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(fondo),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.tr(texto),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: context.coloresNaturales.contenido(colorTexto),
        ),
      ),
    );
  }
}

class _BotonOrganoEscanner extends StatelessWidget {
  const _BotonOrganoEscanner({
    required this.id,
    required this.etiqueta,
    required this.activo,
    required this.alTocar,
  });

  final String id;
  final String etiqueta;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.coloresNaturales.superficie(
        activo ? const Color(0xFF0284C7) : const Color(0xFF1E293B),
      ),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: alTocar,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: context.coloresNaturales.borde(
                activo ? const Color(0xFF7DD3FC) : const Color(0xFF334155),
              ),
              width: 1.4,
            ),
          ),
          child: Text(
            etiqueta,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: context.coloresNaturales.contenido(
                activo ? Colors.white : const Color(0xFFCBD5E1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorEscannerRayosXVivo extends CustomPainter {
  const _PintorEscannerRayosXVivo({
    required this.estadoCuerpo,
    required this.capaSistema,
    required this.organoActivo,
    required this.scannerYRelativo,
    required this.fase,
  });

  final String estadoCuerpo;
  final String capaSistema;
  final String organoActivo;
  final double scannerYRelativo;
  final double fase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.42;

    // 1. Cuadrícula médica de fluoroscopia
    final pGrid = Paint()
      ..color = const Color(0xFF13233F)
      ..strokeWidth = 1;
    for (double x = 0; x < w; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), pGrid);
    }
    for (double y = 0; y < h; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(w, y), pGrid);
    }

    final multRitmo = switch (estadoCuerpo) {
      'correr' => 2.8,
      'comer' => 1.4,
      'estudiar' => 1.3,
      _ => 1.0,
    };
    final ondaLatido = math.sin(fase * 2 * math.pi * multRitmo);
    final ondaResp = math.sin(fase * 2 * math.pi * (multRitmo * 0.55));

    // 2. Silueta anatómica proporcionada del cuerpo humano (cabeza, cuello, hombros, brazos, tronco, pelvis y piernas)
    final pSiluetaRelleno = Paint()..color = const Color(0xFF0D213F);
    final pSiluetaBorde = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    // Cabeza y orejas
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.13),
        width: h * 0.16,
        height: h * 0.18,
      ),
      pSiluetaRelleno,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.13),
        width: h * 0.16,
        height: h * 0.18,
      ),
      pSiluetaBorde,
    );
    // Cuello
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.23),
          width: h * 0.065,
          height: h * 0.055,
        ),
        const Radius.circular(6),
      ),
      pSiluetaRelleno,
    );
    // Brazos a ambos lados del tronco
    for (final dir in [-1.0, 1.0]) {
      final brazo = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + dir * h * 0.22, h * 0.45),
          width: h * 0.065,
          height: h * 0.36,
        ),
        const Radius.circular(18),
      );
      canvas.drawRRect(brazo, pSiluetaRelleno);
      canvas.drawRRect(brazo, pSiluetaBorde);
    }
    // Tronco y pelvis
    final torsoRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.48),
        width: h * 0.34,
        height: h * 0.46,
      ),
      topLeft: const Radius.circular(32),
      topRight: const Radius.circular(32),
      bottomLeft: const Radius.circular(24),
      bottomRight: const Radius.circular(24),
    );
    canvas.drawRRect(torsoRect, pSiluetaRelleno);
    canvas.drawRRect(torsoRect, pSiluetaBorde);
    // Piernas
    for (final dx in [-h * 0.085, h * 0.085]) {
      final pierna = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + dx, h * 0.83),
          width: h * 0.105,
          height: h * 0.26,
        ),
        const Radius.circular(16),
      );
      canvas.drawRRect(pierna, pSiluetaRelleno);
      canvas.drawRRect(pierna, pSiluetaBorde);
    }

    final verTodos = capaSistema == 'todos';

    // 3. CAPA ESQUELETO Y SISTEMA NERVIOSO (Cráneo, Clavículas, Costillas, Pelvis, Fémures, Cerebro y Nervios)
    if (verTodos || capaSistema == 'nervioso') {
      final activoEsq = organoActivo == 'esqueleto';
      final pHueso = Paint()
        ..color = const Color(0xFFE2E8F0)
            .withValues(alpha: activoEsq ? 0.95 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = activoEsq ? 3.4 : 2.6
        ..strokeCap = StrokeCap.round;

      // Columna vertebral con vértebras y esternón
      canvas.drawLine(Offset(cx, h * 0.21), Offset(cx, h * 0.69), pHueso);
      // Clavículas
      canvas.drawLine(
        Offset(cx - h * 0.15, h * 0.27),
        Offset(cx + h * 0.15, h * 0.27),
        pHueso,
      );
      // 5 pares de costillas arqueadas formando la caja torácica
      for (var i = 0; i < 5; i++) {
        final ry = h * (0.30 + i * 0.032);
        final anchoCostilla = h * (0.26 - i * 0.012);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, ry),
            width: anchoCostilla,
            height: 15,
          ),
          0.1,
          math.pi - 0.2,
          false,
          pHueso,
        );
      }
      // Cintura pélvica (ilion) y fémures con cabeza articular
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - h * 0.07, h * 0.69),
          width: h * 0.10,
          height: h * 0.06,
        ),
        pHueso,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + h * 0.07, h * 0.69),
          width: h * 0.10,
          height: h * 0.06,
        ),
        pHueso,
      );
      for (final dir in [-1.0, 1.0]) {
        // Húmero en el brazo
        canvas.drawLine(
          Offset(cx + dir * h * 0.22, h * 0.30),
          Offset(cx + dir * h * 0.22, h * 0.58),
          pHueso,
        );
        // Fémur y rodilla en la pierna
        canvas.drawLine(
          Offset(cx + dir * h * 0.085, h * 0.71),
          Offset(cx + dir * h * 0.085, h * 0.93),
          pHueso,
        );
        canvas.drawCircle(
          Offset(cx + dir * h * 0.085, h * 0.84),
          3.8,
          Paint()..color = pHueso.color,
        );
      }

      // Cerebro bilobulado con circunvoluciones, cerebelo y nervios periféricos
      final activoCer = organoActivo == 'cerebro';
      final colorCerebro = activoCer
          ? const Color(0xFFF472B6)
          : const Color(0xFFEC4899).withValues(alpha: 0.88);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - h * 0.028, h * 0.115),
          width: h * 0.075,
          height: h * 0.082,
        ),
        Paint()..color = colorCerebro,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + h * 0.028, h * 0.115),
          width: h * 0.075,
          height: h * 0.082,
        ),
        Paint()..color = colorCerebro,
      );
      // Cerebelo en la base posterior
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.155),
          width: h * 0.085,
          height: h * 0.032,
        ),
        Paint()..color = const Color(0xFFDB2777),
      );
      // Surcos cerebrales
      final pSurco = Paint()
        ..color = const Color(0xFF831843)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (final dx in [-h * 0.026, h * 0.026]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx + dx, h * 0.11),
            width: h * 0.042,
            height: h * 0.034,
          ),
          0.2,
          2.6,
          false,
          pSurco,
        );
      }
      // Impulsos nerviosos dorados viajando por la médula y nervios
      final numImpulsos = estadoCuerpo == 'estudiar' ? 7 : 4;
      final pImpulso = Paint()..color = const Color(0xFFFDE047);
      for (var i = 0; i < numImpulsos; i++) {
        final t =
            (fase * (estadoCuerpo == 'estudiar' ? 3.2 : 1.8) +
                i / numImpulsos) %
            1.0;
        final iy = h * (0.15 + t * 0.52);
        canvas.drawCircle(Offset(cx, iy), 3.4, pImpulso);
      }
    }

    // 4. CAPA EXCRETORA (Riñones en forma de alubia + Uréteres + Vejiga urinaria)
    if (verTodos || capaSistema == 'excretor' || organoActivo == 'rinones') {
      final activoRin = organoActivo == 'rinones';
      final colorRinon = activoRin
          ? const Color(0xFFC084FC)
          : const Color(0xFF9333EA).withValues(alpha: 0.85);
      final pUreter = Paint()
        ..color = const Color(0xFFFDE047).withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      // Uréteres bajando de cada riñón a la vejiga
      canvas.drawLine(
        Offset(cx - h * 0.06, h * 0.56),
        Offset(cx - h * 0.015, h * 0.67),
        pUreter,
      );
      canvas.drawLine(
        Offset(cx + h * 0.06, h * 0.56),
        Offset(cx + h * 0.015, h * 0.67),
        pUreter,
      );
      // Dos riñones laterales
      for (final dx in [-h * 0.068, h * 0.068]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx + dx, h * 0.56),
            width: h * 0.046,
            height: h * 0.068,
          ),
          Paint()..color = colorRinon,
        );
      }
      // Vejiga urinaria
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.675),
          width: h * 0.052,
          height: h * 0.042,
        ),
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.88),
      );
    }

    // 5. CAPA RESPIRATORIA Y CIRCULATORIA (Tráquea, Pulmones, Diafragma, Corazón con Aorta/Cava)
    if (verTodos || capaSistema == 'circulatorio') {
      // Arteria aorta (roja) y vena cava (azul) recorriendo el cuerpo
      canvas.drawLine(
        Offset(cx - 3, h * 0.20),
        Offset(cx - 3, h * 0.66),
        Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: 0.65)
          ..strokeWidth = 2.4,
      );
      canvas.drawLine(
        Offset(cx + 3, h * 0.18),
        Offset(cx + 3, h * 0.66),
        Paint()
          ..color = const Color(0xFFEF4444).withValues(alpha: 0.75)
          ..strokeWidth = 2.6,
      );

      // Tráquea con anillos cartilaginosos y bronquios principales
      final pTraquea = Paint()
        ..color = const Color(0xFFBAE6FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(cx, h * 0.20), Offset(cx, h * 0.30), pTraquea);
      canvas.drawLine(
        Offset(cx, h * 0.30),
        Offset(cx - h * 0.06, h * 0.35),
        pTraquea,
      );
      canvas.drawLine(
        Offset(cx, h * 0.30),
        Offset(cx + h * 0.06, h * 0.35),
        pTraquea,
      );

      // Pulmones derecho e izquierdo expandiéndose con la respiración
      final escalaPulmon = 1.0 + 0.08 * ondaResp;
      final activoPul = organoActivo == 'pulmones';
      final pPulmon = Paint()
        ..color = activoPul
            ? const Color(0xFF38BDF8)
            : const Color(0xFF0284C7).withValues(alpha: 0.84);

      for (final dir in [-1.0, 1.0]) {
        final centroP = Offset(cx + dir * h * 0.072, h * 0.35);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(
              center: centroP,
              width: h * 0.095 * escalaPulmon,
              height: h * 0.145 * escalaPulmon,
            ),
            topLeft: Radius.circular(dir < 0 ? 28 : 12),
            topRight: Radius.circular(dir > 0 ? 28 : 12),
            bottomLeft: const Radius.circular(14),
            bottomRight: const Radius.circular(14),
          ),
          pPulmon,
        );
        // Bronquiolos ramificados dentro del pulmón
        final pBronquiolo = Paint()
          ..color = const Color(0xFFE0F2FE).withValues(alpha: 0.70)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          centroP.translate(-dir * 8, -6),
          centroP.translate(dir * 10, -14),
          pBronquiolo,
        );
        canvas.drawLine(
          centroP.translate(-dir * 8, 2),
          centroP.translate(dir * 12, 12),
          pBronquiolo,
        );
      }

      // Músculo diafragma en forma de cúpula bajo los pulmones
      final yDiafragma = h * 0.425 - ondaResp * 3.5;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, yDiafragma + 10),
          width: h * 0.25,
          height: 22,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFFF43F5E).withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );

      // Corazón anatómico con cayado aórtico, vena cava y ventrículos latiendo
      final escalaCorazon = 1.0 + 0.16 * math.max(0.0, ondaLatido);
      final centroCorazon = Offset(cx + h * 0.022, h * 0.37);
      canvas.save();
      canvas.translate(centroCorazon.dx, centroCorazon.dy);
      canvas.scale(escalaCorazon);

      final rCor = h * 0.044;
      // Cayado de la aorta (rojo) y vena cava superior (azul)
      canvas.drawLine(
        Offset(-rCor * 0.35, -rCor * 0.6),
        Offset(-rCor * 0.35, -rCor * 1.15),
        Paint()
          ..color = const Color(0xFF38BDF8)
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(rCor * 0.2, -rCor * 0.6),
        Offset(rCor * 0.35, -rCor * 1.20),
        Paint()
          ..color = const Color(0xFFEF4444)
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round,
      );

      final pathCorazon = Path()
        ..moveTo(0, rCor * 0.95)
        ..cubicTo(
          -rCor * 1.15,
          rCor * 0.25,
          -rCor * 0.95,
          -rCor * 0.85,
          0,
          -rCor * 0.35,
        )
        ..cubicTo(
          rCor * 0.95,
          -rCor * 0.85,
          rCor * 1.15,
          rCor * 0.25,
          0,
          rCor * 0.95,
        )
        ..close();
      canvas.drawPath(
        pathCorazon,
        Paint()
          ..color = organoActivo == 'corazon'
              ? const Color(0xFFF43F5E)
              : const Color(0xFFE11D48),
      );
      canvas.drawPath(
        pathCorazon,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.restore();
    }

    // 6. CAPA DIGESTIVA (Hígado, Vesícula, Páncreas, Estómago en J, Colon e Intestino Delgado)
    if (verTodos || capaSistema == 'digestivo') {
      // Hígado bilobulado a la izquierda del visor (derecha anatómica) + vesícula verde
      final activoHig = organoActivo == 'higado';
      final pathHigado = Path()
        ..moveTo(cx - h * 0.11, h * 0.45)
        ..quadraticBezierTo(cx - h * 0.04, h * 0.43, cx + h * 0.01, h * 0.46)
        ..quadraticBezierTo(cx - h * 0.05, h * 0.50, cx - h * 0.11, h * 0.51)
        ..close();
      canvas.drawPath(
        pathHigado,
        Paint()
          ..color = activoHig
              ? const Color(0xFFDC2626)
              : const Color(0xFF991B1B).withValues(alpha: 0.90),
      );
      // Vesícula biliar verde bajo el hígado
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - h * 0.055, h * 0.50),
          width: 11,
          height: 7,
        ),
        Paint()..color = const Color(0xFF22C55E),
      );
      // Páncreas alargado dorado detrás del estómago
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + h * 0.01, h * 0.53),
            width: h * 0.09,
            height: h * 0.025,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.85),
      );

      // Estómago en forma de J a la derecha del visor
      final activoEst = organoActivo == 'estomago';
      final estomagoRect = RRect.fromRectAndCorners(
        Rect.fromCenter(
          center: Offset(cx + h * 0.048, h * 0.49),
          width: h * 0.10,
          height: h * 0.075,
        ),
        topLeft: const Radius.circular(18),
        topRight: const Radius.circular(26),
        bottomLeft: const Radius.circular(24),
        bottomRight: const Radius.circular(16),
      );
      canvas.drawRRect(
        estomagoRect,
        Paint()
          ..color = activoEst
              ? const Color(0xFFFB923C)
              : const Color(0xFFEA580C).withValues(alpha: 0.90),
      );

      // Marco cólico (intestino grueso) rodeando las asas del intestino delgado
      final activoInt = organoActivo == 'intestinos';
      final rectColon = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.62),
          width: h * 0.19,
          height: h * 0.105,
        ),
        const Radius.circular(16),
      );
      canvas.drawRRect(
        rectColon,
        Paint()
          ..color = activoInt
              ? const Color(0xFF4ADE80)
              : const Color(0xFF16A34A).withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.0,
      );
      canvas.drawRRect(
        rectColon.deflate(5),
        Paint()
          ..color = activoInt
              ? const Color(0xFFFBBF24)
              : const Color(0xFFD97706).withValues(alpha: 0.88),
      );
      // Pliegues serpenteantes del intestino delgado
      final pPliegueInt = Paint()
        ..color = const Color(0xFF78350F).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      for (var k = -1; k <= 1; k++) {
        canvas.drawLine(
          Offset(cx - h * 0.055, h * (0.62 + k * 0.022)),
          Offset(cx + h * 0.055, h * (0.62 + k * 0.022)),
          pPliegueInt,
        );
      }

      // Nutrientes animados recorriendo el tubo digestivo
      final numNutrientes = estadoCuerpo == 'comer' ? 7 : 3;
      for (var i = 0; i < numNutrientes; i++) {
        final t = (fase + i / numNutrientes) % 1.0;
        final ny = h * (0.25 + t * 0.40);
        final nx = cx + math.sin(t * math.pi * 4) * (t > 0.5 ? 16 : 5);
        canvas.drawCircle(
          Offset(nx, ny),
          3.6,
          Paint()..color = const Color(0xFFFEF08A),
        );
      }
    }

    // 7. Barra horizontal láser del Escáner de Rayos X arrastrable
    final scanY = h * scannerYRelativo;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, scanY), width: h * 0.46, height: 34),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF38BDF8).withValues(alpha: 0.0),
                const Color(0xFF38BDF8).withValues(alpha: 0.25),
                const Color(0xFF38BDF8).withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromCenter(
                center: Offset(cx, scanY),
                width: h * 0.46,
                height: 34,
              ),
            ),
    );
    canvas.drawLine(
      Offset(cx - h * 0.23, scanY),
      Offset(cx + h * 0.23, scanY),
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.0,
    );

    // 8. Monitor ECG en vivo en la esquina superior izquierda
    final ecgRect = Rect.fromLTWH(10, 10, 108, 42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(ecgRect, const Radius.circular(10)),
      Paint()..color = const Color(0xCC020617),
    );
    final ecgPath = Path();
    for (var i = 0; i <= 50; i++) {
      final t = i / 50.0;
      final x = ecgRect.left + 6 + t * (ecgRect.width - 12);
      final pulso = ((t + fase * multRitmo) % 0.5) * 2;
      double dy = 0;
      if (pulso > 0.40 && pulso < 0.48) dy = -13;
      if (pulso >= 0.48 && pulso < 0.55) dy = 9;
      final y = ecgRect.center.dy + dy;
      if (i == 0) {
        ecgPath.moveTo(x, y);
      } else {
        ecgPath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      ecgPath,
      Paint()
        ..color = const Color(0xFF22C55E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorEscannerRayosXVivo oldDelegate) =>
      oldDelegate.estadoCuerpo != estadoCuerpo ||
      oldDelegate.capaSistema != capaSistema ||
      oldDelegate.organoActivo != organoActivo ||
      oldDelegate.scannerYRelativo != scannerYRelativo ||
      oldDelegate.fase != fase;
}
