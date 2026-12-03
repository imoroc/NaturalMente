import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Una opción de [PreguntaTest]. El icono solo se usa en fila.
class OpcionTest {
  const OpcionTest({required this.id, required this.texto, this.icono});

  final String id;
  final String texto;
  final IconData? icono;
}

/// Pregunta tipo test común a todos los juegos: tarjeta con letras A, B, C.
///
/// La opción equivocada se queda en naranja con una ✗ hasta acertar, y la
/// correcta se pone en verde con un ✓. La pregunta recuerda los fallos
/// mientras sigue montada; cada pregunta distinta necesita su propia `key`.
/// [elegida] es la última opción que el juego aceptó; al volver a `null`
/// (repetir el nivel) se borran las marcas.
class PreguntaTest extends StatefulWidget {
  const PreguntaTest({
    required this.etiqueta,
    required this.enunciado,
    required this.opciones,
    required this.respuesta,
    required this.elegida,
    required this.claveOpcion,
    required this.onResponder,
    this.contexto,
    this.claveEnunciado,
    this.enFila = false,
    super.key,
  });

  /// Texto de la pastilla azul: «¡Pregunta extra!», «Pregunta final»…
  final String etiqueta;

  /// Lo que ya se ha resuelto antes de la pregunta («✓ Lugar: Desierto»).
  final String? contexto;
  final String enunciado;
  final Key? claveEnunciado;
  final List<OpcionTest> opciones;
  final String respuesta;
  final String? elegida;
  final Key Function(String id) claveOpcion;
  final ValueChanged<String> onResponder;

  /// Opciones cortas en una fila, con su icono encima.
  final bool enFila;

  @override
  State<PreguntaTest> createState() => _PreguntaTestState();
}

class _PreguntaTestState extends State<PreguntaTest> {
  final Set<String> _fallidas = {};
  String? _acertada;

  @override
  void didUpdateWidget(PreguntaTest anterior) {
    super.didUpdateWidget(anterior);
    final elegida = widget.elegida;
    if (elegida == null) {
      _fallidas.clear();
      _acertada = null;
    } else if (elegida != anterior.elegida ||
        widget.respuesta != anterior.respuesta) {
      if (elegida == widget.respuesta) {
        _acertada = elegida;
      } else {
        _fallidas.add(elegida);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final opciones = [
      for (var i = 0; i < widget.opciones.length; i++)
        _OpcionPregunta(
          key: widget.claveOpcion(widget.opciones[i].id),
          opcion: widget.opciones[i],
          letra: String.fromCharCode(65 + i),
          fallo: _fallidas.contains(widget.opciones[i].id),
          acierto: _acertada == widget.opciones[i].id,
          apagada: _acertada != null && _acertada != widget.opciones[i].id,
          enFila: widget.enFila,
          onTap: () => widget.onResponder(widget.opciones[i].id),
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: EstilosJuego.tarjeta(
        context,
        fondo: Colors.white,
        borde: const Color(0xFF38BDF8),
        sombra: const Color(0xFFBAE6FD),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colores.superficie(const Color(0xFFE0F2FE)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Texto(
                    widget.etiqueta,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: colores.contenido(const Color(0xFF0369A1)),
                    ),
                  ),
                ),
              ),
              if (widget.contexto != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Texto(
                    widget.contexto!,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colores.contenido(const Color(0xFF15803D)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Texto(
            widget.enunciado,
            key: widget.claveEnunciado,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          if (widget.enFila)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < opciones.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: opciones[i]),
                  ],
                ],
              ),
            )
          else
            for (var i = 0; i < opciones.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              opciones[i],
            ],
        ],
      ),
    );
  }
}

class _OpcionPregunta extends StatelessWidget {
  const _OpcionPregunta({
    required this.opcion,
    required this.letra,
    required this.fallo,
    required this.acierto,
    required this.apagada,
    required this.enFila,
    required this.onTap,
    super.key,
  });

  static const _gris = Color(0xFFCBD5E1);
  static const _verde = Color(0xFF16A34A);
  static const _naranja = Color(0xFFEA580C);

  final OpcionTest opcion;
  final String letra;
  final bool fallo;
  final bool acierto;
  final bool apagada;
  final bool enFila;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final marcada = fallo || acierto;
    final tono = acierto
        ? _verde
        : fallo
        ? _naranja
        : _gris;
    // El verde y el naranja se mantienen vivos también en modo oscuro.
    final borde = marcada ? tono : colores.borde(tono);
    final fondo = colores.superficie(
      acierto
          ? const Color(0xFFDCFCE7)
          : fallo
          ? const Color(0xFFFFEDD5)
          : const Color(0xFFF8FAFC),
    );
    final radio = BorderRadius.circular(16);
    final insignia = _Insignia(
      letra: letra,
      icono: enFila ? opcion.icono : null,
      fallo: fallo,
      acierto: acierto,
      borde: borde,
    );
    final texto = Texto(
      opcion.texto,
      textAlign: enFila ? TextAlign.center : null,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: colores.contenido(
          fallo ? const Color(0xFF9A3412) : const Color(0xFF1E293B),
        ),
      ),
    );
    return Semantics(
      button: true,
      value: acierto
          ? context.traducir('¡Esta es!')
          : fallo
          ? context.traducir('No es esta')
          : null,
      child: Opacity(
        opacity: apagada ? .45 : 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radio,
            boxShadow: [
              BoxShadow(
                color: colores.sombra(tono.withValues(alpha: .45)),
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: fondo,
            shape: RoundedRectangleBorder(
              borderRadius: radio,
              side: BorderSide(color: borde, width: marcada ? 3 : 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: enFila
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            insignia,
                            const SizedBox(height: 6),
                            texto,
                          ],
                        )
                      : Row(
                          children: [
                            insignia,
                            const SizedBox(width: 12),
                            Expanded(child: texto),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Insignia extends StatelessWidget {
  const _Insignia({
    required this.letra,
    required this.icono,
    required this.fallo,
    required this.acierto,
    required this.borde,
  });

  final String letra;
  final IconData? icono;
  final bool fallo;
  final bool acierto;
  final Color borde;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final relleno = acierto
        ? _OpcionPregunta._verde
        : fallo
        ? _OpcionPregunta._naranja
        : Colors.white;
    return ExcludeSemantics(
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: acierto || fallo ? relleno : colores.superficie(relleno),
          border: Border.all(color: borde, width: 2),
        ),
        child: acierto || fallo
            ? Icon(
                acierto ? Icons.check_rounded : Icons.close_rounded,
                color: Colors.white,
                size: 20,
              )
            : icono != null
            ? Icon(
                icono,
                size: 18,
                color: colores.contenido(const Color(0xFF475569)),
              )
            : Text(
                letra,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF475569)),
                ),
              ),
      ),
    );
  }
}
