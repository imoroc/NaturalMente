part of '../dibujos_nuevos_juegos.dart';

extension on _PintorNuevoJuego {
  /// Iconos de las estaciones y el huerto. Devuelve `false` si [id] no es de esta sección.
  bool _iconoEstaciones(Canvas c, String id) {
    switch (id) {
      // ==================== ESTACIONES Y HUERTO ====================
      case 'hoja-caduca':
      case 'arbol-caduco':
      case 'arbol-caduca':
        // Emblema estacional de árbol caducifolio: mitad primavera verde, mitad otoño ocre con caída de hoja
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFFFBEB),
            const Color(0xFFFED7AA),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFEA580C), 2.2),
        );
        final hojaCadIzq = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(18, 36, 32, 70)
          ..lineTo(50, 70)
          ..close();
        final hojaCadDer = Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(82, 36, 68, 70)
          ..lineTo(50, 70)
          ..close();
        c.drawPath(hojaCadIzq, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaCadDer, _fill(const Color(0xFFEA580C)));
        c.drawPath(hojaCadIzq, _stroke(const Color(0xFF15803D), 2.0));
        c.drawPath(hojaCadDer, _stroke(const Color(0xFF9A3412), 2.0));
        c.drawLine(
          const Offset(50, 18),
          const Offset(50, 84),
          _stroke(const Color(0xFF78350F), 3.2),
        );
        c.drawLine(
          const Offset(50, 44),
          const Offset(36, 34),
          _stroke(const Color(0xFF15803D), 1.8),
        );
        c.drawLine(
          const Offset(50, 44),
          const Offset(64, 34),
          _stroke(const Color(0xFF9A3412), 1.8),
        );
        break;

      case 'haya-otono':
      case 'haya-bosque':
      case 'hayedo-niebla':
        // Haya común: tronco esbelto gris plateado liso con lenticelas y copa ovalada frondosa en capas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        final troncoHaya = Path()
          ..moveTo(43, 86)
          ..quadraticBezierTo(46, 68, 46, 48)
          ..lineTo(54, 48)
          ..quadraticBezierTo(54, 68, 57, 86)
          ..close();
        c.drawPath(
          troncoHaya,
          _grad(
            const Rect.fromLTWH(43, 48, 14, 38),
            const Color(0xFF94A3B8),
            const Color(0xFF64748B),
          ),
        );
        c.drawPath(troncoHaya, _stroke(const Color(0xFF334155), 1.9));
        for (final y in [58.0, 66.0, 74.0]) {
          c.drawLine(
            Offset(46, y),
            Offset(52, y),
            _stroke(const Color(0xFFCBD5E1), 1.4),
          );
        }
        for (final (cx, cy, r, col) in [
          (34.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (66.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (50.0, 32.0, 22.0, const Color(0xFF22C55E)),
          (42.0, 28.0, 13.0, const Color(0xFF4ADE80)),
          (58.0, 30.0, 12.0, const Color(0xFF4ADE80)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
        }
        c.drawArc(
          const Rect.fromLTWH(26, 12, 48, 42),
          math.pi * 0.9,
          math.pi * 1.2,
          false,
          _stroke(const Color(0xFF14532D), 2.2),
        );
        break;

      case 'roble-bosque':
      case 'roble-lobulada':
      case 'robledal-humedo':
        // Roble: tronco robusto agrietado con raíces marcadas, copa lobulada vigorosa y bellotas
        _sombraSuelo(c, 50, 86, 30, 6.0);
        final troncoRoble = Path()
          ..moveTo(39, 86)
          ..quadraticBezierTo(44, 72, 43, 48)
          ..lineTo(57, 48)
          ..quadraticBezierTo(56, 72, 61, 86)
          ..close();
        c.drawPath(
          troncoRoble,
          _grad(
            const Rect.fromLTWH(39, 48, 22, 38),
            const Color(0xFF78350F),
            const Color(0xFF451A03),
          ),
        );
        c.drawPath(troncoRoble, _stroke(const Color(0xFF292524), 2.0));
        c.drawLine(
          const Offset(48, 54),
          const Offset(47, 82),
          _stroke(const Color(0xFF451A03), 1.6),
        );
        for (final (cx, cy, r, col) in [
          (31.0, 43.0, 16.0, const Color(0xFF15803D)),
          (69.0, 43.0, 16.0, const Color(0xFF15803D)),
          (50.0, 34.0, 22.0, const Color(0xFF16A34A)),
          (38.0, 29.0, 14.0, const Color(0xFF22C55E)),
          (62.0, 29.0, 14.0, const Color(0xFF22C55E)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
          c.drawCircle(
            Offset(cx, cy),
            r,
            _stroke(const Color(0xFF14532D), 1.6),
          );
        }
        for (final (bx, by) in [(35.0, 42.0), (60.0, 38.0)]) {
          c.drawOval(
            Rect.fromLTWH(bx, by, 6.5, 9.5),
            _fill(const Color(0xFFD97706)),
          );
          c.drawOval(
            Rect.fromLTWH(bx, by, 6.5, 9.5),
            _stroke(const Color(0xFF451A03), 1.4),
          );
          c.drawArc(
            Rect.fromLTWH(bx - 1, by - 3, 8.5, 6),
            math.pi,
            math.pi,
            true,
            _fill(const Color(0xFF78350F)),
          );
        }
        break;

      case 'roble-otono':
        // Árbol caducifolio en otoño de copa cobriza/dorada con hojas desprendiéndose
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(
          const Rect.fromLTWH(44, 52, 12, 34),
          _fill(const Color(0xFF78350F)),
        );
        c.drawRect(
          const Rect.fromLTWH(44, 52, 12, 34),
          _stroke(const Color(0xFF451A03), 1.8),
        );
        c.drawCircle(const Offset(34, 42), 16, _fill(const Color(0xFFD97706)));
        c.drawCircle(const Offset(66, 42), 16, _fill(const Color(0xFFEA580C)));
        c.drawCircle(const Offset(50, 34), 22, _fill(const Color(0xFFF59E0B)));
        c.drawOval(
          const Rect.fromLTWH(20, 68, 9, 5.5),
          _fill(const Color(0xFFEA580C)),
        );
        c.drawOval(
          const Rect.fromLTWH(70, 72, 9, 5.5),
          _fill(const Color(0xFFF59E0B)),
        );
        break;

      case 'cerezo-valle':
        // Cerezo en verano: tronco rojizo anillado, copa verde fresca y parejas de cerezas rojas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(
          const Rect.fromLTWH(44, 50, 12, 36),
          _fill(const Color(0xFF7C2D12)),
        );
        c.drawRect(
          const Rect.fromLTWH(44, 50, 12, 36),
          _stroke(const Color(0xFF451A03), 1.9),
        );
        for (final y in [58.0, 68.0, 76.0]) {
          c.drawLine(
            Offset(45, y),
            Offset(55, y),
            _stroke(const Color(0xFFB45309), 1.4),
          );
        }
        for (final (cx, cy, r, col) in [
          (34.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (66.0, 42.0, 16.0, const Color(0xFF16A34A)),
          (50.0, 32.0, 21.0, const Color(0xFF22C55E)),
        ]) {
          c.drawCircle(Offset(cx, cy), r, _fill(col));
          c.drawCircle(
            Offset(cx, cy),
            r,
            _stroke(const Color(0xFF14532D), 1.7),
          );
        }
        for (final (px, py) in [(36.0, 36.0), (58.0, 34.0)]) {
          c.drawLine(
            Offset(px, py),
            Offset(px - 4, py + 8),
            _stroke(const Color(0xFF14532D), 1.5),
          );
          c.drawLine(
            Offset(px, py),
            Offset(px + 4, py + 8),
            _stroke(const Color(0xFF14532D), 1.5),
          );
          c.drawCircle(
            Offset(px - 4, py + 9),
            3.6,
            _fill(const Color(0xFFE11D48)),
          );
          c.drawCircle(
            Offset(px + 4, py + 9),
            3.6,
            _fill(const Color(0xFFBE123C)),
          );
        }
        break;

      case 'cerezo-flor':
        // Cerezo en floración primaveral: copa cubierta de flores rosadas y blancas
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(
          const Rect.fromLTWH(44, 52, 12, 34),
          _fill(const Color(0xFF7C2D12)),
        );
        c.drawCircle(const Offset(34, 42), 16, _fill(const Color(0xFFF9A8D4)));
        c.drawCircle(const Offset(66, 42), 16, _fill(const Color(0xFFF472B6)));
        c.drawCircle(const Offset(50, 34), 22, _fill(const Color(0xFFFBCFE8)));
        for (final (fx, fy) in [
          (38.0, 34.0),
          (52.0, 26.0),
          (62.0, 38.0),
          (44.0, 44.0),
        ]) {
          c.drawCircle(Offset(fx, fy), 3.5, _fill(Colors.white));
          c.drawCircle(Offset(fx, fy), 1.5, _fill(const Color(0xFFE11D48)));
        }
        break;

      case 'arbol-perenne':
        // Emblema de árbol perenne: hoja verde constante durante las 4 estaciones junto a copo invernal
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
        final hojaPer = Path()
          ..moveTo(28, 72)
          ..quadraticBezierTo(28, 26, 74, 24)
          ..quadraticBezierTo(70, 68, 28, 72)
          ..close();
        c.drawPath(hojaPer, _fill(const Color(0xFF15803D)));
        c.drawPath(hojaPer, _stroke(const Color(0xFF14532D), 2.2));
        c.drawLine(
          const Offset(28, 72),
          const Offset(66, 30),
          _stroke(const Color(0xFF86EFAC), 2.2),
        );
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          c.drawLine(
            Offset(32 + math.cos(a) * 9, 32 + math.sin(a) * 9),
            Offset(32 - math.cos(a) * 9, 32 - math.sin(a) * 9),
            _stroke(const Color(0xFF0284C7), 2.2),
          );
        }
        break;

      case 'pino-verde':
      case 'pino-acicula':
      case 'pinar-cumbre':
        // Pino de porte cónico/aparasolado en pisos de acículas verdes y piñas colgantes
        _sombraSuelo(c, 50, 86, 26, 5.5);
        c.drawRect(
          const Rect.fromLTWH(44, 58, 12, 28),
          _fill(const Color(0xFF78350F)),
        );
        c.drawRect(
          const Rect.fromLTWH(44, 58, 12, 28),
          _stroke(const Color(0xFF451A03), 1.9),
        );
        for (final (y, w) in [(48.0, 30.0), (35.0, 24.0), (22.0, 17.0)]) {
          final copa = Path()
            ..moveTo(50, y - 11)
            ..lineTo(50 - w, y + 15)
            ..quadraticBezierTo(50, y + 19, 50 + w, y + 15)
            ..close();
          c.drawPath(
            copa,
            _grad(
              Rect.fromLTWH(50 - w, y - 11, w * 2, 30),
              const Color(0xFF22C55E),
              const Color(0xFF15803D),
            ),
          );
          c.drawPath(copa, _stroke(const Color(0xFF14532D), 1.9));
        }
        for (final (px, py) in [(34.0, 50.0), (62.0, 44.0)]) {
          c.drawOval(
            Rect.fromLTWH(px, py, 6.5, 10.5),
            _fill(const Color(0xFF92400E)),
          );
          c.drawOval(
            Rect.fromLTWH(px, py, 6.5, 10.5),
            _stroke(const Color(0xFF451A03), 1.4),
          );
        }
        break;

      case 'encina-dehesa':
      case 'encina-coriacea':
      case 'encinar-seco':
        // Encina mediterránea: tronco oscuro bifurcado y densa copa redondeada verde encina con bellotas
        _sombraSuelo(c, 50, 86, 30, 6.0);
        final troncoEncina = Path()
          ..moveTo(41, 86)
          ..quadraticBezierTo(44, 68, 42, 50)
          ..lineTo(58, 50)
          ..quadraticBezierTo(56, 68, 59, 86)
          ..close();
        c.drawPath(troncoEncina, _fill(const Color(0xFF44403C)));
        c.drawPath(troncoEncina, _stroke(const Color(0xFF1C1917), 2.0));
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 38),
          _grad(
            const Rect.fromLTWH(16, 20, 68, 38),
            const Color(0xFF15803D),
            const Color(0xFF14532D),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 38),
          _stroke(const Color(0xFF052E16), 2.2),
        );
        c.drawOval(
          const Rect.fromLTWH(26, 25, 46, 18),
          _fill(const Color(0xFF166534)),
        );
        c.drawOval(
          const Rect.fromLTWH(47, 38, 6.5, 10),
          _fill(const Color(0xFF92400E)),
        );
        c.drawArc(
          const Rect.fromLTWH(46, 35, 8.5, 6),
          math.pi,
          math.pi,
          true,
          _fill(const Color(0xFF57534E)),
        );
        break;

      case 'olivo-campo':
      case 'olivo-lanceolada':
        // Olivo mediterráneo de tronco retorcido centenario y copa verde plateada con aceitunas
        _sombraSuelo(c, 50, 86, 29, 5.8);
        final troncoOlivo = Path()
          ..moveTo(38, 86)
          ..quadraticBezierTo(47, 68, 41, 50)
          ..lineTo(57, 50)
          ..quadraticBezierTo(53, 68, 62, 86)
          ..close();
        c.drawPath(
          troncoOlivo,
          _grad(
            const Rect.fromLTWH(38, 50, 24, 36),
            const Color(0xFF78716C),
            const Color(0xFF44403C),
          ),
        );
        c.drawPath(troncoOlivo, _stroke(const Color(0xFF292524), 2.0));
        c.drawLine(
          const Offset(45, 82),
          const Offset(48, 56),
          _stroke(const Color(0xFF292524), 1.5),
        );
        c.drawOval(
          const Rect.fromLTWH(18, 22, 64, 34),
          _grad(
            const Rect.fromLTWH(18, 22, 64, 34),
            const Color(0xFF84CC16),
            const Color(0xFF4D7C0F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(18, 22, 64, 34),
          _stroke(const Color(0xFF365314)),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 26, 44, 15),
          _fill(const Color(0xFFA3E635).withValues(alpha: 0.45)),
        );
        for (final (ox, oy) in [(36.0, 36.0), (58.0, 38.0)]) {
          c.drawOval(
            Rect.fromLTWH(ox, oy, 5.5, 8),
            _fill(const Color(0xFF365314)),
          );
          c.drawOval(
            Rect.fromLTWH(ox, oy, 5.5, 8),
            _stroke(const Color(0xFF1A2E05), 1.3),
          );
        }
        break;

      case 'formas-hoja':
      case 'hoja-aguja':
        // Emblema conceptual de resistencia invernal: cristal de escarcha y gota de resina protectora (sin dibujar la hoja del reto)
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
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          c.drawLine(
            Offset(38 + math.cos(a) * 16, 46 + math.sin(a) * 16),
            Offset(38 - math.cos(a) * 16, 46 - math.sin(a) * 16),
            _stroke(const Color(0xFF0284C7), 2.8),
          );
        }
        final gotaResina = Path()
          ..moveTo(68, 30)
          ..quadraticBezierTo(82, 52, 68, 70)
          ..quadraticBezierTo(54, 52, 68, 30)
          ..close();
        c.drawPath(
          gotaResina,
          _grad(
            const Rect.fromLTWH(54, 30, 28, 40),
            const Color(0xFFFACC15),
            const Color(0xFFD97706),
          ),
        );
        c.drawPath(gotaResina, _stroke(const Color(0xFF78350F), 2.0));
        break;

      case 'hoja-lobulada-aserrada':
        // Emblema conceptual de reposo otoñal: ráfaga de viento de otoño y yema invernal protegida (sin dibujar la hoja del reto)
        c.drawCircle(
          const Offset(50, 50),
          43,
          _grad(
            const Rect.fromLTWH(7, 7, 86, 86),
            const Color(0xFFFEF3C7),
            const Color(0xFFFDE68A),
          ),
        );
        c.drawCircle(
          const Offset(50, 50),
          43,
          _stroke(const Color(0xFFD97706), 2.2),
        );
        for (final y in [34.0, 48.0]) {
          final rafa = Path()
            ..moveTo(18, y)
            ..quadraticBezierTo(42, y - 8, 62, y)
            ..quadraticBezierTo(74, y + 5, 78, y - 3);
          c.drawPath(rafa, _stroke(const Color(0xFFEA580C), 3.0));
        }
        c.drawLine(
          const Offset(24, 72),
          const Offset(58, 58),
          _stroke(const Color(0xFF78350F), 5.0),
        );
        final yema = Path()
          ..moveTo(54, 58)
          ..quadraticBezierTo(68, 46, 76, 54)
          ..quadraticBezierTo(68, 66, 54, 58)
          ..close();
        c.drawPath(yema, _fill(const Color(0xFFB45309)));
        c.drawPath(yema, _stroke(const Color(0xFF451A03), 2.0));
        break;

      case 'hoja-entera-dura':
        // Emblema conceptual de resistencia a la sequía: sol estival y escudo ceroso reteniendo una gota de agua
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
        c.drawCircle(const Offset(30, 30), 9, _fill(const Color(0xFFF59E0B)));
        c.drawArc(
          const Rect.fromLTWH(28, 34, 46, 44),
          math.pi * 1.1,
          math.pi * 0.85,
          false,
          _stroke(const Color(0xFFD97706), 3.5),
        );
        final gotaAgua = Path()
          ..moveTo(56, 44)
          ..quadraticBezierTo(70, 62, 56, 74)
          ..quadraticBezierTo(42, 62, 56, 44)
          ..close();
        c.drawPath(gotaAgua, _fill(const Color(0xFF38BDF8)));
        c.drawPath(gotaAgua, _stroke(const Color(0xFF0284C7), 2.0));
        break;

      case 'cedro-aguja':
        // Cedro de porte piramidal escalonado en pisos horizontales con piñas erguidas en barril
        _sombraSuelo(c, 50, 86, 28, 5.5);
        c.drawRect(
          const Rect.fromLTWH(45, 58, 10, 28),
          _fill(const Color(0xFF57534E)),
        );
        c.drawRect(
          const Rect.fromLTWH(45, 58, 10, 28),
          _stroke(const Color(0xFF292524), 1.9),
        );
        for (final r in [
          const Rect.fromLTWH(18, 48, 64, 13),
          const Rect.fromLTWH(26, 34, 48, 13),
          const Rect.fromLTWH(34, 20, 32, 13),
        ]) {
          final rr = RRect.fromRectAndRadius(r, const Radius.circular(6.5));
          c.drawRRect(
            rr,
            _grad(r, const Color(0xFF14B8A6), const Color(0xFF0F766E)),
          );
          c.drawRRect(rr, _stroke(const Color(0xFF115E59), 1.9));
        }
        c.drawOval(
          const Rect.fromLTWH(34, 41, 6.5, 9),
          _fill(const Color(0xFFB45309)),
        );
        c.drawOval(
          const Rect.fromLTWH(59, 27, 6.5, 9),
          _fill(const Color(0xFFB45309)),
        );
        break;

      case 'castano-aserrada':
        // Castaño de copa amplia con erizos espinosos de castaña
        _sombraSuelo(c, 50, 86, 30, 6.0);
        c.drawRect(
          const Rect.fromLTWH(43, 52, 14, 34),
          _fill(const Color(0xFF6B4226)),
        );
        c.drawRect(
          const Rect.fromLTWH(43, 52, 14, 34),
          _stroke(const Color(0xFF451A03), 1.9),
        );
        c.drawOval(
          const Rect.fromLTWH(16, 18, 68, 40),
          _grad(
            const Rect.fromLTWH(16, 18, 68, 40),
            const Color(0xFF22C55E),
            const Color(0xFF15803D),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(16, 18, 68, 40),
          _stroke(const Color(0xFF14532D), 2.2),
        );
        for (final cx in [36.0, 62.0]) {
          c.drawCircle(Offset(cx, 40), 7.5, _fill(const Color(0xFF84CC16)));
          c.drawCircle(
            Offset(cx, 40),
            7.5,
            _stroke(const Color(0xFF365314), 1.5),
          );
          c.drawCircle(Offset(cx, 40), 3.8, _fill(const Color(0xFF78350F)));
        }
        break;

      case 'bosque-clima':
      case 'bosque-atlantico':
        // Emblema de bosque atlántico húmedo: valle templado con lluvia constante todo el año
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFDCFCE7)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFF16A34A), 2.2),
        );
        c.drawOval(
          const Rect.fromLTWH(26, 20, 48, 20),
          _fill(const Color(0xFF93C5FD)),
        );
        for (final x in [36.0, 50.0, 64.0]) {
          c.drawLine(
            Offset(x, 42),
            Offset(x - 3, 50),
            _stroke(const Color(0xFF0284C7), 2.5),
          );
        }
        c.drawRect(
          const Rect.fromLTWH(46, 64, 8, 18),
          _fill(const Color(0xFF78350F)),
        );
        c.drawCircle(const Offset(50, 58), 14, _fill(const Color(0xFF22C55E)));
        break;

      case 'bosque-mediterraneo':
        // Emblema de bosque mediterráneo soleado y seco con veranos calurosos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFD97706), 2.2),
        );
        c.drawCircle(const Offset(32, 30), 10, _fill(const Color(0xFFF59E0B)));
        c.drawArc(
          const Rect.fromLTWH(16, 66, 68, 24),
          math.pi,
          math.pi,
          true,
          _fill(const Color(0xFFD97706)),
        );
        c.drawRect(
          const Rect.fromLTWH(52, 54, 8, 18),
          _fill(const Color(0xFF57534E)),
        );
        c.drawOval(
          const Rect.fromLTWH(38, 38, 36, 22),
          _fill(const Color(0xFF166534)),
        );
        break;

      case 'bosque-montana':
        // Emblema de bosque de alta montaña con cumbres frías y nevadas invernales
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFF0284C7), 2.2),
        );
        final cumbre = Path()
          ..moveTo(16, 76)
          ..lineTo(44, 26)
          ..lineTo(72, 76)
          ..close();
        c.drawPath(cumbre, _fill(const Color(0xFF94A3B8)));
        final nieveCumbre = Path()
          ..moveTo(35, 42)
          ..lineTo(44, 26)
          ..lineTo(53, 42)
          ..close();
        c.drawPath(nieveCumbre, _fill(Colors.white));
        final abeto = Path()
          ..moveTo(64, 36)
          ..lineTo(50, 74)
          ..lineTo(78, 74)
          ..close();
        c.drawPath(abeto, _fill(const Color(0xFF15803D)));
        break;

      case 'alcornocal-corcho':
        // Alcornoque: tronco con corcho rugoso gris arriba y saca rojiza de corcho abajo, sin suelo coloreado spoiler
        _sombraSuelo(c, 50, 86, 30, 6.0);
        c.drawRect(
          const Rect.fromLTWH(42, 48, 16, 16),
          _fill(const Color(0xFF78716C)),
        );
        c.drawRect(
          const Rect.fromLTWH(42, 62, 16, 24),
          _fill(const Color(0xFFC2410C)),
        );
        c.drawRect(
          const Rect.fromLTWH(42, 48, 16, 38),
          _stroke(const Color(0xFF431407), 2.0),
        );
        c.drawLine(
          const Offset(42, 62),
          const Offset(58, 62),
          _stroke(const Color(0xFF431407), 1.8),
        );
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 34),
          _grad(
            const Rect.fromLTWH(16, 20, 68, 34),
            const Color(0xFF16A34A),
            const Color(0xFF166534),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(16, 20, 68, 34),
          _stroke(const Color(0xFF14532D), 2.2),
        );
        break;

      case 'abetal-nieve':
        // Abeto blanco piramidal de tronco recto grisáceo, agujas verde-azuladas y piñas erguidas hacia arriba (sin suelo spoiler)
        _sombraSuelo(c, 50, 86, 26, 5.5);
        c.drawRect(
          const Rect.fromLTWH(45, 60, 10, 26),
          _fill(const Color(0xFF64748B)),
        );
        c.drawRect(
          const Rect.fromLTWH(45, 60, 10, 26),
          _stroke(const Color(0xFF334155), 1.9),
        );
        for (final (y, w) in [(48.0, 26.0), (34.0, 20.0), (20.0, 14.0)]) {
          final piso = Path()
            ..moveTo(50, y - 9)
            ..lineTo(50 - w, y + 15)
            ..lineTo(50 + w, y + 15)
            ..close();
          c.drawPath(
            piso,
            _grad(
              Rect.fromLTWH(50 - w, y - 9, w * 2, 24),
              const Color(0xFF0D9488),
              const Color(0xFF115E59),
            ),
          );
          c.drawPath(piso, _stroke(const Color(0xFF134E4A), 1.8));
        }
        // Piñas cilíndricas erguidas (rasgo distintivo del abeto frente al pino)
        c.drawOval(
          const Rect.fromLTWH(38, 25, 4.5, 9),
          _fill(const Color(0xFFB45309)),
        );
        c.drawOval(
          const Rect.fromLTWH(57, 38, 4.5, 9),
          _fill(const Color(0xFFB45309)),
        );
        break;

      case 'huerta-organos':
        // Emblema de suelo fértil del huerto con raíz pivotante, pelitos absorbentes y gotas de agua
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFFCD34D), 2),
        );
        c.drawArc(
          const Rect.fromLTWH(10, 14, 80, 74),
          0,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(12, 50),
          const Offset(88, 50),
          _stroke(const Color(0xFF451A03), 2.5),
        );
        // Brote verde superior y raíz ramificada bajo tierra
        c.drawLine(
          const Offset(50, 50),
          const Offset(42, 34),
          _stroke(const Color(0xFF16A34A), 3.2),
        );
        c.drawLine(
          const Offset(50, 50),
          const Offset(58, 34),
          _stroke(const Color(0xFF16A34A), 3.2),
        );
        final raizEmb = Path()
          ..moveTo(45, 50)
          ..lineTo(55, 50)
          ..lineTo(50, 82)
          ..close();
        c.drawPath(raizEmb, _fill(const Color(0xFFFDE68A)));
        c.drawPath(raizEmb, _stroke(const Color(0xFFD97706), 1.8));
        for (final (y, dx) in [
          (58.0, -14.0),
          (64.0, 14.0),
          (70.0, -10.0),
          (74.0, 10.0),
        ]) {
          c.drawLine(
            Offset(50, y),
            Offset(50 + dx, y + 6),
            _stroke(const Color(0xFFFEF08A), 2.2),
          );
        }
        c.drawCircle(const Offset(28, 64), 3.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(72, 66), 3.5, _fill(const Color(0xFF38BDF8)));
        break;

      case 'recursos-plantas':
        // Emblema de despensa subterránea: tubérculo de almidón y raíz azucarera bajo tierra
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFFE4E6)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFFDA4AF), 2),
        );
        c.drawArc(
          const Rect.fromLTWH(10, 14, 80, 74),
          0,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(12, 48),
          const Offset(88, 48),
          _stroke(const Color(0xFF451A03), 2.5),
        );
        c.drawOval(
          const Rect.fromLTWH(22, 54, 28, 20),
          _fill(const Color(0xFFFBBF24)),
        );
        c.drawOval(
          const Rect.fromLTWH(22, 54, 28, 20),
          _stroke(const Color(0xFF92400E), 2.0),
        );
        c.drawCircle(const Offset(66, 62), 11, _fill(const Color(0xFFBE123C)));
        c.drawCircle(
          const Offset(66, 62),
          11,
          _stroke(const Color(0xFF4C0519), 2.0),
        );
        c.drawLine(
          const Offset(36, 48),
          const Offset(36, 30),
          _stroke(const Color(0xFF16A34A), 3.2),
        );
        c.drawLine(
          const Offset(66, 48),
          const Offset(66, 30),
          _stroke(const Color(0xFF16A34A), 3.2),
        );
        break;

      case 'partes-comestibles':
        // Emblema partido de raíz subterránea con pelos absorbentes y tallo aéreo con nudos
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(
          const Offset(50, 50),
          42,
          _stroke(const Color(0xFFFCD34D), 2),
        );
        c.drawArc(
          const Rect.fromLTWH(10, 14, 80, 74),
          0,
          math.pi,
          true,
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(12, 50),
          const Offset(88, 50),
          _stroke(const Color(0xFF451A03), 2.5),
        );
        // Tallo verde con nudos arriba y raíz ramificada abajo
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 18, 12, 32),
            const Radius.circular(4),
          ),
          _fill(const Color(0xFF16A34A)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 18, 12, 32),
            const Radius.circular(4),
          ),
          _stroke(const Color(0xFF14532D), 2.0),
        );
        c.drawLine(
          const Offset(44, 30),
          const Offset(56, 30),
          _stroke(const Color(0xFF86EFAC), 2.0),
        );
        c.drawLine(
          const Offset(44, 40),
          const Offset(56, 40),
          _stroke(const Color(0xFF86EFAC), 2.0),
        );
        c.drawLine(
          const Offset(50, 50),
          const Offset(50, 80),
          _stroke(const Color(0xFFFDE68A), 4.5),
        );
        c.drawLine(
          const Offset(50, 60),
          const Offset(34, 74),
          _stroke(const Color(0xFFFDE68A), 3.0),
        );
        c.drawLine(
          const Offset(50, 64),
          const Offset(66, 76),
          _stroke(const Color(0xFFFDE68A), 3.0),
        );
        break;

      case 'savia-planta':
      case 'proceso-savia-bruta':
      case 'savia-bruta':
        // Emblema de gota azul con sales minerales y flecha ascendente
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFE0F2FE)));
        final gotaBruta = Path()
          ..moveTo(50, 22)
          ..quadraticBezierTo(72, 50, 66, 70)
          ..quadraticBezierTo(50, 84, 34, 70)
          ..quadraticBezierTo(28, 50, 50, 22);
        c.drawPath(gotaBruta, _fill(const Color(0xFF38BDF8)));
        c.drawLine(
          const Offset(50, 68),
          const Offset(50, 38),
          _stroke(Colors.white, 3.5),
        );
        break;

      case 'absorcion-raiz':
        // Pelos absorbentes de la raíz tomando agua bajo tierra
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 36, 68, 48),
            const Radius.circular(12),
          ),
          _fill(const Color(0xFF78350F)),
        );
        c.drawLine(
          const Offset(50, 18),
          const Offset(50, 74),
          _stroke(const Color(0xFFFDE68A), 6),
        );
        c.drawLine(
          const Offset(50, 48),
          const Offset(28, 64),
          _stroke(const Color(0xFFFDE68A), 3.5),
        );
        c.drawLine(
          const Offset(50, 54),
          const Offset(72, 70),
          _stroke(const Color(0xFFFDE68A), 3.5),
        );
        c.drawCircle(const Offset(26, 52), 4.5, _fill(const Color(0xFF38BDF8)));
        c.drawCircle(const Offset(72, 54), 4.5, _fill(const Color(0xFF38BDF8)));
        break;

      case 'subida-xilema':
      case 'ascenso-tallo':
        // Tallo verde cortado mostrando los conductos azules del xilema subiendo
        c.drawRect(
          const Rect.fromLTWH(34, 18, 32, 66),
          _fill(const Color(0xFF16A34A)),
        );
        c.drawLine(
          const Offset(44, 78),
          const Offset(44, 24),
          _stroke(const Color(0xFF38BDF8), 4),
        );
        c.drawLine(
          const Offset(56, 78),
          const Offset(56, 24),
          _stroke(const Color(0xFF38BDF8), 4),
        );
        break;

      case 'proceso-fotosintesis':
      case 'fotosintesis-hoja':
        // Emblema de fábrica solar en la hoja
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF9C3)));
        c.drawCircle(const Offset(32, 32), 11, _fill(const Color(0xFFFACC15)));
        c.drawOval(
          const Rect.fromLTWH(38, 44, 38, 24),
          _fill(const Color(0xFF22C55E)),
        );
        break;

      case 'captura-luz-sol':
      case 'clorofila-sol':
        // Rayos de sol incidiendo sobre los cloroplastos verdes de la hoja
        c.drawCircle(const Offset(26, 26), 12, _fill(const Color(0xFFFACC15)));
        c.drawLine(
          const Offset(38, 38),
          const Offset(56, 54),
          _stroke(const Color(0xFFF59E0B), 3),
        );
        final hojaFoto = Path()
          ..moveTo(32, 76)
          ..quadraticBezierTo(38, 36, 82, 34)
          ..quadraticBezierTo(74, 76, 32, 76);
        c.drawPath(hojaFoto, _fill(const Color(0xFF22C55E)));
        c.drawPath(hojaFoto, _stroke(const Color(0xFF15803D), 2.5));
        break;

      case 'entrada-co2-hoja':
      case 'estomas-aire':
        // Poros microscópicos (estomas) abriéndose en el envés de la hoja
        c.drawCircle(const Offset(50, 50), 36, _fill(const Color(0xFF4ADE80)));
        c.drawArc(
          const Rect.fromLTWH(30, 34, 40, 32),
          math.pi * 0.5,
          math.pi,
          false,
          _stroke(const Color(0xFF15803D), 6),
        );
        c.drawArc(
          const Rect.fromLTWH(30, 34, 40, 32),
          -math.pi * 0.5,
          math.pi,
          false,
          _stroke(const Color(0xFF15803D), 6),
        );
        c.drawOval(
          const Rect.fromLTWH(42, 40, 16, 20),
          _fill(const Color(0xFFE0F2FE)),
        );
        break;

      case 'proceso-savia-elaborada':
      case 'savia-elaborada':
        // Emblema de gota dorada nutritiva con flechas de reparto
        c.drawCircle(const Offset(50, 50), 42, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(50, 50), 16, _fill(const Color(0xFFF59E0B)));
        c.drawLine(
          const Offset(50, 20),
          const Offset(50, 80),
          _stroke(const Color(0xFFB45309), 3.5),
        );
        break;

      case 'reparto-floema':
      case 'reparto-planta':
        // Vasos del floema repartiendo gotas doradas de alimento por el tallo
        c.drawRect(
          const Rect.fromLTWH(40, 18, 20, 66),
          _fill(const Color(0xFF16A34A)),
        );
        c.drawCircle(const Offset(50, 32), 6.5, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(50, 52), 6.5, _fill(const Color(0xFFF59E0B)));
        c.drawCircle(const Offset(50, 72), 6.5, _fill(const Color(0xFFF59E0B)));
        break;

      default:
        return false;
    }
    return true;
  }
}
