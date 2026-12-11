part of '../dibujos_nuevos_juegos.dart';

/// Animales de «Cada uno a su hogar» que todavía no tienen ilustración.
/// Son dibujos provisionales con código (ver
/// `docs/ilustraciones-pendientes.md`), en la misma caja de 100 × 100.
const idsAnimalesHogar = {
  'fenec-desierto',
  'oso-polar',
  'escorpion-desierto',
  'foca-hielo',
  'perezoso-selva',
  'morsa-hielo',
  'escarabajo-niebla',
};

extension on _PintorNuevoJuego {
  /// Dibuja el animal [id] si es uno de [idsAnimalesHogar].
  bool _dibujarAnimalHogar(Canvas c, String id) {
    switch (id) {
      case 'fenec-desierto':
        _fenec(c);
      case 'oso-polar':
        _osoPolar(c);
      case 'escorpion-desierto':
        _escorpion(c);
      case 'foca-hielo':
        _foca(c);
      case 'perezoso-selva':
        _perezoso(c);
      case 'morsa-hielo':
        _morsa(c);
      case 'escarabajo-niebla':
        _escarabajoNiebla(c);
      default:
        return false;
    }
    return true;
  }

  static const _tinta = Color(0xFF3F2A14);

  /// Zorro del desierto: pequeño, color arena y con orejas enormes.
  void _fenec(Canvas c) {
    _sombraSuelo(c, 50, 86, 30, 6);
    // Cola espesa con la punta oscura.
    final cola = Path()
      ..moveTo(32, 62)
      ..quadraticBezierTo(10, 66, 12, 80)
      ..quadraticBezierTo(24, 78, 36, 70)
      ..close();
    c.drawPath(cola, _fill(const Color(0xFFE8C48A)));
    c.drawCircle(const Offset(13, 79), 4, _fill(const Color(0xFF57361A)));
    c.drawPath(cola, _stroke(_tinta, 1.8));
    // Patas.
    for (final x in const [36.0, 44.0, 56.0, 63.0]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 66, 6, 18),
          const Radius.circular(3),
        ),
        _fill(const Color(0xFFE2B878)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 66, 6, 18),
          const Radius.circular(3),
        ),
        _stroke(_tinta, 1.5),
      );
    }
    // Cuerpo.
    const cuerpo = Rect.fromLTWH(30, 50, 40, 24);
    c.drawOval(
      cuerpo,
      _grad(cuerpo, const Color(0xFFF6DDB0), const Color(0xFFDDAE6C)),
    );
    c.drawOval(cuerpo, _stroke(_tinta, 2));
    // Orejas: muy grandes, para soltar calor.
    for (final oreja in [
      [const Offset(60, 38), const Offset(50, 8), const Offset(68, 32)],
      [const Offset(70, 34), const Offset(84, 8), const Offset(78, 40)],
    ]) {
      final fuera = Path()
        ..moveTo(oreja[0].dx, oreja[0].dy)
        ..lineTo(oreja[1].dx, oreja[1].dy)
        ..lineTo(oreja[2].dx, oreja[2].dy)
        ..close();
      c.drawPath(fuera, _fill(const Color(0xFFEFCF98)));
      final centro = Offset(
        (oreja[0].dx + oreja[1].dx + oreja[2].dx) / 3,
        (oreja[0].dy + oreja[1].dy + oreja[2].dy) / 3,
      );
      final dentro = Path()
        ..moveTo(
          oreja[0].dx + (centro.dx - oreja[0].dx) * .35,
          oreja[0].dy + (centro.dy - oreja[0].dy) * .35,
        )
        ..lineTo(
          oreja[1].dx + (centro.dx - oreja[1].dx) * .35,
          oreja[1].dy + (centro.dy - oreja[1].dy) * .35,
        )
        ..lineTo(
          oreja[2].dx + (centro.dx - oreja[2].dx) * .35,
          oreja[2].dy + (centro.dy - oreja[2].dy) * .35,
        )
        ..close();
      c.drawPath(dentro, _fill(const Color(0xFFF9A8A8)));
      c.drawPath(fuera, _stroke(_tinta, 1.8));
    }
    // Cabeza y hocico.
    c.drawCircle(const Offset(70, 46), 12, _fill(const Color(0xFFF1D29E)));
    final hocico = Path()
      ..moveTo(76, 42)
      ..lineTo(91, 50)
      ..lineTo(76, 55)
      ..close();
    c.drawPath(hocico, _fill(const Color(0xFFFFF7E6)));
    c.drawPath(hocico, _stroke(_tinta, 1.6));
    c.drawCircle(const Offset(70, 46), 12, _stroke(_tinta, 2));
    c.drawCircle(const Offset(90, 50), 2.4, _fill(const Color(0xFF1E293B)));
    _ojo(c, 72, 44, 2.6);
  }

  /// Oso polar: pelo blanco y espeso, cabeza alargada y nariz negra.
  void _osoPolar(Canvas c) {
    _sombraSuelo(c, 50, 86, 36);
    const borde = Color(0xFF64748B);
    for (final x in const [20.0, 32.0, 58.0, 70.0]) {
      final pata = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 62, 11, 22),
        const Radius.circular(5),
      );
      c.drawRRect(pata, _fill(const Color(0xFFF1F5F9)));
      c.drawRRect(pata, _stroke(borde, 1.8));
    }
    const cuerpo = Rect.fromLTWH(12, 36, 66, 36);
    c.drawOval(cuerpo, _grad(cuerpo, Colors.white, const Color(0xFFE2E8F0)));
    c.drawOval(cuerpo, _stroke(borde));
    // Cuello y cabeza, hacia delante y un poco abajo.
    final cabeza = Path()
      ..moveTo(66, 42)
      ..quadraticBezierTo(80, 36, 92, 50)
      ..quadraticBezierTo(94, 58, 86, 60)
      ..quadraticBezierTo(74, 62, 66, 58)
      ..close();
    c.drawPath(cabeza, _fill(const Color(0xFFF8FAFC)));
    c.drawPath(cabeza, _stroke(borde, 2));
    c.drawCircle(const Offset(73, 39), 4, _fill(const Color(0xFFF8FAFC)));
    c.drawCircle(const Offset(73, 39), 4, _stroke(borde, 1.6));
    c.drawCircle(const Offset(91, 52), 3, _fill(const Color(0xFF0F172A)));
    _ojo(c, 80, 46, 2.2);
  }

  /// Escorpión: pinzas delante y la cola curvada con el aguijón.
  void _escorpion(Canvas c) {
    _sombraSuelo(c, 50, 86, 34, 5.5);
    const cuerpoColor = Color(0xFFD97706);
    const oscuro = Color(0xFF78350F);
    // Patas.
    for (var i = 0; i < 4; i++) {
      final x = 40.0 + i * 7;
      c.drawLine(Offset(x, 70), Offset(x - 6, 82), _stroke(oscuro, 2));
      c.drawLine(Offset(x, 70), Offset(x + 3, 83), _stroke(oscuro, 2));
    }
    // Cola segmentada que sube y se curva hacia delante.
    final segmentos = [
      const Offset(28, 68),
      const Offset(18, 60),
      const Offset(14, 48),
      const Offset(18, 36),
      const Offset(28, 28),
    ];
    for (final (i, p) in segmentos.indexed) {
      final r = 6.5 - i * .5;
      c.drawCircle(p, r, _fill(cuerpoColor));
      c.drawCircle(p, r, _stroke(oscuro, 1.6));
    }
    final aguijon = Path()
      ..moveTo(31, 24)
      ..quadraticBezierTo(40, 20, 40, 32)
      ..quadraticBezierTo(36, 28, 31, 31)
      ..close();
    c.drawPath(aguijon, _fill(oscuro));
    // Cuerpo.
    const cuerpo = Rect.fromLTWH(28, 60, 42, 16);
    c.drawOval(cuerpo, _grad(cuerpo, const Color(0xFFF59E0B), cuerpoColor));
    c.drawOval(cuerpo, _stroke(oscuro, 2));
    for (final x in const [38.0, 46.0, 54.0]) {
      c.drawLine(Offset(x, 61), Offset(x, 75), _stroke(oscuro, 1.2));
    }
    // Pinzas.
    for (final y in const [58.0, 72.0]) {
      c.drawLine(Offset(68, y + 4), Offset(78, y), _stroke(oscuro, 2.4));
      final pinza = Path()
        ..moveTo(78, y - 5)
        ..quadraticBezierTo(92, y - 6, 92, y)
        ..lineTo(84, y)
        ..quadraticBezierTo(90, y + 4, 92, y + 2)
        ..quadraticBezierTo(90, y + 8, 78, y + 5)
        ..close();
      c.drawPath(pinza, _fill(cuerpoColor));
      c.drawPath(pinza, _stroke(oscuro, 1.6));
    }
    c.drawCircle(const Offset(66, 64), 1.6, _fill(const Color(0xFF0F172A)));
  }

  /// Foca: cuerpo en forma de huso, aletas y bigotes, tumbada en el hielo.
  void _foca(Canvas c) {
    // Placa de hielo.
    final hielo = Path()
      ..moveTo(6, 78)
      ..lineTo(94, 76)
      ..lineTo(90, 88)
      ..lineTo(10, 90)
      ..close();
    c.drawPath(hielo, _fill(const Color(0xFFE0F2FE)));
    c.drawPath(hielo, _stroke(const Color(0xFF7DD3FC), 1.6));
    const gris = Color(0xFF94A3B8);
    const borde = Color(0xFF334155);
    final cuerpo = Path()
      ..moveTo(10, 72)
      ..quadraticBezierTo(30, 50, 62, 48)
      ..quadraticBezierTo(80, 40, 84, 54)
      ..quadraticBezierTo(86, 66, 70, 74)
      ..quadraticBezierTo(40, 80, 10, 72)
      ..close();
    c.drawPath(
      cuerpo,
      _grad(const Rect.fromLTWH(10, 40, 76, 40), const Color(0xFFCBD5E1), gris),
    );
    // Manchas.
    for (final p in const [
      Offset(36, 64),
      Offset(48, 58),
      Offset(56, 68),
      Offset(26, 68),
    ]) {
      c.drawCircle(p, 2.4, _fill(const Color(0xFF64748B)));
    }
    c.drawPath(cuerpo, _stroke(borde, 2));
    // Aletas: delante y la de la cola.
    final aleta = Path()
      ..moveTo(58, 70)
      ..quadraticBezierTo(54, 80, 64, 80)
      ..quadraticBezierTo(66, 74, 64, 70)
      ..close();
    c.drawPath(aleta, _fill(const Color(0xFF64748B)));
    c.drawPath(aleta, _stroke(borde, 1.5));
    final cola = Path()
      ..moveTo(12, 72)
      ..lineTo(2, 64)
      ..lineTo(4, 76)
      ..close();
    c.drawPath(cola, _fill(const Color(0xFF64748B)));
    c.drawPath(cola, _stroke(borde, 1.5));
    // Cara.
    _ojo(c, 76, 50, 2.8);
    c.drawCircle(const Offset(84, 56), 1.8, _fill(const Color(0xFF0F172A)));
    for (final dy in const [-2.0, 1.0, 4.0]) {
      c.drawLine(
        const Offset(84, 57),
        Offset(94, 56 + dy * 1.4),
        _stroke(borde, .9),
      );
    }
  }

  /// Perezoso: colgado de una rama con sus garras largas.
  void _perezoso(Canvas c) {
    // Rama con hojas.
    c.drawLine(
      const Offset(4, 20),
      const Offset(96, 16),
      _stroke(const Color(0xFF78350F), 5),
    );
    for (final x in const [14.0, 84.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 12), width: 14, height: 7),
        _fill(const Color(0xFF22C55E)),
      );
    }
    const pelo = Color(0xFFA8896A);
    const borde = Color(0xFF4A3524);
    // Brazos y patas que suben a la rama.
    for (final (abajo, arriba) in const [
      (Offset(36, 48), Offset(30, 20)),
      (Offset(64, 48), Offset(70, 18)),
      (Offset(40, 66), Offset(22, 20)),
      (Offset(60, 66), Offset(78, 18)),
    ]) {
      c.drawLine(abajo, arriba, _stroke(borde, 9));
      c.drawLine(abajo, arriba, _stroke(pelo, 6.5));
      // Garras largas en gancho alrededor de la rama.
      c.drawPath(
        Path()
          ..moveTo(arriba.dx - 3, arriba.dy + 2)
          ..quadraticBezierTo(
            arriba.dx,
            arriba.dy - 9,
            arriba.dx + 5,
            arriba.dy - 1,
          ),
        _stroke(const Color(0xFF292524), 1.8),
      );
    }
    // Cuerpo colgando.
    const cuerpo = Rect.fromLTWH(30, 36, 40, 40);
    c.drawOval(
      cuerpo,
      _grad(cuerpo, const Color(0xFFBFA07E), const Color(0xFF8A6B4C)),
    );
    c.drawOval(cuerpo, _stroke(borde, 2));
    // Cara con su antifaz.
    c.drawCircle(const Offset(50, 70), 12, _fill(const Color(0xFFF5E6D3)));
    c.drawCircle(const Offset(50, 70), 12, _stroke(borde, 1.8));
    for (final x in const [44.0, 56.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 68), width: 8, height: 5),
        _fill(const Color(0xFF4A3524)),
      );
      c.drawCircle(Offset(x, 68), 1.6, _fill(Colors.white));
    }
    c.drawOval(
      Rect.fromCenter(center: const Offset(50, 74), width: 5, height: 3.4),
      _fill(const Color(0xFF292524)),
    );
    c.drawPath(
      Path()
        ..moveTo(46, 78)
        ..quadraticBezierTo(50, 81, 54, 78),
      _stroke(borde, 1.4),
    );
  }

  /// Morsa: grande, con bigotes y dos colmillos largos.
  void _morsa(Canvas c) {
    _sombraSuelo(c, 50, 87, 38, 6);
    const piel = Color(0xFFB07B5A);
    const borde = Color(0xFF4A2A18);
    final cuerpo = Path()
      ..moveTo(8, 82)
      ..quadraticBezierTo(10, 52, 40, 42)
      ..quadraticBezierTo(62, 30, 78, 40)
      ..quadraticBezierTo(90, 52, 84, 70)
      ..quadraticBezierTo(70, 86, 40, 86)
      ..close();
    c.drawPath(
      cuerpo,
      _grad(const Rect.fromLTWH(8, 30, 84, 56), const Color(0xFFC99877), piel),
    );
    c.drawPath(cuerpo, _stroke(borde));
    // Aleta delantera.
    final aleta = Path()
      ..moveTo(52, 74)
      ..quadraticBezierTo(48, 88, 62, 88)
      ..quadraticBezierTo(64, 80, 62, 74)
      ..close();
    c.drawPath(aleta, _fill(const Color(0xFF8C5A3C)));
    c.drawPath(aleta, _stroke(borde, 1.5));
    // Colmillos.
    for (final x in const [70.0, 78.0]) {
      final colmillo = Path()
        ..moveTo(x - 2.5, 58)
        ..lineTo(x - 1, 82)
        ..lineTo(x + 2.5, 58)
        ..close();
      c.drawPath(colmillo, _fill(const Color(0xFFFFFBEB)));
      c.drawPath(colmillo, _stroke(borde, 1.3));
    }
    // Hocico con bigotes.
    for (final x in const [70.0, 80.0]) {
      c.drawCircle(Offset(x, 54), 6.5, _fill(const Color(0xFFD7AE8E)));
      c.drawCircle(Offset(x, 54), 6.5, _stroke(borde, 1.4));
    }
    for (final (x, y) in const [
      (66.0, 53.0),
      (69.0, 56.0),
      (79.0, 53.0),
      (82.0, 56.0),
      (74.0, 55.0),
    ]) {
      c.drawCircle(Offset(x, y), .9, _fill(borde));
    }
    _ojo(c, 68, 44, 2.2);
    _ojo(c, 80, 44, 2.2);
  }

  /// Escarabajo del desierto de Namibia: cabeza abajo en la duna, recoge
  /// en el lomo las gotas de la niebla, que le resbalan hasta la boca.
  void _escarabajoNiebla(Canvas c) {
    // Duna.
    final duna = Path()
      ..moveTo(0, 86)
      ..quadraticBezierTo(50, 62, 100, 78)
      ..lineTo(100, 100)
      ..lineTo(0, 100)
      ..close();
    c.drawPath(duna, _fill(const Color(0xFFF2CC8F)));
    // Niebla.
    for (final (x, y) in const [(18.0, 16.0), (52.0, 10.0), (80.0, 20.0)]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 30, height: 9),
        _fill(const Color(0x88CBD5E1)),
      );
    }
    c.save();
    c.translate(52, 58);
    c.rotate(.5);
    const negro = Color(0xFF1C1917);
    // Patas largas para levantar el lomo.
    for (final x in const [-10.0, 0.0, 10.0]) {
      c.drawLine(Offset(x, 6), Offset(x - 6, 20), _stroke(negro, 2.2));
      c.drawLine(Offset(x, -6), Offset(x - 6, -18), _stroke(negro, 2.2));
    }
    const lomo = Rect.fromLTWH(-20, -12, 34, 24);
    c.drawOval(lomo, _grad(lomo, const Color(0xFF57534E), negro));
    c.drawLine(
      const Offset(-20, 0),
      const Offset(14, 0),
      _stroke(const Color(0xFF78716C), 1.2),
    );
    c.drawCircle(const Offset(19, 0), 6, _fill(negro));
    // Gotas en el lomo.
    for (final p in const [Offset(-12, -5), Offset(-4, 5), Offset(4, -6)]) {
      c.drawCircle(p, 2.6, _fill(const Color(0xFF7DD3FC)));
      c.drawCircle(p + const Offset(-.8, -.8), .8, _fill(Colors.white));
    }
    c.restore();
    // Una gota cayendo hacia la boca.
    c.drawCircle(const Offset(70, 74), 2.2, _fill(const Color(0xFF38BDF8)));
  }
}
