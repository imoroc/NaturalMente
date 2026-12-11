import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:naturalmente/ui/atencion_paso.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

// El atlas del cuerpo de «Cada pieza en su sitio»: un niño de frente con el
// tronco y la cabeza abiertos como en una lámina, donde se van colocando los
// órganos. La silueta y los órganos con ilustración usan WebP. Las guías y
// los resaltados se dibujan en las mismas coordenadas que las zonas táctiles.

/// Tamaño del lienzo en el que se dibuja el cuerpo.
const lienzoCuerpo = Size(400, 440);

/// Dónde va cada órgano dentro del cuerpo, en el lienzo.
const _sitiosOrgano = <String, Rect>{
  'cerebro': Rect.fromLTWH(154, 14, 92, 72),
  'pulmones': Rect.fromLTWH(142, 128, 116, 106),
  'corazon': Rect.fromLTWH(186, 168, 50, 56),
  'higado': Rect.fromLTWH(146, 226, 80, 46),
  'estomago': Rect.fromLTWH(196, 226, 58, 58),
  'intestinos': Rect.fromLTWH(154, 260, 92, 70),
  'rinones': Rect.fromLTWH(144, 256, 112, 78),
  'esqueleto': Rect.fromLTWH(84, 132, 232, 298),
};

/// Dónde va el órgano [id] en el lienzo [lienzoCuerpo], o null si no es
/// uno de los del atlas. Lo usa también el escáner del laboratorio.
Rect? sitioOrganoCuerpo(String id) => _sitiosOrgano[id];

/// Recorte del lienzo con el que se pinta cada órgano como icono.
const _recortesIcono = <String, Rect>{
  'higado': Rect.fromLTWH(142, 220, 88, 56),
  'rinones': Rect.fromLTWH(140, 254, 120, 80),
  'esqueleto': Rect.fromLTWH(84, 132, 232, 298),
};

/// Órganos que se ponen en el cuerpo con su ilustración webp.
const _conIlustracion = {
  'cerebro',
  'pulmones',
  'corazon',
  'estomago',
  'intestinos',
};

/// Del fondo al frente.
const _ordenCapas = [
  'esqueleto',
  'pulmones',
  'intestinos',
  'rinones',
  'higado',
  'estomago',
  'corazon',
  'cerebro',
];

/// Zona del cuerpo donde se suelta cada órgano.
const _zonasCuerpo = <String, Rect>{
  'cabeza': Rect.fromLTWH(26, 4, 348, 118),
  'pecho': Rect.fromLTWH(26, 124, 348, 106),
  'barriga': Rect.fromLTWH(26, 232, 348, 92),
  'extremidades': Rect.fromLTWH(26, 326, 348, 108),
};

/// Las zonas con la etiqueta a la izquierda; las demás, a la derecha.
const _zonasIzquierda = {'cabeza', 'barriga'};

// --- Las extremidades: el mismo recorrido para la piel y los huesos ---

const _brazoIzq = [Offset(152, 146), Offset(124, 222), Offset(110, 288)];
const _piernaIzq = [Offset(178, 314), Offset(175, 368), Offset(172, 410)];

List<Offset> _espejo(List<Offset> puntos) => [
  for (final p in puntos) Offset(lienzoCuerpo.width - p.dx, p.dy),
];

List<List<Offset>> get _brazos => [_brazoIzq, _espejo(_brazoIzq)];
List<List<Offset>> get _piernas => [_piernaIzq, _espejo(_piernaIzq)];

Path _tubo(List<Offset> puntos) {
  final p = Path()..moveTo(puntos.first.dx, puntos.first.dy);
  for (final q in puntos.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p;
}

const _piel = [Color(0xFFFDE5C6), Color(0xFFF2BE93)];
const _bordePiel = Color(0xFFA36E49);

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _rellenar(
  Canvas canvas,
  Path path,
  List<Color> colores, {
  required Color borde,
  bool sombra = true,
  double grosor = 2.4,
}) {
  final caja = path.getBounds();
  if (sombra) {
    canvas.drawPath(
      path.shift(const Offset(0, 2.5)),
      Paint()..color = const Color(0x22000000),
    );
  }
  canvas.drawPath(
    path,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colores,
      ).createShader(caja.isEmpty ? const Rect.fromLTWH(0, 0, 10, 10) : caja),
  );
  canvas.drawPath(path, _trazo(borde, grosor));
}

/// Un órgano pequeño, para la bandeja, la cabecera o el laboratorio.
class IconoOrgano extends StatelessWidget {
  const IconoOrgano({required this.id, this.size = 56, super.key});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (hayArteWebp(id)) {
      return SizedBox.square(
        dimension: size,
        child: arteWebp(id, ancho: size, alto: size),
      );
    }
    return SizedBox.square(
      dimension: size,
      child: IlustracionEstatica.pintada(
        grupo: 'cuerpo',
        id: id,
        pintor: _PintorIconoOrgano(id),
      ),
    );
  }
}

class _PintorIconoOrgano extends CustomPainter {
  const _PintorIconoOrgano(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final recorte =
        _recortesIcono[id] ??
        _sitiosOrgano[id] ??
        const Rect.fromLTWH(140, 140, 120, 120);
    final escala = math.min(
      size.width / recorte.width,
      size.height / recorte.height,
    );
    canvas.translate(
      (size.width - recorte.width * escala) / 2 - recorte.left * escala,
      (size.height - recorte.height * escala) / 2 - recorte.top * escala,
    );
    canvas.scale(escala);
    _pintarOrgano(canvas, id);
  }

  @override
  bool shouldRepaint(_PintorIconoOrgano old) => old.id != id;
}

/// El cuerpo con sus zonas. Se puede soltar un órgano en una zona o tocarla.
/// Con [etiquetas] en falso es solo el dibujo (para acompañar una pregunta).
class CuerpoHerbario extends StatefulWidget {
  const CuerpoHerbario({
    required this.organosNivel,
    required this.colocados,
    required this.zonaDestacada,
    required this.aciertoZona,
    this.opciones = const [],
    this.onColocarEnZona,
    this.bloqueado = false,
    this.etiquetas = true,
    this.resaltado,
    this.enfoque,
    super.key,
  });

  /// Para acercar el dibujo a una zona (`cabeza`, `pecho`…) en vez de
  /// enseñar el cuerpo entero.
  final String? enfoque;

  final List<String> organosNivel;
  final Set<String> colocados;
  final String? zonaDestacada;
  final bool aciertoZona;
  final List<Opcion> opciones;
  final void Function(String zonaId, {String? organoArrastrado})?
  onColocarEnZona;
  final bool bloqueado;
  final bool etiquetas;

  /// Órgano que se rodea con un halo (el de la pregunta que se contesta).
  final String? resaltado;

  @override
  State<CuerpoHerbario> createState() => _CuerpoHerbarioState();
}

class _CuerpoHerbarioState extends State<CuerpoHerbario> {
  String? _zonaEncima;

  /// Los órganos que ya estaban puestos al abrir el cuerpo no se animan.
  late final Set<String> _yaPuestos = {...widget.colocados};

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final vista = _vistaDe(widget.enfoque);
        final escala = math.min(
          c.maxWidth / vista.width,
          c.maxHeight / vista.height,
        );
        final dx =
            (c.maxWidth - vista.width * escala) / 2 - vista.left * escala;
        final dy =
            (c.maxHeight - vista.height * escala) / 2 - vista.top * escala;
        Rect escalar(Rect r) => Rect.fromLTWH(
          dx + r.left * escala,
          dy + r.top * escala,
          r.width * escala,
          r.height * escala,
        );
        final zonas = {for (final o in widget.opciones) o.id};
        final zonaActiva = _zonaEncima ?? widget.zonaDestacada;
        _PintorCuerpo pintar(_CapaAtlas capa) => _PintorCuerpo(
          vista: vista,
          zonaActiva: zonaActiva,
          acierto: _zonaEncima == null && widget.aciertoZona,
          guias: widget.etiquetas ? zonas : const {},
          capa: capa,
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRect(
                child: IlustracionEstatica.pintada(
                  grupo: 'cuerpo',
                  id: 'atlas-silueta',
                  marco: escalar(Offset.zero & lienzoCuerpo),
                  pintor: pintar(_CapaAtlas.completa),
                  fondo: pintar(_CapaAtlas.fondo),
                  capa: pintar(_CapaAtlas.guias),
                ),
              ),
            ),
            for (final id in _ordenCapas)
              if (widget.organosNivel.contains(id) &&
                  widget.colocados.contains(id))
                Positioned.fromRect(
                  key: ValueKey('organo-en-cuerpo-$id'),
                  rect: escalar(_sitiosOrgano[id]!),
                  child: _OrganoColocado(
                    id: id,
                    animar: !_yaPuestos.contains(id),
                    resaltado:
                        widget.resaltado == id && _conIlustracion.contains(id),
                  ),
                ),
            if (widget.etiquetas)
              for (final opcion in widget.opciones)
                Positioned.fromRect(
                  rect: escalar(
                    _zonasCuerpo[opcion.id] ??
                        const Rect.fromLTWH(26, 4, 348, 100),
                  ),
                  child: _zona(opcion),
                ),
          ],
        );
      },
    );
  }

  Widget _zona(Opcion opcion) {
    final colocadosZona = widget.colocados
        .where((id) => _zonaDe(id) == opcion.id)
        .length;
    final destacada = widget.zonaDestacada == opcion.id;
    final colores = context.coloresNaturales;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        if (widget.bloqueado) return false;
        if (_zonaEncima != opcion.id) setState(() => _zonaEncima = opcion.id);
        return true;
      },
      onLeave: (_) {
        if (_zonaEncima == opcion.id) setState(() => _zonaEncima = null);
      },
      onAcceptWithDetails: (d) {
        setState(() => _zonaEncima = null);
        widget.onColocarEnZona?.call(opcion.id, organoArrastrado: d.data);
      },
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty || _zonaEncima == opcion.id;
        final borde = encima
            ? const Color(0xFF0284C7)
            : destacada
            ? (widget.aciertoZona
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFF59E0B))
            : const Color(0xFF94A3B8);
        final fondo = encima
            ? const Color(0xFFE0F2FE)
            : destacada
            ? (widget.aciertoZona
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEF3C7))
            : Colors.white.withValues(alpha: .94);
        return Material(
          color: colores.superficie(Colors.transparent),
          child: InkWell(
            key: Key('sitio-${opcion.id}'),
            borderRadius: BorderRadius.circular(18),
            onTap: widget.bloqueado
                ? null
                : () => widget.onColocarEnZona?.call(opcion.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Align(
                alignment: _zonasIzquierda.contains(opcion.id)
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: AnimatedScale(
                  scale: encima ? 1.07 : 1,
                  duration: duracionSeleccionPaso(context),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 132),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colores.superficie(fondo),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: colores.borde(borde),
                          width: 1.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colores.sombra(const Color(0x18000000)),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            encima
                                ? Icons.add_circle_rounded
                                : Icons.place_rounded,
                            size: 15,
                            color: colores.contenido(const Color(0xFF0369A1)),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Texto(
                                  opcion.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                    color: colores.contenido(
                                      const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                // Solo lo que ya se ha puesto: cuántos
                                // faltan en cada zona daría la respuesta.
                                if (colocadosZona > 0)
                                  Texto(
                                    '✓ $colocadosZona en su sitio',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: colores.contenido(
                                        const Color(0xFF15803D),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _zonaDe(String organo) => switch (organo) {
  'cerebro' => 'cabeza',
  'corazon' || 'pulmones' => 'pecho',
  'esqueleto' => 'extremidades',
  _ => 'barriga',
};

/// Un órgano ya puesto: aparece creciendo un poco, salvo con movimiento
/// reducido o si ya estaba al abrir el cuerpo.
class _OrganoColocado extends StatelessWidget {
  const _OrganoColocado({
    required this.id,
    required this.animar,
    required this.resaltado,
  });

  final String id;
  final bool animar;
  final bool resaltado;

  @override
  Widget build(BuildContext context) {
    final dibujo = _conIlustracion.contains(id)
        ? arteWebp(id)
        : IlustracionEstatica.pintada(
            grupo: 'cuerpo',
            id: '$id-sitio',
            ajuste: BoxFit.fill,
            pintor: _PintorOrganoEnSitio(id),
          );
    final conHalo = resaltado
        ? DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFF3B0).withValues(alpha: .75),
                  blurRadius: 16,
                ),
              ],
            ),
            child: dibujo,
          )
        : dibujo;
    final quieto = !animar || MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: quieto ? 1 : 0, end: 1),
        duration: Duration(milliseconds: quieto ? 0 : 420),
        curve: Curves.easeOutBack,
        builder: (context, t, hijo) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: .7 + .3 * t, child: hijo),
        ),
        child: conHalo,
      ),
    );
  }
}

/// Pinta un órgano de código en su recuadro del cuerpo.
class _PintorOrganoEnSitio extends CustomPainter {
  const _PintorOrganoEnSitio(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final sitio = _sitiosOrgano[id]!;
    canvas.scale(size.width / sitio.width, size.height / sitio.height);
    canvas.translate(-sitio.left, -sitio.top);
    _pintarOrgano(canvas, id);
  }

  @override
  bool shouldRepaint(_PintorOrganoEnSitio old) => old.id != id;
}

/// La parte del lienzo que se ve al acercarse a una zona.
Rect _vistaDe(String? zona) => switch (zona) {
  'cabeza' => const Rect.fromLTWH(110, 0, 180, 136),
  'pecho' => const Rect.fromLTWH(100, 112, 200, 132),
  'barriga' => const Rect.fromLTWH(100, 212, 200, 132),
  _ => Offset.zero & lienzoCuerpo,
};

enum _CapaAtlas { completa, fondo, guias }

class _PintorCuerpo extends CustomPainter {
  const _PintorCuerpo({
    required this.vista,
    required this.zonaActiva,
    required this.acierto,
    required this.guias,
    required this.capa,
  });

  final Rect vista;
  final String? zonaActiva;
  final bool acierto;
  final Set<String> guias;
  final _CapaAtlas capa;

  @override
  void paint(Canvas canvas, Size size) {
    if (capa != _CapaAtlas.guias) _fondo(canvas, size);
    canvas.clipRect(Offset.zero & size);
    final escala = math.min(
      size.width / vista.width,
      size.height / vista.height,
    );
    canvas.translate(
      (size.width - vista.width * escala) / 2 - vista.left * escala,
      (size.height - vista.height * escala) / 2 - vista.top * escala,
    );
    canvas.scale(escala);
    // Las extremidades brillan por detrás; las demás zonas, por encima.
    if (capa != _CapaAtlas.guias && zonaActiva == 'extremidades') _halo(canvas);
    if (capa == _CapaAtlas.completa) _cuerpo(canvas);
    if (capa != _CapaAtlas.fondo) {
      _guias(canvas);
      if (zonaActiva != 'extremidades') _halo(canvas);
    }
  }

  void _fondo(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFDFBF6), Color(0xFFF2ECE1)],
        ).createShader(rect),
    );
    final rejilla = Paint()
      ..color = const Color(0xFFE2D9C5).withValues(alpha: .45)
      ..strokeWidth = 1;
    for (var x = 28.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), rejilla);
    }
    for (var y = 28.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rejilla);
    }
  }

  void _cuerpo(Canvas canvas) {
    // Sombra en el suelo.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(200, 428), width: 170, height: 16),
      Paint()..color = const Color(0xFFD5CCB8).withValues(alpha: .6),
    );

    // Piernas y pies.
    for (final pierna in _piernas) {
      final tubo = _tubo(pierna);
      canvas.drawPath(tubo, _trazo(_bordePiel, 33));
      canvas.drawPath(tubo, _trazo(_piel.last, 29));
      canvas.drawPath(tubo.shift(const Offset(-3, 0)), _trazo(_piel.first, 16));
      final tobillo = pierna.last;
      final haciaFuera = tobillo.dx < 200 ? -1.0 : 1.0;
      final pie = Path()
        ..addOval(
          Rect.fromCenter(
            center: tobillo.translate(haciaFuera * 6, 12),
            width: 38,
            height: 16,
          ),
        );
      _rellenar(canvas, pie, _piel, borde: _bordePiel, sombra: false);
    }

    // Brazos y manos.
    for (final brazo in _brazos) {
      final tubo = _tubo(brazo);
      canvas.drawPath(tubo, _trazo(_bordePiel, 27));
      canvas.drawPath(tubo, _trazo(_piel.last, 23));
      canvas.drawPath(tubo.shift(const Offset(-2, 0)), _trazo(_piel.first, 12));
      final muneca = brazo.last;
      final haciaFuera = muneca.dx < 200 ? -1.0 : 1.0;
      final mano = Path()
        ..addOval(
          Rect.fromCenter(
            center: muneca.translate(haciaFuera * 2, 16),
            width: 24,
            height: 28,
          ),
        )
        ..addOval(
          Rect.fromCenter(
            center: muneca.translate(-haciaFuera * 11, 10),
            width: 9,
            height: 15,
          ),
        );
      _rellenar(canvas, mano, _piel, borde: _bordePiel, sombra: false);
    }

    // Cuello y tronco.
    final cuello = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(184, 100, 32, 36),
          const Radius.circular(10),
        ),
      );
    _rellenar(canvas, cuello, _piel, borde: _bordePiel, sombra: false);
    final tronco = Path()
      ..moveTo(186, 126)
      ..cubicTo(172, 133, 154, 132, 146, 146)
      ..cubicTo(137, 162, 138, 188, 142, 214)
      ..cubicTo(145, 238, 141, 264, 140, 290)
      ..cubicTo(140, 318, 170, 332, 200, 332)
      ..cubicTo(230, 332, 260, 318, 260, 290)
      ..cubicTo(259, 264, 255, 238, 258, 214)
      ..cubicTo(262, 188, 263, 162, 254, 146)
      ..cubicTo(246, 132, 228, 133, 214, 126)
      ..close();
    _rellenar(canvas, tronco, _piel, borde: _bordePiel);

    // La lámina abierta del tronco.
    final ventana = RRect.fromRectAndRadius(
      const Rect.fromLTWH(150, 134, 100, 192),
      const Radius.circular(42),
    );
    canvas.drawRRect(
      ventana,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6EE), Color(0xFFF9E3D2)],
        ).createShader(ventana.outerRect),
    );
    canvas.save();
    canvas.clipRRect(ventana);
    // Costillas y esternón, muy suaves, para que se vea el pecho.
    final hueso = _trazo(const Color(0xFFE9D7C3), 3.2);
    canvas.drawLine(const Offset(200, 138), const Offset(200, 214), hueso);
    for (var i = 0; i < 6; i++) {
      final y = 146.0 + i * 14;
      for (final lado in [-1.0, 1.0]) {
        final costilla = Path()
          ..moveTo(200, y)
          ..quadraticBezierTo(200 + lado * 40, y - 4, 200 + lado * 52, y + 14);
        canvas.drawPath(costilla, hueso);
      }
    }
    // La columna, detrás de la barriga.
    for (var y = 236.0; y < 326; y += 13) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(200, y), width: 16, height: 9),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFEBDCCB),
      );
    }
    canvas.restore();
    canvas.drawRRect(ventana, _trazo(const Color(0xFFD9A784), 2));
    // El diafragma separa el pecho de la barriga.
    final diafragma = Path()
      ..moveTo(152, 234)
      ..quadraticBezierTo(200, 210, 248, 234);
    canvas.drawPath(
      diafragma,
      _trazo(const Color(0xFFD08C6A).withValues(alpha: .75), 2.4),
    );

    // Cabeza.
    for (final x in [146.0, 254.0]) {
      final oreja = Path()
        ..addOval(
          Rect.fromCenter(center: Offset(x, 66), width: 16, height: 24),
        );
      _rellenar(canvas, oreja, _piel, borde: _bordePiel, sombra: false);
    }
    final cabeza = Path()
      ..addOval(
        Rect.fromCenter(center: const Offset(200, 60), width: 108, height: 112),
      );
    _rellenar(canvas, cabeza, _piel, borde: _bordePiel);
    // Pelo alrededor de la ventana del cráneo.
    final pelo = Path()
      ..moveTo(148, 64)
      ..cubicTo(142, 22, 176, 2, 200, 4)
      ..cubicTo(224, 2, 258, 22, 252, 64)
      ..cubicTo(246, 50, 240, 44, 232, 42)
      ..lineTo(168, 42)
      ..cubicTo(160, 44, 154, 50, 148, 64)
      ..close();
    _rellenar(
      canvas,
      pelo,
      const [Color(0xFF9A6234), Color(0xFF6B3E1E)],
      borde: const Color(0xFF4A2A12),
      sombra: false,
    );
    final craneo = Rect.fromCenter(
      center: const Offset(200, 48),
      width: 92,
      height: 62,
    );
    canvas.drawOval(craneo, Paint()..color = const Color(0xFFFFF6EE));
    canvas.drawOval(craneo, _trazo(const Color(0xFFD9A784), 1.8));
    // Cara.
    for (final x in [182.0, 218.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 90), width: 7, height: 9),
        Paint()..color = const Color(0xFF3B2A20),
      );
      canvas.drawCircle(
        Offset(x + 1.2, 88.5),
        1.4,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(x + (x < 200 ? -8 : 8), 99),
        6,
        Paint()..color = const Color(0xFFF59E9E).withValues(alpha: .45),
      );
    }
    final sonrisa = Path()
      ..moveTo(191, 101)
      ..quadraticBezierTo(200, 108, 209, 101);
    canvas.drawPath(sonrisa, _trazo(const Color(0xFF8A4B2E), 2.2));
  }

  void _guias(Canvas canvas) {
    final linea = _trazo(const Color(0xFF64748B).withValues(alpha: .5), 1.5);
    final punto = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: .7);
    void guia(Offset desde, Offset hasta) {
      canvas.drawLine(desde, hasta, linea);
      canvas.drawCircle(hasta, 3, punto);
    }

    if (guias.contains('cabeza')) {
      guia(const Offset(112, 56), const Offset(156, 56));
    }
    if (guias.contains('pecho')) {
      guia(const Offset(290, 176), const Offset(246, 176));
    }
    if (guias.contains('barriga')) {
      guia(const Offset(112, 280), const Offset(152, 280));
    }
    if (guias.contains('extremidades')) {
      guia(const Offset(290, 380), const Offset(226, 380));
    }
  }

  void _halo(Canvas canvas) {
    final zona = zonaActiva;
    if (zona == null) return;
    final color = acierto ? const Color(0xFF22C55E) : const Color(0xFF38BDF8);
    final relleno = Paint()..color = color.withValues(alpha: .1);
    final borde = _trazo(color, 3.2);
    switch (zona) {
      case 'cabeza':
        final r = Rect.fromCenter(
          center: const Offset(200, 60),
          width: 118,
          height: 122,
        );
        canvas.drawOval(r, relleno);
        canvas.drawOval(r, borde);
      case 'pecho' || 'barriga':
        final r = RRect.fromRectAndRadius(
          zona == 'pecho'
              ? const Rect.fromLTWH(142, 128, 116, 104)
              : const Rect.fromLTWH(142, 234, 116, 96),
          const Radius.circular(28),
        );
        canvas.drawRRect(r, relleno);
        canvas.drawRRect(r, borde);
      case 'extremidades':
        for (final tubo in [..._brazos, ..._piernas].map(_tubo)) {
          canvas.drawPath(tubo, _trazo(color.withValues(alpha: .35), 48));
          canvas.drawPath(tubo, _trazo(color, 38));
        }
    }
  }

  @override
  bool shouldRepaint(_PintorCuerpo old) =>
      old.vista != vista ||
      old.zonaActiva != zonaActiva ||
      old.acierto != acierto ||
      old.capa != capa ||
      !setEquals(old.guias, guias);
}

// --- Los órganos pintados con código, en coordenadas del lienzo ---

/// Pinta en su sitio del lienzo [lienzoCuerpo] uno de los órganos dibujados
/// con código (hígado, riñones con su vejiga, y músculos y huesos de brazos y
/// piernas). Lo usa el escáner del laboratorio.
void pintarOrganoCuerpo(Canvas canvas, String id) => _pintarOrgano(canvas, id);

void _pintarOrgano(Canvas canvas, String id) {
  switch (id) {
    case 'higado':
      _higado(canvas);
    case 'rinones':
      _rinones(canvas);
    case 'esqueleto':
      _huesosYMusculos(canvas);
  }
}

void _higado(Canvas canvas) {
  // Vesícula biliar, asomando por debajo.
  final vesicula = Path()
    ..addOval(
      Rect.fromCenter(center: const Offset(184, 262), width: 12, height: 16),
    );
  _rellenar(
    canvas,
    vesicula,
    const [Color(0xFF86EFAC), Color(0xFF16A34A)],
    borde: const Color(0xFF14532D),
    sombra: false,
    grosor: 1.8,
  );
  // El hígado: un lóbulo grande a la derecha del cuerpo (izquierda del
  // dibujo) que se estrecha hacia el otro lado.
  final higado = Path()
    ..moveTo(150, 238)
    ..cubicTo(158, 226, 198, 224, 222, 232)
    ..cubicTo(228, 235, 226, 242, 216, 246)
    ..cubicTo(198, 254, 174, 266, 158, 266)
    ..cubicTo(146, 264, 144, 248, 150, 238)
    ..close();
  _rellenar(canvas, higado, const [
    Color(0xFFC8645A),
    Color(0xFF9E3B33),
    Color(0xFF7A2A24),
  ], borde: const Color(0xFF4A1410));
  // La separación entre los dos lóbulos y un brillo.
  final lobulos = Path()
    ..moveTo(196, 231)
    ..quadraticBezierTo(192, 244, 182, 256);
  canvas.drawPath(lobulos, _trazo(const Color(0xFF5E1D18), 1.8));
  final brillo = Path()
    ..moveTo(160, 238)
    ..quadraticBezierTo(172, 232, 188, 233);
  canvas.drawPath(brillo, _trazo(Colors.white.withValues(alpha: .45), 2.6));
}

void _rinones(Canvas canvas) {
  for (final lado in [-1.0, 1.0]) {
    final c = Offset(200 + lado * 40, 282);
    // El uréter baja del riñón a la vejiga.
    final ureter = Path()
      ..moveTo(c.dx - lado * 8, c.dy + 4)
      ..cubicTo(
        c.dx - lado * 14,
        c.dy + 20,
        200 + lado * 12,
        300,
        200 + lado * 8,
        314,
      );
    canvas.drawPath(ureter, _trazo(const Color(0xFFB45309), 4.4));
    canvas.drawPath(ureter, _trazo(const Color(0xFFFDE68A), 2.4));
    // Forma de alubia con la muesca hacia la columna.
    final hacia = -lado;
    final rinon = Path()
      ..moveTo(c.dx + hacia * 4, c.dy - 18)
      ..cubicTo(
        c.dx - hacia * 18,
        c.dy - 22,
        c.dx - hacia * 18,
        c.dy + 22,
        c.dx + hacia * 4,
        c.dy + 18,
      )
      ..cubicTo(
        c.dx + hacia * 13,
        c.dy + 14,
        c.dx + hacia * 12,
        c.dy + 6,
        c.dx + hacia * 6,
        c.dy,
      )
      ..cubicTo(
        c.dx + hacia * 12,
        c.dy - 6,
        c.dx + hacia * 13,
        c.dy - 14,
        c.dx + hacia * 4,
        c.dy - 18,
      )
      ..close();
    _rellenar(canvas, rinon, const [
      Color(0xFFE27D63),
      Color(0xFFB5452F),
      Color(0xFF8C2F20),
    ], borde: const Color(0xFF4E160D));
    // La pelvis renal, más clara, donde nace el uréter.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + hacia * 2, c.dy),
        width: 8,
        height: 12,
      ),
      Paint()..color = const Color(0xFFF6C1A8),
    );
  }
  // La vejiga, abajo del todo.
  final vejiga = Path()
    ..moveTo(188, 312)
    ..quadraticBezierTo(200, 306, 212, 312)
    ..quadraticBezierTo(218, 324, 200, 330)
    ..quadraticBezierTo(182, 324, 188, 312)
    ..close();
  _rellenar(
    canvas,
    vejiga,
    const [Color(0xFFFEF08A), Color(0xFFF59E0B)],
    borde: const Color(0xFF92400E),
    sombra: false,
    grosor: 2,
  );
}

/// Los huesos de brazos y piernas sobre sus músculos.
void _huesosYMusculos(Canvas canvas) {
  const musculo = [Color(0xFFF19A8E), Color(0xFFD4574A)];
  const bordeMusculo = Color(0xFF8E2A22);
  void vientre(Offset a, Offset b, double ancho) {
    final centro = Offset.lerp(a, b, .5)!;
    final d = b - a;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(math.atan2(d.dy, d.dx));
    final p = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: d.distance * .92,
          height: ancho,
        ),
      );
    _rellenar(
      canvas,
      p,
      musculo,
      borde: bordeMusculo,
      sombra: false,
      grosor: 1.4,
    );
    // Las fibras.
    for (final y in [-ancho * .22, 0.0, ancho * .22]) {
      canvas.drawLine(
        Offset(-d.distance * .3, y),
        Offset(d.distance * .3, y),
        _trazo(const Color(0xFFB8433A).withValues(alpha: .55), 1),
      );
    }
    canvas.restore();
  }

  void hueso(Offset a, Offset b, double grosor) {
    canvas.drawLine(a, b, _trazo(const Color(0xFF64748B), grosor + 3));
    canvas.drawLine(a, b, _trazo(const Color(0xFFF8FAFC), grosor));
    final d = (b - a) / (b - a).distance;
    final normal = Offset(-d.dy, d.dx);
    for (final extremo in [a, b]) {
      for (final s in [-1.0, 1.0]) {
        final c = extremo + normal * (grosor * .45 * s);
        canvas.drawCircle(
          c,
          grosor * .55,
          Paint()..color = const Color(0xFF64748B),
        );
      }
      for (final s in [-1.0, 1.0]) {
        final c = extremo + normal * (grosor * .45 * s);
        canvas.drawCircle(
          c,
          grosor * .38,
          Paint()..color = const Color(0xFFF8FAFC),
        );
      }
    }
  }

  for (final brazo in _brazos) {
    final (hombro, codo, muneca) = (brazo[0], brazo[1], brazo[2]);
    vientre(hombro, codo, 15);
    vientre(codo, muneca, 12);
    hueso(
      Offset.lerp(hombro, codo, .08)!,
      Offset.lerp(hombro, codo, .92)!,
      5.5,
    );
    final d = (muneca - codo) / (muneca - codo).distance;
    final n = Offset(-d.dy, d.dx) * 2.6;
    for (final s in [-1.0, 1.0]) {
      hueso(
        Offset.lerp(codo, muneca, .12)! + n * s,
        Offset.lerp(codo, muneca, .92)! + n * s,
        3,
      );
    }
  }
  for (final pierna in _piernas) {
    final (cadera, rodilla, tobillo) = (pierna[0], pierna[1], pierna[2]);
    vientre(cadera, rodilla, 20);
    vientre(rodilla, tobillo, 15);
    hueso(
      Offset.lerp(cadera, rodilla, .06)!,
      Offset.lerp(cadera, rodilla, .9)!,
      7,
    );
    final d = (tobillo - rodilla) / (tobillo - rodilla).distance;
    final n = Offset(-d.dy, d.dx) * 3.2;
    hueso(
      Offset.lerp(rodilla, tobillo, .14)! - n,
      Offset.lerp(rodilla, tobillo, .94)! - n,
      5,
    );
    hueso(
      Offset.lerp(rodilla, tobillo, .18)! + n * 1.4,
      Offset.lerp(rodilla, tobillo, .9)! + n * 1.4,
      2.6,
    );
    // La rótula.
    canvas.drawCircle(rodilla, 5.5, Paint()..color = const Color(0xFF64748B));
    canvas.drawCircle(rodilla, 4, Paint()..color = const Color(0xFFF8FAFC));
  }
}
