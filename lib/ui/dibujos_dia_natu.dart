import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

// Piezas visuales de «Un día con Natu»: fondos WebP, horas y reloj.

const _contorno = Color(0xFF4A3426);

String nombreDia(int dia) => const [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
][dia];

const _inicialesDia = {
  'es': ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
  'en': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
};

({IconData icono, Color color, String nombre}) medidor(String id) =>
    switch (id) {
      'energia' => (
        icono: Icons.bolt_rounded,
        color: const Color(0xFFF59E0B),
        nombre: 'Energía',
      ),
      'animo' => (
        icono: Icons.sentiment_satisfied_alt_rounded,
        color: const Color(0xFFEC4899),
        nombre: 'Ánimo',
      ),
      'descanso' => (
        icono: Icons.bedtime_rounded,
        color: const Color(0xFF6366F1),
        nombre: 'Descanso',
      ),
      'higiene' => (
        icono: Icons.clean_hands_rounded,
        color: const Color(0xFF0EA5E9),
        nombre: 'Higiene',
      ),
      _ => (
        icono: Icons.directions_run_rounded,
        color: const Color(0xFF16A34A),
        nombre: 'Cuerpo',
      ),
    };

({IconData icono, List<Color> cielo}) _momento(String id) => switch (id) {
  'despertar' => (
    icono: Icons.alarm_rounded,
    cielo: const [Color(0xFFFDE68A), Color(0xFFFFF7ED)],
  ),
  'desayuno' => (
    icono: Icons.free_breakfast_rounded,
    cielo: const [Color(0xFFFDE68A), Color(0xFFFFFBEB)],
  ),
  'cole' => (
    icono: Icons.school_rounded,
    cielo: const [Color(0xFF93C5FD), Color(0xFFE0F2FE)],
  ),
  'recreo' => (
    icono: Icons.sports_soccer_rounded,
    cielo: const [Color(0xFF7DD3FC), Color(0xFFE0F2FE)],
  ),
  'comida' => (
    icono: Icons.restaurant_rounded,
    cielo: const [Color(0xFF93C5FD), Color(0xFFEFF6FF)],
  ),
  'tarde' => (
    icono: Icons.wb_sunny_rounded,
    cielo: const [Color(0xFFFDBA74), Color(0xFFFFEDD5)],
  ),
  'cena' => (
    icono: Icons.dinner_dining_rounded,
    cielo: const [Color(0xFFC4B5FD), Color(0xFFF5F3FF)],
  ),
  'semana' => (
    icono: Icons.calendar_month_rounded,
    cielo: const [Color(0xFFA7F3D0), Color(0xFFECFDF5)],
  ),
  _ => (
    icono: Icons.nightlight_round,
    cielo: const [Color(0xFF6366F1), Color(0xFFC7D2FE)],
  ),
};

/// El icono redondo de un momento del día.
class IconoMomentoDia extends StatelessWidget {
  const IconoMomentoDia({required this.momento, this.tamano = 40, super.key});

  final String momento;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final m = _momento(momento);
    final respaldo = Icon(m.icono, size: tamano * .55, color: _contorno);
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: m.cielo,
        ),
        border: Border.all(color: _contorno, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: momento == 'semana'
          ? Image.asset(
              'assets/cromos/cuidar-sentidos.webp',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => respaldo,
            )
          : IlustracionEstatica(
              grupo: 'habitos',
              id: 'escena-$momento',
              ajuste: BoxFit.cover,
              respaldo: respaldo,
            ),
    );
  }
}

/// La escena del momento: el cielo de esa hora, su icono y la hora.
class EscenaMomento extends StatelessWidget {
  const EscenaMomento({required this.momento, required this.hora, super.key});

  final String momento;
  final String hora;

  @override
  Widget build(BuildContext context) {
    final m = _momento(momento);
    final noche = momento == 'noche';
    // En el móvil, más baja: deja sitio a las opciones.
    return LayoutBuilder(
      builder: (context, c) => _construir(m, noche, movil: c.maxWidth < 560),
    );
  }

  Widget _construir(
    ({IconData icono, List<Color> cielo}) m,
    bool noche, {
    required bool movil,
  }) {
    final borde = BorderRadius.circular(18);
    return Container(
      height: movil ? 60 : 86,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: borde,
        border: Border.all(color: _contorno.withValues(alpha: .5), width: 2),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IlustracionEstatica(
            grupo: 'habitos',
            id: 'escena-$momento',
            ajuste: BoxFit.cover,
            respaldo: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: m.cielo,
                ),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Icon(
                    m.icono,
                    size: movil ? 34 : 46,
                    color: noche ? Colors.white : _contorno,
                  ),
                ),
              ),
            ),
          ),
          if (hora.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 20,
                      color: _contorno,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hora,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: _contorno,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// La línea del día: un punto por momento, el actual grande.
class LineaDelDia extends StatelessWidget {
  const LineaDelDia({
    required this.pasos,
    required this.actual,
    required this.hecho,
    super.key,
  });

  final List<PasoDia> pasos;
  final int actual;
  final bool hecho;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < pasos.length; i++) ...[
            if (i > 0)
              Container(
                width: 14,
                height: 3,
                color: colores.borde(
                  i <= actual ? EstilosJuego.acierto : const Color(0xFFCBD5E1),
                ),
              ),
            Opacity(
              opacity: i > actual ? .45 : 1,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  IconoMomentoDia(
                    momento: pasos[i].tipo == 'repaso'
                        ? 'noche'
                        : pasos[i].momento,
                    tamano: i == actual ? 40 : 30,
                  ),
                  if (i < actual || (i == actual && hecho))
                    const Positioned(
                      right: -4,
                      bottom: -4,
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: EstilosJuego.acierto,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Los medidores de Natu. Con [vistaPrevia] se ve hacia dónde irían.
class MedidoresNatu extends StatelessWidget {
  const MedidoresNatu({
    required this.valores,
    this.vistaPrevia = const {},
    super.key,
  });

  final Map<String, int> valores;
  final Map<String, int> vistaPrevia;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final rapido = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colores.borde(const Color(0xFFE2E8F0)),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          for (final id in medidoresDia)
            Builder(
              builder: (context) {
                final m = medidor(id);
                final valor = valores[id] ?? 0;
                final cambio = vistaPrevia[id] ?? 0;
                final destino = (valor + cambio).clamp(0, 100);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Semantics(
                    label: context.traducir(m.nombre),
                    value: '$destino %',
                    child: Row(
                      children: [
                        Icon(
                          m.icono,
                          size: 18,
                          color: colores.contenido(m.color),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 78,
                          child: Texto(
                            m.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              height: 12,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ColoredBox(
                                      color: colores.superficie(
                                        const Color(0xFFF1F5F9),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(end: destino / 100),
                                      duration: Duration(
                                        milliseconds: rapido ? 0 : 450,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, v, _) =>
                                          FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: v,
                                            heightFactor: 1,
                                            child: ColoredBox(
                                              color: cambio < 0
                                                  ? EstilosJuego.fallo
                                                  : m.color,
                                            ),
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 48,
                          child: cambio == 0
                              ? null
                              : Text(
                                  cambio > 0 ? '+$cambio' : '$cambio',
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: colores.contenido(
                                      cambio > 0
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFFB91C1C),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// El dibujo de una costumbre (WebP de hábitos o, si no hay, el pintor).
class DibujoOpcionDia extends StatelessWidget {
  const DibujoOpcionDia({required this.id, this.tamano = 60, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'habitos',
      id: id,
      respaldo: CustomPaint(
        painter: PintorHabitoCartoon(id: id, color: const Color(0xFF0D9488)),
      ),
    ),
  );
}

Color colorBloque(String tipo) => switch (tipo) {
  'deberes' => const Color(0xFF6366F1),
  'mover' => const Color(0xFF16A34A),
  'pantalla' => const Color(0xFF64748B),
  'comer' => const Color(0xFFF59E0B),
  _ => const Color(0xFF0EA5E9),
};

IconData iconoBloque(String tipo, String id) => switch (tipo) {
  'deberes' => Icons.menu_book_rounded,
  'mover' => Icons.directions_run_rounded,
  'pantalla' => id == 'tele' ? Icons.tv_rounded : Icons.sports_esports_rounded,
  'comer' => Icons.bakery_dining_rounded,
  _ => id == 'ducha' ? Icons.shower_rounded : Icons.auto_stories_rounded,
};

class DibujoBloqueHabito extends StatelessWidget {
  const DibujoBloqueHabito({
    required this.tipo,
    required this.id,
    required this.tamano,
    this.color,
    super.key,
  });

  final String tipo;
  final String id;
  final double tamano;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final arte = switch (id) {
      'parque' => 'jugar-parque',
      'merienda' => 'fruta-agua',
      'ducha' => 'ducha-diaria',
      _ => 'bloque-$id',
    };
    final respaldo = Icon(iconoBloque(tipo, id), size: tamano, color: color);
    return SizedBox.square(
      dimension: tamano,
      child: IlustracionEstatica(
        grupo: 'habitos',
        id: arte,
        tinte: arte.startsWith('bloque-') ? color : null,
        respaldo: respaldo,
      ),
    );
  }
}

/// Un reloj de doce horas con la hora de acostarse (luna) y la del
/// despertador (sol), y el arco de horas dormidas.
class RelojDormir extends StatelessWidget {
  const RelojDormir({
    required this.acostarse,
    required this.despertar,
    super.key,
  });

  final double acostarse;
  final double despertar;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: 190,
      child: IlustracionEstatica(
        grupo: 'habitos',
        id: 'reloj-dormir',
        respaldo: CustomPaint(
          painter: _PintorReloj(acostarse: acostarse, despertar: despertar),
        ),
        sobreImagen: CustomPaint(
          painter: _PintorReloj(
            acostarse: acostarse,
            despertar: despertar,
            soloIndicadores: true,
          ),
        ),
      ),
    ),
  );
}

class _PintorReloj extends CustomPainter {
  _PintorReloj({
    required this.acostarse,
    required this.despertar,
    this.soloIndicadores = false,
  });

  final double acostarse;
  final double despertar;
  final bool soloIndicadores;

  Offset _punto(Offset c, double r, double hora) {
    final a = (hora % 12) / 12 * 2 * math.pi - math.pi / 2;
    return c + Offset(math.cos(a), math.sin(a)) * r;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    if (!soloIndicadores) {
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF312E81));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = _contorno,
      );
    }
    // Arco de las horas dormidas (dos vueltas si pasa de 12 h).
    final horas = 24 - acostarse + despertar;
    final inicio = (acostarse % 12) / 12 * 2 * math.pi - math.pi / 2;
    final barrido = horas / 12 * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r - 14),
      inicio,
      math.min(barrido, 2 * math.pi),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF818CF8),
    );
    if (barrido > 2 * math.pi) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 30),
        inicio,
        barrido - 2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFC7D2FE),
      );
    }
    // Números.
    for (var h = 1; h <= 12; h++) {
      final texto = TextPainter(
        text: TextSpan(
          text: '$h',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: soloIndicadores ? _contorno : Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(
        canvas,
        _punto(c, r - 44, h.toDouble()) -
            Offset(texto.width / 2, texto.height / 2),
      );
    }
    // Luna (acostarse) y sol (despertar).
    final luna = _punto(c, r - 14, acostarse);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: luna, radius: 13)),
        Path()..addOval(
          Rect.fromCircle(center: luna + const Offset(5, -4), radius: 10),
        ),
      ),
      Paint()..color = const Color(0xFFF59E0B),
    );
    final sol = _punto(c, r - 14, despertar);
    canvas.drawCircle(sol, 12, Paint()..color = const Color(0xFFF59E0B));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        sol + Offset(math.cos(a), math.sin(a)) * 14,
        sol + Offset(math.cos(a), math.sin(a)) * 19,
        Paint()
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFF59E0B),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorReloj old) =>
      old.acostarse != acostarse ||
      old.despertar != despertar ||
      old.soloIndicadores != soloIndicadores;
}

/// Barras de los siete días de la semana. Con [meta] se dibuja la línea a
/// superar y las barras de debajo salen en rojo.
class GraficaSemana extends StatelessWidget {
  const GraficaSemana({
    required this.valores,
    this.meta,
    this.alto = 120,
    super.key,
  });

  final List<int> valores;
  final int? meta;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final minimo = valores.reduce(math.min);
    final rapido = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: valores.join(', '),
      child: SizedBox(
        height: alto + 22,
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var d = 0; d < valores.length; d++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: math.max(valores[d], 4) / 100),
                          duration: Duration(milliseconds: rapido ? 0 : 400),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            height: alto * v,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                              color: colores.contenido(
                                (meta != null
                                        ? valores[d] < meta!
                                        : valores[d] == minimo)
                                    ? const Color(0xFFEF4444)
                                    : const Color(0xFF22C55E),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _inicialesDia[IdiomaScope.of(context)?.codigo ??
                              'es']![d],
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (meta != null)
              Positioned(
                left: 0,
                right: 0,
                top: alto * (1 - meta! / 100),
                child: Container(
                  height: 2,
                  color: colores.contenido(const Color(0xFF15803D)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
