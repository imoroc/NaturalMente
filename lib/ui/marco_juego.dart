import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/centro_ajustable.dart';

/// Reparte la pantalla de un juego en tres franjas: arriba lo que se pregunta,
/// abajo lo que dice Natu (y la pregunta de test, si la hay) y en medio el
/// juego. Arriba y abajo se quedan siempre a la vista; si el juego no cabe,
/// solo se desplaza la franja del medio.
///
/// [centro] recibe el ancho y el alto de esa franja para que los dibujos se
/// ajusten al hueco. Si aun así no cabe, se encoge un poco (ver
/// [CentroAjustable] y escalaMinimaCentro) y solo entonces se desplaza. Con muy poca
/// altura (el móvil en horizontal) se desplaza la página entera y el alto
/// llega como null.
class MarcoJuego extends StatelessWidget {
  const MarcoJuego({
    required this.arriba,
    required this.centro,
    required this.abajo,
    this.claveDesplazamiento,
    this.controlador,
    this.anchoMaximo = 780,
    this.ajustarCentro = true,
    super.key,
  });

  final List<Widget> arriba;
  final Widget Function(BuildContext context, double ancho, double? alto)
  centro;
  final List<Widget> abajo;

  /// Cambiarla (por ejemplo, al cambiar de nivel) vuelve el centro arriba.
  final Key? claveDesplazamiento;

  /// Para mover el desplazamiento desde el juego (por ejemplo, volver arriba).
  final ScrollController? controlador;
  final double anchoMaximo;

  /// Si el centro se encoge para caber. Desactívalo en los juegos cuyo dibujo
  /// ya llena el hueco a propósito y dejan debajo una lista para desplazar.
  final bool ajustarCentro;

  /// Por debajo de este alto se desplaza la página entera.
  static const alturaMinima = 460.0;

  /// Lo más que pueden ocupar las franjas fijas, en proporción al total.
  static const proporcionArriba = .4;
  static const proporcionAbajo = .45;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final ancho = math.min(c.maxWidth - 32, anchoMaximo);
        Widget columna(List<Widget> hijos) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: hijos,
        );
        Widget limitar(Widget hijo) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: anchoMaximo),
            child: hijo,
          ),
        );

        // Con el texto muy ampliado en una pantalla baja, las franjas fijas
        // no dejarían sitio al juego: se desplaza todo.
        final textoGrande =
            MediaQuery.textScalerOf(context).scale(10) > 13 &&
            c.maxHeight < 700;
        if (c.maxHeight < alturaMinima || textoGrande) {
          return SingleChildScrollView(
            key: claveDesplazamiento,
            controller: controlador,
            padding: const EdgeInsets.all(16),
            child: limitar(
              columna([...arriba, centro(context, ancho, null), ...abajo]),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: limitar(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: (c.maxHeight - 20) * proporcionArriba,
                  ),
                  child: SingleChildScrollView(child: columna(arriba)),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, r) => SingleChildScrollView(
                      key: claveDesplazamiento,
                      controller: controlador,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      // Si no cabe, el centro se encoge un poco (hasta
                      // escalaMinimaCentro) antes de tener que desplazarse.
                      child: ajustarCentro
                          ? CentroAjustable(
                              altoDisponible: r.maxHeight - 16,
                              builder: centro,
                            )
                          : centro(context, ancho, r.maxHeight - 16),
                    ),
                  ),
                ),
                if (abajo.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: (c.maxHeight - 20) * proporcionAbajo,
                    ),
                    child: SingleChildScrollView(child: columna(abajo)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
