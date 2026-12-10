import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/carrera.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';

// Dibujos de «Carrera de relevos»: los corredores, la lupa de Difícil y el
// fondo de cada tramo de la pista.

/// Animales que ya están dibujados para el santuario y no en los juegos nuevos.
const _delSantuario = {'serpiente', 'pinguino', 'delfin'};

class DibujoCorredor extends StatelessWidget {
  const DibujoCorredor({required this.id, this.tamano = 64, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (_delSantuario.contains(id)) {
      return SizedBox(
        width: tamano,
        height: tamano,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SpriteEspecieSantuario(id: id, tamano: tamano),
        ),
      );
    }
    return DibujoNuevoJuego(id: id, tamano: tamano);
  }
}

/// Un trozo del dibujo ampliado dentro de un círculo, como si se mirara con
/// la lupa. Solo deja ver la parte del cuerpo que importa.
class LupaParte extends StatelessWidget {
  const LupaParte({
    required this.dibujo,
    required this.lupa,
    this.tamano = 72,
    super.key,
  });

  final String dibujo;
  final LupaCorredor lupa;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final grande = tamano * lupa.zoom;
    final colores = context.coloresNaturales;
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colores.superficie(const Color(0xFFF8FAFC)),
        border: Border.all(
          color: colores.borde(const Color(0xFF475569)),
          width: 3.5,
        ),
      ),
      child: ClipOval(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: tamano / 2 - lupa.x * grande,
              top: tamano / 2 - lupa.y * grande,
              width: grande,
              height: grande,
              child: DibujoCorredor(id: dibujo, tamano: grande),
            ),
            // Brillo del cristal.
            Positioned(
              left: tamano * .16,
              top: tamano * .12,
              child: Container(
                width: tamano * .26,
                height: tamano * .12,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(tamano),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paisaje del tramo: cielo, prado, agua, cuesta, charcas o tierra.
class FondoTramo extends StatelessWidget {
  const FondoTramo({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final oscuro = context.coloresNaturales.oscuro;
    return CustomPaint(
      foregroundPainter: _SeparadorTramo(oscuro: oscuro),
      child: IlustracionEstatica(
        grupo: 'carrera',
        id: 'tramo-$id',
        tinte: oscuro ? const Color(0x700F172A) : null,
        respaldo: CustomPaint(painter: _PintorTramo(id, oscuro: oscuro)),
      ),
    );
  }
}

/// Icono pequeño del movimiento que pide el tramo.
IconData iconoTramo(String id) => switch (id) {
  'vuela' => Icons.cloud_rounded,
  'anda' => Icons.grass_rounded,
  'nada' => Icons.waves_rounded,
  'trepa' => Icons.terrain_rounded,
  'salta' => Icons.water_drop_rounded,
  'repta' => Icons.gesture_rounded,
  _ => Icons.flag_rounded,
};

class _PintorTramo extends CustomPainter {
  const _PintorTramo(this.id, {required this.oscuro});

  final String id;
  final bool oscuro;

  Color _c(int valor) {
    final color = Color(valor);
    return oscuro ? Color.lerp(color, const Color(0xFF0F172A), .55)! : color;
  }

  Paint _p(int valor, [double alfa = 1]) => Paint()
    ..color = _c(valor).withValues(alpha: alfa)
    ..isAntiAlias = true;

  Paint _trazo(int valor, double ancho, [double alfa = 1]) => _p(valor, alfa)
    ..style = PaintingStyle.stroke
    ..strokeWidth = ancho
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _degradado(Rect rect, List<int> colores, [List<double>? paradas]) =>
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final c in colores) _c(c)],
          stops: paradas,
        ).createShader(rect);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    switch (id) {
      case 'vuela':
        _cielo(canvas, w, h);
      case 'anda':
        _prado(canvas, w, h);
      case 'nada':
        _agua(canvas, w, h);
      case 'trepa':
        _cuesta(canvas, w, h);
      case 'salta':
        _charcas(canvas, w, h);
      case 'repta':
        _tierra(canvas, w, h);
      default:
        canvas.drawRect(Offset.zero & size, _p(0xFFF1F5F9));
    }
    canvas.restore();
  }

  // ── Piezas comunes ─────────────────────────────────────────────────────

  /// Cielo de fondo hasta [hasta] (fracción del alto).
  void _fondoCielo(Canvas canvas, double w, double h, double hasta) {
    final rect = Rect.fromLTWH(0, 0, w, h * hasta + 2);
    canvas.drawRect(rect, _degradado(rect, [0xFF7CC4FA, 0xFFDCF0FD]));
  }

  /// Nube redonda con la panza a la sombra.
  void _nube(Canvas canvas, Offset centro, double r, {double alfa = 1}) {
    final bolas = [
      (Offset(-r * 1.05, r * .25), r * .62),
      (Offset(-r * .35, -r * .2), r * .82),
      (Offset(r * .45, -r * .05), r * .72),
      (Offset(r * 1.1, r * .3), r * .52),
    ];
    var forma = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            centro.dx - r * 1.6,
            centro.dy,
            centro.dx + r * 1.6,
            centro.dy + r * .82,
          ),
          Radius.circular(r * .41),
        ),
      );
    for (final (d, radio) in bolas) {
      forma = Path.combine(
        PathOperation.union,
        forma,
        Path()..addOval(Rect.fromCircle(center: centro + d, radius: radio)),
      );
    }
    canvas.drawPath(
      forma.shift(Offset(0, r * .12)),
      _p(0xFF93C5FD, .35 * alfa),
    );
    canvas.drawPath(forma, _p(0xFFFFFFFF, alfa));
    canvas.save();
    canvas.clipPath(forma);
    canvas.drawRect(
      Rect.fromLTRB(
        centro.dx - r * 2,
        centro.dy + r * .38,
        centro.dx + r * 2,
        centro.dy + r * 1.2,
      ),
      _p(0xFFDBEAFE, alfa),
    );
    canvas.drawCircle(
      centro + Offset(-r * .55, -r * .45),
      r * .32,
      _p(0xFFFFFFFF, alfa),
    );
    canvas.restore();
  }

  /// Mata de hierba de tres o cuatro hojas.
  void _mata(Canvas canvas, Offset base, double alto, int color) {
    final hoja = _trazo(color, math.max(1.2, alto * .16));
    for (final (dx, a) in [(-.5, -.45), (-.15, -.12), (.2, .18), (.5, .5)]) {
      final punta = base + Offset(math.sin(a) * alto * .9 + dx * 2, -alto);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx + dx * alto * .3, base.dy)
          ..quadraticBezierTo(
            base.dx + dx * alto * .3,
            base.dy - alto * .6,
            punta.dx,
            punta.dy,
          ),
        hoja,
      );
    }
  }

  /// Florecilla de cinco pétalos.
  void _flor(Canvas canvas, Offset c, double r, int color) {
    canvas.drawLine(
      c,
      c.translate(0, r * 2.4),
      _trazo(0xFF4D7C0F, math.max(1, r * .35)),
    );
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5 - math.pi / 2;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * .75,
        r * .55,
        _p(color),
      );
    }
    canvas.drawCircle(c, r * .42, _p(0xFFFACC15));
  }

  /// Piedra redondeada con luz arriba y sombra en el suelo.
  void _piedra(
    Canvas canvas,
    Offset c,
    double ancho,
    double alto, {
    int color = 0xFFA8A29E,
    bool sombra = true,
  }) {
    final rect = Rect.fromCenter(center: c, width: ancho, height: alto);
    if (sombra) {
      canvas.drawOval(
        rect.shift(Offset(0, alto * .28)).deflate(alto * .05),
        _p(0xFF000000, .16),
      );
    }
    canvas.drawOval(rect, _p(color));
    canvas.drawOval(
      Rect.fromLTWH(
        rect.left + ancho * .14,
        rect.top + alto * .12,
        ancho * .48,
        alto * .34,
      ),
      _p(0xFFFFFFFF, .32),
    );
    canvas.drawArc(
      rect.deflate(1),
      .3,
      math.pi - .6,
      false,
      _trazo(0xFF57534E, math.max(1, alto * .07), .45),
    );
  }

  // ── Escenarios ─────────────────────────────────────────────────────────

  /// Cielo abierto: sol, nubes y, muy abajo, el campo.
  void _cielo(Canvas canvas, double w, double h) {
    final rect = Offset.zero & Size(w, h);
    canvas.drawRect(
      rect,
      _degradado(rect, [0xFF3B9AF0, 0xFF8CCBFA, 0xFFE3F3FD], [0, .55, 1]),
    );
    // El sol asoma por la esquina, con su halo.
    final sol = Offset(w * .92, h * .3);
    final r = math.min(w, h) * .13;
    canvas.drawCircle(sol, r * 2.6, _p(0xFFFFF7D6, .25));
    canvas.drawCircle(sol, r * 1.7, _p(0xFFFFF2B3, .4));
    canvas.drawCircle(sol, r, _p(0xFFFDE047));
    canvas.drawCircle(sol, r * .7, _p(0xFFFEF08A));
    // Campos lejanos, vistos desde muy arriba.
    final campo = Path()..moveTo(0, h);
    campo.lineTo(0, h * .93);
    campo.quadraticBezierTo(w * .3, h * .88, w * .6, h * .92);
    campo.quadraticBezierTo(w * .85, h * .95, w, h * .9);
    campo
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(campo, _p(0xFF86C98F, .7));
    // Nubes a distintas alturas.
    final u = math.min(w, h);
    _nube(canvas, Offset(w * .3, h * .5), u * .17, alfa: .85);
    _nube(canvas, Offset(w * .78, h * .72), u * .13, alfa: .7);
    _nube(canvas, Offset(w * .12, h * .86), u * .2);
    _nube(canvas, Offset(w * .82, h * .95), u * .16);
    // Dos pájaros lejanos.
    final ave = _trazo(0xFF334155, 1.4, .55);
    for (final (x, y, s) in [(.62, .44, 1.0), (.72, .52, .75)]) {
      final c = Offset(w * x, h * y);
      final a = u * .045 * s;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - a, c.dy - a * .4)
          ..quadraticBezierTo(c.dx - a * .5, c.dy - a * .8, c.dx, c.dy)
          ..quadraticBezierTo(
            c.dx + a * .5,
            c.dy - a * .8,
            c.dx + a,
            c.dy - a * .4,
          ),
        ave,
      );
    }
  }

  /// Prado: colina con árboles al fondo, hierba con flores y el camino.
  void _prado(Canvas canvas, double w, double h) {
    _fondoCielo(canvas, w, h, .5);
    final u = math.min(w, h);
    _nube(canvas, Offset(w * .25, h * .32), u * .1, alfa: .9);
    // Colina del fondo con árboles redondos.
    final colina = Path()
      ..moveTo(0, h * .5)
      ..quadraticBezierTo(w * .35, h * .34, w * .7, h * .42)
      ..quadraticBezierTo(w * .9, h * .46, w, h * .4)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(colina, _p(0xFF86C35A));
    for (final (x, y, r) in [
      (.62, .42, .07),
      (.78, .43, .055),
      (.18, .45, .05),
    ]) {
      final c = Offset(w * x, h * y);
      canvas.drawLine(
        c,
        c.translate(0, u * r * 1.6),
        _trazo(0xFF6B4423, u * .025),
      );
      canvas.drawCircle(c, u * r, _p(0xFF3F7D2C));
      canvas.drawCircle(
        c.translate(-u * r * .3, -u * r * .3),
        u * r * .45,
        _p(0xFF5FA03E),
      );
    }
    // El prado.
    final prado = Path()
      ..moveTo(0, h * .56)
      ..quadraticBezierTo(w * .5, h * .5, w, h * .55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      prado,
      _degradado(Rect.fromLTWH(0, h * .5, w, h * .5), [0xFFA6DB6A, 0xFF6DB33F]),
    );
    // El camino de tierra por donde se corre.
    final camino = Path()
      ..moveTo(0, h * .8)
      ..quadraticBezierTo(w * .5, h * .76, w, h * .8)
      ..lineTo(w, h * .93)
      ..quadraticBezierTo(w * .5, h * .97, 0, h * .93)
      ..close();
    canvas.drawPath(camino, _p(0xFFDDBE8A));
    canvas.drawPath(camino, _trazo(0xFFB08A55, 1.2, .7));
    final rnd = math.Random(7);
    for (var i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            rnd.nextDouble() * w,
            h * (.83 + rnd.nextDouble() * .08),
          ),
          width: u * .04,
          height: u * .025,
        ),
        _p(0xFFB79466),
      );
    }
    // Hierba y flores.
    for (var x = w * .06; x < w; x += u * .22) {
      _mata(canvas, Offset(x, h * .66 + (x * 7 % 5)), u * .09, 0xFF4D8A24);
      _mata(canvas, Offset(x + u * .1, h * .995), u * .1, 0xFF3F7A1C);
    }
    const colores = [0xFFFFFFFF, 0xFFF9A8D4, 0xFFFDE047, 0xFFC4B5FD];
    for (var i = 0; i < 6; i++) {
      _flor(
        canvas,
        Offset(rnd.nextDouble() * w, h * (.6 + rnd.nextDouble() * .12)),
        u * .03,
        colores[i % colores.length],
      );
    }
  }

  /// Agua: la superficie arriba, rayos de luz, burbujas y el fondo de arena.
  void _agua(Canvas canvas, double w, double h) {
    _fondoCielo(canvas, w, h, .28);
    final u = math.min(w, h);
    final superficie = h * .26;
    final agua = Path()..moveTo(0, superficie);
    for (var x = 0.0; x < w; x += u * .2) {
      agua.quadraticBezierTo(
        x + u * .05,
        superficie - u * .035,
        x + u * .1,
        superficie,
      );
      agua.quadraticBezierTo(
        x + u * .15,
        superficie + u * .035,
        x + u * .2,
        superficie,
      );
    }
    agua
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final rectAgua = Rect.fromLTWH(0, superficie, w, h - superficie);
    canvas.drawPath(
      agua,
      _degradado(rectAgua, [0xFF5CC8F2, 0xFF1E8CC8, 0xFF0F5E8F], [0, .55, 1]),
    );
    canvas.save();
    canvas.clipPath(agua);
    // Rayos de sol que entran en el agua.
    for (final (x, ancho) in [(.15, .12), (.48, .08), (.75, .14)]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * x, superficie)
          ..lineTo(w * (x + ancho), superficie)
          ..lineTo(w * (x + ancho * 2.2), h * .86)
          ..lineTo(w * (x + ancho * .9), h * .86)
          ..close(),
        _p(0xFFFFFFFF, .1),
      );
    }
    // Espuma de la superficie.
    canvas.drawPath(agua, _trazo(0xFFE0F7FF, 2.2, .9));
    // Ondas en el agua.
    final onda = _trazo(0xFFBAE6FD, 1.4, .45);
    for (final (x, y) in [(.1, .45), (.55, .55), (.3, .68)]) {
      final c = Offset(w * x, h * y);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..quadraticBezierTo(
            c.dx + u * .06,
            c.dy - u * .03,
            c.dx + u * .12,
            c.dy,
          )
          ..quadraticBezierTo(
            c.dx + u * .18,
            c.dy + u * .03,
            c.dx + u * .24,
            c.dy,
          ),
        onda,
      );
    }
    // Burbujas que suben.
    final burbuja = _trazo(0xFFE0F7FF, 1.2, .75);
    for (final (x, y, r) in [
      (.86, .4, .025),
      (.9, .5, .018),
      (.83, .58, .03),
      (.08, .62, .02),
      (.12, .72, .028),
    ]) {
      canvas.drawCircle(Offset(w * x, h * y), u * r, burbuja);
    }
    canvas.restore();
    // Fondo de arena con piedras y algas.
    final arena = Path()
      ..moveTo(0, h * .9)
      ..quadraticBezierTo(w * .3, h * .85, w * .6, h * .89)
      ..quadraticBezierTo(w * .85, h * .92, w, h * .87)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      arena,
      _degradado(Rect.fromLTWH(0, h * .85, w, h * .15), [
        0xFFE9CF94,
        0xFFC9A86A,
      ]),
    );
    final alga = _trazo(0xFF2F8F4E, u * .035);
    final alga2 = _trazo(0xFF4CB86A, u * .028);
    for (final (x, alto, pinta) in [
      (.06, .34, alga),
      (.13, .24, alga2),
      (.94, .3, alga2),
    ]) {
      final base = Offset(w * x, h * .92);
      final p = Path()..moveTo(base.dx, base.dy);
      final pasos = 4;
      for (var i = 1; i <= pasos; i++) {
        final y = base.dy - h * alto * i / pasos;
        final dx = (i.isOdd ? 1 : -1) * u * .05;
        p.quadraticBezierTo(base.dx + dx, y + h * alto / pasos / 2, base.dx, y);
      }
      canvas.drawPath(p, pinta);
    }
    _piedra(
      canvas,
      Offset(w * .4, h * .93),
      u * .16,
      u * .08,
      color: 0xFF8B9AA6,
      sombra: false,
    );
    _piedra(
      canvas,
      Offset(w * .72, h * .95),
      u * .1,
      u * .06,
      color: 0xFF9CA3AF,
      sombra: false,
    );
  }

  /// Cuesta de roca empinada, con repisas, grietas y un pino en lo alto.
  void _cuesta(Canvas canvas, double w, double h) {
    _fondoCielo(canvas, w, h, 1);
    final u = math.min(w, h);
    // Montañas lejanas.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .5)
        ..lineTo(w * .2, h * .32)
        ..lineTo(w * .4, h * .46)
        ..lineTo(w * .6, h * .3)
        ..lineTo(w, h * .55)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _p(0xFFB9C8DA),
    );
    // La pared de roca.
    final pared = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * .7)
      ..lineTo(w * .14, h * .62)
      ..lineTo(w * .22, h * .64)
      ..lineTo(w * .38, h * .4)
      ..lineTo(w * .5, h * .42)
      ..lineTo(w * .66, h * .2)
      ..lineTo(w * .76, h * .24)
      ..lineTo(w * .88, h * .1)
      ..lineTo(w, h * .14)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      pared,
      _degradado(Rect.fromLTWH(0, h * .1, w, h * .9), [0xFFB8AFA6, 0xFF8C8279]),
    );
    canvas.save();
    canvas.clipPath(pared);
    // Caras en sombra de la roca.
    for (final cara in [
      [(.22, .64), (.38, .4), (.32, .78), (.12, .9)],
      [(.5, .42), (.66, .2), (.6, .55), (.46, .66)],
      [(.76, .24), (.88, .1), (.86, .48), (.72, .5)],
      [(.4, .95), (.6, .7), (.75, 1.0)],
    ]) {
      final p = Path()..moveTo(w * cara[0].$1, h * cara[0].$2);
      for (final (x, y) in cara.skip(1)) {
        p.lineTo(w * x, h * y);
      }
      canvas.drawPath(p..close(), _p(0xFF6E655D, .45));
    }
    // Repisas iluminadas.
    for (final (x1, x2, y) in [
      (.0, .3, .74),
      (.32, .62, .52),
      (.6, .92, .32),
      (.5, .95, .82),
    ]) {
      final repisa = Rect.fromLTRB(w * x1, h * y, w * x2, h * y + u * .035);
      canvas.drawRect(repisa.shift(Offset(0, u * .035)), _p(0xFF4B443E, .35));
      canvas.drawRRect(
        RRect.fromRectAndRadius(repisa, Radius.circular(u * .02)),
        _p(0xFFD6CFC7),
      );
    }
    // Grietas.
    final grieta = _trazo(0xFF4B443E, 1.3, .7);
    for (final linea in [
      [(.2, .78), (.24, .86), (.21, .95)],
      [(.55, .6), (.5, .68), (.54, .75)],
      [(.84, .42), (.8, .5), (.86, .6), (.83, .68)],
    ]) {
      final p = Path()..moveTo(w * linea[0].$1, h * linea[0].$2);
      for (final (x, y) in linea.skip(1)) {
        p.lineTo(w * x, h * y);
      }
      canvas.drawPath(p, grieta);
    }
    canvas.restore();
    // Matas en las repisas.
    for (final (x, y) in [(.08, .74), (.58, .52), (.66, .32), (.9, .82)]) {
      _mata(canvas, Offset(w * x, h * y + 1), u * .07, 0xFF4D7C2A);
    }
    // Un pino en la cima.
    final pie = Offset(w * .87, h * .12);
    canvas.drawLine(
      pie,
      pie.translate(0, -u * .06),
      _trazo(0xFF6B4423, u * .03),
    );
    for (var i = 0; i < 3; i++) {
      final y = pie.dy - u * (.04 + i * .05);
      final a = u * (.1 - i * .025);
      canvas.drawPath(
        Path()
          ..moveTo(pie.dx - a, y)
          ..lineTo(pie.dx + a, y)
          ..lineTo(pie.dx, y - u * .09)
          ..close(),
        _p(i.isEven ? 0xFF2F6B3A : 0xFF3D8048),
      );
    }
  }

  /// Orilla con charcas y piedras para cruzar a saltos.
  void _charcas(Canvas canvas, double w, double h) {
    _fondoCielo(canvas, w, h, .45);
    final u = math.min(w, h);
    _nube(canvas, Offset(w * .7, h * .3), u * .1, alfa: .9);
    // Hierba de la orilla.
    final orilla = Path()
      ..moveTo(0, h * .48)
      ..quadraticBezierTo(w * .5, h * .42, w, h * .47)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      orilla,
      _degradado(Rect.fromLTWH(0, h * .42, w, h * .58), [
        0xFFB7DD7A,
        0xFF7FBF4A,
      ]),
    );
    // El arroyo que cruza el tramo.
    final arroyo = Path()
      ..moveTo(0, h * .66)
      ..quadraticBezierTo(w * .3, h * .6, w * .6, h * .65)
      ..quadraticBezierTo(w * .85, h * .69, w, h * .63)
      ..lineTo(w, h * .87)
      ..quadraticBezierTo(w * .55, h * .92, 0, h * .86)
      ..close();
    canvas.drawPath(arroyo, _p(0xFFC9A86A));
    canvas.drawPath(
      arroyo.shift(Offset(0, u * .02)),
      _degradado(Rect.fromLTWH(0, h * .6, w, h * .3), [0xFF7DD3FC, 0xFF2B90D0]),
    );
    final onda = _trazo(0xFFE0F2FE, 1.3, .75);
    for (final (x, y) in [(.05, .72), (.55, .78), (.3, .84)]) {
      canvas.drawLine(
        Offset(w * x, h * y),
        Offset(w * x + u * .14, h * y),
        onda,
      );
    }
    // Piedras para saltar de una a otra.
    for (final (x, y, a) in [(.16, .72, .22), (.5, .76, .2), (.84, .73, .22)]) {
      _piedra(
        canvas,
        Offset(w * x, h * y),
        u * a,
        u * a * .5,
        color: 0xFFA3A39B,
      );
    }
    // Juncos de la orilla y matas delante.
    final junco = _trazo(0xFF4D7C2A, u * .025);
    for (final x in [.03, .08, .95]) {
      canvas.drawLine(
        Offset(w * x, h * .66),
        Offset(w * x + u * .02, h * .46),
        junco,
      );
    }
    for (final x in [.04, .95]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * x + u * .02, h * .5),
            width: u * .035,
            height: u * .1,
          ),
          Radius.circular(u * .02),
        ),
        _p(0xFF7C4A1E),
      );
    }
    for (var x = w * .1; x < w; x += u * .26) {
      _mata(canvas, Offset(x, h * .58), u * .07, 0xFF4D8A24);
      _mata(canvas, Offset(x + u * .12, h * .995), u * .09, 0xFF3F7A1C);
    }
    _flor(canvas, Offset(w * .4, h * .53), u * .028, 0xFFFFFFFF);
  }

  /// Bajo tierra: la hierba arriba, raíces, piedras y una galería.
  void _tierra(Canvas canvas, double w, double h) {
    _fondoCielo(canvas, w, h, .3);
    final u = math.min(w, h);
    final suelo = h * .3;
    final rect = Rect.fromLTWH(0, suelo, w, h - suelo);
    canvas.drawRect(
      rect,
      _degradado(rect, [0xFFB07A4A, 0xFF8A5A32, 0xFF6B4423], [0, .5, 1]),
    );
    // Capas del suelo.
    final capa = _trazo(0xFF5C3A1E, 1.2, .35);
    for (final y in [.42, .9]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, h * y)
          ..quadraticBezierTo(w * .3, h * y - u * .04, w * .6, h * y)
          ..quadraticBezierTo(w * .85, h * y + u * .03, w, h * y - u * .01),
        capa,
      );
    }
    // Raíces que bajan desde la hierba.
    final raiz = _trazo(0xFFE7C9A0, u * .018, .85);
    for (final (x, largo, giro) in [
      (.2, .2, -1.0),
      (.62, .16, 1.0),
      (.88, .22, -1.0),
    ]) {
      final p = Path()
        ..moveTo(w * x, suelo)
        ..quadraticBezierTo(
          w * x + giro * u * .06,
          suelo + h * largo * .5,
          w * x + giro * u * .02,
          suelo + h * largo,
        );
      canvas.drawPath(p, raiz);
      canvas.drawLine(
        Offset(w * x + giro * u * .045, suelo + h * largo * .45),
        Offset(w * x + giro * u * .11, suelo + h * largo * .62),
        _trazo(0xFFE7C9A0, u * .011, .8),
      );
    }
    // La galería por la que se avanza, de lado a lado.
    final galeria = Path()
      ..moveTo(0, h * .58)
      ..cubicTo(w * .3, h * .5, w * .7, h * .62, w, h * .55)
      ..lineTo(w, h * .84)
      ..cubicTo(w * .7, h * .9, w * .3, h * .8, 0, h * .86)
      ..close();
    canvas.drawPath(galeria.shift(Offset(0, -u * .02)), _p(0xFFC69563, .7));
    canvas.drawPath(galeria, _p(0xFF4A2C14));
    canvas.save();
    canvas.clipPath(galeria);
    canvas.drawPath(galeria.shift(Offset(0, u * .05)), _p(0xFF5B3719));
    canvas.restore();
    // Piedrecitas sueltas en la tierra.
    final rnd = math.Random(11);
    for (var i = 0; i < 7; i++) {
      final y = i.isEven
          ? h * (.36 + rnd.nextDouble() * .1)
          : h * (.9 + rnd.nextDouble() * .07);
      _piedra(
        canvas,
        Offset(rnd.nextDouble() * w, y),
        u * (.05 + rnd.nextDouble() * .05),
        u * (.035 + rnd.nextDouble() * .03),
        color: i.isEven ? 0xFFC2B8AA : 0xFF9C8F80,
        sombra: false,
      );
    }
    // La hierba de arriba.
    final cesped = Path()
      ..moveTo(0, suelo + u * .03)
      ..lineTo(w, suelo + u * .03)
      ..lineTo(w, suelo - u * .02)
      ..lineTo(0, suelo - u * .02)
      ..close();
    canvas.drawPath(cesped, _p(0xFF6DB33F));
    for (var x = w * .04; x < w; x += u * .12) {
      _mata(canvas, Offset(x, suelo), u * .07, 0xFF4D8A24);
    }
    // Hojas caídas sobre la hierba.
    for (final (x, color) in [(.3, 0xFFD97706), (.72, 0xFFB45309)]) {
      canvas.save();
      canvas.translate(w * x, suelo - u * .01);
      canvas.rotate(.5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: u * .09, height: u * .045),
        _p(color),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PintorTramo old) => old.id != id || old.oscuro != oscuro;
}

class _SeparadorTramo extends CustomPainter {
  const _SeparadorTramo({required this.oscuro});

  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final meta = Paint()
      ..color = oscuro ? const Color(0x99788294) : const Color(0xCCFFFFFF)
      ..strokeWidth = 3;
    final x = size.width - 2;
    for (var y = 0.0; y < size.height; y += 10) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(size.height, y + 5)),
        meta,
      );
    }
  }

  @override
  bool shouldRepaint(_SeparadorTramo oldDelegate) =>
      oldDelegate.oscuro != oscuro;
}

/// La calle del equipo rival: una pista de atletismo con su raya.
class CalleRival extends StatelessWidget {
  const CalleRival({super.key});

  @override
  Widget build(BuildContext context) {
    final oscuro = context.coloresNaturales.oscuro;
    return IlustracionEstatica(
      grupo: 'carrera',
      id: 'calle-rival',
      tinte: oscuro ? const Color(0x700F172A) : null,
      respaldo: CustomPaint(painter: _PintorCalle(oscuro: oscuro)),
    );
  }
}

class _PintorCalle extends CustomPainter {
  const _PintorCalle({required this.oscuro});

  final bool oscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final pista = oscuro ? const Color(0xFF7C2D12) : const Color(0xFFE4775A);
    canvas.drawRect(Offset.zero & size, Paint()..color = pista);
    final raya = Paint()
      ..color = Colors.white.withValues(alpha: .7)
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), raya);
    for (var x = 0.0; x < size.width; x += 14) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + 7, size.height / 2),
        Paint()
          ..color = Colors.white.withValues(alpha: .35)
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCalle old) => old.oscuro != oscuro;
}

/// La línea de meta, a cuadros.
class LineaMeta extends StatelessWidget {
  const LineaMeta({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _PintorMeta());
}

/// El arco de llegada queda detrás de los corredores y de los controles.
class PorticoMeta extends StatelessWidget {
  const PorticoMeta({super.key});

  @override
  Widget build(BuildContext context) => const IlustracionEstatica(
    grupo: 'carrera',
    id: 'meta',
    respaldo: SizedBox.shrink(),
  );
}

class _PintorMeta extends CustomPainter {
  const _PintorMeta();

  @override
  void paint(Canvas canvas, Size size) {
    final lado = size.width / 2;
    for (var fila = 0; fila * lado < size.height; fila++) {
      for (var c = 0; c < 2; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * lado, fila * lado, lado, lado),
          Paint()
            ..color = (fila + c).isEven
                ? const Color(0xFF111827)
                : Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorMeta old) => false;
}
