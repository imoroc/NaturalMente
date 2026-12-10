part of '../dibujos_nuevos_juegos.dart';

extension on _PintorNuevoJuego {
  /// Iconos de los animales según lo que comen. Devuelve `false` si [id] no es de esta sección.
  bool _iconoAnimalesDieta(Canvas c, String id) {
    switch (id) {
      // ==================== ANIMALES DIETA ====================
      case 'ciervo-bellota':
        // Ciervo ibérico detallado con pelaje leonado, pecho crema y gran cornamenta ramificada
        _sombraSuelo(c, 50, 88, 31);
        // Patas traseras
        for (final x in [24.0, 50.0]) {
          final p = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 62, 6.5, 25),
            const Radius.circular(3),
          );
          c.drawRRect(p, _fill(const Color(0xFF78350F)));
          c.drawRRect(p, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuerpo y cuello esbelto
        final cuerpoCiervo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 46, 44, 22),
          const Radius.circular(11),
        );
        c.drawRRect(
          cuerpoCiervo,
          _grad(
            const Rect.fromLTWH(20, 46, 44, 22),
            const Color(0xFFD97706),
            const Color(0xFF92400E),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(26, 57, 32, 10),
          _fill(const Color(0xFFFEF3C7)),
        );
        c.drawRRect(cuerpoCiervo, _stroke(const Color(0xFF451A03)));
        // Patas delanteras
        for (final x in [31.0, 56.0]) {
          final p = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 63, 6.5, 25),
            const Radius.circular(3),
          );
          c.drawRRect(p, _fill(const Color(0xFFB45309)));
          c.drawRRect(p, _stroke(const Color(0xFF451A03), 1.9));
        }
        // Cuernas ramificadas
        final cuerna = _stroke(const Color(0xFF78350F), 3.0);
        c.drawLine(const Offset(60, 32), const Offset(48, 10), cuerna);
        c.drawLine(const Offset(54, 21), const Offset(41, 17), cuerna);
        c.drawLine(const Offset(57, 26), const Offset(63, 12), cuerna);
        c.drawLine(const Offset(66, 32), const Offset(72, 12), cuerna);
        c.drawLine(const Offset(69, 22), const Offset(79, 17), cuerna);
        // Cabeza
        final cabCiervo = RRect.fromRectAndRadius(
          const Rect.fromLTWH(54, 31, 26, 17),
          const Radius.circular(8.5),
        );
        c.drawRRect(
          cabCiervo,
          _grad(
            const Rect.fromLTWH(54, 31, 26, 17),
            const Color(0xFFD97706),
            const Color(0xFF92400E),
          ),
        );
        c.drawRRect(cabCiervo, _stroke(const Color(0xFF451A03)));
        c.drawOval(
          const Rect.fromLTWH(49, 31, 10, 6),
          _fill(const Color(0xFFB45309)),
        );
        c.drawOval(
          const Rect.fromLTWH(49, 31, 10, 6),
          _stroke(const Color(0xFF451A03), 1.7),
        );
        _ojo(c, 66, 38, 2.7);
        _moflete(c, 65, 43, 3.5, 2.2);
        c.drawCircle(const Offset(78, 39), 3.0, _fill(const Color(0xFF1E293B)));
        break;

      case 'conejo-prado':
        _delegarAnimalDetallado(c, 'conejo');
        break;

      case 'jabali-bosque':
        // Jabalí ibérico detallado con crin dorsal erizada, pelaje pardo oscuro y jeta rosada
        _sombraSuelo(c, 50, 88, 32);
        for (final x in [24.0, 52.0]) {
          final p = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 65, 7.5, 22),
            const Radius.circular(3.5),
          );
          c.drawRRect(p, _fill(const Color(0xFF44403C)));
          c.drawRRect(p, _stroke(const Color(0xFF1C1917), 1.9));
        }
        // Crin dorsal oscura
        final crinJ = Path()
          ..moveTo(22, 46)
          ..lineTo(30, 36)
          ..lineTo(36, 43)
          ..lineTo(44, 34)
          ..lineTo(50, 42)
          ..lineTo(58, 35)
          ..lineTo(64, 44)
          ..close();
        c.drawPath(crinJ, _fill(const Color(0xFF292524)));
        c.drawPath(crinJ, _stroke(const Color(0xFF1C1917), 1.8));
        // Cuerpo robusto
        final cuerpoJab = RRect.fromRectAndRadius(
          const Rect.fromLTWH(16, 42, 52, 30),
          const Radius.circular(15),
        );
        c.drawRRect(
          cuerpoJab,
          _grad(
            const Rect.fromLTWH(16, 42, 52, 30),
            const Color(0xFF78716C),
            const Color(0xFF44403C),
          ),
        );
        c.drawRRect(cuerpoJab, _stroke(const Color(0xFF1C1917)));
        for (final x in [31.0, 58.0]) {
          final p = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 66, 7.5, 22),
            const Radius.circular(3.5),
          );
          c.drawRRect(p, _fill(const Color(0xFF57534E)));
          c.drawRRect(p, _stroke(const Color(0xFF1C1917), 1.9));
        }
        // Cabeza cónica y jeta
        final cabJab = Path()
          ..moveTo(54, 40)
          ..lineTo(84, 47)
          ..lineTo(84, 62)
          ..lineTo(54, 68)
          ..close();
        c.drawPath(
          cabJab,
          _grad(
            const Rect.fromLTWH(54, 40, 30, 28),
            const Color(0xFF78716C),
            const Color(0xFF44403C),
          ),
        );
        c.drawPath(cabJab, _stroke(const Color(0xFF1C1917)));
        c.drawOval(
          const Rect.fromLTWH(79, 46, 8, 16),
          _fill(const Color(0xFFFDA4AF)),
        );
        c.drawOval(
          const Rect.fromLTWH(79, 46, 8, 16),
          _stroke(const Color(0xFF9F1239), 1.8),
        );
        c.drawCircle(const Offset(83, 51), 1.4, _fill(const Color(0xFF881337)));
        c.drawCircle(const Offset(83, 57), 1.4, _fill(const Color(0xFF881337)));
        // Pequeño colmillo natural discreto
        final colmJ = Path()
          ..moveTo(73, 61)
          ..quadraticBezierTo(78, 53, 75, 48)
          ..quadraticBezierTo(71, 54, 69, 60)
          ..close();
        c.drawPath(colmJ, _fill(const Color(0xFFFFFBEB)));
        c.drawPath(colmJ, _stroke(const Color(0xFF44403C), 1.6));
        _ojo(c, 66, 49, 2.7);
        break;

      case 'oso-pardo':
        _delegarAnimalDetallado(c, 'oso');
        break;

      case 'aguila-real':
        _delegarAnimalDetallado(c, 'aguila');
        break;

      case 'aguila-imperial':
        // El águila imperial ibérica se reconoce por las manchas blancas de
        // los hombros.
        _delegarAnimalDetallado(c, 'aguila');
        for (final x in [38.0, 62.0]) {
          final hombro = Rect.fromCenter(
            center: Offset(x, 46),
            width: 9,
            height: 6,
          );
          c.drawOval(hombro, _fill(Colors.white));
          c.drawOval(hombro, _stroke(const Color(0xFF451A03), 1.4));
        }
        break;

      case 'buho-nocturno':
        // Búho real detallado sobre rama con disco facial, penachos, plumaje moteado y grandes ojos ámbar
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 80, 68, 8),
            const Radius.circular(4),
          ),
          _grad(
            const Rect.fromLTWH(16, 80, 68, 8),
            const Color(0xFF92400E),
            const Color(0xFF451A03),
          ),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 80, 68, 8),
            const Radius.circular(4),
          ),
          _stroke(const Color(0xFF292524), 2.0),
        );
        c.drawOval(
          const Rect.fromLTWH(27, 38, 46, 44),
          _grad(
            const Rect.fromLTWH(27, 38, 46, 44),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(34, 46, 32, 32),
          _fill(const Color(0xFFFEF3C7)),
        );
        for (final p in [
          const Offset(42, 54),
          const Offset(50, 54),
          const Offset(58, 54),
          const Offset(45, 63),
          const Offset(55, 63),
        ]) {
          c.drawArc(
            Rect.fromCenter(center: p, width: 6, height: 5),
            0,
            math.pi,
            false,
            _stroke(const Color(0xFF78350F), 1.8),
          );
        }
        c.drawOval(
          const Rect.fromLTWH(27, 38, 46, 44),
          _stroke(const Color(0xFF451A03)),
        );
        // Cabeza y penachos auriculares
        final penIzq = Path()
          ..moveTo(33, 24)
          ..lineTo(24, 11)
          ..lineTo(42, 20)
          ..close();
        final penDer = Path()
          ..moveTo(67, 24)
          ..lineTo(76, 11)
          ..lineTo(58, 20)
          ..close();
        c.drawPath(penIzq, _fill(const Color(0xFF78350F)));
        c.drawPath(penDer, _fill(const Color(0xFF78350F)));
        c.drawPath(penIzq, _stroke(const Color(0xFF451A03), 1.9));
        c.drawPath(penDer, _stroke(const Color(0xFF451A03), 1.9));
        c.drawCircle(
          const Offset(50, 34),
          19,
          _grad(
            const Rect.fromLTWH(31, 15, 38, 38),
            const Color(0xFFD97706),
            const Color(0xFF92400E),
          ),
        );
        c.drawCircle(
          const Offset(50, 34),
          19,
          _stroke(const Color(0xFF451A03)),
        );
        c.drawCircle(const Offset(42, 34), 8.2, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(58, 34), 8.2, _fill(const Color(0xFFFEF3C7)));
        c.drawCircle(const Offset(42, 34), 6.5, _fill(const Color(0xFFFACC15)));
        c.drawCircle(const Offset(58, 34), 6.5, _fill(const Color(0xFFFACC15)));
        c.drawCircle(
          const Offset(42, 34),
          6.5,
          _stroke(const Color(0xFF78350F), 1.5),
        );
        c.drawCircle(
          const Offset(58, 34),
          6.5,
          _stroke(const Color(0xFF78350F), 1.5),
        );
        c.drawCircle(const Offset(42, 34), 3.3, _fill(const Color(0xFF0F172A)));
        c.drawCircle(const Offset(58, 34), 3.3, _fill(const Color(0xFF0F172A)));
        c.drawCircle(const Offset(40.5, 32.5), 1.3, _fill(Colors.white));
        c.drawCircle(const Offset(56.5, 32.5), 1.3, _fill(Colors.white));
        final picoBuho = Path()
          ..moveTo(47, 39)
          ..lineTo(53, 39)
          ..lineTo(50, 47)
          ..close();
        c.drawPath(picoBuho, _fill(const Color(0xFF334155)));
        c.drawPath(picoBuho, _stroke(const Color(0xFF0F172A), 1.6));
        break;

      case 'garza-charca':
        // Garza real detallada: plumaje gris azulado, penacho nucal negro, cuello en S y patas largas en el agua
        c.drawArc(
          const Rect.fromLTWH(16, 80, 68, 12),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF38BDF8), 2.8),
        );
        c.drawLine(
          const Offset(39, 64),
          const Offset(39, 88),
          _stroke(const Color(0xFFD97706), 2.8),
        );
        c.drawLine(
          const Offset(48, 64),
          const Offset(50, 88),
          _stroke(const Color(0xFFD97706), 2.8),
        );
        final cuelloG = Path()
          ..moveTo(52, 52)
          ..quadraticBezierTo(66, 36, 54, 22);
        c.drawPath(cuelloG, _stroke(const Color(0xFFCBD5E1), 7.5));
        c.drawPath(cuelloG, _stroke(const Color(0xFF475569), 2.0));
        c.drawOval(
          const Rect.fromLTWH(23, 45, 38, 22),
          _grad(
            const Rect.fromLTWH(23, 45, 38, 22),
            const Color(0xFFCBD5E1),
            const Color(0xFF64748B),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(23, 45, 38, 22),
          _stroke(const Color(0xFF334155)),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 49, 26, 13),
          _fill(const Color(0xFF94A3B8)),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 49, 26, 13),
          _stroke(const Color(0xFF334155), 1.7),
        );
        c.drawCircle(const Offset(55, 20), 7.5, _fill(const Color(0xFFF8FAFC)));
        c.drawCircle(
          const Offset(55, 20),
          7.5,
          _stroke(const Color(0xFF334155), 2.0),
        );
        c.drawLine(
          const Offset(49, 16),
          const Offset(38, 19),
          _stroke(const Color(0xFF0F172A), 2.6),
        );
        final picoGarza = Path()
          ..moveTo(61, 17)
          ..lineTo(88, 21)
          ..lineTo(61, 24)
          ..close();
        c.drawPath(picoGarza, _fill(const Color(0xFFF59E0B)));
        c.drawPath(picoGarza, _stroke(const Color(0xFF92400E), 1.8));
        _ojo(c, 56, 19, 2.2);
        break;

      case 'pato-cuchara':
        // Pato cuchara detallado nadando: cabeza verde tornasolada, pecho blanco, flanco castaño y pico espatulado
        c.drawArc(
          const Rect.fromLTWH(12, 68, 76, 14),
          0,
          math.pi,
          false,
          _stroke(const Color(0xFF38BDF8), 3.0),
        );
        final cuerpoPato = Path()
          ..moveTo(16, 56)
          ..quadraticBezierTo(20, 44, 46, 46)
          ..quadraticBezierTo(64, 46, 64, 60)
          ..quadraticBezierTo(42, 70, 16, 56)
          ..close();
        c.drawPath(
          cuerpoPato,
          _grad(
            const Rect.fromLTWH(16, 44, 48, 26),
            const Color(0xFFF8FAFC),
            const Color(0xFFCBD5E1),
          ),
        );
        c.drawPath(cuerpoPato, _stroke(const Color(0xFF334155)));
        c.drawOval(
          const Rect.fromLTWH(26, 51, 28, 14),
          _grad(
            const Rect.fromLTWH(26, 51, 28, 14),
            const Color(0xFFD97706),
            const Color(0xFF92400E),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(26, 51, 28, 14),
          _stroke(const Color(0xFF451A03), 1.8),
        );
        c.drawCircle(
          const Offset(59, 36),
          11.5,
          _grad(
            const Rect.fromLTWH(47, 24, 24, 24),
            const Color(0xFF22C55E),
            const Color(0xFF14532D),
          ),
        );
        c.drawCircle(
          const Offset(59, 36),
          11.5,
          _stroke(const Color(0xFF052E16)),
        );
        final picoEspatula = Path()
          ..moveTo(68, 33)
          ..lineTo(87, 31)
          ..quadraticBezierTo(93, 37, 87, 43)
          ..lineTo(68, 40)
          ..close();
        c.drawPath(picoEspatula, _fill(const Color(0xFF475569)));
        c.drawPath(picoEspatula, _stroke(const Color(0xFF1E293B), 1.9));
        _ojo(c, 61, 34, 2.4);
        break;

      case 'ardilla-pinar':
        // Ardilla roja detallada con gran cola esponjosa en S, pecho crema y pinceles en las orejas (sin piña spoiler)
        _sombraSuelo(c, 50, 86, 26, 6.0);
        final colaArd = Path()
          ..moveTo(34, 68)
          ..quadraticBezierTo(8, 64, 14, 34)
          ..quadraticBezierTo(18, 14, 34, 20)
          ..quadraticBezierTo(44, 26, 36, 48)
          ..close();
        c.drawPath(
          colaArd,
          _grad(
            const Rect.fromLTWH(10, 14, 34, 56),
            const Color(0xFFFB923C),
            const Color(0xFFC2410C),
          ),
        );
        c.drawPath(colaArd, _stroke(const Color(0xFF7C2D12)));
        c.drawOval(
          const Rect.fromLTWH(33, 44, 28, 34),
          _grad(
            const Rect.fromLTWH(33, 44, 28, 34),
            const Color(0xFFF97316),
            const Color(0xFFC2410C),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(44, 49, 15, 24),
          _fill(const Color(0xFFFFFBEB)),
        );
        c.drawOval(
          const Rect.fromLTWH(33, 44, 28, 34),
          _stroke(const Color(0xFF7C2D12)),
        );
        c.drawOval(
          const Rect.fromLTWH(36, 72, 16, 9),
          _fill(const Color(0xFFEA580C)),
        );
        c.drawOval(
          const Rect.fromLTWH(36, 72, 16, 9),
          _stroke(const Color(0xFF7C2D12), 1.9),
        );
        // Uñas curvas y afiladas para trepar (se ven con la lupa de la carrera).
        for (var i = 0; i < 3; i++) {
          final dx = 44.0 + i * 3.6;
          final una = Path()
            ..moveTo(dx, 79)
            ..quadraticBezierTo(dx + 3.2, 82, dx + 1.4, 86.5);
          c.drawPath(una, _stroke(const Color(0xFF1E293B), 1.5));
        }
        c.drawCircle(
          const Offset(53, 35),
          12.0,
          _grad(
            const Rect.fromLTWH(41, 23, 24, 24),
            const Color(0xFFFB923C),
            const Color(0xFFEA580C),
          ),
        );
        c.drawCircle(
          const Offset(53, 35),
          12.0,
          _stroke(const Color(0xFF7C2D12)),
        );
        final orejaArd = Path()
          ..moveTo(47, 25)
          ..lineTo(49, 13)
          ..lineTo(55, 24)
          ..close();
        c.drawPath(orejaArd, _fill(const Color(0xFFEA580C)));
        c.drawPath(orejaArd, _stroke(const Color(0xFF7C2D12), 1.8));
        _ojo(c, 57, 33, 2.6);
        _moflete(c, 56, 38, 3.2, 2.0);
        c.drawCircle(const Offset(64, 36), 2.3, _fill(const Color(0xFF1E293B)));
        break;

      case 'castor-ribera':
        // Castor europeo detallado con cola plana reticulada, pelaje castaño brillante y hocico rechoncho
        _sombraSuelo(c, 50, 86, 33);
        // Cola plana escamosa característica
        final colaCastor = RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 56, 26, 13),
          const Radius.circular(6.5),
        );
        c.drawRRect(
          colaCastor,
          _grad(
            const Rect.fromLTWH(8, 56, 26, 13),
            const Color(0xFF57534E),
            const Color(0xFF292524),
          ),
        );
        c.drawRRect(colaCastor, _stroke(const Color(0xFF1C1917), 2.0));
        c.drawLine(
          const Offset(14, 58),
          const Offset(26, 67),
          _stroke(const Color(0xFF1C1917), 1.3),
        );
        c.drawLine(
          const Offset(20, 58),
          const Offset(30, 67),
          _stroke(const Color(0xFF1C1917), 1.3),
        );
        // Cuerpo redondeado
        c.drawOval(
          const Rect.fromLTWH(28, 40, 42, 36),
          _grad(
            const Rect.fromLTWH(28, 40, 42, 36),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(38, 50, 26, 22),
          _fill(const Color(0xFFFEF3C7).withValues(alpha: 0.45)),
        );
        c.drawOval(
          const Rect.fromLTWH(28, 40, 42, 36),
          _stroke(const Color(0xFF451A03)),
        );
        // Cabeza
        c.drawCircle(
          const Offset(65, 42),
          13.5,
          _grad(
            const Rect.fromLTWH(51, 28, 28, 28),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawCircle(
          const Offset(65, 42),
          13.5,
          _stroke(const Color(0xFF451A03)),
        );
        c.drawCircle(const Offset(58, 31), 4.0, _fill(const Color(0xFF78350F)));
        c.drawCircle(
          const Offset(58, 31),
          4.0,
          _stroke(const Color(0xFF451A03), 1.8),
        );
        c.drawOval(
          const Rect.fromLTWH(67, 42, 13, 9),
          _fill(const Color(0xFFFDE68A)),
        );
        c.drawOval(
          const Rect.fromLTWH(67, 42, 13, 9),
          _stroke(const Color(0xFF451A03), 1.7),
        );
        c.drawCircle(const Offset(78, 44), 2.6, _fill(const Color(0xFF1E293B)));
        _ojo(c, 67, 38, 2.5);
        break;

      case 'cabra-montes':
        // Cabra montés detallada sobre risco de montaña con grandes cuernos anillados en arco
        final risco = Path()
          ..moveTo(14, 90)
          ..lineTo(28, 68)
          ..lineTo(74, 68)
          ..lineTo(86, 90)
          ..close();
        c.drawPath(
          risco,
          _grad(
            const Rect.fromLTWH(14, 68, 72, 22),
            const Color(0xFFCBD5E1),
            const Color(0xFF64748B),
          ),
        );
        c.drawPath(risco, _stroke(const Color(0xFF334155)));
        for (final x in [33.0, 56.0]) {
          c.drawLine(
            Offset(x, 58),
            Offset(x, 71),
            _stroke(const Color(0xFF451A03), 4.2),
          );
        }
        final cuerpoCabra = RRect.fromRectAndRadius(
          const Rect.fromLTWH(28, 41, 38, 20),
          const Radius.circular(10),
        );
        c.drawRRect(
          cuerpoCabra,
          _grad(
            const Rect.fromLTWH(28, 41, 38, 20),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawOval(
          const Rect.fromLTWH(34, 52, 26, 8),
          _fill(const Color(0xFFFEF3C7)),
        );
        c.drawRRect(cuerpoCabra, _stroke(const Color(0xFF451A03)));
        final cuernoC = Path()
          ..moveTo(61, 27)
          ..quadraticBezierTo(42, 6, 24, 22);
        c.drawPath(cuernoC, _stroke(const Color(0xFF292524), 4.5));
        c.drawCircle(
          const Offset(64, 34),
          10.5,
          _grad(
            const Rect.fromLTWH(53, 23, 22, 22),
            const Color(0xFFB45309),
            const Color(0xFF78350F),
          ),
        );
        c.drawCircle(
          const Offset(64, 34),
          10.5,
          _stroke(const Color(0xFF451A03), 2.0),
        );
        _ojo(c, 67, 33, 2.4);
        break;

      case 'caballo-galope':
      case 'caballo-prado':
        // Caballo alazán anatómico: silueta orgánica en curvas Bézier, patas en 2 planos con articulaciones y cascos, crin al viento y lucero blanco
        _sombraSuelo(c, 50, 89, 34, 6.0);
        // Cola larga y ondulada en mechas
        final colaCab = Path()
          ..moveTo(22, 47)
          ..cubicTo(10, 46, 5, 58, 8, 75)
          ..cubicTo(13, 73, 17, 63, 20, 56)
          ..cubicTo(16, 64, 15, 72, 19, 77)
          ..cubicTo(24, 68, 25, 56, 24, 50)
          ..close();
        c.drawPath(
          colaCab,
          _grad(
            const Rect.fromLTWH(5, 46, 20, 32),
            const Color(0xFF451A03),
            const Color(0xFF1C1917),
          ),
        );
        c.drawPath(colaCab, _stroke(const Color(0xFF0F172A), 2.0));
        // Patas traseras (plano lejano, tono más oscuro)
        for (final x in [24.0, 53.0]) {
          final pataLejana = Path()
            ..moveTo(x - 3, 58)
            ..quadraticBezierTo(x - 5, 70, x - 3, 83)
            ..lineTo(x + 4, 83)
            ..quadraticBezierTo(x + 3, 70, x + 5, 58)
            ..close();
          c.drawPath(pataLejana, _fill(const Color(0xFF78350F)));
          c.drawPath(pataLejana, _stroke(const Color(0xFF451A03), 1.9));
          final cascoLej = RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 4, 82, 8.5, 5.0),
            const Radius.circular(2),
          );
          c.drawRRect(cascoLej, _fill(const Color(0xFF1C1917)));
          c.drawRRect(cascoLej, _stroke(const Color(0xFF0F172A), 1.5));
        }
        // Cuerpo musculoso unido orgánicamente al cuello esbelto
        final cuerpoCab = Path()
          ..moveTo(20, 52)
          ..cubicTo(18, 42, 30, 41, 44, 43)
          ..cubicTo(52, 44, 57, 34, 62, 20)
          ..lineTo(70, 21)
          ..cubicTo(72, 34, 69, 48, 65, 58)
          ..cubicTo(56, 65, 34, 65, 22, 60)
          ..close();
        c.drawPath(
          cuerpoCab,
          _grad(
            const Rect.fromLTWH(18, 20, 54, 46),
            const Color(0xFFEA580C),
            const Color(0xFF9A3412),
          ),
        );
        // Brillo dorsal y vientre sombreado
        final brilloDorso = Path()
          ..moveTo(25, 46)
          ..quadraticBezierTo(40, 44, 54, 46)
          ..quadraticBezierTo(40, 50, 25, 49)
          ..close();
        c.drawPath(
          brilloDorso,
          _fill(const Color(0xFFFDBA74).withValues(alpha: 0.45)),
        );
        c.drawPath(cuerpoCab, _stroke(const Color(0xFF451A03), 2.2));
        // Patas delanteras (primer plano con cuartilla blanca y casco)
        for (final x in [31.0, 60.0]) {
          final pataCercana = Path()
            ..moveTo(x - 3.5, 58)
            ..quadraticBezierTo(x - 2, 71, x - 3, 84)
            ..lineTo(x + 4.5, 84)
            ..quadraticBezierTo(x + 4, 71, x + 5.5, 58)
            ..close();
          c.drawPath(
            pataCercana,
            _grad(
              Rect.fromLTWH(x - 4, 58, 10, 26),
              const Color(0xFFD97706),
              const Color(0xFF92400E),
            ),
          );
          c.drawRect(
            Rect.fromLTWH(x - 3, 78, 7.2, 6),
            _fill(const Color(0xFFFEF3C7)),
          );
          c.drawPath(pataCercana, _stroke(const Color(0xFF451A03), 2.0));
          final cascoCer = RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 3.8, 83, 8.8, 5.2),
            const Radius.circular(2),
          );
          c.drawRRect(cascoCer, _fill(const Color(0xFF292524)));
          c.drawRRect(cascoCer, _stroke(const Color(0xFF0F172A), 1.6));
        }
        // Crin oscura escalonada a lo largo del cuello
        final crinCab = Path()
          ..moveTo(52, 43)
          ..quadraticBezierTo(51, 31, 61, 18)
          ..lineTo(65, 21)
          ..quadraticBezierTo(59, 33, 57, 44)
          ..close();
        c.drawPath(crinCab, _fill(const Color(0xFF292524)));
        c.drawPath(crinCab, _stroke(const Color(0xFF0F172A), 1.8));
        // Orejas erguidas
        for (final ox in [62.0, 67.0]) {
          final orejaCab = Path()
            ..moveTo(ox, 21)
            ..lineTo(ox + 2, 11)
            ..lineTo(ox + 6, 20)
            ..close();
          c.drawPath(orejaCab, _fill(const Color(0xFFB45309)));
          c.drawPath(orejaCab, _stroke(const Color(0xFF451A03), 1.8));
        }
        // Cabeza alargada con hocico aterciopelado y lucero blanco
        final cabezaCab = Path()
          ..moveTo(61, 20)
          ..quadraticBezierTo(73, 18, 84, 28)
          ..quadraticBezierTo(87, 33, 82, 37)
          ..quadraticBezierTo(73, 37, 65, 31)
          ..close();
        c.drawPath(
          cabezaCab,
          _grad(
            const Rect.fromLTWH(61, 18, 26, 20),
            const Color(0xFFEA580C),
            const Color(0xFF9A3412),
          ),
        );
        final hocicoCab = Path()
          ..moveTo(77, 25)
          ..quadraticBezierTo(86, 28, 83, 36)
          ..quadraticBezierTo(78, 37, 75, 34)
          ..close();
        c.drawPath(hocicoCab, _fill(const Color(0xFFFEF3C7)));
        c.drawPath(cabezaCab, _stroke(const Color(0xFF451A03)));
        c.drawCircle(const Offset(81, 31), 1.8, _fill(const Color(0xFF1C1917)));
        _ojo(c, 69, 25, 2.6);
        break;

      default:
        return false;
    }
    return true;
  }
}
