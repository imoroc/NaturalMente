part of '../dibujos_nuevos_juegos.dart';

extension on _PintorNuevoJuego {
  /// Iconos de la temperatura del cuerpo y de los cromos y dietas. Devuelve `false` si [id] no es de esta sección.
  bool _iconoCuerpoYCromos(Canvas c, String id) {
    switch (id) {
      // ==================== TEMPERATURA DEL CUERPO ====================
      case 'temp-sangre':
        // Los dos a la vez: el cuerpo caliente siempre y el que cambia.
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFF1F2),
            const Color(0xFFBFDBFE),
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF475569), 2.2),
        );
        _solito(c, const Offset(50, 20), 6);
        _termometro(c, 32, 26, 70, .78, const Color(0xFFDC2626), 11);
        _termometro(c, 66, 26, 70, .35, const Color(0xFF2563EB), 11);
        _flecha(
          c,
          const Offset(80, 56),
          const Offset(80, 40),
          const Color(0xFFEA580C),
        );
        break;

      // ==================== CROMOS Y DIETAS ====================
      case 'herbivoro':
      case 'diente-herbivoro':
      case 'dieta-herbivoro':
        // Emblema detallado: hoja de roble lobulada + muela ancha de corona estriada con raíces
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
        final hojaRoble = Path()
          ..moveTo(16, 72)
          ..quadraticBezierTo(16, 46, 30, 38)
          ..quadraticBezierTo(26, 24, 42, 22)
          ..quadraticBezierTo(52, 14, 62, 24)
          ..quadraticBezierTo(72, 30, 60, 44)
          ..quadraticBezierTo(48, 66, 16, 72)
          ..close();
        c.drawPath(
          hojaRoble,
          _grad(
            const Rect.fromLTWH(16, 16, 56, 56),
            const Color(0xFF4ADE80),
            const Color(0xFF15803D),
          ),
        );
        c.drawPath(hojaRoble, _stroke(const Color(0xFF14532D), 2.0));
        c.drawLine(
          const Offset(18, 70),
          const Offset(54, 26),
          _stroke(const Color(0xFFBBF7D0), 1.8),
        );
        // Muela molar herbívora con raíces y crestas de esmalte
        final raizMuela = Path()
          ..moveTo(46, 58)
          ..lineTo(43, 81)
          ..quadraticBezierTo(48, 84, 52, 66)
          ..lineTo(60, 66)
          ..quadraticBezierTo(64, 84, 69, 81)
          ..lineTo(66, 58)
          ..close();
        c.drawPath(raizMuela, _fill(const Color(0xFFFDE68A)));
        c.drawPath(raizMuela, _stroke(const Color(0xFF475569), 2.0));
        final coronaMuela = RRect.fromRectAndRadius(
          const Rect.fromLTWH(38, 36, 38, 25),
          const Radius.circular(8),
        );
        c.drawRRect(
          coronaMuela,
          _grad(
            const Rect.fromLTWH(38, 36, 38, 25),
            Colors.white,
            const Color(0xFFFEF3C7),
          ),
        );
        c.drawRRect(coronaMuela, _stroke(const Color(0xFF334155), 2.2));
        for (final y in [43.0, 50.0]) {
          c.drawLine(
            Offset(44, y),
            Offset(70, y),
            _stroke(const Color(0xFF94A3B8), 2.0),
          );
        }
        break;

      case 'boca-herbivoro':
        // Cráneo/mandíbula lateral de herbívoro: incisivos delanteros, diastema ancho y fila de muelas planas
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _grad(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Color(0xFF0F172A),
            const Color(0xFF1E293B),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _stroke(const Color(0xFF38BDF8), 2.0),
        );
        // Hueso mandibular inferior con rama ascendente
        final mandHerb = Path()
          ..moveTo(14, 62)
          ..lineTo(68, 62)
          ..quadraticBezierTo(82, 62, 84, 30)
          ..lineTo(74, 28)
          ..quadraticBezierTo(70, 50, 58, 52)
          ..lineTo(14, 54)
          ..close();
        c.drawPath(
          mandHerb,
          _fill(const Color(0xFF38BDF8).withValues(alpha: 0.25)),
        );
        c.drawPath(mandHerb, _stroke(const Color(0xFF38BDF8), 2.2));
        // Incisivos cortantes delanteros
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(15, 42, 7, 13),
            const Radius.circular(2),
          ),
          _fill(Colors.white),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(23, 43, 6, 12),
            const Radius.circular(2),
          ),
          _fill(const Color(0xFFE0F2FE)),
        );
        // Muelas anchas estriadas tras el diastema (hueco sin colmillos)
        for (double x = 40; x <= 64; x += 11) {
          final m = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 40, 10, 13),
            const Radius.circular(2.5),
          );
          c.drawRRect(m, _fill(Colors.white));
          c.drawRRect(m, _stroke(const Color(0xFF0284C7), 1.4));
          c.drawLine(
            Offset(x + 2, 44),
            Offset(x + 8, 44),
            _stroke(const Color(0xFF0284C7), 1.2),
          );
        }
        break;

      case 'dieta-carnivoro':
        // Emblema detallado: gran colmillo curvo de marfil + muela carnicera en punta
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
        // Encía superior
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(22, 18, 56, 14),
            const Radius.circular(7),
          ),
          _grad(
            const Rect.fromLTWH(22, 18, 56, 14),
            const Color(0xFFFB7185),
            const Color(0xFFBE123C),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(22, 18, 56, 14),
            const Radius.circular(7),
          ),
          _stroke(const Color(0xFF881337), 2.0),
        );
        // Colmillo largo afilado
        final colmillo = Path()
          ..moveTo(27, 29)
          ..quadraticBezierTo(30, 68, 42, 82)
          ..quadraticBezierTo(48, 60, 45, 29)
          ..close();
        c.drawPath(
          colmillo,
          _grad(
            const Rect.fromLTWH(27, 29, 20, 54),
            Colors.white,
            const Color(0xFFFEF3C7),
          ),
        );
        c.drawPath(colmillo, _stroke(const Color(0xFF334155), 2.2));
        // Muela carnicera tricúspide
        final carnicera = Path()
          ..moveTo(49, 29)
          ..lineTo(54, 48)
          ..lineTo(61, 37)
          ..lineTo(68, 54)
          ..lineTo(75, 29)
          ..close();
        c.drawPath(
          carnicera,
          _grad(
            const Rect.fromLTWH(49, 29, 26, 26),
            Colors.white,
            const Color(0xFFFEF3C7),
          ),
        );
        c.drawPath(carnicera, _stroke(const Color(0xFF334155), 2.2));
        break;

      case 'boca-carnivoro':
        // Rayos X de mandíbula carnívora con grandes caninos curvos y muelas carniceras afiladas
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _grad(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Color(0xFF0F172A),
            const Color(0xFF1E293B),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _stroke(const Color(0xFFFB7185), 2.0),
        );
        final mandCarn = Path()
          ..moveTo(14, 66)
          ..lineTo(74, 66)
          ..quadraticBezierTo(84, 64, 84, 36)
          ..lineTo(74, 36)
          ..quadraticBezierTo(70, 54, 60, 56)
          ..lineTo(14, 56)
          ..close();
        c.drawPath(
          mandCarn,
          _fill(const Color(0xFFFB7185).withValues(alpha: 0.25)),
        );
        c.drawPath(mandCarn, _stroke(const Color(0xFFFB7185), 2.2));
        // Gran colmillo canino curvo
        final caninoRx = Path()
          ..moveTo(18, 56)
          ..quadraticBezierTo(20, 26, 30, 22)
          ..quadraticBezierTo(32, 42, 30, 56)
          ..close();
        c.drawPath(caninoRx, _fill(Colors.white));
        c.drawPath(caninoRx, _stroke(const Color(0xFFF43F5E), 1.5));
        // Muelas carniceras en sierra
        for (double x = 35; x <= 63; x += 13) {
          final mCarn = Path()
            ..moveTo(x, 56)
            ..lineTo(x + 4, 38)
            ..lineTo(x + 8, 47)
            ..lineTo(x + 11, 36)
            ..lineTo(x + 13, 56)
            ..close();
          c.drawPath(mCarn, _fill(Colors.white));
          c.drawPath(mCarn, _stroke(const Color(0xFFF43F5E), 1.3));
        }
        break;

      case 'dieta-omnivoro':
        // Emblema detallado: bellota de bosque + trucha plateada + muela mixta redondeada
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
        // Bellota con cúpula texturizada
        c.drawOval(
          const Rect.fromLTWH(18, 38, 24, 30),
          _grad(
            const Rect.fromLTWH(18, 38, 24, 30),
            const Color(0xFFD97706),
            const Color(0xFF92400E),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(18, 38, 24, 30),
          _stroke(const Color(0xFF451A03), 2.0),
        );
        c.drawArc(
          const Rect.fromLTWH(16, 30, 28, 20),
          math.pi,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawArc(
          const Rect.fromLTWH(16, 30, 28, 20),
          math.pi,
          math.pi,
          true,
          _stroke(const Color(0xFF451A03), 2.0),
        );
        c.drawLine(
          const Offset(30, 30),
          const Offset(30, 22),
          _stroke(const Color(0xFF451A03), 2.5),
        );
        // Pez fresco azulado a la derecha
        final colaO = Path()
          ..moveTo(80, 54)
          ..lineTo(89, 45)
          ..lineTo(89, 63)
          ..close();
        c.drawPath(colaO, _fill(const Color(0xFF0284C7)));
        c.drawPath(colaO, _stroke(const Color(0xFF0C4A6E), 1.8));
        final cuerpoPezO = Path()
          ..moveTo(45, 54)
          ..quadraticBezierTo(62, 38, 81, 54)
          ..quadraticBezierTo(62, 70, 45, 54)
          ..close();
        c.drawPath(
          cuerpoPezO,
          _grad(
            const Rect.fromLTWH(45, 40, 36, 28),
            const Color(0xFF7DD3FC),
            const Color(0xFF0284C7),
          ),
        );
        c.drawPath(cuerpoPezO, _stroke(const Color(0xFF0C4A6E), 2.0));
        c.drawCircle(const Offset(53, 52), 2.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'boca-omnivoro':
        // Rayos X de mandíbula omnívora: incisivos, canino moderado y molares redondeados
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _grad(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Color(0xFF0F172A),
            const Color(0xFF1E293B),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 12, 84, 76),
            const Radius.circular(14),
          ),
          _stroke(const Color(0xFFFBBF24), 2.0),
        );
        final mandOmn = Path()
          ..moveTo(14, 64)
          ..lineTo(72, 64)
          ..quadraticBezierTo(84, 62, 84, 34)
          ..lineTo(74, 34)
          ..quadraticBezierTo(70, 52, 60, 54)
          ..lineTo(14, 54)
          ..close();
        c.drawPath(
          mandOmn,
          _fill(const Color(0xFFFBBF24).withValues(alpha: 0.25)),
        );
        c.drawPath(mandOmn, _stroke(const Color(0xFFFBBF24), 2.2));
        // Incisivo
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 42, 7, 12),
            const Radius.circular(2),
          ),
          _fill(Colors.white),
        );
        // Colmillo medio
        final colmOmn = Path()
          ..moveTo(26, 54)
          ..lineTo(31, 33)
          ..lineTo(37, 54)
          ..close();
        c.drawPath(colmOmn, _fill(const Color(0xFFFEF08A)));
        // Muelas bunodontas redondeadas
        for (final x in [41.0, 55.0]) {
          final mOmn = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 42, 12, 12),
            const Radius.circular(4),
          );
          c.drawRRect(mOmn, _fill(Colors.white));
          c.drawRRect(mOmn, _stroke(const Color(0xFFD97706), 1.4));
        }
        break;

      case 'pico-garra':
      case 'adaptacion-desgarrar':
        // Emblema detallado: pico ganchudo de rapaz + garra curva prensil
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
          _stroke(const Color(0xFFB45309), 2.2),
        );
        // Cera y pico curvado hacia abajo
        final picoRapaz = Path()
          ..moveTo(20, 28)
          ..quadraticBezierTo(68, 20, 76, 58)
          ..quadraticBezierTo(62, 46, 46, 46)
          ..lineTo(20, 46)
          ..close();
        c.drawPath(
          picoRapaz,
          _grad(
            const Rect.fromLTWH(20, 20, 58, 40),
            const Color(0xFFFACC15),
            const Color(0xFFD97706),
          ),
        );
        c.drawPath(picoRapaz, _stroke(const Color(0xFF78350F), 2.3));
        // Punta oscura del gancho
        final puntaNegra = Path()
          ..moveTo(64, 38)
          ..quadraticBezierTo(74, 44, 76, 58)
          ..quadraticBezierTo(67, 49, 59, 47)
          ..close();
        c.drawPath(puntaNegra, _fill(const Color(0xFF1E293B)));
        // Garra curvada inferior
        final garraCurva = Path()
          ..moveTo(28, 66)
          ..quadraticBezierTo(50, 58, 60, 80)
          ..quadraticBezierTo(44, 68, 28, 74)
          ..close();
        c.drawPath(garraCurva, _fill(const Color(0xFF1E293B)));
        c.drawPath(garraCurva, _stroke(const Color(0xFF0F172A), 1.8));
        break;

      case 'adaptacion-filtrar-pescar':
        // Emblema detallado: pico acuático con laminillas filtradoras y ondas de charca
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
        final picoAcuatico = Path()
          ..moveTo(16, 36)
          ..lineTo(72, 34)
          ..quadraticBezierTo(86, 44, 72, 54)
          ..lineTo(16, 50)
          ..close();
        c.drawPath(
          picoAcuatico,
          _grad(
            const Rect.fromLTWH(16, 34, 70, 22),
            const Color(0xFFFBBF24),
            const Color(0xFFD97706),
          ),
        );
        c.drawPath(picoAcuatico, _stroke(const Color(0xFF78350F), 2.2));
        for (double x = 24; x <= 68; x += 6.5) {
          c.drawLine(
            Offset(x, 38),
            Offset(x, 51),
            _stroke(const Color(0xFF78350F), 1.8),
          );
        }
        final onda1 = Path()
          ..moveTo(18, 66)
          ..quadraticBezierTo(34, 58, 50, 66)
          ..quadraticBezierTo(66, 74, 82, 66);
        final onda2 = Path()
          ..moveTo(24, 76)
          ..quadraticBezierTo(38, 70, 52, 76)
          ..quadraticBezierTo(66, 82, 78, 76);
        c.drawPath(onda1, _stroke(const Color(0xFF0284C7), 2.8));
        c.drawPath(onda2, _stroke(const Color(0xFF38BDF8), 2.2));
        break;

      case 'adaptacion-triturar-roer':
        // Emblema detallado: par de incisivos en cincel de esmalte naranja + avellana leñosa
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFECFDF5),
            const Color(0xFFA7F3D0),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFF059669), 2.2),
        );
        for (final x in [33.0, 51.0]) {
          final inc = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 16, 15, 34),
            const Radius.circular(3.5),
          );
          c.drawRRect(
            inc,
            _grad(
              Rect.fromLTWH(x, 16, 15, 34),
              const Color(0xFFFB923C),
              const Color(0xFFEA580C),
            ),
          );
          c.drawRRect(inc, _stroke(const Color(0xFF7C2D12)));
          // Bisel cortante blanco en el filo inferior
          c.drawRect(
            Rect.fromLTWH(x + 2, 44, 11, 5),
            _fill(const Color(0xFFFFFBEB)),
          );
        }
        // Fruto seco de cáscara dura debajo
        c.drawOval(
          const Rect.fromLTWH(30, 56, 40, 28),
          _grad(
            const Rect.fromLTWH(30, 56, 40, 28),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(30, 56, 40, 28),
          _stroke(const Color(0xFF451A03), 2.2),
        );
        c.drawLine(
          const Offset(50, 56),
          const Offset(46, 69),
          _stroke(const Color(0xFFFEF08A), 2.2),
        );
        c.drawLine(
          const Offset(46, 69),
          const Offset(53, 82),
          _stroke(const Color(0xFFFEF08A), 2.2),
        );
        break;

      case 'branquias':
      case 'huella-garra':
        // Emblema de huella digitígrada con almohadilla plantar y 4 dedos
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
          _stroke(const Color(0xFFB45309), 2.2),
        );
        final cojinete = Path()
          ..moveTo(34, 68)
          ..quadraticBezierTo(32, 52, 50, 50)
          ..quadraticBezierTo(68, 52, 66, 68)
          ..quadraticBezierTo(58, 76, 50, 72)
          ..quadraticBezierTo(42, 76, 34, 68)
          ..close();
        c.drawPath(cojinete, _fill(const Color(0xFF44403C)));
        c.drawPath(cojinete, _stroke(const Color(0xFF1C1917), 2.0));
        for (final pos in [
          const Offset(27, 43),
          const Offset(42, 33),
          const Offset(58, 33),
          const Offset(73, 43),
        ]) {
          c.drawOval(
            Rect.fromCenter(center: pos, width: 12, height: 16),
            _fill(const Color(0xFF44403C)),
          );
          c.drawOval(
            Rect.fromCenter(center: pos, width: 12, height: 16),
            _stroke(const Color(0xFF1C1917), 1.8),
          );
          final una = Path()
            ..moveTo(pos.dx - 3, pos.dy - 10)
            ..lineTo(pos.dx, pos.dy - 18)
            ..lineTo(pos.dx + 3, pos.dy - 10)
            ..close();
          c.drawPath(una, _fill(const Color(0xFF1C1917)));
        }
        break;

      case 'lobo-huella':
      case 'lobo-iberico':
        // Lobo ibérico detallado con pelaje en capas, pecho crema, cola tupida y mirada expresiva
        _sombraSuelo(c, 50, 87, 32);
        // Cola tupida en dos tonos
        final colaLobo = Path()
          ..moveTo(22, 54)
          ..quadraticBezierTo(6, 56, 9, 72)
          ..quadraticBezierTo(18, 70, 26, 60)
          ..close();
        c.drawPath(
          colaLobo,
          _grad(
            const Rect.fromLTWH(6, 54, 22, 20),
            const Color(0xFF64748B),
            const Color(0xFF334155),
          ),
        );
        c.drawPath(colaLobo, _stroke(const Color(0xFF1E293B), 2.0));
        // Patas traseras (plano posterior más oscuro)
        for (final x in [25.0, 52.0]) {
          final pTras = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 62, 7.5, 23),
            const Radius.circular(3.5),
          );
          c.drawRRect(pTras, _fill(const Color(0xFF475569)));
          c.drawRRect(pTras, _stroke(const Color(0xFF1E293B), 1.9));
        }
        // Cuerpo musculoso con lomo gris pizarra
        final cuerpoLobo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 44, 46, 24),
          const Radius.circular(12),
        );
        c.drawRRect(
          cuerpoLobo,
          _grad(
            const Rect.fromLTWH(20, 44, 46, 24),
            const Color(0xFF94A3B8),
            const Color(0xFF475569),
          ),
        );
        // Pecho y vientre claros
        c.drawOval(
          const Rect.fromLTWH(28, 55, 34, 12),
          _fill(const Color(0xFFE2E8F0)),
        );
        c.drawRRect(cuerpoLobo, _stroke(const Color(0xFF1E293B)));
        // Patas delanteras (primer plano)
        for (final x in [32.0, 59.0]) {
          final pDel = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 63, 7.5, 23),
            const Radius.circular(3.5),
          );
          c.drawRRect(pDel, _fill(const Color(0xFF64748B)));
          c.drawRRect(pDel, _stroke(const Color(0xFF1E293B), 1.9));
        }
        // Cuello tupido y cabeza
        final orejaTrasL = Path()
          ..moveTo(54, 30)
          ..lineTo(57, 13)
          ..lineTo(64, 27)
          ..close();
        c.drawPath(orejaTrasL, _fill(const Color(0xFF334155)));
        c.drawPath(orejaTrasL, _stroke(const Color(0xFF1E293B), 1.9));
        c.drawCircle(
          const Offset(63, 39),
          14.5,
          _grad(
            const Rect.fromLTWH(48, 24, 30, 30),
            const Color(0xFF94A3B8),
            const Color(0xFF475569),
          ),
        );
        // Hocico alargado bicolor
        final hocicoL = RRect.fromRectAndRadius(
          const Rect.fromLTWH(68, 35, 21, 12),
          const Radius.circular(5.5),
        );
        c.drawRRect(hocicoL, _fill(const Color(0xFF64748B)));
        c.drawOval(
          const Rect.fromLTWH(66, 41, 21, 7),
          _fill(const Color(0xFFF1F5F9)),
        );
        c.drawRRect(hocicoL, _stroke(const Color(0xFF1E293B), 2.0));
        c.drawCircle(
          const Offset(63, 39),
          14.5,
          _stroke(const Color(0xFF1E293B)),
        );
        // Oreja delantera con interior rosado
        final orejaDelL = Path()
          ..moveTo(60, 29)
          ..lineTo(65, 13)
          ..lineTo(72, 29)
          ..close();
        c.drawPath(orejaDelL, _fill(const Color(0xFF64748B)));
        c.drawPath(orejaDelL, _stroke(const Color(0xFF1E293B), 1.9));
        final orejaIntL = Path()
          ..moveTo(62, 27)
          ..lineTo(65, 17)
          ..lineTo(69, 27)
          ..close();
        c.drawPath(orejaIntL, _fill(const Color(0xFFFDA4AF)));
        _ojo(c, 68, 35, 2.8);
        c.drawCircle(const Offset(87, 38), 3.0, _fill(const Color(0xFF0F172A)));
        break;

      case 'lince-huella':
      case 'lince-cazador':
        // Lince ibérico detallado: pelaje ocre moteado, patillas blancas y pinceles negros en las orejas
        _sombraSuelo(c, 50, 87, 31);
        // Cola corta con borla negra característica del lince
        final colaLince = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 50, 14, 7),
          const Radius.circular(3.5),
        );
        c.drawRRect(colaLince, _fill(const Color(0xFFD97706)));
        c.drawCircle(
          const Offset(12, 53.5),
          4.0,
          _fill(const Color(0xFF0F172A)),
        );
        c.drawRRect(colaLince, _stroke(const Color(0xFF451A03), 1.9));
        // Patas traseras
        for (final x in [24.0, 52.0]) {
          final pTras = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 62, 7.5, 23),
            const Radius.circular(3.5),
          );
          c.drawRRect(pTras, _fill(const Color(0xFFB45309)));
          c.drawRRect(pTras, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuerpo ocre leonado con vientre crema y motas oscuras
        final cuerpoLince = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 45, 45, 23),
          const Radius.circular(11.5),
        );
        c.drawRRect(
          cuerpoLince,
          _grad(
            const Rect.fromLTWH(20, 45, 45, 23),
            const Color(0xFFFBBF24),
            const Color(0xFFD97706),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(27, 57, 31, 10),
          _fill(const Color(0xFFFFFBEB)),
        );
        c.drawRRect(cuerpoLince, _stroke(const Color(0xFF451A03)));
        for (final m in [
          const Offset(30, 52),
          const Offset(38, 49),
          const Offset(44, 54),
          const Offset(52, 50),
          const Offset(35, 57),
        ]) {
          c.drawCircle(m, 2.2, _fill(const Color(0xFF451A03)));
        }
        // Patas delanteras
        for (final x in [31.0, 58.0]) {
          final pDel = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 63, 7.5, 23),
            const Radius.circular(3.5),
          );
          c.drawRRect(pDel, _fill(const Color(0xFFF59E0B)));
          c.drawRRect(pDel, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cabeza con patillas blancas (barba de lince) y pinceles negros
        final patillas = Path()
          ..moveTo(52, 42)
          ..lineTo(47, 54)
          ..lineTo(60, 52)
          ..lineTo(75, 54)
          ..lineTo(78, 42)
          ..close();
        c.drawPath(patillas, _fill(const Color(0xFFFFFBEB)));
        c.drawPath(patillas, _stroke(const Color(0xFF451A03), 1.8));
        c.drawCircle(
          const Offset(64, 39),
          14.0,
          _grad(
            const Rect.fromLTWH(50, 25, 28, 28),
            const Color(0xFFFBBF24),
            const Color(0xFFD97706),
          ),
        );
        c.drawCircle(
          const Offset(64, 39),
          14.0,
          _stroke(const Color(0xFF451A03)),
        );
        for (final ox in [56.0, 68.0]) {
          final oreja = Path()
            ..moveTo(ox - 4, 28)
            ..lineTo(ox, 16)
            ..lineTo(ox + 5, 28)
            ..close();
          c.drawPath(oreja, _fill(const Color(0xFFD97706)));
          c.drawPath(oreja, _stroke(const Color(0xFF451A03), 1.9));
          // Pincel negro corto y espeso en la punta de la oreja.
          final pincel = Path()
            ..moveTo(ox - 1.6, 17)
            ..lineTo(ox + .6, 10)
            ..lineTo(ox + 2.2, 17)
            ..close();
          c.drawPath(pincel, _fill(const Color(0xFF0F172A)));
        }
        // Rayas oscuras en las patillas, como en el lince de verdad.
        for (final (a, b) in [
          (const Offset(50, 47), const Offset(55, 49.5)),
          (const Offset(52, 51), const Offset(57, 52)),
          (const Offset(76, 46), const Offset(72, 48.5)),
          (const Offset(75, 50.5), const Offset(70, 51.5)),
        ]) {
          c.drawLine(a, b, _stroke(const Color(0xFF451A03), 1.5));
        }
        // Motas también en las patas.
        for (final m in [
          const Offset(34.5, 70),
          const Offset(34.5, 77),
          const Offset(61.5, 71),
          const Offset(27.5, 68),
          const Offset(55.5, 69),
        ]) {
          c.drawCircle(m, 1.5, _fill(const Color(0xFF451A03)));
        }
        _ojo(c, 67, 37, 2.8);
        c.drawCircle(
          const Offset(75.5, 41.5),
          2.0,
          _fill(const Color(0xFF7C2D12)),
        );
        final boca = Path()
          ..moveTo(75.5, 43.5)
          ..quadraticBezierTo(74, 46, 71, 45.5);
        c.drawPath(boca, _stroke(const Color(0xFF451A03), 1.2));
        break;

      case 'huella-pezuna':
        // Emblema detallado de pezuña hendida simétrica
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
          _stroke(const Color(0xFF92400E), 2.2),
        );
        final pezIzq = Path()
          ..moveTo(46, 20)
          ..quadraticBezierTo(22, 36, 28, 76)
          ..quadraticBezierTo(38, 78, 46, 70)
          ..close();
        final pezDer = Path()
          ..moveTo(54, 20)
          ..quadraticBezierTo(78, 36, 72, 76)
          ..quadraticBezierTo(62, 78, 54, 70)
          ..close();
        c.drawPath(
          pezIzq,
          _grad(
            const Rect.fromLTWH(24, 20, 24, 58),
            const Color(0xFF57534E),
            const Color(0xFF292524),
          ),
        );
        c.drawPath(
          pezDer,
          _grad(
            const Rect.fromLTWH(52, 20, 24, 58),
            const Color(0xFF57534E),
            const Color(0xFF292524),
          ),
        );
        c.drawPath(pezIzq, _stroke(const Color(0xFF0F172A), 2.2));
        c.drawPath(pezDer, _stroke(const Color(0xFF0F172A), 2.2));
        break;

      case 'huella-palmeada':
        // Emblema detallado de huella palmeada con membrana interdigital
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
        final memb = Path()
          ..moveTo(50, 78)
          ..lineTo(22, 42)
          ..quadraticBezierTo(34, 34, 38, 27)
          ..quadraticBezierTo(45, 32, 50, 23)
          ..quadraticBezierTo(55, 32, 62, 27)
          ..quadraticBezierTo(66, 34, 78, 42)
          ..close();
        c.drawPath(
          memb,
          _fill(const Color(0xFF38BDF8).withValues(alpha: 0.65)),
        );
        c.drawPath(memb, _stroke(const Color(0xFF0284C7), 2.2));
        for (final dest in [
          const Offset(22, 42),
          const Offset(38, 27),
          const Offset(50, 23),
          const Offset(62, 27),
          const Offset(78, 42),
        ]) {
          c.drawLine(
            const Offset(50, 76),
            dest,
            _stroke(const Color(0xFF78350F), 3.2),
          );
          c.drawCircle(dest, 3.6, _fill(const Color(0xFF451A03)));
        }
        break;

      case 'nutria-huella':
        // Nutria de río detallada con cuerpo hidrodinámico, garganta crema y bigotes sensoriales
        _sombraSuelo(c, 50, 85, 34, 6.0);
        // Ondas suaves de río
        c.drawArc(
          const Rect.fromLTWH(12, 68, 76, 14),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF38BDF8), 3.0),
        );
        final colaNutria = Path()
          ..moveTo(24, 56)
          ..quadraticBezierTo(6, 60, 8, 72)
          ..quadraticBezierTo(20, 68, 28, 61)
          ..close();
        c.drawPath(colaNutria, _fill(const Color(0xFF78350F)));
        c.drawPath(colaNutria, _stroke(const Color(0xFF451A03), 2.0));
        final cuerpoNutria = RRect.fromRectAndRadius(
          const Rect.fromLTWH(21, 45, 48, 22),
          const Radius.circular(11),
        );
        c.drawRRect(
          cuerpoNutria,
          _grad(
            const Rect.fromLTWH(21, 45, 48, 22),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(30, 55, 36, 11),
          _fill(const Color(0xFFFEF3C7)),
        );
        c.drawRRect(cuerpoNutria, _stroke(const Color(0xFF451A03)));
        c.drawCircle(
          const Offset(69, 41),
          12.5,
          _grad(
            const Rect.fromLTWH(56, 28, 26, 26),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawCircle(
          const Offset(69, 41),
          12.5,
          _stroke(const Color(0xFF451A03)),
        );
        c.drawCircle(const Offset(61, 31), 4.2, _fill(const Color(0xFF78350F)));
        c.drawCircle(
          const Offset(61, 31),
          4.2,
          _stroke(const Color(0xFF451A03), 1.8),
        );
        c.drawOval(
          const Rect.fromLTWH(69, 41, 15, 9),
          _fill(const Color(0xFFFFFBEB)),
        );
        c.drawOval(
          const Rect.fromLTWH(69, 41, 15, 9),
          _stroke(const Color(0xFF451A03), 1.7),
        );
        c.drawCircle(const Offset(81, 43), 2.5, _fill(const Color(0xFF0F172A)));
        c.drawLine(
          const Offset(75, 46),
          const Offset(88, 44),
          _stroke(const Color(0xFF475569), 1.6),
        );
        c.drawLine(
          const Offset(75, 48),
          const Offset(88, 50),
          _stroke(const Color(0xFF475569), 1.6),
        );
        _ojo(c, 71, 37, 2.5);
        break;

      default:
        return false;
    }
    return true;
  }
}
