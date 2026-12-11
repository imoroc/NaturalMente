part of '../dibujos_natu.dart';

/// Panel interactivo de bienestar y energía corporal para «¿Me cuida o no?».
class BandejaHabitosInteractiva extends StatelessWidget {
  const BandejaHabitosInteractiva({
    required this.retoActualId,
    required this.retosIds,
    required this.retosNombres,
    required this.resueltos,
    this.onSeleccionarReto,
    super.key,
  });

  final String retoActualId;
  final List<String> retosIds;
  final List<String> retosNombres;
  final Set<String> resueltos;
  final ValueChanged<String>? onSeleccionarReto;

  (String sistema, String pistaCuerpo, IconData icono, Color color) _infoHabito(
    String id,
  ) {
    return switch (id) {
      'dormir' || 'descansar' => (
        'Descanso y recuperación',
        'Durante el sueño, el cerebro procesa información y consolida recuerdos, mientras los músculos se recuperan del esfuerzo.',
        Icons.bedtime_rounded,
        const Color(0xFF6366F1),
      ),
      'dientes' || 'manos' || 'ducha' => (
        'Higiene protectora',
        'La higiene reduce los microbios de la piel, las manos y los dientes, y ayuda a prevenir infecciones.',
        Icons.clean_hands_rounded,
        const Color(0xFF0284C7),
      ),
      'fruta' || 'agua' || 'desayuno' || 'verdura' => (
        'Nutrición e hidratación',
        'Aporta agua y nutrientes que las células utilizan para funcionar.',
        Icons.water_drop_rounded,
        const Color(0xFF16A34A),
      ),
      'jugar' || 'deporte' || 'calentar' => (
        'Movimiento activo',
        'Fortalece el corazón, los pulmones, los huesos y la coordinación.',
        Icons.directions_run_rounded,
        const Color(0xFFEA580C),
      ),
      'postura' || 'mochila' => (
        'Cuidado de la espalda',
        'Protege la columna vertebral para que no sufra sobrecargas.',
        Icons.accessibility_new_rounded,
        const Color(0xFF0D9488),
      ),
      _ => (
        'Equilibrio diario',
        'Observa si esta costumbre recarga o agota la energía de tu cuerpo.',
        Icons.favorite_rounded,
        const Color(0xFFE11D48),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (sistema, pista, icono, color) = _infoHabito(retoActualId);
    final total = retosIds.isEmpty ? 1 : retosIds.length;
    final progresoVital = (resueltos.length / total).clamp(0.12, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.coloresNaturales.borde(color.withValues(alpha: 0.35)),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                icono,
                size: 16,
                color: context.coloresNaturales.contenido(color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  '$sistema · $pista',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: context.coloresNaturales.contenido(color),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(
                    const Color(0xFFDCFCE7),
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      size: 12,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF16A34A),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Texto(
                      '${(progresoVital * 100).round()}%',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: context.coloresNaturales.contenido(
                          const Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < retosIds.length; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Builder(
                    builder: (context) {
                      final id = retosIds[i];
                      final nombre = retosNombres[i];
                      final hecho = resueltos.contains(id);
                      final activo = id == retoActualId;
                      return InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => onSeleccionarReto?.call(id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              hecho
                                  ? const Color(0xFFDCFCE7)
                                  : (activo
                                        ? color.withValues(alpha: 0.14)
                                        : Colors.white),
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                hecho
                                    ? const Color(0xFF22C55E)
                                    : (activo
                                          ? color
                                          : const Color(0xFFCBD5E1)),
                              ),
                              width: activo ? 1.8 : 1.1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hecho) ...[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 12,
                                  color: context.coloresNaturales.contenido(
                                    const Color(0xFF16A34A),
                                  ),
                                ),
                                const SizedBox(width: 3),
                              ],
                              Texto(
                                nombre,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: context.coloresNaturales.contenido(
                                    hecho
                                        ? const Color(0xFF15803D)
                                        : (activo
                                              ? color
                                              : const Color(0xFF334155)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
