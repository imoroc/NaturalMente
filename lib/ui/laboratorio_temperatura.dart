import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/temperatura.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';

// «Grupos de animales» (Difícil): un día con dos termómetros.
//
// Al elegir un animal pasa un día entero: el sol cruza el cielo y dos
// termómetros grandes enseñan, a cada hora, los grados del aire (o del agua)
// y los del animal. Cada hora queda apuntada en la gráfica, en azul el aire o
// el agua y en rojo el animal. No hay que medir a mano: basta con mirar si la
// línea roja va recta o sube y baja con la azul. Las horas se pueden volver a
// mirar una a una, y la cámara térmica pinta lo caliente que está cada cosa.

const _rojo = Color(0xFFDC2626);
const _azul = Color(0xFF0284C7);

/// Alto con el que el diario de temperaturas cabe sin desplazarse: la
/// escena y la gráfica se encogen hasta aquí.
const alturaMinimaTemperatura = 520.0;

class LaboratorioTemperatura extends StatefulWidget {
  const LaboratorioTemperatura({
    super.key,
    required this.opciones,
    required this.retos,
    required this.respuestas,
    required this.seleccionado,
    this.sitioElegido,
    required this.lugarAcertado,
    this.bloqueado = false,
    required this.alSeleccionar,
    required this.alAsignar,
  });

  final List<Opcion> opciones;
  final List<Reto> retos;
  final Map<String, String> respuestas;
  final String seleccionado;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;
  final ValueChanged<String> alSeleccionar;
  final void Function(String retoId, String sitioId) alAsignar;

  @override
  State<LaboratorioTemperatura> createState() => _LaboratorioTemperaturaState();
}

class _LaboratorioTemperaturaState extends State<LaboratorioTemperatura>
    with SingleTickerProviderStateMixin {
  /// Lo apuntado de cada animal, por hora.
  final _medidas = <String, Map<int, ({int medio, int cuerpo})>>{};
  int _hora = horasTemperatura.first;
  bool _termica = false;

  /// El día que pasa solo al elegir un animal.
  late final AnimationController _dia =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3200),
        )
        ..addListener(_avanzarDia)
        ..addStatusListener((_) {
          if (mounted) setState(() {});
        });

  Reto get _reto => widget.retos.firstWhere(
    (r) => r.id == widget.seleccionado,
    orElse: () => widget.retos.first,
  );

  Map<int, ({int medio, int cuerpo})> get _deEste =>
      _medidas[_reto.id] ?? const {};

  bool get _diaCompleto => _deEste.length == horasTemperatura.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _verDia();
    });
  }

  @override
  void didUpdateWidget(covariant LaboratorioTemperatura oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Al repetir el nivel se empieza el diario de cero.
    if (widget.respuestas.isEmpty && oldWidget.respuestas.isNotEmpty) {
      _medidas.clear();
      _termica = false;
      _verDia();
    } else if (widget.seleccionado != oldWidget.seleccionado && !_diaCompleto) {
      _verDia();
    }
  }

  @override
  void dispose() {
    _dia.dispose();
    super.dispose();
  }

  void _apuntar(int hora) {
    if (!animalesTemperatura.containsKey(_reto.id)) return;
    _medidas.putIfAbsent(_reto.id, () => {})[hora] = medirTemperatura(
      _reto.id,
      hora,
    );
  }

  /// Pasa el día: una hora detrás de otra, apuntando cada una.
  void _verDia() {
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        for (final h in horasTemperatura) {
          _apuntar(h);
        }
        _hora = 14;
      });
      return;
    }
    setState(() {
      _hora = horasTemperatura.first;
      _apuntar(_hora);
    });
    _dia.forward(from: 0);
  }

  void _avanzarDia() {
    final i = (_dia.value * (horasTemperatura.length - 1)).round();
    final hora = horasTemperatura[i];
    if (hora == _hora && _deEste.containsKey(hora)) return;
    setState(() {
      _hora = hora;
      _apuntar(hora);
    });
  }

  void _elegirHora(int hora) {
    _dia.stop();
    setState(() {
      _hora = hora;
      _apuntar(hora);
    });
  }

  void _decidir(String sitio) {
    if (widget.bloqueado) return;
    widget.alAsignar(_reto.id, sitio);
  }

  String _nombreMedio(BuildContext context) =>
      switch (animalesTemperatura[_reto.id]?.medio) {
        MedioTemperatura.arroyo => context.traducir('Agua del arroyo'),
        MedioTemperatura.charca => context.traducir('Agua de la charca'),
        _ => context.traducir('Aire'),
      };

  String _nota(BuildContext context) {
    String t(String s) => context.traducir(s);
    final ahora = _deEste[_hora];
    final lectura = ahora == null
        ? ''
        : '${_horaTexto(_hora)} · ${_nombreMedio(context)}: ${ahora.medio} °C · '
              '${t(_reto.nombre)}: ${ahora.cuerpo} °C. ';
    if (_dia.isAnimating) {
      return '$lectura${t('Mira cómo cambian los dos termómetros a lo largo del día.')}';
    }
    if (!_diaCompleto) {
      return '$lectura${t('Toca otras horas del día para ver si cambia.')}';
    }
    return '$lectura${t('Mira la gráfica: ¿la línea roja va recta o sube y baja con la azul?')}';
  }

  @override
  Widget build(BuildContext context) {
    final reto = _reto;
    final colores = context.coloresNaturales;
    final medida = animalesTemperatura.containsKey(reto.id)
        ? medirTemperatura(reto.id, _hora)
        : (medio: 15, cuerpo: 15);
    final reducido = MediaQuery.disableAnimationsOf(context);

    // Con altura de sobra, la escena y la gráfica se reparten el hueco; si
    // no, cada una tiene su alto fijo y el conjunto se desplaza.
    Widget contenido({required bool flexible}) => Column(
      mainAxisSize: flexible ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Los animales del nivel.
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final r in widget.retos)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _Pastilla(
                    clave: Key('pieza-${r.id}'),
                    icono: widget.respuestas.containsKey(r.id)
                        ? Icons.check_circle_rounded
                        : null,
                    texto: context.traducir(r.nombre),
                    elegida: r.id == reto.id,
                    alTocar: widget.bloqueado
                        ? null
                        : () => widget.alSeleccionar(r.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 2. La escena con los dos termómetros.
        _alto(
          flexible: flexible,
          alto: 210,
          flex: 5,
          child: _Escena(
            reto: reto,
            hora: _hora,
            termica: _termica,
            medio: medida.medio,
            cuerpo: medida.cuerpo,
            nombreMedio: _nombreMedio(context),
            reducido: reducido,
          ),
        ),
        const SizedBox(height: 6),

        // 3. La hora del día: se puede volver a mirar cualquiera.
        Row(
          children: [
            for (final h in horasTemperatura) ...[
              if (h != horasTemperatura.first) const SizedBox(width: 4),
              Expanded(
                child: _Pastilla(
                  clave: Key('hora-$h'),
                  icono: _iconoHora(h),
                  texto: '$h h',
                  elegida: h == _hora,
                  alTocar: () => _elegirHora(h),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),

        // 4. La gráfica del día.
        _alto(
          flexible: flexible,
          alto: 150,
          flex: 3,
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 6, 8, 4),
            decoration: BoxDecoration(
              color: colores.superficie(Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colores.borde(const Color(0xFFCBD5E1)),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CustomPaint(
                    key: const Key('grafica-temperatura'),
                    painter: PintorGraficaTemperatura(
                      medidas: _deEste,
                      hora: _hora,
                      texto: colores.contenido(const Color(0xFF475569)),
                      rejilla: colores.borde(const Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  children: [
                    _Leyenda(color: _azul, texto: _nombreMedio(context)),
                    _Leyenda(
                      color: _rojo,
                      texto: context.traducir(reto.nombre),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),

        // 5. Volver a ver el día y la cámara térmica.
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('ver-dia'),
                onPressed: widget.bloqueado || _dia.isAnimating
                    ? null
                    : _verDia,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: Text(
                  context.traducir('Ver el día'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('camara-termica'),
                onPressed: () => setState(() => _termica = !_termica),
                style: OutlinedButton.styleFrom(
                  backgroundColor: _termica
                      ? colores.superficie(const Color(0xFFFFEDD5))
                      : null,
                ),
                icon: Icon(
                  _termica
                      ? Icons.visibility_off_rounded
                      : Icons.camera_rounded,
                  size: 18,
                ),
                label: Text(
                  context.traducir('Cámara térmica'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // 6. La nota del diario.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _nota(context),
            key: const Key('nota-temperatura'),
            style: TextStyle(
              fontSize: 12.5,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: colores.contenido(const Color(0xFF334155)),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // 7. La decisión.
        SizedBox(
          height: 68,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < widget.opciones.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _tarjeta(context, widget.opciones[i])),
              ],
            ],
          ),
        ),
      ],
    );
    // Si le dan una altura fija, se desplaza por dentro; si no, ocupa lo
    // que necesita.
    return LayoutBuilder(
      builder: (context, c) => !c.hasBoundedHeight
          ? contenido(flexible: false)
          : c.maxHeight >= alturaMinimaTemperatura
          ? contenido(flexible: true)
          : SingleChildScrollView(child: contenido(flexible: false)),
    );
  }

  Widget _alto({
    required bool flexible,
    required double alto,
    required int flex,
    required Widget child,
  }) => flexible
      ? Expanded(flex: flex, child: child)
      : SizedBox(height: alto, child: child);

  Widget _tarjeta(BuildContext context, Opcion opcion) {
    final elegido = widget.sitioElegido == opcion.id;
    final acertado = elegido && widget.lugarAcertado;
    return TarjetaJuego(
      claveAccion: Key('sitio-${opcion.id}'),
      onTap: widget.bloqueado ? null : () => _decidir(opcion.id),
      radio: 16,
      destacada: acertado || elegido,
      fondo: acertado
          ? const Color(0xFFDCFCE7)
          : elegido
          ? const Color(0xFFFEF3C7)
          : Colors.white,
      borde: acertado
          ? const Color(0xFF16A34A)
          : elegido
          ? const Color(0xFFD97706)
          : const Color(0xFF94A3B8),
      child: Center(
        child: Text(
          context.traducir(opcion.nombre),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: context.coloresNaturales.contenido(const Color(0xFF0F172A)),
          ),
        ),
      ),
    );
  }
}

String _horaTexto(int h) => '$h h';

IconData _iconoHora(int h) => switch (h) {
  6 => Icons.wb_twilight_rounded,
  10 || 14 => Icons.wb_sunny_rounded,
  18 => Icons.wb_twilight_rounded,
  _ => Icons.nightlight_round,
};

/// Un botón redondeado pequeño: un animal o una hora.
class _Pastilla extends StatelessWidget {
  const _Pastilla({
    required this.clave,
    required this.texto,
    required this.elegida,
    required this.alTocar,
    this.icono,
  });

  final Key clave;
  final String texto;
  final bool elegida;
  final VoidCallback? alTocar;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = elegida ? Colors.white : const Color(0xFF1E293B);
    return Material(
      color: colores.superficie(
        elegida ? const Color(0xFF0284C7) : const Color(0xFFF1F5F9),
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: colores.borde(
            elegida ? const Color(0xFF0369A1) : const Color(0xFFCBD5E1),
          ),
          width: 1.5,
        ),
      ),
      child: InkWell(
        key: clave,
        customBorder: const StadiumBorder(),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 15, color: colores.contenido(color)),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colores.contenido(color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.color, required this.texto});

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 3),
      Flexible(
        child: Text(
          texto,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: context.coloresNaturales.contenido(const Color(0xFF334155)),
          ),
        ),
      ),
    ],
  );
}

/// El animal en su sitio, a la hora elegida, entre dos termómetros: el del
/// aire (o el agua), a la izquierda, y el del animal, a la derecha.
class _Escena extends StatelessWidget {
  const _Escena({
    required this.reto,
    required this.hora,
    required this.termica,
    required this.medio,
    required this.cuerpo,
    required this.nombreMedio,
    required this.reducido,
  });

  final Reto reto;
  final int hora;
  final bool termica;
  final int medio;
  final int cuerpo;
  final String nombreMedio;
  final bool reducido;

  @override
  Widget build(BuildContext context) {
    final habitat =
        animalesTemperatura[reto.id]?.medio ?? MedioTemperatura.aire;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: LayoutBuilder(
        builder: (context, c) {
          final lado = math.min(c.maxHeight * .58, c.maxWidth * .4);
          Widget animal = DibujoNuevoJuego(id: reto.id, tamano: lado);
          if (termica) {
            animal = ColorFiltered(
              colorFilter: ColorFilter.mode(
                colorTermico(cuerpo),
                BlendMode.srcIn,
              ),
              child: animal,
            );
          }
          final pintor = PintorEscenaTemperatura(
            hora: hora,
            habitat: habitat,
            termica: termica,
            medio: medio,
          );
          final paisaje = CustomPaint(size: Size.infinite, painter: pintor);
          return Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: reducido ? 0 : 300),
                  child: SizedBox.expand(
                    key: ValueKey((reto.id, hora, termica)),
                    child: termica
                        ? paisaje
                        : IlustracionEstatica(
                            grupo: 'temperatura',
                            id: reto.id,
                            ajuste: BoxFit.cover,
                            tinte: switch (hora) {
                              6 => const Color(0x507057A5),
                              18 => const Color(0x50FF8C4F),
                              22 => const Color(0xD0122042),
                              _ => null,
                            },
                            respaldo: paisaje,
                            sobreImagen: CustomPaint(
                              painter: PintorEscenaTemperatura(
                                hora: hora,
                                habitat: habitat,
                                termica: false,
                                medio: medio,
                                soloCielo: true,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              Align(alignment: const Alignment(0, .5), child: animal),
              Positioned(
                left: 6,
                top: 6,
                bottom: 6,
                width: 66,
                child: _Termometro(
                  clave: const Key('termometro-medio'),
                  grados: medio,
                  color: _azul,
                  etiqueta: nombreMedio,
                  reducido: reducido,
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                bottom: 6,
                width: 66,
                child: _Termometro(
                  clave: const Key('termometro-animal'),
                  grados: cuerpo,
                  color: _rojo,
                  etiqueta: context.traducir(reto.nombre),
                  reducido: reducido,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Un termómetro grande con su nombre arriba y los grados abajo.
class _Termometro extends StatelessWidget {
  const _Termometro({
    required this.clave,
    required this.grados,
    required this.color,
    required this.etiqueta,
    required this.reducido,
  });

  final Key clave;
  final int grados;
  final Color color;
  final String etiqueta;
  final bool reducido;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: clave,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white.withValues(alpha: .88)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: colores.contenido(color),
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: grados.toDouble()),
              duration: Duration(milliseconds: reducido ? 0 : 450),
              builder: (context, valor, _) => CustomPaint(
                size: Size.infinite,
                painter: _PintorTermometro(valor, color),
              ),
            ),
          ),
          Text(
            '$grados °C',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: colores.contenido(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _PintorTermometro extends CustomPainter {
  const _PintorTermometro(this.grados, this.color);

  final double grados;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ancho = math.min(size.width * .32, 16.0);
    final radio = ancho * .95;
    final cx = size.width / 2;
    final abajo = size.height - radio;
    final arriba = ancho / 2 + 2;
    final tubo = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - ancho / 2, arriba - ancho / 2, cx + ancho / 2, abajo),
      Radius.circular(ancho / 2),
    );
    final cristal = Paint()..color = const Color(0xFFF8FAFC);
    final borde = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(tubo, cristal);
    canvas.drawCircle(Offset(cx, abajo), radio, cristal);
    // Rayitas cada 10 grados.
    final alto = abajo - arriba;
    for (var g = 0; g <= 40; g += 10) {
      final y = abajo - alto * g / 45;
      canvas.drawLine(
        Offset(cx + ancho / 2, y),
        Offset(cx + ancho / 2 + 5, y),
        borde,
      );
    }
    final nivel = abajo - alto * (grados.clamp(0, 45) / 45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - ancho * .28, nivel, cx + ancho * .28, abajo),
        Radius.circular(ancho * .28),
      ),
      Paint()..color = color,
    );
    canvas.drawCircle(Offset(cx, abajo), radio * .72, Paint()..color = color);
    canvas.drawRRect(tubo, borde);
    canvas.drawCircle(Offset(cx, abajo), radio, borde);
  }

  @override
  bool shouldRepaint(_PintorTermometro old) =>
      old.grados != grados || old.color != color;
}

/// Color de la cámara térmica para [grados]: azul lo frío, verde y amarillo
/// lo templado, naranja y rojo lo caliente.
Color colorTermico(int grados) {
  const paradas = [
    (5.0, Color(0xFF1E3A8A)),
    (12.0, Color(0xFF2563EB)),
    (18.0, Color(0xFF14B8A6)),
    (24.0, Color(0xFFFACC15)),
    (31.0, Color(0xFFF97316)),
    (38.0, Color(0xFFDC2626)),
  ];
  final g = grados.toDouble();
  if (g <= paradas.first.$1) return paradas.first.$2;
  for (var i = 1; i < paradas.length; i++) {
    final (t1, c1) = paradas[i];
    if (g <= t1) {
      final (t0, c0) = paradas[i - 1];
      return Color.lerp(c0, c1, (g - t0) / (t1 - t0))!;
    }
  }
  return paradas.last.$2;
}

/// El paisaje a cada hora: cielo, sol o luna, y el suelo, el arroyo o la
/// charca. Con la cámara térmica, todo toma el color de la temperatura del
/// aire o del agua.
class PintorEscenaTemperatura extends CustomPainter {
  const PintorEscenaTemperatura({
    required this.hora,
    required this.habitat,
    required this.termica,
    required this.medio,
    this.soloCielo = false,
  });

  final int hora;
  final MedioTemperatura habitat;
  final bool termica;
  final int medio;
  final bool soloCielo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final suelo = h * .68;
    if (termica) {
      final fondo = colorTermico(medio);
      canvas.drawRect(Offset.zero & size, Paint()..color = fondo);
      canvas.drawRect(
        Rect.fromLTWH(0, suelo, w, h - suelo),
        Paint()..color = Color.lerp(fondo, Colors.black, .15)!,
      );
      return;
    }
    final (arriba, abajo) = switch (hora) {
      6 => (const Color(0xFF6366F1), const Color(0xFFFBCFE8)),
      10 => (const Color(0xFF38BDF8), const Color(0xFFBAE6FD)),
      14 => (const Color(0xFF0EA5E9), const Color(0xFFE0F2FE)),
      18 => (const Color(0xFFF97316), const Color(0xFFFDE68A)),
      _ => (const Color(0xFF0F172A), const Color(0xFF1E3A8A)),
    };
    if (!soloCielo) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [arriba, abajo],
          ).createShader(Offset.zero & size),
      );
    }
    // El sol recorre el cielo; de noche, la luna.
    if (hora == 22) {
      final c = Offset(w * .22, h * .2);
      final luna = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: h * .07)),
        Path()..addOval(
          Rect.fromCircle(
            center: c + Offset(h * .035, -h * .02),
            radius: h * .07,
          ),
        ),
      );
      canvas.drawPath(luna, Paint()..color = const Color(0xFFFEF9C3));
    } else {
      final t = (hora - 6) / 12;
      final c = Offset(
        w * (.12 + .76 * t),
        h * (.5 - .36 * math.sin(math.pi * t)),
      );
      canvas.drawCircle(c, h * .07, Paint()..color = const Color(0xFFFACC15));
    }
    final noche = hora == 22;
    Color tono(Color dia) =>
        noche ? Color.lerp(dia, const Color(0xFF0F172A), .55)! : dia;
    if (noche) {
      final estrella = Paint()..color = const Color(0xCCFFFFFF);
      for (final (x, y) in const [
        (.4, .1),
        (.55, .18),
        (.68, .08),
        (.82, .2),
        (.32, .26),
        (.9, .12),
      ]) {
        canvas.drawCircle(Offset(w * x, h * y), 1.4, estrella);
      }
    } else if (!soloCielo) {
      final nube = Paint()..color = Colors.white.withValues(alpha: .85);
      for (final (x, y) in const [(.36, .16), (.7, .1)]) {
        for (final (dx, dy, r) in const [
          (-.05, .01, .04),
          (0, -.01, .055),
          (.05, .01, .04),
        ]) {
          canvas.drawCircle(Offset(w * (x + dx), h * (y + dy)), h * r, nube);
        }
      }
    }
    if (soloCielo) return;
    // Montes lejanos y una ladera más cerca.
    canvas.drawPath(
      Path()
        ..moveTo(0, suelo - h * .14)
        ..quadraticBezierTo(w * .25, suelo - h * .3, w * .5, suelo - h * .16)
        ..quadraticBezierTo(w * .78, suelo - h * .32, w, suelo - h * .12)
        ..lineTo(w, suelo)
        ..lineTo(0, suelo)
        ..close(),
      Paint()..color = tono(const Color(0xFF93C5A0)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, suelo - h * .04)
        ..quadraticBezierTo(w * .5, suelo - h * .12, w, suelo - h * .03)
        ..lineTo(w, suelo)
        ..lineTo(0, suelo)
        ..close(),
      Paint()..color = tono(const Color(0xFF6FAE4F)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, w, h - suelo),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tono(const Color(0xFF7CB342)),
            tono(const Color(0xFF558B2F)),
          ],
        ).createShader(Rect.fromLTWH(0, suelo, w, h - suelo)),
    );
    if (habitat != MedioTemperatura.aire) {
      final agua = noche ? const Color(0xFF1E40AF) : const Color(0xFF38BDF8);
      final forma = habitat == MedioTemperatura.arroyo
          ? (Path()
              ..moveTo(0, suelo + 6)
              ..quadraticBezierTo(w * .5, suelo - 4, w, suelo + 10)
              ..lineTo(w, h)
              ..lineTo(0, h)
              ..close())
          : (Path()..addOval(
              Rect.fromCenter(
                center: Offset(w / 2, suelo + (h - suelo) * .55),
                width: w * .9,
                height: (h - suelo) * 1.2,
              ),
            ));
      canvas.drawPath(forma, Paint()..color = agua);
      final ola = Paint()
        ..color = Colors.white.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (final x in const [.3, .55, .74]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * x, h * .9),
            width: w * .08,
            height: h * .04,
          ),
          math.pi,
          math.pi,
          false,
          ola,
        );
      }
    } else {
      // Una piedra plana donde el animal toma el sol.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w / 2, suelo + h * .1),
          width: w * .42,
          height: h * .14,
        ),
        Paint()..color = tono(const Color(0xFFB0A28F)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * .46, suelo + h * .07),
          width: w * .2,
          height: h * .04,
        ),
        Paint()..color = Colors.white.withValues(alpha: .25),
      );
    }
    final hierba = Paint()
      ..color = tono(const Color(0xFF33691E))
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final x in const [.2, .26, .74, .8, .86]) {
      final base = Offset(w * x, h * .97);
      canvas.drawLine(base, base + Offset(-3, -h * .07), hierba);
      canvas.drawLine(base, base + Offset(3, -h * .08), hierba);
    }
  }

  @override
  bool shouldRepaint(PintorEscenaTemperatura old) =>
      old.hora != hora ||
      old.habitat != habitat ||
      old.termica != termica ||
      old.medio != medio ||
      old.soloCielo != soloCielo;
}

/// La gráfica del diario: la hora abajo y los grados a la izquierda. Los
/// puntos azules son el aire (o el agua) y los rojos, el animal.
class PintorGraficaTemperatura extends CustomPainter {
  const PintorGraficaTemperatura({
    required this.medidas,
    required this.hora,
    required this.texto,
    required this.rejilla,
  });

  final Map<int, ({int medio, int cuerpo})> medidas;
  final int hora;
  final Color texto;
  final Color rejilla;

  static const _maxGrados = 45.0;

  @override
  void paint(Canvas canvas, Size size) {
    const izquierda = 26.0;
    const abajo = 16.0;
    final ancho = size.width - izquierda - 4;
    final alto = size.height - abajo - 4;
    double x(int h) => izquierda + ancho * (h - 6) / 16;
    double y(int g) => 4 + alto * (1 - g / _maxGrados);

    void escribir(String s, Offset centro, {double tam = 9}) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontSize: tam,
            fontWeight: FontWeight.w700,
            color: texto,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
    }

    final lineaRejilla = Paint()
      ..color = rejilla
      ..strokeWidth = 1;
    for (final g in [0, 10, 20, 30, 40]) {
      canvas.drawLine(
        Offset(izquierda, y(g)),
        Offset(izquierda + ancho, y(g)),
        lineaRejilla,
      );
      escribir('$g°', Offset(izquierda / 2, y(g)));
    }
    for (final h in horasTemperatura) {
      escribir('$h h', Offset(x(h), size.height - abajo / 2));
    }
    // La hora elegida, como una franja suave.
    canvas.drawRect(
      Rect.fromLTRB(x(hora) - 6, 4, x(hora) + 6, 4 + alto),
      Paint()..color = const Color(0xFFFACC15).withValues(alpha: .18),
    );

    final horas = medidas.keys.toList()..sort();
    void serie(Color color, int Function(({int medio, int cuerpo}) m) valor) {
      final puntos = [
        for (final h in horas) Offset(x(h), y(valor(medidas[h]!))),
      ];
      if (puntos.length > 1) {
        final camino = Path()..moveTo(puntos.first.dx, puntos.first.dy);
        for (final p in puntos.skip(1)) {
          camino.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          camino,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round,
        );
      }
      for (final p in puntos) {
        canvas.drawCircle(p, 4.5, Paint()..color = color);
        canvas.drawCircle(
          p,
          4.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    serie(_azul, (m) => m.medio);
    serie(_rojo, (m) => m.cuerpo);
  }

  @override
  bool shouldRepaint(PintorGraficaTemperatura old) =>
      old.medidas.length != medidas.length ||
      old.hora != hora ||
      old.texto != texto ||
      old.medidas != medidas;
}
