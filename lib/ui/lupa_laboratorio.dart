import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/dibujos_grupos.dart';

part 'lupa_dieta.dart';
part 'lupa_estaciones.dart';
part 'lupa_plantas.dart';

/// Primer plano que se ve con la lupa en los laboratorios de «Picos, dientes
/// y huellas» (`dieta`), «Grupos de animales» (`grupos`) y «Polen y semillas
/// viajeras» (`polinizacion`): la dentadura, el pico, la pata, la huella en el
/// barro, el esqueleto o la piel de cada animal, y la flor, la semilla o la
/// planta por dentro. Usa el WebP cuando existe para esa herramienta.
class LupaLaboratorio extends StatelessWidget {
  const LupaLaboratorio({
    required this.actividadId,
    required this.nivel,
    required this.retoId,
    required this.modo,
    required this.color,
    super.key,
  });

  final String actividadId;
  final String nivel;
  final String retoId;

  /// Herramienta elegida (0, 1 o 2).
  final int modo;

  /// Color de la herramienta, para el aro de la lupa.
  final Color color;

  /// Los juegos que tienen lupa.
  static bool tiene(String actividadId, String nivel) =>
      actividadId == 'dieta' ||
      actividadId == 'polinizacion' ||
      actividadId == 'estaciones' ||
      (actividadId == 'grupos' && nivel != 'dificil');

  @override
  Widget build(BuildContext context) {
    final respaldo = CustomPaint(
      painter: _PintorLupa(actividadId, nivel, retoId, modo, color),
      child: const SizedBox.expand(),
    );
    final archivo = switch ((actividadId, nivel, modo)) {
      ('dieta', 'facil', 0) => 'dieta-$retoId-radiografia',
      ('dieta', 'facil', 1) => 'dieta-${_PintorLupa._dietaFacil(retoId)}-menu',
      ('dieta', 'facil', 2) =>
        'dieta-${_PintorLupa._dietaFacil(retoId)}-mandibula',
      ('dieta', 'medio', 0) => 'dieta-$retoId-pico',
      ('dieta', 'medio', 1) => 'dieta-$retoId-pata',
      ('dieta', 'medio', 2) => 'dieta-$retoId-comida',
      ('dieta', 'dificil', 0) => 'dieta-$retoId-huella',
      ('dieta', 'dificil', 1) => 'dieta-$retoId-pata',
      ('dieta', 'dificil', 2) => 'dieta-$retoId-rastro',
      ('grupos', 'facil' || 'medio', 0) => 'grupos-$retoId-rayos-x',
      ('grupos', 'facil' || 'medio', 1) =>
        'grupos-piel-${_PintorLupa._piel(retoId)}',
      ('grupos', 'facil' || 'medio', 2) => 'grupos-$retoId-contar',
      ('polinizacion', 'facil', 0) =>
        retoId == 'ovario-flor'
            ? 'polinizacion-manzano-flor-detalle'
            : 'polinizacion-$retoId-posicion',
      ('polinizacion', 'facil', 1) => 'polinizacion-$retoId-funcion',
      ('polinizacion', 'facil', 2) =>
        'polinizacion-${retoId == 'saco-polinico' ? 'antena-polen' : retoId}-fruto',
      ('polinizacion', 'medio', 0) => 'polinizacion-medio-viento',
      ('polinizacion', 'medio', 1) => 'polinizacion-medio-agua',
      ('polinizacion', 'medio', 2) =>
        retoId == 'cereza-pajaro' || retoId == 'bellota-ardilla'
            ? 'polinizacion-$retoId-animal'
            : 'polinizacion-medio-animal',
      ('polinizacion', 'dificil', 0) => 'polinizacion-$retoId-corte',
      ('polinizacion', 'dificil', 1) => 'polinizacion-$retoId-detalle',
      ('polinizacion', 'dificil', 2) => 'polinizacion-$retoId-habitat',
      ('estaciones', 'facil', 0) => 'estaciones-$retoId-primavera',
      ('estaciones', 'facil', 1) => 'estaciones-$retoId-otono',
      ('estaciones', 'facil', 2) => 'estaciones-$retoId-invierno',
      ('estaciones', 'medio', 0) => 'estaciones-$retoId-hoja',
      ('estaciones', 'medio', 1) => 'estaciones-$retoId-calor',
      ('estaciones', 'medio', 2) => 'estaciones-$retoId-frio',
      ('estaciones', 'dificil', 1) => 'estaciones-$retoId-corteza',
      ('estaciones', 'dificil', 2) => switch (retoId) {
        'hayedo-niebla' => 'estaciones-haya-otono-invierno',
        'robledal-humedo' => 'estaciones-roble-bosque-invierno',
        _ => 'estaciones-$retoId-estacion-critica',
      },
      _ => null,
    };
    if (archivo == null) return respaldo;
    final fondoCompartido =
        archivo.startsWith('polinizacion-medio-') ||
        (actividadId == 'estaciones' && nivel == 'medio' && modo == 0);
    return IlustracionEstatica(
      grupo: 'lupa',
      id: archivo,
      ajuste: BoxFit.contain,
      respaldo: respaldo,
      sobreImagen: CustomPaint(
        painter: _PintorLupa(
          actividadId,
          nivel,
          retoId,
          modo,
          color,
          conContenido: fondoCompartido,
          soloDetalles: fondoCompartido,
        ),
      ),
    );
  }
}

Paint _r(Color c) => Paint()..color = c;

Paint _t(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _PintorLupa extends CustomPainter {
  const _PintorLupa(
    this.actividadId,
    this.nivel,
    this.retoId,
    this.modo,
    this.color, {
    this.conContenido = true,
    this.soloDetalles = false,
  });

  final String actividadId;
  final String nivel;
  final String retoId;
  final int modo;
  final Color color;
  final bool conContenido;
  final bool soloDetalles;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height) * .92;
    final centro = size.center(Offset.zero);
    final circulo = Rect.fromCircle(center: centro, radius: lado / 2);
    // Mango de la lupa.
    canvas.drawLine(
      centro + Offset(lado * .33, lado * .33),
      centro + Offset(lado * .5, lado * .5),
      _t(const Color(0xFF5D4037), lado * .07),
    );
    if (conContenido) {
      canvas.save();
      canvas.clipPath(Path()..addOval(circulo));
      canvas.translate(circulo.left, circulo.top);
      final l = _L(canvas, lado, conFondo: !soloDetalles);
      _dibujar(l);
      canvas.restore();
    } else if (actividadId == 'polinizacion' &&
        nivel == 'facil' &&
        modo == 0 &&
        retoId == 'ovario-flor') {
      final baseFlor = Offset(
        circulo.left + lado * .55,
        circulo.top + lado * .63,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: baseFlor,
          width: lado * .17,
          height: lado * .25,
        ),
        _t(const Color(0xFFFFC533), lado * .017),
      );
    }
    // Brillo del cristal y aro.
    canvas.drawArc(
      circulo.deflate(lado * .08),
      math.pi * 1.1,
      .7,
      false,
      _t(const Color(0x66FFFFFF), lado * .03),
    );
    canvas.drawOval(circulo, _t(color, lado * .045));
  }

  void _dibujar(_L l) {
    if (actividadId == 'polinizacion') {
      switch (nivel) {
        case 'facil':
          l.flor(parteFlor(retoId), modo);
        case 'medio':
          l.viaje(retoId, modo);
        default:
          l.planta(retoId, modo);
      }
      return;
    }
    if (actividadId == 'estaciones') {
      switch (nivel) {
        case 'facil':
          l.estacionFacil(retoId, modo);
        case 'medio':
          l.hojaMedio(retoId, modo);
        default:
          l.bosqueDificil(retoId, modo);
      }
      return;
    }
    if (actividadId == 'grupos') {
      pintarLupaGrupos(l.c, l.s, retoId, modo);
      return;
    }
    if (nivel == 'dificil') {
      switch (modo) {
        case 0:
          l.barro(retoId);
        case 1:
          l.pataHuella(retoId);
        default:
          l.terrenoHuella(retoId);
      }
      return;
    }
    if (nivel == 'medio') {
      l.dietaMedio(retoId, modo);
      return;
    }
    final dieta = _dietaFacil(retoId);
    switch (modo) {
      case 0:
        l.fondo(const Color(0xFF0E2A47));
        l.mandibula(dieta, rayos: true);
      case 1:
        l.menuDietaFacil(dieta);
      default:
        l.fondo(const Color(0xFFFFF8E7));
        l.mandibula(dieta, rayos: false);
        l.masticar(dieta);
    }
  }

  static String _dietaFacil(String id) => switch (id) {
    'lobo-iberico' || 'lince-cazador' => 'carnivoro',
    'jabali-bosque' || 'oso-pardo' => 'omnivoro',
    _ => 'herbivoro',
  };

  static String _piel(String id) => switch (id) {
    'caballo-prado' || 'murcielago-cueva' => 'pelo',
    'gorrion-rama' || 'ciguena-nido' => 'plumas',
    'lagartija-sol' => 'escamas',
    'triton-charca' || 'salamandra-musgo' => 'humeda',
    'atun-oceano' => 'escamas-pez',
    'caballito-mar' => 'placas',
    'escarabajo-corteza' => 'coraza',
    'cangrejo-rio' => 'caparazon',
    _ => 'blanda',
  };

  @override
  bool shouldRepaint(_PintorLupa old) =>
      old.retoId != retoId ||
      old.modo != modo ||
      old.nivel != nivel ||
      old.actividadId != actividadId ||
      old.color != color ||
      old.conContenido != conContenido ||
      old.soloDetalles != soloDetalles;
}

class _L {
  _L(this.c, this.s, {this.conFondo = true});

  final bool conFondo;

  final Canvas c;
  final double s;

  Offset o(double x, double y) => Offset(s * x, s * y);
  Rect r(double l, double t, double rr, double b) =>
      Rect.fromLTRB(s * l, s * t, s * rr, s * b);

  void fondo(Color color) => c.drawRect(r(0, 0, 1, 1), _r(color));

  void degradado(Color a, Color b) => c.drawRect(
    r(0, 0, 1, 1),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [a, b],
      ).createShader(r(0, 0, 1, 1)),
  );

  void ovalo(double x, double y, double ancho, double alto, Color color) =>
      c.drawOval(
        Rect.fromCenter(center: o(x, y), width: s * ancho, height: s * alto),
        _r(color),
      );

  void flecha(Offset a, Offset b, Color color, {bool doble = false}) {
    final p = _t(color, s * .03);
    c.drawLine(a, b, p);
    void punta(Offset desde, Offset hasta) {
      final d = hasta - desde;
      final u = d / d.distance;
      final n = Offset(-u.dy, u.dx);
      c.drawPath(
        Path()
          ..moveTo(hasta.dx, hasta.dy)
          ..lineTo(
            hasta.dx - u.dx * s * .06 + n.dx * s * .04,
            hasta.dy - u.dy * s * .06 + n.dy * s * .04,
          )
          ..lineTo(
            hasta.dx - u.dx * s * .06 - n.dx * s * .04,
            hasta.dy - u.dy * s * .06 - n.dy * s * .04,
          )
          ..close(),
        _r(color),
      );
    }

    punta(a, b);
    if (doble) punta(b, a);
  }

  // ------------------------------------------------------------- Dientes

  /// Mandíbula de perfil, con el hocico a la derecha.
  void mandibula(String dieta, {required bool rayos}) {
    final hueso = rayos ? const Color(0xFFCFE8FF) : const Color(0xFFF3D9B1);
    final diente = rayos ? Colors.white : const Color(0xFFFFFDF5);
    final borde = rayos ? const Color(0xFF7FB8E6) : const Color(0xFF8D6E63);
    final largo = dieta == 'herbivoro'
        ? .78
        : (dieta == 'carnivoro' ? .58 : .68);
    final x0 = .14;
    final x1 = x0 + largo;
    // Hueso de arriba y de abajo.
    for (final arriba in [true, false]) {
      final y = arriba ? .36 : .64;
      final grosor = arriba ? .16 : .13;
      final hueso0 = RRect.fromRectAndRadius(
        r(x0, arriba ? y - grosor : y, x1, arriba ? y : y + grosor),
        Radius.circular(s * .07),
      );
      c.drawRRect(hueso0, _r(hueso));
      c.drawRRect(hueso0, _t(borde, s * .012));
    }
    if (rayos) {
      // Brillo de radiografía.
      c.drawRect(r(0, 0, 1, 1), _r(const Color(0x110FB5FF)));
    }
    void muela(double x, bool arriba, double ancho) {
      final alto = .1;
      final rect = arriba
          ? r(x, .36, x + ancho, .36 + alto)
          : r(x, .64 - alto, x + ancho, .64);
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .015)),
        _r(diente),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .015)),
        _t(borde, s * .008),
      );
      if (dieta == 'herbivoro') {
        // Crestas planas para moler.
        final y = arriba ? rect.bottom - s * .02 : rect.top + s * .02;
        c.drawLine(
          Offset(rect.left + s * .01, y),
          Offset(rect.right - s * .01, y),
          _t(borde, s * .008),
        );
      } else {
        // Bultos redondeados para triturar.
        for (var i = 0; i < 2; i++) {
          final cx = rect.left + rect.width * (.3 + i * .4);
          c.drawCircle(
            Offset(cx, arriba ? rect.bottom : rect.top),
            s * .018,
            _r(diente),
          );
        }
      }
    }

    void punta(double x, bool arriba, double alto, double ancho) {
      final base = arriba ? .36 : .64;
      final pico = arriba ? base + alto : base - alto;
      c.drawPath(
        Path()
          ..moveTo(s * x, s * base)
          ..quadraticBezierTo(
            s * (x + ancho * .1),
            s * (base + pico) / 2,
            s * (x + ancho * .5),
            s * pico,
          )
          ..lineTo(s * (x + ancho), s * base)
          ..close(),
        _r(diente),
      );
      c.drawPath(
        Path()
          ..moveTo(s * x, s * base)
          ..lineTo(s * (x + ancho * .5), s * pico)
          ..lineTo(s * (x + ancho), s * base),
        _t(borde, s * .008),
      );
    }

    switch (dieta) {
      case 'herbivoro':
        // Muelas anchas atrás, un hueco y los incisivos delante.
        for (var i = 0; i < 5; i++) {
          muela(x0 + .04 + i * .085, true, .075);
          muela(x0 + .04 + i * .085, false, .075);
        }
        for (var i = 0; i < 3; i++) {
          final x = x1 - .1 + i * .025;
          c.drawRRect(
            RRect.fromRectAndRadius(
              r(x, .52, x + .022, .64),
              Radius.circular(s * .01),
            ),
            _r(diente),
          );
        }
      case 'carnivoro':
        // Colmillos largos y muelas cortantes en zigzag.
        for (var i = 0; i < 4; i++) {
          punta(x0 + .04 + i * .07, true, .08, .065);
          punta(x0 + .04 + i * .07, false, .08, .065);
        }
        punta(x1 - .14, true, .2, .08);
        punta(x1 - .22, false, .18, .07);
      default:
        // Muelas con bultos y colmillos curvos.
        for (var i = 0; i < 4; i++) {
          muela(x0 + .04 + i * .08, true, .07);
          muela(x0 + .04 + i * .08, false, .07);
        }
        punta(x1 - .14, true, .13, .07);
        c.drawPath(
          Path()
            ..moveTo(s * (x1 - .2), s * .64)
            ..quadraticBezierTo(s * (x1 - .12), s * .5, s * (x1 - .02), s * .44)
            ..lineTo(s * (x1 - .12), s * .64)
            ..close(),
          _r(diente),
        );
    }
  }

  void masticar(String dieta) {
    const color = Color(0xFFE65100);
    if (dieta != 'carnivoro') {
      // De lado a lado: muelen como una piedra de molino.
      flecha(o(.22, .84), o(.62, .84), color, doble: true);
    }
    if (dieta != 'herbivoro') {
      // Arriba y abajo: cortan como unas tijeras.
      flecha(o(.84, .3), o(.84, .7), color, doble: true);
    }
  }

  void hierba(Offset base, double alto) {
    final p = _t(const Color(0xFF43A047), s * .025);
    for (var i = -2; i <= 2; i++) {
      c.drawLine(
        base,
        base + Offset(s * i * .035, -s * alto * (1 - i.abs() * .15)),
        p,
      );
    }
  }

  void hoja(Offset centro, double largo, double giro) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    c.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: s * largo,
        height: s * largo * .5,
      ),
      _r(const Color(0xFF66BB6A)),
    );
    c.drawLine(
      Offset(-s * largo * .5, 0),
      Offset(s * largo * .5, 0),
      _t(const Color(0xFF2E7D32), s * .01),
    );
    c.restore();
  }

  void bellota(Offset centro, double t) {
    c.drawOval(
      Rect.fromCenter(
        center: centro + Offset(0, s * t * .2),
        width: s * t * .8,
        height: s * t * 1.1,
      ),
      _r(const Color(0xFFA1887F)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: centro - Offset(0, s * t * .25),
        width: s * t,
        height: s * t * .5,
      ),
      _r(const Color(0xFF6D4C41)),
    );
  }

  // ---------------------------------------------------- Huellas (Difícil)

  void barro(String id) {
    degradado(const Color(0xFF8D6E4A), const Color(0xFF6D5235));
    final rnd = math.Random(2);
    for (var i = 0; i < 18; i++) {
      c.drawCircle(
        o(rnd.nextDouble(), rnd.nextDouble()),
        s * .01,
        _r(const Color(0x33FFFFFF)),
      );
    }
    const hueco = Color(0xFF4A3622);
    switch (id) {
      case 'cabra-montes':
        // Pezuña partida en dos.
        for (final dx in const [-.1, .1]) {
          c.drawPath(
            Path()
              ..moveTo(s * (.5 + dx * .2), s * .24)
              ..quadraticBezierTo(
                s * (.5 + dx * 2.4),
                s * .3,
                s * (.5 + dx * 1.6),
                s * .76,
              )
              ..lineTo(s * (.5 + dx * .3), s * .76)
              ..close(),
            _r(hueco),
          );
        }
      case 'caballo-galope':
        // Casco: una sola herradura redonda.
        c.drawArc(
          r(.22, .2, .78, .82),
          math.pi * .75,
          math.pi * 1.5,
          false,
          _t(hueco, s * .1),
        );
        ovalo(.5, .58, .2, .26, const Color(0xFF5A4330));
      case 'nutria-huella':
        // Cinco dedos unidos por una membrana.
        c.drawPath(
          Path()
            ..moveTo(s * .2, s * .44)
            ..quadraticBezierTo(s * .5, s * .16, s * .8, s * .44)
            ..lineTo(s * .7, s * .6)
            ..lineTo(s * .3, s * .6)
            ..close(),
          _r(const Color(0xFF5A4330)),
        );
        for (var i = 0; i < 5; i++) {
          final a = math.pi * (1.1 + i * .2);
          c.drawCircle(
            o(.5 + math.cos(a) * .3, .52 + math.sin(a) * .26),
            s * .055,
            _r(hueco),
          );
        }
        ovalo(.5, .7, .3, .22, hueco);
      default:
        // Almohadilla y cuatro dedos; el lobo deja también las uñas.
        ovalo(.5, .66, .32, .26, hueco);
        for (final (x, y) in const [
          (.26, .44),
          (.4, .32),
          (.6, .32),
          (.74, .44),
        ]) {
          ovalo(x, y, .13, .15, hueco);
          if (id == 'lobo-huella') {
            c.drawLine(
              o(x, y - .1),
              o(x + (x - .5) * .1, y - .16),
              _t(hueco, s * .03),
            );
          }
        }
    }
  }

  void pata(String id) {
    degradado(const Color(0xFFFFF8E1), const Color(0xFFFFECB3));
    switch (id) {
      case 'cabra-montes' || 'caballo-galope':
        final pelo = id == 'cabra-montes'
            ? const Color(0xFFA1887F)
            : const Color(0xFF6D4C41);
        c.drawRect(r(.38, 0, .62, .5), _r(pelo));
        if (id == 'cabra-montes') {
          for (final dx in const [-.1, .1]) {
            c.drawPath(
              Path()
                ..moveTo(s * (.5 + dx * .1), s * .5)
                ..lineTo(s * (.5 + dx * 1.4), s * .5)
                ..lineTo(s * (.5 + dx * 1.8), s * .82)
                ..lineTo(s * (.5 + dx * .2), s * .82)
                ..close(),
              _r(const Color(0xFF424242)),
            );
          }
        } else {
          c.drawPath(
            Path()
              ..moveTo(s * .36, s * .5)
              ..lineTo(s * .64, s * .5)
              ..lineTo(s * .72, s * .82)
              ..lineTo(s * .28, s * .82)
              ..close(),
            _r(const Color(0xFF424242)),
          );
        }
      case 'nutria-huella':
        const pelo = Color(0xFF6D4C41);
        c.drawOval(r(.3, .4, .7, .78), _r(pelo));
        for (var i = 0; i < 5; i++) {
          final x = .22 + i * .14;
          c.drawLine(o(.5, .5), o(x, .18), _t(pelo, s * .06));
        }
        c.drawPath(
          Path()
            ..moveTo(s * .22, s * .22)
            ..quadraticBezierTo(s * .5, s * .38, s * .78, s * .22)
            ..lineTo(s * .62, s * .5)
            ..lineTo(s * .38, s * .5)
            ..close(),
          _r(const Color(0xAA8D6E63)),
        );
      default:
        final pelo = id == 'lince-huella'
            ? const Color(0xFFD7A65A)
            : const Color(0xFF9E9E9E);
        c.drawOval(r(.2, .16, .8, .86), _r(pelo));
        ovalo(.5, .64, .28, .2, const Color(0xFF3E2723));
        for (final (x, y) in const [
          (.3, .44),
          (.42, .34),
          (.58, .34),
          (.7, .44),
        ]) {
          ovalo(x, y, .1, .12, const Color(0xFF3E2723));
          if (id == 'lobo-huella') {
            c.drawLine(
              o(x, y - .07),
              o(x, y - .16),
              _t(const Color(0xFF212121), s * .025),
            );
          }
        }
    }
  }

  void terreno(String id) {
    switch (id) {
      case 'cabra-montes':
        degradado(const Color(0xFFB3E5FC), const Color(0xFFE1F5FE));
        c.drawPath(
          Path()
            ..moveTo(0, s)
            ..lineTo(0, s * .7)
            ..lineTo(s * .2, s * .64)
            ..lineTo(s * .3, s * .46)
            ..lineTo(s * .5, s * .42)
            ..lineTo(s * .6, s * .24)
            ..lineTo(s * .82, s * .2)
            ..lineTo(s, s * .1)
            ..lineTo(s, s)
            ..close(),
          _r(const Color(0xFF9E9E9E)),
        );
      case 'caballo-galope':
        degradado(const Color(0xFFB3E5FC), const Color(0xFF9CCC65));
        c.drawRect(r(0, .5, 1, 1), _r(const Color(0xFF8BC34A)));
        for (var i = 0; i < 5; i++) {
          final x = .1 + i * .18;
          c.drawArc(
            r(x, .66 + (i % 2) * .08, x + .07, .74 + (i % 2) * .08),
            math.pi * .75,
            math.pi * 1.5,
            false,
            _t(const Color(0xFF5D4037), s * .015),
          );
        }
        final viento = _t(Colors.white, s * .015);
        c.drawLine(o(.1, .3), o(.4, .3), viento);
        c.drawLine(o(.2, .38), o(.5, .38), viento);
      case 'nutria-huella':
        degradado(const Color(0xFFDCEDC8), const Color(0xFFC5E1A5));
        c.drawPath(
          Path()
            ..moveTo(s * .55, 0)
            ..quadraticBezierTo(s * .45, s * .5, s * .7, s)
            ..lineTo(s, s)
            ..lineTo(s, 0)
            ..close(),
          _r(const Color(0xFF4FC3F7)),
        );
      default:
        final nieve = id == 'lobo-huella';
        degradado(
          nieve ? const Color(0xFFECEFF1) : const Color(0xFFFFF3E0),
          nieve ? Colors.white : const Color(0xFFE6C88E),
        );
        for (final x in const [.12, .86]) {
          c.drawPath(
            Path()
              ..moveTo(s * (x - .1), s * .5)
              ..lineTo(s * x, s * .12)
              ..lineTo(s * (x + .1), s * .5)
              ..close(),
            _r(nieve ? const Color(0xFF2E7D32) : const Color(0xFF7C8F3A)),
          );
        }
        // Un rastro en línea recta: pisa donde pisó.
        for (var i = 0; i < 5; i++) {
          final y = .9 - i * .15;
          ovalo(
            .48 + (i.isEven ? -.03 : .03),
            y,
            .06,
            .05,
            const Color(0xFF6D4C41),
          );
        }
    }
  }
}
