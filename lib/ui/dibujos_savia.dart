import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos provisionales de «El viaje de la savia», hechos con código.
// Todos se dibujan en un cuadro de 100 de ancho; `s` es lo que mide una
// unidad en píxeles.

Paint _relleno(Color c) => Paint()..color = c;

Paint _trazo(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

const _verde = Color(0xFF4CAF50);
const _verdeOscuro = Color(0xFF2E7D32);
const _tallo = Color(0xFF66A84A);
const _tierra = Color(0xFF8D6E63);
const _tierraMojada = Color(0xFF5D4037);
const _barro = Color(0xFFD9825B);
const _barroOscuro = Color(0xFFB5603C);
const _agua = Color(0xFF3B82F6);
const _azucar = Color(0xFFF59E0B);

/// Color del xilema (agua) y del floema (azúcar) en los dibujos.
const colorXilema = _agua;
const colorFloema = _azucar;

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

/// Una hoja con forma de gota que sale de [base] en el ángulo [angulo]
/// (radianes; 0 apunta a la derecha).
void _hoja(
  Canvas canvas,
  Offset base,
  double largo,
  double angulo, {
  Color color = _verde,
  Color nervio = _verdeOscuro,
}) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angulo);
  final ancho = largo * .42;
  final hoja = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(largo * .45, -ancho, largo, 0)
    ..quadraticBezierTo(largo * .45, ancho, 0, 0)
    ..close();
  canvas.drawPath(hoja, _relleno(color));
  canvas.drawLine(
    Offset.zero,
    Offset(largo * .85, 0),
    _trazo(nervio, math.min(largo * .05, 4)),
  );
  canvas.restore();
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
    this.conFondo = true,
  });

  final double mustia;
  final double agua;
  final double mojada;
  final double riego;
  final Set<String> encendidas;
  final bool conFondo;

  Widget construirEscena() => Stack(
    fit: StackFit.expand,
    children: [
      if (mustia < 1)
        Opacity(
          opacity: 1 - mustia,
          child: IlustracionEstatica(
            grupo: 'savia',
            id: 'maceta-sana',
            respaldo: CustomPaint(painter: this),
          ),
        ),
      if (mustia > 0)
        Opacity(
          opacity: mustia,
          child: IlustracionEstatica(
            grupo: 'savia',
            id: 'maceta-mustia',
            respaldo: CustomPaint(painter: this),
          ),
        ),
      CustomPaint(
        painter: PintorPlantaMaceta(
          mustia: mustia,
          agua: agua,
          mojada: mojada,
          riego: riego,
          encendidas: encendidas,
          conFondo: false,
        ),
      ),
    ],
  );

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

    // La maceta, cortada: se ve la tierra por dentro.
    final maceta = Path()
      ..moveTo(26 * s, 80 * s)
      ..lineTo(74 * s, 80 * s)
      ..lineTo(68 * s, 114 * s)
      ..lineTo(32 * s, 114 * s)
      ..close();
    if (conFondo) canvas.drawPath(maceta, _relleno(_barro));
    final tierra = Path()
      ..moveTo(29 * s, 82 * s)
      ..lineTo(71 * s, 82 * s)
      ..lineTo(66 * s, 111 * s)
      ..lineTo(34 * s, 111 * s)
      ..close();
    if (conFondo) {
      canvas.drawPath(
        tierra,
        _relleno(Color.lerp(_tierra, _tierraMojada, mojada)!),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(23 * s, 77 * s, 77 * s, 83 * s, Radius.circular(2 * s)),
        _relleno(_barroOscuro),
      );
    }

    // La raíz.
    final raiz = Path()
      ..moveTo(50 * s, 82 * s)
      ..lineTo(50 * s, 106 * s)
      ..moveTo(50 * s, 90 * s)
      ..quadraticBezierTo(44 * s, 94 * s, 39 * s, 104 * s)
      ..moveTo(50 * s, 92 * s)
      ..quadraticBezierTo(56 * s, 96 * s, 61 * s, 105 * s)
      ..moveTo(50 * s, 99 * s)
      ..quadraticBezierTo(46 * s, 103 * s, 44 * s, 109 * s);
    final colorRaiz = encendidas.contains('raiz')
        ? _agua
        : const Color(0xFFEAD7B7);
    if (conFondo || encendidas.contains('raiz')) {
      canvas.drawPath(raiz, _trazo(colorRaiz, 2.2 * s));
    }

    // El tallo se dobla cuando está mustia.
    final m = _ease(mustia);
    final arriba = p(50 + 13 * m, 36 + 9 * m);
    final tallo = Path()
      ..moveTo(50 * s, 82 * s)
      ..quadraticBezierTo(50 * s, 58 * s, arriba.dx, arriba.dy);
    if (conFondo) canvas.drawPath(tallo, _trazo(_tallo, 3.6 * s));

    // El agua sube por dentro: raíz (0–1/3), tallo (1/3–2/3), hojas.
    final subeRaiz = _tramo(agua, 0, 1 / 3);
    final subeTallo = _tramo(agua, 1 / 3, 2 / 3);
    final llegaHojas = _tramo(agua, 2 / 3, 1);
    if (subeRaiz > 0) {
      canvas.drawLine(
        p(50, 106),
        p(50, 106 - 24 * subeRaiz),
        _trazo(_agua, 1.6 * s),
      );
    }
    final metrica = tallo.computeMetrics().first;
    final aguaTallo = encendidas.contains('tallo') ? 1.0 : subeTallo;
    if (aguaTallo > 0) {
      canvas.drawPath(
        metrica.extractPath(0, metrica.length * aguaTallo),
        _trazo(_agua.withValues(alpha: .85), 1.4 * s),
      );
    }

    // Las hojas: arriba y abiertas, o caídas.
    Offset enTallo(double f) =>
        metrica.getTangentForOffset(metrica.length * f)!.position;
    final colorHoja = Color.lerp(_verde, const Color(0xFF9CAF5A), m)!;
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
      final angulo = sana + (caida - sana) * m;
      final origen = enTallo(f);
      if (conFondo) {
        _hoja(
          canvas,
          origen,
          largo * s,
          angulo,
          color: colorHoja,
          nervio: nervio,
        );
      } else if (aguaHojas > 0) {
        canvas.drawLine(
          origen,
          origen + Offset.fromDirection(angulo, largo * .62 * s),
          _trazo(_agua.withValues(alpha: .8 * aguaHojas), 1.6 * s),
        );
      }
    }
    if (conFondo) {
      _hoja(
        canvas,
        arriba,
        14 * s,
        -math.pi / 2 + 1.2 * m,
        color: colorHoja,
        nervio: nervio,
      );
    }

    // Las gotas de la regadera caen sobre la tierra.
    if (riego > 0 && riego < 1) {
      final rnd = math.Random(3);
      for (var i = 0; i < 9; i++) {
        final x = 32 + rnd.nextDouble() * 36;
        final fase = (riego * 3 + i / 9) % 1;
        final y = 58 + fase * 22;
        canvas.drawOval(
          Rect.fromCenter(center: p(x, y), width: 1.6 * s, height: 3 * s),
          _relleno(_agua.withValues(alpha: .85)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorPlantaMaceta old) =>
      old.conFondo != conFondo ||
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

  Widget construirEscena() => Transform.rotate(
    angle: .5 * inclinada,
    child: Transform.flip(
      flipX: true,
      child: IlustracionEstatica(
        grupo: 'luz',
        id: 'regadera',
        ajuste: BoxFit.contain,
        respaldo: Transform.flip(
          flipX: true,
          child: const CustomPaint(painter: PintorRegadera()),
        ),
      ),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.translate(50 * s, 55 * s);
    canvas.rotate(.5 * inclinada);
    canvas.translate(-50 * s, -55 * s);
    const cuerpo = Color(0xFF26A69A);
    const oscuro = Color(0xFF00796B);
    // El pitorro.
    final pitorro = Path()
      ..moveTo(66 * s, 50 * s)
      ..lineTo(92 * s, 24 * s)
      ..lineTo(96 * s, 30 * s)
      ..lineTo(70 * s, 64 * s)
      ..close();
    canvas.drawPath(pitorro, _relleno(oscuro));
    canvas.drawCircle(Offset(94 * s, 26 * s), 6 * s, _relleno(oscuro));
    // El cuerpo y el asa.
    canvas.drawRRect(
      RRect.fromLTRBR(18 * s, 38 * s, 70 * s, 88 * s, Radius.circular(8 * s)),
      _relleno(cuerpo),
    );
    canvas.drawArc(
      Rect.fromLTRB(22 * s, 18 * s, 62 * s, 58 * s),
      math.pi,
      math.pi,
      false,
      _trazo(oscuro, 6 * s),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(18 * s, 38 * s, 70 * s, 46 * s, Radius.circular(4 * s)),
      _relleno(oscuro),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorRegadera old) => old.inclinada != inclinada;
}

// --- Claveles ---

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
    this.conCorola = true,
  });

  final String escena;
  final Color color;
  final String? resultado;
  final double progreso;
  final bool conCorola;

  static const _azul = Color(0xFF2563EB);
  static const _rojo = Color(0xFFDC2626);

  double get _t => resultado == null ? 0.0 : _ease(progreso);
  double get _marchito => resultado == 'marchito' ? _t : 0.0;
  double get _tinte => switch (resultado) {
    'tenido' || 'separados' || 'mezclado' || 'uno' => _t,
    _ => 0.0,
  };
  (Color, Color) get _colores => switch (resultado) {
    'separados' => (_azul, _rojo),
    'mezclado' => (const Color(0xFF7C3AED), const Color(0xFF7C3AED)),
    'uno' => (_azul, _azul),
    _ => (color, color),
  };

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final (izq, der) = _colores;
      final pinta = _tramo(_tinte, .45, 1) * .75;
      final Color a;
      final Color b;
      if (_marchito > 0) {
        a = b = const Color(0xFFC0A071).withValues(alpha: .67 * _marchito);
      } else {
        a = izq.withValues(alpha: pinta);
        b = der.withValues(alpha: pinta);
      }
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: PintorClavel(
              escena: escena,
              color: color,
              resultado: resultado,
              progreso: progreso,
              conCorola: false,
            ),
          ),
          Positioned(
            left: (31 + 16 * _marchito) * s,
            top: (11 + 12 * _marchito) * s,
            width: 38 * s,
            height: 23 * s,
            child: Transform.rotate(
              angle: 1.1 * _marchito,
              alignment: Alignment.bottomCenter,
              child: ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (area) => LinearGradient(
                  colors: [a, a, b, b],
                  stops: const [0, .5, .5, 1],
                ).createShader(area),
                child: const IlustracionEstatica(
                  grupo: 'savia',
                  id: 'clavel-corola',
                  ajuste: BoxFit.contain,
                  respaldo: Icon(
                    Icons.local_florist_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final partido = escena == 'partido';
    final r = resultado;
    final marchito = _marchito;

    // Los vasos.
    void vaso(double x, double ancho, Color agua) {
      final cristal = RRect.fromLTRBR(
        (x - ancho / 2) * s,
        74 * s,
        (x + ancho / 2) * s,
        112 * s,
        Radius.circular(4 * s),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(
          (x - ancho / 2 + 1.5) * s,
          84 * s,
          (x + ancho / 2 - 1.5) * s,
          110.5 * s,
          Radius.circular(3 * s),
        ),
        _relleno(agua.withValues(alpha: .55)),
      );
      canvas.drawRRect(cristal, _trazo(const Color(0xFF94A3B8), 1.2 * s));
    }

    if (partido) {
      vaso(32, 28, _azul);
      vaso(68, 28, _rojo);
    } else {
      vaso(50, 34, color);
    }

    // El tallo: uno, o partido abajo en dos mitades.
    final cabeza = p(50 + 16 * marchito, 30 + 12 * marchito);
    final tallo = Path()
      ..moveTo(50 * s, 66 * s)
      ..quadraticBezierTo(50 * s, 44 * s, cabeza.dx, cabeza.dy);
    final verde = Color.lerp(_tallo, const Color(0xFF8A9A5B), marchito)!;
    canvas.drawPath(tallo, _trazo(verde, 3.4 * s));
    if (partido) {
      canvas.drawPath(
        Path()
          ..moveTo(49 * s, 66 * s)
          ..quadraticBezierTo(42 * s, 78 * s, 34 * s, 104 * s),
        _trazo(verde, 2.6 * s),
      );
      canvas.drawPath(
        Path()
          ..moveTo(51 * s, 66 * s)
          ..quadraticBezierTo(58 * s, 78 * s, 66 * s, 104 * s),
        _trazo(verde, 2.6 * s),
      );
    } else {
      canvas.drawLine(p(50, 66), p(50, 106), _trazo(verde, 3.4 * s));
    }
    _hoja(canvas, p(50, 56), 12 * s, math.pi + .5 + 1.2 * marchito);
    _hoja(canvas, p(50.5, 50), 11 * s, -.5 + 1.2 * marchito);

    // De qué color queda cada mitad de la flor.
    final tinte = _tinte;
    final (izq, der) = _colores;
    // El color sube por el tallo antes de llegar a los pétalos.
    if (tinte > 0) {
      final m = tallo.computeMetrics().first;
      final sube = _tramo(tinte, 0, .5);
      final tramo = m.extractPath(m.length * (1 - sube), m.length);
      if (partido) {
        canvas.drawPath(
          tramo.shift(Offset(-.8 * s, 0)),
          _trazo(izq.withValues(alpha: .8), 1 * s),
        );
        canvas.drawPath(
          tramo.shift(Offset(.8 * s, 0)),
          _trazo(der.withValues(alpha: .8), 1 * s),
        );
      } else {
        canvas.drawPath(tramo, _trazo(izq.withValues(alpha: .8), 1.2 * s));
      }
    }
    if (!conCorola) return;
    final pinta = _tramo(tinte, .45, 1);

    // La flor: pétalos dentados en abanico.
    canvas.save();
    canvas.translate(cabeza.dx, cabeza.dy);
    canvas.rotate(1.1 * marchito);
    final blanco = Color.lerp(Colors.white, const Color(0xFFD7C9A7), marchito)!;
    for (var i = 0; i < 9; i++) {
      final a = -math.pi + (i + .5) * math.pi / 9;
      final izquierda = i < 4 || (i == 4 && r != 'separados');
      final tono = Color.lerp(blanco, izquierda ? izq : der, pinta * .85)!;
      final centro = Offset(math.cos(a), math.sin(a)) * 8 * s;
      final petalo = Path()
        ..addOval(
          Rect.fromCenter(
            center: centro,
            width: 9 * s,
            height: 13 * s * (1 - .3 * marchito),
          ),
        );
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(a + math.pi / 2);
      canvas.translate(-centro.dx, -centro.dy);
      canvas.drawPath(petalo, _relleno(tono));
      canvas.drawPath(petalo, _trazo(const Color(0x22000000), .5 * s));
      canvas.restore();
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, 2 * s), width: 10 * s, height: 6 * s),
      _relleno(const Color(0xFF7CB342)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorClavel old) =>
      old.escena != escena ||
      old.color != color ||
      old.resultado != resultado ||
      old.progreso != progreso ||
      old.conCorola != conCorola;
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
    this.conDibujo = true,
  });

  final Color color;
  final double cortado;
  final double? cuchillo;
  final bool conDibujo;

  /// La altura del corte, en unidades (el dibujo mide 100 × 90).
  static const yCorte = 40.0;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final t = _ease(cortado);
      Widget trozo({required bool arriba}) => ClipRect(
        clipper: _TrozoApio(arriba: arriba),
        child: IlustracionEstatica(
          grupo: 'savia',
          id: 'apio-vaso',
          respaldo: CustomPaint(painter: PintorApio(color: color)),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          trozo(arriba: false),
          Transform.translate(
            offset: Offset(-4 * s * t, -6 * s * t),
            child: trozo(arriba: true),
          ),
          CustomPaint(
            painter: PintorApio(
              color: color,
              cortado: cortado,
              cuchillo: cuchillo,
              conDibujo: false,
            ),
          ),
          if (cuchillo case final avance? when t == 0)
            Positioned(
              left: (18 + 24 * avance - 24) * s,
              top: (yCorte - 8) * s,
              width: 24 * s,
              height: 8 * s,
              child: const IlustracionEstatica(
                grupo: 'savia',
                id: 'cuchillo',
                ajuste: BoxFit.contain,
                respaldo: SizedBox.expand(),
              ),
            ),
          if (t > 0)
            Positioned(
              left: (73 - 20 * t) * s,
              top: (46 - 16 * t) * s,
              width: 40 * t * s,
              height: 32 * t * s,
              child: const IlustracionEstatica(
                grupo: 'savia',
                id: 'apio-corte',
                ajuste: BoxFit.contain,
                respaldo: SizedBox.expand(),
              ),
            ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final c = _ease(cortado);
    const raya = Color(0xFF7CB342);
    if (conDibujo) {
      // El vaso, a la izquierda.
      canvas.drawRRect(
        RRect.fromLTRBR(14 * s, 58 * s, 46 * s, 88 * s, Radius.circular(4 * s)),
        _relleno(color.withValues(alpha: .45)),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(13 * s, 50 * s, 47 * s, 89 * s, Radius.circular(4 * s)),
        _trazo(const Color(0xFF94A3B8), 1.2 * s),
      );
      // El tallo, en dos trozos: el de arriba se levanta al cortarlo.
      const apio = Color(0xFF9CCC65);
      void trozo(double y0, double y1, Offset mover) {
        final r = RRect.fromLTRBR(
          24 * s + mover.dx,
          y0 * s + mover.dy,
          36 * s + mover.dx,
          y1 * s + mover.dy,
          Radius.circular(3 * s),
        );
        canvas.drawRRect(r, _relleno(apio));
        for (final x in [27.0, 30.0, 33.0]) {
          canvas.drawLine(
            Offset(x * s + mover.dx, (y0 + 1) * s + mover.dy),
            Offset(x * s + mover.dx, (y1 - 1) * s + mover.dy),
            _trazo(raya, .8 * s),
          );
        }
        // Las vetas de color que suben por dentro.
        for (final x in [26.0, 30.0, 34.0]) {
          canvas.drawLine(
            Offset(x * s + mover.dx, (y0 + 2) * s + mover.dy),
            Offset(x * s + mover.dx, (y1 - 1) * s + mover.dy),
            _trazo(color.withValues(alpha: .35), .7 * s),
          );
        }
      }

      trozo(yCorte, 86, Offset.zero);
      trozo(6, yCorte, Offset(-4 * s * c, -6 * s * c));
      // Unas hojitas en la punta.
      _hoja(canvas, p(30 - 4 * c, 6 - 6 * c), 10 * s, -math.pi / 2 - .5);
      _hoja(canvas, p(30 - 4 * c, 6 - 6 * c), 9 * s, -math.pi / 2 + .5);
    }
    // La línea del corte mientras el dedo la recorre.
    final k = cuchillo;
    if (k != null && c == 0) {
      canvas.drawLine(
        p(18, yCorte),
        p(18 + 24 * k.clamp(0, 1), yCorte),
        _trazo(const Color(0xFF475569), 1 * s),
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
    canvas.drawCircle(centro, radio, _relleno(Colors.white));
    if (conDibujo) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: centro, radius: radio)),
      );
      // El corte de un apio tiene forma de media luna.
      final media = Path()
        ..moveTo(centro.dx - 19 * s * c, centro.dy - 4 * s * c)
        ..quadraticBezierTo(
          centro.dx,
          centro.dy + 26 * s * c,
          centro.dx + 19 * s * c,
          centro.dy - 4 * s * c,
        )
        ..quadraticBezierTo(
          centro.dx,
          centro.dy + 6 * s * c,
          centro.dx - 19 * s * c,
          centro.dy - 4 * s * c,
        )
        ..close();
      canvas.drawPath(media, _relleno(const Color(0xFFDCEDC8)));
      canvas.drawPath(media, _trazo(raya, 1.2 * s));
      // Los tubos: puntitos de color en fila cerca del borde.
      for (var i = 0; i < 7; i++) {
        final f = (i + .5) / 7;
        final x = -16 + 32 * f;
        final y = -2 + 15 * (1 - math.pow(2 * f - 1, 2));
        canvas.drawCircle(
          centro + Offset(x * s * c, y * s * c),
          1.7 * s * c,
          _relleno(color),
        );
      }
      canvas.restore();
    }
    canvas.drawCircle(centro, radio, _trazo(const Color(0xFF475569), 1.6 * s));
  }

  @override
  bool shouldRepaint(PintorApio old) =>
      old.conDibujo != conDibujo ||
      old.color != color ||
      old.cortado != cortado ||
      old.cuchillo != cuchillo;
}

class _TrozoApio extends CustomClipper<Rect> {
  const _TrozoApio({required this.arriba});

  final bool arriba;

  @override
  Rect getClip(Size size) {
    final corte = PintorApio.yCorte * size.width / 100;
    return Rect.fromLTRB(
      0,
      arriba ? 0 : corte,
      size.width,
      arriba ? corte : size.height,
    );
  }

  @override
  bool shouldReclip(_TrozoApio oldClipper) => oldClipper.arriba != arriba;
}

// --- Medio: las bolsas ---

/// Una planta con una bolsa transparente. [gotas] va de 0 a 1 con el paso
/// de las horas; cada planta empaña la bolsa a su ritmo.
class PintorBolsa extends CustomPainter {
  const PintorBolsa({
    required this.planta,
    this.gotas = 0,
    this.conFondo = true,
  });

  final String planta;
  final double gotas;

  /// Cuánta agua suelta cada planta, de 0 a 1.
  static const transpira = {'sol': 1.0, 'sombra': .3, 'sin-hojas': .04};

  final bool conFondo;

  Widget construirEscena() => IlustracionEstatica(
    grupo: 'savia',
    id: 'bolsa-$planta',
    respaldo: CustomPaint(painter: this),
    sobreImagen: CustomPaint(
      painter: PintorBolsa(planta: planta, gotas: gotas, conFondo: false),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    if (conFondo) {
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
        _relleno(sol ? const Color(0xFFFFF4C2) : const Color(0xFFCBD5E1)),
      );
      if (sol) {
        canvas.drawCircle(p(82, 16), 10 * s, _relleno(const Color(0xFFFBBF24)));
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            p(82, 16) + Offset(math.cos(a), math.sin(a)) * 13 * s,
            p(82, 16) + Offset(math.cos(a), math.sin(a)) * 17 * s,
            _trazo(const Color(0xFFFBBF24), 2 * s),
          );
        }
      } else {
        // La copa de un árbol que da sombra.
        for (final (x, y, r) in const [
          (20.0, 8.0, 18.0),
          (48.0, 2.0, 20.0),
          (78.0, 8.0, 18.0),
        ]) {
          canvas.drawCircle(p(x, y), r * s, _relleno(const Color(0xFF64748B)));
        }
      }
      // La maceta.
      final maceta = Path()
        ..moveTo(30 * s, 100 * s)
        ..lineTo(70 * s, 100 * s)
        ..lineTo(65 * s, 124 * s)
        ..lineTo(35 * s, 124 * s)
        ..close();
      canvas.drawPath(maceta, _relleno(_barro));
      canvas.drawRRect(
        RRect.fromLTRBR(
          27 * s,
          96 * s,
          73 * s,
          102 * s,
          Radius.circular(2 * s),
        ),
        _relleno(_barroOscuro),
      );
      // La planta: con hojas o un palito pelado.
      canvas.drawLine(p(50, 98), p(50, 44), _trazo(_tallo, 3 * s));
      if (planta == 'sin-hojas') {
        canvas.drawLine(p(50, 70), p(40, 60), _trazo(_tallo, 2 * s));
        canvas.drawLine(p(50, 60), p(60, 50), _trazo(_tallo, 2 * s));
      } else {
        for (final (y, lado) in const [
          (84.0, -1.0),
          (78.0, 1.0),
          (68.0, -1.0),
          (62.0, 1.0),
          (52.0, -1.0),
          (47.0, 1.0),
        ]) {
          _hoja(canvas, p(50, y), 16 * s, lado < 0 ? math.pi + .5 : -.5);
        }
      }
    }
    // La bolsa, atada al tallo por abajo.
    final bolsa = Path()
      ..moveTo(47 * s, 94 * s)
      ..quadraticBezierTo(18 * s, 92 * s, 20 * s, 60 * s)
      ..quadraticBezierTo(20 * s, 30 * s, 50 * s, 30 * s)
      ..quadraticBezierTo(80 * s, 30 * s, 80 * s, 60 * s)
      ..quadraticBezierTo(82 * s, 92 * s, 53 * s, 94 * s)
      ..close();
    final vaho = (transpira[planta] ?? 0) * gotas.clamp(0.0, 1.0);
    canvas.drawPath(
      bolsa,
      _relleno(
        Colors.white.withValues(alpha: (conFondo ? .25 : 0) + .35 * vaho),
      ),
    );
    if (conFondo) {
      canvas.drawPath(bolsa, _trazo(const Color(0xFF94A3B8), 1.2 * s));
      canvas.drawLine(
        p(46, 95),
        p(54, 95),
        _trazo(const Color(0xFFE11D48), 2 * s),
      );
    }
    // Las gotas que se forman dentro de la bolsa.
    final rnd = math.Random(11);
    final cuantas = (vaho * 22).round();
    for (var i = 0; i < 22; i++) {
      final x = 25 + rnd.nextDouble() * 50;
      final y = 36 + rnd.nextDouble() * 50;
      if (i >= cuantas) continue;
      canvas.drawOval(
        Rect.fromCenter(center: p(x, y), width: 2.4 * s, height: 3.2 * s),
        _relleno(_agua.withValues(alpha: .7)),
      );
    }
  }

  @override
  bool shouldRepaint(PintorBolsa old) =>
      old.conFondo != conFondo || old.planta != planta || old.gotas != gotas;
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

/// La planta con sus dos redes de vasos. Mientras [t] va de 0 a 1, la gota
/// de [carga] viaja de [desde] a [hacia] por [vaso].
class PintorVasos extends CustomPainter {
  const PintorVasos({
    required this.carga,
    required this.desde,
    required this.hacia,
    this.vaso,
    this.t = 0,
    this.conFondo = true,
  });

  final String carga;
  final String desde;
  final String hacia;
  final String? vaso;
  final double t;

  final bool conFondo;

  Widget construirEscena() => IlustracionEstatica(
    grupo: 'savia',
    id: 'vasos',
    respaldo: CustomPaint(painter: this),
    sobreImagen: CustomPaint(
      painter: PintorVasos(
        carga: carga,
        desde: desde,
        hacia: hacia,
        vaso: vaso,
        t: t,
        conFondo: false,
      ),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    if (conFondo) {
      // El suelo.
      canvas.drawRect(
        Rect.fromLTRB(0, 92 * s, 100 * s, 110 * s),
        _relleno(const Color(0xFFD7B98E)),
      );
      // Raíces, tallo y ramas.
      for (final (a, b) in [
        (p(50, 96), p(50, 106)),
        (p(50, 98), p(40, 108)),
        (p(50, 98), p(60, 108)),
      ]) {
        canvas.drawLine(a, b, _trazo(const Color(0xFFB08968), 2.4 * s));
      }
      canvas.drawRRect(
        RRect.fromLTRBR(45 * s, 12 * s, 55 * s, 98 * s, Radius.circular(4 * s)),
        _relleno(const Color(0xFF8DB86B)),
      );
      canvas.drawLine(
        p(50, 40),
        p(28, 36),
        _trazo(const Color(0xFF8DB86B), 5 * s),
      );
      canvas.drawLine(
        p(50, 58),
        p(72, 60),
        _trazo(const Color(0xFF8DB86B), 5 * s),
      );
    }
    // Los dos vasos por todo el tallo.
    for (final (x, color) in [(47.4, colorXilema), (52.6, colorFloema)]) {
      canvas.drawLine(
        p(x, 14),
        p(x, 98),
        _trazo(color.withValues(alpha: .85), 1.4 * s),
      );
    }
    for (final (dy, color) in [(-1.0, colorXilema), (1.0, colorFloema)]) {
      canvas.drawLine(
        p(48, 40 + dy),
        p(28, 36 + dy),
        _trazo(color.withValues(alpha: .7), 1 * s),
      );
      canvas.drawLine(
        p(52, 58 + dy),
        p(72, 60 + dy),
        _trazo(color.withValues(alpha: .7), 1 * s),
      );
    }
    if (conFondo) {
      // Hojas, fruto y brote.
      for (final (x, y, a) in const [
        (26.0, 36.0, math.pi + .3),
        (26.0, 36.0, math.pi - .6),
        (30.0, 37.0, math.pi + 1.1),
      ]) {
        _hoja(canvas, p(x, y), 18 * s, a);
      }
      canvas.drawCircle(p(76, 66), 7 * s, _relleno(const Color(0xFFE53935)));
      canvas.drawCircle(
        p(74, 64),
        1.8 * s,
        _relleno(Colors.white.withValues(alpha: .6)),
      );
      _hoja(
        canvas,
        p(50, 12),
        8 * s,
        -math.pi / 2 - .4,
        color: const Color(0xFF9CCC65),
      );
      _hoja(
        canvas,
        p(50, 12),
        8 * s,
        -math.pi / 2 + .4,
        color: const Color(0xFF9CCC65),
      );
    }
    // La gota de savia.
    final color = carga == 'agua' ? _agua : _azucar;
    final v = vaso;
    Offset donde;
    if (v != null && t > 0) {
      final m = caminoSavia(desde, hacia, v, s).computeMetrics().first;
      donde = m.getTangentForOffset(m.length * _ease(t))!.position;
      canvas.drawPath(
        m.extractPath(0, m.length * _ease(t)),
        _trazo(color, 2.4 * s),
      );
    } else {
      donde = sitiosPlantaSavia[desde]!.$1 * s;
    }
    // El destino, marcado con un aro.
    canvas.drawCircle(
      sitiosPlantaSavia[hacia]!.$1 * s,
      7.5 * s,
      _trazo(const Color(0xFF0F172A).withValues(alpha: .55), 1 * s),
    );
    canvas.drawCircle(donde, 4.2 * s, _relleno(color));
    canvas.drawCircle(donde, 4.2 * s, _trazo(Colors.white, 1 * s));
  }

  @override
  bool shouldRepaint(PintorVasos old) =>
      old.conFondo != conFondo ||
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

  Widget construirEscena() {
    final resultado = this.resultado;
    final t = resultado == null || resultado == 'igual' ? 0.0 : _ease(progreso);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (t < 1)
          Opacity(
            opacity: 1 - t,
            child: const IlustracionEstatica(
              grupo: 'savia',
              id: 'anillado-igual',
              ajuste: BoxFit.contain,
              respaldo: CustomPaint(painter: PintorAnillado()),
            ),
          ),
        if (t > 0)
          Opacity(
            opacity: t,
            child: IlustracionEstatica(
              grupo: 'savia',
              id: 'anillado-$resultado',
              ajuste: BoxFit.contain,
              respaldo: CustomPaint(painter: this),
            ),
          ),
      ],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final t = resultado == null ? 0.0 : _ease(progreso);
    final seca = resultado == 'seca' ? t : 0.0;
    final bulto = resultado == 'abultada' ? t : 0.0;
    // El suelo.
    canvas.drawRect(
      Rect.fromLTRB(0, 100 * s, 100 * s, 110 * s),
      _relleno(const Color(0xFFD7B98E)),
    );
    const corteza = Color(0xFF8D6E63);
    const madera = Color(0xFFF3DFC1);
    // El tronco con el bulto justo encima del anillo.
    final tronco = Path()
      ..moveTo(45 * s, 100 * s)
      ..lineTo(45 * s, 66 * s)
      ..quadraticBezierTo((45 - 5 * bulto) * s, 60 * s, 45 * s, 54 * s)
      ..lineTo(46 * s, 30 * s)
      ..lineTo(54 * s, 30 * s)
      ..lineTo(55 * s, 54 * s)
      ..quadraticBezierTo((55 + 5 * bulto) * s, 60 * s, 55 * s, 66 * s)
      ..lineTo(55 * s, 100 * s)
      ..close();
    canvas.drawPath(tronco, _relleno(corteza));
    // El anillo sin corteza: se ve la madera.
    canvas.drawRect(
      Rect.fromLTRB(45.6 * s, 66 * s, 54.4 * s, 74 * s),
      _relleno(madera),
    );
    canvas.drawLine(
      p(45.6, 66),
      p(54.4, 66),
      _trazo(const Color(0xFF5D4037), .8 * s),
    );
    canvas.drawLine(
      p(45.6, 74),
      p(54.4, 74),
      _trazo(const Color(0xFF5D4037), .8 * s),
    );
    // La copa.
    final hoja = Color.lerp(_verde, const Color(0xFFB08850), seca)!;
    for (final (x, y, r) in const [
      (50.0, 20.0, 18.0),
      (32.0, 30.0, 14.0),
      (68.0, 30.0, 14.0),
      (40.0, 12.0, 12.0),
      (60.0, 12.0, 12.0),
    ]) {
      canvas.drawCircle(
        p(x, y + 4 * seca),
        r * s * (1 - .15 * seca),
        _relleno(hoja),
      );
    }
    // Hojas secas caídas en el suelo.
    if (seca > 0) {
      for (final x in const [20.0, 34.0, 66.0, 80.0]) {
        _hoja(
          canvas,
          p(x, 102),
          7 * s * seca,
          .3,
          color: const Color(0xFFB08850),
          nervio: const Color(0xFF8D6E63),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorAnillado old) =>
      old.resultado != resultado || old.progreso != progreso;
}

// --- Difícil: los gases de la hoja ---

/// Una hoja grande de día o de noche con las flechas de los gases que ya se
/// han tocado. [nuevo] es el gas que está apareciendo, con su [t].
class PintorHojaGases extends CustomPainter {
  const PintorHojaGases({
    required this.momento,
    this.gases = const {},
    this.nuevo,
    this.t = 0,
    this.conFondo = true,
  });

  final String momento;
  final Set<String> gases;
  final String? nuevo;
  final double t;

  final bool conFondo;

  Widget construirEscena() => IlustracionEstatica(
    grupo: 'savia',
    id: 'hoja-$momento',
    respaldo: CustomPaint(painter: this),
    sobreImagen: CustomPaint(
      painter: PintorHojaGases(
        momento: momento,
        gases: gases,
        nuevo: nuevo,
        t: t,
        conFondo: false,
      ),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final dia = momento == 'dia';
    if (conFondo) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, 0, 100 * s, 70 * s, Radius.circular(10 * s)),
        _relleno(dia ? const Color(0xFFBFE3FF) : const Color(0xFF1E293B)),
      );
      if (dia) {
        canvas.drawCircle(p(86, 14), 8 * s, _relleno(const Color(0xFFFBBF24)));
      } else {
        canvas.drawCircle(p(86, 14), 7 * s, _relleno(const Color(0xFFF1F5F9)));
        canvas.drawCircle(p(89, 11), 6 * s, _relleno(const Color(0xFF1E293B)));
        for (final (x, y) in const [
          (12.0, 10.0),
          (30.0, 6.0),
          (64.0, 9.0),
          (74.0, 24.0),
        ]) {
          canvas.drawCircle(p(x, y), .8 * s, _relleno(Colors.white));
        }
      }
      // La hoja con sus estomas.
      _hoja(
        canvas,
        p(14, 40),
        72 * s,
        0,
        color: dia ? _verde : const Color(0xFF2F6B3A),
        nervio: _verdeOscuro,
      );
      for (final (x, y) in const [(36.0, 36.0), (50.0, 44.0), (62.0, 37.0)]) {
        canvas.drawOval(
          Rect.fromCenter(center: p(x, y), width: 4 * s, height: 2.4 * s),
          _relleno(const Color(0xFF1B5E20)),
        );
      }
    }
    // Las flechas: las de entrar por arriba, las de salir por abajo.
    void flecha(String gas, double aparece) {
      final entra = gas.endsWith('entra');
      final o2 = gas.startsWith('o2');
      final x = o2 ? 38.0 : 60.0;
      final color = o2 ? const Color(0xFF0EA5E9) : const Color(0xFF94A3B8);
      final (y0, y1) = entra ? (8.0, 32.0) : (48.0, 66.0);
      final fin = y0 + (y1 - y0) * aparece;
      canvas.drawLine(p(x, y0), p(x, fin), _trazo(color, 2.4 * s));
      // El nombre del gas junto a la flecha.
      final nombre = TextPainter(
        text: TextSpan(
          text: o2 ? 'O₂' : 'CO₂',
          style: TextStyle(
            color: dia ? const Color(0xFF0F172A) : Colors.white,
            fontSize: 5 * s,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      nombre.paint(
        canvas,
        p(x + 3, (y0 + fin) / 2) - Offset(0, nombre.height / 2),
      );
      final dir = 1.0;
      canvas.drawPath(
        Path()
          ..moveTo(x * s, (fin + 2 * dir) * s)
          ..lineTo((x - 3) * s, (fin - 2 * dir) * s)
          ..lineTo((x + 3) * s, (fin - 2 * dir) * s)
          ..close(),
        _relleno(color),
      );
    }

    for (final g in gases) {
      flecha(g, 1);
    }
    final n = nuevo;
    if (n != null && !gases.contains(n)) flecha(n, _ease(t));
  }

  @override
  bool shouldRepaint(PintorHojaGases old) =>
      old.conFondo != conFondo ||
      old.momento != momento ||
      old.gases.length != gases.length ||
      old.nuevo != nuevo ||
      old.t != t;
}
