part of '../dibujos_nuevos_juegos.dart';

extension on _PintorNuevoJuego {
  /// Iconos de la polinización y las semillas. Devuelve `false` si [id] no es de esta sección.
  bool _iconoPolinizacion(Canvas c, String id) {
    switch (id) {
      // ==================== POLINIZACIÓN Y SEMILLAS ====================
      case 'flor-caliz-corola':
        // Emblema botánico de la envoltura floral: copa protectora (cáliz) y abanico de pétalos (corola)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFFDA4AF), 2),
        );
        // Abanico de 3 pétalos superiores con degradado y venas
        for (final (dx, dy, ang) in [
          (-15.0, -4.0, -0.42),
          (15.0, -4.0, 0.42),
          (0.0, -10.0, 0.0),
        ]) {
          c.save();
          c.translate(50 + dx, 46 + dy);
          c.rotate(ang);
          final pet = Path()
            ..moveTo(0, 14)
            ..cubicTo(-18, 4, -16, -20, 0, -24)
            ..cubicTo(16, -20, 18, 4, 0, 14)
            ..close();
          c.drawPath(
            pet,
            _fillGrad(const Rect.fromLTWH(-18, -24, 36, 38), const [
              Color(0xFFFB7185),
              Color(0xFFE11D48),
            ]),
          );
          c.drawPath(pet, _stroke(const Color(0xFF9F1239), 1.8));
          c.drawLine(
            const Offset(0, 10),
            const Offset(0, -16),
            _stroke(const Color(0xFFFFE4E6), 1.4),
          );
          c.restore();
        }
        // Copa verde inferior del cáliz abrazando la corola
        final copaCaliz = Path()
          ..moveTo(50, 74)
          ..quadraticBezierTo(26, 68, 22, 46)
          ..quadraticBezierTo(36, 56, 50, 58)
          ..quadraticBezierTo(64, 56, 78, 46)
          ..quadraticBezierTo(74, 68, 50, 74)
          ..close();
        c.drawPath(copaCaliz, _fill(const Color(0xFF16A34A)));
        c.drawPath(copaCaliz, _stroke(const Color(0xFF14532D), 2.0));
        c.drawLine(
          const Offset(50, 74),
          const Offset(50, 86),
          _stroke(const Color(0xFF15803D), 4.5),
        );
        break;

      case 'petalo-color':
      case 'petalos-colores':
        // Dos láminas de pétalos aterciopelados aislados con guías de néctar y gotitas aromáticas
        _sombraSuelo(c, 50, 84, 52, 8);
        for (final (cx, cy, ang, col1, col2) in [
          (38.0, 50.0, -0.28, const Color(0xFFF472B6), const Color(0xFFDB2777)),
          (60.0, 48.0, 0.24, const Color(0xFFFB7185), const Color(0xFFE11D48)),
        ]) {
          c.save();
          c.translate(cx, cy);
          c.rotate(ang);
          final lamina = Path()
            ..moveTo(0, 28)
            ..cubicTo(-24, 14, -26, -18, -8, -28)
            ..quadraticBezierTo(0, -22, 8, -28)
            ..cubicTo(26, -18, 24, 14, 0, 28)
            ..close();
          c.drawPath(
            lamina,
            _fillGrad(const Rect.fromLTWH(-26, -28, 52, 56), [col1, col2]),
          );
          c.drawPath(lamina, _stroke(const Color(0xFF881337), 2.2));
          // Uña basal clara y venas guía de néctar
          c.drawOval(
            const Rect.fromLTWH(-6, 14, 12, 12),
            _fill(const Color(0xFFFEF08A)),
          );
          for (final vx in [-10.0, -4.0, 0.0, 4.0, 10.0]) {
            c.drawLine(
              Offset(vx * 0.3, 18),
              Offset(vx, -14),
              _stroke(const Color(0xFFFFE4E6).withValues(alpha: 0.75), 1.6),
            );
          }
          c.restore();
        }
        // Ondas de aroma suave arriba
        c.drawArc(
          const Rect.fromLTWH(38, 10, 14, 10),
          math.pi,
          math.pi,
          false,
          _stroke(const Color(0xFFF472B6), 2.0),
        );
        c.drawArc(
          const Rect.fromLTWH(54, 12, 14, 10),
          math.pi,
          math.pi,
          false,
          _stroke(const Color(0xFFF472B6), 2.0),
        );
        break;

      case 'sepalo-verde':
      case 'sepalos-verdes':
        // Capullo floral arropado por las hojitas verdes (sépalos) con gotas de rocío
        _sombraSuelo(c, 50, 88, 36, 7);
        c.drawLine(
          const Offset(50, 64),
          const Offset(50, 88),
          _stroke(const Color(0xFF15803D), 6),
        );
        // Receptáculo engrosado en la base
        c.drawOval(
          const Rect.fromLTWH(38, 58, 24, 12),
          _fill(const Color(0xFF166534)),
        );
        // Capullo cerrado asomando apenas en la punta
        final capullo = Path()
          ..moveTo(50, 16)
          ..cubicTo(68, 26, 66, 52, 50, 62)
          ..cubicTo(34, 52, 32, 26, 50, 16)
          ..close();
        c.drawPath(capullo, _fill(const Color(0xFFFBCFE8)));
        c.drawPath(capullo, _stroke(const Color(0xFFBE185D), 2.0));
        // Sépalos verdes puntiagudos con nervios abrazando el capullo
        final sepIzq = Path()
          ..moveTo(50, 64)
          ..cubicTo(22, 58, 18, 32, 34, 18)
          ..quadraticBezierTo(40, 42, 50, 60)
          ..close();
        final sepDer = Path()
          ..moveTo(50, 64)
          ..cubicTo(78, 58, 82, 32, 66, 18)
          ..quadraticBezierTo(60, 42, 50, 60)
          ..close();
        final sepCen = Path()
          ..moveTo(50, 64)
          ..quadraticBezierTo(42, 44, 50, 24)
          ..quadraticBezierTo(58, 44, 50, 64)
          ..close();
        c.drawPath(sepIzq, _fill(const Color(0xFF16A34A)));
        c.drawPath(sepDer, _fill(const Color(0xFF16A34A)));
        c.drawPath(sepCen, _fill(const Color(0xFF22C55E)));
        c.drawPath(sepIzq, _stroke(const Color(0xFF14532D), 2.2));
        c.drawPath(sepDer, _stroke(const Color(0xFF14532D), 2.2));
        c.drawPath(sepCen, _stroke(const Color(0xFF14532D), 2.0));
        // Gotita de rocío resbalando por el sépalo exterior
        c.drawCircle(const Offset(26, 42), 3.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(25, 41), 1.2, _fill(Colors.white));
        break;

      case 'flor-estambres':
        // Emblema del androceo (órgano masculino): abanico de 3 estambres esbeltos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF9C3)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFFDE047), 2),
        );
        for (final (xTop, yTop) in [(30.0, 34.0), (50.0, 26.0), (70.0, 34.0)]) {
          final fil = Path()
            ..moveTo(50, 78)
            ..quadraticBezierTo((50 + xTop) / 2, 56, xTop, yTop);
          c.drawPath(fil, _stroke(const Color(0xFF65A30D), 3.5));
          c.drawOval(
            Rect.fromCenter(
              center: Offset(xTop - 4, yTop),
              width: 10,
              height: 14,
            ),
            _fill(const Color(0xFFF59E0B)),
          );
          c.drawOval(
            Rect.fromCenter(
              center: Offset(xTop + 4, yTop),
              width: 10,
              height: 14,
            ),
            _fill(const Color(0xFFF59E0B)),
          );
          c.drawOval(
            Rect.fromCenter(
              center: Offset(xTop - 4, yTop),
              width: 10,
              height: 14,
            ),
            _stroke(const Color(0xFFB45309), 1.8),
          );
          c.drawOval(
            Rect.fromCenter(
              center: Offset(xTop + 4, yTop),
              width: 10,
              height: 14,
            ),
            _stroke(const Color(0xFFB45309), 1.8),
          );
        }
        break;

      case 'antena-polen':
      case 'filamento-antera':
        // Pareja de filamentos flexibles sosteniendo anteras bilobuladas con su surco central
        _sombraSuelo(c, 50, 86, 40, 7);
        for (final (bx, tx, ty) in [(44.0, 36.0, 30.0), (56.0, 62.0, 24.0)]) {
          final fil = Path()
            ..moveTo(bx, 84)
            ..quadraticBezierTo(bx + (tx - bx) * 0.4, 54, tx, ty);
          c.drawPath(fil, _stroke(const Color(0xFF84CC16), 4.5));
          c.drawPath(fil, _stroke(const Color(0xFF3F6212), 1.4));
          // Dos tecas (bolsitas) unidas en la punta
          c.drawOval(
            Rect.fromCenter(center: Offset(tx - 6, ty), width: 13, height: 20),
            _fill(const Color(0xFFFBBF24)),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(tx + 6, ty), width: 13, height: 20),
            _fill(const Color(0xFFF59E0B)),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(tx - 6, ty), width: 13, height: 20),
            _stroke(const Color(0xFF92400E), 2.0),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(tx + 6, ty), width: 13, height: 20),
            _stroke(const Color(0xFF92400E), 2.0),
          );
          c.drawLine(
            Offset(tx - 6, ty - 6),
            Offset(tx - 6, ty + 6),
            _stroke(const Color(0xFFB45309), 1.5),
          );
          c.drawLine(
            Offset(tx + 6, ty - 6),
            Offset(tx + 6, ty + 6),
            _stroke(const Color(0xFFB45309), 1.5),
          );
        }
        break;

      case 'saco-polinico':
      case 'granos-polen':
        // Corte de un saco polínico abierto soltando granos microscópicos de polen con relieve
        _sombraSuelo(c, 50, 86, 48, 7);
        // Saco abierto en dos valvas en la parte inferior
        final saco = Path()
          ..moveTo(20, 64)
          ..quadraticBezierTo(34, 82, 50, 74)
          ..quadraticBezierTo(66, 82, 80, 64)
          ..quadraticBezierTo(68, 48, 50, 56)
          ..quadraticBezierTo(32, 48, 20, 64)
          ..close();
        c.drawPath(saco, _fill(const Color(0xFFD97706)));
        c.drawPath(saco, _stroke(const Color(0xFF78350F), 2.4));
        c.drawOval(
          const Rect.fromLTWH(28, 56, 20, 12),
          _fill(const Color(0xFFFEF08A)),
        );
        c.drawOval(
          const Rect.fromLTWH(52, 56, 20, 12),
          _fill(const Color(0xFFFEF08A)),
        );
        // Granos de polen esféricos con textura microscópica flotando arriba
        for (final (gx, gy, r) in [
          (32.0, 36.0, 7.5),
          (50.0, 24.0, 9.0),
          (68.0, 34.0, 7.5),
          (44.0, 46.0, 6.0),
          (58.0, 48.0, 6.0),
        ]) {
          for (int i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            c.drawLine(
              Offset(gx + math.cos(a) * (r - 1), gy + math.sin(a) * (r - 1)),
              Offset(
                gx + math.cos(a) * (r + 2.5),
                gy + math.sin(a) * (r + 2.5),
              ),
              _stroke(const Color(0xFFD97706), 1.8),
            );
          }
          c.drawCircle(Offset(gx, gy), r, _fill(const Color(0xFFFACC15)));
          c.drawCircle(
            Offset(gx, gy),
            r,
            _stroke(const Color(0xFFB45309), 1.8),
          );
          c.drawCircle(
            Offset(gx - r * 0.3, gy - r * 0.3),
            r * 0.28,
            _fill(Colors.white.withValues(alpha: 0.7)),
          );
        }
        break;

      case 'flor-pistilo':
        // Emblema del gineceo (órgano femenino central) con estigma trilobulado, estilo y ovario
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFF86EFAC), 2),
        );
        final embPistilo = Path()
          ..moveTo(45, 24)
          ..lineTo(45, 44)
          ..cubicTo(28, 52, 28, 76, 50, 78)
          ..cubicTo(72, 76, 72, 52, 55, 44)
          ..lineTo(55, 24)
          ..close();
        c.drawPath(
          embPistilo,
          _fillGrad(const Rect.fromLTWH(28, 22, 44, 58), const [
            Color(0xFF4ADE80),
            Color(0xFF16A34A),
          ]),
        );
        c.drawPath(embPistilo, _stroke(const Color(0xFF14532D), 2.5));
        c.drawOval(
          const Rect.fromLTWH(38, 18, 24, 9),
          _fill(const Color(0xFF86EFAC)),
        );
        c.drawOval(
          const Rect.fromLTWH(38, 18, 24, 9),
          _stroke(const Color(0xFF14532D), 2.0),
        );
        break;

      case 'ovario-flor':
      case 'ovario-fruto':
        // Cámara basal abombada en corte longitudinal mostrando la placenta central y los óvulos perlados
        _sombraSuelo(c, 50, 88, 42, 7);
        c.drawLine(
          const Offset(50, 78),
          const Offset(50, 90),
          _stroke(const Color(0xFF15803D), 6),
        );
        // Pared externa e interna de la cámara
        c.drawOval(
          const Rect.fromLTWH(22, 26, 56, 54),
          _fill(const Color(0xFF16A34A)),
        );
        c.drawOval(
          const Rect.fromLTWH(22, 26, 56, 54),
          _stroke(const Color(0xFF14532D), 2.6),
        );
        c.drawOval(
          const Rect.fromLTWH(30, 34, 40, 38),
          _fill(const Color(0xFFF0FDF4)),
        );
        c.drawOval(
          const Rect.fromLTWH(30, 34, 40, 38),
          _stroke(const Color(0xFF86EFAC), 1.8),
        );
        // Tabique central y 6 óvulos nacarados unidos por su funículo
        c.drawLine(
          const Offset(50, 35),
          const Offset(50, 71),
          _stroke(const Color(0xFF4ADE80), 3.0),
        );
        for (final y in [43.0, 53.0, 63.0]) {
          c.drawLine(
            Offset(50, y),
            Offset(41, y),
            _stroke(const Color(0xFF22C55E), 1.8),
          );
          c.drawLine(
            Offset(50, y),
            Offset(59, y),
            _stroke(const Color(0xFF22C55E), 1.8),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(40, y), width: 10, height: 7),
            _fill(const Color(0xFFFEF9C3)),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(60, y), width: 10, height: 7),
            _fill(const Color(0xFFFEF9C3)),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(40, y), width: 10, height: 7),
            _stroke(const Color(0xFFD97706), 1.5),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(60, y), width: 10, height: 7),
            _stroke(const Color(0xFFD97706), 1.5),
          );
        }
        break;

      case 'estigma-cuello':
        // Cuello estilizado (estilo) y cabeza lobulada pegajosa (estigma) atrapando polen con tubo polínico
        _sombraSuelo(c, 50, 88, 34, 6);
        final cuello = Path()
          ..moveTo(41, 84)
          ..quadraticBezierTo(44, 56, 43, 30)
          ..lineTo(57, 30)
          ..quadraticBezierTo(56, 56, 59, 84)
          ..close();
        c.drawPath(
          cuello,
          _fillGrad(const Rect.fromLTWH(40, 30, 20, 54), const [
            Color(0xFF86EFAC),
            Color(0xFF22C55E),
          ]),
        );
        c.drawPath(cuello, _stroke(const Color(0xFF15803D), 2.4));
        // Tres lóbulos superiores del estigma con gotitas brillantes
        for (final (lx, ly) in [(36.0, 26.0), (64.0, 26.0), (50.0, 22.0)]) {
          c.drawOval(
            Rect.fromCenter(center: Offset(lx, ly), width: 22, height: 14),
            _fill(const Color(0xFF4ADE80)),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(lx, ly), width: 22, height: 14),
            _stroke(const Color(0xFF14532D), 2.2),
          );
        }
        // Tubo polínico dorado bajando por el interior del estilo desde un grano de polen
        c.drawLine(
          const Offset(50, 20),
          const Offset(50, 76),
          _stroke(const Color(0xFFFACC15), 2.5),
        );
        for (final p in [
          const Offset(36, 21),
          const Offset(50, 17),
          const Offset(63, 22),
        ]) {
          c.drawCircle(p, 4.2, _fill(const Color(0xFFFACC15)));
          c.drawCircle(p, 4.2, _stroke(const Color(0xFFB45309), 1.5));
        }
        break;

      case 'semilla-viajera':
      case 'viaje-viento':
        // Emblema de ráfagas de viento arremolinadas en el cielo
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        for (final y in [34.0, 50.0, 66.0]) {
          final rafaga = Path()
            ..moveTo(20, y)
            ..quadraticBezierTo(50, y - 8, 74, y)
            ..quadraticBezierTo(82, y + 4, 72, y + 8);
          c.drawPath(rafaga, _stroke(const Color(0xFF0284C7), 3.5));
        }
        break;

      case 'diente-leon':
        // Semilla de diente de león con paracaídas blanco
        c.drawCircle(const Offset(50, 50), 40, _fill(const Color(0xFFBAE6FD)));
        c.drawOval(
          const Rect.fromLTWH(46, 68, 8, 14),
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(50, 68),
          const Offset(50, 40),
          _stroke(const Color(0xFF64748B), 2.2),
        );
        for (double a = -math.pi * 0.85; a <= -math.pi * 0.15; a += 0.22) {
          final dest = Offset(50 + math.cos(a) * 26, 40 + math.sin(a) * 24);
          c.drawLine(const Offset(50, 40), dest, _stroke(Colors.white, 2.2));
          c.drawCircle(dest, 2.5, _fill(Colors.white));
        }
        break;

      case 'samara-arce':
        // Sámara alada de arce (helicóptero)
        final alaArce = Path()
          ..moveTo(32, 64)
          ..quadraticBezierTo(44, 24, 82, 26)
          ..quadraticBezierTo(78, 54, 32, 64);
        c.drawPath(alaArce, _fill(const Color(0xFFF59E0B)));
        c.drawPath(alaArce, _stroke(const Color(0xFF92400E), 2.5));
        c.drawCircle(const Offset(30, 64), 8, _fill(const Color(0xFF78350F)));
        break;

      case 'viaje-agua':
        // Emblema de olas de río y mar en movimiento
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        for (final y in [38.0, 54.0, 70.0]) {
          final ola = Path()
            ..moveTo(18, y)
            ..quadraticBezierTo(34, y - 12, 50, y)
            ..quadraticBezierTo(66, y + 12, 82, y);
          c.drawPath(ola, _stroke(const Color(0xFF0284C7), 4));
        }
        break;

      case 'coco-costa':
      case 'coco-playa':
        // Coco fibroso marrón con sus tres poros germinativos
        c.drawCircle(const Offset(50, 50), 26, _fill(const Color(0xFF78350F)));
        c.drawCircle(
          const Offset(50, 50),
          26,
          _stroke(const Color(0xFF451A03), 3),
        );
        c.drawCircle(const Offset(43, 42), 3, _fill(const Color(0xFF292524)));
        c.drawCircle(const Offset(53, 40), 3, _fill(const Color(0xFF292524)));
        c.drawCircle(const Offset(48, 50), 3, _fill(const Color(0xFF292524)));
        break;

      case 'nenufar-semilla':
      case 'nenufar-charca':
        // Hoja flotante de nenúfar con semilla en el agua
        c.drawOval(
          const Rect.fromLTWH(16, 44, 68, 32),
          _fill(const Color(0xFF22C55E)),
        );
        c.drawCircle(const Offset(50, 54), 9, _fill(const Color(0xFFFDE047)));
        break;

      case 'viaje-animal':
        // Emblema de ave y pelaje dispersando semillas (distinto de las cerezas)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawOval(
          const Rect.fromLTWH(24, 42, 34, 24),
          _fill(const Color(0xFFE11D48)),
        );
        c.drawCircle(const Offset(58, 38), 11, _fill(const Color(0xFFE11D48)));
        final picoDisp = Path()
          ..moveTo(68, 35)
          ..lineTo(82, 39)
          ..lineTo(68, 43)
          ..close();
        c.drawPath(picoDisp, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(78, 46), 4, _fill(const Color(0xFF16A34A)));
        _ojo(c, 60, 36, 2.2);
        break;

      case 'cereza-pajaro':
      case 'cereza-ave':
        // Dos cerezas rojas brillantes con rabito y hoja
        c.drawLine(
          const Offset(36, 62),
          const Offset(52, 22),
          _stroke(const Color(0xFF15803D), 3),
        );
        c.drawLine(
          const Offset(66, 62),
          const Offset(52, 22),
          _stroke(const Color(0xFF15803D), 3),
        );
        c.drawCircle(const Offset(34, 66), 14, _fill(const Color(0xFFE11D48)));
        c.drawCircle(const Offset(66, 66), 14, _fill(const Color(0xFFE11D48)));
        c.drawCircle(
          const Offset(30, 62),
          3,
          _fill(Colors.white.withValues(alpha: 0.7)),
        );
        c.drawCircle(
          const Offset(62, 62),
          3,
          _fill(Colors.white.withValues(alpha: 0.7)),
        );
        break;

      case 'cadillo-pelo':
      case 'cadillo-gancho':
        // Cadillo espinoso con ganchitos tipo velcro
        c.drawCircle(const Offset(50, 52), 20, _fill(const Color(0xFF65A30D)));
        for (int i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          final p1 = Offset(50 + math.cos(a) * 20, 52 + math.sin(a) * 20);
          final p2 = Offset(50 + math.cos(a) * 32, 52 + math.sin(a) * 32);
          c.drawLine(p1, p2, _stroke(const Color(0xFF3F6212), 2.8));
          c.drawCircle(p2, 2.5, _fill(const Color(0xFF3F6212)));
        }
        break;

      case 'bellota-ardilla':
        // Provisional: bellota con capuchón y una ardilla que la guarda.
        c.drawOval(
          const Rect.fromLTWH(14, 40, 34, 44),
          _fill(const Color(0xFFC2410C)),
        );
        c.drawCircle(const Offset(30, 34), 14, _fill(const Color(0xFFEA580C)));
        c.drawCircle(const Offset(36, 30), 2.5, _fill(const Color(0xFF1C1917)));
        c.drawOval(
          const Rect.fromLTWH(4, 22, 18, 46),
          _fill(const Color(0xFFF97316)),
        );
        c.drawOval(
          const Rect.fromLTWH(56, 44, 26, 34),
          _fill(const Color(0xFFB45309)),
        );
        c.drawArc(
          const Rect.fromLTWH(53, 36, 32, 22),
          math.pi,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(69, 36),
          const Offset(69, 28),
          _stroke(const Color(0xFF78350F), 3),
        );
        c.drawLine(
          const Offset(10, 88),
          const Offset(90, 88),
          _stroke(const Color(0xFF8D6E63), 4),
        );
        break;

      case 'planta-angiosperma':
        // Emblema de flor vistosa + fruto protegiendo semillas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFF1F2)));
        c.drawCircle(const Offset(36, 46), 16, _fill(const Color(0xFFF43F5E)));
        c.drawCircle(const Offset(36, 46), 6, _fill(const Color(0xFFFACC15)));
        c.drawCircle(const Offset(64, 54), 16, _fill(const Color(0xFFEF4444)));
        c.drawOval(
          const Rect.fromLTWH(56, 46, 16, 16),
          _fill(const Color(0xFFFEF9C3)),
        );
        c.drawCircle(const Offset(64, 54), 3, _fill(const Color(0xFF451A03)));
        break;

      case 'manzano-flor':
      case 'manzano-fruto':
        // Rama de manzano con hojas verdes y manzanas madurando
        c.drawLine(
          const Offset(16, 44),
          const Offset(84, 34),
          _stroke(const Color(0xFF78350F), 5),
        );
        c.drawOval(
          const Rect.fromLTWH(24, 22, 22, 12),
          _fill(const Color(0xFF22C55E)),
        );
        c.drawOval(
          const Rect.fromLTWH(58, 18, 22, 12),
          _fill(const Color(0xFF22C55E)),
        );
        c.drawCircle(const Offset(46, 60), 20, _fill(const Color(0xFFEF4444)));
        c.drawCircle(
          const Offset(40, 54),
          4,
          _fill(Colors.white.withValues(alpha: 0.5)),
        );
        break;

      case 'trigo-espiga':
        // Provisional: espiga de trigo con granos y barbas.
        c.drawLine(
          const Offset(50, 94),
          const Offset(50, 22),
          _stroke(const Color(0xFFA16207), 3),
        );
        for (double y = 28; y <= 70; y += 10) {
          for (final lado in [-1.0, 1.0]) {
            final centro = Offset(50 + lado * 8, y);
            c.drawOval(
              Rect.fromCenter(center: centro, width: 12, height: 16),
              _fill(const Color(0xFFEAB308)),
            );
            c.drawLine(
              centro.translate(lado * 4, -6),
              centro.translate(lado * 14, -20),
              _stroke(const Color(0xFFCA8A04), 1.5),
            );
          }
        }
        c.drawLine(
          const Offset(50, 84),
          const Offset(34, 70),
          _stroke(const Color(0xFF65A30D), 3),
        );
        break;

      case 'planta-gimnosperma':
        // Emblema de escama leñosa con piñón alado desnudo (sin fruto)
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        final escamaPina = Path()
          ..moveTo(24, 70)
          ..quadraticBezierTo(50, 20, 76, 70)
          ..close();
        c.drawPath(escamaPina, _fill(const Color(0xFF92400E)));
        c.drawOval(
          const Rect.fromLTWH(42, 46, 16, 20),
          _fill(const Color(0xFFFDE68A)),
        );
        break;

      case 'pino-pina':
      case 'pino-pinonero':
        // Piña leñosa de escamas con agujas de pino
        c.drawLine(
          const Offset(50, 18),
          const Offset(22, 30),
          _stroke(const Color(0xFF15803D), 3),
        );
        c.drawLine(
          const Offset(50, 18),
          const Offset(78, 30),
          _stroke(const Color(0xFF15803D), 3),
        );
        c.drawOval(
          const Rect.fromLTWH(30, 26, 40, 56),
          _fill(const Color(0xFF92400E)),
        );
        for (double y = 36; y <= 70; y += 11) {
          c.drawArc(
            Rect.fromLTWH(32, y - 6, 36, 12),
            0,
            math.pi,
            false,
            _stroke(const Color(0xFF451A03), 2.5),
          );
        }
        break;

      case 'abeto-cono':
      case 'abeto-montana':
        // Rama de abeto con cono erguido hacia arriba y acículas verdes
        c.drawLine(
          const Offset(18, 72),
          const Offset(82, 72),
          _stroke(const Color(0xFF15803D), 5),
        );
        c.drawOval(
          const Rect.fromLTWH(34, 20, 32, 52),
          _fill(const Color(0xFF78350F)),
        );
        for (double y = 30; y <= 60; y += 10) {
          c.drawLine(
            Offset(36, y),
            Offset(64, y),
            _stroke(const Color(0xFF451A03), 2.5),
          );
        }
        break;

      case 'enebro-galbulo':
        // Provisional: rama de enebro con hojas pinchudas y gálbulos azulados.
        c.drawLine(
          const Offset(14, 80),
          const Offset(86, 24),
          _stroke(const Color(0xFF78350F), 4),
        );
        for (double t = 0.1; t < 0.95; t += 0.12) {
          final p = Offset(14 + 72 * t, 80 - 56 * t);
          c.drawLine(
            p,
            p.translate(-10, -8),
            _stroke(const Color(0xFF15803D), 2.5),
          );
          c.drawLine(
            p,
            p.translate(8, 10),
            _stroke(const Color(0xFF15803D), 2.5),
          );
        }
        for (final p in const [
          Offset(36, 50),
          Offset(56, 66),
          Offset(64, 36),
        ]) {
          c.drawCircle(p, 9, _fill(const Color(0xFF4C5C99)));
          c.drawCircle(
            p.translate(-3, -3),
            2.5,
            _fill(Colors.white.withValues(alpha: 0.5)),
          );
        }
        break;

      case 'helecho-espora':
      case 'planta-esporas':
        // Emblema de cápsula esporangio liberando esporas microscópicas
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(const Offset(38, 54), 14, _fill(const Color(0xFFD97706)));
        for (final p in [
          const Offset(58, 36),
          const Offset(70, 44),
          const Offset(64, 58),
          const Offset(74, 64),
        ]) {
          c.drawCircle(p, 4, _fill(const Color(0xFFF59E0B)));
        }
        break;

      case 'helecho-soros':
      case 'helecho-sombra':
        // Hoja de helecho con fila de soros naranjas de esporas
        c.drawLine(
          const Offset(24, 84),
          const Offset(76, 20),
          _stroke(const Color(0xFF15803D), 4),
        );
        for (int i = 1; i <= 5; i++) {
          final t = i / 6.0;
          final cx = 24 + (76 - 24) * t;
          final cy = 84 + (20 - 84) * t;
          c.drawOval(
            Rect.fromCenter(
              center: Offset(cx - 12, cy - 4),
              width: 20,
              height: 9,
            ),
            _fill(const Color(0xFF22C55E)),
          );
          c.drawOval(
            Rect.fromCenter(
              center: Offset(cx + 12, cy + 4),
              width: 20,
              height: 9,
            ),
            _fill(const Color(0xFF22C55E)),
          );
          c.drawCircle(
            Offset(cx - 10, cy - 4),
            2.3,
            _fill(const Color(0xFFD97706)),
          );
          c.drawCircle(
            Offset(cx + 10, cy + 4),
            2.3,
            _fill(const Color(0xFFD97706)),
          );
        }
        break;

      case 'musgo-capsula':
      case 'musgo-roca':
        // Roca gris con alfombra de musgo verde y cápsulas de esporas
        c.drawOval(
          const Rect.fromLTWH(16, 56, 68, 28),
          _fill(const Color(0xFF64748B)),
        );
        c.drawOval(
          const Rect.fromLTWH(20, 48, 60, 20),
          _fill(const Color(0xFF22C55E)),
        );
        for (final x in [32.0, 50.0, 68.0]) {
          c.drawLine(
            Offset(x, 50),
            Offset(x, 24),
            _stroke(const Color(0xFF65A30D), 2.2),
          );
          c.drawOval(
            Rect.fromCenter(center: Offset(x, 22), width: 8, height: 11),
            _fill(const Color(0xFFD97706)),
          );
        }
        break;

      default:
        return false;
    }
    return true;
  }
}
