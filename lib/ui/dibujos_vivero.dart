import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Las madres, las piezas y las hijas de «La película de la planta» usan WebP.
// El vaso, las raíces y el primer brote se componen en un lienzo de 100 × 100.
//
// - `madre`: la planta madre entera, con la tierra cortada para ver lo que
//   hay debajo (las patatas, el bulbo…).
// - `pieza`: un trozo suelto de la madre, para las cartas.
// - `trozo`, `raices`, `brote` e `hija`: la película del trozo plantado en un
//   vaso transparente, hasta que es una planta igual que su madre.
// - `seca`: un trozo que no crece y se seca en el vaso.

const _suelo = 70.0;
const _verde = Color(0xFF2E9E57);
const _verdeOscuro = Color(0xFF166534);
const _verdeClaro = Color(0xFF84CC16);
const _tallo = Color(0xFF4D8B2A);
const _raiz = Color(0xFFF7F1E1);
const _piel = Color(0xFFC08A4E);
const _pielOscura = Color(0xFF7C5A2E);
const _carne = Color(0xFFF6E7BE);
const _seco = Color(0xFF8D7B68);

/// Un dibujo de las plantas sin semillas.
class DibujoVivero extends StatelessWidget {
  const DibujoVivero({
    required this.planta,
    required this.fase,
    this.trozo = '',
    this.tamano = 64,
    super.key,
  });

  final String planta;
  final String fase;

  /// El trozo que se dibuja en `pieza`, `trozo`… y `seca`.
  final String trozo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final respaldo = CustomPaint(
      painter: PintorVivero(planta: planta, fase: fase, trozo: trozo),
    );
    if (fase == 'madre' || fase == 'pieza') {
      return SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: 'vivero',
          id: fase == 'madre' ? '$planta-madre' : '$planta-pieza-$trozo',
          respaldo: respaldo,
        ),
      );
    }

    final adulta = fase == 'hija';
    if (!adulta && trozo.isEmpty) {
      return SizedBox.square(dimension: tamano, child: respaldo);
    }
    final id = adulta ? '$planta-hija' : '$planta-pieza-$trozo';
    return SizedBox.square(
      dimension: tamano,
      child: Image.asset(
        'assets/ilustraciones/vivero/$id.webp',
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        color: fase == 'seca' ? const Color(0x88766344) : null,
        colorBlendMode: BlendMode.srcATop,
        excludeFromSemantics: true,
        frameBuilder: (context, imagen, frame, sincrona) {
          if (frame == null) return huecoIlustracion(respaldo);
          final escena = Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: PintorVivero(
                  planta: planta,
                  fase: fase,
                  trozo: trozo,
                  soloVaso: true,
                ),
              ),
              Align(
                alignment: Alignment(0, adulta ? -.86 : .21),
                child: FractionallySizedBox(
                  widthFactor: adulta ? .67 : .36,
                  heightFactor: adulta ? .56 : .33,
                  child: imagen,
                ),
              ),
            ],
          );
          return sincrona ? escena : AparecerSuave(child: escena);
        },
        errorBuilder: (context, error, stackTrace) => respaldo,
      ),
    );
  }
}

class PintorVivero extends CustomPainter {
  const PintorVivero({
    required this.planta,
    required this.fase,
    this.trozo = '',
    this.soloVaso = false,
  });

  final String planta;
  final String fase;
  final String trozo;
  final bool soloVaso;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    switch (fase) {
      case 'madre':
        _fondoFuera(canvas);
        _tierraCortada(canvas);
        _madre(canvas, planta);
      case 'pieza':
        _fondoCarta(canvas);
        _pieza(canvas, planta, trozo, const Offset(50, 50), 1.6);
      case 'seca':
        _fondoDentro(canvas);
        _vaso(
          canvas,
          encima: soloVaso
              ? null
              : () => _pieza(
                  canvas,
                  planta,
                  trozo,
                  const Offset(50, 56),
                  1.1,
                  seca: true,
                ),
        );
        _olor(canvas);
      default:
        final paso = const ['trozo', 'raices', 'brote', 'hija'].indexOf(fase);
        _fondoDentro(canvas);
        _vaso(
          canvas,
          dentro: () {
            if (paso >= 1) {
              _raices(canvas, paso >= 3 ? 1 : (paso == 1 ? .5 : .8));
            }
          },
          encima: () {
            if (paso == 2) _brotecillo(canvas);
            if (paso < 3) {
              _pieza(canvas, planta, trozo, const Offset(50, 56), 1.1);
            }
            if (paso >= 3) {
              canvas.save();
              canvas.translate(50, 57);
              canvas.scale(.8);
              _adulta(canvas, planta);
              canvas.restore();
            }
          },
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorVivero old) =>
      old.planta != planta ||
      old.fase != fase ||
      old.trozo != trozo ||
      old.soloVaso != soloVaso;
}

// --- Pinceles ---

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _g(
  Rect rect,
  List<Color> colores, {
  Alignment desde = Alignment.topCenter,
  Alignment hasta = Alignment.bottomCenter,
}) => Paint()
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(rect);

/// Una bola con luz arriba a la izquierda.
Paint _bola(Offset c, double r, List<Color> colores) => Paint()
  ..shader = RadialGradient(
    center: const Alignment(-.35, -.4),
    colors: colores,
  ).createShader(Rect.fromCircle(center: c, radius: r));

Color _osc(Color c, [double t = .25]) => Color.lerp(c, Colors.black, t)!;
Color _cla(Color c, [double t = .25]) => Color.lerp(c, Colors.white, t)!;

/// Un tallo que se estrecha de [g0] a [g1] siguiendo [puntos].
void _rama(
  Canvas canvas,
  List<Offset> puntos,
  double g0,
  double g1,
  Color color,
) {
  for (var i = 0; i < puntos.length - 1; i++) {
    final t = i / (puntos.length - 1);
    final grosor = g0 + (g1 - g0) * t;
    canvas.drawLine(puntos[i], puntos[i + 1], _trazo(_osc(color, .2), grosor));
    canvas.drawLine(
      puntos[i].translate(-grosor * .15, 0),
      puntos[i + 1].translate(-grosor * .15, 0),
      _trazo(_cla(color, .2), grosor * .35),
    );
  }
}

/// Una hoja con degradado, nervio y borde. [nervios] añade los laterales.
void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color, {
  double ancho = .42,
  bool nervios = false,
}) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final w = largo * ancho;
  final hoja = Path()
    ..moveTo(0, 0)
    ..cubicTo(largo * .25, -w, largo * .7, -w * .9, largo, 0)
    ..cubicTo(largo * .7, w * .9, largo * .25, w, 0, 0)
    ..close();
  canvas.drawPath(
    hoja,
    _g(Rect.fromLTRB(0, -w, largo, w), [
      _cla(color, .22),
      color,
      _osc(color, .2),
    ]),
  );
  final nervio = _osc(color, .35);
  canvas.drawLine(
    Offset.zero,
    Offset(largo * .9, 0),
    _trazo(nervio, math.max(.3, largo * .03)),
  );
  if (nervios) {
    final fino = _trazo(
      nervio.withValues(alpha: .6),
      math.max(.2, largo * .015),
    );
    for (final t in const [.3, .5, .7]) {
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(largo * t, 0),
          Offset(largo * (t + .14), s * w * .62),
          fino,
        );
      }
    }
  }
  canvas.drawPath(hoja, _trazo(_osc(color, .45), math.max(.25, largo * .018)));
  canvas.restore();
}

// --- Fondos ---

/// Al aire libre: cielo, un sol suave y unas lomas.
void _fondoFuera(Canvas canvas) {
  const cielo = Rect.fromLTWH(0, 0, 100, 100);
  canvas.drawRect(
    cielo,
    _g(cielo, const [Color(0xFFBFE3FA), Color(0xFFEAF7FF)]),
  );
  const sol = Offset(86, 12);
  canvas.drawCircle(sol, 13, _relleno(const Color(0x33FDE68A)));
  canvas.drawCircle(
    sol,
    6.5,
    _bola(sol, 6.5, const [Color(0xFFFFFBEB), Color(0xFFFDE047)]),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, _suelo)
      ..quadraticBezierTo(22, 56, 46, 64)
      ..quadraticBezierTo(74, 54, 100, 62)
      ..lineTo(100, _suelo)
      ..close(),
    _relleno(const Color(0xFFCDE8B8)),
  );
}

/// Detrás de las cartas: un círculo claro, como una lupa.
void _fondoCarta(Canvas canvas) {
  const todo = Rect.fromLTWH(0, 0, 100, 100);
  canvas.drawRect(todo, _g(todo, const [Color(0xFFE6F4FB), Color(0xFFF1F8EA)]));
  canvas.drawCircle(
    const Offset(50, 50),
    42,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
      ).createShader(Rect.fromCircle(center: const Offset(50, 50), radius: 42)),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(50, 84), width: 54, height: 7),
    _relleno(const Color(0x1F3F2A14)),
  );
}

/// Dentro de casa: una pared clara y la mesa donde está el vaso.
void _fondoDentro(Canvas canvas) {
  const pared = Rect.fromLTWH(0, 0, 100, 92);
  canvas.drawRect(
    pared,
    _g(pared, const [Color(0xFFFFF8EA), Color(0xFFF3E6CC)]),
  );
  // La luz de una ventana que no se ve.
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(34, 0)
      ..lineTo(70, 92)
      ..lineTo(30, 92)
      ..close(),
    _relleno(const Color(0x22FFFFFF)),
  );
  const mesa = Rect.fromLTWH(0, 92, 100, 8);
  canvas.drawRect(mesa, _g(mesa, const [Color(0xFFC49565), Color(0xFF8B5A2B)]));
  canvas.drawLine(
    const Offset(0, 92),
    const Offset(100, 92),
    _trazo(const Color(0xFFE2BC8E), .8),
  );
}

/// La tierra cortada, para ver lo que crece debajo.
void _tierraCortada(Canvas canvas) {
  const tierra = Rect.fromLTWH(0, _suelo, 100, 100 - _suelo);
  canvas.drawRect(
    tierra,
    _g(tierra, const [Color(0xFF9A6B3D), Color(0xFF5E3B1E)]),
  );
  // Capas y granos.
  canvas.drawPath(
    Path()
      ..moveTo(0, 86)
      ..quadraticBezierTo(30, 82, 60, 87)
      ..quadraticBezierTo(80, 90, 100, 85),
    _trazo(const Color(0x335E3B1E), 3),
  );
  final azar = math.Random(7);
  for (var i = 0; i < 26; i++) {
    final p = Offset(
      azar.nextDouble() * 100,
      _suelo + 3 + azar.nextDouble() * 27,
    );
    canvas.drawCircle(
      p,
      .5 + azar.nextDouble() * .9,
      _relleno(i.isEven ? const Color(0x664A2E14) : const Color(0x55D9B38C)),
    );
  }
  for (final (p, r) in const [(Offset(8, 93), 2.6), (Offset(92, 80), 2.0)]) {
    canvas.drawOval(
      Rect.fromCenter(center: p, width: r * 2.4, height: r * 1.6),
      _bola(p, r * 1.4, const [Color(0xFFD6D3D1), Color(0xFF78716C)]),
    );
  }
  // El borde de hierba.
  const borde = Rect.fromLTWH(0, _suelo - 1.5, 100, 4);
  canvas.drawRect(
    borde,
    _g(borde, const [Color(0xFF84CC16), Color(0xFF4D7C0F)]),
  );
  final hierba = _trazo(const Color(0xFF65A30D), .7);
  for (var x = 2.0; x < 100; x += 4.5) {
    canvas.drawLine(
      Offset(x, _suelo - 1),
      Offset(x - .8, _suelo - 3.5 - (x * 7 % 3)),
      hierba,
    );
  }
}

/// Un vaso transparente con tierra: se ven crecer las raíces. [dentro] pinta
/// lo que hay enterrado, recortado por el vaso; [encima], lo que se ve sobre
/// la tierra (el trozo plantado).
void _vaso(Canvas canvas, {VoidCallback? dentro, VoidCallback? encima}) {
  final vaso = Path()
    ..moveTo(22, 46)
    ..lineTo(78, 46)
    ..lineTo(72, 92)
    ..quadraticBezierTo(50, 95, 28, 92)
    ..close();
  final tierra = Path()
    ..moveTo(23.2, 58)
    ..lineTo(76.8, 58)
    ..lineTo(72, 92)
    ..quadraticBezierTo(50, 95, 28, 92)
    ..close();
  // Sombra en la mesa.
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(52, 93.5), width: 58, height: 4.5),
    _relleno(const Color(0x33000000)),
  );
  // La pared de detrás del vaso.
  canvas.drawPath(vaso, _relleno(const Color(0x1A93C5FD)));
  canvas.drawPath(
    tierra,
    _g(const Rect.fromLTWH(22, 58, 56, 37), const [
      Color(0xFF9A6B3D),
      Color(0xFF5E3B1E),
    ]),
  );
  final azar = math.Random(3);
  for (var i = 0; i < 18; i++) {
    final y = 61 + azar.nextDouble() * 30;
    final ancho = 26 - (y - 58) * .12;
    final p = Offset(50 + (azar.nextDouble() - .5) * ancho * 1.8, y);
    canvas.drawCircle(
      p,
      .5 + azar.nextDouble() * .7,
      _relleno(i.isEven ? const Color(0x664A2E14) : const Color(0x55D9B38C)),
    );
  }
  canvas.save();
  canvas.clipPath(vaso);
  dentro?.call();
  canvas.restore();
  // La tierra de arriba, vista un poco desde arriba.
  canvas.drawOval(
    const Rect.fromLTRB(23.2, 55.6, 76.8, 60.4),
    _g(const Rect.fromLTRB(23, 55, 77, 61), const [
      Color(0xFFB08458),
      Color(0xFF8A5E33),
    ]),
  );
  // El borde de atrás de la boca del vaso, antes de lo que asoma.
  canvas.drawArc(
    const Rect.fromLTRB(22, 43.5, 78, 48.5),
    math.pi,
    math.pi,
    false,
    _trazo(const Color(0xAA93C5FD), 1.2),
  );
  encima?.call();
  // El cristal por delante: un velo, el borde, el reborde y los brillos.
  canvas.drawPath(vaso, _relleno(const Color(0x14FFFFFF)));
  canvas.drawPath(vaso, _trazo(const Color(0xFF93C5FD), 1.3));
  canvas.drawArc(
    const Rect.fromLTRB(22, 43.5, 78, 48.5),
    0,
    math.pi,
    false,
    _trazo(const Color(0xFF93C5FD), 1.3),
  );
  canvas.drawLine(
    const Offset(26.5, 51),
    const Offset(30.5, 88),
    _trazo(const Color(0x99FFFFFF), 2),
  );
  canvas.drawLine(
    const Offset(73, 52),
    const Offset(70.5, 74),
    _trazo(const Color(0x66FFFFFF), 1),
  );
}

void _raices(Canvas canvas, double largo) {
  for (final (dx, giro) in const [
    (-7.0, -1.0),
    (-2.0, -.3),
    (3.0, .4),
    (7.0, 1.0),
  ]) {
    final fin = Offset(50 + dx * 2 + giro * 6, 62 + 30 * largo);
    final medio = Offset(50 + dx * 1.2, 62 + 15 * largo);
    final camino = Path()
      ..moveTo(50 + dx * .4, 61)
      ..quadraticBezierTo(medio.dx, medio.dy, fin.dx, fin.dy);
    canvas.drawPath(camino, _trazo(const Color(0xFFD9CDB0), 1.9));
    canvas.drawPath(camino, _trazo(_raiz, 1.1));
    // Raicillas finas a los lados.
    final fina = _trazo(const Color(0xDDF7F1E1), .45);
    for (final t in const [.35, .6, .85]) {
      final p = Offset.lerp(medio, fin, t)!;
      canvas.drawLine(p, p.translate(-2.6 - giro, 2.2), fina);
      canvas.drawLine(p, p.translate(2.6 - giro, 2.4), fina);
    }
  }
}

void _brotecillo(Canvas canvas) {
  _rama(
    canvas,
    const [Offset(50, 54), Offset(49, 42), Offset(50.5, 30)],
    2.4,
    1.6,
    _verdeClaro,
  );
  _hoja(canvas, const Offset(50.5, 31), -.45, 12, _verdeClaro, ancho: .5);
  _hoja(
    canvas,
    const Offset(50.5, 31),
    math.pi + .45,
    12,
    _verdeClaro,
    ancho: .5,
  );
}

/// Unas rayitas de olor sobre un trozo que se pudre.
void _olor(Canvas canvas) {
  final trazo = _trazo(const Color(0xFF9CA3AF), 1.2);
  for (final x in const [40.0, 50.0, 60.0]) {
    final onda = Path()
      ..moveTo(x, 34)
      ..quadraticBezierTo(x + 3, 29, x, 25)
      ..quadraticBezierTo(x - 3, 21, x, 17);
    canvas.drawPath(onda, trazo);
  }
}

// --- La madre entera ---

void _madre(Canvas canvas, String planta) {
  switch (planta) {
    case 'patata':
      // Las patatas cuelgan de tallos bajo tierra.
      for (final (fin, r) in const [
        (Offset(27, 84), 6.5),
        (Offset(72, 87), 7.5),
        (Offset(50, 93), 5.5),
      ]) {
        final camino = Path()
          ..moveTo(50, 72)
          ..quadraticBezierTo((50 + fin.dx) / 2, fin.dy - 10, fin.dx, fin.dy);
        canvas.drawPath(camino, _trazo(const Color(0xFFBFA77F), 1.6));
        canvas.drawPath(camino, _trazo(const Color(0xFFEDE0C4), .8));
        _patata(canvas, fin, r, ojos: true);
      }
      _raicillas(canvas, const Offset(50, 72));
    case 'fresa':
      // El estolón corre por el suelo y forma una hija al final.
      final estolon = Path()
        ..moveTo(44, 69)
        ..quadraticBezierTo(64, 62, 85, 69);
      canvas.drawPath(estolon, _trazo(const Color(0xFF7C2D12), 1.8));
      canvas.drawPath(estolon, _trazo(const Color(0xFFC2410C), 1));
      _plantita(canvas, const Offset(86, 69), 1);
      _raicillas(canvas, const Offset(86, 71), escala: .6);
      _raicillas(canvas, const Offset(38, 72));
    case 'tulipan':
      _bulbo(canvas, const Offset(50, 85), 1);
      // Un bulbo hijo pegado a la madre.
      _bulbo(canvas, const Offset(63, 89), .5);
    case 'geranio':
      _raicillas(canvas, const Offset(50, 72));
  }
  canvas.save();
  canvas.translate(planta == 'fresa' ? 38 : 50, _suelo);
  _adulta(canvas, planta);
  canvas.restore();
}

void _raicillas(Canvas canvas, Offset c, {double escala = 1}) {
  final gruesa = _trazo(const Color(0xFFD9CDB0), 1.3 * escala);
  final fina = _trazo(_raiz, .7 * escala);
  for (final dx in const [-7.0, -3.0, 1.0, 5.0, 8.0]) {
    final fin = c.translate(dx * escala, (10 + dx.abs() * .5) * escala);
    final camino = Path()
      ..moveTo(c.dx, c.dy)
      ..quadraticBezierTo(
        c.dx + dx * .3 * escala,
        c.dy + 6 * escala,
        fin.dx,
        fin.dy,
      );
    canvas.drawPath(camino, gruesa);
    canvas.drawPath(camino, fina);
  }
}

/// La planta adulta con la base en (0, 0), unas 55 unidades de alto.
void _adulta(Canvas canvas, String planta) {
  switch (planta) {
    case 'patata':
      // Una mata: tallo principal y dos ramas con hojas compuestas.
      _rama(
        canvas,
        const [Offset(0, 0), Offset(-1, -14), Offset(0, -30)],
        3,
        1.8,
        _tallo,
      );
      _rama(
        canvas,
        const [Offset(-.5, -10), Offset(-8, -18), Offset(-12, -26)],
        2,
        1.2,
        _tallo,
      );
      _rama(
        canvas,
        const [Offset(0, -14), Offset(7, -21), Offset(11, -28)],
        2,
        1.2,
        _tallo,
      );
      for (final (p, a, l) in const [
        (Offset(-1, -4), -2.75, 18.0),
        (Offset(0, -6), -.35, 18.0),
        (Offset(-10, -22), -2.4, 15.0),
        (Offset(9, -24), -.7, 15.0),
        (Offset(-1, -20), -2.0, 14.0),
        (Offset(0, -24), -1.1, 14.0),
      ]) {
        _hojaCompuesta(canvas, p, a, l);
      }
      for (final p in const [
        Offset(-6, -37),
        Offset(2, -40),
        Offset(8, -35),
        Offset(-1, -33),
      ]) {
        canvas.drawLine(Offset(0, -30), p, _trazo(_tallo, .6));
        _florPatata(canvas, p, 2.8);
      }
    case 'fresa':
      // Una roseta de tréboles con fresas colgando y una flor.
      for (final a in const [-2.6, -2.05, -1.55, -1.05, -.5]) {
        _trebol(canvas, Offset.zero, a, 20);
      }
      for (final (p, e) in const [
        (Offset(-17, -3), 1.0),
        (Offset(15, -2), 1.1),
      ]) {
        final tallito = Path()
          ..moveTo(p.dx * .4, -12)
          ..quadraticBezierTo(p.dx, -12, p.dx, p.dy - 2);
        canvas.drawPath(tallito, _trazo(_tallo, .8));
        _fresa(canvas, p.translate(0, 3), e);
      }
      canvas.drawLine(Offset.zero, const Offset(4, -22), _trazo(_tallo, .8));
      _florFresa(canvas, const Offset(4, -25), 4);
    case 'tulipan':
      _hojaTulipan(canvas, const Offset(-1, 0), -2.05, 32);
      _hojaTulipan(canvas, const Offset(1, 0), -1.1, 30);
      _rama(
        canvas,
        const [Offset(0, 0), Offset(-1, -22), Offset(0, -42)],
        2.4,
        1.8,
        _verde,
      );
      _hojaTulipan(canvas, const Offset(0, -6), -1.75, 24);
      _tulipa(canvas, const Offset(0, -47), 1.1);
    case 'geranio':
      for (final fin in const [
        Offset(-14, -34),
        Offset(0, -44),
        Offset(14, -32),
      ]) {
        _rama(
          canvas,
          [Offset.zero, fin * .5 + const Offset(0, -2), fin],
          2.4,
          1.4,
          _tallo,
        );
        // Los nudos, de donde salen hojas y raíces.
        for (final t in const [.35, .7]) {
          canvas.drawCircle(fin * t, 1.5, _relleno(_osc(_tallo, .3)));
        }
        _ramillete(canvas, fin.translate(0, -5), 1);
      }
      for (final (p, r) in const [
        (Offset(-11, -11), 6.5),
        (Offset(11, -13), 6.5),
        (Offset(-7, -24), 5.5),
        (Offset(8, -25), 5.5),
      ]) {
        canvas.drawLine(Offset(p.dx * .3, p.dy * .6), p, _trazo(_tallo, .7));
        _hojaRedonda(canvas, p, r);
      }
  }
}

// --- Piezas sueltas ---

void _pieza(
  Canvas canvas,
  String planta,
  String trozo,
  Offset c,
  double escala, {
  bool seca = false,
}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  if (seca) {
    // Un trozo que se seca o se pudre: sin color y caído.
    canvas.saveLayer(
      const Rect.fromLTWH(-40, -40, 80, 80),
      Paint()..colorFilter = const ColorFilter.mode(_seco, BlendMode.modulate),
    );
    canvas.rotate(.35);
  }
  switch ('$planta/$trozo') {
    case 'patata/trozo-ojo':
      _trozoPatata(canvas, ojo: true);
    case 'patata/trozo-liso':
      _trozoPatata(canvas, ojo: false);
    case 'patata/hoja':
      _rama(canvas, const [Offset(0, 18), Offset(0, 12)], 1.6, 1.4, _tallo);
      _hojaCompuesta(canvas, const Offset(0, 14), -1.57, 30);
    case 'fresa/estolon':
      final estolon = Path()
        ..moveTo(-22, 2)
        ..quadraticBezierTo(-6, -5, 8, 3);
      canvas.drawPath(estolon, _trazo(const Color(0xFF7C2D12), 2.2));
      canvas.drawPath(estolon, _trazo(const Color(0xFFC2410C), 1.2));
      // El corte del estolón, más claro.
      canvas.drawCircle(
        const Offset(-22, 2),
        1.3,
        _relleno(const Color(0xFFFDE2C4)),
      );
      _plantita(canvas, const Offset(10, 3), 1.2);
      _raicillas(canvas, const Offset(10, 5), escala: .7);
    case 'fresa/fresa':
      _fresa(canvas, Offset.zero, 2.6);
    case 'fresa/flor':
      _rama(
        canvas,
        const [Offset(0, 20), Offset(-1, 8), Offset(0, -2)],
        1.6,
        1.2,
        _tallo,
      );
      _hoja(canvas, const Offset(0, 10), -2.5, 8, _verde, ancho: .45);
      _florFresa(canvas, const Offset(0, -7), 10);
    case 'geranio/flor':
      _rama(
        canvas,
        const [Offset(0, 20), Offset(-1, 8), Offset(0, -2)],
        1.6,
        1.2,
        _tallo,
      );
      _ramillete(canvas, const Offset(0, -9), 2.2);
    case 'tulipan/bulbo':
      _bulbo(canvas, Offset.zero, 2);
    case 'tulipan/petalo':
      final petalo = Path()
        ..moveTo(0, 16)
        ..cubicTo(-13, 6, -11, -12, -4, -16)
        ..quadraticBezierTo(0, -18, 4, -16)
        ..cubicTo(11, -12, 13, 6, 0, 16)
        ..close();
      canvas.drawPath(
        petalo,
        _g(const Rect.fromLTRB(-12, -18, 12, 16), const [
          Color(0xFFF87171),
          Color(0xFFDC2626),
          Color(0xFF9F1239),
        ]),
      );
      final vena = _trazo(const Color(0x55FFE4E6), .6);
      for (final dx in const [-5.0, 0.0, 5.0]) {
        canvas.drawLine(const Offset(0, 14), Offset(dx, -12), vena);
      }
      canvas.drawPath(petalo, _trazo(const Color(0xFF881337), .8));
      // La base, amarilla por dentro.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 12), width: 6, height: 4),
        _relleno(const Color(0xFFFACC15)),
      );
    case 'tulipan/hoja':
      _hojaTulipan(canvas, const Offset(-3, 18), -1.42, 38);
    case 'geranio/esqueje':
      // Un trozo de tallo con nudos y dos hojas, cortado en bisel.
      _rama(
        canvas,
        const [Offset(0, 20), Offset(-.5, 4), Offset(0, -12)],
        3,
        2.4,
        _tallo,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 20.5), width: 3.4, height: 1.4),
        _relleno(const Color(0xFFD9F99D)),
      );
      for (final y in const [13.0, 3.0, -6.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(0, y), width: 4, height: 2.2),
          _relleno(_osc(_tallo, .3)),
        );
      }
      canvas.drawLine(
        const Offset(0, -10),
        const Offset(-7, -14),
        _trazo(_tallo, 1),
      );
      canvas.drawLine(
        const Offset(0, -12),
        const Offset(7, -18),
        _trazo(_tallo, 1),
      );
      _hojaRedonda(canvas, const Offset(-8, -15), 7);
      _hojaRedonda(canvas, const Offset(8, -19), 7);
    case 'geranio/hoja':
      canvas.drawLine(
        const Offset(0, 18),
        const Offset(0, 4),
        _trazo(_tallo, 1.5),
      );
      _hojaRedonda(canvas, const Offset(0, -6), 12);
  }
  if (seca) canvas.restore();
  canvas.restore();
}

void _trozoPatata(Canvas canvas, {required bool ojo}) {
  final trozo = Path()
    ..moveTo(-16, 6)
    ..cubicTo(-18, -8, -4, -14, 8, -10)
    ..cubicTo(18, -6, 18, 8, 6, 12)
    ..cubicTo(-4, 15, -14, 13, -16, 6)
    ..close();
  canvas.drawPath(
    trozo,
    _bola(const Offset(0, 0), 20, const [
      Color(0xFFE0B27A),
      _piel,
      Color(0xFF8E6232),
    ]),
  );
  // Puntitos de la piel.
  for (final p in const [
    Offset(-9, -6),
    Offset(10, -4),
    Offset(12, 4),
    Offset(-12, 0),
  ]) {
    canvas.drawCircle(p, .5, _relleno(const Color(0x887C5A2E)));
  }
  // La cara cortada, más clara y húmeda.
  final corte = Path()
    ..moveTo(-12, 6)
    ..cubicTo(-12, -2, 0, -4, 10, 2)
    ..cubicTo(6, 10, -6, 11, -12, 6)
    ..close();
  canvas.drawPath(
    corte,
    _g(const Rect.fromLTRB(-12, -3, 10, 10), const [
      Color(0xFFFFF6DA),
      _carne,
      Color(0xFFE9CF95),
    ]),
  );
  canvas.drawPath(corte, _trazo(const Color(0x66B8925A), .5));
  canvas.drawLine(
    const Offset(-6, 3),
    const Offset(2, 1.5),
    _trazo(const Color(0xAAFFFFFF), .8),
  );
  canvas.drawPath(trozo, _trazo(_pielOscura, .9));
  if (ojo) {
    const c = Offset(2, -8);
    canvas.drawOval(
      Rect.fromCenter(center: c, width: 5, height: 3.4),
      _relleno(const Color(0xFF6B4A22)),
    );
    // El brote que asoma del ojo.
    final brote = Path()
      ..moveTo(c.dx, c.dy)
      ..quadraticBezierTo(c.dx + 2, c.dy - 6, c.dx + 6, c.dy - 8);
    canvas.drawPath(brote, _trazo(const Color(0xFF7E22CE), 2.4));
    canvas.drawPath(brote, _trazo(const Color(0xFFC084FC), 1));
    final punta = c.translate(6, -8);
    canvas.drawCircle(
      punta,
      1.9,
      _bola(punta, 1.9, const [Color(0xFFD9F99D), _verdeClaro]),
    );
  }
}

void _patata(Canvas canvas, Offset c, double r, {bool ojos = false}) {
  final forma = Rect.fromCenter(center: c, width: r * 2.2, height: r * 1.6);
  canvas.drawOval(
    forma,
    _bola(c, r * 1.3, const [Color(0xFFE0B27A), _piel, Color(0xFF8E6232)]),
  );
  canvas.drawOval(forma, _trazo(_pielOscura, .7));
  for (final d in [Offset(r * .1, -r * .45), Offset(-r * .55, r * .2)]) {
    canvas.drawCircle(c + d, r * .06, _relleno(const Color(0x887C5A2E)));
  }
  if (!ojos) return;
  for (final d in [Offset(-r * .5, -r * .2), Offset(r * .45, r * .25)]) {
    canvas.drawArc(
      Rect.fromCenter(center: c + d, width: r * .4, height: r * .25),
      0,
      math.pi,
      false,
      _trazo(_pielOscura, r * .08),
    );
  }
}

void _hojaCompuesta(Canvas canvas, Offset base, double angulo, double largo) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  canvas.drawLine(
    Offset.zero,
    Offset(largo * .92, 0),
    _trazo(_osc(_tallo, .1), math.max(.6, largo * .045)),
  );
  // Foliolos por parejas, más pequeños hacia la base, y uno en la punta.
  for (final (t, l) in const [(.3, .3), (.55, .36), (.78, .32)]) {
    _hoja(canvas, Offset(largo * t, 0), -1.0, largo * l, _verde, ancho: .48);
    _hoja(canvas, Offset(largo * t, 0), 1.0, largo * l, _verde, ancho: .48);
  }
  _hoja(canvas, Offset(largo * .9, 0), 0, largo * .38, _verde, ancho: .5);
  canvas.restore();
}

void _trebol(Canvas canvas, Offset base, double angulo, double largo) {
  final fin = base + Offset(math.cos(angulo), math.sin(angulo)) * largo;
  final medio = Offset.lerp(base, fin, .5)! + const Offset(0, 1.5);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(medio.dx, medio.dy, fin.dx, fin.dy),
    _trazo(_tallo, 1.1),
  );
  for (final giro in const [-.85, 0.0, .85]) {
    _hojaDentada(canvas, fin, angulo + giro, largo * .45);
  }
}

/// Un foliolo de fresa: ancho y con el borde dentado.
void _hojaDentada(Canvas canvas, Offset base, double angulo, double largo) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final w = largo * .42;
  final hoja = Path()..moveTo(0, 0);
  // Un lado con dientes y el otro igual, de vuelta.
  const dientes = 5;
  for (var i = 1; i <= dientes; i++) {
    final t = i / dientes;
    final x = largo * t;
    final y = -w * math.sin(math.pi * (t * .9 + .05));
    hoja.lineTo(x - largo * .08, y * .82);
    hoja.lineTo(x, y);
  }
  for (var i = dientes; i >= 1; i--) {
    final t = i / dientes;
    final x = largo * t;
    final y = w * math.sin(math.pi * (t * .9 + .05));
    hoja.lineTo(x, y);
    hoja.lineTo(x - largo * .08, y * .82);
  }
  hoja.close();
  canvas.drawPath(
    hoja,
    _g(Rect.fromLTRB(0, -w, largo, w), [
      _cla(_verde, .2),
      _verde,
      _osc(_verde, .2),
    ]),
  );
  final nervio = _trazo(_osc(_verde, .4), .4);
  canvas.drawLine(Offset.zero, Offset(largo * .95, 0), nervio);
  for (final t in const [.35, .6, .82]) {
    for (final s in const [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(largo * t, 0),
        Offset(largo * (t + .12), s * w * .7),
        _trazo(_osc(_verde, .35).withValues(alpha: .6), .25),
      );
    }
  }
  canvas.drawPath(hoja, _trazo(_osc(_verde, .45), .3));
  canvas.restore();
}

/// Una plantita de fresa: tres tréboles pequeños.
void _plantita(Canvas canvas, Offset base, double escala) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.scale(escala);
  for (final a in const [-2.3, -1.57, -.85]) {
    _trebol(canvas, Offset.zero, a, 8);
  }
  canvas.restore();
}

void _fresa(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  final fruto = Path()
    ..moveTo(-4.4, -2)
    ..quadraticBezierTo(0, -4.2, 4.4, -2)
    ..cubicTo(5, 2, 2, 5.5, 0, 6.5)
    ..cubicTo(-2, 5.5, -5, 2, -4.4, -2)
    ..close();
  canvas.drawPath(
    fruto,
    _bola(const Offset(0, 1), 6, const [
      Color(0xFFFF6B6B),
      Color(0xFFDC2626),
      Color(0xFF991B1B),
    ]),
  );
  for (final p in const [
    Offset(-2.4, -.4),
    Offset(0, -1),
    Offset(2.4, -.4),
    Offset(-1.4, 1.8),
    Offset(1.4, 1.8),
    Offset(-2.8, 2.4),
    Offset(2.8, 2.4),
    Offset(0, 3.6),
    Offset(-1, 5),
    Offset(1, 5),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: p, width: .55, height: .8),
      _relleno(const Color(0xFFFDE047)),
    );
  }
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(-2, .2), width: 1.4, height: 2.6),
    _relleno(const Color(0x66FFFFFF)),
  );
  canvas.drawPath(fruto, _trazo(const Color(0xFF7F1D1D), .35));
  // El cáliz: una estrella de hojitas verdes.
  for (final a in const [-2.9, -2.2, -1.57, -.94, -.24]) {
    _hoja(canvas, const Offset(0, -2.8), a, 3.6, _verdeOscuro, ancho: .4);
  }
  canvas.drawCircle(const Offset(0, -3), .7, _relleno(_verdeOscuro));
  canvas.restore();
}

/// La flor de la fresa: cinco pétalos blancos redondos.
void _florFresa(Canvas canvas, Offset c, double r) {
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5 - math.pi / 2;
    final p = c + Offset(math.cos(a), math.sin(a)) * r * .6;
    canvas.drawCircle(
      p,
      r * .48,
      _bola(p, r * .5, const [
        Color(0xFFFFFFFF),
        Color(0xFFF1F5F9),
        Color(0xFFD9DEE5),
      ]),
    );
    canvas.drawCircle(p, r * .48, _trazo(const Color(0xFFCBD5E1), r * .03));
  }
  canvas.drawCircle(
    c,
    r * .36,
    _bola(c, r * .36, const [Color(0xFFFEF08A), Color(0xFFEAB308)]),
  );
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    canvas.drawCircle(
      c + Offset(math.cos(a), math.sin(a)) * r * .3,
      r * .05,
      _relleno(const Color(0xFFCA8A04)),
    );
  }
}

/// La flor de la patata: una estrella blanca con el centro amarillo.
void _florPatata(Canvas canvas, Offset c, double r) {
  final estrella = Path();
  for (var i = 0; i < 10; i++) {
    final a = i * math.pi / 5 - math.pi / 2;
    final d = i.isEven ? r : r * .55;
    final p = c + Offset(math.cos(a), math.sin(a)) * d;
    if (i == 0) {
      estrella.moveTo(p.dx, p.dy);
    } else {
      estrella.lineTo(p.dx, p.dy);
    }
  }
  estrella.close();
  canvas.drawPath(
    estrella,
    _bola(c, r, const [Color(0xFFFFFFFF), Color(0xFFEDE9FE)]),
  );
  canvas.drawPath(estrella, _trazo(const Color(0xFFC4B5FD), .3));
  canvas.drawCircle(c, r * .3, _relleno(const Color(0xFFFACC15)));
}

/// La flor del tulipán: una copa de pétalos rojos.
void _tulipa(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  const caja = Rect.fromLTRB(-8, -10, 8, 7);
  // El pétalo de detrás.
  final detras = Path()
    ..moveTo(-2, 5)
    ..quadraticBezierTo(-3, -6, 0, -10)
    ..quadraticBezierTo(3, -6, 2, 5)
    ..close();
  canvas.drawPath(detras, _relleno(const Color(0xFFB91C1C)));
  // Los dos de los lados.
  for (final s in const [-1.0, 1.0]) {
    final lado = Path()
      ..moveTo(0, 6.5)
      ..cubicTo(s * 9, 5, s * 9, -4, s * 6.5, -8.5)
      ..quadraticBezierTo(s * 3, -5, s * .5, -2)
      ..quadraticBezierTo(s * .5, 3, 0, 6.5)
      ..close();
    canvas.drawPath(
      lado,
      _g(caja, const [Color(0xFFF87171), Color(0xFFDC2626), Color(0xFF9F1239)]),
    );
    canvas.drawPath(lado, _trazo(const Color(0xFF881337), .5));
  }
  // El de delante, con un brillo.
  final delante = Path()
    ..moveTo(0, 7)
    ..cubicTo(-5, 5, -5, -4, 0, -8)
    ..cubicTo(5, -4, 5, 5, 0, 7)
    ..close();
  canvas.drawPath(
    delante,
    _g(caja, const [Color(0xFFFCA5A5), Color(0xFFEF4444), Color(0xFFB91C1C)]),
  );
  canvas.drawPath(delante, _trazo(const Color(0xFF881337), .5));
  canvas.drawLine(
    const Offset(-1.6, -3.5),
    const Offset(-1.8, 2.5),
    _trazo(const Color(0x88FFFFFF), .9),
  );
  canvas.restore();
}

/// Una hoja de tulipán: larga, ancha y un poco azulada.
void _hojaTulipan(Canvas canvas, Offset base, double angulo, double largo) {
  _hoja(
    canvas,
    base,
    angulo,
    largo,
    const Color(0xFF3F9E6A),
    ancho: .2,
    nervios: false,
  );
}

void _bulbo(Canvas canvas, Offset c, double escala) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(escala);
  _raicillas(canvas, const Offset(0, 7.5), escala: .8);
  // El platillo de la base, de donde salen las raíces.
  canvas.drawOval(
    const Rect.fromLTRB(-6, 5.5, 6, 9),
    _relleno(const Color(0xFF9A6B3A)),
  );
  final bulbo = Path()
    ..moveTo(0, -12)
    ..quadraticBezierTo(2, -6, 8, -2)
    ..quadraticBezierTo(12, 6, 0, 8)
    ..quadraticBezierTo(-12, 6, -8, -2)
    ..quadraticBezierTo(-2, -6, 0, -12)
    ..close();
  canvas.drawPath(
    bulbo,
    _bola(const Offset(0, -1), 12, const [
      Color(0xFFF1CFA0),
      Color(0xFFD6A46C),
      Color(0xFF9A6B3A),
    ]),
  );
  // Las capas, como en una cebolla, y la túnica seca.
  final capa = _trazo(const Color(0xAA8B5A2B), .7);
  canvas.drawPath(
    Path()
      ..moveTo(0, -11)
      ..quadraticBezierTo(-6, -2, -3, 7.5),
    capa,
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, -11)
      ..quadraticBezierTo(6, -2, 3, 7.5),
    capa,
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, -11)
      ..quadraticBezierTo(-1, -2, 0, 8),
    _trazo(const Color(0x668B5A2B), .5),
  );
  canvas.drawLine(
    const Offset(-5, -3),
    const Offset(-6, 3),
    _trazo(const Color(0x88FFFFFF), 1),
  );
  canvas.drawPath(bulbo, _trazo(const Color(0xFF6B4423), .9));
  // La punta seca.
  canvas.drawLine(
    const Offset(0, -12),
    const Offset(.8, -15),
    _trazo(const Color(0xFF8B6B45), 1),
  );
  canvas.restore();
}

/// Un ramillete de geranio: florecitas de cinco pétalos.
void _ramillete(Canvas canvas, Offset c, double escala) {
  for (final d in const [
    Offset(0, -4),
    Offset(-3.4, -2),
    Offset(3.4, -2),
    Offset(-2.6, 2.2),
    Offset(2.6, 2.2),
    Offset(0, 0),
  ]) {
    final p = c + d * escala;
    final r = 1.9 * escala;
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 - math.pi / 2;
      final q = p + Offset(math.cos(a), math.sin(a)) * r * .55;
      canvas.drawCircle(
        q,
        r * .5,
        _bola(q, r * .55, const [
          Color(0xFFFB7185),
          Color(0xFFE11D48),
          Color(0xFFBE123C),
        ]),
      );
    }
    canvas.drawCircle(p, r * .2, _relleno(const Color(0xFFFDE68A)));
  }
}

/// Una hoja de geranio: redonda, con el borde ondulado y una banda oscura.
void _hojaRedonda(Canvas canvas, Offset c, double r) {
  final hoja = Path();
  const lobulos = 9;
  for (var i = 0; i <= lobulos; i++) {
    final a = i * 2 * math.pi / lobulos;
    final p = c + Offset(math.cos(a), math.sin(a)) * r;
    if (i == 0) {
      hoja.moveTo(p.dx, p.dy);
    } else {
      final medio = a - math.pi / lobulos;
      final q = c + Offset(math.cos(medio), math.sin(medio)) * r * 1.12;
      hoja.quadraticBezierTo(q.dx, q.dy, p.dx, p.dy);
    }
  }
  hoja.close();
  canvas.drawPath(
    hoja,
    _bola(c, r * 1.1, [_cla(_verde, .2), _verde, _osc(_verde, .15)]),
  );
  // La banda en forma de herradura, típica del geranio.
  canvas.drawCircle(c, r * .58, _trazo(const Color(0x667C2D12), r * .16));
  final nervio = _trazo(_osc(_verde, .35).withValues(alpha: .7), r * .05);
  for (var i = 0; i < 7; i++) {
    final a = i * 2 * math.pi / 7 + .3;
    canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r * .85, nervio);
  }
  canvas.drawPath(hoja, _trazo(_osc(_verde, .45), r * .05));
}
