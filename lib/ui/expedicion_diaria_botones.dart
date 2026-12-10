part of 'expedicion_diaria.dart';

class _BotonOpcionExpedicion extends StatelessWidget {
  const _BotonOpcionExpedicion({
    required this.texto,
    required this.seleccionada,
    required this.esCorrecta,
    required this.mostrarResultado,
    required this.alPulsar,
    this.numeroOrden,
    this.iconoBase,
    this.centrado = false,
    super.key,
  });

  final String texto;
  final bool seleccionada;
  final bool esCorrecta;
  final bool mostrarResultado;
  final VoidCallback alPulsar;

  /// Posición ya colocada en un reto de ordenar (1, 2, 3…).
  final int? numeroOrden;
  final IconData? iconoBase;
  final bool centrado;

  @override
  Widget build(BuildContext context) {
    Color fondo = Colors.white;
    Color borde = const Color(0xFFCBD5E1);
    Color textoColor = const Color(0xFF1E293B);
    IconData icono = iconoBase ?? Icons.circle_outlined;

    if (mostrarResultado) {
      if (esCorrecta) {
        fondo = const Color(0xFFECFDF5);
        borde = const Color(0xFF10B981);
        textoColor = const Color(0xFF065F46);
        icono = Icons.check_circle_rounded;
      } else if (seleccionada) {
        fondo = const Color(0xFFFFFBEB);
        borde = const Color(0xFFF59E0B);
        textoColor = const Color(0xFF92400E);
        icono = Icons.lightbulb_outline_rounded;
      }
    }

    return Material(
      color: context.coloresNaturales.superficie(fondo),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: alPulsar,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: context.coloresNaturales.borde(borde),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: context.coloresNaturales.sombra(
                  borde.withValues(alpha: 0.25),
                ),
                offset: const Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: centrado
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              if (numeroOrden != null)
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.contenido(textoColor),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$numeroOrden',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: context.coloresNaturales.superficie(fondo),
                    ),
                  ),
                )
              else
                Icon(
                  icono,
                  color: context.coloresNaturales.contenido(textoColor),
                  size: 22,
                ),
              const SizedBox(width: 12),
              Flexible(
                fit: centrado ? FlexFit.loose : FlexFit.tight,
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.coloresNaturales.contenido(textoColor),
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

class _TarjetaTemaDelDia extends StatelessWidget {
  const _TarjetaTemaDelDia({required this.tema});

  final TemaDelDia tema;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = colores.contenido(tema.color);
    return Container(
      key: const Key('tema-del-dia'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.superficie(tema.fondo),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colores.borde(tema.color), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: colores.sombra(tema.color.withValues(alpha: 0.25)),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colores.superficie(Colors.white),
              shape: BoxShape.circle,
              border: Border.all(color: colores.borde(tema.color), width: 2),
            ),
            child: Icon(tema.icono, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Tema de hoy').toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(tema.titulo),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.tr(tema.descripcion)} '
                  '${context.tr('Cinco retos cada día. El último es una pregunta sorpresa.')}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: colores.contenido(const Color(0xFF475569)),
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

class _ChipTema extends StatelessWidget {
  const _ChipTema({required this.tema});

  final TemaDelDia tema;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = colores.contenido(tema.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(tema.fondo),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.borde(tema.color), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tema.icono, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              context.tr(tema.titulo),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaTipoReto extends StatelessWidget {
  const _EtiquetaTipoReto({required this.tipo});

  final FormatoRetoDiario tipo;

  @override
  Widget build(BuildContext context) {
    final (texto, icono, base) = switch (tipo) {
      FormatoRetoDiario.test => (
        'Pregunta',
        Icons.quiz_rounded,
        const Color(0xFF0369A1),
      ),
      FormatoRetoDiario.verdaderoFalso => (
        'Verdadero o falso',
        Icons.rule_rounded,
        const Color(0xFF0F766E),
      ),
      FormatoRetoDiario.intruso => (
        '¿Cuál es el intruso?',
        Icons.search_rounded,
        const Color(0xFF7C3AED),
      ),
      FormatoRetoDiario.ordenar => (
        'Ordena los pasos',
        Icons.format_list_numbered_rounded,
        const Color(0xFFB45309),
      ),
      FormatoRetoDiario.adivinanza => (
        'Adivinanza',
        Icons.psychology_alt_rounded,
        const Color(0xFFBE185D),
      ),
      FormatoRetoDiario.completa => (
        'Completa la frase',
        Icons.edit_note_rounded,
        const Color(0xFF4D7C0F),
      ),
    };
    final colores = context.coloresNaturales;
    final color = colores.contenido(base);
    return Container(
      key: Key('tipo-reto-${tipo.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colores.superficie(base.withValues(alpha: 0.10)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.borde(base), width: 1.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.tr(texto),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaSorpresa extends StatelessWidget {
  const _EtiquetaSorpresa({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = colores.contenido(const Color(0xFFA16207));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFEF9C3)),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colores.borde(const Color(0xFFEAB308)),
          width: 1.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 17, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${context.tr('Pregunta sorpresa')} · '
              '${context.tr('¡Semillas dobles si aciertas a la primera!')}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvisoSorpresa extends StatelessWidget {
  const _AvisoSorpresa({
    required this.texto,
    required this.semillas,
    super.key,
  });

  final String texto;
  final int semillas;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = colores.contenido(const Color(0xFFA16207));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFEF9C3)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colores.borde(const Color(0xFFEAB308)),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 20, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.tr(texto),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const IconoSemilla(tamano: 16),
          const SizedBox(width: 3),
          Text(
            '+$semillas',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
