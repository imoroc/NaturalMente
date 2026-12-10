import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Una pregunta de test con un dibujo de apoyo debajo. La pregunta y sus
/// respuestas salen primero y enteras; el dibujo usa el alto que sobra y, si
/// no cabe ni con su tamaño mínimo, es lo que queda fuera al desplazarse.
///
/// [dibujo] recibe el alto que le queda (nunca menos de [altoMinimo]) para
/// ajustarse a él.
class PreguntaPrimero extends StatelessWidget {
  const PreguntaPrimero({
    required this.pregunta,
    required this.dibujo,
    required this.altoDisponible,
    this.altoMinimo = 140,
    this.separacion = 10,
    this.controlador,
    super.key,
  });

  final Widget pregunta;
  final Widget Function(BuildContext context, double alto) dibujo;

  /// El alto de la zona donde va todo; null si la página entera se desplaza.
  final double? altoDisponible;
  final double altoMinimo;
  final double separacion;
  final ScrollController? controlador;

  @override
  Widget build(BuildContext context) {
    final alto = altoDisponible;
    if (alto == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          pregunta,
          SizedBox(height: separacion),
          dibujo(context, math.max(altoMinimo, 250)),
        ],
      );
    }
    return SingleChildScrollView(
      controller: controlador,
      child: _PreguntaYResto(
        altoDisponible: alto,
        altoMinimo: altoMinimo,
        separacion: separacion,
        children: [
          pregunta,
          LayoutBuilder(builder: (context, c) => dibujo(context, c.maxHeight)),
        ],
      ),
    );
  }
}

/// Coloca la pregunta y, debajo, el resto con el alto que deja libre.
class _PreguntaYResto extends MultiChildRenderObjectWidget {
  const _PreguntaYResto({
    required this.altoDisponible,
    required this.altoMinimo,
    required this.separacion,
    required super.children,
  });

  final double altoDisponible;
  final double altoMinimo;
  final double separacion;

  @override
  _RenderPreguntaYResto createRenderObject(BuildContext context) =>
      _RenderPreguntaYResto(altoDisponible, altoMinimo, separacion);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPreguntaYResto renderObject,
  ) {
    renderObject
      ..altoDisponible = altoDisponible
      ..altoMinimo = altoMinimo
      ..separacion = separacion;
  }
}

class _Hueco extends ContainerBoxParentData<RenderBox> {}

class _RenderPreguntaYResto extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Hueco>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Hueco> {
  _RenderPreguntaYResto(this._altoDisponible, this._altoMinimo, this._sep);

  double _altoDisponible;
  set altoDisponible(double v) {
    if (v == _altoDisponible) return;
    _altoDisponible = v;
    markNeedsLayout();
  }

  double _altoMinimo;
  set altoMinimo(double v) {
    if (v == _altoMinimo) return;
    _altoMinimo = v;
    markNeedsLayout();
  }

  double _sep;
  set separacion(double v) {
    if (v == _sep) return;
    _sep = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Hueco) child.parentData = _Hueco();
  }

  @override
  void performLayout() {
    final ancho = constraints.maxWidth;
    final pregunta = firstChild!;
    final resto = childAfter(pregunta)!;
    pregunta.layout(
      BoxConstraints.tightFor(width: ancho),
      parentUsesSize: true,
    );
    final altoPregunta = pregunta.size.height;
    final libre = math.max(_altoMinimo, _altoDisponible - altoPregunta - _sep);
    resto.layout(
      BoxConstraints(minWidth: ancho, maxWidth: ancho, maxHeight: libre),
      parentUsesSize: true,
    );
    (pregunta.parentData! as _Hueco).offset = Offset.zero;
    (resto.parentData! as _Hueco).offset = Offset(0, altoPregunta + _sep);
    size = constraints.constrain(
      Size(ancho, altoPregunta + _sep + resto.size.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
