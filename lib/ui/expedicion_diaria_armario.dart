part of 'expedicion_diaria.dart';

Future<void> mostrarArmarioNatu(BuildContext context, [Progreso? progreso]) {
  final alcance = Alcance.maybeOf(context);
  final prog = progreso ?? alcance!.progreso;
  if (alcance != null) {
    prog.sincronizarLogrosTrajes(alcance.catalogo.actividades);
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.coloresNaturales.superficie(Colors.transparent),
    builder: (ctx) =>
        _HojaArmarioNatu(progreso: prog, catalogo: alcance?.catalogo),
  );
}

class _RetratoArmario extends StatelessWidget {
  const _RetratoArmario({required this.pose, required this.traje});

  final String pose;
  final String traje;

  @override
  Widget build(BuildContext context) {
    final retrato = DibujoMascota(
      key: ValueKey((pose, traje)),
      gesto: pose,
      tamano: 84,
      traje: traje,
    );
    if (MediaQuery.disableAnimationsOf(context)) return retrato;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 130),
      transitionBuilder: (child, animacion) => FadeTransition(
        opacity: animacion.drive(CurveTween(curve: const Interval(0, .45))),
        child: ScaleTransition(
          scale: animacion
              .drive(CurveTween(curve: Curves.easeOutBack))
              .drive(Tween(begin: .82, end: 1.0)),
          child: child,
        ),
      ),
      child: retrato,
    );
  }
}

class _HojaArmarioNatu extends StatefulWidget {
  const _HojaArmarioNatu({required this.progreso, this.catalogo});

  final Progreso progreso;
  final Catalogo? catalogo;

  @override
  State<_HojaArmarioNatu> createState() => _HojaArmarioNatuState();
}

class _HojaArmarioNatuState extends State<_HojaArmarioNatu> {
  static const List<(String id, String etiqueta)> _posesNatu = [
    ('hola', 'Saludo'),
    ('feliz', 'Celebración'),
    ('pensando', 'Lupa'),
    ('estudio', 'Lectura'),
    ('pista', '¡Tú puedes!'),
  ];

  int _pestana = 0;

  Progreso get progreso => widget.progreso;
  Catalogo? get catalogo => widget.catalogo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) {
        final equipados = progreso.trajesEquipados;
        final poseActual = progreso.poseEquipada;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: context.coloresNaturales.borde(const Color(0xFF3B2314)),
                width: 3.5,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: context.coloresNaturales.superficie(
                        const Color(0xFFD6C7A9),
                      ),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: ([
                          const Color(0xFFFEFBF0),
                          const Color(0xFFF5EBD0),
                        ]).map(context.coloresNaturales.superficie).toList(),
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: context.coloresNaturales.borde(
                          const Color(0xFF72B034),
                        ),
                        width: 2.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _RetratoArmario(
                              pose: poseActual,
                              traje: progreso.trajeEquipado,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          context.tr(
                                            'Armario Científico de Natu',
                                          ),
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: context.coloresNaturales
                                                .contenido(
                                                  const Color(0xFF3B2314),
                                                ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: context.coloresNaturales
                                              .superficie(Colors.white),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: context.coloresNaturales
                                                .borde(const Color(0xFFF59E0B)),
                                            width: 2,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const IconoSemilla(tamano: 16),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${progreso.semillas}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w900,
                                                color: context.coloresNaturales
                                                    .contenido(
                                                      const Color(0xFF92400E),
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _ChipSlotResumen(
                                        etiqueta: context.tr('Activos:'),
                                        valor: equipados.isEmpty
                                            ? context.tr('Al natural')
                                            : '${equipados.length} ${context.tr('equipados')}',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final (idPose, etiquetaPose) in _posesNatu)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(
                                      context.tr(etiquetaPose),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: context.coloresNaturales
                                            .contenido(
                                              poseActual == idPose
                                                  ? Colors.white
                                                  : const Color(0xFF3B2314),
                                            ),
                                      ),
                                    ),
                                    selected: poseActual == idPose,
                                    selectedColor: context.coloresNaturales
                                        .contenido(const Color(0xFF72B034)),
                                    backgroundColor: context.coloresNaturales
                                        .superficie(const Color(0xFFFDF6E2)),
                                    checkmarkColor: Colors.white,
                                    side: BorderSide(
                                      color: context.coloresNaturales.borde(
                                        poseActual == idPose
                                            ? const Color(0xFF3B2314)
                                            : const Color(0xFFB8C99D),
                                      ),
                                      width: 1.6,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) {
                                      progreso.equiparPose(idPose);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PestanasArmario(
                    indice: _pestana,
                    duracion: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    seleccionar: (i) => setState(() => _pestana = i),
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: _pestana == 0
                        ? VistaDesbloquearNatu(
                            key: const Key('vista-desbloquear-natu'),
                            progreso: progreso,
                          )
                        : VistaColeccionNatu(
                            key: const Key('vista-coleccion-natu'),
                            progreso: progreso,
                            catalogo: catalogo,
                          ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('cerrar-armario-natu'),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.coloresNaturales.superficie(
                          const Color(0xFF1B5E20),
                        ),
                        foregroundColor: context.coloresNaturales.contenido(
                          Colors.white,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        context.tr('¡Listo para explorar!'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChipSlotResumen extends StatelessWidget {
  const _ChipSlotResumen({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          Colors.white.withValues(alpha: 0.9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFF16A34A)),
          width: 1.4,
        ),
      ),
      child: Text(
        '$etiqueta $valor',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: context.coloresNaturales.contenido(const Color(0xFF14532D)),
        ),
      ),
    );
  }
}
