import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:sensors_plus/sensors_plus.dart';

String _textoDato(
  BuildContext context,
  DatoCromo dato, {
  String separador = ': ',
}) => '${context.tr(dato.etiqueta.texto)}$separador${context.tr(dato.valor)}';

/// Con texto ampliado, el nombre y el resumen se leen debajo de la carta.
class RotuloExteriorCromo extends StatelessWidget {
  const RotuloExteriorCromo({
    required this.titulo,
    required this.color,
    this.mundo,
    this.datos = const [],
    super.key,
  });

  static bool necesario(BuildContext context, {required double anchoPapel}) =>
      anchoPapel < 145 || MediaQuery.textScalerOf(context).scale(16) > 24;

  final String titulo;
  final String? mundo;
  final Color color;
  final List<DatoCromo> datos;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: ExcludeSemantics(
      child: Column(
        children: [
          Texto(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w900, color: color),
          ),
          if (mundo case final String nombre)
            Texto(
              nombre,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          if (datos.isNotEmpty) const SizedBox(height: 8),
          for (final dato in datos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                _textoDato(context, dato, separador: ' · '),
                textAlign: TextAlign.center,
                style: TextStyle(color: color),
              ),
            ),
        ],
      ),
    ),
  );
}

double _margenMarco(double ancho) => ancho * .061;
double _anchoPapel(double ancho) => ancho - 2 * _margenMarco(ancho);
double _rellenoCromo(double ancho) => math.max(9, ancho * .064);
double _altoIlustracion(double anchoInterior) => math.min(235, anchoInterior);

/// Carta de tamaño completo. La celebración usa la misma cara en reposo.
class CromoColeccionable extends StatefulWidget {
  const CromoColeccionable({
    required this.ficha,
    required this.conseguida,
    this.mundo,
    this.inclinable = false,
    this.nueva = false,
    this.barrido,
    this.etiquetaPosicion,
    this.ilustracion,
    super.key,
  });

  /// Dibujo propio para el centro de la carta. Sin él se usa el de la ficha.
  /// Sirve para cartas que no son fichas del catálogo (los objetos de Natu).
  final Widget? ilustracion;

  final Ficha ficha;
  final bool conseguida;
  final String? mundo;
  final bool inclinable;
  final bool nueva;
  final Animation<double>? barrido;
  final String? etiquetaPosicion;

  static bool necesitaRotuloExterior(BuildContext context, double ancho) =>
      RotuloExteriorCromo.necesario(context, anchoPapel: _anchoPapel(ancho));

  static Future<void> precargar(
    BuildContext context,
    Ficha ficha,
    double ancho,
  ) {
    if (ficha.acabado == AcabadoCromo.epica) _RecursosCristal.cargar();
    final anchoPapel = _anchoPapel(ancho);
    final anchoInterior = anchoPapel - 2 * _rellenoCromo(anchoPapel);
    return IlustracionCromo.precargar(
      context,
      ficha,
      _altoIlustracion(anchoInterior),
    );
  }

  @override
  State<CromoColeccionable> createState() => _CromoColeccionableState();
}

class _CromoColeccionableState extends State<CromoColeccionable>
    with SingleTickerProviderStateMixin {
  final _posicion = ValueNotifier(Offset.zero);
  Offset? _origenArrastre;
  Offset _origenPosicion = Offset.zero;
  Offset _origenRetorno = Offset.zero;
  bool _mostrarFoco = false;
  bool _reducido = false;

  /// La carta entera: la figura la usa para situar el foco de luz en el
  /// mismo punto de la pantalla que el marco.
  final _carta = GlobalKey();

  // Inclinación que sigue al movimiento del dispositivo.
  StreamSubscription<AccelerometerEvent>? _sensor;
  bool _sinSensor = false;
  Offset? _gravedad;
  Offset? _gravedadReposo;
  Offset _movimiento = Offset.zero;

  late final AnimationController _retorno =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 180),
      )..addListener(() {
        _posicion.value = Offset.lerp(
          _origenRetorno,
          _movimiento,
          Curves.easeOutCubic.transform(_retorno.value),
        )!;
      });

  bool get _puedeInclinar =>
      widget.inclinable && widget.conseguida && !_reducido;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducido = MediaQuery.disableAnimationsOf(context);
    if (_reducido) _reiniciar();
    _actualizarSensor();
  }

  @override
  void didUpdateWidget(covariant CromoColeccionable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ficha.id != widget.ficha.id || !_puedeInclinar) _reiniciar();
    _actualizarSensor();
  }

  /// Escucha el acelerómetro solo en móviles y mientras la carta se puede
  /// inclinar; con movimiento reducido o sin sensor, la carta queda quieta.
  void _actualizarSensor() {
    final movil =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android);
    if (!movil || _sinSensor || !_puedeInclinar) {
      _pararSensor();
      return;
    }
    _sensor ??=
        accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
            .listen(
              _alMoverse,
              onError: (Object _) {
                _sinSensor = true;
                _pararSensor();
              },
              cancelOnError: true,
            );
  }

  void _pararSensor() {
    _sensor?.cancel();
    _sensor = null;
    _gravedad = null;
    _gravedadReposo = null;
    _movimiento = Offset.zero;
  }

  void _alMoverse(AccelerometerEvent evento) {
    final modulo = math.sqrt(
      evento.x * evento.x + evento.y * evento.y + evento.z * evento.z,
    );
    if (modulo < 1) return;
    final lectura = Offset(evento.x / modulo, evento.y / modulo);
    // Se suaviza la lectura y el reposo sigue despacio a la postura con la
    // que se sujeta el dispositivo: solo se nota el giro, no la postura.
    final gravedad = _gravedad == null
        ? lectura
        : Offset.lerp(_gravedad, lectura, .25)!;
    final reposo = _gravedadReposo == null
        ? gravedad
        : Offset.lerp(_gravedadReposo, gravedad, .006)!;
    _gravedad = gravedad;
    _gravedadReposo = reposo;
    final giro = gravedad - reposo;
    _movimiento = Offset(
      (-giro.dx * 2.6).clamp(-.65, .65),
      (giro.dy * 2.6).clamp(-.65, .65),
    );
    if (_origenArrastre != null || _retorno.isAnimating) return;
    _posicion.value = _movimiento;
  }

  void _reiniciar() {
    _origenArrastre = null;
    _retorno.stop();
    _posicion.value = Offset.zero;
  }

  @override
  void dispose() {
    _sensor?.cancel();
    _retorno.dispose();
    _posicion.dispose();
    super.dispose();
  }

  void _empezarArrastre(DragStartDetails details) {
    _retorno.stop();
    _origenArrastre = details.localPosition;
    _origenPosicion = _posicion.value;
  }

  void _moverArrastre(DragUpdateDetails details) {
    if (_origenArrastre case final Offset origen) {
      _inclinar(_origenPosicion + (details.localPosition - origen) / 68);
    }
  }

  void _inclinar(Offset posicion) {
    _posicion.value = Offset(
      posicion.dx.clamp(-1.0, 1.0),
      posicion.dy.clamp(-1.0, 1.0),
    );
  }

  void _volverAlReposo() {
    _origenArrastre = null;
    if (_posicion.value == _movimiento) return;
    _origenRetorno = _posicion.value;
    _retorno.forward(from: 0);
  }

  KeyEventResult _tecla(FocusNode _, KeyEvent evento) {
    if (evento is KeyUpEvent) return KeyEventResult.ignored;
    if (evento.logicalKey == LogicalKeyboardKey.escape) {
      if (_posicion.value == Offset.zero) return KeyEventResult.ignored;
      _volverAlReposo();
      return KeyEventResult.handled;
    }
    final paso = switch (evento.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(-.25, 0),
      LogicalKeyboardKey.arrowRight => const Offset(.25, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -.25),
      LogicalKeyboardKey.arrowDown => const Offset(0, .25),
      _ => null,
    };
    if (paso == null) return KeyEventResult.ignored;
    _retorno.stop();
    _inclinar(_posicion.value + paso);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ficha = widget.ficha;
    final conseguida = widget.conseguida;
    final acabado = conseguida ? ficha.acabado : null;
    final contenido = _MarcoCromo(
      key: _carta,
      inclinable: _puedeInclinar,
      acabado: acabado,
      reflejo: _posicion,
      barrido: MediaQuery.disableAnimationsOf(context) ? null : widget.barrido,
      child: RepaintBoundary(
        child: _CartaActual(
          carta: _carta,
          child: _ContenidoCromo(
            ficha: ficha,
            inclinable: _puedeInclinar,
            conseguida: conseguida,
            mundo: widget.mundo,
            nueva: widget.nueva,
            luz: _posicion,
            textura: _texturaDe(context, ficha),
            carta: _carta,
            ilustracion: widget.ilustracion,
          ),
        ),
      ),
    );
    final etiqueta = [
      context.tr(ficha.titulo),
      if (conseguida && widget.mundo != null) context.tr(widget.mundo!),
      context.tr(acabado?.nombre ?? 'Por descubrir'),
      if (widget.nueva) context.tr('¡Nueva!'),
      if (widget.etiquetaPosicion case final String posicion)
        context.tr(posicion),
      if (conseguida)
        for (final dato in ficha.resumenCromo) _textoDato(context, dato),
    ].join(', ');

    return Semantics(
      label: etiqueta,
      liveRegion: widget.etiquetaPosicion != null,
      image: true,
      child: AspectRatio(
        aspectRatio: 5 / 7,
        child: _puedeInclinar
            ? Focus(
                onFocusChange: (enfocado) {
                  setState(() => _mostrarFoco = enfocado);
                  if (!enfocado) _volverAlReposo();
                },
                onKeyEvent: _tecla,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    dragStartBehavior: DragStartBehavior.down,
                    onHorizontalDragStart: _empezarArrastre,
                    onHorizontalDragUpdate: _moverArrastre,
                    onHorizontalDragEnd: (_) => _volverAlReposo(),
                    onHorizontalDragCancel: _volverAlReposo,
                    child: ValueListenableBuilder<Offset>(
                      valueListenable: _posicion,
                      child: ExcludeSemantics(child: contenido),
                      builder: (context, posicion, cara) {
                        const radian = math.pi / 180;
                        // Hasta 25° a cada lado en horizontal y 18° en
                        // vertical: con la perspectiva de abajo la carta se
                        // ve claramente en diagonal sin deformarse.
                        final horizontal = (-5 + 25 * posicion.dx).clamp(
                          -25,
                          25,
                        );
                        final vertical = (3 - 18 * posicion.dy).clamp(-18, 18);
                        return Transform(
                          key: const Key('inclinacion-cromo'),
                          alignment: Alignment.center,
                          transformHitTests: false,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, .0015)
                            ..rotateZ(-4 * radian)
                            ..rotateX(vertical * radian)
                            ..rotateY(horizontal * radian),
                          child: _mostrarFoco
                              ? DecoratedBox(
                                  position: DecorationPosition.foreground,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFFFE498),
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: cara,
                                )
                              : cara,
                        );
                      },
                    ),
                  ),
                ),
              )
            : ExcludeSemantics(child: contenido),
      ),
    );
  }
}

/// Las capas del material se pueden usar sin ilustración ni rótulo.
class _MarcoCromo extends StatelessWidget {
  const _MarcoCromo({
    required this.inclinable,
    required this.acabado,
    required this.reflejo,
    this.barrido,
    this.child,
    super.key,
  });

  final AcabadoCromo? acabado;
  final bool inclinable;
  final ValueListenable<Offset> reflejo;
  final Animation<double>? barrido;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final (canto, papel, ribete) = switch (acabado) {
      AcabadoCromo.comun => (
        const Color(0xFF79694E),
        const Color(0xFFF3E8D0),
        const Color(0xFFAA9878),
      ),
      AcabadoCromo.especial => (
        const Color(0xFF745020),
        const Color(0xFFFFF1CB),
        const Color(0xFFB68B49),
      ),
      AcabadoCromo.epica => (
        const Color(0xFF522E71),
        const Color(0xFFF1E2FA),
        const Color(0xFF9669BA),
      ),
      AcabadoCromo.legendaria => (
        const Color(0xFF627F80),
        const Color(0xFFF7F1E2),
        const Color(0xFF9B988C),
      ),
      null => (
        const Color(0xFF777A70),
        const Color(0xFFEDEDE4),
        const Color(0xFFA8AB9B),
      ),
    };
    final metal =
        acabado?.marco ??
        const [Color(0xFFE8E6DB), Color(0xFFB4B2A6), Color(0xFFD7D8CE)];
    return LayoutBuilder(
      builder: (context, medidas) {
        final ancho = medidas.maxWidth;
        final grosor = ancho * .013;
        final cara = BorderRadius.circular(ancho * .066);
        final margen = _margenMarco(ancho);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Transform.translate(
              offset: Offset(grosor, grosor),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: canto,
                  borderRadius: cara,
                  border: Border.all(color: ribete),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xB0081712),
                      blurRadius: 22,
                      offset: Offset(2, 13),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: cara,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: metal,
                ),
                border: Border.all(color: const Color(0xFFF8F2E2)),
              ),
            ),
            // Material propio de cada rareza: oro estucado (especial),
            // cristal facetado (épica) e iridiscencia (legendaria). Todos
            // responden al mismo foco de luz que el reflejo del marco.
            if (acabado == AcabadoCromo.especial)
              _MaterialOro(
                reflejo: reflejo,
                margen: margen,
                radio: cara.topLeft,
              ),
            if (acabado == AcabadoCromo.epica)
              RepaintBoundary(
                child: CustomPaint(
                  painter: _CristalMarco(reflejo, margen, cara.topLeft),
                ),
              ),
            if (acabado == AcabadoCromo.legendaria)
              RepaintBoundary(
                child: CustomPaint(
                  painter: _IridiscenciaMarco(reflejo, margen, cara.topLeft),
                ),
              ),
            if (acabado case final AcabadoCromo tipo
                when tipo != AcabadoCromo.comun)
              RepaintBoundary(
                child: CustomPaint(
                  painter: _ReflejoMarco(
                    reflejo,
                    margen,
                    cara.topLeft,
                    tipo,
                    barrido,
                  ),
                ),
              ),
            if (acabado == AcabadoCromo.legendaria)
              RepaintBoundary(
                child: inclinable
                    ? CustomPaint(
                        painter: _PurpurinaMarco(reflejo, margen, cara.topLeft),
                      )
                    : _CapaFija(
                        medidas.biggest,
                        MediaQuery.devicePixelRatioOf(context),
                        _PurpurinaMarco(reflejo, margen, cara.topLeft),
                        mezcla: BlendMode.plus,
                      ),
              ),
            // Algún destello grande escapa del marco y sale fuera de la carta.
            if (acabado == AcabadoCromo.legendaria)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _DestellosGrandes(reflejo, margen),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(margen),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(ancho * .04),
                  border: Border.all(color: ribete),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFFFFFBED), papel],
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x452F230D), blurRadius: 3),
                  ],
                ),
                // Todo lo que va sobre el papel (textura, grabado, barniz) se
                // recorta con la misma forma redondeada que el papel, dentro
                // del ribete, para que nada asome por las esquinas.
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(ancho * .04 - 1),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReflejoMarco extends CustomPainter {
  _ReflejoMarco(
    this.reflejo,
    this.margen,
    this.radio,
    this.acabado,
    this.barrido,
  ) : super(repaint: Listenable.merge([reflejo, barrido]));

  final ValueListenable<Offset> reflejo;
  final double margen;
  final Radius radio;
  final AcabadoCromo acabado;
  final Animation<double>? barrido;

  // Repetir la veta en un shader evita dibujar y recortar líneas por separado.
  static final _veta = Paint()
    ..shader = ui.Gradient.linear(
      Offset.zero,
      const Offset(1.5, 1.5),
      const [
        Color(0x00FFFFFF),
        Color(0x19FFFFFF),
        Color(0x19FFFFFF),
        Color(0x00FFFFFF),
      ],
      const [0, .10, .22, .32],
      TileMode.repeated,
    );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final marco = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(rect.deflate(1), radio))
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(margen), const Radius.circular(8)),
      );
    final centro = _focoDeLuz(reflejo.value);
    final luz = Paint()
      ..shader = RadialGradient(
        center: centro,
        radius: .74,
        colors: [
          acabado.luz.withValues(
            alpha: switch (acabado) {
              AcabadoCromo.especial => .22,
              AcabadoCromo.epica => .3,
              AcabadoCromo.legendaria => .35,
              AcabadoCromo.comun => .82,
            },
          ),
          const Color(0x12FFFFFF),
          const Color(0x00FFFFFF),
        ],
        stops: const [0, .71, 1],
      ).createShader(rect);
    canvas.drawPath(marco, luz);
    if (acabado != AcabadoCromo.especial && acabado != AcabadoCromo.epica) {
      canvas.drawPath(marco, _veta);
    }
    final fase = barrido?.value ?? 1;
    if (fase <= 0 || fase >= 1) return;
    final intensidad = math.sin(math.pi * fase);
    final eje = -2.4 + 4.8 * fase;
    final colores = acabado == AcabadoCromo.legendaria
        ? const [
            Color(0xFF82FFF0),
            Color(0xFFFFD1F3),
            Color(0xFFFDF6C8),
            Color(0xFFC5AAFF),
          ]
        : [acabado.luz, const Color(0xFFFFFBFF), acabado.luz];
    final brillo = Paint()
      ..shader = LinearGradient(
        begin: Alignment(eje - .65, -.55),
        end: Alignment(eje + .65, .55),
        colors: [
          const Color(0x00000000),
          for (final color in colores) color.withValues(alpha: intensidad),
          const Color(0x00000000),
        ],
      ).createShader(rect);
    canvas.drawPath(marco, brillo);
  }

  @override
  bool shouldRepaint(covariant _ReflejoMarco anterior) =>
      anterior.reflejo != reflejo ||
      anterior.margen != margen ||
      anterior.radio != radio ||
      anterior.acabado != acabado ||
      anterior.barrido != barrido;
}

/// Texturas que no varían al mover la carta. Se componen a resolución
/// nativa una sola vez por tamaño y se liberan al retirar la carta.
/// El barniz, el barrido y el contenido se pintan de forma independiente.
class _CapaFija extends StatefulWidget {
  const _CapaFija(
    this.size,
    this.densidad,
    this.pintor, {
    this.mezcla = BlendMode.srcOver,
    this.grabado,
    this.child,
  });
  final BlendMode mezcla;
  final Widget? child;

  final Size size;
  final double densidad;
  final CustomPainter pintor;
  final _GrabadoDeCampo? grabado;

  @override
  State<_CapaFija> createState() => _CapaFijaState();
}

class _CapaFijaState extends State<_CapaFija> {
  ui.Image? _imagen;

  @override
  void didUpdateWidget(_CapaFija oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.size != widget.size ||
        oldWidget.densidad != widget.densidad ||
        oldWidget.pintor.runtimeType != widget.pintor.runtimeType ||
        (widget.grabado == null) != (oldWidget.grabado == null) ||
        (widget.grabado != null &&
            widget.grabado!.shouldRepaint(oldWidget.grabado!)) ||
        widget.pintor.shouldRepaint(oldWidget.pintor)) {
      _imagen?.dispose();
      _imagen = null;
    }
  }

  @override
  void dispose() {
    _imagen?.dispose();
    super.dispose();
  }

  ui.Image _componer() {
    final escala = widget.densidad;
    final grabador = ui.PictureRecorder();
    final lienzo = Canvas(grabador)..scale(escala);
    widget.pintor.paint(lienzo, widget.size);
    widget.grabado?.paint(lienzo, widget.size);
    final dibujo = grabador.endRecording();
    try {
      return dibujo.toImageSync(
        (widget.size.width * escala).ceil(),
        (widget.size.height * escala).ceil(),
      );
    } finally {
      dibujo.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.size.isEmpty) return const SizedBox.shrink();
    return CustomPaint(
      painter: _ImagenCapa(
        _imagen ??= _componer(),
        widget.densidad,
        widget.mezcla,
      ),
      child: widget.child,
    );
  }
}

class _ImagenCapa extends CustomPainter {
  const _ImagenCapa(this.imagen, this.densidad, this.mezcla);
  final BlendMode mezcla;
  final ui.Image imagen;
  final double densidad;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(1 / densidad);
    canvas.drawImage(
      imagen,
      Offset.zero,
      Paint()
        ..blendMode = mezcla
        ..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ImagenCapa anterior) =>
      imagen != anterior.imagen || mezcla != anterior.mezcla;
}

/// Purpurina del marco de Nácar: destellos irisados que se encienden y se
/// apagan según la inclinación, como el brillo de un cromo especial.
class _PurpurinaMarco extends CustomPainter {
  _PurpurinaMarco(this.reflejo, this.margen, this.radio)
    : super(repaint: reflejo);

  final ValueListenable<Offset> reflejo;
  final double margen;
  final Radius radio;

  static const _tonos = [
    Color(0xFFFFFFFF),
    Color(0xFFFFD3EA),
    Color(0xFFC4FFEE),
    Color(0xFFDCD2FF),
    Color(0xFFFFF0B8),
    Color(0xFFBFE6FF),
  ];

  // Los destellos se calculan una vez por tamaño y con la misma semilla,
  // para que cada carta conserve su purpurina al repintar.
  static final _cache = <Size, List<_Destello>>{};

  List<_Destello> _destellos(Size size) {
    return _cache.putIfAbsent(size, () {
      if (_cache.length > 8) _cache.clear();
      final azar = math.Random(11);
      final rect = Offset.zero & size;
      final exterior = RRect.fromRectAndRadius(rect.deflate(2), radio);
      final interior = RRect.fromRectAndRadius(
        rect.deflate(margen - 1),
        const Radius.circular(8),
      );
      final total = ((size.width + size.height) * 2 * margen / 9).round();
      final lista = <_Destello>[];
      var intentos = 0;
      while (lista.length < total && intentos++ < total * 6) {
        final punto = Offset(
          azar.nextDouble() * size.width,
          azar.nextDouble() * size.height,
        );
        if (!exterior.contains(punto) || interior.contains(punto)) continue;
        final angulo = azar.nextDouble() * math.pi * 2;
        lista.add(
          _Destello(
            punto,
            Offset(math.cos(angulo), math.sin(angulo)),
            azar.nextDouble() * math.pi * 2,
            .5 + azar.nextDouble() * .9,
            _tonos[azar.nextInt(_tonos.length)],
          ),
        );
      }
      return lista;
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final inclinacion = reflejo.value;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipPath(_anilloMarco(size, margen, radio));
    final focoEnCarta = _focoDeLuz(inclinacion).withinRect(rect);
    final alcance = size.shortestSide * 1.1;
    final halo = Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1);
    final nucleo = Paint()..blendMode = BlendMode.plus;
    for (final d in _destellos(size)) {
      final onda = math.sin(
        d.fase +
            (inclinacion.dx * d.direccion.dx +
                    inclinacion.dy * d.direccion.dy) *
                11,
      );
      final cercania =
          1 - ((d.posicion - focoEnCarta).distance / alcance).clamp(0.0, 1.0);
      // Cada escama de purpurina refleja solo en un ángulo concreto: casi
      // todas apagadas y alguna que destella al pasar por su ángulo.
      final brillo =
          math.pow(.5 + .5 * onda, 6).toDouble() * (.3 + .7 * cercania);
      if (brillo < .04) continue;
      // El color de cada destello cambia con el ángulo, como en un diamante.
      final tono =
          (d.fase * 57 + inclinacion.dx * 260 + inclinacion.dy * 170) % 360;
      final color = HSVColor.fromAHSV(1, tono, .4, 1).toColor();
      final r = d.radio * .55;
      halo.color = color.withValues(alpha: brillo * .7);
      canvas.drawCircle(d.posicion, r * (1.4 + brillo), halo);
      nucleo.color = Color.lerp(
        color,
        Colors.white,
        .6,
      )!.withValues(alpha: brillo);
      canvas.drawCircle(d.posicion, r * (.5 + brillo * .4), nucleo);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PurpurinaMarco anterior) =>
      anterior.reflejo != reflejo ||
      anterior.margen != margen ||
      anterior.radio != radio;
}

/// Anillo del marco: entre el canto exterior y el papel.
Path _anilloMarco(Size size, double margen, Radius radio) {
  final rect = Offset.zero & size;
  return Path()
    ..fillType = PathFillType.evenOdd
    ..addRRect(RRect.fromRectAndRadius(rect.deflate(1), radio))
    ..addRRect(
      RRect.fromRectAndRadius(rect.deflate(margen), const Radius.circular(8)),
    );
}

class _RecorteMarco extends CustomClipper<Path> {
  const _RecorteMarco(this.margen, this.radio);

  final double margen;
  final Radius radio;

  @override
  Path getClip(Size size) => _anilloMarco(size, margen, radio);

  @override
  bool shouldReclip(_RecorteMarco anterior) =>
      anterior.margen != margen || anterior.radio != radio;
}

/// Marco Especial: oro estucado con chorreones. La purpurina del estuco y las
/// crestas de las vetas solo brillan donde cae la luz, y se mueven con ella.
class _MaterialOro extends StatelessWidget {
  const _MaterialOro({
    required this.reflejo,
    required this.margen,
    required this.radio,
  });

  final ValueListenable<Offset> reflejo;
  final double margen;
  final Radius radio;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ClipPath(
      clipper: _RecorteMarco(margen, radio),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/cromos/textura-oro.webp',
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            frameBuilder: aparicionSuave,
          ),
          RepaintBoundary(
            child: ValueListenableBuilder<Offset>(
              valueListenable: reflejo,
              builder: (context, inclinacion, brillo) => ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => RadialGradient(
                  center: _focoDeLuz(inclinacion),
                  radius: .85,
                  colors: const [
                    Color(0xFFFFFFFF),
                    Color(0x99FFFFFF),
                    Color(0x22FFFFFF),
                  ],
                  stops: const [0, .45, 1],
                ).createShader(rect),
                child: brillo,
              ),
              child: Image.asset(
                'assets/cromos/textura-oro-brillo.webp',
                fit: BoxFit.fill,
                color: const Color(0xFFFFF6D2),
                colorBlendMode: BlendMode.modulate,
                excludeFromSemantics: true,
                frameBuilder: aparicionSuave,
              ),
            ),
          ),
          // Reflejos de oro pulido: bandas claras y oscuras del entorno que
          // se deslizan por el marco al inclinar la carta, como en un metal.
          ValueListenableBuilder<Offset>(
            valueListenable: reflejo,
            builder: (context, inclinacion, _) {
              final s = inclinacion.dx * .9 + inclinacion.dy * .6;
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.4 + s, -1),
                    end: Alignment(-.1 + s, .7),
                    tileMode: TileMode.mirror,
                    colors: const [
                      Color(0x00FFFFFF),
                      Color(0x66734000),
                      Color(0x00FFFFFF),
                      Color(0x55FFF0B0),
                      Color(0xE6FFFFFF),
                      Color(0x55FFF0B0),
                      Color(0x00FFFFFF),
                    ],
                    stops: const [0, .18, .36, .5, .57, .64, .82],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

/// Recursos del cuarzo: el sombreador y su mapa de normales se cargan una
/// sola vez y avisan al terminar para que las cartas visibles se repinten.
abstract final class _RecursosCristal {
  static final listo = ValueNotifier<(ui.FragmentProgram, ui.Image)?>(null);
  static Future<void>? _carga;

  static void cargar() {
    _carga ??= () async {
      try {
        final programa = await ui.FragmentProgram.fromAsset(
          'shaders/cristal.frag',
        );
        final datos = await rootBundle.load(
          'assets/cromos/textura-cristal-normales.png',
        );
        final codec = await ui.instantiateImageCodec(
          datos.buffer.asUint8List(),
        );
        try {
          final normales = (await codec.getNextFrame()).image;
          listo.value = (programa, normales);
        } finally {
          codec.dispose();
        }
      } catch (error) {
        // Sin sombreador (p. ej. en algunas pruebas) queda el violeta liso.
        debugPrint('Cuarzo sin sombreador: $error');
      }
    }();
  }
}

/// Marco Épico: cuarzo violeta como una sola pieza de material. Un
/// sombreador ilumina cada píxel según la orientación de su faceta, así que
/// al inclinar la carta los reflejos recorren el cristal de forma continua,
/// con brillos dentro de las propias facetas y el tornasol del cuarzo aura.
class _CristalMarco extends CustomPainter {
  _CristalMarco(this.reflejo, this.margen, this.radio)
    : super(repaint: Listenable.merge([reflejo, _RecursosCristal.listo]));

  final ValueListenable<Offset> reflejo;
  final double margen;
  final Radius radio;
  ui.FragmentShader? _sombreador;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final recursos = _RecursosCristal.listo.value;
    if (recursos == null) {
      _RecursosCristal.cargar();
      return;
    }
    final (programa, normales) = recursos;
    final inclinacion = reflejo.value;
    final rect = Offset.zero & size;
    final luz = haciaLaLuz(inclinacion) * .9;
    final foco = _focoDeLuz(inclinacion).withinRect(rect);
    final sombreador = (_sombreador ??= programa.fragmentShader())
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, luz.dx)
      ..setFloat(3, luz.dy)
      ..setFloat(4, foco.dx)
      ..setFloat(5, foco.dy)
      ..setImageSampler(0, normales);
    canvas.save();
    canvas.clipPath(_anilloMarco(size, margen, radio));
    canvas.drawRect(rect, Paint()..shader = sombreador);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CristalMarco anterior) =>
      anterior.reflejo != reflejo ||
      anterior.margen != margen ||
      anterior.radio != radio;
}

/// Marco Legendario: nácar con bandas irisadas que se desplazan al inclinar
/// la carta y se avivan donde da la luz, como una película de aceite.
class _IridiscenciaMarco extends CustomPainter {
  _IridiscenciaMarco(this.reflejo, this.margen, this.radio)
    : super(repaint: reflejo);

  final ValueListenable<Offset> reflejo;
  final double margen;
  final Radius radio;

  static const _bandas = [
    Color(0xFF2FE6CF),
    Color(0xFF7C8CFF),
    Color(0xFFF06CC8),
    Color(0xFFFFC25A),
    Color(0xFF5FE38F),
    Color(0xFF2FE6CF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final inclinacion = reflejo.value;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipPath(_anilloMarco(size, margen, radio));
    canvas.saveLayer(rect, Paint());
    // Dos familias de bandas cruzadas: al inclinar se mueven en sentidos
    // distintos y el color cambia de un punto a otro del marco.
    final paso = size.shortestSide * .24;
    final desplazamiento = Offset(inclinacion.dx, inclinacion.dy) * paso * 1.4;
    for (final (direccion, alfa) in [
      (const Offset(1, .8), .95),
      (const Offset(-.6, 1), .55),
    ]) {
      final d = direccion / direccion.distance;
      final inicio = rect.center + desplazamiento * (alfa > .5 ? 1 : -.7);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            inicio,
            inicio + d * paso,
            [for (final c in _bandas) c.withValues(alpha: alfa)],
            [for (var i = 0; i < _bandas.length; i++) i / (_bandas.length - 1)],
            TileMode.mirror,
          ),
      );
    }
    // La iridiscencia es intensa cerca del foco de luz y tenue lejos de él.
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = RadialGradient(
          center: _focoDeLuz(inclinacion),
          radius: .9,
          colors: const [
            Color(0xFFFFFFFF),
            Color(0xB3FFFFFF),
            Color(0x59FFFFFF),
          ],
          stops: const [0, .5, 1],
        ).createShader(rect),
    );
    canvas.restore();
    // Un velo blanco donde da la luz: el nácar brilla más al inclinarlo hacia
    // ella, por encima del color.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: _focoDeLuz(inclinacion),
          radius: .45,
          colors: const [Color(0x8CFFFFFF), Color(0x00FFFFFF)],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IridiscenciaMarco anterior) =>
      anterior.reflejo != reflejo ||
      anterior.margen != margen ||
      anterior.radio != radio;
}

/// Destellos grandes de la carta legendaria: pocos, en el marco, y solo
/// cuando la luz los alcanza de lleno. No se recortan, así que su halo y sus
/// haces se salen de la carta como el reflejo de una piedra preciosa.
class _DestellosGrandes extends CustomPainter {
  _DestellosGrandes(this.reflejo, this.margen) : super(repaint: reflejo);

  final ValueListenable<Offset> reflejo;
  final double margen;

  // Posición en el anillo (fracción del recorrido), fase y sentido propios.
  static const _anclas = [
    (.04, .3, Offset(.9, .4)),
    (.19, 2.1, Offset(-.5, .9)),
    (.33, 4.0, Offset(.7, -.7)),
    (.52, 1.2, Offset(-.9, -.3)),
    (.68, 5.1, Offset(.4, .9)),
    (.86, 3.3, Offset(-.8, .6)),
  ];

  static Offset _enAnillo(Rect r, double f) {
    final perimetro = 2 * (r.width + r.height);
    var d = f * perimetro;
    if (d < r.width) return r.topLeft + Offset(d, 0);
    d -= r.width;
    if (d < r.height) return r.topRight + Offset(0, d);
    d -= r.height;
    if (d < r.width) return r.bottomRight - Offset(d, 0);
    d -= r.width;
    return r.bottomLeft - Offset(0, d);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final inclinacion = reflejo.value;
    final rect = Offset.zero & size;
    final foco = _focoDeLuz(inclinacion).withinRect(rect);
    final camino = rect.deflate(margen * .5);
    final alcance = size.shortestSide * .9;
    for (final (fraccion, fase, direccion) in _anclas) {
      final punto = _enAnillo(camino, fraccion);
      final onda = math.sin(
        fase +
            (inclinacion.dx * direccion.dx + inclinacion.dy * direccion.dy) * 6,
      );
      final cercania = 1 - ((punto - foco).distance / alcance).clamp(0.0, 1.0);
      final brillo = math.pow(.5 + .5 * onda, 10).toDouble() * cercania;
      if (brillo < .08) continue;
      final tono =
          (fase * 80 + inclinacion.dx * 200 + inclinacion.dy * 140) % 360;
      final color = HSVColor.fromAHSV(1, tono, .3, 1).toColor();
      final radio = size.width * (.04 + .08 * brillo);
      // Halo suave.
      canvas.drawCircle(
        punto,
        radio,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: brillo * .9),
              color.withValues(alpha: brillo * .45),
              color.withValues(alpha: 0),
            ],
            stops: const [0, .25, 1],
          ).createShader(Rect.fromCircle(center: punto, radius: radio)),
      );
      // Haces finos que se desvanecen hacia las puntas.
      for (final (ancho, alto, giro) in [
        (radio * 4.2, radio * .06, 0.0),
        (radio * 2.4, radio * .05, math.pi / 2),
      ]) {
        canvas
          ..save()
          ..translate(punto.dx, punto.dy)
          ..rotate(giro + inclinacion.dx * .15);
        final haz = Rect.fromCenter(
          center: Offset.zero,
          width: ancho * 2,
          height: alto * 2,
        );
        canvas.drawOval(
          haz,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = RadialGradient(
              colors: [
                Colors.white.withValues(alpha: brillo),
                color.withValues(alpha: brillo * .5),
                color.withValues(alpha: 0),
              ],
              stops: const [0, .3, 1],
            ).createShader(haz),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DestellosGrandes anterior) =>
      anterior.reflejo != reflejo || anterior.margen != margen;
}

class _Destello {
  const _Destello(
    this.posicion,
    this.direccion,
    this.fase,
    this.radio,
    this.tono,
  );

  final Offset posicion;
  final Offset direccion;
  final double fase;
  final double radio;
  final Color tono;
}

class _ContenidoCromo extends StatelessWidget {
  const _ContenidoCromo({
    required this.inclinable,
    required this.ficha,
    required this.conseguida,
    required this.mundo,
    required this.nueva,
    required this.luz,
    required this.textura,
    required this.carta,
    this.ilustracion,
  });

  final Widget? ilustracion;
  final bool inclinable;
  final Ficha ficha;
  final bool conseguida;
  final String? mundo;
  final bool nueva;
  final ValueListenable<Offset> luz;
  final TexturaPapel textura;
  final GlobalKey carta;

  @override
  Widget build(BuildContext context) {
    const tinta = Color(0xFF1D3528);

    final acento = conseguida
        ? switch (ficha.zona) {
            'invernadero' => const Color(0xFF6F9251),
            'cuerpo' => const Color(0xFF9A7895),
            _ => const Color(0xFF548D80),
          }
        : const Color(0xFF92968A);
    return LayoutBuilder(
      builder: (context, medidas) {
        final rotuloInterior = !RotuloExteriorCromo.necesario(
          context,
          anchoPapel: medidas.maxWidth,
        );
        final relleno = _rellenoCromo(medidas.maxWidth);
        final anchoInterior = medidas.maxWidth - 2 * relleno;
        // Papel y marco son concéntricos. La carta sin inclinación no
        // necesita recorrer el árbol de renderizado para localizar el foco.
        final margen =
            1 + _margenMarco((medidas.maxWidth + 2) / _anchoPapel(1));
        final grabado = _GrabadoDeCampo(
          acento,
          conContornos: conseguida,
          luz: conseguida ? luz : null,
          rectCarta: inclinable
              ? () => _rectCartaDesde(context)
              : () => (Offset.zero & medidas.biggest).inflate(margen),
        );
        return _CapaFija(
          medidas.biggest,
          MediaQuery.devicePixelRatioOf(context),
          _TexturaDelPapel(textura, acento),
          grabado: inclinable ? null : grabado,
          child: CustomPaint(
            painter: inclinable ? grabado : null,
            child: Padding(
              padding: EdgeInsets.all(relleno),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (rotuloInterior) ...[
                    if (conseguida && mundo != null) ...[
                      _TextoRelieve(
                        mundo!,
                        luz: luz,
                        fuerza: .6,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: tinta,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          height: 1.16,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 21,
                                height: 1,
                                child: ColoredBox(color: acento),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Transform.rotate(
                                  angle: math.pi / 4,
                                  child: SizedBox.square(
                                    dimension: 3,
                                    child: ColoredBox(color: acento),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 14,
                                height: 1,
                                child: ColoredBox(color: acento),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    _TextoRelieve(
                      ficha.titulo,
                      luz: conseguida ? luz : null,
                      fuerza: .9,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _ajustarTextoCromo(
                        context,
                        ficha.titulo,
                        ancho: anchoInterior,
                        minimo: 16,
                        estilo: TextStyle(
                          fontFamily: 'NunitoInicio',
                          fontWeight: FontWeight.w900,
                          fontSize: (anchoInterior * .158).clamp(14.0, 27.0),
                          color: tinta,
                          height: 1.08,
                        ),
                      ).estilo,
                    ),
                    if (nueva)
                      const Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: EtiquetaCromoNuevo(),
                        ),
                      ),
                  ],
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: FittedBox(
                        child: conseguida
                            ? _FiguraPlastico(
                                luz: luz,
                                child:
                                    ilustracion ??
                                    IlustracionCromo(
                                      ficha,
                                      alto: _altoIlustracion(anchoInterior),
                                    ),
                              )
                            : const Padding(
                                padding: EdgeInsets.all(52),
                                child: Icon(
                                  Icons.lock_rounded,
                                  color: Color(0xFF566352),
                                  size: 68,
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (rotuloInterior &&
                      conseguida &&
                      ficha.resumenCromo.isNotEmpty)
                    _BandaDatosCromo(
                      datos: ficha.resumenCromo,
                      acento: acento,
                      luz: luz,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

({TextStyle estilo, bool cabe}) _ajustarTextoCromo(
  BuildContext context,
  String texto, {
  required double ancho,
  required double minimo,
  required TextStyle estilo,
}) {
  if (ancho <= 0) return (estilo: estilo, cabe: false);
  final traducido = context.tr(texto);
  final cuerpo = estilo.fontSize!;
  final estiloMedido = DefaultTextStyle.of(context).style.merge(estilo);
  final pintor = TextPainter(
    text: TextSpan(text: traducido, style: estiloMedido),
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: Directionality.of(context),
    maxLines: 2,
  )..layout();
  // Absorber el redondeo del espaciado al encajar una palabra larga.
  var tamano =
      cuerpo * math.min(1, math.max(1, ancho - 1) / pintor.minIntrinsicWidth);
  for (var intento = 0; intento < 4; intento++) {
    pintor.text = TextSpan(
      text: traducido,
      style: estiloMedido.copyWith(fontSize: tamano),
    );
    pintor.layout(maxWidth: ancho);
    if (!pintor.didExceedMaxLines || tamano <= minimo || intento == 3) break;
    tamano = math.max(minimo, tamano * .9);
  }
  final cabe = !pintor.didExceedMaxLines;
  pintor.dispose();
  return (estilo: estilo.copyWith(fontSize: tamano), cabe: cabe);
}

class _BandaDatosCromo extends StatelessWidget {
  const _BandaDatosCromo({
    required this.datos,
    required this.acento,
    required this.luz,
  });

  final List<DatoCromo> datos;
  final Color acento;
  final ValueListenable<Offset> luz;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _BiselBanda(luz, () => _rectCartaDesde(context)),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: Color.alphaBlend(
          acento.withValues(alpha: .10),
          const Color(0xFFFFF8E8),
        ),
        shape: BeveledRectangleBorder(
          side: BorderSide(color: acento.withValues(alpha: .85), width: .8),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        child: LayoutBuilder(
          builder: (context, medidas) {
            const relleno = 6.0;
            const valor = TextStyle(
              fontFamily: 'NunitoInicio',
              fontSize: 14,
              height: 1.08,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1D3528),
            );
            final anchoColumna = medidas.maxWidth / datos.length - 2 * relleno;
            final ajustes = [
              for (final dato in datos)
                _ajustarTextoCromo(
                  context,
                  dato.valor,
                  ancho: anchoColumna,
                  minimo: 11,
                  estilo: valor,
                ),
            ];
            final columnas = datos.length == 2 && ajustes.every((a) => a.cabe);

            Widget campo(int indice) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: relleno),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TextoRelieve(
                    datos[indice].etiqueta.texto,
                    luz: luz,
                    fuerza: .5,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF344D40),
                    ),
                  ),
                  _TextoRelieve(
                    datos[indice].valor,
                    luz: luz,
                    fuerza: .7,
                    maxLines: columnas ? 2 : null,
                    style: columnas ? ajustes[indice].estilo : valor,
                  ),
                ],
              ),
            );

            final separador = acento.withValues(alpha: .65);
            if (!columnas) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var indice = 0; indice < datos.length; indice++) ...[
                    if (indice > 0)
                      Divider(height: 7, thickness: .8, color: separador),
                    campo(indice),
                  ],
                ],
              );
            }

            return Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Center(
                    child: FractionallySizedBox(
                      heightFactor: .94,
                      child: SizedBox(
                        width: .8,
                        child: ColoredBox(color: separador),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var indice = 0; indice < datos.length; indice++)
                      Expanded(child: campo(indice)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// Trazos impresos sobre el papel, independientes del reflejo metálico.
/// Con luz, los trazos se ven en relieve y el relieve sigue a la inclinación.
class _GrabadoDeCampo extends CustomPainter {
  _GrabadoDeCampo(
    this.acento, {
    required this.conContornos,
    this.luz,
    this.rectCarta,
  }) : super(repaint: luz);

  final Color acento;
  final bool conContornos;
  final ValueListenable<Offset>? luz;

  /// La carta entera en las coordenadas de este lienzo, para el barniz.
  final Rect? Function()? rectCarta;

  @override
  void paint(Canvas canvas, Size size) {
    final caja = (Offset.zero & size).deflate(4);
    if (caja.isEmpty) return;
    const corte = 6.0;
    final borde = Path()
      ..moveTo(caja.left + corte, caja.top)
      ..lineTo(caja.right - corte, caja.top)
      ..lineTo(caja.right, caja.top + corte)
      ..lineTo(caja.right, caja.bottom - corte)
      ..lineTo(caja.right - corte, caja.bottom)
      ..lineTo(caja.left + corte, caja.bottom)
      ..lineTo(caja.left, caja.bottom - corte)
      ..lineTo(caja.left, caja.top + corte)
      ..close();
    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85
      ..color = acento.withValues(alpha: .72);
    canvas.drawPath(borde, trazo);
    if (!conContornos) return;

    final escala = caja.width / 195;
    void esquinas(Paint pintura) {
      canvas.save();
      canvas.clipPath(borde);
      canvas.save();
      canvas.translate(caja.right, caja.top);
      canvas.scale(escala);
      _contornos(canvas, pintura);
      canvas.restore();
      canvas.translate(caja.left, caja.bottom);
      canvas.scale(-escala);
      _contornos(canvas, pintura);
      canvas.restore();
    }

    final fuente = luz;
    trazo.color = acento.withValues(alpha: fuente == null ? .48 : .62);
    esquinas(trazo);
    if (fuente == null) return;

    // Barniz selectivo: el mismo trazo, algo más grueso, cubierto por una
    // capa de brillo que solo destella donde da el foco de la carta.
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    // Bordes desenfocados: el barniz acaba en curva, no en un corte seco.
    final capa = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .7);
    canvas.drawPath(borde, capa);
    // La escala de los contornos también escala el grosor y el desenfoque.
    capa
      ..strokeWidth = 1.8 / escala
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, .7 / escala);
    esquinas(capa);
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.srcIn
        ..shader = _barniz(fuente.value, rectCarta?.call() ?? rect),
    );
    canvas.restore();
  }

  void _contornos(Canvas canvas, Paint trazo) {
    final linea = Path()
      ..moveTo(-92, -12)
      ..cubicTo(-82, 6, -69, 2, -62, 18)
      ..cubicTo(-55, 36, -63, 35, -43, 41)
      ..cubicTo(-28, 45, -34, 53, -17, 61)
      ..quadraticBezierTo(-7, 69, 13, 73);
    for (var indice = 0; indice < 6; indice++) {
      canvas.drawPath(linea.shift(Offset(indice * 8, indice * -7)), trazo);
    }
  }

  @override
  bool shouldRepaint(covariant _GrabadoDeCampo anterior) =>
      anterior.acento != acento ||
      anterior.conContornos != conContornos ||
      anterior.luz != luz;
}

/// Posición del único foco de luz sobre la carta, según la inclinación.
/// La usan el marco, la figura y el relieve para que la luz venga del mismo
/// sitio.
Alignment _focoDeLuz(Offset inclinacion) =>
    Alignment(-.45 + inclinacion.dx * .9, -.55 + inclinacion.dy);

/// Dirección hacia la luz, la misma que usa el brillo del marco metálico.
/// Sirve para colocar los brillos y las sombras del relieve impreso.
@visibleForTesting
Offset haciaLaLuz(Offset inclinacion) {
  final foco = _focoDeLuz(inclinacion);
  final luz = Offset(foco.x, foco.y);
  return luz / math.max(luz.distance, .5);
}

/// Capa de barniz brillante: blanca donde da el foco de la carta y casi
/// invisible lejos de él. Se dibuja siempre sobre las medidas de la carta
/// entera para que todo comparta el mismo punto de luz que el marco.
Shader _barniz(Offset inclinacion, Rect carta, {double intensidad = 1}) =>
    RadialGradient(
      center: _focoDeLuz(inclinacion),
      radius: .74,
      colors: [
        Colors.white.withValues(alpha: .68 * intensidad),
        Colors.white.withValues(alpha: .08 * intensidad),
        Colors.white.withValues(alpha: 0),
      ],
      stops: const [0, .5, 1],
    ).createShader(carta);

/// Da acceso a la carta entera a lo que se dibuja dentro de ella.
class _CartaActual extends InheritedWidget {
  const _CartaActual({required this.carta, required super.child});

  final GlobalKey carta;

  @override
  bool updateShouldNotify(_CartaActual anterior) => anterior.carta != carta;
}

/// Rectángulo de la carta entera visto desde el objeto de [contexto], o
/// `null` si todavía no se ha colocado.
Rect? _rectCartaDesde(BuildContext contexto, [RenderObject? propio]) {
  final carta = contexto
      .getInheritedWidgetOfExactType<_CartaActual>()
      ?.carta
      .currentContext
      ?.findRenderObject();
  final caja = propio ?? contexto.findRenderObject();
  if (carta is! RenderBox ||
      caja is! RenderBox ||
      !carta.hasSize ||
      !carta.attached ||
      !caja.attached) {
    return null;
  }
  Offset aCaja(Offset punto) => caja.globalToLocal(carta.localToGlobal(punto));
  return Rect.fromPoints(
    aCaja(Offset.zero),
    aCaja(carta.size.bottomRight(Offset.zero)),
  );
}

/// Texto impreso con barniz: la tinta brilla un poco donde da la luz.
class _TextoRelieve extends StatelessWidget {
  const _TextoRelieve(
    this.data, {
    required this.luz,
    required this.fuerza,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final ValueListenable<Offset>? luz;

  /// Intensidad del brillo del barniz, de 0 a 1.
  final double fuerza;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final texto = Texto(
      data,
      maxLines: maxLines,
      overflow: overflow,
      style: style,
    );
    final fuente = luz;
    if (fuente == null) return texto;
    return ValueListenableBuilder<Offset>(
      valueListenable: fuente,
      builder: (contexto, inclinacion, _) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) => _barniz(
          inclinacion,
          _rectCartaDesde(contexto) ?? rect,
          // Sobre la tinta oscura el brillo debe ser sutil o la apaga.
          intensidad: fuerza * .35,
        ),
        child: texto,
      ),
    );
  }
}

/// Barniz del recuadro de datos: una capa de brillo sobre el borde y, muy
/// tenue, sobre el fondo, que se enciende donde da la luz. Sin volumen.
class _BiselBanda extends CustomPainter {
  _BiselBanda(this.luz, this.rectCarta) : super(repaint: luz);

  final ValueListenable<Offset> luz;
  final Rect? Function() rectCarta;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final forma = BeveledRectangleBorder(borderRadius: BorderRadius.circular(6))
        .getOuterPath(rect);
    final carta = rectCarta() ?? rect;
    canvas.drawPath(
      forma,
      Paint()..shader = _barniz(luz.value, carta, intensidad: .35),
    );
    canvas.drawPath(
      forma,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .7)
        ..shader = _barniz(luz.value, carta),
    );
  }

  @override
  bool shouldRepaint(_BiselBanda anterior) => anterior.luz != luz;
}

/// Figura impresa con el mismo barniz que las líneas y los textos: sin
/// sombra ni volumen, solo una capa de brillo que refleja el foco de la carta.
/// Como una gota de barniz real, la capa acaba en curva: se desenfoca un poco
/// para que el borde caiga suave y asome apenas fuera del dibujo.
class _FiguraPlastico extends StatelessWidget {
  const _FiguraPlastico({required this.luz, required this.child});

  final ValueListenable<Offset> luz;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Offset>(
    valueListenable: luz,
    builder: (figura, inclinacion, _) {
      Widget capa(double intensidad) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (rect) => _barniz(
          inclinacion,
          _rectCartaDesde(figura) ?? rect,
          intensidad: intensidad,
        ),
        child: child,
      );
      return Stack(
        children: [
          // Canto curvo del barniz que pilla la luz: asoma un pelo por el
          // lado que mira al foco; el resto lo tapa la propia figura.
          Transform.translate(
            offset: haciaLaLuz(inclinacion),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: 1.2,
                sigmaY: 1.2,
                // Sin estirar los píxeles del borde del dibujo.
                tileMode: TileMode.decal,
              ),
              child: capa(.45),
            ),
          ),
          child,
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: 1.6,
              sigmaY: 1.6,
              // Sin estirar los píxeles del borde del dibujo.
              tileMode: TileMode.decal,
            ),
            child: capa(.8),
          ),
        ],
      );
    },
  );
}

/// Papel del interior. Se alterna entre cromos vecinos del catálogo.
enum TexturaPapel { grano, lino, acuarela, puntos }

TexturaPapel _texturaDe(BuildContext context, Ficha ficha) {
  final fichas = Alcance.maybeOf(context)?.catalogo.fichas;
  var indice = fichas?.indexWhere((f) => f.id == ficha.id) ?? -1;
  if (indice < 0) indice = ficha.id.codeUnits.fold(0, (a, b) => a + b);
  return TexturaPapel.values[indice % TexturaPapel.values.length];
}

class _TexturaDelPapel extends CustomPainter {
  const _TexturaDelPapel(this.textura, this.acento);

  final TexturaPapel textura;
  final Color acento;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Siempre la misma semilla: cada carta conserva su papel al repintar.
    final azar = math.Random(7);
    canvas.save();
    void grano(double densidad, double fuerza) {
      final total = (size.width * size.height / densidad).round();
      final claros = Float32List(total * 2);
      final oscuros = Float32List(total * 2);
      for (var i = 0; i < total * 2; i += 2) {
        claros[i] = azar.nextDouble() * size.width;
        claros[i + 1] = azar.nextDouble() * size.height;
        oscuros[i] = azar.nextDouble() * size.width;
        oscuros[i + 1] = azar.nextDouble() * size.height;
      }
      final punto = Paint()
        ..strokeWidth = .9
        ..strokeCap = StrokeCap.square;
      canvas.drawRawPoints(
        ui.PointMode.points,
        claros,
        punto..color = Color.fromRGBO(255, 255, 255, .55 * fuerza),
      );
      canvas.drawRawPoints(
        ui.PointMode.points,
        oscuros,
        punto..color = Color.fromRGBO(90, 66, 32, .15 * fuerza),
      );
    }

    final pintura = Paint();
    switch (textura) {
      case TexturaPapel.grano:
        grano(3, .85);
      case TexturaPapel.lino:
        for (var y = 0.0; y < size.height; y += 1.6) {
          pintura.color = Color.fromRGBO(
            107,
            84,
            40,
            .06 + azar.nextDouble() * .07,
          );
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, .6), pintura);
        }
        for (var x = 0.0; x < size.width; x += 1.6) {
          pintura.color = Color.fromRGBO(
            255,
            255,
            255,
            .10 + azar.nextDouble() * .18,
          );
          canvas.drawRect(Rect.fromLTWH(x, 0, .6, size.height), pintura);
        }
      case TexturaPapel.acuarela:
        final mancha = Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        final tono = Color.lerp(acento, const Color(0xFF7A5A2A), .5)!;
        for (var i = 0; i < 260; i++) {
          final centro = Offset(
            azar.nextDouble() * size.width,
            azar.nextDouble() * size.height,
          );
          mancha.color = azar.nextBool()
              ? const Color(0x59FFFFFF)
              : tono.withValues(alpha: .07);
          canvas.drawCircle(centro, 2 + azar.nextDouble() * 7, mancha);
        }
        grano(5, 1);
      case TexturaPapel.puntos:
        const paso = 6.0;
        var fila = 0;
        for (var y = 3.0; y < size.height; y += paso * .87, fila++) {
          for (var x = fila.isEven ? 3.0 : 6.0; x < size.width; x += paso) {
            final centro = Offset(x, y);
            pintura.color = const Color(0x2E6B5428);
            canvas.drawCircle(centro + const Offset(.6, .7), 1.5, pintura);
            pintura.color = const Color(0xCCFFFFFF);
            canvas.drawCircle(centro - const Offset(.6, .6), 1.4, pintura);
            pintura.color = const Color(0xFFFBF2DA);
            canvas.drawCircle(centro, 1.3, pintura);
          }
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TexturaDelPapel anterior) =>
      anterior.textura != textura || anterior.acento != acento;
}
