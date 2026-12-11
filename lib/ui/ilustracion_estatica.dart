import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

/// Usa el WebP del grupo cuando está incluido en el paquete de recursos.
///
/// El dibujo en código ([respaldo]) solo se ve si falta el WebP o no se puede
/// abrir. Mientras se decodifica, el sitio queda vacío con el tamaño del
/// respaldo y la ilustración aparece con un fundido corto, para que no se vea
/// un dibujo y luego otro.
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
  static final _recursosCargados = Expando<Set<String>>();

  static Future<Set<String>> _recursos(AssetBundle bundle) =>
      _recursosPorBundle[bundle] ??= AssetManifest.loadFromAssetBundle(bundle)
          .then((manifest) {
            final recursos = manifest.listAssets().toSet();
            _recursosCargados[bundle] = recursos;
            return recursos;
          });

  /// Lee la lista de recursos al arrancar, para que al pintar ya se sepa si
  /// hay WebP y no haga falta esperar ni un fotograma.
  /// Si falla, las ilustraciones usan su respaldo y la app arranca igual.
  static Future<void> precargar([AssetBundle? bundle]) =>
      _recursos(bundle ?? rootBundle).then((_) {}, onError: (_) {});

  @override
  Widget build(BuildContext context) {
    final bundle = DefaultAssetBundle.of(context);
    final ruta =
        _reutilizadas['$grupo/$id'] ?? 'assets/ilustraciones/$grupo/$id.webp';
    final cargados = _recursosCargados[bundle];
    if (cargados != null) return _elegir(cargados, ruta, bundle);

    return FutureBuilder<Set<String>>(
      future: _recursos(bundle),
      builder: (context, snapshot) {
        final recursos = snapshot.data;
        if (recursos == null) {
          return snapshot.hasError ? respaldo : huecoIlustracion(respaldo);
        }
        return _elegir(recursos, ruta, bundle);
      },
    );
  }

  Widget _elegir(Set<String> recursos, String ruta, AssetBundle bundle) {
    if (!recursos.contains(ruta)) return respaldo;
    return Image.asset(
      ruta,
      bundle: bundle,
      fit: ajuste,
      color: tinte,
      colorBlendMode: BlendMode.srcATop,
      excludeFromSemantics: true,
      frameBuilder: (context, imagen, fotograma, sincrona) {
        if (fotograma == null) return huecoIlustracion(respaldo);
        final capa = sobreImagen;
        final contenido = capa == null && marco == null && fondo == null
            ? imagen
            : Stack(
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
        return sincrona ? contenido : AparecerSuave(child: contenido);
      },
      errorBuilder: (context, error, stackTrace) => respaldo,
    );
  }
}

/// Reserva el sitio con el tamaño de [respaldo] sin pintarlo mientras se
/// decodifica una ilustración, para que nada se mueva al aparecer.
Widget huecoIlustracion(Widget respaldo) =>
    Opacity(opacity: 0, child: respaldo);

/// Hace aparecer una ilustración recién decodificada con un fundido corto,
/// salvo con el movimiento reducido.
class AparecerSuave extends StatelessWidget {
  const AparecerSuave({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duracionAparicion,
      curve: Curves.easeOut,
      builder: (context, opacidad, hijo) =>
          Opacity(opacity: opacidad, child: hijo),
      child: child,
    );
  }
}
