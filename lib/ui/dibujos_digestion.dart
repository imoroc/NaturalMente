import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

// Dibujos de «El viaje de la comida». El cuerpo es una lámina de 300×400:
// la silueta, la cabeza, el hígado y los tubos que unen los órganos se pintan
// con código; la boca, los pulmones, el corazón, el estómago y los intestinos
// son las mismas ilustraciones que sus cromos y sus paradas. Las paradas por
// las que ya ha pasado la comida se ven vivas y el resto queda en tono suave,
// sin adelantar cuál es la siguiente.

const _lienzo = Size(300, 400);

/// Zonas que se pueden tocar, en el orden en que se comprueban.
const _zonas = <String, Rect>{
  'boca': Rect.fromLTWH(120, 78, 60, 36),
  'esofago': Rect.fromLTWH(136, 114, 28, 118),
  'corazon': Rect.fromLTWH(160, 180, 46, 50),
  'pulmones': Rect.fromLTWH(82, 132, 136, 112),
  'estomago': Rect.fromLTWH(134, 232, 82, 70),
  'barriga': Rect.fromLTWH(66, 232, 168, 156),
  'intestino-delgado': Rect.fromLTWH(104, 316, 94, 62),
  'intestino-grueso': Rect.fromLTWH(74, 284, 152, 102),
  'intestino': Rect.fromLTWH(74, 284, 152, 102),
};

/// Dónde se dibuja el bocado en cada parada (o en el plato si no ha salido).
const _posiciones = <String, Offset>{
  'plato': Offset(256, 40),
  'boca': Offset(150, 96),
  'esofago': Offset(150, 172),
  'estomago': Offset(182, 272),
  'barriga': Offset(182, 272),
  'intestino': Offset(152, 348),
  'intestino-delgado': Offset(152, 348),
  'intestino-grueso': Offset(214, 334),
};

// Dónde va cada ilustración sobre el lienzo.
const _sitioBoca = Rect.fromLTWH(127, 81, 46, 32);
const _sitioPulmones = Rect.fromLTWH(84, 120, 132, 132);
const _sitioCorazon = Rect.fromLTWH(154, 176, 56, 56);
const _sitioEstomago = Rect.fromLTWH(132, 230, 80, 80);
const _sitioGrueso = Rect.fromLTWH(75, 280, 150, 108);
const _sitioDelgado = Rect.fromLTWH(104, 314, 96, 68);

/// Zona del cuerpo que hay en [local] entre las [activas], o null.
String? zonaDigestiva(Offset local, Size tamano, Iterable<String> activas) {
  final escala = math.min(
    tamano.width / _lienzo.width,
    tamano.height / _lienzo.height,
  );
  final dx = (tamano.width - _lienzo.width * escala) / 2;
  final dy = (tamano.height - _lienzo.height * escala) / 2;
  final punto = Offset((local.dx - dx) / escala, (local.dy - dy) / escala);
  for (final entrada in _zonas.entries) {
    if (activas.contains(entrada.key) && entrada.value.contains(punto)) {
      return entrada.key;
    }
  }
  return null;
}

/// Si un tramo del aparato digestivo ya ha recibido la comida.
bool _encendido(Set<String> alcanzadas, String tramo) => switch (tramo) {
  'boca' => alcanzadas.contains('boca'),
  'esofago' => alcanzadas.contains('esofago') || alcanzadas.contains('barriga'),
  'estomago' =>
    alcanzadas.contains('estomago') || alcanzadas.contains('barriga'),
  'delgado' =>
    alcanzadas.contains('intestino') ||
        alcanzadas.contains('intestino-delgado') ||
        alcanzadas.contains('barriga'),
  'grueso' =>
    alcanzadas.contains('intestino') ||
        alcanzadas.contains('intestino-grueso') ||
        alcanzadas.contains('barriga'),
  _ => true,
};

class DiagramaDigestivo extends StatelessWidget {
  const DiagramaDigestivo({
    required this.activas,
    required this.alcanzadas,
    required this.posicion,
    required this.estadoBocado,
    required this.onElegir,
    this.resaltado,
    this.fallo = false,
    this.etiqueta = '',
    super.key,
  });

  final List<String> activas;
  final Set<String> alcanzadas;
  final String? posicion;
  final String estadoBocado;
  final String? resaltado;
  final bool fallo;
  final String etiqueta;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final reducido = MediaQuery.disableAnimationsOf(context);
    return AspectRatio(
      aspectRatio: _lienzo.width / _lienzo.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tamano = constraints.biggest;
          final escala = math.min(
            tamano.width / _lienzo.width,
            tamano.height / _lienzo.height,
          );
          final origen = Offset(
            (tamano.width - _lienzo.width * escala) / 2,
            (tamano.height - _lienzo.height * escala) / 2,
          );
          Rect aLocal(Rect r) => Rect.fromLTWH(
            origen.dx + r.left * escala,
            origen.dy + r.top * escala,
            r.width * escala,
            r.height * escala,
          );
          bool vivo(String tramo) => _encendido(alcanzadas, tramo);
          Widget capa(CustomPainter pintor) =>
              Positioned.fill(child: CustomPaint(painter: pintor));
          Widget organo(Rect sitio, Widget dibujo, {bool encendido = true}) =>
              Positioned.fromRect(
                rect: aLocal(sitio),
                child: Opacity(opacity: encendido ? 1 : .4, child: dibujo),
              );
          Widget ilustracion(String ruta) => Image.asset(
            ruta,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            frameBuilder: aparicionSuave,
          );
          void elegirEn(Offset local) {
            final zona = zonaDigestiva(local, tamano, activas);
            if (zona != null) onElegir(zona);
          }

          return DragTarget<String>(
            onWillAcceptWithDetails: (detalles) => detalles.data == 'bocado',
            onAcceptWithDetails: (detalles) {
              final caja = context.findRenderObject() as RenderBox?;
              if (caja != null) elegirEn(caja.globalToLocal(detalles.offset));
            },
            builder: (context, candidatos, _) {
              final arrastrando = candidatos.isNotEmpty;
              final lado = (arrastrando ? 40.0 : 32.0) * escala;
              return GestureDetector(
                onTapUp: (detalles) => elegirEn(detalles.localPosition),
                child: Semantics(
                  label: etiqueta,
                  image: true,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      capa(const _PintorCuerpo()),
                      organo(_sitioPulmones, arteWebp('pulmones')),
                      capa(_PintorTubo('esofago', encendido: vivo('esofago'))),
                      organo(_sitioCorazon, arteWebp('corazon')),
                      organo(
                        _sitioGrueso,
                        ilustracion(
                          'assets/ilustraciones/paradas/intestino-grueso.webp',
                        ),
                        encendido: vivo('grueso'),
                      ),
                      organo(
                        _sitioDelgado,
                        ilustracion(
                          'assets/ilustraciones/paradas/intestino-delgado.webp',
                        ),
                        encendido: vivo('delgado'),
                      ),
                      capa(_PintorTubo('duodeno', encendido: vivo('delgado'))),
                      organo(
                        _sitioEstomago,
                        arteWebp('estomago'),
                        encendido: vivo('estomago'),
                      ),
                      // La boca se ve siempre un poco: es parte de la cara.
                      Positioned.fromRect(
                        rect: aLocal(_sitioBoca),
                        child: Opacity(
                          opacity: vivo('boca') ? 1 : .7,
                          child: ilustracion(
                            'assets/ilustraciones/paradas/boca.webp',
                          ),
                        ),
                      ),
                      capa(
                        _PintorFrente(
                          resaltado: resaltado,
                          fallo: fallo,
                          enPlato: posicion == null,
                          arrastrando: arrastrando,
                        ),
                      ),
                      TweenAnimationBuilder<Offset>(
                        tween: Tween(end: _posiciones[posicion ?? 'plato']),
                        duration: Duration(milliseconds: reducido ? 0 : 450),
                        curve: Curves.easeInOut,
                        builder: (context, bocado, _) => Positioned(
                          left: origen.dx + bocado.dx * escala - lado / 2,
                          top: origen.dy + bocado.dy * escala - lado / 2,
                          width: lado,
                          height: lado,
                          child: IgnorePointer(
                            child: DibujoBocado(
                              estado: estadoBocado,
                              tamano: lado,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Pinta en el lienzo de 300×400, centrado y a escala en [size].
void _enLienzo(Canvas canvas, Size size, void Function(Canvas) pintar) {
  final escala = math.min(
    size.width / _lienzo.width,
    size.height / _lienzo.height,
  );
  canvas.save();
  canvas.translate(
    (size.width - _lienzo.width * escala) / 2,
    (size.height - _lienzo.height * escala) / 2,
  );
  canvas.scale(escala);
  pintar(canvas);
  canvas.restore();
}

/// La silueta, la cabeza y el hígado: el fondo que no cambia.
class _PintorCuerpo extends CustomPainter {
  const _PintorCuerpo();

  @override
  void paint(Canvas canvas, Size size) => _enLienzo(canvas, size, (canvas) {
    _brazos(canvas);
    _tronco(canvas);
    _cabeza(canvas);
    _higado(canvas);
  });

  @override
  bool shouldRepaint(covariant _PintorCuerpo old) => false;
}

/// Un tubo del aparato digestivo que une dos ilustraciones.
class _PintorTubo extends CustomPainter {
  const _PintorTubo(this.tramo, {required this.encendido});

  final String tramo;
  final bool encendido;

  @override
  void paint(Canvas canvas, Size size) => _enLienzo(canvas, size, (canvas) {
    if (tramo == 'esofago') {
      // De la garganta baja recto entre los pulmones, por detrás del
      // corazón, y se curva hasta la entrada del estómago.
      final esofago = Path()
        ..moveTo(150, 106)
        ..lineTo(150, 214)
        ..quadraticBezierTo(151, 230, 166, 237);
      _tubo(canvas, esofago, 10, encendido, anillos: true);
    } else {
      // La salida del estómago (el duodeno) hasta el intestino delgado.
      final duodeno = Path()
        ..moveTo(143, 300)
        ..cubicTo(142, 316, 124, 314, 118, 330);
      _tubo(canvas, duodeno, 8, encendido);
    }
  });

  @override
  bool shouldRepaint(covariant _PintorTubo old) =>
      old.tramo != tramo || old.encendido != encendido;
}

/// El plato y el marco de la parada elegida, por encima de los órganos.
class _PintorFrente extends CustomPainter {
  const _PintorFrente({
    required this.resaltado,
    required this.fallo,
    required this.enPlato,
    required this.arrastrando,
  });

  final String? resaltado;
  final bool fallo;
  final bool enPlato;
  final bool arrastrando;

  @override
  void paint(Canvas canvas, Size size) => _enLienzo(canvas, size, (canvas) {
    final zona = resaltado == null ? null : _zonas[resaltado];
    if (zona != null) {
      final color = fallo ? const Color(0xFFFF9F1C) : const Color(0xFF22C55E);
      final marco = RRect.fromRectAndRadius(
        zona.inflate(3),
        const Radius.circular(14),
      );
      canvas.drawRRect(marco, _relleno(color.withValues(alpha: .14)));
      canvas.drawRRect(marco, _trazo(color, 3));
    }
    if (enPlato) _plato(canvas);
    if (arrastrando) {
      // Mientras se arrastra, el cuerpo se enmarca para decir «suéltala aquí».
      final marco = RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 4, 292, 392),
        const Radius.circular(22),
      );
      canvas.drawRRect(marco, _trazo(const Color(0xFF0EA5E9), 3));
    }
  });

  @override
  bool shouldRepaint(covariant _PintorFrente old) =>
      old.resaltado != resaltado ||
      old.fallo != fallo ||
      old.enPlato != enPlato ||
      old.arrastrando != arrastrando;
}

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _degradado(
  Rect zona,
  List<Color> colores, {
  Alignment desde = Alignment.topLeft,
  Alignment hasta = Alignment.bottomRight,
}) => Paint()
  ..shader = LinearGradient(
    begin: desde,
    end: hasta,
    colors: colores,
  ).createShader(zona);

/// Lo que aún no ha recorrido la comida se ve suave, como en una lámina.
Color _suave(Color color, bool encendido) =>
    encendido ? color : Color.lerp(color, const Color(0xFFF5EDE3), .6)!;

const _piel = [Color(0xFFFFE7CC), Color(0xFFF6C79E)];
const _bordePiel = Color(0xFFA36E49);

/// Un tubo con el mismo estilo que las ilustraciones: borde granate, carne
/// rosada, un brillo a un lado y, en el esófago, los anillos de músculo.
void _tubo(
  Canvas canvas,
  Path camino,
  double ancho,
  bool encendido, {
  bool anillos = false,
}) {
  final borde = _suave(const Color(0xFF8A2E22), encendido);
  canvas.drawPath(camino, _trazo(borde, ancho + 3.4));
  canvas.drawPath(
    camino,
    _trazo(_suave(const Color(0xFFEE8E80), encendido), ancho),
  );
  canvas.save();
  canvas.translate(-ancho * .2, 0);
  canvas.drawPath(
    camino,
    _trazo(
      _suave(const Color(0xFFF9C4B8), encendido).withValues(alpha: .9),
      ancho * .3,
    ),
  );
  canvas.restore();
  if (!anillos) return;
  for (final metrica in camino.computeMetrics()) {
    for (var d = 14.0; d < metrica.length - 6; d += 12) {
      final t = metrica.getTangentForOffset(d);
      if (t == null) continue;
      final normal = Offset(-t.vector.dy, t.vector.dx) * (ancho / 2);
      canvas.drawLine(
        t.position - normal,
        t.position + normal,
        _trazo(borde.withValues(alpha: .35), 1.2),
      );
    }
  }
}

void _brazos(Canvas canvas) {
  for (final lado in const [-1.0, 1.0]) {
    double x(double v) => 150 + lado * (v - 150);
    final brazo = Path()
      ..moveTo(x(60), 146)
      ..quadraticBezierTo(x(38), 200, x(36), 300);
    canvas.drawPath(brazo, _trazo(_bordePiel, 29));
    canvas.drawPath(brazo, _trazo(const Color(0xFFF8D2AE), 24.4));
    // La mano, cerrada.
    canvas.drawCircle(Offset(x(36), 306), 14, _relleno(_bordePiel));
    canvas.drawCircle(
      Offset(x(36), 306),
      11.6,
      _relleno(const Color(0xFFF8D2AE)),
    );
  }
}

void _tronco(Canvas canvas) {
  // El cuello, con la sombra de la barbilla.
  final cuello = RRect.fromRectAndRadius(
    const Rect.fromLTWH(130, 98, 40, 40),
    const Radius.circular(8),
  );
  canvas.drawRRect(
    cuello,
    _degradado(
      cuello.outerRect,
      _piel,
      desde: Alignment.centerLeft,
      hasta: Alignment.centerRight,
    ),
  );
  canvas.drawRRect(cuello, _trazo(_bordePiel, 2.2));
  final tronco = Path()
    ..moveTo(128, 128)
    ..lineTo(172, 128)
    ..cubicTo(226, 130, 252, 146, 254, 184)
    ..lineTo(248, 356)
    ..cubicTo(246, 386, 214, 396, 150, 396)
    ..cubicTo(86, 396, 54, 386, 52, 356)
    ..lineTo(46, 184)
    ..cubicTo(48, 146, 74, 130, 128, 128)
    ..close();
  canvas.drawPath(tronco, _degradado(tronco.getBounds(), _piel));
  canvas.drawPath(tronco, _trazo(_bordePiel, 2.6));
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(150, 126), width: 44, height: 12),
    _relleno(const Color(0x33A36E49)),
  );
  // La lámina abierta: el interior del cuerpo.
  final ventana = RRect.fromRectAndRadius(
    const Rect.fromLTWH(62, 136, 176, 252),
    const Radius.circular(38),
  );
  canvas.drawRRect(
    ventana,
    _degradado(ventana.outerRect, const [Color(0xFFFFF4EC), Color(0xFFFBE0D2)]),
  );
  canvas.drawRRect(ventana, _trazo(const Color(0xFFD9A784), 2));
  // Las costillas asoman por los lados del pecho.
  for (var i = 0; i < 4; i++) {
    final y = 150.0 + i * 22;
    for (final lado in const [-1.0, 1.0]) {
      double x(double v) => 150 + lado * (v - 150);
      final costilla = Path()
        ..moveTo(x(140), y)
        ..quadraticBezierTo(x(80), y - 6, x(70), y + 18);
      canvas.drawPath(costilla, _trazo(const Color(0x40C08B6A), 4));
    }
  }
  // El diafragma, bajo los pulmones.
  final diafragma = Path()
    ..moveTo(66, 256)
    ..quadraticBezierTo(150, 226, 234, 256);
  canvas.drawPath(diafragma, _trazo(const Color(0x66D98F7A), 3));
}

void _cabeza(Canvas canvas) {
  // Orejas.
  for (final lado in const [-1.0, 1.0]) {
    final centro = Offset(150 + lado * 57, 66);
    final oreja = Rect.fromCenter(center: centro, width: 18, height: 28);
    canvas.drawOval(oreja, _relleno(const Color(0xFFF3C29A)));
    canvas.drawOval(oreja, _trazo(_bordePiel, 2.2));
    canvas.drawArc(
      oreja.deflate(4.5),
      lado < 0 ? math.pi * .6 : -math.pi * .4,
      math.pi * .8,
      false,
      _trazo(const Color(0x88A36E49), 1.6),
    );
  }
  final cabeza = Rect.fromCenter(
    center: const Offset(150, 62),
    width: 116,
    height: 112,
  );
  canvas.drawOval(cabeza, _degradado(cabeza, _piel));
  canvas.drawOval(cabeza, _trazo(_bordePiel, 2.6));
  // Pelo con flequillo.
  final pelo = Path()
    ..moveTo(88, 72)
    ..cubicTo(72, -18, 228, -18, 212, 72)
    ..quadraticBezierTo(206, 50, 188, 42)
    ..quadraticBezierTo(180, 54, 166, 46)
    ..quadraticBezierTo(152, 56, 138, 44)
    ..quadraticBezierTo(124, 54, 112, 43)
    ..quadraticBezierTo(94, 50, 88, 72)
    ..close();
  canvas.drawPath(
    pelo,
    _degradado(pelo.getBounds(), const [Color(0xFF8B5A3C), Color(0xFF5C3A24)]),
  );
  canvas.drawPath(pelo, _trazo(const Color(0xFF3F2716), 2.2));
  final brillo = Path()
    ..moveTo(112, 22)
    ..quadraticBezierTo(138, 10, 166, 14);
  canvas.drawPath(brillo, _trazo(const Color(0x55FFFFFF), 4));
  // Cejas, ojos, nariz y mofletes.
  for (final lado in const [-1.0, 1.0]) {
    final x = 150 + lado * 22;
    final ceja = Path()
      ..moveTo(x - 8, 53)
      ..quadraticBezierTo(x, 48, x + 8, 53);
    canvas.drawPath(ceja, _trazo(const Color(0xFF5C3A24), 2.4));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 63), width: 12, height: 13),
      _relleno(Colors.white),
    );
    canvas.drawCircle(Offset(x, 64), 4.4, _relleno(const Color(0xFF1E293B)));
    canvas.drawCircle(Offset(x + 1.6, 62.2), 1.5, _relleno(Colors.white));
    canvas.drawCircle(
      Offset(150 + lado * 36, 82),
      8,
      _relleno(const Color(0x33F43F5E)),
    );
  }
  final nariz = Path()
    ..moveTo(146, 74)
    ..quadraticBezierTo(150, 79, 154, 74);
  canvas.drawPath(nariz, _trazo(const Color(0xAAA36E49), 2));
}

/// El hígado: no es una parada, pero ayuda a situar el estómago.
void _higado(Canvas canvas) {
  final higado = Path()
    ..moveTo(70, 256)
    ..cubicTo(78, 238, 134, 232, 172, 244)
    ..quadraticBezierTo(150, 262, 120, 280)
    ..cubicTo(98, 292, 72, 284, 70, 256)
    ..close();
  canvas.drawPath(
    higado,
    _degradado(higado.getBounds(), const [
      Color(0xFFCB7A6A),
      Color(0xFFA9574A),
    ]),
  );
  canvas.drawPath(higado, _trazo(const Color(0xFF7A3328), 2));
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(112, 278), width: 13, height: 9),
    _relleno(const Color(0xFF8DBF6A)),
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(112, 278), width: 13, height: 9),
    _trazo(const Color(0xFF4D7A33), 1.4),
  );
}

void _plato(Canvas canvas) {
  const centro = Offset(256, 54);
  canvas.drawOval(
    Rect.fromCenter(center: centro + const Offset(0, 4), width: 64, height: 18),
    _relleno(const Color(0x22000000)),
  );
  final plato = Rect.fromCenter(center: centro, width: 62, height: 18);
  canvas.drawOval(
    plato,
    _degradado(plato, const [Color(0xFFFFFFFF), Color(0xFFE2E8F0)]),
  );
  canvas.drawOval(plato, _trazo(const Color(0xFF94A3B8), 1.6));
  canvas.drawOval(plato.deflate(7), _trazo(const Color(0xFFCBD5E1), 1.2));
}

/// Pinta el bocado según cómo va: entero, en trozos, en bola, en papilla,
/// convertido en nutrientes o en restos. Es el respaldo de las ilustraciones.
void pintarBocado(Canvas canvas, Offset c, String estado, double r) {
  switch (estado) {
    case 'entero':
      final manzana = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r,
        _degradado(manzana, const [Color(0xFFF87171), Color(0xFFB91C1C)]),
      );
      canvas.drawCircle(c, r, _trazo(const Color(0xFF7F1D1D), 1.6));
      canvas.drawCircle(
        c + Offset(-r * .4, -r * .4),
        r * .2,
        _relleno(const Color(0x88FFFFFF)),
      );
      canvas.drawLine(
        c + Offset(0, -r * .8),
        c + Offset(-r * .15, -r * 1.35),
        _trazo(const Color(0xFF78350F), 2),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(r * .35, -r * 1.2),
          width: r * .8,
          height: r * .4,
        ),
        _relleno(const Color(0xFF22C55E)),
      );
    case 'trozos':
      for (final d in [
        Offset(-r * .5, 0),
        Offset(r * .45, -r * .3),
        Offset(r * .2, r * .5),
      ]) {
        canvas.drawCircle(c + d, r * .45, _relleno(const Color(0xFFFEF3C7)));
        canvas.drawCircle(c + d, r * .45, _trazo(const Color(0xFFEF4444), 1.6));
      }
    case 'bola':
      canvas.drawCircle(c, r * .8, _relleno(const Color(0xFFFCD9A8)));
      canvas.drawCircle(c, r * .8, _trazo(const Color(0xFFB45309), 1.6));
      canvas.drawCircle(
        c + Offset(-r * .25, -r * .25),
        r * .2,
        _relleno(Colors.white70),
      );
    case 'papilla':
      final mancha = Path()
        ..moveTo(c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx - r, c.dy - r * .9, c.dx, c.dy - r * .7)
        ..quadraticBezierTo(
          c.dx + r * 1.1,
          c.dy - r * .8,
          c.dx + r,
          c.dy + r * .1,
        )
        ..quadraticBezierTo(
          c.dx + r * .7,
          c.dy + r * .9,
          c.dx - r * .1,
          c.dy + r * .7,
        )
        ..quadraticBezierTo(c.dx - r * 1.1, c.dy + r * .8, c.dx - r, c.dy)
        ..close();
      canvas.drawPath(mancha, _relleno(const Color(0xFFFDE68A)));
      canvas.drawPath(mancha, _trazo(const Color(0xFFCA8A04), 1.6));
    case 'nutrientes':
      // Bolitas de colores que brillan: lo que pasa a la sangre.
      const colores = [
        Color(0xFFFACC15),
        Color(0xFF22C55E),
        Color(0xFFEF4444),
        Color(0xFF3B82F6),
        Color(0xFFF97316),
      ];
      canvas.drawCircle(
        c,
        r * 1.15,
        Paint()
          ..shader = ui.Gradient.radial(c, r * 1.15, const [
            Color(0x55FDE68A),
            Color(0x00FDE68A),
          ]),
      );
      for (var i = 0; i < colores.length; i++) {
        final angulo = i * 2 * math.pi / colores.length - math.pi / 2;
        final p = c + Offset(math.cos(angulo), math.sin(angulo)) * r * .62;
        canvas.drawCircle(p, r * .3, _relleno(colores[i]));
        canvas.drawCircle(p, r * .3, _trazo(const Color(0x55000000), 1));
        canvas.drawCircle(
          p + Offset(-r * .08, -r * .08),
          r * .09,
          _relleno(const Color(0xCCFFFFFF)),
        );
      }
      canvas.drawCircle(c, r * .22, _relleno(const Color(0xFFA855F7)));
    default:
      // Los restos que no se aprovechan.
      for (final d in [
        Offset(-r * .35, r * .1),
        Offset(r * .3, -r * .05),
        Offset(0, r * .45),
      ]) {
        final trozo = Rect.fromCenter(
          center: c + d,
          width: r * .95,
          height: r * .7,
        );
        canvas.drawOval(
          trozo,
          _degradado(trozo, const [Color(0xFFA16207), Color(0xFF78350F)]),
        );
        canvas.drawOval(trozo, _trazo(const Color(0xFF451A03), 1.2));
      }
  }
}

class DibujoBocado extends StatelessWidget {
  const DibujoBocado({required this.estado, this.tamano = 40, super.key});

  final String estado;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'bocados',
      id: estado,
      respaldo: CustomPaint(painter: _PintorBocado(estado)),
    ),
  );
}

class _PintorBocado extends CustomPainter {
  const _PintorBocado(this.estado);

  final String estado;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width, size.height) * .32;
    pintarBocado(
      canvas,
      size.center(Offset.zero) + Offset(0, r * .1),
      estado,
      r,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorBocado old) => old.estado != estado;
}

/// Icono de una parada o de un despiste: la misma ilustración que se ve en
/// el cuerpo.
class IconoParada extends StatelessWidget {
  const IconoParada({
    required this.id,
    this.tamano = 48,
    this.sinFondo = false,
    super.key,
  });

  final bool sinFondo;

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          sinFondo ? const Color(0x00000000) : const Color(0xFFFFF7F0),
        ),
        borderRadius: BorderRadius.circular(tamano * .28),
        border: sinFondo
            ? null
            : Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFF5C59A)),
                width: 2,
              ),
      ),
      padding: sinFondo ? EdgeInsets.zero : EdgeInsets.all(tamano * .08),
      child: switch (id) {
        'pulmones' || 'corazon' || 'estomago' => arteWebp(id),
        'aparato' => arteWebp('aparato-digestivo'),
        _ => IlustracionEstatica(
          grupo: 'paradas',
          id: id,
          respaldo: CustomPaint(painter: _PintorIconoParada(id)),
        ),
      },
    );
  }
}

/// Respaldo por si falta la ilustración de una parada: su tubo dibujado.
class _PintorIconoParada extends CustomPainter {
  const _PintorIconoParada(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final camino = switch (id) {
      'esofago' =>
        Path()
          ..moveTo(w * .5, h * .1)
          ..lineTo(w * .5, h * .9),
      'boca' =>
        Path()
          ..moveTo(w * .2, h * .5)
          ..quadraticBezierTo(w * .5, h * .8, w * .8, h * .5),
      _ =>
        Path()
          ..moveTo(w * .2, h * .3)
          ..cubicTo(w * .9, h * .2, w * .1, h * .7, w * .8, h * .75),
    };
    _tubo(canvas, camino, w * .14, true, anillos: id == 'esofago');
  }

  @override
  bool shouldRepaint(covariant _PintorIconoParada old) => old.id != id;
}
