import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/muestras_nivel.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// La tarjeta de un nivel en el selector de dificultad, igual en todos los
/// juegos: nombre y estrellas, curso, recomendación, dos dibujos de lo que
/// tiene ese nivel junto a su resumen, los cromos que da y si ya se superó.
class TarjetaNivel extends StatelessWidget {
  const TarjetaNivel({
    required this.actividadId,
    required this.nivelId,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.estrellas,
    required this.hecho,
    required this.muestras,
    required this.onTap,
    this.titulo,
    super.key,
  });

  final String actividadId;
  final String nivelId;
  final String nombre;
  final String curso;
  final String resumen;

  /// Un título propio del nivel, en negrita encima del resumen.
  final String? titulo;

  /// 1 en Fácil, 2 en Medio y 3 en Difícil.
  final int estrellas;
  final bool hecho;

  /// Dibujos pequeños (unos 38 px) de algo propio de este nivel.
  final List<Widget> muestras;
  final VoidCallback onTap;

  /// Tamaño de referencia de cada muestra.
  static const ladoMuestra = 38.0;

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final titulos = {for (final f in alcance.catalogo.fichas) f.id: f.titulo};
    final colores = context.coloresNaturales;
    return TarjetaJuego(
      claveAccion: Key('nivel-$nivelId'),
      borde: colores.borde(
        hecho ? EstilosJuego.acierto : const Color(0xFF4ADE80),
      ),
      sombra: colores.sombra(
        hecho ? const Color(0xFF239E56) : const Color(0xFF15803D),
      ),
      radio: 20,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Texto(
                    nombre,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                for (var s = 0; s < estrellas; s++)
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: colores.contenido(
                      hecho ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                    ),
                  ),
              ],
            ),
            Texto(
              'Pensado para $curso',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            EtiquetaRecomendado(nivelId: nivelId),
            const SizedBox(height: 8),
            MuestrasYResumen(
              muestras: [
                for (final m in muestras)
                  SizedBox.square(
                    dimension: ladoMuestra,
                    child: FittedBox(child: m),
                  ),
              ],
              resumen: titulo == null
                  ? Texto(resumen)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          titulo!,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Texto(resumen),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final fichaId in Progreso.fichasDeNivel(
                  actividadId,
                  nivelId,
                ))
                  ChipCromoNivel(
                    titulo: titulos[fichaId] ?? fichaId,
                    conseguido: progreso.fichaDesbloqueada(fichaId),
                  ),
              ],
            ),
            if (hecho) ...[
              const SizedBox(height: 6),
              Texto(
                '✓ Nivel superado',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF15803D)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// El cromo que da un nivel: dorado si ya se tiene y con candado si no.
class ChipCromoNivel extends StatelessWidget {
  const ChipCromoNivel({
    required this.titulo,
    required this.conseguido,
    super.key,
  });

  final String titulo;
  final bool conseguido;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colores.superficie(
          conseguido ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colores.borde(
            conseguido ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            conseguido
                ? Icons.auto_stories_rounded
                : Icons.lock_outline_rounded,
            size: 13,
            color: colores.contenido(
              conseguido ? const Color(0xFFB45309) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Texto(
              'Cromo: $titulo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: colores.contenido(
                  conseguido
                      ? const Color(0xFF92400E)
                      : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El nombre de la dificultad de un nivel: «Fácil», «Medio» o «Difícil».
String nombreDificultad(String nivelId) => switch (nivelId) {
  'facil' => 'Fácil',
  'medio' => 'Medio',
  'dificil' => 'Difícil',
  _ => nivelId,
};

/// El título propio de un nivel, o null si su nombre es solo la dificultad.
/// Las tarjetas ponen siempre la dificultad arriba y este título en negrita
/// junto al resumen.
String? tituloPropioNivel(String nivelId, String nombre) =>
    nombre == nombreDificultad(nivelId) ? null : nombre;
