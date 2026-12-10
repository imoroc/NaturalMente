import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/cromos_zona.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Sobre de la Enciclopedia de Natu en la tienda del armario: trae un cromo
/// que aún no se tiene y solo se puede comprar uno por semana.
class TarjetaSobreEnciclopedia extends StatefulWidget {
  const TarjetaSobreEnciclopedia({super.key});

  @override
  State<TarjetaSobreEnciclopedia> createState() =>
      _TarjetaSobreEnciclopediaState();
}

class _TarjetaSobreEnciclopediaState extends State<TarjetaSobreEnciclopedia> {
  bool _ocupado = false;

  Future<void> _comprar() async {
    if (_ocupado) return;
    const precio = Progreso.precioSobreEnciclopedia;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Texto('Sobre de la Enciclopedia'),
        content: const Texto(
          '¿Quieres comprarlo por $precio semillas? Solo puedes comprar uno por semana.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Texto('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar-sobre-enciclopedia'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Texto('Comprar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      await abrirSobreDeEnciclopedia(context, comprado: true);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.maybeOf(context);
    final fichas = alcance?.catalogo.enciclopedia ?? const [];
    if (alcance == null || fichas.isEmpty) return const SizedBox.shrink();
    final progreso = alcance.progreso;
    final colores = context.coloresNaturales;
    const precio = Progreso.precioSobreEnciclopedia;
    final completa = fichas.every((f) => progreso.fichaDesbloqueada(f.id));
    final comprado = progreso.sobreEnciclopediaCompradoEstaSemana();
    final semillas = progreso.semillas;
    final aviso = completa
        ? 'Ya tienes todos los cromos de la Enciclopedia.'
        : comprado
        ? 'Ya lo has comprado esta semana. Vuelve el lunes a por otro.'
        : semillas < precio
        ? context
              .tr('Te faltan {0} semillas.')
              .replaceFirst('{0}', '${precio - semillas}')
        : null;
    return Container(
      key: const Key('tienda-sobre-enciclopedia'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.contorno, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 44,
                color: colores.contenido(const Color(0xFF5B21B6)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      'Sobre de la Enciclopedia',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: colores.tinta,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Texto(
                      'Trae un cromo de la Enciclopedia de Natu que aún no tienes. Se vende uno por semana.',
                      style: TextStyle(fontSize: 12, color: colores.tenue),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('comprar-sobre-enciclopedia'),
            onPressed: aviso == null && !_ocupado ? _comprar : null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5B21B6),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.tr('Comprar sobre'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 8),
                const IconoSemilla(tamano: 16),
                const SizedBox(width: 4),
                const Text(
                  '$precio',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
          ),
          if (aviso != null) ...[
            const SizedBox(height: 6),
            Texto(
              aviso,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colores.pista,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
