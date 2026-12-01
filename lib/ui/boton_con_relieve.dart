import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Botón con base visible cuya superficie se hunde al pulsarla.
class BotonConRelieve extends StatefulWidget {
  const BotonConRelieve({
    required this.fondo,
    required this.borde,
    required this.onTap,
    required this.child,
    this.sombra,
    this.padding = const EdgeInsets.all(11),
    super.key,
  });

  final Color fondo;
  final Color borde;
  final Color? sombra;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Widget child;

  @override
  State<BotonConRelieve> createState() => _BotonConRelieveState();
}

class _BotonConRelieveState extends State<BotonConRelieve> {
  int? _puntero;
  Offset _origen = Offset.zero;

  void _iniciarPresion(PointerDownEvent evento) {
    if (widget.onTap == null ||
        _puntero != null ||
        evento.buttons != kPrimaryButton) {
      return;
    }
    _origen = evento.position;
    setState(() => _puntero = evento.pointer);
  }

  void _terminarPresion(PointerEvent evento) {
    if (evento.pointer == _puntero) setState(() => _puntero = null);
  }

  void _moverPuntero(PointerMoveEvent evento) {
    if ((evento.position - _origen).distanceSquared > kTouchSlop * kTouchSlop) {
      _terminarPresion(evento);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sombra = widget.sombra;
    final radio = BorderRadius.circular(sombra == null ? 20 : 24);
    final recorrido = sombra == null ? 3.0 : 4.0;
    final movimientoReducido = MediaQuery.disableAnimationsOf(context);
    final pulsado = widget.onTap != null && _puntero != null;
    final base =
        sombra ?? Color.alphaBlend(const Color(0x40000000), widget.borde);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          top: recorrido,
          child: DecoratedBox(
            decoration: BoxDecoration(color: base, borderRadius: radio),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: recorrido),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: pulsado && !movimientoReducido ? recorrido : 0),
            duration: movimientoReducido
                ? Duration.zero
                : Duration(milliseconds: pulsado ? 55 : 105),
            curve: Curves.easeOut,
            builder: (context, desplazamiento, child) => Transform.translate(
              offset: Offset(0, movimientoReducido ? 0 : desplazamiento),
              transformHitTests: false,
              child: child,
            ),
            child: Material(
              color: widget.fondo,
              shape: RoundedRectangleBorder(
                borderRadius: radio,
                side: BorderSide(
                  color: widget.borde,
                  width: sombra == null ? 1.5 : 2.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                button: true,
                enabled: widget.onTap != null,
                child: Listener(
                  onPointerDown: _iniciarPresion,
                  onPointerMove: _moverPuntero,
                  onPointerUp: _terminarPresion,
                  onPointerCancel: _terminarPresion,
                  child: InkWell(
                    onTap: widget.onTap,
                    child: Padding(
                      padding: widget.padding,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
