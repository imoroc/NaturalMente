part of '../dibujos_nuevos_juegos.dart';

class _PintorLaboratorioInteractivo extends CustomPainter {
  final ColoresNaturales colores;
  const _PintorLaboratorioInteractivo({
    required this.colores,
    required this.actividadId,
    required this.nivel,
    required this.retoId,
    required this.respuestaId,
    required this.modo,
  });

  final String actividadId;
  final String nivel;
  final String retoId;
  final String respuestaId;
  final int modo;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 220;
    final sy = size.height / 120;
    final s = math.min(sx, sy);
    canvas.save();
    canvas.translate(
      (size.width - 220 * s) / 2,
      (size.height - 120 * s) / 2,
    );
    canvas.scale(s, s);

    // 1. Muestra principal a la izquierda del lienzo (0..100, 10..110)
    canvas.save();
    canvas.translate(8, 10);
    const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
    canvas.restore();

    // Flecha conectora hacia la simulación derecha
    final lapizFlecha = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(108, 60), const Offset(124, 60), lapizFlecha);

    // 2. Resultado interactivo a la derecha (125..212, 12..108)
    final cajaDer = RRect.fromRectAndRadius(
      const Rect.fromLTWH(124, 12, 88, 96),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      cajaDer,
      Paint()
        ..color = (actividadId == 'grupos' && modo == 0 && nivel != 'dificil')
            ? const Color(0xFF0F172A)
            : colores.superficie(const Color(0xFFF1F5F9)),
    );

    canvas.save();
    canvas.translate(128, 20);
    canvas.scale(0.8, 0.8);

    Paint fill(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.fill;
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (actividadId == 'dieta') {
      if (nivel == 'facil') {
        if (modo == 0) {
          final idBoca = respuestaId == 'dieta-herbivoro'
              ? 'boca-herbivoro'
              : respuestaId == 'dieta-carnivoro'
                  ? 'boca-carnivoro'
                  : 'boca-omnivoro';
          const _PintorNuevoJuego()._dibujarIcono(canvas, idBoca);
        } else if (modo == 1) {
          final bandeja = RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 18, 80, 64),
            const Radius.circular(12),
          );
          canvas.drawRRect(bandeja, fill(const Color(0xFFFEFCE8)));
          canvas.drawRRect(bandeja, stroke(const Color(0xFFD97706), 2.0));
          if (respuestaId == 'dieta-herbivoro') {
            for (final (ox, oy, ang) in [(28.0, 50.0, -0.35), (48.0, 42.0, 0.25)]) {
              canvas.save();
              canvas.translate(ox, oy);
              canvas.rotate(ang);
              final h = Rect.fromCenter(center: Offset.zero, width: 26, height: 14);
              canvas.drawOval(h, fill(const Color(0xFF22C55E)));
              canvas.drawOval(h, stroke(const Color(0xFF14532D), 1.8));
              canvas.drawLine(const Offset(-10, 0), const Offset(10, 0), stroke(const Color(0xFFBBF7D0), 1.4));
              canvas.restore();
            }
            const bel = Rect.fromLTWH(56, 42, 18, 22);
            canvas.drawOval(bel, fill(const Color(0xFFB45309)));
            canvas.drawOval(bel, stroke(const Color(0xFF451A03), 1.8));
            canvas.drawArc(const Rect.fromLTWH(54, 36, 22, 14), math.pi, math.pi, true, fill(const Color(0xFF78350F)));
          } else if (respuestaId == 'dieta-carnivoro') {
            canvas.drawLine(const Offset(24, 52), const Offset(76, 52), stroke(const Color(0xFF475569), 10));
            canvas.drawLine(const Offset(24, 52), const Offset(76, 52), stroke(Colors.white, 6.5));
            for (final o in [const Offset(22, 48), const Offset(22, 56), const Offset(78, 48), const Offset(78, 56)]) {
              canvas.drawCircle(o, 5, fill(Colors.white));
              canvas.drawCircle(o, 5, stroke(const Color(0xFF475569), 1.5));
            }
            const corte = Rect.fromLTWH(32, 34, 36, 34);
            canvas.drawOval(corte, fill(const Color(0xFFEF4444)));
            canvas.drawOval(corte, stroke(const Color(0xFF7F1D1D), 2.0));
            canvas.drawCircle(const Offset(50, 51), 7, fill(const Color(0xFFFEE2E2)));
            canvas.drawCircle(const Offset(50, 51), 7, stroke(const Color(0xFF991B1B), 1.5));
          } else {
            for (final o in [const Offset(26, 42), const Offset(38, 38), const Offset(32, 48)]) {
              canvas.drawCircle(o, 6.5, fill(const Color(0xFFE11D48)));
              canvas.drawCircle(o, 6.5, stroke(const Color(0xFF881337), 1.5));
            }
            const raiz = Rect.fromLTWH(20, 58, 28, 12);
            canvas.drawOval(raiz, fill(const Color(0xFFD97706)));
            canvas.drawOval(raiz, stroke(const Color(0xFF78350F), 1.6));
            const pez = Rect.fromLTWH(48, 42, 32, 16);
            canvas.drawOval(pez, fill(const Color(0xFF38BDF8)));
            canvas.drawOval(pez, stroke(const Color(0xFF0C4A6E), 1.8));
          }
        } else {
          final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12));
          canvas.drawRRect(marco, fill(const Color(0xFFF8FAFC)));
          canvas.drawRRect(marco, stroke(const Color(0xFF64748B), 2.0));
          if (respuestaId == 'dieta-herbivoro') {
            for (double x = 26; x <= 62; x += 12) {
              final r1 = RRect.fromRectAndRadius(Rect.fromLTWH(x, 26, 11, 14), const Radius.circular(3));
              final r2 = RRect.fromRectAndRadius(Rect.fromLTWH(x, 60, 11, 14), const Radius.circular(3));
              canvas.drawRRect(r1, fill(const Color(0xFFFEFCE8)));
              canvas.drawRRect(r1, stroke(const Color(0xFF475569), 1.6));
              canvas.drawRRect(r2, fill(const Color(0xFFFEFCE8)));
              canvas.drawRRect(r2, stroke(const Color(0xFF475569), 1.6));
            }
            canvas.drawLine(const Offset(22, 50), const Offset(78, 50), stroke(const Color(0xFF16A34A), 3.5));
            canvas.drawCircle(const Offset(22, 50), 4, fill(const Color(0xFF16A34A)));
            canvas.drawCircle(const Offset(78, 50), 4, fill(const Color(0xFF16A34A)));
          } else if (respuestaId == 'dieta-carnivoro') {
            final tijSup = Path()..moveTo(28, 22)..lineTo(44, 56)..lineTo(58, 22)..close();
            final tijInf = Path()..moveTo(42, 78)..lineTo(56, 44)..lineTo(72, 78)..close();
            canvas.drawPath(tijSup, fill(Colors.white));
            canvas.drawPath(tijSup, stroke(const Color(0xFF334155), 2.0));
            canvas.drawPath(tijInf, fill(Colors.white));
            canvas.drawPath(tijInf, stroke(const Color(0xFF334155), 2.0));
            canvas.drawLine(const Offset(22, 26), const Offset(22, 74), stroke(const Color(0xFFE11D48), 3.5));
          } else {
            canvas.drawCircle(const Offset(50, 50), 22, stroke(const Color(0xFFD97706), 3.5));
            canvas.drawLine(const Offset(50, 22), const Offset(50, 78), stroke(const Color(0xFF0284C7), 3.0));
          }
        }
      } else if (nivel == 'medio') {
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12));
        if (modo == 0) {
          canvas.drawRRect(marco, fill(const Color(0xFFFEF3C7)));
          canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 2.0));
          if (respuestaId == 'adaptacion-desgarrar') {
            final gancho = Path()
              ..moveTo(24, 30)
              ..quadraticBezierTo(72, 24, 74, 68)
              ..quadraticBezierTo(52, 50, 24, 52)
              ..close();
            canvas.drawPath(gancho, fill(const Color(0xFFF59E0B)));
            canvas.drawPath(gancho, stroke(const Color(0xFF78350F), 2.2));
            canvas.drawLine(const Offset(68, 58), const Offset(78, 76), stroke(const Color(0xFFDC2626), 3.5));
          } else if (respuestaId == 'adaptacion-filtrar-pescar') {
            canvas.drawLine(const Offset(20, 44), const Offset(80, 44), stroke(const Color(0xFF78350F), 8));
            canvas.drawLine(const Offset(20, 44), const Offset(80, 44), stroke(const Color(0xFFF59E0B), 5));
            canvas.drawLine(const Offset(20, 56), const Offset(80, 52), stroke(const Color(0xFF78350F), 6));
            for (double x = 28; x <= 72; x += 8) {
              canvas.drawLine(Offset(x, 45), Offset(x, 53), stroke(const Color(0xFFFEF08A), 1.8));
            }
          } else {
            for (final x in [34.0, 52.0]) {
              final inc = RRect.fromRectAndRadius(Rect.fromLTWH(x, 20, 14, 30), const Radius.circular(3));
              canvas.drawRRect(inc, fill(const Color(0xFFFB923C)));
              canvas.drawRRect(inc, stroke(const Color(0xFF7C2D12), 2.0));
            }
            final tronco = RRect.fromRectAndRadius(const Rect.fromLTWH(20, 56, 60, 18), const Radius.circular(4));
            canvas.drawRRect(tronco, fill(const Color(0xFF78350F)));
            canvas.drawRRect(tronco, stroke(const Color(0xFF451A03), 2.0));
          }
        } else if (modo == 1) {
          // Simulación en charca: pesca/filtrado en el agua vs pico/dientes secos fuera del agua
          canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 2.0));
          canvas.drawRect(const Rect.fromLTWH(12, 54, 76, 28), fill(const Color(0xFFBAE6FD)));
          canvas.drawArc(const Rect.fromLTWH(14, 48, 72, 12), 0, math.pi, false, stroke(const Color(0xFF0284C7), 2.8));
          if (respuestaId == 'adaptacion-filtrar-pescar') {
            const pez = Rect.fromLTWH(34, 58, 30, 13);
            canvas.drawOval(pez, fill(const Color(0xFF0284C7)));
            canvas.drawOval(pez, stroke(const Color(0xFF0C4A6E), 1.8));
            canvas.drawLine(const Offset(50, 20), const Offset(50, 62), stroke(const Color(0xFFF59E0B), 5.0));
            canvas.drawCircle(const Offset(50, 62), 6, stroke(Colors.white, 2.0));
          } else {
            // El agua escurre sin lamelas filtradoras; los peces nadan al fondo
            const pezFondo = Rect.fromLTWH(42, 66, 24, 10);
            canvas.drawOval(pezFondo, fill(const Color(0xFF64748B)));
            for (final dx in [36.0, 50.0, 64.0]) {
              canvas.drawCircle(Offset(dx, 38), 3.2, fill(const Color(0xFF38BDF8)));
              canvas.drawLine(Offset(dx, 26), Offset(dx, 34), stroke(const Color(0xFF38BDF8), 2.0));
            }
          }
        } else {
          // Simulación con semilla blindada / madera dura
          canvas.drawRRect(marco, fill(const Color(0xFFDCFCE7)));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 2.0));
          const nuez = Rect.fromLTWH(32, 36, 36, 36);
          canvas.drawOval(nuez, fill(const Color(0xFF78350F)));
          canvas.drawOval(nuez, stroke(const Color(0xFF451A03), 2.2));
          if (respuestaId == 'adaptacion-triturar-roer') {
            // Incisivos abriendo la cáscara dura con grieta brillante
            canvas.drawRect(const Rect.fromLTWH(43, 18, 6, 16), fill(const Color(0xFFFB923C)));
            canvas.drawRect(const Rect.fromLTWH(51, 18, 6, 16), fill(const Color(0xFFFB923C)));
            canvas.drawLine(const Offset(50, 34), const Offset(44, 54), stroke(const Color(0xFFFEF08A), 3.8));
            canvas.drawLine(const Offset(44, 54), const Offset(54, 72), stroke(const Color(0xFFFEF08A), 3.8));
          } else {
            // La cáscara permanece intacta y cerrada (flechas rebotando en la superficie dura)
            canvas.drawOval(const Rect.fromLTWH(40, 42, 12, 7), fill(Colors.white.withValues(alpha: 0.25)));
            canvas.drawArc(const Rect.fromLTWH(26, 24, 48, 20), math.pi * 1.15, math.pi * 0.7, false, stroke(const Color(0xFF64748B), 2.5));
          }
        }
      } else {
        if (modo == 0) {
          final ext = RRect.fromRectAndRadius(const Rect.fromLTWH(12, 14, 76, 72), const Radius.circular(10));
          canvas.drawRRect(ext, fill(const Color(0xFFD6D3D1)));
          canvas.drawRRect(ext, stroke(const Color(0xFF57534E), 2.2));
          canvas.drawRect(const Rect.fromLTWH(18, 20, 64, 60), fill(const Color(0xFFA8A29E)));
          if (retoId == 'lobo-huella') {
            canvas.drawOval(const Rect.fromLTWH(36, 52, 28, 18), fill(const Color(0xFF292524)));
            for (final (dx, dy) in [(-16.0, 42.0), (-6.0, 36.0), (6.0, 36.0), (16.0, 42.0)]) {
              canvas.drawOval(Rect.fromCenter(center: Offset(50 + dx, dy), width: 8, height: 11), fill(const Color(0xFF292524)));
              canvas.drawCircle(Offset(50 + dx, dy - 8), 2.2, fill(const Color(0xFF0C0A09)));
            }
          } else if (retoId == 'lince-huella') {
            canvas.drawOval(const Rect.fromLTWH(34, 52, 32, 18), fill(const Color(0xFF44403C)));
            for (final (dx, dy) in [(-16.0, 42.0), (-6.0, 36.0), (6.0, 36.0), (16.0, 42.0)]) {
              canvas.drawCircle(Offset(50 + dx, dy), 5.2, fill(const Color(0xFF44403C)));
            }
          } else if (retoId == 'nutria-huella') {
            final fan = Path()..moveTo(50, 70)..lineTo(24, 36)..quadraticBezierTo(50, 28, 76, 36)..close();
            canvas.drawPath(fan, fill(const Color(0xFF57534E)));
            for (final dx in [-18.0, -9.0, 0.0, 9.0, 18.0]) {
              canvas.drawLine(const Offset(50, 68), Offset(50 + dx, 34), stroke(const Color(0xFF292524), 2.5));
            }
          } else if (retoId == 'cabra-montes') {
            canvas.drawOval(const Rect.fromLTWH(28, 28, 17, 42), fill(const Color(0xFF1C1917)));
            canvas.drawOval(const Rect.fromLTWH(55, 28, 17, 42), fill(const Color(0xFF1C1917)));
          } else {
            canvas.drawArc(const Rect.fromLTWH(26, 26, 48, 48), math.pi * 0.82, math.pi * 1.36, false, stroke(const Color(0xFF1C1917), 11));
          }
        } else if (modo == 1) {
          canvas.drawCircle(const Offset(50, 50), 36, fill(const Color(0xFFFFFBEB)));
          canvas.drawCircle(const Offset(50, 50), 36, stroke(const Color(0xFF0284C7), 3));
          if (retoId == 'lobo-huella') {
            const dedo = Rect.fromLTWH(22, 38, 36, 24);
            canvas.drawOval(dedo, fill(const Color(0xFF64748B)));
            canvas.drawOval(dedo, stroke(const Color(0xFF1E293B), 2.0));
            final garra = Path()..moveTo(54, 41)..quadraticBezierTo(74, 44, 78, 54)..quadraticBezierTo(64, 56, 54, 57)..close();
            canvas.drawPath(garra, fill(const Color(0xFF0F172A)));
          } else if (retoId == 'lince-huella') {
            const dedo = Rect.fromLTWH(24, 36, 48, 28);
            canvas.drawOval(dedo, fill(const Color(0xFFF59E0B)));
            canvas.drawOval(dedo, stroke(const Color(0xFF78350F), 2.0));
            canvas.drawOval(const Rect.fromLTWH(38, 44, 22, 12), stroke(const Color(0xFF78350F), 2.2));
          } else if (retoId == 'nutria-huella') {
            final memb = Path()..moveTo(28, 70)..lineTo(32, 28)..quadraticBezierTo(50, 42, 68, 28)..lineTo(72, 70)..close();
            canvas.drawPath(memb, fill(const Color(0xFF7DD3FC)));
            canvas.drawPath(memb, stroke(const Color(0xFF0284C7), 1.8));
            canvas.drawLine(const Offset(30, 68), const Offset(32, 28), stroke(const Color(0xFF78350F), 5.5));
            canvas.drawLine(const Offset(70, 68), const Offset(68, 28), stroke(const Color(0xFF78350F), 5.5));
          } else {
            final casco = RRect.fromRectAndRadius(const Rect.fromLTWH(28, 26, 44, 46), const Radius.circular(6));
            canvas.drawRRect(casco, fill(const Color(0xFF44403C)));
            canvas.drawRRect(casco, stroke(const Color(0xFF1C1917), 2.4));
          }
        } else {
          final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12));
          if (retoId == 'nutria-huella') {
            canvas.drawRRect(marco, fill(const Color(0xFFBAE6FD)));
            canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 2.0));
            canvas.drawArc(const Rect.fromLTWH(18, 36, 64, 18), 0, math.pi, false, stroke(const Color(0xFF0284C7), 3.5));
            canvas.drawArc(const Rect.fromLTWH(18, 56, 64, 18), 0, math.pi, false, stroke(const Color(0xFF0284C7), 3.5));
          } else if (retoId == 'cabra-montes' || retoId == 'caballo-galope') {
            canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
            canvas.drawRRect(marco, stroke(const Color(0xFF64748B), 2.0));
            final cumbre = Path()..moveTo(14, 80)..lineTo(46, 24)..lineTo(86, 80)..close();
            canvas.drawPath(cumbre, fill(const Color(0xFF94A3B8)));
            canvas.drawPath(cumbre, stroke(const Color(0xFF334155), 2.0));
          } else {
            canvas.drawRRect(marco, fill(const Color(0xFFFEF3C7)));
            canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 2.0));
            for (final (x, y) in [(26.0, 56.0), (50.0, 44.0), (74.0, 54.0)]) {
              canvas.drawCircle(Offset(x, y), 5.5, fill(const Color(0xFF78350F)));
            }
          }
        }
      }
    } else if (actividadId == 'grupos' && nivel == 'dificil') {
      _pintarTermometros(canvas, modo);
    } else if (actividadId == 'grupos') {
      final esVertebrado =
          respuestaId == 'grupo-vertebrado' || respuestaId.startsWith('vert-');
      if (modo == 0) {
        // Escáner de Rayos X específico para cada especie (sin tachones ni círculos vacíos)
        // Esquinas de visor radiográfico
        for (final (cx, cy, dx, dy) in [
          (12.0, 14.0, 10.0, 10.0),
          (88.0, 14.0, -10.0, 10.0),
          (12.0, 86.0, 10.0, -10.0),
          (88.0, 86.0, -10.0, -10.0),
        ]) {
          canvas.drawLine(Offset(cx, cy), Offset(cx + dx, cy), stroke(const Color(0xFF38BDF8), 2.0));
          canvas.drawLine(Offset(cx, cy), Offset(cx, cy + dy), stroke(const Color(0xFF38BDF8), 2.0));
        }
        if (retoId == 'caballito-mar') {
          // Radiografía de caballito de mar: columna vertebral curvada en S y anillos óseos
          final sil = Path()
            ..moveTo(52, 18)
            ..quadraticBezierTo(34, 42, 52, 64)
            ..quadraticBezierTo(58, 78, 42, 82);
          canvas.drawPath(sil, stroke(const Color(0xFF0284C7).withValues(alpha: 0.35), 14.0));
          canvas.drawPath(sil, stroke(const Color(0xFF38BDF8), 3.2));
          for (final y in [30.0, 38.0, 46.0, 54.0, 62.0]) {
            canvas.drawLine(Offset(38, y), Offset(54, y), stroke(const Color(0xFFBAE6FD), 2.0));
            canvas.drawCircle(Offset(46, y), 2.2, fill(Colors.white));
          }
          canvas.drawCircle(const Offset(54, 20), 6.5, fill(const Color(0xFFE0F2FE)));
          canvas.drawRect(const Rect.fromLTWH(58, 18, 12, 4), fill(const Color(0xFFE0F2FE)));
        } else if (retoId == 'sardina-banco' || retoId == 'atun-oceano') {
          // Radiografía de pez: silueta fusiforme, espina dorsal central, espinas en V y cráneo
          canvas.drawOval(const Rect.fromLTWH(18, 32, 64, 36), fill(const Color(0xFF0284C7).withValues(alpha: 0.25)));
          canvas.drawLine(const Offset(16, 50), const Offset(72, 50), stroke(const Color(0xFF38BDF8), 3.6));
          for (double x = 26; x <= 62; x += 9) {
            canvas.drawLine(Offset(x, 50), Offset(x - 5, 36), stroke(const Color(0xFFBAE6FD), 2.0));
            canvas.drawLine(Offset(x, 50), Offset(x - 5, 64), stroke(const Color(0xFFBAE6FD), 2.0));
            canvas.drawCircle(Offset(x, 50), 2.2, fill(Colors.white));
          }
          canvas.drawOval(const Rect.fromLTWH(64, 40, 16, 20), fill(const Color(0xFFE0F2FE)));
          canvas.drawCircle(const Offset(74, 47), 2.5, fill(const Color(0xFF0F172A)));
        } else if (retoId == 'murcielago-cueva') {
          // Radiografía de murciélago: cráneo, caja torácica y los 5 huesos largos de los dedos en las alas
          canvas.drawOval(const Rect.fromLTWH(38, 36, 24, 32), fill(const Color(0xFF0284C7).withValues(alpha: 0.28)));
          canvas.drawLine(const Offset(50, 32), const Offset(50, 70), stroke(const Color(0xFF38BDF8), 3.2));
          for (final y in [42.0, 49.0, 56.0]) {
            canvas.drawOval(Rect.fromCenter(center: Offset(50, y), width: 16, height: 5), stroke(const Color(0xFFBAE6FD), 1.8));
          }
          for (final sign in [-1.0, 1.0]) {
            canvas.drawLine(Offset(50 + sign * 8, 42), Offset(50 + sign * 24, 28), stroke(Colors.white, 2.5));
            for (final (dx, dy) in [(38.0, 34.0), (36.0, 48.0), (28.0, 60.0)]) {
              canvas.drawLine(Offset(50 + sign * 24, 28), Offset(50 + sign * dx, dy), stroke(const Color(0xFFBAE6FD), 1.8));
            }
          }
          canvas.drawCircle(const Offset(50, 28), 6.5, fill(const Color(0xFFE0F2FE)));
        } else if (esVertebrado) {
          // Radiografía de vertebrado tetrápodo / ave: cráneo, columna vertebral, costillas y huesos de las extremidades
          canvas.drawOval(const Rect.fromLTWH(20, 34, 48, 28), fill(const Color(0xFF0284C7).withValues(alpha: 0.25)));
          canvas.drawLine(const Offset(16, 46), const Offset(68, 36), stroke(const Color(0xFF38BDF8), 3.8));
          for (double x = 26; x <= 56; x += 9.5) {
            canvas.drawOval(Rect.fromCenter(center: Offset(x, 46), width: 5.5, height: 22), stroke(const Color(0xFFBAE6FD), 2.0));
            canvas.drawCircle(Offset(x, 44), 2.3, fill(Colors.white));
          }
          canvas.drawLine(const Offset(26, 54), const Offset(24, 78), stroke(Colors.white, 2.8));
          canvas.drawLine(const Offset(56, 52), const Offset(58, 78), stroke(Colors.white, 2.8));
          canvas.drawOval(const Rect.fromLTWH(62, 26, 18, 16), fill(const Color(0xFFE0F2FE)));
          canvas.drawCircle(const Offset(73, 32), 2.4, fill(const Color(0xFF0F172A)));
        } else if (retoId == 'caracol-huerta') {
          // Radiografía de caracol: concha calcárea espiral brillante por fuera, pie blando translúcido sin un solo hueso dentro
          canvas.drawOval(const Rect.fromLTWH(16, 62, 68, 14), fill(const Color(0xFF38BDF8).withValues(alpha: 0.28)));
          canvas.drawCircle(const Offset(44, 44), 20, stroke(const Color(0xFFBAE6FD), 3.2));
          canvas.drawCircle(const Offset(44, 44), 12, stroke(const Color(0xFF38BDF8), 2.4));
          canvas.drawCircle(const Offset(44, 44), 5, stroke(const Color(0xFF38BDF8), 2.0));
        } else if (retoId == 'pulpo-roca') {
          // Radiografía de pulpo: silueta translúcida de manto blando y tentáculos sin ningún hueso interno
          canvas.drawOval(const Rect.fromLTWH(32, 20, 36, 32), fill(const Color(0xFF38BDF8).withValues(alpha: 0.25)));
          canvas.drawOval(const Rect.fromLTWH(32, 20, 36, 32), stroke(const Color(0xFF38BDF8), 2.2));
          for (final dx in [-22.0, -10.0, 2.0, 14.0, 24.0]) {
            final t = Path()..moveTo(50 + dx * 0.5, 50)..quadraticBezierTo(50 + dx, 66, 50 + dx * 0.8, 80);
            canvas.drawPath(t, stroke(const Color(0xFF38BDF8).withValues(alpha: 0.55), 4.0));
          }
        } else if (retoId == 'medusa-costa') {
          // Radiografía de medusa: campana gelatinosa transparente de agua sin esqueleto
          final camp = Path()
            ..moveTo(22, 48)
            ..quadraticBezierTo(22, 20, 50, 20)
            ..quadraticBezierTo(78, 20, 78, 48)
            ..close();
          canvas.drawPath(camp, fill(const Color(0xFF38BDF8).withValues(alpha: 0.22)));
          canvas.drawPath(camp, stroke(const Color(0xFF7DD3FC), 2.2));
          for (final x in [32.0, 44.0, 56.0, 68.0]) {
            canvas.drawLine(Offset(x, 48), Offset(x - 3, 78), stroke(const Color(0xFF38BDF8).withValues(alpha: 0.5), 2.4));
          }
        } else if (retoId == 'lombriz-humeda') {
          // Radiografía de lombriz: tubo blando segmentado en anillos hidrostáticos sin columna ni huesos
          final lom = Path()
            ..moveTo(20, 68)
            ..cubicTo(24, 34, 52, 64, 62, 34)
            ..quadraticBezierTo(70, 22, 80, 30);
          canvas.drawPath(lom, stroke(const Color(0xFF38BDF8).withValues(alpha: 0.35), 14.0));
          canvas.drawPath(lom, stroke(const Color(0xFF7DD3FC), 2.0));
        } else {
          // Radiografía de artrópodo (escarabajo, cangrejo, abeja, araña): coraza exterior de quitina brillante y hueco interior sin huesos
          canvas.drawOval(const Rect.fromLTWH(28, 26, 44, 48), fill(const Color(0xFF38BDF8).withValues(alpha: 0.18)));
          canvas.drawOval(const Rect.fromLTWH(28, 26, 44, 48), stroke(const Color(0xFFBAE6FD), 3.0));
          canvas.drawLine(const Offset(30, 42), const Offset(70, 42), stroke(const Color(0xFF38BDF8), 2.0));
          canvas.drawLine(const Offset(30, 56), const Offset(70, 56), stroke(const Color(0xFF38BDF8), 2.0));
          for (final sign in [-1.0, 1.0]) {
            for (final y in [38.0, 50.0, 62.0]) {
              canvas.drawLine(Offset(50 + sign * 22, y), Offset(50 + sign * 36, y - 5), stroke(const Color(0xFF7DD3FC), 2.4));
              canvas.drawLine(Offset(50 + sign * 36, y - 5), Offset(50 + sign * 40, y + 7), stroke(const Color(0xFF7DD3FC), 2.4));
            }
          }
        }
      } else if (modo == 1) {
        // Lupa de piel / coraza / concha
        canvas.drawCircle(const Offset(50, 50), 38, fill(Colors.white));
        canvas.drawCircle(const Offset(50, 50), 38, stroke(const Color(0xFFD97706), 3.2));
        if (respuestaId.contains('mamifero') || retoId == 'caballo-prado' || retoId == 'murcielago-cueva') {
          canvas.drawArc(const Rect.fromLTWH(20, 54, 60, 24), 0, math.pi, true, fill(const Color(0xFFFDE68A)));
          for (double x = 26; x <= 74; x += 8) {
            canvas.drawLine(Offset(x, 68), Offset(x + 6, 26), stroke(const Color(0xFF78350F), 3.2));
          }
        } else if (respuestaId == 'vert-ave' || retoId == 'ciguena-nido' || retoId == 'gorrion-rama') {
          canvas.drawLine(const Offset(24, 72), const Offset(76, 28), stroke(const Color(0xFF0369A1), 4));
          for (double t = 0.2; t <= 0.8; t += 0.15) {
            final px = 24 + 52 * t;
            final py = 72 - 44 * t;
            canvas.drawLine(Offset(px, py), Offset(px - 12, py - 8), stroke(const Color(0xFF38BDF8), 2.4));
            canvas.drawLine(Offset(px, py), Offset(px + 8, py + 12), stroke(const Color(0xFF38BDF8), 2.4));
          }
        } else if (respuestaId.contains('pez') ||
            retoId == 'sardina-banco' ||
            retoId == 'atun-oceano' ||
            retoId == 'caballito-mar' ||
            retoId == 'lagartija-sol' ||
            retoId == 'lagartija-muro') {
          for (final y in [36.0, 52.0, 68.0]) {
            for (final x in [32.0, 50.0, 68.0]) {
              final esc = Rect.fromCenter(center: Offset(x, y), width: 18, height: 16);
              canvas.drawArc(esc, 0, math.pi, true, fill(const Color(0xFF86EFAC)));
              canvas.drawArc(esc, 0, math.pi, false, stroke(const Color(0xFF14532D), 2.2));
            }
          }
        } else if (respuestaId.contains('anfibio') || retoId == 'triton-charca' || retoId == 'salamandra-musgo') {
          canvas.drawCircle(const Offset(50, 50), 28, fill(const Color(0xFF334155)));
          canvas.drawCircle(const Offset(42, 46), 7, fill(const Color(0xFFFACC15)));
          canvas.drawCircle(const Offset(60, 56), 6, fill(const Color(0xFFFACC15)));
          for (final o in [const Offset(36, 38), const Offset(56, 38), const Offset(48, 62)]) {
            canvas.drawCircle(o, 5.0, fill(const Color(0xFF38BDF8)));
            canvas.drawCircle(o.translate(-1.5, -1.5), 1.6, fill(Colors.white));
          }
        } else if (respuestaId == 'inv-artropodo' ||
            retoId == 'cangrejo-rio' ||
            retoId == 'escarabajo-corteza' ||
            retoId == 'abeja-colmena' ||
            retoId == 'arana-tela') {
          final p1 = RRect.fromRectAndRadius(const Rect.fromLTWH(20, 34, 27, 32), const Radius.circular(5));
          final p2 = RRect.fromRectAndRadius(const Rect.fromLTWH(53, 34, 27, 32), const Radius.circular(5));
          canvas.drawRRect(p1, fill(const Color(0xFFEA580C)));
          canvas.drawRRect(p1, stroke(const Color(0xFF7C2D12), 2.0));
          canvas.drawRRect(p2, fill(const Color(0xFFD97706)));
          canvas.drawRRect(p2, stroke(const Color(0xFF7C2D12), 2.0));
          canvas.drawCircle(const Offset(50, 50), 5.5, fill(const Color(0xFFFACC15)));
          canvas.drawCircle(const Offset(50, 50), 5.5, stroke(const Color(0xFF78350F), 1.8));
        } else if (respuestaId == 'inv-molusco' || retoId == 'pulpo-roca' || retoId == 'caracol-huerta') {
          if (retoId == 'pulpo-roca') {
            final tent = Path()..moveTo(22, 66)..quadraticBezierTo(50, 26, 78, 42);
            canvas.drawPath(tent, stroke(const Color(0xFFDB2777), 14.0));
            for (final (vx, vy) in [(34.0, 54.0), (48.0, 44.0), (64.0, 42.0)]) {
              canvas.drawCircle(Offset(vx, vy), 4.5, fill(const Color(0xFFFBCFE8)));
              canvas.drawCircle(Offset(vx, vy), 4.5, stroke(const Color(0xFF831843), 1.6));
            }
          } else {
            canvas.drawCircle(const Offset(50, 50), 24, fill(const Color(0xFFFDE68A)));
            canvas.drawCircle(const Offset(50, 50), 24, stroke(const Color(0xFF92400E), 3.0));
            canvas.drawCircle(const Offset(50, 50), 14, stroke(const Color(0xFFB45309), 2.5));
            canvas.drawCircle(const Offset(50, 50), 6, stroke(const Color(0xFF78350F), 2.2));
          }
        } else {
          for (double y = 32; y <= 68; y += 12) {
            final seg = RRect.fromRectAndRadius(Rect.fromLTWH(24, y - 5, 52, 10), const Radius.circular(5));
            canvas.drawRRect(seg, fill(const Color(0xFFFDA4AF)));
            canvas.drawRRect(seg, stroke(const Color(0xFF9F1239), 1.8));
          }
        }
      } else {
        // Modo 2: Contar patas, alas, aletas o tentáculos según la anatomía real del animal
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12));
        canvas.drawRRect(marco, fill(const Color(0xFFF5F3FF)));
        canvas.drawRRect(marco, stroke(const Color(0xFF7C3AED), 2.0));
        if (retoId == 'abeja-colmena' || retoId == 'escarabajo-corteza') {
          // Insecto: 6 patas articuladas (3 pares) + 2 antenas + alas
          canvas.drawOval(const Rect.fromLTWH(38, 30, 24, 42), fill(const Color(0xFFF59E0B)));
          canvas.drawOval(const Rect.fromLTWH(38, 30, 24, 42), stroke(const Color(0xFF78350F), 2.0));
          for (final sign in [-1.0, 1.0]) {
            for (final y in [38.0, 50.0, 62.0]) {
              canvas.drawLine(Offset(50 + sign * 12, y), Offset(50 + sign * 30, y - 4), stroke(const Color(0xFF1E293B), 3.0));
              canvas.drawCircle(Offset(50 + sign * 30, y - 4), 3.2, fill(const Color(0xFF7C3AED)));
            }
          }
        } else if (retoId == 'arana-tela') {
          // Arácnido: 8 patas articuladas (4 pares), 0 alas y 0 antenas
          canvas.drawCircle(const Offset(50, 52), 13, fill(const Color(0xFF475569)));
          for (final sign in [-1.0, 1.0]) {
            for (final y in [32.0, 44.0, 56.0, 68.0]) {
              canvas.drawLine(Offset(50 + sign * 10, 50), Offset(50 + sign * 32, y), stroke(const Color(0xFF1E293B), 2.8));
              canvas.drawCircle(Offset(50 + sign * 32, y), 3.0, fill(const Color(0xFF7C3AED)));
            }
          }
        } else if (retoId == 'cangrejo-rio') {
          // Crustáceo: 10 patas (2 pinzas + 8 marchadoras)
          canvas.drawOval(const Rect.fromLTWH(32, 38, 36, 28), fill(const Color(0xFFEF4444)));
          for (final sign in [-1.0, 1.0]) {
            canvas.drawCircle(Offset(50 + sign * 24, 28), 6, fill(const Color(0xFFDC2626)));
            for (final y in [42.0, 50.0, 58.0, 66.0]) {
              canvas.drawLine(Offset(50 + sign * 16, y), Offset(50 + sign * 32, y + 4), stroke(const Color(0xFF991B1B), 2.6));
            }
          }
        } else if (retoId == 'caracol-huerta') {
          // Gasterópodo: 1 único pie musculoso ventral (0 patas)
          final pieU = Path()..moveTo(18, 62)..quadraticBezierTo(50, 50, 82, 62)..quadraticBezierTo(50, 72, 18, 62)..close();
          canvas.drawPath(pieU, fill(const Color(0xFF84CC16)));
          canvas.drawPath(pieU, stroke(const Color(0xFF365314), 2.2));
          canvas.drawLine(const Offset(24, 74), const Offset(76, 74), stroke(const Color(0xFF38BDF8), 3.0));
        } else if (retoId == 'pulpo-roca' || retoId == 'medusa-costa') {
          // Tentáculos flexibles con ventosas o células urticantes (0 patas articuladas)
          for (final x in [26.0, 38.0, 50.0, 62.0, 74.0]) {
            final t = Path()..moveTo(x, 26)..quadraticBezierTo(x - 6, 50, x + 5, 74);
            canvas.drawPath(t, stroke(const Color(0xFFDB2777), 3.5));
          }
        } else if (retoId == 'lombriz-humeda') {
          // Anélido: anillos musculares con diminutas quetas laterales (0 patas)
          for (final y in [32.0, 46.0, 60.0]) {
            final seg = RRect.fromRectAndRadius(Rect.fromLTWH(28, y, 44, 10), const Radius.circular(5));
            canvas.drawRRect(seg, fill(const Color(0xFFFB7185)));
            canvas.drawRRect(seg, stroke(const Color(0xFF881337), 1.8));
            canvas.drawLine(Offset(22, y + 5), Offset(28, y + 5), stroke(const Color(0xFF881337), 2.2));
            canvas.drawLine(Offset(72, y + 5), Offset(78, y + 5), stroke(const Color(0xFF881337), 2.2));
          }
        } else if (respuestaId == 'vert-pez' || retoId == 'sardina-banco' || retoId == 'atun-oceano' || retoId == 'caballito-mar') {
          // Peces: aletas natatorias con radios (0 patas)
          final aleta = Path()..moveTo(26, 66)..quadraticBezierTo(34, 26, 74, 34)..quadraticBezierTo(62, 62, 26, 66)..close();
          canvas.drawPath(aleta, fill(const Color(0xFF38BDF8)));
          canvas.drawPath(aleta, stroke(const Color(0xFF0369A1), 2.2));
          for (final (x2, y2) in [(48.0, 34.0), (60.0, 40.0), (64.0, 50.0)]) {
            canvas.drawLine(const Offset(30, 62), Offset(x2, y2), stroke(const Color(0xFFE0F2FE), 2.0));
          }
        } else if (retoId == 'ciguena-nido' || retoId == 'gorrion-rama' || retoId == 'murcielago-cueva') {
          // Aves y murciélago: 2 alas + 2 patas
          for (final sign in [-1.0, 1.0]) {
            final ala = Path()
              ..moveTo(50 + sign * 8, 42)
              ..quadraticBezierTo(50 + sign * 36, 22, 50 + sign * 34, 52)
              ..close();
            canvas.drawPath(ala, fill(retoId == 'murcielago-cueva' ? const Color(0xFF475569) : const Color(0xFF38BDF8)));
            canvas.drawPath(ala, stroke(const Color(0xFF1E293B), 2.0));
            canvas.drawLine(Offset(50 + sign * 6, 54), Offset(50 + sign * 8, 76), stroke(const Color(0xFFD97706), 3.0));
          }
        } else {
          // Tetrápodos (caballo, lagartija, tritón, salamandra): 4 patas marchadoras
          canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 34, 52, 18), const Radius.circular(9)), fill(const Color(0xFF64748B)));
          for (final x in [30.0, 42.0, 58.0, 70.0]) {
            canvas.drawLine(Offset(x, 50), Offset(x, 74), stroke(const Color(0xFF334155), 4.0));
            canvas.drawCircle(Offset(x, 74), 3.2, fill(const Color(0xFF7C3AED)));
          }
        }
      }
    } else if (actividadId == 'polinizacion') {
      if (nivel == 'facil') {
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(12));
        if (modo == 0) {
          // Mapa anatómico completo de la flor en corte natural con lupa marcando exactamente dónde se sitúa la pieza
          canvas.drawRRect(marco, fill(const Color(0xFFF8FAFC)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
          // Pedúnculo y receptáculo
          canvas.drawLine(const Offset(50, 70), const Offset(50, 86), stroke(const Color(0xFF15803D), 5.0));
          // Pétalos laterales abiertos en abanico (corola)
          final petIzq = Path()
            ..moveTo(42, 66)
            ..cubicTo(12, 60, 10, 26, 32, 22)
            ..cubicTo(42, 24, 44, 48, 44, 62)
            ..close();
          final petDer = Path()
            ..moveTo(58, 66)
            ..cubicTo(88, 60, 90, 26, 68, 22)
            ..cubicTo(58, 24, 56, 48, 56, 62)
            ..close();
          canvas.drawPath(petIzq, fill(const Color(0xFFFBCFE8)));
          canvas.drawPath(petDer, fill(const Color(0xFFFBCFE8)));
          canvas.drawPath(petIzq, stroke(const Color(0xFFDB2777), 1.8));
          canvas.drawPath(petDer, stroke(const Color(0xFFDB2777), 1.8));
          // Sépalos verdes en la base exterior (cáliz)
          final sepI = Path()
            ..moveTo(46, 68)
            ..quadraticBezierTo(24, 72, 18, 56)
            ..quadraticBezierTo(32, 60, 44, 64)
            ..close();
          final sepD = Path()
            ..moveTo(54, 68)
            ..quadraticBezierTo(76, 72, 82, 56)
            ..quadraticBezierTo(68, 60, 56, 64)
            ..close();
          canvas.drawPath(sepI, fill(const Color(0xFF22C55E)));
          canvas.drawPath(sepD, fill(const Color(0xFF22C55E)));
          canvas.drawPath(sepI, stroke(const Color(0xFF14532D), 1.6));
          canvas.drawPath(sepD, stroke(const Color(0xFF14532D), 1.6));
          // Filamentos y anteras en anillo intermedio
          for (final (bx, tx, ty) in [(43.0, 35.0, 30.0), (57.0, 65.0, 30.0)]) {
            canvas.drawLine(Offset(bx, 64), Offset(tx, ty), stroke(const Color(0xFF65A30D), 2.6));
            canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: 9, height: 6), fill(const Color(0xFFF59E0B)));
            canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: 9, height: 6), stroke(const Color(0xFF92400E), 1.4));
          }
          // Órgano central (cámara basal con óvulos, cuello y entrada superior)
          final organoCentral = Path()
            ..moveTo(46, 26)
            ..lineTo(46, 46)
            ..cubicTo(36, 52, 36, 68, 50, 70)
            ..cubicTo(64, 68, 64, 52, 54, 46)
            ..lineTo(54, 26)
            ..close();
          canvas.drawPath(organoCentral, fill(const Color(0xFF86EFAC)));
          canvas.drawPath(organoCentral, stroke(const Color(0xFF15803D), 1.8));
          canvas.drawOval(const Rect.fromLTWH(43, 22, 14, 6), fill(const Color(0xFF4ADE80)));
          canvas.drawOval(const Rect.fromLTWH(43, 22, 14, 6), stroke(const Color(0xFF15803D), 1.5));
          canvas.drawCircle(const Offset(47, 58), 2.5, fill(const Color(0xFFFEF9C3)));
          canvas.drawCircle(const Offset(53, 58), 2.5, fill(const Color(0xFFFEF9C3)));

          // Marcador circular azul de enfoque + flecha señalando la pieza exacta que se está investigando
          final foco = switch (retoId) {
            'sepalo-verde' => const Offset(27, 63),
            'petalo-color' => const Offset(24, 38),
            'antena-polen' => const Offset(38, 45),
            'saco-polinico' => const Offset(65, 29),
            'estigma-cuello' => const Offset(50, 27),
            _ => const Offset(50, 58),
          };
          canvas.drawCircle(foco, 12, fill(const Color(0xFF38BDF8).withValues(alpha: 0.28)));
          canvas.drawCircle(foco, 12, stroke(const Color(0xFF0284C7), 2.6));
          canvas.drawLine(
            Offset(foco.dx + (foco.dx < 50 ? -16 : 16), foco.dy - 10),
            Offset(foco.dx + (foco.dx < 50 ? -8 : 8), foco.dy - 4),
            stroke(const Color(0xFF0284C7), 2.5),
          );
        } else if (modo == 1) {
          // Simulación interactiva de qué hace esa pieza concreta con el capullo y la visita de la abeja
          canvas.drawRRect(marco, fill(const Color(0xFFFFFBEB)));
          canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 1.8));
          if (retoId == 'sepalo-verde') {
            // Izquierda: capullo cerrado protegido de la lluvia por los sépalos; Derecha: sépalos abiertos sosteniendo la flor
            for (final (gx, gy) in [(22.0, 20.0), (34.0, 18.0), (28.0, 28.0)]) {
              canvas.drawLine(Offset(gx, gy), Offset(gx - 3, gy + 7), stroke(const Color(0xFF0284C7), 2.0));
            }
            canvas.drawLine(const Offset(28, 62), const Offset(28, 80), stroke(const Color(0xFF15803D), 4.0));
            canvas.drawOval(const Rect.fromLTWH(18, 36, 20, 28), fill(const Color(0xFF16A34A)));
            canvas.drawOval(const Rect.fromLTWH(18, 36, 20, 28), stroke(const Color(0xFF14532D), 2.0));
            // Flecha hacia la flor abierta apoyada sobre la copa verde de sépalos
            canvas.drawLine(const Offset(42, 52), const Offset(54, 52), stroke(const Color(0xFFD97706), 2.5));
            canvas.drawLine(const Offset(68, 62), const Offset(68, 80), stroke(const Color(0xFF15803D), 4.0));
            canvas.drawCircle(const Offset(60, 46), 10, fill(const Color(0xFFF43F5E)));
            canvas.drawCircle(const Offset(76, 46), 10, fill(const Color(0xFFF43F5E)));
            canvas.drawArc(const Rect.fromLTWH(52, 50, 32, 18), 0, math.pi, true, fill(const Color(0xFF16A34A)));
            canvas.drawArc(const Rect.fromLTWH(52, 50, 32, 18), 0, math.pi, true, stroke(const Color(0xFF14532D), 2.0));
          } else if (retoId == 'petalo-color') {
            // Pétalo desplegado como pista de aterrizaje con líneas guía y ondas de aroma atrayendo a la abeja
            final pista = Path()
              ..moveTo(16, 74)
              ..cubicTo(14, 42, 46, 36, 56, 56)
              ..cubicTo(48, 76, 24, 80, 16, 74)
              ..close();
            canvas.drawPath(pista, fill(const Color(0xFFF43F5E)));
            canvas.drawPath(pista, stroke(const Color(0xFF9F1239), 2.2));
            for (final dy in [-6.0, 0.0, 6.0]) {
              canvas.drawLine(Offset(22, 66 + dy * 0.5), Offset(48, 56 + dy), stroke(const Color(0xFFFEF08A), 2.0));
            }
            // Abeja volando guiada por el aroma hacia el pétalo
            canvas.drawArc(const Rect.fromLTWH(44, 24, 18, 12), math.pi, math.pi, false, stroke(const Color(0xFFF472B6), 2.0));
            canvas.drawOval(const Rect.fromLTWH(58, 22, 22, 14), fill(const Color(0xFFFACC15)));
            canvas.drawOval(const Rect.fromLTWH(58, 22, 22, 14), stroke(const Color(0xFF1E293B), 1.8));
            canvas.drawLine(const Offset(66, 22), const Offset(66, 36), stroke(const Color(0xFF1E293B), 2.5));
            canvas.drawLine(const Offset(72, 22), const Offset(72, 36), stroke(const Color(0xFF1E293B), 2.5));
            canvas.drawOval(const Rect.fromLTWH(64, 13, 12, 10), fill(Colors.white.withValues(alpha: 0.85)));
          } else if (retoId == 'antena-polen' || retoId == 'saco-polinico') {
            // Los filamentos se doblan cuando entra la abeja y las bolsitas espolvorean polen sobre su lomo
            for (final bx in [26.0, 38.0]) {
              final fil = Path()
                ..moveTo(bx, 80)
                ..quadraticBezierTo(bx + 4, 42, bx + 20, 36);
              canvas.drawPath(fil, stroke(const Color(0xFF65A30D), 3.5));
              canvas.drawOval(Rect.fromCenter(center: Offset(bx + 22, 36), width: 12, height: 8), fill(const Color(0xFFF59E0B)));
              canvas.drawOval(Rect.fromCenter(center: Offset(bx + 22, 36), width: 12, height: 8), stroke(const Color(0xFF92400E), 1.6));
            }
            // Abeja debajo recibiendo la lluvia de granos de polen dorados
            canvas.drawOval(const Rect.fromLTWH(44, 52, 28, 18), fill(const Color(0xFFFACC15)));
            canvas.drawOval(const Rect.fromLTWH(44, 52, 28, 18), stroke(const Color(0xFF1E293B), 2.0));
            canvas.drawLine(const Offset(54, 52), const Offset(54, 70), stroke(const Color(0xFF1E293B), 3.0));
            canvas.drawLine(const Offset(62, 52), const Offset(62, 70), stroke(const Color(0xFF1E293B), 3.0));
            canvas.drawOval(const Rect.fromLTWH(52, 42, 14, 12), fill(Colors.white.withValues(alpha: 0.85)));
            for (final (px, py) in [(48.0, 44.0), (58.0, 42.0), (66.0, 46.0), (52.0, 50.0), (62.0, 50.0)]) {
              canvas.drawCircle(Offset(px, py), 3.0, fill(const Color(0xFFF59E0B)));
            }
          } else {
            // La abeja roza la punta pegajosa del cuello central y el tubo polínico baja hasta los óvulos de la cámara
            final cuello = Path()
              ..moveTo(45, 30)
              ..lineTo(45, 50)
              ..cubicTo(32, 56, 32, 78, 50, 80)
              ..cubicTo(68, 78, 68, 56, 55, 50)
              ..lineTo(55, 30)
              ..close();
            canvas.drawPath(cuello, fill(const Color(0xFF86EFAC)));
            canvas.drawPath(cuello, stroke(const Color(0xFF15803D), 2.2));
            canvas.drawOval(const Rect.fromLTWH(38, 24, 24, 9), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(38, 24, 24, 9), stroke(const Color(0xFF14532D), 2.0));
            // Granos de polen en la entrada y tubo dorado bajando hasta los óvulos
            canvas.drawCircle(const Offset(46, 26), 3.2, fill(const Color(0xFFFACC15)));
            canvas.drawCircle(const Offset(54, 26), 3.2, fill(const Color(0xFFFACC15)));
            canvas.drawLine(const Offset(50, 27), const Offset(50, 66), stroke(const Color(0xFFF59E0B), 2.8));
            canvas.drawCircle(const Offset(45, 66), 4.0, fill(const Color(0xFFFEF08A)));
            canvas.drawCircle(const Offset(55, 66), 4.0, fill(const Color(0xFFFEF08A)));
            canvas.drawCircle(const Offset(45, 66), 4.0, stroke(const Color(0xFFD97706), 1.5));
            canvas.drawCircle(const Offset(55, 66), 4.0, stroke(const Color(0xFFD97706), 1.5));
          }
        } else {
          // Modo 2: ¿Qué ocurre con esta pieza cuando la flor se transforma en fruto?
          canvas.drawRRect(marco, fill(const Color(0xFFF0FDF4)));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 1.8));
          if (retoId == 'sepalo-verde') {
            // Fruto maduro mostrando cómo los sépalos verdes permanecen arriba formando la estrellita del rabillo
            canvas.drawCircle(const Offset(50, 56), 22, fill(const Color(0xFFEF4444)));
            canvas.drawCircle(const Offset(50, 56), 22, stroke(const Color(0xFF991B1B), 2.2));
            canvas.drawLine(const Offset(50, 20), const Offset(50, 34), stroke(const Color(0xFF15803D), 4.0));
            for (final dx in [-16.0, -7.0, 0.0, 7.0, 16.0]) {
              canvas.drawLine(const Offset(50, 32), Offset(50 + dx, 40), stroke(const Color(0xFF16A34A), 3.8));
            }
            // Círculo resaltando el cáliz persistente sobre el fruto
            canvas.drawOval(const Rect.fromLTWH(28, 22, 44, 24), stroke(const Color(0xFF0284C7), 2.2));
          } else if (retoId == 'petalo-color') {
            // Los pétalos coloreados se desprenden y caen al suelo cuando el centro empieza a engordar
            canvas.drawLine(const Offset(50, 56), const Offset(50, 82), stroke(const Color(0xFF15803D), 4.5));
            canvas.drawOval(const Rect.fromLTWH(40, 38, 20, 22), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(40, 38, 20, 22), stroke(const Color(0xFF15803D), 2.0));
            for (final (px, py, ang) in [(24.0, 48.0, -0.5), (74.0, 52.0, 0.6), (30.0, 72.0, -1.1), (68.0, 74.0, 1.2)]) {
              canvas.save();
              canvas.translate(px, py);
              canvas.rotate(ang);
              canvas.drawOval(const Rect.fromLTWH(-8, -5, 16, 10), fill(const Color(0xFFFDA4AF)));
              canvas.drawOval(const Rect.fromLTWH(-8, -5, 16, 10), stroke(const Color(0xFFBE185D), 1.5));
              canvas.restore();
            }
          } else if (retoId == 'antena-polen' || retoId == 'saco-polinico') {
            // Los filamentos y bolsitas vacías se secan y encogen alrededor del fruto incipiente
            canvas.drawLine(const Offset(50, 62), const Offset(50, 82), stroke(const Color(0xFF15803D), 4.5));
            canvas.drawOval(const Rect.fromLTWH(38, 36, 24, 28), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(38, 36, 24, 28), stroke(const Color(0xFF15803D), 2.0));
            for (final (x1, x2) in [(38.0, 24.0), (62.0, 76.0), (42.0, 28.0), (58.0, 72.0)]) {
              canvas.drawLine(Offset(x1, 62), Offset(x2, 48), stroke(const Color(0xFF92400E), 2.2));
              canvas.drawCircle(Offset(x2, 48), 3.0, fill(const Color(0xFF78350F)));
            }
          } else if (retoId == 'estigma-cuello') {
            // El cuello superior se cierra y seca en la punta mientras la base inferior empieza a crecer
            canvas.drawLine(const Offset(50, 68), const Offset(50, 82), stroke(const Color(0xFF15803D), 4.5));
            canvas.drawOval(const Rect.fromLTWH(34, 42, 32, 30), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(34, 42, 32, 30), stroke(const Color(0xFF15803D), 2.2));
            canvas.drawRect(const Rect.fromLTWH(47, 24, 6, 18), fill(const Color(0xFFA16207)));
            canvas.drawOval(const Rect.fromLTWH(43, 20, 14, 6), fill(const Color(0xFF78350F)));
            canvas.drawCircle(const Offset(50, 26), 11, stroke(const Color(0xFFD97706), 2.2));
          } else {
            // Secuencia de transformación de la cámara basal con óvulos -> fruto maduro abierto con semillas
            canvas.drawOval(const Rect.fromLTWH(16, 40, 22, 26), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(16, 40, 22, 26), stroke(const Color(0xFF15803D), 2.0));
            canvas.drawCircle(const Offset(24, 53), 2.5, fill(const Color(0xFFFEF08A)));
            canvas.drawCircle(const Offset(30, 53), 2.5, fill(const Color(0xFFFEF08A)));
            canvas.drawLine(const Offset(41, 53), const Offset(51, 53), stroke(const Color(0xFF16A34A), 3.0));
            canvas.drawCircle(const Offset(68, 52), 18, fill(const Color(0xFFEF4444)));
            canvas.drawCircle(const Offset(68, 52), 18, stroke(const Color(0xFF991B1B), 2.2));
            canvas.drawCircle(const Offset(68, 52), 12, fill(const Color(0xFFFEF9C3)));
            canvas.drawOval(const Rect.fromLTWH(63, 48, 4, 7), fill(const Color(0xFF451A03)));
            canvas.drawOval(const Rect.fromLTWH(70, 48, 4, 7), fill(const Color(0xFF451A03)));
          }
        }
      } else if (nivel == 'medio') {
        if (modo == 0) {
          // Túnel de viento: corrientes de aire y comportamiento de la semilla
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(8, 16, 84, 68), const Radius.circular(12)),
            fill(const Color(0xFFE0F2FE)),
          );
          for (final y in [28.0, 46.0, 64.0]) {
            final viento = Path()
              ..moveTo(14, y)
              ..cubicTo(34, y - 5, 56, y + 5, 84, y);
            canvas.drawPath(viento, stroke(const Color(0xFF38BDF8), 2.5));
          }
          if (respuestaId == 'viaje-viento') {
            // Planeando alto en la corriente con su paracaídas o hélice alada
            canvas.save();
            canvas.translate(62, 34);
            canvas.scale(0.38, 0.38);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          } else {
            // Semilla pesada posada en el suelo del túnel sin elevarse
            canvas.drawLine(const Offset(14, 76), const Offset(86, 76), stroke(const Color(0xFF94A3B8), 3));
            canvas.save();
            canvas.translate(34, 64);
            canvas.scale(0.34, 0.34);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          }
        } else if (modo == 1) {
          // Canal de agua: flotabilidad frente a inmersión
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(8, 16, 84, 68), const Radius.circular(12)),
            fill(const Color(0xFFE0F2FE)),
          );
          final agua = Path()
            ..moveTo(8, 48)
            ..cubicTo(30, 43, 46, 53, 68, 48)
            ..cubicTo(78, 45, 86, 50, 92, 48)
            ..lineTo(92, 84)
            ..lineTo(8, 84)
            ..close();
          canvas.drawPath(agua, fill(const Color(0xFF7DD3FC)));
          canvas.drawPath(
            Path()
              ..moveTo(10, 48)
              ..cubicTo(30, 43, 46, 53, 68, 48)
              ..cubicTo(78, 45, 86, 50, 90, 48),
            stroke(const Color(0xFF0284C7), 3),
          );
          if (respuestaId == 'viaje-agua') {
            // Flotando sobre las olas gracias a su cubierta fibrosa con aire
            canvas.save();
            canvas.translate(52, 44);
            canvas.scale(0.38, 0.38);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          } else {
            // En la orilla seca fuera del cauce acuático
            canvas.drawRRect(
              RRect.fromRectAndRadius(const Rect.fromLTWH(10, 34, 28, 16), const Radius.circular(6)),
              fill(const Color(0xFFD97706)),
            );
            canvas.save();
            canvas.translate(24, 30);
            canvas.scale(0.32, 0.32);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          }
        } else {
          // Paso de fauna: pelaje de mamífero y aves frugívoras
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(8, 16, 84, 68), const Radius.circular(12)),
            fill(const Color(0xFFFEF3C7)),
          );
          for (double x = 18; x <= 82; x += 9) {
            final hebra = Path()
              ..moveTo(x, 20)
              ..quadraticBezierTo(x - 6, 44, x - 2, 72);
            canvas.drawPath(hebra, stroke(const Color(0xFF92400E), 3.5));
          }
          if (respuestaId == 'viaje-animal') {
            canvas.save();
            canvas.translate(52, 48);
            canvas.scale(0.42, 0.42);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          } else {
            // Resbala sin engancharse ni atraer al animal
            canvas.save();
            canvas.translate(52, 72);
            canvas.scale(0.3, 0.3);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          }
        }
      } else {
        // Nivel difícil: Lupa reproductora, corte de semilla y ciclo de humedad
        if (modo == 0) {
          canvas.drawCircle(const Offset(50, 50), 38, fill(const Color(0xFFF8FAFC)));
          canvas.drawCircle(const Offset(50, 50), 38, stroke(const Color(0xFF16A34A), 2.5));
          if (respuestaId == 'planta-angiosperma') {
            // Disección floral con pistilo central transformándose en fruto incipiente
            for (final (dx, dy) in [(-16.0, -8.0), (16.0, -8.0), (-12.0, 10.0), (12.0, 10.0)]) {
              canvas.drawCircle(Offset(50 + dx, 46 + dy), 11, fill(const Color(0xFFFBCFE8)));
              canvas.drawCircle(Offset(50 + dx, 46 + dy), 11, stroke(const Color(0xFFDB2777), 1.5));
            }
            canvas.drawOval(const Rect.fromLTWH(41, 44, 18, 22), fill(const Color(0xFF22C55E)));
            canvas.drawOval(const Rect.fromLTWH(41, 44, 18, 22), stroke(const Color(0xFF14532D), 2.0));
            canvas.drawCircle(const Offset(47, 55), 2.5, fill(const Color(0xFFFEF08A)));
            canvas.drawCircle(const Offset(53, 55), 2.5, fill(const Color(0xFFFEF08A)));
            canvas.drawLine(const Offset(50, 44), const Offset(50, 28), stroke(const Color(0xFF15803D), 3.2));
          } else if (respuestaId == 'planta-gimnosperma') {
            // Cono leñoso en abanico abriendo sus escamas rígidas sin ovario ni pétalos
            for (final (y, w) in [(58.0, 22.0), (46.0, 20.0), (34.0, 15.0)]) {
              canvas.drawOval(
                Rect.fromCenter(center: Offset(50, y), width: w * 2, height: 12),
                fill(retoId == 'abeto-cono' ? const Color(0xFFB45309) : const Color(0xFF78350F)),
              );
              canvas.drawOval(
                Rect.fromCenter(center: Offset(50, y), width: w * 2, height: 12),
                stroke(const Color(0xFF451A03), 1.8),
              );
            }
            canvas.drawOval(const Rect.fromLTWH(60, 24, 14, 7), fill(const Color(0xFFFDE68A)));
            canvas.drawCircle(const Offset(58, 28), 3.5, fill(const Color(0xFF451A03)));
          } else if (retoId == 'musgo-capsula') {
            // Filamento (seta) y cápsula de musgo soltando nube de esporas al abrir el opérculo
            canvas.drawLine(const Offset(42, 78), const Offset(48, 36), stroke(const Color(0xFF15803D), 3.2));
            canvas.drawOval(const Rect.fromLTWH(42, 26, 18, 13), fill(const Color(0xFFD97706)));
            canvas.drawOval(const Rect.fromLTWH(42, 26, 18, 13), stroke(const Color(0xFF78350F), 1.8));
            for (final p in [const Offset(66, 28), const Offset(72, 35), const Offset(65, 42)]) {
              canvas.drawCircle(p, 2.5, fill(const Color(0xFFF59E0B)));
            }
          } else {
            // Envés de fronde de helecho con fila doble de soros pardos
            final fronde = Path()
              ..moveTo(26, 72)
              ..quadraticBezierTo(30, 24, 74, 24)
              ..quadraticBezierTo(68, 68, 26, 72)
              ..close();
            canvas.drawPath(fronde, fill(const Color(0xFF4ADE80)));
            canvas.drawPath(fronde, stroke(const Color(0xFF15803D), 2.0));
            for (final (sx, sy) in [(40.0, 56.0), (48.0, 46.0), (58.0, 38.0), (52.0, 58.0), (60.0, 48.0)]) {
              canvas.drawCircle(Offset(sx, sy), 3.8, fill(const Color(0xFF92400E)));
            }
          }
        } else if (modo == 1) {
          // Corte interior: ¿semilla encerrada en fruto, piñón desnudo o sin semilla (esporas)?
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12)),
            fill(const Color(0xFFFFFBEB)),
          );
          if (respuestaId == 'planta-angiosperma') {
            // Fruto carnoso cortado por la mitad protegiendo las semillas centrales
            canvas.drawCircle(const Offset(50, 52), 25, fill(const Color(0xFFEF4444)));
            canvas.drawCircle(const Offset(50, 52), 25, stroke(const Color(0xFF991B1B), 2.5));
            canvas.drawCircle(const Offset(50, 52), 16, fill(const Color(0xFFFEF08A)));
            canvas.drawOval(const Rect.fromLTWH(42, 47, 5, 9), fill(const Color(0xFF451A03)));
            canvas.drawOval(const Rect.fromLTWH(53, 47, 5, 9), fill(const Color(0xFF451A03)));
            canvas.drawLine(const Offset(50, 27), const Offset(50, 19), stroke(const Color(0xFF78350F), 3.5));
          } else if (respuestaId == 'planta-gimnosperma') {
            // Escama leñosa de piña abierta con dos piñones alados desnudos encima
            final escama = Path()
              ..moveTo(18, 68)
              ..quadraticBezierTo(48, 72, 82, 52)
              ..quadraticBezierTo(52, 56, 18, 68)
              ..close();
            canvas.drawPath(escama, fill(const Color(0xFF78350F)));
            canvas.drawPath(escama, stroke(const Color(0xFF451A03), 2));
            canvas.drawOval(const Rect.fromLTWH(44, 30, 28, 14), fill(const Color(0xFFFDE68A)));
            canvas.drawOval(const Rect.fromLTWH(44, 30, 28, 14), stroke(const Color(0xFFD97706), 1.8));
            canvas.drawOval(const Rect.fromLTWH(32, 36, 16, 11), fill(const Color(0xFF451A03)));
          } else {
            // Soros abriéndose en el envés de la hoja y liberando esporas microscópicas
            canvas.drawArc(
              const Rect.fromLTWH(20, 48, 60, 28),
              math.pi,
              math.pi,
              true,
              fill(const Color(0xFF92400E)),
            );
            for (final p in [
              const Offset(30, 34),
              const Offset(44, 26),
              const Offset(58, 30),
              const Offset(70, 38),
              const Offset(38, 42),
              const Offset(54, 40),
            ]) {
              canvas.drawCircle(p, 4, fill(const Color(0xFFD97706)));
              canvas.drawCircle(p, 4, stroke(const Color(0xFF78350F), 1.2));
            }
          }
        } else {
          // Ciclo ambiental (flor al sol con polinizador vs cono al viento vs rocío de umbría)
          canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 80, 68), const Radius.circular(12)),
            fill(const Color(0xFFE0F2FE)),
          );
          if (respuestaId == 'planta-esporas') {
            // Umbría húmeda con gotas de rocío sobre musgo/helecho
            canvas.drawArc(const Rect.fromLTWH(14, 62, 72, 24), math.pi, math.pi, true, fill(const Color(0xFF15803D)));
            for (final x in [32.0, 50.0, 68.0]) {
              final gota = Path()
                ..moveTo(x, 28)
                ..quadraticBezierTo(x + 9, 42, x, 50)
                ..quadraticBezierTo(x - 9, 42, x, 28)
                ..close();
              canvas.drawPath(gota, fill(const Color(0xFF0284C7)));
              canvas.drawCircle(Offset(x - 2, 42), 2, fill(Colors.white));
            }
          } else if (respuestaId == 'planta-gimnosperma') {
            // Viento de montaña meciendo las agujas y conos del pino
            canvas.drawCircle(const Offset(72, 30), 10, fill(const Color(0xFFFACC15)));
            for (final y in [38.0, 52.0, 66.0]) {
              canvas.drawLine(Offset(18, y), Offset(62, y), stroke(const Color(0xFF0284C7), 2.5));
            }
            for (final p in [const Offset(66, 44), const Offset(76, 54), const Offset(68, 64)]) {
              canvas.drawCircle(p, 3, fill(const Color(0xFFFACC15)));
            }
          } else {
            // Sol radiante de primavera e insectos visitando las flores
            canvas.drawCircle(const Offset(34, 34), 12, fill(const Color(0xFFFACC15)));
            for (int i = 0; i < 8; i++) {
              final a = i * math.pi / 4;
              canvas.drawLine(
                Offset(34 + math.cos(a) * 14, 34 + math.sin(a) * 14),
                Offset(34 + math.cos(a) * 19, 34 + math.sin(a) * 19),
                stroke(const Color(0xFFF59E0B), 2.2),
              );
            }
            canvas.drawCircle(const Offset(64, 58), 10, fill(const Color(0xFFF43F5E)));
            canvas.drawCircle(const Offset(64, 58), 4.5, fill(const Color(0xFFFACC15)));
          }
        }
      }
    } else if (actividadId == 'estaciones') {
      if (nivel == 'facil') {
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(12));
        if (modo == 0) {
          // Primavera y verano: el propio árbol seleccionado (retoId) en su plenitud estival o floral
          canvas.drawRRect(marco, fill(const Color(0xFFF0FDF4)));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 1.8));
          canvas.drawCircle(const Offset(22, 24), 7.5, fill(const Color(0xFFFACC15)));
          const _PintorNuevoJuego()._dibujarIcono(
            canvas,
            retoId == 'cerezo-valle' ? 'cerezo-flor' : retoId,
          );
        } else if (modo == 1) {
          // Otoño: viento otoñal; cada especie mantiene su silueta real (caducos en tonos cobrizos/dorados, perennes verdes)
          canvas.drawRRect(marco, fill(const Color(0xFFFFFBEB)));
          canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 1.8));
          for (final y in [22.0, 32.0]) {
            canvas.drawLine(Offset(14, y), Offset(32, y), stroke(const Color(0xFFD97706), 2.0));
          }
          if (respuestaId == 'arbol-perenne') {
            // Dibuja el árbol perenne real (pino-verde, encina-dehesa u olivo-campo), NUNCA cambia una encina por un pino
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
          } else {
            // Dibuja el haya, roble o cerezo con su propio tronco y copa otoñal dorada/rojiza soltando hojas
            final colorTronco = retoId == 'haya-otono'
                ? const Color(0xFF64748B)
                : (retoId == 'cerezo-valle' ? const Color(0xFF7C2D12) : const Color(0xFF78350F));
            canvas.drawRect(const Rect.fromLTWH(44, 50, 12, 34), fill(colorTronco));
            canvas.drawCircle(
              const Offset(34, 42),
              15,
              fill(retoId == 'cerezo-valle' ? const Color(0xFFDC2626) : const Color(0xFFD97706)),
            );
            canvas.drawCircle(const Offset(66, 42), 15, fill(const Color(0xFFEA580C)));
            canvas.drawCircle(const Offset(50, 33), 20, fill(const Color(0xFFF59E0B)));
            for (final (hx, hy) in [(22.0, 62.0), (30.0, 74.0), (68.0, 66.0), (74.0, 76.0)]) {
              canvas.drawOval(Rect.fromLTWH(hx, hy, 8, 5), fill(const Color(0xFFEA580C)));
            }
          }
        } else {
          // Invierno: nieve y helada; los perennes conservan su propia copa verde y los caducos quedan con ramas desnudas
          canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
          canvas.drawArc(const Rect.fromLTWH(12, 72, 76, 18), math.pi, math.pi, true, fill(Colors.white));
          for (final (nx, ny) in [(20.0, 24.0), (78.0, 26.0), (24.0, 48.0)]) {
            canvas.drawCircle(Offset(nx, ny), 2.5, fill(Colors.white));
          }
          if (respuestaId == 'arbol-perenne') {
            // El pino, la encina o el olivo real conserva su copa verde bajo la escarcha
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
          } else {
            final colorTronco = retoId == 'haya-otono'
                ? const Color(0xFF64748B)
                : (retoId == 'cerezo-valle' ? const Color(0xFF7C2D12) : const Color(0xFF78350F));
            canvas.drawRect(const Rect.fromLTWH(45, 48, 10, 34), fill(colorTronco));
            for (final (x2, y2) in [(26.0, 26.0), (36.0, 20.0), (50.0, 18.0), (64.0, 20.0), (74.0, 26.0)]) {
              canvas.drawLine(const Offset(50, 50), Offset(x2, y2), stroke(colorTronco, 3.2));
              canvas.drawCircle(Offset(x2, y2), 2.3, fill(const Color(0xFFB45309)));
            }
          }
        }
      } else if (nivel == 'medio') {
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(12));
        if (modo == 0) {
          // Lupa botánica: muestra la hoja y el fruto reales de cada especie (distintos de los emblemas de respuesta)
          canvas.drawCircle(const Offset(50, 50), 37, fill(const Color(0xFFF0FDF4)));
          canvas.drawCircle(const Offset(50, 50), 37, stroke(const Color(0xFF16A34A), 2.5));
          if (retoId == 'pino-acicula') {
            // Parejas de agujas largas unidas por una vaina basal + piña leñosa
            canvas.drawLine(const Offset(22, 68), const Offset(48, 52), stroke(const Color(0xFF78350F), 3.8));
            for (final (ox, oy) in [(34.0, 60.0), (44.0, 54.0)]) {
              canvas.drawRect(Rect.fromLTWH(ox - 2, oy - 3, 5, 5), fill(const Color(0xFF92400E)));
              canvas.drawLine(Offset(ox, oy), Offset(ox - 8, oy - 30), stroke(const Color(0xFF15803D), 2.4));
              canvas.drawLine(Offset(ox, oy), Offset(ox + 6, oy - 32), stroke(const Color(0xFF16A34A), 2.4));
            }
            canvas.drawOval(const Rect.fromLTWH(54, 42, 18, 26), fill(const Color(0xFF92400E)));
            canvas.drawOval(const Rect.fromLTWH(54, 42, 18, 26), stroke(const Color(0xFF451A03), 1.8));
          } else if (retoId == 'cedro-aguja') {
            // Rosetas estrelladas de agujas cortas verde-azuladas + cono en barril erguido
            canvas.drawLine(const Offset(20, 64), const Offset(76, 56), stroke(const Color(0xFF57534E), 3.8));
            for (final cx in [34.0, 52.0]) {
              for (final a in [-1.1, -0.6, -0.1, 0.4, 0.9]) {
                canvas.drawLine(
                  Offset(cx, 60),
                  Offset(cx + math.sin(a) * 18, 60 - math.cos(a) * 18),
                  stroke(const Color(0xFF0F766E), 2.3),
                );
              }
            }
            canvas.drawRRect(
              RRect.fromRectAndRadius(const Rect.fromLTWH(58, 28, 16, 24), const Radius.circular(6)),
              fill(const Color(0xFFB45309)),
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(const Rect.fromLTWH(58, 28, 16, 24), const Radius.circular(6)),
              stroke(const Color(0xFF451A03), 1.8),
            );
          } else if (retoId == 'roble-lobulada') {
            // Hoja ancha lobulada fina + bellota con cúpula
            final lob = Path()
              ..moveTo(26, 70)
              ..quadraticBezierTo(18, 52, 28, 44)
              ..quadraticBezierTo(20, 30, 36, 28)
              ..quadraticBezierTo(44, 18, 52, 28)
              ..quadraticBezierTo(64, 32, 54, 46)
              ..quadraticBezierTo(60, 58, 42, 64)
              ..close();
            canvas.drawPath(lob, fill(const Color(0xFF22C55E)));
            canvas.drawPath(lob, stroke(const Color(0xFF15803D), 2.0));
            canvas.drawLine(const Offset(26, 72), const Offset(46, 26), stroke(const Color(0xFF14532D), 2.0));
            canvas.drawOval(const Rect.fromLTWH(58, 46, 14, 20), fill(const Color(0xFFD97706)));
            canvas.drawOval(const Rect.fromLTWH(58, 46, 14, 20), stroke(const Color(0xFF451A03), 1.8));
            canvas.drawArc(const Rect.fromLTWH(56, 40, 18, 12), math.pi, math.pi, true, fill(const Color(0xFF78350F)));
          } else if (retoId == 'castano-aserrada') {
            // Hoja alargada con dientes de sierra + erizo espinoso con castaña
            final aserr = Path()
              ..moveTo(22, 68)
              ..lineTo(24, 52)
              ..lineTo(20, 48)
              ..lineTo(28, 36)
              ..lineTo(24, 32)
              ..lineTo(42, 22)
              ..lineTo(52, 34)
              ..lineTo(48, 38)
              ..lineTo(52, 50)
              ..lineTo(44, 54)
              ..lineTo(42, 66)
              ..close();
            canvas.drawPath(aserr, fill(const Color(0xFF22C55E)));
            canvas.drawPath(aserr, stroke(const Color(0xFF15803D), 2.0));
            canvas.drawLine(const Offset(22, 70), const Offset(42, 24), stroke(const Color(0xFF14532D), 2.0));
            canvas.drawCircle(const Offset(64, 54), 13, fill(const Color(0xFF84CC16)));
            canvas.drawCircle(const Offset(64, 54), 13, stroke(const Color(0xFF365314), 1.8));
            canvas.drawCircle(const Offset(64, 54), 7, fill(const Color(0xFF78350F)));
          } else if (retoId == 'encina-coriacea') {
            // Hoja pequeña dura mostrando el haz verde oscuro y el envés blanquecino + bellota
            canvas.drawOval(const Rect.fromLTWH(22, 30, 26, 38), fill(const Color(0xFF166534)));
            canvas.drawOval(const Rect.fromLTWH(22, 30, 26, 38), stroke(const Color(0xFF052E16), 2.2));
            canvas.drawOval(const Rect.fromLTWH(40, 36, 22, 32), fill(const Color(0xFFD6D3D1)));
            canvas.drawOval(const Rect.fromLTWH(40, 36, 22, 32), stroke(const Color(0xFF57534E), 1.8));
            canvas.drawOval(const Rect.fromLTWH(64, 44, 12, 18), fill(const Color(0xFF92400E)));
            canvas.drawArc(const Rect.fromLTWH(62, 39, 16, 10), math.pi, math.pi, true, fill(const Color(0xFF57534E)));
          } else {
            // Olivo: par de hojas lanceoladas (haz verde, envés plateado) + aceitunas
            final h1 = Path()..moveTo(26, 68)..quadraticBezierTo(18, 42, 42, 24)..quadraticBezierTo(46, 50, 26, 68)..close();
            final h2 = Path()..moveTo(38, 70)..quadraticBezierTo(44, 44, 68, 30)..quadraticBezierTo(60, 56, 38, 70)..close();
            canvas.drawPath(h1, fill(const Color(0xFF65A30D)));
            canvas.drawPath(h1, stroke(const Color(0xFF365314), 1.9));
            canvas.drawPath(h2, fill(const Color(0xFFCBD5E1)));
            canvas.drawPath(h2, stroke(const Color(0xFF475569), 1.9));
            canvas.drawOval(const Rect.fromLTWH(62, 52, 12, 16), fill(const Color(0xFF365314)));
            canvas.drawOval(const Rect.fromLTWH(62, 52, 12, 16), stroke(const Color(0xFF1A2E05), 1.6));
          }
        } else if (modo == 1) {
          // Simulador de calor de verano (38 °C): transpiración de agua en la hoja
          canvas.drawRRect(marco, fill(const Color(0xFFFFFBEB)));
          canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 1.8));
          canvas.drawCircle(const Offset(24, 26), 9, fill(const Color(0xFFF59E0B)));
          if (respuestaId == 'hoja-lobulada-aserrada') {
            // Hoja ancha y fina: pierde mucho vapor de agua hacia arriba por su gran superficie
            canvas.drawOval(const Rect.fromLTWH(24, 54, 54, 20), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(24, 54, 54, 20), stroke(const Color(0xFF15803D), 2.0));
            for (final x in [34.0, 50.0, 66.0]) {
              canvas.drawLine(Offset(x, 52), Offset(x, 30), stroke(const Color(0xFF0284C7), 2.6));
              canvas.drawLine(Offset(x, 30), Offset(x - 4, 36), stroke(const Color(0xFF0284C7), 2.2));
              canvas.drawLine(Offset(x, 30), Offset(x + 4, 36), stroke(const Color(0xFF0284C7), 2.2));
            }
          } else if (respuestaId == 'hoja-entera-dura') {
            // Hoja coriácea con capa gruesa de cera dorada: el sol rebota y las gotas de agua quedan encerradas dentro
            final capsula = RRect.fromRectAndRadius(const Rect.fromLTWH(26, 46, 50, 28), const Radius.circular(14));
            canvas.drawRRect(capsula, fill(const Color(0xFF166534)));
            canvas.drawRRect(capsula, stroke(const Color(0xFFF59E0B), 4.0));
            for (final x in [38.0, 51.0, 64.0]) {
              canvas.drawCircle(Offset(x, 60), 4.2, fill(const Color(0xFF38BDF8)));
            }
            canvas.drawLine(const Offset(32, 32), const Offset(46, 43), stroke(const Color(0xFFF59E0B), 2.2));
            canvas.drawLine(const Offset(46, 43), const Offset(58, 30), stroke(const Color(0xFFF59E0B), 2.2));
          } else {
            // Acícula en aguja: sección muy estrecha con resina ámbar y mínima superficie expuesta al sol
            final aguja = RRect.fromRectAndRadius(const Rect.fromLTWH(38, 48, 28, 22), const Radius.circular(11));
            canvas.drawRRect(aguja, fill(const Color(0xFF15803D)));
            canvas.drawRRect(aguja, stroke(const Color(0xFF0F766E), 3.0));
            canvas.drawCircle(const Offset(46, 59), 4.0, fill(const Color(0xFFF59E0B)));
            canvas.drawCircle(const Offset(58, 59), 4.0, fill(const Color(0xFF38BDF8)));
          }
        } else {
          // Simulador de frío de invierno (-5 °C): muestra el árbol real (retoId) en invierno
          canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
          canvas.drawArc(const Rect.fromLTWH(12, 72, 76, 18), math.pi, math.pi, true, fill(Colors.white));
          if (respuestaId == 'hoja-lobulada-aserrada') {
            // El roble o castaño tira sus hojas anchas y pasa el invierno con las ramas desnudas y yemas cerradas
            canvas.drawRect(const Rect.fromLTWH(44, 48, 12, 34), fill(const Color(0xFF78350F)));
            for (final (x2, y2) in [(26.0, 28.0), (38.0, 20.0), (50.0, 18.0), (62.0, 20.0), (74.0, 28.0)]) {
              canvas.drawLine(const Offset(50, 50), Offset(x2, y2), stroke(const Color(0xFF78350F), 3.2));
              canvas.drawCircle(Offset(x2, y2), 2.4, fill(const Color(0xFFD97706)));
            }
          } else {
            // Dibuja el pino, cedro, encina u olivo real conservando su copa verde en invierno
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            for (final (nx, ny) in [(22.0, 24.0), (76.0, 26.0), (20.0, 48.0), (80.0, 46.0)]) {
              canvas.drawCircle(Offset(nx, ny), 2.5, fill(Colors.white));
            }
          }
        }
      } else {
        // Nivel difícil: Climograma anual, Hoja y corteza, y Estación crítica de cada especie
        final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(12));
        if (modo == 0) {
          // Climograma de las 4 estaciones (barras azules de lluvia + curva roja/naranja de temperatura)
          canvas.drawRRect(marco, fill(const Color(0xFFF8FAFC)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
          // Ejes del gráfico
          canvas.drawLine(const Offset(18, 20), const Offset(18, 74), stroke(const Color(0xFF64748B), 1.8));
          canvas.drawLine(const Offset(18, 74), const Offset(84, 74), stroke(const Color(0xFF64748B), 1.8));
          final barras = respuestaId == 'bosque-atlantico'
              ? [38.0, 30.0, 42.0, 44.0]
              : respuestaId == 'bosque-mediterraneo'
              ? [28.0, 4.0, 30.0, 24.0]
              : [32.0, 22.0, 34.0, 38.0];
          final tempsY = respuestaId == 'bosque-atlantico'
              ? [46.0, 38.0, 44.0, 52.0]
              : respuestaId == 'bosque-mediterraneo'
              ? [42.0, 20.0, 40.0, 48.0]
              : [54.0, 42.0, 56.0, 68.0];
          final xs = [26.0, 42.0, 58.0, 74.0];
          for (var i = 0; i < 4; i++) {
            final h = barras[i];
            final r = RRect.fromRectAndRadius(
              Rect.fromLTWH(xs[i] - 5, 74 - h, 10, h),
              const Radius.circular(2.5),
            );
            canvas.drawRRect(r, fill(const Color(0xFF38BDF8)));
            canvas.drawRRect(r, stroke(const Color(0xFF0284C7), 1.3));
          }
          if (respuestaId == 'bosque-montana') {
            // Línea de congelación (0 °C) y cristales de nieve en otoño/invierno
            canvas.drawLine(const Offset(18, 58), const Offset(82, 58), stroke(const Color(0xFF94A3B8), 1.4));
            canvas.drawCircle(const Offset(74, 28), 3.0, fill(const Color(0xFF0284C7)));
          }
          final curva = Path()..moveTo(xs[0], tempsY[0]);
          for (var i = 1; i < 4; i++) {
            curva.lineTo(xs[i], tempsY[i]);
          }
          canvas.drawPath(curva, stroke(const Color(0xFFEA580C), 2.8));
          for (var i = 0; i < 4; i++) {
            canvas.drawCircle(Offset(xs[i], tempsY[i]), 3.2, fill(const Color(0xFFDC2626)));
          }
        } else if (modo == 1) {
          // Panel botánico doble: corteza del tronco a la izquierda + hoja característica a la derecha
          canvas.drawRRect(marco, fill(const Color(0xFFF0FDF4)));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 1.8));
          if (retoId == 'hayedo-niebla') {
            // Corteza lisa gris plateada + hoja ovalada tierna de haya
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), fill(const Color(0xFF94A3B8)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), stroke(const Color(0xFF475569), 1.8));
            for (final y in [34.0, 48.0, 62.0]) {
              canvas.drawLine(Offset(20, y), Offset(34, y), stroke(const Color(0xFFE2E8F0), 1.6));
            }
            canvas.drawOval(const Rect.fromLTWH(48, 28, 30, 42), fill(const Color(0xFF4ADE80)));
            canvas.drawOval(const Rect.fromLTWH(48, 28, 30, 42), stroke(const Color(0xFF15803D), 2.0));
            canvas.drawLine(const Offset(63, 72), const Offset(63, 30), stroke(const Color(0xFF166534), 1.8));
          } else if (retoId == 'robledal-humedo') {
            // Corteza parda agrietada + hoja lobulada y bellota de roble
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), fill(const Color(0xFF78350F)));
            for (final y in [28.0, 46.0, 62.0]) {
              canvas.drawLine(Offset(23, y), Offset(23, y + 10), stroke(const Color(0xFF292524), 2.0));
              canvas.drawLine(Offset(31, y - 2), Offset(31, y + 8), stroke(const Color(0xFF292524), 2.0));
            }
            for (final y in [34.0, 46.0, 58.0]) {
              canvas.drawCircle(Offset(56, y), 7.5, fill(const Color(0xFF22C55E)));
              canvas.drawCircle(Offset(70, y), 7.5, fill(const Color(0xFF22C55E)));
            }
            canvas.drawLine(const Offset(63, 70), const Offset(63, 28), stroke(const Color(0xFF14532D), 2.0));
          } else if (retoId == 'alcornocal-corcho') {
            // Corteza muy gruesa y esponjosa de corcho + hoja coriácea
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 22, 26, 56), const Radius.circular(5)), fill(const Color(0xFFC2410C)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 22, 20, 56), const Radius.circular(5)), fill(const Color(0xFFD97706)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 22, 26, 56), const Radius.circular(5)), stroke(const Color(0xFF431407), 2.0));
            for (final (px, py) in [(20.0, 32.0), (26.0, 46.0), (20.0, 62.0)]) {
              canvas.drawCircle(Offset(px, py), 2.2, fill(const Color(0xFF78350F)));
            }
            canvas.drawOval(const Rect.fromLTWH(50, 32, 26, 36), fill(const Color(0xFF166534)));
            canvas.drawOval(const Rect.fromLTWH(50, 32, 26, 36), stroke(const Color(0xFF052E16), 2.0));
          } else if (retoId == 'encinar-seco') {
            // Corteza oscura cuarteada + hoja pequeña dura con envés blanquecino
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), fill(const Color(0xFF44403C)));
            canvas.drawOval(const Rect.fromLTWH(46, 30, 22, 34), fill(const Color(0xFF166534)));
            canvas.drawOval(const Rect.fromLTWH(60, 36, 20, 30), fill(const Color(0xFFD6D3D1)));
            canvas.drawOval(const Rect.fromLTWH(60, 36, 20, 30), stroke(const Color(0xFF57534E), 1.6));
          } else if (retoId == 'pinar-cumbre') {
            // Corteza escamosa rojiza + par de acículas con gota de resina
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), fill(const Color(0xFF9A3412)));
            canvas.drawLine(const Offset(56, 68), const Offset(48, 28), stroke(const Color(0xFF15803D), 3.0));
            canvas.drawLine(const Offset(56, 68), const Offset(68, 28), stroke(const Color(0xFF15803D), 3.0));
            canvas.drawCircle(const Offset(72, 56), 5.5, fill(const Color(0xFFF59E0B)));
          } else {
            // Abeto blanco: corteza gris con ampollas + aguja plana con dos líneas blancas y piña erguida
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 22, 22, 56), const Radius.circular(4)), fill(const Color(0xFF64748B)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(48, 26, 12, 46), const Radius.circular(6)), fill(const Color(0xFF0F766E)));
            canvas.drawLine(const Offset(52, 30), const Offset(52, 68), stroke(Colors.white, 1.8));
            canvas.drawLine(const Offset(56, 30), const Offset(56, 68), stroke(Colors.white, 1.8));
            canvas.drawOval(const Rect.fromLTWH(66, 34, 14, 28), fill(const Color(0xFFB45309)));
          }
        } else {
          // Estación crítica: reposo invernal con mantillo, raíces profundas en verano seco o ramas flexibles bajo nieve
          if (respuestaId == 'bosque-atlantico') {
            canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
            canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
            // Mantillo marrón de hojas caídas abrigando el suelo en invierno
            canvas.drawArc(const Rect.fromLTWH(12, 68, 76, 22), math.pi, math.pi, true, fill(const Color(0xFF92400E)));
            final colTr = retoId == 'hayedo-niebla' ? const Color(0xFF64748B) : const Color(0xFF78350F);
            canvas.drawRect(const Rect.fromLTWH(45, 44, 10, 32), fill(colTr));
            for (final (x2, y2) in [(28.0, 26.0), (50.0, 20.0), (72.0, 26.0)]) {
              canvas.drawLine(const Offset(50, 46), Offset(x2, y2), stroke(colTr, 3.2));
            }
          } else if (respuestaId == 'bosque-mediterraneo') {
            canvas.drawRRect(marco, fill(const Color(0xFFFEF3C7)));
            canvas.drawRRect(marco, stroke(const Color(0xFFD97706), 1.8));
            // Corte del suelo mostrando las raíces profundas alcanzando el agua subterránea en pleno agosto
            canvas.drawRect(const Rect.fromLTWH(10, 50, 80, 36), fill(const Color(0xFFB45309)));
            canvas.drawRect(const Rect.fromLTWH(10, 74, 80, 12), fill(const Color(0xFF0284C7)));
            canvas.drawOval(const Rect.fromLTWH(28, 20, 44, 22), fill(const Color(0xFF166534)));
            canvas.drawRect(
              const Rect.fromLTWH(46, 38, 8, 14),
              fill(retoId == 'alcornocal-corcho' ? const Color(0xFFC2410C) : const Color(0xFF44403C)),
            );
            for (final dx in [-18.0, -6.0, 6.0, 18.0]) {
              canvas.drawLine(const Offset(50, 50), Offset(50 + dx, 78), stroke(const Color(0xFFFEF08A), 2.2));
            }
          } else {
            canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
            canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            // Flechas de nieve resbalando por la pendiente cónica de las ramas flexibles
            canvas.drawLine(const Offset(44, 22), const Offset(20, 58), stroke(Colors.white, 3.5));
            canvas.drawLine(const Offset(56, 22), const Offset(80, 58), stroke(Colors.white, 3.5));
            canvas.drawCircle(const Offset(20, 62), 4.5, fill(Colors.white));
            canvas.drawCircle(const Offset(80, 62), 4.5, fill(Colors.white));
          }
        }
      }
    } else if (actividadId == 'huerta') {
      final marco = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 12, 84, 76), const Radius.circular(12));
      if (nivel == 'facil' || nivel == 'medio') {
        final esRaizOTallo =
            respuestaId == 'huerta-raiz' || respuestaId == 'huerto-raiz-tallo';
        final esHojaOFlor =
            respuestaId == 'huerta-hoja' || respuestaId == 'huerto-hoja-flor';
        if (modo == 0) {
          // Surco del huerto: muestra exactamente cómo crece cada hortaliza en la tierra o sobre el suelo
          canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              const Rect.fromLTWH(8, 52, 84, 36),
              bottomLeft: const Radius.circular(12),
              bottomRight: const Radius.circular(12),
            ),
            fill(const Color(0xFF78350F)),
          );
          canvas.drawLine(const Offset(8, 52), const Offset(92, 52), stroke(const Color(0xFF451A03), 2.5));
          canvas.drawRRect(marco, stroke(const Color(0xFF92400E), 1.8));

          if (retoId == 'zanahoria-raiz') {
            // Zanahoria cónica larga enterrada bajo el surco y hojas plumosas fuera
            for (final dx in [-10.0, 0.0, 10.0]) {
              canvas.drawLine(const Offset(50, 52), Offset(50 + dx, 24), stroke(const Color(0xFF16A34A), 3.5));
            }
            final zan = Path()
              ..moveTo(40, 52)
              ..lineTo(60, 52)
              ..lineTo(50, 84)
              ..close();
            canvas.drawPath(zan, fill(const Color(0xFFEA580C)));
            canvas.drawPath(zan, stroke(const Color(0xFF9A3412), 2.0));
            canvas.drawLine(const Offset(43, 62), const Offset(33, 66), stroke(const Color(0xFFFDE68A), 1.6));
            canvas.drawLine(const Offset(57, 68), const Offset(67, 72), stroke(const Color(0xFFFDE68A), 1.6));
          } else if (retoId == 'rabano-raiz') {
            // Rábano redondo carmesí con punta blanca enterrado bajo el suelo y hojas anchas arriba
            for (final dx in [-12.0, 0.0, 12.0]) {
              canvas.drawOval(Rect.fromCenter(center: Offset(50 + dx * 0.6, 34), width: 10, height: 22), fill(const Color(0xFF22C55E)));
              canvas.drawOval(Rect.fromCenter(center: Offset(50 + dx * 0.6, 34), width: 10, height: 22), stroke(const Color(0xFF14532D), 1.5));
            }
            canvas.drawCircle(const Offset(50, 64), 12, fill(const Color(0xFFE11D48)));
            canvas.drawCircle(const Offset(50, 64), 12, stroke(const Color(0xFF881337), 2.0));
            canvas.drawLine(const Offset(50, 76), const Offset(50, 85), stroke(const Color(0xFFFFF1F2), 3.0));
          } else if (retoId == 'esparrago-tallo') {
            // Rizoma y raíces bajo tierra de donde brotan rectos hacia arriba los tallos tiernos (espárragos)
            canvas.drawLine(const Offset(34, 62), const Offset(66, 62), stroke(const Color(0xFFD97706), 4.0));
            for (final rx in [38.0, 50.0, 62.0]) {
              canvas.drawLine(Offset(rx, 62), Offset(rx - 4, 80), stroke(const Color(0xFFFDE68A), 2.0));
              canvas.drawRRect(
                RRect.fromRectAndRadius(Rect.fromLTWH(rx - 4, 22, 8, 32), const Radius.circular(4)),
                fill(const Color(0xFF16A34A)),
              );
              canvas.drawRRect(
                RRect.fromRectAndRadius(Rect.fromLTWH(rx - 4, 22, 8, 32), const Radius.circular(4)),
                stroke(const Color(0xFF14532D), 1.6),
              );
            }
          } else if (retoId == 'lechuga-hoja' || retoId == 'espinaca-hoja') {
            // Raíces finas bajo tierra y roseta de hojas verdes desplegada justo sobre el suelo al sol
            canvas.drawLine(const Offset(50, 52), const Offset(38, 74), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawLine(const Offset(50, 52), const Offset(50, 78), stroke(const Color(0xFFFDE68A), 2.5));
            canvas.drawLine(const Offset(50, 52), const Offset(62, 74), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.save();
            canvas.translate(50, 35);
            canvas.scale(0.42, 0.42);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          } else if (retoId == 'alcachofa-flor') {
            // Tallo alto erguido con hojas laterales y el capullo de alcachofa coronando la cima
            canvas.drawLine(const Offset(50, 52), const Offset(42, 76), stroke(const Color(0xFFFDE68A), 2.4));
            canvas.drawLine(const Offset(50, 52), const Offset(58, 76), stroke(const Color(0xFFFDE68A), 2.4));
            canvas.drawLine(const Offset(50, 52), const Offset(50, 34), stroke(const Color(0xFF15803D), 5.0));
            canvas.save();
            canvas.translate(50, 28);
            canvas.scale(0.38, 0.38);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, 'alcachofa-flor');
            canvas.restore();
          } else {
            // Mata de tomatera, fresal o guisante con raíces abajo y frutos/vainas colgando de las ramas aéreas
            canvas.drawLine(const Offset(50, 52), const Offset(40, 76), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawLine(const Offset(50, 52), const Offset(60, 76), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawLine(const Offset(36, 52), const Offset(36, 20), stroke(const Color(0xFF92400E), 3.0));
            canvas.drawLine(const Offset(36, 48), const Offset(52, 26), stroke(const Color(0xFF15803D), 3.5));
            canvas.drawLine(const Offset(52, 26), const Offset(66, 34), stroke(const Color(0xFF15803D), 3.0));
            canvas.save();
            canvas.translate(64, 38);
            canvas.scale(0.36, 0.36);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          }
        } else if (modo == 1) {
          // Corte interior en tabla de cocina: muestra el interior real de cada hortaliza
          canvas.drawCircle(const Offset(50, 50), 36, fill(const Color(0xFFF8FAFC)));
          canvas.drawCircle(const Offset(50, 50), 36, stroke(const Color(0xFFE11D48), 2.2));
          if (!esRaizOTallo && !esHojaOFlor) {
            if (retoId == 'guisante-vaina') {
              // Vaina abierta mostrando los guisantes unidos por su funículo a la sutura placentaria
              final vainaC = Path()
                ..moveTo(18, 56)
                ..quadraticBezierTo(50, 28, 82, 42)
                ..quadraticBezierTo(52, 74, 18, 56)
                ..close();
              canvas.drawPath(vainaC, fill(const Color(0xFF16A34A)));
              canvas.drawPath(vainaC, stroke(const Color(0xFF14532D), 2.2));
              for (final (gx, gy) in [(34.0, 52.0), (46.0, 48.0), (58.0, 45.0), (70.0, 42.0)]) {
                canvas.drawCircle(Offset(gx, gy), 6.0, fill(const Color(0xFF86EFAC)));
                canvas.drawCircle(Offset(gx, gy), 6.0, stroke(const Color(0xFF14532D), 1.6));
              }
            } else if (retoId == 'fresa-fruto') {
              // Fresa cortada por la mitad mostrando su corazón blanco-rosado y aquenios exteriores
              final mitadFresa = Path()
                ..moveTo(50, 74)
                ..cubicTo(24, 60, 24, 32, 40, 28)
                ..quadraticBezierTo(50, 32, 60, 28)
                ..cubicTo(76, 32, 76, 60, 50, 74)
                ..close();
              canvas.drawPath(mitadFresa, fill(const Color(0xFFE11D48)));
              canvas.drawPath(mitadFresa, stroke(const Color(0xFF881337), 2.2));
              final centroFresa = Path()
                ..moveTo(50, 66)
                ..cubicTo(34, 56, 34, 38, 50, 34)
                ..cubicTo(66, 38, 66, 56, 50, 66)
                ..close();
              canvas.drawPath(centroFresa, fill(const Color(0xFFFFE4E6)));
            } else {
              // Tomate cortado transversalmente con sus lóculos jugosos llenos de pepitas amarillas
              canvas.drawCircle(const Offset(50, 50), 25, fill(const Color(0xFFEF4444)));
              canvas.drawCircle(const Offset(50, 50), 25, stroke(const Color(0xFF991B1B), 2.5));
              for (final p in [
                const Offset(40, 40),
                const Offset(60, 40),
                const Offset(40, 60),
                const Offset(60, 60),
              ]) {
                canvas.drawCircle(p, 6.5, fill(const Color(0xFFB91C1C)));
                canvas.drawOval(Rect.fromCenter(center: p, width: 4, height: 6), fill(const Color(0xFFFEF08A)));
              }
            }
          } else if (retoId == 'alcachofa-flor') {
            // Corte longitudinal del corazón de la alcachofa mostrando el receptáculo y las brácteas imbricadas sin semillas
            canvas.drawRect(const Rect.fromLTWH(45, 64, 10, 14), fill(const Color(0xFF86EFAC)));
            canvas.drawArc(const Rect.fromLTWH(30, 46, 40, 24), 0, math.pi, true, fill(const Color(0xFFDCFCE7)));
            for (final (dx, col) in [(-16.0, const Color(0xFF16A34A)), (16.0, const Color(0xFF16A34A)), (-8.0, const Color(0xFF4ADE80)), (8.0, const Color(0xFF4ADE80))]) {
              final b = Path()
                ..moveTo(50 + dx, 56)
                ..quadraticBezierTo(50 + dx * 1.3, 34, 50 + dx * 0.4, 24)
                ..quadraticBezierTo(50 + dx * 0.5, 42, 50, 54)
                ..close();
              canvas.drawPath(b, fill(col));
              canvas.drawPath(b, stroke(const Color(0xFF14532D), 1.6));
            }
          } else if (esHojaOFlor) {
            // Corte de cogollo de hojas verdes mostrando láminas superpuestas y nervios blancos sin semillas
            for (final (r, col) in [(24.0, const Color(0xFF16A34A)), (18.0, const Color(0xFF4ADE80)), (12.0, const Color(0xFFBBF7D0))]) {
              canvas.drawCircle(const Offset(50, 50), r, fill(col));
              canvas.drawCircle(const Offset(50, 50), r, stroke(const Color(0xFF14532D), 1.8));
            }
            canvas.drawLine(const Offset(50, 74), const Offset(50, 30), stroke(Colors.white, 3.5));
          } else if (retoId == 'rabano-raiz') {
            // Rodaja de rábano: piel exterior carmesí y pulpa interior blanca crujiente
            canvas.drawCircle(const Offset(50, 50), 23, fill(const Color(0xFFE11D48)));
            canvas.drawCircle(const Offset(50, 50), 19, fill(Colors.white));
            canvas.drawCircle(const Offset(50, 50), 23, stroke(const Color(0xFF881337), 2.2));
          } else if (retoId == 'esparrago-tallo') {
            // Corte transversal del tallo de espárrago mostrando los haces vasculares en anillo, sin semillas
            canvas.drawCircle(const Offset(50, 50), 22, fill(const Color(0xFF22C55E)));
            canvas.drawCircle(const Offset(50, 50), 16, fill(const Color(0xFFDCFCE7)));
            canvas.drawCircle(const Offset(50, 50), 22, stroke(const Color(0xFF14532D), 2.2));
            for (int i = 0; i < 8; i++) {
              final a = i * math.pi / 4;
              canvas.drawCircle(Offset(50 + math.cos(a) * 11, 50 + math.sin(a) * 11), 2.2, fill(const Color(0xFF15803D)));
            }
          } else {
            // Rodaja de zanahoria: corteza naranja intensa y cilindro central (xilema/floema) más claro
            canvas.drawCircle(const Offset(50, 50), 23, fill(const Color(0xFFEA580C)));
            canvas.drawCircle(const Offset(50, 50), 23, stroke(const Color(0xFF9A3412), 2.2));
            canvas.drawCircle(const Offset(50, 50), 11, fill(const Color(0xFFFDBA74)));
            canvas.drawCircle(const Offset(50, 50), 11, stroke(const Color(0xFFC2410C), 1.8));
          }
        } else {
          // Función vital en la planta (absorción/transporte, fotosíntesis/floración o protección de semillas/germinación)
          canvas.drawRRect(marco, fill(const Color(0xFFFEFCE8)));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 1.8));
          if (esRaizOTallo) {
            // Absorción de agua y sales o conducción vertical por el tallo hacia arriba
            canvas.drawRect(const Rect.fromLTWH(10, 58, 80, 28), fill(const Color(0xFF78350F)));
            canvas.drawLine(const Offset(50, 78), const Offset(50, 22), stroke(const Color(0xFF0284C7), 5.0));
            canvas.drawLine(const Offset(50, 22), const Offset(40, 34), stroke(const Color(0xFF0284C7), 4.0));
            canvas.drawLine(const Offset(50, 22), const Offset(60, 34), stroke(const Color(0xFF0284C7), 4.0));
            canvas.drawCircle(const Offset(32, 70), 3.5, fill(const Color(0xFF38BDF8)));
            canvas.drawCircle(const Offset(68, 70), 3.5, fill(const Color(0xFF38BDF8)));
          } else if (esHojaOFlor) {
            // Captación de luz solar en la hoja o preparación de la futura reproducción en el capullo floral
            canvas.drawCircle(const Offset(26, 28), 10, fill(const Color(0xFFFACC15)));
            canvas.drawLine(const Offset(36, 36), const Offset(48, 46), stroke(const Color(0xFFF59E0B), 2.5));
            canvas.save();
            canvas.translate(62, 54);
            canvas.scale(0.45, 0.45);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
          } else {
            // Germinación de una nueva plantita a partir de las semillas guardadas en el fruto o la vaina
            canvas.drawLine(const Offset(20, 74), const Offset(80, 74), stroke(const Color(0xFF78350F), 4.0));
            canvas.drawOval(const Rect.fromLTWH(44, 64, 12, 9), fill(const Color(0xFF86EFAC)));
            canvas.drawOval(const Rect.fromLTWH(44, 64, 12, 9), stroke(const Color(0xFF14532D), 1.8));
            canvas.drawLine(const Offset(50, 64), const Offset(50, 30), stroke(const Color(0xFF16A34A), 4.0));
            canvas.drawOval(const Rect.fromLTWH(32, 26, 18, 10), fill(const Color(0xFF22C55E)));
            canvas.drawOval(const Rect.fromLTWH(50, 26, 18, 10), fill(const Color(0xFF22C55E)));
          }
        }
      } else {
        // Nivel difícil: Planta en el campo, Interior/reserva microscópica y Recurso obtenido
        if (modo == 0) {
          // Planta en el campo: muestra cada cultivo real en su terreno (bajo tierra o aéreo)
          canvas.drawRRect(marco, fill(const Color(0xFFE0F2FE)));
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              const Rect.fromLTWH(8, 52, 84, 36),
              bottomLeft: const Radius.circular(12),
              bottomRight: const Radius.circular(12),
            ),
            fill(const Color(0xFF78350F)),
          );
          canvas.drawLine(const Offset(8, 52), const Offset(92, 52), stroke(const Color(0xFF451A03), 2.5));
          canvas.drawRRect(marco, stroke(const Color(0xFF16A34A), 1.8));

          if (retoId == 'patata-tuberculo') {
            // Mata verde arriba y estolones subterráneos con tubérculos de patata bajo tierra
            canvas.drawLine(const Offset(50, 52), const Offset(50, 24), stroke(const Color(0xFF15803D), 4.0));
            canvas.drawOval(const Rect.fromLTWH(34, 24, 14, 9), fill(const Color(0xFF22C55E)));
            canvas.drawOval(const Rect.fromLTWH(52, 24, 14, 9), fill(const Color(0xFF22C55E)));
            canvas.drawLine(const Offset(50, 52), const Offset(34, 68), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawLine(const Offset(50, 52), const Offset(66, 68), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawOval(const Rect.fromLTWH(22, 62, 20, 14), fill(const Color(0xFFFBBF24)));
            canvas.drawOval(const Rect.fromLTWH(56, 62, 20, 14), fill(const Color(0xFFFBBF24)));
            canvas.drawOval(const Rect.fromLTWH(22, 62, 20, 14), stroke(const Color(0xFF92400E), 1.8));
            canvas.drawOval(const Rect.fromLTWH(56, 62, 20, 14), stroke(const Color(0xFF92400E), 1.8));
          } else if (retoId == 'remolacha-raiz') {
            // Hojas de nervio rojo fuera y gruesa raíz morada enterrada
            for (final dx in [-10.0, 0.0, 10.0]) {
              canvas.drawLine(const Offset(50, 52), Offset(50 + dx, 24), stroke(const Color(0xFFBE123C), 3.0));
              canvas.drawOval(Rect.fromCenter(center: Offset(50 + dx, 26), width: 10, height: 14), fill(const Color(0xFF15803D)));
            }
            canvas.drawCircle(const Offset(50, 66), 13, fill(const Color(0xFF881337)));
            canvas.drawCircle(const Offset(50, 66), 13, stroke(const Color(0xFF4C0519), 2.0));
          } else if (retoId == 'cebolla-bulbo') {
            // Bulbo dorado enterrado con hojas tubulares verdes asomando arriba
            canvas.drawLine(const Offset(46, 52), const Offset(40, 20), stroke(const Color(0xFF16A34A), 3.8));
            canvas.drawLine(const Offset(50, 52), const Offset(50, 18), stroke(const Color(0xFF22C55E), 4.0));
            canvas.drawLine(const Offset(54, 52), const Offset(60, 20), stroke(const Color(0xFF16A34A), 3.8));
            canvas.drawCircle(const Offset(50, 66), 13, fill(const Color(0xFFD97706)));
            canvas.drawCircle(const Offset(50, 66), 13, stroke(const Color(0xFF78350F), 2.0));
          } else {
            // Cultivos de parte aérea (espigas de trigo, arbusto de algodón o rama de olivo)
            canvas.save();
            canvas.translate(50, 34);
            canvas.scale(0.46, 0.46);
            canvas.translate(-50, -50);
            const _PintorNuevoJuego()._dibujarIcono(canvas, retoId);
            canvas.restore();
            canvas.drawLine(const Offset(50, 52), const Offset(40, 74), stroke(const Color(0xFFFDE68A), 2.2));
            canvas.drawLine(const Offset(50, 52), const Offset(60, 74), stroke(const Color(0xFFFDE68A), 2.2));
          }
        } else if (modo == 1) {
          // Lupa de interior y reserva específica de cada planta
          canvas.drawCircle(const Offset(50, 50), 36, fill(Colors.white));
          canvas.drawCircle(const Offset(50, 50), 36, stroke(const Color(0xFFD97706), 2.5));
          if (retoId == 'patata-tuberculo') {
            // Gránulos ovalados de almidón con anillos de crecimiento dentro de las células de la patata
            for (final (gx, gy) in [(36.0, 42.0), (62.0, 40.0), (48.0, 60.0)]) {
              canvas.drawOval(Rect.fromCenter(center: Offset(gx, gy), width: 20, height: 14), fill(const Color(0xFFFEF9C3)));
              canvas.drawOval(Rect.fromCenter(center: Offset(gx, gy), width: 20, height: 14), stroke(const Color(0xFFD97706), 2.0));
              canvas.drawOval(Rect.fromCenter(center: Offset(gx - 2, gy), width: 10, height: 7), stroke(const Color(0xFFF59E0B), 1.4));
            }
          } else if (retoId == 'remolacha-raiz') {
            // Corte transversal morado con anillos concéntricos y cristales brillantes de sacarosa (azúcar)
            canvas.drawCircle(const Offset(50, 50), 24, fill(const Color(0xFF881337)));
            for (final r in [18.0, 12.0, 6.0]) {
              canvas.drawCircle(const Offset(50, 50), r, stroke(const Color(0xFFFDA4AF), 2.0));
            }
          } else if (retoId == 'cebolla-bulbo') {
            // Túnicas carnosas concéntricas blancas del bulbo de cebolla
            canvas.drawCircle(const Offset(50, 50), 25, fill(const Color(0xFFD97706)));
            canvas.drawCircle(const Offset(50, 50), 22, fill(const Color(0xFFFFFBEB)));
            for (final r in [17.0, 12.0, 6.0]) {
              canvas.drawCircle(const Offset(50, 50), r, stroke(const Color(0xFFF59E0B), 2.2));
            }
          } else if (retoId == 'trigo-harina') {
            // Grano de trigo en sección mostrando el endospermo blanco harinoso y el germen dorado
            final grano = Path()
              ..moveTo(50, 24)
              ..cubicTo(72, 30, 72, 70, 50, 76)
              ..cubicTo(28, 70, 28, 30, 50, 24)
              ..close();
            canvas.drawPath(grano, fill(const Color(0xFFD97706)));
            canvas.drawPath(grano, stroke(const Color(0xFF78350F), 2.2));
            canvas.drawOval(const Rect.fromLTWH(37, 30, 26, 38), fill(const Color(0xFFFFFBEB)));
            canvas.drawOval(const Rect.fromLTWH(44, 56, 12, 12), fill(const Color(0xFFFACC15)));
          } else if (retoId == 'algodon-fibra') {
            // Semilla central rodeada de larguísimas hebras blancas de celulosa bajo la lupa
            for (int i = 0; i < 16; i++) {
              final a = i * math.pi / 8;
              canvas.drawLine(
                Offset(50 + math.cos(a) * 6, 50 + math.sin(a) * 6),
                Offset(50 + math.cos(a) * 26, 50 + math.sin(a) * 26),
                stroke(const Color(0xFF94A3B8), 2.0),
              );
            }
            canvas.drawCircle(const Offset(50, 50), 8, fill(const Color(0xFF451A03)));
          } else {
            // Aceituna cortada mostrando la pulpa verde cargada de gotitas de aceite y el hueso leñoso central
            canvas.drawOval(const Rect.fromLTWH(28, 24, 44, 52), fill(const Color(0xFF65A30D)));
            canvas.drawOval(const Rect.fromLTWH(28, 24, 44, 52), stroke(const Color(0xFF365314), 2.2));
            canvas.drawOval(const Rect.fromLTWH(42, 34, 16, 32), fill(const Color(0xFF78350F)));
            for (final (ox, oy) in [(35.0, 42.0), (35.0, 54.0), (65.0, 44.0), (64.0, 56.0)]) {
              canvas.drawCircle(Offset(ox, oy), 3.2, fill(const Color(0xFFFACC15)));
            }
          }
        } else {
          // Modo 2: Recurso obtenido en la despensa o taller a partir de esa planta
          canvas.drawRRect(marco, fill(const Color(0xFFF8FAFC)));
          canvas.drawRRect(marco, stroke(const Color(0xFF0284C7), 1.8));
          if (retoId == 'patata-tuberculo') {
            // Plato con patatas asadas/cocidas ricas en energía y almidón
            canvas.drawOval(const Rect.fromLTWH(18, 52, 64, 24), fill(const Color(0xFFE2E8F0)));
            canvas.drawOval(const Rect.fromLTWH(18, 52, 64, 24), stroke(const Color(0xFF64748B), 2.0));
            canvas.drawOval(const Rect.fromLTWH(28, 40, 24, 18), fill(const Color(0xFFFBBF24)));
            canvas.drawOval(const Rect.fromLTWH(48, 42, 24, 18), fill(const Color(0xFFFDE047)));
            canvas.drawOval(const Rect.fromLTWH(28, 40, 24, 18), stroke(const Color(0xFF92400E), 1.8));
            canvas.drawOval(const Rect.fromLTWH(48, 42, 24, 18), stroke(const Color(0xFF92400E), 1.8));
          } else if (retoId == 'remolacha-raiz') {
            // Azucarero y terrones blancos de azúcar obtenidos de la remolacha azucarera
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 48, 22, 22), const Radius.circular(4)), fill(Colors.white));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 48, 22, 22), const Radius.circular(4)), stroke(const Color(0xFF94A3B8), 2.0));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(50, 48, 22, 22), const Radius.circular(4)), fill(Colors.white));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(50, 48, 22, 22), const Radius.circular(4)), stroke(const Color(0xFF94A3B8), 2.0));
            canvas.drawCircle(const Offset(50, 32), 10, fill(const Color(0xFF881337)));
          } else if (retoId == 'cebolla-bulbo') {
            // Aros blancos y dorados de cebolla listos para cocinar en la sartén/mesa
            for (final (cx, cy, r) in [(38.0, 52.0, 14.0), (60.0, 48.0, 14.0), (50.0, 62.0, 12.0)]) {
              canvas.drawCircle(Offset(cx, cy), r, stroke(const Color(0xFFD97706), 4.0));
              canvas.drawCircle(Offset(cx, cy), r - 2.5, stroke(const Color(0xFFFFFBEB), 2.5));
            }
          } else if (retoId == 'trigo-harina') {
            // Saco de harina blanca y hogaza dorada de pan crujiente con greña
            canvas.drawOval(const Rect.fromLTWH(24, 38, 52, 34), fill(const Color(0xFFD97706)));
            canvas.drawOval(const Rect.fromLTWH(24, 38, 52, 34), stroke(const Color(0xFF78350F), 2.2));
            for (final x in [38.0, 50.0, 62.0]) {
              canvas.drawLine(Offset(x - 4, 44), Offset(x + 4, 58), stroke(const Color(0xFFFEF3C7), 2.4));
            }
          } else if (retoId == 'algodon-fibra') {
            // Camiseta tejida con hilo de algodón 100 % vegetal
            final camiseta = Path()
              ..moveTo(36, 26)
              ..lineTo(44, 30)
              ..lineTo(56, 30)
              ..lineTo(64, 26)
              ..lineTo(80, 38)
              ..lineTo(72, 48)
              ..lineTo(64, 42)
              ..lineTo(64, 74)
              ..lineTo(36, 74)
              ..lineTo(36, 42)
              ..lineTo(28, 48)
              ..lineTo(20, 38)
              ..close();
            canvas.drawPath(camiseta, fill(Colors.white));
            canvas.drawPath(camiseta, stroke(const Color(0xFF0284C7), 2.2));
          } else {
            // Botella de cristal con aceite de oliva virgen dorado-verdoso
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(45, 20, 10, 16), const Radius.circular(3)), fill(const Color(0xFF84CC16)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 34, 32, 44), const Radius.circular(8)), fill(const Color(0xFFFACC15)));
            canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 34, 32, 44), const Radius.circular(8)), stroke(const Color(0xFF4D7C0F), 2.2));
            canvas.drawOval(const Rect.fromLTWH(44, 48, 12, 16), fill(const Color(0xFF4D7C0F)));
          }
        }
      }
    }
    canvas.restore();
    canvas.restore();
  }

  /// «¿Huesos o caparazón?» (Difícil): dos termómetros, el del aire (o el
  /// agua) y el del animal, al amanecer o al mediodía; o la cámara térmica.
  void _pintarTermometros(Canvas canvas, int modo) {
    final t = _temperaturasGrupos[retoId];
    if (t == null) return;
    const iconos = _PintorNuevoJuego();
    if (modo == 2) {
      // Cámara térmica al amanecer: lo caliente brilla en naranja y lo frío
      // se confunde con el fondo.
      final marco = RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 6, 88, 92),
        const Radius.circular(12),
      );
      canvas.drawRRect(marco, Paint()..color = const Color(0xFF1E3A8A));
      const caja = Rect.fromLTWH(14, 14, 72, 76);
      canvas.saveLayer(caja, Paint());
      canvas.save();
      canvas.translate(14, 14);
      canvas.scale(.72, .76);
      iconos._dibujarIcono(canvas, retoId);
      canvas.restore();
      final caliente = t.cuerpoAmanecer >= 30;
      canvas.drawRect(
        caja,
        Paint()
          ..blendMode = BlendMode.srcIn
          ..shader = RadialGradient(
            colors: caliente
                ? const [Color(0xFFFEF08A), Color(0xFFF97316), Color(0xFFDC2626)]
                : const [Color(0xFF3B82F6), Color(0xFF2563EB), Color(0xFF1D4ED8)],
          ).createShader(caja),
      );
      canvas.restore();
      return;
    }
    final mediodia = modo == 1;
    final ambiente = mediodia ? t.ambienteMediodia : t.ambienteAmanecer;
    final cuerpo = mediodia ? t.cuerpoMediodia : t.cuerpoAmanecer;
    final marco = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6, 6, 88, 92),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      marco,
      Paint()
        ..color = mediodia ? const Color(0xFFFEF3C7) : const Color(0xFFE0E7FF),
    );
    if (mediodia) {
      iconos._solito(canvas, const Offset(50, 16), 5);
    } else {
      iconos._lunita(canvas, const Offset(50, 16), 6);
    }
    void numero(double x, int grados, Color color) {
      final texto = TextPainter(
        text: TextSpan(
          text: '$grados°',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(canvas, Offset(x - texto.width / 2, 26));
    }

    // A la izquierda, el aire o el agua; a la derecha, el animal.
    const colorAmbiente = Color(0xFF0EA5E9);
    final colorCuerpo = cuerpo >= 30
        ? const Color(0xFFDC2626)
        : const Color(0xFF2563EB);
    numero(28, ambiente, const Color(0xFF0369A1));
    numero(70, cuerpo, colorCuerpo);
    iconos._termometro(canvas, 28, 42, 70, ambiente / 45, colorAmbiente, 9);
    iconos._termometro(canvas, 70, 42, 70, cuerpo / 45, colorCuerpo, 9);
    // Debajo de cada uno, de qué es: una gota de agua o una nube de aire, y
    // el propio animal.
    if (t.enAgua) {
      canvas.drawPath(
        Path()
          ..moveTo(28, 82)
          ..quadraticBezierTo(22, 90, 28, 94)
          ..quadraticBezierTo(34, 90, 28, 82),
        Paint()..color = colorAmbiente,
      );
    } else {
      final nube = Paint()..color = const Color(0xFF94A3B8);
      canvas.drawCircle(const Offset(24, 90), 4, nube);
      canvas.drawCircle(const Offset(30, 88), 5, nube);
      canvas.drawCircle(const Offset(35, 91), 3.5, nube);
    }
    canvas.save();
    canvas.translate(61, 83);
    canvas.scale(.18, .16);
    iconos._dibujarIcono(canvas, retoId);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorLaboratorioInteractivo oldDelegate) =>
      oldDelegate.colores != colores ||
      oldDelegate.actividadId != actividadId ||
      oldDelegate.nivel != nivel ||
      oldDelegate.retoId != retoId ||
      oldDelegate.respuestaId != respuestaId ||
      oldDelegate.modo != modo;
}

/// Temperaturas de «¿Huesos o caparazón?» (Difícil), en grados: las del aire
/// (o el agua) y las del animal, al amanecer y al mediodía.
typedef _Temperaturas = ({
  int ambienteAmanecer,
  int cuerpoAmanecer,
  int ambienteMediodia,
  int cuerpoMediodia,
  bool enAgua,
});

const Map<String, _Temperaturas> _temperaturasGrupos = {
  'oso-pardo': (ambienteAmanecer: 8, cuerpoAmanecer: 37, ambienteMediodia: 26, cuerpoMediodia: 37, enAgua: false),
  'buho-nocturno': (ambienteAmanecer: 6, cuerpoAmanecer: 40, ambienteMediodia: 24, cuerpoMediodia: 40, enAgua: false),
  'lagartija-sol': (ambienteAmanecer: 8, cuerpoAmanecer: 9, ambienteMediodia: 26, cuerpoMediodia: 34, enAgua: false),
  'trucha-arroyo': (ambienteAmanecer: 9, cuerpoAmanecer: 9, ambienteMediodia: 13, cuerpoMediodia: 13, enAgua: true),
  'rana-charca': (ambienteAmanecer: 10, cuerpoAmanecer: 10, ambienteMediodia: 21, cuerpoMediodia: 21, enAgua: true),
  'saltamontes-prado': (ambienteAmanecer: 8, cuerpoAmanecer: 9, ambienteMediodia: 26, cuerpoMediodia: 32, enAgua: false),
};
