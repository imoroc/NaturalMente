import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

/// Alimentos de «Un plato que cuida».
const idsPlato = <String>{
  'plato-manzana',
  'plato-bollo',
  'plato-yogur',
  'plato-chuches',
  'plato-bocadillo',
  'plato-refresco',
  'plato-brocoli',
  'plato-lentejas',
  'plato-arroz',
  'plato-tomate',
  'plato-pescado',
  'plato-pan',
  'plato-cereales',
  'plato-galletitas',
  'plato-patatas',
  'plato-yogur-etiqueta',
  'plato-lentejas-bote',
  'plato-agua',
  'plato-huevo',
  'plato-patata',
  'plato-avena',
  'plato-zumo',
  'plato-cepillo',
  'plato-aceite',
  'plato-mantequilla',
  'plato-manteca',
};

/// Cromos del juego, cada uno con el dibujo que lo representa.
const cromosPlato = <String, String>{
  'merienda': 'plato-manzana',
  'plato-equilibrado': 'plato-brocoli',
  'etiqueta': 'plato-cereales',
};

class DibujoPlato extends StatelessWidget {
  const DibujoPlato({required this.id, this.tamano = 64, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    // Cada sitio se dibuja con un ejemplo claro de lo que guarda.
    final dibujo = switch (id) {
      // Ninguno es un alimento que se pregunte en ese nivel, para no regalar
      // la respuesta.
      'cada-dia' => 'plato-tomate',
      'de-vez-en-cuando' => 'plato-galletitas',
      'mitad-verdura' => 'plato-manzana',
      'cuarto-proteina' => 'plato-lentejas-bote',
      'cuarto-cereal' => 'plato-cereales',
      final otro => cromosPlato[otro] ?? otro,
    };
    return SizedBox(
      key: ValueKey('dibujo-plato-$id'),
      width: tamano,
      height: tamano,
      child: IlustracionEstatica(
        grupo: 'plato',
        id: id,
        respaldo: CustomPaint(painter: _PintorPlato(dibujo)),
      ),
    );
  }
}

class _PintorPlato extends CustomPainter {
  _PintorPlato(this.id);

  final String id;

  static const _tinta = Color(0xFF1E293B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint trazo([double grosor = .035]) => Paint()
      ..color = _tinta
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * grosor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final borde = trazo();
    Paint relleno(int color) => Paint()..color = Color(color);

    void forma(Path path, int color, {double grosor = .035}) {
      canvas.drawPath(path, relleno(color));
      canvas.drawPath(path, trazo(grosor));
    }

    void circulo(double x, double y, double r, int color, {bool linea = true}) {
      canvas.drawCircle(Offset(w * x, h * y), w * r, relleno(color));
      if (linea) canvas.drawCircle(Offset(w * x, h * y), w * r, borde);
    }

    void linea(double x1, double y1, double x2, double y2, [Paint? p]) => canvas
        .drawLine(Offset(w * x1, h * y1), Offset(w * x2, h * y2), p ?? borde);

    void caja(
      double x,
      double y,
      double ancho,
      double alto,
      int color, {
      double radio = .04,
    }) {
      forma(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * x, h * y, w * ancho, h * alto),
            Radius.circular(w * radio),
          ),
        ),
        color,
      );
    }

    // Etiqueta blanca con tres rayas y una marca de color: la que importa.
    void etiqueta(double x, double y, int marca, {int fila = 0}) {
      caja(x, y, .30, .26, 0xFFFFFFFF, radio: .02);
      for (var i = 0; i < 3; i++) {
        final yy = y + .06 + i * .07;
        linea(x + .05, yy, x + .25, yy, trazo(.02));
        if (i == fila) {
          canvas.drawRect(
            Rect.fromLTWH(w * (x + .18), h * (yy - .025), w * .08, h * .05),
            relleno(marca),
          );
        }
      }
    }

    void bolsa(int color, int franja) {
      forma(
        Path()
          ..moveTo(w * .22, h * .16)
          ..lineTo(w * .78, h * .16)
          ..lineTo(w * .74, h * .50)
          ..lineTo(w * .80, h * .88)
          ..lineTo(w * .20, h * .88)
          ..lineTo(w * .26, h * .50)
          ..close(),
        color,
      );
      for (var i = 0; i < 5; i++) {
        final x = .26 + i * .12;
        linea(x, .16, x, .22, trazo(.02));
      }
      canvas.drawRect(
        Rect.fromLTWH(w * .26, h * .36, w * .48, h * .12),
        relleno(franja),
      );
    }

    switch (id) {
      case 'plato-manzana':
        forma(
          Path()
            ..moveTo(w * .50, h * .30)
            ..cubicTo(w * .20, h * .16, w * .06, h * .52, w * .30, h * .82)
            ..cubicTo(w * .40, h * .92, w * .46, h * .86, w * .50, h * .84)
            ..cubicTo(w * .54, h * .86, w * .60, h * .92, w * .70, h * .82)
            ..cubicTo(w * .94, h * .52, w * .80, h * .16, w * .50, h * .30)
            ..close(),
          0xFFEF4444,
        );
        linea(.50, .30, .54, .14, trazo(.04));
        forma(
          Path()
            ..moveTo(w * .54, h * .20)
            ..quadraticBezierTo(w * .70, h * .06, w * .80, h * .16)
            ..quadraticBezierTo(w * .68, h * .28, w * .54, h * .20)
            ..close(),
          0xFF4ADE80,
        );
        circulo(.34, .44, .05, 0xFFFECACA, linea: false);
      case 'plato-bollo':
        // Bollo con glaseado y virutas de colores.
        forma(
          Path()..addOval(Rect.fromLTWH(w * .12, h * .36, w * .76, h * .44)),
          0xFFD97706,
        );
        forma(
          Path()
            ..moveTo(w * .16, h * .52)
            ..quadraticBezierTo(w * .20, h * .30, w * .50, h * .30)
            ..quadraticBezierTo(w * .80, h * .30, w * .84, h * .52)
            ..quadraticBezierTo(w * .70, h * .62, w * .58, h * .54)
            ..quadraticBezierTo(w * .46, h * .64, w * .34, h * .56)
            ..quadraticBezierTo(w * .24, h * .62, w * .16, h * .52)
            ..close(),
          0xFFF9A8D4,
        );
        for (final (x, y, c) in const [
          (.32, .40, 0xFF38BDF8),
          (.46, .36, 0xFFFACC15),
          (.60, .42, 0xFF4ADE80),
          (.70, .38, 0xFF38BDF8),
        ]) {
          linea(x, y, x + .05, y + .02, trazo(.035)..color = Color(c));
        }
      case 'plato-yogur' || 'plato-yogur-etiqueta':
        forma(
          Path()
            ..moveTo(w * .24, h * .26)
            ..lineTo(w * .76, h * .26)
            ..lineTo(w * .68, h * .88)
            ..lineTo(w * .32, h * .88)
            ..close(),
          0xFFFFFFFF,
        );
        caja(.18, .16, .64, .12, 0xFFE0F2FE, radio: .02);
        if (id == 'plato-yogur-etiqueta') {
          etiqueta(.35, .46, 0xFF22C55E);
        } else {
          circulo(.50, .58, .12, 0xFFBAE6FD);
        }
      case 'plato-chuches':
        for (final (x, y, c) in const [
          (.30, .36, 0xFFF472B6),
          (.62, .30, 0xFFFACC15),
          (.44, .62, 0xFF4ADE80),
          (.72, .62, 0xFFA78BFA),
        ]) {
          // Caramelo con su envoltorio retorcido a los lados.
          forma(
            Path()
              ..moveTo(w * (x - .19), h * (y - .07))
              ..lineTo(w * (x - .10), h * y)
              ..lineTo(w * (x - .19), h * (y + .07))
              ..close(),
            c,
            grosor: .025,
          );
          forma(
            Path()
              ..moveTo(w * (x + .19), h * (y - .07))
              ..lineTo(w * (x + .10), h * y)
              ..lineTo(w * (x + .19), h * (y + .07))
              ..close(),
            c,
            grosor: .025,
          );
          circulo(x, y, .10, c);
        }
      case 'plato-bocadillo':
        forma(
          Path()
            ..moveTo(w * .10, h * .62)
            ..quadraticBezierTo(w * .10, h * .30, w * .50, h * .30)
            ..quadraticBezierTo(w * .90, h * .30, w * .90, h * .62)
            ..close(),
          0xFFF59E0B,
        );
        caja(.12, .60, .76, .08, 0xFF4ADE80, radio: .03);
        caja(.12, .66, .76, .08, 0xFFF87171, radio: .03);
        caja(.10, .72, .80, .14, 0xFFF59E0B);
        circulo(.36, .42, .025, 0xFFFDE68A, linea: false);
        circulo(.58, .38, .025, 0xFFFDE68A, linea: false);
      case 'plato-refresco':
        caja(.30, .16, .40, .72, 0xFFDC2626, radio: .06);
        caja(.30, .40, .40, .20, 0xFFFFFFFF, radio: .0);
        linea(.38, .10, .44, .16, trazo(.03));
        circulo(.36, .70, .03, 0xFFFECACA, linea: false);
        circulo(.44, .78, .02, 0xFFFECACA, linea: false);
      case 'plato-brocoli':
        forma(
          Path()
            ..moveTo(w * .42, h * .50)
            ..lineTo(w * .38, h * .88)
            ..lineTo(w * .62, h * .88)
            ..lineTo(w * .58, h * .50)
            ..close(),
          0xFF86EFAC,
        );
        circulo(.32, .42, .16, 0xFF16A34A);
        circulo(.68, .42, .16, 0xFF16A34A);
        circulo(.50, .28, .18, 0xFF22C55E);
        circulo(.44, .24, .04, 0xFF86EFAC, linea: false);
      case 'plato-lentejas' || 'plato-lentejas-bote':
        if (id == 'plato-lentejas-bote') {
          caja(.22, .20, .56, .68, 0xFFFEF3C7, radio: .08);
          caja(.18, .12, .64, .12, 0xFF92400E, radio: .03);
          etiqueta(.35, .54, 0xFF22C55E, fila: 1);
          for (final (x, y) in const [(.32, .34), (.46, .40), (.60, .32)]) {
            circulo(x, y, .045, 0xFFB45309, linea: false);
          }
        } else {
          forma(
            Path()
              ..moveTo(w * .10, h * .48)
              ..quadraticBezierTo(w * .14, h * .86, w * .50, h * .86)
              ..quadraticBezierTo(w * .86, h * .86, w * .90, h * .48)
              ..close(),
            0xFFFFFFFF,
          );
          forma(
            Path()..addOval(Rect.fromLTWH(w * .14, h * .40, w * .72, h * .16)),
            0xFFB45309,
          );
          for (final (x, y) in const [(.30, .47), (.46, .45), (.62, .48)]) {
            circulo(x, y, .03, 0xFF78350F, linea: false);
          }
          circulo(.70, .44, .04, 0xFFF97316, linea: false);
        }
      case 'plato-arroz':
        forma(
          Path()
            ..moveTo(w * .10, h * .50)
            ..quadraticBezierTo(w * .14, h * .88, w * .50, h * .88)
            ..quadraticBezierTo(w * .86, h * .88, w * .90, h * .50)
            ..close(),
          0xFF7DD3FC,
        );
        forma(
          Path()
            ..moveTo(w * .14, h * .50)
            ..quadraticBezierTo(w * .50, h * .14, w * .86, h * .50)
            ..close(),
          0xFFFFFFFF,
        );
        for (final (x, y) in const [(.36, .40), (.50, .32), (.62, .42)]) {
          linea(x, y, x + .04, y - .02, trazo(.02));
        }
      case 'plato-tomate':
        circulo(.50, .56, .32, 0xFFEF4444);
        forma(
          Path()
            ..moveTo(w * .50, h * .26)
            ..lineTo(w * .34, h * .20)
            ..lineTo(w * .44, h * .30)
            ..lineTo(w * .50, h * .18)
            ..lineTo(w * .56, h * .30)
            ..lineTo(w * .66, h * .20)
            ..close(),
          0xFF22C55E,
          grosor: .025,
        );
        circulo(.38, .48, .05, 0xFFFECACA, linea: false);
      case 'plato-pescado':
        forma(
          Path()
            ..moveTo(w * .14, h * .52)
            ..quadraticBezierTo(w * .40, h * .22, w * .70, h * .44)
            ..lineTo(w * .90, h * .30)
            ..lineTo(w * .86, h * .52)
            ..lineTo(w * .90, h * .74)
            ..lineTo(w * .70, h * .60)
            ..quadraticBezierTo(w * .40, h * .82, w * .14, h * .52)
            ..close(),
          0xFF38BDF8,
        );
        circulo(.28, .48, .035, 0xFF1E293B, linea: false);
        linea(.40, .40, .40, .64, trazo(.02));
      case 'plato-pan':
        forma(
          Path()
            ..moveTo(w * .08, h * .62)
            ..quadraticBezierTo(w * .14, h * .30, w * .50, h * .30)
            ..quadraticBezierTo(w * .86, h * .30, w * .92, h * .62)
            ..quadraticBezierTo(w * .50, h * .78, w * .08, h * .62)
            ..close(),
          0xFFD97706,
        );
        for (final x in const [.34, .50, .66]) {
          linea(x - .04, .48, x + .04, .38, trazo(.025));
        }
      case 'plato-cereales':
        caja(.24, .12, .52, .78, 0xFFFBBF24);
        circulo(.50, .40, .14, 0xFFFFFFFF);
        for (final (x, y) in const [(.46, .38), (.54, .42)]) {
          circulo(x, y, .035, 0xFFD97706, linea: false);
        }
        etiqueta(.35, .58, 0xFFF472B6);
      case 'plato-galletitas':
        bolsa(0xFF38BDF8, 0xFFFFFFFF);
        for (final (x, y) in const [(.38, .62), (.56, .66), (.48, .76)]) {
          caja(x - .06, y - .04, .12, .08, 0xFFFDE68A, radio: .02);
        }
        for (final (x, y) in const [(.36, .42), (.48, .40), (.62, .43)]) {
          circulo(x, y, .015, 0xFF1E293B, linea: false);
        }
      case 'plato-patatas':
        bolsa(0xFFF97316, 0xFFFDE047);
        for (final (x, y) in const [(.38, .64), (.56, .62), (.48, .76)]) {
          forma(
            Path()..addOval(
              Rect.fromCenter(
                center: Offset(w * x, h * y),
                width: w * .16,
                height: h * .10,
              ),
            ),
            0xFFFDE68A,
            grosor: .02,
          );
        }
      case 'etiqueta-azucar':
        // Terrón de azúcar.
        forma(
          Path()
            ..moveTo(w * .22, h * .40)
            ..lineTo(w * .50, h * .26)
            ..lineTo(w * .78, h * .40)
            ..lineTo(w * .78, h * .70)
            ..lineTo(w * .50, h * .84)
            ..lineTo(w * .22, h * .70)
            ..close(),
          0xFFFFFFFF,
        );
        linea(.22, .40, .50, .54);
        linea(.50, .54, .78, .40);
        linea(.50, .54, .50, .84);
      case 'etiqueta-sal':
        // Salero.
        forma(
          Path()
            ..moveTo(w * .30, h * .36)
            ..quadraticBezierTo(w * .50, h * .16, w * .70, h * .36)
            ..lineTo(w * .74, h * .86)
            ..lineTo(w * .26, h * .86)
            ..close(),
          0xFFF1F5F9,
        );
        for (final (x, y) in const [(.44, .28), (.50, .26), (.56, .28)]) {
          circulo(x, y, .015, 0xFF1E293B, linea: false);
        }
        caja(.26, .56, .48, .10, 0xFF38BDF8, radio: .0);
      case 'etiqueta-grasa':
        // Gota de aceite.
        forma(
          Path()
            ..moveTo(w * .50, h * .12)
            ..quadraticBezierTo(w * .86, h * .52, w * .74, h * .74)
            ..quadraticBezierTo(w * .50, h * .98, w * .26, h * .74)
            ..quadraticBezierTo(w * .14, h * .52, w * .50, h * .12)
            ..close(),
          0xFFFACC15,
        );
        circulo(.40, .62, .05, 0xFFFEF9C3, linea: false);
      case 'etiqueta-equilibrada':
        caja(.20, .18, .60, .66, 0xFFFFFFFF, radio: .04);
        for (var i = 0; i < 3; i++) {
          final y = .32 + i * .14;
          linea(.30, y, .56, y, trazo(.025));
        }
        circulo(.68, .72, .16, 0xFF22C55E);
        canvas.drawPath(
          Path()
            ..moveTo(w * .60, h * .72)
            ..lineTo(w * .66, h * .78)
            ..lineTo(w * .76, h * .66),
          trazo(.04)..color = const Color(0xFFFFFFFF),
        );
      case 'plato-agua':
        _agua(canvas, size);
      case 'plato-huevo':
        _huevo(canvas, size);
      case 'plato-patata':
        _patata(canvas, size);
      case 'plato-avena':
        _avena(canvas, size);
      case 'plato-zumo':
        _zumo(canvas, size);
      case 'plato-cepillo':
        _cepillo(canvas, size);
      case 'plato-aceite':
        _aceite(canvas, size);
      case 'plato-mantequilla':
        _mantequilla(canvas, size);
      case 'plato-manteca':
        _manteca(canvas, size);
      default:
        circulo(.50, .50, .30, 0xFFE2E8F0);
    }
  }

  // Los alimentos que todavía no tienen ilustración, con volumen: rejilla de
  // 100 × 100 y un contorno fino, como en las ilustraciones.

  static const _contorno = Color(0xFF4A3B2F);

  static Paint _linea(double grosor, [Color color = _contorno]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Paint _gradiente(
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

  static void _suelo(Canvas canvas, Rect zona) => canvas.drawOval(
    zona,
    Paint()
      ..color = const Color(0x22000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
  );

  /// Un vaso de agua con su reflejo.
  void _agua(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(26, 88, 74, 96));
    final vaso = Path()
      ..moveTo(24, 12)
      ..lineTo(76, 12)
      ..lineTo(69, 88)
      ..quadraticBezierTo(68.4, 92, 64, 92)
      ..lineTo(36, 92)
      ..quadraticBezierTo(31.6, 92, 31, 88)
      ..close();
    final agua = Path()
      ..moveTo(26.6, 36)
      ..quadraticBezierTo(50, 40, 73.4, 36)
      ..lineTo(69, 88)
      ..quadraticBezierTo(68.4, 92, 64, 92)
      ..lineTo(36, 92)
      ..quadraticBezierTo(31.6, 92, 31, 88)
      ..close();
    canvas.drawPath(vaso, Paint()..color = const Color(0x55E0F2FE));
    canvas.drawPath(
      agua,
      _gradiente(
        agua.getBounds(),
        const [Color(0xFFBAE6FD), Color(0xFF38BDF8)],
        desde: Alignment.topCenter,
        hasta: Alignment.bottomCenter,
      ),
    );
    canvas.drawOval(
      const Rect.fromLTRB(26.6, 33, 73.4, 40),
      Paint()..color = const Color(0xFFE0F2FE),
    );
    canvas.drawOval(
      const Rect.fromLTRB(26.6, 33, 73.4, 40),
      _linea(.8, const Color(0xFF7DD3FC)),
    );
    canvas.drawPath(vaso, _linea(1.8));
    canvas.drawOval(const Rect.fromLTRB(24, 9, 76, 15), _linea(1.6));
    // Los brillos del cristal.
    canvas.drawLine(
      const Offset(32, 20),
      const Offset(37, 84),
      _linea(3, Colors.white.withValues(alpha: .8)),
    );
    canvas.drawLine(
      const Offset(64, 46),
      const Offset(62, 80),
      _linea(1.6, Colors.white.withValues(alpha: .5)),
    );
    for (final (x, y, r) in const [(48.0, 70.0, 2.2), (56.0, 58.0, 1.6)]) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        _linea(.8, Colors.white.withValues(alpha: .8)),
      );
    }
    canvas.restore();
  }

  /// Un huevo entero y medio huevo cocido, con su yema.
  void _huevo(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(10, 82, 92, 94));
    // El entero, detrás.
    final entero = Path()
      ..moveTo(38, 16)
      ..cubicTo(56, 16, 66, 48, 64, 64)
      ..cubicTo(62, 80, 50, 86, 38, 86)
      ..cubicTo(26, 86, 14, 80, 12, 64)
      ..cubicTo(10, 48, 20, 16, 38, 16)
      ..close();
    canvas.drawPath(
      entero,
      _gradiente(entero.getBounds(), const [
        Color(0xFFFCE7D2),
        Color(0xFFE8B88A),
        Color(0xFFC98E5C),
      ]),
    );
    canvas.drawPath(entero, _linea(1.8));
    canvas.drawOval(
      const Rect.fromLTRB(20, 28, 28, 42),
      Paint()..color = Colors.white.withValues(alpha: .6),
    );
    // El medio huevo cocido, delante.
    final clara = Rect.fromCenter(
      center: const Offset(66, 70),
      width: 46,
      height: 30,
    );
    canvas.drawOval(
      clara,
      _gradiente(clara, const [Colors.white, Color(0xFFE2E8F0)]),
    );
    canvas.drawOval(clara, _linea(1.8));
    final yema = Rect.fromCenter(
      center: const Offset(67, 70),
      width: 22,
      height: 15,
    );
    canvas.drawOval(
      yema,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.3),
          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        ).createShader(yema),
    );
    canvas.drawOval(yema, _linea(1.2, const Color(0xFFB45309)));
    canvas.restore();
  }

  /// Una patata con sus ojos y un trozo cortado que deja ver lo de dentro.
  void _patata(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(8, 78, 92, 92));
    final patata = Path()
      ..moveTo(14, 50)
      ..cubicTo(12, 30, 40, 20, 60, 24)
      ..cubicTo(82, 28, 92, 44, 86, 62)
      ..cubicTo(80, 80, 50, 86, 32, 80)
      ..cubicTo(20, 76, 15, 64, 14, 50)
      ..close();
    canvas.drawPath(
      patata,
      _gradiente(patata.getBounds(), const [
        Color(0xFFE9C894),
        Color(0xFFC99A5B),
        Color(0xFF9C6B33),
      ]),
    );
    canvas.drawPath(patata, _linea(1.8));
    // Los ojos de la patata, de donde brotan los tallos: hoyitos sueltos,
    // cada uno con su sombra y su borde claro.
    for (final (x, y, giro) in const [
      (24.0, 54.0, .5),
      (50.0, 33.0, -.3),
      (74.0, 47.0, 1.1),
      (45.0, 70.0, .2),
      (66.0, 70.0, -.8),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(giro);
      final hoyo = Rect.fromCenter(
        center: Offset.zero,
        width: 4.6,
        height: 2.4,
      );
      canvas.drawOval(hoyo, Paint()..color = const Color(0xFF8B5A2B));
      canvas.drawArc(
        hoyo.inflate(.8),
        .3,
        math.pi - .6,
        false,
        _linea(.9, const Color(0xFFF1D7A8)),
      );
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(26, 34)
        ..quadraticBezierTo(38, 27, 52, 28),
      _linea(2.4, Colors.white.withValues(alpha: .45)),
    );
    canvas.restore();
  }

  /// Un cuenco con copos de avena y una espiga de avena apoyada.
  void _avena(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(14, 82, 86, 94));
    // La espiga, detrás del cuenco: un tallo con espiguillas que cuelgan.
    final tallo = Path()
      ..moveTo(70, 70)
      ..quadraticBezierTo(76, 40, 66, 12);
    canvas.drawPath(tallo, _linea(1.6, const Color(0xFF8B6B2E)));
    for (final (x, y, lado) in const [
      (69.0, 18.0, -1.0),
      (72.0, 27.0, 1.0),
      (73.0, 37.0, -1.0),
      (74.0, 47.0, 1.0),
    ]) {
      final punta = Offset(x + lado * 9, y + 8);
      canvas.drawLine(Offset(x, y), punta, _linea(1, const Color(0xFF8B6B2E)));
      canvas.save();
      canvas.translate(punta.dx, punta.dy);
      canvas.rotate(lado * -.35);
      final grano = Rect.fromCenter(
        center: const Offset(0, 3),
        width: 4.6,
        height: 9,
      );
      canvas.drawOval(grano, Paint()..color = const Color(0xFFD9B66A));
      canvas.drawOval(grano, _linea(.9, const Color(0xFF8B6B2E)));
      canvas.restore();
    }
    // El montón de copos, que asoma por encima del borde.
    final monton = Path()
      ..moveTo(18, 56)
      ..quadraticBezierTo(50, 26, 82, 56)
      ..close();
    canvas.drawPath(monton, Paint()..color = const Color(0xFFE9D3A4));
    for (final (x, y, giro) in const [
      (28.0, 52.0, .3),
      (38.0, 46.0, -.5),
      (50.0, 42.0, .2),
      (62.0, 46.0, .8),
      (72.0, 52.0, -.3),
      (34.0, 54.0, 1.1),
      (46.0, 50.0, -.9),
      (57.0, 52.0, .5),
      (66.0, 55.0, 1.4),
      (44.0, 38.0, 1.0),
      (55.0, 37.0, -.2),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(giro);
      final copo = Rect.fromCenter(center: Offset.zero, width: 10, height: 7);
      canvas.drawOval(copo, Paint()..color = const Color(0xFFF3E3BE));
      canvas.drawOval(copo, _linea(.8, const Color(0xFFA8844A)));
      canvas.drawLine(
        const Offset(-2.5, 0),
        const Offset(2.5, 0),
        _linea(.6, const Color(0xFFC9A46A)),
      );
      canvas.restore();
    }
    // El cuenco de loza.
    final cuenco = Path()
      ..moveTo(14, 56)
      ..lineTo(86, 56)
      ..cubicTo(84, 74, 70, 84, 50, 84)
      ..cubicTo(30, 84, 16, 74, 14, 56)
      ..close();
    canvas.drawPath(
      cuenco,
      _gradiente(cuenco.getBounds(), const [
        Color(0xFFFFFFFF),
        Color(0xFFD6E4F0),
      ]),
    );
    // Una franja azul de adorno.
    canvas.drawPath(
      Path()
        ..moveTo(17, 64)
        ..quadraticBezierTo(50, 70, 83, 64),
      _linea(2.6, const Color(0xFF3B82F6).withValues(alpha: .7)),
    );
    canvas.drawPath(cuenco, _linea(1.8));
    canvas.drawLine(const Offset(14, 56), const Offset(86, 56), _linea(1.8));
    canvas.restore();
  }

  /// Un zumo de bote: un brik naranja con su pajita.
  void _zumo(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(22, 88, 80, 96));
    final frente = Path()
      ..moveTo(26, 24)
      ..lineTo(62, 24)
      ..lineTo(62, 90)
      ..lineTo(26, 90)
      ..close();
    final lado = Path()
      ..moveTo(62, 24)
      ..lineTo(76, 18)
      ..lineTo(76, 84)
      ..lineTo(62, 90)
      ..close();
    final arriba = Path()
      ..moveTo(26, 24)
      ..lineTo(40, 18)
      ..lineTo(76, 18)
      ..lineTo(62, 24)
      ..close();
    canvas.drawPath(
      frente,
      _gradiente(frente.getBounds(), const [
        Color(0xFFFDBA74),
        Color(0xFFF97316),
      ]),
    );
    canvas.drawPath(lado, Paint()..color = const Color(0xFFEA580C));
    canvas.drawPath(arriba, Paint()..color = const Color(0xFFFED7AA));
    // Una naranja dibujada en el frente.
    canvas.drawCircle(
      const Offset(44, 60),
      11,
      Paint()..color = const Color(0xFFFFEDD5),
    );
    canvas.drawCircle(
      const Offset(44, 60),
      8,
      Paint()..color = const Color(0xFFFB923C),
    );
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        const Offset(44, 60),
        const Offset(44, 60) + Offset.fromDirection(i * math.pi / 3, 7),
        _linea(.8, const Color(0xFFFFEDD5)),
      );
    }
    for (final cara in [frente, lado, arriba]) {
      canvas.drawPath(cara, _linea(1.6));
    }
    // La pajita.
    canvas.drawPath(
      Path()
        ..moveTo(58, 21)
        ..lineTo(60, 8)
        ..lineTo(70, 4),
      _linea(3.4, const Color(0xFF38BDF8)),
    );
    canvas.drawLine(
      const Offset(30, 30),
      const Offset(30, 84),
      _linea(2, Colors.white.withValues(alpha: .4)),
    );
    canvas.restore();
  }

  /// Un cepillo de dientes con su pasta.
  void _cepillo(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(10, 80, 92, 90));
    canvas.translate(50, 54);
    canvas.rotate(-.5);
    final mango = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-44, -5, 22, 5),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      mango,
      _gradiente(
        mango.outerRect,
        const [Color(0xFF7DD3FC), Color(0xFF0284C7)],
        desde: Alignment.topCenter,
        hasta: Alignment.bottomCenter,
      ),
    );
    canvas.drawRRect(mango, _linea(1.6));
    // La cabeza con las cerdas.
    final cabeza = RRect.fromRectAndRadius(
      const Rect.fromLTRB(18, -6, 44, 5),
      const Radius.circular(4),
    );
    canvas.drawRRect(cabeza, Paint()..color = const Color(0xFF0EA5E9));
    canvas.drawRRect(cabeza, _linea(1.6));
    for (var x = 21.0; x < 43; x += 3.6) {
      final cerda = RRect.fromRectAndRadius(
        Rect.fromLTRB(x, -15, x + 2.6, -6),
        const Radius.circular(1.2),
      );
      canvas.drawRRect(cerda, Paint()..color = Colors.white);
      canvas.drawRRect(cerda, _linea(.8, const Color(0xFF94A3B8)));
    }
    // La pasta, con su raya.
    final pasta = Path()
      ..moveTo(21, -15)
      ..cubicTo(26, -24, 32, -14, 36, -22)
      ..cubicTo(40, -26, 45, -18, 42, -15)
      ..close();
    canvas.drawPath(pasta, Paint()..color = Colors.white);
    canvas.drawPath(
      Path()
        ..moveTo(24, -17)
        ..cubicTo(28, -21, 33, -16, 39, -20),
      _linea(1.6, const Color(0xFF22C55E)),
    );
    canvas.drawPath(pasta, _linea(1.2, const Color(0xFF94A3B8)));
    canvas.drawLine(
      const Offset(-38, -2),
      const Offset(14, -2),
      _linea(1.4, Colors.white.withValues(alpha: .5)),
    );
    canvas.restore();
  }

  /// Una botella de aceite de oliva, con su ramita de olivo en la etiqueta.
  void _aceite(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(28, 89, 72, 97));
    final botella = Path()
      ..moveTo(44, 8)
      ..lineTo(56, 8)
      ..lineTo(56, 24)
      ..cubicTo(56, 30, 68, 32, 68, 42)
      ..lineTo(68, 88)
      ..quadraticBezierTo(68, 93, 63, 93)
      ..lineTo(37, 93)
      ..quadraticBezierTo(32, 93, 32, 88)
      ..lineTo(32, 42)
      ..cubicTo(32, 32, 44, 30, 44, 24)
      ..close();
    canvas.drawPath(
      botella,
      _gradiente(botella.getBounds(), const [
        Color(0xFFD9E27A),
        Color(0xFF9AAE2E),
      ]),
    );
    // El aceite llega hasta el hombro de la botella.
    canvas.drawLine(
      const Offset(33, 44),
      const Offset(67, 44),
      _linea(1, const Color(0xFF6B7A1C)),
    );
    // El tapón.
    final tapon = RRect.fromRectAndRadius(
      const Rect.fromLTRB(42, 3, 58, 11),
      const Radius.circular(2),
    );
    canvas.drawRRect(tapon, Paint()..color = const Color(0xFF166534));
    canvas.drawRRect(tapon, _linea(1.4));
    // La etiqueta con una ramita de olivo.
    final etiqueta = RRect.fromRectAndRadius(
      const Rect.fromLTRB(35, 54, 65, 80),
      const Radius.circular(3),
    );
    canvas.drawRRect(etiqueta, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawRRect(etiqueta, _linea(1));
    canvas.drawLine(
      const Offset(39, 74),
      const Offset(61, 60),
      _linea(1.2, const Color(0xFF4D7C0F)),
    );
    for (final (x, y, a) in const [
      (44.0, 70.0, -1.2),
      (50.0, 66.0, .9),
      (55.0, 63.0, -1.1),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(a);
      canvas.drawOval(
        const Rect.fromLTRB(-1.8, -5, 1.8, 0),
        Paint()..color = const Color(0xFF65A30D),
      );
      canvas.restore();
    }
    canvas.drawCircle(
      const Offset(58, 66),
      2.4,
      Paint()..color = const Color(0xFF3F3F46),
    );
    canvas.drawPath(botella, _linea(1.6));
    canvas.drawLine(
      const Offset(37, 46),
      const Offset(37, 86),
      _linea(2.4, Colors.white.withValues(alpha: .45)),
    );
    canvas.restore();
  }

  /// Un bloque de mantequilla sobre su papel abierto.
  void _mantequilla(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(8, 78, 94, 90));
    // El papel, abierto por debajo.
    final papel = Path()
      ..moveTo(6, 74)
      ..lineTo(30, 58)
      ..lineTo(96, 62)
      ..lineTo(74, 84)
      ..close();
    canvas.drawPath(papel, Paint()..color = const Color(0xFFF1F5F9));
    canvas.drawPath(papel, _linea(1.2, const Color(0xFF94A3B8)));
    final frente = Path()
      ..moveTo(20, 50)
      ..lineTo(66, 54)
      ..lineTo(66, 76)
      ..lineTo(20, 72)
      ..close();
    final lado = Path()
      ..moveTo(66, 54)
      ..lineTo(82, 44)
      ..lineTo(82, 66)
      ..lineTo(66, 76)
      ..close();
    final arriba = Path()
      ..moveTo(20, 50)
      ..lineTo(36, 40)
      ..lineTo(82, 44)
      ..lineTo(66, 54)
      ..close();
    canvas.drawPath(
      frente,
      _gradiente(frente.getBounds(), const [
        Color(0xFFFDE68A),
        Color(0xFFFACC15),
      ]),
    );
    canvas.drawPath(lado, Paint()..color = const Color(0xFFEAB308));
    canvas.drawPath(arriba, Paint()..color = const Color(0xFFFEF3C7));
    // Una raya de cuchillo encima.
    canvas.drawPath(
      Path()
        ..moveTo(40, 45)
        ..quadraticBezierTo(52, 49, 64, 47),
      _linea(1, const Color(0xFFCA8A04)),
    );
    for (final cara in [frente, lado, arriba]) {
      canvas.drawPath(cara, _linea(1.6));
    }
    canvas.restore();
  }

  /// Un tarro de barro con manteca blanca.
  void _manteca(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    _suelo(canvas, const Rect.fromLTRB(20, 88, 80, 96));
    final tarro = Path()
      ..moveTo(24, 36)
      ..cubicTo(18, 54, 22, 80, 30, 90)
      ..lineTo(70, 90)
      ..cubicTo(78, 80, 82, 54, 76, 36)
      ..close();
    canvas.drawPath(
      tarro,
      _gradiente(tarro.getBounds(), const [
        Color(0xFFE7A35E),
        Color(0xFFB45309),
      ]),
    );
    canvas.drawPath(tarro, _linea(1.6));
    // Una franja pintada en el barro.
    canvas.drawPath(
      Path()
        ..moveTo(21, 62)
        ..quadraticBezierTo(50, 68, 79, 62),
      _linea(2.4, const Color(0xFF7C2D12)),
    );
    // La boca del tarro, llena de manteca blanca con su copete.
    final boca = Rect.fromLTRB(22, 28, 78, 42);
    canvas.drawOval(boca, Paint()..color = const Color(0xFFC2410C));
    canvas.drawOval(boca, _linea(1.6));
    final manteca = Path()
      ..moveTo(26, 36)
      ..cubicTo(30, 22, 44, 16, 52, 20)
      ..cubicTo(62, 16, 72, 24, 74, 36)
      ..quadraticBezierTo(50, 42, 26, 36)
      ..close();
    canvas.drawPath(
      manteca,
      _gradiente(manteca.getBounds(), const [Colors.white, Color(0xFFE7E5E4)]),
    );
    canvas.drawPath(manteca, _linea(1.2, const Color(0xFFA8A29E)));
    canvas.drawPath(
      Path()
        ..moveTo(40, 26)
        ..quadraticBezierTo(48, 22, 56, 26),
      _linea(1, const Color(0xFFD6D3D1)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorPlato oldDelegate) =>
      oldDelegate.id != id;
}
