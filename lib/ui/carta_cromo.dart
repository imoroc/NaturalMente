import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

extension AparienciaCromo on AcabadoCromo {
  Color get acento => switch (this) {
    AcabadoCromo.comun => const Color(0xFF927E62),
    AcabadoCromo.especial => const Color(0xFFC58520),
    AcabadoCromo.epica => const Color(0xFF8F50C8),
    AcabadoCromo.legendaria => const Color(0xFF708E89),
  };

  List<Color> get marco => switch (this) {
    AcabadoCromo.comun => const [Color(0xFFE9DDC5), Color(0xFFD8C9AC)],
    AcabadoCromo.especial => const [
      Color(0xFFFFF4C7),
      Color(0xFFA76B27),
      Color(0xFFF7D87F),
      Color(0xFFFFF1BC),
      Color(0xFFB0813B),
      Color(0xFFEFB955),
    ],
    AcabadoCromo.epica => const [
      Color(0xFFE7CBFF),
      Color(0xFF694094),
      Color(0xFFAA76EA),
      Color(0xFFF6DEFF),
      Color(0xFF6D3DA3),
      Color(0xFFBA8DFF),
    ],
    AcabadoCromo.legendaria => const [
      Color(0xFFFFF7DA),
      Color(0xFF80BFB9),
      Color(0xFFF5BFDA),
      Color(0xFFFFFDF2),
      Color(0xFFA3E4D4),
      Color(0xFFB7AFD7),
    ],
  };

  Color get luz => switch (this) {
    AcabadoCromo.comun => const Color(0xFFEDE1CA),
    AcabadoCromo.especial => const Color(0xFFFFEAB6),
    AcabadoCromo.epica => const Color(0xFFE7CAFF),
    AcabadoCromo.legendaria => const Color(0xFFD9FFF0),
  };
}

class EtiquetaCromoNuevo extends StatelessWidget {
  const EtiquetaCromoNuevo({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFFFEEE8),
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Texto(
          '¡Nueva!',
          style: TextStyle(
            color: Color(0xFFA52726),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
      ),
    ),
  );
}

class ArteCromo extends StatelessWidget {
  const ArteCromo(
    this.nombre, {
    required this.alto,
    this.ancho,
    this.anchoDecodificado,
    super.key,
  });
  final String nombre;
  final double alto;
  final double? ancho;
  final int? anchoDecodificado;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/cromos/$nombre.webp',
    height: alto,
    width: ancho,
    cacheWidth: anchoDecodificado,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    frameBuilder: aparicionSuave,
  );
}

/// Arte propio del álbum, con respaldo para las fichas en producción.
class IlustracionCromo extends StatelessWidget {
  const IlustracionCromo(this.ficha, {required this.alto, super.key});

  final Ficha ficha;
  final double alto;

  static int _anchoDecodificado(BuildContext context, double alto) {
    final densidad = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return (alto * 1.09 * densidad).ceil().clamp(1, 460);
  }

  static Future<void> precargar(
    BuildContext context,
    Ficha ficha,
    double alto,
  ) {
    if (!ficha.arteCromo) return Future.value();
    return precacheImage(
      ResizeImage(
        AssetImage('assets/cromos/${ficha.id}.webp'),
        width: _anchoDecodificado(context, alto),
      ),
      context,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ficha.arteCromo) return IlustracionFicha(id: ficha.id, alto: alto);
    return ArteCromo(
      ficha.id,
      alto: alto,
      ancho: alto * 1.09,
      anchoDecodificado: _anchoDecodificado(context, alto),
    );
  }
}

/// Miniatura estática de la cuadrícula del álbum.
class CartaCromo extends StatelessWidget {
  const CartaCromo({required this.ficha, required this.conseguida, super.key});

  final Ficha ficha;
  final bool conseguida;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final radio = BorderRadius.circular(16);
    final acabado = conseguida ? ficha.acabado : null;
    final marco = colores.borde(acabado?.acento ?? const Color(0xFF928565));
    final papel = colores.superficie(const Color(0xFFFFF4D6));
    final estiloTitulo = TextStyle(
      fontFamily: 'NunitoInicio',
      fontWeight: FontWeight.w900,
      fontSize: 16,
      color: colores.tinta,
      height: 1.1,
    );
    final medidaTitulo = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.merge(estiloTitulo),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final altoTitulo = 2 * medidaTitulo.preferredLineHeight.ceilToDouble();
    medidaTitulo.dispose();

    return Material(
      color: papel,
      shape: RoundedRectangleBorder(
        borderRadius: radio,
        side: BorderSide(color: marco, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: papel,
          gradient: acabado == AcabadoCromo.comun
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors:
                      (acabado?.marco ??
                              const [
                                Color(0xFFFFF9E9),
                                Color(0xFFFFF4D6),
                                Color(0xFFFFE2A2),
                              ])
                          .map(colores.superficie)
                          .toList(),
                ),
          borderRadius: radio,
          border: Border.all(color: marco, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: acabado != null ? papel : null,
              border: Border.all(color: marco.withValues(alpha: .58)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 90,
                    width: double.infinity,
                    child: FittedBox(
                      child: conseguida
                          ? IlustracionCromo(ficha, alto: 90)
                          : Semantics(
                              label: context.tr('Por descubrir'),
                              child: Icon(
                                Icons.lock_rounded,
                                size: 58,
                                color: colores.tenue,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: altoTitulo,
                    child: Center(
                      child: Texto(
                        ficha.titulo,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: estiloTitulo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
