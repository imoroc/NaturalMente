import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/modelo/germinacion.dart';

// Dibujos del «Laboratorio de germinación». Son provisionales, hechos con
// formas simples: la judía que se pela y se abre, los sitios donde pasa la
// noche, los botes del experimento y el corte de tierra donde se siembra.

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

/// La judía de Fácil, en grande: [pelado] va de 0 (con toda la piel) a 1, y
/// [abierto] de 0 (cerrada) a 1 (las dos mitades separadas).
class PintorJudia extends CustomPainter {
  const PintorJudia({
    this.hinchada = true,
    this.pelado = 0,
    this.abierto = 0,
    this.piel = false,
  });

  final bool hinchada;
  final double pelado;
  final double abierto;

  /// Si se ve la piel quitada, en el plato.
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
    if (piel || abierto > 0) _pintarPiel(canvas, Offset(50 * s, 54 * s), s);
    final c = Offset(50 * s, 31 * s);
    if (abierto <= 0) {
      if (pelado <= 0) {
        pintarGrano(canvas, c, s * 1.9, hinchada: hinchada);
        return;
      }
      // Por dentro, la judía pelada con la raya donde se separan las mitades.
      final w = 46 * 1.9 * s;
      final h = 30 * 1.9 * s;
      final forma = rinon(c, w, h);
      canvas.drawPath(forma, _relleno(_carneJudia));
      canvas.drawPath(forma, _trazo(_bordeCarne, 1.4 * s));
      canvas.drawLine(
        c + Offset(0, -h * .32),
        c + Offset(0, h * .5),
        _trazo(_bordeCarne, 1.2 * s),
      );
      // La piel que queda, a trozos, de derecha a izquierda.
      canvas.save();
      canvas.clipPath(forma);
      final queda = Rect.fromLTRB(
        c.dx - w / 2 + w * pelado,
        c.dy - h,
        c.dx + w / 2 + 1,
        c.dy + h,
      );
      final borde = Path()..moveTo(queda.left, queda.top);
      for (var i = 0; i <= 12; i++) {
        final y = queda.top + queda.height * i / 12;
        borde.lineTo(queda.left + (i.isEven ? 0 : 3.5 * s), y);
      }
      borde
        ..lineTo(queda.right, queda.bottom)
        ..lineTo(queda.right, queda.top)
        ..close();
      canvas.drawPath(borde, _relleno(_pielHinchada));
      canvas.restore();
      canvas.drawPath(forma, _trazo(const Color(0xFF5B1F14), 1.2 * s));
      return;
    }
    final a = abierto.clamp(0.0, 1.0);
    final izquierda = Offset(c.dx - 22 * s * a, c.dy);
    final derecha = Offset(c.dx + 22 * s * a, c.dy);
    _pintarMitad(canvas, izquierda, s, conEmbrion: true);
    canvas.save();
    canvas.translate(derecha.dx, derecha.dy);
    canvas.rotate(.15 * (1 - a));
    _pintarMitad(canvas, Offset.zero, s);
    canvas.restore();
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
  bool shouldRepaint(PintorJudia old) =>
      old.hinchada != hinchada ||
      old.pelado != pelado ||
      old.abierto != abierto ||
      old.piel != piel;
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

/// Un bote de Medio. [crecido] va de 0 (recién puesto) a 1 (cinco días
/// después): solo germina si tiene agua, aire y calor; a oscuras, el brote
/// sale pálido y largo.
class PintorBote extends CustomPainter {
  const PintorBote({required this.bote, this.crecido = 0});

  final BoteSemilla bote;
  final double crecido;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final f = bote.factores;
    final luz = f['luz']!;
    final frio = !f['calor']!;
    final fondo = frio
        ? (luz ? const Color(0xFFDCEEFB) : const Color(0xFF1E3A5F))
        : luz
        ? const Color(0xFFFFF7D6)
        : const Color(0xFF3F3A36);
    canvas.drawRect(Offset.zero & size, _relleno(fondo));
    if (frio && luz) {
      // La barandilla del balcón y la nieve en el suelo.
      final barra = _trazo(const Color(0xFF64748B), 1.6 * s);
      canvas.drawLine(Offset(0, 70 * s), Offset(100 * s, 70 * s), barra);
      for (var x = 6.0; x < 100; x += 12) {
        canvas.drawLine(Offset(x * s, 70 * s), Offset(x * s, 118 * s), barra);
      }
      canvas.drawRect(
        Rect.fromLTWH(0, 116 * s, size.width, size.height - 116 * s),
        _relleno(Colors.white),
      );
    } else if (!frio && !luz) {
      // Las puertas del armario, abiertas para verlo.
      final puerta = _relleno(const Color(0xFF6B4F3A));
      canvas.drawRect(Rect.fromLTWH(0, 0, 10 * s, size.height), puerta);
      canvas.drawRect(Rect.fromLTWH(90 * s, 0, 10 * s, size.height), puerta);
    }
    if (luz) {
      canvas.drawCircle(
        Offset(84 * s, 14 * s),
        8 * s,
        _relleno(const Color(0xFFFACC15)),
      );
    }
    if (frio) {
      final hielo = _trazo(const Color(0xFF93C5FD), 1.6 * s);
      for (final c in [Offset(16 * s, 14 * s), Offset(62 * s, 24 * s)]) {
        for (var i = 0; i < 3; i++) {
          final a = i * math.pi / 3;
          final d = Offset(math.cos(a), math.sin(a)) * 5 * s;
          canvas.drawLine(c - d, c + d, hielo);
        }
      }
    }
    final vidrio = RRect.fromRectAndCorners(
      Rect.fromLTWH(22 * s, 34 * s, 56 * s, 84 * s),
      bottomLeft: Radius.circular(8 * s),
      bottomRight: Radius.circular(8 * s),
    );
    canvas.drawRRect(
      vidrio,
      _relleno(Colors.white.withValues(alpha: luz && !frio ? .55 : .14)),
    );
    final base = 118 * s;
    final hundida = !f['aire']!;
    Offset grano;
    if (hundida) {
      // Bote lleno de agua: la judía está en el fondo y no le llega el aire.
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(22 * s, 40 * s, 56 * s, 78 * s),
          bottomLeft: Radius.circular(8 * s),
          bottomRight: Radius.circular(8 * s),
        ),
        _relleno(const Color(0xFF60A5FA).withValues(alpha: .55)),
      );
      grano = Offset(50 * s, base - 8 * s);
    } else {
      // Algodón en el fondo, mojado o seco.
      final algodon = f['agua']!
          ? const Color(0xFFD6E9FB)
          : const Color(0xFFFFFFFF);
      for (final (dx, dy, r) in [
        (32.0, 108.0, 9.0),
        (44.0, 104.0, 10.0),
        (57.0, 105.0, 10.0),
        (68.0, 108.0, 9.0),
        (50.0, 112.0, 10.0),
      ]) {
        canvas.drawCircle(Offset(dx * s, dy * s), r * s, _relleno(algodon));
      }
      if (f['agua']!) {
        for (final (dx, dy) in [(36.0, 110.0), (60.0, 108.0), (48.0, 114.0)]) {
          canvas.drawCircle(
            Offset(dx * s, dy * s),
            1.4 * s,
            _relleno(const Color(0xFF3B82F6)),
          );
        }
      }
      grano = Offset(50 * s, 95 * s);
    }
    final germina = bote.germina && crecido > 0;
    if (germina) {
      // La raíz baja hacia el algodón y el tallo sube.
      final largo = (luz ? 34 : 48) * crecido * s;
      canvas.drawLine(
        grano + Offset(-6 * s, 4 * s),
        grano + Offset(-8 * s, 4 * s + 16 * crecido * s),
        _trazo(const Color(0xFFF5F5F4), 2.2 * s),
      );
      final punta = grano + Offset(4 * s, -largo);
      final tallo = Path()
        ..moveTo(grano.dx, grano.dy - 4 * s)
        ..quadraticBezierTo(
          grano.dx + 10 * s,
          grano.dy - largo * .5,
          punta.dx,
          punta.dy,
        );
      canvas.drawPath(tallo, _trazo(luz ? _tallo : _palido, 3 * s));
      if (crecido > .55) {
        final t = (crecido - .55) / .45;
        final hoja = luz ? const Color(0xFF22A05A) : const Color(0xFFF2EBA0);
        final tam = (luz ? 9 : 4) * t * s;
        for (final lado in [-1.0, 1.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: punta + Offset(lado * tam * .7, -tam * .3),
              width: tam * 1.5,
              height: tam * .8,
            ),
            _relleno(hoja),
          );
        }
      }
    }
    pintarGrano(canvas, grano, s * .62, hinchada: f['agua']!);
    canvas.drawRRect(
      vidrio,
      _trazo(
        luz && !frio ? const Color(0xFF94A3B8) : const Color(0xFFCBD5E1),
        2.2 * s,
      ),
    );
  }

  @override
  bool shouldRepaint(PintorBote old) =>
      old.bote != bote || old.crecido != crecido;
}

/// Aspecto (alto / ancho) de un bote.
const aspectoBote = 1.25;

/// Color de cada semilla de Difícil.
Color colorSemilla(String semilla) => switch (semilla) {
  'girasol' => const Color(0xFF334155),
  'rabano' => const Color(0xFF92400E),
  'guisante' => const Color(0xFF65A30D),
  'calabaza' => const Color(0xFFF1E2B3),
  'lechuga' => const Color(0xFF57534E),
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
    // La semilla, apoyada en la regla desde el cero.
    final w = tamano * cm;
    final h = w * (semilla == 'judia' ? .65 : .6);
    pintarSemillaDe(
      canvas,
      Offset(6 + w / 2, base - math.max(h, 4) / 2 - 2),
      w,
      semilla,
      colorSemilla(semilla),
      1,
    );
  }

  @override
  bool shouldRepaint(PintorFichaSemilla old) =>
      old.semilla != semilla || old.tamano != tamano;
}

/// Píxeles del lienzo (de 100 de ancho) por centímetro de tierra.
const cmEnSiembra = 6.5;

/// Dónde empieza la tierra en el corte, en el lienzo.
const sueloEnSiembra = 18.0;

const aspectoSiembra = .8;

/// El corte de tierra de Difícil: la semilla a [profundidad] cm, con su
/// brote [subido] cm hacia arriba. [reserva] es la comida que le queda (de 1
/// a 0). Si [seca], la semilla se ha quedado sin despertar.
class PintorSiembra extends CustomPainter {
  const PintorSiembra({
    required this.semilla,
    required this.tamano,
    required this.profundidad,
    this.subido = 0,
    this.salio = false,
    this.seca = false,
    this.helada = false,
    this.reserva,
    this.hojas = 0,
    this.regla = true,
  });

  final String semilla;
  final double tamano;
  final double profundidad;
  final double subido;
  final bool salio;
  final bool seca;

  /// Si la tierra está helada (no era su temperatura).
  final bool helada;

  /// La barra de comida; si es null, no se dibuja.
  final double? reserva;

  /// Lo abiertas que están las hojas al salir (0 a 1).
  final double hojas;
  final bool regla;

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
    if (helada) {
      // Escarcha sobre la tierra.
      canvas.drawRect(
        Rect.fromLTWH(0, suelo - 1.2 * s, size.width, 2.4 * s),
        _relleno(Colors.white.withValues(alpha: .85)),
      );
    }
    if (regla) _pintarRegla(canvas, s, alto);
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
    final color = seca
        ? const Color(0xFF78716C)
        : Color.lerp(
            colorSemilla(semilla),
            const Color(0xFF78716C),
            gastada * .6,
          )!;
    final escala = seca ? .85 : 1 - gastada * .25;
    // Las semillas diminutas se agrandan un poco para que se vean.
    pintarSemillaDe(
      canvas,
      c,
      math.max(w * escala, 3 * s),
      semilla,
      color,
      .8 * s,
    );
    if (seca) {
      final grieta = _trazo(const Color(0xFF44403C), .8 * s);
      canvas.drawLine(
        c + Offset(-w * .2, -w * .12),
        c + Offset(w * .1, w * .06),
        grieta,
      );
    }
  }

  void _pintarRegla(Canvas canvas, double s, double alto) {
    final regla = Rect.fromLTWH(
      3 * s,
      sueloEnSiembra * s - 2 * s,
      11 * s,
      (profundidadMaxima * cmEnSiembra + 4) * s,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(regla, Radius.circular(1.5 * s)),
      _relleno(const Color(0xFFFDE68A)),
    );
    final raya = _trazo(const Color(0xFF78350F), .6 * s);
    for (var cm = 0; cm <= profundidadMaxima; cm++) {
      final y = (sueloEnSiembra + cm * cmEnSiembra) * s;
      canvas.drawLine(Offset(10 * s, y), Offset(14 * s, y), raya);
      final texto = TextPainter(
        text: TextSpan(
          text: '$cm',
          style: TextStyle(
            fontSize: 3.6 * s,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF78350F),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(canvas, Offset(5 * s, y - texto.height / 2));
      if (cm < profundidadMaxima) {
        final medio = y + cmEnSiembra / 2 * s;
        canvas.drawLine(Offset(12 * s, medio), Offset(14 * s, medio), raya);
      }
    }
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
      old.seca != seca ||
      old.reserva != reserva ||
      old.hojas != hojas ||
      old.helada != helada ||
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
