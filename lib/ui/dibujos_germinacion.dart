import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

// Dibujos del «Laboratorio de germinación». Son provisionales, hechos con
// formas simples: la judía que se pela y se abre, los sitios donde pasa la
// noche, las macetas del huerto, el germinador de cristal y las escenas de
// las preguntas.

const _pielJudia = Color(0xFF9F3B2B);
const _pielHinchada = Color(0xFFB9573F);
const _carneJudia = Color(0xFFF3E6C4);
const _bordeCarne = Color(0xFFC9B27E);
const _embrion = Color(0xFFDCE59A);
const _bordeEmbrion = Color(0xFF7C8B2A);
const _tallo = Color(0xFF2E9E4F);
const _palido = Color(0xFFE6DF8A);
const _tierra = Color(0xFF8B5A2B);
const _tierraOscura = Color(0xFF6B4423);

Paint _relleno(Color c) => Paint()..color = c;

Paint _trazo(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Una judía con forma de riñón centrada en [c], con la parte hundida arriba.
Path rinon(Offset c, double w, double h) => Path()
  ..moveTo(c.dx - w / 2, c.dy)
  ..cubicTo(
    c.dx - w / 2,
    c.dy - h * .62,
    c.dx - w * .14,
    c.dy - h * .6,
    c.dx,
    c.dy - h * .32,
  )
  ..cubicTo(
    c.dx + w * .14,
    c.dy - h * .6,
    c.dx + w / 2,
    c.dy - h * .62,
    c.dx + w / 2,
    c.dy,
  )
  ..cubicTo(
    c.dx + w / 2,
    c.dy + h * .66,
    c.dx - w / 2,
    c.dy + h * .66,
    c.dx - w / 2,
    c.dy,
  )
  ..close();

/// Una judía entera, con su piel. Seca es pequeña y arrugada; hinchada,
/// grande y lisa.
void pintarGrano(
  Canvas canvas,
  Offset c,
  double escala, {
  bool hinchada = false,
}) {
  final w = (hinchada ? 46 : 36) * escala;
  final h = (hinchada ? 30 : 23) * escala;
  final forma = rinon(c, w, h);
  canvas.drawPath(forma, _relleno(hinchada ? _pielHinchada : _pielJudia));
  canvas.drawPath(forma, _trazo(const Color(0xFF5B1F14), 1.2 * escala));
  // El ombligo de la semilla, por donde estaba pegada a la vaina.
  canvas.drawOval(
    Rect.fromCenter(
      center: c + Offset(0, -h * .2),
      width: w * .18,
      height: h * .12,
    ),
    _relleno(const Color(0xFFF5EBD7)),
  );
  // Brillo y, si está seca, arrugas.
  canvas.drawArc(
    Rect.fromCenter(
      center: c + Offset(-w * .1, h * .05),
      width: w * .6,
      height: h * .5,
    ),
    math.pi * 1.1,
    .9,
    false,
    _trazo(Colors.white.withValues(alpha: .45), 1.6 * escala),
  );
  if (!hinchada) {
    final arruga = _trazo(const Color(0xFF6E2418), .9 * escala);
    for (final dx in [-.22, .05, .25]) {
      canvas.drawArc(
        Rect.fromCenter(
          center: c + Offset(w * dx, h * .18),
          width: w * .2,
          height: h * .3,
        ),
        .3,
        1.6,
        false,
        arruga,
      );
    }
  }
}

/// La plantita dormida: una raicita y dos hojitas.
void _pintarEmbrion(Canvas canvas, Offset c, double s) {
  final cuerpo = Path()
    ..moveTo(c.dx - 4 * s, c.dy - 1 * s)
    ..quadraticBezierTo(
      c.dx - 1 * s,
      c.dy + 4.5 * s,
      c.dx + 4.5 * s,
      c.dy + 2 * s,
    )
    ..lineTo(c.dx + 4 * s, c.dy + .5 * s)
    ..quadraticBezierTo(c.dx, c.dy + 2 * s, c.dx - 2.5 * s, c.dy - 1.5 * s)
    ..close();
  canvas.drawPath(cuerpo, _relleno(_embrion));
  canvas.drawPath(cuerpo, _trazo(_bordeEmbrion, .7 * s));
  for (final lado in [-1.0, 1.0]) {
    final hoja = Path()
      ..moveTo(c.dx - 3.5 * s, c.dy - 1 * s)
      ..quadraticBezierTo(
        c.dx - 5 * s + lado * 1.5 * s,
        c.dy - 5 * s,
        c.dx - 2 * s + lado * 2.2 * s,
        c.dy - 4.5 * s,
      )
      ..quadraticBezierTo(
        c.dx - 2 * s + lado * .5 * s,
        c.dy - 2.5 * s,
        c.dx - 3.5 * s,
        c.dy - 1 * s,
      );
    canvas.drawPath(hoja, _relleno(const Color(0xFFC4D96B)));
    canvas.drawPath(hoja, _trazo(_bordeEmbrion, .6 * s));
  }
}

/// Media judía por dentro: una mitad gorda (cotiledón).
void _pintarMitad(
  Canvas canvas,
  Offset c,
  double s, {
  bool conEmbrion = false,
}) {
  final forma = rinon(c, 44 * s, 30 * s);
  canvas.drawPath(forma, _relleno(_carneJudia));
  canvas.drawPath(forma, _trazo(_bordeCarne, 1.2 * s));
  // Las venitas de la reserva.
  final vena = _trazo(_bordeCarne.withValues(alpha: .55), .7 * s);
  for (final dx in [-10.0, 0.0, 10.0]) {
    canvas.drawLine(
      c + Offset(dx * s * .4, -3 * s),
      c + Offset(dx * s, 9 * s),
      vena,
    );
  }
  if (conEmbrion) _pintarEmbrion(canvas, c + Offset(0, -6 * s), s);
}

/// Dónde está cada parte de la judía abierta, en un lienzo de 100 × 62,5.
const zonasSemilla = {
  'embrion': Rect.fromLTWH(20, 17, 16, 14),
  'cotiledon': Rect.fromLTWH(6, 14, 44, 32),
  'cotiledon-2': Rect.fromLTWH(50, 14, 44, 32),
  'piel': Rect.fromLTWH(36, 48, 28, 13),
};

const aspectoJudia = 100 / 62.5;

class PintorCotiledon extends CustomPainter {
  const PintorCotiledon({required this.embrion});

  final bool embrion;

  @override
  void paint(Canvas canvas, Size size) => _pintarMitad(
    canvas,
    size.center(Offset.zero),
    size.width / 44,
    conEmbrion: embrion,
  );

  @override
  bool shouldRepaint(PintorCotiledon oldDelegate) =>
      oldDelegate.embrion != embrion;
}

/// El plato de la judía. Conserva la piel al abrir las dos mitades.
class PintorPlatoJudia extends CustomPainter {
  const PintorPlatoJudia({this.piel = false});

  final bool piel;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    // La mesa del laboratorio y un plato.
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFEFF6F1)));
    canvas.drawOval(
      Rect.fromLTWH(4 * s, 8 * s, 92 * s, 52 * s),
      _relleno(Colors.white),
    );
    canvas.drawOval(
      Rect.fromLTWH(4 * s, 8 * s, 92 * s, 52 * s),
      _trazo(const Color(0xFFCBD5E1), 1.2 * s),
    );
    if (piel) _pintarPiel(canvas, Offset(50 * s, 54 * s), s);
  }

  void _pintarPiel(Canvas canvas, Offset c, double s) {
    final piel = Path()
      ..moveTo(c.dx - 12 * s, c.dy)
      ..quadraticBezierTo(
        c.dx - 6 * s,
        c.dy - 6 * s,
        c.dx + 2 * s,
        c.dy - 2 * s,
      )
      ..quadraticBezierTo(
        c.dx + 8 * s,
        c.dy - 5 * s,
        c.dx + 12 * s,
        c.dy + 1 * s,
      )
      ..quadraticBezierTo(c.dx + 4 * s, c.dy + 3 * s, c.dx - 12 * s, c.dy)
      ..close();
    canvas.drawPath(piel, _relleno(_pielHinchada));
    canvas.drawPath(piel, _trazo(const Color(0xFF5B1F14), .8 * s));
  }

  @override
  bool shouldRepaint(PintorPlatoJudia old) => old.piel != piel;
}

/// Un sitio donde puede pasar la noche la judía: `agua` (un vaso), `sol` (la
/// ventana) o `nevera`. Si [judia] no es null, la judía está ahí.
class PintorSitio extends CustomPainter {
  const PintorSitio({required this.sitio, this.judia, this.hinchada = false});

  final String sitio;
  final bool? judia;
  final bool hinchada;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final h = size.height / s;
    switch (sitio) {
      case 'agua':
        canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFF1F5F9)));
        final vaso = Path()
          ..moveTo(22 * s, 18 * s)
          ..lineTo(30 * s, (h - 8) * s)
          ..lineTo(70 * s, (h - 8) * s)
          ..lineTo(78 * s, 18 * s);
        final agua = Path()
          ..moveTo(25 * s, 36 * s)
          ..lineTo(30 * s, (h - 8) * s)
          ..lineTo(70 * s, (h - 8) * s)
          ..lineTo(75 * s, 36 * s)
          ..close();
        canvas.drawPath(agua, _relleno(const Color(0xFF93C5FD)));
        if (judia == true) {
          pintarGrano(
            canvas,
            Offset(50 * s, (h - 20) * s),
            s * .9,
            hinchada: hinchada,
          );
        }
        canvas.drawPath(
          agua,
          _relleno(const Color(0xFF60A5FA).withValues(alpha: .25)),
        );
        canvas.drawPath(vaso, _trazo(const Color(0xFF64748B), 2.4 * s));
      case 'sol':
        canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFFFF7D6)));
        final cristal = Rect.fromLTWH(14 * s, 10 * s, 72 * s, (h - 34) * s);
        canvas.drawRect(cristal, _relleno(const Color(0xFFBAE6FD)));
        final sol = Offset(66 * s, 30 * s);
        canvas.drawCircle(sol, 11 * s, _relleno(const Color(0xFFFACC15)));
        final rayo = _trazo(const Color(0xFFF59E0B), 2 * s);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(sol + d * 14 * s, sol + d * 19 * s, rayo);
        }
        canvas.drawRect(cristal, _trazo(const Color(0xFF92400E), 3 * s));
        canvas.drawLine(
          Offset(50 * s, 10 * s),
          Offset(50 * s, cristal.bottom),
          _trazo(const Color(0xFF92400E), 2.5 * s),
        );
        // El alféizar.
        canvas.drawRect(
          Rect.fromLTWH(6 * s, cristal.bottom, 88 * s, 8 * s),
          _relleno(const Color(0xFFD6B98C)),
        );
        if (judia == true) {
          pintarGrano(
            canvas,
            Offset(50 * s, cristal.bottom - 6 * s),
            s * .9,
            hinchada: hinchada,
          );
        }
      default:
        canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFE0F2FE)));
        final nevera = Rect.fromLTWH(18 * s, 6 * s, 64 * s, (h - 12) * s);
        canvas.drawRRect(
          RRect.fromRectAndRadius(nevera, Radius.circular(6 * s)),
          _relleno(Colors.white),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(nevera, Radius.circular(6 * s)),
          _trazo(const Color(0xFF94A3B8), 2.4 * s),
        );
        final balda = _trazo(const Color(0xFFBFDBFE), 2 * s);
        for (final y in [.38, .7]) {
          canvas.drawLine(
            Offset(22 * s, nevera.top + nevera.height * y),
            Offset(78 * s, nevera.top + nevera.height * y),
            balda,
          );
        }
        // Un copo de nieve: hace frío.
        final copo = Offset(30 * s, 18 * s);
        final hielo = _trazo(const Color(0xFF38BDF8), 1.6 * s);
        for (var i = 0; i < 3; i++) {
          final a = i * math.pi / 3;
          final d = Offset(math.cos(a), math.sin(a)) * 6 * s;
          canvas.drawLine(copo - d, copo + d, hielo);
        }
        if (judia == true) {
          pintarGrano(
            canvas,
            Offset(50 * s, nevera.top + nevera.height * .7 - 6 * s),
            s * .9,
            hinchada: hinchada,
          );
        }
    }
  }

  @override
  bool shouldRepaint(PintorSitio old) =>
      old.sitio != sitio || old.judia != judia || old.hinchada != hinchada;
}

/// Color de cada semilla.
Color colorSemilla(String semilla) => switch (semilla) {
  'girasol' => const Color(0xFF334155),
  'rabano' => const Color(0xFF92400E),
  'guisante' => const Color(0xFF65A30D),
  'calabaza' => const Color(0xFFF1E2B3),
  'lechuga' => const Color(0xFF57534E),
  'zanahoria' => const Color(0xFFA16207),
  _ => _pielHinchada,
};

/// Una semilla de [semilla] de [w] de ancho, centrada en [c].
void pintarSemillaDe(
  Canvas canvas,
  Offset c,
  double w,
  String semilla,
  Color color,
  double trazo,
) {
  final h =
      w *
      switch (semilla) {
        'girasol' => .5,
        'rabano' || 'guisante' => .9,
        'calabaza' => .55,
        'lechuga' => .32,
        'zanahoria' => .45,
        _ => .65,
      };
  final forma = semilla == 'judia'
      ? rinon(c, w, h)
      : (Path()..addOval(Rect.fromCenter(center: c, width: w, height: h)));
  canvas.drawPath(forma, _relleno(color));
  canvas.drawPath(forma, _trazo(const Color(0xFF1C1917), trazo));
  if (semilla == 'girasol') {
    final raya = _trazo(Colors.white.withValues(alpha: .7), trazo * .75);
    for (final dy in [-.15, .15]) {
      canvas.drawLine(
        c + Offset(-w * .35, h * dy),
        c + Offset(w * .35, h * dy),
        raya,
      );
    }
  }
  if (semilla == 'calabaza') {
    // El reborde de la pipa.
    canvas.drawOval(
      Rect.fromCenter(center: c, width: w * .8, height: h * .65),
      _trazo(const Color(0xFFC9B27E), trazo * .8),
    );
  }
}

/// La semilla de la ficha a su tamaño real, encima de una regla de 2 cm.
class PintorFichaSemilla extends CustomPainter {
  const PintorFichaSemilla({required this.semilla, required this.tamano});

  final String semilla;
  final double tamano;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final ancho = tamano * (c.maxWidth - 12) / 2;
      final alto = math.max(4.0, ancho * .6);
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: this),
          Positioned(
            left: 6,
            bottom: 20,
            width: ancho,
            height: alto,
            child: IlustracionEstatica(
              grupo: 'germinacion',
              id: 'semilla-$semilla',
              respaldo: CustomPaint(painter: _PintorSemillaMedida(semilla)),
            ),
          ),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final cm = (size.width - 12) / 2;
    final base = size.height - 18;
    final regla = Rect.fromLTWH(6, base, cm * 2, 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, const Radius.circular(2)),
      _relleno(const Color(0xFFFDE68A)),
    );
    final raya = _trazo(const Color(0xFF78350F), 1);
    for (var mm = 0; mm <= 20; mm++) {
      final x = 6 + cm * mm / 10;
      final largo = mm % 10 == 0 ? 8.0 : (mm % 5 == 0 ? 6.0 : 3.5);
      canvas.drawLine(Offset(x, base), Offset(x, base + largo), raya);
    }
    for (final n in [0, 1, 2]) {
      final texto = TextPainter(
        text: TextSpan(
          text: '$n',
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w800,
            color: Color(0xFF78350F),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(
        canvas,
        Offset(
          6 + cm * n - texto.width / 2 + (n == 0 ? 3 : (n == 2 ? -3 : 0)),
          base + 7,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(PintorFichaSemilla old) => false;
}

class _PintorSemillaMedida extends CustomPainter {
  const _PintorSemillaMedida(this.semilla);

  final String semilla;

  @override
  void paint(Canvas canvas, Size size) {
    pintarSemillaDe(
      canvas,
      size.center(Offset.zero),
      size.width,
      semilla,
      colorSemilla(semilla),
      1,
    );
  }

  @override
  bool shouldRepaint(_PintorSemillaMedida old) => old.semilla != semilla;
}

/// Píxeles del lienzo (de 100 de ancho) por centímetro de tierra.
const cmEnSiembra = 6.5;

/// Dónde empieza la tierra en el corte, en el lienzo.
const sueloEnSiembra = 18.0;

const aspectoSiembra = .8;

/// Un corte de tierra: la semilla a [profundidad] cm, con su brote [subido]
/// cm hacia arriba. [reserva] es la comida que le queda (de 1 a 0).
class PintorSiembra extends CustomPainter {
  const PintorSiembra({
    required this.semilla,
    required this.tamano,
    required this.profundidad,
    this.subido = 0,
    this.salio = false,
    this.reserva,
    this.hojas = 0,
  });

  final String semilla;
  final double tamano;
  final double profundidad;
  final double subido;
  final bool salio;

  /// La barra de comida; si es null, no se dibuja.
  final double? reserva;

  /// Lo abiertas que están las hojas al salir (0 a 1).
  final double hojas;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final alto = size.height / s;
    final suelo = sueloEnSiembra * s;
    // Cielo y tierra con capas.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, suelo),
      _relleno(const Color(0xFFBAE6FD)),
    );
    canvas.drawCircle(
      Offset(84 * s, 8 * s),
      6 * s,
      _relleno(const Color(0xFFFACC15)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, size.width, size.height - suelo),
      _relleno(_tierra),
    );
    final grumo = _relleno(_tierraOscura);
    final azar = math.Random(3);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(
          azar.nextDouble() * 100 * s,
          (sueloEnSiembra +
                  2 +
                  azar.nextDouble() * (alto - sueloEnSiembra - 2)) *
              s,
        ),
        (.6 + azar.nextDouble()) * s,
        grumo,
      );
    }
    final semillaEn = Offset(48 * s, suelo + profundidad * cmEnSiembra * s);
    // El brote sube desde la semilla.
    if (subido > 0) {
      final arriba = semillaEn.dy - subido * cmEnSiembra * s;
      final verde = salio && arriba <= suelo + .5;
      final tallo = Path()
        ..moveTo(semillaEn.dx, semillaEn.dy)
        ..cubicTo(
          semillaEn.dx + 3 * s,
          (semillaEn.dy + arriba) / 2,
          semillaEn.dx - 3 * s,
          (semillaEn.dy + arriba) / 2,
          semillaEn.dx,
          arriba,
        );
      canvas.drawPath(tallo, _trazo(verde ? _tallo : _palido, 2.4 * s));
      // La raíz.
      canvas.drawLine(
        semillaEn,
        semillaEn + Offset(-1 * s, math.min(subido, 2) * 3 * s),
        _trazo(const Color(0xFFF5F5F4), 1.6 * s),
      );
      if (!verde) {
        // El gancho del brote, que empuja la tierra.
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(semillaEn.dx + 1.5 * s, arriba),
            width: 3 * s,
            height: 3 * s,
          ),
          math.pi,
          math.pi,
          false,
          _trazo(_palido, 2.4 * s),
        );
      }
      if (salio && hojas > 0) {
        final punta = Offset(semillaEn.dx, suelo - 10 * hojas * s);
        canvas.drawLine(
          Offset(semillaEn.dx, suelo),
          punta,
          _trazo(_tallo, 2.4 * s),
        );
        final tam = 10 * hojas * s;
        for (final lado in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(punta.dx, punta.dy);
          canvas.rotate(lado * -.4);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(lado * tam * .6, 0),
              width: tam * 1.2,
              height: tam * .55,
            ),
            _relleno(const Color(0xFF22A05A)),
          );
          canvas.restore();
        }
      }
    }
    _pintarSemilla(canvas, semillaEn, s);
    if (reserva case final r?) _pintarReserva(canvas, s, alto, r);
  }

  void _pintarSemilla(Canvas canvas, Offset c, double s) {
    final w = tamano * cmEnSiembra * s;
    // Gasta su comida: cuanto menos le queda, más arrugada.
    final gastada = (reserva == null ? 0.0 : 1 - reserva!).clamp(0.0, 1.0);
    final color = Color.lerp(
      colorSemilla(semilla),
      const Color(0xFF78716C),
      gastada * .6,
    )!;
    final escala = 1 - gastada * .25;
    // Las semillas diminutas se agrandan un poco para que se vean.
    pintarSemillaDe(
      canvas,
      c,
      math.max(w * escala, 3 * s),
      semilla,
      color,
      .8 * s,
    );
  }

  void _pintarReserva(Canvas canvas, double s, double alto, double r) {
    final marco = Rect.fromLTWH(86 * s, 26 * s, 9 * s, (alto - 34) * s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(marco, Radius.circular(2 * s)),
      _relleno(Colors.white.withValues(alpha: .85)),
    );
    final lleno = Rect.fromLTRB(
      marco.left + 1.2 * s,
      marco.bottom - 1.2 * s - (marco.height - 2.4 * s) * r.clamp(0.0, 1.0),
      marco.right - 1.2 * s,
      marco.bottom - 1.2 * s,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lleno, Radius.circular(1.4 * s)),
      _relleno(r < .15 ? const Color(0xFFDC2626) : const Color(0xFFF59E0B)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(marco, Radius.circular(2 * s)),
      _trazo(const Color(0xFF1C1917), .8 * s),
    );
    // Una semillita encima: es la comida de la semilla.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(marco.center.dx, marco.top - 4 * s),
        width: 7 * s,
        height: 4.5 * s,
      ),
      _relleno(const Color(0xFFF59E0B)),
    );
  }

  @override
  bool shouldRepaint(PintorSiembra old) =>
      old.profundidad != profundidad ||
      old.subido != subido ||
      old.salio != salio ||
      old.reserva != reserva ||
      old.hojas != hojas ||
      old.semilla != semilla;
}

/// Una mitad gorda de judía, sola, en una maceta recién regada.
class PintorMitadSembrada extends CustomPainter {
  const PintorMitadSembrada();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFEFF6F1)));
    final maceta = Path()
      ..moveTo(22 * s, 30 * s)
      ..lineTo(30 * s, 58 * s)
      ..lineTo(70 * s, 58 * s)
      ..lineTo(78 * s, 30 * s)
      ..close();
    canvas.drawPath(maceta, _relleno(const Color(0xFFC2410C)));
    canvas.drawRect(
      Rect.fromLTWH(20 * s, 26 * s, 60 * s, 6 * s),
      _relleno(const Color(0xFFEA580C)),
    );
    canvas.drawRect(
      Rect.fromLTWH(23 * s, 24 * s, 54 * s, 4 * s),
      _relleno(_tierra),
    );
    canvas.save();
    canvas.translate(50 * s, 20 * s);
    canvas.scale(.55);
    _pintarMitad(canvas, Offset.zero, s);
    canvas.restore();
    final gota = _relleno(const Color(0xFF3B82F6));
    for (final (dx, dy) in [(34.0, 8.0), (62.0, 6.0), (70.0, 14.0)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(dx * s, dy * s),
          width: 2.4 * s,
          height: 3.6 * s,
        ),
        gota,
      );
    }
  }

  @override
  bool shouldRepaint(PintorMitadSembrada old) => false;
}

/// Aspecto (alto / ancho) de una maceta de Medio.
const aspectoMaceta = 1.0;

const _azulAgua = Color(0xFF3B82F6);
const _raiz = Color(0xFFFAFAF9);
const _bordeRaiz = Color(0xFFA8A29E);

/// Una raíz o un tallo que va de [desde] y crece [pasos] pasos de [paso],
/// empezando en el ángulo [inicio] y girando poco a poco hacia [objetivo]
/// (en radianes, en la pantalla: π/2 es hacia abajo).
Path _crecer(
  Offset desde,
  double inicio,
  double objetivo,
  int pasos,
  double paso,
) {
  final camino = Path()..moveTo(desde.dx, desde.dy);
  var a = inicio;
  var p = desde;
  for (var i = 0; i < pasos; i++) {
    var giro = objetivo - a;
    while (giro > math.pi) {
      giro -= 2 * math.pi;
    }
    while (giro <= -math.pi + .01) {
      giro += 2 * math.pi;
    }
    a += giro.clamp(-.11, .11);
    p += Offset(math.cos(a), math.sin(a)) * paso;
    camino.lineTo(p.dx, p.dy);
  }
  return camino;
}

void _pintarRaiz(Canvas canvas, Path raiz, double s) {
  canvas.drawPath(raiz, _trazo(_bordeRaiz, 3.2 * s));
  canvas.drawPath(raiz, _trazo(_raiz, 2 * s));
}

/// Dos hojitas en [punta], de [tam] de largo.
void _pintarHojitas(Canvas canvas, Offset punta, double tam, Color color) {
  for (final lado in [-1.0, 1.0]) {
    canvas.save();
    canvas.translate(punta.dx, punta.dy);
    canvas.rotate(lado * -.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(lado * tam * .55, 0),
        width: tam * 1.1,
        height: tam * .5,
      ),
      _relleno(color),
    );
    canvas.restore();
  }
}

/// Un copo de nieve en [c].
void _pintarCopo(Canvas canvas, Offset c, double r, Paint trazo) {
  for (var i = 0; i < 3; i++) {
    final a = i * math.pi / 3;
    final d = Offset(math.cos(a), math.sin(a)) * r;
    canvas.drawLine(c - d, c + d, trazo);
  }
}

/// Una maceta del huerto de Medio vista de frente, con las pistas de su
/// [problema] (uno de `problemasHuerto`, o `bien` si no le pasa nada). Con
/// [lupa] se ve, en un círculo, la semilla bajo la tierra.
///
/// [herramienta] es la que se está usando y [t] lo que ha avanzado, de 0 a 1:
/// primero se usa y luego pasan los días. Si [arregla], el problema se va y
/// sale la plantita.
class PintorMaceta extends CustomPainter {
  const PintorMaceta({
    required this.problema,
    this.lupa = false,
    this.herramienta,
    this.arregla = false,
    this.t = 0,
    this.conEscena = true,
  });

  final String problema;
  final bool lupa;
  final String? herramienta;
  final bool arregla;
  final double t;
  final bool conEscena;

  double get _arreglo => arregla ? ((t - .3) / .35).clamp(0.0, 1.0) : 0.0;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final maceta = problema == 'honda' ? 'bien' : problema;
      final verCorte = lupa && (!arregla || t <= .3 || t >= 1);
      return IlustracionEstatica(
        grupo: 'germinacion',
        id: 'maceta-$maceta',
        respaldo: CustomPaint(painter: this),
        sobreImagen: Stack(
          fit: StackFit.expand,
          children: [
            if (_arreglo > 0 && maceta != 'bien')
              Opacity(
                opacity: _arreglo,
                child: const IlustracionEstatica(
                  grupo: 'germinacion',
                  id: 'maceta-bien',
                  respaldo: SizedBox.expand(),
                ),
              ),
            CustomPaint(
              painter: PintorMaceta(
                problema: problema,
                lupa: lupa,
                herramienta: herramienta,
                arregla: arregla,
                t: t,
                conEscena: false,
              ),
            ),
            if (verCorte)
              Positioned(
                left: 34.15 * s,
                top: 54.15 * s,
                width: 31.7 * s,
                height: 31.7 * s,
                child: ClipOval(
                  child: IlustracionEstatica(
                    grupo: 'germinacion',
                    id: 'lupa-${arregla && t >= 1 ? 'bien' : problema}',
                    respaldo: const SizedBox.expand(),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    // Cuánto se ha ido el problema y cuánto ha crecido la plantita.
    final arreglo = _arreglo;
    final brote = arregla ? ((t - .6) / .4).clamp(0.0, 1.0) : 0.0;
    if (conEscena) _pintarBase(canvas, size, s, arreglo);

    // La lámpara, detrás de la maceta.
    final uso = (t / .3).clamp(0.0, 1.0);
    if (herramienta == 'luz') {
      final pie = _trazo(const Color(0xFF475569), 1.8 * s);
      canvas.drawLine(Offset(8 * s, 88 * s), Offset(8 * s, 22 * s), pie);
      canvas.drawLine(Offset(8 * s, 22 * s), Offset(22 * s, 26 * s), pie);
      canvas.drawCircle(
        Offset(26 * s, 32 * s),
        16 * s * uso,
        _relleno(const Color(0xFFFDE047).withValues(alpha: .45)),
      );
      final pantalla = Path()
        ..moveTo(18 * s, 22 * s)
        ..lineTo(32 * s, 28 * s)
        ..lineTo(24 * s, 34 * s)
        ..close();
      canvas.drawPath(pantalla, _relleno(const Color(0xFF334155)));
    }

    // Lo que hace cada herramienta.
    switch (herramienta) {
      case 'regar' when t < .4:
        final gota = _relleno(_azulAgua);
        for (var i = 0; i < 6; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(
                (35 + i * 6) * s,
                (18 + (i % 2) * 5 + uso * 24) * s,
              ),
              width: 2 * s,
              height: 3.2 * s,
            ),
            gota,
          );
        }
      case 'drenar':
        final agujero = _relleno(const Color(0xFF431407));
        for (final x in [42.0, 50.0, 58.0]) {
          canvas.drawCircle(Offset(x * s, 84 * s), 1.4 * s * uso, agujero);
          if (problema == 'charco' && t < .7) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(x * s, (88 + uso * 6) * s),
                width: 1.6 * s,
                height: 2.6 * s,
              ),
              _relleno(_azulAgua),
            );
          }
        }
      case 'tapar' when t < .4:
        final grano = _relleno(_tierraOscura);
        for (var i = 0; i < 7; i++) {
          canvas.drawCircle(
            Offset((38 + i * 4) * s, (24 + (i % 3) * 3 + uso * 20) * s),
            1.3 * s,
            grano,
          );
        }
      case 'subir' when t < .45:
        // Una pala de jardín.
        canvas.save();
        canvas.translate(70 * s, 32 * s);
        canvas.rotate(.6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-2 * s, -14 * s, 4 * s, 10 * s),
            Radius.circular(1.5 * s),
          ),
          _relleno(const Color(0xFF92400E)),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-4 * s, -4 * s)
            ..lineTo(4 * s, -4 * s)
            ..lineTo(0, 8 * s)
            ..close(),
          _relleno(const Color(0xFF94A3B8)),
        );
        canvas.restore();
    }

    // La plantita que sale.
    if (brote > 0) {
      final punta = Offset(50 * s, (46 - 20 * brote) * s);
      canvas.drawLine(Offset(50 * s, 46.5 * s), punta, _trazo(_tallo, 2.4 * s));
      _pintarHojitas(canvas, punta, 9 * brote * s, const Color(0xFF22A05A));
    }

    // La campana que abriga la maceta.
    if (herramienta == 'abrigar') {
      final campana = Path()
        ..moveTo(16 * s, 88 * s)
        ..lineTo(16 * s, 40 * s)
        ..quadraticBezierTo(16 * s, 14 * s, 50 * s, 14 * s)
        ..quadraticBezierTo(84 * s, 14 * s, 84 * s, 40 * s)
        ..lineTo(84 * s, 88 * s);
      canvas.drawPath(
        campana,
        _relleno(Colors.white.withValues(alpha: .25 * uso)),
      );
      canvas.drawPath(
        campana,
        _trazo(Colors.white.withValues(alpha: .9 * uso), 1.6 * s),
      );
    }

    if (lupa) _pintarLupa(canvas, s, arreglo, brote);
  }

  void _pintarBase(Canvas canvas, Size size, double s, double arreglo) {
    final queda = 1 - arreglo;

    // El cielo y el tiempo que hace.
    canvas.drawRect(
      Offset.zero & size,
      _relleno(switch (problema) {
        'seca' => const Color(0xFFFDE68A),
        'charco' => const Color(0xFFCBD5E1),
        'helada' => const Color(0xFFDCEEFB),
        _ => const Color(0xFFE0F2FE),
      }),
    );
    switch (problema) {
      case 'seca':
        final sol = Offset(82 * s, 16 * s);
        final rayo = _trazo(const Color(0xFFF59E0B), 1.6 * s);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(sol + d * 12 * s, sol + d * 16 * s, rayo);
        }
        canvas.drawCircle(sol, 10 * s, _relleno(const Color(0xFFF59E0B)));
      case 'charco':
        final nube = _relleno(const Color(0xFF94A3B8));
        for (final (dx, dy, r) in [
          (22.0, 16.0, 7.0),
          (31.0, 12.0, 9.0),
          (40.0, 16.0, 7.0),
          (70.0, 20.0, 6.0),
          (78.0, 17.0, 7.5),
        ]) {
          canvas.drawCircle(Offset(dx * s, dy * s), r * s, nube);
        }
      case 'helada':
        final hielo = _trazo(const Color(0xFF60A5FA), 1.3 * s);
        for (final (dx, dy) in [
          (14.0, 14.0),
          (34.0, 26.0),
          (66.0, 12.0),
          (86.0, 28.0),
          (10.0, 40.0),
          (90.0, 50.0),
        ]) {
          _pintarCopo(canvas, Offset(dx * s, dy * s), 3.2 * s, hielo);
        }
      default:
        canvas.drawCircle(
          Offset(84 * s, 14 * s),
          7 * s,
          _relleno(const Color(0xFFFACC15)),
        );
    }

    // La mesa y la maceta.
    canvas.drawRect(
      Rect.fromLTWH(0, 88 * s, size.width, size.height - 88 * s),
      _relleno(const Color(0xFFA8A29E)),
    );
    final cuerpo = Path()
      ..moveTo(24 * s, 52 * s)
      ..lineTo(31 * s, 88 * s)
      ..lineTo(69 * s, 88 * s)
      ..lineTo(76 * s, 52 * s)
      ..close();
    canvas.drawPath(cuerpo, _relleno(const Color(0xFFC2410C)));
    final borde = RRect.fromRectAndRadius(
      Rect.fromLTWH(20 * s, 45 * s, 60 * s, 8 * s),
      Radius.circular(2 * s),
    );
    canvas.drawRRect(borde, _relleno(const Color(0xFFEA580C)));

    // La tierra, vista desde arriba.
    final superficie = Rect.fromCenter(
      center: Offset(50 * s, 46.5 * s),
      width: 54 * s,
      height: 7 * s,
    );
    const tierraSeca = Color(0xFFD6B48A);
    final colorTierra = switch (problema) {
      'seca' => Color.lerp(tierraSeca, _tierra, arreglo)!,
      'charco' => Color.lerp(_tierraOscura, _tierra, arreglo)!,
      _ => _tierra,
    };
    canvas.drawOval(superficie, _relleno(colorTierra));
    switch (problema) {
      case 'seca' when queda > 0:
        final grieta = _trazo(
          const Color(0xFF78350F).withValues(alpha: queda),
          .9 * s,
        );
        for (final (x1, y1, x2, y2) in [
          (30.0, 46.0, 38.0, 48.0),
          (38.0, 48.0, 44.0, 45.5),
          (52.0, 47.5, 60.0, 45.0),
          (60.0, 45.0, 68.0, 47.5),
          (45.0, 49.0, 50.0, 47.0),
        ]) {
          canvas.drawLine(
            Offset(x1 * s, y1 * s),
            Offset(x2 * s, y2 * s),
            grieta,
          );
        }
      case 'charco' when queda > 0:
        canvas.drawOval(
          Rect.fromCenter(
            center: superficie.center,
            width: superficie.width * (.15 + .8 * queda),
            height: superficie.height * .8,
          ),
          _relleno(const Color(0xFF60A5FA).withValues(alpha: .8 * queda)),
        );
        final burbuja = _trazo(Colors.white.withValues(alpha: queda), .8 * s);
        for (final (dx, dy, r) in [
          (40.0, 46.0, 1.4),
          (55.0, 47.0, 1.1),
          (62.0, 45.5, 1.6),
        ]) {
          canvas.drawCircle(Offset(dx * s, dy * s), r * s, burbuja);
        }
      case 'helada' when queda > 0:
        canvas.drawOval(
          superficie,
          _relleno(Colors.white.withValues(alpha: .88 * queda)),
        );
        // Carámbanos colgando del borde.
        final hielo = _relleno(
          const Color(0xFFBFDBFE).withValues(alpha: queda),
        );
        for (final (x, largo) in [
          (26.0, 6.0),
          (34.0, 4.0),
          (47.0, 7.0),
          (58.0, 4.5),
          (70.0, 6.0),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo((x - 2) * s, 53 * s)
              ..lineTo((x + 2) * s, 53 * s)
              ..lineTo(x * s, (53 + largo) * s)
              ..close(),
            hielo,
          );
        }
      case 'pajaro' when arreglo < .5:
        // La semilla al aire, con picotazos, y el pájaro en el borde.
        pintarGrano(canvas, Offset(57 * s, 45.6 * s), .2 * s, hinchada: true);
        final picotazo = _relleno(_tierraOscura);
        for (final (dx, dy) in [(42.0, 47.0), (46.0, 45.5), (64.0, 47.5)]) {
          canvas.drawCircle(Offset(dx * s, dy * s), .9 * s, picotazo);
        }
        _pintarPajaro(canvas, Offset(30 * s, 39 * s), s);
    }
  }

  void _pintarPajaro(Canvas canvas, Offset c, double s) {
    final pluma = _relleno(const Color(0xFF78350F));
    canvas.drawOval(
      Rect.fromCenter(center: c, width: 12 * s, height: 8 * s),
      pluma,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 5 * s, c.dy - 1 * s)
        ..lineTo(c.dx - 11 * s, c.dy - 4 * s)
        ..lineTo(c.dx - 10 * s, c.dy + 1 * s)
        ..close(),
      pluma,
    );
    final cabeza = c + Offset(6 * s, -3 * s);
    canvas.drawCircle(cabeza, 3.6 * s, pluma);
    canvas.drawPath(
      Path()
        ..moveTo(cabeza.dx + 3 * s, cabeza.dy - 1 * s)
        ..lineTo(cabeza.dx + 7 * s, cabeza.dy + 1.5 * s)
        ..lineTo(cabeza.dx + 2.6 * s, cabeza.dy + 1.4 * s)
        ..close(),
      _relleno(const Color(0xFFF59E0B)),
    );
    canvas.drawCircle(
      cabeza + Offset(1 * s, -1 * s),
      .8 * s,
      _relleno(Colors.black),
    );
    final pata = _trazo(const Color(0xFFF59E0B), .8 * s);
    for (final dx in [-1.5, 1.5]) {
      canvas.drawLine(
        c + Offset(dx * s, 3.5 * s),
        c + Offset(dx * s, 6.5 * s),
        pata,
      );
    }
  }

  /// Lo que se ve con la lupa: un corte de la tierra con la semilla.
  void _pintarLupa(Canvas canvas, double s, double arreglo, double brote) {
    final centro = Offset(50 * s, 70 * s);
    final radio = 17 * s;
    final circulo = Path()
      ..addOval(Rect.fromCircle(center: centro, radius: radio));
    canvas.save();
    canvas.clipPath(circulo);
    canvas.drawCircle(
      centro,
      radio,
      _relleno(switch (problema) {
        'seca' => Color.lerp(const Color(0xFFC9A57A), _tierra, arreglo)!,
        'charco' => Color.lerp(const Color(0xFF4A3220), _tierra, arreglo)!,
        _ => _tierra,
      }),
    );
    final grumo = _relleno(_tierraOscura);
    final azar = math.Random(5);
    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(
        centro +
            Offset(
              (azar.nextDouble() - .5) * 2 * radio,
              (azar.nextDouble() - .5) * 2 * radio,
            ),
        (.5 + azar.nextDouble() * .8) * s,
        grumo,
      );
    }
    if (problema == 'charco' && arreglo < 1) {
      // Agua entre los granos de tierra y burbujas que suben.
      canvas.drawCircle(
        centro,
        radio,
        _relleno(
          const Color(0xFF60A5FA).withValues(alpha: .45 * (1 - arreglo)),
        ),
      );
      final burbuja = _trazo(
        Colors.white.withValues(alpha: 1 - arreglo),
        .7 * s,
      );
      for (final (dx, dy) in [(-6.0, -8.0), (7.0, -4.0), (-2.0, -12.0)]) {
        canvas.drawCircle(centro + Offset(dx * s, dy * s), 1.2 * s, burbuja);
      }
    }
    final honda = problema == 'honda';
    final y = honda ? 79.0 + (62 - 79) * arreglo : 62.0;
    final semilla = Offset(50 * s, y * s);
    final escala = .34 * s;
    if (brote > 0 || problema == 'bien') {
      final crecido = problema == 'bien' ? .6 : brote;
      _pintarRaiz(
        canvas,
        _crecer(
          semilla + Offset(-4 * s, 3 * s),
          math.pi / 2,
          math.pi / 2,
          (crecido * 14).round(),
          s,
        ),
        s,
      );
      final arriba = problema == 'bien'
          ? semilla.dy - 8 * s
          : centro.dy - radio - 2 * s;
      canvas.drawLine(
        semilla + Offset(2 * s, -3 * s),
        Offset(semilla.dx + 2 * s, arriba),
        _trazo(problema == 'bien' ? _palido : _tallo, 2 * s),
      );
      if (problema == 'bien') {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(semilla.dx + 3.5 * s, arriba),
            width: 3 * s,
            height: 3 * s,
          ),
          math.pi,
          math.pi,
          false,
          _trazo(_palido, 2 * s),
        );
      }
    }
    final hielo = _trazo(
      const Color(0xFF2563EB).withValues(alpha: 1 - arreglo),
      .8 * s,
    );
    switch (problema) {
      case 'pajaro' when arreglo < .5:
        // El hoyo vacío: la semilla no está.
        canvas.drawOval(
          Rect.fromCenter(center: semilla, width: 12 * s, height: 6 * s),
          _relleno(const Color(0xFF3F2A17)),
        );
      case 'charco' when arreglo < .5:
        // Ahogada, la semilla se pudre.
        final forma = rinon(semilla, 15 * s, 10 * s);
        canvas.drawPath(forma, _relleno(const Color(0xFF57534E)));
        canvas.drawPath(forma, _trazo(const Color(0xFF292524), .8 * s));
        final moho = _relleno(const Color(0xFFD6D3D1));
        for (final (dx, dy) in [(-3.0, 0.0), (2.0, 1.5), (4.0, -1.0)]) {
          canvas.drawCircle(semilla + Offset(dx * s, dy * s), .8 * s, moho);
        }
      case 'honda' when arreglo < .5:
        pintarGrano(canvas, semilla, escala, hinchada: true);
        // Un brote pálido que se quedó sin comida antes de llegar arriba.
        final tallo = Path()
          ..moveTo(semilla.dx + 2 * s, semilla.dy - 3 * s)
          ..quadraticBezierTo(
            semilla.dx + 5 * s,
            semilla.dy - 9 * s,
            semilla.dx + 1 * s,
            semilla.dy - 13 * s,
          );
        canvas.drawPath(tallo, _trazo(_palido, 1.8 * s));
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(semilla.dx + 2.4 * s, semilla.dy - 13 * s),
            width: 3 * s,
            height: 3 * s,
          ),
          math.pi,
          math.pi,
          false,
          _trazo(_palido, 1.8 * s),
        );
      default:
        pintarGrano(
          canvas,
          semilla,
          escala,
          hinchada: problema != 'seca' || arreglo > .5,
        );
        if (problema == 'helada' && arreglo < 1) {
          _pintarCopo(canvas, semilla + Offset(-5 * s, -5 * s), 2.6 * s, hielo);
          _pintarCopo(canvas, semilla + Offset(6 * s, 3 * s), 2 * s, hielo);
        }
    }
    canvas.restore();
    canvas.drawCircle(centro, radio, _trazo(const Color(0xFF334155), 2.4 * s));
    canvas.drawLine(
      centro + Offset(radio * .72, radio * .72),
      centro + Offset(radio * 1.15, radio * 1.15),
      _trazo(const Color(0xFF334155), 3.4 * s),
    );
  }

  @override
  bool shouldRepaint(PintorMaceta old) =>
      old.problema != problema ||
      old.lupa != lupa ||
      old.herramienta != herramienta ||
      old.arregla != arregla ||
      old.conEscena != conEscena ||
      old.t != t;
}

/// El germinador de cristal de Difícil: una judía apretada contra el cristal
/// con su raíz. El bote está girado [giro] grados (en el sentido de las agujas
/// del reloj) y [crecido] (de 0 a 1) es lo que han crecido después la raíz y
/// el tallo: la raíz se curva hacia abajo y el tallo hacia arriba.
class PintorGerminador extends CustomPainter {
  const PintorGerminador({required this.giro, this.crecido = 0});

  final int giro;
  final double crecido;

  Widget construirEscena(Widget semilla) => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFFF1F5F9)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 8 * s,
            child: const ColoredBox(color: Color(0xFFD6D3D1)),
          ),
          Positioned(
            left: 24 * s,
            top: 10 * s,
            width: 52 * s,
            height: 76 * s,
            child: Transform.rotate(
              angle: giro * math.pi / 180,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: IlustracionEstatica(
                      grupo: 'germinacion',
                      id: 'germinador',
                      ajuste: BoxFit.contain,
                      respaldo: CustomPaint(painter: _PintorBote()),
                    ),
                  ),
                  Positioned(
                    left: 17 * s,
                    top: 26.5 * s,
                    width: 18 * s,
                    height: 11 * s,
                    child: semilla,
                  ),
                ],
              ),
            ),
          ),
          CustomPaint(painter: this),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final centro = Offset(50 * s, 48 * s);
    final angulo = giro * math.pi / 180;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(angulo);
    _pintarRaiz(
      canvas,
      Path()
        ..moveTo(0, 0)
        ..lineTo(0, 13 * s),
      s,
    );
    canvas.restore();

    if (crecido <= 0) return;
    Offset girado(Offset o) => Offset(
      o.dx * math.cos(angulo) - o.dy * math.sin(angulo),
      o.dx * math.sin(angulo) + o.dy * math.cos(angulo),
    );
    // La raíz sigue creciendo desde su punta y busca el suelo.
    _pintarRaiz(
      canvas,
      _crecer(
        centro + girado(Offset(0, 13 * s)),
        math.pi / 2 + angulo,
        math.pi / 2,
        (crecido * 30).round(),
        s,
      ),
      s,
    );
    // El tallo sale por el otro lado y busca arriba.
    final tallo = ((crecido - .25) / .75).clamp(0.0, 1.0);
    if (tallo > 0) {
      final camino = _crecer(
        centro + girado(Offset(0, -12 * s)),
        -math.pi / 2 + angulo,
        -math.pi / 2,
        (tallo * 26).round(),
        s,
      );
      canvas.drawPath(camino, _trazo(const Color(0xFF65A30D), 2.4 * s));
      if (tallo > .7) {
        final fin = camino.computeMetrics().last;
        final punta = fin.getTangentForOffset(fin.length)!.position;
        _pintarHojitas(
          canvas,
          punta,
          8 * ((tallo - .7) / .3) * s,
          const Color(0xFF22A05A),
        );
      }
    }
  }

  @override
  bool shouldRepaint(PintorGerminador old) =>
      old.giro != giro || old.crecido != crecido;
}

class _PintorBote extends CustomPainter {
  const _PintorBote();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 52;
    final centro = size.center(Offset.zero);
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    final vidrio = RRect.fromRectAndRadius(
      Rect.fromLTWH(-24 * s, -32 * s, 48 * s, 66 * s),
      Radius.circular(6 * s),
    );
    canvas.drawRRect(vidrio, _relleno(Colors.white.withValues(alpha: .7)));
    canvas.drawRect(
      Rect.fromLTWH(-20 * s, -28 * s, 40 * s, 58 * s),
      _relleno(const Color(0xFFFFFBEB)),
    );
    // Gotas en el papel secante mojado.
    final gota = _relleno(const Color(0xFF93C5FD));
    for (final (dx, dy) in [(-14.0, 20.0), (12.0, 14.0), (-8.0, -20.0)]) {
      canvas.drawCircle(Offset(dx * s, dy * s), 1.2 * s, gota);
    }
    canvas.drawRRect(vidrio, _trazo(const Color(0xFF64748B), 2 * s));
    // La tapa, para ver cómo está girado.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-26 * s, -38 * s, 52 * s, 7 * s),
        Radius.circular(2 * s),
      ),
      _relleno(const Color(0xFF0F766E)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorBote old) => false;
}

/// Aspecto (alto / ancho) de una plantita del experimento de los cotiledones.
const aspectoPlantula = 1.9;

/// Dónde está, en el lienzo de una plantita (100 de ancho), la marca de
/// altura [n].
double alturaEnPlantula(double n) => 168 - n * 28;

/// Una plantita del experimento de Difícil con [cotiledones] (2, 1 o 0), de
/// [altura] marcas de alto. [prediccion] es la marca de lo que se cree que
/// crecerá. Los cotiledones encogen según la plantita gasta su comida.
class PintorPlantula extends CustomPainter {
  const PintorPlantula({
    required this.cotiledones,
    required this.altura,
    this.prediccion,
  });

  final int cotiledones;
  final double altura;
  final int? prediccion;

  Widget construirEscena() => LayoutBuilder(
    builder: (context, c) {
      final s = c.maxWidth / 100;
      final alto = math.max(14.0, altura * 28) * s;
      final ancho = (16 + 6 * altura) * s;
      final lleno = 1 - altura / 7;
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: this),
          Positioned(
            left: (c.maxWidth - ancho) / 2,
            top: alturaEnPlantula(0) * s - alto,
            width: ancho,
            height: alto,
            child: const IlustracionEstatica(
              grupo: 'germinacion',
              id: 'plantula',
              respaldo: CustomPaint(painter: _PintorTalloPlantula()),
            ),
          ),
          for (final lado in [-1, 1].take(cotiledones))
            Positioned(
              left: (50 + lado * 10 - 9 * lleno) * s,
              top: (alturaEnPlantula(0) - 8 - 5.5 * lleno) * s,
              width: 18 * lleno * s,
              height: 11 * lleno * s,
              child: const IlustracionEstatica(
                grupo: 'germinacion',
                id: 'cotiledon-derecho',
                respaldo: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _carneJudia,
                    borderRadius: BorderRadius.all(Radius.elliptical(8, 5)),
                  ),
                ),
              ),
            ),
          if (prediccion case final n?)
            CustomPaint(painter: _PintorMarcaPlantula(n)),
        ],
      );
    },
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFF8FAFC)));
    final suelo = alturaEnPlantula(0) * s;
    // Las rayas de las marcas.
    final raya = _trazo(const Color(0xFFE2E8F0), 1 * s);
    for (var n = 1; n <= 5; n++) {
      final y = alturaEnPlantula(n.toDouble()) * s;
      canvas.drawLine(Offset(4 * s, y), Offset(96 * s, y), raya);
    }
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, size.width, size.height - suelo),
      _relleno(_tierra),
    );
    _pintarRaiz(
      canvas,
      _crecer(
        Offset(50 * s, suelo),
        math.pi / 2,
        math.pi / 2,
        (8 + altura * 2).round(),
        s,
      ),
      s,
    );
  }

  @override
  bool shouldRepaint(PintorPlantula old) => old.altura != altura;
}

class _PintorTalloPlantula extends CustomPainter {
  const _PintorTalloPlantula();

  @override
  void paint(Canvas canvas, Size size) {
    final punta = Offset(size.width / 2, size.height * .18);
    canvas.drawLine(
      Offset(size.width / 2, size.height),
      punta,
      _trazo(_tallo, size.width * .08),
    );
    _pintarHojitas(canvas, punta, size.width * .44, const Color(0xFF22A05A));
  }

  @override
  bool shouldRepaint(_PintorTalloPlantula old) => false;
}

class _PintorMarcaPlantula extends CustomPainter {
  const _PintorMarcaPlantula(this.n);

  final int n;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final y = alturaEnPlantula(n.toDouble()) * s;
    final marca = _trazo(const Color(0xFF7C3AED), 2.2 * s);
    for (var x = 4.0; x < 86; x += 10) {
      canvas.drawLine(Offset(x * s, y), Offset((x + 6) * s, y), marca);
    }
    canvas.drawCircle(
      Offset(92 * s, y),
      4 * s,
      _relleno(const Color(0xFF7C3AED)),
    );
  }

  @override
  bool shouldRepaint(_PintorMarcaPlantula old) => old.n != n;
}

/// Un surco recién sembrado: cada judía ha caído a su manera.
class PintorSurco extends CustomPainter {
  const PintorSurco();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFE0F2FE)));
    canvas.drawRect(
      Rect.fromLTWH(0, 22 * s, size.width, size.height - 22 * s),
      _relleno(_tierra),
    );
    // El surco abierto.
    canvas.drawRect(
      Rect.fromLTWH(8 * s, 22 * s, 84 * s, 16 * s),
      _relleno(_tierraOscura),
    );
    for (final (x, giro) in [
      (20.0, 0.0),
      (38.0, math.pi / 2),
      (58.0, math.pi),
      (78.0, -2.3),
    ]) {
      canvas.save();
      canvas.translate(x * s, 31 * s);
      canvas.rotate(giro);
      pintarGrano(canvas, Offset.zero, .3 * s, hinchada: true);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PintorSurco old) => false;
}

/// El desierto: arena seca, un cactus y semillas dormidas.
class PintorDesierto extends CustomPainter {
  const PintorDesierto();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.drawRect(Offset.zero & size, _relleno(const Color(0xFFFEF3C7)));
    canvas.drawCircle(
      Offset(80 * s, 14 * s),
      8 * s,
      _relleno(const Color(0xFFF59E0B)),
    );
    final duna = Path()
      ..moveTo(0, 38 * s)
      ..quadraticBezierTo(30 * s, 26 * s, 60 * s, 36 * s)
      ..quadraticBezierTo(82 * s, 42 * s, 100 * s, 32 * s)
      ..lineTo(100 * s, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(duna, _relleno(const Color(0xFFE7C38A)));
    // Un cactus.
    final cactus = _trazo(const Color(0xFF4D7C0F), 5 * s);
    for (final (x1, y1, x2, y2) in [
      (24.0, 38.0, 24.0, 16.0),
      (24.0, 28.0, 17.0, 28.0),
      (17.0, 28.0, 17.0, 21.0),
      (24.0, 24.0, 31.0, 24.0),
      (31.0, 24.0, 31.0, 18.0),
    ]) {
      canvas.drawLine(Offset(x1 * s, y1 * s), Offset(x2 * s, y2 * s), cactus);
    }
    // Semillas dormidas en la arena.
    final semilla = _relleno(const Color(0xFF78350F));
    for (final (dx, dy) in [(46.0, 48.0), (62.0, 52.0), (74.0, 47.0)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(dx * s, dy * s),
          width: 3 * s,
          height: 2 * s,
        ),
        semilla,
      );
    }
    final grieta = _trazo(const Color(0xFFB45309), .8 * s);
    for (final (x1, y1, x2, y2) in [
      (40.0, 56.0, 50.0, 58.0),
      (50.0, 58.0, 56.0, 55.0),
      (66.0, 58.0, 76.0, 56.0),
    ]) {
      canvas.drawLine(Offset(x1 * s, y1 * s), Offset(x2 * s, y2 * s), grieta);
    }
  }

  @override
  bool shouldRepaint(PintorDesierto old) => false;
}
