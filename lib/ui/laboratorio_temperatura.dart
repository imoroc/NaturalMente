import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/temperatura.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/tema.dart';

// «¿Huesos o caparazón?» (Difícil): el diario de temperaturas.
//
// Se elige una hora del día, se pone el termómetro sobre el animal (o se
// pulsa «Medir») y cada medida queda en una gráfica: en azul, el aire o el
// agua; en rojo, el animal. Con una sola medida no se puede decidir: al
// mediodía la lagartija está casi tan caliente como el oso. Hace falta medir
// a dos horas bien distintas y mirar si la línea roja va recta o sigue a la
// azul. La cámara térmica enseña lo caliente que está cada cosa a esa hora,
// así que tampoco basta con mirarla una vez.

const _rojo = Color(0xFFDC2626);
const _azul = Color(0xFF0284C7);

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

class _LaboratorioTemperaturaState extends State<LaboratorioTemperatura> {
  /// Lo medido de cada animal, por hora.
  final _medidas = <String, Map<int, ({int medio, int cuerpo})>>{};
  int _hora = horasTemperatura.first;
  bool _termica = false;
  bool _avisoDecidir = false;

  Reto get _reto => widget.retos.firstWhere(
    (r) => r.id == widget.seleccionado,
    orElse: () => widget.retos.first,
  );

  Map<int, ({int medio, int cuerpo})> get _deEste =>
      _medidas[_reto.id] ?? const {};

  bool get _suficientes => datosSuficientesTemperatura(_deEste.keys);

  @override
  void didUpdateWidget(covariant LaboratorioTemperatura oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Al repetir el nivel se empieza el diario de cero.
    if (widget.respuestas.isEmpty && oldWidget.respuestas.isNotEmpty) {
      _medidas.clear();
      _hora = horasTemperatura.first;
      _termica = false;
    }
    if (widget.seleccionado != oldWidget.seleccionado) _avisoDecidir = false;
  }

  void _medir() {
    if (!animalesTemperatura.containsKey(_reto.id)) return;
    setState(() {
      _medidas.putIfAbsent(_reto.id, () => {})[_hora] = medirTemperatura(
        _reto.id,
        _hora,
      );
      _avisoDecidir = false;
    });
  }

  void _decidir(String sitio) {
    if (widget.bloqueado) return;
    if (!_suficientes) {
      setState(() => _avisoDecidir = true);
      return;
    }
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
    if (_deEste.isEmpty) {
      return t(
        'Elige una hora y lleva el termómetro hasta el animal, o pulsa «Medir».',
      );
    }
    final ultima = _deEste[_hora];
    final lectura = ultima == null
        ? ''
        : '${_horaTexto(_hora)} · ${_nombreMedio(context)}: ${ultima.medio} °C · '
              '${t(_reto.nombre)}: ${ultima.cuerpo} °C. ';
    if (_avisoDecidir) {
      return '$lectura${t('Todavía no se puede saber: mide también a otra hora muy distinta, por ejemplo al amanecer y al mediodía.')}';
    }
    if (!_suficientes) {
      return '$lectura${t('¿Marcará lo mismo a otra hora? Mide también por la mañana temprano, al mediodía o por la noche.')}';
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

    final contenido = Column(
      mainAxisSize: MainAxisSize.min,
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

        // 2. La escena y la gráfica.
        SizedBox(
          height: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Escena(
                  reto: reto,
                  hora: _hora,
                  termica: _termica,
                  medio: medida.medio,
                  cuerpo: medida.cuerpo,
                  reducido: reducido,
                  alMedir: _medir,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 6, 6, 4),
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
                      _Leyenda(color: _azul, texto: _nombreMedio(context)),
                      _Leyenda(
                        color: _rojo,
                        texto: context.traducir(reto.nombre),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 3. La hora del día.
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
                  alTocar: () => setState(() => _hora = h),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),

        // 4. Medir y la cámara térmica.
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('medir-temperatura'),
                onPressed: widget.bloqueado ? null : _medir,
                icon: const Icon(Icons.thermostat_rounded, size: 18),
                label: Text(context.traducir('Medir')),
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

        // 5. La nota del diario.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colores.superficie(
              _avisoDecidir ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
            ),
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

        // 6. La decisión.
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
      builder: (context, c) => c.hasBoundedHeight
          ? SingleChildScrollView(child: contenido)
          : contenido,
    );
  }

  Widget _tarjeta(BuildContext context, Opcion opcion) {
    final elegido = widget.sitioElegido == opcion.id;
    final acertado = elegido && widget.lugarAcertado;
    final listo = _suficientes;
    return TarjetaJuego(
      claveAccion: Key('sitio-${opcion.id}'),
      onTap: widget.bloqueado ? null : () => _decidir(opcion.id),
      radio: 16,
      destacada: acertado || elegido,
      fondo: acertado
          ? const Color(0xFFDCFCE7)
          : elegido
          ? const Color(0xFFFEF3C7)
          : listo
          ? Colors.white
          : const Color(0xFFF1F5F9),
      borde: acertado
          ? const Color(0xFF16A34A)
          : elegido
          ? const Color(0xFFD97706)
          : const Color(0xFF94A3B8),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!listo) ...[
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                context.traducir(opcion.nombre),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    listo ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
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

/// El animal en su sitio, a la hora elegida, con el termómetro para
/// llevarlo hasta él.
class _Escena extends StatelessWidget {
  const _Escena({
    required this.reto,
    required this.hora,
    required this.termica,
    required this.medio,
    required this.cuerpo,
    required this.reducido,
    required this.alMedir,
  });

  final Reto reto;
  final int hora;
  final bool termica;
  final int medio;
  final int cuerpo;
  final bool reducido;
  final VoidCallback alMedir;

  @override
  Widget build(BuildContext context) {
    final habitat =
        animalesTemperatura[reto.id]?.medio ?? MedioTemperatura.aire;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: LayoutBuilder(
        builder: (context, c) {
          final lado = math.min(c.maxWidth, c.maxHeight) * .62;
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
          return Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: reducido ? 0 : 300),
                  child: CustomPaint(
                    key: ValueKey('$hora-$termica-$habitat'),
                    size: Size.infinite,
                    painter: PintorEscenaTemperatura(
                      hora: hora,
                      habitat: habitat,
                      termica: termica,
                      medio: medio,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, .55),
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (d) => d.data == 'termometro',
                  onAcceptWithDetails: (_) => alMedir(),
                  builder: (context, candidatos, _) => AnimatedContainer(
                    duration: Duration(milliseconds: reducido ? 0 : 160),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: candidatos.isEmpty
                            ? Colors.transparent
                            : Colors.white,
                        width: 3,
                      ),
                    ),
                    child: animal,
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Draggable<String>(
                  key: const Key('termometro'),
                  data: 'termometro',
                  feedback: const Material(
                    color: Colors.transparent,
                    child: Icon(
                      Icons.thermostat_rounded,
                      size: 44,
                      color: _rojo,
                    ),
                  ),
                  childWhenDragging: const Icon(
                    Icons.thermostat_rounded,
                    size: 34,
                    color: Colors.white54,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.thermostat_rounded,
                      size: 34,
                      color: _rojo,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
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
  });

  final int hora;
  final MedioTemperatura habitat;
  final bool termica;
  final int medio;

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
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [arriba, abajo],
        ).createShader(Offset.zero & size),
    );
    // El sol recorre el cielo; de noche, la luna.
    if (hora == 22) {
      final c = Offset(w * .22, h * .2);
      canvas.drawCircle(c, h * .07, Paint()..color = const Color(0xFFFEF9C3));
      canvas.drawCircle(
        c + Offset(h * .035, -h * .02),
        h * .07,
        Paint()..color = arriba,
      );
    } else {
      final t = (hora - 6) / 12;
      final c = Offset(
        w * (.12 + .76 * t),
        h * (.5 - .36 * math.sin(math.pi * t)),
      );
      canvas.drawCircle(c, h * .07, Paint()..color = const Color(0xFFFACC15));
    }
    final noche = hora == 22;
    final hierba = noche ? const Color(0xFF14532D) : const Color(0xFF65A30D);
    canvas.drawRect(
      Rect.fromLTWH(0, suelo, w, h - suelo),
      Paint()..color = hierba,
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
    }
  }

  @override
  bool shouldRepaint(PintorEscenaTemperatura old) =>
      old.hora != hora ||
      old.habitat != habitat ||
      old.termica != termica ||
      old.medio != medio;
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
