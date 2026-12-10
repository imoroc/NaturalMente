import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos_oscuras.dart';

// Las partes animadas de «El laboratorio de la luz»: la regadera del cuarto,
// con gotas que caen por su peso, y la elodea, que suelta burbujas más o
// menos deprisa según lo cerca que esté la lámpara.

class _Gota {
  _Gota(this.p, this.v);

  Offset p;
  Offset v;
}

/// La regadera del cuarto de Fácil. Se coge con el dedo y, al ponerla sobre
/// una maceta, se inclina y suelta gotas que caen. Cuando la mano la suelta,
/// vuelve a su balda. Con un toque se elige, para regar tocando una maceta.
///
/// Va encima del cuarto y usa sus mismas coordenadas (100 × 75).
class RegaderaCuarto extends StatefulWidget {
  const RegaderaCuarto({
    required this.escala,
    required this.macetas,
    required this.alMojar,
    required this.alTocar,
    this.elegida = false,
    this.activa = true,
    super.key,
  });

  /// Píxeles por cada unidad del lienzo.
  final double escala;

  /// Dónde está la base de cada maceta, en el lienzo.
  final Map<String, Offset> macetas;

  /// A [maceta] le ha llegado agua: [cantidad] es la parte de un riego
  /// completo (1).
  final void Function(String maceta, double cantidad) alMojar;

  final VoidCallback alTocar;
  final bool elegida;
  final bool activa;

  @override
  State<RegaderaCuarto> createState() => _RegaderaCuartoState();
}

class _RegaderaCuartoState extends State<RegaderaCuarto>
    with SingleTickerProviderStateMixin {
  static const _casa = Offset(50, 29.5);
  static const _inclinada = -.8;
  static const _gravedad = 160.0;

  /// Cuántas gotas hacen falta para regar bien una maceta.
  static const _gotasPorRiego = 24;

  late final _reloj = createTicker(_paso);
  Duration _antes = Duration.zero;
  Offset _pos = _casa;
  double _angulo = 0;
  bool _cogida = false;
  double _hastaGota = 0;
  final _gotas = <_Gota>[];
  final _salpicaduras = <(Offset, double)>[];
  final _azar = math.Random(7);

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  static Offset _girar(Offset o, double a) => Offset(
    o.dx * math.cos(a) - o.dy * math.sin(a),
    o.dx * math.sin(a) + o.dy * math.cos(a),
  );

  Offset _boca(double angulo) => _pos + _girar(bocaRegadera, angulo);

  /// La maceta que quedaría debajo de la boca al inclinar la regadera.
  String? get _debajo {
    final boca = _boca(_inclinada);
    for (final MapEntry(:key, :value) in widget.macetas.entries) {
      final borde = value.dy - 3;
      if ((boca.dx - value.dx).abs() < 7 &&
          boca.dy < borde &&
          boca.dy > borde - 30) {
        return key;
      }
    }
    return null;
  }

  void _arrancar() {
    if (_reloj.isActive) return;
    _antes = Duration.zero;
    _reloj.start();
  }

  /// Dónde choca una gota que va de [antes] a [ahora]: la tierra de una
  /// maceta, el alféizar o el suelo.
  (String?, Offset)? _choque(Offset antes, Offset ahora) {
    for (final MapEntry(:key, :value) in widget.macetas.entries) {
      final borde = value.dy - 3;
      if ((ahora.dx - value.dx).abs() < 6 &&
          antes.dy < borde &&
          ahora.dy >= borde) {
        return (key, Offset(ahora.dx, borde));
      }
    }
    if (ahora.dx > 2 && ahora.dx < 42 && antes.dy < 46 && ahora.dy >= 46) {
      return (null, Offset(ahora.dx, 46));
    }
    if (ahora.dy >= 69) return (null, Offset(ahora.dx, 69));
    return null;
  }

  void _paso(Duration ahora) {
    final dt = _antes == Duration.zero
        ? 1 / 60
        : math.min(.05, (ahora - _antes).inMicroseconds / 1e6);
    _antes = ahora;
    final rapido = MediaQuery.disableAnimationsOf(context);
    final debajo = _cogida ? _debajo : null;
    final objetivo = debajo != null ? _inclinada : 0.0;
    _angulo = rapido
        ? objetivo
        : _angulo + (objetivo - _angulo) * math.min(1, dt * 9);
    if (!_cogida) {
      _pos = rapido ? _casa : Offset.lerp(_pos, _casa, math.min(1, dt * 10))!;
    }
    if (rapido) {
      // Sin animaciones, la maceta se moja de golpe.
      if (debajo != null) widget.alMojar(debajo, 1);
    } else if (_angulo < -.5) {
      _hastaGota -= dt;
      while (_hastaGota <= 0) {
        _hastaGota += .03;
        _gotas.add(
          _Gota(
            _boca(_angulo) + Offset((_azar.nextDouble() - .5) * 1.6, 0),
            Offset(-3 + (_azar.nextDouble() - .5) * 5, 4),
          ),
        );
      }
    }
    for (final g in [..._gotas]) {
      final antes = g.p;
      g.v += Offset(0, _gravedad * dt);
      g.p += g.v * dt;
      final choque = _choque(antes, g.p);
      if (choque == null) continue;
      _gotas.remove(g);
      _salpicaduras.add((choque.$2, 0));
      if (choque.$1 case final maceta?) {
        widget.alMojar(maceta, 1 / _gotasPorRiego);
      }
    }
    for (var i = _salpicaduras.length - 1; i >= 0; i--) {
      final (p, t) = _salpicaduras[i];
      final nuevo = t + dt / .35;
      if (nuevo >= 1) {
        _salpicaduras.removeAt(i);
      } else {
        _salpicaduras[i] = (p, nuevo);
      }
    }
    final quieta =
        !_cogida &&
        (_pos - _casa).distance < .05 &&
        _angulo.abs() < .01 &&
        _gotas.isEmpty &&
        _salpicaduras.isEmpty;
    if (quieta) {
      _pos = _casa;
      _angulo = 0;
      _reloj.stop();
    }
    setState(() {});
  }

  void _coger() {
    if (!widget.activa) return;
    _cogida = true;
    _arrancar();
  }

  void _mover(Offset delta) {
    if (!_cogida) return;
    final p = _pos + delta / widget.escala;
    _pos = Offset(p.dx.clamp(8, 98), p.dy.clamp(6, 66));
  }

  void _soltar() {
    _cogida = false;
    _arrancar();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.escala;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: PintorRiego(
                  regadera: _pos,
                  angulo: _angulo,
                  gotas: [for (final g in _gotas) g.p],
                  salpicaduras: _salpicaduras,
                  elegida: widget.elegida,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: (_pos.dx - 11) * s,
          top: (_pos.dy - 10) * s,
          width: 22 * s,
          height: 18 * s,
          child: Semantics(
            button: true,
            selected: widget.elegida,
            label: context.traducir('Regadera'),
            child: GestureDetector(
              key: const Key('regadera'),
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onTap: widget.activa ? widget.alTocar : null,
              onPanStart: (_) => _coger(),
              onPanUpdate: (d) => _mover(d.delta),
              onPanEnd: (_) => _soltar(),
              onPanCancel: _soltar,
            ),
          ),
        ),
      ],
    );
  }
}

/// La elodea en su vaso, con la lámpara a [distancia] centímetros. Suelta
/// [porMinuto] burbujas por minuto, que suben hasta la superficie. Si hay
/// [alMover], la lámpara se arrastra con el dedo hasta una de [distancias].
class ElodeaViva extends StatefulWidget {
  const ElodeaViva({
    required this.distancia,
    required this.porMinuto,
    this.encendida = true,
    this.distancias = const [],
    this.alMover,
    super.key,
  });

  final int distancia;
  final int porMinuto;
  final bool encendida;
  final List<int> distancias;
  final ValueChanged<int>? alMover;

  @override
  State<ElodeaViva> createState() => _ElodeaVivaState();
}

class _ElodeaVivaState extends State<ElodeaViva>
    with SingleTickerProviderStateMixin {
  /// Unidades del lienzo que sube una burbuja cada segundo.
  static const _subida = 14.0;

  late final _reloj = createTicker(_paso);
  Duration _antes = Duration.zero;
  double _hastaBurbuja = 0;
  final _burbujas = <Offset>[];
  final _azar = math.Random(5);

  /// En las pruebas no se anima sin fin, para que la pantalla pueda quedarse
  /// quieta.
  bool get _animarSinFin => WidgetsBinding.instance is WidgetsFlutterBinding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animar = _animarSinFin && !MediaQuery.disableAnimationsOf(context);
    if (animar && !_reloj.isActive) {
      _antes = Duration.zero;
      _reloj.start();
    } else if (!animar && _reloj.isActive) {
      _reloj.stop();
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  void _paso(Duration ahora) {
    final dt = _antes == Duration.zero
        ? 1 / 60
        : math.min(.05, (ahora - _antes).inMicroseconds / 1e6);
    _antes = ahora;
    if (widget.encendida && widget.porMinuto > 0) {
      // Más deprisa que en la realidad, para que se note en pocos segundos.
      final cada = 3 / widget.porMinuto;
      _hastaBurbuja -= dt;
      while (_hastaBurbuja <= 0) {
        _hastaBurbuja += cada * (.7 + _azar.nextDouble() * .6);
        _burbujas.add(
          Offset(
            79 + (_azar.nextDouble() - .5) * 8,
            30 + _azar.nextDouble() * 16,
          ),
        );
      }
    }
    for (var i = _burbujas.length - 1; i >= 0; i--) {
      final b = _burbujas[i];
      final y = b.dy - _subida * dt;
      if (y < 19.5) {
        _burbujas.removeAt(i);
      } else {
        _burbujas[i] = Offset(b.dx + math.sin(y) * .05, y);
      }
    }
    setState(() {});
  }

  void _arrastrar(Offset local, double ancho) {
    final alMover = widget.alMover;
    if (alMover == null || widget.distancias.isEmpty) return;
    final cm = PintorElodea.distanciaEn(local.dx / ancho * 100);
    final cercana = widget.distancias.reduce(
      (a, b) => (a - cm).abs() <= (b - cm).abs() ? a : b,
    );
    if (cercana != widget.distancia) alMover(cercana);
  }

  PintorElodea _pintor(bool animada, {CapaElodea capa = CapaElodea.completa}) =>
      PintorElodea(
        distancia: widget.distancia,
        encendida: widget.encendida,
        fase: .4,
        cuantas: (widget.porMinuto / 2).round(),
        burbujas: animada ? [..._burbujas] : null,
        capa: capa,
      );

  @override
  Widget build(BuildContext context) {
    final animada = _reloj.isActive;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1 / .6,
        child: LayoutBuilder(
          builder: (context, c) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: widget.alMover == null
                ? null
                : (d) => _arrastrar(d.localPosition, c.maxWidth),
            onHorizontalDragUpdate: widget.alMover == null
                ? null
                : (d) => _arrastrar(d.localPosition, c.maxWidth),
            child: ExcludeSemantics(
              child: SizedBox.expand(
                child: IlustracionEstatica.pintada(
                  grupo: 'luz',
                  id: 'elodea',
                  ajuste: BoxFit.fill,
                  marco: Rect.fromLTWH(
                    c.maxWidth * .66,
                    c.maxHeight * 14 / 60,
                    c.maxWidth * .26,
                    c.maxHeight * 38 / 60,
                  ),
                  pintor: _pintor(animada),
                  fondo: _pintor(animada, capa: CapaElodea.base),
                  capa: _pintor(animada, capa: CapaElodea.burbujas),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
