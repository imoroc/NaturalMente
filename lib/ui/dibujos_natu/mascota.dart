part of '../dibujos_natu.dart';

/// Pintor vectorial artesanal de la mascota Natu:
/// Tortuga exploradora de cuerpo entero con caparazón vivo de musgo, brotes verdes,
/// florecitas silvestres y pañuelo naranja de explorador.
///
/// Soporta 5 poses de cuerpo completo según [gesto]:
/// - `'hola'` (por defecto): Pose de saludo de pie con una mano levantada saludando.
/// - `'feliz'` / `'racha'`: Pose de celebración saltando en el aire con destellos.
/// - `'pensando'`: Pose de investigación agachada observando un brote con lupa.
/// - `'estudio'`: Pose de lectura sentada con su libro abierto de Ciencias Naturales.
/// - `'pista'`: Pose de motivación señalando con entusiasmo («¡Tú puedes!»).
class PintorMascotaNatu extends CustomPainter {
  const PintorMascotaNatu({
    required this.gesto,
    this.colorPanuelo,
    this.sinCaparazon = false,
    this.disfraz,
  });

  final String gesto;

  /// Color del pañuelo de la Natu de cada perfil. Sin él, el naranja original.
  final Color? colorPanuelo;

  /// Con un disfraz puesto no se ve el caparazón.
  final bool sinCaparazon;

  /// Disfraz puesto (sin el prefijo `disfraz_`). En la pose del libro se pinta
  /// aquí, debajo del libro; en las demás poses va encima de Natu.
  final String? disfraz;

  Color get _panuelo => colorPanuelo ?? _cPanuelo;
  // El naranja de siempre conserva su sombra original.
  Color get _panueloSombra => colorPanuelo == null || colorPanuelo == _cPanuelo
      ? _cPanueloSombra
      : Color.lerp(colorPanuelo, const Color(0xFF000000), 0.18)!;

  static const Color _cTrazo = Color(0xFF3B2314);
  static const Color _cPiel = Color(0xFFA8D152);
  static const Color _cPielLuz = Color(0xFFB8DE64);
  static const Color _cPielSombra = Color(0xFF8EB83B);
  static const Color _cMejilla = Color(0xFF7FA935);
  static const Color _cPlastron = Color(0xFFDCF097);
  static const Color _cPlastronLinea = Color(0xFF98C14B);
  static const Color _cBordeCaparazon = Color(0xFF78923D);
  static const Color _cMusgo = Color(0xFF5B852A);
  static const Color _cMusgoClaro = Color(0xFF74A137);
  static const Color _cMusgoOscuro = Color(0xFF395A14);
  static const Color _cPanuelo = Color(0xFFF38333);
  static const Color _cPanueloSombra = Color(0xFFD96518);
  static const Color _cFlor = Color(0xFFF79646);
  static const Color _cBoca = Color(0xFF542116);
  static const Color _cLengua = Color(0xFFF07167);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pTrazo = Paint()
      ..color = _cTrazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.030
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pTrazoFino = Paint()
      ..color = _cTrazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 1. Fondo cálido pergamino crema (#FDF6E2) con halo luminoso suave
    final coloresFondo = switch (gesto) {
      'racha' || 'feliz' => const [Color(0xFFFFFBEB), Color(0xFFFDF3C7)],
      'pensando' => const [Color(0xFFFEFCE8), Color(0xFFFDF6E2)],
      'estudio' => const [Color(0xFFFEFDF6), Color(0xFFF5EBD0)],
      'pista' => const [Color(0xFFFFF7ED), Color(0xFFFDE8C8)],
      _ => const [Color(0xFFFEFBF0), Color(0xFFFDF6E2)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.1),
          radius: 0.92,
          colors: coloresFondo,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    switch (gesto) {
      case 'feliz':
      case 'racha':
        _pintarPoseCelebracion(canvas, w, h, pTrazo, pTrazoFino);
      case 'pensando':
        _pintarPoseInvestigacion(canvas, w, h, pTrazo, pTrazoFino);
      case 'estudio':
        _pintarPoseEstudio(canvas, w, h, pTrazo, pTrazoFino);
      case 'pista':
        _pintarPoseMotivacion(canvas, w, h, pTrazo, pTrazoFino);
      default:
        _pintarPoseSaludo(canvas, w, h, pTrazo, pTrazoFino);
    }
  }

  // ===========================================================================
  // POSE 1: SALUDO ('hola') — De pie en 3/4 saludando con una mano levantada
  // ===========================================================================
  void _pintarPoseSaludo(
    Canvas canvas,
    double w,
    double h,
    Paint pTrazo,
    Paint pTrazoFino,
  ) {
    // Sombra suave en el suelo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.48, h * 0.90),
        width: w * 0.56,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFFE3D5B8),
    );

    // Caparazón vivo de musgo en la espalda (izquierda-centro)
    _pintarCaparazonMusgo(
      canvas,
      w,
      h,
      centro: Offset(w * 0.34, h * 0.56),
      ancho: w * 0.46,
      alto: h * 0.42,
      rotacion: -0.18,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Colita verde asomando abajo a la izquierda
    final cola = Path()
      ..moveTo(w * 0.22, h * 0.74)
      ..quadraticBezierTo(w * 0.11, h * 0.77, w * 0.13, h * 0.70)
      ..quadraticBezierTo(w * 0.18, h * 0.68, w * 0.24, h * 0.70)
      ..close();
    canvas.drawPath(cola, Paint()..color = _cPielSombra);
    canvas.drawPath(cola, pTrazo);

    // Patita trasera / izquierda y patita derecha plantadas en el suelo
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.41, h * 0.81),
        width: w * 0.14,
        height: h * 0.18,
      ),
      pTrazo,
      pTrazoFino,
    );
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.60, h * 0.81),
        width: w * 0.14,
        height: h * 0.18,
      ),
      pTrazo,
      pTrazoFino,
    );

    // Brazo derecho (izquierda del espectador) relajado hacia abajo
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.37, h * 0.54),
      mano: Offset(w * 0.29, h * 0.68),
      ctrl: Offset(w * 0.27, h * 0.58),
      grosor: w * 0.10,
      pTrazo: pTrazo,
    );

    // Brazo izquierdo (derecha del espectador) levantado saludando alegremente
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.66, h * 0.53),
      mano: Offset(w * 0.84, h * 0.41),
      ctrl: Offset(w * 0.79, h * 0.53),
      grosor: w * 0.10,
      pTrazo: pTrazo,
    );
    // Líneas de movimiento de saludo junto a la mano
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.87, h * 0.38),
        width: w * 0.12,
        height: h * 0.12,
      ),
      -math.pi * 0.45,
      math.pi * 0.55,
      false,
      pTrazoFino,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.89, h * 0.37),
        width: w * 0.17,
        height: h * 0.17,
      ),
      -math.pi * 0.40,
      math.pi * 0.50,
      false,
      pTrazoFino,
    );

    // Torso y plastrón (barriguita crema-lima cuadriculada)
    _pintarTorsoPlastron(
      canvas,
      centro: Offset(w * 0.52, h * 0.64),
      ancho: w * 0.34,
      alto: h * 0.30,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Pañuelo naranja de explorador al cuello
    _pintarPanueloExplorador(
      canvas,
      cuello: Offset(w * 0.55, h * 0.50),
      ancho: w * 0.34,
      alto: h * 0.16,
      pTrazo: pTrazo,
    );

    // Cabeza carismática de tortuga con brote superior
    _pintarCabezaTortuga(
      canvas,
      w,
      h,
      centro: Offset(w * 0.56, h * 0.30),
      ancho: w * 0.40,
      alto: h * 0.31,
      centroOjos: Offset(w * 0.57, h * 0.275),
      modoOjos: 'abiertos',
      modoBoca: 'risa',
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );
  }

  // ===========================================================================
  // POSE 2: CELEBRACIÓN ('feliz' / 'racha') — Saltando en el aire con destellos
  // ===========================================================================
  void _pintarPoseCelebracion(
    Canvas canvas,
    double w,
    double h,
    Paint pTrazo,
    Paint pTrazoFino,
  ) {
    // Sombra más pequeña abajo porque Natu está saltando en el aire
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.92),
        width: w * 0.38,
        height: h * 0.065,
      ),
      Paint()..color = const Color(0xFFE3D5B8),
    );

    // Destellos y estrellas doradas de celebración alrededor
    _pintarDestello4Puntas(
      canvas,
      Offset(w * 0.16, h * 0.22),
      w * 0.065,
      pTrazoFino,
    );
    _pintarDestello4Puntas(
      canvas,
      Offset(w * 0.86, h * 0.20),
      w * 0.060,
      pTrazoFino,
    );
    _pintarDestello4Puntas(
      canvas,
      Offset(w * 0.84, h * 0.66),
      w * 0.050,
      pTrazoFino,
    );
    _pintarDestello4Puntas(
      canvas,
      Offset(w * 0.15, h * 0.72),
      w * 0.045,
      pTrazoFino,
    );

    // Caparazón vivo detrás del salto
    _pintarCaparazonMusgo(
      canvas,
      w,
      h,
      centro: Offset(w * 0.36, h * 0.53),
      ancho: w * 0.44,
      alto: h * 0.40,
      rotacion: -0.22,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Patitas en el aire (una estirada y otra flexionada de alegría)
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.39, h * 0.78),
        width: w * 0.13,
        height: h * 0.16,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: 0.25,
    );
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.65, h * 0.73),
        width: w * 0.13,
        height: h * 0.16,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: -0.45,
    );

    // Ambos brazos levantados en V celebrando
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.38, h * 0.50),
      mano: Offset(w * 0.22, h * 0.35),
      ctrl: Offset(w * 0.25, h * 0.47),
      grosor: w * 0.095,
      pTrazo: pTrazo,
    );
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.65, h * 0.49),
      mano: Offset(w * 0.84, h * 0.34),
      ctrl: Offset(w * 0.78, h * 0.46),
      grosor: w * 0.095,
      pTrazo: pTrazo,
    );

    // Torso y plastrón en el salto
    _pintarTorsoPlastron(
      canvas,
      centro: Offset(w * 0.52, h * 0.60),
      ancho: w * 0.33,
      alto: h * 0.28,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Pañuelo naranja al vuelo
    _pintarPanueloExplorador(
      canvas,
      cuello: Offset(w * 0.54, h * 0.47),
      ancho: w * 0.34,
      alto: h * 0.15,
      pTrazo: pTrazo,
    );

    // Cabeza riendo con ojos cerrados en arco feliz (^ ^)
    _pintarCabezaTortuga(
      canvas,
      w,
      h,
      centro: Offset(w * 0.54, h * 0.28),
      ancho: w * 0.40,
      alto: h * 0.30,
      centroOjos: Offset(w * 0.55, h * 0.255),
      modoOjos: 'feliz_cerrados',
      modoBoca: 'risa_grande',
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );
  }

  // ===========================================================================
  // POSE 3: INVESTIGACIÓN ('pensando') — Agachada con lupa observando un brote
  // ===========================================================================
  void _pintarPoseInvestigacion(
    Canvas canvas,
    double w,
    double h,
    Paint pTrazo,
    Paint pTrazoFino,
  ) {
    // Sombra amplia en el suelo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.48, h * 0.88),
        width: w * 0.72,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFFE3D5B8),
    );

    // Cuerpo horizontal inclinado hacia delante y plastrón inferior
    final cuerpoPath = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.38, h * 0.67),
        width: w * 0.42,
        height: h * 0.20,
      ),
      Radius.circular(w * 0.10),
    );
    // Con disfraz, el cuerpo lo pone el disfraz (inclinado).
    if (disfraz == null) {
      canvas.drawRRect(cuerpoPath, Paint()..color = _cPlastron);
      canvas.drawRRect(cuerpoPath, pTrazo);
    }

    // Caparazón vivo arqueado arriba a la izquierda con brotes y flor
    _pintarCaparazonMusgo(
      canvas,
      w,
      h,
      centro: Offset(w * 0.34, h * 0.48),
      ancho: w * 0.48,
      alto: h * 0.36,
      rotacion: 0.12,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Patitas apoyadas en el suelo
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.24, h * 0.78),
        width: w * 0.13,
        height: h * 0.16,
      ),
      pTrazo,
      pTrazoFino,
    );
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.46, h * 0.79),
        width: w * 0.13,
        height: h * 0.16,
      ),
      pTrazo,
      pTrazoFino,
    );

    // Con disfraz: cuerpo, perneras y torso del disfraz van debajo de la
    // cabeza (así el cuerpo nunca tapa la cara).
    final disfrazPuesto = disfraz;
    if (disfrazPuesto != null) {
      PintorDisfrazNatu(
        id: disfrazPuesto,
        gesto: 'pensando',
        enCapaNatu: true,
        parte: 'cuerpo',
      ).paint(canvas, Size(w, h));
    } else {
      // Pañuelo naranja en el cuello inclinado
      _pintarPanueloExplorador(
        canvas,
        cuello: Offset(w * 0.55, h * 0.53),
        ancho: w * 0.30,
        alto: h * 0.15,
        pTrazo: pTrazo,
      );
    }

    // Cabeza inclinada hacia delante mirando al brote con curiosidad
    _pintarCabezaTortuga(
      canvas,
      w,
      h,
      centro: Offset(w * 0.62, h * 0.36),
      ancho: w * 0.38,
      alto: h * 0.29,
      centroOjos: Offset(w * 0.64, h * 0.34),
      modoOjos: 'mirando_abajo',
      modoBoca: 'curiosa',
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );
    if (disfrazPuesto != null) {
      PintorDisfrazNatu(
        id: disfrazPuesto,
        gesto: 'pensando',
        enCapaNatu: true,
        parte: 'capucha',
      ).paint(canvas, Size(w, h));
    }

    // Brazo delantero sosteniendo la lupa
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.58, h * 0.58),
      mano: Offset(w * 0.68, h * 0.64),
      ctrl: Offset(w * 0.62, h * 0.65),
      grosor: w * 0.09,
      pTrazo: pTrazo,
    );
    if (disfrazPuesto != null) {
      PintorDisfrazNatu(
        id: disfrazPuesto,
        gesto: 'pensando',
        enCapaNatu: true,
        parte: 'mangas',
      ).paint(canvas, Size(w, h));
    }

    // Montículo de tierra y pequeño brote verde que Natu investiga (abajo derecha)
    final tierra = Path()
      ..moveTo(w * 0.72, h * 0.87)
      ..quadraticBezierTo(w * 0.83, h * 0.79, w * 0.94, h * 0.87)
      ..close();
    canvas.drawPath(tierra, Paint()..color = const Color(0xFF9C6644));
    canvas.drawPath(tierra, pTrazoFino);
    _pintarBroteDoble(
      canvas,
      base: Offset(w * 0.83, h * 0.82),
      escala: w * 0.13,
      pTrazo: pTrazoFino,
    );

    // Lupa científica sostenida por Natu
    canvas.drawLine(
      Offset(w * 0.66, h * 0.66),
      Offset(w * 0.73, h * 0.59),
      Paint()
        ..color = _cTrazo
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
    final centroLupa = Offset(w * 0.78, h * 0.54);
    canvas.drawCircle(
      centroLupa,
      w * 0.105,
      Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.75),
    );
    canvas.drawCircle(
      centroLupa,
      w * 0.105,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.036,
    );
    canvas.drawCircle(centroLupa, w * 0.115, pTrazoFino);
    // Reflejo blanco del cristal de la lupa
    canvas.drawLine(
      Offset(centroLupa.dx - w * 0.04, centroLupa.dy - w * 0.04),
      Offset(centroLupa.dx + w * 0.02, centroLupa.dy - w * 0.06),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = w * 0.024
        ..strokeCap = StrokeCap.round,
    );
  }

  // ===========================================================================
  // POSE 4: ESTUDIO ('estudio') — Sentada leyendo un libro de Ciencias
  // ===========================================================================
  void _pintarPoseEstudio(
    Canvas canvas,
    double w,
    double h,
    Paint pTrazo,
    Paint pTrazoFino,
  ) {
    // Sombra en el suelo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.90),
        width: w * 0.64,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFFE3D5B8),
    );

    // Caparazón asomando detrás
    _pintarCaparazonMusgo(
      canvas,
      w,
      h,
      centro: Offset(w * 0.34, h * 0.54),
      ancho: w * 0.44,
      alto: h * 0.40,
      rotacion: -0.14,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Patitas sentadas asomando a ambos lados
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.27, h * 0.82),
        width: w * 0.15,
        height: h * 0.13,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: -0.3,
    );
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.75, h * 0.82),
        width: w * 0.15,
        height: h * 0.13,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: 0.3,
    );

    // Torso y pañuelo naranja sobre el libro
    _pintarTorsoPlastron(
      canvas,
      centro: Offset(w * 0.52, h * 0.64),
      ancho: w * 0.34,
      alto: h * 0.28,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );
    _pintarPanueloExplorador(
      canvas,
      cuello: Offset(w * 0.52, h * 0.47),
      ancho: w * 0.34,
      alto: h * 0.14,
      pTrazo: pTrazo,
    );

    // Cabeza concentrada leyendo
    _pintarCabezaTortuga(
      canvas,
      w,
      h,
      centro: Offset(w * 0.52, h * 0.28),
      ancho: w * 0.40,
      alto: h * 0.30,
      centroOjos: Offset(w * 0.53, h * 0.265),
      modoOjos: 'mirando_abajo',
      modoBoca: 'sonrisa',
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Libro abierto de Ciencias Naturales frente al pecho
    final disfrazPuesto = disfraz;
    if (disfrazPuesto != null) {
      PintorDisfrazNatu(
        id: disfrazPuesto,
        gesto: 'estudio',
        enCapaNatu: true,
      ).paint(canvas, Size(w, h));
    }

    final paginasPath = Path()
      ..moveTo(w * 0.26, h * 0.55)
      ..quadraticBezierTo(w * 0.39, h * 0.51, w * 0.52, h * 0.56)
      ..quadraticBezierTo(w * 0.65, h * 0.51, w * 0.78, h * 0.55)
      ..lineTo(w * 0.76, h * 0.80)
      ..quadraticBezierTo(w * 0.64, h * 0.76, w * 0.52, h * 0.81)
      ..quadraticBezierTo(w * 0.40, h * 0.76, w * 0.28, h * 0.80)
      ..close();
    canvas.drawPath(paginasPath, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(paginasPath, pTrazo);

    final cubiertaPath = Path()
      ..moveTo(w * 0.25, h * 0.58)
      ..quadraticBezierTo(w * 0.39, h * 0.55, w * 0.52, h * 0.60)
      ..quadraticBezierTo(w * 0.65, h * 0.55, w * 0.79, h * 0.58)
      ..lineTo(w * 0.77, h * 0.83)
      ..quadraticBezierTo(w * 0.64, h * 0.79, w * 0.52, h * 0.84)
      ..quadraticBezierTo(w * 0.40, h * 0.79, w * 0.27, h * 0.83)
      ..close();
    canvas.drawPath(cubiertaPath, Paint()..color = const Color(0xFFC86D51));
    canvas.drawPath(cubiertaPath, pTrazo);
    // Lomo central del libro
    canvas.drawLine(
      Offset(w * 0.52, h * 0.56),
      Offset(w * 0.52, h * 0.84),
      pTrazo,
    );
    // Dibujo de hojita en la cubierta izquierda y átomo en la derecha
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.39, h * 0.70),
        width: w * 0.10,
        height: h * 0.06,
      ),
      Paint()..color = _cPiel,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.39, h * 0.70),
        width: w * 0.10,
        height: h * 0.06,
      ),
      pTrazoFino,
    );
    canvas.drawCircle(
      Offset(w * 0.65, h * 0.70),
      w * 0.04,
      Paint()
        ..color = const Color(0xFFFDE68A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018,
    );

    // Manitas verdes sujetando los bordes del libro
    canvas.drawCircle(
      Offset(w * 0.26, h * 0.69),
      w * 0.055,
      Paint()..color = _cPiel,
    );
    canvas.drawCircle(Offset(w * 0.26, h * 0.69), w * 0.055, pTrazo);
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.69),
      w * 0.055,
      Paint()..color = _cPiel,
    );
    canvas.drawCircle(Offset(w * 0.78, h * 0.69), w * 0.055, pTrazo);
  }

  // ===========================================================================
  // POSE 5: MOTIVACIÓN ('pista') — ¡Tú puedes! Señalando con entusiasmo
  // ===========================================================================
  void _pintarPoseMotivacion(
    Canvas canvas,
    double w,
    double h,
    Paint pTrazo,
    Paint pTrazoFino,
  ) {
    // Sombra dinámica en el suelo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.48, h * 0.90),
        width: w * 0.58,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFFE3D5B8),
    );

    // Destello motivador junto a la mano que señala
    _pintarDestello4Puntas(
      canvas,
      Offset(w * 0.88, h * 0.34),
      w * 0.06,
      pTrazoFino,
    );

    // Caparazón vivo inclinado con energía
    _pintarCaparazonMusgo(
      canvas,
      w,
      h,
      centro: Offset(w * 0.33, h * 0.54),
      ancho: w * 0.46,
      alto: h * 0.40,
      rotacion: -0.10,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Patitas en postura activa
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.38, h * 0.81),
        width: w * 0.14,
        height: h * 0.17,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: 0.12,
    );
    _pintarPataTortuga(
      canvas,
      Rect.fromCenter(
        center: Offset(w * 0.60, h * 0.81),
        width: w * 0.14,
        height: h * 0.17,
      ),
      pTrazo,
      pTrazoFino,
      rotacion: -0.10,
    );

    // Brazo trasero flexionado con energía
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.37, h * 0.54),
      mano: Offset(w * 0.25, h * 0.60),
      ctrl: Offset(w * 0.28, h * 0.52),
      grosor: w * 0.095,
      pTrazo: pTrazo,
    );

    // Brazo delantero extendido hacia delante animando («¡Tú puedes!»)
    _pintarBrazoTortuga(
      canvas,
      hombro: Offset(w * 0.66, h * 0.53),
      mano: Offset(w * 0.86, h * 0.47),
      ctrl: Offset(w * 0.76, h * 0.54),
      grosor: w * 0.095,
      pTrazo: pTrazo,
    );

    // Torso y plastrón
    _pintarTorsoPlastron(
      canvas,
      centro: Offset(w * 0.52, h * 0.63),
      ancho: w * 0.34,
      alto: h * 0.29,
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );

    // Pañuelo naranja
    _pintarPanueloExplorador(
      canvas,
      cuello: Offset(w * 0.55, h * 0.49),
      ancho: w * 0.34,
      alto: h * 0.15,
      pTrazo: pTrazo,
    );

    // Cabeza entusiasta
    _pintarCabezaTortuga(
      canvas,
      w,
      h,
      centro: Offset(w * 0.56, h * 0.29),
      ancho: w * 0.40,
      alto: h * 0.30,
      centroOjos: Offset(w * 0.57, h * 0.265),
      modoOjos: 'motivacion',
      modoBoca: 'risa_grande',
      pTrazo: pTrazo,
      pTrazoFino: pTrazoFino,
    );
  }

  // ===========================================================================
  // COMPONENTES ANATÓMICOS DE NATU (CAPARAZÓN VIVO, PLASTRÓN, PAÑUELO, CABEZA)
  // ===========================================================================

  void _pintarCaparazonMusgo(
    Canvas canvas,
    double w,
    double h, {
    required Offset centro,
    required double ancho,
    required double alto,
    required double rotacion,
    required Paint pTrazo,
    required Paint pTrazoFino,
  }) {
    if (sinCaparazon) return;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(rotacion);

    // 1. Brote verde de dos hojas creciendo del caparazón (arriba-izquierda)
    _pintarBroteDoble(
      canvas,
      base: Offset(-ancho * 0.32, -alto * 0.42),
      escala: w * 0.15,
      rotacion: -0.45,
      pTrazo: pTrazoFino,
    );

    // 2. Domo principal del caparazón cubierto de musgo verde bosque
    final domoRect = Rect.fromCenter(
      center: Offset.zero,
      width: ancho,
      height: alto,
    );
    canvas.drawOval(domoRect, Paint()..color = _cMusgo);

    // Bultitos orgánicos de musgo claro en la parte superior del caparazón
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-ancho * 0.12, -alto * 0.18),
        width: ancho * 0.55,
        height: alto * 0.42,
      ),
      Paint()..color = _cMusgoClaro,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(ancho * 0.10, -alto * 0.04),
        width: ancho * 0.44,
        height: alto * 0.36,
      ),
      Paint()..color = _cMusgoClaro,
    );

    // Manchas de musgo profundo para dar textura de bosque
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-ancho * 0.24, alto * 0.08),
        width: ancho * 0.28,
        height: alto * 0.24,
      ),
      Paint()..color = _cMusgoOscuro,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-ancho * 0.04, alto * 0.22),
        width: ancho * 0.30,
        height: alto * 0.22,
      ),
      Paint()..color = _cMusgoOscuro,
    );

    // Borde inferior segmentado del caparazón (#78923D)
    final rebordePath = Path()
      ..moveTo(ancho * 0.36, -alto * 0.32)
      ..quadraticBezierTo(ancho * 0.54, 0, ancho * 0.28, alto * 0.44)
      ..quadraticBezierTo(ancho * 0.12, alto * 0.48, ancho * 0.06, alto * 0.38)
      ..quadraticBezierTo(ancho * 0.34, 0, ancho * 0.20, -alto * 0.36)
      ..close();
    canvas.drawPath(rebordePath, Paint()..color = _cBordeCaparazon);
    canvas.drawPath(rebordePath, pTrazoFino);

    // Trazo exterior del caparazón
    canvas.drawOval(domoRect, pTrazo);

    // 3. Florecita silvestre naranja de 5 pétalos sobre el musgo
    _pintarFlorecitaCaparazon(
      canvas,
      Offset(-ancho * 0.16, -alto * 0.06),
      w * 0.052,
      pTrazoFino,
    );

    canvas.restore();
  }

  void _pintarFlorecitaCaparazon(
    Canvas canvas,
    Offset centro,
    double radio,
    Paint pTrazoFino,
  ) {
    final pPetalo = Paint()..color = _cFlor;
    for (int i = 0; i < 5; i++) {
      final ang = i * (2 * math.pi / 5) - math.pi / 2;
      final cPetalo = Offset(
        centro.dx + math.cos(ang) * radio * 0.62,
        centro.dy + math.sin(ang) * radio * 0.62,
      );
      canvas.drawCircle(cPetalo, radio * 0.46, pPetalo);
      canvas.drawCircle(cPetalo, radio * 0.46, pTrazoFino);
    }
    canvas.drawCircle(
      centro,
      radio * 0.34,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(centro, radio * 0.34, pTrazoFino);
  }

  void _pintarBroteDoble(
    Canvas canvas, {
    required Offset base,
    required double escala,
    double rotacion = 0.0,
    required Paint pTrazo,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    if (rotacion != 0) canvas.rotate(rotacion);

    // Tallo corto
    canvas.drawLine(Offset.zero, Offset(0, -escala * 0.45), pTrazo);

    // Hoja izquierda y hoja derecha
    for (final dir in [-1.0, 1.0]) {
      final hoja = Path()
        ..moveTo(0, -escala * 0.40)
        ..quadraticBezierTo(
          dir * escala * 0.45,
          -escala * 0.95,
          dir * escala * 0.82,
          -escala * 0.58,
        )
        ..quadraticBezierTo(
          dir * escala * 0.42,
          -escala * 0.18,
          0,
          -escala * 0.40,
        )
        ..close();
      canvas.drawPath(
        hoja,
        Paint()..color = dir < 0 ? _cPiel : const Color(0xFF80B938),
      );
      canvas.drawPath(hoja, pTrazo);
    }
    canvas.restore();
  }

  void _pintarPataTortuga(
    Canvas canvas,
    Rect rect,
    Paint pTrazo,
    Paint pTrazoFino, {
    double rotacion = 0.0,
  }) {
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    if (rotacion != 0) canvas.rotate(rotacion);
    final localRect = Rect.fromCenter(
      center: Offset.zero,
      width: rect.width,
      height: rect.height,
    );
    final rrect = RRect.fromRectAndCorners(
      localRect,
      topLeft: Radius.circular(rect.width * 0.45),
      topRight: Radius.circular(rect.width * 0.45),
      bottomLeft: Radius.circular(rect.width * 0.38),
      bottomRight: Radius.circular(rect.width * 0.38),
    );
    canvas.drawRRect(rrect, Paint()..color = _cPiel);
    canvas.drawRRect(rrect, pTrazo);

    // Pequeñas marquitas redondeadas en los deditos de la pata
    for (final dx in [-0.18, 0.18]) {
      canvas.drawLine(
        Offset(rect.width * dx, rect.height * 0.32),
        Offset(rect.width * dx, rect.height * 0.46),
        pTrazoFino,
      );
    }
    canvas.restore();
  }

  void _pintarBrazoTortuga(
    Canvas canvas, {
    required Offset hombro,
    required Offset mano,
    required Offset ctrl,
    required double grosor,
    required Paint pTrazo,
  }) {
    final pRelleno = Paint()
      ..color = _cPiel
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final pBordeExterior = Paint()
      ..color = _cTrazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor + pTrazo.strokeWidth * 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(hombro.dx, hombro.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, mano.dx, mano.dy);
    canvas.drawPath(path, pBordeExterior);
    canvas.drawPath(path, pRelleno);
  }

  void _pintarTorsoPlastron(
    Canvas canvas, {
    required Offset centro,
    required double ancho,
    required double alto,
    required Paint pTrazo,
    required Paint pTrazoFino,
  }) {
    final cuerpoRect = Rect.fromCenter(
      center: centro,
      width: ancho,
      height: alto,
    );
    // Base verde manzana del torso
    canvas.drawOval(cuerpoRect, Paint()..color = _cPiel);
    canvas.drawOval(cuerpoRect, pTrazo);

    // Escudo frontal crema-lima (plastrón) con cuadrícula suave
    final plastronRect = Rect.fromCenter(
      center: Offset(centro.dx + ancho * 0.04, centro.dy + alto * 0.03),
      width: ancho * 0.76,
      height: alto * 0.82,
    );
    canvas.drawOval(plastronRect, Paint()..color = _cPlastron);

    final pGrid = Paint()
      ..color = _cPlastronLinea
      ..style = PaintingStyle.stroke
      ..strokeWidth = pTrazoFino.strokeWidth
      ..strokeCap = StrokeCap.round;

    // Línea vertical central del plastrón
    canvas.drawLine(
      Offset(plastronRect.center.dx, plastronRect.top + alto * 0.08),
      Offset(plastronRect.center.dx, plastronRect.bottom - alto * 0.06),
      pGrid,
    );
    // Dos líneas horizontales ligeramente curvas
    for (final fy in [-0.10, 0.16]) {
      final y = plastronRect.center.dy + alto * fy;
      final lineaH = Path()
        ..moveTo(plastronRect.left + ancho * 0.06, y)
        ..quadraticBezierTo(
          plastronRect.center.dx,
          y + alto * 0.04,
          plastronRect.right - ancho * 0.06,
          y,
        );
      canvas.drawPath(lineaH, pGrid);
    }

    canvas.drawOval(plastronRect, pTrazoFino);
  }

  void _pintarPanueloExplorador(
    Canvas canvas, {
    required Offset cuello,
    required double ancho,
    required double alto,
    required Paint pTrazo,
  }) {
    // Puntas triangulares del pañuelo cayendo sobre el pecho
    final puntas = Path()
      ..moveTo(cuello.dx - ancho * 0.14, cuello.dy + alto * 0.05)
      ..lineTo(cuello.dx - ancho * 0.24, cuello.dy + alto * 0.78)
      ..lineTo(cuello.dx + ancho * 0.02, cuello.dy + alto * 0.42)
      ..lineTo(cuello.dx + ancho * 0.22, cuello.dy + alto * 0.76)
      ..lineTo(cuello.dx + ancho * 0.20, cuello.dy + alto * 0.05)
      ..close();
    canvas.drawPath(puntas, Paint()..color = _panueloSombra);
    canvas.drawPath(puntas, pTrazo);

    // Banda principal alrededor del cuello
    final banda = Path()
      ..moveTo(cuello.dx - ancho * 0.48, cuello.dy - alto * 0.22)
      ..quadraticBezierTo(
        cuello.dx,
        cuello.dy + alto * 0.22,
        cuello.dx + ancho * 0.46,
        cuello.dy - alto * 0.18,
      )
      ..quadraticBezierTo(
        cuello.dx + ancho * 0.36,
        cuello.dy + alto * 0.36,
        cuello.dx,
        cuello.dy + alto * 0.34,
      )
      ..quadraticBezierTo(
        cuello.dx - ancho * 0.38,
        cuello.dy + alto * 0.34,
        cuello.dx - ancho * 0.48,
        cuello.dy - alto * 0.22,
      )
      ..close();
    canvas.drawPath(banda, Paint()..color = _panuelo);
    canvas.drawPath(banda, pTrazo);

    // Nudo central redondeado del pañuelo
    final nudoRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cuello.dx + ancho * 0.02, cuello.dy + alto * 0.18),
        width: ancho * 0.22,
        height: alto * 0.38,
      ),
      Radius.circular(ancho * 0.09),
    );
    canvas.drawRRect(nudoRect, Paint()..color = _panuelo);
    canvas.drawRRect(nudoRect, pTrazo);
  }

  void _pintarCabezaTortuga(
    Canvas canvas,
    double w,
    double h, {
    required Offset centro,
    required double ancho,
    required double alto,
    required Offset centroOjos,
    required String modoOjos,
    required String modoBoca,
    required Paint pTrazo,
    required Paint pTrazoFino,
  }) {
    // Cuello corto conectando cabeza y pañuelo
    final cuelloRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centro.dx - ancho * 0.04, centro.dy + alto * 0.52),
        width: ancho * 0.38,
        height: alto * 0.36,
      ),
      Radius.circular(ancho * 0.14),
    );
    canvas.drawRRect(cuelloRect, Paint()..color = _cPielSombra);
    canvas.drawRRect(cuelloRect, pTrazo);

    // Brote verde simpático en la coronilla
    _pintarBroteDoble(
      canvas,
      base: Offset(centro.dx - ancho * 0.04, centro.dy - alto * 0.46),
      escala: w * 0.12,
      rotacion: 0.08,
      pTrazo: pTrazoFino,
    );

    // Silueta redondeada de cabeza de tortuga con mejillas suaves
    final cabezaPath = Path()
      ..moveTo(centro.dx, centro.dy - alto * 0.50)
      ..cubicTo(
        centro.dx + ancho * 0.46,
        centro.dy - alto * 0.50,
        centro.dx + ancho * 0.56,
        centro.dy - alto * 0.08,
        centro.dx + ancho * 0.52,
        centro.dy + alto * 0.20,
      )
      ..cubicTo(
        centro.dx + ancho * 0.48,
        centro.dy + alto * 0.48,
        centro.dx + ancho * 0.22,
        centro.dy + alto * 0.52,
        centro.dx,
        centro.dy + alto * 0.52,
      )
      ..cubicTo(
        centro.dx - ancho * 0.28,
        centro.dy + alto * 0.52,
        centro.dx - ancho * 0.54,
        centro.dy + alto * 0.42,
        centro.dx - ancho * 0.50,
        centro.dy + alto * 0.12,
      )
      ..cubicTo(
        centro.dx - ancho * 0.48,
        centro.dy - alto * 0.22,
        centro.dx - ancho * 0.38,
        centro.dy - alto * 0.50,
        centro.dx,
        centro.dy - alto * 0.50,
      )
      ..close();

    canvas.drawPath(cabezaPath, Paint()..color = _cPiel);

    // Brillo superior suave en la frente
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx - ancho * 0.06, centro.dy - alto * 0.24),
        width: ancho * 0.56,
        height: alto * 0.28,
      ),
      Paint()..color = _cPielLuz.withValues(alpha: 0.75),
    );
    canvas.drawPath(cabezaPath, pTrazo);

    // Mofletes verde oliva cálido
    final izqOjo = Offset(centroOjos.dx - w * 0.08, centroOjos.dy);
    final derOjo = Offset(centroOjos.dx + w * 0.08, centroOjos.dy);
    for (final cMoflete in [
      Offset(izqOjo.dx - w * 0.045, centroOjos.dy + h * 0.065),
      Offset(derOjo.dx + w * 0.040, centroOjos.dy + h * 0.065),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: cMoflete, width: w * 0.075, height: h * 0.042),
        Paint()..color = _cMejilla.withValues(alpha: 0.65),
      );
    }

    // Ojos expresivos (separados exactamente 0.16 * w para sincronizar con las gafas)
    if (modoOjos == 'feliz_cerrados') {
      for (final c in [izqOjo, derOjo]) {
        final arco = Path()
          ..moveTo(c.dx - w * 0.048, c.dy + h * 0.015)
          ..quadraticBezierTo(
            c.dx,
            c.dy - h * 0.055,
            c.dx + w * 0.048,
            c.dy + h * 0.015,
          );
        canvas.drawPath(arco, pTrazo);
      }
    } else {
      final desfasePupila = switch (modoOjos) {
        'mirando_abajo' => Offset(w * 0.008, h * 0.014),
        'motivacion' => Offset(w * 0.008, -h * 0.004),
        _ => Offset(w * 0.005, 0),
      };

      for (final c in [izqOjo, derOjo]) {
        final rectOjo = Rect.fromCenter(
          center: c,
          width: w * 0.095,
          height: h * 0.115,
        );
        // Esclerótica blanca
        canvas.drawOval(rectOjo, Paint()..color = Colors.white);
        // Gran pupila ovalada marrón espresso (#3B2314)
        final rectPupila = Rect.fromCenter(
          center: c + desfasePupila,
          width: w * 0.062,
          height: h * 0.082,
        );
        canvas.drawOval(rectPupila, Paint()..color = _cTrazo);
        // Destello blanco vivo arriba a la izquierda
        canvas.drawCircle(
          Offset(c.dx - w * 0.014, c.dy - h * 0.022) + desfasePupila * 0.4,
          w * 0.015,
          Paint()..color = Colors.white,
        );
        canvas.drawOval(rectOjo, pTrazoFino);

        // Cejas expresivas suaves
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy - h * 0.068),
            width: w * 0.08,
            height: h * 0.03,
          ),
          math.pi * 1.15,
          math.pi * 0.70,
          false,
          pTrazoFino,
        );
      }
    }

    // Dos puntitos de naricita entre los ojos
    final yNariz = centroOjos.dy + h * 0.032;
    canvas.drawCircle(
      Offset(centroOjos.dx - w * 0.012, yNariz),
      w * 0.007,
      Paint()..color = _cTrazo,
    );
    canvas.drawCircle(
      Offset(centroOjos.dx + w * 0.014, yNariz),
      w * 0.007,
      Paint()..color = _cTrazo,
    );

    // Boca expresiva con lengua coral
    final cBoca = Offset(centroOjos.dx + w * 0.004, centroOjos.dy + h * 0.082);
    if (modoBoca == 'curiosa') {
      final bocaCuriosa = Path()
        ..moveTo(cBoca.dx - w * 0.035, cBoca.dy - h * 0.005)
        ..quadraticBezierTo(
          cBoca.dx,
          cBoca.dy + h * 0.030,
          cBoca.dx + w * 0.040,
          cBoca.dy - h * 0.008,
        );
      canvas.drawPath(bocaCuriosa, pTrazoFino);
    } else if (modoBoca == 'sonrisa') {
      final bocaSonrisa = Path()
        ..moveTo(cBoca.dx - w * 0.045, cBoca.dy - h * 0.008)
        ..quadraticBezierTo(
          cBoca.dx,
          cBoca.dy + h * 0.042,
          cBoca.dx + w * 0.048,
          cBoca.dy - h * 0.008,
        )
        ..close();
      canvas.drawPath(bocaSonrisa, Paint()..color = _cBoca);
      canvas.drawPath(bocaSonrisa, pTrazoFino);
    } else {
      final escalaBoca = modoBoca == 'risa_grande' ? 1.15 : 1.0;
      final anchoB = w * 0.056 * escalaBoca;
      final altoB = h * 0.062 * escalaBoca;
      final bocaPath = Path()
        ..moveTo(cBoca.dx - anchoB, cBoca.dy - altoB * 0.25)
        ..quadraticBezierTo(
          cBoca.dx,
          cBoca.dy - altoB * 0.15,
          cBoca.dx + anchoB,
          cBoca.dy - altoB * 0.25,
        )
        ..cubicTo(
          cBoca.dx + anchoB * 0.95,
          cBoca.dy + altoB * 0.85,
          cBoca.dx - anchoB * 0.95,
          cBoca.dy + altoB * 0.85,
          cBoca.dx - anchoB,
          cBoca.dy - altoB * 0.25,
        )
        ..close();
      canvas.drawPath(bocaPath, Paint()..color = _cBoca);

      // Lengua rosa coral en la base de la boca
      canvas.save();
      canvas.clipPath(bocaPath);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cBoca.dx, cBoca.dy + altoB * 0.45),
          width: anchoB * 1.45,
          height: altoB * 0.85,
        ),
        Paint()..color = _cLengua,
      );
      canvas.restore();

      canvas.drawPath(bocaPath, pTrazoFino);
    }
  }

  void _pintarDestello4Puntas(
    Canvas canvas,
    Offset c,
    double r,
    Paint pTrazoFino,
  ) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFBBF24));
    canvas.drawPath(path, pTrazoFino);
  }

  @override
  bool shouldRepaint(covariant PintorMascotaNatu oldDelegate) =>
      oldDelegate.gesto != gesto ||
      oldDelegate.colorPanuelo != colorPanuelo ||
      oldDelegate.sinCaparazon != sinCaparazon ||
      oldDelegate.disfraz != disfraz;
}
