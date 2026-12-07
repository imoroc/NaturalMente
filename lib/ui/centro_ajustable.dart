import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Cuánto se puede encoger el centro de un juego para que quepa en la
/// pantalla. Es el único sitio donde se ajusta: con 1 nunca se encoge; con
/// 0.8, hasta un 80 %. Por debajo de 0.8 los botones quedarían pequeños para
/// tocarlos con el dedo.
const escalaMinimaCentro = 0.8;

/// El centro de un juego, ajustado al alto que tiene.
///
/// Primero se construye a tamaño normal. Si no cabe en [altoDisponible], se
/// vuelve a construir como si hubiera más sitio (ancho y alto divididos por
/// la escala) y se dibuja encogido, de modo que todo se ve más pequeño pero
/// entero. Si ni con [escalaMinima] cabe, lo que sobra se desplaza.
///
/// [builder] recibe el ancho y el alto «de diseño» (ya divididos por la
/// escala), igual que si la pantalla fuera más grande.
class CentroAjustable extends StatelessWidget {
  CentroAjustable({
    required this.altoDisponible,
    required this.builder,
    this.escalaMinima = escalaMinimaCentro,
    super.key,
  });

  final double altoDisponible;
  final double escalaMinima;
  final Widget Function(BuildContext context, double ancho, double alto)
  builder;

  /// El alto de diseño de la pasada en curso; lo fija el render antes de
  /// cada pasada.
  final _medida = _Medida();

  @override
  Widget build(BuildContext context) => _Ajuste(
    altoDisponible: altoDisponible,
    escalaMinima: escalaMinima,
    medida: _medida,
    child: LayoutBuilder(
      builder: (context, c) => builder(context, c.maxWidth, _medida.alto),
    ),
  );
}

class _Medida {
  double alto = 0;
}

class _Ajuste extends SingleChildRenderObjectWidget {
  const _Ajuste({
    required this.altoDisponible,
    required this.escalaMinima,
    required this.medida,
    required super.child,
  });

  final double altoDisponible;
  final double escalaMinima;
  final _Medida medida;

  @override
  _RenderAjuste createRenderObject(BuildContext context) =>
      _RenderAjuste(altoDisponible, escalaMinima, medida);

  @override
  void updateRenderObject(BuildContext context, _RenderAjuste renderObject) {
    renderObject
      ..altoDisponible = altoDisponible
      ..escalaMinima = escalaMinima
      ..medida = medida;
  }
}

class _RenderAjuste extends RenderProxyBox {
  _RenderAjuste(this._alto, this._minima, this.medida);

  _Medida medida;
  double _escala = 1;

  /// El ancho y el alto con los que se calculó [_escala]: si cambian, se
  /// vuelve a empezar desde el tamaño normal.
  Size? _referencia;

  double _alto;
  set altoDisponible(double v) {
    if (v == _alto) return;
    _alto = v;
    markNeedsLayout();
  }

  double _minima;
  set escalaMinima(double v) {
    if (v == _minima) return;
    _minima = v;
    markNeedsLayout();
  }

  /// Construye y mide el centro a [escala]; devuelve el alto que ocupa ya
  /// encogido.
  double _medir(double ancho, double escala) {
    medida.alto = _alto / escala;
    final hijo = child!;
    hijo.layout(
      BoxConstraints.tightFor(width: ancho / escala),
      parentUsesSize: true,
    );
    return hijo.size.height * escala;
  }

  @override
  void performLayout() {
    final ancho = constraints.maxWidth;
    final hijo = child;
    if (hijo == null) {
      size = constraints.smallest;
      return;
    }
    final referencia = Size(ancho, _alto);
    if (referencia != _referencia) {
      _referencia = referencia;
      _escala = 1;
    }
    var ocupa = _medir(ancho, _escala);
    // Una sola corrección: hacia abajo si no cabe; hacia arriba si sobra
    // mucho sitio (por ejemplo, al pasar a una fase más corta).
    final deseada = (_escala * _alto / math.max(ocupa, 1)).clamp(_minima, 1.0);
    final corrige = ocupa > _alto + .5
        ? deseada < _escala - .005
        : _escala < 1 && ocupa < _alto * .9;
    if (corrige) {
      _escala = deseada;
      ocupa = _medir(ancho, _escala);
    }
    size = constraints.constrain(Size(ancho, ocupa));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final hijo = child;
    if (hijo == null) return;
    if (_escala == 1) {
      context.paintChild(hijo, offset);
      return;
    }
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.diagonal3Values(_escala, _escala, 1),
      (context, offset) => context.paintChild(hijo, offset),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.scaleByDouble(_escala, _escala, 1, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final hijo = child;
    if (hijo == null) return false;
    return result.addWithPaintTransform(
      transform: Matrix4.diagonal3Values(_escala, _escala, 1),
      position: position,
      hitTest: (result, position) => hijo.hitTest(result, position: position),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width / _escala) ?? 0) * _escala;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width / _escala) ?? 0) * _escala;
}
