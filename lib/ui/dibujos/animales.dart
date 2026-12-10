part of '../dibujos.dart';

class _Camello extends StatelessWidget {
  const _Camello();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 62,
      child: CustomPaint(painter: _CamelloPainter()),
    );
  }
}

class _CamelloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pArena = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.84,
        height: h * 0.16,
      ),
      pArena,
    );

    final pPata = Paint()
      ..color = const Color(0xFFB45309)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    for (final lx in [0.24, 0.36, 0.56, 0.68]) {
      canvas.drawLine(
        Offset(w * lx, h * 0.56),
        Offset(w * lx, h * 0.88),
        pPata,
      );
    }

    // Jorobas y cuerpo
    final cuerpo = Path()
      ..moveTo(w * 0.18, h * 0.58)
      ..quadraticBezierTo(w * 0.16, h * 0.36, w * 0.30, h * 0.36)
      ..quadraticBezierTo(w * 0.38, h * 0.16, w * 0.48, h * 0.34)
      ..quadraticBezierTo(w * 0.58, h * 0.18, w * 0.66, h * 0.38)
      ..quadraticBezierTo(w * 0.74, h * 0.52, w * 0.68, h * 0.62)
      ..quadraticBezierTo(w * 0.44, h * 0.66, w * 0.18, h * 0.58)
      ..close();
    canvas.drawPath(cuerpo, Paint()..color = const Color(0xFFD97706));
    canvas.drawPath(
      cuerpo,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Cuello curvo y cabeza
    final cuello = Path()
      ..moveTo(w * 0.65, h * 0.48)
      ..quadraticBezierTo(w * 0.78, h * 0.46, w * 0.80, h * 0.24);
    canvas.drawPath(
      cuello,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.83, h * 0.22),
        width: w * 0.22,
        height: h * 0.16,
      ),
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.14),
      3.2,
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawCircle(
      Offset(w * 0.84, h * 0.20),
      2.3,
      Paint()..color = const Color(0xFF1E293B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Delfin extends StatelessWidget {
  const _Delfin();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 58,
      child: CustomPaint(painter: _DelfinPainter()),
    );
  }
}

class _DelfinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Salpicadura marina inferior
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.86),
        width: w * 0.82,
        height: h * 0.16,
      ),
      Paint()..color = const Color(0xFFBAE6FD),
    );

    // Cuerpo arqueado saltando
    final cuerpo = Path()
      ..moveTo(w * 0.10, h * 0.68)
      ..quadraticBezierTo(w * 0.28, h * 0.20, w * 0.68, h * 0.34)
      ..quadraticBezierTo(w * 0.90, h * 0.42, w * 0.92, h * 0.50)
      ..quadraticBezierTo(w * 0.78, h * 0.56, w * 0.64, h * 0.52)
      ..quadraticBezierTo(w * 0.36, h * 0.46, w * 0.16, h * 0.74)
      ..close();
    canvas.drawPath(cuerpo, Paint()..color = const Color(0xFF0284C7));

    // Vientre claro
    final vientre = Path()
      ..moveTo(w * 0.24, h * 0.62)
      ..quadraticBezierTo(w * 0.46, h * 0.42, w * 0.76, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.56, w * 0.24, h * 0.62)
      ..close();
    canvas.drawPath(vientre, Paint()..color = const Color(0xFFE0F2FE));

    // Aleta dorsal y cola
    final dorsal = Path()
      ..moveTo(w * 0.42, h * 0.32)
      ..quadraticBezierTo(w * 0.44, h * 0.12, w * 0.34, h * 0.16)
      ..quadraticBezierTo(w * 0.38, h * 0.28, w * 0.34, h * 0.34)
      ..close();
    canvas.drawPath(dorsal, Paint()..color = const Color(0xFF0369A1));

    final cola = Path()
      ..moveTo(w * 0.14, h * 0.68)
      ..lineTo(w * 0.04, h * 0.58)
      ..lineTo(w * 0.10, h * 0.72)
      ..lineTo(w * 0.06, h * 0.82)
      ..close();
    canvas.drawPath(cola, Paint()..color = const Color(0xFF0369A1));

    // Ojo y brillo
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.42),
      2.5,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(w * 0.73, h * 0.41),
      0.9,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Pinguino extends StatelessWidget {
  const _Pinguino();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 62,
      child: CustomPaint(painter: _PinguinoPainter()),
    );
  }
}

class _PinguinoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Patitas naranjas
    final pNaranja = Paint()..color = const Color(0xFFF97316);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.14, h * 0.88),
        width: w * 0.20,
        height: h * 0.10,
      ),
      pNaranja,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.14, h * 0.88),
        width: w * 0.20,
        height: h * 0.10,
      ),
      pNaranja,
    );

    // Aletas laterales
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.20, h * 0.54),
        width: w * 0.16,
        height: h * 0.36,
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.80, h * 0.54),
        width: w * 0.16,
        height: h * 0.36,
      ),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Cuerpo y cabeza
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.50),
        width: w * 0.56,
        height: h * 0.76,
      ),
      Paint()..color = const Color(0xFF1E293B),
    );
    // Barriga blanca
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.58),
        width: w * 0.38,
        height: h * 0.50,
      ),
      Paint()..color = Colors.white,
    );

    // Ojos y pico
    canvas.drawCircle(
      Offset(cx - w * 0.10, h * 0.28),
      3.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.10, h * 0.28),
      3.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx - w * 0.10, h * 0.28),
      1.7,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(cx + w * 0.10, h * 0.28),
      1.7,
      Paint()..color = const Color(0xFF0F172A),
    );

    final pico = Path()
      ..moveTo(cx - w * 0.08, h * 0.33)
      ..lineTo(cx + w * 0.08, h * 0.33)
      ..lineTo(cx, h * 0.42)
      ..close();
    canvas.drawPath(pico, pNaranja);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Oso extends StatelessWidget {
  const _Oso();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 60,
      child: CustomPaint(painter: _OsoPainter()),
    );
  }
}

class _OsoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pPelajeOscuro = Paint()..color = const Color(0xFF78350F);
    final pPelaje = Paint()..color = const Color(0xFF92400E);
    final pClaro = Paint()..color = const Color(0xFFFDE68A);

    // Orejas redondas
    canvas.drawCircle(Offset(cx - w * 0.24, h * 0.24), w * 0.12, pPelajeOscuro);
    canvas.drawCircle(Offset(cx + w * 0.24, h * 0.24), w * 0.12, pPelajeOscuro);
    canvas.drawCircle(Offset(cx - w * 0.24, h * 0.24), w * 0.06, pClaro);
    canvas.drawCircle(Offset(cx + w * 0.24, h * 0.24), w * 0.06, pClaro);

    // Cuerpo robusto inferior
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.72),
        width: w * 0.68,
        height: h * 0.44,
      ),
      pPelajeOscuro,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.75),
        width: w * 0.38,
        height: h * 0.26,
      ),
      pClaro,
    );

    // Cabeza redonda
    canvas.drawCircle(Offset(cx, h * 0.42), w * 0.28, pPelaje);

    // Hocico claro y trufa
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.48),
        width: w * 0.24,
        height: h * 0.18,
      ),
      pClaro,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.44),
        width: w * 0.10,
        height: h * 0.07,
      ),
      Paint()..color = const Color(0xFF1E293B),
    );

    // Ojos
    canvas.drawCircle(
      Offset(cx - w * 0.11, h * 0.36),
      2.6,
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawCircle(
      Offset(cx + w * 0.11, h * 0.36),
      2.6,
      Paint()..color = const Color(0xFF1E293B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Rana extends StatelessWidget {
  const _Rana();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 66,
      height: 54,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 2,
            child: _Ovalo(width: 58, height: 14, color: Color(0xFF16A34A)),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: _Ovalo(width: 18, height: 16, color: Color(0xFF22C55E)),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: _Ovalo(width: 18, height: 16, color: Color(0xFF22C55E)),
          ),
          Positioned(
            bottom: 8,
            child: _Ovalo(width: 38, height: 28, color: Color(0xFF4ADE80)),
          ),
          Positioned(
            bottom: 10,
            child: _Ovalo(width: 24, height: 16, color: Color(0xFFFEF08A)),
          ),
          Positioned(
            left: 17,
            top: 8,
            child: _Ovalo(width: 13, height: 13, color: Color(0xFF22C55E)),
          ),
          Positioned(
            right: 17,
            top: 8,
            child: _Ovalo(width: 13, height: 13, color: Color(0xFF22C55E)),
          ),
          Positioned(
            left: 20,
            top: 10,
            child: _Ovalo(width: 7, height: 7, color: Color(0xFF1E293B)),
          ),
          Positioned(
            right: 20,
            top: 10,
            child: _Ovalo(width: 7, height: 7, color: Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }
}

class _Tucan extends StatelessWidget {
  const _Tucan();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 68,
      height: 56,
      child: Stack(
        children: [
          Positioned(
            left: 6,
            bottom: 4,
            child: _Ovalo(width: 20, height: 12, color: Color(0xFF334155)),
          ),
          Positioned(
            left: 12,
            bottom: 6,
            child: _Ovalo(width: 28, height: 42, color: Color(0xFF1E293B)),
          ),
          Positioned(
            left: 22,
            top: 14,
            child: _Ovalo(width: 16, height: 18, color: Color(0xFFFACC15)),
          ),
          Positioned(
            left: 34,
            top: 12,
            child: _Ovalo(width: 28, height: 15, color: Color(0xFFF97316)),
          ),
          Positioned(
            left: 54,
            top: 14,
            child: _Ovalo(width: 8, height: 11, color: Color(0xFF0F172A)),
          ),
          Positioned(
            left: 24,
            top: 14,
            child: _Ovalo(width: 8, height: 8, color: Color(0xFF38BDF8)),
          ),
          Positioned(
            left: 26,
            top: 16,
            child: _Ovalo(width: 4, height: 4, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}

class _Pulpo extends StatelessWidget {
  const _Pulpo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 62,
      child: CustomPaint(painter: _PulpoPainter()),
    );
  }
}

class _PulpoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pTentaculo = Paint()
      ..color = const Color(0xFFC026D3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.4
      ..strokeCap = StrokeCap.round;
    final pVentosa = Paint()..color = const Color(0xFFF5D0FE);

    // 8 tentáculos curvados hacia los lados y abajo
    final tentaculos = [
      (
        Offset(cx - 10, h * 0.50),
        Offset(w * 0.10, h * 0.62),
        Offset(w * 0.08, h * 0.80),
      ),
      (
        Offset(cx - 7, h * 0.54),
        Offset(w * 0.22, h * 0.78),
        Offset(w * 0.18, h * 0.92),
      ),
      (
        Offset(cx - 3, h * 0.56),
        Offset(w * 0.36, h * 0.84),
        Offset(w * 0.34, h * 0.95),
      ),
      (
        Offset(cx - 1, h * 0.56),
        Offset(w * 0.46, h * 0.82),
        Offset(w * 0.45, h * 0.94),
      ),
      (
        Offset(cx + 1, h * 0.56),
        Offset(w * 0.54, h * 0.82),
        Offset(w * 0.55, h * 0.94),
      ),
      (
        Offset(cx + 3, h * 0.56),
        Offset(w * 0.64, h * 0.84),
        Offset(w * 0.66, h * 0.95),
      ),
      (
        Offset(cx + 7, h * 0.54),
        Offset(w * 0.78, h * 0.78),
        Offset(w * 0.82, h * 0.92),
      ),
      (
        Offset(cx + 10, h * 0.50),
        Offset(w * 0.90, h * 0.62),
        Offset(w * 0.92, h * 0.80),
      ),
    ];

    for (final t in tentaculos) {
      final path = Path()
        ..moveTo(t.$1.dx, t.$1.dy)
        ..quadraticBezierTo(t.$2.dx, t.$2.dy, t.$3.dx, t.$3.dy);
      canvas.drawPath(path, pTentaculo);
      canvas.drawCircle(
        Offset((t.$2.dx + t.$3.dx) / 2, (t.$2.dy + t.$3.dy) / 2),
        1.7,
        pVentosa,
      );
    }

    // Cabeza / manto bulboso del pulpo
    final manto = Rect.fromCenter(
      center: Offset(cx, h * 0.34),
      width: w * 0.52,
      height: h * 0.46,
    );
    canvas.drawOval(
      manto,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE879F9), Color(0xFFA21CAF)],
        ).createShader(manto),
    );
    canvas.drawOval(
      manto,
      Paint()
        ..color = const Color(0xFF701A75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Ojos expresivos
    for (final dx in [-6.5, 6.5]) {
      canvas.drawCircle(
        Offset(cx + dx, h * 0.38),
        4.2,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + dx, h * 0.38),
        2.1,
        Paint()..color = const Color(0xFF1E1B4B),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Paint _lineaCuerpo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class SpriteEspecieSantuario extends StatelessWidget {
  const SpriteEspecieSantuario({
    required this.id,
    this.tamano = 52,
    this.alto,
    super.key,
  });

  final String id;
  final double tamano;
  final double? alto;

  static const _animales = {
    'camello',
    'delfin',
    'pinguino',
    'oso',
    'rana',
    'tucan',
    'pulpo',
    'mariposa',
    'renacuajo',
    'huevo',
    'aguila',
    'serpiente',
    'raton',
    'zorro',
    'conejo',
  };

  static const _organos = {
    'corazon',
    'pulmones',
    'estomago',
    'cerebro',
    'esqueleto',
    'intestinos',
  };

  @override
  Widget build(BuildContext context) {
    final t = alto ?? tamano;
    if (hayCromoWebp(id)) return arteWebp(id, ancho: t, alto: t);
    final provisional = cromoProvisional(id, t);
    if (provisional != null) return provisional;
    if (_animales.contains(id)) {
      return DibujoAnimalDetallado(
        id: id,
        ancho: t * 1.18,
        alto: t,
        sinFondo: true,
      );
    }
    if (id == 'claro-bosque') {
      return DibujoAnimalDetallado(
        id: 'zorro',
        ancho: t * 1.18,
        alto: t,
        sinFondo: true,
      );
    }
    if (_organos.contains(id)) {
      return IconoOrgano(id: id, size: t);
    }
    if (const {'raiz', 'tallo', 'hoja', 'flor', 'fruto'}.contains(id)) {
      return IconoParte(id: id, size: t);
    }
    if (plantasEntorno.contains(id)) {
      return DibujoPlanta(id: id, tamano: t);
    }
    if (id == 'semilla') {
      return SizedBox(
        width: t,
        height: t,
        child: const FittedBox(
          child: DibujoSemilla(estado: 'brote', compacto: true),
        ),
      );
    }
    if (id == 'celula' || id == 'una-vida' || id == 'etapas-vida') {
      final pasoId = switch (id) {
        'celula' => 'celulas',
        'una-vida' => 'utero',
        _ => 'bebe',
      };
      return DibujoPasoVida(id: pasoId, tamano: t, sinFondo: true);
    }
    if (id == 'sentidos') return DibujoSentido(id: 'ojos', tamano: t);
    if (id == 'avisos') return DibujoSentido(id: 'timbre', tamano: t);
    if (id == 'reflejo') return DibujoSentido(id: 'cazuela', tamano: t);
    if (id == 'dientes') {
      return IconoParada(id: 'boca', tamano: t, sinFondo: true);
    }
    if (id == 'aparato-digestivo') {
      return IconoParada(id: 'aparato', tamano: t, sinFondo: true);
    }
    if (id == 'nutrientes') {
      return DibujoBocado(estado: 'nutrientes', tamano: t);
    }
    final corredor = cromosCarrera[id];
    if (corredor != null) return DibujoNuevoJuego(id: corredor, tamano: t);
    final escena = cromosLinterna[id];
    if (escena != null) return MiniaturaLinterna(dibujo: escena, alto: t);
    if (cromosPelicula.containsKey(id)) {
      return MiniaturaPelicula(cromo: id, alto: t);
    }
    if (cromosOscuras.containsKey(id)) {
      return MiniaturaOscuras(cromo: id, alto: t);
    }
    if (idsNuevosJuegos.contains(id)) {
      return DibujoNuevoJuego(id: id, tamano: t);
    }
    if (cromosVivo.containsKey(id)) return DibujoVivo(id: id, tamano: t);
    if (cromosPlato.containsKey(id)) return DibujoPlato(id: id, tamano: t);
    final color = switch (id) {
      'huerto' => const Color(0xFF8B5A2B),
      'fotosintesis' => const Color(0xFFD97706),
      'higiene' => const Color(0xFF0284C7),
      'descanso' => const Color(0xFF6366F1),
      'cuidar-sentidos' => const Color(0xFFDB2777),
      _ => const Color(0xFF2F6B4F),
    };
    return SizedBox(
      width: t,
      height: t,
      child: CustomPaint(
        painter: PintorFichaEspecial(id: id, color: color),
      ),
    );
  }
}
