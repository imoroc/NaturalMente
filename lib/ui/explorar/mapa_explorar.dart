import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Mapa de Explorar de La reserva y del invernadero.
///
/// Cada zona del dibujo coincide con los sitios de `lugaresExplorar`
/// (coordenadas de 0 a 1): así cada habitante aparece en su paisaje. [t] va
/// de 0 a 1 y mueve el agua, las nubes y las hojas; [atardecer] tiñe el cielo
/// y [fiesta] hace que todo se mueva un poco más (al alimentar o regar).
/// [momento] elige la hora con más detalle (0 amanecer, 1 mediodía,
/// 2 atardecer, 3 noche); si no se da, sale de [atardecer].
class PintorMapaExplorar extends CustomPainter {
  const PintorMapaExplorar({
    required this.zonaId,
    this.t = 0,
    this.atardecer = false,
    this.fiesta = false,
    this.momento,
  });

  final String zonaId;
  final double t;
  final bool atardecer;
  final bool fiesta;
  final int? momento;

  @override
  void paint(Canvas canvas, Size size) {
    final hora = momento ?? (atardecer ? 2 : 1);
    if (zonaId == 'invernadero') {
      _Jardin(canvas, size, t, hora, fiesta).pintar();
    } else {
      _Reserva(canvas, size, t, hora, fiesta).pintar();
    }
  }

  @override
  bool shouldRepaint(PintorMapaExplorar old) =>
      old.zonaId != zonaId ||
      old.t != t ||
      old.atardecer != atardecer ||
      old.momento != momento ||
      old.fiesta != fiesta;
}

enum CapaReserva { cielo, terreno, ambiente }

/// Capas del paisaje que el laboratorio compone alrededor del terreno WebP.
class PintorCapaReserva extends CustomPainter {
  const PintorCapaReserva(this.capa, {this.momento = 1, this.fase = 0});

  final CapaReserva capa;
  final int momento;
  final double fase;

  @override
  void paint(Canvas canvas, Size size) {
    final reserva = _Reserva(canvas, size, fase, momento, false);
    switch (capa) {
      case CapaReserva.cielo:
        reserva.pintarCielo();
      case CapaReserva.terreno:
        reserva.pintarTerreno(animar: false);
      case CapaReserva.ambiente:
        reserva.pintarAmbiente();
    }
  }

  @override
  bool shouldRepaint(PintorCapaReserva old) =>
      capa != old.capa || momento != old.momento || fase != old.fase;
}

/// Utilidades comunes a los dos mapas.
abstract class _Mapa {
  _Mapa(this.c, Size size, this.t, this.momento, this.fiesta)
    : w = size.width,
      h = size.height;

  final Canvas c;
  final double w;
  final double h;
  final double t;
  final int momento;
  final bool fiesta;

  bool get amanecer => momento == 0;
  bool get atardecer => momento == 2;
  bool get noche => momento == 3;

  Offset p(double x, double y) => Offset(x * w, y * h);
  double get onda => math.sin(t * 2 * math.pi);
  double get amp => fiesta ? 1.8 : 1;

  Paint relleno(Color color) => Paint()..color = color;

  Paint degradado(Rect r, List<Color> colores, {bool vertical = true}) =>
      Paint()
        ..shader = LinearGradient(
          begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
          end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
          colors: colores,
        ).createShader(r);

  Paint trazo(Color color, double grosor) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Una franja de terreno con el borde de arriba ondulado.
  Path loma(double y0, double alto, List<double> picos, double base) {
    final path = Path()..moveTo(0, base * h);
    path.lineTo(0, y0 * h);
    final n = picos.length;
    for (var i = 0; i < n; i++) {
      final x0 = i / n * w;
      final x1 = (i + 1) / n * w;
      path.quadraticBezierTo(
        (x0 + x1) / 2,
        (y0 - picos[i] * alto) * h,
        x1,
        y0 * h,
      );
    }
    path
      ..lineTo(w, base * h)
      ..close();
    return path;
  }

  void cielo(List<Color> dia, List<Color> tarde, double hasta) {
    final r = Rect.fromLTWH(0, 0, w, hasta * h);
    final colores = switch (momento) {
      0 => const [Color(0xFFF9A8D4), Color(0xFFFDE68A)],
      2 => tarde,
      3 => const [Color(0xFF0B1026), Color(0xFF1E3A8A)],
      _ => dia,
    };
    c.drawRect(r, degradado(r, colores));
    if (noche) {
      for (var i = 0; i < 22; i++) {
        final x = (i * 0.618034) % 1;
        final y = ((i * 0.381966 * 7) % 1) * hasta * .8;
        final brillo = .5 + .5 * math.sin(t * 2 * math.pi + i * 1.7);
        c.drawCircle(
          Offset(x * w, y * h),
          1 + (i % 3) * .5,
          relleno(const Color(0xFFFEF9C3).withValues(alpha: .4 + .6 * brillo)),
        );
      }
    }
  }

  /// El sol (o la luna de noche). Al amanecer sale más bajo y a la izquierda.
  void sol(Offset centro, double radio) {
    if (noche) {
      c.drawCircle(
        centro,
        radio * 1.9,
        relleno(const Color(0xFFFEF9C3).withValues(alpha: .10)),
      );
      c.drawCircle(centro, radio, relleno(const Color(0xFFFEF9C3)));
      c.drawCircle(
        centro + Offset(radio * .45, -radio * .2),
        radio * .85,
        relleno(const Color(0xFF111A3A)),
      );
      return;
    }
    if (amanecer) {
      centro = Offset(w * .12, centro.dy + radio * 2.2);
    }
    final color = atardecer
        ? const Color(0xFFF97316)
        : amanecer
        ? const Color(0xFFFB7185)
        : const Color(0xFFFACC15);
    for (var i = 3; i > 0; i--) {
      c.drawCircle(
        centro,
        radio * (1 + i * .45 + onda * .04 * amp),
        relleno(color.withValues(alpha: .10)),
      );
    }
    c.drawCircle(centro, radio, relleno(color));
    c.drawCircle(
      centro - Offset(radio * .3, radio * .3),
      radio * .35,
      relleno(const Color(0xFFFFFFFF).withValues(alpha: .35)),
    );
  }

  void nube(Offset o, double s) {
    final pintura = relleno(
      switch (momento) {
        0 => const Color(0xFFFCE7F3),
        2 => const Color(0xFFFFEDD5),
        3 => const Color(0xFF334155),
        _ => const Color(0xFFFFFFFF),
      }.withValues(alpha: .92),
    );
    final x = o.dx + math.sin(t * 2 * math.pi + o.dy) * 6 * amp;
    for (final (dx, dy, r) in const [
      (0.0, 0.0, 1.0),
      (1.1, .25, .8),
      (-1.0, .3, .75),
      (.45, -.45, .8),
    ]) {
      c.drawCircle(Offset(x + dx * s, o.dy + dy * s), r * s, pintura);
    }
  }

  void pajaro(Offset o, double s) {
    if (noche) return;
    final batir = math.sin(t * 4 * math.pi + o.dx) * .35 * s;
    final path = Path()
      ..moveTo(o.dx - s, o.dy - batir)
      ..quadraticBezierTo(o.dx - s * .4, o.dy - s * .5, o.dx, o.dy)
      ..quadraticBezierTo(o.dx + s * .4, o.dy - s * .5, o.dx + s, o.dy - batir);
    c.drawPath(path, trazo(const Color(0xFF334155), 1.6));
  }

  /// Árbol de copa redonda con sombra y brillo.
  void arbol(Offset base, double s, Color copa, {Color? fruta}) {
    final tronco = Rect.fromCenter(
      center: base - Offset(0, s * .45),
      width: s * .22,
      height: s * .9,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(tronco, Radius.circular(s * .08)),
      relleno(const Color(0xFF78350F)),
    );
    final centro = base - Offset(0, s * 1.15);
    final mecer = math.sin(t * 2 * math.pi + base.dx) * s * .03 * amp;
    final oscura = Color.lerp(copa, const Color(0xFF000000), .25)!;
    for (final (dx, dy, r, col) in [
      (-.35, .15, .48, oscura),
      (.35, .15, .48, oscura),
      (0.0, -.1, .58, copa),
      (-.3, -.05, .42, copa),
      (.3, -.05, .42, copa),
    ]) {
      c.drawCircle(
        centro + Offset(dx * s + mecer, dy * s),
        r * s,
        relleno(col),
      );
    }
    c.drawCircle(
      centro + Offset(-s * .15 + mecer, -s * .3),
      s * .18,
      relleno(const Color(0xFFFFFFFF).withValues(alpha: .18)),
    );
    if (fruta != null) {
      for (final (dx, dy) in const [(-.3, .05), (.2, -.25), (.35, .2)]) {
        c.drawCircle(
          centro + Offset(dx * s + mecer, dy * s),
          s * .07,
          relleno(fruta),
        );
      }
    }
  }

  /// Pino de tres pisos, con nieve si se pide.
  void pino(Offset base, double s, {bool nieve = false}) {
    c.drawRect(
      Rect.fromCenter(
        center: base - Offset(0, s * .12),
        width: s * .14,
        height: s * .25,
      ),
      relleno(const Color(0xFF713F12)),
    );
    for (var i = 0; i < 3; i++) {
      final y = base.dy - s * (.2 + i * .3);
      final ancho = s * (.55 - i * .13);
      final path = Path()
        ..moveTo(base.dx - ancho, y)
        ..lineTo(base.dx, y - s * .5)
        ..lineTo(base.dx + ancho, y)
        ..close();
      c.drawPath(
        path,
        relleno(
          Color.lerp(const Color(0xFF14532D), const Color(0xFF15803D), i / 2)!,
        ),
      );
      if (nieve) {
        final copo = Path()
          ..moveTo(base.dx - ancho * .45, y - s * .28)
          ..lineTo(base.dx, y - s * .5)
          ..lineTo(base.dx + ancho * .45, y - s * .28)
          ..close();
        c.drawPath(copo, relleno(const Color(0xFFF8FAFC)));
      }
    }
  }

  void mata(Offset o, double s, Color color) {
    for (var i = -2; i <= 2; i++) {
      final hoja = Path()
        ..moveTo(o.dx, o.dy)
        ..quadraticBezierTo(
          o.dx + i * s * .35,
          o.dy - s * .6,
          o.dx + i * s * .5 + math.sin(t * 2 * math.pi + o.dx) * 1.5 * amp,
          o.dy - s * (1 - i.abs() * .15),
        );
      c.drawPath(hoja, trazo(color, s * .14));
    }
  }

  void flor(Offset o, double s, Color petalo) {
    c.drawLine(o, o + Offset(0, s * 1.6), trazo(const Color(0xFF15803D), 1.2));
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 + t;
      c.drawCircle(
        o + Offset(math.cos(a), math.sin(a)) * s * .55,
        s * .42,
        relleno(petalo),
      );
    }
    c.drawCircle(o, s * .35, relleno(const Color(0xFFFACC15)));
  }

  void roca(Offset o, double s, {Color color = const Color(0xFF94A3B8)}) {
    final path = Path()
      ..moveTo(o.dx - s, o.dy)
      ..quadraticBezierTo(
        o.dx - s * .9,
        o.dy - s * .8,
        o.dx - s * .1,
        o.dy - s * .85,
      )
      ..quadraticBezierTo(o.dx + s * .8, o.dy - s * .7, o.dx + s, o.dy)
      ..close();
    c.drawPath(path, relleno(color));
    c.drawPath(
      Path()
        ..moveTo(o.dx - s * .6, o.dy - s * .45)
        ..quadraticBezierTo(
          o.dx - s * .3,
          o.dy - s * .75,
          o.dx + s * .1,
          o.dy - s * .7,
        ),
      trazo(const Color(0xFFFFFFFF).withValues(alpha: .45), s * .12),
    );
  }

  /// Velo de la hora sobre todo el mapa: cálido al atardecer, rosado al
  /// amanecer y azul oscuro de noche.
  void veloTarde() {
    final velo = switch (momento) {
      0 => const Color(0xFFF472B6).withValues(alpha: .08),
      2 => const Color(0xFFF97316).withValues(alpha: .10),
      3 => const Color(0xFF0B1026).withValues(alpha: .55),
      _ => null,
    };
    if (velo == null) return;
    c.drawRect(Rect.fromLTWH(0, 0, w, h), relleno(velo));
  }
}

// ------------------------------------------------------------- La reserva

class _Reserva extends _Mapa {
  _Reserva(super.c, super.size, super.t, super.momento, super.fiesta);

  void pintar() {
    pintarCielo();
    pintarTerreno();
    veloTarde();
  }

  void pintarCielo() {
    cielo(
      const [Color(0xFF38BDF8), Color(0xFFBAE6FD)],
      const [Color(0xFFFB923C), Color(0xFFFDE68A)],
      .5,
    );
    sol(p(.56, .08), math.min(w, h) * .045);
    nube(p(.25, .08), w * .03);
    nube(p(.74, .12), w * .026);
    pajaro(p(.40, .09), w * .018);
    pajaro(p(.45, .12), w * .013);
  }

  void pintarTerreno({bool animar = true}) {
    _montanas();
    _hielo();
    _selva(animar);
    _praderas(animar);
    _desierto();
    _bosque(animar);
    _charca(animar);
    _mar(animar);
  }

  void pintarAmbiente() {
    _lianas();
    _floresPradera();
    _arbolesBosque();
    _ondasCharca();
    _matasCharca();
    _olas();
    _algas();
    veloTarde();
  }

  void _montanas() {
    // Dos cordilleras: la lejana azulada y la cercana con nieve.
    final lejana = Path()
      ..moveTo(w * .22, h * .40)
      ..lineTo(w * .34, h * .20)
      ..lineTo(w * .42, h * .27)
      ..lineTo(w * .52, h * .15)
      ..lineTo(w * .62, h * .26)
      ..lineTo(w * .70, h * .19)
      ..lineTo(w * .82, h * .40)
      ..close();
    c.drawPath(
      lejana,
      degradado(lejana.getBounds(), const [
        Color(0xFF94A3B8),
        Color(0xFFCBD5E1),
      ]),
    );
    for (final (x, y, s) in const [
      (.52, .15, .05),
      (.70, .19, .04),
      (.34, .20, .035),
    ]) {
      final nieve = Path()
        ..moveTo(w * (x - s), h * (y + s * 1.2))
        ..lineTo(w * x, h * y)
        ..lineTo(w * (x + s), h * (y + s * 1.2))
        ..lineTo(w * (x + s * .3), h * (y + s * .9))
        ..lineTo(w * (x - s * .2), h * (y + s * 1.3))
        ..close();
      c.drawPath(nieve, relleno(const Color(0xFFF8FAFC)));
    }
    // El nido en la ladera.
    final nido = p(.55, .245);
    c.drawOval(
      Rect.fromCenter(center: nido, width: w * .07, height: h * .025),
      relleno(const Color(0xFF92400E)),
    );
  }

  void _hielo() {
    final r = Rect.fromLTWH(w * .76, h * .14, w * .24, h * .26);
    final banquisa = Path()
      ..moveTo(w * .74, h * .38)
      ..lineTo(w * .80, h * .22)
      ..lineTo(w * .86, h * .25)
      ..lineTo(w * .92, h * .16)
      ..lineTo(w, h * .20)
      ..lineTo(w, h * .38)
      ..close();
    c.drawPath(
      banquisa,
      degradado(r, const [Color(0xFFF8FAFC), Color(0xFFBAE6FD)]),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .80, h * .22)
        ..lineTo(w * .83, h * .33)
        ..moveTo(w * .92, h * .16)
        ..lineTo(w * .90, h * .30),
      trazo(const Color(0xFF7DD3FC), 1.4),
    );
  }

  void _selva(bool animar) {
    // Árbol de la selva a la izquierda, con su rama y lianas.
    final tronco = Path()
      ..moveTo(0, h * .44)
      ..lineTo(w * .05, h * .44)
      ..quadraticBezierTo(w * .06, h * .25, w * .03, h * .10)
      ..lineTo(0, h * .10)
      ..close();
    c.drawPath(tronco, relleno(const Color(0xFF7C2D12)));
    c.drawPath(
      Path()
        ..moveTo(w * .03, h * .27)
        ..quadraticBezierTo(w * .12, h * .23, w * .22, h * .26),
      trazo(const Color(0xFF7C2D12), w * .018),
    );
    for (final (x, y, r) in const [
      (.02, .05, .11),
      (.12, .04, .08),
      (.19, .10, .06),
      (.05, .15, .07),
    ]) {
      c.drawCircle(p(x, y), w * r, relleno(const Color(0xFF166534)));
      c.drawCircle(
        p(x - .01, y - .015),
        w * r * .55,
        relleno(const Color(0xFF22C55E)),
      );
    }
    if (animar) _lianas();
  }

  void _lianas() {
    for (final x in const [.09, .15]) {
      final balanceo = math.sin(t * 2 * math.pi + x * 10) * w * .006 * amp;
      c.drawPath(
        Path()
          ..moveTo(w * x, h * .10)
          ..quadraticBezierTo(w * x + balanceo, h * .18, w * x, h * .24),
        trazo(const Color(0xFF15803D), 1.6),
      );
    }
  }

  void _praderas(bool animar) {
    final lomas = loma(.42, .06, const [.6, 1, .4, .8, .5], .75);
    c.drawPath(
      lomas,
      degradado(Rect.fromLTWH(0, h * .36, w, h * .4), const [
        Color(0xFF86EFAC),
        Color(0xFF4ADE80),
      ]),
    );
    // Claro del bosque con su tocón y el prado de la montaña.
    c.drawOval(
      Rect.fromCenter(center: p(.30, .44), width: w * .16, height: h * .06),
      relleno(const Color(0xFFBBF7D0)),
    );
    if (animar) _floresPradera();
  }

  void _floresPradera() {
    for (final (x, y, col) in const [
      (.48, .45, Color(0xFFF472B6)),
      (.56, .43, Color(0xFFFDE047)),
      (.75, .44, Color(0xFFA78BFA)),
      (.68, .46, Color(0xFFFFFFFF)),
    ]) {
      flor(p(x, y), w * .008, col);
    }
  }

  void _desierto() {
    final dunas = Path()
      ..moveTo(0, h * .72)
      ..lineTo(0, h * .52)
      ..quadraticBezierTo(w * .08, h * .46, w * .17, h * .52)
      ..quadraticBezierTo(w * .21, h * .56, w * .22, h * .72)
      ..close();
    c.drawPath(
      dunas,
      degradado(dunas.getBounds(), const [
        Color(0xFFFDE68A),
        Color(0xFFF59E0B),
      ]),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .02, h * .60)
        ..quadraticBezierTo(w * .09, h * .56, w * .17, h * .62),
      trazo(const Color(0xFFD97706).withValues(alpha: .5), 1.5),
    );
    // Un cactus.
    final cactus = p(.19, .66);
    final verde = trazo(const Color(0xFF15803D), w * .016);
    c.drawLine(cactus, cactus - Offset(0, h * .08), verde);
    c.drawPath(
      Path()
        ..moveTo(cactus.dx, cactus.dy - h * .04)
        ..lineTo(cactus.dx - w * .02, cactus.dy - h * .04)
        ..lineTo(cactus.dx - w * .02, cactus.dy - h * .065),
      verde,
    );
  }

  void _bosque(bool animar) {
    pino(p(.24, .56), w * .07);
    pino(p(.40, .55), w * .06);
    if (animar) _arbolesBosque();
    // La cueva del oso.
    c.drawPath(
      Path()
        ..moveTo(w * .27, h * .55)
        ..quadraticBezierTo(w * .31, h * .47, w * .35, h * .55)
        ..close(),
      relleno(const Color(0xFF57534E)),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .29, h * .55)
        ..quadraticBezierTo(w * .31, h * .505, w * .33, h * .55)
        ..close(),
      relleno(const Color(0xFF1C1917)),
    );
  }

  void _arbolesBosque() {
    arbol(p(.37, .66), w * .06, const Color(0xFF15803D));
    arbol(p(.23, .70), w * .055, const Color(0xFF16A34A));
  }

  void _charca(bool animar) {
    final charca = Rect.fromCenter(
      center: p(.68, .60),
      width: w * .26,
      height: h * .12,
    );
    c.drawOval(charca.inflate(w * .008), relleno(const Color(0xFF65A30D)));
    c.drawOval(
      charca,
      degradado(charca, const [Color(0xFF38BDF8), Color(0xFF0369A1)]),
    );
    if (animar) _ondasCharca();
    for (final (x, y) in const [(.74, .58), (.61, .64)]) {
      c.drawOval(
        Rect.fromCenter(center: p(x, y), width: w * .035, height: h * .016),
        relleno(const Color(0xFF22C55E)),
      );
    }
    if (animar) _matasCharca();
    // El arroyo baja de la charca hasta el mar.
    final arroyo = Path()
      ..moveTo(w * .80, h * .60)
      ..cubicTo(w * .92, h * .58, w * .84, h * .68, w * .94, h * .76);
    c.drawPath(arroyo, trazo(const Color(0xFF0EA5E9), w * .025));
    c.drawPath(arroyo, trazo(const Color(0xFFBAE6FD), w * .006));
  }

  void _matasCharca() {
    for (final x in const [.56, .58, .80, .82]) {
      mata(p(x, .62), w * .025, const Color(0xFF3F6212));
    }
  }

  void _ondasCharca() {
    for (var i = 0; i < 3; i++) {
      final r = (t + i / 3) % 1;
      c.drawOval(
        Rect.fromCenter(
          center: p(.64, .61),
          width: w * .04 * (1 + r * 2),
          height: h * .012 * (1 + r * 2),
        ),
        trazo(const Color(0xFFFFFFFF).withValues(alpha: .5 * (1 - r)), 1),
      );
    }
  }

  void _mar(bool animar) {
    final playa = loma(.73, .02, const [.5, 1, .6, .9], 1);
    c.drawPath(playa, relleno(const Color(0xFFFDE68A)));
    final r = Rect.fromLTWH(0, h * .76, w, h * .24);
    final mar = Path()..addRect(r);
    c.drawPath(mar, degradado(r, const [Color(0xFF0EA5E9), Color(0xFF075985)]));
    if (animar) _olas();
    // Rocas de la playa y arrecife con coral.
    roca(p(.37, .80), w * .05, color: const Color(0xFF64748B));
    roca(p(.30, .82), w * .03, color: const Color(0xFF475569));
    for (final (x, col) in const [
      (.80, Color(0xFFF472B6)),
      (.88, Color(0xFFFB923C)),
      (.93, Color(0xFFFB7185)),
    ]) {
      final base = p(x, .99);
      for (var i = -1; i <= 1; i++) {
        c.drawPath(
          Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(
              base.dx + i * w * .02,
              base.dy - h * .05,
              base.dx + i * w * .025,
              base.dy - h * .08,
            ),
          trazo(col, w * .012),
        );
      }
    }
    if (animar) _algas();
  }

  void _olas() {
    // Olas que se mueven.
    for (var fila = 0; fila < 3; fila++) {
      final y = h * (.79 + fila * .06);
      final ola = Path()..moveTo(0, y);
      for (var x = 0.0; x <= w; x += w / 24) {
        ola.lineTo(
          x,
          y + math.sin(x / w * 12 + t * 2 * math.pi + fila) * 2.2 * amp,
        );
      }
      c.drawPath(
        ola,
        trazo(const Color(0xFFFFFFFF).withValues(alpha: .25), 1.4),
      );
    }
  }

  void _algas() {
    // Algas.
    for (final x in const [.05, .22, .50, .70]) {
      final mecer = math.sin(t * 2 * math.pi + x * 7) * w * .01 * amp;
      c.drawPath(
        Path()
          ..moveTo(w * x, h)
          ..quadraticBezierTo(w * x + mecer, h * .94, w * x, h * .90),
        trazo(const Color(0xFF15803D), w * .008),
      );
    }
  }
}

// ---------------------------------------------------------- El invernadero

class _Jardin extends _Mapa {
  _Jardin(super.c, super.size, super.t, super.momento, super.fiesta);

  void pintar() {
    cielo(
      const [Color(0xFF7DD3FC), Color(0xFFE0F2FE)],
      const [Color(0xFFFDBA74), Color(0xFFFEF3C7)],
      .45,
    );
    sol(p(.88, .08), math.min(w, h) * .045);
    nube(p(.20, .07), w * .028);
    nube(p(.62, .05), w * .022);
    _invernadero();
    _terrazaAlta();
    _terrazaMedia();
    _subsuelo();
    veloTarde();
  }

  /// La estructura de cristal al fondo, que da nombre al mundo.
  void _invernadero() {
    final techo = Path()
      ..moveTo(w * .30, h * .20)
      ..lineTo(w * .50, h * .06)
      ..lineTo(w * .70, h * .20)
      ..close();
    final cuerpo = Rect.fromLTRB(w * .30, h * .20, w * .70, h * .40);
    c.drawPath(techo, relleno(const Color(0xFFE0F2FE).withValues(alpha: .7)));
    c.drawRect(cuerpo, relleno(const Color(0xFFE0F2FE).withValues(alpha: .55)));
    final marco = trazo(const Color(0xFF15803D), 1.6);
    c.drawPath(techo, marco);
    c.drawRect(cuerpo, marco);
    for (var i = 1; i < 5; i++) {
      final x = w * (.30 + i * .08);
      c.drawLine(Offset(x, h * .20), Offset(x, h * .40), marco);
    }
    for (final x in const [.40, .60]) {
      c.drawLine(p(x, .133), p(x, .20), marco);
    }
    // Brillos del cristal.
    final brillo = trazo(const Color(0xFFFFFFFF).withValues(alpha: .8), 2);
    c.drawLine(p(.33, .36), p(.37, .24), brillo);
    c.drawLine(p(.57, .36), p(.60, .28), brillo);
  }

  void _terrazaAlta() {
    final suelo = loma(.40, .05, const [.6, 1, .5, .9], .48);
    c.drawPath(
      suelo,
      degradado(Rect.fromLTWH(0, h * .30, w, h * .2), const [
        Color(0xFF86EFAC),
        Color(0xFF4ADE80),
      ]),
    );
    // Dehesa: una encina grande con su sombra.
    c.drawOval(
      Rect.fromCenter(center: p(.13, .41), width: w * .16, height: h * .03),
      relleno(const Color(0xFF15803D).withValues(alpha: .35)),
    );
    arbol(p(.13, .40), w * .07, const Color(0xFF166534));
    // Pradera con colmena y flores.
    final colmena = p(.30, .36);
    for (var i = 0; i < 3; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: colmena - Offset(0, i * w * .018),
            width: w * (.045 - i * .008),
            height: w * .02,
          ),
          const Radius.circular(4),
        ),
        relleno(const Color(0xFFF59E0B)),
      );
    }
    for (final (x, y, col) in const [
      (.36, .38, Color(0xFFF472B6)),
      (.43, .37, Color(0xFFFDE047)),
      (.47, .39, Color(0xFFA78BFA)),
    ]) {
      flor(p(x, y), w * .009, col);
    }
    // Bosque de hoja caduca, con colores de otoño.
    arbol(p(.58, .40), w * .06, const Color(0xFFF59E0B));
    arbol(p(.66, .41), w * .055, const Color(0xFFDC2626));
    // Ladera soleada.
    final ladera = Path()
      ..moveTo(w * .76, h * .45)
      ..quadraticBezierTo(w * .86, h * .22, w, h * .24)
      ..lineTo(w, h * .45)
      ..close();
    c.drawPath(
      ladera,
      degradado(ladera.getBounds(), const [
        Color(0xFFBEF264),
        Color(0xFF65A30D),
      ]),
    );
  }

  void _terrazaMedia() {
    final r = Rect.fromLTWH(0, h * .46, w, h * .28);
    c.drawRect(r, degradado(r, const [Color(0xFF4ADE80), Color(0xFF22C55E)]));
    // Arroyo con su ribera.
    final arroyo = Path()
      ..moveTo(0, h * .52)
      ..cubicTo(w * .10, h * .50, w * .14, h * .64, w * .24, h * .72)
      ..lineTo(w * .17, h * .74)
      ..cubicTo(w * .09, h * .66, w * .06, h * .58, 0, h * .60)
      ..close();
    c.drawPath(
      arroyo,
      degradado(arroyo.getBounds(), const [
        Color(0xFF7DD3FC),
        Color(0xFF0284C7),
      ]),
    );
    for (var i = 0; i < 3; i++) {
      final f = (t + i / 3) % 1;
      c.drawCircle(
        p(.04 + f * .16, .54 + f * .17),
        w * .004,
        relleno(const Color(0xFFFFFFFF).withValues(alpha: .8)),
      );
    }
    for (final x in const [.20, .23]) {
      mata(p(x, .62), w * .02, const Color(0xFF166534));
    }
    // Rincón del herbario: una mesa con la prensa de madera.
    final mesa = Rect.fromCenter(
      center: p(.37, .66),
      width: w * .14,
      height: h * .02,
    );
    c.drawRect(mesa, relleno(const Color(0xFF92400E)));
    for (final x in [mesa.left + 4, mesa.right - 6]) {
      c.drawRect(
        Rect.fromLTWH(x, mesa.bottom, 3, h * .04),
        relleno(const Color(0xFF78350F)),
      );
    }
    // Huerta: bancales con plantas en fila.
    for (var fila = 0; fila < 3; fila++) {
      final y = h * (.54 + fila * .06);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .51, y, w * .22, h * .035),
          const Radius.circular(6),
        ),
        relleno(const Color(0xFF7C2D12)),
      );
      for (var i = 0; i < 5; i++) {
        final planta = Offset(w * (.53 + i * .045), y + h * .01);
        c.drawCircle(
          planta,
          w * .011,
          relleno(
            fila == 1 ? const Color(0xFFEF4444) : const Color(0xFF16A34A),
          ),
        );
      }
    }
    // Campo de cultivo con espigas.
    final campo = Rect.fromLTWH(w * .78, h * .50, w * .22, h * .22);
    c.drawRect(campo, relleno(const Color(0xFFFDE68A)));
    for (var i = 0; i < 7; i++) {
      final x = campo.left + 6 + i * campo.width / 7;
      final mecer = math.sin(t * 2 * math.pi + i) * 2 * amp;
      c.drawLine(
        Offset(x, campo.bottom - 4),
        Offset(x + mecer, campo.top + 8),
        trazo(const Color(0xFFCA8A04), 1.6),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x + mecer, campo.top + 8),
          width: 4,
          height: 9,
        ),
        relleno(const Color(0xFFD97706)),
      );
    }
  }

  /// Corte de la tierra: raíces, semillas, una lombriz y piedras.
  void _subsuelo() {
    final r = Rect.fromLTWH(0, h * .74, w, h * .26);
    c.drawRect(r, degradado(r, const [Color(0xFF92400E), Color(0xFF451A03)]));
    c.drawRect(
      Rect.fromLTWH(0, h * .73, w, h * .02),
      relleno(const Color(0xFF15803D)),
    );
    final raiz = trazo(const Color(0xFFFDE68A).withValues(alpha: .65), 1.4);
    for (final x in const [.13, .37, .62, .88]) {
      var punta = p(x, .75);
      for (var i = 0; i < 4; i++) {
        final siguiente =
            punta + Offset((i.isEven ? 1 : -1) * w * .02, h * .045);
        c.drawLine(punta, siguiente, raiz);
        c.drawLine(
          punta,
          punta + Offset((i.isEven ? -1 : 1) * w * .025, h * .03),
          raiz,
        );
        punta = siguiente;
      }
    }
    for (final (x, y) in const [(.20, .90), (.50, .82), (.80, .93)]) {
      roca(p(x, y), w * .025, color: const Color(0xFF78716C));
    }
    for (final (x, y) in const [(.42, .92), (.56, .95), (.18, .80)]) {
      c.drawOval(
        Rect.fromCenter(center: p(x, y), width: w * .02, height: w * .013),
        relleno(const Color(0xFFFEF3C7)),
      );
    }
    // La lombriz, que se arrastra un poco.
    final lombriz = Path();
    final x0 = .44 + math.sin(t * 2 * math.pi) * .01 * amp;
    for (var i = 0; i <= 10; i++) {
      final pt = p(
        x0 + i * .012,
        .86 + math.sin(i * .9 + t * 2 * math.pi) * .008,
      );
      i == 0 ? lombriz.moveTo(pt.dx, pt.dy) : lombriz.lineTo(pt.dx, pt.dy);
    }
    c.drawPath(lombriz, trazo(const Color(0xFFF9A8D4), w * .012));
  }
}
