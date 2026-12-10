part of '../dibujos_natu.dart';

class PintorFichaEspecial extends CustomPainter {
  const PintorFichaEspecial({required this.id, required this.color});

  final String id;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;
    final pBorde = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (id) {
      case 'huerto':
        // Surcos de tierra fértil con zanahoria y brotes verdes
        final tierra = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.08, h * 0.58, w * 0.84, h * 0.32),
          const Radius.circular(8),
        );
        canvas.drawRRect(tierra, Paint()..color = const Color(0xFF92400E));
        canvas.drawRRect(tierra, pBorde);
        final zanahoria = Path()
          ..moveTo(cx - w * 0.14, h * 0.58)
          ..lineTo(cx + w * 0.14, h * 0.58)
          ..lineTo(cx, h * 0.84)
          ..close();
        canvas.drawPath(zanahoria, Paint()..color = const Color(0xFFF97316));
        canvas.drawPath(zanahoria, pBorde);
        for (final dx in [-w * 0.10, 0.0, w * 0.10]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx + dx, h * 0.38),
              width: w * 0.14,
              height: h * 0.28,
            ),
            Paint()..color = const Color(0xFF22C55E),
          );
        }
      case 'fotosintesis':
        // Sol radiante iluminando una hoja verde con burbujas de oxígeno
        canvas.drawCircle(
          Offset(w * 0.28, h * 0.28),
          w * 0.16,
          Paint()..color = const Color(0xFFFACC15),
        );
        final hoja = Path()
          ..moveTo(w * 0.28, h * 0.78)
          ..quadraticBezierTo(w * 0.42, h * 0.34, w * 0.84, h * 0.38)
          ..quadraticBezierTo(w * 0.72, h * 0.84, w * 0.28, h * 0.78);
        canvas.drawPath(hoja, Paint()..color = const Color(0xFF16A34A));
        canvas.drawPath(hoja, pBorde);
        canvas.drawCircle(
          Offset(w * 0.74, h * 0.22),
          w * 0.08,
          Paint()..color = const Color(0xFF38BDF8),
        );
      case 'higiene':
        // Pastilla de jabón rosada y burbujas cristalinas
        final jabon = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.12),
            width: w * 0.62,
            height: h * 0.36,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(jabon, Paint()..color = const Color(0xFFF472B6));
        canvas.drawRRect(jabon, pBorde);
        for (final (bx, by, r) in [
          (w * 0.28, h * 0.28, w * 0.12),
          (w * 0.66, h * 0.24, w * 0.15),
          (w * 0.48, h * 0.40, w * 0.09),
        ]) {
          canvas.drawCircle(
            Offset(bx, by),
            r,
            Paint()..color = const Color(0xFFBAE6FD),
          );
          canvas.drawCircle(
            Offset(bx, by),
            r,
            Paint()
              ..color = const Color(0xFF0284C7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
        }
      case 'descanso':
        // Luna creciente dorada con estrellas de sueño reparador
        final luna = Path()
          ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.34));
        final recorte = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(cx + w * 0.14, cy - h * 0.08),
              radius: w * 0.28,
            ),
          );
        final creciente = Path.combine(PathOperation.difference, luna, recorte);
        canvas.drawPath(creciente, Paint()..color = const Color(0xFFFACC15));
        canvas.drawPath(creciente, pBorde);
        canvas.drawCircle(
          Offset(w * 0.72, h * 0.28),
          3.2,
          Paint()..color = const Color(0xFF6366F1),
        );
        canvas.drawCircle(
          Offset(w * 0.78, h * 0.52),
          2.4,
          Paint()..color = const Color(0xFF818CF8),
        );
      default:
        // Escudo protector de los sentidos con destello
        final escudo = Path()
          ..moveTo(cx, h * 0.12)
          ..lineTo(w * 0.82, h * 0.26)
          ..quadraticBezierTo(w * 0.80, h * 0.68, cx, h * 0.88)
          ..quadraticBezierTo(w * 0.20, h * 0.68, w * 0.18, h * 0.26)
          ..close();
        canvas.drawPath(escudo, Paint()..color = color.withValues(alpha: 0.25));
        canvas.drawPath(escudo, pBorde);
        canvas.drawCircle(Offset(cx, cy), w * 0.15, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant PintorFichaEspecial oldDelegate) =>
      oldDelegate.id != id || oldDelegate.color != color;
}

class PintorHabitoCartoon extends CustomPainter {
  const PintorHabitoCartoon({required this.id, required this.color});

  final String id;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;
    final pBorde = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Halo suave de fondo
    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.42,
      Paint()..color = color.withValues(alpha: 0.14),
    );

    switch (id) {
      case 'lavar-manos':
      case 'ducha-diaria':
        // Grifo con chorro de agua, pastilla de jabón rosa y pompas de espuma
        final grifo = Path()
          ..moveTo(w * 0.18, h * 0.20)
          ..lineTo(w * 0.48, h * 0.20)
          ..quadraticBezierTo(w * 0.56, h * 0.20, w * 0.56, h * 0.30);
        canvas.drawPath(
          grifo,
          Paint()
            ..color = const Color(0xFF64748B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.5
            ..strokeCap = StrokeCap.round,
        );
        // Gotas de agua limpia
        for (final dy in [0.38, 0.49]) {
          canvas.drawCircle(
            Offset(w * 0.56, h * dy),
            3.2,
            Paint()..color = const Color(0xFF38BDF8),
          );
        }
        final jabon = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.68),
            width: w * 0.52,
            height: h * 0.26,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(jabon, Paint()..color = const Color(0xFFF472B6));
        canvas.drawRRect(jabon, pBorde);
        for (final (bx, by, r) in [
          (w * 0.28, h * 0.46, w * 0.10),
          (w * 0.72, h * 0.42, w * 0.11),
          (w * 0.42, h * 0.52, w * 0.08),
        ]) {
          canvas.drawCircle(
            Offset(bx, by),
            r,
            Paint()..color = const Color(0xFFE0F2FE),
          );
          canvas.drawCircle(Offset(bx, by), r, pBorde);
        }
      case 'no-lavarse':
        // Mano manchada de barro con motas oscuras
        canvas.drawCircle(
          Offset(cx, cy + h * 0.06),
          w * 0.22,
          Paint()..color = const Color(0xFFFDBA74),
        );
        canvas.drawCircle(Offset(cx, cy + h * 0.06), w * 0.22, pBorde);
        for (final (dx, dy) in [
          (-0.12, -0.18),
          (-0.04, -0.24),
          (0.05, -0.24),
          (0.13, -0.17),
        ]) {
          canvas.drawLine(
            Offset(cx + w * dx, cy),
            Offset(cx + w * dx, cy + h * dy),
            Paint()
              ..color = const Color(0xFFFDBA74)
              ..strokeWidth = 6.0
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawCircle(
          Offset(cx - w * 0.05, cy + h * 0.05),
          w * 0.09,
          Paint()..color = const Color(0xFF78350F),
        );
        canvas.drawCircle(
          Offset(cx + w * 0.08, cy + h * 0.12),
          w * 0.06,
          Paint()..color = const Color(0xFF65A30D),
        );
      case 'cepillar-dientes':
        // Muela blanca reluciente con raíces y cepillo con pasta turquesa
        final muela = Path()
          ..moveTo(w * 0.24, h * 0.42)
          ..quadraticBezierTo(w * 0.24, h * 0.28, w * 0.36, h * 0.30)
          ..quadraticBezierTo(w * 0.44, h * 0.32, w * 0.52, h * 0.30)
          ..quadraticBezierTo(w * 0.64, h * 0.28, w * 0.64, h * 0.42)
          ..lineTo(w * 0.60, h * 0.76)
          ..lineTo(w * 0.50, h * 0.62)
          ..lineTo(w * 0.44, h * 0.62)
          ..lineTo(w * 0.34, h * 0.76)
          ..close();
        canvas.drawPath(muela, Paint()..color = Colors.white);
        canvas.drawPath(muela, pBorde);
        canvas.drawLine(
          Offset(w * 0.20, h * 0.22),
          Offset(w * 0.84, h * 0.22),
          Paint()
            ..color = const Color(0xFF0D9488)
            ..strokeWidth = 5.5
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.36, h * 0.15),
            width: w * 0.22,
            height: h * 0.11,
          ),
          Paint()..color = const Color(0xFF38BDF8),
        );
      case 'solo-chuches':
      case 'refresco-azucar':
        // Piruleta en espiral y caramelo envuelto azucarado
        canvas.drawLine(
          Offset(cx - w * 0.06, cy),
          Offset(cx - w * 0.06, h * 0.86),
          Paint()
            ..color = const Color(0xFFFEF3C7)
            ..strokeWidth = 4.5
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(cx - w * 0.06, h * 0.38),
          w * 0.22,
          Paint()..color = const Color(0xFFFB7185),
        );
        canvas.drawCircle(Offset(cx - w * 0.06, h * 0.38), w * 0.22, pBorde);
        canvas.drawCircle(
          Offset(cx - w * 0.06, h * 0.38),
          w * 0.11,
          Paint()..color = const Color(0xFFFEF08A),
        );
        // Caramelo envuelto al lado
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.70, h * 0.66),
            width: w * 0.24,
            height: h * 0.16,
          ),
          Paint()..color = const Color(0xFFA855F7),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.70, h * 0.66),
            width: w * 0.24,
            height: h * 0.16,
          ),
          pBorde,
        );
      case 'beber-agua':
      case 'fruta-agua':
        // Vaso cristalino con agua fresca azul y gota brillante arriba
        final vaso = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.58),
            width: w * 0.42,
            height: h * 0.48,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(vaso, Paint()..color = const Color(0xFFE0F2FE));
        final agua = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.64),
            width: w * 0.38,
            height: h * 0.34,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(agua, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawRRect(vaso, pBorde);
        final gota = Path()
          ..moveTo(cx, h * 0.14)
          ..quadraticBezierTo(cx + w * 0.10, h * 0.24, cx, h * 0.30)
          ..quadraticBezierTo(cx - w * 0.10, h * 0.24, cx, h * 0.14)
          ..close();
        canvas.drawPath(gota, Paint()..color = const Color(0xFF0284C7));
      case 'no-desayunar':
      case 'saltarse-desayuno':
        // Plato vacío con cubiertos cruzados indicando falta de desayuno
        canvas.drawCircle(
          Offset(cx, cy + h * 0.04),
          w * 0.30,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(Offset(cx, cy + h * 0.04), w * 0.30, pBorde);
        canvas.drawCircle(
          Offset(cx, cy + h * 0.04),
          w * 0.18,
          Paint()
            ..color = const Color(0xFFCBD5E1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        final pCruz = Paint()
          ..color = const Color(0xFFEA580C)
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(w * 0.30, h * 0.34),
          Offset(w * 0.70, h * 0.74),
          pCruz,
        );
        canvas.drawLine(
          Offset(w * 0.70, h * 0.34),
          Offset(w * 0.30, h * 0.74),
          pCruz,
        );
      case 'fruta-verdura':
      case 'desayuno-completo':
        // Manzana roja con hoja verde y ramillete de brócoli/verdura fresca
        canvas.drawCircle(
          Offset(w * 0.36, h * 0.56),
          w * 0.20,
          Paint()..color = const Color(0xFFEF4444),
        );
        canvas.drawCircle(Offset(w * 0.36, h * 0.56), w * 0.20, pBorde);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.40, h * 0.33),
            width: w * 0.14,
            height: h * 0.08,
          ),
          Paint()..color = const Color(0xFF22C55E),
        );
        // Ramillete de verdura verde al lado
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(w * 0.68, h * 0.68),
            width: w * 0.10,
            height: h * 0.18,
          ),
          Paint()..color = const Color(0xFF86EFAC),
        );
        for (final off in [
          const Offset(-5, -6),
          const Offset(5, -6),
          const Offset(0, -11),
        ]) {
          canvas.drawCircle(
            Offset(w * 0.68, h * 0.56) + off,
            w * 0.10,
            Paint()..color = const Color(0xFF16A34A),
          );
        }
      case 'cena-enorme':
        // Plato rebosante con hamburguesa gigante pesada por la noche
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, h * 0.74),
            width: w * 0.68,
            height: h * 0.16,
          ),
          Paint()..color = const Color(0xFFE2E8F0),
        );
        final panInf = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.66),
            width: w * 0.52,
            height: h * 0.12,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(panInf, Paint()..color = const Color(0xFFD97706));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.55),
              width: w * 0.56,
              height: h * 0.11,
            ),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFF78350F),
        );
        final panSup = Path()
          ..moveTo(w * 0.24, h * 0.50)
          ..quadraticBezierTo(cx, h * 0.24, w * 0.76, h * 0.50)
          ..close();
        canvas.drawPath(panSup, Paint()..color = const Color(0xFFF59E0B));
        canvas.drawPath(panSup, pBorde);
      case 'jugar-parque':
        // Balón de fútbol clásico con pentágono central sobre césped
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.28,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(Offset(cx, cy), w * 0.28, pBorde);
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.11,
          Paint()..color = const Color(0xFF1E293B),
        );
        for (final a in [0.0, 1.25, 2.5, 3.75, 5.0]) {
          canvas.drawLine(
            Offset(cx + math.cos(a) * w * 0.11, cy + math.sin(a) * w * 0.11),
            Offset(cx + math.cos(a) * w * 0.26, cy + math.sin(a) * w * 0.26),
            pBorde,
          );
        }
      case 'moverse-cada-dia':
        // Zapatilla deportiva activa con líneas de movimiento
        final suela = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + w * 0.04, h * 0.68),
            width: w * 0.58,
            height: h * 0.12,
          ),
          const Radius.circular(6),
        );
        final cuerpoZap = Path()
          ..moveTo(w * 0.25, h * 0.62)
          ..lineTo(w * 0.28, h * 0.36)
          ..lineTo(w * 0.48, h * 0.42)
          ..quadraticBezierTo(w * 0.76, h * 0.48, w * 0.80, h * 0.62)
          ..close();
        canvas.drawPath(cuerpoZap, Paint()..color = const Color(0xFF22C55E));
        canvas.drawPath(cuerpoZap, pBorde);
        canvas.drawRRect(suela, Paint()..color = Colors.white);
        canvas.drawRRect(suela, pBorde);
      case 'calentar-deporte':
      case 'calentar-estirar':
        // Figura estirando los brazos en arco de flexibilidad antes del deporte
        canvas.drawCircle(
          Offset(cx, h * 0.34),
          w * 0.10,
          Paint()..color = const Color(0xFFF59E0B),
        );
        canvas.drawCircle(Offset(cx, h * 0.34), w * 0.10, pBorde);
        final pEstirar = Paint()
          ..color = const Color(0xFF16A34A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(cx, h * 0.44), Offset(cx, h * 0.66), pEstirar);
        canvas.drawLine(
          Offset(cx, h * 0.48),
          Offset(w * 0.24, h * 0.26),
          pEstirar,
        );
        canvas.drawLine(
          Offset(cx, h * 0.48),
          Offset(w * 0.76, h * 0.26),
          pEstirar,
        );
        canvas.drawLine(
          Offset(cx, h * 0.66),
          Offset(w * 0.34, h * 0.84),
          pEstirar,
        );
        canvas.drawLine(
          Offset(cx, h * 0.66),
          Offset(w * 0.66, h * 0.84),
          pEstirar,
        );
      case 'respirar-hondo':
        // Ondas suaves de aire limpio entrando y saliendo en calma
        final pBrisa = Paint()
          ..color = const Color(0xFF0D9488)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;
        for (final dy in [0.34, 0.50, 0.66]) {
          final onda = Path()
            ..moveTo(w * 0.20, h * dy)
            ..quadraticBezierTo(w * 0.40, h * (dy - 0.10), w * 0.58, h * dy)
            ..quadraticBezierTo(
              w * 0.72,
              h * (dy + 0.08),
              w * 0.82,
              h * (dy - 0.04),
            );
          canvas.drawPath(onda, pBrisa);
        }
      case 'compartir-emociones':
      case 'gritar-enfado':
        // Bocadillo de diálogo con corazón cálido (o rayo si es gritar)
        final burbuja = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.46),
            width: w * 0.60,
            height: h * 0.42,
          ),
          const Radius.circular(12),
        );
        canvas.drawRRect(burbuja, Paint()..color = Colors.white);
        canvas.drawRRect(burbuja, pBorde);
        final corazon = Path()
          ..moveTo(cx, h * 0.58)
          ..cubicTo(
            cx - w * 0.18,
            h * 0.46,
            cx - w * 0.10,
            h * 0.32,
            cx,
            h * 0.40,
          )
          ..cubicTo(
            cx + w * 0.10,
            h * 0.32,
            cx + w * 0.18,
            h * 0.46,
            cx,
            h * 0.58,
          )
          ..close();
        canvas.drawPath(
          corazon,
          Paint()
            ..color = id == 'gritar-enfado'
                ? const Color(0xFFEF4444)
                : const Color(0xFFEC4899),
        );
      case 'dormir-diez-horas':
      case 'dormir-examen':
        // Luna creciente dorada y estrella de descanso nocturno
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.28,
          Paint()..color = const Color(0xFFFACC15),
        );
        canvas.drawCircle(Offset(cx, cy), w * 0.28, pBorde);
        canvas.drawCircle(
          Offset(cx + w * 0.10, cy - h * 0.06),
          w * 0.19,
          Paint()..color = const Color(0xFFEEF2FF),
        );
        canvas.drawCircle(
          Offset(w * 0.72, h * 0.28),
          3.5,
          Paint()..color = const Color(0xFFF59E0B),
        );
      case 'pantalla-cama':
      case 'pantalla-cerca':
        // Tableta/pantalla con rayos intensos de brillo azul
        final pantalla = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.58,
            height: h * 0.42,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(pantalla, Paint()..color = const Color(0xFF334155));
        canvas.drawRRect(pantalla, pBorde);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: w * 0.46,
              height: h * 0.30,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF38BDF8),
        );
        final pDestello = Paint()
          ..color = const Color(0xFFFACC15)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(cx, h * 0.14), Offset(cx, h * 0.22), pDestello);
        canvas.drawLine(
          Offset(w * 0.20, h * 0.20),
          Offset(w * 0.26, h * 0.26),
          pDestello,
        );
        canvas.drawLine(
          Offset(w * 0.80, h * 0.20),
          Offset(w * 0.74, h * 0.26),
          pDestello,
        );
      case 'musica-alta':
        // Auriculares grandes con ondas rojas de volumen excesivo
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.50,
            height: h * 0.50,
          ),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = const Color(0xFF334155)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.0
            ..strokeCap = StrokeCap.round,
        );
        for (final dx in [-0.24, 0.24]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx + w * dx, cy + h * 0.06),
                width: w * 0.14,
                height: h * 0.24,
              ),
              const Radius.circular(6),
            ),
            Paint()..color = const Color(0xFFDB2777),
          );
        }
        // Rayo rojo de ruido fuerte en el centro
        canvas.drawCircle(
          Offset(cx, cy + h * 0.04),
          w * 0.09,
          Paint()..color = const Color(0xFFEF4444),
        );
      case 'espalda-recta':
        // Silla con respaldo y columna vertebral alineada verticalmente
        final pSilla = Paint()
          ..color = const Color(0xFF64748B)
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(w * 0.34, h * 0.26),
          Offset(w * 0.34, h * 0.80),
          pSilla,
        );
        canvas.drawLine(
          Offset(w * 0.34, h * 0.58),
          Offset(w * 0.66, h * 0.58),
          pSilla,
        );
        canvas.drawLine(
          Offset(w * 0.62, h * 0.58),
          Offset(w * 0.62, h * 0.80),
          pSilla,
        );
        // Columna recta con vértebras verdes alineadas
        for (final dy in [0.28, 0.38, 0.48]) {
          canvas.drawCircle(
            Offset(w * 0.46, h * dy),
            3.6,
            Paint()..color = const Color(0xFF16A34A),
          );
        }
      case 'mochila-pesada':
        // Mochila abultada con correas y peso excesivo
        final mochila = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.04),
            width: w * 0.48,
            height: h * 0.52,
          ),
          const Radius.circular(12),
        );
        canvas.drawRRect(mochila, Paint()..color = const Color(0xFFB45309));
        canvas.drawRRect(mochila, pBorde);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy + h * 0.12),
              width: w * 0.32,
              height: h * 0.22,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFF59E0B),
        );
      default:
        // Corazón de bienestar con escudo protector
        canvas.drawCircle(Offset(cx, cy), w * 0.26, Paint()..color = color);
        canvas.drawCircle(Offset(cx, cy), w * 0.26, pBorde);
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.10,
          Paint()..color = Colors.white,
        );
    }
  }

  @override
  bool shouldRepaint(covariant PintorHabitoCartoon oldDelegate) =>
      oldDelegate.id != id || oldDelegate.color != color;
}

class InsigniaIlustradaZona extends StatelessWidget {
  const InsigniaIlustradaZona({required this.id, this.tamano = 56, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final (fondo, borde) = switch (id) {
      'reserva' => (const Color(0xFFECFDF5), const Color(0xFF10B981)),
      'invernadero' => (const Color(0xFFF0FDF4), const Color(0xFF16A34A)),
      'cuerpo' => (const Color(0xFFFFF1F2), const Color(0xFFF43F5E)),
      'expedicion' => (const Color(0xFFFFF7ED), const Color(0xFFF97316)),
      'album' => (const Color(0xFFFFFBEB), const Color(0xFFF59E0B)),
      _ => (const Color(0xFFF0F9FF), const Color(0xFF0284C7)),
    };

    return Container(
      width: tamano,
      height: tamano,
      padding: EdgeInsets.all(tamano * 0.10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(fondo),
        borderRadius: BorderRadius.circular(tamano * 0.32),
        border: Border.all(
          color: context.coloresNaturales.borde(borde),
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(
              borde.withValues(alpha: 0.22),
            ),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: IlustracionEstatica.pintada(
        grupo: 'insignias',
        id: id,
        pintor: _PintorInsigniaZona(id: id),
      ),
    );
  }
}

class _PintorInsigniaZona extends CustomPainter {
  const _PintorInsigniaZona({required this.id});

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;
    final pBorde = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.048
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (id) {
      case 'reserva':
        // Huella de animal centrada con almohadilla lobulada y cuatro dedos en abanico
        final pRellenoHuella = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [Color(0xFF34D399), Color(0xFF10B981)],
          ).createShader(Rect.fromLTWH(0, 0, w, h));

        final almohadilla = Path()
          ..moveTo(cx, h * 0.45)
          ..cubicTo(w * 0.68, h * 0.45, w * 0.80, h * 0.64, w * 0.74, h * 0.78)
          ..cubicTo(w * 0.70, h * 0.88, w * 0.58, h * 0.86, cx, h * 0.81)
          ..cubicTo(w * 0.42, h * 0.86, w * 0.30, h * 0.88, w * 0.26, h * 0.78)
          ..cubicTo(w * 0.20, h * 0.64, w * 0.32, h * 0.45, cx, h * 0.45)
          ..close();
        canvas.drawPath(almohadilla, pRellenoHuella);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx - w * 0.08, h * 0.60),
            width: w * 0.16,
            height: h * 0.10,
          ),
          Paint()..color = const Color(0xFFA7F3D0).withValues(alpha: 0.75),
        );
        canvas.drawPath(almohadilla, pBorde);

        for (final (dx, dy, ang, rx, ry) in [
          (-0.27, 0.38, -0.38, 0.14, 0.20),
          (-0.10, 0.24, -0.14, 0.15, 0.22),
          (0.10, 0.24, 0.14, 0.15, 0.22),
          (0.27, 0.38, 0.38, 0.14, 0.20),
        ]) {
          canvas.save();
          canvas.translate(cx + w * dx, h * dy);
          canvas.rotate(ang);
          final rectDedo = Rect.fromCenter(
            center: Offset.zero,
            width: w * rx,
            height: h * ry,
          );
          canvas.drawOval(rectDedo, pRellenoHuella);
          canvas.drawOval(rectDedo, pBorde);
          canvas.restore();
        }

      case 'invernadero':
        // Maceta de terracota con planta en flor y hojas nervadas
        final maceta = Path()
          ..moveTo(w * 0.28, h * 0.62)
          ..lineTo(w * 0.72, h * 0.62)
          ..lineTo(w * 0.64, h * 0.90)
          ..lineTo(w * 0.36, h * 0.90)
          ..close();
        canvas.drawPath(maceta, Paint()..color = const Color(0xFFEA580C));
        canvas.drawPath(maceta, pBorde);
        canvas.drawLine(
          Offset(cx, h * 0.62),
          Offset(cx, h * 0.26),
          Paint()
            ..color = const Color(0xFF15803D)
            ..strokeWidth = w * 0.07
            ..strokeCap = StrokeCap.round,
        );
        for (final signo in [-1.0, 1.0]) {
          final hoja = Path()
            ..moveTo(cx, h * 0.48)
            ..quadraticBezierTo(
              cx + signo * w * 0.34,
              h * 0.32,
              cx + signo * w * 0.28,
              h * 0.54,
            )
            ..quadraticBezierTo(cx + signo * w * 0.12, h * 0.58, cx, h * 0.48);
          canvas.drawPath(hoja, Paint()..color = const Color(0xFF22C55E));
          canvas.drawPath(hoja, pBorde);
        }
        canvas.drawCircle(
          Offset(cx, h * 0.22),
          w * 0.14,
          Paint()..color = const Color(0xFFFACC15),
        );
        canvas.drawCircle(Offset(cx, h * 0.22), w * 0.14, pBorde);
        canvas.drawCircle(
          Offset(cx, h * 0.22),
          w * 0.06,
          Paint()..color = const Color(0xFFEA580C),
        );

      case 'cuerpo':
        // Corazón anatómico estilizado con pulso vital
        final corazon = Path()
          ..moveTo(cx, h * 0.86)
          ..cubicTo(w * 0.10, h * 0.62, w * 0.08, h * 0.26, w * 0.32, h * 0.20)
          ..cubicTo(w * 0.44, h * 0.18, cx, h * 0.28, cx, h * 0.34)
          ..cubicTo(cx, h * 0.28, w * 0.56, h * 0.18, w * 0.68, h * 0.20)
          ..cubicTo(w * 0.92, h * 0.26, w * 0.90, h * 0.62, cx, h * 0.86)
          ..close();
        canvas.drawPath(
          corazon,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
            ).createShader(corazon.getBounds()),
        );
        canvas.drawPath(corazon, pBorde);
        final pulso = Path()
          ..moveTo(w * 0.24, cy + h * 0.02)
          ..lineTo(w * 0.40, cy + h * 0.02)
          ..lineTo(w * 0.46, cy - h * 0.16)
          ..lineTo(w * 0.54, cy + h * 0.18)
          ..lineTo(w * 0.60, cy + h * 0.02)
          ..lineTo(w * 0.76, cy + h * 0.02);
        canvas.drawPath(
          pulso,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.055
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );

      case 'expedicion':
        // Brújula de expedición con llama solar central
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.42,
          Paint()..color = const Color(0xFFFEF3C7),
        );
        canvas.drawCircle(Offset(cx, cy), w * 0.42, pBorde);
        final llama = Path()
          ..moveTo(cx, h * 0.14)
          ..quadraticBezierTo(w * 0.82, h * 0.44, w * 0.70, h * 0.72)
          ..quadraticBezierTo(cx, h * 0.90, w * 0.30, h * 0.72)
          ..quadraticBezierTo(w * 0.18, h * 0.44, cx, h * 0.14)
          ..close();
        canvas.drawPath(
          llama,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFDE047), Color(0xFFF97316), Color(0xFFEA580C)],
            ).createShader(llama.getBounds()),
        );
        canvas.drawPath(llama, pBorde);
        canvas.drawCircle(
          Offset(cx, h * 0.62),
          w * 0.11,
          Paint()..color = const Color(0xFFFEF08A),
        );

      case 'album':
      default:
        // Cuaderno de campo abierto con marcador y hoja botánica
        final libro = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.80,
            height: h * 0.68,
          ),
          Radius.circular(w * 0.10),
        );
        canvas.drawRRect(libro, Paint()..color = const Color(0xFFFDE68A));
        canvas.drawRRect(libro, pBorde);
        final paginas = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy - h * 0.02),
            width: w * 0.70,
            height: h * 0.56,
          ),
          Radius.circular(w * 0.06),
        );
        canvas.drawRRect(paginas, Paint()..color = Colors.white);
        canvas.drawRRect(paginas, pBorde);
        canvas.drawLine(
          Offset(cx, cy - h * 0.30),
          Offset(cx, cy + h * 0.26),
          pBorde,
        );
        canvas.drawCircle(
          Offset(cx - w * 0.17, cy),
          w * 0.09,
          Paint()..color = const Color(0xFF22C55E),
        );
        canvas.drawCircle(
          Offset(cx + w * 0.17, cy),
          w * 0.09,
          Paint()..color = const Color(0xFFF59E0B),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _PintorInsigniaZona oldDelegate) =>
      oldDelegate.id != id;
}
