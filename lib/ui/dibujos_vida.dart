import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

// Dibujos de «Así empieza una vida», hechos con código sobre una rejilla de
// 100 × 100 (s = ancho / 100). Son provisionales: ver la sección 35 de
// docs/ilustraciones-pendientes.md.
//
// Las figuras se construyen como siluetas de una pieza (Path.combine) para
// que no parezcan formas sueltas superpuestas.

const _tinta = Color(0xFF4A3426);
const _piel = Color(0xFFF6C9A4);
const _pielLuz = Color(0xFFFFE3CE);
const _pielSombra = Color(0xFFDFA27A);
const _mejilla = Color(0x55F87171);
const _boca = Color(0xFF9F1D1D);

Paint _r(Color c) => Paint()..color = c;

Paint _t(Color c, double grosor) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _deg(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

Paint _rad(
  Rect zona,
  List<Color> colores, {
  Alignment centro = const Alignment(-.3, -.35),
  double radio = .9,
}) => Paint()
  ..shader = RadialGradient(
    center: centro,
    radius: radio,
    colors: colores,
  ).createShader(zona);

/// [camino] girado [angulo] radianes y llevado a [a].
Path _colocar(Path camino, Offset a, [double angulo = 0]) {
  final c = math.cos(angulo);
  final s = math.sin(angulo);
  return camino.transform(
    Float64List.fromList([
      c,
      s,
      0,
      0,
      -s,
      c,
      0,
      0,
      0,
      0,
      1,
      0,
      a.dx,
      a.dy,
      0,
      1,
    ]),
  );
}

/// Un tubo de puntas redondas de [desde] a [hasta], que se estrecha hasta
/// [anchoFinal].
Path _tubo(Offset desde, Offset hasta, double ancho, [double? anchoFinal]) {
  final d = hasta - desde;
  final largo = math.max(d.distance, .01);
  final a = ancho / 2;
  final b = (anchoFinal ?? ancho) / 2;
  final forma = Path()
    ..moveTo(0, -a)
    ..lineTo(largo, -b)
    ..arcToPoint(Offset(largo, b), radius: Radius.circular(b))
    ..lineTo(0, a)
    ..arcToPoint(Offset(0, -a), radius: Radius.circular(a))
    ..close();
  return _colocar(forma, desde, d.direction);
}

/// Un tubo que sigue los [puntos], con un ancho en cada uno.
Path _curva(List<Offset> puntos, List<double> anchos) => _unir([
  for (var i = 0; i + 1 < puntos.length; i++)
    _tubo(puntos[i], puntos[i + 1], anchos[i], anchos[i + 1]),
]);

Path _unir(Iterable<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

Path _circulo(Offset c, double r) =>
    Path()..addOval(Rect.fromCircle(center: c, radius: r));

Path _ovalo(Offset c, double ancho, double alto) =>
    Path()..addOval(Rect.fromCenter(center: c, width: ancho, height: alto));

/// Rellena [camino] y lo perfila.
void _pintar(
  Canvas canvas,
  Path camino,
  Paint relleno, {
  Color borde = _tinta,
  double grosor = 1.2,
}) {
  canvas.drawPath(camino, relleno);
  if (grosor > 0) canvas.drawPath(camino, _t(borde, grosor));
}

/// Piel con su degradado.
void _pintarPiel(Canvas canvas, Path camino, {double grosor = 1.2}) => _pintar(
  canvas,
  camino,
  _deg(camino.getBounds(), const [_pielLuz, _piel, _pielSombra]),
  grosor: grosor,
);

/// El círculo de color suave sobre el que va cada escena.
void _fondo(Canvas canvas, Color color) {
  const zona = Rect.fromLTWH(3, 3, 94, 94);
  canvas.drawOval(
    zona,
    _rad(
      zona,
      [Color.lerp(color, Colors.white, .55)!, color],
      centro: const Alignment(-.2, -.3),
      radio: .8,
    ),
  );
}

/// Un puño de bebé, redondo, con tres nudillos.
void _punoBebe(Canvas canvas, Offset c, double r) {
  final puno = _unir([
    _circulo(c, r),
    for (var i = 0; i < 3; i++)
      _circulo(c + Offset((i - 1) * r * .55, -r * .78), r * .38),
  ]);
  _pintarPiel(canvas, puno, grosor: r * .22);
}

/// Una cara de bebé o de niño, centrada en [c] con radio [r].
/// [gesto]: `duerme`, `llora`, `sonrie` o `mira`.
void _cara(
  Canvas canvas,
  Offset c,
  double r, {
  String gesto = 'mira',
  bool orejas = true,
}) {
  if (orejas) {
    for (final lado in const [-1.0, 1.0]) {
      final oreja = _ovalo(
        c + Offset(lado * r * .96, r * .08),
        r * .34,
        r * .46,
      );
      _pintarPiel(canvas, oreja, grosor: r * .07);
    }
  }
  final cabeza = _circulo(c, r);
  _pintar(
    canvas,
    cabeza,
    _rad(cabeza.getBounds(), const [_pielLuz, _piel, _pielSombra]),
    grosor: r * .08,
  );
  for (final lado in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(lado * r * .52, r * .3),
        width: r * .4,
        height: r * .24,
      ),
      _r(_mejilla),
    );
  }
  final ojoY = c.dy + r * .02;
  final trazo = _t(_tinta, r * .09);
  for (final lado in const [-1.0, 1.0]) {
    final x = c.dx + lado * r * .36;
    switch (gesto) {
      case 'duerme':
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x, ojoY),
            width: r * .32,
            height: r * .2,
          ),
          0,
          math.pi,
          false,
          trazo,
        );
      case 'llora':
        // Ojos apretados.
        canvas.drawPath(
          Path()
            ..moveTo(x + lado * r * .14, ojoY - r * .1)
            ..lineTo(x - lado * r * .1, ojoY)
            ..lineTo(x + lado * r * .14, ojoY + r * .1),
          trazo,
        );
      default:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, ojoY),
            width: r * .2,
            height: r * .26,
          ),
          _r(const Color(0xFF2B1B10)),
        );
        canvas.drawCircle(
          Offset(x + r * .04, ojoY - r * .06),
          r * .045,
          _r(Colors.white),
        );
    }
  }
  final bocaY = c.dy + r * .46;
  switch (gesto) {
    case 'llora':
      final boca = _ovalo(Offset(c.dx, bocaY), r * .42, r * .36);
      _pintar(canvas, boca, _r(_boca), grosor: r * .07);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx, bocaY + r * .08),
          width: r * .24,
          height: r * .13,
        ),
        _r(const Color(0xFFF87171)),
      );
    case 'sonrie':
      final boca = Path()
        ..moveTo(c.dx - r * .24, bocaY - r * .06)
        ..quadraticBezierTo(
          c.dx,
          bocaY + r * .02,
          c.dx + r * .24,
          bocaY - r * .06,
        )
        ..quadraticBezierTo(
          c.dx,
          bocaY + r * .34,
          c.dx - r * .24,
          bocaY - r * .06,
        )
        ..close();
      _pintar(canvas, boca, _r(_boca), grosor: r * .07);
    case 'duerme':
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(c.dx, bocaY - r * .04),
          width: r * .2,
          height: r * .12,
        ),
        0,
        math.pi,
        false,
        _t(_tinta, r * .07),
      );
    default:
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(c.dx, bocaY - r * .1),
          width: r * .36,
          height: r * .24,
        ),
        .2,
        math.pi - .4,
        false,
        _t(_tinta, r * .08),
      );
  }
}

/// Un mechón de pelo de bebé en lo alto de la cabeza.
void _mechon(Canvas canvas, Offset c, double r, Color color) {
  canvas.drawPath(
    Path()
      ..moveTo(c.dx - r * .1, c.dy - r * .98)
      ..quadraticBezierTo(
        c.dx + r * .05,
        c.dy - r * 1.3,
        c.dx + r * .3,
        c.dy - r * 1.12,
      ),
    _t(color, r * .12),
  );
}

/// Una manta enrollada, de [arriba] hacia abajo, con su pliegue.
Path _manta(Offset c, double ancho, double alto) {
  final m = Path()
    ..moveTo(c.dx - ancho / 2, c.dy - alto * .2)
    ..quadraticBezierTo(
      c.dx - ancho * .52,
      c.dy + alto * .5,
      c.dx,
      c.dy + alto / 2,
    )
    ..quadraticBezierTo(
      c.dx + ancho * .52,
      c.dy + alto * .5,
      c.dx + ancho / 2,
      c.dy - alto * .2,
    )
    ..quadraticBezierTo(
      c.dx,
      c.dy - alto * .58,
      c.dx - ancho / 2,
      c.dy - alto * .2,
    )
    ..close();
  return m;
}

/// Una persona de pie y de frente. Las proporciones cambian con la edad:
/// cuanto más pequeña, más grande es la cabeza respecto al cuerpo.
void _persona(
  Canvas canvas, {
  required double cx,
  required double suelo,
  required double alto,
  required double cabezas,
  required double hombros,
  required Color camiseta,
  required Color pantalon,
  required Color pelo,
  String peinado = 'corto',
  bool gafas = false,
  bool baston = false,
  bool mochila = false,
  bool falda = false,
  bool mangaLarga = false,
}) {
  final r = alto / cabezas / 2;
  final cabezaC = Offset(cx, suelo - alto + r);
  final cuello = cabezaC.dy + r * .95;
  final hombro = cuello + r * .22;
  final cadera = hombro + (suelo - hombro) * .44;
  final ancho = hombros / 2;
  final cintura = ancho * .8;
  final pierna = math.min(r * .82, cintura * .82);
  final oscuro = Color.lerp(pantalon, Colors.black, .28)!;

  // Pantalón de una pieza: cadera y dos piernas.
  final piernas = <(Offset, Offset)>[
    for (final lado in const [-1.0, 1.0])
      (
        Offset(cx + lado * cintura * .46, cadera),
        Offset(cx + lado * cintura * .5, suelo - r * .28),
      ),
  ];
  final pantalones = _unir([
    Path()..addRRect(
      RRect.fromLTRBR(
        cx - cintura,
        cadera - r * .4,
        cx + cintura,
        cadera + r * .55,
        Radius.circular(r * .3),
      ),
    ),
    for (final (a, b) in piernas) _tubo(a, b, pierna * 1.1, pierna * .9),
  ]);
  _pintar(
    canvas,
    pantalones,
    _deg(pantalones.getBounds(), [pantalon, oscuro]),
    grosor: r * .1,
  );
  if (falda) {
    final f = Path()
      ..moveTo(cx - cintura, cadera - r * .4)
      ..lineTo(cx + cintura, cadera - r * .4)
      ..quadraticBezierTo(
        cx + cintura * 1.35,
        cadera + r * .8,
        cx + cintura * 1.3,
        cadera + r * 1.3,
      )
      ..quadraticBezierTo(
        cx,
        cadera + r * 1.5,
        cx - cintura * 1.3,
        cadera + r * 1.3,
      )
      ..quadraticBezierTo(
        cx - cintura * 1.35,
        cadera + r * .8,
        cx - cintura,
        cadera - r * .4,
      )
      ..close();
    _pintar(canvas, f, _deg(f.getBounds(), [pantalon, oscuro]), grosor: r * .1);
  }
  canvas.drawLine(
    Offset(cx, cadera),
    Offset(cx, cadera + r * .7),
    _t(oscuro, r * .08),
  );
  for (final (i, (_, b)) in piernas.indexed) {
    final lado = i == 0 ? -1.0 : 1.0;
    final zapato = Path()
      ..moveTo(b.dx - pierna * .5, suelo - r * .32)
      ..lineTo(b.dx + pierna * .5, suelo - r * .32)
      ..quadraticBezierTo(
        b.dx + lado * r * .9,
        suelo - r * .3,
        b.dx + lado * r * .85,
        suelo - r * .02,
      )
      ..lineTo(b.dx - lado * r * .42, suelo - r * .02)
      ..quadraticBezierTo(
        b.dx - lado * r * .55,
        suelo - r * .3,
        b.dx - pierna * .5,
        suelo - r * .32,
      )
      ..close();
    _pintar(canvas, zapato, _r(const Color(0xFF3F3F46)), grosor: r * .1);
  }

  // Brazos: la piel y la mano; la manga va con el tronco.
  final mangas = <Path>[];
  for (final lado in const [-1.0, 1.0]) {
    final h = Offset(cx + lado * (ancho - r * .3), hombro + r * .38);
    final m = Offset(cx + lado * (ancho + r * .3), cadera + r * .85);
    _pintarPiel(canvas, _tubo(h, m, r * .56, r * .46), grosor: r * .1);
    _pintarPiel(
      canvas,
      _circulo(m + Offset(0, r * .14), r * .33),
      grosor: r * .1,
    );
    final codo = Offset.lerp(h, m, mangaLarga ? .88 : .4)!;
    mangas.add(_tubo(h, codo, r * .86, r * .74));
  }
  if (baston) {
    final mano = Offset(cx + ancho + r * .3, cadera + r * .99);
    final madera = _t(const Color(0xFF7C4A21), r * .26);
    canvas.drawLine(mano, Offset(mano.dx + r * .3, suelo), madera);
    canvas.drawArc(
      Rect.fromCircle(center: mano + Offset(-r * .3, 0), radius: r * .3),
      math.pi,
      math.pi,
      false,
      madera,
    );
    _pintarPiel(canvas, _circulo(mano, r * .33), grosor: r * .1);
  }

  // Cuello, por detrás de la camiseta.
  _pintarPiel(
    canvas,
    _tubo(Offset(cx, cuello - r * .3), Offset(cx, hombro + r * .2), r * .52),
    grosor: r * .08,
  );
  // El tronco y las mangas, de una pieza.
  final tronco = Path()
    ..moveTo(cx - ancho + r * .4, hombro)
    ..lineTo(cx + ancho - r * .4, hombro)
    ..quadraticBezierTo(cx + ancho, hombro, cx + ancho, hombro + r * .45)
    ..lineTo(cx + cintura, cadera + r * .05)
    ..quadraticBezierTo(
      cx + cintura,
      cadera + r * .3,
      cx + cintura - r * .25,
      cadera + r * .3,
    )
    ..lineTo(cx - cintura + r * .25, cadera + r * .3)
    ..quadraticBezierTo(
      cx - cintura,
      cadera + r * .3,
      cx - cintura,
      cadera + r * .05,
    )
    ..lineTo(cx - ancho, hombro + r * .45)
    ..quadraticBezierTo(cx - ancho, hombro, cx - ancho + r * .4, hombro)
    ..close();
  final camisa = _unir([tronco, ...mangas]);
  _pintar(
    canvas,
    camisa,
    _deg(camisa.getBounds(), [
      Color.lerp(camiseta, Colors.white, .18)!,
      camiseta,
      Color.lerp(camiseta, Colors.black, .12)!,
    ]),
    grosor: r * .1,
  );
  // Cuello de la camiseta.
  canvas.drawArc(
    Rect.fromCenter(
      center: Offset(cx, hombro - r * .05),
      width: r * .9,
      height: r * .6,
    ),
    .2,
    math.pi - .4,
    false,
    _t(Color.lerp(camiseta, Colors.black, .3)!, r * .1),
  );
  if (mochila) {
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(cx + lado * ancho * .5, hombro + r * .05),
        Offset(cx + lado * ancho * .56, cadera - r * .2),
        _t(const Color(0xFFDC2626), r * .26),
      );
    }
  }
  // La cabeza.
  _cara(canvas, cabezaC, r, gesto: 'sonrie');
  _peinado(canvas, cabezaC, r, pelo, peinado);
  if (gafas) {
    final g = _t(const Color(0xFF334155), r * .08);
    for (final lado in const [-1.0, 1.0]) {
      canvas.drawCircle(cabezaC + Offset(lado * r * .36, r * .02), r * .22, g);
    }
    canvas.drawLine(
      cabezaC + Offset(-r * .14, 0),
      cabezaC + Offset(r * .14, 0),
      g,
    );
  }
}

void _peinado(Canvas canvas, Offset c, double r, Color color, String estilo) {
  final borde = Color.lerp(color, Colors.black, .35)!;
  final grosor = r * .08;
  Path casco({double bajo = .05}) => Path()
    ..moveTo(c.dx - r * 1.02, c.dy + r * bajo)
    ..cubicTo(
      c.dx - r * 1.15,
      c.dy - r * 1.25,
      c.dx + r * 1.15,
      c.dy - r * 1.25,
      c.dx + r * 1.02,
      c.dy + r * bajo,
    )
    ..quadraticBezierTo(
      c.dx + r * .9,
      c.dy - r * .45,
      c.dx + r * .45,
      c.dy - r * .58,
    )
    ..quadraticBezierTo(
      c.dx + r * .15,
      c.dy - r * .38,
      c.dx - r * .1,
      c.dy - r * .6,
    )
    ..quadraticBezierTo(
      c.dx - r * .55,
      c.dy - r * .4,
      c.dx - r * .9,
      c.dy - r * .35,
    )
    ..quadraticBezierTo(
      c.dx - r * .98,
      c.dy - r * .15,
      c.dx - r * 1.02,
      c.dy + r * bajo,
    )
    ..close();
  switch (estilo) {
    case 'coletas':
      for (final lado in const [-1.0, 1.0]) {
        final coleta = _ovalo(
          c + Offset(lado * r * 1.25, r * .1),
          r * .55,
          r * .85,
        );
        _pintar(canvas, coleta, _r(color), borde: borde, grosor: grosor);
        canvas.drawCircle(
          c + Offset(lado * r * 1.05, -r * .25),
          r * .14,
          _r(const Color(0xFFF43F5E)),
        );
      }
      _pintar(
        canvas,
        casco(),
        _deg(casco().getBounds(), [
          Color.lerp(color, Colors.white, .2)!,
          color,
        ]),
        borde: borde,
        grosor: grosor,
      );
    case 'largo':
      final melena = Path()
        ..moveTo(c.dx - r * 1.05, c.dy + r * 1.15)
        ..cubicTo(
          c.dx - r * 1.35,
          c.dy - r * 1.4,
          c.dx + r * 1.35,
          c.dy - r * 1.4,
          c.dx + r * 1.05,
          c.dy + r * 1.15,
        )
        ..lineTo(c.dx + r * .78, c.dy + r * 1.15)
        ..quadraticBezierTo(
          c.dx + r * .95,
          c.dy - r * .2,
          c.dx + r * .3,
          c.dy - r * .6,
        )
        ..quadraticBezierTo(
          c.dx - r * .4,
          c.dy - r * .35,
          c.dx - r * .82,
          c.dy - r * .1,
        )
        ..quadraticBezierTo(
          c.dx - r * .95,
          c.dy + r * .4,
          c.dx - r * .78,
          c.dy + r * 1.15,
        )
        ..close();
      _pintar(
        canvas,
        melena,
        _deg(melena.getBounds(), [Color.lerp(color, Colors.white, .2)!, color]),
        borde: borde,
        grosor: grosor,
      );
    case 'canoso':
      // Pelo blanco a los lados y la coronilla con poco pelo.
      for (final lado in const [-1.0, 1.0]) {
        final lado1 = Path()
          ..moveTo(c.dx + lado * r * .55, c.dy - r * .78)
          ..quadraticBezierTo(
            c.dx + lado * r * 1.2,
            c.dy - r * .7,
            c.dx + lado * r * 1.04,
            c.dy + r * .2,
          )
          ..quadraticBezierTo(
            c.dx + lado * r * .9,
            c.dy - r * .2,
            c.dx + lado * r * .55,
            c.dy - r * .78,
          )
          ..close();
        _pintar(canvas, lado1, _r(color), borde: borde, grosor: grosor);
      }
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * .9),
        math.pi * 1.25,
        math.pi * .5,
        false,
        _t(Colors.white.withValues(alpha: .6), r * .1),
      );
      // Arrugas suaves en la frente.
      for (final dy in const [-.5, -.38]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: c + Offset(0, r * (dy + .3)),
            width: r * .7,
            height: r * .3,
          ),
          math.pi * 1.15,
          math.pi * .7,
          false,
          _t(_pielSombra, r * .06),
        );
      }
    default:
      final p = casco();
      _pintar(
        canvas,
        p,
        _deg(p.getBounds(), [Color.lerp(color, Colors.white, .2)!, color]),
        borde: borde,
        grosor: grosor,
      );
  }
}

/// Todos los dibujos de «Así empieza una vida».
const idsDibujoVida = <String>{
  // Escenas de la línea de la vida.
  'celulas', 'embarazo', 'nace', 'cuidados', 'embrion', 'feto', 'bebe',
  'infancia', 'adolescencia', 'adulto', 'vejez', 'dilatacion',
  'alumbramiento',
  // Preguntas.
  'ombligo', 'recien-nacido', 'cromosomas', 'lupa-celulas',
  // Lo que necesita un bebé.
  'biberon', 'caramelos', 'cuna', 'filete', 'abrazo', 'tableta', 'banera',
  // El primer año.
  'sonrie', 'sentado', 'gatea', 'anda',
  // La placenta.
  'oxigeno', 'dioxido', 'nutrientes', 'desechos', 'anticuerpos', 'alcohol',
  'tabaco', 'hacia-bebe', 'hacia-madre', 'peligro',
  // Células.
  'ovulo', 'espermatozoide', 'ambos', 'cigoto', 'neurona', 'fibra-muscular',
  'globulo-rojo', 'celula-osea', 'cerebro', 'biceps', 'gota', 'hueso',
  // Frutas para comparar el tamaño en cada mes.
  'lenteja', 'frambuesa', 'ciruela', 'aguacate', 'platano', 'mazorca',
  'berenjena', 'melon', 'sandia',
};

/// Un dibujo de [idsDibujoVida] en un cuadrado de [tamano].
class DibujoVida extends StatelessWidget {
  const DibujoVida({required this.id, this.tamano = 64, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    key: ValueKey('dibujo-vida-$id'),
    dimension: tamano,
    child: CustomPaint(painter: PintorVida(id)),
  );
}

class PintorVida extends CustomPainter {
  const PintorVida(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    // Todo queda dentro del círculo de fondo.
    canvas.clipPath(_circulo(const Offset(50, 50), 47));
    switch (id) {
      case 'celulas':
        _fondo(canvas, const Color(0xFFE9D5FF));
        _fecundacion(canvas);
      case 'embarazo':
        _fondo(canvas, const Color(0xFFFDE2E4));
        _embarazo(canvas);
      case 'nace':
        _fondo(canvas, const Color(0xFFBAE6FD));
        _nace(canvas);
      case 'recien-nacido':
        _fondo(canvas, const Color(0xFFFDE68A));
        _recienNacido(canvas);
      case 'cuidados':
        _fondo(canvas, const Color(0xFFFED7AA));
        _cuidados(canvas);
      case 'embrion':
        _fondo(canvas, const Color(0xFFFBCFE8));
        _sacoEmbrion(canvas);
      case 'feto':
        _fondo(canvas, const Color(0xFFFECDD3));
        pintarUtero(canvas, 6.5);
      case 'dilatacion':
        _fondo(canvas, const Color(0xFFFECDD3));
        pintarUtero(canvas, 9, contracciones: true);
      case 'alumbramiento':
        _fondo(canvas, const Color(0xFFDDD6FE));
        _alumbramiento(canvas);
      case 'bebe' || 'anda':
        _fondo(canvas, const Color(0xFFBBF7D0));
        _anda(canvas);
      case 'sonrie':
        _fondo(canvas, const Color(0xFFFEF08A));
        _sonrie(canvas);
      case 'sentado':
        _fondo(canvas, const Color(0xFFBFDBFE));
        _sentado(canvas);
      case 'gatea':
        _fondo(canvas, const Color(0xFFFED7AA));
        _gatea(canvas);
      case 'infancia':
        _fondo(canvas, const Color(0xFFBBF7D0));
        _suelo(canvas);
        _persona(
          canvas,
          cx: 50,
          suelo: 88,
          alto: 54,
          cabezas: 3.7,
          hombros: 19,
          camiseta: const Color(0xFFFACC15),
          pantalon: const Color(0xFF2563EB),
          pelo: const Color(0xFF7C3A12),
          peinado: 'coletas',
          mochila: true,
        );
      case 'adolescencia':
        _fondo(canvas, const Color(0xFFBFDBFE));
        _suelo(canvas);
        _persona(
          canvas,
          cx: 50,
          suelo: 90,
          alto: 72,
          cabezas: 4.8,
          hombros: 21,
          camiseta: const Color(0xFF8B5CF6),
          pantalon: const Color(0xFF334155),
          pelo: const Color(0xFF2B1B10),
          mangaLarga: true,
        );
      case 'adulto':
        _fondo(canvas, const Color(0xFFFDE68A));
        _suelo(canvas);
        _persona(
          canvas,
          cx: 50,
          suelo: 91,
          alto: 78,
          cabezas: 5.4,
          hombros: 23,
          camiseta: const Color(0xFF0EA5A4),
          pantalon: const Color(0xFF1E3A8A),
          pelo: const Color(0xFF5B3A1E),
          peinado: 'largo',
        );
      case 'vejez':
        _fondo(canvas, const Color(0xFFE7E5E4));
        _suelo(canvas);
        _persona(
          canvas,
          cx: 46,
          suelo: 91,
          alto: 74,
          cabezas: 5.2,
          hombros: 23,
          camiseta: const Color(0xFFB45309),
          pantalon: const Color(0xFF57534E),
          pelo: const Color(0xFFF5F5F4),
          peinado: 'canoso',
          gafas: true,
          baston: true,
          mangaLarga: true,
        );
      case 'ombligo':
        _fondo(canvas, const Color(0xFFFDE2E4));
        _ombligo(canvas);
      case 'cromosomas':
        _fondo(canvas, const Color(0xFFE0E7FF));
        _cromosomas(canvas);
      case 'lupa-celulas':
        _fondo(canvas, const Color(0xFFFFE4E6));
        _lupaCelulas(canvas);
      default:
        _objeto(canvas, id);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorVida old) => old.id != id;
}

void _suelo(Canvas canvas) {
  canvas.drawOval(
    const Rect.fromLTWH(20, 86, 60, 8),
    _r(const Color(0x22000000)),
  );
}

// ---- Escenas ----

/// Un óvulo grande con su capa protectora y espermatozoides que llegan.
void _fecundacion(Canvas canvas) {
  _ovuloEn(canvas, const Offset(60, 52), 25);
  for (final (pos, giro, largo) in const [
    (Offset(32, 50), 0.0, 1.0),
    (Offset(22, 30), .45, .85),
    (Offset(20, 72), -.4, .85),
  ]) {
    _espermatozoideEn(canvas, pos, giro, 6 * largo);
  }
}

/// Un óvulo con su corona de células, la zona pelúcida y el núcleo.
void _ovuloEn(Canvas canvas, Offset c, double r) {
  // Corona radiada: pequeñas células alrededor.
  for (var i = 0; i < 18; i++) {
    final a = i * math.pi * 2 / 18;
    final p = c + Offset.fromDirection(a, r * 1.22);
    _pintar(
      canvas,
      _circulo(p, r * .12),
      _r(const Color(0xFFFDE68A)),
      borde: const Color(0xFFD97706),
      grosor: r * .03,
    );
  }
  // La zona pelúcida, transparente.
  canvas.drawCircle(c, r * 1.08, _r(const Color(0x66FFFBEB)));
  canvas.drawCircle(c, r * 1.08, _t(const Color(0xFFE7C27D), r * .04));
  final cuerpo = _circulo(c, r);
  _pintar(
    canvas,
    cuerpo,
    _rad(cuerpo.getBounds(), const [
      Color(0xFFFFF1F2),
      Color(0xFFFBCFE8),
      Color(0xFFF9A8D4),
    ]),
    borde: const Color(0xFFBE185D),
    grosor: r * .05,
  );
  // Gránulos de reserva y el núcleo.
  final rnd = math.Random(3);
  for (var i = 0; i < 22; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final d = r * (.35 + rnd.nextDouble() * .5);
    canvas.drawCircle(
      c + Offset.fromDirection(a, d),
      r * .035,
      _r(const Color(0x66BE185D)),
    );
  }
  final nucleo = _circulo(c + Offset(r * .12, -r * .1), r * .3);
  _pintar(
    canvas,
    nucleo,
    _rad(nucleo.getBounds(), const [Color(0xFFDDD6FE), Color(0xFF8B5CF6)]),
    borde: const Color(0xFF6D28D9),
    grosor: r * .04,
  );
  canvas.drawCircle(
    c + Offset(r * .16, -r * .14),
    r * .09,
    _r(const Color(0xFF5B21B6)),
  );
}

/// Un espermatozoide con la cabeza en [cabeza], mirando hacia +x girado
/// [giro], y una cola ondulada de [largo] veces la cabeza.
void _espermatozoideEn(Canvas canvas, Offset cabeza, double giro, double k) {
  canvas.save();
  canvas.translate(cabeza.dx, cabeza.dy);
  canvas.rotate(giro);
  final cola = Path()..moveTo(-k * .9, 0);
  for (var i = 1; i <= 24; i++) {
    final x = -k * .9 - i * k * .3;
    final y = math.sin(i * .7) * k * .32 * (i / 24 + .3);
    cola.lineTo(x, y);
  }
  canvas.drawPath(cola, _t(const Color(0xFF475569), k * .14));
  canvas.drawPath(cola, _t(const Color(0xFFCBD5E1), k * .06));
  final pieza = _tubo(
    Offset(-k * .4, 0),
    Offset(-k * 1.05, 0),
    k * .32,
    k * .22,
  );
  _pintar(
    canvas,
    pieza,
    _r(const Color(0xFF94A3B8)),
    borde: const Color(0xFF475569),
    grosor: k * .07,
  );
  final c = _ovalo(Offset.zero, k * 1.25, k * .85);
  _pintar(
    canvas,
    c,
    _rad(c.getBounds(), const [Color(0xFFF0F9FF), Color(0xFF93C5FD)]),
    borde: const Color(0xFF1D4ED8),
    grosor: k * .09,
  );
  // El acrosoma, en la punta.
  canvas.drawArc(
    Rect.fromCenter(center: Offset.zero, width: k * 1.1, height: k * .72),
    -math.pi * .35,
    math.pi * .7,
    false,
    _t(const Color(0xFF60A5FA), k * .14),
  );
  canvas.restore();
}

/// Una mujer embarazada de perfil; por una ventana redonda en la tripa se ve
/// al bebé dentro del útero.
void _embarazo(Canvas canvas) {
  const vestido = Color(0xFF14B8A6);
  const vestidoSombra = Color(0xFF0F766E);
  // Piernas.
  for (final x in const [41.0, 48.0]) {
    _pintarPiel(canvas, _tubo(Offset(x, 72), Offset(x, 90), 5.2, 4.4));
    _pintar(
      canvas,
      _ovalo(Offset(x + 2.4, 91), 7, 3.4),
      _r(const Color(0xFF7C2D12)),
    );
  }
  // El brazo de atrás.
  _pintarPiel(
    canvas,
    _tubo(const Offset(41, 38), const Offset(36, 58), 4.6, 4),
  );
  // Vestido con la tripa redonda.
  final cuerpo = Path()
    ..moveTo(39, 33)
    ..quadraticBezierTo(46, 30, 51, 33.5)
    ..quadraticBezierTo(53, 40, 54, 44)
    ..cubicTo(72, 46, 74, 70, 56, 74)
    ..lineTo(37, 75)
    ..quadraticBezierTo(33, 56, 36, 42)
    ..quadraticBezierTo(36.5, 35, 39, 33)
    ..close();
  _pintar(
    canvas,
    cuerpo,
    _deg(
      cuerpo.getBounds(),
      const [vestido, vestidoSombra],
      desde: Alignment.topLeft,
      hasta: Alignment.bottomRight,
    ),
  );
  // La ventana: el útero con el bebé.
  const centro = Offset(58.5, 59);
  canvas.save();
  canvas.clipPath(_circulo(centro, 11.5));
  canvas.drawCircle(centro, 11.5, _r(const Color(0xFFFCA5A5)));
  canvas.drawCircle(centro, 9.6, _r(const Color(0xFFFFE4E6)));
  _fetoEn(canvas, centro + const Offset(.5, .5), .38, math.pi * .85);
  canvas.restore();
  canvas.drawCircle(centro, 11.5, _t(_tinta, 1.2));
  // El brazo de delante, apoyado en la tripa.
  final brazo = _unir([
    _tubo(const Offset(46, 38), const Offset(49, 52), 4.8, 4.2),
    _tubo(const Offset(49, 52), const Offset(58, 47.5), 4.2, 3.8),
  ]);
  _pintarPiel(canvas, brazo);
  _pintarPiel(canvas, _ovalo(const Offset(60, 47), 5.4, 4));
  // Cuello y cabeza de perfil, mirando la tripa.
  _pintarPiel(canvas, _tubo(const Offset(45, 26), const Offset(45, 33), 5));
  final cabeza = Path()
    ..moveTo(38, 19)
    ..cubicTo(38, 9, 52, 8, 53, 17)
    ..quadraticBezierTo(55, 21, 53.6, 22.4)
    ..quadraticBezierTo(53.2, 26, 50, 27.6)
    ..quadraticBezierTo(42, 29, 39, 25)
    ..close();
  _pintarPiel(canvas, cabeza);
  canvas.drawCircle(const Offset(49.6, 18.6), .9, _r(_tinta));
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(50.6, 23.4), width: 3, height: 2),
    .3,
    2,
    false,
    _t(_tinta, .8),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(47.5, 22.4), width: 3, height: 1.8),
    _r(_mejilla),
  );
  // Pelo recogido en un moño.
  final pelo = Path()
    ..moveTo(37.6, 22)
    ..cubicTo(35, 8, 50, 5.5, 53, 14)
    ..quadraticBezierTo(46, 12.6, 44, 17)
    ..quadraticBezierTo(41, 18, 40.4, 24)
    ..close();
  _pintar(canvas, pelo, _r(const Color(0xFF5B3A1E)));
  _pintar(
    canvas,
    _circulo(const Offset(36, 13), 4.4),
    _r(const Color(0xFF5B3A1E)),
  );
}

/// Un recién nacido que llora y respira por primera vez, sobre unas manos.
void _nace(Canvas canvas) {
  // Los brazos de quien lo recibe, con bata y guantes.
  for (final lado in const [-1.0, 1.0]) {
    _pintar(
      canvas,
      _tubo(Offset(50 + lado * 50, 104), Offset(50 + lado * 24, 72), 15, 13),
      _r(const Color(0xFF5EEAD4)),
      borde: const Color(0xFF0F766E),
    );
  }
  // La toalla.
  final toalla = _manta(const Offset(50, 72), 46, 20);
  _pintar(
    canvas,
    toalla,
    _deg(toalla.getBounds(), const [Colors.white, Color(0xFFE2E8F0)]),
  );
  // Cuerpo y brazos en alto.
  final cuerpo = _ovalo(const Offset(50, 62), 26, 22);
  _pintarPiel(canvas, cuerpo);
  for (final lado in const [-1.0, 1.0]) {
    _pintarPiel(
      canvas,
      _tubo(Offset(50 + lado * 10, 57), Offset(50 + lado * 19, 46), 5.6, 5),
    );
    _punoBebe(canvas, Offset(50 + lado * 20, 43.5), 3.6);
  }
  // Los guantes lo sujetan por los costados.
  for (final lado in const [-1.0, 1.0]) {
    final guante = _unir([
      _ovalo(Offset(50 + lado * 16, 66), 11, 15),
      for (var i = 0; i < 3; i++)
        _tubo(
          Offset(50 + lado * 15, 61 + i * 4.2),
          Offset(50 + lado * 6.5, 60 + i * 4.4),
          3.6,
          3.2,
        ),
    ]);
    _pintar(
      canvas,
      guante,
      _r(const Color(0xFFBFDBFE)),
      borde: const Color(0xFF1E40AF),
    );
  }
  _cara(canvas, const Offset(50, 39), 14, gesto: 'llora');
  _mechon(canvas, const Offset(50, 39), 14, const Color(0xFF7C4A21));
  // El aire entra: llanto.
  for (final (i, r) in const [(0, 4.0), (1, 7.0), (2, 10.0)].indexed) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(50, 46), radius: r.$2 + 13),
      -math.pi * .5 - .5,
      1,
      false,
      _t(const Color(0xFF0EA5E9).withValues(alpha: .9 - i * .25), 1.4),
    );
  }
}

/// Un recién nacido dormido, envuelto en su manta.
void _recienNacido(Canvas canvas) {
  final manta = Path()
    ..moveTo(22, 52)
    ..cubicTo(20, 86, 80, 92, 80, 56)
    ..cubicTo(80, 34, 22, 30, 22, 52)
    ..close();
  _pintar(
    canvas,
    manta,
    _deg(manta.getBounds(), const [Color(0xFFFDF2F8), Color(0xFFF9A8D4)]),
  );
  // El pliegue de la manta, cruzado.
  canvas.drawPath(
    Path()
      ..moveTo(26, 66)
      ..quadraticBezierTo(50, 58, 76, 70),
    _t(const Color(0xFFDB2777), 1),
  );
  _punoBebe(canvas, const Offset(60, 63), 4);
  _cara(canvas, const Offset(50, 46), 15, gesto: 'duerme', orejas: false);
  _mechon(canvas, const Offset(50, 46), 15, const Color(0xFF7C4A21));
  // Gorrito.
  final gorro = Path()
    ..moveTo(35.4, 43)
    ..cubicTo(34, 24, 66, 24, 64.6, 43)
    ..quadraticBezierTo(50, 36, 35.4, 43)
    ..close();
  _pintar(canvas, gorro, _r(const Color(0xFFFDE68A)));
  canvas.drawCircle(const Offset(50, 29.4), 3, _r(const Color(0xFFF59E0B)));
}

/// Una persona adulta da el biberón al bebé que tiene en brazos.
void _cuidados(Canvas canvas) {
  // El cuerpo de quien lo cuida.
  final cuerpo = Path()
    ..moveTo(14, 96)
    ..cubicTo(14, 72, 22, 62, 36, 60)
    ..lineTo(52, 60)
    ..cubicTo(66, 62, 74, 72, 74, 96)
    ..close();
  _pintar(
    canvas,
    cuerpo,
    _deg(cuerpo.getBounds(), const [Color(0xFF60A5FA), Color(0xFF2563EB)]),
  );
  _pintarPiel(canvas, _tubo(const Offset(44, 50), const Offset(44, 61), 7));
  final cara = _circulo(const Offset(44, 40), 12.5);
  _pintarPiel(canvas, cara);
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(40.5, 42), width: 3.6, height: 2.4),
    0,
    math.pi,
    false,
    _t(_tinta, 1),
  );
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(50, 42), width: 3.6, height: 2.4),
    0,
    math.pi,
    false,
    _t(_tinta, 1),
  );
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(46, 47), width: 6, height: 3.6),
    .2,
    math.pi - .4,
    false,
    _t(_tinta, 1.1),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(37, 46), width: 4, height: 2.4),
    _r(_mejilla),
  );
  final pelo = Path()
    ..moveTo(31.6, 44)
    ..cubicTo(28, 24, 58, 22, 57, 38)
    ..quadraticBezierTo(50, 31, 41, 33)
    ..quadraticBezierTo(35, 35, 34.6, 45)
    ..close();
  _pintar(canvas, pelo, _r(const Color(0xFF2B1B10)));
  // El bebé en brazos, envuelto, inclinado.
  final manta = _colocar(
    _ovalo(Offset.zero, 40, 19),
    const Offset(49, 74),
    -.32,
  );
  _pintar(
    canvas,
    manta,
    _deg(manta.getBounds(), const [Color(0xFFFEF3C7), Color(0xFFFCD34D)]),
  );
  _cara(canvas, const Offset(66, 64), 8.6, gesto: 'duerme', orejas: false);
  _mechon(canvas, const Offset(66, 64), 8.6, const Color(0xFF7C4A21));
  // El brazo que lo sostiene.
  final brazo = _unir([
    _tubo(const Offset(24, 68), const Offset(34, 84), 8.6, 8),
    _tubo(const Offset(34, 84), const Offset(58, 80), 8, 7),
  ]);
  _pintar(canvas, brazo, _r(const Color(0xFF3B82F6)));
  // El otro brazo con el biberón.
  _pintar(
    canvas,
    _tubo(const Offset(66, 70), const Offset(79, 66), 7.6, 7),
    _r(const Color(0xFF3B82F6)),
  );
  _pintarPiel(canvas, _circulo(const Offset(80.4, 63.6), 4.4));
  canvas.save();
  canvas.translate(77, 58);
  canvas.rotate(-2.3);
  _biberonEn(canvas, Offset.zero, .52);
  canvas.restore();
  // Un corazón encima.
  _corazon(canvas, const Offset(76, 26), 7, const Color(0xFFF43F5E));
}

/// Un bebé de un año que da sus primeros pasos, con los brazos abiertos
/// para no caerse.
void _anda(Canvas canvas) {
  _suelo(canvas);
  // Huellas detrás.
  for (final (p, g) in const [(Offset(24, 86), -.2), (Offset(31, 82), -.2)]) {
    final h = _colocar(_ovalo(Offset.zero, 3, 5), p, g);
    canvas.drawPath(h, _r(const Color(0x33000000)));
  }
  // Piernas separadas.
  _pintarPiel(canvas, _tubo(const Offset(45, 68), const Offset(42, 84), 8, 7));
  _pintarPiel(canvas, _tubo(const Offset(55, 68), const Offset(60, 82), 8, 7));
  for (final (p, lado) in const [
    (Offset(41, 86), -1.0),
    (Offset(61.5, 84), 1.0),
  ]) {
    _pintarPiel(canvas, _ovalo(p + Offset(lado * 1.4, 0), 10, 5));
  }
  // Brazos abiertos.
  for (final lado in const [-1.0, 1.0]) {
    _pintarPiel(
      canvas,
      _tubo(Offset(50 + lado * 9, 52), Offset(50 + lado * 22, 44), 6, 5),
    );
    _pintarPiel(canvas, _circulo(Offset(50 + lado * 23.4, 43.2), 3.6));
  }
  // Tronco con camiseta y pañal.
  final tronco = _ovalo(const Offset(50, 58), 22, 24);
  _pintar(
    canvas,
    tronco,
    _deg(tronco.getBounds(), const [Color(0xFFFDE047), Color(0xFFEAB308)]),
  );
  final panal = Path()
    ..moveTo(39.6, 63)
    ..lineTo(60.4, 63)
    ..quadraticBezierTo(61, 73, 50, 74)
    ..quadraticBezierTo(39, 73, 39.6, 63)
    ..close();
  _pintar(canvas, panal, _r(Colors.white));
  _cara(canvas, const Offset(50, 34), 13.5, gesto: 'sonrie');
  _mechon(canvas, const Offset(50, 34), 13.5, const Color(0xFF7C4A21));
}

/// La cara de un bebé que sonríe al ver la cara de quien lo mira.
void _sonrie(Canvas canvas) {
  // El cuerpo con su pelele, y la cara que sonríe a quien lo mira.
  final cuerpo = _ovalo(const Offset(46, 88), 58, 40);
  _pintar(
    canvas,
    cuerpo,
    _deg(cuerpo.getBounds(), const [Color(0xFFFEF08A), Color(0xFFFACC15)]),
  );
  _cara(canvas, const Offset(44, 46), 24, gesto: 'sonrie');
  _mechon(canvas, const Offset(44, 46), 24, const Color(0xFF7C4A21));
  // Brillo en el aire: le hace gracia.
  for (final p in const [Offset(76, 26), Offset(84, 38)]) {
    _estrella(canvas, p, 4, const Color(0xFFF59E0B));
  }
}

/// Un bebé sentado solo, con la espalda recta.
void _sentado(Canvas canvas) {
  _suelo(canvas);
  // Piernas hacia delante.
  for (final lado in const [-1.0, 1.0]) {
    _pintarPiel(
      canvas,
      _tubo(Offset(50 + lado * 6, 74), Offset(50 + lado * 17, 84), 8.4, 7.4),
    );
    _pintarPiel(canvas, _ovalo(Offset(50 + lado * 20, 84.6), 7, 6));
  }
  final panal = _ovalo(const Offset(50, 76), 26, 14);
  _pintar(canvas, panal, _r(Colors.white));
  final tronco = _ovalo(const Offset(50, 60), 22, 26);
  _pintar(
    canvas,
    tronco,
    _deg(tronco.getBounds(), const [Color(0xFF93C5FD), Color(0xFF3B82F6)]),
  );
  for (final lado in const [-1.0, 1.0]) {
    _pintarPiel(
      canvas,
      _tubo(Offset(50 + lado * 9, 54), Offset(50 + lado * 13, 70), 5.6, 5),
    );
    _pintarPiel(canvas, _circulo(Offset(50 + lado * 13.4, 71.6), 3.4));
  }
  _cara(canvas, const Offset(50, 35), 14, gesto: 'mira');
  _mechon(canvas, const Offset(50, 35), 14, const Color(0xFF7C4A21));
  // Un sonajero al lado.
  canvas.drawLine(
    const Offset(78, 80),
    const Offset(84, 70),
    _t(const Color(0xFF7C3AED), 2),
  );
  _pintar(
    canvas,
    _circulo(const Offset(85.4, 67.6), 4.6),
    _r(const Color(0xFFC4B5FD)),
  );
}

/// Un bebé gateando, de lado.
void _gatea(Canvas canvas) {
  _suelo(canvas);
  // Brazos y piernas de detrás, más oscuros.
  _pintar(
    canvas,
    _tubo(const Offset(36, 62), const Offset(34, 80), 7, 6),
    _r(_pielSombra),
  );
  _pintar(
    canvas,
    _unir([
      _tubo(const Offset(64, 62), const Offset(72, 80), 9, 8),
      _tubo(const Offset(72, 80), const Offset(86, 82), 8, 6),
    ]),
    _r(_pielSombra),
  );
  // Tronco horizontal.
  final tronco = _ovalo(const Offset(52, 60), 40, 20);
  _pintar(
    canvas,
    tronco,
    _deg(tronco.getBounds(), const [Color(0xFFFCA5A5), Color(0xFFEF4444)]),
  );
  final panal = _ovalo(const Offset(68, 60), 16, 18);
  _pintar(canvas, panal, _r(Colors.white));
  // Brazo y pierna de delante.
  _pintarPiel(
    canvas,
    _tubo(const Offset(40, 62), const Offset(40, 82), 7.4, 6.4),
  );
  _pintarPiel(canvas, _ovalo(const Offset(39, 84), 8, 5));
  _pintarPiel(
    canvas,
    _unir([
      _tubo(const Offset(66, 64), const Offset(62, 80), 9.4, 8.4),
      _tubo(const Offset(62, 80), const Offset(78, 84), 8.4, 6.4),
    ]),
  );
  // Cabeza levantada, mirando adelante.
  _cara(canvas, const Offset(28, 50), 13.5, gesto: 'sonrie');
  _mechon(canvas, const Offset(28, 50), 13.5, const Color(0xFF7C4A21));
}

/// Una tripa con su ombligo, con la camiseta levantada y un dedo que señala.
void _ombligo(Canvas canvas) {
  final tripa = Path()
    ..moveTo(20, 96)
    ..cubicTo(16, 66, 24, 44, 30, 36)
    ..lineTo(70, 36)
    ..cubicTo(76, 44, 84, 66, 80, 96)
    ..close();
  _pintarPiel(canvas, tripa);
  // El ombligo.
  final ombligo = _ovalo(const Offset(50, 66), 6, 7.6);
  canvas.drawPath(ombligo, _r(_pielSombra));
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(50, 66), width: 6, height: 7.6),
    math.pi * .1,
    math.pi * .8,
    false,
    _t(_tinta, 1.2),
  );
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(50, 65), width: 3, height: 3),
    math.pi,
    math.pi,
    false,
    _t(const Color(0xFFB45309), .8),
  );
  // La camiseta levantada.
  final camiseta = Path()
    ..moveTo(26, 8)
    ..lineTo(74, 8)
    ..lineTo(73, 40)
    ..quadraticBezierTo(50, 46, 27, 40)
    ..close();
  _pintar(
    canvas,
    camiseta,
    _deg(camiseta.getBounds(), const [Color(0xFF34D399), Color(0xFF059669)]),
  );
  canvas.drawPath(
    Path()
      ..moveTo(28, 36)
      ..quadraticBezierTo(50, 42, 72, 36),
    _t(const Color(0xFF047857), 1),
  );
  // El dedo que señala.
  final mano = _unir([
    _tubo(const Offset(92, 92), const Offset(74, 76), 12, 11),
    _tubo(const Offset(74, 74), const Offset(58, 69), 4.4, 4),
  ]);
  _pintarPiel(canvas, mano);
}

/// El parto termina: el cordón, pinzado y cortado, y la placenta.
void _alumbramiento(Canvas canvas) {
  // La placenta, como un disco con sus vasos.
  final placenta = _ovalo(const Offset(32, 62), 40, 30);
  _pintar(
    canvas,
    placenta,
    _rad(placenta.getBounds(), const [Color(0xFFF87171), Color(0xFF9F1239)]),
  );
  for (final a in const [-2.6, -1.9, -1.1, -.4, .4, 1.2, 2.0, 2.8]) {
    final fin =
        const Offset(32, 62) + Offset(math.cos(a) * 16, math.sin(a) * 11);
    canvas.drawPath(
      Path()
        ..moveTo(36, 60)
        ..quadraticBezierTo(
          (36 + fin.dx) / 2 + 2,
          (60 + fin.dy) / 2 - 2,
          fin.dx,
          fin.dy,
        ),
      _t(const Color(0xFF7F1D1D), 1),
    );
  }
  // El cordón, retorcido, hasta la pinza.
  final cordon = Path()
    ..moveTo(36, 60)
    ..cubicTo(44, 40, 60, 66, 70, 42);
  canvas.drawPath(cordon, _t(const Color(0xFF6D28D9), 6));
  canvas.drawPath(cordon, _t(const Color(0xFFC4B5FD), 3.4));
  for (final m in cordon.computeMetrics()) {
    for (var d = 3.0; d < m.length; d += 4.5) {
      final p = m.getTangentForOffset(d)!;
      canvas.drawLine(
        p.position + Offset.fromDirection(p.angle * -1 + math.pi / 2.6, 2.4),
        p.position - Offset.fromDirection(p.angle * -1 + math.pi / 2.6, 2.4),
        _t(const Color(0xFF7C3AED), .7),
      );
    }
  }
  // La pinza de plástico.
  final pinza = _colocar(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -2.4, 14, 4.8),
        const Radius.circular(2),
      ),
    ),
    const Offset(70, 40),
    -.9,
  );
  _pintar(
    canvas,
    pinza,
    _r(const Color(0xFF38BDF8)),
    borde: const Color(0xFF0369A1),
  );
  // Las tijeras, abiertas.
  canvas.save();
  canvas.translate(78, 26);
  canvas.rotate(.6);
  for (final s in const [-1.0, 1.0]) {
    canvas.save();
    canvas.rotate(s * .28);
    canvas.drawLine(
      Offset.zero,
      const Offset(-14, 0),
      _t(const Color(0xFF94A3B8), 2.4),
    );
    _pintar(
      canvas,
      _circulo(const Offset(5, 0), 3.4),
      _r(Colors.transparent),
      borde: const Color(0xFFF97316),
      grosor: 2,
    );
    canvas.restore();
  }
  canvas.drawCircle(Offset.zero, 1.2, _r(_tinta));
  canvas.restore();
}

/// Una lupa sobre la piel: dentro se ven las células.
void _lupaCelulas(Canvas canvas) {
  const c = Offset(44, 44);
  const r = 28.0;
  canvas.save();
  canvas.clipPath(_circulo(c, r));
  canvas.drawCircle(c, r, _r(const Color(0xFFFFE4E6)));
  // Un mosaico de células con su núcleo.
  for (var fila = -4; fila <= 4; fila++) {
    for (var col = -4; col <= 4; col++) {
      final centro =
          c + Offset(col * 11.0 + (fila.isOdd ? 5.5 : 0), fila * 9.6);
      final hex = Path();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 6 + i * math.pi / 3;
        final p = centro + Offset(math.cos(a) * 6.2, math.sin(a) * 6.2);
        i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
      }
      hex.close();
      _pintar(
        canvas,
        hex,
        _r(const Color(0xFFFECDD3)),
        borde: const Color(0xFFE11D48),
        grosor: .8,
      );
      canvas.drawCircle(centro, 1.8, _r(const Color(0xFF9F1239)));
    }
  }
  canvas.restore();
  canvas.drawCircle(c, r, _t(const Color(0xFF334155), 4));
  canvas.drawArc(
    Rect.fromCircle(center: c, radius: r - 5),
    math.pi * 1.1,
    .8,
    false,
    _t(const Color(0xAAFFFFFF), 2.4),
  );
  final mango = _tubo(
    c + Offset.fromDirection(math.pi / 4, r + 2),
    c + Offset.fromDirection(math.pi / 4, r + 26),
    8,
    7,
  );
  _pintar(canvas, mango, _r(const Color(0xFF7C3AED)));
}

/// Un óvulo y un espermatozoide, cada uno con sus 23 cromosomas.
void _cromosomas(Canvas canvas) {
  _ovuloEn(canvas, const Offset(32, 50), 18);
  _espermatozoideEn(canvas, const Offset(78, 50), math.pi, 6.4);
  for (final (p, color) in const [
    (Offset(32, 82), Color(0xFFBE185D)),
    (Offset(78, 72), Color(0xFF1D4ED8)),
  ]) {
    _rotulo(canvas, '23', p, 12, color);
  }
}

void _rotulo(
  Canvas canvas,
  String texto,
  Offset centro,
  double tam,
  Color color,
) {
  final tp = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        fontSize: tam,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final caja = Rect.fromCenter(
    center: centro,
    width: tp.width + tam * .7,
    height: tp.height + tam * .2,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(caja, Radius.circular(tam * .5)),
    _r(Colors.white),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(caja, Radius.circular(tam * .5)),
    _t(color, tam * .1),
  );
  tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
}

void _estrella(Canvas canvas, Offset c, double r, Color color) {
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final a = -math.pi / 2 + i * math.pi / 4;
    final d = i.isEven ? r : r * .35;
    final q = c + Offset(math.cos(a), math.sin(a)) * d;
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  canvas.drawPath(p..close(), _r(color));
}

void _corazon(Canvas canvas, Offset c, double r, Color color) {
  final p = Path()
    ..moveTo(c.dx, c.dy + r * .9)
    ..cubicTo(
      c.dx - r * 1.5,
      c.dy - r * .1,
      c.dx - r * .7,
      c.dy - r * 1.2,
      c.dx,
      c.dy - r * .45,
    )
    ..cubicTo(
      c.dx + r * .7,
      c.dy - r * 1.2,
      c.dx + r * 1.5,
      c.dy - r * .1,
      c.dx,
      c.dy + r * .9,
    )
    ..close();
  _pintar(
    canvas,
    p,
    _rad(p.getBounds(), [Color.lerp(color, Colors.white, .45)!, color]),
    grosor: r * .14,
  );
}

// ---- El útero, el embrión y el feto ----

/// Lo que mide el bebé de la cabeza a los pies en el dibujo, según el mes.
double _alturaFeto(double mes) {
  const alturas = [4.0, 8.0, 13.0, 19.0, 26.0, 32.0, 38.0, 44.0, 50.0];
  final i = (mes - 1).clamp(0.0, 8.0);
  final a = i.floor();
  final b = math.min(a + 1, 8);
  return alturas[a] + (alturas[b] - alturas[a]) * (i - a);
}

/// El útero cortado por la mitad en el mes [mes] (de 1 a 9): la pared de
/// músculo, el líquido amniótico, la placenta, el cordón y el bebé. El útero
/// crece con el bebé. Con [contracciones], el músculo aprieta y la salida
/// empieza a abrirse.
void pintarUtero(Canvas canvas, double mes, {bool contracciones = false}) {
  final m = mes.clamp(1.0, 9.0);
  final r = 21 + (m - 1) * 2.9;
  const c = Offset(50, 48);

  Path forma(double k) {
    final rr = r * k;
    final arriba = c.dy - rr;
    final abajo = c.dy + rr * 1.06;
    final cuello = contracciones ? rr * .3 : rr * .17;
    return Path()
      ..moveTo(c.dx, arriba)
      ..cubicTo(
        c.dx + rr * 1.2,
        arriba,
        c.dx + rr * 1.08,
        c.dy + rr * .58,
        c.dx + rr * .3,
        c.dy + rr * .93,
      )
      ..lineTo(c.dx + cuello, abajo)
      ..lineTo(c.dx - cuello, abajo)
      ..lineTo(c.dx - rr * .3, c.dy + rr * .93)
      ..cubicTo(
        c.dx - rr * 1.08,
        c.dy + rr * .58,
        c.dx - rr * 1.2,
        arriba,
        c.dx,
        arriba,
      )
      ..close();
  }

  final fuera = forma(1);
  _pintar(
    canvas,
    fuera,
    _rad(
      fuera.getBounds(),
      const [Color(0xFFFDA4AF), Color(0xFFE11D48)],
      centro: Alignment.center,
      radio: .75,
    ),
    grosor: 1.3,
  );
  // Las fibras del músculo.
  for (var i = 0; i < 9; i++) {
    final a = -math.pi * .95 + i * math.pi * .24;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * .93),
      a,
      .16,
      false,
      _t(const Color(0x66881337), .9),
    );
  }
  final interior = forma(.84).shift(Offset(0, r * .04));
  _pintar(
    canvas,
    interior,
    _rad(interior.getBounds(), const [
      Color(0xFFF0F9FF),
      Color(0xFFBAE6FD),
    ], centro: Alignment.center),
    borde: const Color(0xFFBE123C),
    grosor: .9,
  );
  // La placenta, pegada a la pared de arriba a la derecha.
  final sitioPlacenta = c + Offset(r * .42, -r * .6);
  final placenta = _colocar(
    _ovalo(Offset.zero, r * .62, r * .24),
    sitioPlacenta,
    .55,
  );
  _pintar(
    canvas,
    placenta,
    _rad(placenta.getBounds(), const [Color(0xFFF472B6), Color(0xFF9D174D)]),
    borde: const Color(0xFF831843),
    grosor: .9,
  );
  // El bebé.
  final altura = _alturaFeto(m);
  final giro = m <= 6 ? 0.0 : math.pi * ((m - 6) / 3).clamp(0.0, 1.0);
  final centroBebe = c + Offset(-r * .05, r * .12);
  Offset tripa;
  if (m < 2.5) {
    final k = altura / 34;
    tripa = _embrionEn(canvas, centroBebe, k, conSaco: true);
  } else {
    tripa = _fetoEn(canvas, centroBebe, altura / 40, giro, dibujar: false);
  }
  // El cordón, de la placenta a la tripa, retorcido.
  final cordon = Path()
    ..moveTo(sitioPlacenta.dx - r * .05, sitioPlacenta.dy + r * .06)
    ..cubicTo(
      sitioPlacenta.dx - r * .05,
      sitioPlacenta.dy + r * .45,
      tripa.dx + r * .35,
      tripa.dy - r * .25,
      tripa.dx,
      tripa.dy,
    );
  final grosor = (1.6 + m * .35).toDouble();
  canvas.drawPath(cordon, _t(const Color(0xFF6D28D9), grosor + .8));
  canvas.drawPath(cordon, _t(const Color(0xFFC4B5FD), grosor - .6));
  if (m >= 2.5) _fetoEn(canvas, centroBebe, altura / 40, giro);
  if (contracciones) {
    // Flechas del músculo que aprieta.
    for (final a in const [-2.4, -1.57, -.74, 0.0, 3.14]) {
      final desde = c + Offset.fromDirection(a, r * 1.32);
      final hasta = c + Offset.fromDirection(a, r * 1.08);
      _flecha(canvas, desde, hasta, const Color(0xFF9F1239));
    }
  }
}

void _flecha(
  Canvas canvas,
  Offset desde,
  Offset hasta,
  Color color, {
  double grosor = 2,
}) {
  canvas.drawLine(desde, hasta, _t(color, grosor));
  final d = (hasta - desde).direction;
  final punta = Path()
    ..moveTo(hasta.dx, hasta.dy)
    ..lineTo(
      hasta.dx - math.cos(d - .5) * grosor * 2.4,
      hasta.dy - math.sin(d - .5) * grosor * 2.4,
    )
    ..lineTo(
      hasta.dx - math.cos(d + .5) * grosor * 2.4,
      hasta.dy - math.sin(d + .5) * grosor * 2.4,
    )
    ..close();
  canvas.drawPath(punta, _r(color));
}

/// Un feto acurrucado, con la cabeza arriba (o girado [giro]); [k] es la
/// escala (1 = unos 40 de alto). Devuelve dónde le llega el cordón. Con
/// [dibujar] a falso solo calcula ese sitio.
Offset _fetoEn(
  Canvas canvas,
  Offset c,
  double k,
  double giro, {
  bool dibujar = true,
}) {
  Offset p(double x, double y) {
    final cg = math.cos(giro);
    final sg = math.sin(giro);
    return c + Offset((x * cg - y * sg) * k, (x * sg + y * cg) * k);
  }

  final tripa = p(5.5, 9);
  if (!dibujar) return tripa;
  final grosor = (1.1 * k).clamp(.5, 1.3).toDouble();
  // Pierna de detrás.
  final detras = _unir([
    _tubo(p(-2, 12), p(8, 9), 6.4 * k, 5.6 * k),
    _tubo(p(8, 9), p(9, 17), 5.6 * k, 4.4 * k),
  ]);
  _pintar(canvas, detras, _r(_pielSombra), grosor: grosor);
  // Cuerpo encorvado, con la espalda a la izquierda.
  final cuerpo = _curva(
    [p(1, -3), p(-5, 4), p(-4, 11), p(1, 15)],
    [13 * k, 13.5 * k, 12 * k, 9 * k],
  );
  _pintarPiel(canvas, cuerpo, grosor: grosor);
  // Pierna de delante, doblada hacia el pecho.
  final pierna = _unir([
    _tubo(p(0, 13), p(10, 7), 7.4 * k, 6.2 * k),
    _tubo(p(10, 7), p(11, 15.5), 6.2 * k, 4.8 * k),
    _ovalo(p(9.4, 17), 6 * k, 3.6 * k),
  ]);
  _pintarPiel(canvas, pierna, grosor: grosor);
  // Brazo, con la mano cerca de la cara.
  final brazo = _unir([
    _tubo(p(0, 0), p(6, 4), 4.8 * k, 4.2 * k),
    _tubo(p(6, 4), p(8.4, -3.6), 4.2 * k, 3.6 * k),
  ]);
  _pintarPiel(canvas, brazo, grosor: grosor);
  _pintarPiel(canvas, _circulo(p(8.6, -4.6), 2.5 * k), grosor: grosor);
  // La cabeza, grande, con la cara de perfil.
  final cabeza = _circulo(p(2.6, -11), 10.4 * k);
  _pintar(
    canvas,
    cabeza,
    _rad(cabeza.getBounds(), const [_pielLuz, _piel, _pielSombra]),
    grosor: grosor,
  );
  if (k > .35) {
    canvas.drawArc(
      Rect.fromCenter(center: p(8, -11.6), width: 3.2 * k, height: 2 * k),
      giro,
      math.pi,
      false,
      _t(_tinta, .9 * k),
    );
    canvas.drawCircle(p(-.6, -10.4), 2.2 * k, _t(_pielSombra, .9 * k));
    canvas.drawOval(
      Rect.fromCenter(center: p(7.4, -7.6), width: 3 * k, height: 1.8 * k),
      _r(_mejilla),
    );
  }
  return tripa;
}

/// Un embrión de unas siete semanas: cabeza grande, cuerpo curvado con
/// una colita, brotes de brazos y piernas, el corazón y el saco vitelino.
/// Devuelve dónde le llega el cordón.
Offset _embrionEn(Canvas canvas, Offset c, double k, {bool conSaco = false}) {
  Offset p(double x, double y) => c + Offset(x * k, y * k);
  const piel = Color(0xFFFBC4C4);
  const borde = Color(0xFFB45454);
  final g = (1.1 * k).clamp(.4, 1.2).toDouble();
  // El saco vitelino, una bolita amarilla.
  _pintar(
    canvas,
    _tubo(p(6, 6), p(15, 12), 1.6 * k),
    _r(const Color(0xFFFDE68A)),
    borde: const Color(0xFFCA8A04),
    grosor: g * .6,
  );
  _pintar(
    canvas,
    _circulo(p(16, 13), 4.6 * k),
    _rad(Rect.fromCircle(center: p(16, 13), radius: 4.6 * k), const [
      Color(0xFFFEF9C3),
      Color(0xFFFACC15),
    ]),
    borde: const Color(0xFFCA8A04),
    grosor: g * .7,
  );
  final cuerpo = _unir([
    _circulo(p(3, -8), 9 * k),
    _curva(
      [p(1, -1), p(-6, 5), p(-5, 12), p(1, 16), p(6, 14.6)],
      [12 * k, 11.6 * k, 9 * k, 5 * k, 2.2 * k],
    ),
  ]);
  _pintar(
    canvas,
    cuerpo,
    _rad(cuerpo.getBounds(), const [Color(0xFFFFE4E6), piel]),
    borde: borde,
    grosor: g,
  );
  // Brotes de brazo y pierna.
  for (final (centro, giro) in [(p(4, 3), -.6), (p(1, 11.5), .4)]) {
    final brote = _colocar(_ovalo(Offset.zero, 6 * k, 3.4 * k), centro, giro);
    _pintar(canvas, brote, _r(piel), borde: borde, grosor: g * .8);
  }
  // El corazón, que se ve a través de la piel.
  canvas.drawCircle(p(5, 0), 2.6 * k, _r(const Color(0xFFE11D48)));
  // El ojo.
  canvas.drawCircle(p(7, -8.6), 2 * k, _r(const Color(0xFF475569)));
  canvas.drawCircle(p(7, -8.6), 2 * k, _t(borde, g * .6));
  return p(6, 6);
}

/// Un embrión dentro de su bolsa de líquido.
void _sacoEmbrion(Canvas canvas) {
  const c = Offset(50, 50);
  canvas.drawCircle(
    c,
    38,
    _rad(Rect.fromCircle(center: c, radius: 38), const [
      Color(0xFFF0F9FF),
      Color(0xFFBAE6FD),
    ]),
  );
  canvas.drawCircle(c, 38, _t(const Color(0xFF38BDF8), 1.4));
  _embrionEn(canvas, const Offset(44, 48), 1.55);
}

// ---- La división del cigoto ----

/// Dónde está cada célula tras [divisiones] divisiones (centro y radio).
/// Las hijas de la célula i son la 2i y la 2i+1.
List<(Offset, double)> celulasDivision(int divisiones) {
  var celulas = [(const Offset(0, 0), 26.0)];
  const angulos = [0.0, math.pi / 2, math.pi / 4, -math.pi / 4];
  for (var g = 0; g < divisiones; g++) {
    final nuevas = <(Offset, double)>[];
    for (final (i, (c, r)) in celulas.indexed) {
      final a = angulos[g % 4] + (g >= 2 ? i * .6 : 0);
      final hijo = r * .8;
      final d = Offset.fromDirection(a, hijo * .78);
      nuevas
        ..add((c + d, hijo))
        ..add((c - d, hijo));
    }
    // Se aprietan para caber en la misma bolsa.
    var lejos = 0.0;
    for (final (c, r) in nuevas) {
      lejos = math.max(lejos, c.distance + r);
    }
    final k = lejos > 30 ? 30 / lejos : 1.0;
    celulas = [for (final (c, r) in nuevas) (c * k, r * k * 1.04)];
  }
  return celulas;
}

/// El cigoto y sus divisiones dentro de la zona pelúcida. [t] va de 0 a 1
/// mientras pasa de [divisiones] - 1 a [divisiones].
class PintorDivision extends CustomPainter {
  const PintorDivision({required this.divisiones, this.t = 1});

  final int divisiones;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    const c = Offset(50, 50);
    _fondo(canvas, const Color(0xFFE0E7FF));
    canvas.drawCircle(c, 38, _r(const Color(0x88FFFBEB)));
    canvas.drawCircle(c, 38, _t(const Color(0xFFD6B26E), 2));
    canvas.drawCircle(c, 35.6, _t(const Color(0x66D6B26E), 1));
    final ahora = celulasDivision(divisiones);
    final antes = divisiones == 0 ? ahora : celulasDivision(divisiones - 1);
    final e = Curves.easeInOutBack.transform(t.clamp(0.0, 1.0));
    for (final (i, (centro, r)) in ahora.indexed) {
      final (padre, rp) = divisiones == 0 ? (centro, r) : antes[i ~/ 2];
      final p = c + Offset.lerp(padre, centro, e)!;
      final radio = rp + (r - rp) * e;
      final celula = _circulo(p, radio);
      _pintar(
        canvas,
        celula,
        _rad(celula.getBounds(), const [
          Color(0xFFFFF7ED),
          Color(0xFFFED7AA),
          Color(0xFFFDBA74),
        ]),
        borde: const Color(0xFFC2410C),
        grosor: 1,
      );
      canvas.drawCircle(
        p + Offset(radio * .1, -radio * .1),
        radio * .28,
        _r(const Color(0xFFA78BFA)),
      );
      canvas.drawCircle(
        p + Offset(radio * .1, -radio * .1),
        radio * .28,
        _t(const Color(0xFF6D28D9), .7),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorDivision old) =>
      old.divisiones != divisiones || old.t != t;
}

/// El útero en un mes, para el reto de los meses. [mes] puede tener
/// decimales mientras se anima de un mes a otro.
class PintorUtero extends CustomPainter {
  const PintorUtero(this.mes);

  final double mes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _fondo(canvas, const Color(0xFFFFE4E6));
    pintarUtero(canvas, mes);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorUtero old) => old.mes != mes;
}

// ---- Objetos, sustancias, células y frutas ----

void _objeto(Canvas canvas, String id) {
  switch (id) {
    case 'biberon':
      _fondo(canvas, const Color(0xFFDBEAFE));
      canvas.save();
      canvas.translate(50, 54);
      canvas.rotate(.35);
      _biberonEn(canvas, Offset.zero, 1);
      canvas.restore();
    case 'caramelos':
      _fondo(canvas, const Color(0xFFFCE7F3));
      _caramelo(canvas, const Offset(38, 42), .3, const Color(0xFFF43F5E));
      _caramelo(canvas, const Offset(62, 50), -.4, const Color(0xFF8B5CF6));
      _caramelo(canvas, const Offset(44, 68), .1, const Color(0xFF10B981));
    case 'cuna':
      _fondo(canvas, const Color(0xFFE0E7FF));
      _cuna(canvas);
    case 'filete':
      _fondo(canvas, const Color(0xFFFFEDD5));
      final plato = _ovalo(const Offset(50, 58), 76, 40);
      _pintar(canvas, plato, _r(Colors.white), borde: const Color(0xFF94A3B8));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 58), width: 60, height: 28),
        _t(const Color(0xFFE2E8F0), 1.2),
      );
      final filete = Path()
        ..moveTo(30, 56)
        ..cubicTo(28, 42, 52, 40, 60, 46)
        ..cubicTo(74, 46, 74, 66, 58, 68)
        ..cubicTo(44, 72, 32, 68, 30, 56)
        ..close();
      _pintar(
        canvas,
        filete,
        _rad(filete.getBounds(), const [Color(0xFFD97757), Color(0xFF9A3412)]),
      );
      for (final x in const [40.0, 50.0, 60.0]) {
        canvas.drawLine(
          Offset(x - 3, 48),
          Offset(x + 3, 64),
          _t(const Color(0xFF7C2D12), 1.6),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(36, 52)
          ..quadraticBezierTo(44, 48, 52, 50),
        _t(const Color(0xFFFFF7ED), 2),
      );
    case 'abrazo':
      _fondo(canvas, const Color(0xFFFFE4E6));
      _corazon(canvas, const Offset(50, 52), 20, const Color(0xFFF43F5E));
      for (final lado in const [-1.0, 1.0]) {
        final brazo = _unir([
          _tubo(Offset(50 + lado * 42, 66), Offset(50 + lado * 26, 52), 10, 9),
          _tubo(Offset(50 + lado * 26, 52), Offset(50 + lado * 9, 46), 9, 8),
        ]);
        _pintarPiel(canvas, brazo);
        _pintarPiel(canvas, _circulo(Offset(50 + lado * 8, 45.4), 5));
      }
    case 'tableta':
      _fondo(canvas, const Color(0xFFE2E8F0));
      final cuerpo = RRect.fromRectAndRadius(
        const Rect.fromLTWH(26, 18, 48, 66),
        const Radius.circular(7),
      );
      _pintar(canvas, Path()..addRRect(cuerpo), _r(const Color(0xFF334155)));
      final pantalla = RRect.fromRectAndRadius(
        const Rect.fromLTWH(31, 24, 38, 52),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        pantalla,
        _deg(pantalla.outerRect, const [Color(0xFF38BDF8), Color(0xFF6366F1)]),
      );
      for (var i = 0; i < 3; i++) {
        for (var j = 0; j < 4; j++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(35 + i * 11.0, 29 + j * 11.0, 8, 8),
              const Radius.circular(2),
            ),
            _r(
              const [
                Color(0xFFFDE047),
                Color(0xFFF472B6),
                Color(0xFF4ADE80),
              ][(i + j) % 3],
            ),
          );
        }
      }
      canvas.drawCircle(const Offset(50, 80), 1.8, _r(const Color(0xFF94A3B8)));
    case 'banera':
      _fondo(canvas, const Color(0xFFCFFAFE));
      _banera(canvas);
    case 'oxigeno':
      _fondo(canvas, const Color(0xFFDBEAFE));
      _molecula(canvas, const Offset(50, 50), const [
        Color(0xFF60A5FA),
        Color(0xFF60A5FA),
      ], 'O₂');
    case 'dioxido':
      _fondo(canvas, const Color(0xFFE5E7EB));
      _molecula(canvas, const Offset(50, 50), const [
        Color(0xFF9CA3AF),
        Color(0xFF475569),
        Color(0xFF9CA3AF),
      ], 'CO₂');
    case 'nutrientes':
      _fondo(canvas, const Color(0xFFDCFCE7));
      _nutrientes(canvas);
    case 'desechos':
      _fondo(canvas, const Color(0xFFFEF3C7));
      final rnd = math.Random(5);
      for (var i = 0; i < 16; i++) {
        final p = Offset(
          26 + rnd.nextDouble() * 48,
          26 + rnd.nextDouble() * 48,
        );
        final forma = _colocar(
          Path()..addPolygon([
            const Offset(-4, -3),
            const Offset(4, -4),
            const Offset(5, 3),
            const Offset(-3, 4),
          ], true),
          p,
          rnd.nextDouble() * 3,
        );
        _pintar(
          canvas,
          forma,
          _r(
            const [Color(0xFFA16207), Color(0xFF78716C), Color(0xFF65A30D)][i %
                3],
          ),
          grosor: .8,
        );
      }
    case 'anticuerpos':
      _fondo(canvas, const Color(0xFFE0F2FE));
      for (final (p, g) in const [
        (Offset(36, 40), -.4),
        (Offset(64, 44), .5),
        (Offset(48, 68), .1),
      ]) {
        _anticuerpo(canvas, p, g);
      }
    case 'alcohol':
      _fondo(canvas, const Color(0xFFFEE2E2));
      _copa(canvas);
    case 'tabaco':
      _fondo(canvas, const Color(0xFFF5F5F4));
      final cigarro = _tubo(const Offset(22, 66), const Offset(74, 46), 9);
      _pintar(
        canvas,
        cigarro,
        _r(Colors.white),
        borde: const Color(0xFF78716C),
      );
      final filtro = _tubo(const Offset(22, 66), const Offset(37, 60.2), 9);
      _pintar(
        canvas,
        filtro,
        _r(const Color(0xFFF59E0B)),
        borde: const Color(0xFF78716C),
      );
      canvas.drawCircle(const Offset(74, 46), 4.2, _r(const Color(0xFFEF4444)));
      for (final (i, dx) in const [0.0, 6.0].indexed) {
        canvas.drawPath(
          Path()
            ..moveTo(76 + dx, 40)
            ..quadraticBezierTo(70 + dx, 32, 77 + dx, 26)
            ..quadraticBezierTo(84 + dx, 20, 77 + dx, 12),
          _t(Color.fromRGBO(120, 113, 108, .6 - i * .2), 3),
        );
      }
    case 'hacia-bebe' || 'hacia-madre':
      _fondo(canvas, const Color(0xFFF5F3FF));
      _intercambio(canvas, haciaBebe: id == 'hacia-bebe');
    case 'peligro':
      _fondo(canvas, const Color(0xFFFEF3C7));
      final triangulo = Path()
        ..moveTo(50, 18)
        ..lineTo(84, 78)
        ..lineTo(16, 78)
        ..close();
      _pintar(canvas, triangulo, _r(const Color(0xFFFACC15)), grosor: 3);
      canvas.drawLine(
        const Offset(50, 38),
        const Offset(50, 60),
        _t(_tinta, 6),
      );
      canvas.drawCircle(const Offset(50, 69), 3.4, _r(_tinta));
    case 'ovulo':
      _fondo(canvas, const Color(0xFFFCE7F3));
      _ovuloEn(canvas, const Offset(50, 50), 28);
    case 'espermatozoide':
      _fondo(canvas, const Color(0xFFDBEAFE));
      _espermatozoideEn(canvas, const Offset(32, 32), -2.36, 8.5);
    case 'ambos':
      _fondo(canvas, const Color(0xFFEDE9FE));
      _ovuloEn(canvas, const Offset(40, 54), 17);
      _espermatozoideEn(canvas, const Offset(64, 44), 2.7, 5);
    case 'cigoto':
      _fondo(canvas, const Color(0xFFE0E7FF));
      const PintorDivision(divisiones: 0).paint(canvas, const Size(100, 100));
    case 'neurona':
      _fondo(canvas, const Color(0xFFEDE9FE));
      _neurona(canvas);
    case 'fibra-muscular':
      _fondo(canvas, const Color(0xFFFFE4E6));
      _fibra(canvas);
    case 'globulo-rojo':
      _fondo(canvas, const Color(0xFFFFE4E6));
      _globulo(canvas, const Offset(66, 66), 17);
      _globulo(canvas, const Offset(68, 32), 14);
      _globulo(canvas, const Offset(38, 46), 22);
    case 'celula-osea':
      _fondo(canvas, const Color(0xFFFEF3C7));
      _osteocito(canvas);
    case 'cerebro':
      _fondo(canvas, const Color(0xFFFCE7F3));
      _cerebro(canvas);
    case 'biceps':
      _fondo(canvas, const Color(0xFFFFEDD5));
      _biceps(canvas);
    case 'gota':
      _fondo(canvas, const Color(0xFFFEE2E2));
      final gota = Path()
        ..moveTo(50, 16)
        ..cubicTo(56, 32, 74, 48, 74, 62)
        ..cubicTo(74, 78, 62, 86, 50, 86)
        ..cubicTo(38, 86, 26, 78, 26, 62)
        ..cubicTo(26, 48, 44, 32, 50, 16)
        ..close();
      _pintar(
        canvas,
        gota,
        _rad(gota.getBounds(), const [Color(0xFFF87171), Color(0xFFB91C1C)]),
        borde: const Color(0xFF7F1D1D),
        grosor: 1.6,
      );
      canvas.drawPath(
        Path()
          ..moveTo(36, 62)
          ..quadraticBezierTo(36, 52, 44, 44),
        _t(const Color(0xAAFFFFFF), 3.4),
      );
    case 'hueso':
      _fondo(canvas, const Color(0xFFF5F5F4));
      final hueso = _colocar(
        _unir([
          _tubo(const Offset(-24, 0), const Offset(24, 0), 11),
          _circulo(const Offset(-28, -6), 8),
          _circulo(const Offset(-28, 6), 8),
          _circulo(const Offset(28, -6), 8),
          _circulo(const Offset(28, 6), 8),
        ]),
        const Offset(50, 50),
        -.6,
      );
      _pintar(
        canvas,
        hueso,
        _rad(hueso.getBounds(), const [
          Colors.white,
          Color(0xFFE7E5E4),
          Color(0xFFD6D3D1),
        ]),
        grosor: 1.6,
      );
    default:
      _fruta(canvas, id);
  }
}

void _biberonEn(Canvas canvas, Offset c, double k) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(k);
  final tetina = Path()
    ..moveTo(-6, -24)
    ..quadraticBezierTo(-6, -36, 0, -38)
    ..quadraticBezierTo(6, -36, 6, -24)
    ..close();
  _pintar(
    canvas,
    tetina,
    _r(const Color(0xFFFCD34D)),
    borde: const Color(0xFFB45309),
  );
  final rosca = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-12, -26, 24, 8),
    const Radius.circular(3),
  );
  _pintar(canvas, Path()..addRRect(rosca), _r(const Color(0xFF60A5FA)));
  final bote = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-11, -18, 22, 46),
    const Radius.circular(7),
  );
  _pintar(
    canvas,
    Path()..addRRect(bote),
    _r(const Color(0xEEF8FAFC)),
    borde: const Color(0xFF64748B),
  );
  // La leche y las marcas.
  final leche = RRect.fromLTRBAndCorners(
    -9.6,
    -2,
    9.6,
    26.6,
    bottomLeft: const Radius.circular(6),
    bottomRight: const Radius.circular(6),
  );
  canvas.drawRRect(leche, _r(Colors.white));
  canvas.drawLine(
    const Offset(-9.6, -2),
    const Offset(9.6, -2),
    _t(const Color(0xFFCBD5E1), 1),
  );
  for (var y = -12.0; y < 24; y += 7) {
    canvas.drawLine(Offset(5, y), Offset(9, y), _t(const Color(0xFF94A3B8), 1));
  }
  canvas.drawLine(
    const Offset(-6, -12),
    const Offset(-6, 20),
    _t(const Color(0x99FFFFFF), 2),
  );
  canvas.restore();
}

void _caramelo(Canvas canvas, Offset c, double giro, Color color) {
  final forma = _colocar(
    _unir([
      _ovalo(Offset.zero, 22, 15),
      Path()..addPolygon([
        const Offset(-10, 0),
        const Offset(-21, -8),
        const Offset(-21, 8),
      ], true),
      Path()..addPolygon([
        const Offset(10, 0),
        const Offset(21, -8),
        const Offset(21, 8),
      ], true),
    ]),
    c,
    giro,
  );
  _pintar(
    canvas,
    forma,
    _rad(forma.getBounds(), [Color.lerp(color, Colors.white, .5)!, color]),
  );
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(giro);
  for (final x in const [-4.0, 1.0, 6.0]) {
    canvas.drawLine(
      Offset(x - 2, -6),
      Offset(x + 2, 6),
      _t(const Color(0xAAFFFFFF), 1.8),
    );
  }
  canvas.restore();
}

void _cuna(Canvas canvas) {
  const madera = Color(0xFFD97706);
  // Patas y barrotes.
  for (final x in const [22.0, 78.0]) {
    _pintar(canvas, _tubo(Offset(x, 34), Offset(x, 86), 5), _r(madera));
  }
  final colchon = RRect.fromRectAndRadius(
    const Rect.fromLTWH(22, 62, 56, 10),
    const Radius.circular(3),
  );
  _pintar(canvas, Path()..addRRect(colchon), _r(const Color(0xFFE0F2FE)));
  // El bebé dormido con su manta.
  final manta = Path()
    ..moveTo(34, 64)
    ..quadraticBezierTo(34, 52, 50, 52)
    ..lineTo(72, 54)
    ..quadraticBezierTo(76, 62, 72, 64)
    ..close();
  _pintar(
    canvas,
    manta,
    _deg(manta.getBounds(), const [Color(0xFFFBCFE8), Color(0xFFF472B6)]),
  );
  _cara(canvas, const Offset(32, 56), 8, gesto: 'duerme', orejas: false);
  for (var x = 28.0; x <= 72; x += 7) {
    canvas.drawLine(Offset(x, 40), Offset(x, 62), _t(madera, 2.4));
  }
  canvas.drawLine(const Offset(22, 40), const Offset(78, 40), _t(madera, 3.6));
  canvas.drawLine(const Offset(22, 74), const Offset(78, 74), _t(madera, 3.6));
  // Zzz.
  for (final (p, t) in const [(Offset(40, 26), 7.0), (Offset(48, 18), 9.0)]) {
    _rotuloSuelto(canvas, 'z', p, t, const Color(0xFF6366F1));
  }
}

void _rotuloSuelto(
  Canvas canvas,
  String texto,
  Offset centro,
  double tam,
  Color color,
) {
  final tp = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        fontSize: tam,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
}

void _banera(Canvas canvas) {
  // Agua con burbujas.
  final tina = Path()
    ..moveTo(16, 50)
    ..lineTo(84, 50)
    ..quadraticBezierTo(82, 78, 64, 80)
    ..lineTo(36, 80)
    ..quadraticBezierTo(18, 78, 16, 50)
    ..close();
  for (final (p, r) in const [
    (Offset(30, 48), 7.0),
    (Offset(42, 44), 9.0),
    (Offset(58, 45), 8.0),
    (Offset(70, 48), 6.0),
    (Offset(48, 34), 5.0),
    (Offset(64, 33), 4.0),
  ]) {
    _pintar(
      canvas,
      _circulo(p, r),
      _r(Colors.white),
      borde: const Color(0xFF7DD3FC),
      grosor: 1,
    );
  }
  _pintar(
    canvas,
    tina,
    _deg(tina.getBounds(), const [Color(0xFFF0F9FF), Color(0xFFBAE6FD)]),
    borde: const Color(0xFF0369A1),
    grosor: 1.6,
  );
  for (final x in const [30.0, 70.0]) {
    _pintar(
      canvas,
      _tubo(Offset(x, 80), Offset(x - (x < 50 ? 4 : -4), 88), 4),
      _r(const Color(0xFF0369A1)),
    );
  }
  // El patito.
  final pato = _unir([
    _ovalo(const Offset(66, 42), 16, 10),
    _circulo(const Offset(72, 34), 5.4),
  ]);
  _pintar(canvas, pato, _r(const Color(0xFFFACC15)));
  _pintar(
    canvas,
    Path()..addPolygon([
      const Offset(76.6, 33),
      const Offset(82, 34.6),
      const Offset(76.6, 36.4),
    ], true),
    _r(const Color(0xFFF97316)),
    grosor: .8,
  );
  canvas.drawCircle(const Offset(73.6, 32.6), .9, _r(_tinta));
}

void _molecula(Canvas canvas, Offset c, List<Color> atomos, String formula) {
  final n = atomos.length;
  for (var i = 0; i < n; i++) {
    final p = c + Offset((i - (n - 1) / 2) * 17, -8);
    final atomo = _circulo(p, 11);
    _pintar(
      canvas,
      atomo,
      _rad(atomo.getBounds(), [
        Color.lerp(atomos[i], Colors.white, .5)!,
        atomos[i],
      ]),
      grosor: 1.2,
    );
  }
  _rotuloSuelto(
    canvas,
    formula,
    c + const Offset(0, 22),
    17,
    const Color(0xFF1E293B),
  );
}

void _nutrientes(Canvas canvas) {
  // Una manzana, un trozo de pan y una molécula de glucosa.
  final manzana = Path()
    ..moveTo(36, 36)
    ..cubicTo(22, 26, 12, 46, 22, 60)
    ..cubicTo(28, 70, 34, 66, 36, 64)
    ..cubicTo(38, 66, 44, 70, 50, 60)
    ..cubicTo(60, 46, 50, 26, 36, 36)
    ..close();
  _pintar(
    canvas,
    manzana,
    _rad(manzana.getBounds(), const [Color(0xFFFCA5A5), Color(0xFFDC2626)]),
  );
  canvas.drawLine(
    const Offset(36, 36),
    const Offset(38, 28),
    _t(const Color(0xFF78350F), 2),
  );
  _pintar(
    canvas,
    _colocar(_ovalo(Offset.zero, 9, 4.4), const Offset(43, 28), -.4),
    _r(const Color(0xFF22C55E)),
    grosor: .8,
  );
  final pan = Path()
    ..moveTo(54, 64)
    ..cubicTo(52, 50, 84, 48, 84, 62)
    ..lineTo(84, 74)
    ..lineTo(54, 74)
    ..close();
  _pintar(
    canvas,
    pan,
    _deg(pan.getBounds(), const [Color(0xFFFCD34D), Color(0xFFB45309)]),
  );
  final hex = Path();
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    final p = const Offset(30, 78) + Offset(math.cos(a) * 9, math.sin(a) * 9);
    i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
  }
  _pintar(
    canvas,
    hex..close(),
    _r(const Color(0xFFFEF9C3)),
    borde: const Color(0xFFCA8A04),
    grosor: 1.6,
  );
}

void _anticuerpo(Canvas canvas, Offset c, double giro) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(giro);
  final y = _unir([
    _tubo(const Offset(0, 0), const Offset(0, 14), 5),
    _tubo(const Offset(0, 0), const Offset(-10, -11), 5),
    _tubo(const Offset(0, 0), const Offset(10, -11), 5),
  ]);
  _pintar(
    canvas,
    y,
    _r(const Color(0xFF3B82F6)),
    borde: const Color(0xFF1E3A8A),
    grosor: 1,
  );
  for (final x in const [-10.0, 10.0]) {
    canvas.drawCircle(Offset(x, -11), 3.4, _r(const Color(0xFFFACC15)));
  }
  canvas.restore();
}

void _copa(Canvas canvas) {
  final copa = Path()
    ..moveTo(32, 20)
    ..lineTo(68, 20)
    ..quadraticBezierTo(70, 50, 50, 54)
    ..quadraticBezierTo(30, 50, 32, 20)
    ..close();
  canvas.save();
  canvas.clipPath(copa);
  canvas.drawRect(
    const Rect.fromLTWH(20, 32, 60, 30),
    _r(const Color(0xFF9F1239)),
  );
  canvas.restore();
  _pintar(
    canvas,
    copa,
    _r(const Color(0x22FFFFFF)),
    borde: const Color(0xFF64748B),
    grosor: 1.6,
  );
  canvas.drawLine(
    const Offset(50, 54),
    const Offset(50, 76),
    _t(const Color(0xFF64748B), 3),
  );
  _pintar(
    canvas,
    _ovalo(const Offset(50, 78), 28, 6),
    _r(const Color(0xFFE2E8F0)),
    borde: const Color(0xFF64748B),
  );
  canvas.drawLine(
    const Offset(36, 26),
    const Offset(37, 42),
    _t(const Color(0xAAFFFFFF), 2),
  );
}

/// La madre y el bebé unidos por el cordón; la flecha dice hacia dónde
/// viaja la sustancia.
void _intercambio(Canvas canvas, {required bool haciaBebe}) {
  // La placenta a la izquierda, el bebé a la derecha.
  final placenta = _ovalo(const Offset(20, 50), 20, 40);
  _pintar(
    canvas,
    placenta,
    _rad(placenta.getBounds(), const [Color(0xFFF472B6), Color(0xFF9D174D)]),
  );
  canvas.drawLine(
    const Offset(30, 50),
    const Offset(62, 50),
    _t(const Color(0xFF6D28D9), 7),
  );
  canvas.drawLine(
    const Offset(30, 50),
    const Offset(62, 50),
    _t(const Color(0xFFC4B5FD), 4),
  );
  _fetoEn(canvas, const Offset(76, 52), .72, -.3);
  const y = 34.0;
  if (haciaBebe) {
    _flecha(
      canvas,
      const Offset(28, y),
      const Offset(64, y),
      const Color(0xFF059669),
      grosor: 3.4,
    );
  } else {
    _flecha(
      canvas,
      const Offset(64, y),
      const Offset(28, y),
      const Color(0xFFEA580C),
      grosor: 3.4,
    );
  }
}

void _neurona(Canvas canvas) {
  const cuerpo = Offset(32, 40);
  const color = Color(0xFFA78BFA);
  const borde = Color(0xFF5B21B6);
  final ramas = <Path>[];
  for (final a in const [-2.8, -2.0, -1.2, -.3, 2.4, 1.6]) {
    final fin = cuerpo + Offset.fromDirection(a, 22);
    ramas.add(_tubo(cuerpo, fin, 4.4, 1.4));
    ramas.add(_tubo(fin, fin + Offset.fromDirection(a + .6, 7), 1.6, .8));
    ramas.add(_tubo(fin, fin + Offset.fromDirection(a - .6, 7), 1.6, .8));
  }
  // El axón, largo, hasta sus terminales.
  ramas.add(
    _curva(
      const [cuerpo, Offset(50, 54), Offset(64, 66), Offset(78, 78)],
      [5, 3.4, 3, 2.6],
    ),
  );
  for (final a in const [.1, .8, 1.5]) {
    ramas.add(
      _tubo(
        const Offset(78, 78),
        const Offset(78, 78) + Offset.fromDirection(a, 9),
        2,
        1.2,
      ),
    );
  }
  final n = _unir([...ramas, _circulo(cuerpo, 10)]);
  _pintar(
    canvas,
    n,
    _rad(n.getBounds(), const [Color(0xFFEDE9FE), color]),
    borde: borde,
  );
  canvas.drawCircle(cuerpo, 4.4, _r(const Color(0xFF6D28D9)));
  // La vaina que recubre el axón.
  for (final t in const [.25, .5, .75]) {
    final p = Offset.lerp(const Offset(48, 52), const Offset(76, 76), t)!;
    _pintar(
      canvas,
      _colocar(_ovalo(Offset.zero, 8, 5), p, .72),
      _r(const Color(0xFFFDE68A)),
      borde: const Color(0xFFCA8A04),
      grosor: .8,
    );
  }
}

void _fibra(Canvas canvas) {
  final fibra = _colocar(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-38, -11, 76, 22),
        const Radius.circular(11),
      ),
    ),
    const Offset(50, 50),
    -.35,
  );
  _pintar(
    canvas,
    fibra,
    _deg(fibra.getBounds(), const [Color(0xFFFCA5A5), Color(0xFFDC2626)]),
    borde: const Color(0xFF7F1D1D),
  );
  canvas.save();
  canvas.clipPath(fibra);
  canvas.translate(50, 50);
  canvas.rotate(-.35);
  for (var x = -36.0; x < 38; x += 3.4) {
    canvas.drawLine(
      Offset(x, -12),
      Offset(x, 12),
      _t(const Color(0x667F1D1D), 1),
    );
  }
  for (final x in const [-24.0, -2.0, 20.0]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, -7), width: 7, height: 3.4),
      _r(const Color(0xFF7C3AED)),
    );
  }
  canvas.restore();
}

void _globulo(Canvas canvas, Offset c, double r) {
  final disco = _circulo(c, r);
  _pintar(
    canvas,
    disco,
    _rad(
      disco.getBounds(),
      const [Color(0xFFF87171), Color(0xFFB91C1C)],
      centro: Alignment.center,
      radio: .7,
    ),
    borde: const Color(0xFF7F1D1D),
    grosor: 1.4,
  );
  canvas.drawCircle(c, r * .45, _r(const Color(0xFF991B1B)));
  canvas.drawCircle(c, r * .45, _t(const Color(0x55FFFFFF), 1.4));
}

void _osteocito(Canvas canvas) {
  // La matriz del hueso, en anillos, y la célula en su hueco.
  for (var r = 40.0; r > 8; r -= 7) {
    canvas.drawCircle(
      const Offset(50, 50),
      r,
      _t(const Color(0x55A16207), 1.4),
    );
  }
  final ramas = <Path>[_ovalo(const Offset(50, 50), 26, 15)];
  for (var i = 0; i < 10; i++) {
    final a = i * math.pi / 5 + .2;
    final desde =
        const Offset(50, 50) + Offset(math.cos(a) * 11, math.sin(a) * 6);
    ramas.add(_tubo(desde, desde + Offset.fromDirection(a, 14), 2.2, .9));
  }
  final celula = _unir(ramas);
  _pintar(
    canvas,
    celula,
    _rad(celula.getBounds(), const [Color(0xFFFFF7ED), Color(0xFFFDBA74)]),
    borde: const Color(0xFF9A3412),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(50, 50), width: 11, height: 7),
    _r(const Color(0xFF7C3AED)),
  );
}

void _cerebro(Canvas canvas) {
  final cerebro = Path()
    ..moveTo(22, 54)
    ..cubicTo(16, 30, 40, 18, 56, 22)
    ..cubicTo(76, 22, 88, 40, 80, 56)
    ..cubicTo(76, 66, 62, 66, 56, 64)
    ..cubicTo(44, 70, 26, 68, 22, 54)
    ..close();
  _pintar(
    canvas,
    cerebro,
    _rad(cerebro.getBounds(), const [Color(0xFFFDF2F8), Color(0xFFF9A8D4)]),
    borde: const Color(0xFFBE185D),
    grosor: 1.6,
  );
  final surco = _t(const Color(0xFFDB2777), 1.4);
  for (final p in [
    Path()
      ..moveTo(30, 40)
      ..quadraticBezierTo(36, 32, 42, 38)
      ..quadraticBezierTo(48, 44, 54, 36),
    Path()
      ..moveTo(58, 30)
      ..quadraticBezierTo(66, 34, 64, 42)
      ..quadraticBezierTo(62, 50, 72, 50),
    Path()
      ..moveTo(28, 54)
      ..quadraticBezierTo(38, 48, 44, 56)
      ..quadraticBezierTo(50, 60, 56, 52),
  ]) {
    canvas.drawPath(p, surco);
  }
  // El cerebelo y el tronco que baja a la médula.
  final cerebelo = _ovalo(const Offset(68, 66), 20, 12);
  _pintar(
    canvas,
    cerebelo,
    _r(const Color(0xFFF472B6)),
    borde: const Color(0xFFBE185D),
    grosor: 1.4,
  );
  _pintar(
    canvas,
    _tubo(const Offset(56, 64), const Offset(54, 86), 7, 5),
    _r(const Color(0xFFFBCFE8)),
    borde: const Color(0xFFBE185D),
    grosor: 1.4,
  );
}

void _biceps(Canvas canvas) {
  // Un brazo doblado que enseña el músculo.
  final brazo = _unir([
    _tubo(const Offset(16, 74), const Offset(56, 64), 18, 15),
    _tubo(const Offset(56, 64), const Offset(64, 30), 14, 12),
    _ovalo(const Offset(36, 62), 30, 22),
  ]);
  _pintarPiel(canvas, brazo, grosor: 1.6);
  final puno = _unir([
    _circulo(const Offset(65, 24), 9),
    for (var i = 0; i < 3; i++) _circulo(Offset(58 + i * 4.6, 17), 3.4),
  ]);
  _pintarPiel(canvas, puno, grosor: 1.6);
  canvas.drawPath(
    Path()
      ..moveTo(24, 58)
      ..quadraticBezierTo(36, 48, 48, 58),
    _t(_pielSombra, 1.6),
  );
  canvas.drawPath(
    Path()
      ..moveTo(54, 60)
      ..quadraticBezierTo(58, 58, 60, 54),
    _t(_pielSombra, 1.4),
  );
}

void _fruta(Canvas canvas, String id) {
  switch (id) {
    case 'lenteja':
      _fondo(canvas, const Color(0xFFFEF3C7));
      final l = _ovalo(const Offset(50, 50), 30, 24);
      _pintar(
        canvas,
        l,
        _rad(l.getBounds(), const [Color(0xFFFDE68A), Color(0xFFB45309)]),
      );
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(50, 50), width: 22, height: 16),
        math.pi * 1.1,
        1,
        false,
        _t(const Color(0x99FFFFFF), 1.6),
      );
    case 'frambuesa':
      _fondo(canvas, const Color(0xFFFCE7F3));
      for (var fila = 0; fila < 4; fila++) {
        final n = 4 - (fila == 3 ? 2 : 0);
        for (var i = 0; i < n; i++) {
          final p = Offset(50 + (i - (n - 1) / 2) * 9, 38 + fila * 8.6);
          _pintar(
            canvas,
            _circulo(p, 5.6),
            _rad(Rect.fromCircle(center: p, radius: 5.6), const [
              Color(0xFFFDA4AF),
              Color(0xFFE11D48),
            ]),
            grosor: .9,
          );
        }
      }
      for (final a in const [-2.4, -1.57, -.7]) {
        _pintar(
          canvas,
          _colocar(
            _ovalo(Offset.zero, 12, 5),
            const Offset(50, 32) + Offset.fromDirection(a, 6),
            a,
          ),
          _r(const Color(0xFF22C55E)),
          grosor: .9,
        );
      }
    case 'ciruela':
      _fondo(canvas, const Color(0xFFEDE9FE));
      final c = _ovalo(const Offset(50, 54), 44, 46);
      _pintar(
        canvas,
        c,
        _rad(c.getBounds(), const [Color(0xFFC4B5FD), Color(0xFF6D28D9)]),
      );
      canvas.drawPath(
        Path()
          ..moveTo(50, 32)
          ..quadraticBezierTo(44, 54, 50, 76),
        _t(const Color(0x664C1D95), 1.4),
      );
      canvas.drawLine(
        const Offset(50, 32),
        const Offset(52, 22),
        _t(const Color(0xFF78350F), 2.4),
      );
    case 'aguacate':
      _fondo(canvas, const Color(0xFFDCFCE7));
      final a = Path()
        ..moveTo(50, 18)
        ..cubicTo(62, 18, 62, 40, 72, 56)
        ..cubicTo(82, 76, 64, 88, 50, 88)
        ..cubicTo(36, 88, 18, 76, 28, 56)
        ..cubicTo(38, 40, 38, 18, 50, 18)
        ..close();
      _pintar(canvas, a, _r(const Color(0xFF3F6212)));
      final pulpa = a.transform(
        Float64List.fromList([
          .82,
          0,
          0,
          0,
          0,
          .86,
          0,
          0,
          0,
          0,
          1,
          0,
          9,
          8,
          0,
          1,
        ]),
      );
      canvas.drawPath(
        pulpa,
        _rad(pulpa.getBounds(), const [Color(0xFFFEF9C3), Color(0xFFBEF264)]),
      );
      _pintar(
        canvas,
        _circulo(const Offset(50, 64), 11),
        _rad(Rect.fromCircle(center: const Offset(50, 64), radius: 11), const [
          Color(0xFFD97706),
          Color(0xFF78350F),
        ]),
      );
    case 'platano':
      _fondo(canvas, const Color(0xFFFEF9C3));
      final p = Path()
        ..moveTo(20, 34)
        ..cubicTo(26, 70, 64, 82, 84, 60)
        ..quadraticBezierTo(86, 66, 80, 70)
        ..cubicTo(58, 92, 16, 76, 14, 38)
        ..close();
      _pintar(
        canvas,
        p,
        _deg(p.getBounds(), const [Color(0xFFFDE047), Color(0xFFEAB308)]),
      );
      canvas.drawLine(
        const Offset(17, 36),
        const Offset(18, 28),
        _t(const Color(0xFF57534E), 4),
      );
      canvas.drawPath(
        Path()
          ..moveTo(22, 46)
          ..quadraticBezierTo(40, 74, 76, 68),
        _t(const Color(0x88CA8A04), 1.4),
      );
    case 'mazorca':
      _fondo(canvas, const Color(0xFFFEF3C7));
      final m = _colocar(
        _ovalo(Offset.zero, 26, 64),
        const Offset(50, 46),
        .35,
      );
      _pintar(canvas, m, _r(const Color(0xFFFACC15)));
      canvas.save();
      canvas.clipPath(m);
      for (var y = 10.0; y < 90; y += 6) {
        for (var x = 20.0; x < 80; x += 6) {
          canvas.drawCircle(
            Offset(x + (y % 12 == 4 ? 3 : 0), y),
            2.4,
            _r(const Color(0xFFF59E0B)),
          );
        }
      }
      canvas.restore();
      for (final s in const [-1.0, 1.0]) {
        final hoja = Path()
          ..moveTo(40, 88)
          ..quadraticBezierTo(40 + s * 16, 60, 50 + s * 6, 30)
          ..quadraticBezierTo(44 + s * 4, 64, 46, 88)
          ..close();
        _pintar(canvas, hoja, _r(const Color(0xFF65A30D)));
      }
    case 'berenjena':
      _fondo(canvas, const Color(0xFFF3E8FF));
      final b = Path()
        ..moveTo(36, 30)
        ..cubicTo(52, 26, 58, 44, 72, 56)
        ..cubicTo(86, 70, 70, 92, 52, 84)
        ..cubicTo(36, 78, 28, 56, 30, 42)
        ..quadraticBezierTo(31, 33, 36, 30)
        ..close();
      _pintar(
        canvas,
        b,
        _rad(b.getBounds(), const [Color(0xFFA855F7), Color(0xFF581C87)]),
      );
      final caliz = Path()
        ..moveTo(26, 36)
        ..quadraticBezierTo(34, 22, 46, 32)
        ..quadraticBezierTo(38, 38, 30, 44)
        ..close();
      _pintar(canvas, caliz, _r(const Color(0xFF16A34A)));
      canvas.drawLine(
        const Offset(32, 30),
        const Offset(26, 20),
        _t(const Color(0xFF15803D), 3),
      );
    case 'melon':
      _fondo(canvas, const Color(0xFFECFCCB));
      final m = _ovalo(const Offset(50, 52), 66, 54);
      _pintar(
        canvas,
        m,
        _rad(m.getBounds(), const [
          Color(0xFFF7FEE7),
          Color(0xFFBEF264),
          Color(0xFF65A30D),
        ]),
      );
      for (final dx in const [-20.0, -7.0, 7.0, 20.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(50 + dx * .4, 26)
            ..quadraticBezierTo(50 + dx * 1.3, 52, 50 + dx * .4, 78),
          _t(const Color(0x664D7C0F), 1.4),
        );
      }
    case 'sandia':
      _fondo(canvas, const Color(0xFFDCFCE7));
      final s = _ovalo(const Offset(50, 52), 74, 58);
      _pintar(canvas, s, _r(const Color(0xFF15803D)));
      canvas.save();
      canvas.clipPath(s);
      for (var x = 8.0; x < 96; x += 11) {
        canvas.drawPath(
          Path()
            ..moveTo(x, 20)
            ..quadraticBezierTo(x + 6, 52, x, 84),
          _t(const Color(0xFF166534), 4),
        );
      }
      canvas.restore();
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(42, 40), width: 34, height: 20),
        math.pi * 1.1,
        1,
        false,
        _t(const Color(0x66FFFFFF), 3),
      );
  }
}
