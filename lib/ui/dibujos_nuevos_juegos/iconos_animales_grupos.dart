part of '../dibujos_nuevos_juegos.dart';

extension on _PintorNuevoJuego {
  /// Iconos de los animales según su grupo. Devuelve `false` si [id] no es de esta sección.
  bool _iconoAnimalesGrupos(Canvas c, String id) {
    switch (id) {
      // ==================== ANIMALES GRUPOS ====================
      case 'vertebrado':
      case 'grupo-vertebrado':
        // Emblema de radiografía con columna vertebral articulada, cráneo y costillas brillantes
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 14, 80, 72),
            const Radius.circular(16),
          ),
          _grad(
            const Rect.fromLTWH(10, 14, 80, 72),
            const Color(0xFF0F172A),
            const Color(0xFF1E293B),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 14, 80, 72),
            const Radius.circular(16),
          ),
          _stroke(const Color(0xFF38BDF8), 2.4),
        );
        c.drawLine(
          const Offset(18, 50),
          const Offset(68, 50),
          _stroke(const Color(0xFF38BDF8), 4.5),
        );
        for (double x = 24; x <= 60; x += 9.0) {
          c.drawOval(
            Rect.fromCenter(center: Offset(x, 50), width: 6.5, height: 28),
            _stroke(const Color(0xFFBAE6FD), 2.2),
          );
          c.drawCircle(Offset(x, 50), 3.0, _fill(Colors.white));
        }
        c.drawOval(
          const Rect.fromLTWH(64, 39, 18, 22),
          _fill(const Color(0xFFE0F2FE)),
        );
        c.drawOval(
          const Rect.fromLTWH(64, 39, 18, 22),
          _stroke(const Color(0xFF38BDF8), 2.0),
        );
        c.drawCircle(const Offset(75, 47), 3.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'grupo-invertebrado':
      case 'artropodo':
      case 'inv-artropodo':
        // Emblema detallado de coraza de quitina segmentada y patas articuladas con bisagras visibles
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFF7ED),
            const Color(0xFFFED7AA),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFEA580C), 2.2),
        );
        for (final sign in [-1.0, 1.0]) {
          for (final dy in [-10.0, 4.0]) {
            final pArt = Path()
              ..moveTo(50 + sign * 18, 46 + dy)
              ..lineTo(50 + sign * 33, 36 + dy)
              ..lineTo(50 + sign * 38, 60 + dy);
            c.drawPath(pArt, _stroke(const Color(0xFF7C2D12), 3.6));
            c.drawCircle(
              Offset(50 + sign * 33, 36 + dy),
              3.2,
              _fill(const Color(0xFFFACC15)),
            );
            c.drawCircle(
              Offset(50 + sign * 33, 36 + dy),
              3.2,
              _stroke(const Color(0xFF7C2D12), 1.5),
            );
          }
        }
        final escudoQuitina = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(74, 24, 70, 60)
          ..quadraticBezierTo(50, 82, 30, 60)
          ..quadraticBezierTo(26, 24, 50, 18)
          ..close();
        c.drawPath(
          escudoQuitina,
          _grad(
            const Rect.fromLTWH(26, 18, 48, 64),
            const Color(0xFFFB923C),
            const Color(0xFFC2410C),
          ),
        );
        c.drawPath(escudoQuitina, _stroke(const Color(0xFF7C2D12), 2.2));
        c.drawLine(
          const Offset(33, 38),
          const Offset(67, 38),
          _stroke(const Color(0xFFFEF3C7), 2.2),
        );
        c.drawLine(
          const Offset(31, 52),
          const Offset(69, 52),
          _stroke(const Color(0xFFFEF3C7), 2.2),
        );
        break;

      case 'cangrejo-rio':
      case 'cangrejo-playa':
        // Cangrejo detallado con caparazón festoneado, 8 patas marchadoras articuladas, 2 grandes pinzas dentadas y ojos pedunculados
        _sombraSuelo(c, 50, 85, 36);
        // 4 pares de patas marchadoras articuladas con rodilla marcada
        for (final sign in [-1.0, 1.0]) {
          for (int i = 0; i < 4; i++) {
            final yBase = 48.0 + i * 6.5;
            final xKnee = 50 + sign * (30 + (2 - i) * 3);
            final yKnee = yBase - 5 + i * 2;
            final xTip = 50 + sign * (40 - i * 2);
            final yTip = yBase + 11;
            final pataCang = Path()
              ..moveTo(50 + sign * 20, yBase)
              ..lineTo(xKnee, yKnee)
              ..lineTo(xTip, yTip);
            c.drawPath(pataCang, _stroke(const Color(0xFF7F1D1D), 5.2));
            c.drawPath(pataCang, _stroke(const Color(0xFFDC2626), 3.0));
            c.drawCircle(
              Offset(xKnee, yKnee),
              2.3,
              _fill(const Color(0xFFFCA5A5)),
            );
          }
        }
        // Brazos quelípedos y grandes pinzas abiertas en tenaza
        for (final sign in [-1.0, 1.0]) {
          final brazoPinza = Path()
            ..moveTo(50 + sign * 16, 42)
            ..quadraticBezierTo(50 + sign * 30, 32, 50 + sign * 26, 22);
          c.drawPath(brazoPinza, _stroke(const Color(0xFF7F1D1D), 6.5));
          c.drawPath(brazoPinza, _stroke(const Color(0xFFEF4444), 4.0));
          final pinza = Path()
            ..moveTo(50 + sign * 26, 26)
            ..cubicTo(50 + sign * 38, 22, 50 + sign * 38, 9, 50 + sign * 25, 11)
            ..lineTo(50 + sign * 27, 18)
            ..lineTo(50 + sign * 20, 13)
            ..cubicTo(
              50 + sign * 15,
              17,
              50 + sign * 18,
              26,
              50 + sign * 26,
              26,
            )
            ..close();
          c.drawPath(
            pinza,
            _grad(
              Rect.fromLTWH(50 + sign * 18 - 10, 9, 26, 18),
              const Color(0xFFF87171),
              const Color(0xFFB91C1C),
            ),
          );
          c.drawPath(pinza, _stroke(const Color(0xFF7F1D1D), 2.0));
        }
        // Caparazón ancho esculpido con relieves branquiales
        final caparazonCang = Path()
          ..moveTo(23, 52)
          ..cubicTo(20, 36, 36, 33, 50, 34)
          ..cubicTo(64, 33, 80, 36, 77, 52)
          ..cubicTo(74, 69, 62, 74, 50, 74)
          ..cubicTo(38, 74, 26, 69, 23, 52)
          ..close();
        c.drawPath(
          caparazonCang,
          _grad(
            const Rect.fromLTWH(21, 33, 58, 42),
            const Color(0xFFFB7185),
            const Color(0xFFB91C1C),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(32, 40, 22, 10),
          _fill(Colors.white.withValues(alpha: 0.25)),
        );
        c.drawPath(caparazonCang, _stroke(const Color(0xFF7F1D1D), 2.3));
        // Surcos anatómicos y sonrisa
        c.drawArc(
          const Rect.fromLTWH(38, 52, 24, 14),
          0.2,
          math.pi - 0.4,
          false,
          _stroke(const Color(0xFF7F1D1D), 2.0),
        );
        // Ojos pedunculados sobresaliendo del borde frontal
        for (final ox in [41.0, 59.0]) {
          c.drawLine(
            Offset(ox, 36),
            Offset(ox, 28),
            _stroke(const Color(0xFF991B1B), 3.6),
          );
          _ojo(c, ox, 27);
        }
        break;

      case 'escarabajo-corteza':
        // Escarabajo ciervo detallado: élitros abombados de quitina caoba, pronoto esculpido, 6 patas con tarsos y grandes mandíbulas ramificadas
        _sombraSuelo(c, 50, 86, 28, 6.0);
        // 3 pares de patas articuladas con fémur, tibia y tarso
        for (final sign in [-1.0, 1.0]) {
          for (final (y0, yKnee, yTip) in [
            (42.0, 34.0, 26.0),
            (54.0, 52.0, 58.0),
            (66.0, 72.0, 82.0),
          ]) {
            final pataEsc = Path()
              ..moveTo(50 + sign * 15, y0)
              ..lineTo(50 + sign * 29, yKnee)
              ..lineTo(50 + sign * 35, yTip);
            c.drawPath(pataEsc, _stroke(const Color(0xFF1C1917), 4.2));
            c.drawPath(pataEsc, _stroke(const Color(0xFF78350F), 2.2));
            c.drawCircle(
              Offset(50 + sign * 29, yKnee),
              2.0,
              _fill(const Color(0xFFD97706)),
            );
          }
        }
        // Grandes mandíbulas de ciervo volante con puntas internas
        for (final sign in [-1.0, 1.0]) {
          final mandEsc = Path()
            ..moveTo(50 + sign * 6, 23)
            ..cubicTo(50 + sign * 20, 18, 50 + sign * 22, 8, 50 + sign * 10, 5)
            ..lineTo(50 + sign * 8, 9)
            ..lineTo(50 + sign * 13, 12)
            ..lineTo(50 + sign * 8, 15)
            ..quadraticBezierTo(50 + sign * 12, 19, 50 + sign * 4, 22)
            ..close();
          c.drawPath(
            mandEsc,
            _grad(
              const Rect.fromLTWH(28, 5, 44, 20),
              const Color(0xFF92400E),
              const Color(0xFF451A03),
            ),
          );
          c.drawPath(mandEsc, _stroke(const Color(0xFF1C1917), 1.9));
          // Antena acodada
          c.drawLine(
            Offset(50 + sign * 10, 24),
            Offset(50 + sign * 22, 19),
            _stroke(const Color(0xFF1C1917), 2.0),
          );
        }
        // Cabeza y pronoto torácico ancho
        final pronoto = RRect.fromRectAndRadius(
          const Rect.fromLTWH(33, 27, 34, 16),
          const Radius.circular(7),
        );
        c.drawRRect(
          pronoto,
          _grad(
            const Rect.fromLTWH(33, 27, 34, 16),
            const Color(0xFF57534E),
            const Color(0xFF1C1917),
          ),
        );
        c.drawRRect(pronoto, _stroke(const Color(0xFF0F172A)));
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(38, 19, 24, 11),
            const Radius.circular(5),
          ),
          _fill(const Color(0xFF292524)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(38, 19, 24, 11),
            const Radius.circular(5),
          ),
          _stroke(const Color(0xFF0F172A), 2.0),
        );
        _ojo(c, 41, 24, 2.2);
        _ojo(c, 59, 24, 2.2);
        // Abdomen cubierto por élitros brillantes con escudete triangular y sutura central
        final elitro = RRect.fromRectAndCorners(
          const Rect.fromLTWH(31, 41, 38, 41),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
          bottomLeft: const Radius.circular(20),
          bottomRight: const Radius.circular(20),
        );
        c.drawRRect(
          elitro,
          _grad(
            const Rect.fromLTWH(31, 41, 38, 41),
            const Color(0xFFD97706),
            const Color(0xFF451A03),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(36, 46, 10, 24),
          _fill(Colors.white.withValues(alpha: 0.25)),
        );
        c.drawRRect(elitro, _stroke(const Color(0xFF1C1917), 2.2));
        final escudete = Path()
          ..moveTo(45, 41)
          ..lineTo(55, 41)
          ..lineTo(50, 48)
          ..close();
        c.drawPath(escudete, _fill(const Color(0xFF1C1917)));
        c.drawLine(
          const Offset(50, 47),
          const Offset(50, 81),
          _stroke(const Color(0xFF1C1917), 2.2),
        );
        break;

      case 'vert-ave':
        // Emblema detallado de pluma de vuelo con raquis y barbas suaves
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFE0F2FE),
            const Color(0xFFBAE6FD),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF0284C7), 2.2),
        );
        final pluma = Path()
          ..moveTo(22, 76)
          ..quadraticBezierTo(28, 32, 76, 22)
          ..quadraticBezierTo(66, 66, 22, 76)
          ..close();
        c.drawPath(
          pluma,
          _grad(
            const Rect.fromLTWH(22, 22, 54, 54),
            const Color(0xFF38BDF8),
            const Color(0xFF0284C7),
          ),
        );
        c.drawPath(pluma, _stroke(const Color(0xFF0C4A6E), 2.2));
        c.drawLine(
          const Offset(18, 80),
          const Offset(72, 26),
          _stroke(Colors.white, 3.0),
        );
        break;

      case 'ciguena-nido':
        // Cigüeña blanca detallada: largas patas rojas zancudas, cuello esbelto en S, plumaje blanco con rémiges negras y largo pico rojo
        _sombraSuelo(c, 48, 90, 26, 5.0);
        // Patas largas rojas con articulación tibial y dedos
        for (final (xTop, xKnee, xFoot) in [
          (41.0, 39.0, 37.0),
          (50.0, 52.0, 54.0),
        ]) {
          final pataCig = Path()
            ..moveTo(xTop, 60)
            ..lineTo(xKnee, 74)
            ..lineTo(xFoot, 88);
          c.drawPath(pataCig, _stroke(const Color(0xFFDC2626), 3.0));
          c.drawCircle(Offset(xKnee, 74), 2.0, _fill(const Color(0xFFEF4444)));
          c.drawLine(
            Offset(xFoot - 4, 88),
            Offset(xFoot + 6, 88),
            _stroke(const Color(0xFFDC2626), 2.4),
          );
        }
        // Cuerpo estilizado y cuello largo en S
        final cuerpoCig = Path()
          ..moveTo(16, 54)
          ..cubicTo(20, 40, 42, 38, 56, 44)
          ..cubicTo(60, 34, 56, 24, 60, 16)
          ..cubicTo(65, 12, 72, 14, 71, 22)
          ..cubicTo(68, 30, 69, 44, 64, 56)
          ..cubicTo(52, 64, 30, 62, 16, 54)
          ..close();
        c.drawPath(
          cuerpoCig,
          _grad(
            const Rect.fromLTWH(16, 12, 56, 52),
            Colors.white,
            const Color(0xFFE2E8F0),
          ),
        );
        c.drawPath(cuerpoCig, _stroke(const Color(0xFF1E293B)));
        // Ala plegada bicolor con plumas remeras negras escalonadas
        final alaCig = Path()
          ..moveTo(28, 45)
          ..cubicTo(42, 42, 54, 46, 56, 54)
          ..lineTo(14, 58)
          ..cubicTo(16, 50, 22, 46, 28, 45)
          ..close();
        c.drawPath(
          alaCig,
          _grad(
            const Rect.fromLTWH(14, 42, 42, 16),
            const Color(0xFF334155),
            const Color(0xFF0F172A),
          ),
        );
        c.drawPath(alaCig, _stroke(const Color(0xFF0F172A), 1.9));
        // Pico largo cónico rojo intenso
        final picoCig = Path()
          ..moveTo(70, 17)
          ..lineTo(94, 22)
          ..lineTo(70, 24)
          ..close();
        c.drawPath(
          picoCig,
          _grad(
            const Rect.fromLTWH(70, 17, 24, 7),
            const Color(0xFFEF4444),
            const Color(0xFFB91C1C),
          ),
        );
        c.drawPath(picoCig, _stroke(const Color(0xFF7F1D1D), 1.8));
        _ojo(c, 65, 19, 2.3);
        break;

      case 'gorrion-rama':
        // Gorrión común detallado posado en rama: píleo castaño, babero negro, pecho crema esponjoso, ala listada y pico granívoro cónico
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 80, 72, 6.5),
            const Radius.circular(3.2),
          ),
          _grad(
            const Rect.fromLTWH(14, 80, 72, 6.5),
            const Color(0xFF92400E),
            const Color(0xFF451A03),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 80, 72, 6.5),
            const Radius.circular(3.2),
          ),
          _stroke(const Color(0xFF292524), 1.9),
        );
        // Hoja brotando en la rama
        final hojaRama = Path()
          ..moveTo(22, 80)
          ..quadraticBezierTo(12, 70, 18, 62)
          ..quadraticBezierTo(28, 68, 22, 80)
          ..close();
        c.drawPath(hojaRama, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaRama, _stroke(const Color(0xFF14532D), 1.7));
        // Cola ahorquillada parda
        final colaGor = Path()
          ..moveTo(28, 56)
          ..lineTo(10, 64)
          ..lineTo(14, 71)
          ..lineTo(32, 63)
          ..close();
        c.drawPath(colaGor, _fill(const Color(0xFF78350F)));
        c.drawPath(colaGor, _stroke(const Color(0xFF451A03), 1.9));
        // Patitas agarrando la rama
        c.drawLine(
          const Offset(45, 68),
          const Offset(43, 81),
          _stroke(const Color(0xFFD97706), 2.8),
        );
        c.drawLine(
          const Offset(55, 68),
          const Offset(57, 81),
          _stroke(const Color(0xFFD97706), 2.8),
        );
        // Cuerpo rechoncho con vientre crema y dorso pardo cálido
        final cuerpoGor = Path()
          ..moveTo(25, 54)
          ..cubicTo(26, 40, 44, 38, 56, 42)
          ..cubicTo(68, 46, 68, 66, 52, 70)
          ..cubicTo(38, 72, 26, 66, 25, 54)
          ..close();
        c.drawPath(
          cuerpoGor,
          _grad(
            const Rect.fromLTWH(25, 38, 44, 34),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(38, 49, 26, 20),
          _fill(const Color(0xFFFEF3C7)),
        );
        c.drawPath(cuerpoGor, _stroke(const Color(0xFF451A03)));
        // Ala plegada con franja alar blanca y plumas escalonadas
        final alaGor = Path()
          ..moveTo(31, 46)
          ..quadraticBezierTo(49, 44, 53, 57)
          ..quadraticBezierTo(38, 63, 28, 56)
          ..close();
        c.drawPath(
          alaGor,
          _grad(
            const Rect.fromLTWH(28, 44, 26, 19),
            const Color(0xFF92400E),
            const Color(0xFF451A03),
          ),
        );
        c.drawLine(
          const Offset(34, 51),
          const Offset(48, 53),
          _stroke(const Color(0xFFFEF3C7), 2.4),
        );
        c.drawPath(alaGor, _stroke(const Color(0xFF292524), 1.9));
        // Cabeza con píleo castaño, mejilla clara y babero negro
        c.drawCircle(
          const Offset(59, 36),
          12.5,
          _grad(
            const Rect.fromLTWH(46, 23, 26, 26),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(53, 35, 11, 8),
          _fill(const Color(0xFFF8FAFC)),
        );
        final babero = Path()
          ..moveTo(64, 41)
          ..quadraticBezierTo(70, 48, 62, 53)
          ..quadraticBezierTo(56, 48, 64, 41)
          ..close();
        c.drawPath(babero, _fill(const Color(0xFF1E293B)));
        c.drawCircle(
          const Offset(59, 36),
          12.5,
          _stroke(const Color(0xFF451A03)),
        );
        final picoGor = Path()
          ..moveTo(69, 33)
          ..lineTo(81, 37)
          ..lineTo(69, 41)
          ..close();
        c.drawPath(picoGor, _fill(const Color(0xFF334155)));
        c.drawPath(picoGor, _stroke(const Color(0xFF0F172A), 1.8));
        _ojo(c, 62, 33, 2.5);
        break;

      case 'vert-pez':
        // Emblema detallado de escamas imbricadas, aleta caudal y arcos branquiales
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFE0F2FE),
            const Color(0xFFBAE6FD),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF0284C7), 2.2),
        );
        for (final cx in [36.0, 53.0, 70.0]) {
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, 40), width: 18, height: 20),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF0369A1), 3.0),
          );
          c.drawArc(
            Rect.fromCenter(center: Offset(cx, 60), width: 18, height: 20),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF0369A1), 3.0),
          );
        }
        c.drawArc(
          const Rect.fromLTWH(16, 30, 12, 40),
          -math.pi * 0.5,
          math.pi,
          false,
          _stroke(const Color(0xFFEF4444), 3.8),
        );
        break;

      case 'sardina-banco':
      case 'atun-oceano':
        // Pez pelágico hidrodinámico: aleta caudal en media luna, dorsal falciforme, dorso azul metálico, vientre plateado, línea lateral y opérculo
        final colaPez = Path()
          ..moveTo(25, 50)
          ..cubicTo(16, 42, 10, 32, 7, 27)
          ..quadraticBezierTo(16, 44, 16, 50)
          ..quadraticBezierTo(16, 56, 7, 73)
          ..cubicTo(10, 68, 16, 58, 25, 50)
          ..close();
        c.drawPath(
          colaPez,
          _grad(
            const Rect.fromLTWH(7, 27, 18, 46),
            const Color(0xFF0284C7),
            const Color(0xFF0C4A6E),
          ),
        );
        c.drawPath(colaPez, _stroke(const Color(0xFF0F172A), 2.0));
        // Aletas dorsal y ventral con radios
        final aletaDorsal = Path()
          ..moveTo(40, 36)
          ..quadraticBezierTo(45, 19, 56, 22)
          ..quadraticBezierTo(54, 30, 60, 36)
          ..close();
        c.drawPath(aletaDorsal, _fill(const Color(0xFF0284C7)));
        c.drawPath(aletaDorsal, _stroke(const Color(0xFF0F172A), 1.9));
        final aletaVentral = Path()
          ..moveTo(44, 63)
          ..lineTo(38, 74)
          ..lineTo(52, 64)
          ..close();
        c.drawPath(aletaVentral, _fill(const Color(0xFF38BDF8)));
        c.drawPath(aletaVentral, _stroke(const Color(0xFF0F172A), 1.8));
        // Cuerpo fusiforme en doble capa (dorso azul profundo + flanco plateado)
        final cuerpoPez = Path()
          ..moveTo(22, 50)
          ..cubicTo(30, 31, 64, 30, 88, 50)
          ..cubicTo(64, 70, 30, 69, 22, 50)
          ..close();
        c.drawPath(
          cuerpoPez,
          _grad(
            const Rect.fromLTWH(22, 32, 66, 36),
            const Color(0xFF0284C7),
            const Color(0xFFE0F2FE),
          ),
        );
        final vientrePez = Path()
          ..moveTo(24, 51)
          ..quadraticBezierTo(55, 47, 86, 51)
          ..cubicTo(64, 69, 32, 68, 24, 51)
          ..close();
        c.drawPath(
          vientrePez,
          _fill(const Color(0xFFF8FAFC).withValues(alpha: 0.78)),
        );
        c.drawPath(cuerpoPez, _stroke(const Color(0xFF0C4A6E), 2.2));
        // Línea lateral, opérculo branquial y aleta pectoral
        c.drawArc(
          const Rect.fromLTWH(61, 38, 10, 24),
          math.pi * 0.5,
          math.pi,
          false,
          _stroke(const Color(0xFF0369A1), 2.4),
        );
        final aletaPec = Path()
          ..moveTo(60, 53)
          ..lineTo(48, 59)
          ..lineTo(53, 50)
          ..close();
        c.drawPath(aletaPec, _fill(const Color(0xFF38BDF8)));
        c.drawPath(aletaPec, _stroke(const Color(0xFF0C4A6E), 1.7));
        _ojo(c, 75, 46, 2.8);
        break;

      case 'salmon-rio':
      case 'trucha-arroyo':
        // Salmón / trucha de río detallado: dorso verdoso moteado, franja lateral asalmonada, aleta adiposa y ondas de corriente fluvial
        c.drawArc(
          const Rect.fromLTWH(14, 76, 72, 10),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF38BDF8), 2.6),
        );
        final colaSal = Path()
          ..moveTo(24, 49)
          ..lineTo(8, 33)
          ..lineTo(14, 49)
          ..lineTo(8, 65)
          ..close();
        c.drawPath(colaSal, _fill(const Color(0xFF0F766E)));
        c.drawPath(colaSal, _stroke(const Color(0xFF134E4A), 2.0));
        final dorsalSal = Path()
          ..moveTo(42, 35)
          ..lineTo(48, 22)
          ..lineTo(58, 35)
          ..close();
        c.drawPath(dorsalSal, _fill(const Color(0xFF14B8A6)));
        c.drawPath(dorsalSal, _stroke(const Color(0xFF134E4A), 1.9));
        final cuerpoSalm = Path()
          ..moveTo(21, 49)
          ..cubicTo(30, 30, 64, 30, 88, 49)
          ..cubicTo(64, 68, 30, 68, 21, 49)
          ..close();
        c.drawPath(
          cuerpoSalm,
          _grad(
            const Rect.fromLTWH(21, 31, 67, 36),
            const Color(0xFF0D9488),
            const Color(0xFFFEF2F2),
          ),
        );
        // Franja lateral asalmonada / coral y motas oscuras
        final franjaCoral = Path()
          ..moveTo(25, 49)
          ..quadraticBezierTo(55, 45, 84, 49)
          ..quadraticBezierTo(55, 54, 25, 50)
          ..close();
        c.drawPath(
          franjaCoral,
          _fill(const Color(0xFFFB7185).withValues(alpha: 0.75)),
        );
        for (final p in [
          const Offset(36, 42),
          const Offset(46, 40),
          const Offset(56, 41),
          const Offset(65, 43),
        ]) {
          c.drawCircle(p, 1.6, _fill(const Color(0xFF134E4A)));
        }
        c.drawPath(cuerpoSalm, _stroke(const Color(0xFF134E4A), 2.2));
        c.drawArc(
          const Rect.fromLTWH(62, 37, 10, 24),
          math.pi * 0.5,
          math.pi,
          false,
          _stroke(const Color(0xFF0F766E), 2.4),
        );
        _ojo(c, 75, 45, 2.7);
        break;

      case 'caballito-mar':
        // Caballito de mar detallado: coronilla, hocico tubular, placas anulares dérmicas, aleta dorsal en abanico y cola prensil en espiral
        // Aleta dorsal traslúcida con radios
        final aletaCab = Path()
          ..moveTo(39, 41)
          ..cubicTo(22, 36, 20, 56, 39, 55)
          ..close();
        c.drawPath(aletaCab, _fill(const Color(0xFFFEF08A)));
        c.drawPath(aletaCab, _stroke(const Color(0xFFB45309), 1.8));
        c.drawLine(
          const Offset(38, 45),
          const Offset(26, 44),
          _stroke(const Color(0xFFD97706), 1.4),
        );
        c.drawLine(
          const Offset(38, 50),
          const Offset(26, 51),
          _stroke(const Color(0xFFD97706), 1.4),
        );
        // Cuerpo curvado en S y cola prensil enrollada
        final cuerpoCabM = Path()
          ..moveTo(48, 26)
          ..cubicTo(34, 34, 32, 54, 46, 64)
          ..cubicTo(56, 72, 52, 86, 41, 86)
          ..cubicTo(32, 86, 31, 75, 39, 73)
          ..cubicTo(45, 72, 46, 78, 41, 79)
          ..cubicTo(46, 79, 47, 71, 39, 68)
          ..cubicTo(54, 62, 62, 44, 54, 29)
          ..close();
        c.drawPath(
          cuerpoCabM,
          _grad(
            const Rect.fromLTWH(31, 26, 31, 60),
            const Color(0xFFFBBF24),
            const Color(0xFFD97706),
          ),
        );
        c.drawPath(cuerpoCabM, _stroke(const Color(0xFF78350F)));
        // Anillos óseos transversales en el tronco
        for (final y in [36.0, 43.0, 50.0, 57.0]) {
          c.drawLine(
            Offset(38, y),
            Offset(54, y + 1),
            _stroke(const Color(0xFF92400E), 1.7),
          );
        }
        // Cabeza equina con coronilla superior y hocico tubular
        final cabHip = Path()
          ..moveTo(44, 26)
          ..lineTo(45, 13)
          ..lineTo(50, 17)
          ..lineTo(55, 12)
          ..lineTo(58, 18)
          ..lineTo(75, 20)
          ..lineTo(75, 26)
          ..lineTo(58, 27)
          ..close();
        c.drawPath(
          cabHip,
          _grad(
            const Rect.fromLTWH(44, 12, 31, 16),
            const Color(0xFFFDE047),
            const Color(0xFFD97706),
          ),
        );
        c.drawPath(cabHip, _stroke(const Color(0xFF78350F), 2.0));
        _ojo(c, 53, 21, 2.3);
        break;

      case 'pulpo-roca':
        _delegarAnimalDetallado(c, 'pulpo');
        break;

      case 'mariposa-flor':
        _delegarAnimalDetallado(c, 'mariposa');
        break;

      case 'vert-mamifero-ave':
      case 'vert-mamifero':
        // Emblema detallado de mamífero/ave de sangre caliente: gota de leche materna y pelaje cálido
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFFBEB),
            const Color(0xFFFDE68A),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFD97706), 2.2),
        );
        final gotaLeche = Path()
          ..moveTo(36, 22)
          ..quadraticBezierTo(54, 48, 49, 68)
          ..quadraticBezierTo(36, 81, 23, 68)
          ..quadraticBezierTo(18, 48, 36, 22)
          ..close();
        c.drawPath(gotaLeche, _fill(Colors.white));
        c.drawPath(gotaLeche, _stroke(const Color(0xFFB45309), 2.3));
        for (final x in [57.0, 67.0, 76.0]) {
          c.drawLine(
            Offset(x, 72),
            Offset(x + 4, 28),
            _stroke(const Color(0xFF92400E), 3.4),
          );
        }
        break;

      case 'murcielago-cueva':
      case 'murcielago-noche':
        // Murciélago detallado en vuelo: patagio festoneado con falanges alares visibles, pulgar con uña, pelaje suave, pies prensiles y grandes orejas
        for (final sign in [-1.0, 1.0]) {
          final ala = Path()
            ..moveTo(50 + sign * 10, 44)
            ..lineTo(50 + sign * 26, 26)
            ..lineTo(50 + sign * 46, 30)
            ..quadraticBezierTo(50 + sign * 40, 44, 50 + sign * 39, 56)
            ..quadraticBezierTo(50 + sign * 30, 50, 50 + sign * 25, 62)
            ..quadraticBezierTo(50 + sign * 18, 56, 50 + sign * 10, 64)
            ..close();
          c.drawPath(
            ala,
            _grad(
              const Rect.fromLTWH(4, 24, 92, 42),
              const Color(0xFF475569),
              const Color(0xFF1E293B),
            ),
          );
          c.drawPath(ala, _stroke(const Color(0xFF0F172A)));
          // Huesos largos de los dedos sosteniendo la membrana de piel
          c.drawLine(
            Offset(50 + sign * 26, 26),
            Offset(50 + sign * 26, 21),
            _stroke(const Color(0xFFCBD5E1), 2.0),
          );
          c.drawLine(
            Offset(50 + sign * 26, 26),
            Offset(50 + sign * 39, 55),
            _stroke(const Color(0xFF94A3B8), 1.8),
          );
          c.drawLine(
            Offset(50 + sign * 26, 26),
            Offset(50 + sign * 25, 61),
            _stroke(const Color(0xFF94A3B8), 1.8),
          );
          // Patitas inferiores
          c.drawLine(
            Offset(50 + sign * 6, 66),
            Offset(50 + sign * 8, 76),
            _stroke(const Color(0xFF334155), 2.4),
          );
        }
        // Cuerpo peludo marrón/grisáceo con pecho afelpado
        c.drawOval(
          const Rect.fromLTWH(37, 38, 26, 31),
          _grad(
            const Rect.fromLTWH(37, 38, 26, 31),
            const Color(0xFF64748B),
            const Color(0xFF334155),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(42, 44, 16, 18),
          _fill(const Color(0xFF94A3B8).withValues(alpha: 0.45)),
        );
        c.drawOval(
          const Rect.fromLTWH(37, 38, 26, 31),
          _stroke(const Color(0xFF0F172A)),
        );
        // Grandes orejas de ecolocalización
        for (final sign in [-1.0, 1.0]) {
          final orejaMur = Path()
            ..moveTo(50 + sign * 4, 29)
            ..quadraticBezierTo(50 + sign * 16, 12, 50 + sign * 13, 33)
            ..close();
          c.drawPath(orejaMur, _fill(const Color(0xFF334155)));
          c.drawPath(orejaMur, _stroke(const Color(0xFF0F172A), 1.9));
          c.drawOval(
            Rect.fromCenter(
              center: Offset(50 + sign * 9, 25),
              width: 4.5,
              height: 10,
            ),
            _fill(const Color(0xFFFDA4AF)),
          );
        }
        // Cabeza redondeada, nariz de herradura y colmillitos
        c.drawCircle(
          const Offset(50, 35),
          11.0,
          _grad(
            const Rect.fromLTWH(39, 24, 22, 22),
            const Color(0xFF64748B),
            const Color(0xFF334155),
          ),
        );
        c.drawCircle(
          const Offset(50, 35),
          11.0,
          _stroke(const Color(0xFF0F172A), 2.0),
        );
        _ojo(c, 45, 34, 2.3);
        _ojo(c, 55, 34, 2.3);
        c.drawOval(
          const Rect.fromLTWH(47, 37, 6, 4.5),
          _fill(const Color(0xFFFDA4AF)),
        );
        break;

      case 'vert-reptil-anfibio':
      case 'vert-reptil':
        // Emblema detallado de mosaico de escamas epidérmicas verdes
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFECFDF5),
            const Color(0xFFBBF7D0),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF16A34A), 2.2),
        );
        for (final pos in [
          const Offset(34, 40),
          const Offset(50, 40),
          const Offset(66, 40),
          const Offset(42, 58),
          const Offset(58, 58),
        ]) {
          final escama = Path()
            ..moveTo(pos.dx, pos.dy - 11)
            ..lineTo(pos.dx + 10, pos.dy)
            ..lineTo(pos.dx, pos.dy + 11)
            ..lineTo(pos.dx - 10, pos.dy)
            ..close();
          c.drawPath(
            escama,
            _grad(
              Rect.fromCenter(center: pos, width: 20, height: 22),
              const Color(0xFF4ADE80),
              const Color(0xFF15803D),
            ),
          );
          c.drawPath(escama, _stroke(const Color(0xFF14532D), 2.0));
        }
        break;

      case 'lagartija-sol':
      case 'lagartija-muro':
        // Lagartija ibérica tomando el sol sobre piedra cálida: cuerpo escamoso verde esmeralda, 4 patas con deditos largos y cola larga afilada
        // Piedra soleada de apoyo
        final rocaSol = Path()
          ..moveTo(12, 84)
          ..quadraticBezierTo(20, 66, 52, 68)
          ..quadraticBezierTo(82, 70, 88, 84)
          ..close();
        c.drawPath(
          rocaSol,
          _grad(
            const Rect.fromLTWH(12, 66, 76, 18),
            const Color(0xFFE7E5E4),
            const Color(0xFFA8A29E),
          ),
        );
        c.drawPath(rocaSol, _stroke(const Color(0xFF57534E), 2.0));
        // Patas traseras y delanteras con rodilla y dedos extendidos
        for (final (x0, y0, x1, y1, x2, y2) in [
          (34.0, 58.0, 26.0, 68.0, 31.0, 76.0),
          (42.0, 52.0, 35.0, 42.0, 42.0, 38.0),
          (58.0, 55.0, 54.0, 67.0, 62.0, 74.0),
          (62.0, 47.0, 56.0, 37.0, 64.0, 34.0),
        ]) {
          final pataLag = Path()
            ..moveTo(x0, y0)
            ..lineTo(x1, y1)
            ..lineTo(x2, y2);
          c.drawPath(pataLag, _stroke(const Color(0xFF14532D), 4.4));
          c.drawPath(pataLag, _stroke(const Color(0xFF22C55E), 2.4));
        }
        // Cola larga curvada y cuerpo fusiforme escamoso
        final cuerpoLag = Path()
          ..moveTo(10, 74)
          ..cubicTo(12, 54, 24, 52, 42, 49)
          ..cubicTo(54, 47, 64, 42, 72, 39)
          ..cubicTo(72, 46, 60, 56, 44, 59)
          ..cubicTo(28, 61, 18, 62, 10, 74)
          ..close();
        c.drawPath(
          cuerpoLag,
          _grad(
            const Rect.fromLTWH(10, 39, 64, 36),
            const Color(0xFF4ADE80),
            const Color(0xFF15803D),
          ),
        );
        c.drawPath(cuerpoLag, _stroke(const Color(0xFF14532D)));
        // Escamas dorsales y banda lateral ocelada
        for (final (sx, sy) in [
          (36.0, 53.0),
          (45.0, 51.0),
          (54.0, 49.0),
          (62.0, 46.0),
        ]) {
          c.drawCircle(Offset(sx, sy), 1.8, _fill(const Color(0xFFFEF08A)));
        }
        // Cabeza triangular de reptil con placas cefálicas
        final cabLag = Path()
          ..moveTo(66, 39)
          ..quadraticBezierTo(78, 35, 88, 41)
          ..quadraticBezierTo(82, 50, 68, 49)
          ..close();
        c.drawPath(
          cabLag,
          _grad(
            const Rect.fromLTWH(66, 35, 22, 15),
            const Color(0xFF4ADE80),
            const Color(0xFF16A34A),
          ),
        );
        c.drawPath(cabLag, _stroke(const Color(0xFF14532D), 2.0));
        _ojo(c, 76, 41, 2.3);
        break;

      case 'salamandra-musgo':
      case 'triton-charca':
        // Salamandra común / tritón jaspeado: piel húmeda brillante con manchas gualdas/naranjas, 4 patas sin uñas y cresta dorsal en el tritón
        _sombraSuelo(c, 50, 84, 35, 6.0);
        final esTriton = id == 'triton-charca';
        if (esTriton) {
          // Cresta dorsal ondulada característica del tritón en época acuática
          final cresta = Path()
            ..moveTo(22, 62)
            ..quadraticBezierTo(34, 40, 46, 46)
            ..quadraticBezierTo(56, 34, 66, 38)
            ..lineTo(44, 56)
            ..close();
          c.drawPath(
            cresta,
            _fill(const Color(0xFFF59E0B).withValues(alpha: 0.85)),
          );
          c.drawPath(cresta, _stroke(const Color(0xFF78350F), 1.7));
        }
        // 4 patas anfibias articuladas
        for (final (x0, y0, x1, y1) in [
          (34.0, 58.0, 24.0, 46.0),
          (40.0, 63.0, 48.0, 77.0),
          (56.0, 45.0, 48.0, 31.0),
          (62.0, 50.0, 72.0, 65.0),
        ]) {
          c.drawLine(
            Offset(x0, y0),
            Offset(x1, y1),
            _stroke(const Color(0xFF0F172A), 6.0),
          );
          c.drawLine(
            Offset(x0, y0),
            Offset(x1, y1),
            _stroke(const Color(0xFF334155), 3.4),
          );
          c.drawCircle(Offset(x1, y1), 2.5, _fill(const Color(0xFFFACC15)));
        }
        // Cuerpo sinuoso en S con brillo húmedo
        final cuerpoAnf = Path()
          ..moveTo(12, 75)
          ..cubicTo(18, 60, 32, 52, 48, 46)
          ..cubicTo(58, 42, 66, 36, 72, 33)
          ..cubicTo(76, 40, 66, 50, 52, 56)
          ..cubicTo(36, 63, 24, 69, 12, 75)
          ..close();
        c.drawPath(
          cuerpoAnf,
          _grad(
            const Rect.fromLTWH(12, 33, 64, 42),
            const Color(0xFF334155),
            const Color(0xFF0F172A),
          ),
        );
        c.drawPath(cuerpoAnf, _stroke(const Color(0xFF020617)));
        // Cabeza redondeada de anfibio con ojos saltones
        c.drawOval(
          const Rect.fromLTWH(64, 25, 21, 17),
          _grad(
            const Rect.fromLTWH(64, 25, 21, 17),
            const Color(0xFF334155),
            const Color(0xFF0F172A),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(64, 25, 21, 17),
          _stroke(const Color(0xFF020617), 2.0),
        );
        // Manchas amarillas intensas y línea de brillo mucoso
        for (final (mx, my, mw, mh) in [
          (25.0, 64.0, 7.0, 4.5),
          (37.0, 56.0, 8.5, 5.5),
          (50.0, 49.0, 9.0, 5.5),
          (62.0, 41.0, 8.0, 5.0),
          (70.0, 33.0, 6.5, 4.5),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: Offset(mx, my), width: mw, height: mh),
            _fill(const Color(0xFFFACC15)),
          );
        }
        c.drawLine(
          const Offset(30, 58),
          const Offset(58, 43),
          _stroke(Colors.white.withValues(alpha: 0.45), 1.8),
        );
        _ojo(c, 77, 30, 2.7);
        break;

      case 'anfibio':
      case 'vert-anfibio':
        // Emblema de metamorfosis y gotas de agua sobre hoja húmeda
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFE0F2FE),
            const Color(0xFFBBF7D0),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF0284C7), 2.2),
        );
        c.drawCircle(const Offset(34, 38), 9, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(
          const Offset(34, 38),
          9,
          _stroke(const Color(0xFF0369A1), 2.0),
        );
        c.drawCircle(const Offset(66, 38), 9, _fill(const Color(0xFF22C55E)));
        c.drawCircle(
          const Offset(66, 38),
          9,
          _stroke(const Color(0xFF15803D), 2.0),
        );
        c.drawArc(
          const Rect.fromLTWH(26, 36, 48, 34),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF0284C7), 3.5),
        );
        break;

      case 'renacuajo-charca':
        _delegarAnimalDetallado(c, 'renacuajo');
        break;

      case 'rana-charca':
        _delegarAnimalDetallado(c, 'rana');
        break;

      case 'saltamontes-prado':
        // Saltamontes detallado con fémures traseros saltadores, tórax verde en capas y antenas
        _sombraSuelo(c, 50, 86, 32, 5.5);
        // Gran pata trasera saltadora
        final musloSalt = Path()
          ..moveTo(42, 56)
          ..lineTo(22, 26)
          ..lineTo(28, 24)
          ..lineTo(48, 54)
          ..close();
        c.drawPath(musloSalt, _fill(const Color(0xFF15803D)));
        c.drawPath(musloSalt, _stroke(const Color(0xFF052E16), 2.0));
        c.drawLine(
          const Offset(24, 26),
          const Offset(16, 78),
          _stroke(const Color(0xFF15803D), 3.5),
        );
        // Patas delanteras y medias
        c.drawLine(
          const Offset(48, 62),
          const Offset(44, 80),
          _stroke(const Color(0xFF15803D), 3.0),
        );
        c.drawLine(
          const Offset(62, 62),
          const Offset(66, 80),
          _stroke(const Color(0xFF15803D), 3.0),
        );
        // Abdomen y ala plegada
        final cuerpoSalt = RRect.fromRectAndRadius(
          const Rect.fromLTWH(24, 44, 48, 20),
          const Radius.circular(10),
        );
        c.drawRRect(
          cuerpoSalt,
          _grad(
            const Rect.fromLTWH(24, 44, 48, 20),
            const Color(0xFF4ADE80),
            const Color(0xFF16A34A),
          ),
        );
        c.drawRRect(cuerpoSalt, _stroke(const Color(0xFF052E16)));
        c.drawCircle(
          const Offset(71, 49),
          10.5,
          _grad(
            const Rect.fromLTWH(60, 38, 22, 22),
            const Color(0xFF4ADE80),
            const Color(0xFF15803D),
          ),
        );
        c.drawCircle(
          const Offset(71, 49),
          10.5,
          _stroke(const Color(0xFF052E16)),
        );
        c.drawLine(
          const Offset(75, 40),
          const Offset(87, 22),
          _stroke(const Color(0xFF052E16), 2.2),
        );
        c.drawLine(
          const Offset(78, 43),
          const Offset(90, 28),
          _stroke(const Color(0xFF052E16), 2.0),
        );
        _ojo(c, 74, 47, 2.5);
        break;

      case 'abeja-colmena':
      case 'abeja-polen':
        // Abeja melífera anatómica: 3 regiones diferenciadas (cabeza, tórax afelpado y abdomen listado), 6 patas articuladas con cestillo de polen, 2 antenas acodadas y 4 alas venadas
        _sombraSuelo(c, 50, 86, 30, 5.5);
        // 3 pares de patas articuladas (delantera, media y trasera con corbícula)
        for (final (xBase, xKnee, xFoot) in [
          (60.0, 66.0, 62.0),
          (48.0, 46.0, 42.0),
          (37.0, 30.0, 26.0),
        ]) {
          final pataAb = Path()
            ..moveTo(xBase, 59)
            ..lineTo(xKnee, 70)
            ..lineTo(xFoot, 80);
          c.drawPath(pataAb, _stroke(const Color(0xFF1E293B), 3.0));
          c.drawCircle(Offset(xKnee, 70), 1.8, _fill(const Color(0xFFF59E0B)));
        }
        // Par de alas anteriores y posteriores translúcidas con nervaduras
        for (final (cx, cy, w, h, ang) in [
          (42.0, 27.0, 17.0, 28.0, -0.35),
          (53.0, 26.0, 20.0, 32.0, 0.15),
        ]) {
          c.save();
          c.translate(cx, cy);
          c.rotate(ang);
          final rAla = Rect.fromCenter(
            center: Offset.zero,
            width: w,
            height: h,
          );
          c.drawOval(
            rAla,
            _fill(const Color(0xFFE0F2FE).withValues(alpha: 0.88)),
          );
          c.drawOval(rAla, _stroke(const Color(0xFF0284C7), 1.8));
          c.drawLine(
            const Offset(0, 10),
            const Offset(0, -10),
            _stroke(const Color(0xFF38BDF8), 1.3),
          );
          c.restore();
        }
        // Abdomen ovalado con franjas doradas y negras curvadas + aguijón discreto
        final aguijon = Path()
          ..moveTo(18, 52)
          ..lineTo(10, 54)
          ..lineTo(18, 56)
          ..close();
        c.drawPath(aguijon, _fill(const Color(0xFF0F172A)));
        const abdRect = Rect.fromLTWH(16, 39, 34, 26);
        c.save();
        c.clipPath(Path()..addOval(abdRect));
        c.drawOval(
          abdRect,
          _grad(abdRect, const Color(0xFFFDE047), const Color(0xFFF59E0B)),
        );
        for (final x in [22.0, 32.0, 42.0]) {
          c.drawArc(
            Rect.fromLTWH(x, 36, 9, 32),
            -math.pi * 0.5,
            math.pi,
            false,
            _stroke(const Color(0xFF1E293B), 5.5),
          );
        }
        c.restore();
        c.drawOval(abdRect, _stroke(const Color(0xFF0F172A), 2.2));
        // Tórax velludo ámbar oscuro
        c.drawOval(
          const Rect.fromLTWH(45, 38, 22, 24),
          _grad(
            const Rect.fromLTWH(45, 38, 22, 24),
            const Color(0xFFD97706),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(45, 38, 22, 24),
          _stroke(const Color(0xFF451A03)),
        );
        // Cabeza redondeada con ojo compuesto y 2 antenas acodadas
        c.drawCircle(
          const Offset(70, 49),
          11.0,
          _grad(
            const Rect.fromLTWH(59, 38, 22, 22),
            const Color(0xFF334155),
            const Color(0xFF0F172A),
          ),
        );
        c.drawCircle(
          const Offset(70, 49),
          11.0,
          _stroke(const Color(0xFF020617), 2.0),
        );
        final ant1 = Path()
          ..moveTo(73, 40)
          ..lineTo(78, 28)
          ..lineTo(86, 26);
        final ant2 = Path()
          ..moveTo(76, 43)
          ..lineTo(83, 33)
          ..lineTo(90, 32);
        c.drawPath(ant1, _stroke(const Color(0xFF0F172A), 2.2));
        c.drawPath(ant2, _stroke(const Color(0xFF0F172A), 2.2));
        _ojo(c, 73, 47, 3.0);
        _moflete(c, 71, 53, 3.2, 2.0);
        break;

      case 'arana-tela':
        // Araña de jardín detallada: hilo de seda, 8 patas articuladas (4 pares) naciendo del cefalotórax, abdomen globoso con dibujo dorsal y quelíceros
        // Hilo de seda vertical y radios sutiles de telaraña
        c.drawLine(
          const Offset(50, 6),
          const Offset(50, 32),
          _stroke(const Color(0xFFCBD5E1), 2.0),
        );
        c.drawArc(
          const Rect.fromLTWH(20, 12, 60, 40),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFFE2E8F0), 1.5),
        );
        _sombraSuelo(c, 50, 88, 34, 5.5);
        // 4 pares de patas articuladas (8 en total) con fémur, patela y tibia
        for (final sign in [-1.0, 1.0]) {
          for (final (yBase, xKnee, yKnee, xTip, yTip) in [
            (40.0, 24.0, 22.0, 12.0, 16.0),
            (44.0, 20.0, 36.0, 8.0, 40.0),
            (48.0, 20.0, 52.0, 9.0, 64.0),
            (52.0, 24.0, 66.0, 15.0, 82.0),
          ]) {
            final pataAr = Path()
              ..moveTo(50 + sign * 9, yBase)
              ..lineTo(50 + sign * (50 - xKnee), yKnee)
              ..lineTo(50 + sign * (50 - xTip), yTip);
            c.drawPath(pataAr, _stroke(const Color(0xFF1E293B), 3.4));
            c.drawPath(pataAr, _stroke(const Color(0xFF64748B), 1.6));
            c.drawCircle(
              Offset(50 + sign * (50 - xKnee), yKnee),
              2.0,
              _fill(const Color(0xFFD97706)),
            );
          }
        }
        // Abdomen (opistosoma) globoso con marca dorsal clara en cruz
        c.drawOval(
          const Rect.fromLTWH(33, 49, 34, 34),
          _grad(
            const Rect.fromLTWH(33, 49, 34, 34),
            const Color(0xFF475569),
            const Color(0xFF0F172A),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(33, 49, 34, 34),
          _stroke(const Color(0xFF020617), 2.2),
        );
        for (final o in [
          const Offset(50, 59),
          const Offset(50, 66),
          const Offset(44, 63),
          const Offset(56, 63),
          const Offset(50, 73),
        ]) {
          c.drawCircle(o, 2.3, _fill(const Color(0xFFFEF3C7)));
        }
        // Cefalotórax (prosoma) anterior y pedipalpos
        c.drawOval(
          const Rect.fromLTWH(39, 31, 22, 21),
          _grad(
            const Rect.fromLTWH(39, 31, 22, 21),
            const Color(0xFF334155),
            const Color(0xFF0F172A),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(39, 31, 22, 21),
          _stroke(const Color(0xFF020617)),
        );
        c.drawLine(
          const Offset(45, 32),
          const Offset(42, 25),
          _stroke(const Color(0xFF1E293B), 2.6),
        );
        c.drawLine(
          const Offset(55, 32),
          const Offset(58, 25),
          _stroke(const Color(0xFF1E293B), 2.6),
        );
        _ojo(c, 46, 37, 2.2);
        _ojo(c, 54, 37, 2.2);
        c.drawCircle(const Offset(42, 39), 1.3, _fill(const Color(0xFFEF4444)));
        c.drawCircle(const Offset(58, 39), 1.3, _fill(const Color(0xFFEF4444)));
        break;

      case 'inv-molusco':
        // Emblema detallado de valva marina acanalada nacarada
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFFBEB),
            const Color(0xFFFDE68A),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFD97706), 2.2),
        );
        final valva = Path()
          ..moveTo(50, 76)
          ..lineTo(22, 42)
          ..quadraticBezierTo(50, 18, 78, 42)
          ..close();
        c.drawPath(
          valva,
          _grad(
            const Rect.fromLTWH(22, 18, 56, 58),
            const Color(0xFFFBBF24),
            const Color(0xFFB45309),
          ),
        );
        c.drawPath(valva, _stroke(const Color(0xFF78350F), 2.3));
        for (final dx in [-14.0, 0.0, 14.0]) {
          c.drawLine(
            const Offset(50, 74),
            Offset(50 + dx, 31),
            _stroke(const Color(0xFFFFFBEB), 2.0),
          );
        }
        break;

      case 'caracol-huerta':
        // Caracol de huerta detallado: pie musculoso húmedo sin patas, cabeza con 4 tentáculos (2 oculares largos y 2 táctiles cortos) y concha calcárea en espiral
        _sombraSuelo(c, 50, 84, 38, 5.5);
        // Rastro plateado húmedo y pie musculoso ondulado
        final pieCar = Path()
          ..moveTo(10, 76)
          ..cubicTo(18, 68, 42, 66, 66, 66)
          ..cubicTo(74, 65, 80, 56, 86, 58)
          ..cubicTo(91, 61, 89, 76, 80, 80)
          ..cubicTo(60, 83, 24, 83, 10, 76)
          ..close();
        c.drawPath(
          pieCar,
          _grad(
            const Rect.fromLTWH(10, 56, 80, 27),
            const Color(0xFFBEF264),
            const Color(0xFF65A30D),
          ),
        );
        c.drawPath(pieCar, _stroke(const Color(0xFF365314)));
        // Tentáculos oculares superiores y tentáculos sensoriales inferiores
        c.drawLine(
          const Offset(77, 60),
          const Offset(81, 40),
          _stroke(const Color(0xFF4D7C0F), 3.0),
        );
        c.drawLine(
          const Offset(83, 61),
          const Offset(90, 43),
          _stroke(const Color(0xFF4D7C0F), 3.0),
        );
        c.drawLine(
          const Offset(86, 68),
          const Offset(93, 66),
          _stroke(const Color(0xFF4D7C0F), 2.2),
        );
        _ojo(c, 81, 39, 2.3);
        _ojo(c, 90, 42, 2.3);
        // Concha calcárea redondeada con bandas y espiral logarítmica
        c.drawCircle(
          const Offset(43, 47),
          23,
          _grad(
            const Rect.fromLTWH(20, 24, 46, 46),
            const Color(0xFFFBBF24),
            const Color(0xFF92400E),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 30, 18, 10),
          _fill(Colors.white.withValues(alpha: 0.28)),
        );
        c.drawCircle(
          const Offset(43, 47),
          23,
          _stroke(const Color(0xFF451A03), 2.3),
        );
        // Espiral continua y estrías de crecimiento
        final espiral = Path()
          ..moveTo(43, 47)
          ..quadraticBezierTo(48, 42, 50, 47)
          ..quadraticBezierTo(51, 55, 42, 56)
          ..quadraticBezierTo(31, 56, 31, 45)
          ..quadraticBezierTo(32, 32, 46, 32)
          ..quadraticBezierTo(60, 33, 60, 49)
          ..quadraticBezierTo(59, 64, 43, 66);
        c.drawPath(espiral, _stroke(const Color(0xFF451A03), 2.5));
        break;

      case 'medusa-costa':
      case 'medusa-mar':
        // Medusa acampanada marina: umbrela gelatinosa translúcida con reflejos de agua, brazos orales rizados y tentáculos largos urticantes
        // Brazos orales centrales suaves y tentáculos periféricos ondulantes
        for (final (x, amp, col, w) in [
          (26.0, -7.0, const Color(0xFFF472B6), 2.6),
          (36.0, 6.0, const Color(0xFFEC4899), 3.0),
          (45.0, -5.0, const Color(0xFFDB2777), 3.8),
          (55.0, 5.0, const Color(0xFFDB2777), 3.8),
          (64.0, -6.0, const Color(0xFFEC4899), 3.0),
          (74.0, 7.0, const Color(0xFFF472B6), 2.6),
        ]) {
          final tent = Path()
            ..moveTo(x, 48)
            ..cubicTo(x + amp, 60, x - amp, 74, x + amp * 0.5, 88);
          c.drawPath(tent, _stroke(col, w));
        }
        // Campana / umbrela gelatinosa con borde festoneado en lóbulos
        final umbrela = Path()
          ..moveTo(16, 48)
          ..cubicTo(16, 16, 84, 16, 84, 48)
          ..quadraticBezierTo(73, 54, 62, 47)
          ..quadraticBezierTo(50, 54, 38, 47)
          ..quadraticBezierTo(27, 54, 16, 48)
          ..close();
        c.drawPath(
          umbrela,
          _grad(
            const Rect.fromLTWH(16, 16, 68, 38),
            const Color(0xFFFBCFE8),
            const Color(0xFFDB2777),
          ),
        );
        // Brillo translúcido en la cúpula de gelatina
        c.drawOval(
          const Rect.fromLTWH(28, 22, 28, 12),
          _fill(Colors.white.withValues(alpha: 0.45)),
        );
        c.drawPath(umbrela, _stroke(const Color(0xFF831843), 2.2));
        _ojo(c, 41, 36, 2.5);
        _ojo(c, 59, 36, 2.5);
        _moflete(c, 37, 41, 3.2, 2.0);
        _moflete(c, 63, 41, 3.2, 2.0);
        break;

      case 'inv-anelido-cnidario':
        // Emblema detallado de anillos metaméricos blandos y tentáculos urticantes
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFF1F2),
            const Color(0xFFFECDD3),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFE11D48), 2.2),
        );
        for (double y = 28; y <= 64; y += 12) {
          final rAnillo = RRect.fromRectAndRadius(
            Rect.fromLTWH(25, y, 50, 9),
            const Radius.circular(4.5),
          );
          c.drawRRect(
            rAnillo,
            _grad(
              Rect.fromLTWH(25, y, 50, 9),
              const Color(0xFFFB7185),
              const Color(0xFFE11D48),
            ),
          );
          c.drawRRect(rAnillo, _stroke(const Color(0xFF881337), 1.8));
        }
        break;

      case 'lombriz-humeda':
      case 'lombriz-galeria':
      case 'lombriz-tierra':
        // Lombriz de tierra detallada asomando de la tierra húmeda: cuerpo cilíndrico blando en S dividido en anillos (metámeros), clitelo engrosado y piel brillante
        // Montículo de tierra húmeda de jardín con terrones
        final tierra = Path()
          ..moveTo(10, 84)
          ..quadraticBezierTo(28, 66, 52, 70)
          ..quadraticBezierTo(74, 66, 90, 84)
          ..close();
        c.drawPath(
          tierra,
          _grad(
            const Rect.fromLTWH(10, 66, 80, 18),
            const Color(0xFF78350F),
            const Color(0xFF451A03),
          ),
        );
        c.drawPath(tierra, _stroke(const Color(0xFF292524), 2.0));
        // Cuerpo blando ondulado en S compuesto por anillos sucesivos
        final ejeLombriz = Path()
          ..moveTo(22, 74)
          ..cubicTo(14, 52, 42, 58, 48, 40)
          ..cubicTo(54, 22, 78, 22, 78, 36);
        c.drawPath(ejeLombriz, _stroke(const Color(0xFF881337), 17.5));
        c.drawPath(ejeLombriz, _stroke(const Color(0xFFF43F5E), 13.5));
        c.drawPath(ejeLombriz, _stroke(const Color(0xFFFDA4AF), 6.0));
        // Clitelo (anillo glandular más grueso y rosado intenso característico de la lombriz)
        final clitelo = Path()
          ..moveTo(43, 47)
          ..quadraticBezierTo(48, 39, 54, 32);
        c.drawPath(clitelo, _stroke(const Color(0xFF881337), 20.0));
        c.drawPath(clitelo, _stroke(const Color(0xFFFB7185), 16.0));
        // Líneas divisorias de los anillos metaméricos a lo largo del cuerpo
        for (final (x1, y1, x2, y2) in [
          (16.0, 66.0, 28.0, 64.0),
          (20.0, 56.0, 31.0, 59.0),
          (29.0, 50.0, 37.0, 59.0),
          (37.0, 46.0, 46.0, 53.0),
          (52.0, 26.0, 58.0, 36.0),
          (61.0, 22.0, 65.0, 33.0),
          (70.0, 23.0, 69.0, 34.0),
        ]) {
          c.drawLine(
            Offset(x1, y1),
            Offset(x2, y2),
            _stroke(const Color(0xFF9F1239), 1.8),
          );
        }
        // Extremo anterior redondeado con ojos simpáticos y brillo húmedo
        c.drawCircle(const Offset(77, 35), 8.2, _fill(const Color(0xFFF43F5E)));
        c.drawCircle(
          const Offset(77, 35),
          8.2,
          _stroke(const Color(0xFF881337), 2.0),
        );
        _ojo(c, 75, 33, 2.1);
        _ojo(c, 81, 34, 2.1);
        c.drawArc(
          const Rect.fromLTWH(74, 36, 6, 4),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF881337), 1.5),
        );
        break;

      default:
        return false;
    }
    return true;
  }
}
