part of '../dibujos_huerto.dart';

// ---------------------------------------------------------------- Por dentro

/// Los alimentos del Medio que se pueden abrir para mirar por dentro.
const alimentosPorDentro = {
  'pimiento',
  'patata',
  'cebolla',
  'alcachofa',
  'guisante',
  'boniato',
};

/// El alimento del Medio abierto por la mitad, sobre 160 × 100, encima de
/// una tabla de cortar.
class PintorPorDentroHuerto extends CustomPainter {
  const PintorPorDentroHuerto(this.alimento);

  final String alimento;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 100);
    const tabla = Rect.fromLTWH(4, 8, 152, 88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tabla, const Radius.circular(14)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF0DDB8), Color(0xFFE2C796)],
        ).createShader(tabla),
    );
    final veta = Paint()
      ..color = const Color(0x1F7A4A24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final y in [24.0, 46.0, 70.0, 86.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(10, y)
          ..quadraticBezierTo(80, y - 6, 150, y + 2),
        veta,
      );
    }
    void pinta(
      Path p,
      Color c, {
      Color? borde,
      double grosor = 1.3,
      bool redondo = false,
      bool plano = false,
    }) {
      if (plano) {
        canvas.drawPath(p, Paint()..color = c);
        return;
      }
      final caja = p.getBounds();
      canvas.drawPath(
        p,
        Paint()
          ..shader = redondo
              ? RadialGradient(
                  center: const Alignment(-.35, -.45),
                  colors: [_aclarar(c, .3), c, _oscurecer(c, .18)],
                  stops: const [0, .55, 1],
                ).createShader(caja.inflate(1))
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_aclarar(c, .12), c, _oscurecer(c, .08)],
                ).createShader(caja.inflate(1)),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = borde ?? _oscurecer(c, .35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..strokeJoin = StrokeJoin.round,
      );
    }

    void sombra(Rect r) => canvas.drawOval(
      r,
      Paint()
        ..color = const Color(0x2A3B2410)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    switch (alimento) {
      case 'pimiento':
        // Cortado de través: la pared roja con sus lóbulos, el corazón
        // blanco y las semillas pegadas a él.
        const c = Offset(80, 52);
        sombra(const Rect.fromLTWH(32, 78, 98, 12));
        pinta(
          _radial(c, (a) => 38 * (1 + .09 * math.cos(4 * a + .4)), ancho: 1.22),
          const Color(0xFFDC2626),
        );
        pinta(
          _radial(c, (a) => 31 * (1 + .1 * math.cos(4 * a + .4)), ancho: 1.22),
          const Color(0xFFFDE2DE),
          borde: const Color(0xFFF2A49A),
        );
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2 + .4 / 4 + math.pi / 4;
          pinta(
            _perfil(c, _polar(c, a, 32), (t) => 3.6 - t * 1.5),
            const Color(0xFFFFF1EE),
            borde: const Color(0xFFF2A49A),
            grosor: .8,
          );
        }
        pinta(
          _radial(c, (a) => 13 * (1 + .12 * math.sin(5 * a))),
          const Color(0xFFFFFBEB),
          borde: const Color(0xFFE6D9B5),
        );
        for (var i = 0; i < 14; i++) {
          final p = _polar(c, i * .9, 6 + (i % 3) * 4.5);
          pinta(
            _ovalo(p.dx, p.dy, 4.4, 6.4, i * .9),
            const Color(0xFFF6DE8A),
            borde: const Color(0xFFC9A33E),
            grosor: .7,
          );
        }
      case 'patata':
        // Una patata entera, con un ojo que ya brota, y la otra mitad cortada.
        sombra(const Rect.fromLTWH(10, 74, 72, 12));
        sombra(const Rect.fromLTWH(86, 74, 66, 12));
        pinta(
          _radial(
            const Offset(46, 56),
            (a) => 22 * (1 + .07 * math.sin(3 * a + 1)),
            ancho: 1.45,
            giro: .1,
          ),
          const Color(0xFFD9A35E),
          borde: const Color(0xFF8A5A2B),
          redondo: true,
        );
        for (final (x, y) in [(30.0, 50.0), (52.0, 66.0), (60.0, 44.0)]) {
          pinta(_ovalo(x, y, 6, 3), const Color(0xFF8A5A2B), plano: true);
        }
        pinta(
          _rama(
            const [Offset(60, 44), Offset(64, 30), Offset(70, 20)],
            3.2,
            2.4,
          ),
          const Color(0xFFE5D3EE),
          borde: const Color(0xFF9B6BB0),
        );
        pinta(_hoja(const Offset(70, 21), const Offset(82, 14), 4), _verde);
        pinta(_hoja(const Offset(65, 28), const Offset(54, 20), 3.6), _verde);
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 22 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFB98446),
          borde: const Color(0xFF8A5A2B),
        );
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 19 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFFBE7B0),
          borde: const Color(0xFFE9CF8A),
        );
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 14 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFFFF0C4),
          borde: const Color(0xFFEBD596),
          grosor: .8,
        );
      case 'cebolla':
        // Cortada de arriba abajo: capas que se cierran hacia arriba, sobre
        // el disco del fondo, y siguen como las hojas verdes.
        sombra(const Rect.fromLTWH(38, 84, 84, 10));
        for (final (k, col) in [
          (1.0, const Color(0xFFC07A2C)),
          (.9, const Color(0xFFF7E6C8)),
          (.74, const Color(0xFFFDF2DF)),
          (.58, const Color(0xFFF7E6C8)),
          (.42, const Color(0xFFFDF2DF)),
          (.26, const Color(0xFFF2F5DA)),
        ]) {
          pinta(
            _perfil(
              const Offset(80, 86),
              Offset(80, 86 - 72 * k),
              (t) =>
                  42 *
                  k *
                  math.sin(math.pi * math.pow(t, .65)) *
                  (t > .78 ? 1 - (t - .78) * 2.6 : 1),
            ),
            col,
            borde: const Color(0xFFCFA06A),
            grosor: 1,
          );
        }
        pinta(_ovalo(80, 86, 34, 8), const Color(0xFFDCCDA8));
        for (final dx in [-12.0, -5.0, 3.0, 10.0]) {
          pinta(
            _rama([Offset(80 + dx, 89), Offset(80 + dx * 1.6, 96)], 1.4, .8),
            _raizClara,
          );
        }
        for (final dx in [-6.0, 0.0, 6.0]) {
          pinta(
            _afilado(Offset(80 + dx * .3, 18), Offset(80 + dx * 2.2, 2), 5, 2),
            const Color(0xFF3F8F55),
          );
        }
      case 'alcachofa':
        // Cortada a lo largo: escamas por fuera, el corazón tierno y,
        // encima, los pelillos que acabarían siendo flores moradas.
        sombra(const Rect.fromLTWH(40, 82, 80, 10));
        pinta(
          _tramo(const Offset(80, 80), const Offset(80, 97), 12),
          const Color(0xFF8FB06A),
        );
        // Las escamas de fuera, a los dos lados.
        for (final lado in [-1.0, 1.0]) {
          for (final (y, largo) in [
            (74.0, 26.0),
            (58.0, 28.0),
            (42.0, 24.0),
            (26.0, 18.0),
          ]) {
            final base = Offset(80 + lado * 20, y + 4);
            pinta(
              _perfil(
                base,
                base + Offset(lado * largo * .7, -largo * .8),
                (t) => 8 * math.sin(math.pi * math.pow(t, .55)),
              ),
              const Color(0xFF6E9E48),
              borde: const Color(0xFF3B5E2A),
              grosor: .9,
            );
          }
        }
        pinta(
          _perfil(
            const Offset(80, 88),
            const Offset(80, 8),
            (t) => 36 * math.sin(math.pi * math.pow(t, .62)),
          ),
          const Color(0xFF5E8A3E),
          borde: const Color(0xFF3B5E2A),
        );
        // El corte: escamas tiernas que suben hacia la punta.
        pinta(
          _perfil(
            const Offset(80, 84),
            const Offset(80, 14),
            (t) => 28 * math.sin(math.pi * math.pow(t, .62)),
          ),
          const Color(0xFFE4EDC0),
          borde: const Color(0xFFB7C98A),
        );
        for (final d in [-.7, -.35, 0.0, .35, .7]) {
          pinta(
            _tramo(Offset(80 + d * 30, 50), Offset(80 + d * 8, 18), 1),
            const Color(0xFFC3D493),
            plano: true,
          );
        }
        // Los pelillos morados y, debajo, el corazón.
        for (var i = -8; i <= 8; i++) {
          pinta(
            _tramo(Offset(80 + i * 2.8, 64), Offset(80 + i * 3.3, 48), 2),
            i.isEven ? const Color(0xFFB57CF0) : const Color(0xFF8B3FD6),
            plano: true,
          );
        }
        pinta(
          Path.combine(
            PathOperation.intersect,
            _ovalo(80, 64, 54, 36),
            Path()..addRect(const Rect.fromLTWH(40, 63, 80, 30)),
          ),
          const Color(0xFFF7F3D6),
          borde: const Color(0xFFCAD69A),
        );
      case 'guisante':
        // La vaina abierta: los guisantes, en fila, pegados a ella.
        sombra(const Rect.fromLTWH(14, 70, 134, 12));
        pinta(
          _perfil(
            const Offset(12, 50),
            const Offset(150, 50),
            (t) => 27 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        );
        pinta(
          _perfil(
            const Offset(20, 50),
            const Offset(142, 50),
            (t) => 18 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE9F7CF),
          borde: const Color(0xFFB8D98A),
        );
        pinta(
          _tramo(const Offset(150, 50), const Offset(158, 44), 2.4),
          _tallo,
        );
        for (var i = 0; i < 6; i++) {
          final x = 38 + i * 17.0;
          pinta(
            _tramo(Offset(x, 41), Offset(x, 36), 1.4),
            const Color(0xFF84CC16),
          );
          pinta(
            _circulo(x, 50, 8),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
            redondo: true,
          );
        }
      case 'boniato':
        // Entero, con raicillas en las puntas, y una rodaja: por dentro es
        // naranja y no tiene ojos.
        sombra(const Rect.fromLTWH(10, 74, 100, 12));
        for (final (a, b) in [
          (const Offset(104, 56), const Offset(116, 50)),
          (const Offset(104, 56), const Offset(114, 64)),
          (const Offset(12, 58), const Offset(4, 52)),
        ]) {
          pinta(_rama([a, b], 1.6, .7), _raizClara);
        }
        pinta(
          _cinta(
            _suave(const [Offset(12, 58), Offset(56, 46), Offset(104, 56)]),
            (t) => 3 + 20 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFB4235A),
          borde: const Color(0xFF6E1239),
          redondo: true,
        );
        pinta(
          _ovalo(134, 60, 40, 34),
          const Color(0xFFB4235A),
          borde: const Color(0xFF6E1239),
        );
        pinta(
          _ovalo(134, 60, 34, 28),
          const Color(0xFFFDAE5F),
          borde: const Color(0xFFE38A3A),
        );
        pinta(_ovalo(134, 60, 22, 18), const Color(0xFFFFC27E), plano: true);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPorDentroHuerto old) => old.alimento != alimento;
}

// ---------------------------------------------------------------- Alimentos

/// Lo que se lleva a la mesa de cada planta, sobre 100 × 100: el alimento
/// en el Fácil y el Medio, y el producto (pan, aceite, mesa…) en el Difícil.
class DibujoAlimentoHuerto extends StatelessWidget {
  const DibujoAlimentoHuerto(this.planta, {super.key});

  final String planta;

  @override
  Widget build(BuildContext context) {
    final (grupo, id) = switch (planta) {
      'zanahoria' => ('retos', 'zanahoria-raiz'),
      'lechuga' => ('retos', 'lechuga-hoja'),
      'tomatera' => ('retos', 'tomate-fruto'),
      'brocoli' => ('plato', 'plato-brocoli'),
      'esparrago' => ('retos', 'esparrago-tallo'),
      'fresera' => ('retos', 'fresa-fruto'),
      'patata' => ('retos', 'patata-tuberculo'),
      'cebolla' => ('retos', 'cebolla-bulbo'),
      'alcachofa' => ('retos', 'alcachofa-flor'),
      'guisante' => ('retos', 'guisante-vaina'),
      'trigo' => ('plato', 'plato-pan'),
      'olivo' => ('retos', 'aceituna-aceite'),
      _ => ('plantas', 'huerto-$planta-alimento'),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: IlustracionEstatica(
        grupo: grupo,
        id: id,
        ajuste: BoxFit.contain,
        respaldo: CustomPaint(painter: PintorAlimentoHuerto(planta)),
      ),
    );
  }
}

class PintorAlimentoHuerto extends CustomPainter {
  const PintorAlimentoHuerto(this.planta);

  final String planta;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    void pinta(
      Path p,
      Color c, {
      Color? borde,
      double grosor = 1.4,
      bool plano = false,
    }) {
      if (plano) {
        canvas.drawPath(p, Paint()..color = c);
        return;
      }
      canvas.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_aclarar(c, .3), c, _oscurecer(c, .15)],
            stops: const [0, .55, 1],
          ).createShader(p.getBounds().inflate(1)),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = borde ?? _oscurecer(c, .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..strokeJoin = StrokeJoin.round,
      );
    }

    void brillo(double x, double y, double w, double h, [double giro = 0]) =>
        pinta(_ovalo(x, y, w, h, giro), const Color(0x8CFFFFFF), plano: true);

    switch (planta) {
      case 'zanahoria':
        for (final g in [-.5, 0.0, .5]) {
          pinta(
            _hojaRizada(
              const Offset(36, 30),
              _polar(const Offset(36, 30), -.8 + g, 28),
              6,
            ),
            _verde,
          );
        }
        pinta(
          _perfil(
            const Offset(34, 28),
            const Offset(80, 92),
            (t) => 13 * math.pow(1 - t, .75) + .5,
          ),
          const Color(0xFFF97316),
          borde: const Color(0xFFC2410C),
        );
        pinta(_circulo(34, 28, 12.5), const Color(0xFFFB923C), plano: true);
        for (final t in [.25, .45, .62, .78]) {
          final p = const Offset(34, 28) + const Offset(46, 64) * t;
          pinta(
            _tramo(p + const Offset(-5, 3), p + const Offset(-1, 1), 1.3),
            const Color(0xFFC2410C),
            plano: true,
          );
        }
      case 'tomatera':
        pinta(_circulo(50, 58, 33), const Color(0xFFE11D48));
        brillo(38, 44, 14, 9, -.6);
        for (var i = 0; i < 5; i++) {
          pinta(
            _hoja(
              const Offset(50, 28),
              _polar(const Offset(50, 28), -1.4 + i * .7, 15),
              4,
            ),
            _verde,
          );
        }
        pinta(_tramo(const Offset(50, 28), const Offset(52, 16), 4), _tallo);
      case 'lechuga':
        // Un cogollo: hojas rizadas que se abren desde abajo.
        for (final (g, c) in [
          (-1.15, _verdeOscuro),
          (1.15, _verdeOscuro),
          (-.6, _verde),
          (.6, _verde),
          (0.0, _verdeClaro),
        ]) {
          pinta(
            _hojaRizada(
              const Offset(50, 90),
              _polar(const Offset(50, 90), g, 52),
              17,
              ondas: 6,
            ),
            c,
          );
        }
        pinta(_circulo(50, 62, 16), const Color(0xFFD9F99D));
        for (final g in [-.55, 0.0, .55]) {
          pinta(
            _tramo(
              const Offset(50, 88),
              _polar(const Offset(50, 88), g, 36),
              1.4,
            ),
            const Color(0xCCF7FEE7),
            plano: true,
          );
        }
      case 'brocoli':
        pinta(
          _afilado(const Offset(50, 92), const Offset(50, 56), 18, 24),
          const Color(0xFF9BCB6C),
        );
        pinta(
          [
            for (final (x, y, r) in [
              (30.0, 48.0, 15.0),
              (70.0, 48.0, 15.0),
              (42.0, 34.0, 16.0),
              (60.0, 32.0, 16.0),
              (50.0, 50.0, 15.0),
            ])
              _circulo(x, y, r),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          const Color(0xFF2F7D32),
          borde: const Color(0xFF1B4D1E),
        );
        final copa = [
          for (final (x, y, r) in [
            (30.0, 48.0, 15.0),
            (70.0, 48.0, 15.0),
            (42.0, 34.0, 16.0),
            (60.0, 32.0, 16.0),
            (50.0, 50.0, 15.0),
          ])
            _circulo(x, y, r),
        ].reduce((a, b) => Path.combine(PathOperation.union, a, b));
        for (var i = 0; i < 26; i++) {
          final p = Offset(18 + (i * 23) % 64, 18 + (i * 13) % 42);
          if (!copa.contains(p)) continue;
          pinta(
            _circulo(p.dx, p.dy, 2.4),
            const Color(0xFF4CAF50),
            plano: true,
          );
        }
      case 'esparrago':
        for (final (dx, alto) in [
          (-16.0, 22.0),
          (-5.0, 12.0),
          (6.0, 16.0),
          (17.0, 26.0),
        ]) {
          final pie = Offset(50 + dx * .5, 94);
          final punta = Offset(50 + dx, alto);
          pinta(_tramo(pie, punta, 9), const Color(0xFF7CB342));
          pinta(
            _perfil(
              punta + const Offset(0, 12),
              punta,
              (t) => 5.5 * (1 - t * t),
            ),
            const Color(0xFF6D3B8C),
          );
          for (var k = 1; k <= 3; k++) {
            final p = Offset.lerp(punta, pie, k * .2)!;
            pinta(
              _hoja(p, p + Offset(dx > 0 ? 4 : -4, -6), 1.8),
              const Color(0xFF558B2F),
              plano: true,
            );
          }
        }
        pinta(
          Path()..addRect(const Rect.fromLTWH(30, 70, 40, 7)),
          const Color(0xFF8E24AA),
        );
      case 'fresera':
        pinta(
          _perfil(
            const Offset(50, 26),
            const Offset(50, 92),
            (t) => 1 + 28 * math.sin(math.pi * (.5 + .5 * math.pow(t, 1.3))),
          ),
          const Color(0xFFE11D48),
        );
        pinta(_ovalo(50, 30, 56, 16), const Color(0xFFE11D48), plano: true);
        brillo(36, 40, 10, 16, -.3);
        for (var i = 0; i < 14; i++) {
          final x = 28 + (i * 17) % 44.0;
          final y = 38 + (i * 11) % 40.0;
          if ((x - 50).abs() > 24 * (1 - (y - 26) / 70)) continue;
          pinta(_ovalo(x, y, 2.6, 4), const Color(0xFFFDE047), plano: true);
        }
        for (var i = 0; i < 6; i++) {
          pinta(
            _hoja(
              const Offset(50, 24),
              _polar(const Offset(50, 24), -2 + i * .8, 18),
              5,
            ),
            _verde,
          );
        }
        pinta(_tramo(const Offset(50, 24), const Offset(52, 10), 3.5), _tallo);
      case 'pimiento':
        pinta(
          [
            _ovalo(34, 58, 32, 64, -.1),
            _ovalo(66, 58, 32, 64, .1),
            _ovalo(50, 60, 34, 68),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          const Color(0xFFDC2626),
        );
        for (final x in [42.0, 58.0]) {
          pinta(
            _tramo(Offset(x, 34), Offset(x, 86), 1.4),
            const Color(0x66000000),
            plano: true,
          );
        }
        brillo(30, 48, 8, 22, -.1);
        pinta(_ovalo(50, 28, 30, 9), _verde);
        pinta(
          _curva(const [Offset(50, 26), Offset(50, 16), Offset(56, 10)], 6),
          _tallo,
        );
      case 'patata':
        pinta(_ovalo(50, 56, 80, 56, .2), const Color(0xFFD4A15E));
        for (final (x, y) in [
          (32.0, 48.0),
          (58.0, 40.0),
          (70.0, 62.0),
          (44.0, 68.0),
          (24.0, 62.0),
        ]) {
          pinta(_ovalo(x, y, 5, 3, .4), const Color(0xFF8A5A2B), plano: true);
        }
        for (var i = 0; i < 12; i++) {
          pinta(
            _circulo(20 + (i * 29) % 60.0, 38 + (i * 17) % 36.0, .9),
            const Color(0x668A5A2B),
            plano: true,
          );
        }
      case 'cebolla':
        pinta(
          _perfil(
            const Offset(50, 88),
            const Offset(50, 18),
            (t) =>
                30 *
                math.sin(math.pi * math.pow(t, .65)) *
                (t > .8 ? 1.2 - t / 4 : 1),
          ),
          const Color(0xFFC2733A),
          borde: const Color(0xFF8A4B1E),
        );
        // Las capas se ven como líneas que suben hacia la punta.
        for (final k in [.35, .7]) {
          canvas.drawPath(
            _perfil(
              const Offset(50, 86),
              const Offset(50, 22),
              (t) => 28 * k * math.sin(math.pi * math.pow(t, .65)),
            ),
            Paint()
              ..color = const Color(0x66FFFFFF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
        for (final dx in [-8.0, -3.0, 3.0, 8.0]) {
          pinta(
            _tramo(const Offset(50, 88), Offset(50 + dx, 96), 1.2),
            _raizClara,
            plano: true,
          );
        }
        pinta(
          _tramo(const Offset(50, 22), const Offset(54, 8), 3),
          const Color(0xFF8A4B1E),
        );
      case 'alcachofa':
        // Una cabezuela cerrada, con escamas en punta que se solapan.
        pinta(_tramo(const Offset(50, 78), const Offset(50, 96), 10), _tallo);
        pinta(_ovalo(50, 54, 62, 58), const Color(0xFF55782F));
        for (final (y, n, ancho, alto) in [
          (82.0, 3, 20.0, 26.0),
          (70.0, 4, 18.0, 28.0),
          (54.0, 3, 20.0, 30.0),
          (40.0, 2, 20.0, 28.0),
          (28.0, 1, 18.0, 22.0),
        ]) {
          for (var i = 0; i < n; i++) {
            final x = 50 + (i - (n - 1) / 2) * ancho * .95;
            pinta(
              _perfil(
                Offset(x, y),
                Offset(x, y - alto),
                (t) => ancho / 2 * math.sin(math.pi * math.pow(t, .45)),
              ),
              const Color(0xFF7BA05B),
              borde: const Color(0xFF3F5A1F),
            );
            pinta(
              _perfil(
                Offset(x, y - alto * .45),
                Offset(x, y - alto),
                (t) => ancho / 4 * math.sin(math.pi * math.pow(t, .45)),
              ),
              const Color(0x55A855F7),
              plano: true,
            );
          }
        }
      case 'guisante':
        pinta(
          _perfil(
            const Offset(8, 62),
            const Offset(92, 36),
            (t) => 18 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        );
        pinta(
          _perfil(
            const Offset(16, 60),
            const Offset(86, 38),
            (t) => 11 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE6F5C9),
        );
        for (var i = 0; i < 5; i++) {
          final p = Offset.lerp(
            const Offset(26, 57),
            const Offset(78, 41),
            i / 4,
          )!;
          pinta(
            _circulo(p.dx, p.dy, 7),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
          );
        }
        pinta(_tramo(const Offset(92, 36), const Offset(96, 26), 2.5), _tallo);
      case 'boniato':
        pinta(
          _perfil(
            const Offset(10, 64),
            const Offset(90, 38),
            (t) => 3 + 22 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFB4235A),
        );
        brillo(42, 46, 26, 6, -.3);
        for (final (a, b) in [
          (const Offset(90, 38), const Offset(98, 30)),
          (const Offset(10, 64), const Offset(2, 70)),
          (const Offset(56, 70), const Offset(60, 80)),
        ]) {
          pinta(_tramo(a, b, 1.4), _raizClara, plano: true);
        }
      case 'trigo':
        // Una hogaza de pan con sus cortes.
        pinta(
          Path.combine(
            PathOperation.intersect,
            _ovalo(50, 60, 88, 56),
            Path()..addRect(const Rect.fromLTWH(0, 0, 100, 78)),
          ),
          const Color(0xFFC7843A),
        );
        for (final x in [30.0, 48.0, 66.0]) {
          pinta(
            _hoja(Offset(x - 7, 58), Offset(x + 9, 44), 3.5),
            const Color(0xFFF2CF8B),
          );
        }
      case 'olivo':
        // Una botella de aceite con una aceituna en la etiqueta.
        final botella = Path.combine(
          PathOperation.union,
          _redondeado(const Rect.fromLTWH(30, 34, 40, 60), 8),
          Path()..addRect(const Rect.fromLTWH(42, 14, 16, 24)),
        );
        pinta(botella, const Color(0xFFB5B82A), borde: const Color(0xFF5F6114));
        pinta(
          Path()..addRect(const Rect.fromLTWH(40, 6, 20, 10)),
          const Color(0xFF6B4423),
        );
        pinta(
          _redondeado(const Rect.fromLTWH(34, 54, 32, 26), 4),
          const Color(0xFFFFFBEB),
        );
        pinta(_ovalo(50, 67, 10, 13, .3), const Color(0xFF4C1D57));
        pinta(_hoja(const Offset(53, 61), const Offset(62, 56), 3), _verde);
        brillo(36, 46, 4, 14);
      case 'remolacha':
        // Un cuenco de azúcar con dos terrones al lado.
        pinta(
          _ovalo(46, 52, 70, 26),
          Colors.white,
          borde: const Color(0xFFB8B2A7),
        );
        for (var i = 0; i < 10; i++) {
          pinta(
            _circulo(24 + (i * 9) % 44.0, 46 + (i * 5) % 10.0, 1.2),
            const Color(0xFFD6D3D1),
            plano: true,
          );
        }
        pinta(
          Path()
            ..moveTo(10, 56)
            ..quadraticBezierTo(46, 104, 82, 56)
            ..close(),
          const Color(0xFF60A5FA),
        );
        for (final (x, y) in [(76.0, 78.0), (88.0, 86.0)]) {
          pinta(
            Path()..addRect(
              Rect.fromCenter(center: Offset(x, y), width: 13, height: 13),
            ),
            Colors.white,
            borde: const Color(0xFFB8B2A7),
          );
        }
      case 'roble':
        // Una mesa de madera.
        pinta(
          _poligono(const [
            Offset(20, 38),
            Offset(80, 38),
            Offset(94, 54),
            Offset(6, 54),
          ]),
          const Color(0xFFB07A45),
        );
        pinta(Path()..addRect(const Rect.fromLTWH(6, 54, 88, 7)), _madera);
        for (final (x, y, alto) in [
          (10.0, 61.0, 32.0),
          (84.0, 61.0, 32.0),
          (22.0, 50.0, 30.0),
          (72.0, 50.0, 30.0),
        ]) {
          pinta(Path()..addRect(Rect.fromLTWH(x, y, 6, alto)), _madera);
        }
        for (final y in [43.0, 48.0]) {
          pinta(
            _tramo(Offset(24, y), Offset(76, y), .9),
            const Color(0x66000000),
            plano: true,
          );
        }
      case 'algodonero':
        // Una camiseta de algodón.
        pinta(
          _poligono(const [
            Offset(36, 16),
            Offset(44, 22),
            Offset(56, 22),
            Offset(64, 16),
            Offset(92, 30),
            Offset(84, 46),
            Offset(74, 42),
            Offset(74, 92),
            Offset(26, 92),
            Offset(26, 42),
            Offset(16, 46),
            Offset(8, 30),
          ]),
          const Color(0xFF7DD3FC),
          borde: const Color(0xFF0369A1),
        );
        pinta(
          Path()
            ..moveTo(40, 18)
            ..quadraticBezierTo(50, 32, 60, 18),
          const Color(0xFF38BDF8),
          plano: true,
        );
        // Una bolita de algodón en el pecho.
        pinta(
          [
            for (final (dx, dy) in [
              (0.0, 0.0),
              (-5.0, 2.0),
              (5.0, 2.0),
              (0.0, -4.0),
            ])
              _circulo(50 + dx, 56 + dy, 5),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          Colors.white,
          borde: const Color(0xFF8C857B),
        );
      case 'menta':
        // Una taza humeante con una hoja de menta.
        pinta(_ovalo(46, 88, 76, 12), const Color(0xFFF5F5F4));
        pinta(
          Path()
            ..moveTo(18, 46)
            ..lineTo(74, 46)
            ..quadraticBezierTo(72, 86, 46, 86)
            ..quadraticBezierTo(20, 86, 18, 46)
            ..close(),
          const Color(0xFFF5F5F4),
          borde: const Color(0xFF78716C),
        );
        pinta(
          Path.combine(
            PathOperation.difference,
            _circulo(78, 60, 11),
            _circulo(78, 60, 6),
          ),
          const Color(0xFFF5F5F4),
          borde: const Color(0xFF78716C),
        );
        pinta(_ovalo(46, 47, 54, 8), const Color(0xFF84A33A));
        for (final x in [34.0, 50.0, 64.0]) {
          pinta(
            _curva([
              Offset(x, 40),
              Offset(x - 4, 32),
              Offset(x + 2, 24),
              Offset(x - 2, 14),
            ], 2.4),
            const Color(0x99A8A29E),
            plano: true,
          );
        }
        pinta(
          _hojaRizada(const Offset(40, 66), const Offset(58, 58), 7, ondas: 6),
          const Color(0xFF2FAE5A),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorAlimentoHuerto old) => old.planta != planta;
}
