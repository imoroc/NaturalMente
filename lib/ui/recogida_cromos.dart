import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/luz_sobre.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Las cartas pasan por detrás de la cubierta del álbum al bajar.
class RecogidaCromos extends StatelessWidget {
  const RecogidaCromos({
    required this.cromos,
    required this.progreso,
    required this.reducido,
    required this.compacto,
    super.key,
  });

  final List<CromoDelSobre> cromos;
  final Animation<double> progreso;
  final bool reducido;
  final bool compacto;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      final ancho = medidas.maxWidth;
      final columnas = math.min(
        cromos.length,
        (ancho / 74).floor().clamp(2, 4),
      );
      const separacion = 8.0;
      final lado = math.min(
        compacto ? 65.0 : 88.0,
        (ancho - (columnas - 1) * separacion) / columnas,
      );
      final altoCarta = lado * 1.37;
      final filas = (cromos.length / columnas).ceil();
      final boca = filas * (altoCarta + separacion) + (compacto ? 20 : 32);
      final escalaAlbum = compacto ? .75 : 1.0;
      final zona = cromos.first.ficha.zona;
      final (arte, cubierta) = switch (zona) {
        'invernadero' => ('album-invernadero', const Color(0xFF436949)),
        'cuerpo' => ('album-cuerpo', const Color(0xFF794363)),
        _ => ('album-reserva', const Color(0xFF28645A)),
      };
      final tarjetas = [
        for (final cromo in cromos)
          RepaintBoundary(
            child: _CartaDeRecogida(cromo: cromo, lado: lado),
          ),
      ];

      return SizedBox(
        height: boca + (compacto ? 62 : 91),
        child: AnimatedBuilder(
          animation: progreso,
          child: RepaintBoundary(
            child: _AlbumDeRecogida(arte: arte, cubierta: cubierta),
          ),
          builder: (_, album) {
            final t = reducido ? .4 : progreso.value;
            final entrada = const Interval(
              0,
              .13,
              curve: Curves.easeOut,
            ).transform(t);
            final cierre = const Interval(
              .87,
              1,
              curve: Curves.easeInOut,
            ).transform(t);
            final albumX = ancho / 2 - 60;
            final albumY = boca + 12 * (1 - entrada);
            return Opacity(
              opacity: entrada,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: albumX + 6,
                    top: albumY + (-19 + 16 * cierre) * escalaAlbum,
                    child: Transform(
                      alignment: Alignment.topCenter,
                      transform: Matrix4.skewX(-.13 * (1 - cierre))
                        ..scaleByDouble(escalaAlbum, escalaAlbum, 1, 1),
                      child: Container(
                        width: 108,
                        height: 39,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEDC1),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: cubierta, width: 3),
                        ),
                      ),
                    ),
                  ),
                  for (var i = 0; i < tarjetas.length; i++)
                    _colocarCarta(
                      i: i,
                      t: t,
                      lado: lado,
                      alto: altoCarta,
                      ancho: ancho,
                      columnas: columnas,
                      separacion: separacion,
                      destino: Offset(ancho / 2, albumY + 8),
                      entrada: entrada,
                      tarjeta: tarjetas[i],
                    ),
                  Positioned(
                    left: albumX,
                    top: albumY,
                    child: Transform.scale(
                      alignment: Alignment.topCenter,
                      scale:
                          escalaAlbum * (1 + .045 * math.sin(math.pi * cierre)),
                      child: album,
                    ),
                  ),
                  if (cierre > 0)
                    Positioned(
                      top: boca - 20,
                      left: ancho / 2 + 38,
                      child: FadeTransition(
                        opacity: AlwaysStoppedAnimation(cierre),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 31,
                          color: Color(0xFF548954),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
    },
  );

  Widget _colocarCarta({
    required int i,
    required double t,
    required double lado,
    required double alto,
    required double ancho,
    required int columnas,
    required double separacion,
    required Offset destino,
    required double entrada,
    required Widget tarjeta,
  }) {
    final retraso = .13 * i / math.max(1, cromos.length - 1);
    final vuelo = Interval(
      .53 + retraso,
      .74 + retraso,
      curve: Curves.easeInOutCubic,
    ).transform(t);
    final fila = i ~/ columnas;
    final enFila = math.min(columnas, cromos.length - fila * columnas);
    final anchoFila = enFila * lado + (enFila - 1) * separacion;
    final desde = Offset(
      (ancho - anchoFila) / 2 + (i % columnas) * (lado + separacion) + lado / 2,
      fila * (alto + separacion) + alto / 2 + 12 * (1 - entrada),
    );
    final posicion = Offset.lerp(desde, destino, vuelo)!;
    final curva =
        math.sin(math.pi * vuelo) * ((i % columnas).isEven ? 12 : -12);
    final escala = lerpDouble(1, .27, vuelo)!;
    final visible = 1 - const Interval(.72, 1).transform(vuelo);
    return Positioned(
      left: posicion.dx + curva - lado / 2,
      top: posicion.dy - alto / 2,
      width: lado,
      height: alto,
      child: ExcludeSemantics(
        excluding: vuelo > 0,
        child: Opacity(
          opacity: visible,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                if (vuelo > 0 && vuelo < 1)
                  BoxShadow(
                    color: cromos[i].ficha.acabado.resplandor.withValues(
                      alpha: .72 * math.sin(math.pi * vuelo),
                    ),
                    blurRadius: 16,
                    offset: (desde - destino) * (.18 * vuelo),
                  ),
              ],
            ),
            child: Transform.rotate(
              angle: .18 * math.sin(math.pi * vuelo),
              child: Transform.scale(scale: escala, child: tarjeta),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartaDeRecogida extends StatelessWidget {
  const _CartaDeRecogida({required this.cromo, required this.lado});

  final CromoDelSobre cromo;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final acabado = cromo.ficha.acabado;
    return Semantics(
      label: [
        context.tr(cromo.ficha.titulo),
        context.tr(acabado.nombre),
        if (cromo.nueva) context.tr('¡Nueva!'),
      ].join(', '),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: acabado.marco,
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: acabado.acento),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4035291A),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFFFF8E8),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Column(
                  children: [
                    Expanded(
                      child: FittedBox(
                        child: IlustracionCromo(cromo.ficha, alto: lado * .63),
                      ),
                    ),
                    SizedBox(
                      height: 24,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: math.max(72, lado - 14),
                          child: Texto(
                            cromo.ficha.titulo,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.coloresNaturales.tinta,
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                      child: cromo.nueva
                          ? const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: EtiquetaCromoNuevo(),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlbumDeRecogida extends StatelessWidget {
  const _AlbumDeRecogida({required this.arte, required this.cubierta});

  final String arte;
  final Color cubierta;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: cubierta,
        border: Border.all(color: const Color(0xFFBF9E61), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x453A2819),
            blurRadius: 10,
            offset: Offset(1, 5),
          ),
        ],
      ),
      child: SizedBox(
        width: 120,
        height: 68,
        child: Row(
          children: [
            const SizedBox(
              width: 12,
              height: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0x40000000),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(9),
                  ),
                  border: Border(right: BorderSide(color: Color(0xFFBF9E61))),
                ),
              ),
            ),
            Expanded(child: Center(child: ArteCromo(arte, alto: 54))),
          ],
        ),
      ),
    ),
  );
}
