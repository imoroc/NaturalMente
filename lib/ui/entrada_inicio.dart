import 'package:material_ui/material_ui.dart';

/// Un solo saludo al montar la pantalla. Las zonas de toque quedan fijas.
class EntradaInicio extends StatelessWidget {
  const EntradaInicio({
    required this.child,
    this.retraso = Duration.zero,
    this.mascota = false,
    super.key,
  });

  final Widget child;
  final Duration retraso;
  final bool mascota;

  @override
  Widget build(BuildContext context) {
    final reducido = MediaQuery.disableAnimationsOf(context);
    final duracion = retraso + const Duration(milliseconds: 480);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reducido ? 1.0 : 0.0, end: 1.0),
      duration: reducido ? Duration.zero : duracion,
      curve: Interval(retraso.inMilliseconds / duracion.inMilliseconds, 1),
      child: child,
      builder: (context, t, hijo) {
        if (reducido) return hijo!;
        final resto = 1 - Curves.easeOutBack.transform(t);
        if (mascota) {
          return Transform.rotate(
            angle: -.16 * resto,
            alignment: Alignment.bottomCenter,
            child: hijo,
          );
        }
        return Opacity(
          opacity: Curves.easeOut.transform((t * 2).clamp(0, 1)),
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, 12 * resto),
            child: Transform.scale(
              alignment: AlignmentDirectional.centerStart,
              scale: 1 - .07 * resto,
              child: hijo,
            ),
          ),
        );
      },
    );
  }
}
