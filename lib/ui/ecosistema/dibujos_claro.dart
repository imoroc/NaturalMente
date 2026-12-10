part of '../ecosistema.dart';

// --- Dibujos del claro ---

/// Dibuja un ser vivo del claro según el catálogo: `animal:<id>` usa las
/// ilustraciones de animales, `juego:<id>` las de los juegos y `claro:<id>`
/// las pequeñas de este juego.
class _DibujoSer extends StatelessWidget {
  const _DibujoSer({
    required this.dibujo,
    required this.tamano,
    this.luz = true,
    this.agua = true,
  });

  final String dibujo;
  final double tamano;

  /// Solo para la hierba: sin luz sale pálida y sin agua, bajita.
  final bool luz;
  final bool agua;

  @override
  Widget build(BuildContext context) {
    final (tipo, id) = switch (dibujo.split(':')) {
      [final t, final i] => (t, i),
      _ => ('claro', dibujo),
    };
    final (grupoArte, idArte) = switch (id) {
      'bellotas' => ('retos', 'encina-dehesa'),
      'piedra' => ('vivo', 'vivo-piedra'),
      'hierba' when !luz => ('claro', 'hierba-seca'),
      'hierba' when !agua => ('claro', 'hierba-baja'),
      'hierba' => ('plantas', 'hierba'),
      _ => ('claro', id),
    };
    return switch (tipo) {
      'animal' => DibujoAnimalDetallado(
        id: id,
        ancho: tamano,
        alto: tamano,
        sinFondo: true,
      ),
      'juego' => DibujoNuevoJuego(id: id, tamano: tamano),
      _ => SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: grupoArte,
          id: idArte,
          respaldo: CustomPaint(
            painter: _PintorDibujoClaro(id, luz: luz, agua: agua),
          ),
        ),
      ),
    };
  }
}

/// Dibujos de la tarjeta de cada nivel: lo que se hace en él.
List<Widget> _muestrasNivel(String nivelId) => switch (nivelId) {
  // Dar a cada ser vivo lo que necesita.
  'facil' => [
    dibujoSerClaro('animal:conejo', 38),
    dibujoSerClaro('lluvia', 38),
  ],
  // La red: quién se come a quién y los hongos que descomponen.
  'medio' => [dibujoSerClaro('animal:zorro', 38), dibujoSerClaro('setas', 38)],
  // Los sucesos que cambian el equilibrio.
  'dificil' => [
    const _IconoSuceso(id: 'sequia', tamano: 38),
    const _IconoSuceso(id: 'invasora', tamano: 38),
  ],
  _ => const [],
};

/// Un ser vivo o un recurso para una miniatura del claro.
Widget dibujoSerClaro(String dibujo, double tamano) =>
    _DibujoSer(dibujo: dibujo, tamano: tamano);

/// Un recurso de la bandeja, con el mismo trazo que el claro.
class _DibujoRecurso extends StatelessWidget {
  const _DibujoRecurso({required this.id, required this.tamano});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => switch (id) {
    'conejo' => DibujoAnimalDetallado(
      id: 'conejo',
      ancho: tamano,
      alto: tamano,
      sinFondo: true,
    ),
    _ => _DibujoSer(dibujo: id, tamano: tamano),
  };
}

/// El dibujo de cada suceso: lo que pasa, con los animales del claro y una
/// señal (más, menos, enfermo, invasor).
class _IconoSuceso extends StatelessWidget {
  const _IconoSuceso({required this.id, required this.tamano});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    Widget animal(String dibujo, double t) =>
        _DibujoSer(dibujo: dibujo, tamano: t);
    Widget insignia(IconData icono, Color color) => Container(
      width: tamano * .46,
      height: tamano * .46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: tamano * .04),
      ),
      child: Icon(icono, size: tamano * .3, color: Colors.white),
    );
    Widget conInsignia(Widget fondo, Widget marca) => SizedBox.square(
      dimension: tamano,
      child: Stack(
        children: [
          Positioned.fill(child: fondo),
          Positioned(right: 0, bottom: 0, child: marca),
        ],
      ),
    );
    final respaldo = switch (id) {
      'enfermedad' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: animal('animal:conejo', tamano * .82),
        ),
        insignia(Icons.thermostat_rounded, const Color(0xFFDC2626)),
      ),
      'mas-zorros' => conInsignia(
        Stack(
          children: [
            Positioned(
              left: 0,
              top: tamano * .12,
              child: animal('animal:zorro', tamano * .62),
            ),
            Positioned(
              right: tamano * .04,
              top: 0,
              child: animal('animal:zorro', tamano * .62),
            ),
          ],
        ),
        insignia(Icons.add_rounded, const Color(0xFF16A34A)),
      ),
      'sin-zorros' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: Opacity(
            opacity: .4,
            child: animal('animal:zorro', tamano * .82),
          ),
        ),
        insignia(Icons.logout_rounded, const Color(0xFF57534E)),
      ),
      'invasora' => conInsignia(
        Align(
          alignment: Alignment.topLeft,
          child: animal('claro:vison', tamano * .86),
        ),
        insignia(Icons.priority_high_rounded, const Color(0xFFD97706)),
      ),
      _ => SizedBox.square(
        dimension: tamano,
        child: CustomPaint(painter: _PintorDibujoClaro('suceso-$id')),
      ),
    };
    return switch (id) {
      'sequia' || 'enfermedad' || 'invasora' => SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: 'claro',
          id: 'suceso-$id',
          respaldo: respaldo,
        ),
      ),
      _ => respaldo,
    };
  }
}

const _trazoClaro = Color(0xFF4A2E1A);

/// Los dibujos pequeños del claro: hierba, bellotas, hojas, los recursos y
/// los sucesos. Contorno marrón como el resto de ilustraciones.
class _PintorDibujoClaro extends CustomPainter {
  const _PintorDibujoClaro(this.id, {this.luz = true, this.agua = true});

  final String id;
  final bool luz;
  final bool agua;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final trazo = Paint()
      ..color = _trazoClaro
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, w * .035)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void relleno(Path camino, Color color) {
      canvas.drawPath(camino, Paint()..color = color);
      canvas.drawPath(camino, trazo);
    }

    switch (id) {
      case 'hierba':
        _hierba(canvas, size, trazo);
      case 'bellotas':
        for (final (x, y, giro) in const [(.38, .58, -.35), (.64, .6, .3)]) {
          canvas.save();
          canvas.translate(w * x, h * y);
          canvas.rotate(giro);
          relleno(
            Path()..addOval(
              Rect.fromCenter(
                center: Offset(0, h * .06),
                width: w * .26,
                height: h * .34,
              ),
            ),
            const Color(0xFFB45309),
          );
          relleno(
            Path()..addArc(
              Rect.fromCenter(
                center: Offset(0, -h * .06),
                width: w * .3,
                height: h * .2,
              ),
              math.pi,
              math.pi,
            ),
            const Color(0xFF78716C),
          );
          canvas.drawLine(
            Offset(0, -h * .16),
            Offset(w * .02, -h * .22),
            trazo,
          );
          canvas.restore();
        }
        // Una hoja de encina, dentada.
        final hoja = Path()
          ..moveTo(w * .5, h * .18)
          ..quadraticBezierTo(w * .74, h * .14, w * .82, h * .3)
          ..quadraticBezierTo(w * .66, h * .34, w * .5, h * .18)
          ..close();
        relleno(hoja, const Color(0xFF4D7C0F));
      case 'setas':
        // Dos setas sobre la hojarasca: hongos que descomponen restos.
        for (final (x, alto, ancho) in const [
          (.36, .5, .34),
          (.66, .36, .26),
        ]) {
          relleno(
            Path()..addRect(
              Rect.fromLTWH(w * (x - .05), h * (.9 - alto), w * .1, h * alto),
            ),
            const Color(0xFFF5F0E6),
          );
          relleno(
            Path()..addArc(
              Rect.fromCenter(
                center: Offset(w * x, h * (.92 - alto)),
                width: w * ancho,
                height: h * ancho * .9,
              ),
              math.pi,
              math.pi,
            ),
            const Color(0xFFB45309),
          );
        }
        canvas.drawLine(Offset(w * .1, h * .9), Offset(w * .9, h * .9), trazo);
      case 'hojas':
        for (final (x, y, giro, color) in const [
          (.3, .66, -.5, Color(0xFFD97706)),
          (.66, .7, .6, Color(0xFFB45309)),
          (.48, .5, .1, Color(0xFFCA8A04)),
        ]) {
          canvas.save();
          canvas.translate(w * x, h * y);
          canvas.rotate(giro);
          final hoja = Path()
            ..moveTo(-w * .22, 0)
            ..quadraticBezierTo(0, -h * .18, w * .22, 0)
            ..quadraticBezierTo(0, h * .18, -w * .22, 0)
            ..close();
          relleno(hoja, color);
          canvas.drawLine(Offset(-w * .2, 0), Offset(w * .2, 0), trazo);
          canvas.restore();
        }
      case 'sol':
        final centro = Offset(w * .5, h * .5);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            centro + Offset(math.cos(a), math.sin(a)) * w * .3,
            centro + Offset(math.cos(a), math.sin(a)) * w * .44,
            trazo..color = const Color(0xFFF59E0B),
          );
        }
        trazo.color = _trazoClaro;
        relleno(
          Path()..addOval(Rect.fromCircle(center: centro, radius: w * .24)),
          const Color(0xFFFACC15),
        );
      case 'lluvia':
        final nube = Path()
          ..addOval(Rect.fromLTWH(w * .12, h * .22, w * .36, h * .3))
          ..addOval(Rect.fromLTWH(w * .32, h * .12, w * .38, h * .36))
          ..addOval(Rect.fromLTWH(w * .54, h * .24, w * .32, h * .28));
        relleno(nube, const Color(0xFFE2E8F0));
        final gota = Paint()
          ..color = const Color(0xFF0EA5E9)
          ..strokeWidth = math.max(2, w * .05)
          ..strokeCap = StrokeCap.round;
        for (final x in const [.28, .48, .68]) {
          canvas.drawLine(
            Offset(w * x, h * .62),
            Offset(w * (x - .04), h * .8),
            gota,
          );
        }
      case 'charca':
        relleno(
          Path()..addOval(Rect.fromLTWH(w * .08, h * .42, w * .84, h * .4)),
          const Color(0xFF38BDF8),
        );
        canvas.drawArc(
          Rect.fromLTWH(w * .3, h * .52, w * .3, h * .14),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        for (final x in const [.18, .26]) {
          canvas.drawLine(
            Offset(w * x, h * .5),
            Offset(w * x, h * .2),
            trazo..color = const Color(0xFF4D7C0F),
          );
        }
        trazo.color = _trazoClaro;
      case 'madriguera':
        relleno(
          Path()
            ..moveTo(w * .08, h * .82)
            ..quadraticBezierTo(w * .5, h * .02, w * .92, h * .82)
            ..close(),
          const Color(0xFFA1887F),
        );
        relleno(
          Path()
            ..moveTo(w * .3, h * .82)
            ..quadraticBezierTo(w * .5, h * .38, w * .7, h * .82)
            ..close(),
          const Color(0xFF3E2723),
        );
      case 'piedra':
        relleno(
          Path()
            ..moveTo(w * .14, h * .78)
            ..quadraticBezierTo(w * .18, h * .36, w * .5, h * .32)
            ..quadraticBezierTo(w * .86, h * .34, w * .88, h * .78)
            ..close(),
          const Color(0xFFA8A29E),
        );
      case 'patatas':
        relleno(
          Path()
            ..moveTo(w * .24, h * .16)
            ..lineTo(w * .76, h * .16)
            ..lineTo(w * .82, h * .86)
            ..lineTo(w * .18, h * .86)
            ..close(),
          const Color(0xFFEF4444),
        );
        relleno(
          Path()..addOval(Rect.fromLTWH(w * .36, h * .4, w * .28, h * .2)),
          const Color(0xFFFDE68A),
        );
      case 'suceso-sequia':
        final rayo = Paint()
          ..color = const Color(0xFFF97316)
          ..strokeWidth = math.max(1.6, w * .05)
          ..strokeCap = StrokeCap.round;
        final sol = Offset(w * .66, h * .3);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final u = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(sol + u * w * .2, sol + u * w * .28, rayo);
        }
        relleno(
          Path()..addOval(Rect.fromCircle(center: sol, radius: w * .15)),
          const Color(0xFFFB923C),
        );
        relleno(
          Path()..addRect(Rect.fromLTWH(w * .04, h * .7, w * .92, h * .24)),
          const Color(0xFFD6B57A),
        );
        for (final x in const [.2, .48, .76]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * x, h * .72)
              ..lineTo(w * (x + .05), h * .8)
              ..lineTo(w * (x + .02), h * .9),
            trazo,
          );
        }
        // Una planta mustia, con las hojas caídas.
        final tallo = Paint()
          ..color = const Color(0xFFA16207)
          ..strokeWidth = math.max(1.6, w * .05)
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawPath(
          Path()
            ..moveTo(w * .24, h * .7)
            ..quadraticBezierTo(w * .26, h * .44, w * .4, h * .48),
          tallo,
        );
        for (final (x, y) in const [(.2, .56), (.3, .62)]) {
          canvas.drawLine(
            Offset(w * (x + .04), h * (y - .04)),
            Offset(w * x, h * (y + .06)),
            tallo,
          );
        }
      case 'vison':
        // Provisional: un visón oscuro, alargado, de patas cortas y cola
        // larga.
        const pelo = Color(0xFF3F2A1E);
        relleno(
          Path()
            ..moveTo(w * .9, h * .62)
            ..quadraticBezierTo(w * .98, h * .4, w * .86, h * .3)
            ..quadraticBezierTo(w * .9, h * .48, w * .78, h * .6)
            ..close(),
          pelo,
        );
        relleno(
          Path()..addRRect(
            RRect.fromLTRBR(
              w * .2,
              h * .46,
              w * .82,
              h * .7,
              Radius.circular(h * .12),
            ),
          ),
          pelo,
        );
        for (final x in const [.26, .4, .64, .76]) {
          relleno(
            Path()..addRRect(
              RRect.fromLTRBR(
                w * x,
                h * .64,
                w * (x + .07),
                h * .8,
                Radius.circular(w * .03),
              ),
            ),
            pelo,
          );
        }
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .2, h * .48), radius: w * .13),
          ),
          pelo,
        );
        relleno(
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * .15, h * .36), radius: w * .045),
          ),
          pelo,
        );
        // La mancha blanca de la barbilla.
        relleno(
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(w * .12, h * .56),
              width: w * .1,
              height: h * .06,
            ),
          ),
          Colors.white,
        );
        canvas.drawCircle(
          Offset(w * .15, h * .46),
          w * .022,
          Paint()..color = Colors.white,
        );
    }
  }

  void _hierba(Canvas canvas, Size size, Paint trazo) {
    final w = size.width, h = size.height;
    // Sin luz, amarillenta; sin agua, bajita.
    final claro = luz ? const Color(0xFF4ADE80) : const Color(0xFFE5DE9A);
    final oscuro = luz ? const Color(0xFF16A34A) : const Color(0xFFB8AE62);
    final altura = agua ? .62 : .32;
    for (var i = 0; i < 11; i++) {
      final x = w * (.12 + i * .072);
      final alto = h * altura * (.75 + (i * 37 % 10) / 30);
      final lado = i.isEven ? 1 : -1;
      final hoja = Path()
        ..moveTo(x - w * .03, h * .9)
        ..quadraticBezierTo(
          x + lado * w * .06,
          h * .9 - alto * .55,
          x + lado * w * .05,
          h * .9 - alto,
        )
        ..quadraticBezierTo(
          x + w * .01,
          h * .9 - alto * .45,
          x + w * .03,
          h * .9,
        )
        ..close();
      canvas.drawPath(hoja, Paint()..color = i % 3 == 0 ? oscuro : claro);
    }
    canvas.drawLine(Offset(w * .08, h * .9), Offset(w * .92, h * .9), trazo);
    if (luz && agua) {
      // Con todo lo que necesita, florece.
      for (final (x, y) in const [(.3, .42), (.66, .36)]) {
        canvas.drawCircle(
          Offset(w * x, h * y),
          w * .05,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(w * x, h * y),
          w * .022,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDibujoClaro old) =>
      old.id != id || old.luz != luz || old.agua != agua;
}

/// Bocadillo con lo que dice el ser vivo que espera.
class _Bocadillo extends StatelessWidget {
  const _Bocadillo({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 150),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: context.coloresNaturales.superficie(Colors.white),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(14),
        topRight: Radius.circular(14),
        bottomRight: Radius.circular(14),
        bottomLeft: Radius.circular(3),
      ),
      border: Border.all(
        color: context.coloresNaturales.borde(const Color(0xFFEA580C)),
        width: 2,
      ),
      boxShadow: const [
        BoxShadow(color: Color(0x33000000), offset: Offset(0, 2)),
      ],
    ),
    child: Texto(
      texto,
      key: const Key('eco-bocadillo'),
      style: TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 12,
        color: context.coloresNaturales.contenido(const Color(0xFF9A3412)),
      ),
    ),
  );
}

/// El fondo del claro: cielo, lomas, pradera y lo que se le ha dado.
class _PintorClaro extends CustomPainter {
  const _PintorClaro({
    this.sol = false,
    this.lluvia = false,
    this.charca = false,
    this.madriguera = false,
  });

  final bool sol, lluvia, charca, madriguera;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sol
              ? const [Color(0xFF8FD3FF), Color(0xFFE6F6FF)]
              : const [Color(0xFFB8C4CF), Color(0xFFDDE3E8)],
        ).createShader(rect),
    );
    if (sol) {
      final centro = Offset(w * .88, h * .14);
      canvas.drawCircle(
        centro,
        h * .12,
        Paint()..color = const Color(0x44FDE047),
      );
      canvas.drawCircle(
        centro,
        h * .075,
        Paint()..color = const Color(0xFFFACC15),
      );
    }
    if (lluvia) {
      final nube = Paint()..color = const Color(0xFFF1F5F9);
      for (final (x, r) in const [(.3, .065), (.37, .085), (.45, .065)]) {
        canvas.drawCircle(Offset(w * x, h * .13), h * r, nube);
      }
      final gota = Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 6; i++) {
        final x = w * (.29 + i * .035);
        canvas.drawLine(
          Offset(x, h * (.24 + (i % 2) * .04)),
          Offset(x - w * .01, h * (.3 + (i % 2) * .04)),
          gota,
        );
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .48)
        ..quadraticBezierTo(w * .3, h * .34, w * .6, h * .46)
        ..quadraticBezierTo(w * .8, h * .38, w, h * .44)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF86B96A),
    );
    for (final (x, y) in const [(.05, .42), (.6, .41), (.96, .4)]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(w * x, h * (y + .07)),
          width: w * .015,
          height: h * .1,
        ),
        Paint()..color = const Color(0xFF795548),
      );
      canvas.drawCircle(
        Offset(w * x, h * y),
        h * .06,
        Paint()..color = const Color(0xFF3F7F3A),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, h * .56, w, h * .44),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB5DC8E), Color(0xFF9CCB72)],
        ).createShader(Rect.fromLTWH(0, h * .56, w, h * .44)),
    );
    // Florecillas de la pradera.
    for (final (x, y) in const [(.12, .66), (.42, .62), (.74, .7), (.9, .64)]) {
      canvas.drawCircle(
        Offset(w * x, h * y),
        2.5,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
    if (charca) {
      final charcaRect = Rect.fromCenter(
        center: Offset(w * .64, h * .9),
        width: w * .26,
        height: h * .1,
      );
      canvas.drawOval(charcaRect, Paint()..color = const Color(0xFF38BDF8));
      canvas.drawOval(
        charcaRect,
        Paint()
          ..color = _trazoClaro
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (madriguera) {
      final boca = Rect.fromCenter(
        center: Offset(w * .94, h * .78),
        width: w * .12,
        height: h * .12,
      );
      canvas.drawArc(
        boca.inflate(7),
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFFA1887F),
      );
      canvas.drawArc(
        boca,
        math.pi,
        math.pi,
        true,
        Paint()..color = const Color(0xFF3E2723),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorClaro old) =>
      old.sol != sol ||
      old.lluvia != lluvia ||
      old.charca != charca ||
      old.madriguera != madriguera;
}
