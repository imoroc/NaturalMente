import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

/// Escena compartida entre la apertura y la navegación de las cartas.
class EscenaSobreCromos extends StatelessWidget {
  const EscenaSobreCromos({
    required this.anchoCarta,
    required this.entrada,
    required this.rasgado,
    required this.revelacion,
    required this.desplazamiento,
    required this.conSobre,
    required this.abierto,
    required this.primeraSalida,
    required this.desdeSobre,
    required this.direccion,
    required this.zona,
    required this.nombreZona,
    required this.carta,
    this.onRasgar,
    this.acabado,
    this.pausaLegendaria = false,
    super.key,
  });

  final double anchoCarta;
  final Animation<double> entrada;
  // De 0 a 1 se corta el sello. De 1 a 2 se desprende la tira.
  final Animation<double> rasgado;
  final Animation<double> revelacion;
  final Animation<double> desplazamiento;
  final bool conSobre;
  final bool abierto;
  final bool primeraSalida;
  final bool desdeSobre;
  final int direccion;
  final String zona;
  final String? nombreZona;
  final Widget carta;
  final ValueChanged<double>? onRasgar;
  final AcabadoCromo? acabado;
  final bool pausaLegendaria;

  static final _asomar = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: .18), weight: 150),
    TweenSequenceItem(tween: ConstantTween(.18), weight: 140),
    TweenSequenceItem(tween: Tween(begin: .18, end: 1), weight: 660),
  ]);

  @override
  Widget build(BuildContext context) {
    final reducido = MediaQuery.disableAnimationsOf(context);
    final altoCarta = anchoCarta * 7 / 5;
    final altoPaquete = altoCarta * .90;
    final anchoPaquete = altoPaquete * .49;
    final alto = altoCarta + 36;
    final altoSello = altoPaquete * .083;
    final (arteZona, tinta) = switch (zona) {
      'invernadero' => ('invernadero', const Color(0xFF224C32)),
      'cuerpo' => ('cuerpo', const Color(0xFF673654)),
      _ => ('reserva', const Color(0xFF174E47)),
    };
    final anchoImagen = (anchoPaquete * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(1, 660);
    final sello = Image.asset(
      'assets/cromos/paquete-sello-dorado.webp',
      fit: BoxFit.fill,
      cacheWidth: anchoImagen,
      excludeFromSemantics: true,
      frameBuilder: aparicionSuave,
    );
    final arte = ExcludeSemantics(
      child: RepaintBoundary(
        child: _FrentePaquete(
          zona: arteZona,
          nombreZona: nombreZona,
          anchoImagen: anchoImagen,
        ),
      ),
    );
    return SizedBox(
      height: alto,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          entrada,
          rasgado,
          revelacion,
          desplazamiento,
        ]),
        child: RepaintBoundary(
          child: SizedBox(width: anchoCarta, child: carta),
        ),
        builder: (_, carta) {
          final pulso = reducido ? 1.0 : revelacion.value;
          final fase = pausaLegendaria ? _asomar.transform(pulso) : pulso;
          final mov = reducido ? 0.0 : desplazamiento.value;
          final estaSaliendo = conSobre && desdeSobre && !reducido && fase < 1;
          const finSalida = .65;
          final detrasDelBorde = estaSaliendo && fase < finSalida;
          final salida = Curves.easeInOutCubic.transform(
            (fase / finSalida).clamp(0, 1),
          );
          const comienzoGiro = .48;
          final plano = Curves.easeInOutCubic.transform(
            ((fase - comienzoGiro) / (1 - comienzoGiro)).clamp(0, 1),
          );
          final pose = Curves.easeOutCubic.transform(fase);
          final llegada = reducido ? 0.0 : 22 * (1 - entrada.value);
          final bocaCerrada = (alto - altoPaquete + altoSello) / 2;
          final bajarPaquete = !abierto ? 0.0 : (primeraSalida ? salida : 1.0);
          final apartarPaquete = !abierto ? 0.0 : (primeraSalida ? plano : 1.0);
          final boca =
              lerpDouble(bocaCerrada, alto * .49, bajarPaquete)! + llegada;
          final paqueteX = anchoCarta * .385 * apartarPaquete;
          final escalaPaquete = lerpDouble(1, .55, bajarPaquete)!;
          final despliegue = reducido ? 0.0 : rasgado.value;
          final corte = despliegue.clamp(0.0, 1.0);
          final caida = (despliegue - 1).clamp(0.0, 1.0);
          final tension = corte * (1 - Curves.easeOutCubic.transform(caida));
          final retroceso = math.sin(2 * math.pi * caida) * (1 - caida);
          final tiron = tension * 5 - retroceso * 3;
          final reflejo = estaSaliendo ? 1 - plano : 0.0;
          final escala = estaSaliendo
              ? lerpDouble(.32, 1, plano)!
              : 1 - mov.abs() * .10;
          final x =
              mov * anchoCarta * 1.65 +
              (desdeSobre
                  ? paqueteX * (1 - salida)
                  : direccion * (1 - pose) * anchoCarta * 1.65);

          final acabado = this.acabado;
          final iluminar =
              acabado != null && acabado != AcabadoCromo.comun && estaSaliendo;
          final colorInterior = iluminar && acabado == AcabadoCromo.epica
              ? Color.lerp(
                  tinta,
                  const Color(0xFF8550C8),
                  math.sin(math.pi * pulso),
                )!
              : tinta;
          final inclinacion = -.085 * (1 - entrada.value);
          final frente = Stack(
            fit: StackFit.expand,
            children: [
              arte,
              if (!reducido && entrada.value < 1)
                ClipPath(
                  clipper: const _ContornoPaquete(),
                  child: CustomPaint(painter: _Reflejo(entrada.value)),
                ),
            ],
          );

          Widget colocarPaquete(Widget cara) => Positioned(
            top: boca,
            width: anchoPaquete,
            height: altoPaquete,
            child: Transform(
              alignment: Alignment.topCenter,
              transform: Matrix4.identity()
                ..translateByDouble(paqueteX + tiron, 0, 0, 1)
                ..setEntry(3, 2, .0013)
                ..rotateY(inclinacion)
                ..rotateZ(tension * .035 - retroceso * .025)
                ..scaleByDouble(escalaPaquete, escalaPaquete, 1, 1),
              child: cara,
            ),
          );

          return ClipRect(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                if (conSobre)
                  colocarPaquete(
                    CustomPaint(painter: _InteriorPaquete(colorInterior)),
                  ),
                if (iluminar)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _LuzDeRevelacion(
                          acabado,
                          pulso,
                          boca,
                          anchoCarta,
                          pausaLegendaria,
                        ),
                      ),
                    ),
                  ),
                if (conSobre && !detrasDelBorde) colocarPaquete(frente),
                // Cargar la ilustración del primer cromo mientras se ve el paquete.
                if (!abierto) Offstage(child: carta),
                if (abierto)
                  Positioned(
                    top: estaSaliendo ? lerpDouble(boca + 3, 6, salida)! : 6,
                    child: Transform.translate(
                      offset: Offset(x, 0),
                      child: Transform(
                        alignment: Alignment.topCenter,
                        transformHitTests: false,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .0012)
                          ..rotateX(-.20 * reflejo)
                          ..rotateY(-.26 * reflejo + .22 * mov)
                          ..rotateZ(-.055 * reflejo + .13 * mov)
                          ..scaleByDouble(escala, escala, 1, 1),
                        child: carta,
                      ),
                    ),
                  ),
                if (conSobre && detrasDelBorde) colocarPaquete(frente),
                if (conSobre && (!abierto || corte == 1) && caida < 1)
                  Positioned(
                    key: const Key('tira-sello-cromos'),
                    top: bocaCerrada + llegada - altoSello + 5,
                    width: anchoPaquete,
                    height: altoSello,
                    child: Transform(
                      alignment: Alignment.centerRight,
                      transform: Matrix4.identity()
                        ..translateByDouble(
                          tiron + anchoPaquete * .56 * caida,
                          alto * .68 * caida * caida -
                              altoSello * .75 * math.sin(math.pi * caida),
                          0,
                          1,
                        )
                        ..rotateZ(1.2 * caida)
                        ..setEntry(3, 2, .0013)
                        ..rotateY(inclinacion - .65 * caida),
                      child: Opacity(
                        opacity: 1 - caida * caida,
                        child: CustomPaint(
                          foregroundPainter: _TiraPaquete(corte),
                          child: ClipPath(
                            clipper: _SelloAdherido(corte),
                            child: sello,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (onRasgar case final avanzar?)
                  Positioned(
                    top: boca - altoSello - 26,
                    width: 52 + corte * anchoPaquete,
                    height: altoSello + 40,
                    child: Transform.translate(
                      offset: Offset((corte - 1) * anchoPaquete / 2 + tiron, 0),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: GestureDetector(
                          key: const Key('rasgar-sello-cromos'),
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          dragStartBehavior: DragStartBehavior.down,
                          onHorizontalDragUpdate: (detalle) {
                            avanzar(detalle.delta.dx / anchoPaquete);
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FrentePaquete extends StatelessWidget {
  const _FrentePaquete({
    required this.zona,
    required this.nombreZona,
    required this.anchoImagen,
  });

  final String zona;
  final String? nombreZona;
  final int anchoImagen;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const _ContornoPaquete(),
    child: LayoutBuilder(
      builder: (_, medidas) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/cromos/paquete-$zona.webp',
            fit: BoxFit.fill,
            cacheWidth: anchoImagen,
            excludeFromSemantics: true,
            frameBuilder: aparicionSuave,
          ),
          Positioned(
            top: medidas.maxHeight * .095,
            left: 12,
            right: 12,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'NaturalMente',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'NunitoInicio',
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  color: Color(0xFFF6FFE7),
                  shadows: [Shadow(color: Color(0xCC143B32), blurRadius: 4)],
                ),
              ),
            ),
          ),
          if (nombreZona case final nombre?)
            Positioned(
              bottom: medidas.maxHeight * .135,
              left: 10,
              right: 10,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Texto(
                  nombre,
                  style: const TextStyle(
                    fontFamily: 'NunitoInicio',
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    color: Color(0xFFF6FFE7),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Path _bordeSuperior(Size size) {
  final ancho = size.width;
  final camino = Path()..moveTo(0, 1);
  for (var diente = 1; diente <= 20; diente++) {
    camino.lineTo(ancho * diente / 20, diente.isEven ? 1 : 3.5);
  }
  return camino;
}

class _ContornoPaquete extends CustomClipper<Path> {
  const _ContornoPaquete();

  @override
  Path getClip(Size size) => _bordeSuperior(size)
    ..quadraticBezierTo(
      size.width - 4,
      size.height * .45,
      size.width,
      size.height - 4,
    )
    ..quadraticBezierTo(size.width, size.height, size.width - 4, size.height)
    ..lineTo(4, size.height)
    ..quadraticBezierTo(0, size.height, 0, size.height - 4)
    ..quadraticBezierTo(4, size.height * .45, 0, 1)
    ..close();

  @override
  bool shouldReclip(_ContornoPaquete oldClipper) => false;
}

class _InteriorPaquete extends CustomPainter {
  const _InteriorPaquete(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final interior = Path()
      ..moveTo(0, size.height * .055)
      ..quadraticBezierTo(
        size.width / 2,
        -size.height * .075,
        size.width,
        size.height * .055,
      )
      ..lineTo(size.width, size.height - 4)
      ..lineTo(0, size.height - 4)
      ..close();
    canvas.drawShadow(interior, const Color(0x99303226), 12, false);
    final borde = Offset.zero & size;
    canvas.drawPath(
      interior,
      Paint()
        ..shader = LinearGradient(
          stops: const [0, .24, .45, .70, 1],
          colors: [
            color,
            const Color(0xFF687775),
            const Color(0xFFF0F4EF),
            const Color(0xFF97A4A0),
            color,
          ],
        ).createShader(borde),
    );
  }

  @override
  bool shouldRepaint(_InteriorPaquete oldDelegate) =>
      oldDelegate.color != color;
}

class _Reflejo extends CustomPainter {
  const _Reflejo(this.entrada);

  final double entrada;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * (1 - entrada);
    final franja = Rect.fromCenter(
      center: Offset(x, size.height * .2),
      width: size.width * .42,
      height: size.height,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Colors.transparent, Color(0x65FFFFEA), Colors.transparent],
          stops: [0, .48, 1],
        ).createShader(franja),
    );
  }

  @override
  bool shouldRepaint(_Reflejo oldDelegate) => oldDelegate.entrada != entrada;
}

class _TiraPaquete extends CustomPainter {
  const _TiraPaquete(this.corte);

  final double corte;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final unido = w * corte;
    if (corte == 0) return;

    final puntaX = unido - unido * (.88 - .24 * corte);
    final puntaY = -w * math.sin(corte * math.pi) * .12;
    final suelto = Path()
      ..moveTo(unido, 0)
      ..quadraticBezierTo(unido * .60, -h * .2, puntaX, puntaY)
      ..lineTo(puntaX + h * .20, puntaY + h * .76)
      ..quadraticBezierTo(unido * .65, h * 1.12, unido, h)
      ..close();
    canvas.drawShadow(suelto, const Color(0x99436053), 3, false);
    canvas.drawPath(
      suelto,
      Paint()
        ..shader = const LinearGradient(
          stops: [0, .32, .56, .76, 1],
          colors: [
            Color(0xFF495955),
            Color(0xFFEFF5F1),
            Color(0xFF9EA9A5),
            Color(0xFFF6F9F5),
            Color(0xFF64756D),
          ],
        ).createShader(Rect.fromLTRB(puntaX, puntaY, unido, h)),
    );
    canvas.drawPath(
      suelto,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFE0C083),
    );
  }

  @override
  bool shouldRepaint(_TiraPaquete oldDelegate) => oldDelegate.corte != corte;
}

/// El anverso de oro sigue plano hasta el punto alcanzado por el rasgado.
class _SelloAdherido extends CustomClipper<Path> {
  const _SelloAdherido(this.corte);

  final double corte;

  @override
  Path getClip(Size size) {
    final h = size.height;
    if (corte > 0) {
      return Path()
        ..addRect(Rect.fromLTRB(size.width * corte, 0, size.width, h));
    }
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, h)
      ..lineTo(0, h)
      ..lineTo(0, h * .60)
      ..lineTo(h * .24, h * .43)
      ..lineTo(0, h * .28)
      ..close();
  }

  @override
  bool shouldReclip(_SelloAdherido oldClipper) => oldClipper.corte != corte;
}

class _LuzDeRevelacion extends CustomPainter {
  const _LuzDeRevelacion(
    this.acabado,
    this.fase,
    this.boca,
    this.anchoCarta,
    this.pausaLegendaria,
  );

  final AcabadoCromo acabado;
  final double fase;
  final double boca;
  final double anchoCarta;
  final bool pausaLegendaria;

  @override
  void paint(Canvas canvas, Size size) {
    final legendaria = acabado == AcabadoCromo.legendaria;
    final epica = acabado == AcabadoCromo.epica;
    final intensidad = math.sin(math.pi * fase);
    final centro = Offset(size.width / 2, boca);
    final radio =
        anchoCarta *
        (legendaria
            ? .90
            : epica
            ? .75
            : .53);
    final color = epica ? const Color(0xFFB36AFF) : acabado.luz;
    final halo = Rect.fromCircle(center: centro, radius: radio);
    if (pausaLegendaria) {
      final superficie = Offset.zero & size;
      canvas.drawRect(
        superficie,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: .25 * intensidad),
            ],
          ).createShader(superficie),
      );
    }
    canvas.drawCircle(
      centro,
      radio,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: intensidad * .65),
            color.withValues(alpha: 0),
          ],
        ).createShader(halo),
    );
    if (pausaLegendaria && fase < .42) {
      final luz = Rect.fromCenter(
        center: centro,
        width: anchoCarta * .50,
        height: anchoCarta * .17,
      );
      canvas.drawArc(
        luz,
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: const [
              Color(0xFF8AFFF0),
              Color(0xFFFFF8D8),
              Color(0xFFF2A5E8),
            ].map((color) => color.withValues(alpha: intensidad)).toList(),
          ).createShader(luz),
      );
    }

    final cantidad = legendaria
        ? 14
        : epica
        ? 9
        : 4;
    for (var i = 0; i < cantidad; i++) {
      final avance = ((fase - .22 - (i % 3) * .045) / .70).clamp(0.0, 1.0);
      if (avance == 0 || avance == 1) continue;
      final lado = i.isEven ? -1 : 1;
      final distancia = anchoCarta * (.31 + .29 * avance + (i % 4) * .035);
      final punto =
          centro +
          Offset(
            lado * distancia,
            anchoCarta * ((i % 7 - 3) * .12 - avance * .31),
          );
      final pulso = math.sin(math.pi * avance);
      final ladoEstrella = pulso * (3 + i % 4) * (legendaria ? 1.55 : 1.0);
      final destello = Path()
        ..moveTo(punto.dx, punto.dy - ladoEstrella)
        ..quadraticBezierTo(
          punto.dx + .9,
          punto.dy - .9,
          punto.dx + ladoEstrella,
          punto.dy,
        )
        ..quadraticBezierTo(
          punto.dx + .9,
          punto.dy + .9,
          punto.dx,
          punto.dy + ladoEstrella,
        )
        ..quadraticBezierTo(
          punto.dx - .9,
          punto.dy + .9,
          punto.dx - ladoEstrella,
          punto.dy,
        )
        ..quadraticBezierTo(punto.dx - .9, punto.dy - .9, punto.dx, punto.dy);
      canvas.drawPath(
        destello,
        Paint()
          ..color = Color.lerp(
            color,
            Colors.white,
            pulso,
          )!.withValues(alpha: pulso),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LuzDeRevelacion anterior) =>
      anterior.fase != fase ||
      anterior.acabado != acabado ||
      anterior.boca != boca ||
      anterior.anchoCarta != anchoCarta ||
      anterior.pausaLegendaria != pausaLegendaria;
}
