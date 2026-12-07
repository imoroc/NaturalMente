import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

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
  final g = 2.6;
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

// --- Fácil: la planta mustia ---

/// Una planta en una maceta cortada por la mitad para ver la raíz.
///
/// - [mustia]: de 0 (hojas arriba) a 1 (caídas y el tallo doblado).
/// - [agua]: de 0 a 1, cuánto ha subido el agua (raíz, tallo, hojas).
/// - [mojada]: de 0 a 1, lo oscura que está la tierra.
/// - [riego]: de 0 a 1, las gotas que caen de la regadera sobre la tierra.
/// - [encendidas]: partes que ya se han tocado bien en `camino`.
class PintorPlantaMaceta extends CustomPainter {
  const PintorPlantaMaceta({
    this.mustia = 0,
    this.agua = 0,
    this.mojada = 0,
    this.riego = 0,
    this.encendidas = const {},
  });

  final double mustia;
  final double agua;
  final double mojada;
  final double riego;
  final Set<String> encendidas;

  /// Alto del dibujo, en unidades.
  static const alto = 120.0;

  /// Dónde se toca cada parte, en unidades del dibujo.
  static const zonas = {
    'hojas': Rect.fromLTWH(10, 22, 80, 46),
    'tallo': Rect.fromLTWH(41, 34, 18, 44),
    'tierra': Rect.fromLTWH(24, 76, 52, 38),
  };

  /// En `camino` la tierra es la raíz.
  static Rect zona(String id) => zonas[id == 'raiz' ? 'tierra' : id]!;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final m = _ease(mustia);

    // La maceta, cortada: se ve la tierra por dentro.
    final tierra = Color.lerp(_tierra, _tierraMojada, mojada)!;
    final hueco = _maceta(
      canvas,
      s,
      26,
      74,
      80,
      114,
      tierra: tierra,
      cortada: true,
    );
    // La tierra mojada brilla un poco por arriba.
    if (mojada > 0) {
      canvas.save();
      canvas.clipPath(hueco);
      canvas.drawRect(
        Rect.fromLTRB(26 * s, 84 * s, 74 * s, 88 * s),
        _degradado(Rect.fromLTRB(26 * s, 84 * s, 74 * s, 88 * s), [
          _agua.withValues(alpha: .25 * mojada),
          _agua.withValues(alpha: 0),
        ]),
      );
      canvas.restore();
    }

    // La raíz: una principal y raíces laterales, con pelillos.
    final conAgua = encendidas.contains('raiz');
    final colorRaiz = conAgua
        ? const Color(0xFF93C5FD)
        : const Color(0xFFF1E2C6);
    final bordeRaiz = conAgua
        ? const Color(0xFF1D4ED8)
        : const Color(0xFF9C7B4C);
    final raices = [
      (
        Path()
          ..moveTo(50 * s, 82 * s)
          ..quadraticBezierTo(51.5 * s, 94 * s, 50 * s, 107 * s),
        2.8,
        .8,
      ),
      (
        Path()
          ..moveTo(50 * s, 88 * s)
          ..quadraticBezierTo(43 * s, 92 * s, 38 * s, 104 * s),
        1.9,
        .5,
      ),
      (
        Path()
          ..moveTo(50.5 * s, 90 * s)
          ..quadraticBezierTo(57 * s, 94 * s, 62 * s, 105 * s),
        1.9,
        .5,
      ),
      (
        Path()
          ..moveTo(50 * s, 97 * s)
          ..quadraticBezierTo(46 * s, 101 * s, 43.5 * s, 109 * s),
        1.4,
        .4,
      ),
      (
        Path()
          ..moveTo(50.5 * s, 99 * s)
          ..quadraticBezierTo(54 * s, 103 * s, 56 * s, 109 * s),
        1.2,
        .4,
      ),
    ];
    final pelo = _trazo(colorRaiz.withValues(alpha: .8), .3 * s);
    for (final (camino, _, _) in raices) {
      final mt = camino.computeMetrics().first;
      for (final f in const [.45, .6, .75, .9]) {
        final tg = mt.getTangentForOffset(mt.length * f)!;
        final n = Offset(-tg.vector.dy, tg.vector.dx);
        for (final lado in const [-1.0, 1.0]) {
          canvas.drawLine(
            tg.position,
            tg.position + (n * lado + tg.vector * .5) * 2.2 * s,
            pelo,
          );
        }
      }
    }
    for (final (camino, g0, g1) in raices) {
      _rama(canvas, camino, g0 * s, g1 * s, colorRaiz, borde: bordeRaiz);
    }

    // El tallo se dobla cuando está mustia.
    final arriba = p(50 + 13 * m, 36 + 9 * m);
    final tallo = Path()
      ..moveTo(50 * s, 82 * s)
      ..quadraticBezierTo(50 * s, 58 * s, arriba.dx, arriba.dy);
    final verdeTallo = Color.lerp(_tallo, const Color(0xFF9AA85A), m)!;
    _rama(canvas, tallo, 4.4 * s, 2.4 * s, verdeTallo);

    // El agua sube por dentro: raíz (0–1/3), tallo (1/3–2/3), hojas.
    final subeRaiz = _tramo(agua, 0, 1 / 3);
    final subeTallo = _tramo(agua, 1 / 3, 2 / 3);
    final llegaHojas = _tramo(agua, 2 / 3, 1);
    if (subeRaiz > 0) {
      final mt = raices.first.$1.computeMetrics().first;
      canvas.drawPath(
        mt.extractPath(mt.length * (1 - subeRaiz), mt.length),
        _trazo(_agua, 1.2 * s),
      );
    }
    final metrica = tallo.computeMetrics().first;
    final aguaTallo = encendidas.contains('tallo') ? 1.0 : subeTallo;
    if (aguaTallo > 0) {
      final tramo = metrica.extractPath(0, metrica.length * aguaTallo);
      canvas.drawPath(tramo, _trazo(Colors.white.withValues(alpha: .6), 2 * s));
      canvas.drawPath(tramo, _trazo(_agua, 1.2 * s));
    }

    // Las hojas: arriba y abiertas, o caídas.
    Offset enTallo(double f) =>
        metrica.getTangentForOffset(metrica.length * f)!.position;
    final colorHoja = Color.lerp(_verde, const Color(0xFFB5B55A), m)!;
    final aguaHojas = encendidas.contains('hojas') ? 1.0 : llegaHojas;
    final nervio = Color.lerp(_verdeOscuro, _agua, aguaHojas)!;
    for (final (f, lado, largo) in const [
      (.38, -1.0, 24.0),
      (.42, 1.0, 24.0),
      (.66, -1.0, 21.0),
      (.7, 1.0, 21.0),
    ]) {
      // Hacia arriba y afuera sana; colgando, mustia.
      final sana = lado < 0 ? math.pi + .55 : -.55;
      final caida = lado < 0 ? math.pi - .75 : .75;
      _hoja(
        canvas,
        enTallo(f),
        largo * s,
        sana + (caida - sana) * m,
        color: colorHoja,
        nervio: nervio,
        rizo: m * .6,
      );
    }
    _hoja(
      canvas,
      arriba,
      14 * s,
      -math.pi / 2 + 1.2 * m,
      color: _claro(colorHoja, .1),
      nervio: nervio,
      rizo: m * .6,
    );

    // Las gotas de la regadera caen sobre la tierra.
    if (riego > 0 && riego < 1) {
      final rnd = math.Random(3);
      for (var i = 0; i < 9; i++) {
        final x = 32 + rnd.nextDouble() * 36;
        final fase = (riego * 3 + i / 9) % 1;
        final y = 58 + fase * 22;
        _gota(canvas, p(x, y), 3.4 * s, _agua.withValues(alpha: .9));
      }
    }
  }

  @override
  bool shouldRepaint(PintorPlantaMaceta old) =>
      old.mustia != mustia ||
      old.agua != agua ||
      old.mojada != mojada ||
      old.riego != riego ||
      old.encendidas.length != encendidas.length;
}

/// Una regadera de juguete.
class PintorRegadera extends CustomPainter {
  const PintorRegadera({this.inclinada = 0});

  /// De 0 (de pie) a 1 (echando agua).
  final double inclinada;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final giro = .5 * inclinada;
    canvas.save();
    canvas.translate(50 * s, 55 * s);
    canvas.rotate(giro);
    canvas.translate(-50 * s, -55 * s);
    const cuerpo = Color(0xFF2BB3A3);
    const oscuro = Color(0xFF00796B);
    const borde = Color(0xFF00564C);
    // El pitorro, un tubo que se afina, y la alcachofa de agujeros.
    final pitorro = Path()
      ..moveTo(64 * s, 70 * s)
      ..quadraticBezierTo(78 * s, 52 * s, 90 * s, 29 * s);
    _rama(canvas, pitorro, 9 * s, 4.5 * s, cuerpo, borde: borde);
    canvas.save();
    canvas.translate(92 * s, 25 * s);
    canvas.rotate(-.75);
    final alcachofa = Rect.fromCenter(
      center: Offset.zero,
      width: 7 * s,
      height: 14 * s,
    );
    canvas.drawOval(alcachofa, _relleno(oscuro));
    canvas.drawOval(
      alcachofa.deflate(1.2 * s),
      _relleno(const Color(0xFF4DD0C1)),
    );
    for (final (x, y) in const [
      (0.0, -3.4),
      (0.0, 0.0),
      (0.0, 3.4),
      (-1.6, -1.7),
      (1.6, -1.7),
      (-1.6, 1.7),
      (1.6, 1.7),
    ]) {
      canvas.drawCircle(Offset(x * s, y * s), .6 * s, _relleno(borde));
    }
    canvas.drawOval(alcachofa, _trazo(borde, .8 * s));
    canvas.restore();
    // El asa, un tubo con brillo.
    final asa = Rect.fromLTRB(24 * s, 16 * s, 64 * s, 60 * s);
    canvas.drawArc(
      asa,
      math.pi * 1.05,
      math.pi * .9,
      false,
      _trazo(borde, 8 * s),
    );
    canvas.drawArc(
      asa,
      math.pi * 1.05,
      math.pi * .9,
      false,
      _trazo(cuerpo, 5.6 * s),
    );
    canvas.drawArc(
      asa.deflate(1 * s),
      math.pi * 1.15,
      math.pi * .5,
      false,
      _trazo(Colors.white.withValues(alpha: .45), 1.4 * s),
    );
    // El cuerpo, algo más ancho abajo.
    final caja = Rect.fromLTRB(16 * s, 38 * s, 72 * s, 90 * s);
    final forma = Path()
      ..moveTo(21 * s, 40 * s)
      ..lineTo(67 * s, 40 * s)
      ..quadraticBezierTo(70 * s, 40 * s, 70.5 * s, 44 * s)
      ..lineTo(72 * s, 84 * s)
      ..quadraticBezierTo(72 * s, 90 * s, 66 * s, 90 * s)
      ..lineTo(22 * s, 90 * s)
      ..quadraticBezierTo(16 * s, 90 * s, 16 * s, 84 * s)
      ..lineTo(17.5 * s, 44 * s)
      ..quadraticBezierTo(18 * s, 40 * s, 21 * s, 40 * s)
      ..close();
    canvas.drawPath(
      forma,
      _degradado(
        caja,
        const [Color(0xFF7FE0D4), cuerpo, oscuro],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.save();
    canvas.clipPath(forma);
    // Dos aros y una flor pintada, como en una regadera de juguete.
    for (final y in const [50.0, 80.0]) {
      canvas.drawRect(
        Rect.fromLTRB(10 * s, y * s, 80 * s, (y + 2.6) * s),
        _relleno(_oscuro(cuerpo, .25)),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(22 * s, 40 * s, 27 * s, 90 * s),
      _relleno(Colors.white.withValues(alpha: .25)),
    );
    canvas.restore();
    final flor = Offset(46 * s, 66 * s);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5 - math.pi / 2;
      canvas.drawCircle(
        flor + Offset(math.cos(a), math.sin(a)) * 3.6 * s,
        3 * s,
        _relleno(const Color(0xFFFDE68A)),
      );
    }
    canvas.drawCircle(flor, 2.4 * s, _relleno(const Color(0xFFF97316)));
    canvas.drawPath(forma, _trazo(borde, 1.2 * s));
    // La boca de arriba.
    final boca = RRect.fromLTRBR(
      16 * s,
      36 * s,
      72 * s,
      43 * s,
      Radius.circular(3.5 * s),
    );
    canvas.drawRRect(boca, _relleno(oscuro));
    canvas.drawRRect(boca, _trazo(borde, 1 * s));
    canvas.drawRRect(
      RRect.fromLTRBR(22 * s, 38 * s, 66 * s, 41 * s, Radius.circular(2 * s)),
      _relleno(const Color(0xFF004D43)),
    );
    canvas.restore();

    // Inclinada, el agua sale por la alcachofa.
    if (inclinada > .3) {
      final centro = Offset(50 * s, 55 * s);
      final local = Offset(95 * s, 27 * s) - centro;
      final rosa =
          centro +
          Offset(
            local.dx * math.cos(giro) - local.dy * math.sin(giro),
            local.dx * math.sin(giro) + local.dy * math.cos(giro),
          );
      for (final (dx, dy) in const [
        (2.0, 6.0),
        (5.0, 11.0),
        (0.0, 14.0),
        (6.0, 19.0),
        (2.5, 22.0),
      ]) {
        _gota(
          canvas,
          rosa + Offset(dx * s, dy * s),
          4 * s,
          _agua.withValues(alpha: .85 * inclinada),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorRegadera old) => old.inclinada != inclinada;
}

// --- Claveles ---

/// Un vaso de cristal con agua de [agua], centrado en [x]. [delante] pinta
/// el agua y el cristal (por encima del tallo); si no, el fondo del vaso.
void _vaso(
  Canvas canvas,
  double s,
  double x,
  double ancho,
  Color agua, {
  required bool delante,
  double arriba = 74,
  double abajo = 112,
  double nivel = 84,
}) {
  final w = ancho / 2;
  final cristal = Path()
    ..moveTo((x - w) * s, arriba * s)
    ..lineTo((x + w) * s, arriba * s)
    ..lineTo((x + w - 2) * s, (abajo - 3) * s)
    ..quadraticBezierTo((x + w - 2) * s, abajo * s, (x + w - 5) * s, abajo * s)
    ..lineTo((x - w + 5) * s, abajo * s)
    ..quadraticBezierTo(
      (x - w + 2) * s,
      abajo * s,
      (x - w + 2) * s,
      (abajo - 3) * s,
    )
    ..close();
  if (!delante) {
    canvas.drawPath(cristal, _relleno(const Color(0x14FFFFFF)));
    canvas.drawPath(cristal, _relleno(const Color(0x0F64748B)));
    return;
  }
  // El agua, con su superficie vista un poco desde arriba.
  canvas.save();
  canvas.clipPath(cristal);
  final zona = Rect.fromLTRB((x - w) * s, nivel * s, (x + w) * s, abajo * s);
  canvas.drawRect(
    zona,
    _degradado(zona, [agua.withValues(alpha: .4), agua.withValues(alpha: .62)]),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(x * s, nivel * s),
      width: (ancho - 1) * s,
      height: 3.2 * s,
    ),
    _relleno(_claro(agua, .35).withValues(alpha: .7)),
  );
  canvas.restore();
  // El cristal: contorno, base gruesa y brillos.
  canvas.drawPath(cristal, _trazo(const Color(0xFF94A3B8), 1 * s));
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(x * s, arriba * s),
      width: ancho * s,
      height: 2.6 * s,
    ),
    _trazo(const Color(0xFF94A3B8), .8 * s),
  );
  canvas.drawRRect(
    RRect.fromLTRBR(
      (x - w + 3) * s,
      (abajo - 3) * s,
      (x + w - 3) * s,
      (abajo - .6) * s,
      Radius.circular(1.5 * s),
    ),
    _relleno(const Color(0x3394A3B8)),
  );
  final brillo = _trazo(Colors.white.withValues(alpha: .7), 1.3 * s);
  canvas.drawLine(
    Offset((x - w + 3) * s, (arriba + 4) * s),
    Offset((x - w + 4) * s, (abajo - 6) * s),
    brillo,
  );
  canvas.drawLine(
    Offset((x - w + 6) * s, (arriba + 5) * s),
    Offset((x - w + 6.4) * s, (arriba + 14) * s),
    _trazo(Colors.white.withValues(alpha: .5), .8 * s),
  );
}

/// Un clavel en uno o dos vasos de agua con colorante.
///
/// - [escena] `clavel`: un vaso de [color]. `partido`: el tallo partido en
///   dos, en un vaso azul y otro rojo.
/// - [resultado]: lo que se ve al día siguiente (los ids de
///   `resultadosPrediccion`), o null para el experimento recién montado.
/// - [progreso]: de 0 a 1, mientras se pasa de recién montado a
///   [resultado].
class PintorClavel extends CustomPainter {
  const PintorClavel({
    required this.escena,
    this.color = const Color(0xFF2563EB),
    this.resultado,
    this.progreso = 1,
  });

  final String escena;
  final Color color;
  final String? resultado;
  final double progreso;

  static const _azul = Color(0xFF2563EB);
  static const _rojo = Color(0xFFDC2626);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final partido = escena == 'partido';
    final r = resultado;
    final t = r == null ? 0.0 : _ease(progreso);
    final marchito = r == 'marchito' ? t : 0.0;

    // El fondo de los vasos.
    final vasos = partido
        ? [(32.0, 28.0, _azul), (68.0, 28.0, _rojo)]
        : [(50.0, 34.0, color)];
    for (final (x, ancho, agua) in vasos) {
      _vaso(canvas, s, x, ancho, agua, delante: false);
    }

    // El tallo del clavel: verde azulado, con nudos.
    final cabeza = p(50 + 16 * marchito, 30 + 12 * marchito);
    final tallo = Path()
      ..moveTo(50 * s, 66 * s)
      ..quadraticBezierTo(50 * s, 44 * s, cabeza.dx, cabeza.dy);
    final verde = Color.lerp(
      const Color(0xFF6E9E7A),
      const Color(0xFF9A9A62),
      marchito,
    )!;
    if (partido) {
      for (final (x0, x1) in const [(49.0, 34.0), (51.0, 66.0)]) {
        _rama(
          canvas,
          Path()
            ..moveTo(x0 * s, 64 * s)
            ..quadraticBezierTo(
              (x0 + (x1 - x0) * .3) * s,
              78 * s,
              x1 * s,
              106 * s,
            ),
          2.8 * s,
          2.4 * s,
          verde,
          brillo: false,
        );
      }
      // La raja del tallo.
      canvas.drawLine(p(50, 62), p(50, 68), _trazo(_oscuro(verde, .4), .6 * s));
    } else {
      _rama(
        canvas,
        Path()
          ..moveTo(50 * s, 66 * s)
          ..lineTo(50 * s, 107 * s),
        3.4 * s,
        3.2 * s,
        verde,
      );
    }
    _rama(canvas, tallo, 3.4 * s, 2.8 * s, verde);
    // Nudos y hojas estrechas, de dos en dos.
    for (final y in const [56.0, 47.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: p(50, y), width: 4.4 * s, height: 2.2 * s),
        _relleno(_oscuro(verde, .1)),
      );
    }
    final hojaClavel = Color.lerp(
      const Color(0xFF7FAE8A),
      const Color(0xFFA8A06A),
      marchito,
    )!;
    _hoja(
      canvas,
      p(49, 56),
      14 * s,
      math.pi + .5 + 1.2 * marchito,
      color: hojaClavel,
      nervio: _oscuro(hojaClavel, .3),
      anchura: .2,
      rizo: marchito,
    );
    _hoja(
      canvas,
      p(51, 47),
      13 * s,
      -.5 + 1.2 * marchito,
      color: hojaClavel,
      nervio: _oscuro(hojaClavel, .3),
      anchura: .2,
      rizo: marchito,
    );

    // De qué color queda cada mitad de la flor.
    final tinte = switch (r) {
      'tenido' || 'separados' || 'mezclado' || 'uno' => t,
      _ => 0.0,
    };
    final (izq, der) = switch (r) {
      'separados' => (_azul, _rojo),
      'mezclado' => (const Color(0xFF7C3AED), const Color(0xFF7C3AED)),
      'uno' => (_azul, _azul),
      _ => (color, color),
    };
    // El color sube por el tallo antes de llegar a los pétalos.
    if (tinte > 0) {
      final m = tallo.computeMetrics().first;
      final sube = _tramo(tinte, 0, .5);
      final tramo = m.extractPath(m.length * (1 - sube), m.length);
      if (partido) {
        canvas.drawPath(
          tramo.shift(Offset(-.7 * s, 0)),
          _trazo(izq.withValues(alpha: .8), .9 * s),
        );
        canvas.drawPath(
          tramo.shift(Offset(.7 * s, 0)),
          _trazo(der.withValues(alpha: .8), .9 * s),
        );
      } else {
        canvas.drawPath(tramo, _trazo(izq.withValues(alpha: .8), 1.1 * s));
      }
    }
    final pinta = _tramo(tinte, .45, 1);

    // El agua y el cristal, por delante del tallo.
    for (final (x, ancho, agua) in vasos) {
      _vaso(canvas, s, x, ancho, agua, delante: true);
    }

    // La flor: el cáliz alargado y pétalos de borde recortado en capas.
    canvas.save();
    canvas.translate(cabeza.dx, cabeza.dy);
    canvas.rotate(1.1 * marchito);
    final blanco = Color.lerp(Colors.white, const Color(0xFFD7C9A7), marchito)!;
    final encoge = 1 - .3 * marchito;
    for (final (capa, n, largo) in const [
      (0, 9, 16.0),
      (1, 7, 13.5),
      (2, 5, 10.5),
    ]) {
      for (var i = 0; i < n; i++) {
        final abre = capa == 0 ? math.pi * .92 : math.pi * (.75 - capa * .12);
        final a = -math.pi / 2 - abre / 2 + (i + .5) * abre / n;
        final izquierda =
            a < -math.pi / 2 - .01 ||
            (a.abs() - math.pi / 2).abs() < .02 && r != 'separados';
        final tono = izquierda ? izq : der;
        final l = largo * s * encoge;
        final w = .26;
        final borde = Path()..moveTo(0, -1 * s);
        // Pétalo en cuña, con el borde dentado.
        const dientes = 5;
        for (var k = 0; k <= dientes; k++) {
          final ang = a - w + 2 * w * k / dientes;
          final rr = l * (k.isEven ? 1 : .86);
          final q = Offset(math.cos(ang), math.sin(ang)) * rr;
          borde.lineTo(q.dx, q.dy - 1 * s);
        }
        borde.close();
        final interior = Color.lerp(blanco, tono, pinta * .35)!;
        final exterior = Color.lerp(blanco, tono, pinta * .95)!;
        canvas.drawPath(
          borde,
          Paint()
            ..shader =
                RadialGradient(
                  colors: [_oscuro(interior, capa == 0 ? .08 : 0), exterior],
                  stops: const [.35, 1],
                ).createShader(
                  Rect.fromCircle(center: Offset(0, -1 * s), radius: l),
                ),
        );
        canvas.drawPath(
          borde,
          _trazo(
            Color.lerp(
              const Color(0x66475569),
              _oscuro(tono, .2).withValues(alpha: .6),
              pinta,
            )!,
            .35 * s,
          ),
        );
      }
    }
    // El cáliz: un tubo verde con dientes, bajo los pétalos.
    final caliz = Path()
      ..moveTo(-3 * s, 0)
      ..lineTo(-2.4 * s, -1.6 * s)
      ..lineTo(-1.2 * s, -.4 * s)
      ..lineTo(0, -1.8 * s)
      ..lineTo(1.2 * s, -.4 * s)
      ..lineTo(2.4 * s, -1.6 * s)
      ..lineTo(3 * s, 0)
      ..lineTo(2.2 * s, 7 * s)
      ..lineTo(-2.2 * s, 7 * s)
      ..close();
    canvas.drawPath(
      caliz,
      _degradado(
        Rect.fromLTRB(-3 * s, -2 * s, 3 * s, 7 * s),
        [_claro(verde, .25), verde, _oscuro(verde, .25)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawPath(caliz, _trazo(_oscuro(verde, .45), .4 * s));
    for (final x in const [-1.1, 0.0, 1.1]) {
      canvas.drawLine(
        Offset(x * s, .5 * s),
        Offset(x * .8 * s, 6.5 * s),
        _trazo(_oscuro(verde, .3).withValues(alpha: .6), .3 * s),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorClavel old) =>
      old.escena != escena ||
      old.color != color ||
      old.resultado != resultado ||
      old.progreso != progreso;
}

// --- Medio: el apio ---

/// Un tallo de apio en agua con colorante y, al cortarlo, el corte visto de
/// cerca con sus puntitos de color.
///
/// - [cortado]: de 0 a 1, mientras la parte de arriba se separa y aparece el
///   corte ampliado.
/// - [cuchillo]: de 0 a 1, por dónde va el dedo al cortar (null si no corta).
class PintorApio extends CustomPainter {
  const PintorApio({
    this.color = const Color(0xFFDC2626),
    this.cortado = 0,
    this.cuchillo,
    this.subida = 1,
  });

  final Color color;
  final double cortado;
  final double? cuchillo;

  /// Hasta dónde ha subido el colorante desde el agua: 0 recién metido,
  /// 1 al día siguiente, con las hojas ya teñidas.
  final double subida;

  /// La altura del corte, en unidades (el dibujo mide 100 × 90).
  static const yCorte = 40.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final c = _ease(cortado);
    const apio = Color(0xFFA5D06E);
    const raya = Color(0xFF6E9E3A);

    // El vaso por detrás.
    _vaso(
      canvas,
      s,
      30,
      34,
      color,
      delante: false,
      arriba: 50,
      abajo: 89,
      nivel: 58,
    );

    // Un trozo del tallo: costillas, vetas de color que suben por dentro y,
    // si está cortado, la cara del corte.
    void trozo(
      double y0,
      double y1,
      Offset mover, {
      bool caraArriba = false,
      bool caraAbajo = false,
    }) {
      final zona = Rect.fromLTRB(
        24 * s + mover.dx,
        y0 * s + mover.dy,
        36 * s + mover.dx,
        y1 * s + mover.dy,
      );
      final r = RRect.fromRectAndRadius(zona, Radius.circular(2 * s));
      canvas.drawRRect(
        r,
        _degradado(
          zona,
          const [Color(0xFFDCEFB8), apio, Color(0xFF7FAE45)],
          desde: Alignment.centerLeft,
          hasta: Alignment.centerRight,
        ),
      );
      canvas.save();
      canvas.clipRRect(r);
      // Abajo el tallo es más blanco.
      if (y1 > 80) {
        canvas.drawRect(
          Rect.fromLTRB(
            zona.left,
            (y1 - 14) * s + mover.dy,
            zona.right,
            zona.bottom,
          ),
          _degradado(
            Rect.fromLTRB(
              zona.left,
              (y1 - 14) * s + mover.dy,
              zona.right,
              zona.bottom,
            ),
            [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: .4),
            ],
          ),
        );
      }
      for (final x in const [26.6, 29.2, 31.8, 34.2]) {
        canvas.drawLine(
          Offset(x * s + mover.dx, zona.top),
          Offset(x * s + mover.dx, zona.bottom),
          _trazo(raya, .7 * s),
        );
        canvas.drawLine(
          Offset((x - .9) * s + mover.dx, zona.top),
          Offset((x - .9) * s + mover.dx, zona.bottom),
          _trazo(Colors.white.withValues(alpha: .35), .5 * s),
        );
      }
      // Las vetas de color que suben por los tubos, desde el agua.
      final nivel = (86 - 73 * _ease(subida)) * s + mover.dy;
      if (nivel < zona.bottom) {
        for (final x in const [25.6, 28, 30.5, 33, 35]) {
          canvas.drawLine(
            Offset(x * s + mover.dx, math.max(zona.top, nivel)),
            Offset(x * s + mover.dx, zona.bottom),
            _trazo(color.withValues(alpha: .5), .55 * s),
          );
        }
      }
      canvas.restore();
      canvas.drawRRect(r, _trazo(const Color(0xFF557F2C), .7 * s));
      void cara(double y) {
        final o = Offset(30 * s + mover.dx, y * s + mover.dy);
        canvas.drawOval(
          Rect.fromCenter(center: o, width: 12 * s, height: 3.4 * s),
          _relleno(const Color(0xFFE3F1C8)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: o, width: 12 * s, height: 3.4 * s),
          _trazo(const Color(0xFF557F2C), .5 * s),
        );
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(
            o + Offset((i - 2) * 2.2 * s, (i == 0 || i == 4 ? -.3 : .6) * s),
            .55 * s,
            _relleno(color),
          );
        }
      }

      if (caraArriba && c > 0) cara(y0);
      if (caraAbajo && c > 0) cara(y1);
    }

    trozo(yCorte, 86, Offset.zero, caraArriba: true);
    trozo(13, yCorte, Offset(-7 * s * c, -3 * s * c), caraAbajo: true);
    // Las hojas del apio en la punta: al llegarles el colorante se les
    // tiñen los nervios.
    final punta = p(30 - 7 * c, 13 - 3 * c);
    final tinte = _tramo(subida, .8, 1);
    for (final (a, l) in const [
      (-math.pi / 2 - 1.1, 9.0),
      (-math.pi / 2 - .5, 11.0),
      (-math.pi / 2 + .05, 12.0),
      (-math.pi / 2 + .6, 11.0),
      (-math.pi / 2 + 1.15, 9.0),
    ]) {
      final fin = punta + Offset(math.cos(a), math.sin(a)) * 3 * s;
      canvas.drawLine(punta, fin, _trazo(raya, 1 * s));
      _hoja(
        canvas,
        fin,
        l * s * .62,
        a,
        color: const Color(0xFF5FA03D),
        nervio: Color.lerp(_verdeOscuro, color, tinte)!,
        anchura: .5,
      );
    }

    // El agua y el cristal, por delante.
    _vaso(
      canvas,
      s,
      30,
      34,
      color,
      delante: true,
      arriba: 50,
      abajo: 89,
      nivel: 58,
    );

    // La línea del corte mientras el dedo la recorre, con un cuchillo de
    // punta redonda.
    final k = cuchillo;
    if (k != null && c == 0) {
      final x = 18 + 24 * k.clamp(0.0, 1.0);
      canvas.drawLine(
        p(18, yCorte),
        p(x, yCorte),
        _trazo(const Color(0xFF475569), 1 * s),
      );
      final hoja = RRect.fromLTRBR(
        (x - 2) * s,
        (yCorte - 8) * s,
        (x + 2) * s,
        yCorte * s,
        Radius.circular(2 * s),
      );
      canvas.drawRRect(hoja, _relleno(const Color(0xFFCBD5E1)));
      canvas.drawRRect(hoja, _trazo(const Color(0xFF64748B), .5 * s));
      canvas.drawRRect(
        RRect.fromLTRBR(
          (x - 2.4) * s,
          (yCorte - 17) * s,
          (x + 2.4) * s,
          (yCorte - 8) * s,
          Radius.circular(1.5 * s),
        ),
        _relleno(const Color(0xFFF59E0B)),
      );
    }
    if (c == 0) {
      // Una línea de puntos dice por dónde cortar.
      for (var x = 16.0; x < 44; x += 3) {
        canvas.drawLine(
          p(x, yCorte),
          p(x + 1.4, yCorte),
          _trazo(const Color(0xFF64748B), .8 * s),
        );
      }
      return;
    }

    // El corte, ampliado en una lupa a la derecha.
    final centro = p(73, 46);
    final radio = 25 * s * c;
    canvas.drawLine(
      p(36, yCorte),
      centro - Offset(radio, 0),
      _trazo(const Color(0xFF94A3B8), .8 * s),
    );
    // El mango de la lupa.
    final dir = Offset(math.cos(1.05), math.sin(1.05));
    _rama(
      canvas,
      Path()
        ..moveTo((centro + dir * radio).dx, (centro + dir * radio).dy)
        ..lineTo(
          (centro + dir * (radio + 11 * s * c)).dx,
          (centro + dir * (radio + 11 * s * c)).dy,
        ),
      4 * s * c,
      4.6 * s * c,
      const Color(0xFF7C4A1E),
    );
    canvas.drawCircle(centro, radio, _relleno(const Color(0xFFF8FAF0)));
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centro, radius: radio)),
    );
    // El corte de un apio: una media luna con costillas por fuera.
    final k2 = s * c;
    Offset en(double x, double y) => centro + Offset(x * k2, y * k2);
    final media = Path();
    const n = 72;
    for (var i = 0; i <= n; i++) {
      final th = -.12 + (math.pi + .24) * i / n;
      final b = 1 + .05 * math.cos(th * 18);
      final q = en(math.cos(th) * 20 * b, -4 + math.sin(th) * 17 * b);
      i == 0 ? media.moveTo(q.dx, q.dy) : media.lineTo(q.dx, q.dy);
    }
    final derArriba = en(20 * math.cos(.12), -4 - 17 * math.sin(.12));
    final ctrl = en(0, 7);
    media.quadraticBezierTo(ctrl.dx, ctrl.dy, derArriba.dx, derArriba.dy);
    media.close();
    canvas.drawPath(
      media,
      _degradado(Rect.fromCircle(center: centro, radius: radio), const [
        Color(0xFFEAF5D3),
        Color(0xFFD2E8A8),
      ]),
    );
    canvas.save();
    canvas.clipPath(media);
    // Las células, como una red de pompitas.
    final rnd = math.Random(7);
    for (var i = 0; i < 70; i++) {
      final q = en(-20 + rnd.nextDouble() * 40, -6 + rnd.nextDouble() * 22);
      canvas.drawCircle(
        q,
        (1 + rnd.nextDouble() * .8) * k2,
        _trazo(const Color(0x3384A94F), .3 * k2),
      );
    }
    // Las costillas de fuera, más duras y verdes.
    for (var j = 0; j < 9; j++) {
      final th = j * math.pi * 2 / 18;
      if (th < .05 || th > math.pi - .05) continue;
      canvas.drawOval(
        Rect.fromCenter(
          center: en(math.cos(th) * 19.4, -4 + math.sin(th) * 16.4),
          width: 3.6 * k2,
          height: 2.4 * k2,
        ),
        _relleno(const Color(0xFF8DBE58)),
      );
    }
    canvas.restore();
    canvas.drawPath(media, _trazo(raya, 1 * s));
    // Los tubos: puntitos de color en fila, cerca del borde.
    for (var i = 0; i < 7; i++) {
      final th = .32 + (math.pi - .64) * i / 6;
      final q = en(math.cos(th) * 15, -4 + math.sin(th) * 12.6);
      canvas.drawCircle(q, 2.3 * k2, _relleno(_claro(color, .55)));
      canvas.drawCircle(q, 1.6 * k2, _relleno(color));
      canvas.drawCircle(q, 1.6 * k2, _trazo(_oscuro(color, .35), .3 * k2));
      canvas.drawCircle(
        q - Offset(.5 * k2, .5 * k2),
        .45 * k2,
        _relleno(Colors.white.withValues(alpha: .7)),
      );
    }
    canvas.restore();
    // El aro de la lupa, con brillo.
    canvas.drawCircle(centro, radio, _trazo(const Color(0xFF334155), 2.2 * s));
    canvas.drawCircle(
      centro,
      radio - 1.6 * s,
      _trazo(const Color(0xFF94A3B8), .6 * s),
    );
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio * .82),
      math.pi * 1.1,
      math.pi * .3,
      false,
      _trazo(Colors.white.withValues(alpha: .8), 1.6 * s),
    );
  }

  @override
  bool shouldRepaint(PintorApio old) =>
      old.color != color ||
      old.cortado != cortado ||
      old.cuchillo != cuchillo ||
      old.subida != subida;
}

// --- Medio: las bolsas ---

/// Una planta con una bolsa transparente. [gotas] va de 0 a 1 con el paso
/// de las horas; cada planta empaña la bolsa a su ritmo.
class PintorBolsa extends CustomPainter {
  const PintorBolsa({required this.planta, this.gotas = 0});

  final String planta;
  final double gotas;

  /// Cuánta agua suelta cada planta, de 0 a 1.
  static const transpira = {'sol': 1.0, 'sombra': .3, 'sin-hojas': .04};

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final sol = planta != 'sombra';
    // El cielo y el sol, o la sombra de un árbol.
    final marco = RRect.fromLTRBR(
      0,
      0,
      100 * s,
      130 * s,
      Radius.circular(10 * s),
    );
    canvas.clipRRect(marco);
    canvas.drawRRect(
      marco,
      _degradado(
        marco.outerRect,
        sol
            ? const [Color(0xFFFFE9A8), Color(0xFFFFF7DD), Color(0xFFE8F1C8)]
            : const [Color(0xFF8C9DAF), Color(0xFFB8C4D0), Color(0xFFC9D3C2)],
      ),
    );
    // El suelo.
    canvas.drawRect(
      Rect.fromLTRB(0, 112 * s, 100 * s, 130 * s),
      _relleno(sol ? const Color(0xFFC9DC9A) : const Color(0xFF9CAE90)),
    );
    if (sol) {
      final o = p(82, 16);
      canvas.drawCircle(
        o,
        22 * s,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFE082).withValues(alpha: .9),
              const Color(0xFFFFE082).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: o, radius: 22 * s)),
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          o + d * 12.5 * s,
          o + d * (i.isEven ? 18 : 15.5) * s,
          _trazo(const Color(0xFFF59E0B), 1.8 * s),
        );
      }
      canvas.drawCircle(
        o,
        10 * s,
        _degradado(
          Rect.fromCircle(center: o, radius: 10 * s),
          const [Color(0xFFFFE066), Color(0xFFF59E0B)],
          desde: Alignment.topLeft,
          hasta: Alignment.bottomRight,
        ),
      );
    } else {
      // El tronco y la copa de un árbol que da sombra.
      _rama(
        canvas,
        Path()
          ..moveTo(6 * s, 130 * s)
          ..quadraticBezierTo(8 * s, 60 * s, 4 * s, 0),
        12 * s,
        9 * s,
        const Color(0xFF6D5848),
      );
      for (final (x, y, r, c) in const [
        (14.0, 4.0, 20.0, Color(0xFF3F5A45)),
        (44.0, -4.0, 22.0, Color(0xFF4A6B50)),
        (76.0, 2.0, 20.0, Color(0xFF3F5A45)),
        (100.0, 10.0, 16.0, Color(0xFF4A6B50)),
        (30.0, 14.0, 12.0, Color(0xFF557A5A)),
        (62.0, 14.0, 12.0, Color(0xFF557A5A)),
      ]) {
        canvas.drawCircle(p(x, y), r * s, _relleno(c));
        canvas.drawCircle(
          p(x - r * .3, y - r * .3),
          r * .45 * s,
          _relleno(Colors.white.withValues(alpha: .06)),
        );
      }
    }
    // La maceta.
    _maceta(canvas, s, 30, 70, 100, 124);
    // La planta: con hojas o un palito pelado.
    final tallo = Path()
      ..moveTo(50 * s, 101 * s)
      ..quadraticBezierTo(51 * s, 72 * s, 50 * s, 42 * s);
    if (planta == 'sin-hojas') {
      const pardo = Color(0xFF8C7A5A);
      _rama(canvas, tallo, 3.4 * s, 1.6 * s, pardo);
      for (final (a, b) in const [
        (Offset(50, 72), Offset(39, 60)),
        (Offset(50, 62), Offset(61, 50)),
        (Offset(50, 84), Offset(60, 78)),
      ]) {
        _rama(
          canvas,
          Path()
            ..moveTo(a.dx * s, a.dy * s)
            ..lineTo(b.dx * s, b.dy * s),
          2 * s,
          1 * s,
          pardo,
        );
      }
      // Las cicatrices de donde estaban las hojas.
      for (final (x, y) in const [
        (49.0, 90.0),
        (51.0, 78.0),
        (49.5, 56.0),
        (50.5, 48.0),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: p(x, y), width: 2 * s, height: 1.2 * s),
          _relleno(const Color(0xFF5D4E36)),
        );
      }
    } else {
      final hoja = sol ? _verde : const Color(0xFF4E9A55);
      _rama(canvas, tallo, 3.2 * s, 1.8 * s, _tallo);
      for (final (y, lado, l) in const [
        (86.0, -1.0, 17.0),
        (80.0, 1.0, 17.0),
        (70.0, -1.0, 16.0),
        (64.0, 1.0, 16.0),
        (54.0, -1.0, 14.0),
        (49.0, 1.0, 13.0),
      ]) {
        _hoja(
          canvas,
          p(50, y),
          l * s,
          lado < 0 ? math.pi + .5 : -.5,
          color: hoja,
        );
      }
      _hoja(canvas, p(50, 42), 9 * s, -math.pi / 2, color: _claro(hoja, .15));
    }
    // La bolsa, atada al tallo por abajo.
    final bolsa = Path()
      ..moveTo(47 * s, 96 * s)
      ..quadraticBezierTo(18 * s, 94 * s, 19 * s, 62 * s)
      ..quadraticBezierTo(18 * s, 28 * s, 50 * s, 28 * s)
      ..quadraticBezierTo(82 * s, 28 * s, 81 * s, 62 * s)
      ..quadraticBezierTo(82 * s, 94 * s, 53 * s, 96 * s)
      ..close();
    final vaho = (transpira[planta] ?? 0) * gotas.clamp(0.0, 1.0);
    canvas.drawPath(
      bolsa,
      _relleno(Colors.white.withValues(alpha: .16 + .4 * vaho)),
    );
    canvas.save();
    canvas.clipPath(bolsa);
    // Arrugas del plástico.
    final arruga = _trazo(const Color(0x3394A3B8), .6 * s);
    for (final (a, b, c) in const [
      (Offset(26, 50), Offset(30, 62), Offset(27, 76)),
      (Offset(74, 46), Offset(70, 60), Offset(74, 74)),
      (Offset(40, 32), Offset(50, 36), Offset(60, 32)),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx * s, a.dy * s)
          ..quadraticBezierTo(b.dx * s, b.dy * s, c.dx * s, c.dy * s),
        arruga,
      );
    }
    // El agua que se junta abajo, si se empaña mucho.
    if (vaho > .4) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50, 95),
          width: 40 * s * vaho,
          height: 7 * s * vaho,
        ),
        _relleno(_agua.withValues(alpha: .35)),
      );
    }
    canvas.restore();
    canvas.drawPath(bolsa, _trazo(const Color(0xFF94A3B8), 1 * s));
    // Brillos del plástico.
    canvas.drawPath(
      Path()
        ..moveTo(25 * s, 72 * s)
        ..quadraticBezierTo(23 * s, 42 * s, 38 * s, 33 * s),
      _trazo(Colors.white.withValues(alpha: .85), 1.6 * s),
    );
    canvas.drawPath(
      Path()
        ..moveTo(75 * s, 50 * s)
        ..quadraticBezierTo(76 * s, 58 * s, 75 * s, 64 * s),
      _trazo(Colors.white.withValues(alpha: .6), 1.2 * s),
    );
    // La cuerda roja con su lazo.
    canvas.drawLine(
      p(45, 96.5),
      p(55, 96.5),
      _trazo(const Color(0xFFE11D48), 2 * s),
    );
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50 + lado * 3.6, 94.6),
          width: 5 * s,
          height: 3 * s,
        ),
        _trazo(const Color(0xFFE11D48), 1.1 * s),
      );
      canvas.drawLine(
        p(50, 96.5),
        p(50 + lado * 3, 101),
        _trazo(const Color(0xFFE11D48), 1.1 * s),
      );
    }
    // Las gotas que se forman dentro de la bolsa.
    final rnd = math.Random(11);
    final cuantas = (vaho * 22).round();
    for (var i = 0; i < 22; i++) {
      final x = 25 + rnd.nextDouble() * 50;
      final y = 36 + rnd.nextDouble() * 50;
      if (i >= cuantas) continue;
      final g = (2.6 + rnd.nextDouble() * 1.4) * s;
      final o = p(x, y);
      canvas.drawOval(
        Rect.fromCenter(center: o, width: g * .8, height: g),
        _relleno(_agua.withValues(alpha: .45)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: o, width: g * .8, height: g),
        _trazo(_agua.withValues(alpha: .8), .35 * s),
      );
      canvas.drawCircle(
        o - Offset(g * .15, g * .2),
        g * .14,
        _relleno(Colors.white.withValues(alpha: .9)),
      );
    }
  }

  @override
  bool shouldRepaint(PintorBolsa old) =>
      old.planta != planta || old.gotas != gotas;
}

// --- Difícil: los dos vasos ---

/// Dónde está cada sitio de la planta (en un cuadro de 100 × 110) y dónde se
/// une al tallo.
const sitiosPlantaSavia = {
  'raiz': (Offset(50, 104), 96.0),
  'hojas': (Offset(24, 36), 40.0),
  'fruto': (Offset(76, 62), 58.0),
  'brote': (Offset(50, 10), 16.0),
};

/// El camino de la savia de [desde] a [hacia] por el lado de [vaso] del
/// tallo (el xilema a la izquierda, el floema a la derecha).
Path caminoSavia(String desde, String hacia, String vaso, double s) {
  final lado = vaso == 'xilema' ? -2.6 : 2.6;
  final (a, ya) = sitiosPlantaSavia[desde]!;
  final (b, yb) = sitiosPlantaSavia[hacia]!;
  return Path()
    ..moveTo(a.dx * s, a.dy * s)
    ..lineTo((50 + lado) * s, ya * s)
    ..lineTo((50 + lado) * s, yb * s)
    ..lineTo(b.dx * s, b.dy * s);
}

/// Un tubo de savia de [a] a [b]: el xilema con anillos (es leñoso) y el
/// floema con tabiques de cribas.
void _tubo(
  Canvas canvas,
  Offset a,
  Offset b,
  double g,
  Color color, {
  required bool xilema,
}) {
  final d = b - a;
  final largo = d.distance;
  final u = d / largo;
  final n = Offset(-u.dy, u.dx);
  canvas.drawLine(a, b, _trazo(_oscuro(color, .35), g * 1.35));
  canvas.drawLine(a, b, _trazo(_claro(color, .55), g));
  canvas.drawLine(
    a - n * g * .2,
    b - n * g * .2,
    _trazo(Colors.white.withValues(alpha: .5), g * .25),
  );
  final paso = g * (xilema ? 1.1 : 2.6);
  final marca = _trazo(_oscuro(color, .1).withValues(alpha: .8), g * .22);
  for (var k = paso / 2; k < largo; k += paso) {
    final o = a + u * k;
    if (xilema) {
      canvas.drawLine(
        o - n * g * .45 - u * g * .2,
        o + n * g * .45 + u * g * .2,
        marca,
      );
    } else {
      canvas.drawLine(o - n * g * .5, o + n * g * .5, marca);
      for (final f in const [-.25, .25]) {
        canvas.drawCircle(o + n * g * f, g * .08, _relleno(_oscuro(color, .3)));
      }
    }
  }
}

/// La planta con sus dos redes de vasos. Mientras [t] va de 0 a 1, la gota
/// de [carga] viaja de [desde] a [hacia] por [vaso].
class PintorVasos extends CustomPainter {
  const PintorVasos({
    required this.carga,
    required this.desde,
    required this.hacia,
    this.vaso,
    this.t = 0,
  });

  final String carga;
  final String desde;
  final String hacia;
  final String? vaso;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    // El suelo, cortado.
    final suelo = Rect.fromLTRB(0, 92 * s, 100 * s, 110 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFFD9BA8C), Color(0xFFB48C5E)]),
    );
    final rnd = math.Random(2);
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        p(rnd.nextDouble() * 100, 94 + rnd.nextDouble() * 16),
        (.4 + rnd.nextDouble() * .6) * s,
        _relleno(const Color(0x40765A36)),
      );
    }
    canvas.drawLine(
      p(0, 92),
      p(100, 92),
      _trazo(const Color(0xFF7A5A33), .8 * s),
    );
    for (var x = 4.0; x < 100; x += 7) {
      if ((x - 50).abs() < 8) continue;
      for (final d in const [-1.0, 0.0, 1.0]) {
        canvas.drawLine(
          p(x, 92),
          p(x + d * 1.2, 89.5 - d.abs() * .6),
          _trazo(const Color(0xFF6FA34A), .6 * s),
        );
      }
    }
    // Las raíces.
    for (final (b, g) in const [
      (Offset(50, 109), 3.0),
      (Offset(38, 108), 2.2),
      (Offset(62, 108), 2.2),
      (Offset(30, 101), 1.6),
      (Offset(70, 101), 1.6),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(50 * s, 95 * s)
          ..quadraticBezierTo(
            (50 + (b.dx - 50) * .3) * s,
            (b.dy - 4) * s,
            b.dx * s,
            b.dy * s,
          ),
        g * s,
        .6 * s,
        const Color(0xFFD8BE96),
        borde: const Color(0xFF8C6A42),
      );
    }

    // El tallo y las ramas, verdes.
    const verde = Color(0xFF8DB86B);
    for (final (a, b) in const [
      (Offset(50, 41), Offset(27, 36)),
      (Offset(50, 58), Offset(72, 60)),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(a.dx * s, a.dy * s)
          ..lineTo(b.dx * s, b.dy * s),
        6 * s,
        4.6 * s,
        verde,
        brillo: false,
      );
    }
    final tallo = RRect.fromLTRBR(
      45 * s,
      12 * s,
      55 * s,
      98 * s,
      Radius.circular(4 * s),
    );
    canvas.drawRRect(
      tallo,
      _degradado(
        tallo.outerRect,
        const [Color(0xFFB5D896), verde, Color(0xFF5E8F3F)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(tallo, _trazo(const Color(0xFF4F7A33), .8 * s));
    // La ventana: el tallo abierto para ver los vasos.
    final ventana = RRect.fromLTRBR(
      46.2 * s,
      14 * s,
      53.8 * s,
      96 * s,
      Radius.circular(3 * s),
    );
    canvas.drawRRect(ventana, _relleno(const Color(0xFFEFF7E2)));
    canvas.drawRRect(ventana, _trazo(const Color(0xFF6E9A4E), .5 * s));
    // La madera por dentro y la corteza por fuera, con sus vasos, del mismo
    // color: lo que viaja por ellos se ve al moverse.
    canvas.drawRRect(
      RRect.fromLTRBR(46.2 * s, 14 * s, 50 * s, 96 * s, Radius.circular(3 * s)),
      _relleno(const Color(0xFFF3E3BC)),
    );
    _tubo(
      canvas,
      p(47.4, 15),
      p(47.4, 96),
      1.8 * s,
      colorVasoLenoso,
      xilema: true,
    );
    _tubo(
      canvas,
      p(52.6, 15),
      p(52.6, 96),
      1.8 * s,
      colorVasoLiberiano,
      xilema: false,
    );
    for (final (dy, color, xil) in const [
      (-1.0, colorVasoLenoso, true),
      (1.0, colorVasoLiberiano, false),
    ]) {
      _tubo(
        canvas,
        p(47.4, 40 + dy),
        p(28, 36 + dy),
        1.1 * s,
        color,
        xilema: xil,
      );
      _tubo(
        canvas,
        p(52.6, 58 + dy),
        p(72, 60 + dy),
        1.1 * s,
        color,
        xilema: xil,
      );
    }

    // Hojas, fruto y brote.
    for (final (x, y, a, l) in const [
      (27.0, 36.0, math.pi + .3, 19.0),
      (27.0, 36.0, math.pi - .65, 17.0),
      (29.0, 37.0, math.pi + 1.05, 15.0),
    ]) {
      _hoja(canvas, p(x, y), l * s, a);
    }
    // Un tomate con su cáliz verde y brillo.
    final fruto = p(76, 66);
    canvas.drawLine(
      p(72, 60),
      p(75.5, 59.5),
      _trazo(const Color(0xFF5E8F3F), 1.4 * s),
    );
    canvas.drawOval(
      Rect.fromCenter(center: fruto, width: 15.5 * s, height: 13.5 * s),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.45),
          colors: const [
            Color(0xFFFF7A6B),
            Color(0xFFE53935),
            Color(0xFFA51B1B),
          ],
          stops: const [0, .55, 1],
        ).createShader(Rect.fromCircle(center: fruto, radius: 7.5 * s)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: fruto, width: 15.5 * s, height: 13.5 * s),
      _trazo(const Color(0xFF8E1B1B), .6 * s),
    );
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * math.pi * 2 / 5;
      canvas.drawLine(
        fruto - Offset(0, 6 * s),
        fruto -
            Offset(0, 6 * s) +
            Offset(math.cos(a), math.sin(a) * .5) * 3.6 * s,
        _trazo(const Color(0xFF3F7A2A), 1.1 * s),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: fruto + Offset(-3 * s, -2.4 * s),
        width: 3 * s,
        height: 2 * s,
      ),
      _relleno(Colors.white.withValues(alpha: .6)),
    );
    // El brote: dos hojitas tiernas plegadas.
    for (final a in const [-math.pi / 2 - .45, -math.pi / 2 + .45]) {
      _hoja(
        canvas,
        p(50, 13),
        8.5 * s,
        a,
        color: const Color(0xFFA6D86E),
        anchura: .32,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: p(50, 11), width: 3 * s, height: 5 * s),
      _relleno(const Color(0xFF8BC34A)),
    );

    // La gota de savia.
    final color = carga == 'agua' ? _agua : _azucar;
    final v = vaso;
    Offset donde;
    if (v != null && t > 0 && carga == 'agua') {
      // Arriba, el agua se evapora por las hojas y tira de la de abajo.
      for (final (x, y) in const [(12.0, 30.0), (16.0, 44.0), (8.0, 37.0)]) {
        final f = (_ease(t) * 1.6 + x / 20) % 1;
        canvas.drawCircle(
          p(x - f * 6, y - f * 5),
          (1.2 + f * 1.4) * s,
          _relleno(Colors.white.withValues(alpha: .85 * (1 - f))),
        );
      }
    }
    if (v != null && t > 0 && carga == 'azucar') {
      // El azúcar entra en el vaso desde las hojas, y el agua tras él.
      for (var k = 0; k < 3; k++) {
        final f = (_ease(t) + k / 3) % 1;
        canvas.drawRect(
          Rect.fromCenter(
            center: p(30 + f * 18, 38 + f * 2),
            width: 1.6 * s,
            height: 1.6 * s,
          ),
          _relleno(_azucar),
        );
      }
    }
    if (v != null && t > 0) {
      final m = caminoSavia(desde, hacia, v, s).computeMetrics().first;
      donde = m.getTangentForOffset(m.length * _ease(t))!.position;
      final hecho = m.extractPath(0, m.length * _ease(t));
      canvas.drawPath(
        hecho,
        _trazo(Colors.white.withValues(alpha: .8), 3.6 * s),
      );
      canvas.drawPath(hecho, _trazo(color, 2.2 * s));
    } else {
      donde = sitiosPlantaSavia[desde]!.$1 * s;
    }
    // El destino, marcado con un aro de puntos.
    final destino = sitiosPlantaSavia[hacia]!.$1 * s;
    canvas.drawCircle(
      destino,
      8 * s,
      _relleno(Colors.white.withValues(alpha: .25)),
    );
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi * 2 / 16;
      canvas.drawArc(
        Rect.fromCircle(center: destino, radius: 8 * s),
        a,
        math.pi / 16,
        false,
        _trazo(const Color(0xFF0F172A).withValues(alpha: .6), 1 * s),
      );
    }
    canvas.drawCircle(
      donde + Offset(.4 * s, .6 * s),
      4.4 * s,
      _relleno(const Color(0x33000000)),
    );
    canvas.drawCircle(
      donde,
      4.2 * s,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.4),
          colors: [_claro(color, .5), color, _oscuro(color, .2)],
        ).createShader(Rect.fromCircle(center: donde, radius: 4.2 * s)),
    );
    canvas.drawCircle(donde, 4.2 * s, _trazo(Colors.white, 1 * s));
    canvas.drawCircle(
      donde - Offset(1.4 * s, 1.4 * s),
      1 * s,
      _relleno(Colors.white.withValues(alpha: .8)),
    );
  }

  @override
  bool shouldRepaint(PintorVasos old) =>
      old.carga != carga ||
      old.desde != desde ||
      old.hacia != hacia ||
      old.vaso != vaso ||
      old.t != t;
}

// --- Difícil: el anillado ---

/// Un arbolito con un anillo de corteza quitado a media altura.
///
/// [resultado] es cómo queda unas semanas después (`abultada`, `seca` o
/// `igual`), o null recién anillado; [progreso] va de 0 a 1 hasta él.
class PintorAnillado extends CustomPainter {
  const PintorAnillado({this.resultado, this.progreso = 1});

  final String? resultado;
  final double progreso;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final t = resultado == null ? 0.0 : _ease(progreso);
    final seca = resultado == 'seca' ? t : 0.0;
    final bulto = resultado == 'abultada' ? t : 0.0;
    // El suelo, con hierba.
    final suelo = Rect.fromLTRB(0, 98 * s, 100 * s, 112 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, [
        Color.lerp(const Color(0xFFB9D58A), const Color(0xFFD6C79A), seca)!,
        Color.lerp(const Color(0xFF94B865), const Color(0xFFC2AE7C), seca)!,
      ]),
    );
    for (var x = 3.0; x < 100; x += 6) {
      if ((x - 50).abs() < 9) continue;
      for (final d in const [-1.0, 0.0, 1.0]) {
        canvas.drawLine(
          p(x, 99),
          p(x + d * 1.4, 96 - d.abs() * .8),
          _trazo(
            Color.lerp(const Color(0xFF6FA34A), const Color(0xFFB09A6A), seca)!,
            .7 * s,
          ),
        );
      }
    }
    const corteza = Color(0xFF8D6E63);
    // Las ramas de la copa, por detrás de las hojas.
    for (final (a, b) in const [
      (Offset(50, 34), Offset(32, 24)),
      (Offset(50, 32), Offset(68, 22)),
      (Offset(50, 30), Offset(50, 12)),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(a.dx * s, a.dy * s)
          ..lineTo(b.dx * s, b.dy * s),
        3.4 * s,
        1.4 * s,
        corteza,
        brillo: false,
      );
    }
    // El tronco, con el pie ensanchado y el bulto justo encima del anillo.
    final tronco = Path()
      ..moveTo(40 * s, 100 * s)
      ..quadraticBezierTo(45 * s, 97 * s, 45 * s, 90 * s)
      ..lineTo(45 * s, 74 * s)
      ..lineTo(45 * s, 66 * s)
      ..quadraticBezierTo((45 - 6 * bulto) * s, 61 * s, 45 * s, 54 * s)
      ..lineTo(46 * s, 30 * s)
      ..lineTo(54 * s, 30 * s)
      ..lineTo(55 * s, 54 * s)
      ..quadraticBezierTo((55 + 6 * bulto) * s, 61 * s, 55 * s, 66 * s)
      ..lineTo(55 * s, 90 * s)
      ..quadraticBezierTo(55 * s, 97 * s, 60 * s, 100 * s)
      ..close();
    canvas.drawPath(
      tronco,
      _degradado(
        Rect.fromLTRB(39 * s, 30 * s, 61 * s, 100 * s),
        const [Color(0xFFB0907E), corteza, Color(0xFF5D4037)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.save();
    canvas.clipPath(tronco);
    // Grietas de la corteza.
    final grieta = _trazo(const Color(0xFF4E342E), .5 * s);
    final rnd = math.Random(8);
    for (var i = 0; i < 14; i++) {
      final x = 45.5 + rnd.nextDouble() * 9;
      final y = 32 + rnd.nextDouble() * 64;
      canvas.drawPath(
        Path()
          ..moveTo(x * s, y * s)
          ..quadraticBezierTo((x + .8) * s, (y + 3) * s, x * s, (y + 6) * s),
        grieta,
      );
    }
    // El bulto: la corteza hinchada, más clara y con su brillo.
    if (bulto > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50, 60.5),
          width: (10 + 11 * bulto) * s,
          height: 11 * s,
        ),
        _relleno(const Color(0xFFA1887F).withValues(alpha: .6 * bulto)),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: p(48, 60.5),
          width: (8 + 9 * bulto) * s,
          height: 8 * s,
        ),
        math.pi * .8,
        math.pi * .5,
        false,
        _trazo(Colors.white.withValues(alpha: .35 * bulto), .9 * s),
      );
    }
    canvas.restore();
    canvas.drawPath(tronco, _trazo(const Color(0xFF4E342E), .7 * s));
    // El anillo sin corteza: se ve la madera, con sus vetas.
    final anillo = RRect.fromLTRBR(
      44.6 * s,
      66 * s,
      55.4 * s,
      74 * s,
      Radius.circular(.8 * s),
    );
    canvas.drawRRect(
      anillo,
      _degradado(
        anillo.outerRect,
        const [Color(0xFFFFF1D6), Color(0xFFF3DFC1), Color(0xFFD9BE96)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    for (final x in const [47.0, 49.4, 51.6, 53.6]) {
      canvas.drawLine(
        p(x, 66.6),
        p(x + .3, 73.4),
        _trazo(const Color(0xFFC9A77A), .4 * s),
      );
    }
    // Los bordes de la corteza cortada.
    for (final y in const [66.0, 74.0]) {
      canvas.drawLine(
        p(44.6, y),
        p(55.4, y),
        _trazo(const Color(0xFF3E2723), 1 * s),
      );
    }
    // La copa: grupos de hojas con luz y sombra.
    final hoja = Color.lerp(_verde, const Color(0xFFB08850), seca)!;
    final encoge = 1 - .15 * seca;
    final grupos = const [
      (32.0, 30.0, 14.0),
      (68.0, 30.0, 14.0),
      (50.0, 20.0, 18.0),
      (40.0, 12.0, 12.0),
      (60.0, 12.0, 12.0),
    ];
    for (final (x, y, r) in grupos) {
      canvas.drawCircle(
        p(x, y + 4 * seca),
        (r * encoge + .9) * s,
        _relleno(_oscuro(hoja, .45)),
      );
    }
    for (final (x, y, r) in grupos) {
      final o = p(x, y + 4 * seca);
      canvas.drawCircle(
        o,
        r * s * encoge,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.35, -.45),
            colors: [_claro(hoja, .25), hoja, _oscuro(hoja, .25)],
          ).createShader(Rect.fromCircle(center: o, radius: r * s)),
      );
    }
    // Hojitas sueltas sobre la copa.
    final rnd2 = math.Random(4);
    for (final (x, y, r) in grupos) {
      for (var k = 0; k < 6; k++) {
        final a = rnd2.nextDouble() * math.pi * 2;
        final d = math.sqrt(rnd2.nextDouble()) * r * .7 * encoge;
        final o = p(x + math.cos(a) * d, y + 4 * seca + math.sin(a) * d);
        canvas.drawOval(
          Rect.fromCenter(center: o, width: 3 * s, height: 1.8 * s),
          _relleno(
            (math.sin(a) < 0 ? _claro(hoja, .35) : _oscuro(hoja, .2))
                .withValues(alpha: .8),
          ),
        );
      }
    }
    // Hojas secas caídas en el suelo.
    if (seca > 0) {
      for (final (x, a) in const [
        (20.0, .3),
        (34.0, -.4),
        (66.0, .5),
        (80.0, -.2),
      ]) {
        _hoja(
          canvas,
          p(x, 103),
          7 * s * seca,
          a,
          color: const Color(0xFFB08850),
          nervio: const Color(0xFF8D6E63),
          rizo: .5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorAnillado old) =>
      old.resultado != resultado || old.progreso != progreso;
}

// --- Difícil: los gases de la hoja ---

/// El corte de una hoja, de día o de noche: arriba el cielo, en medio las
/// células con sus cloroplastos y los huecos de aire, y abajo un estoma
/// abierto. Los gases ya tocados ([gases]) se ven entrando o saliendo por
/// el estoma; [nuevo] es el que está pasando, con su [t].
class PintorHojaGases extends CustomPainter {
  const PintorHojaGases({
    required this.momento,
    this.gases = const {},
    this.nuevo,
    this.t = 0,
  });

  final String momento;
  final Set<String> gases;
  final String? nuevo;
  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 66.0;

  /// Por dónde pasa cada gas, de fuera adentro: desde el aire de abajo,
  /// por el estoma, hasta un hueco de la hoja.
  static List<Offset> _camino(String gas) {
    final o2 = gas.startsWith('o2');
    final x = o2 ? 30.0 : 70.0;
    return [
      Offset(x, 63),
      Offset((x + 50) / 2, 58),
      const Offset(50, 50.5),
      Offset(o2 ? 41 : 59, 44),
      Offset(o2 ? 34 : 66, 40),
    ];
  }

  static Offset _en(List<Offset> pts, double f) {
    final tramos = pts.length - 1;
    final x = (f.clamp(0.0, 1.0) * tramos);
    final i = math.min(x.floor(), tramos - 1);
    return Offset.lerp(pts[i], pts[i + 1], x - i)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final dia = momento == 'dia';
    final marco = RRect.fromLTRBR(
      0,
      0,
      100 * s,
      alto * s,
      Radius.circular(6 * s),
    );
    canvas.save();
    canvas.clipRRect(marco);
    // Cielo arriba y aire abajo.
    final cielo = Rect.fromLTRB(0, 0, 100 * s, 20 * s);
    canvas.drawRect(
      cielo,
      _degradado(
        cielo,
        dia
            ? const [Color(0xFF8ECDF7), Color(0xFFD6EEFD)]
            : const [Color(0xFF0B1226), Color(0xFF22345A)],
      ),
    );
    final abajo = Rect.fromLTRB(0, 52 * s, 100 * s, alto * s);
    canvas.drawRect(
      abajo,
      _degradado(
        abajo,
        dia
            ? const [Color(0xFFE6F4FC), Color(0xFFCFE8F8)]
            : const [Color(0xFF1B2A48), Color(0xFF111B33)],
      ),
    );
    if (dia) {
      final sol = p(88, 8);
      canvas.drawCircle(
        sol,
        12 * s,
        _relleno(const Color(0xFFFFF3B0).withValues(alpha: .5)),
      );
      canvas.drawCircle(
        sol,
        6 * s,
        _degradado(Rect.fromCircle(center: sol, radius: 6 * s), const [
          Color(0xFFFFE066),
          Color(0xFFF59E0B),
        ]),
      );
      // Rayos que entran en la hoja.
      for (final x in const [20.0, 42.0, 64.0]) {
        canvas.drawPath(
          Path()
            ..moveTo((x + 10) * s, 0)
            ..lineTo((x + 14) * s, 0)
            ..lineTo((x + 4) * s, 30 * s)
            ..lineTo(x * s, 30 * s)
            ..close(),
          _relleno(const Color(0x33FFF3B0)),
        );
      }
    } else {
      final o = p(88, 9);
      final luna = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: o, radius: 5 * s)),
        Path()..addOval(
          Rect.fromCircle(
            center: o + Offset(2.2 * s, -1.8 * s),
            radius: 4.4 * s,
          ),
        ),
      );
      canvas.drawPath(luna, _relleno(const Color(0xFFFFF7D6)));
      for (final (x, y) in const [
        (10.0, 6.0),
        (30.0, 12.0),
        (54.0, 5.0),
        (72.0, 14.0),
      ]) {
        canvas.drawCircle(
          p(x, y),
          .55 * s,
          _relleno(Colors.white.withValues(alpha: .8)),
        );
      }
    }
    // La hoja, por dentro.
    final hoja = Rect.fromLTRB(0, 20 * s, 100 * s, 52 * s);
    canvas.drawRect(
      hoja,
      _relleno(dia ? const Color(0xFFCFE3B0) : const Color(0xFF7E9670)),
    );
    final pared = _trazo(
      dia ? const Color(0xFF6E9A4E) : const Color(0xFF3F5A3A),
      .4 * s,
    );
    final cloro = dia ? const Color(0xFF2E9E3E) : const Color(0xFF2F5E36);
    // Piel de arriba.
    for (var x = 0.0; x < 100; x += 6) {
      final r = Rect.fromLTRB(x * s, 20 * s, (x + 6) * s, 23 * s);
      canvas.drawRect(
        r,
        _relleno(dia ? const Color(0xFFEFF7E2) : const Color(0xFFA9B8A0)),
      );
      canvas.drawRect(r, pared);
    }
    // Células en empalizada, llenas de cloroplastos.
    for (var x = .5; x < 100; x += 4.4) {
      final r = RRect.fromLTRBR(
        x * s,
        23.4 * s,
        (x + 3.8) * s,
        33.4 * s,
        Radius.circular(1.6 * s),
      );
      canvas.drawRRect(
        r,
        _relleno(dia ? const Color(0xFFB9DA8E) : const Color(0xFF6F8A60)),
      );
      canvas.drawRRect(r, pared);
      for (var k = 0; k < 4; k++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: p(x + (k.isEven ? 1.2 : 2.6), 25.2 + k * 2.3),
            width: 1.6 * s,
            height: 1.1 * s,
          ),
          _relleno(cloro),
        );
      }
    }
    // Células esponjosas con huecos de aire entre ellas.
    final rnd = math.Random(4);
    for (var i = 0; i < 26; i++) {
      final q = p(
        2 + (i % 13) * 7.8 + (i ~/ 13) * 3.6,
        37.5 + (i ~/ 13) * 6.4 + rnd.nextDouble(),
      );
      if ((q.dx / s - 50).abs() < 5 && q.dy / s > 41) continue;
      canvas.drawOval(
        Rect.fromCenter(center: q, width: 5.6 * s, height: 4.2 * s),
        _relleno(dia ? const Color(0xFFB2D38A) : const Color(0xFF6A8460)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: q, width: 5.6 * s, height: 4.2 * s),
        pared,
      );
      canvas.drawCircle(q + Offset(.8 * s, 0), .55 * s, _relleno(cloro));
      canvas.drawCircle(q - Offset(1 * s, .6 * s), .55 * s, _relleno(cloro));
    }
    // Piel de abajo, con el estoma en medio.
    for (var x = 0.0; x < 100; x += 6) {
      if ((x + 3 - 50).abs() < 6) continue;
      final r = Rect.fromLTRB(x * s, 49 * s, (x + 6) * s, 52 * s);
      canvas.drawRect(
        r,
        _relleno(dia ? const Color(0xFFEFF7E2) : const Color(0xFFA9B8A0)),
      );
      canvas.drawRect(r, pared);
    }
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50 + lado * 2.6, 50.5),
          width: 4 * s,
          height: 3.6 * s,
        ),
        _relleno(dia ? const Color(0xFF7CB342) : const Color(0xFF4F7A3A)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: p(50 + lado * 2.6, 50.5),
          width: 4 * s,
          height: 3.6 * s,
        ),
        _trazo(const Color(0xFF2E5A1C), .4 * s),
      );
    }
    canvas.restore();
    canvas.drawRRect(marco, _trazo(const Color(0x33000000), .5 * s));

    // Los gases: un rastro de puntos por su camino y la molécula.
    void gas(String id, double f) {
      final pts = [for (final q in _camino(id)) q * s];
      final entra = id.endsWith('entra');
      final rastro = _trazo(
        (dia ? const Color(0xFF334155) : Colors.white).withValues(alpha: .55),
        .45 * s,
      );
      const n = 18;
      for (var k = 0; k < n; k++) {
        final g = k / (n - 1);
        if (g > f) break;
        final at = entra ? g : 1 - g;
        canvas.drawCircle(_en(pts, at), .35 * s, _relleno(rastro.color));
      }
      // Una flecha en el rastro dice hacia dónde va.
      if (f > .3) {
        final a = _en(pts, entra ? .18 : .3);
        final b = _en(pts, entra ? .3 : .18);
        final d = (b - a) / (b - a).distance;
        final n = Offset(-d.dy, d.dx);
        canvas.drawPath(
          Path()
            ..moveTo(
              (b - d * 2 * s + n * 1.6 * s).dx,
              (b - d * 2 * s + n * 1.6 * s).dy,
            )
            ..lineTo(b.dx, b.dy)
            ..lineTo(
              (b - d * 2 * s - n * 1.6 * s).dx,
              (b - d * 2 * s - n * 1.6 * s).dy,
            ),
          _trazo(rastro.color, .6 * s),
        );
      }
      final donde = _en(pts, entra ? f : 1 - f);
      moleculaGas(canvas, donde, 3.4 * s, co2: id.startsWith('co2'));
    }

    for (final g in gases) {
      gas(g, 1);
    }
    final n = nuevo;
    if (n != null && !gases.contains(n)) gas(n, _ease(t));
  }

  @override
  bool shouldRepaint(PintorHojaGases old) =>
      old.momento != momento ||
      old.gases.length != gases.length ||
      old.nuevo != nuevo ||
      old.t != t;
}

// --- Fácil: solo las hojas ---

/// La planta de la maceta a la que solo se le mojan las hojas: la tierra
/// sigue seca y las hojas, con gotas. Con [resultado] (`seca`, `crece` o
/// `igual`) se ve cómo está una semana después, según [progreso].
class PintorSoloHojas extends CustomPainter {
  const PintorSoloHojas({this.resultado, this.progreso = 1});

  final String? resultado;
  final double progreso;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 112.0;

  @override
  void paint(Canvas canvas, Size size) {
    final r = resultado;
    final t = r == null ? 0.0 : _ease(progreso);
    final k = math.min(size.width / 100, size.height / PintorPlantaMaceta.alto);
    canvas.save();
    canvas.translate(
      (size.width - 100 * k) / 2,
      size.height - PintorPlantaMaceta.alto * k,
    );
    if (r == 'crece') {
      // Crece desde el pie de la maceta.
      final pie = Offset(50 * k, PintorPlantaMaceta.alto * k);
      canvas.translate(pie.dx, pie.dy);
      canvas.scale(1 + .14 * t);
      canvas.translate(-pie.dx, -pie.dy);
    }
    final lienzo = Size(100 * k, PintorPlantaMaceta.alto * k);
    PintorPlantaMaceta(mustia: r == 'seca' ? t : 0).paint(canvas, lienzo);
    // Gotas sobre las hojas, que resbalan y se van al pasar los días.
    final hojas = PintorPlantaMaceta.zona('hojas');
    final quedan = r == null ? 1.0 : 1 - t;
    if (quedan > 0) {
      final rnd = math.Random(5);
      for (var i = 0; i < 9; i++) {
        final q = Offset(
          hojas.left + 8 + rnd.nextDouble() * (hojas.width - 16),
          hojas.top + 6 + rnd.nextDouble() * (hojas.height - 14),
        );
        _gota(
          canvas,
          (q + Offset(0, 6 * (1 - quedan))) * k,
          4.2 * k,
          _agua.withValues(alpha: .85 * quedan),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorSoloHojas old) =>
      old.resultado != resultado || old.progreso != progreso;
}

// --- Medio: el tirón del agua ---

/// Una planta con su tallo abierto para ver un vaso lleno de agua. Arriba,
/// las hojas sueltan vapor. Al acertar ([t] de 0 a 1), el agua del vaso
/// sube y entra más por la raíz.
class PintorTiron extends CustomPainter {
  const PintorTiron({this.t = 0});

  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 80.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final u = _ease(t);
    // Aire y suelo.
    final aire = Rect.fromLTRB(0, 0, 100 * s, 58 * s);
    canvas.drawRect(
      aire,
      _degradado(aire, const [Color(0xFFDDF1FD), Color(0xFFF4FBFF)]),
    );
    final suelo = Rect.fromLTRB(0, 58 * s, 100 * s, 80 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFF8D6E4F), Color(0xFF5D4330)]),
    );
    final rnd = math.Random(3);
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        p(rnd.nextDouble() * 100, 60 + rnd.nextDouble() * 20),
        (.3 + rnd.nextDouble() * .5) * s,
        _relleno(const Color(0x33000000)),
      );
    }
    // Agua entre la tierra, que la raíz va bebiendo.
    for (final (x, y) in const [
      (30.0, 66.0),
      (66.0, 70.0),
      (42.0, 75.0),
      (58.0, 64.0),
    ]) {
      _gota(canvas, p(x, y), 3.2 * s, _agua.withValues(alpha: .75));
    }
    // Raíces.
    for (final (b, g) in const [
      (Offset(50, 78), 2.6),
      (Offset(38, 74), 1.8),
      (Offset(62, 75), 1.8),
      (Offset(30, 68), 1.2),
      (Offset(70, 67), 1.2),
    ]) {
      _rama(
        canvas,
        Path()
          ..moveTo(50 * s, 60 * s)
          ..quadraticBezierTo(
            (50 + (b.dx - 50) * .3) * s,
            (b.dy - 3) * s,
            b.dx * s,
            b.dy * s,
          ),
        g * s,
        .5 * s,
        const Color(0xFFD8BE96),
        borde: const Color(0xFF8C6A42),
      );
    }
    // Hojas.
    for (final (x, y, a, l) in const [
      (48.0, 18.0, math.pi + .35, 20.0),
      (52.0, 14.0, -.35, 20.0),
      (48.0, 30.0, math.pi - .25, 17.0),
      (52.0, 26.0, .2, 17.0),
    ]) {
      _hoja(canvas, p(x, y), l * s, a);
    }
    // Tallo con una ventana para ver el vaso.
    final tallo = RRect.fromLTRBR(
      45 * s,
      10 * s,
      55 * s,
      62 * s,
      Radius.circular(4 * s),
    );
    canvas.drawRRect(
      tallo,
      _degradado(
        tallo.outerRect,
        const [Color(0xFFB5D896), _tallo, Color(0xFF4F7A33)],
        desde: Alignment.centerLeft,
        hasta: Alignment.centerRight,
      ),
    );
    canvas.drawRRect(tallo, _trazo(const Color(0xFF4F7A33), .6 * s));
    final vaso = RRect.fromLTRBR(
      47.6 * s,
      12 * s,
      52.4 * s,
      66 * s,
      Radius.circular(2.4 * s),
    );
    canvas.drawRRect(vaso, _relleno(const Color(0xFFF1F7EA)));
    canvas.save();
    canvas.clipRRect(vaso);
    // El agua del vaso, en una columna que sube sin romperse.
    canvas.drawRect(
      Rect.fromLTRB(47.6 * s, 12 * s, 52.4 * s, 66 * s),
      _relleno(_agua.withValues(alpha: .55)),
    );
    for (var k = 0; k < 9; k++) {
      final y = 64 - ((k * 6 + u * 24) % 54);
      _gota(canvas, p(50, y), 2.8 * s, _claro(_agua, .35));
    }
    canvas.restore();
    // Anillos del vaso.
    for (var y = 14.0; y < 64; y += 2.4) {
      canvas.drawLine(
        p(47.8, y),
        p(52.2, y + .5),
        _trazo(const Color(0x55385C2A), .35 * s),
      );
    }
    canvas.drawRRect(vaso, _trazo(const Color(0xFF6E9A4E), .5 * s));
    // Vapor que sale de las hojas, en volutas que se alejan.
    for (final (x, y, dir) in const [
      (22.0, 14.0, -1.0),
      (30.0, 26.0, -1.0),
      (78.0, 8.0, 1.0),
      (70.0, 22.0, 1.0),
    ]) {
      for (var k = 0; k < 2; k++) {
        final f = (k * .5 + u) % 1;
        final o = p(x + dir * f * 6, y - f * 7);
        final alfa = (1 - f) * .75;
        canvas.drawCircle(
          o,
          (1.4 + f * 1.6) * s,
          _relleno(Colors.white.withValues(alpha: alfa)),
        );
        canvas.drawCircle(
          o,
          (1.4 + f * 1.6) * s,
          _trazo(const Color(0xFF94A3B8).withValues(alpha: alfa * .6), .3 * s),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorTiron old) => old.t != t;
}

// --- Medio: los estomas con calor ---

/// Una planta al sol en tierra seca y cuarteada y, en una lupa, la piel de
/// su hoja con dos estomas abiertos que sueltan vapor. Al acertar ([t] de
/// 0 a 1), los estomas se cierran.
class PintorEstomas extends CustomPainter {
  const PintorEstomas({this.t = 0});

  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 70.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final u = _ease(t);
    final cielo = Rect.fromLTRB(0, 0, 100 * s, 52 * s);
    canvas.drawRect(
      cielo,
      _degradado(cielo, const [Color(0xFFFDE7B0), Color(0xFFFFF7E6)]),
    );
    // Sol fuerte.
    final sol = p(14, 12);
    canvas.drawCircle(
      sol,
      13 * s,
      _relleno(const Color(0xFFFDE047).withValues(alpha: .25)),
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        sol + d * 7.5 * s,
        sol + d * 10.5 * s,
        _trazo(const Color(0xFFF59E0B), 1.1 * s),
      );
    }
    canvas.drawCircle(
      sol,
      6 * s,
      _degradado(Rect.fromCircle(center: sol, radius: 6 * s), const [
        Color(0xFFFFE066),
        Color(0xFFF59E0B),
      ]),
    );
    // Tierra seca, cuarteada.
    final suelo = Rect.fromLTRB(0, 52 * s, 100 * s, 70 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFFD4B483), Color(0xFFB08A58)]),
    );
    final grieta = _trazo(const Color(0xFF7A5A33), .45 * s);
    for (final x in const [6.0, 18.0, 30.0, 44.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x * s, 53 * s)
          ..lineTo((x + 2) * s, 58 * s)
          ..lineTo((x + .5) * s, 64 * s)
          ..moveTo((x + 2) * s, 58 * s)
          ..lineTo((x + 5) * s, 60 * s),
        grieta,
      );
    }
    // La planta.
    _rama(
      canvas,
      Path()
        ..moveTo(26 * s, 53 * s)
        ..quadraticBezierTo(25 * s, 40 * s, 27 * s, 28 * s),
      2.6 * s,
      1.8 * s,
      _tallo,
    );
    for (final (y, a) in const [
      (42.0, math.pi + .5),
      (38.0, -.5),
      (32.0, math.pi + .2),
      (29.0, -.2),
    ]) {
      _hoja(canvas, p(26.4, y), 12 * s, a, rizo: .15);
    }
    // La lupa sobre la piel de la hoja.
    final centro = p(70, 34);
    final radio = 27 * s;
    canvas.drawLine(
      p(31, 33),
      centro - Offset(radio, 0),
      _trazo(const Color(0xFF94A3B8), .7 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centro, radius: radio)),
    );
    canvas.drawCircle(centro, radio, _relleno(const Color(0xFFDDEFC6)));
    // Células de la piel, como piezas de puzle.
    final celda = _trazo(const Color(0xFF8DB36A), .45 * s);
    for (var fila = -3; fila <= 3; fila++) {
      for (var col = -3; col <= 3; col++) {
        final o =
            centro +
            Offset((col * 9 + (fila.isEven ? 0 : 4)) * s, fila * 8 * s);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 4.5 * s, o.dy - 4 * s)
            ..quadraticBezierTo(
              o.dx,
              o.dy - 5.4 * s,
              o.dx + 4.5 * s,
              o.dy - 4 * s,
            )
            ..quadraticBezierTo(
              o.dx + 5.6 * s,
              o.dy,
              o.dx + 4.5 * s,
              o.dy + 4 * s,
            )
            ..quadraticBezierTo(
              o.dx,
              o.dy + 2.8 * s,
              o.dx - 4.5 * s,
              o.dy + 4 * s,
            )
            ..quadraticBezierTo(
              o.dx - 3.4 * s,
              o.dy,
              o.dx - 4.5 * s,
              o.dy - 4 * s,
            ),
          celda,
        );
      }
    }
    // Dos estomas: células oclusivas como alubias alrededor del poro.
    final abierto = 1 - u;
    for (final o in [
      centro + Offset(-8 * s, -4 * s),
      centro + Offset(9 * s, 8 * s),
    ]) {
      final ancho = 6.6 * s;
      final hueco = (.4 + 2 * abierto) * s;
      for (final lado in const [-1.0, 1.0]) {
        final celula = Path()
          ..moveTo(o.dx - ancho, o.dy)
          ..quadraticBezierTo(
            o.dx,
            o.dy + lado * (hueco + 7 * s),
            o.dx + ancho,
            o.dy,
          )
          ..quadraticBezierTo(o.dx, o.dy + lado * hueco, o.dx - ancho, o.dy)
          ..close();
        canvas.drawPath(celula, _relleno(const Color(0xFF7CB342)));
        canvas.drawPath(celula, _trazo(const Color(0xFF33691E), .4 * s));
        for (final f in const [-.4, 0.0, .4]) {
          canvas.drawCircle(
            o + Offset(f * ancho, lado * (hueco + 2.2 * s)),
            .7 * s,
            _relleno(const Color(0xFF2E7D32)),
          );
        }
      }
      canvas.drawOval(
        Rect.fromCenter(center: o, width: ancho * 1.3, height: hueco * 1.6),
        _relleno(const Color(0xFF1B3A12)),
      );
      // Vapor que escapa mientras está abierto.
      if (abierto > .05) {
        for (var k = 0; k < 3; k++) {
          final q = o + Offset((k - 1) * 2 * s, -(3 + k * 2.6) * s);
          canvas.drawCircle(
            q,
            (1 + k * .4) * s,
            _relleno(Colors.white.withValues(alpha: .8 * abierto)),
          );
        }
      }
    }
    canvas.restore();
    canvas.drawCircle(centro, radio, _trazo(const Color(0xFF334155), 1.8 * s));
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio * .84),
      math.pi * 1.1,
      math.pi * .3,
      false,
      _trazo(Colors.white.withValues(alpha: .7), 1.2 * s),
    );
  }

  @override
  bool shouldRepaint(PintorEstomas old) => old.t != t;
}

// --- Difícil: el corte de una rama ---

/// El corte de una rama, de fuera adentro: corteza (con los vasos
/// liberianos por dentro), madera (con los leñosos) y médula. Si se ha
/// [elegido] una parte, al lado aparece una lupa con sus vasos vistos a lo
/// largo y lo que viaja por ellos, según [t].
class PintorCorteRama extends CustomPainter {
  const PintorCorteRama({this.elegido, this.t = 0});

  final String? elegido;
  final double t;

  /// Alto del dibujo para un ancho de 100.
  static const alto = 62.0;

  static const _centro = Offset(30, 31);

  /// Radios donde acaba cada parte, de dentro afuera.
  static const _medula = 6.0;
  static const _madera = 21.0;
  static const _corteza = 27.0;

  /// Qué parte hay en [local] (en píxeles, en un dibujo de tamaño [size]),
  /// o null si se toca fuera de la rama.
  static String? parteEn(Offset local, Size size) {
    final s = size.width / 100;
    final r = (local / s - _centro).distance;
    if (r <= _medula) return 'medula';
    if (r <= _madera) return 'madera';
    if (r <= _corteza + 1.5) return 'corteza';
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final c = _centro * s;
    final u = _ease(t);
    // Corteza: por fuera, dura y agrietada; por dentro, los vasos
    // liberianos, vivos.
    canvas.drawCircle(c, _corteza * s, _relleno(const Color(0xFF6D4C35)));
    canvas.drawCircle(
      c,
      (_corteza - 2.2) * s,
      _relleno(const Color(0xFF9C8455)),
    );
    final rnd = math.Random(9);
    for (var i = 0; i < 54; i++) {
      final a = i * math.pi * 2 / 54 + rnd.nextDouble() * .05;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawCircle(
        c + d * (_madera + 1.4 + rnd.nextDouble() * 2.6) * s,
        .55 * s,
        _relleno(const Color(0xFFC8B57A)),
      );
    }
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14 + .1;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * (_corteza - .2) * s,
        c + d * (_corteza - 2) * s,
        _trazo(const Color(0xFF3E2A1C), .5 * s),
      );
    }
    // Madera: anillos de crecimiento, radios y los poros de los vasos.
    canvas.drawCircle(
      c,
      _madera * s,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFF3DFAE), Color(0xFFE2C487)],
        ).createShader(Rect.fromCircle(center: c, radius: _madera * s)),
    );
    for (final r in const [9.5, 13.0, 16.5, 19.6]) {
      canvas.drawCircle(c, r * s, _trazo(const Color(0x66A07A3E), .5 * s));
    }
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + d * _medula * s,
        c + d * _madera * s,
        _trazo(const Color(0x33A07A3E), .35 * s),
      );
    }
    for (var i = 0; i < 70; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final r = _medula + 1.5 + rnd.nextDouble() * (_madera - _medula - 2.5);
      final q = c + Offset(math.cos(a), math.sin(a)) * r * s;
      canvas.drawCircle(
        q,
        (.45 + rnd.nextDouble() * .4) * s,
        _relleno(const Color(0xFF8A6A3A)),
      );
    }
    // Médula blanda.
    canvas.drawCircle(c, _medula * s, _relleno(const Color(0xFFFBF5E4)));
    for (var i = 0; i < 9; i++) {
      final q =
          c +
          Offset((rnd.nextDouble() - .5) * 7, (rnd.nextDouble() - .5) * 7) * s;
      canvas.drawCircle(q, 1.1 * s, _trazo(const Color(0x55B8A57A), .3 * s));
    }
    canvas.drawCircle(c, _medula * s, _trazo(const Color(0x88A07A3E), .4 * s));
    canvas.drawCircle(c, _madera * s, _trazo(const Color(0xFF7A5A2E), .5 * s));
    canvas.drawCircle(c, _corteza * s, _trazo(const Color(0xFF3E2A1C), .8 * s));

    final e = elegido;
    if (e == null || u <= 0) return;
    // La parte elegida, resaltada.
    final (r0, r1) = switch (e) {
      'medula' => (0.0, _medula),
      'madera' => (_medula, _madera),
      _ => (_madera, _corteza),
    };
    final anillo = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r1 * s))
      ..addOval(Rect.fromCircle(center: c, radius: r0 * s))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      anillo,
      _relleno(const Color(0xFFFDE047).withValues(alpha: .35 * u)),
    );
    if (e == 'medula') return;
    // La lupa: los vasos vistos a lo largo.
    final madera = e == 'madera';
    final lupa = Offset(79, 31) * s;
    final radio = 19 * s * u;
    final desde = c + Offset((r0 + r1) / 2 * s, 0);
    canvas.drawLine(
      desde,
      lupa - Offset(radio, 0),
      _trazo(const Color(0xFF94A3B8), .7 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: lupa, radius: radio)),
    );
    canvas.drawCircle(
      lupa,
      radio,
      _relleno(madera ? const Color(0xFFF3DFAE) : const Color(0xFFE9EFD6)),
    );
    final carga = madera ? _agua : _azucar;
    for (final dx in const [-9.0, 0.0, 9.0]) {
      final x = lupa.dx + dx * s;
      final tubo = Rect.fromLTRB(
        x - 3 * s,
        lupa.dy - 20 * s,
        x + 3 * s,
        lupa.dy + 20 * s,
      );
      canvas.drawRect(
        tubo,
        _relleno(madera ? const Color(0xFFFFFBF0) : const Color(0xFFF6FAEC)),
      );
      canvas.drawLine(
        tubo.topLeft,
        tubo.bottomLeft,
        _trazo(const Color(0xFF8A6A3A), .5 * s),
      );
      canvas.drawLine(
        tubo.topRight,
        tubo.bottomRight,
        _trazo(const Color(0xFF8A6A3A), .5 * s),
      );
      if (madera) {
        // Tubo hueco con refuerzos en espiral y el agua subiendo dentro.
        final nivel = lupa.dy + 20 * s - 40 * s * u;
        canvas.drawRect(
          Rect.fromLTRB(tubo.left, nivel, tubo.right, tubo.bottom),
          _relleno(carga.withValues(alpha: .55)),
        );
        for (var y = tubo.top; y < tubo.bottom; y += 2.2 * s) {
          canvas.drawLine(
            Offset(tubo.left, y),
            Offset(tubo.right, y + 1.2 * s),
            _trazo(const Color(0x998A6A3A), .4 * s),
          );
        }
      } else {
        // Células vivas en fila, con tabiques como coladores, y el azúcar
        // pasando de una a otra.
        for (var y = tubo.top + 6 * s; y < tubo.bottom; y += 9 * s) {
          canvas.drawLine(
            Offset(tubo.left, y),
            Offset(tubo.right, y),
            _trazo(const Color(0xFF8A6A3A), .5 * s),
          );
          for (final f in const [-.5, 0.0, .5]) {
            canvas.drawCircle(
              Offset(x + f * 3.4 * s, y),
              .35 * s,
              _relleno(const Color(0xFFF6FAEC)),
            );
          }
        }
        for (var k = 0; k < 5; k++) {
          final y = tubo.bottom - ((k * 8 + u * 30 + dx) % 40) * s;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(x, y),
              width: 1.6 * s,
              height: 1.6 * s,
            ),
            _relleno(carga),
          );
        }
      }
    }
    canvas.restore();
    canvas.drawCircle(lupa, radio, _trazo(const Color(0xFF334155), 1.6 * s));
  }

  @override
  bool shouldRepaint(PintorCorteRama old) =>
      old.elegido != elegido || old.t != t;
}

// --- Difícil: el dormitorio de noche ---

/// Una habitación de noche: un niño dormido y una planta en la mesilla.
class PintorDormitorio extends CustomPainter {
  const PintorDormitorio();

  /// Alto del dibujo para un ancho de 100.
  static const alto = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final pared = Rect.fromLTRB(0, 0, 100 * s, 50 * s);
    canvas.drawRect(
      pared,
      _degradado(pared, const [Color(0xFF1E2B4A), Color(0xFF2E3D63)]),
    );
    final suelo = Rect.fromLTRB(0, 50 * s, 100 * s, 64 * s);
    canvas.drawRect(
      suelo,
      _degradado(suelo, const [Color(0xFF4A3B33), Color(0xFF2F2620)]),
    );
    // Ventana con la luna y estrellas.
    final ventana = RRect.fromLTRBR(
      62 * s,
      6 * s,
      90 * s,
      30 * s,
      Radius.circular(1.5 * s),
    );
    canvas.drawRRect(
      ventana,
      _degradado(ventana.outerRect, const [
        Color(0xFF0B1026),
        Color(0xFF1F2F5C),
      ]),
    );
    final luna = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: p(82, 13), radius: 4 * s)),
      Path()..addOval(Rect.fromCircle(center: p(84, 11.6), radius: 3.6 * s)),
    );
    canvas.drawPath(luna, _relleno(const Color(0xFFFFF4C2)));
    for (final (x, y) in const [
      (67.0, 11.0),
      (72.0, 22.0),
      (86.0, 25.0),
      (70.0, 16.0),
    ]) {
      canvas.drawCircle(p(x, y), .5 * s, _relleno(Colors.white));
    }
    canvas.drawRRect(ventana, _trazo(const Color(0xFFB7A48A), 1.2 * s));
    canvas.drawLine(
      p(76, 6),
      p(76, 30),
      _trazo(const Color(0xFFB7A48A), .8 * s),
    );
    canvas.drawLine(
      p(62, 18),
      p(90, 18),
      _trazo(const Color(0xFFB7A48A), .8 * s),
    );
    // Luz de luna en el suelo.
    canvas.drawPath(
      Path()
        ..moveTo(62 * s, 30 * s)
        ..lineTo(90 * s, 30 * s)
        ..lineTo(80 * s, 64 * s)
        ..lineTo(48 * s, 64 * s)
        ..close(),
      _relleno(const Color(0x14FFF4C2)),
    );
    // La cama.
    final cabecero = RRect.fromLTRBR(
      4 * s,
      26 * s,
      9 * s,
      52 * s,
      Radius.circular(1.5 * s),
    );
    canvas.drawRRect(cabecero, _relleno(const Color(0xFF8B5E3C)));
    final colchon = RRect.fromLTRBR(
      6 * s,
      40 * s,
      52 * s,
      50 * s,
      Radius.circular(2 * s),
    );
    canvas.drawRRect(colchon, _relleno(const Color(0xFFE8E2D6)));
    canvas.drawRect(
      Rect.fromLTRB(8 * s, 50 * s, 50 * s, 53 * s),
      _relleno(const Color(0xFF6E4A30)),
    );
    // Almohada y niño dormido.
    canvas.drawOval(
      Rect.fromLTRB(9 * s, 34 * s, 22 * s, 42 * s),
      _relleno(Colors.white),
    );
    canvas.drawCircle(p(17, 36), 4.2 * s, _relleno(const Color(0xFFE9B68C)));
    canvas.drawArc(
      Rect.fromCircle(center: p(16.6, 34.6), radius: 4.4 * s),
      math.pi * .95,
      math.pi * 1.1,
      true,
      _relleno(const Color(0xFF4A2F1E)),
    );
    for (final dx in const [-1.4, 1.6]) {
      canvas.drawArc(
        Rect.fromCenter(
          center: p(17.6 + dx, 37),
          width: 1.6 * s,
          height: 1 * s,
        ),
        0,
        math.pi,
        false,
        _trazo(const Color(0xFF4A2F1E), .4 * s),
      );
    }
    // Manta.
    final manta = Path()
      ..moveTo(19 * s, 38 * s)
      ..quadraticBezierTo(30 * s, 33 * s, 50 * s, 38 * s)
      ..lineTo(51 * s, 49 * s)
      ..lineTo(18 * s, 49 * s)
      ..close();
    canvas.drawPath(
      manta,
      _degradado(manta.getBounds(), const [
        Color(0xFF5B8DEF),
        Color(0xFF3A63B8),
      ]),
    );
    for (var x = 24.0; x < 50; x += 6) {
      canvas.drawLine(
        p(x, 37),
        p(x + 1, 49),
        _trazo(const Color(0x33FFFFFF), .6 * s),
      );
    }
    // Mesilla con la planta.
    final mesa = RRect.fromLTRBR(
      54 * s,
      40 * s,
      66 * s,
      52 * s,
      Radius.circular(1 * s),
    );
    canvas.drawRRect(mesa, _relleno(const Color(0xFF9A6B45)));
    canvas.drawLine(
      p(55, 46),
      p(65, 46),
      _trazo(const Color(0xFF6E4A30), .5 * s),
    );
    final maceta = Path()
      ..moveTo(56.5 * s, 33 * s)
      ..lineTo(63.5 * s, 33 * s)
      ..lineTo(62.5 * s, 40 * s)
      ..lineTo(57.5 * s, 40 * s)
      ..close();
    canvas.drawPath(maceta, _relleno(_barro));
    canvas.drawPath(maceta, _trazo(_barroOscuro, .4 * s));
    for (final (a, l) in const [
      (-math.pi / 2 - .9, 8.0),
      (-math.pi / 2 - .35, 10.0),
      (-math.pi / 2 + .3, 9.5),
      (-math.pi / 2 + .9, 7.5),
    ]) {
      _hoja(
        canvas,
        p(60, 33),
        l * s,
        a,
        color: const Color(0xFF3F7D46),
        nervio: const Color(0xFF8DB68F),
      );
    }
    // Penumbra de la noche.
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0x22000814)));
  }

  @override
  bool shouldRepaint(PintorDormitorio old) => false;
}

// --- Difícil: moléculas de los gases ---

/// Una molécula de oxígeno (O₂) o de dióxido de carbono (CO₂), de radio
/// [r] alrededor de [o].
void moleculaGas(Canvas canvas, Offset o, double r, {required bool co2}) {
  void bola(Offset q, double radio, Color color) {
    canvas.drawCircle(
      q,
      radio,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.4),
          colors: [_claro(color, .45), color, _oscuro(color, .3)],
        ).createShader(Rect.fromCircle(center: q, radius: radio)),
    );
    canvas.drawCircle(q, radio, _trazo(_oscuro(color, .5), radio * .12));
  }

  const rojo = Color(0xFFE53935);
  if (co2) {
    bola(o - Offset(r * .62, 0), r * .42, rojo);
    bola(o + Offset(r * .62, 0), r * .42, rojo);
    bola(o, r * .5, const Color(0xFF374151));
  } else {
    bola(o - Offset(r * .34, 0), r * .46, rojo);
    bola(o + Offset(r * .34, 0), r * .46, rojo);
  }
}

/// Una molécula sola, para los botones de los gases.
class PintorMolecula extends CustomPainter {
  const PintorMolecula({required this.co2});

  final bool co2;

  @override
  void paint(Canvas canvas, Size size) => moleculaGas(
    canvas,
    size.center(Offset.zero),
    math.min(size.width / 2, size.height) * .9,
    co2: co2,
  );

  @override
  bool shouldRepaint(PintorMolecula old) => old.co2 != co2;
}

/// Un trozo de vaso, vacío, para los botones de los vasos.
class PintorTuboVaso extends CustomPainter {
  const PintorTuboVaso({required this.xilema});

  final bool xilema;

  @override
  void paint(Canvas canvas, Size size) => _tubo(
    canvas,
    Offset(size.width / 2, 2),
    Offset(size.width / 2, size.height - 2),
    size.width * .62,
    xilema ? colorVasoLenoso : colorVasoLiberiano,
    xilema: xilema,
  );

  @override
  bool shouldRepaint(PintorTuboVaso old) => old.xilema != xilema;
}
