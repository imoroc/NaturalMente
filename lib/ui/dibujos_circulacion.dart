import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos de «El viaje de la sangre», hechos con código porque se animan
// (ver docs/ilustraciones-pendientes.md), con volumen (luz arriba a la
// izquierda) y órganos con su forma real. Casi todos se dibujan en una
// rejilla fija que se escala al tamaño del recuadro.

const rojoVivo = Color(0xFFE11D48);
const rojoOscuro = Color(0xFF7F1D3A);
const _arteria = Color(0xFFDC2626);
const _vena = Color(0xFF2563EB);
const _contorno = Color(0xFF4A3426);
const _piel = Color(0xFFF2C29B);
const _pielSombra = Color(0xFFD9A07A);
const _pulmon = Color(0xFFF9A8C4);
const _pulmonBorde = Color(0xFFBE185D);
const _musculo = Color(0xFFD9534F);
const _corazonColor = Color(0xFFC81E3A);
const _camiseta = Color(0xFF3B82F6);
const _pantalon = Color(0xFF1E3A8A);
const _pelo = Color(0xFF5B3A22);

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Color _claro(Color c, [double t = .35]) => Color.lerp(c, Colors.white, t)!;
Color _oscuro(Color c, [double t = .2]) => Color.lerp(c, Colors.black, t)!;

/// Rellena [camino] con volumen y lo perfila.
void _pintar(
  Canvas canvas,
  Path camino,
  Color base, {
  double grosor = 0,
  Color? borde,
}) {
  final r = camino.getBounds();
  if (r.isEmpty) return;
  canvas.drawPath(
    camino,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.45, -.55),
        radius: 1.15,
        colors: [_claro(base, .3), base, _oscuro(base, .22)],
        stops: const [0, .55, 1],
      ).createShader(r),
  );
  if (grosor > 0) {
    canvas.drawPath(camino, _trazo(borde ?? _oscuro(base, .45), grosor));
  }
}

Path _circ(Offset c, double r) =>
    Path()..addOval(Rect.fromCircle(center: c, radius: r));

Path _ovalo(Offset c, double an, double al) =>
    Path()..addOval(Rect.fromCenter(center: c, width: an, height: al));

Path _caja(double l, double t, double r, double b, double radio) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radio)));

Path _unir(List<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

/// Un tubo redondeado de [a] a [b].
Path _capsula(Offset a, Offset b, double grosor) {
  final d = b - a;
  if (d.distance == 0) return _circ(a, grosor / 2);
  final n = Offset(-d.dy, d.dx) / d.distance * (grosor / 2);
  final cuerpo = Path()
    ..moveTo((a + n).dx, (a + n).dy)
    ..lineTo((b + n).dx, (b + n).dy)
    ..lineTo((b - n).dx, (b - n).dy)
    ..lineTo((a - n).dx, (a - n).dy)
    ..close();
  return _unir([cuerpo, _circ(a, grosor / 2), _circ(b, grosor / 2)]);
}

/// Una curva con [puntos] relativos a [c] y escalados por [a].
/// Las cifras van de seis en seis (los dos puntos de control y el final de
/// cada tramo), tras el punto de partida; las barras solo separan tramos.
Path _curva(Offset c, double a, String cifras, {bool cerrar = true}) {
  final v = [
    for (final n in cifras.split(RegExp(r'[\s/]+')))
      if (n.isNotEmpty) double.parse(n),
  ];
  Offset p(int i) => c + Offset(v[i] * a, v[i + 1] * a);
  final camino = Path()..moveTo(p(0).dx, p(0).dy);
  for (var i = 2; i + 5 < v.length; i += 6) {
    final c1 = p(i);
    final c2 = p(i + 2);
    final fin = p(i + 4);
    camino.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, fin.dx, fin.dy);
  }
  if (cerrar) camino.close();
  return camino;
}

void _sombra(Canvas canvas, Offset c, double an, double al) => canvas.drawOval(
  Rect.fromCenter(center: c, width: an, height: al),
  _relleno(const Color(0x22000000)),
);

/// El color de la sangre según lleve oxígeno o no (de 0, sin, a 1, con).
Color colorSangre(double oxigeno) =>
    Color.lerp(rojoOscuro, rojoVivo, oxigeno.clamp(0, 1))!;

/// Cuántos latidos caben en la tira de cada ritmo.
const golpesLatido = {'lento': 2, 'normal': 4, 'rapido': 7};

/// Un corazón con forma de corazón, centrado en [c] y de ancho [a].
Path caminoCorazon(Offset c, double a) {
  final m = a / 2;
  return Path()
    ..moveTo(c.dx, c.dy + m * .95)
    ..cubicTo(
      c.dx - m * 1.4,
      c.dy + m * .1,
      c.dx - m * .9,
      c.dy - m * 1.05,
      c.dx,
      c.dy - m * .45,
    )
    ..cubicTo(
      c.dx + m * .9,
      c.dy - m * 1.05,
      c.dx + m * 1.4,
      c.dy + m * .1,
      c.dx,
      c.dy + m * .95,
    )
    ..close();
}

/// Lo que crece un corazón en cada latido, con [fase] de 0 a 1 y [golpes]
/// latidos en ese tiempo.
double escalaLatido(double fase, int golpes) {
  if (fase <= 0 || fase >= 1) return 1;
  final v = math.sin(fase * golpes * math.pi * 2);
  return 1 + .14 * math.max(0, v);
}

/// El corazón de verdad, visto de frente: la punta hacia la izquierda del
/// cuerpo (la derecha del dibujo), la aorta en arco y las venas cavas y la
/// arteria pulmonar arriba. [a] es su ancho.
void _corazon(Canvas canvas, Offset c, double a, {double escala = 1}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final g = a * .03;
  // Vasos que salen por detrás.
  final cava = _capsula(
    Offset(-a * .24, -a * .2),
    Offset(-a * .25, -a * .62),
    a * .15,
  );
  _pintar(canvas, cava, _vena, grosor: g);
  final aorta = Path()
    ..moveTo(-a * .02, -a * .2)
    ..cubicTo(-a * .04, -a * .7, a * .36, -a * .74, a * .34, -a * .38);
  canvas.drawPath(aorta, _trazo(_oscuro(_arteria, .45), a * .2));
  canvas.drawPath(aorta, _trazo(_arteria, a * .15));
  canvas.drawPath(aorta, _trazo(_claro(_arteria, .45), a * .04));
  for (final x in [-.02, .1, .2]) {
    canvas.drawLine(
      Offset(a * x, -a * .6 - (x == .1 ? a * .04 : 0)),
      Offset(a * x, -a * .76),
      _trazo(_arteria, a * .055),
    );
  }
  // El cuerpo del corazón.
  final cuerpo = _curva(
    Offset.zero,
    a,
    '-.06 -.3 / -.32 -.38 -.5 -.14 -.44 .1 / -.38 .32 -.06 .46 .2 .52 / .32 .55 .42 .42 .43 .24 / .46 .02 .38 -.26 .16 -.3 / .08 -.32 .0 -.31 -.06 -.3',
  );
  canvas.drawPath(
    cuerpo,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.4, -.5),
        radius: 1.1,
        colors: [
          _claro(_corazonColor, .3),
          _corazonColor,
          _oscuro(_corazonColor, .35),
        ],
        stops: const [0, .5, 1],
      ).createShader(cuerpo.getBounds()),
  );
  // La aurícula derecha, un poco más clara.
  _pintar(
    canvas,
    _ovalo(Offset(-a * .33, -a * .08), a * .26, a * .3),
    const Color(0xFFB91C3C),
    grosor: g * .6,
  );
  // Arteria pulmonar por delante.
  final pulmonar = Path()
    ..moveTo(a * .1, -a * .24)
    ..quadraticBezierTo(a * .14, -a * .46, a * .02, -a * .54);
  canvas.drawPath(pulmonar, _trazo(_oscuro(_vena, .4), a * .16));
  canvas.drawPath(pulmonar, _trazo(const Color(0xFF3B82F6), a * .12));
  // El surco entre los dos ventrículos, con su arteria coronaria.
  final surco = Path()
    ..moveTo(a * .12, -a * .22)
    ..cubicTo(a * .02, a * .02, a * .18, a * .3, a * .22, a * .5);
  canvas.drawPath(surco, _trazo(_oscuro(_corazonColor, .4), a * .03));
  canvas.drawPath(surco, _trazo(const Color(0xFFFDE68A), a * .012));
  for (final (desde, hasta) in [
    (Offset(-a * .2, a * .1), Offset(a * .02, a * .36)),
    (Offset(a * .32, -a * .1), Offset(a * .36, a * .24)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(desde.dx, desde.dy)
        ..quadraticBezierTo(
          (desde.dx + hasta.dx) / 2 + a * .06,
          (desde.dy + hasta.dy) / 2,
          hasta.dx,
          hasta.dy,
        ),
      _trazo(_oscuro(_corazonColor, .3), a * .018),
    );
  }
  canvas.drawPath(cuerpo, _trazo(_oscuro(_corazonColor, .5), g));
  // Brillo.
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(-a * .12, -a * .14),
      width: a * .16,
      height: a * .08,
    ),
    _relleno(Colors.white.withValues(alpha: .35)),
  );
  canvas.restore();
}

/// Un glóbulo rojo visto de frente: un disco con el centro hundido.
void globuloRojo(Canvas canvas, Offset c, double r, Color color) {
  canvas.drawOval(
    Rect.fromCenter(
      center: c + Offset(0, r * .25),
      width: r * 2,
      height: r * 1.4,
    ),
    _relleno(Colors.black.withValues(alpha: .15)),
  );
  final disco = Rect.fromCircle(center: c, radius: r);
  canvas.drawOval(
    disco,
    Paint()
      ..shader = RadialGradient(
        colors: [
          _oscuro(color, .2),
          color,
          _claro(color, .25),
          color,
          _oscuro(color, .3),
        ],
        stops: const [0, .3, .62, .85, 1],
      ).createShader(disco),
  );
  canvas.drawCircle(
    c + Offset(-r * .42, -r * .42),
    r * .14,
    _relleno(Colors.white.withValues(alpha: .4)),
  );
}

// --- Personas ---

/// Un niño de perfil mirando a la derecha, de pie sobre [suelo] (el punto
/// del suelo bajo la cadera) y de altura [k]. [paso] es el momento de la
/// zancada, en radianes: una vuelta entera son dos pasos.
///
/// Los ángulos de brazos y piernas se miden desde la vertical hacia abajo
/// y son positivos hacia delante. Cada brazo va al revés que la pierna de
/// su lado, como al andar de verdad.
void _ninoPerfil(
  Canvas canvas,
  Offset suelo,
  double k, {
  double paso = 0,
  bool corre = false,
  bool mochila = false,
  bool sudor = false,
  Color camiseta = _camiseta,
}) {
  // Medidas del cuerpo, en fracciones de la altura.
  const muslo = .2;
  const espinilla = .19;
  const brazo = .14;
  const antebrazo = .12;
  final amplitudPierna = corre ? .62 : .38;
  final doblezRodilla = corre ? 1.5 : .6;
  final amplitudBrazo = corre ? .8 : .4;
  final doblezCodo = corre ? 1.5 : .35;
  // Al correr se va un poco hacia delante y da saltitos.
  final inclinacion = corre ? .16 : .03;
  final bote = corre
      ? .025 * math.sin(paso * 2).abs()
      : .006 * math.sin(paso * 2).abs();
  final cadera = suelo + Offset(0, -(muslo + espinilla + .02 + bote) * k);

  Offset dir(double angulo, double largo) =>
      Offset(math.sin(angulo), math.cos(angulo)) * largo * k;

  canvas.save();
  canvas.translate(cadera.dx, cadera.dy);
  canvas.rotate(inclinacion);
  final hombro = Offset(.01 * k, -.3 * k);

  void pierna(double f, {required bool lejos}) {
    final a = amplitudPierna * math.sin(f);
    // La rodilla se dobla mientras la pierna vuelve hacia delante.
    final doblez =
        .08 + doblezRodilla * math.max(0, math.cos(f)) * (corre ? 1 : .8);
    final rodilla = dir(a, muslo);
    final tobillo = rodilla + dir(a - doblez, espinilla);
    final piel = lejos ? _oscuro(_piel, .14) : _piel;
    _pintar(
      canvas,
      _capsula(Offset.zero, rodilla, .085 * k),
      lejos ? _oscuro(_pantalon, .2) : _pantalon,
    );
    _pintar(canvas, _capsula(rodilla, tobillo, .07 * k), piel);
    // La zapatilla, apuntando hacia delante.
    canvas.save();
    canvas.translate(tobillo.dx, tobillo.dy);
    canvas.rotate(-(a - doblez) * .5 - inclinacion);
    _pintar(
      canvas,
      _caja(-.04 * k, -.025 * k, .085 * k, .03 * k, .025 * k),
      lejos ? const Color(0xFFB91C1C) : const Color(0xFFEF4444),
    );
    canvas.drawLine(
      Offset(-.035 * k, .022 * k),
      Offset(.08 * k, .022 * k),
      _trazo(Colors.white, .012 * k),
    );
    canvas.restore();
  }

  void brazoDe(double f, {required bool lejos}) {
    final a = -amplitudBrazo * math.sin(f);
    final codo = hombro + dir(a, brazo);
    final mano = codo + dir(a + doblezCodo, antebrazo);
    final piel = lejos ? _oscuro(_piel, .14) : _piel;
    final manga = lejos ? _oscuro(camiseta, .2) : camiseta;
    _pintar(canvas, _capsula(codo, mano, .058 * k), piel);
    _pintar(canvas, _circ(mano, .036 * k), piel);
    _pintar(canvas, _capsula(hombro, codo, .07 * k), manga);
  }

  // Lo de detrás: el brazo y la pierna del otro lado.
  brazoDe(paso + math.pi, lejos: true);
  pierna(paso + math.pi, lejos: true);
  if (mochila) {
    _pintar(
      canvas,
      _caja(-.16 * k, -.31 * k, -.05 * k, -.08 * k, .035 * k),
      const Color(0xFFF59E0B),
      grosor: .008 * k,
      borde: const Color(0xFFB45309),
    );
  }
  // El tronco.
  _pintar(
    canvas,
    _capsula(Offset(0, -.02 * k), Offset(.005 * k, -.06 * k), .17 * k),
    _pantalon,
  );
  _pintar(
    canvas,
    _capsula(Offset(0, -.08 * k), hombro + Offset(0, .02 * k), .18 * k),
    camiseta,
  );
  pierna(paso, lejos: false);
  // El cuello y la cabeza.
  final cabeza = Offset(.035 * k, -.47 * k);
  _pintar(canvas, _capsula(hombro, cabeza, .06 * k), _piel);
  _pintar(canvas, _circ(cabeza, .12 * k), _piel);
  // Nariz.
  _pintar(canvas, _circ(cabeza + Offset(.118 * k, .012 * k), .022 * k), _piel);
  // Pelo: cubre arriba y detrás.
  final pelo = Path()
    ..moveTo(cabeza.dx - .12 * k, cabeza.dy + .04 * k)
    ..quadraticBezierTo(
      cabeza.dx - .15 * k,
      cabeza.dy - .13 * k,
      cabeza.dx + .01 * k,
      cabeza.dy - .135 * k,
    )
    ..quadraticBezierTo(
      cabeza.dx + .13 * k,
      cabeza.dy - .13 * k,
      cabeza.dx + .125 * k,
      cabeza.dy - .04 * k,
    )
    ..quadraticBezierTo(
      cabeza.dx + .05 * k,
      cabeza.dy - .08 * k,
      cabeza.dx - .01 * k,
      cabeza.dy - .03 * k,
    )
    ..quadraticBezierTo(
      cabeza.dx - .05 * k,
      cabeza.dy + .03 * k,
      cabeza.dx - .12 * k,
      cabeza.dy + .04 * k,
    )
    ..close();
  _pintar(canvas, pelo, _pelo);
  // Oreja, ojo y boca.
  _pintar(
    canvas,
    _ovalo(cabeza + Offset(-.015 * k, .01 * k), .045 * k, .055 * k),
    _piel,
    grosor: .006 * k,
    borde: _pielSombra,
  );
  canvas.drawCircle(
    cabeza + Offset(.065 * k, -.005 * k),
    .014 * k,
    _relleno(_contorno),
  );
  if (corre) {
    canvas.drawOval(
      Rect.fromCenter(
        center: cabeza + Offset(.075 * k, .06 * k),
        width: .03 * k,
        height: .025 * k,
      ),
      _relleno(const Color(0xFF7F1D1D)),
    );
  } else {
    canvas.drawArc(
      Rect.fromCenter(
        center: cabeza + Offset(.07 * k, .05 * k),
        width: .045 * k,
        height: .03 * k,
      ),
      .3,
      2.2,
      false,
      _trazo(_contorno, .009 * k),
    );
  }
  if (sudor) {
    for (final (dx, dy) in const [(-.04, -.15), (.1, -.13)]) {
      final p = cabeza + Offset(dx * k, dy * k);
      final gota = Path()
        ..moveTo(p.dx, p.dy - .03 * k)
        ..quadraticBezierTo(
          p.dx + .02 * k,
          p.dy + .005 * k,
          p.dx,
          p.dy + .014 * k,
        )
        ..quadraticBezierTo(
          p.dx - .02 * k,
          p.dy + .005 * k,
          p.dx,
          p.dy - .03 * k,
        )
        ..close();
      canvas.drawPath(gota, _relleno(const Color(0xFF7DD3FC)));
      canvas.drawPath(gota, _trazo(const Color(0xFF0284C7), .006 * k));
    }
  }
  // Lo de delante: el brazo de este lado.
  brazoDe(paso, lejos: false);
  canvas.restore();
}

/// El tronco de un niño de frente, muy claro, para poner órganos encima.
/// La rejilla es de 200 × 120 y el tronco ocupa el centro.
void _troncoClaro(Canvas canvas) {
  const pielClara = Color(0xFFFCE3CF);
  final cuerpo = _unir([
    _circ(const Offset(100, 13), 13),
    _capsula(const Offset(100, 20), const Offset(100, 32), 12),
    _caja(70, 30, 130, 128, 18),
    _capsula(const Offset(74, 36), const Offset(56, 104), 14),
    _capsula(const Offset(126, 36), const Offset(144, 104), 14),
  ]);
  canvas.drawPath(cuerpo, _relleno(pielClara));
  canvas.drawPath(cuerpo, _trazo(const Color(0xFFE8B896), 1.2));
  // Costillas muy suaves.
  final costilla = _trazo(const Color(0x22B45309), 1);
  for (var i = 0; i < 5; i++) {
    final y = 40.0 + i * 6;
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(100 + lado * 3, y)
          ..quadraticBezierTo(100 + lado * 26, y - 4, 100 + lado * 27, y + 7),
        costilla,
      );
    }
  }
}

// --- Fácil ---

/// El niño de la consulta, de frente (300 × 400 puntos), con la pared y la
/// regla de medir detrás.
class PintorNinoFonendo extends CustomPainter {
  const PintorNinoFonendo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    // Pared y suelo.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 300, 392),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF)],
        ).createShader(const Rect.fromLTWH(0, 0, 300, 392)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 384, 300, 16),
      _relleno(const Color(0xFFCBD5E1)),
    );
    canvas.drawLine(
      const Offset(0, 384),
      const Offset(300, 384),
      _trazo(const Color(0xFF94A3B8), 2),
    );
    // Regla de medir en la pared.
    _pintar(
      canvas,
      _caja(18, 30, 44, 384, 3),
      const Color(0xFFFDE68A),
      grosor: 1.5,
    );
    for (var y = 40.0; y < 380; y += 12) {
      final largo = (y ~/ 12) % 5 == 0 ? 14.0 : 7.0;
      canvas.drawLine(
        Offset(18, y),
        Offset(18 + largo, y),
        _trazo(const Color(0xFF92400E), 1.4),
      );
    }
    // Un cartel para mirar la vista, con líneas cada vez más pequeñas.
    _pintar(
      canvas,
      _caja(232, 40, 286, 110, 4),
      Colors.white,
      grosor: 1.5,
      borde: const Color(0xFF94A3B8),
    );
    for (var i = 0; i < 5; i++) {
      final alto = 9.0 - i * 1.6;
      final y = 48.0 + i * 12;
      canvas.drawRect(
        Rect.fromLTWH(259 - (18 - i * 3), y, (18 - i * 3) * 2, alto),
        _relleno(const Color(0xFF334155)),
      );
    }
    _sombra(canvas, const Offset(150, 384), 120, 14);
    // Piernas y zapatillas.
    for (final (cadera, pie) in const [
      (Offset(134, 248), Offset(130, 362)),
      (Offset(166, 248), Offset(170, 362)),
    ]) {
      _pintar(
        canvas,
        _capsula(cadera, pie, 25),
        _piel,
        grosor: 2,
        borde: _contorno,
      );
    }
    for (final x in [124.0, 176.0]) {
      final zapa = _unir([_caja(x - 20, 362, x + 20, 384, 9)]);
      _pintar(
        canvas,
        zapa,
        const Color(0xFFEF4444),
        grosor: 2,
        borde: _contorno,
      );
      canvas.drawLine(
        Offset(x - 18, 380),
        Offset(x + 18, 380),
        _trazo(Colors.white, 3),
      );
    }
    // Pantalón corto.
    final pantalon = Path()
      ..moveTo(108, 196)
      ..lineTo(192, 196)
      ..lineTo(196, 262)
      ..lineTo(154, 262)
      ..lineTo(150, 232)
      ..lineTo(146, 262)
      ..lineTo(104, 262)
      ..close();
    _pintar(canvas, pantalon, _pantalon, grosor: 2, borde: _contorno);
    // Brazos.
    for (final lado in [-1.0, 1.0]) {
      final hombro = Offset(150 + lado * 40, 126);
      final mano = Offset(150 + lado * 62, 236);
      _pintar(
        canvas,
        _capsula(hombro, mano, 21),
        _piel,
        grosor: 2,
        borde: _contorno,
      );
      _pintar(canvas, _circ(mano, 13), _piel, grosor: 2, borde: _contorno);
    }
    // Camiseta.
    final camiseta = Path()
      ..moveTo(122, 108)
      ..quadraticBezierTo(150, 118, 178, 108)
      ..quadraticBezierTo(200, 112, 208, 132)
      ..lineTo(214, 160)
      ..lineTo(194, 166)
      ..lineTo(192, 204)
      ..quadraticBezierTo(150, 210, 108, 204)
      ..lineTo(106, 166)
      ..lineTo(86, 160)
      ..lineTo(92, 132)
      ..quadraticBezierTo(100, 112, 122, 108)
      ..close();
    _pintar(canvas, camiseta, _camiseta, grosor: 2, borde: _contorno);
    canvas.drawPath(
      Path()
        ..moveTo(134, 110)
        ..quadraticBezierTo(150, 124, 166, 110),
      _trazo(_oscuro(_camiseta, .3), 2.5),
    );
    // Cuello y cabeza.
    _pintar(
      canvas,
      _capsula(const Offset(150, 96), const Offset(150, 114), 24),
      _piel,
      grosor: 2,
      borde: _contorno,
    );
    for (final x in [110.0, 190.0]) {
      _pintar(
        canvas,
        _circ(Offset(x, 70), 9),
        _piel,
        grosor: 2,
        borde: _contorno,
      );
    }
    _pintar(
      canvas,
      _ovalo(const Offset(150, 64), 80, 84),
      _piel,
      grosor: 2,
      borde: _contorno,
    );
    final pelo = Path()
      ..moveTo(110, 66)
      ..quadraticBezierTo(104, 18, 150, 20)
      ..quadraticBezierTo(198, 18, 190, 66)
      ..quadraticBezierTo(184, 44, 166, 42)
      ..quadraticBezierTo(150, 52, 128, 40)
      ..quadraticBezierTo(114, 46, 110, 66)
      ..close();
    _pintar(canvas, pelo, _pelo, grosor: 2, borde: _contorno);
    for (final x in [134.0, 166.0]) {
      canvas.drawCircle(Offset(x, 70), 4.5, _relleno(_contorno));
      canvas.drawCircle(
        Offset(x - 6, 84),
        6,
        _relleno(const Color(0x33EF4444)),
      );
    }
    canvas.drawArc(
      const Rect.fromLTWH(140, 82, 20, 12),
      .3,
      math.pi - .6,
      false,
      _trazo(_contorno, 2.4),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorNinoFonendo old) => false;
}

/// Encima del niño de la consulta (300 × 400 puntos): el fonendo donde se
/// ha tocado y, cuando se encuentra, el corazón latiendo en el pecho.
class PintorFonendo extends CustomPainter {
  const PintorFonendo({this.zona, this.corazon = false, this.fase = 0});

  /// Dónde está el fonendo (una de `zonasFonendo`), o null.
  final String? zona;
  final bool corazon;

  /// De 0 a 1 mientras el corazón late tras encontrarlo.
  final double fase;

  /// El centro de cada zona, en los puntos del dibujo del niño.
  static const centros = {
    'cabeza': Offset(150, 64),
    'pecho': Offset(150, 160),
    'barriga': Offset(150, 222),
    'piernas': Offset(150, 320),
  };

  /// Dónde se apoya la campana en cada zona. En el pecho, sobre el
  /// corazón: en el centro, un poco hacia el lado izquierdo del cuerpo.
  static const sitiosCampana = {
    'cabeza': Offset(150, 46),
    'pecho': Offset(160, 146),
    'barriga': Offset(150, 226),
    'piernas': Offset(132, 316),
  };

  /// La caja que se puede tocar para cada zona, en los mismos puntos.
  static const cajas = {
    'cabeza': Rect.fromLTRB(100, 20, 200, 108),
    'pecho': Rect.fromLTRB(96, 108, 204, 196),
    'barriga': Rect.fromLTRB(100, 196, 200, 250),
    'piernas': Rect.fromLTRB(100, 250, 200, 388),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 400);
    final z = zona;
    if (z != null) {
      final punto = sitiosCampana[z]!;
      // El tubo del fonendo sube hasta los auriculares, arriba a la derecha.
      final tubo = Path()
        ..moveTo(punto.dx + 12, punto.dy - 6)
        ..cubicTo(
          punto.dx + 80,
          punto.dy - 30,
          250,
          math.max(60, punto.dy - 40),
          262,
          46,
        );
      canvas.drawPath(tubo, _trazo(const Color(0xFF1E293B), 8));
      canvas.drawPath(tubo, _trazo(const Color(0xFF334155), 6));
      canvas.drawPath(tubo, _trazo(Colors.white.withValues(alpha: .25), 1.5));
      // Los auriculares: dos varillas de metal con sus olivas.
      for (final lado in [-1.0, 1.0]) {
        final punta = Offset(262 + lado * 16, 6);
        canvas.drawPath(
          Path()
            ..moveTo(262, 46)
            ..quadraticBezierTo(262 + lado * 22, 36, punta.dx, punta.dy),
          _trazo(const Color(0xFF94A3B8), 4),
        );
        _pintar(canvas, _circ(punta, 5), const Color(0xFF1E293B));
      }
      // La campana.
      _pintar(
        canvas,
        _capsula(punto, punto + const Offset(14, -8), 8),
        const Color(0xFF94A3B8),
      );
      _sombra(canvas, punto + const Offset(2, 6), 40, 14);
      _pintar(
        canvas,
        _circ(punto, 18),
        const Color(0xFFCBD5E1),
        grosor: 2.4,
        borde: const Color(0xFF475569),
      );
      _pintar(
        canvas,
        _circ(punto, 12),
        const Color(0xFFF1F5F9),
        grosor: 1.4,
        borde: const Color(0xFF94A3B8),
      );
      canvas.drawCircle(
        punto + const Offset(-5, -5),
        3,
        _relleno(Colors.white),
      );
    }
    if (corazon) {
      final campana = sitiosCampana['pecho']!;
      final escala = escalaLatido(fase, 3);
      // El pum-pum se oye: ondas que salen de la campana en cada latido.
      if (fase > 0 && fase < 1) {
        final onda = (fase * 3) % 1;
        canvas.drawCircle(
          campana,
          20 + onda * 26,
          _trazo(const Color(0xFFF43F5E).withValues(alpha: (1 - onda) * .8), 3),
        );
      }
      // Y en un globo al lado se ve el corazón que hay debajo, latiendo.
      const globo = Offset(64, 176);
      canvas.drawLine(
        campana + const Offset(-14, 6),
        globo + const Offset(34, -10),
        _trazo(const Color(0xFFFDA4AF), 2),
      );
      canvas.drawCircle(globo, 40, _relleno(const Color(0xFFFFF1F2)));
      canvas.drawCircle(globo, 40, _trazo(const Color(0xFFFB7185), 2.5));
      _corazon(canvas, globo + const Offset(0, 8), 40, escala: escala);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorFonendo old) =>
      old.zona != zona || old.corazon != corazon || old.fase != fase;
}

/// Un corazón que late y, debajo, el monitor con la línea de sus latidos.
/// Mientras late, la línea se va dibujando.
class PintorLatido extends CustomPainter {
  const PintorLatido({required this.golpes, this.fase = 0, this.color});

  final int golpes;

  /// De 0 a 1 mientras late (0 o 1: quieto).
  final double fase;

  /// El color de la línea; por defecto, verde.
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final alto = size.height / s;
    final escala = escalaLatido(fase, golpes);
    final centro = Offset(50 * s, alto * .36 * s);
    if (escala > 1) {
      canvas.drawCircle(
        centro,
        24 * s * escala,
        _relleno(const Color(0xFFFECDD3).withValues(alpha: (escala - 1) * 5)),
      );
    }
    _corazon(canvas, centro + Offset(0, 3 * s), 40 * s, escala: escala);
    // El monitor.
    final base = alto * .8 * s;
    final pantalla = RRect.fromLTRBR(
      2 * s,
      base - 18 * s,
      98 * s,
      base + 9 * s,
      Radius.circular(4 * s),
    );
    canvas.drawRRect(pantalla, _relleno(const Color(0xFF0F172A)));
    canvas.save();
    canvas.clipRRect(pantalla);
    final rejilla = _trazo(const Color(0xFF14532D), .35 * s);
    for (var x = 2.0; x < 98; x += 6) {
      canvas.drawLine(
        Offset(x * s, base - 18 * s),
        Offset(x * s, base + 9 * s),
        rejilla,
      );
    }
    for (var y = -18.0; y < 9; y += 6) {
      canvas.drawLine(
        Offset(2 * s, base + y * s),
        Offset(98 * s, base + y * s),
        rejilla,
      );
    }
    canvas.restore();
    // La línea: un pico por latido.
    final linea = Path()..moveTo(6 * s, base);
    final paso = 88 * s / golpes;
    for (var i = 0; i < golpes; i++) {
      final x = 6 * s + paso * i + paso * .35;
      linea
        ..lineTo(x, base)
        ..lineTo(x + 2 * s, base - 4 * s)
        ..lineTo(x + 4 * s, base + 3 * s)
        ..lineTo(x + 6 * s, base - 14 * s)
        ..lineTo(x + 8 * s, base + 5 * s)
        ..lineTo(x + 10 * s, base);
    }
    linea.lineTo(94 * s, base);
    final verde = color ?? const Color(0xFF4ADE80);
    final latiendo = fase > 0 && fase < 1;
    if (!latiendo) {
      canvas.drawPath(linea, _trazo(verde.withValues(alpha: .35), 3.4 * s));
      canvas.drawPath(linea, _trazo(verde, 1.6 * s));
      return;
    }
    // Se dibuja hasta donde va el punto, con brillo; lo demás, apagado.
    canvas.drawPath(linea, _trazo(verde.withValues(alpha: .18), 1.6 * s));
    final metrica = linea.computeMetrics().first;
    final hecho = metrica.extractPath(0, metrica.length * fase);
    canvas.drawPath(hecho, _trazo(verde.withValues(alpha: .35), 3.4 * s));
    canvas.drawPath(hecho, _trazo(verde, 1.6 * s));
    final punta = metrica.getTangentForOffset(metrica.length * fase)!.position;
    canvas.drawCircle(punta, 3 * s, _relleno(verde.withValues(alpha: .4)));
    canvas.drawCircle(punta, 1.8 * s, _relleno(const Color(0xFFDCFCE7)));
  }

  @override
  bool shouldRepaint(PintorLatido old) =>
      old.golpes != golpes || old.fase != fase || old.color != color;
}

/// Lo que se hace mientras se escucha el corazón: `dormir`, `andar` o
/// `correr`, en una escena apaisada (200 × 80). [fase] mueve al niño.
class PintorEscenaActividad extends CustomPainter {
  const PintorEscenaActividad({required this.actividad, this.fase = 0});

  final String actividad;
  final double fase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.width * .05),
      ),
    );
    final k = size.width / 200;
    canvas.scale(k);
    final alto = size.height / k;
    pintarEscenaActividad(canvas, actividad, alto, fase);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorEscenaActividad old) =>
      old.actividad != actividad || old.fase != fase;
}

/// La escena de una actividad en una rejilla de 200 de ancho.
void pintarEscenaActividad(
  Canvas canvas,
  String actividad,
  double alto,
  double fase, {
  bool sudor = false,
}) {
  final suelo = alto * .82;
  void cielo(List<Color> colores) {
    final r = Rect.fromLTWH(0, 0, 200, suelo);
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colores,
        ).createShader(r),
    );
  }

  switch (actividad) {
    case 'dormir':
      // Un dormitorio de noche.
      cielo(const [Color(0xFF312E81), Color(0xFF4338CA)]);
      canvas.drawRect(
        Rect.fromLTWH(0, suelo, 200, alto - suelo),
        _relleno(const Color(0xFF6D28D9)),
      );
      _pintar(
        canvas,
        _caja(126, 8, 176, 46, 3),
        const Color(0xFF1E1B4B),
        grosor: 2,
        borde: const Color(0xFFA5B4FC),
      );
      canvas.drawLine(
        const Offset(151, 8),
        const Offset(151, 46),
        _trazo(const Color(0xFFA5B4FC), 1.6),
      );
      final luna = Path.combine(
        PathOperation.difference,
        _circ(const Offset(140, 24), 8),
        _circ(const Offset(144, 21), 7),
      );
      canvas.drawPath(luna, _relleno(const Color(0xFFFDE68A)));
      for (final (x, y) in const [
        (160.0, 16.0),
        (168.0, 34.0),
        (132.0, 38.0),
      ]) {
        canvas.drawCircle(Offset(x, y), 1.1, _relleno(Colors.white));
      }
      // La cama.
      _pintar(
        canvas,
        _caja(14, suelo - 42, 22, suelo + 2, 3),
        const Color(0xFF92400E),
      );
      _pintar(
        canvas,
        _caja(18, suelo - 20, 116, suelo - 6, 3),
        const Color(0xFFB45309),
      );
      _pintar(
        canvas,
        _caja(110, suelo - 24, 117, suelo + 2, 3),
        const Color(0xFF92400E),
      );
      _pintar(
        canvas,
        _ovalo(Offset(36, suelo - 24), 30, 13),
        Colors.white,
        grosor: 1,
        borde: const Color(0xFFCBD5E1),
      );
      // El niño, con la cabeza en la almohada y los ojos cerrados.
      final cabeza = Offset(38, suelo - 30);
      _pintar(canvas, _circ(cabeza, 9), _piel, grosor: 1, borde: _contorno);
      final pelo = Path()
        ..moveTo(cabeza.dx - 9, cabeza.dy + 2)
        ..quadraticBezierTo(
          cabeza.dx - 9,
          cabeza.dy - 10,
          cabeza.dx + 2,
          cabeza.dy - 9,
        )
        ..quadraticBezierTo(
          cabeza.dx + 8,
          cabeza.dy - 7,
          cabeza.dx + 9,
          cabeza.dy - 2,
        )
        ..quadraticBezierTo(
          cabeza.dx,
          cabeza.dy - 5,
          cabeza.dx - 9,
          cabeza.dy + 2,
        )
        ..close();
      _pintar(canvas, pelo, _pelo);
      for (final dx in [-3.0, 4.0]) {
        canvas.drawArc(
          Rect.fromCenter(center: cabeza + Offset(dx, 1), width: 4, height: 3),
          .2,
          math.pi - .4,
          false,
          _trazo(_contorno, .9),
        );
      }
      // La manta sube y baja despacio con la respiración.
      final respira = 1.2 * math.sin(fase * math.pi * 4);
      final manta = Path()
        ..moveTo(44, suelo - 24)
        ..quadraticBezierTo(70, suelo - 34 - respira, 112, suelo - 26)
        ..lineTo(114, suelo - 8)
        ..lineTo(44, suelo - 8)
        ..close();
      _pintar(
        canvas,
        manta,
        const Color(0xFF22C55E),
        grosor: 1,
        borde: const Color(0xFF14532D),
      );
      for (var x = 54.0; x < 110; x += 12) {
        canvas.drawCircle(
          Offset(x, suelo - 16),
          2,
          _relleno(const Color(0xFFBBF7D0)),
        );
      }
      // Las zetas del sueño, subiendo.
      for (var i = 0; i < 3; i++) {
        final t = (fase * 2 + i / 3) % 1;
        final p = Offset(52 + i * 7 + t * 8, suelo - 40 - t * 22);
        final z = 3.0 + i;
        canvas.drawPath(
          Path()
            ..moveTo(p.dx - z, p.dy - z)
            ..lineTo(p.dx + z, p.dy - z)
            ..lineTo(p.dx - z, p.dy + z)
            ..lineTo(p.dx + z, p.dy + z),
          _trazo(Colors.white.withValues(alpha: 1 - t * .6), 1.4),
        );
      }
    case 'andar':
      // Camino del cole por la mañana.
      cielo(const [Color(0xFFBAE6FD), Color(0xFFE0F2FE)]);
      canvas.drawCircle(
        const Offset(26, 16),
        9,
        _relleno(const Color(0xFFFDE68A)),
      );
      // El cole al fondo.
      _pintar(
        canvas,
        _caja(130, suelo - 44, 196, suelo, 2),
        const Color(0xFFFCA5A5),
        grosor: 1.2,
      );
      _pintar(
        canvas,
        Path()
          ..moveTo(126, suelo - 43)
          ..lineTo(163, suelo - 60)
          ..lineTo(200, suelo - 43)
          ..close(),
        const Color(0xFFB91C1C),
        grosor: 1.2,
      );
      canvas.drawCircle(Offset(163, suelo - 48), 4, _relleno(Colors.white));
      canvas.drawCircle(Offset(163, suelo - 48), 4, _trazo(_contorno, .8));
      for (final x in [138.0, 152.0, 174.0, 188.0]) {
        _pintar(
          canvas,
          _caja(x - 4, suelo - 34, x + 4, suelo - 24, 1),
          const Color(0xFFE0F2FE),
          grosor: .8,
        );
      }
      _pintar(
        canvas,
        _caja(157, suelo - 16, 169, suelo, 1),
        const Color(0xFF92400E),
        grosor: .8,
      );
      // Acera.
      canvas.drawRect(
        Rect.fromLTWH(0, suelo, 200, alto - suelo),
        _relleno(const Color(0xFFD6D3D1)),
      );
      for (var x = 0.0; x < 200; x += 18) {
        canvas.drawLine(
          Offset(x, suelo),
          Offset(x - 6, alto),
          _trazo(const Color(0xFFA8A29E), .8),
        );
      }
      _ninoPerfil(
        canvas,
        Offset(72, suelo),
        58,
        paso: fase * math.pi * 2 * 3,
        mochila: true,
      );
    default:
      // El parque por la tarde.
      cielo(const [Color(0xFFFED7AA), Color(0xFFFFF7ED)]);
      canvas.drawCircle(
        const Offset(176, 18),
        10,
        _relleno(const Color(0xFFFB923C)),
      );
      for (final (x, r) in const [(20.0, 16.0), (150.0, 13.0)]) {
        _pintar(
          canvas,
          _caja(x - 2.5, suelo - 26, x + 2.5, suelo, 1.5),
          const Color(0xFF92400E),
        );
        _pintar(
          canvas,
          _unir([
            _circ(Offset(x, suelo - 28 - r * .4), r),
            _circ(Offset(x - r * .7, suelo - 24), r * .7),
            _circ(Offset(x + r * .7, suelo - 24), r * .7),
          ]),
          const Color(0xFF22C55E),
          grosor: 1,
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(0, suelo, 200, alto - suelo),
        _relleno(const Color(0xFF86EFAC)),
      );
      canvas.drawLine(
        Offset(0, suelo),
        Offset(200, suelo),
        _trazo(const Color(0xFF16A34A), 1),
      );
      final prisa = _trazo(const Color(0xFFFB923C), 1.4);
      for (var i = 0; i < 3; i++) {
        canvas.drawLine(
          Offset(58 - i * 4, suelo - 30 + i * 8),
          Offset(76 - i * 4, suelo - 30 + i * 8),
          prisa,
        );
      }
      _ninoPerfil(
        canvas,
        Offset(102, suelo),
        58,
        paso: fase * math.pi * 2 * 5,
        corre: true,
        sudor: sudor,
        camiseta: const Color(0xFFF97316),
      );
  }
}

// --- Medio: el circuito ---

/// Dónde está cada sitio del circuito, en un cuadro de 100 × 110.
const sitiosCircuito = {
  'pulmones': Offset(50, 17),
  'corazon': Offset(50, 50),
  'musculo': Offset(50, 92),
};

/// Las cuatro tuberías del circuito: dos al salir del corazón y dos de
/// vuelta. Se dibujan con su color: rojo con oxígeno, azul sin él.
Path tuboCircuito(String desde, String hasta, double s) {
  Offset p(double x, double y) => Offset(x * s, y * s);
  final a = sitiosCircuito[desde]!;
  final b = sitiosCircuito[hasta]!;
  // Por la izquierda las que salen del corazón y por la derecha las que
  // vuelven a él.
  final lado = desde == 'corazon' ? -1.0 : 1.0;
  final x = 50 + lado * 34;
  return Path()
    ..moveTo(a.dx * s, a.dy * s)
    ..cubicTo(
      p(x, a.dy).dx,
      p(x, a.dy).dy,
      p(x, b.dy).dx,
      p(x, b.dy).dy,
      b.dx * s,
      b.dy * s,
    );
}

/// Si una tubería lleva sangre con oxígeno.
bool tuboConOxigeno(String desde, String hasta) =>
    (desde == 'pulmones' && hasta == 'corazon') ||
    (desde == 'corazon' && hasta == 'musculo');

const tubosCircuito = [
  ('corazon', 'pulmones'),
  ('pulmones', 'corazon'),
  ('corazon', 'musculo'),
  ('musculo', 'corazon'),
];

/// El mapa del circuito con el glóbulo rojo.
class PintorCircuito extends CustomPainter {
  const PintorCircuito({
    required this.lugar,
    required this.oxigeno,
    this.destino,
    this.t = 0,
    this.conGlobulo = true,
  });

  /// Si se pinta el glóbulo quieto (la pantalla puede ponerlo encima para
  /// que se arrastre). Mientras viaja se pinta siempre.
  final bool conGlobulo;

  /// Dónde está el glóbulo rojo.
  final String lugar;

  /// Adónde viaja (mientras [t] va de 0 a 1).
  final String? destino;
  final double t;

  /// De 0 (oscuro) a 1 (rojo vivo).
  final double oxigeno;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.clipRRect(
      RRect.fromLTRBR(0, 0, size.width, size.height, Radius.circular(10 * s)),
    );
    // Un esquema, sin cuerpo detrás: fondo claro con puntitos.
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFFFF7F2)));
    final punto = _relleno(const Color(0xFFF5D5C5));
    for (var x = 5.0; x < 100; x += 10) {
      for (var y = 5.0; y < 110; y += 10) {
        canvas.drawCircle(Offset(x * s, y * s), .5 * s, punto);
      }
    }
    // Las tuberías: un borde oscuro, el color y un brillo.
    for (final (desde, hasta) in tubosCircuito) {
      final tubo = tuboCircuito(desde, hasta, s);
      final color = tuboConOxigeno(desde, hasta) ? _arteria : _vena;
      canvas.drawPath(tubo, _trazo(color.withValues(alpha: .18), 10 * s));
      canvas.drawPath(tubo, _trazo(_oscuro(color, .35), 5 * s));
      canvas.drawPath(tubo, _trazo(color, 3.8 * s));
      canvas.drawPath(
        tubo,
        _trazo(Colors.white.withValues(alpha: .35), .9 * s),
      );
      // Flechitas que dicen hacia dónde va la sangre; corren mientras el
      // glóbulo viaja.
      final m = tubo.computeMetrics().first;
      for (var i = 0; i < 3; i++) {
        final f = (.2 + i * .3 + t * .3) % 1;
        final tg = m.getTangentForOffset(m.length * f)!;
        final dir = tg.vector;
        final perp = Offset(-dir.dy, dir.dx);
        final c = tg.position;
        canvas.drawPath(
          Path()
            ..moveTo(
              (c - dir * 1.4 * s + perp * 1.6 * s).dx,
              (c - dir * 1.4 * s + perp * 1.6 * s).dy,
            )
            ..lineTo((c + dir * 1.2 * s).dx, (c + dir * 1.2 * s).dy)
            ..lineTo(
              (c - dir * 1.4 * s - perp * 1.6 * s).dx,
              (c - dir * 1.4 * s - perp * 1.6 * s).dy,
            ),
          _trazo(Colors.white, .9 * s),
        );
      }
    }
    // Cada parada en su tarjeta: los pulmones arriba, el corazón en medio
    // y un músculo abajo. Dentro, los capilares donde la sangre cambia de
    // color.
    final pul = sitiosCircuito['pulmones']! * s;
    _tarjeta(
      canvas,
      Rect.fromCenter(center: pul, width: 40 * s, height: 30 * s),
      s,
    );
    _capilares(canvas, pul + Offset(0, 3 * s), 30 * s, _vena, _arteria);
    _pulmones(canvas, pul + Offset(0, 2 * s), 24 * s);
    final mus = sitiosCircuito['musculo']! * s;
    _tarjeta(
      canvas,
      Rect.fromCenter(center: mus, width: 34 * s, height: 28 * s),
      s,
    );
    _capilares(canvas, mus, 26 * s, _arteria, _vena);
    canvas.save();
    canvas.translate(mus.dx, mus.dy);
    canvas.rotate(math.pi / 2);
    _musculoPierna(canvas, Offset.zero, 26 * s);
    canvas.restore();
    final cor = sitiosCircuito['corazon']! * s;
    canvas.drawCircle(cor, 13 * s, _relleno(Colors.white));
    canvas.drawCircle(cor, 13 * s, _trazo(const Color(0xFFFBCFE8), .8 * s));
    _corazon(canvas, cor + Offset(0, 2.4 * s), 15 * s);

    var donde = sitiosCircuito[lugar]! * s;
    final d = destino;
    if (d != null && t > 0) {
      final m = tuboCircuito(lugar, d, s).computeMetrics().first;
      donde = m.getTangentForOffset(m.length * t.clamp(0, 1))!.position;
    } else if (!conGlobulo) {
      canvas.restore();
      return;
    }
    globuloRojo(
      canvas,
      donde + Offset(9 * s, -6 * s) * (d == null ? 1 : 0),
      6 * s,
      colorSangre(oxigeno),
    );
    canvas.restore();
  }

  void _tarjeta(Canvas canvas, Rect r, double s) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(5 * s));
    canvas.drawRRect(
      rr.shift(Offset(0, .8 * s)),
      _relleno(const Color(0x22000000)),
    );
    canvas.drawRRect(rr, _relleno(Colors.white));
    canvas.drawRRect(rr, _trazo(const Color(0xFFF5C9A8), .8 * s));
  }

  void _capilares(Canvas canvas, Offset c, double a, Color entra, Color sale) {
    for (var i = 0; i < 9; i++) {
      final x = c.dx - a * .48 + i * a * .12;
      final color = Color.lerp(entra, sale, i / 8)!.withValues(alpha: .55);
      canvas.drawPath(
        Path()
          ..moveTo(x, c.dy - a * .3)
          ..quadraticBezierTo(x + a * .05, c.dy, x, c.dy + a * .3),
        _trazo(color, a * .018),
      );
    }
  }

  @override
  bool shouldRepaint(PintorCircuito old) =>
      old.lugar != lugar ||
      old.destino != destino ||
      old.t != t ||
      old.oxigeno != oxigeno ||
      old.conGlobulo != conGlobulo;
}

/// Los dos pulmones de frente, con la tráquea y los bronquios. El de la
/// derecha del dibujo (el izquierdo del cuerpo) deja hueco al corazón.
void _pulmones(Canvas canvas, Offset c, double a, {double llenado = 1}) {
  final ancho = 1 + .1 * llenado;
  final alto = 1 + .06 * llenado;
  canvas.save();
  canvas.translate(c.dx, c.dy + a * .06);
  canvas.scale(ancho, alto);
  final derecho = _curva(
    Offset.zero,
    a,
    '-.06 -.42 / -.3 -.46 -.47 -.05 -.47 .3 / -.47 .44 -.36 .47 -.24 .41 / -.15 .37 -.07 .37 -.06 .3 / -.06 .1 -.06 -.2 -.06 -.42',
  );
  final izquierdo = _curva(
    Offset.zero,
    a,
    '.06 -.42 / .3 -.46 .47 -.05 .47 .3 / .47 .44 .36 .47 .24 .41 / .16 .37 .1 .37 .08 .3 / .16 .2 .14 .06 .06 .04 / .06 -.1 .06 -.3 .06 -.42',
  );
  for (final p in [derecho, izquierdo]) {
    _pintar(canvas, p, _pulmon, grosor: a * .025, borde: _pulmonBorde);
  }
  // Cisuras entre lóbulos.
  final cisura = _trazo(_oscuro(_pulmon, .3), a * .014);
  canvas.drawPath(
    Path()
      ..moveTo(-a * .44, a * .02)
      ..quadraticBezierTo(-a * .24, a * .02, -a * .08, -a * .12),
    cisura,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-a * .45, a * .2)
      ..quadraticBezierTo(-a * .28, a * .26, -a * .08, a * .12),
    cisura,
  );
  canvas.drawPath(
    Path()
      ..moveTo(a * .45, a * .2)
      ..quadraticBezierTo(a * .3, a * .02, a * .1, -a * .16),
    cisura,
  );
  // Tráquea con sus anillos y el árbol de los bronquios.
  final via = const Color(0xFFCBD5E1);
  _pintar(
    canvas,
    _capsula(Offset(0, -a * .62), Offset(0, -a * .16), a * .09),
    via,
    grosor: a * .015,
    borde: const Color(0xFF64748B),
  );
  for (var y = -.58; y < -.18; y += .06) {
    canvas.drawLine(
      Offset(-a * .04, a * y),
      Offset(a * .04, a * y),
      _trazo(const Color(0xFF94A3B8), a * .012),
    );
  }
  void rama(
    Offset desde,
    double angulo,
    double largo,
    double grosor,
    int nivel,
  ) {
    final hasta = desde + Offset(math.sin(angulo), math.cos(angulo)) * largo;
    canvas.drawLine(desde, hasta, _trazo(const Color(0xFFE2E8F0), grosor));
    canvas.drawLine(
      desde,
      hasta,
      _trazo(const Color(0xFF94A3B8).withValues(alpha: .5), grosor * .35),
    );
    if (nivel == 0) return;
    rama(hasta, angulo - .45, largo * .62, grosor * .7, nivel - 1);
    rama(hasta, angulo + .45, largo * .62, grosor * .7, nivel - 1);
  }

  for (final lado in [-1.0, 1.0]) {
    rama(Offset(0, -a * .17), lado * 1.0, a * .18, a * .06, 2);
  }
  canvas.restore();
}

/// Un músculo con forma de huso: tendones arriba y abajo y las fibras en
/// haces.
void _musculoPierna(Canvas canvas, Offset c, double a) {
  final tendon = const Color(0xFFF5F0E6);
  _pintar(
    canvas,
    _capsula(c + Offset(0, -a * .5), c + Offset(0, -a * .3), a * .12),
    tendon,
    grosor: a * .015,
    borde: const Color(0xFFB8A88A),
  );
  _pintar(
    canvas,
    _capsula(c + Offset(0, a * .3), c + Offset(0, a * .5), a * .12),
    tendon,
    grosor: a * .015,
    borde: const Color(0xFFB8A88A),
  );
  final vientre = _curva(
    c,
    a,
    '0 -.4 / .3 -.3 .34 .3 0 .4 / -.34 .3 -.3 -.3 0 -.4',
  );
  _pintar(
    canvas,
    vientre,
    _musculo,
    grosor: a * .02,
    borde: const Color(0xFF7F1D1D),
  );
  canvas.save();
  canvas.clipPath(vientre);
  final fibra = _trazo(
    const Color(0xFF991B1B).withValues(alpha: .45),
    a * .012,
  );
  for (var i = -4; i <= 4; i++) {
    final x = c.dx + i * a * .05;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + i * a * .012, c.dy - a * .4)
        ..quadraticBezierTo(
          x * 1 + i * a * .015,
          c.dy,
          c.dx + i * a * .012,
          c.dy + a * .4,
        ),
      fibra,
    );
  }
  canvas.restore();
}

// --- Paradas ---

/// El órgano de una parada, grande. [t] va de 0 a 1 mientras se hace el
/// intercambio; en el riñón, la orina baja a la vejiga.
class PintorParada extends CustomPainter {
  const PintorParada({required this.lugar, this.t = 0, this.vejiga = 0});

  final String lugar;
  final double t;

  /// Lo llena que está la vejiga, de 0 a 1.
  final double vejiga;

  @override
  void paint(Canvas canvas, Size size) {
    // Cabe entero aunque el recuadro sea más bajo que ancho.
    final s = math.min(size.width, size.height * 1.1) / 100;
    final c = size.center(Offset.zero);
    switch (lugar) {
      case 'pulmones':
        _pulmones(canvas, c + Offset(0, 6 * s), 74 * s, llenado: .6 + .4 * t);
      case 'musculo':
        _musculoPierna(canvas, c, 90 * s);
      case 'intestino':
        _intestino(canvas, c, 84 * s);
      case 'rinon':
        _rinon(canvas, c, 84 * s, vejiga, t);
      case 'corazon':
        _corazon(canvas, c + Offset(0, 10 * s), 62 * s);
    }
  }

  @override
  bool shouldRepaint(PintorParada old) =>
      old.lugar != lugar || old.t != t || old.vejiga != vejiga;
}

/// El intestino delgado: un tubo largo y plegado, con su pared llena de
/// vellosidades.
void _intestino(Canvas canvas, Offset c, double a) {
  final tubo = Path()..moveTo(c.dx - a * .38, c.dy - a * .32);
  for (var i = 0; i < 4; i++) {
    final y = c.dy - a * .32 + i * a * .2;
    final lado = i.isEven ? 1.0 : -1.0;
    tubo.cubicTo(
      c.dx + lado * a * .52,
      y,
      c.dx + lado * a * .52,
      y + a * .2,
      c.dx + lado * a * .05,
      y + a * .2,
    );
  }
  canvas.drawPath(tubo, _trazo(const Color(0xFFBE185D), a * .16));
  canvas.drawPath(tubo, _trazo(const Color(0xFFF472B6), a * .135));
  canvas.drawPath(tubo, _trazo(const Color(0xFFFBCFE8), a * .06));
  canvas.drawPath(tubo, _trazo(Colors.white.withValues(alpha: .5), a * .015));
  // Vasitos que lo riegan.
  final metrica = tubo.computeMetrics().first;
  for (var d = a * .1; d < metrica.length; d += a * .22) {
    final tg = metrica.getTangentForOffset(d)!;
    final n = Offset(-tg.vector.dy, tg.vector.dx);
    canvas.drawLine(
      tg.position + n * a * .03,
      tg.position + n * a * .07,
      _trazo(_arteria.withValues(alpha: .6), a * .01),
    );
  }
  // Vellosidades: deditos en la pared.
  final dedo = _trazo(const Color(0xFFDB2777), a * .014);
  for (var d = 0.0; d < metrica.length; d += a * .035) {
    final tg = metrica.getTangentForOffset(d)!;
    final n = Offset(-tg.vector.dy, tg.vector.dx);
    canvas.drawLine(
      tg.position - n * a * .028,
      tg.position - n * a * .052,
      dedo,
    );
  }
}

/// El riñón (con forma de judía, corteza, pirámides y pelvis), su arteria
/// y su vena, el uréter y la vejiga.
void _rinon(Canvas canvas, Offset c, double a, double vejiga, double t) {
  final centro = c + Offset(-a * .12, -a * .12);
  // Arteria y vena por el hueco del riñón.
  final arteria = Path()
    ..moveTo(centro.dx + a * .1, centro.dy - a * .04)
    ..quadraticBezierTo(
      centro.dx + a * .3,
      centro.dy - a * .1,
      centro.dx + a * .48,
      centro.dy - a * .14,
    );
  final vena = Path()
    ..moveTo(centro.dx + a * .1, centro.dy + a * .04)
    ..quadraticBezierTo(
      centro.dx + a * .3,
      centro.dy,
      centro.dx + a * .48,
      centro.dy - a * .02,
    );
  canvas.drawPath(vena, _trazo(_oscuro(_vena, .3), a * .07));
  canvas.drawPath(vena, _trazo(_vena, a * .05));
  canvas.drawPath(arteria, _trazo(_oscuro(_arteria, .3), a * .06));
  canvas.drawPath(arteria, _trazo(_arteria, a * .04));
  final judia = _curva(
    centro,
    a,
    '.08 -.32 / -.12 -.42 -.36 -.3 -.36 0 / -.36 .3 -.12 .42 .08 .32 / .16 .28 .14 .1 .08 .06 / .04 .02 .04 -.02 .08 -.06 / .14 -.1 .16 -.28 .08 -.32',
  );
  _pintar(
    canvas,
    judia,
    const Color(0xFFA0462F),
    grosor: a * .02,
    borde: const Color(0xFF5B2314),
  );
  // Pirámides de la médula.
  for (var i = 0; i < 5; i++) {
    final ang = math.pi * (.65 + i * .175);
    final base = centro + Offset(math.cos(ang), math.sin(ang)) * a * .27;
    final punta = centro + Offset(math.cos(ang), math.sin(ang)) * a * .1;
    final perp = Offset(-math.sin(ang), math.cos(ang)) * a * .06;
    final p = Path()
      ..moveTo((base + perp).dx, (base + perp).dy)
      ..lineTo(punta.dx, punta.dy)
      ..lineTo((base - perp).dx, (base - perp).dy)
      ..close();
    canvas.drawPath(p, _relleno(const Color(0xFF7C2D12)));
  }
  // La pelvis, donde se junta la orina.
  final pelvis = _ovalo(centro + Offset(a * .02, 0), a * .14, a * .2);
  _pintar(
    canvas,
    pelvis,
    const Color(0xFFFDE68A),
    grosor: a * .01,
    borde: const Color(0xFFCA8A04),
  );
  // Uréter que baja hasta la vejiga.
  final bolsa = Rect.fromCenter(
    center: c + Offset(a * .22, a * .36),
    width: a * .32,
    height: a * .24,
  );
  final ureter = Path()
    ..moveTo(centro.dx + a * .04, centro.dy + a * .08)
    ..cubicTo(
      centro.dx + a * .06,
      centro.dy + a * .3,
      bolsa.center.dx - a * .14,
      bolsa.top - a * .1,
      bolsa.center.dx - a * .08,
      bolsa.top + a * .02,
    );
  canvas.drawPath(ureter, _trazo(const Color(0xFFCA8A04), a * .05));
  canvas.drawPath(ureter, _trazo(const Color(0xFFFDE68A), a * .03));
  _pintar(canvas, Path()..addOval(bolsa), const Color(0xFFFEF3C7));
  canvas.save();
  canvas.clipPath(Path()..addOval(bolsa));
  final nivel = bolsa.bottom - bolsa.height * vejiga.clamp(0, 1);
  canvas.drawRect(
    Rect.fromLTRB(bolsa.left, nivel, bolsa.right, bolsa.bottom),
    _relleno(const Color(0xFFFACC15)),
  );
  canvas.drawLine(
    Offset(bolsa.left, nivel),
    Offset(bolsa.right, nivel),
    _trazo(const Color(0xFFFEF08A), a * .01),
  );
  canvas.restore();
  canvas.drawOval(bolsa, _trazo(const Color(0xFFCA8A04), a * .02));
  canvas.drawOval(
    Rect.fromCenter(
      center: bolsa.center + Offset(-a * .06, -a * .05),
      width: a * .06,
      height: a * .03,
    ),
    _relleno(Colors.white.withValues(alpha: .6)),
  );
  // Gotas de orina bajando por el uréter.
  if (t > 0 && t < 1) {
    final m = ureter.computeMetrics().first;
    for (final desfase in const [0.0, .33, .66]) {
      final f = (t * 2 + desfase) % 1;
      final punto = m.getTangentForOffset(m.length * f)!.position;
      canvas.drawCircle(punto, a * .022, _relleno(const Color(0xFFEAB308)));
    }
  }
}

/// Una parada vista de cerca: arriba, el órgano; en medio, la pared fina
/// del capilar, hecha de células planas; abajo, la sangre con glóbulos
/// rojos que van pasando. Las sustancias se ponen encima, como widgets.
class PintorIntercambio extends CustomPainter {
  const PintorIntercambio({
    required this.lugar,
    required this.oxigeno,
    this.t = 0,
    this.vejiga = 0,
    this.soloIntercambio = false,
  });

  final String lugar;

  /// De 0 a 1, el color de los glóbulos rojos.
  final double oxigeno;

  /// De 0 a 1 mientras se termina el intercambio.
  final double t;

  /// En el riñón, lo llena que está la vejiga.
  final double vejiga;
  final bool soloIntercambio;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pared = h * .47;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final arriba = Rect.fromLTRB(0, 0, w, pared);
    final u = math.min(w, h) / 100;
    switch (lugar) {
      case 'pulmones':
        if (!soloIntercambio) {
          canvas.drawRect(
            arriba,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
              ).createShader(arriba),
          );
          // Las paredes de los alvéolos: bolsitas de aire, una junto a otra.
          for (var i = 0; i < 5; i++) {
            final c = Offset(w * (i + .5) / 5, pared * (i.isEven ? .48 : .38));
            final r = w * .11;
            canvas.drawCircle(
              c,
              r,
              _relleno(Colors.white.withValues(alpha: .35)),
            );
            canvas.drawCircle(c, r, _trazo(const Color(0xFFF9A8D4), 2.4 * u));
          }
        }
        // El aire que entra y sale.
        for (var i = 0; i < 4; i++) {
          final y = pared * (.12 + i * .06);
          final x = w * ((i * .27 + t * .4) % 1);
          canvas.drawPath(
            Path()
              ..moveTo(x, y)
              ..quadraticBezierTo(x + w * .04, y - 3 * u, x + w * .08, y),
            _trazo(Colors.white, 1.4 * u),
          );
        }
      case 'intestino':
        if (!soloIntercambio) {
          canvas.drawRect(arriba, _relleno(const Color(0xFFFDF2F8)));
          // Las vellosidades bajan hasta la pared, con la comida digerida
          // entre ellas.
          for (var i = 0; i < 18; i++) {
            final x = (i * 37 % 100) / 100;
            final y = .06 + (i * 53 % 34) / 100;
            canvas.drawCircle(
              Offset(w * x, pared * y * 1.6),
              (1.4 + (i % 3)) * u,
              _relleno(
                i % 2 == 0 ? const Color(0xFFFBCFE8) : const Color(0xFFFDE68A),
              ),
            );
          }
          for (var i = 0; i < 7; i++) {
            final x = w * (i + .5) / 7;
            final dedo = _capsula(
              Offset(x, pared * .55),
              Offset(x, pared + 2 * u),
              w * .07,
            );
            _pintar(
              canvas,
              dedo,
              const Color(0xFFF9A8D4),
              grosor: 1 * u,
              borde: const Color(0xFFDB2777),
            );
            canvas.drawLine(
              Offset(x, pared * .62),
              Offset(x, pared),
              _trazo(_arteria.withValues(alpha: .4), 1 * u),
            );
          }
        }
      case 'rinon':
        if (!soloIntercambio) {
          canvas.drawRect(arriba, _relleno(const Color(0xFFFFF7ED)));
        }
        // El tubito donde se forma la orina, que baja a la vejiga.
        final tubo = Path()
          ..moveTo(w * .05, pared * .55)
          ..cubicTo(
            w * .4,
            pared * .2,
            w * .6,
            pared * .9,
            w * .8,
            pared * .45,
          );
        canvas.drawPath(tubo, _trazo(const Color(0xFFD97706), w * .07));
        canvas.drawPath(tubo, _trazo(const Color(0xFFFEF3C7), w * .05));
        canvas.drawPath(tubo, _trazo(const Color(0xFFFDE68A), w * .025));
        // La orina corre por el tubito.
        final m = tubo.computeMetrics().first;
        for (var i = 0; i < 6; i++) {
          final f = (i / 6 + t * .5) % 1;
          canvas.drawCircle(
            m.getTangentForOffset(m.length * f)!.position,
            w * .008,
            _relleno(const Color(0xFFCA8A04)),
          );
        }
        final bolsa = Rect.fromCenter(
          center: Offset(w * .9, pared * .3),
          width: w * .14,
          height: w * .11,
        );
        _pintar(canvas, Path()..addOval(bolsa), const Color(0xFFFEF3C7));
        canvas.save();
        canvas.clipPath(Path()..addOval(bolsa));
        canvas.drawRect(
          Rect.fromLTRB(
            bolsa.left,
            bolsa.bottom - bolsa.height * vejiga.clamp(0, 1),
            bolsa.right,
            bolsa.bottom,
          ),
          _relleno(const Color(0xFFFACC15)),
        );
        canvas.restore();
        canvas.drawOval(bolsa, _trazo(const Color(0xFFCA8A04), w * .008));
      default:
        if (!soloIntercambio) {
          canvas.drawRect(arriba, _relleno(const Color(0xFFF7D6CB)));
          // Fibras del músculo, largas, con sus bandas, y mitocondrias.
          final alto = pared / 4.2;
          for (var i = 0; i < 4; i++) {
            final y = alto * (.4 + i * 1.02);
            final fibra = RRect.fromLTRBR(
              -10,
              y,
              w + 10,
              y + alto * .86,
              Radius.circular(alto * .4),
            );
            canvas.drawRRect(fibra, _relleno(const Color(0xFFE88B7D)));
            canvas.save();
            canvas.clipRRect(fibra);
            for (var x = (i * 7) % 9 * u; x < w; x += 4.5 * u) {
              canvas.drawLine(
                Offset(x, y),
                Offset(x, y + alto),
                _trazo(const Color(0xFFC0584A), 1.2 * u),
              );
            }
            canvas.restore();
            canvas.drawRRect(fibra, _trazo(const Color(0xFFB4483C), .8 * u));
            final mito = Offset(w * ((i * .31 + .15) % 1), y + alto * .43);
            _pintar(
              canvas,
              _ovalo(mito, 9 * u, 4.5 * u),
              const Color(0xFFF59E0B),
              grosor: .6 * u,
            );
          }
        }
    }
    if (!soloIntercambio) {
      // La sangre, abajo.
      final abajo = Rect.fromLTRB(0, pared, w, h);
      canvas.drawRect(
        abajo,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE4E6), Color(0xFFFECDD3)],
          ).createShader(abajo),
      );
    }
    // La pared del capilar: células planas con su núcleo, muy finas.
    final grueso = h * .028;
    final celulas = 7;
    for (var i = 0; i < celulas; i++) {
      final x0 = w * i / celulas;
      final x1 = w * (i + 1) / celulas - w * .006;
      final celula = RRect.fromLTRBR(
        x0 + w * .003,
        pared - grueso / 2,
        x1,
        pared + grueso / 2,
        Radius.circular(grueso / 2),
      );
      canvas.drawRRect(celula, _relleno(const Color(0xFFFBCFE8)));
      canvas.drawRRect(celula, _trazo(const Color(0xFFDB2777), .9 * u));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset((x0 + x1) / 2, pared),
          width: w * .05,
          height: grueso * .55,
        ),
        _relleno(const Color(0xFFA21CAF)),
      );
    }
    // Glóbulos rojos que pasan por el fondo del vaso, y alguna plaqueta.
    final r = math.min(w * .05, h * .045);
    for (var i = 0; i < 5; i++) {
      final x = (w + 4 * r) * ((i / 5 + t * .5) % 1) - 2 * r;
      final y = h - r * (1.6 + (i % 2) * .5);
      globuloRojo(canvas, Offset(x, y), r, colorSangre(oxigeno));
    }
    for (var i = 0; i < 3; i++) {
      final x = (w + 4 * r) * ((i / 3 + .15 + t * .5) % 1) - 2 * r;
      _pintar(
        canvas,
        _ovalo(Offset(x, h - r * 3.4), r * .7, r * .4),
        const Color(0xFFFBBF24),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorIntercambio old) =>
      old.soloIntercambio != soloIntercambio ||
      old.lugar != lugar ||
      old.oxigeno != oxigeno ||
      old.t != t ||
      old.vejiga != vejiga;
}

/// Una sustancia de la sangre, dibujada como lo que es: el oxígeno, dos
/// átomos unidos; el dióxido de carbono, tres; los nutrientes, un azúcar
/// en anillo y unos granitos; los desechos, motitas.
class PintorSustancia extends CustomPainter {
  const PintorSustancia(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * .5;
    switch (id) {
      case 'o2':
        for (final dx in [-.26, .26]) {
          _pintar(
            canvas,
            _circ(c + Offset(dx * r, 0), r * .34),
            const Color(0xFF38BDF8),
            grosor: r * .05,
            borde: const Color(0xFF0369A1),
          );
        }
      case 'co2':
        for (final dx in [-.46, .46]) {
          _pintar(
            canvas,
            _circ(c + Offset(dx * r, 0), r * .26),
            const Color(0xFF38BDF8),
            grosor: r * .05,
            borde: const Color(0xFF0369A1),
          );
        }
        _pintar(
          canvas,
          _circ(c, r * .3),
          const Color(0xFF475569),
          grosor: r * .05,
          borde: const Color(0xFF1E293B),
        );
      case 'nutrientes':
        final anillo = Path();
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3 + math.pi / 6;
          final p =
              c +
              Offset(-r * .18, -r * .08) +
              Offset(math.cos(a), math.sin(a)) * r * .34;
          i == 0 ? anillo.moveTo(p.dx, p.dy) : anillo.lineTo(p.dx, p.dy);
        }
        anillo.close();
        _pintar(
          canvas,
          anillo,
          const Color(0xFFFBBF24),
          grosor: r * .06,
          borde: const Color(0xFFB45309),
        );
        for (final (dx, dy) in const [(.38, .3), (.5, -.05), (.18, .48)]) {
          _pintar(
            canvas,
            _circ(c + Offset(dx * r, dy * r), r * .13),
            const Color(0xFFF59E0B),
            grosor: r * .04,
            borde: const Color(0xFFB45309),
          );
        }
      default:
        for (final (dx, dy, t) in const [
          (-.35, -.2, .17),
          (.1, -.35, .13),
          (.32, .05, .19),
          (-.1, .3, .15),
          (-.4, .32, .1),
        ]) {
          _pintar(
            canvas,
            _blandito(c + Offset(dx * r, dy * r), t * r),
            const Color(0xFF84CC16),
            grosor: r * .04,
            borde: const Color(0xFF3F6212),
          );
        }
    }
  }

  Path _blandito(Offset c, double r) =>
      _curva(c, r, '0 -1 / .9 -1 1.1 .6 .2 1 / -.7 1.2 -1.1 -.3 0 -1');

  @override
  bool shouldRepaint(PintorSustancia old) => old.id != id;
}

// --- Respirar con el diafragma ---

/// El pecho por dentro: tráquea, pulmones, costillas y diafragma. Con
/// [llenado] a 1 los pulmones están llenos y el diafragma abajo.
class PintorDiafragma extends CustomPainter {
  const PintorDiafragma({
    required this.llenado,
    this.aire = 0,
    this.desplazamiento = 0,
    this.asa = false,
  });

  final double llenado;

  /// Lo que se ha movido el diafragma con el dedo, en fracción del ancho.
  final double desplazamiento;

  /// Si se dibuja el asa con flechas que invita a moverlo.
  final bool asa;

  /// Si el aire entra (1), sale (-1) o está quieto (0), para el aire.
  final int aire;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final l = llenado.clamp(0.0, 1.0);
    canvas.save();
    canvas.scale(s);
    // El tronco por dentro, sin cabeza: el cuello arriba y los hombros. Se
    // ensancha un poco al coger aire.
    final tronco = Path()
      ..moveTo(41, -2)
      ..lineTo(59, -2)
      ..lineTo(59, 12)
      ..quadraticBezierTo(62, 18, 80 + 2 * l, 21)
      ..quadraticBezierTo(92 + 3 * l, 24, 92 + 3 * l, 38)
      ..lineTo(88 + 3 * l, 106)
      ..lineTo(12 - 3 * l, 106)
      ..lineTo(8 - 3 * l, 38)
      ..quadraticBezierTo(8 - 3 * l, 24, 20 - 2 * l, 21)
      ..quadraticBezierTo(38, 18, 41, 12)
      ..close();
    canvas.drawPath(tronco, _relleno(const Color(0xFFFCE3CF)));
    canvas.drawPath(tronco, _trazo(const Color(0xFFE8B896), 1.2));
    // Las clavículas.
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(50 + lado * 6, 22)
          ..quadraticBezierTo(50 + lado * 20, 19, 50 + lado * 34, 24),
        _trazo(const Color(0xFFE7D7C1), 2.4),
      );
    }
    // La tráquea sube por el cuello hasta arriba.
    _pintar(
      canvas,
      _caja(47.6, -4, 52.4, 22, 2),
      const Color(0xFFCBD5E1),
      grosor: .6,
      borde: const Color(0xFF64748B),
    );
    for (var y = 0.0; y < 20; y += 3) {
      canvas.drawLine(
        Offset(48, y),
        Offset(52, y),
        _trazo(const Color(0xFF94A3B8), .6),
      );
    }
    // Costillas (detrás de los pulmones).
    final costilla = _trazo(const Color(0xFFE7D7C1), 2.2);
    for (var i = 0; i < 6; i++) {
      final y = 32.0 + i * 8.5 + l * 1.5;
      for (final lado in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(50 + lado * 3, y)
            ..quadraticBezierTo(
              50 + lado * (36 + 2 * l),
              y - 6,
              50 + lado * (34 + 3 * l),
              y + 8,
            ),
          costilla,
        );
      }
    }
    _pulmones(canvas, Offset(50, 50 + 3 * l), 50 + 8 * l, llenado: l);
    // El diafragma: una cúpula de músculo bajo los pulmones que baja al
    // coger aire.
    final y = 78 + 10 * l + desplazamiento * 100;
    final arriba = y - (14 - 8 * l);
    final cupula = Path()
      ..moveTo(15, y + 6)
      ..quadraticBezierTo(50, arriba, 85, y + 6)
      ..lineTo(85, y + 10)
      ..quadraticBezierTo(50, arriba + 5, 15, y + 10)
      ..close();
    _pintar(
      canvas,
      cupula,
      _musculo,
      grosor: .8,
      borde: const Color(0xFF7F1D1D),
    );
    final fibra = _trazo(const Color(0xFF991B1B).withValues(alpha: .5), .5);
    for (var x = 20.0; x < 82; x += 4) {
      final f = (x - 15) / 70;
      final yy =
          (1 - f) * (1 - f) * (y + 6) +
          2 * f * (1 - f) * arriba +
          f * f * (y + 6);
      canvas.drawLine(Offset(x, yy + .6), Offset(x + 1, yy + 3.4), fibra);
    }
    canvas.restore();
    if (asa) {
      // Un asa en lo alto de la cúpula con flechas arriba y abajo.
      final c = Offset(50 * s, (y - (4 - 4 * l) - 1) * s);
      canvas.drawCircle(c, 5 * s, _relleno(Colors.white));
      canvas.drawCircle(c, 5 * s, _trazo(const Color(0xFFB91C1C), 1.2 * s));
      final f = _trazo(const Color(0xFFB91C1C), 1.4 * s);
      for (final dir in [-1.0, 1.0]) {
        final punta = c + Offset(0, dir * 3.2 * s);
        canvas.drawLine(punta, punta + Offset(-2 * s, -dir * 1.8 * s), f);
        canvas.drawLine(punta, punta + Offset(2 * s, -dir * 1.8 * s), f);
      }
    }
    if (aire != 0) {
      // Bolitas de aire que entran por la nariz y bajan por la tráquea, o
      // que suben y salen.
      final recorrido = Path()
        ..moveTo(50 * s, 0)
        ..lineTo(50 * s, 33 * s)
        ..lineTo(36 * s, 46 * s);
      final recorrido2 = Path()
        ..moveTo(50 * s, 0)
        ..lineTo(50 * s, 33 * s)
        ..lineTo(64 * s, 46 * s);
      final color = aire > 0
          ? const Color(0xFF0EA5E9)
          : const Color(0xFF94A3B8);
      for (final camino in [recorrido, recorrido2]) {
        final m = camino.computeMetrics().first;
        for (var i = 0; i < 4; i++) {
          var f = (i / 4 + l * .9) % 1;
          if (aire < 0) f = 1 - f;
          final p = m.getTangentForOffset(m.length * f)!.position;
          canvas.drawCircle(p, 1.6 * s, _relleno(color.withValues(alpha: .85)));
          canvas.drawCircle(p, 1.6 * s, _trazo(Colors.white, .4 * s));
        }
      }
      // Y una flecha junto al cuello que dice si entra o sale.
      final flecha = _trazo(color, 1.8 * s);
      final a = Offset(64 * s, (aire > 0 ? 2 : 14) * s);
      final b = Offset(64 * s, (aire > 0 ? 14 : 2) * s);
      canvas.drawLine(a, b, flecha);
      final dir = aire > 0 ? 1.0 : -1.0;
      canvas.drawLine(b, b + Offset(-2.4 * s, -2.4 * s * dir), flecha);
      canvas.drawLine(b, b + Offset(2.4 * s, -2.4 * s * dir), flecha);
    }
  }

  @override
  bool shouldRepaint(PintorDiafragma old) =>
      old.llenado != llenado ||
      old.aire != aire ||
      old.desplazamiento != desplazamiento ||
      old.asa != asa;
}

// --- Dibujos de referencia de las preguntas ---

/// Un dibujo que acompaña a una pregunta y ayuda a pensarla sin dar la
/// respuesta. Rejilla de 200 × 120.
///
/// - `cuerpo-<lugar>`: dónde está ese órgano en el cuerpo.
/// - `corazon-dentro`: el corazón en el pecho, con sus vasos.
/// - `riñones`: el aparato urinario dentro del cuerpo.
/// - `sudor`: un niño que corre y la piel por dentro, con una glándula del
///   sudor.
/// - `actividad-<id>`: una escena de `dormir`, `andar` o `correr`.
class PintorReferenciaSangre extends CustomPainter {
  const PintorReferenciaSangre(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.width * .05),
      ),
    );
    final k = size.width / 200;
    canvas.scale(k);
    final alto = size.height / k;
    if (id.startsWith('actividad-')) {
      pintarEscenaActividad(canvas, id.substring(10), alto, .3);
      canvas.restore();
      return;
    }
    canvas.drawRect(
      Rect.fromLTWH(0, 0, 200, alto),
      _relleno(const Color(0xFFFFF7F2)),
    );
    switch (id) {
      case 'corazon-dentro':
        _troncoClaro(canvas);
        _pulmones(canvas, const Offset(100, 58), 46, llenado: .5);
        _corazon(canvas, const Offset(106, 70), 26);
        _lupa(canvas, const Offset(106, 70), 15, const Offset(160, 60), 34);
        _corazon(canvas, const Offset(160, 66), 40);
      case 'riñones':
        _troncoClaro(canvas);
        // Aorta y vena cava bajando por el centro.
        canvas.drawLine(
          const Offset(97, 40),
          const Offset(97, 120),
          _trazo(_arteria, 4),
        );
        canvas.drawLine(
          const Offset(104, 40),
          const Offset(104, 120),
          _trazo(_vena, 4.4),
        );
        for (final lado in [-1.0, 1.0]) {
          final c = Offset(100 + lado * 17, 76);
          canvas.drawLine(
            Offset(100 + lado * 2, 76),
            c,
            _trazo(lado < 0 ? _arteria : _vena, 2.4),
          );
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.scale(lado * -1, 1);
          final judia = _curva(
            Offset.zero,
            26,
            '.08 -.32 / -.12 -.42 -.36 -.3 -.36 0 / -.36 .3 -.12 .42 .08 .32 / .16 .28 .14 .1 .08 .06 / .04 .02 .04 -.02 .08 -.06 / .14 -.1 .16 -.28 .08 -.32',
          );
          _pintar(
            canvas,
            judia,
            const Color(0xFFA0462F),
            grosor: .8,
            borde: const Color(0xFF5B2314),
          );
          canvas.restore();
          canvas.drawPath(
            Path()
              ..moveTo(c.dx - lado * 2, c.dy + 4)
              ..quadraticBezierTo(
                c.dx - lado * 2,
                c.dy + 24,
                100 + lado * 6,
                108,
              ),
            _trazo(const Color(0xFFCA8A04), 1.8),
          );
        }
        _pintar(
          canvas,
          _ovalo(const Offset(100, 112), 20, 13),
          const Color(0xFFFDE68A),
          grosor: .9,
          borde: const Color(0xFFCA8A04),
        );
      case 'sudor':
        pintarEscenaActividad(canvas, 'correr', alto, .3, sudor: true);
        _pielPorDentro(canvas, Offset(160, alto / 2), 34);
      default:
        // cuerpo-<lugar>
        _troncoClaro(canvas);
        final lugar = id.startsWith('cuerpo-') ? id.substring(7) : id;
        switch (lugar) {
          case 'pulmones':
            _pulmones(canvas, const Offset(100, 60), 50);
          case 'intestino':
            _intestino(canvas, const Offset(100, 88), 36);
          case 'rinon':
            for (final lado in [-1.0, 1.0]) {
              canvas.save();
              canvas.translate(100 + lado * 17, 80);
              canvas.scale(lado * -1, 1);
              _pintar(
                canvas,
                _curva(
                  Offset.zero,
                  24,
                  '.08 -.32 / -.12 -.42 -.36 -.3 -.36 0 / -.36 .3 -.12 .42 .08 .32 / .16 .28 .14 .1 .08 .06 / .04 .02 .04 -.02 .08 -.06 / .14 -.1 .16 -.28 .08 -.32',
                ),
                const Color(0xFFA0462F),
                grosor: .8,
                borde: const Color(0xFF5B2314),
              );
              canvas.restore();
              canvas.drawPath(
                Path()
                  ..moveTo(100 + lado * 15, 84)
                  ..quadraticBezierTo(
                    100 + lado * 15,
                    100,
                    100 + lado * 6,
                    108,
                  ),
                _trazo(const Color(0xFFCA8A04), 1.8),
              );
            }
            _pintar(
              canvas,
              _ovalo(const Offset(100, 112), 20, 13),
              const Color(0xFFFDE68A),
              grosor: .9,
              borde: const Color(0xFFCA8A04),
            );
          case 'musculo':
            for (final lado in [-1.0, 1.0]) {
              canvas.save();
              canvas.translate(100 + lado * 33, 70);
              canvas.rotate(lado * -.25);
              _musculoPierna(canvas, Offset.zero, 30);
              canvas.restore();
            }
          default:
            _corazon(canvas, const Offset(106, 64), 30);
        }
    }
    canvas.restore();
  }

  /// Un círculo de lupa sobre [desde] que se amplía en [hasta].
  void _lupa(Canvas canvas, Offset desde, double r, Offset hasta, double rr) {
    final linea = _trazo(const Color(0xFF94A3B8), 1);
    canvas.drawLine(desde + Offset(0, -r), hasta + Offset(0, -rr), linea);
    canvas.drawLine(desde + Offset(0, r), hasta + Offset(0, rr), linea);
    canvas.drawCircle(desde, r, _trazo(const Color(0xFF94A3B8), 1.2));
    canvas.drawCircle(hasta, rr, _relleno(Colors.white));
    canvas.drawCircle(hasta, rr, _trazo(const Color(0xFF94A3B8), 1.6));
  }

  /// La piel por dentro en un círculo: las capas, un vaso sanguíneo y una
  /// glándula del sudor enrollada con su conducto hasta un poro.
  void _pielPorDentro(Canvas canvas, Offset c, double r) {
    final circulo = _circ(c, r);
    canvas.drawPath(circulo, _relleno(const Color(0xFFFDE2D2)));
    canvas.save();
    canvas.clipPath(circulo);
    final superficie = c.dy - r * .45;
    canvas.drawRect(
      Rect.fromLTRB(c.dx - r, c.dy - r, c.dx + r, superficie),
      _relleno(const Color(0xFFE0F2FE)),
    );
    canvas.drawRect(
      Rect.fromLTRB(c.dx - r, superficie, c.dx + r, superficie + r * .22),
      _relleno(const Color(0xFFF6B99A)),
    );
    canvas.drawLine(
      Offset(c.dx - r, superficie),
      Offset(c.dx + r, superficie),
      _trazo(const Color(0xFFC2410C), 1),
    );
    // El vaso sanguíneo, abajo.
    final vaso = Path()
      ..moveTo(c.dx - r, c.dy + r * .55)
      ..quadraticBezierTo(c.dx, c.dy + r * .4, c.dx + r, c.dy + r * .62);
    canvas.drawPath(vaso, _trazo(_oscuro(_arteria, .3), r * .16));
    canvas.drawPath(vaso, _trazo(_arteria, r * .12));
    // La glándula: un ovillo con su tubito hasta el poro.
    final ovillo = c + Offset(r * .05, r * .22);
    final conducto = Path()
      ..moveTo(ovillo.dx, ovillo.dy - r * .1)
      ..cubicTo(
        ovillo.dx + r * .2,
        ovillo.dy - r * .3,
        ovillo.dx - r * .2,
        superficie + r * .2,
        ovillo.dx,
        superficie,
      );
    canvas.drawPath(conducto, _trazo(const Color(0xFF0EA5E9), r * .07));
    canvas.drawPath(conducto, _trazo(const Color(0xFFE0F2FE), r * .03));
    for (var i = 0; i < 6; i++) {
      final a = i * 1.1;
      canvas.drawCircle(
        ovillo + Offset(math.cos(a) * r * .1, math.sin(a) * r * .07),
        r * .08,
        _trazo(const Color(0xFF0EA5E9), r * .045),
      );
    }
    canvas.restore();
    // La gota que sale por el poro.
    final p = Offset(ovillo.dx, superficie - r * .02);
    final gota = Path()
      ..moveTo(p.dx, p.dy - r * .2)
      ..quadraticBezierTo(p.dx + r * .12, p.dy - r * .02, p.dx, p.dy)
      ..quadraticBezierTo(p.dx - r * .12, p.dy - r * .02, p.dx, p.dy - r * .2)
      ..close();
    canvas.drawPath(gota, _relleno(const Color(0xCC7DD3FC)));
    canvas.drawPath(gota, _trazo(const Color(0xFF0284C7), .8));
    canvas.drawPath(circulo, _trazo(const Color(0xFF94A3B8), 1.6));
  }

  @override
  bool shouldRepaint(PintorReferenciaSangre old) => old.id != id;
}

/// Un dibujo pequeño de un sitio del cuerpo, para los botones.
class IconoLugarSangre extends StatelessWidget {
  const IconoLugarSangre({required this.lugar, this.tamano = 40, super.key});

  final String lugar;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica.pintada(
      grupo: 'sangre',
      id: lugar,
      pintor: PintorParada(lugar: lugar),
    ),
  );
}
