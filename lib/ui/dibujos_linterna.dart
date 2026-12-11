import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/ui/dibujos_brazo.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Los dibujos y las formas táctiles de «Explora el cuerpo» comparten
// un lienzo de 300 × 400 puntos. Los WebP conservan el encuadre completo
// de ese lienzo; el catálogo usa x / 300, y / 400 y r / 300.
//
// El niño de Fácil y el de la radiografía de Medio son el mismo cuerpo, con
// las articulaciones en el mismo sitio: por eso los huesos caen dentro de la
// piel cuando se mira con el escáner.

/// Escenas que sabe dibujar [EscenaLinternaPintor].
const dibujosLinterna = {
  'nino',
  'mano',
  'pie',
  'esqueleto',
  'celula-animal',
  'celula-vegetal',
  'organizacion',
  'brazo',
};

/// Escenas que se miran con el escáner de rayos X: por fuera se ve el niño y
/// por dentro, los huesos.
const escenasRayosLinterna = {'esqueleto'};

const _ancho = 300.0;
const _alto = _ancho * aspectoEscenaLinterna;

const _piel = Color(0xFFF2C29B);
const _pielSombra = Color(0xFFD9A07A);
const _contornoPiel = Color(0xFFB57E58);
const _camiseta = Color(0xFF3B82F6);
const _pantalon = Color(0xFF1E3A8A);
const _pelo = Color(0xFF5B3A22);
const _zapatilla = Color(0xFFEF4444);
const _hueso = Color(0xFFF4F8FF);
const _bordeHueso = Color(0xFF8DB2DA);
const _hueco = Color(0xFF0E2A4D);
const _siluetaRayos = Color(0xFF1B4677);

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
        colors: [_claro(base, .3), base, _oscuro(base)],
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

/// Junta formas sin calcular la unión: sirve para tocar y para recortar.
Path _juntar(List<Path> partes) {
  final p = Path();
  for (final parte in partes) {
    p.addPath(parte, Offset.zero);
  }
  return p;
}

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

void _sombra(Canvas canvas, Offset c, double an, double al) => canvas.drawOval(
  Rect.fromCenter(center: c, width: an, height: al),
  _relleno(const Color(0x26000000)),
);

/// El mismo punto en el otro lado del cuerpo.
Offset _m(Offset p) => Offset(_ancho - p.dx, p.dy);

// --- El cuerpo de frente (lado izquierdo del dibujo; el otro, en espejo) ---

const _cabeza = Offset(150, 68);
const _hombro = Offset(112, 138);
const _codo = Offset(92, 198);
const _muneca = Offset(76, 252);
const _cadera = Offset(132, 262);
const _rodilla = Offset(130, 320);
const _tobillo = Offset(128, 366);
const _pie = Offset(121, 381);

/// Hacia dónde apunta el antebrazo (de 0 a 1 de largo).
const _haciaMano = Offset(-.284, .959);

/// El centro de la mano.
const _mano = Offset(71.5, 267.3);

/// Original de las escenas WebP y respaldo si no puede cargar la imagen.
/// En la radiografía, [dentro] elige entre los huesos y el niño por fuera.
class EscenaLinternaPintor extends CustomPainter {
  const EscenaLinternaPintor(this.dibujo, {this.dentro = false});

  final String dibujo;
  final bool dentro;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _ancho, size.height / _alto);
    canvas.clipRect(const Rect.fromLTWH(0, 0, _ancho, _alto));
    switch (dibujo) {
      case 'nino':
        _cuarto(canvas);
        _ninoFuera(canvas);
      case 'mano':
        _cuarto(canvas, cerca: true);
        _manoGrande(canvas);
      case 'pie':
        _pieGrande(canvas);
      case 'esqueleto':
        if (dentro) {
          _rayos(canvas);
        } else {
          _consulta(canvas);
          _ninoFuera(canvas);
        }
      case 'celula-animal':
        _portaobjetos(canvas);
        _celulaAnimal(canvas);
      case 'celula-vegetal':
        _portaobjetos(canvas);
        _celulaVegetal(canvas);
      case 'organizacion':
        _portaobjetos(canvas);
        _organizacion(canvas);
      case 'brazo':
        const PintorBrazo(codo: 0).paint(canvas, const Size(_ancho, _alto));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(EscenaLinternaPintor old) =>
      old.dibujo != dibujo || old.dentro != dentro;
}

/// La misma ilustración calibrada sirve para el tablero y para el visor.
class IlustracionLinterna extends StatelessWidget {
  const IlustracionLinterna({
    required this.dibujo,
    this.dentro = false,
    this.encontrados = const {},
    super.key,
  });

  final String dibujo;
  final bool dentro;
  final Set<String> encontrados;

  @override
  Widget build(BuildContext context) {
    final rayos = escenasRayosLinterna.contains(dibujo);
    final imagen = _imagen(rayos ? (dentro ? 'rayos' : 'consulta') : dibujo);
    if (!rayos || dentro || encontrados.isEmpty) return imagen;

    final ventana = _VentanaRayos(
      _juntar([
        for (final id in encontrados) ?formaObjetivoLinterna(dibujo, id),
      ]),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        imagen,
        ClipPath(clipper: ventana, child: _imagen('rayos')),
        CustomPaint(painter: _BordeVentanaRayos(ventana)),
      ],
    );
  }

  Widget _imagen(String id) => IlustracionEstatica.pintada(
    grupo: 'cuerpo',
    id: 'linterna-$id',
    ajuste: BoxFit.fill,
    pintor: EscenaLinternaPintor(dibujo, dentro: id == 'rayos'),
  );
}

class _VentanaRayos extends CustomClipper<Path> {
  const _VentanaRayos(this.forma);

  final Path forma;

  @override
  Path getClip(Size size) => forma.transform(
    Matrix4.diagonal3Values(
      size.width / _ancho,
      size.height / _alto,
      1,
    ).storage,
  );

  @override
  bool shouldReclip(_VentanaRayos oldClipper) => forma != oldClipper.forma;
}

class _BordeVentanaRayos extends CustomPainter {
  const _BordeVentanaRayos(this.ventana);

  final _VentanaRayos ventana;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      ventana.getClip(size),
      _trazo(const Color(0xFF22D3EE), 2.2 * size.width / _ancho),
    );
  }

  @override
  bool shouldRepaint(_BordeVentanaRayos oldDelegate) =>
      ventana.shouldReclip(oldDelegate.ventana);
}

// --- Fondos ---

void _cuarto(Canvas canvas, {bool cerca = false}) {
  const suelo = 352.0;
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _ancho, _alto),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF7E8), Color(0xFFFBE7CB)],
      ).createShader(const Rect.fromLTWH(0, 0, _ancho, _alto)),
  );
  // Papel pintado de rayas suaves.
  for (var x = 14.0; x < _ancho; x += 34) {
    canvas.drawRect(
      Rect.fromLTWH(x, 0, 12, cerca ? _alto : suelo),
      _relleno(const Color(0x40F5D9B0)),
    );
  }
  if (cerca) return;
  // Una ventana con el cielo.
  final marco = _caja(222, 26, 286, 112, 6);
  _pintar(
    canvas,
    marco,
    const Color(0xFFFFFFFF),
    grosor: 1.6,
    borde: const Color(0xFFD6C3A5),
  );
  canvas.drawRRect(
    RRect.fromLTRBR(228, 32, 280, 106, const Radius.circular(3)),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF93C5FD), Color(0xFFDBEAFE)],
      ).createShader(const Rect.fromLTRB(228, 32, 280, 106)),
  );
  _pintar(canvas, _ovalo(const Offset(248, 58), 26, 12), Colors.white);
  final barra = _trazo(Colors.white, 4);
  canvas.drawLine(const Offset(254, 32), const Offset(254, 106), barra);
  canvas.drawLine(const Offset(228, 69), const Offset(280, 69), barra);
  // Rodapié y suelo de madera.
  canvas.drawRect(
    const Rect.fromLTRB(0, suelo - 6, _ancho, suelo),
    _relleno(const Color(0xFFEAD5B4)),
  );
  canvas.drawRect(
    const Rect.fromLTRB(0, suelo, _ancho, _alto),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFDDBB8E), Color(0xFFC99F6E)],
      ).createShader(const Rect.fromLTRB(0, suelo, _ancho, _alto)),
  );
  final tabla = _trazo(const Color(0x33764B23), 1.2);
  for (final y in [366.0, 382.0]) {
    canvas.drawLine(Offset(0, y), Offset(_ancho, y), tabla);
  }
  for (final (x, y) in const [(60.0, 352.0), (200.0, 366.0), (110.0, 382.0)]) {
    canvas.drawLine(Offset(x, y), Offset(x, y + 16), tabla);
  }
}

/// La sala de rayos X: una placa grande detrás del niño.
void _consulta(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _ancho, _alto),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE7F5F2), Color(0xFFD3ECE7)],
      ).createShader(const Rect.fromLTWH(0, 0, _ancho, _alto)),
  );
  canvas.drawRect(
    const Rect.fromLTRB(0, 356, _ancho, _alto),
    _relleno(const Color(0xFFB8C7D6)),
  );
  // La placa, con su soporte.
  final placa = _caja(52, 10, 248, 364, 16);
  _pintar(
    canvas,
    placa,
    const Color(0xFFDCE6F2),
    grosor: 3,
    borde: const Color(0xFF94A3B8),
  );
  canvas.drawRRect(
    RRect.fromLTRBR(64, 22, 236, 352, const Radius.circular(10)),
    _trazo(const Color(0xFFB6C6D8), 1.5),
  );
  _pintar(canvas, _caja(40, 362, 260, 374, 5), const Color(0xFF94A3B8));
}

// --- El niño por fuera ---

void _ninoFuera(Canvas canvas) {
  _sombra(canvas, const Offset(150, 388), 150, 12);
  // Piernas, calcetines y zapatillas.
  for (final derecha in [false, true]) {
    Offset p(Offset o) => derecha ? _m(o) : o;
    final fuera = derecha ? 1.0 : -1.0;
    final pierna = _unir([
      _capsula(p(_cadera), p(_rodilla), 26),
      _capsula(p(_rodilla), p(_tobillo), 22),
    ]);
    _pintar(canvas, pierna, _piel, grosor: 1.6, borde: _contornoPiel);
    // La rodilla, con un pliegue suave.
    canvas.drawArc(
      Rect.fromCenter(
        center: p(_rodilla) + const Offset(0, 3),
        width: 13,
        height: 7,
      ),
      .35,
      math.pi - .7,
      false,
      _trazo(_pielSombra, 1.4),
    );
    _pintar(
      canvas,
      _capsula(p(_tobillo) - const Offset(0, 12), p(_tobillo), 21),
      Colors.white,
      grosor: 1.2,
      borde: const Color(0xFFCBD5E1),
    );
    final pie = p(_pie);
    final zapatilla = _unir([
      _ovalo(pie + Offset(fuera * 4, 1), 40, 17),
      _ovalo(pie + Offset(-fuera * 3, -5), 24, 15),
    ]);
    _pintar(canvas, zapatilla, _zapatilla, grosor: 1.5);
    canvas.drawLine(
      pie + const Offset(-17, 7.5),
      pie + const Offset(17, 7.5),
      _trazo(Colors.white, 2.6),
    );
    final cordon = _trazo(Colors.white, 1.4);
    for (final k in [-1.0, 3.0]) {
      canvas.drawLine(
        pie + Offset(fuera * k - 3, -5),
        pie + Offset(fuera * k + 3, -4),
        cordon,
      );
    }
  }
  // Pantalón corto.
  final pantalon = Path()
    ..moveTo(108, 228)
    ..lineTo(192, 228)
    ..lineTo(196, 290)
    ..quadraticBezierTo(175, 295, 153, 293)
    ..lineTo(150, 270)
    ..lineTo(147, 293)
    ..quadraticBezierTo(125, 295, 104, 290)
    ..close();
  _pintar(canvas, pantalon, _pantalon, grosor: 1.6);
  canvas.drawLine(
    const Offset(109, 238),
    const Offset(191, 238),
    _trazo(_claro(_pantalon, .2), 1.4),
  );
  // Brazos y manos (las mangas se ponen luego, encima de la camiseta).
  for (final derecha in [false, true]) {
    Offset p(Offset o) => derecha ? _m(o) : o;
    final brazo = _unir([
      _capsula(p(_hombro), p(_codo), 22),
      _capsula(p(_codo), p(_muneca), 19),
    ]);
    _pintar(canvas, brazo, _piel, grosor: 1.6, borde: _contornoPiel);
    canvas.drawArc(
      Rect.fromCenter(center: p(_codo), width: 10, height: 6),
      derecha ? .4 : 2.2,
      1.4,
      false,
      _trazo(_pielSombra, 1.3),
    );
    _manoFuera(canvas, derecha);
  }
  // Cuello y camiseta.
  _pintar(
    canvas,
    _capsula(const Offset(150, 96), const Offset(150, 128), 26),
    _piel,
    grosor: 1.4,
    borde: _contornoPiel,
  );
  final camiseta = _caja(106, 122, 194, 244, 22);
  _pintar(canvas, camiseta, _camiseta, grosor: 1.8);
  // El cuello de la camiseta.
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(150, 121), width: 30, height: 16),
    0,
    math.pi,
    true,
    _relleno(_piel),
  );
  canvas.drawArc(
    Rect.fromCenter(center: const Offset(150, 121), width: 30, height: 16),
    0,
    math.pi,
    false,
    _trazo(_oscuro(_camiseta, .3), 3),
  );
  // Una hoja estampada.
  final hoja = Path()
    ..moveTo(160, 186)
    ..quadraticBezierTo(162, 166, 180, 162)
    ..quadraticBezierTo(180, 182, 160, 186)
    ..close();
  _pintar(canvas, hoja, const Color(0xFF4ADE80), grosor: 1.2);
  canvas.drawLine(
    const Offset(160, 186),
    const Offset(174, 168),
    _trazo(const Color(0xFF15803D), 1.2),
  );
  // Mangas.
  for (final derecha in [false, true]) {
    Offset p(Offset o) => derecha ? _m(o) : o;
    final manga = _capsula(
      p(_hombro + const Offset(1, -2)),
      p(Offset.lerp(_hombro, _codo, .42)!),
      30,
    );
    _pintar(canvas, manga, _camiseta, grosor: 1.8);
  }
  _cabezaFrente(canvas);
}

/// La mano, con el pulgar hacia el cuerpo.
void _manoFuera(Canvas canvas, bool derecha) {
  final c = derecha ? _m(_mano) : _mano;
  final d = derecha ? Offset(-_haciaMano.dx, _haciaMano.dy) : _haciaMano;
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(math.atan2(d.dy, d.dx) - math.pi / 2);
  final s = derecha ? -1.0 : 1.0;
  final mano = _unir([
    _caja(-9, -12, 9, 14, 8),
    _capsula(Offset(7 * s, -7), Offset(12 * s, 3), 7),
  ]);
  _pintar(canvas, mano, _piel, grosor: 1.5, borde: _contornoPiel);
  for (final x in [-4.5, 0.0, 4.5]) {
    canvas.drawLine(Offset(x, 6), Offset(x, 12.5), _trazo(_pielSombra, 1.2));
  }
  canvas.restore();
}

void _cabezaFrente(Canvas canvas) {
  const c = _cabeza;
  // Orejas.
  for (final dx in [-1.0, 1.0]) {
    final oreja = c + Offset(dx * 37, 6);
    _pintar(
      canvas,
      _ovalo(oreja, 14, 20),
      _piel,
      grosor: 1.4,
      borde: _contornoPiel,
    );
    canvas.drawArc(
      Rect.fromCenter(center: oreja, width: 7, height: 11),
      dx < 0 ? math.pi / 2 : -math.pi / 2,
      math.pi,
      false,
      _trazo(_pielSombra, 1.4),
    );
  }
  _pintar(
    canvas,
    _ovalo(c + const Offset(0, 2), 74, 84),
    _piel,
    grosor: 1.6,
    borde: _contornoPiel,
  );
  // Pelo con flequillo.
  final pelo = Path()
    ..moveTo(c.dx - 38, c.dy + 4)
    ..cubicTo(c.dx - 46, c.dy - 40, c.dx - 18, c.dy - 50, c.dx, c.dy - 48)
    ..cubicTo(c.dx + 22, c.dy - 50, c.dx + 46, c.dy - 40, c.dx + 38, c.dy + 4)
    ..quadraticBezierTo(c.dx + 35, c.dy - 12, c.dx + 27, c.dy - 19)
    ..quadraticBezierTo(c.dx + 14, c.dy - 13, c.dx + 4, c.dy - 22)
    ..quadraticBezierTo(c.dx - 10, c.dy - 12, c.dx - 26, c.dy - 20)
    ..quadraticBezierTo(c.dx - 34, c.dy - 13, c.dx - 38, c.dy + 4)
    ..close();
  _pintar(canvas, pelo, _pelo, grosor: 1.4);
  // Cejas, ojos, nariz, boca y mofletes.
  final ceja = _trazo(_pelo, 2.6);
  for (final dx in [-1.0, 1.0]) {
    canvas.drawLine(c + Offset(dx * 9, -6), c + Offset(dx * 19, -7), ceja);
    canvas.drawOval(
      Rect.fromCenter(center: c + Offset(dx * 14, 4), width: 6.5, height: 8.5),
      _relleno(const Color(0xFF2B1D14)),
    );
    canvas.drawCircle(
      c + Offset(dx * 21, 18),
      6,
      _relleno(const Color(0x33F43F5E)),
    );
  }
  canvas.drawArc(
    Rect.fromCenter(center: c + const Offset(0, 12), width: 8, height: 7),
    .2,
    math.pi - .4,
    false,
    _trazo(_pielSombra, 1.8),
  );
  canvas.drawArc(
    Rect.fromCenter(center: c + const Offset(0, 23), width: 18, height: 11),
    .25,
    math.pi - .5,
    false,
    _trazo(const Color(0xFF9A3412), 2.4),
  );
}

// --- La mano por la palma ---

/// Los cuatro dedos de la mano derecha vista por la palma (el pulgar va
/// aparte, a la izquierda): base, giro desde arriba, largo y grosor.
const _dedosMano = [
  (Offset(110, 200), -.12, 100.0, 36.0),
  (Offset(148, 192), -.02, 112.0, 37.0),
  (Offset(186, 198), .08, 104.0, 35.0),
  (Offset(218, 214), .2, 82.0, 30.0),
];
const _basePulgar = Offset(96, 300);
const _puntaPulgar = Offset(40, 222);

Offset _haciaDedo(double giro) => Offset(math.sin(giro), -math.cos(giro));

/// Dónde se dobla cada dedo: dos pliegues en cada uno.
List<Offset> get _pliegues => [
  for (final (base, giro, largo, _) in _dedosMano)
    for (final t in [.42, .7]) base + _haciaDedo(giro) * (largo * t),
];

/// La yema de cada dedo, donde están las huellas.
List<Offset> get _yemas => [
  for (final (base, giro, largo, _) in _dedosMano)
    base + _haciaDedo(giro) * (largo - 12),
];

Path get _palma => _caja(86, 190, 234, 342, 48);

void _manoGrande(Canvas canvas) {
  // El antebrazo con la manga, abajo.
  _pintar(
    canvas,
    _capsula(const Offset(156, 340), const Offset(160, 440), 96),
    _piel,
    grosor: 2,
    borde: _contornoPiel,
  );
  _pintar(canvas, _caja(96, 376, 226, 440, 14), _camiseta, grosor: 2);
  // La palma y, encima, el pulgar y los dedos, que nacen de ella.
  _pintar(canvas, _palma, _piel, grosor: 2, borde: _contornoPiel);
  _pintar(
    canvas,
    _capsula(_basePulgar, _puntaPulgar, 40),
    _piel,
    grosor: 2,
    borde: _contornoPiel,
  );
  for (final (base, giro, largo, grosor) in _dedosMano) {
    _pintar(
      canvas,
      _capsula(
        base + _haciaDedo(giro) * 4,
        base + _haciaDedo(giro) * largo,
        grosor,
      ),
      _piel,
      grosor: 2,
      borde: _contornoPiel,
    );
  }
  // Las yemas, un poco más claras.
  for (final yema in _yemas) {
    canvas.drawCircle(yema, 9, _relleno(const Color(0x33FFFFFF)));
  }
  canvas.drawCircle(
    Offset.lerp(_basePulgar, _puntaPulgar, .86)!,
    10,
    _relleno(const Color(0x33FFFFFF)),
  );
  // Los pliegues de los dedos y del pulgar.
  final pliegue = _trazo(_pielSombra, 2.2);
  var i = 0;
  for (final (_, giro, _, grosor) in _dedosMano) {
    final n = Offset(math.cos(giro), math.sin(giro)) * (grosor * .32);
    for (final p in _pliegues.sublist(i * 2, i * 2 + 2)) {
      canvas.drawLine(p - n, p + n, pliegue);
    }
    i++;
  }
  final ejePulgar = _puntaPulgar - _basePulgar;
  final nPulgar = Offset(-ejePulgar.dy, ejePulgar.dx) / ejePulgar.distance * 11;
  final mitad = Offset.lerp(_basePulgar, _puntaPulgar, .55)!;
  canvas.drawLine(mitad - nPulgar, mitad + nPulgar, pliegue);
  // Las líneas de la palma y el pliegue de la muñeca.
  final linea = _trazo(_pielSombra, 2);
  for (final (a, c, b) in const [
    (Offset(104, 236), Offset(150, 222), Offset(214, 240)),
    (Offset(100, 258), Offset(140, 262), Offset(186, 282)),
    (Offset(118, 236), Offset(104, 280), Offset(128, 328)),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy),
      linea,
    );
  }
  canvas.drawLine(
    const Offset(122, 350),
    const Offset(192, 350),
    _trazo(_pielSombra, 1.6),
  );
}

// --- El pie de lado ---

Path get _pieLado => Path()
  ..moveTo(86, 236)
  ..cubicTo(70, 270, 40, 300, 46, 330)
  ..cubicTo(50, 352, 80, 356, 100, 352)
  ..cubicTo(130, 330, 180, 330, 206, 350)
  ..cubicTo(230, 356, 270, 354, 282, 340)
  ..cubicTo(292, 326, 284, 308, 268, 306)
  ..cubicTo(230, 300, 190, 270, 160, 236)
  ..close();

void _pieGrande(Canvas canvas) {
  const suelo = 354.0;
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _ancho, _alto),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF7E8), Color(0xFFFBE7CB)],
      ).createShader(const Rect.fromLTWH(0, 0, _ancho, _alto)),
  );
  canvas.drawRect(
    const Rect.fromLTRB(0, suelo, _ancho, _alto),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFDDBB8E), Color(0xFFC99F6E)],
      ).createShader(const Rect.fromLTRB(0, suelo, _ancho, _alto)),
  );
  canvas.drawLine(
    const Offset(0, suelo),
    const Offset(_ancho, suelo),
    _trazo(const Color(0x55764B23), 1.5),
  );
  // Sombras donde el pie apoya: el talón y la parte de delante, no el arco.
  _sombra(canvas, const Offset(80, suelo + 2), 70, 8);
  _sombra(canvas, const Offset(246, suelo + 2), 80, 8);
  // La pierna, con el pantalón corto arriba.
  final pierna = Path()
    ..moveTo(74, -20)
    ..cubicTo(70, 80, 84, 180, 88, 250)
    ..lineTo(158, 246)
    ..cubicTo(156, 180, 168, 80, 166, -20)
    ..close();
  _pintar(canvas, pierna, _piel, grosor: 2, borde: _contornoPiel);
  _pintar(canvas, _caja(62, -20, 178, 64, 12), _pantalon, grosor: 2);
  _pintar(canvas, _pieLado, _piel, grosor: 2, borde: _contornoPiel);
  // El hueso del tobillo, que se nota bajo la piel.
  _pintar(canvas, _circ(const Offset(128, 250), 13), _piel);
  canvas.drawArc(
    Rect.fromCircle(center: const Offset(128, 250), radius: 13),
    .3,
    2.4,
    false,
    _trazo(_pielSombra, 1.6),
  );
  // El dedo gordo y su uña.
  _pintar(
    canvas,
    _ovalo(const Offset(264, 326), 40, 30),
    _piel,
    grosor: 2,
    borde: _contornoPiel,
  );
  canvas.save();
  canvas.translate(275, 313);
  canvas.rotate(.25);
  _pintar(
    canvas,
    _caja(-9, -5, 9, 5, 4),
    const Color(0xFFFBE2DC),
    grosor: 1.4,
    borde: _contornoPiel,
  );
  canvas.restore();
  // Pliegues del tobillo y de la planta.
  final pliegue = _trazo(_pielSombra, 1.8);
  canvas.drawPath(
    Path()
      ..moveTo(112, 272)
      ..quadraticBezierTo(126, 280, 146, 274),
    pliegue,
  );
  canvas.drawPath(
    Path()
      ..moveTo(212, 344)
      ..quadraticBezierTo(222, 336, 236, 338),
    pliegue,
  );
}

// --- La radiografía ---

/// El cuerpo en rayos X, con los huesos.
void _rayos(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _ancho, _alto),
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -.15),
        radius: .9,
        colors: [Color(0xFF15406E), Color(0xFF0B2545), Color(0xFF061A33)],
      ).createShader(const Rect.fromLTWH(0, 0, _ancho, _alto)),
  );
  _siluetaCuerpo(canvas);
  _esqueleto(canvas);
}

/// La piel en la radiografía: una sombra azul con la forma del niño.
void _siluetaCuerpo(Canvas canvas) {
  final carne = _relleno(_siluetaRayos);
  canvas.drawPath(_ovalo(_cabeza + const Offset(0, -4), 82, 96), carne);
  canvas.drawPath(
    _capsula(const Offset(150, 96), const Offset(150, 128), 28),
    carne,
  );
  canvas.drawPath(_caja(104, 122, 196, 280, 24), carne);
  for (final derecha in [false, true]) {
    Offset p(Offset o) => derecha ? _m(o) : o;
    canvas.drawPath(_capsula(p(_hombro), p(_codo), 24), carne);
    canvas.drawPath(_capsula(p(_codo), p(_muneca), 21), carne);
    canvas.drawPath(_circ(p(_mano), 15), carne);
    canvas.drawPath(_capsula(p(_cadera), p(_rodilla), 30), carne);
    canvas.drawPath(_capsula(p(_rodilla), p(_tobillo), 25), carne);
    canvas.drawPath(_ovalo(p(_pie), 36, 16), carne);
  }
}

void _pintarHueso(Canvas canvas, Path p, {double alfa = 1}) {
  final r = p.getBounds();
  if (r.isEmpty) return;
  canvas.drawPath(
    p,
    Paint()
      ..color = Color.fromRGBO(147, 197, 253, .35 * alfa)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  canvas.drawPath(
    p,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _hueso.withValues(alpha: alfa),
          const Color(0xFFC9DCF2).withValues(alpha: alfa),
        ],
      ).createShader(r),
  );
  canvas.drawPath(p, _trazo(_bordeHueso.withValues(alpha: alfa), 1));
}

void _huesoTrazo(Canvas canvas, Path p, double grosor, {double alfa = 1}) {
  canvas.drawPath(p, _trazo(_bordeHueso.withValues(alpha: alfa), grosor + 2));
  canvas.drawPath(p, _trazo(_hueso.withValues(alpha: alfa), grosor));
}

void _esqueleto(Canvas canvas) {
  // Omóplatos, detrás de las costillas.
  for (final derecha in [false, true]) {
    Offset p(Offset o) => derecha ? _m(o) : o;
    final omoplato = Path()
      ..moveTo(p(const Offset(118, 136)).dx, 136)
      ..lineTo(p(const Offset(138, 140)).dx, 140)
      ..lineTo(p(const Offset(126, 182)).dx, 182)
      ..close();
    _pintarHueso(canvas, omoplato, alfa: .75);
  }
  // Vértebras del cuello y de la espalda (estas, detrás del esternón).
  for (final y in [112.0, 119.0, 126.0]) {
    _pintarHueso(canvas, _caja(144, y - 3, 156, y + 3, 2));
  }
  for (var y = 133.0; y <= 205; y += 8) {
    _pintarHueso(canvas, _caja(144, y - 3, 156, y + 3, 2), alfa: .55);
  }
  // Costillas: salen de la columna, rodean el pecho y vuelven al esternón.
  for (var i = 0; i < 7; i++) {
    final y = 136.0 + i * 11.5;
    final w = 24 + 16 * math.sin(math.min(1.0, (i + 1) / 5) * math.pi / 2);
    final flotante = i >= 5;
    for (final s in [-1.0, 1.0]) {
      final costilla = Path()
        ..moveTo(150 + s * 7, y)
        ..cubicTo(
          150 + s * w * .8,
          y - 7,
          150 + s * (w + 3),
          y + 1,
          150 + s * w,
          y + 12,
        );
      if (flotante) {
        costilla.quadraticBezierTo(
          150 + s * (w - 3),
          y + 18,
          150 + s * (w - 8),
          y + 20,
        );
      } else {
        costilla.cubicTo(
          150 + s * (w - 3),
          y + 20,
          150 + s * w * .55,
          y + 22,
          150 + s * 7,
          y + 14 + i * 2.5,
        );
      }
      _huesoTrazo(canvas, costilla, 2.6);
    }
  }
  // Esternón.
  _pintarHueso(
    canvas,
    _unir([
      _caja(145, 131, 155, 196, 4),
      Path()
        ..moveTo(146, 194)
        ..lineTo(154, 194)
        ..lineTo(150, 204)
        ..close(),
    ]),
  );
  // Clavículas.
  for (final s in [-1.0, 1.0]) {
    final clavicula = Path()
      ..moveTo(150 + s * 5, 130)
      ..quadraticBezierTo(150 + s * 20, 126, 150 + s * 38, 134);
    _huesoTrazo(canvas, clavicula, 4.2);
  }
  // Vértebras de la cintura, más gordas.
  for (var y = 212.0; y <= 250; y += 9) {
    _pintarHueso(canvas, _caja(141, y - 3.5, 159, y + 3.5, 3));
    canvas.drawLine(
      Offset(137, y),
      Offset(163, y),
      _trazo(_hueso.withValues(alpha: .6), 2),
    );
  }
  _pelvis(canvas);
  for (final derecha in [false, true]) {
    _pierna(canvas, derecha);
    _brazoHuesos(canvas, derecha);
  }
  _craneo(canvas);
}

void _pelvis(Canvas canvas) {
  for (final s in [-1.0, 1.0]) {
    final ala = Path()
      ..moveTo(150 + s * 8, 238)
      ..cubicTo(150 + s * 20, 225, 150 + s * 44, 226, 150 + s * 42, 244)
      ..cubicTo(150 + s * 40, 254, 150 + s * 26, 256, 150 + s * 21, 266)
      ..cubicTo(150 + s * 19, 278, 150 + s * 8, 282, 150 + s * 3, 278)
      ..lineTo(150 + s * 3, 262)
      ..close();
    _pintarHueso(canvas, ala);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(150 + s * 12, 270), width: 9, height: 8),
      _relleno(_hueco),
    );
  }
  final sacro = Path()
    ..moveTo(141, 238)
    ..lineTo(159, 238)
    ..lineTo(153, 264)
    ..lineTo(147, 264)
    ..close();
  _pintarHueso(canvas, sacro);
}

void _pierna(Canvas canvas, bool derecha) {
  Offset p(Offset o) => derecha ? _m(o) : o;
  final fuera = derecha ? 1.0 : -1.0;
  final l = p(const Offset(120, 0)).dx;
  final r = p(const Offset(140, 0)).dx;
  // Fémur: la cabeza encaja en la pelvis.
  _pintarHueso(
    canvas,
    _unir([
      _circ(p(const Offset(134, 262)), 6.5),
      _capsula(p(const Offset(134, 262)), p(const Offset(126, 270)), 7),
      _capsula(p(const Offset(128, 268)), p(const Offset(130, 311)), 9),
      _caja(math.min(l, r), 309, math.max(l, r), 318, 5),
    ]),
  );
  // Rótula.
  _pintarHueso(canvas, _ovalo(p(const Offset(130, 317)), 9, 10), alfa: .8);
  // Tibia y peroné.
  _pintarHueso(
    canvas,
    _unir([
      _caja(math.min(l, r), 322, math.max(l, r), 329, 4),
      _capsula(p(const Offset(130, 326)), p(const Offset(128, 361)), 8),
    ]),
  );
  _pintarHueso(
    canvas,
    _capsula(p(const Offset(122, 329)), p(const Offset(121, 364)), 3.6),
  );
  // Pie: los huesos del tobillo y los que van a los dedos.
  _pintarHueso(canvas, _ovalo(p(const Offset(127, 371)), 14, 8));
  final dedo = _trazo(_hueso, 2.2);
  for (var k = 0; k < 4; k++) {
    canvas.drawLine(
      p(Offset(126 - k * 1.5, 374)),
      p(Offset(126 - k * 1.5, 374)) + Offset(fuera * (6 + k * 2.5), 9),
      dedo,
    );
  }
}

void _brazoHuesos(Canvas canvas, bool derecha) {
  Offset p(Offset o) => derecha ? _m(o) : o;
  // Húmero.
  _pintarHueso(
    canvas,
    _unir([
      _circ(p(const Offset(113, 139)), 7),
      _capsula(p(const Offset(111, 143)), p(const Offset(94, 192)), 8),
      _capsula(p(const Offset(87, 195)), p(const Offset(98, 197)), 8),
    ]),
  );
  // Cúbito y radio.
  _pintarHueso(
    canvas,
    _capsula(p(const Offset(89, 201)), p(const Offset(73, 248)), 4.6),
  );
  _pintarHueso(
    canvas,
    _capsula(p(const Offset(96, 202)), p(const Offset(80, 250)), 4.6),
  );
  // Muñeca y mano.
  final d = derecha ? Offset(-_haciaMano.dx, _haciaMano.dy) : _haciaMano;
  final n = Offset(-d.dy, d.dx);
  final base = p(const Offset(76, 256));
  _pintarHueso(canvas, _ovalo(base, 12, 8));
  final dedo = _trazo(_hueso, 2);
  for (final k in [-4.5, -1.5, 1.5, 4.5]) {
    final a = base + n * k + d * 4;
    canvas.drawLine(a, a + d * 22, dedo);
  }
  final hacia = derecha ? 1.0 : -1.0;
  final pulgar = base + n * (6 * hacia) + d * 2;
  canvas.drawLine(pulgar, pulgar + d * 10 + n * (5 * hacia), dedo);
}

void _craneo(Canvas canvas) {
  _pintarHueso(
    canvas,
    _unir([_ovalo(const Offset(150, 58), 66, 64), _caja(126, 60, 174, 90, 12)]),
  );
  // Órbitas y nariz.
  for (final x in [137.0, 163.0]) {
    _pintar(canvas, _ovalo(Offset(x, 70), 16, 14), _hueco);
  }
  canvas.drawPath(
    Path()
      ..moveTo(150, 76)
      ..lineTo(145, 87)
      ..lineTo(155, 87)
      ..close(),
    _relleno(_hueco),
  );
  // Mandíbula y dientes.
  final mandibula = Path()
    ..moveTo(127, 84)
    ..quadraticBezierTo(126, 103, 140, 109)
    ..quadraticBezierTo(150, 113, 160, 109)
    ..quadraticBezierTo(174, 103, 173, 84)
    ..lineTo(167, 86)
    ..quadraticBezierTo(166, 99, 150, 101)
    ..quadraticBezierTo(134, 99, 133, 86)
    ..close();
  _pintarHueso(canvas, mandibula);
  final diente = _relleno(_hueso);
  final hueco = _trazo(_hueco, 1);
  for (var i = 0; i < 6; i++) {
    final x = 137.0 + i * 4.6;
    final arriba = Rect.fromLTWH(x, 89, 4, 5);
    final abajo = Rect.fromLTWH(x, 95, 4, 4.5);
    for (final r in [arriba, abajo]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1)),
        diente,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1)),
        hueco,
      );
    }
  }
}

// --- Al microscopio ---

void _portaobjetos(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, _ancho, _alto),
    Paint()
      ..shader = const RadialGradient(
        radius: .85,
        colors: [Color(0xFFFBFDF6), Color(0xFFEAF0DD)],
      ).createShader(const Rect.fromLTWH(0, 0, _ancho, _alto)),
  );
  final punto = _relleno(const Color(0x22829670));
  final azar = math.Random(7);
  for (var i = 0; i < 46; i++) {
    canvas.drawCircle(
      Offset(azar.nextDouble() * _ancho, azar.nextDouble() * _alto),
      1 + azar.nextDouble() * 2.2,
      punto,
    );
  }
}

Path _bordeCelulaAnimal(double escala, {double onda = .025}) {
  final borde = Path();
  const pasos = 90;
  for (var i = 0; i <= pasos; i++) {
    final a = i / pasos * 2 * math.pi;
    final k =
        escala * (1 + onda * math.sin(a * 5) + onda * .6 * math.cos(a * 3));
    final p = Offset(150 + 125 * k * math.cos(a), 200 + 150 * k * math.sin(a));
    if (i == 0) {
      borde.moveTo(p.dx, p.dy);
    } else {
      borde.lineTo(p.dx, p.dy);
    }
  }
  return borde..close();
}

void _mitocondria(Canvas canvas, Offset c, double giro, double largo) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(giro);
  final fuera = _ovalo(Offset.zero, largo, largo * .5);
  _pintar(
    canvas,
    fuera,
    const Color(0xFFFB923C),
    grosor: 1.6,
    borde: const Color(0xFFC2410C),
  );
  // Las crestas: la membrana de dentro, plegada.
  final cresta = Path()..moveTo(-largo * .38, 0);
  for (var i = 0; i < 6; i++) {
    final x = -largo * .38 + (i + .5) * largo * .76 / 6;
    final y = (i.isEven ? -1 : 1) * largo * .17;
    cresta.lineTo(x, y);
  }
  cresta.lineTo(largo * .38, 0);
  canvas.drawPath(cresta, _trazo(const Color(0xFFC2410C), 1.5));
  canvas.restore();
}

void _nucleo(Canvas canvas, Offset c, double r, Offset nucleolo, double rn) {
  _pintar(canvas, _circ(c, r), const Color(0xFFC4B5FD));
  // La cromatina, en manchas suaves.
  final azar = math.Random(11);
  final mancha = _relleno(const Color(0x338B5CF6));
  for (var i = 0; i < 14; i++) {
    final a = azar.nextDouble() * 2 * math.pi;
    final d = azar.nextDouble() * r * .75;
    canvas.drawCircle(
      c + Offset(math.cos(a) * d, math.sin(a) * d),
      r * (.08 + azar.nextDouble() * .1),
      mancha,
    );
  }
  _pintar(canvas, _circ(nucleolo, rn), const Color(0xFF6D28D9));
  // La envoltura doble, con poros.
  final envoltura = _trazo(const Color(0xFF7C3AED), 2.2);
  for (var i = 0; i < 10; i++) {
    final a = i / 10 * 2 * math.pi;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(rect, a + .08, 2 * math.pi / 10 - .16, false, envoltura);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r - 3.5),
      a + .08,
      2 * math.pi / 10 - .16,
      false,
      _trazo(const Color(0xFF8B5CF6), 1.2),
    );
  }
}

void _celulaAnimal(Canvas canvas) {
  final borde = _bordeCelulaAnimal(1);
  canvas.drawPath(
    borde,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.25),
        radius: .85,
        colors: [Color(0xFFFFF1E0), Color(0xFFFDDDB8), Color(0xFFF9CB98)],
        stops: [0, .7, 1],
      ).createShader(borde.getBounds()),
  );
  // Gránulos y vesículas del citoplasma.
  canvas.save();
  canvas.clipPath(_bordeCelulaAnimal(.9));
  final azar = math.Random(3);
  final granulo = _relleno(const Color(0xFFE9A86B));
  for (var i = 0; i < 70; i++) {
    final a = azar.nextDouble() * 2 * math.pi;
    final d = .15 + azar.nextDouble() * .8;
    canvas.drawCircle(
      Offset(150 + 125 * d * math.cos(a), 200 + 150 * d * math.sin(a)),
      1.2 + azar.nextDouble() * 1.2,
      granulo,
    );
  }
  for (final (c, r) in const [
    (Offset(96, 150), 7.0),
    (Offset(212, 236), 6.0),
    (Offset(118, 284), 5.0),
    (Offset(200, 122), 5.0),
  ]) {
    _pintar(
      canvas,
      _circ(c, r),
      const Color(0xFFFFF7ED),
      grosor: 1.2,
      borde: const Color(0xFFE9A86B),
    );
  }
  canvas.restore();
  for (final (centro, giro) in [
    (const Offset(108, 220), .6),
    (const Offset(196, 268), -.4),
    (const Offset(150, 300), .2),
  ]) {
    _mitocondria(canvas, centro, giro, 32);
  }
  // La membrana: una capa fina por fuera.
  canvas.drawPath(borde, _trazo(const Color(0xFFF97316), 6));
  canvas.drawPath(borde, _trazo(const Color(0xFFFDBA74), 2));
  _nucleo(canvas, const Offset(165, 185), 38, const Offset(173, 177), 11);
}

void _celulaVegetal(Canvas canvas) {
  // Trozos de las células de al lado: las de una planta van pegadas.
  final vecina = _trazo(const Color(0x5515803D), 7);
  for (final r in [
    RRect.fromLTRBR(-180, 60, 32, 340, const Radius.circular(18)),
    RRect.fromLTRBR(268, 40, 480, 320, const Radius.circular(18)),
    RRect.fromLTRBR(20, -220, 240, 52, const Radius.circular(18)),
    RRect.fromLTRBR(60, 348, 290, 620, const Radius.circular(18)),
  ]) {
    canvas.drawRRect(r, _relleno(const Color(0x22BBF7D0)));
    canvas.drawRRect(r, vecina);
  }
  // Pared celular.
  final pared = RRect.fromLTRBR(40, 60, 260, 340, const Radius.circular(18));
  canvas.drawRRect(
    pared,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.2, -.3),
        radius: .9,
        colors: [Color(0xFFEFFDF4), Color(0xFFD1FAE0)],
      ).createShader(pared.outerRect),
  );
  canvas.drawRRect(pared, _trazo(const Color(0xFF3F7D3A), 11));
  canvas.drawRRect(pared, _trazo(const Color(0xFF6FAE5A), 4));
  // Las fibras de la pared.
  final fibra = _trazo(const Color(0x553F7D3A), 1);
  for (var x = 56.0; x < 250; x += 14) {
    canvas.drawLine(Offset(x, 56), Offset(x + 8, 64), fibra);
    canvas.drawLine(Offset(x, 336), Offset(x + 8, 344), fibra);
  }
  for (var y = 76.0; y < 330; y += 14) {
    canvas.drawLine(Offset(36, y), Offset(44, y + 8), fibra);
    canvas.drawLine(Offset(256, y), Offset(264, y + 8), fibra);
  }
  // La membrana, pegada por dentro de la pared.
  canvas.drawRRect(
    RRect.fromLTRBR(50, 70, 250, 330, const Radius.circular(12)),
    _trazo(const Color(0xFF22C55E), 2.2),
  );
  // Gránulos del citoplasma.
  final azar = math.Random(5);
  final granulo = _relleno(const Color(0x5534A853));
  for (var i = 0; i < 50; i++) {
    final p = Offset(
      56 + azar.nextDouble() * 188,
      76 + azar.nextDouble() * 248,
    );
    canvas.drawCircle(p, 1.2 + azar.nextDouble(), granulo);
  }
  // Vacuola.
  final vacuola = _ovalo(const Offset(135, 215), 120, 160);
  canvas.drawPath(
    vacuola,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.3, -.4),
        colors: [Color(0xFFE0F2FE), Color(0xFFA5D8F5)],
      ).createShader(vacuola.getBounds()),
  );
  canvas.drawPath(vacuola, _trazo(const Color(0xFF0EA5E9), 2.6));
  // Cloroplastos, con sus montones de discos.
  for (final (centro, giro) in [
    (const Offset(80, 110), .3),
    (const Offset(225, 300), -.5),
    (const Offset(70, 310), -.2),
    (const Offset(240, 170), 1.2),
  ]) {
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(giro);
    _pintar(
      canvas,
      _ovalo(Offset.zero, 38, 22),
      const Color(0xFF22A34A),
      grosor: 1.6,
      borde: const Color(0xFF14532D),
    );
    final disco = _relleno(const Color(0xFF14532D));
    for (final x in [-10.0, 0.0, 10.0]) {
      for (final y in [-3.0, 0.0, 3.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 6, height: 2),
            const Radius.circular(1),
          ),
          disco,
        );
      }
    }
    canvas.restore();
  }
  _nucleo(canvas, const Offset(210, 115), 26, const Offset(216, 110), 7.5);
}

void _organizacion(Canvas canvas) {
  // El cuerpo, con la piel clara para ver el aparato digestivo.
  const cuerpo = Color(0xFFFDE7D3);
  const contorno = Color(0xFFD9A57E);
  for (final x in [62.0, 98.0]) {
    _pintar(
      canvas,
      _capsula(Offset(x, 272), Offset(x, 376), 24),
      cuerpo,
      grosor: 2,
      borde: contorno,
    );
  }
  for (final (a, b) in const [
    (Offset(46, 116), Offset(26, 236)),
    (Offset(114, 116), Offset(134, 236)),
  ]) {
    _pintar(canvas, _capsula(a, b, 18), cuerpo, grosor: 2, borde: contorno);
  }
  _pintar(
    canvas,
    _caja(42, 100, 118, 280, 26),
    cuerpo,
    grosor: 2,
    borde: contorno,
  );
  _pintar(
    canvas,
    _capsula(const Offset(80, 86), const Offset(80, 104), 18),
    cuerpo,
    grosor: 2,
    borde: contorno,
  );
  _pintar(
    canvas,
    _circ(const Offset(80, 68), 28),
    cuerpo,
    grosor: 2,
    borde: contorno,
  );
  // Esófago, estómago e intestinos.
  canvas.drawPath(
    Path()
      ..moveTo(80, 86)
      ..quadraticBezierTo(80, 120, 86, 152),
    _trazo(const Color(0xFFE879A6), 7),
  );
  final grueso = Path()
    ..moveTo(58, 252)
    ..lineTo(56, 206)
    ..quadraticBezierTo(56, 198, 66, 198)
    ..lineTo(98, 198)
    ..quadraticBezierTo(106, 198, 106, 208)
    ..lineTo(104, 250)
    ..quadraticBezierTo(96, 262, 84, 262);
  canvas.drawPath(grueso, _trazo(const Color(0xFFB4536E), 11));
  canvas.drawPath(grueso, _trazo(const Color(0xFFD9718E), 7));
  final delgado = Path()..moveTo(70, 212);
  for (var i = 0; i < 4; i++) {
    final y = 212.0 + i * 10;
    delgado.quadraticBezierTo(
      i.isEven ? 98 : 62,
      y + 5,
      i.isEven ? 70 : 92,
      y + 10,
    );
  }
  canvas.drawPath(delgado, _trazo(const Color(0xFFF5A8C2), 6));
  final estomago = Path()
    ..moveTo(82, 150)
    ..cubicTo(74, 178, 104, 190, 118, 172)
    ..cubicTo(124, 158, 112, 144, 102, 150)
    ..cubicTo(96, 156, 90, 158, 88, 148)
    ..close();
  _pintar(canvas, estomago, const Color(0xFFEC4899), grosor: 1.6);
  // De la pared del estómago al tejido y a una célula.
  final linea = _trazo(const Color(0xFF94A3B8), 2.2);
  canvas.drawLine(const Offset(116, 162), const Offset(166, 146), linea);
  canvas.drawLine(const Offset(225, 198), const Offset(225, 242), linea);
  canvas.drawPath(
    Path()
      ..moveTo(218, 234)
      ..lineTo(225, 244)
      ..lineTo(232, 234),
    linea,
  );
  // El tejido: muchas células iguales, pegadas.
  const centroTejido = Offset(225, 135);
  canvas.save();
  canvas.clipPath(_circ(centroTejido, 62));
  canvas.drawCircle(centroTejido, 62, _relleno(const Color(0xFFE995BC)));
  for (var fila = -4; fila <= 4; fila++) {
    for (var col = -4; col <= 4; col++) {
      final c =
          centroTejido +
          Offset(col * 22.0 + (fila.isOdd ? 11 : 0), fila * 19.0);
      final celda = Path();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 6 + i * math.pi / 3;
        final p = c + Offset(math.cos(a) * 12, math.sin(a) * 11);
        i == 0 ? celda.moveTo(p.dx, p.dy) : celda.lineTo(p.dx, p.dy);
      }
      celda.close();
      _pintar(canvas, celda, const Color(0xFFFCE4EF));
      canvas.drawPath(celda, _trazo(const Color(0xFFD9468A), 1.2));
      _pintar(canvas, _circ(c, 3.4), const Color(0xFF9F5BD6));
    }
  }
  canvas.restore();
  canvas.drawCircle(centroTejido, 62, _trazo(const Color(0xFF64748B), 4));
  // Una de esas células, más grande.
  const centroCelula = Offset(225, 300);
  canvas.drawCircle(centroCelula, 55, _relleno(const Color(0xFFFFFBFE)));
  final celula = Path();
  for (var i = 0; i < 6; i++) {
    final a = math.pi / 6 + i * math.pi / 3;
    final p = centroCelula + Offset(math.cos(a) * 40, math.sin(a) * 37);
    i == 0 ? celula.moveTo(p.dx, p.dy) : celula.lineTo(p.dx, p.dy);
  }
  celula.close();
  _pintar(canvas, celula, const Color(0xFFFCE4EF));
  canvas.drawPath(celula, _trazo(const Color(0xFFD9468A), 3.2));
  _mitocondria(canvas, centroCelula + const Offset(-20, 16), .5, 16);
  _pintar(
    canvas,
    _circ(centroCelula + const Offset(4, -2), 13),
    const Color(0xFFA855F7),
    grosor: 1.6,
    borde: const Color(0xFF7C3AED),
  );
  canvas.drawCircle(centroCelula, 55, _trazo(const Color(0xFF64748B), 4));
}

/// Icono de cada herramienta.
IconData iconoHerramienta(String herramienta) => switch (herramienta) {
  'rayos' => Icons.medical_information_rounded,
  'microscopio' => Icons.biotech_rounded,
  _ => Icons.accessibility_new_rounded,
};

/// Miniatura de una escena, para el selector de nivel y los cromos. Las de
/// rayos X se ven por dentro.
class MiniaturaLinterna extends StatelessWidget {
  const MiniaturaLinterna({required this.dibujo, this.alto = 48, super.key});

  final String dibujo;
  final double alto;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(alto * .18),
    child: SizedBox(
      width: alto / aspectoEscenaLinterna,
      height: alto,
      child: IlustracionEstatica.pintada(
        grupo: 'cuerpo',
        id: dibujo,
        ajuste: BoxFit.cover,
        pintor: EscenaLinternaPintor(
          dibujo,
          dentro: escenasRayosLinterna.contains(dibujo),
        ),
      ),
    ),
  );
}

/// Forma de cada parte que se busca, con las mismas medidas que su dibujo
/// (300 × 400 puntos). Se toca la parte de verdad, no un círculo aproximado.
/// Devuelve `null` si esa parte no tiene forma propia. En el brazo, la forma
/// depende de cuánto esté doblado el [codo].
Path? formaObjetivoLinterna(String dibujo, String objetivo, {double codo = 0}) {
  if (dibujo == 'brazo') return formaParteBrazo(objetivo, codo);
  Path rect(double l, double t, double r, double b) =>
      Path()..addRect(Rect.fromLTRB(l, t, r, b));
  Path dos(Path Function(bool derecha) parte) =>
      _juntar([parte(false), parte(true)]);
  Offset lado(Offset o, bool derecha) => derecha ? _m(o) : o;

  /// Un anillo entre dos formas: la membrana o la pared celular.
  ///
  /// Se hace con la regla par-impar y no restando formas: la resta no se
  /// aplica igual en todos los motores de dibujo y, donde falla, el anillo
  /// ocupaba la célula entera (cualquier toque era la membrana y el
  /// citoplasma no se podía encontrar).
  Path anillo(Path fuera, Path dentro) => Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(fuera, Offset.zero)
    ..addPath(dentro, Offset.zero);

  return switch ((dibujo, objetivo)) {
    // El niño de frente: dónde se dobla.
    ('nino', 'cuello') => rect(134, 108, 166, 130),
    ('nino', 'hombros') => dos((d) => _circ(lado(_hombro, d), 16)),
    ('nino', 'codos') => dos((d) => _circ(lado(_codo, d), 15)),
    ('nino', 'munecas') => dos((d) => _circ(lado(_muneca, d), 13)),
    ('nino', 'rodillas') => dos((d) => _circ(lado(_rodilla, d), 16)),
    ('nino', 'tobillos') => dos((d) => _circ(lado(_tobillo, d), 13)),
    // La mano por la palma.
    ('mano', 'pulgar') => _capsula(_basePulgar, _puntaPulgar, 40),
    ('mano', 'yemas') => _juntar([for (final y in _yemas) _circ(y, 15)]),
    ('mano', 'pliegues') => _juntar([for (final p in _pliegues) _circ(p, 11)]),
    ('mano', 'palma') => _palma,
    // El pie de lado.
    ('pie', 'talon') => _circ(const Offset(66, 328), 28),
    ('pie', 'arco') => _ovalo(const Offset(156, 336), 100, 34),
    ('pie', 'dedo-gordo') => _ovalo(const Offset(264, 327), 46, 34),
    ('pie', 'unas') => _circ(const Offset(275, 312), 11),
    // Los huesos de la radiografía.
    ('esqueleto', 'clavicula') => dos(
      (d) => _capsula(
        lado(const Offset(144, 130), d),
        lado(const Offset(116, 134), d),
        14,
      ),
    ),
    ('esqueleto', 'omoplato') => dos(
      (d) => Path()
        ..moveTo(lado(const Offset(116, 0), d).dx, 134)
        ..lineTo(lado(const Offset(142, 0), d).dx, 138)
        ..lineTo(lado(const Offset(127, 0), d).dx, 188)
        ..close(),
    ),
    ('esqueleto', 'humero') => dos(
      (d) => _capsula(
        lado(const Offset(111, 146), d),
        lado(const Offset(94, 190), d),
        16,
      ),
    ),
    ('esqueleto', 'costillas') => _ovalo(const Offset(150, 176), 94, 100),
    ('esqueleto', 'rotula') => dos(
      (d) => _circ(lado(const Offset(130, 317), d), 9),
    ),
    ('esqueleto', 'femur') => dos(
      (d) => _capsula(
        lado(const Offset(128, 278), d),
        lado(const Offset(130, 306), d),
        22,
      ),
    ),
    ('esqueleto', 'craneo') => _ovalo(const Offset(150, 66), 78, 92),
    ('esqueleto', 'columna') => _caja(140, 106, 160, 254, 6),
    ('esqueleto', 'hombro') => dos((d) => _circ(lado(_hombro, d), 16)),
    ('esqueleto', 'cadera') => dos(
      (d) => _circ(lado(const Offset(132, 262), d), 13),
    ),
    ('esqueleto', 'codo') => dos((d) => _circ(lado(_codo, d), 15)),
    ('esqueleto', 'rodilla') => dos((d) => _circ(lado(_rodilla, d), 15)),
    // Las células.
    ('celula-animal', 'nucleo') => _circ(const Offset(165, 185), 42),
    ('celula-animal', 'membrana') => anillo(
      _bordeCelulaAnimal(1.08, onda: 0),
      _bordeCelulaAnimal(.9, onda: 0),
    ),
    ('celula-animal', 'citoplasma') => _bordeCelulaAnimal(.9, onda: 0),
    ('celula-animal', 'mitocondrias') => _juntar([
      _circ(const Offset(108, 220), 18),
      _circ(const Offset(196, 268), 18),
      _circ(const Offset(150, 300), 18),
    ]),
    ('celula-vegetal', 'nucleo') => _circ(const Offset(210, 115), 30),
    ('celula-vegetal', 'cloroplastos') => _juntar([
      for (final (x, y) in const [
        (80.0, 110.0),
        (225.0, 300.0),
        (70.0, 310.0),
        (240.0, 170.0),
      ])
        _circ(Offset(x, y), 22),
    ]),
    ('celula-vegetal', 'vacuola') => _ovalo(const Offset(135, 215), 124, 164),
    ('celula-vegetal', 'pared') => anillo(
      _caja(32, 52, 268, 348, 20),
      _caja(46, 66, 254, 334, 14),
    ),
    // La membrana es la línea fina de dentro: con la lupa se ve bien.
    ('celula-vegetal', 'membrana') => anillo(
      _caja(46, 66, 254, 334, 14),
      _caja(56, 77, 244, 323, 10),
    ),
    ('organizacion', 'celula') => _circ(const Offset(225, 300), 58),
    ('organizacion', 'tejido') => _circ(const Offset(225, 135), 64),
    ('organizacion', 'organo') => rect(72, 142, 124, 192),
    ('organizacion', 'aparato') => _juntar([
      rect(72, 90, 92, 142),
      rect(46, 194, 114, 266),
    ]),
    ('organizacion', 'organismo') => _juntar([
      _circ(const Offset(80, 68), 30),
      rect(40, 98, 120, 282),
      rect(48, 260, 112, 390),
      _capsula(const Offset(46, 116), const Offset(26, 236), 22),
      _capsula(const Offset(114, 116), const Offset(134, 236), 22),
    ]),
    _ => null,
  };
}

/// En qué orden se miran las partes al tocar: primero las pequeñas que están
/// dentro o encima de otras (el pulgar antes que la palma, la rótula antes
/// que el fémur, el núcleo antes que el citoplasma).
const prioridadObjetivosLinterna = [
  'tendon',
  'cuello',
  'hombros',
  'codos',
  'munecas',
  'rodillas',
  'tobillos',
  'pulgar',
  'yemas',
  'pliegues',
  'unas',
  'dedo-gordo',
  'rotula',
  'humero',
  'clavicula',
  'omoplato',
  'hombro',
  'codo',
  'rodilla',
  'cadera',
  'columna',
  'femur',
  'nucleo',
  'mitocondrias',
  'cloroplastos',
  'membrana',
  'organo',
  'aparato',
  'celula',
  'tejido',
];
