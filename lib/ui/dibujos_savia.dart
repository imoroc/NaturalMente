import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'dibujos_savia/subida.dart';
part 'dibujos_savia/vasos_y_gases.dart';
part 'dibujos_savia/transpiracion.dart';

// Dibujos provisionales de «El viaje de la savia», hechos con código.
// Todos se dibujan en un cuadro de 100 de ancho; `s` es lo que mide una
// unidad en píxeles. Estilo de lámina: formas con contorno, volumen con
// degradados y brillos, y lo que interesa mirar (el agua, los vasos, el
// corte) bien a la vista.

Paint _relleno(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint _trazo(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Degradado de [colores] en [zona], de arriba abajo salvo que se diga otra
/// cosa.
Paint _degradado(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..isAntiAlias = true
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

Color _oscuro(Color c, double t) => Color.lerp(c, Colors.black, t)!;
Color _claro(Color c, double t) => Color.lerp(c, Colors.white, t)!;

const _verde = Color(0xFF4CAF50);
const _verdeOscuro = Color(0xFF2E7D32);
const _tallo = Color(0xFF66A84A);
const _tierra = Color(0xFF9C7A5B);
const _tierraMojada = Color(0xFF4E342E);
const _barro = Color(0xFFD9825B);
const _barroOscuro = Color(0xFFB5603C);
const _agua = Color(0xFF3B82F6);
const _azucar = Color(0xFFF59E0B);

/// Color del agua y del azúcar que viajan por los vasos.
const colorXilema = _agua;
const colorFloema = _azucar;

/// Color de los vasos, vacíos: leñosos (de la madera) y liberianos (de la
/// corteza). No llevan el color de lo que transportan, para que haya que
/// saber cuál es cuál.
const colorVasoLenoso = Color(0xFFC9A46A);
const colorVasoLiberiano = Color(0xFF9DBB78);

/// Los colorantes entre los que se elige en Fácil.
const colorantesSavia = {
  'azul': Color(0xFF2563EB),
  'rojo': Color(0xFFDC2626),
  'morado': Color(0xFF7C3AED),
};

double _ease(double t) => Curves.easeInOut.transform(t.clamp(0.0, 1.0));

/// Avanza [t] por el tramo [a]–[b] de 0 a 1.
double _tramo(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Contorno de una cinta que sigue [camino] y se afina de [g0] a [g1].
Path _cinta(Path camino, double g0, double g1) {
  final m = camino.computeMetrics().first;
  const n = 28;
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final tg = m.getTangentForOffset(m.length * i / n)!;
    final normal = Offset(-tg.vector.dy, tg.vector.dx);
    final g = (g0 + (g1 - g0) * i / n) / 2;
    izq.add(tg.position + normal * g);
    der.add(tg.position - normal * g);
  }
  final p = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in izq.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  for (final q in der.reversed) {
    p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

/// Tallo, rama o raíz que se afina, con contorno y un brillo.
void _rama(
  Canvas canvas,
  Path camino,
  double g0,
  double g1,
  Color color, {
  Color? borde,
  bool brillo = true,
}) {
  final forma = _cinta(camino, g0, g1);
  canvas.drawPath(forma, _relleno(color));
  canvas.drawPath(
    forma,
    _trazo(borde ?? _oscuro(color, .4), math.max(.6, g0 * .14)),
  );
  if (!brillo || g0 < 2) return;
  final m = camino.computeMetrics().first;
  canvas.drawPath(
    m.extractPath(m.length * .05, m.length * .85).shift(Offset(-g0 * .2, 0)),
    _trazo(Colors.white.withValues(alpha: .3), g0 * .18),
  );
}

/// Una hoja que sale de [base] en el ángulo [angulo] (radianes; 0 apunta a
/// la derecha): rabillo, limbo con volumen, nervio central y nervios
/// laterales. Con [rizo] (de 0 a 1) se arruga y estrecha, como al
/// marchitarse.
void _hoja(
  Canvas canvas,
  Offset base,
  double largo,
  double angulo, {
  Color color = _verde,
  Color nervio = _verdeOscuro,
  double rizo = 0,
  double anchura = .4,
}) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final ancho = largo * anchura * (1 - .4 * rizo);
  final pe = largo * .12;
  // La punta se dobla hacia abajo al arrugarse.
  final cae = math.cos(angulo) < 0 ? -1.0 : 1.0;
  final punta = Offset(largo * (1 - .08 * rizo), ancho * .5 * rizo * cae);
  final hoja = Path()
    ..moveTo(pe, 0)
    ..cubicTo(
      largo * .32,
      -ancho * 1.15,
      largo * .78,
      -ancho * .75,
      punta.dx,
      punta.dy,
    )
    ..cubicTo(
      largo * .74,
      ancho * (.8 + .3 * rizo),
      largo * .3,
      ancho * 1.1,
      pe,
      0,
    )
    ..close();
  canvas.drawLine(
    Offset.zero,
    Offset(pe * 1.2, 0),
    _trazo(_oscuro(color, .15), math.max(.6, largo * .045)),
  );
  final zona = Rect.fromLTRB(0, -ancho, largo, ancho);
  canvas.drawPath(
    hoja,
    _degradado(zona, [_claro(color, .28), color, _oscuro(color, .22)]),
  );
  canvas.save();
  canvas.clipPath(hoja);
  // La mitad de abajo, un poco en sombra.
  canvas.drawRect(
    Rect.fromLTRB(0, ancho * .05, largo, ancho * 1.4),
    _relleno(const Color(0x1F000000)),
  );
  final fino = _trazo(
    nervio.withValues(alpha: .55),
    math.max(.35, largo * .018),
  );
  for (final f in const [.28, .44, .6, .76]) {
    for (final lado in const [-1.0, 1.0]) {
      final w = ancho * (1 - .55 * (f - .28));
      canvas.drawPath(
        Path()
          ..moveTo(largo * f, 0)
          ..quadraticBezierTo(
            largo * (f + .06),
            lado * w * .45,
            largo * (f + .15),
            lado * w * .78,
          ),
        fino,
      );
    }
  }
  canvas.restore();
  canvas.drawPath(
    hoja,
    _trazo(_oscuro(color, .45), math.max(.4, largo * .022)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(pe, 0)
      ..quadraticBezierTo(
        largo * .5,
        -ancho * .06 + punta.dy * .3,
        largo * .9,
        punta.dy * .8,
      ),
    _trazo(nervio, math.max(.5, math.min(largo * .04, 4))),
  );
  canvas.restore();
}

/// Gota de agua con brillo, con la punta hacia arriba.
void _gota(Canvas canvas, Offset c, double alto, Color color) {
  final w = alto * .62;
  final gota = Path()
    ..moveTo(c.dx, c.dy - alto * .55)
    ..cubicTo(
      c.dx + w * .2,
      c.dy - alto * .2,
      c.dx + w * .55,
      c.dy + alto * .05,
      c.dx + w * .5,
      c.dy + alto * .2,
    )
    ..arcToPoint(
      Offset(c.dx - w * .5, c.dy + alto * .2),
      radius: Radius.circular(w * .5),
    )
    ..cubicTo(
      c.dx - w * .55,
      c.dy + alto * .05,
      c.dx - w * .2,
      c.dy - alto * .2,
      c.dx,
      c.dy - alto * .55,
    )
    ..close();
  canvas.drawPath(gota, _relleno(color));
  canvas.drawPath(gota, _trazo(_oscuro(color, .3), alto * .06));
  canvas.drawCircle(
    c + Offset(-w * .18, alto * .05),
    alto * .1,
    _relleno(Colors.white.withValues(alpha: .75)),
  );
}

/// Maceta de barro de [x0] a [x1] arriba y de [y0] (borde) a [y1] (base).
/// Devuelve el hueco de la tierra.
Path _maceta(
  Canvas canvas,
  double s,
  double x0,
  double x1,
  double y0,
  double y1, {
  Color tierra = _tierra,
  bool cortada = false,
}) {
  final ancho = x1 - x0;
  final abajo = ancho * .12;
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset((x0 + x1) / 2 * s, (y1 + 1) * s),
      width: ancho * 1.15 * s,
      height: 4 * s,
    ),
    _relleno(const Color(0x26000000)),
  );
  final cuerpo = Path()
    ..moveTo(x0 * s, (y0 + 3) * s)
    ..lineTo(x1 * s, (y0 + 3) * s)
    ..lineTo((x1 - abajo) * s, y1 * s)
    ..lineTo((x0 + abajo) * s, y1 * s)
    ..close();
  final zona = Rect.fromLTRB(x0 * s, y0 * s, x1 * s, y1 * s);
  canvas.drawPath(
    cuerpo,
    _degradado(
      zona,
      const [Color(0xFFEDA982), _barro, _barroOscuro, Color(0xFF9A4A2C)],
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  // El hueco de la tierra (la maceta cortada deja ver dentro).
  const g = 2.6;
  final hueco = Path()
    ..moveTo((x0 + g) * s, (y0 + 4) * s)
    ..lineTo((x1 - g) * s, (y0 + 4) * s)
    ..lineTo((x1 - abajo - g * .8) * s, (y1 - g) * s)
    ..lineTo((x0 + abajo + g * .8) * s, (y1 - g) * s)
    ..close();
  if (cortada) {
    canvas.drawPath(
      hueco,
      _degradado(zona, [_claro(tierra, .06), _oscuro(tierra, .25)]),
    );
    canvas.save();
    canvas.clipPath(hueco);
    final rnd = math.Random(5);
    for (var i = 0; i < 46; i++) {
      final o = Offset(
        (x0 + rnd.nextDouble() * ancho) * s,
        (y0 + 4 + rnd.nextDouble() * (y1 - y0)) * s,
      );
      canvas.drawCircle(
        o,
        (.4 + rnd.nextDouble() * .8) * s,
        _relleno(
          i.isEven
              ? _oscuro(tierra, .3).withValues(alpha: .7)
              : _claro(tierra, .18).withValues(alpha: .7),
        ),
      );
    }
    for (final (fx, fy, w) in const [
      (.18, .72, 3.6),
      (.74, .5, 3.0),
      (.62, .86, 2.6),
      (.3, .38, 2.2),
    ]) {
      final o = Offset(
        (x0 + ancho * fx) * s,
        (y0 + 4 + (y1 - y0 - 6) * fy) * s,
      );
      final piedra = Rect.fromCenter(
        center: o,
        width: w * s,
        height: w * .66 * s,
      );
      canvas.drawOval(piedra, _relleno(const Color(0xFFC9B8A8)));
      canvas.drawOval(piedra, _trazo(const Color(0xFF8D7B6A), .35 * s));
      canvas.drawCircle(
        o - Offset(w * .15 * s, w * .12 * s),
        w * .12 * s,
        _relleno(Colors.white.withValues(alpha: .6)),
      );
    }
    canvas.restore();
  } else {
    canvas.drawRect(
      Rect.fromLTRB(x0 * s, (y0 + 3) * s, x1 * s, (y0 + 4.5) * s),
      _relleno(_oscuro(tierra, .2)),
    );
  }
  canvas.drawPath(cuerpo, _trazo(const Color(0xFF8A4326), .7 * s));
  // El borde, con su brillo.
  final borde = RRect.fromLTRBR(
    (x0 - 3) * s,
    (y0 - 3) * s,
    (x1 + 3) * s,
    (y0 + 3.5) * s,
    Radius.circular(2 * s),
  );
  canvas.drawRRect(
    borde,
    _degradado(borde.outerRect, const [Color(0xFFE59A72), _barroOscuro]),
  );
  canvas.drawRRect(borde, _trazo(const Color(0xFF8A4326), .7 * s));
  canvas.drawLine(
    Offset((x0 - 1) * s, (y0 - 1.6) * s),
    Offset((x0 + ancho * .55) * s, (y0 - 1.6) * s),
    _trazo(Colors.white.withValues(alpha: .4), .9 * s),
  );
  return hueco;
}
