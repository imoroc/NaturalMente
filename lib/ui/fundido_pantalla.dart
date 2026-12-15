import 'package:material_ui/material_ui.dart';

/// El elemento compartido queda visible mientras el fondo separa ambas
/// pantallas, evitando superponer sus textos durante el viaje.
class FundidoPantalla extends StatelessWidget {
  const FundidoPantalla({
    required this.animacion,
    required this.fondo,
    required this.child,
    super.key,
  });

  final Animation<double> animacion;
  final Color fondo;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animacion.drive(
      CurveTween(curve: const Interval(0, .35, curve: Curves.easeOut)),
    ),
    child: ColoredBox(
      color: fondo,
      child: FadeTransition(
        opacity: animacion.drive(
          CurveTween(curve: const Interval(.35, 1, curve: Curves.easeInOut)),
        ),
        child: child,
      ),
    ),
  );
}
