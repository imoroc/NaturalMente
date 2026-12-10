import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Usa el WebP del grupo cuando está incluido en el paquete de recursos.
/// El pintor cubre los dibujos pendientes y el tiempo de decodificación.
class IlustracionEstatica extends StatelessWidget {
  const IlustracionEstatica({
    required this.grupo,
    required this.id,
    required this.respaldo,
    this.tinte,
    this.marco,
    this.fondo,
    this.sobreImagen,
    this.ajuste = BoxFit.fill,
    super.key,
  });

  factory IlustracionEstatica.pintada({
    required String grupo,
    required String id,
    required CustomPainter pintor,
    CustomPainter? capa,
    CustomPainter? fondo,
    Rect? marco,
    BoxFit ajuste = BoxFit.contain,
  }) => IlustracionEstatica(
    grupo: grupo,
    id: id,
    respaldo: CustomPaint(painter: pintor),
    sobreImagen: capa == null ? null : CustomPaint(painter: capa),
    fondo: fondo == null ? null : CustomPaint(painter: fondo),
    marco: marco,
    ajuste: ajuste,
  );

  final String grupo;
  final String id;
  final Widget respaldo;
  final Color? tinte;
  final Rect? marco;
  final Widget? fondo;
  final Widget? sobreImagen;
  final BoxFit ajuste;

  /// Piezas que no tienen WebP propio porque otro ya dibuja lo mismo.
  static const _reutilizadas = {
    'nacimiento/saltamontes':
        'assets/ilustraciones/retos/saltamontes-prado.webp',
    'retos/trigo-espiga': 'assets/cromos/trigo.webp',
    'plato/plato-aceite': 'assets/ilustraciones/retos/aceituna-aceite.webp',
  };

  static final _recursosPorBundle = Expando<Future<Set<String>>>();

  @override
  Widget build(BuildContext context) {
    final bundle = DefaultAssetBundle.of(context);
    final recursos = _recursosPorBundle[bundle] ??=
        AssetManifest.loadFromAssetBundle(bundle)
            .then((manifest) => manifest.listAssets().toSet());
    final ruta =
        _reutilizadas['$grupo/$id'] ?? 'assets/ilustraciones/$grupo/$id.webp';

    return FutureBuilder<Set<String>>(
      future: recursos,
      builder: (context, snapshot) {
        if (snapshot.data?.contains(ruta) != true) return respaldo;

        return Image.asset(
          ruta,
          bundle: bundle,
          fit: ajuste,
          color: tinte,
          colorBlendMode: BlendMode.srcATop,
          excludeFromSemantics: true,
          frameBuilder: (context, imagen, fotograma, _) {
            if (fotograma == null) return respaldo;
            final capa = sobreImagen;
            if (capa == null && marco == null && fondo == null) return imagen;
            return Stack(
              fit: StackFit.expand,
              children: [
                ?fondo,
                if (marco case final rect?)
                  Positioned.fromRect(rect: rect, child: imagen)
                else
                  imagen,
                if (capa != null) IgnorePointer(child: capa),
              ],
            );
          },
          errorBuilder: (context, error, stackTrace) => respaldo,
        );
      },
    );
  }
}
