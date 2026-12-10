import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

/// Dibujos de «Guardas de la reserva» (Cuida la reserva, Difícil): lo que hay
/// en el mapa de cada hábitat y las medidas para protegerlo. El pintor sirve
/// de respaldo mientras se carga la ilustración.
///
/// Las amenazas y lo sano se dibujan con el mismo estilo: hay que reconocer
/// qué es cada cosa por lo que se ve, no por el aspecto de la ficha.
class DibujoGuardas extends StatelessWidget {
  const DibujoGuardas({
    required this.id,
    this.remedio,
    this.ancho = 80,
    this.alto = 64,
    super.key,
  });

  /// Elemento del mapa (`carretera`, `presa`…) o medida (`paso-fauna`…).
  final String id;

  /// Medida ya aplicada sobre el elemento, para dibujarlo arreglado.
  final String? remedio;
  final double ancho;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final respaldo = CustomPaint(painter: _PintorGuardas(id, remedio));
    final (grupo, arte) = switch ((id, remedio)) {
      ('encina', _) => ('retos', 'encina-dehesa'),
      ('hayedo', _) => ('retos', 'hayedo-niebla'),
      ('conejos', _) => ('animales-sin-fondo', 'conejo'),
      ('presa', 'escala') => ('reserva', 'guarda-presa-escala'),
      ('vertido', 'depuradora') => ('reserva', 'guarda-vertido-depuradora'),
      (_, final String medida) => ('reserva', 'guarda-$medida'),
      _ => ('reserva', 'guarda-$id'),
    };
    final conMadriguera = id == 'madrigueras' && remedio == 'conejos';
    return SizedBox(
      width: ancho,
      height: alto,
      child: conMadriguera || id == 'conejos-dehesa'
          ? _ConejosEnElMapa(conMadriguera: conMadriguera)
          : IlustracionEstatica(grupo: grupo, id: arte, respaldo: respaldo),
    );
  }
}

/// Usa los conejos existentes en la dehesa y en las madrigueras recuperadas.
class _ConejosEnElMapa extends StatelessWidget {
  const _ConejosEnElMapa({required this.conMadriguera});

  final bool conMadriguera;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (conMadriguera)
        const IlustracionEstatica(
          grupo: 'reserva',
          id: 'guarda-madrigueras',
          respaldo: CustomPaint(painter: _PintorGuardas('madrigueras', null)),
        ),
      for (final (alineacion, ruta, escala) in [
        (
          const Alignment(-.7, .85),
          'animales-sin-fondo/conejo',
          conMadriguera ? .36 : .58,
        ),
        (
          const Alignment(.82, .76),
          'retos/conejo-prado',
          conMadriguera ? .29 : .45,
        ),
      ])
        Align(
          alignment: alineacion,
          child: FractionallySizedBox(
            heightFactor: escala,
            widthFactor: escala,
            child: Image.asset(
              'assets/ilustraciones/$ruta.webp',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              frameBuilder: aparicionSuave,
            ),
          ),
        ),
    ],
  );
}

Paint _relleno(Color c) => Paint()..color = c;

Paint _trazo(Color c, double ancho) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _PintorGuardas extends CustomPainter {
  const _PintorGuardas(this.id, this.remedio);

  final String id;
  final String? remedio;

  @override
  void paint(Canvas canvas, Size size) {
    final l = _Lienzo(canvas, size);
    switch (id) {
      // --- Monte mediterráneo (lince) ---
      case 'carretera':
        l.carretera(conTunel: remedio != null);
      case 'madrigueras':
        l.madrigueras(conConejos: remedio != null);
      case 'matorral':
        l.matorral();
      case 'encina':
        l.encina();
      // --- Bosque cantábrico (oso) ---
      case 'incendio':
        remedio != null ? l.cortafuegos() : l.incendio();
      case 'basura':
        remedio != null ? l.contenedorOso(1) : l.basura();
      case 'arandanos':
        l.arandanos();
      case 'hayedo':
        l.hayedo();
      // --- Dehesa (águila imperial) ---
      case 'veneno':
        remedio != null ? l.guardas() : l.veneno();
      case 'tendido':
        l.tendido(conFundas: remedio != null);
      case 'conejos-dehesa':
        l.suelo(const Color(0xFFD9C27A));
        l.conejo(l.o(.34, .66), l.u * .3);
        l.conejo(l.o(.7, .7), l.u * .24, mirandoIzquierda: true);
      case 'arbol-nido':
        l.arbolNido();
      // --- Río de montaña (trucha) ---
      case 'presa':
        l.presa(conEscala: remedio != null);
      case 'vertido':
        l.vertido(depurada: remedio != null);
      case 'piedras':
        l.piedras();
      case 'ribera':
        l.ribera();
      // --- Medidas ---
      case 'paso-fauna':
        l.carretera(conTunel: true, sinCoche: true);
      case 'conejos':
        l.conejo(l.o(.46, .7), l.u * .72);
      case 'zoo':
        l.zoo();
      case 'cortafuegos':
        l.cortafuegos();
      case 'contenedor':
        l.contenedorOso(1.15);
      case 'comida':
        l.comida();
      case 'guardas':
        l.guardas();
      case 'fundas':
        l.fundas();
      case 'talar':
        l.talar();
      case 'escala':
        l.escala(l.o(.5, .5), 1);
      case 'depuradora':
        l.depuradora(l.o(.5, .56), 1);
      case 'piscifactoria':
        l.piscifactoria();
    }
  }

  @override
  bool shouldRepaint(_PintorGuardas old) =>
      old.id != id || old.remedio != remedio;
}

class _Lienzo {
  _Lienzo(this.c, Size size) : w = size.width, h = size.height;

  final Canvas c;
  final double w;
  final double h;

  double get u => math.min(w, h);
  Offset o(double x, double y) => Offset(w * x, h * y);

  void sombra(double x, double y, double ancho) => c.drawOval(
    Rect.fromCenter(center: o(x, y), width: w * ancho, height: h * .1),
    _relleno(const Color(0x33000000)),
  );

  void suelo(Color color) => c.drawOval(
    Rect.fromCenter(center: o(.5, .84), width: w * .96, height: h * .3),
    _relleno(color),
  );

  void mata(Offset centro, double r, Color color) {
    for (final (dx, dy, f) in const [
      (-.7, .15, .7),
      (.7, .15, .7),
      (0, -.2, .9),
      (-.3, .2, .8),
      (.35, .22, .8),
    ]) {
      c.drawCircle(centro + Offset(dx * r, dy * r), r * f, _relleno(color));
    }
    c.drawCircle(
      centro + Offset(-r * .2, -r * .45),
      r * .35,
      _relleno(Colors.white.withValues(alpha: .18)),
    );
  }

  void arbolRedondo(
    Offset base,
    double alto,
    Color copa, {
    Color tronco = const Color(0xFF6D4C41),
  }) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: base - Offset(0, alto * .25),
          width: alto * .14,
          height: alto * .5,
        ),
        Radius.circular(alto * .05),
      ),
      _relleno(tronco),
    );
    mata(base - Offset(0, alto * .62), alto * .3, copa);
  }

  void conifera(Offset base, double alto, Color color) {
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, alto * .08),
        width: alto * .08,
        height: alto * .18,
      ),
      _relleno(const Color(0xFF5D4037)),
    );
    for (var i = 0; i < 3; i++) {
      final y = base.dy - alto * (.15 + i * .25);
      final a = alto * (.42 - i * .1);
      c.drawPath(
        Path()
          ..moveTo(base.dx - a / 2, y)
          ..lineTo(base.dx + a / 2, y)
          ..lineTo(base.dx, y - alto * .42)
          ..close(),
        _relleno(Color.lerp(color, Colors.white, i * .08)!),
      );
    }
  }

  // ---------------------------------------------------------------- Monte

  void carretera({required bool conTunel, bool sinCoche = false}) {
    if (conTunel) {
      // Terraplén con un túnel por debajo de la carretera.
      c.drawPath(
        Path()
          ..moveTo(0, h * .62)
          ..lineTo(w, h * .54)
          ..lineTo(w, h * .96)
          ..lineTo(0, h * .98)
          ..close(),
        _relleno(const Color(0xFF8D9E4B)),
      );
      final boca = Path()
        ..moveTo(w * .34, h * .98)
        ..lineTo(w * .34, h * .82)
        ..arcToPoint(o(.66, .8), radius: Radius.circular(w * .16))
        ..lineTo(w * .66, h * .97)
        ..close();
      c.drawPath(boca, _relleno(const Color(0xFF3E2C23)));
      c.drawPath(boca, _trazo(const Color(0xFFBDBDBD), u * .05));
      // Valla verde que guía a los animales hacia el túnel.
      final valla = _trazo(const Color(0xFF2E7D32), u * .025);
      c.drawLine(o(.04, .74), o(.32, .86), valla);
      c.drawLine(o(.96, .66), o(.68, .84), valla);
    }
    final calzada = Path()
      ..moveTo(0, h * .38)
      ..lineTo(w, h * .3)
      ..lineTo(w, h * .56)
      ..lineTo(0, h * .64)
      ..close();
    c.drawPath(calzada, _relleno(const Color(0xFF616161)));
    c.drawLine(o(0, .38), o(1, .3), _trazo(const Color(0xFFE0E0E0), u * .03));
    c.drawLine(o(0, .64), o(1, .56), _trazo(const Color(0xFFE0E0E0), u * .03));
    final raya = _trazo(Colors.white, u * .035);
    for (var x = .05; x < 1; x += .24) {
      c.drawLine(o(x, .51 - x * .08), o(x + .12, .51 - (x + .12) * .08), raya);
    }
    if (sinCoche) return;
    // Un coche rojo que pasa deprisa.
    final cuerpo = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * .52, h * .3, w * .9, h * .46),
      Radius.circular(u * .06),
    );
    c.drawRRect(cuerpo, _relleno(const Color(0xFFD32F2F)));
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .6, h * .2, w * .8, h * .33),
        Radius.circular(u * .05),
      ),
      _relleno(const Color(0xFFB71C1C)),
    );
    c.drawRect(
      Rect.fromLTRB(w * .63, h * .23, w * .77, h * .31),
      _relleno(const Color(0xFFB3E5FC)),
    );
    for (final x in const [.6, .82]) {
      c.drawCircle(o(x, .47), u * .06, _relleno(const Color(0xFF212121)));
      c.drawCircle(o(x, .47), u * .025, _relleno(const Color(0xFF9E9E9E)));
    }
    final viento = _trazo(Colors.white70, u * .025);
    c.drawLine(o(.36, .32), o(.48, .32), viento);
    c.drawLine(o(.32, .4), o(.47, .4), viento);
  }

  void madrigueras({required bool conConejos}) {
    sombra(.5, .9, .9);
    final monticulo = Path()
      ..moveTo(w * .04, h * .9)
      ..quadraticBezierTo(w * .2, h * .3, w * .5, h * .34)
      ..quadraticBezierTo(w * .85, h * .3, w * .96, h * .9)
      ..close();
    c.drawPath(monticulo, _relleno(const Color(0xFFB08A5B)));
    c.drawPath(
      Path()
        ..moveTo(w * .2, h * .5)
        ..quadraticBezierTo(w * .5, h * .3, w * .8, h * .5)
        ..quadraticBezierTo(w * .5, h * .4, w * .2, h * .5),
      _relleno(const Color(0xFFC9A574)),
    );
    final agujeros = [(.3, .66, .2), (.62, .56, .17), (.74, .8, .15)];
    for (final (x, y, r) in agujeros) {
      c.drawOval(
        Rect.fromCenter(center: o(x, y), width: w * r, height: h * r * .9),
        _relleno(const Color(0xFF3B2A1E)),
      );
    }
    if (conConejos) {
      conejo(o(.3, .62), u * .22, soloCabeza: true);
      conejo(o(.62, .52), u * .2, soloCabeza: true, mirandoIzquierda: true);
      conejo(o(.14, .86), u * .22);
    } else {
      // Hierba seca y telarañas: hace tiempo que no vive nadie.
      final seca = _trazo(const Color(0xFFD4B483), u * .02);
      for (final x in const [.1, .44, .9]) {
        c.drawLine(o(x, .9), o(x - .03, .76), seca);
        c.drawLine(o(x, .9), o(x + .03, .78), seca);
      }
      final tela = _trazo(Colors.white70, u * .012);
      final centro = o(.62, .56);
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 4;
        c.drawLine(
          centro - Offset(math.cos(a), math.sin(a)) * w * .07,
          centro + Offset(math.cos(a), math.sin(a)) * w * .07,
          tela,
        );
      }
      c.drawCircle(centro, w * .04, tela);
    }
  }

  void conejo(
    Offset c0,
    double s, {
    bool soloCabeza = false,
    bool mirandoIzquierda = false,
  }) {
    final sentido = mirandoIzquierda ? -1.0 : 1.0;
    const pelo = Color(0xFFA1887F);
    final cabeza = soloCabeza ? c0 : c0 + Offset(s * .32 * sentido, -s * .3);
    if (!soloCabeza) {
      c.drawOval(
        Rect.fromCenter(center: c0, width: s * .9, height: s * .62),
        _relleno(pelo),
      );
      c.drawCircle(
        c0 + Offset(-s * .45 * sentido, -s * .05),
        s * .12,
        _relleno(Colors.white),
      );
    }
    for (final dx in const [-.08, .1]) {
      c.save();
      c.translate(cabeza.dx + s * dx * sentido, cabeza.dy - s * .22);
      c.rotate(dx * 2 * sentido);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, -s * .16),
          width: s * .14,
          height: s * .42,
        ),
        _relleno(pelo),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, -s * .16),
          width: s * .06,
          height: s * .3,
        ),
        _relleno(const Color(0xFFF8BBD0)),
      );
      c.restore();
    }
    c.drawCircle(cabeza, s * .24, _relleno(pelo));
    c.drawCircle(
      cabeza + Offset(s * .09 * sentido, -s * .04),
      s * .045,
      _relleno(const Color(0xFF212121)),
    );
    c.drawCircle(
      cabeza + Offset(s * .22 * sentido, s * .05),
      s * .035,
      _relleno(const Color(0xFFF48FB1)),
    );
  }

  void matorral() {
    sombra(.5, .88, .9);
    mata(o(.28, .62), u * .26, const Color(0xFF7C8F3A));
    mata(o(.7, .6), u * .3, const Color(0xFF6E8B3D));
    mata(o(.5, .7), u * .24, const Color(0xFF8FA548));
    // Florecillas de romero y jara.
    for (final (x, y) in const [
      (.2, .5),
      (.36, .62),
      (.6, .48),
      (.78, .6),
      (.5, .66),
    ]) {
      c.drawCircle(o(x, y), u * .03, _relleno(const Color(0xFFB39DDB)));
    }
    c.drawCircle(o(.68, .7), u * .045, _relleno(Colors.white));
    c.drawCircle(o(.68, .7), u * .018, _relleno(const Color(0xFFFFD54F)));
  }

  void encina() {
    sombra(.5, .94, .8);
    c.drawPath(
      Path()
        ..moveTo(w * .44, h * .95)
        ..lineTo(w * .47, h * .5)
        ..lineTo(w * .53, h * .5)
        ..lineTo(w * .58, h * .95)
        ..close(),
      _relleno(const Color(0xFF5D4037)),
    );
    mata(o(.5, .38), u * .3, const Color(0xFF3E6B2A));
    for (final (x, y) in const [(.32, .52), (.66, .5), (.5, .58)]) {
      c.drawOval(
        Rect.fromCenter(center: o(x, y), width: u * .07, height: u * .1),
        _relleno(const Color(0xFF8D6E63)),
      );
      c.drawRect(
        Rect.fromCenter(
          center: o(x, y) - Offset(0, u * .05),
          width: u * .08,
          height: u * .03,
        ),
        _relleno(const Color(0xFF6D4C41)),
      );
    }
  }

  // ---------------------------------------------------------------- Bosque

  void incendio() {
    sombra(.5, .92, .9);
    conifera(o(.3, .92), h * .7, const Color(0xFF33691E));
    conifera(o(.68, .94), h * .82, const Color(0xFF2E5A1C));
    // Humo y llamas.
    for (final (x, y, r) in const [
      (.66, .14, .12),
      (.78, .08, .09),
      (.55, .1, .08),
    ]) {
      c.drawCircle(o(x, y), u * r, _relleno(const Color(0xAA757575)));
    }
    for (final (x, y, s) in const [
      (.66, .6, 1.0),
      (.5, .78, .7),
      (.84, .76, .6),
    ]) {
      llama(o(x, y), u * .42 * s);
    }
  }

  void llama(Offset base, double alto) {
    Path gota(double f) => Path()
      ..moveTo(base.dx, base.dy - alto * f)
      ..quadraticBezierTo(
        base.dx + alto * .38 * f,
        base.dy - alto * .3 * f,
        base.dx + alto * .22 * f,
        base.dy,
      )
      ..lineTo(base.dx - alto * .22 * f, base.dy)
      ..quadraticBezierTo(
        base.dx - alto * .38 * f,
        base.dy - alto * .3 * f,
        base.dx,
        base.dy - alto * f,
      )
      ..close();
    c.drawPath(gota(1), _relleno(const Color(0xFFFF5722)));
    c.drawPath(gota(.62), _relleno(const Color(0xFFFFC107)));
  }

  void cortafuegos() {
    sombra(.5, .92, .9);
    // Una franja sin árboles corta el paso al fuego.
    c.drawPath(
      Path()
        ..moveTo(w * .36, h * .3)
        ..lineTo(w * .52, h * .3)
        ..lineTo(w * .6, h * .95)
        ..lineTo(w * .36, h * .95)
        ..close(),
      _relleno(const Color(0xFFC8A46E)),
    );
    conifera(o(.18, .92), h * .62, const Color(0xFF33691E));
    conifera(o(.76, .94), h * .62, const Color(0xFF2E5A1C));
    // Torre de vigilancia.
    final pata = _trazo(const Color(0xFF6D4C41), u * .035);
    c.drawLine(o(.84, .26), o(.78, .7), pata);
    c.drawLine(o(.94, .26), o(1, .7), pata);
    c.drawLine(o(.8, .5), o(.98, .5), pata);
    c.drawRect(
      Rect.fromLTRB(w * .8, h * .1, w * .98, h * .27),
      _relleno(const Color(0xFF8D6E63)),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .77, h * .12)
        ..lineTo(w * .89, h * .02)
        ..lineTo(w * 1.0, h * .12)
        ..close(),
      _relleno(const Color(0xFFC62828)),
    );
  }

  void basura() {
    sombra(.5, .9, .9);
    for (final (x, y, s) in const [(.34, .62, 1.0), (.64, .66, .85)]) {
      final r = u * .26 * s;
      final centro = o(x, y);
      c.drawPath(
        Path()
          ..moveTo(centro.dx - r * .9, centro.dy + r)
          ..quadraticBezierTo(
            centro.dx - r * 1.1,
            centro.dy - r * .6,
            centro.dx - r * .2,
            centro.dy - r * .9,
          )
          ..lineTo(centro.dx + r * .2, centro.dy - r * .9)
          ..quadraticBezierTo(
            centro.dx + r * 1.1,
            centro.dy - r * .6,
            centro.dx + r * .9,
            centro.dy + r,
          )
          ..close(),
        _relleno(const Color(0xFF37474F)),
      );
      c.drawCircle(
        centro - Offset(0, r * 1.05),
        r * .18,
        _relleno(const Color(0xFF263238)),
      );
      c.drawLine(
        centro + Offset(-r * .4, r * .1),
        centro + Offset(r * .1, r * .4),
        _trazo(const Color(0xFF90A4AE), u * .02),
      );
    }
    // Restos de comida que se salen de las bolsas rotas.
    c.drawPath(
      Path()
        ..moveTo(w * .76, h * .9)
        ..quadraticBezierTo(w * .86, h * .78, w * .94, h * .86),
      _trazo(const Color(0xFFFFD54F), u * .05),
    );
    c.drawRect(
      Rect.fromLTWH(w * .08, h * .82, w * .1, h * .1),
      _relleno(const Color(0xFFE53935)),
    );
    c.drawCircle(o(.5, .9), u * .05, _relleno(const Color(0xFFFFF59D)));
  }

  void contenedorOso(double escala) {
    sombra(.5, .92, .8 * escala);
    final cuerpo = Rect.fromCenter(
      center: o(.5, .62),
      width: w * .56 * escala,
      height: h * .5 * escala,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(cuerpo, Radius.circular(u * .05)),
      _relleno(const Color(0xFF6D4C41)),
    );
    final tapa = Rect.fromLTRB(
      cuerpo.left - w * .03,
      cuerpo.top - h * .12 * escala,
      cuerpo.right + w * .03,
      cuerpo.top + h * .03,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(tapa, Radius.circular(u * .08)),
      _relleno(const Color(0xFF4E342E)),
    );
    // Cierre metálico que un oso no puede abrir.
    c.drawRect(
      Rect.fromCenter(
        center: Offset(cuerpo.center.dx, cuerpo.top + h * .02),
        width: w * .14 * escala,
        height: h * .12 * escala,
      ),
      _relleno(const Color(0xFFFFC107)),
    );
    // Huella de oso tachada en el frente.
    final huella = cuerpo.center + Offset(0, h * .06 * escala);
    c.drawCircle(huella, u * .07 * escala, _relleno(const Color(0xFFD7CCC8)));
    for (final dx in const [-.08, -.03, .03, .08]) {
      c.drawCircle(
        huella + Offset(w * dx * escala, -u * .1 * escala),
        u * .025 * escala,
        _relleno(const Color(0xFFD7CCC8)),
      );
    }
  }

  void arandanos() {
    sombra(.5, .9, .9);
    mata(o(.5, .6), u * .32, const Color(0xFF558B2F));
    final rnd = math.Random(4);
    for (var i = 0; i < 14; i++) {
      final p = o(.22 + rnd.nextDouble() * .56, .38 + rnd.nextDouble() * .4);
      c.drawCircle(p, u * .045, _relleno(const Color(0xFF3949AB)));
      c.drawCircle(
        p - Offset(u * .012, u * .012),
        u * .014,
        _relleno(const Color(0x88FFFFFF)),
      );
    }
  }

  void hayedo() {
    sombra(.5, .94, .95);
    for (final (x, a, s) in const [
      (.22, .9, .9),
      (.52, .96, 1.0),
      (.8, .92, .85),
    ]) {
      final base = o(x, a);
      c.drawRect(
        Rect.fromCenter(
          center: base - Offset(0, h * .25 * s),
          width: w * .06,
          height: h * .5 * s,
        ),
        _relleno(const Color(0xFFB0BEC5)),
      );
      c.drawOval(
        Rect.fromCenter(
          center: base - Offset(0, h * .62 * s),
          width: w * .34 * s,
          height: h * .55 * s,
        ),
        _relleno(const Color(0xFF7CB342)),
      );
      c.drawOval(
        Rect.fromCenter(
          center: base - Offset(w * .04, h * .7 * s),
          width: w * .14 * s,
          height: h * .2 * s,
        ),
        _relleno(const Color(0xFF9CCC65)),
      );
    }
    // Hojarasca.
    for (final x in const [.1, .38, .66, .92]) {
      c.drawOval(
        Rect.fromCenter(center: o(x, .94), width: w * .08, height: h * .05),
        _relleno(const Color(0xFFBF8040)),
      );
    }
  }

  // ---------------------------------------------------------------- Dehesa

  void veneno() {
    suelo(const Color(0xFFD9C27A));
    // Un trozo de carne en el suelo…
    c.drawPath(
      Path()
        ..moveTo(w * .14, h * .78)
        ..quadraticBezierTo(w * .12, h * .5, w * .38, h * .5)
        ..quadraticBezierTo(w * .6, h * .52, w * .56, h * .78)
        ..close(),
      _relleno(const Color(0xFFC62828)),
    );
    c.drawOval(
      Rect.fromCenter(center: o(.34, .64), width: w * .16, height: h * .1),
      _relleno(const Color(0xFFFFCDD2)),
    );
    // …con veneno: gotas verdes y un frasco con calavera.
    for (final (x, y) in const [(.24, .56), (.44, .58), (.36, .72)]) {
      c.drawCircle(o(x, y), u * .035, _relleno(const Color(0xFF76FF03)));
    }
    final frasco = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * .66, h * .4, w * .86, h * .82),
      Radius.circular(u * .05),
    );
    c.drawRRect(frasco, _relleno(const Color(0xFF4A148C)));
    c.drawRect(
      Rect.fromLTRB(w * .71, h * .3, w * .81, h * .41),
      _relleno(const Color(0xFF311B92)),
    );
    final calavera = o(.76, .58);
    c.drawCircle(calavera, u * .07, _relleno(Colors.white));
    c.drawRect(
      Rect.fromCenter(
        center: calavera + Offset(0, u * .07),
        width: u * .08,
        height: u * .05,
      ),
      _relleno(Colors.white),
    );
    for (final dx in const [-.025, .025]) {
      c.drawCircle(
        calavera + Offset(u * dx, -u * .005),
        u * .02,
        _relleno(const Color(0xFF4A148C)),
      );
    }
  }

  void persona(Offset pies, double alto) {
    final s = alto;
    final piernas = _trazo(const Color(0xFF33691E), s * .1);
    c.drawLine(
      pies + Offset(-s * .07, 0),
      pies + Offset(-s * .04, -s * .32),
      piernas,
    );
    c.drawLine(
      pies + Offset(s * .07, 0),
      pies + Offset(s * .04, -s * .32),
      piernas,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: pies - Offset(0, s * .5),
          width: s * .3,
          height: s * .38,
        ),
        Radius.circular(s * .08),
      ),
      _relleno(const Color(0xFF558B2F)),
    );
    final brazo = _trazo(const Color(0xFF558B2F), s * .08);
    c.drawLine(
      pies - Offset(s * .14, s * .62),
      pies - Offset(s * .26, s * .36),
      brazo,
    );
    c.drawLine(
      pies - Offset(-s * .14, s * .62),
      pies - Offset(-s * .3, s * .42),
      brazo,
    );
    final cabeza = pies - Offset(0, s * .8);
    c.drawCircle(cabeza, s * .12, _relleno(const Color(0xFFFFCC80)));
    c.drawOval(
      Rect.fromCenter(
        center: cabeza - Offset(0, s * .08),
        width: s * .36,
        height: s * .08,
      ),
      _relleno(const Color(0xFF795548)),
    );
    c.drawRect(
      Rect.fromCenter(
        center: cabeza - Offset(0, s * .13),
        width: s * .18,
        height: s * .1,
      ),
      _relleno(const Color(0xFF795548)),
    );
  }

  void perro(Offset pies, double s, {bool olfateando = true}) {
    const pelo = Color(0xFF8D5524);
    final patas = _trazo(pelo, s * .1);
    for (final dx in const [-.28, -.16, .16, .28]) {
      c.drawLine(
        pies + Offset(s * dx, 0),
        pies + Offset(s * dx, -s * .3),
        patas,
      );
    }
    c.drawOval(
      Rect.fromCenter(
        center: pies - Offset(0, s * .36),
        width: s * .76,
        height: s * .3,
      ),
      _relleno(pelo),
    );
    c.drawLine(
      pies + Offset(-s * .36, -s * .4),
      pies + Offset(-s * .5, -s * .6),
      _trazo(pelo, s * .07),
    );
    final cabeza = pies + Offset(s * .44, olfateando ? -s * .22 : -s * .52);
    c.drawCircle(cabeza, s * .15, _relleno(pelo));
    c.drawOval(
      Rect.fromCenter(
        center: cabeza + Offset(s * .14, s * .04),
        width: s * .2,
        height: s * .12,
      ),
      _relleno(pelo),
    );
    c.drawCircle(
      cabeza + Offset(s * .23, s * .03),
      s * .04,
      _relleno(const Color(0xFF212121)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: cabeza - Offset(s * .05, -s * .05),
        width: s * .1,
        height: s * .22,
      ),
      _relleno(const Color(0xFF5D3A1A)),
    );
  }

  void guardas() {
    suelo(const Color(0xFFD9C27A));
    persona(o(.32, .9), h * .82);
    perro(o(.66, .9), u * .5);
    // Lo que olfatea el perro: el cebo, ya en una bolsa para retirarlo.
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .84, h * .72, w * .98, h * .9),
        Radius.circular(u * .03),
      ),
      _relleno(const Color(0xFFE0E0E0)),
    );
  }

  void aguila(Offset pies, double s) {
    // Águila imperial posada: oscura, con hombros blancos y cabeza dorada.
    c.drawOval(
      Rect.fromCenter(
        center: pies - Offset(0, s * .36),
        width: s * .42,
        height: s * .6,
      ),
      _relleno(const Color(0xFF3E2723)),
    );
    c.drawPath(
      Path()
        ..moveTo(pies.dx - s * .06, pies.dy - s * .1)
        ..lineTo(pies.dx + s * .14, pies.dy + s * .12)
        ..lineTo(pies.dx - s * .14, pies.dy + s * .12)
        ..close(),
      _relleno(const Color(0xFF3E2723)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: pies - Offset(-s * .1, s * .5),
        width: s * .1,
        height: s * .14,
      ),
      _relleno(Colors.white),
    );
    final cabeza = pies - Offset(0, s * .72);
    c.drawCircle(cabeza, s * .14, _relleno(const Color(0xFFD7A65A)));
    c.drawPath(
      Path()
        ..moveTo(cabeza.dx + s * .1, cabeza.dy - s * .04)
        ..lineTo(cabeza.dx + s * .26, cabeza.dy + s * .02)
        ..lineTo(cabeza.dx + s * .12, cabeza.dy + s * .08)
        ..close(),
      _relleno(const Color(0xFFFFC107)),
    );
    c.drawCircle(
      cabeza + Offset(s * .05, -s * .03),
      s * .03,
      _relleno(const Color(0xFF212121)),
    );
  }

  void tendido({required bool conFundas}) {
    final cable = _trazo(const Color(0xFF424242), u * .02);
    for (final y in const [.22, .3]) {
      c.drawPath(
        Path()
          ..moveTo(0, h * (y + .1))
          ..quadraticBezierTo(w * .25, h * (y + .18), w * .5, h * y)
          ..quadraticBezierTo(w * .75, h * (y + .18), w, h * (y + .1)),
        cable,
      );
    }
    c.drawRect(
      Rect.fromLTRB(w * .46, h * .16, w * .54, h * .98),
      _relleno(const Color(0xFF8D6E63)),
    );
    c.drawRect(
      Rect.fromLTRB(w * .16, h * .16, w * .84, h * .22),
      _relleno(const Color(0xFF6D4C41)),
    );
    for (final x in const [.2, .5, .8]) {
      c.drawRect(
        Rect.fromCenter(center: o(x, .13), width: w * .05, height: h * .08),
        _relleno(const Color(0xFF90CAF9)),
      );
    }
    if (conFundas) {
      // Fundas aislantes: el águila puede posarse sin tocar el cable.
      final funda = _trazo(const Color(0xFFFF9800), u * .06);
      c.drawLine(o(.08, .27), o(.32, .27), funda);
      c.drawLine(o(.68, .27), o(.92, .27), funda);
      aguila(o(.72, .16), h * .5);
    } else {
      aguila(o(.72, .16), h * .5);
      // Chispa: el águila toca dos cables a la vez.
      final chispa = _trazo(const Color(0xFFFFEB3B), u * .03);
      c.drawPath(
        Path()
          ..moveTo(w * .86, h * .18)
          ..lineTo(w * .92, h * .26)
          ..lineTo(w * .88, h * .28)
          ..lineTo(w * .95, h * .38),
        chispa,
      );
    }
  }

  void arbolNido() {
    sombra(.5, .95, .7);
    c.drawPath(
      Path()
        ..moveTo(w * .45, h * .96)
        ..lineTo(w * .48, h * .36)
        ..lineTo(w * .53, h * .36)
        ..lineTo(w * .57, h * .96)
        ..close(),
      _relleno(const Color(0xFF6D4C41)),
    );
    c.drawOval(
      Rect.fromLTRB(w * .08, h * .2, w * .92, h * .5),
      _relleno(const Color(0xFF2F6B2F)),
    );
    c.drawOval(
      Rect.fromLTRB(w * .2, h * .22, w * .6, h * .36),
      _relleno(const Color(0xFF4C8A3C)),
    );
    // El nido de palos en lo más alto.
    final nido = Rect.fromCenter(
      center: o(.62, .2),
      width: w * .34,
      height: h * .14,
    );
    c.drawOval(nido, _relleno(const Color(0xFF8D6E63)));
    final palo = _trazo(const Color(0xFF5D4037), u * .02);
    for (var i = 0; i < 5; i++) {
      c.drawLine(
        nido.topLeft + Offset(nido.width * i / 5, nido.height * .7),
        nido.topLeft + Offset(nido.width * (i + 1.4) / 5, nido.height * .2),
        palo,
      );
    }
    c.drawCircle(o(.62, .1), u * .07, _relleno(Colors.white));
    c.drawCircle(o(.65, .09), u * .015, _relleno(const Color(0xFF212121)));
  }

  // ---------------------------------------------------------------- Río

  void agua(Rect zona) => c.drawRRect(
    RRect.fromRectAndRadius(zona, Radius.circular(u * .12)),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      ).createShader(zona),
  );

  void pez(
    Offset centro,
    double s, {
    double giro = 0,
    Color color = const Color(0xFF8D7B4A),
  }) {
    c.save();
    c.translate(centro.dx, centro.dy);
    c.rotate(giro);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s, height: s * .42),
      _relleno(color),
    );
    c.drawPath(
      Path()
        ..moveTo(-s * .42, 0)
        ..lineTo(-s * .7, -s * .2)
        ..lineTo(-s * .7, s * .2)
        ..close(),
      _relleno(color),
    );
    for (final (x, y) in const [(-.1, -.05), (.05, .06), (.18, -.04)]) {
      c.drawCircle(
        Offset(s * x, s * y),
        s * .035,
        _relleno(const Color(0xFFE53935)),
      );
    }
    c.drawCircle(
      Offset(s * .3, -s * .04),
      s * .05,
      _relleno(const Color(0xFF212121)),
    );
    c.restore();
  }

  void presa({required bool conEscala}) {
    agua(Rect.fromLTRB(w * .02, h * .02, w * .98, h * .98));
    // Muro de hormigón que corta el río.
    c.drawRect(
      Rect.fromLTRB(w * .02, h * .36, w * (conEscala ? .62 : .98), h * .58),
      _relleno(const Color(0xFFBDBDBD)),
    );
    final junta = _trazo(const Color(0xFF9E9E9E), u * .015);
    for (var x = .14; x < (conEscala ? .62 : .98); x += .16) {
      c.drawLine(o(x, .36), o(x, .58), junta);
    }
    c.drawLine(
      o(.02, .36),
      o(conEscala ? .62 : .98, .36),
      _trazo(const Color(0xFF757575), u * .03),
    );
    // Cascada de agua por encima del muro.
    c.drawRect(
      Rect.fromLTRB(w * .3, h * .58, w * .44, h * .74),
      _relleno(const Color(0xCCE1F5FE)),
    );
    if (conEscala) {
      escala(o(.8, .5), .85);
      pez(o(.8, .36), u * .24, giro: -.6);
    } else {
      // La trucha salta, pero no puede subir.
      pez(o(.62, .76), u * .28, giro: -.8);
      c.drawArc(
        Rect.fromCenter(center: o(.7, .74), width: w * .3, height: h * .3),
        math.pi * 1.1,
        .9,
        false,
        _trazo(Colors.white70, u * .02),
      );
    }
  }

  void escala(Offset centro, double escala) {
    // Escalones de agua por los que el pez sube poco a poco.
    final paso = Size(w * .28 * escala, h * .14 * escala);
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(
        centro.dx - paso.width / 2,
        centro.dy - paso.height * 2 + i * paso.height,
        paso.width,
        paso.height,
      );
      c.drawRect(r, _relleno(const Color(0xFF9E9E9E)));
      c.drawRect(r.deflate(u * .02), _relleno(const Color(0xFF4FC3F7)));
      c.drawLine(
        r.topLeft,
        r.topRight,
        _trazo(const Color(0xFF757575), u * .02),
      );
    }
  }

  void vertido({required bool depurada}) {
    agua(Rect.fromLTRB(w * .02, h * .5, w * .98, h * .98));
    // Orilla con la tubería.
    c.drawRect(
      Rect.fromLTRB(w * .5, h * .1, w, h * .5),
      _relleno(const Color(0xFF8BC34A)),
    );
    if (depurada) depuradora(o(.78, .26), .7);
    c.drawRect(
      Rect.fromLTRB(w * .44, h * .34, w, h * .5),
      _relleno(const Color(0xFFB0BEC5)),
    );
    c.drawLine(
      o(.46, .38),
      o(1, .38),
      _trazo(const Color(0xFFECEFF1), u * .025),
    );
    c.drawOval(
      Rect.fromLTRB(w * .38, h * .32, w * .5, h * .52),
      _relleno(const Color(0xFF78909C)),
    );
    c.drawOval(
      Rect.fromLTRB(w * .4, h * .35, w * .48, h * .49),
      _relleno(const Color(0xFF37474F)),
    );
    final chorro = depurada ? const Color(0xFFB3E5FC) : const Color(0xFF6D4C41);
    c.drawPath(
      Path()
        ..moveTo(w * .41, h * .46)
        ..quadraticBezierTo(w * .28, h * .5, w * .28, h * .74)
        ..lineTo(w * .42, h * .74)
        ..quadraticBezierTo(w * .38, h * .52, w * .45, h * .5)
        ..close(),
      _relleno(chorro),
    );
    if (!depurada) {
      c.drawOval(
        Rect.fromCenter(center: o(.36, .8), width: w * .56, height: h * .24),
        _relleno(const Color(0x997A5A2E)),
      );
      for (final (x, y) in const [(.2, .86), (.5, .9)]) {
        c.drawCircle(o(x, y), u * .03, _relleno(const Color(0xFFCDDC39)));
      }
    } else {
      pez(o(.66, .82), u * .26);
    }
  }

  void depuradora(Offset centro, double escala) {
    for (final dx in const [-.14, .14]) {
      final tanque = Rect.fromCenter(
        center: centro + Offset(w * dx * escala, 0),
        width: w * .24 * escala,
        height: h * .22 * escala,
      );
      c.drawOval(tanque, _relleno(const Color(0xFF9E9E9E)));
      c.drawOval(
        tanque.deflate(u * .03 * escala),
        _relleno(const Color(0xFF81D4FA)),
      );
    }
    c.drawLine(
      centro + Offset(-w * .14 * escala, 0),
      centro + Offset(w * .14 * escala, 0),
      _trazo(const Color(0xFF0277BD), u * .02),
    );
  }

  void piedras() {
    agua(Rect.fromLTRB(w * .02, h * .1, w * .98, h * .96));
    for (final (x, y, r, color) in const [
      (.24, .66, .16, Color(0xFF9E9E9E)),
      (.5, .74, .2, Color(0xFF8D6E63)),
      (.76, .64, .15, Color(0xFFBDBDBD)),
      (.4, .42, .11, Color(0xFFA1887F)),
      (.68, .36, .1, Color(0xFF90A4AE)),
    ]) {
      c.drawOval(
        Rect.fromCenter(
          center: o(x, y),
          width: u * r * 2.2,
          height: u * r * 1.5,
        ),
        _relleno(color),
      );
      c.drawOval(
        Rect.fromCenter(
          center: o(x - .04, y - .04),
          width: u * r * .8,
          height: u * r * .4,
        ),
        _relleno(const Color(0x44FFFFFF)),
      );
    }
    // Huevos de trucha entre las piedras.
    for (final (x, y) in const [(.36, .6), (.4, .63), (.62, .56), (.6, .6)]) {
      c.drawCircle(o(x, y), u * .03, _relleno(const Color(0xFFFF8A65)));
    }
    final ola = _trazo(Colors.white60, u * .02);
    c.drawArc(
      Rect.fromCenter(center: o(.2, .24), width: w * .2, height: h * .1),
      math.pi,
      math.pi,
      false,
      ola,
    );
    c.drawArc(
      Rect.fromCenter(center: o(.8, .86), width: w * .2, height: h * .1),
      math.pi,
      math.pi,
      false,
      ola,
    );
  }

  void ribera() {
    agua(Rect.fromLTRB(w * .02, h * .76, w * .98, h * 1.0));
    c.drawRect(
      Rect.fromLTRB(0, h * .64, w, h * .8),
      _relleno(const Color(0xFF7CB342)),
    );
    // Chopos altos y un sauce que da sombra al agua.
    for (final x in const [.2, .36]) {
      c.drawRect(
        Rect.fromCenter(center: o(x, .62), width: w * .04, height: h * .3),
        _relleno(const Color(0xFF8D6E63)),
      );
      c.drawOval(
        Rect.fromCenter(center: o(x, .32), width: w * .18, height: h * .54),
        _relleno(const Color(0xFF558B2F)),
      );
    }
    c.drawRect(
      Rect.fromCenter(center: o(.7, .6), width: w * .05, height: h * .34),
      _relleno(const Color(0xFF6D4C41)),
    );
    c.drawOval(
      Rect.fromCenter(center: o(.7, .34), width: w * .46, height: h * .34),
      _relleno(const Color(0xFF9CCC65)),
    );
    final rama = _trazo(const Color(0xFF7CB342), u * .03);
    for (var x = .5; x <= .9; x += .08) {
      c.drawLine(o(x, .38), o(x + .01, .7), rama);
    }
    c.drawOval(
      Rect.fromCenter(center: o(.6, .88), width: w * .5, height: h * .08),
      _relleno(const Color(0x332E7D32)),
    );
  }

  // ---------------------------------------------------------------- Medidas

  void zoo() {
    final jaula = Rect.fromLTRB(w * .14, h * .16, w * .86, h * .9);
    c.drawRect(jaula, _relleno(const Color(0xFFECEFF1)));
    // Un lince triste dentro.
    c.drawOval(
      Rect.fromCenter(center: o(.5, .72), width: w * .36, height: h * .22),
      _relleno(const Color(0xFFD7A65A)),
    );
    c.drawCircle(o(.5, .52), u * .14, _relleno(const Color(0xFFD7A65A)));
    for (final dx in const [-.08, .08]) {
      c.drawPath(
        Path()
          ..moveTo(w * (.5 + dx - .04), h * .44)
          ..lineTo(w * (.5 + dx), h * .32)
          ..lineTo(w * (.5 + dx + .04), h * .44)
          ..close(),
        _relleno(const Color(0xFF8D6E63)),
      );
    }
    final barra = _trazo(const Color(0xFF546E7A), u * .04);
    for (var x = .14; x <= .87; x += .12) {
      c.drawLine(o(x, .16), o(x, .9), barra);
    }
    c.drawRect(jaula, _trazo(const Color(0xFF37474F), u * .05));
  }

  void comida() {
    c.drawOval(
      Rect.fromCenter(center: o(.5, .72), width: w * .8, height: h * .28),
      _relleno(const Color(0xFFECEFF1)),
    );
    c.drawOval(
      Rect.fromCenter(center: o(.5, .7), width: w * .58, height: h * .16),
      _relleno(Colors.white),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * .26, h * .44, w * .6, h * .68),
        Radius.circular(u * .06),
      ),
      _relleno(const Color(0xFFFFCC80)),
    );
    c.drawRect(
      Rect.fromLTRB(w * .26, h * .54, w * .6, h * .58),
      _relleno(const Color(0xFFE57373)),
    );
    c.drawCircle(o(.7, .58), u * .12, _relleno(const Color(0xFFE53935)));
    c.drawLine(
      o(.7, .46),
      o(.72, .4),
      _trazo(const Color(0xFF5D4037), u * .03),
    );
  }

  void fundas() {
    final cable = _trazo(const Color(0xFF424242), u * .04);
    c.drawLine(o(.04, .5), o(.96, .5), cable);
    c.drawLine(o(.5, .2), o(.5, .9), _trazo(const Color(0xFF8D6E63), u * .1));
    final funda = _trazo(const Color(0xFFFF9800), u * .14);
    c.drawLine(o(.14, .5), o(.4, .5), funda);
    c.drawLine(o(.6, .5), o(.86, .5), funda);
  }

  void talar() {
    // Tocón con un hacha clavada.
    c.drawRect(
      Rect.fromLTRB(w * .26, h * .56, w * .66, h * .9),
      _relleno(const Color(0xFF8D6E63)),
    );
    c.drawOval(
      Rect.fromLTRB(w * .26, h * .48, w * .66, h * .64),
      _relleno(const Color(0xFFD7B98E)),
    );
    c.drawOval(
      Rect.fromLTRB(w * .36, h * .52, w * .56, h * .6),
      _trazo(const Color(0xFFA1887F), u * .015),
    );
    c.drawLine(
      o(.44, .54),
      o(.78, .14),
      _trazo(const Color(0xFF795548), u * .06),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .7, h * .1)
        ..lineTo(w * .92, h * .12)
        ..lineTo(w * .86, h * .32)
        ..lineTo(w * .72, h * .22)
        ..close(),
      _relleno(const Color(0xFF90A4AE)),
    );
  }

  void piscifactoria() {
    final tanque = Rect.fromLTRB(w * .1, h * .3, w * .9, h * .88);
    c.drawRect(tanque, _relleno(const Color(0xFF9E9E9E)));
    c.drawRect(tanque.deflate(u * .05), _relleno(const Color(0xFF80DEEA)));
    for (final (x, y, g) in const [
      (.3, .46, .1),
      (.6, .5, -.1),
      (.42, .66, .05),
      (.7, .72, .1),
      (.26, .76, -.05),
    ]) {
      pez(o(x, y), u * .22, giro: g, color: const Color(0xFF90A4AE));
    }
  }
}

/// Paisaje de fondo de cada hábitat de «Guardas de la reserva».
class PintorPaisajeGuardas extends CustomPainter {
  const PintorPaisajeGuardas(this.habitat);

  /// `monte`, `bosque`, `dehesa` o `rio`.
  final String habitat;

  @override
  void paint(Canvas canvas, Size size) {
    final l = _Lienzo(canvas, size);
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final cielo = switch (habitat) {
      'monte' => const [Color(0xFF9FD3F2), Color(0xFFFFF1D6)],
      'dehesa' => const [Color(0xFFA7D8F5), Color(0xFFFFF4D8)],
      'bosque' => const [Color(0xFFA9D6EE), Color(0xFFE3F2E9)],
      _ => const [Color(0xFF9CCFF0), Color(0xFFE6F4FB)],
    };
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: cielo,
        ).createShader(rect),
    );
    canvas.drawCircle(l.o(.9, .1), h * .06, _relleno(const Color(0x55FFF59D)));
    canvas.drawCircle(l.o(.9, .1), h * .042, _relleno(const Color(0xFFFFE082)));
    for (final (x, y, s) in const [(.18, .1, 1.0), (.58, .07, .8)]) {
      for (final (dx, dy, r) in const [
        (-.05, 0, .03),
        (0, -.015, .04),
        (.05, 0, .032),
      ]) {
        canvas.drawCircle(
          l.o(x + dx * s, y + dy * s),
          h * r * s,
          _relleno(const Color(0xDDFFFFFF)),
        );
      }
    }

    Path colina(double y0, double amp, double fase) {
      final p = Path()..moveTo(0, h * y0);
      for (var i = 1; i <= 24; i++) {
        final x = i / 24;
        p.lineTo(
          w * x,
          h * (y0 - amp * math.sin(x * math.pi * 2.2 + fase).abs()),
        );
      }
      return p
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    }

    switch (habitat) {
      case 'monte':
        canvas.drawPath(
          colina(.36, .14, .4),
          _relleno(const Color(0xFFB7A6C9)),
        );
        canvas.drawPath(
          colina(.46, .1, 1.3),
          _relleno(const Color(0xFFC59B5F)),
        );
        canvas.drawPath(
          colina(.56, .05, 2.1),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE2C27F), Color(0xFFD4AE68)],
            ).createShader(rect),
        );
        // Manchas de jara y lentisco en las laderas.
        final rnd = math.Random(7);
        for (var i = 0; i < 22; i++) {
          final p = l.o(rnd.nextDouble(), .44 + rnd.nextDouble() * .1);
          canvas.drawCircle(
            p,
            h * (.012 + rnd.nextDouble() * .012),
            _relleno(const Color(0xFF7A8B3C)),
          );
        }
        _rocas(l, const [(.06, .92), (.94, .74), (.36, .96)]);
        _hierbas(l, const Color(0xFFB08A4A));
      case 'bosque':
        canvas.drawPath(colina(.3, .16, .2), _relleno(const Color(0xFF8FB3C4)));
        canvas.drawPath(
          colina(.42, .1, 1.1),
          _relleno(const Color(0xFF4F7F45)),
        );
        // Bosque espeso en la ladera.
        for (var i = 0; i < 16; i++) {
          final x = i / 15;
          l.conifera(
            l.o(x, .5 + (i % 3) * .015),
            h * (.16 + (i % 4) * .02),
            const Color(0xFF2F5D2A),
          );
        }
        canvas.drawPath(
          colina(.56, .04, 2.6),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8BC34A), Color(0xFF6FA83A)],
            ).createShader(rect),
        );
        _hierbas(l, const Color(0xFF558B2F));
      case 'dehesa':
        canvas.drawPath(
          colina(.38, .08, .6),
          _relleno(const Color(0xFFB9C7A2)),
        );
        canvas.drawPath(
          colina(.5, .04, 1.7),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF0D98A), Color(0xFFE2C46C)],
            ).createShader(rect),
        );
        // Encinas sueltas, con su copa ancha, repartidas por el pasto.
        for (final (x, y, s) in const [
          (.42, .5, .8),
          (.96, .54, .9),
          (.06, .56, .7),
        ]) {
          final base = l.o(x, y);
          canvas.drawOval(
            Rect.fromCenter(center: base, width: h * .2 * s, height: h * .04),
            _relleno(const Color(0x33000000)),
          );
          canvas.drawRect(
            Rect.fromCenter(
              center: base - Offset(0, h * .05 * s),
              width: h * .03 * s,
              height: h * .1 * s,
            ),
            _relleno(const Color(0xFF5D4037)),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: base - Offset(0, h * .13 * s),
              width: h * .26 * s,
              height: h * .13 * s,
            ),
            _relleno(const Color(0xFF4E7D32)),
          );
        }
        _hierbas(l, const Color(0xFFC9A64E));
      default:
        canvas.drawPath(
          colina(.28, .16, .5),
          _relleno(const Color(0xFF90A4AE)),
        );
        // Picos con nieve.
        for (final (x, y) in const [(.12, .16), (.56, .14)]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * (x - .05), h * (y + .06))
              ..lineTo(w * x, h * y - h * .02)
              ..lineTo(w * (x + .05), h * (y + .06))
              ..close(),
            _relleno(Colors.white),
          );
        }
        canvas.drawPath(
          colina(.4, .08, 1.4),
          _relleno(const Color(0xFF6E9E44)),
        );
        canvas.drawPath(
          colina(.5, .03, 2.2),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9CCC65), Color(0xFF7CB342)],
            ).createShader(rect),
        );
        // El río baja de los montes y se ensancha abajo.
        final rio = Path()
          ..moveTo(w * .44, h * .3)
          ..cubicTo(w * .4, h * .5, w * .3, h * .62, w * .06, h * .78)
          ..lineTo(w * .02, h)
          ..lineTo(w * .98, h)
          ..lineTo(w * .96, h * .8)
          ..cubicTo(w * .74, h * .66, w * .62, h * .5, w * .58, h * .3)
          ..close();
        canvas.drawPath(rio, _trazo(const Color(0xFFC8B08A), h * .03));
        canvas.drawPath(
          rio,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF81D4FA), Color(0xFF0288D1)],
            ).createShader(rect),
        );
        final ola = _trazo(const Color(0x88FFFFFF), h * .008);
        for (final (x, y) in const [
          (.5, .4),
          (.36, .7),
          (.64, .66),
          (.5, .9),
          (.8, .88),
        ]) {
          canvas.drawArc(
            Rect.fromCenter(center: l.o(x, y), width: w * .08, height: h * .03),
            math.pi,
            math.pi,
            false,
            ola,
          );
        }
        _rocas(l, const [(.34, .52), (.98, .7)]);
    }
  }

  void _rocas(_Lienzo l, List<(double, double)> sitios) {
    for (final (x, y) in sitios) {
      l.c.drawOval(
        Rect.fromCenter(center: l.o(x, y), width: l.h * .1, height: l.h * .06),
        _relleno(const Color(0xFFA1A1A1)),
      );
      l.c.drawOval(
        Rect.fromCenter(
          center: l.o(x, y) - Offset(l.h * .015, l.h * .012),
          width: l.h * .04,
          height: l.h * .02,
        ),
        _relleno(const Color(0x55FFFFFF)),
      );
    }
  }

  void _hierbas(_Lienzo l, Color color) {
    final rnd = math.Random(3);
    final trazo = _trazo(color, l.h * .006);
    for (var i = 0; i < 30; i++) {
      final p = l.o(rnd.nextDouble(), .6 + rnd.nextDouble() * .38);
      l.c.drawLine(p, p + Offset(-l.h * .01, -l.h * .025), trazo);
      l.c.drawLine(p, p + Offset(l.h * .008, -l.h * .03), trazo);
    }
  }

  @override
  bool shouldRepaint(PintorPaisajeGuardas old) => old.habitat != habitat;
}

/// Fondo de «Cuida la reserva», Fácil: un bosque con un río. Deja libres los
/// sitios donde aparecen la basura, los animales y las plantas.
class PintorBosqueRio extends CustomPainter {
  const PintorBosqueRio();

  @override
  void paint(Canvas canvas, Size size) {
    final l = _Lienzo(canvas, size);
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8FD0F5), Color(0xFFE4F5FF)],
        ).createShader(rect),
    );
    // Sol con su halo y nubes.
    canvas.drawCircle(l.o(.1, .12), h * .1, _relleno(const Color(0x44FFF59D)));
    canvas.drawCircle(
      l.o(.1, .12),
      h * .065,
      _relleno(const Color(0xFFFFE082)),
    );
    for (final (x, y, s) in const [(.36, .1, 1.0), (.66, .16, .8)]) {
      for (final (dx, dy, r) in const [
        (-.05, .01, .035),
        (0, -.012, .05),
        (.055, .01, .038),
      ]) {
        canvas.drawCircle(
          l.o(x + dx * s, y + dy * s),
          h * r * s,
          _relleno(const Color(0xEEFFFFFF)),
        );
      }
    }
    // Montañas lejanas y colinas.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .34)
        ..lineTo(w * .16, h * .2)
        ..lineTo(w * .3, h * .3)
        ..lineTo(w * .46, h * .17)
        ..lineTo(w * .64, h * .31)
        ..lineTo(w * .82, h * .19)
        ..lineTo(w, h * .3)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _relleno(const Color(0xFFA9C7D8)),
    );
    for (final (x, y) in const [(.46, .17), (.82, .19), (.16, .2)]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * (x - .035), h * (y + .045))
          ..lineTo(w * x, h * y)
          ..lineTo(w * (x + .035), h * (y + .045))
          ..close(),
        _relleno(Colors.white),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .4)
        ..quadraticBezierTo(w * .25, h * .28, w * .5, h * .38)
        ..quadraticBezierTo(w * .76, h * .3, w, h * .38)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _relleno(const Color(0xFF7FB65A)),
    );
    // Bosque lejano en la colina.
    for (var i = 0; i < 14; i++) {
      final x = .03 + i * .073;
      l.conifera(l.o(x, .4 + (i % 2) * .01), h * .12, const Color(0xFF4C8A3C));
    }
    // Prado.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .46)
        ..quadraticBezierTo(w * .5, h * .38, w, h * .46)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9CCC65), Color(0xFF7CB342)],
        ).createShader(rect),
    );
    // Árboles grandes en los bordes: una encina a la izquierda y un pino a
    // la derecha, junto a la seta y la piña.
    l.arbolRedondo(l.o(.04, .5), h * .34, const Color(0xFF3F7F3A));
    l.arbolRedondo(l.o(.32, .45), h * .22, const Color(0xFF4C8A3C));
    l.conifera(l.o(.97, .5), h * .4, const Color(0xFF2E6B2E));
    l.conifera(l.o(.7, .45), h * .22, const Color(0xFF3B7A35));
    // Un arbusto donde se ha enganchado la bolsa.
    l.mata(l.o(.8, .44), h * .07, const Color(0xFF558B2F));
    // Hierbas sueltas.
    final hierba = _trazo(const Color(0xFF5E9A30), h * .008);
    final rnd = math.Random(11);
    for (var i = 0; i < 26; i++) {
      final p = l.o(rnd.nextDouble(), .5 + rnd.nextDouble() * .16);
      canvas.drawLine(p, p + Offset(-h * .012, -h * .03), hierba);
      canvas.drawLine(p, p + Offset(h * .01, -h * .034), hierba);
    }
    // Río con orillas de arena.
    final rio = Path()
      ..moveTo(0, h * .7)
      ..cubicTo(w * .3, h * .63, w * .55, h * .78, w, h * .68)
      ..lineTo(w, h * .93)
      ..cubicTo(w * .6, h * .99, w * .3, h * .84, 0, h * .92)
      ..close();
    canvas.drawPath(rio, _trazo(const Color(0xFFD8C08E), h * .035));
    canvas.drawPath(
      rio,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6CCBF5), Color(0xFF1E88C9)],
        ).createShader(rect),
    );
    final ola = _trazo(const Color(0x99FFFFFF), h * .007);
    for (final (x, y) in const [
      (.08, .8),
      (.3, .84),
      (.58, .86),
      (.72, .78),
      (.95, .8),
    ]) {
      canvas.drawArc(
        Rect.fromCenter(center: l.o(x, y), width: w * .07, height: h * .025),
        math.pi,
        math.pi,
        false,
        ola,
      );
    }
    // Juncos en la orilla y piedras.
    final junco = _trazo(const Color(0xFF558B2F), h * .01);
    for (final x in const [.02, .05, .99]) {
      canvas.drawLine(l.o(x, .74), l.o(x + .01, .6), junco);
      canvas.drawOval(
        Rect.fromCenter(
          center: l.o(x + .01, .62),
          width: h * .02,
          height: h * .05,
        ),
        _relleno(const Color(0xFF6D4C41)),
      );
    }
    for (final (x, y) in const [(.26, .68), (.98, .94)]) {
      canvas.drawOval(
        Rect.fromCenter(center: l.o(x, y), width: h * .07, height: h * .035),
        _relleno(const Color(0xFFB0A89A)),
      );
    }
    // Orilla de abajo.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .95)
        ..cubicTo(w * .3, h * .88, w * .6, h * 1.0, w, h * .96)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _relleno(const Color(0xFF7CB342)),
    );
  }

  @override
  bool shouldRepaint(PintorBosqueRio old) => false;
}
