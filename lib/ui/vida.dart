import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/reglas/vida.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/dibujos_vida.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/juego_propio.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Así empieza una vida»: la línea de la vida.
///
/// Arriba, la línea con un hueco por etapa; abajo, las etapas barajadas como
/// tarjetas con un dibujo grande. Se rellena de la primera a la última,
/// arrastrando la tarjeta a la línea o tocándola, y cada una se comprueba al
/// momento: la buena encaja, se anima y dice cuándo pasa; la equivocada se
/// queda abajo y Natu da la pista de ese hueco. Con la línea completa llega
/// la pregunta final (Medio y Difícil), con la línea entera debajo.
class VidaPage extends StatefulWidget {
  const VidaPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<VidaPage> createState() => _VidaPageState();
}

class _VidaPageState extends State<VidaPage>
    with
        FeedbackAcierto<VidaPage>,
        JuegoPropio<VidaPage>,
        SingleTickerProviderStateMixin {
  PartidaVida? _partida;
  List<String> _orden = const [];

  /// La pregunta final sale tras el check de la última etapa.
  bool _preguntaVisible = false;

  /// La etapa que se acaba de colocar, que se anima.
  String? _recien;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  Actividad get actividad => widget.actividad;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  List<Opcion> _pasosDe(NivelLugar nivel) =>
      nivel.pasos.isNotEmpty ? nivel.pasos : actividad.pasos;
  List<String> _respuestaDe(NivelLugar nivel) =>
      nivel.respuesta.isNotEmpty ? nivel.respuesta : actividad.respuesta;

  @override
  List<NivelJuegoPropio> get nivelesJuego => [
    for (final nivel in actividad.nivelesLugar)
      NivelJuegoPropio(
        id: nivel.id,
        nombre: nivel.nombre,
        curso: nivel.curso,
        resumen: nivel.resumen,
        curiosidad: nivel.curiosidad,
        muestras: [
          // Dos etapas del medio de la historia: ni la primera ni la última.
          for (final etapa in _respuestaDe(nivel).skip(1).take(2))
            DibujoEtapaVida(
              etapa: dibujoEtapaVida(nivel.id, etapa),
              tamano: 38,
            ),
        ],
      ),
  ];

  @override
  String? get nivelActual => _partida?.nivel;

  @override
  bool get partidaCompleta => _partida?.completa ?? false;

  @override
  String? get explicacionFinal => _partida?.frases['bien'];

  @override
  void iniciarPartida(String nivelId) {
    final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == nivelId);
    final partida = PartidaVida(
      nivel: nivel.id,
      pasos: _pasosDe(nivel),
      respuesta: _respuestaDe(nivel),
      frases: {...actividad.frases, ...nivel.frases},
      preguntaFinal: nivel.preguntaFinal,
    );
    _partida = partida;
    // Las tarjetas nunca salen en el orden de la historia.
    var orden = BarajadorOpciones.barajarIds(
      clave: 'vida-${nivel.id}',
      ids: [for (final p in partida.pasos) p.id],
    );
    if (orden.join() == partida.respuesta.join()) {
      orden = [...orden.skip(1), orden.first];
    }
    _orden = orden;
    _preguntaVisible = false;
    _recien = null;
    _anim.value = 1;
  }

  @override
  void quitarPartida() => _partida = null;

  void _colocar(String etapa) {
    final partida = _partida!;
    if (partida.lineaCompleta || partida.colocados.contains(etapa)) return;
    final estabaCompleta = partida.completa;
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    late bool acierto;
    setState(() {
      acierto = partida.colocar(etapa);
      if (acierto) _recien = etapa;
    });
    if (acierto) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _anim.value = 1;
      } else {
        _anim.forward(from: 0);
      }
    }
    registrarJugada(
      acierto: acierto,
      estabaCompleta: estabaCompleta,
      alContinuar: () {
        if (partida.lineaCompleta && partida.preguntaFinal != null) {
          setState(() => _preguntaVisible = true);
        }
      },
    );
  }

  void _responderFinal(String opcion) {
    final partida = _partida!;
    if (partida.completa) return;
    final estabaCompleta = partida.completa;
    if (!iniciarPasoEvaluado()) return;
    late bool acierto;
    setState(() => acierto = partida.responderFinal(opcion));
    registrarJugada(acierto: acierto, estabaCompleta: estabaCompleta);
  }

  @override
  Widget build(BuildContext context) => construirPagina(context);

  @override
  Widget construirJuego(BuildContext context, double ancho) {
    final partida = _partida!;
    final pregunta = partida.preguntaFinal;
    final conPregunta = _preguntaVisible && pregunta != null;
    final linea = AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => _LineaVida(
        partida: partida,
        ancho: ancho,
        recien: _recien,
        t: _anim.value,
        onSoltar: _colocar,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          'Etapas colocadas: ${partida.colocados.length} de ${partida.respuesta.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('vida-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de la línea de la vida'),
          ),
        ),
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: actividad.quien,
            frase:
                partida.resultado?.frase ??
                actividad.nivelesLugar
                    .firstWhere((n) => n.id == partida.nivel)
                    .intro,
            gesto: partida.resultado?.gesto ?? 'hola',
          ),
        ),
        const SizedBox(height: 12),
        if (conPregunta) ...[
          // La pregunta primero y entera; la línea, debajo, para repasarla.
          PreguntaTest(
            key: ValueKey('final-vida-${partida.nivel}'),
            etiqueta: 'Pregunta final',
            contexto: '✓ Línea de la vida completa',
            enunciado: pregunta.enunciado,
            opciones: [
              for (final o in BarajadorOpciones.ordenRespuestas(
                opciones: pregunta.opciones,
                idDe: (o) => o.id,
              ))
                OpcionTest(id: o.id, texto: o.nombre),
            ],
            respuesta: pregunta.respuesta,
            elegida: partida.eleccionFinal,
            claveOpcion: (id) => Key('final-vida-$id'),
            onResponder: _responderFinal,
          ),
          const SizedBox(height: 12),
          linea,
        ] else ...[
          linea,
          if (!partida.lineaCompleta) ...[
            const SizedBox(height: 14),
            Texto(
              '¿Qué pasa ahora? Arrastra una tarjeta a la línea o tócala.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF475569),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _Tarjetas(
              nivel: partida.nivel,
              ids: [
                for (final id in _orden)
                  if (!partida.colocados.contains(id)) id,
              ],
              fallo: partida.fallo,
              ancho: ancho,
              onElegir: _colocar,
            ),
          ],
        ],
      ],
    );
  }
}

/// La línea con un hueco por etapa. Acepta las tarjetas que se sueltan
/// encima: van siempre al hueco que toca.
class _LineaVida extends StatelessWidget {
  const _LineaVida({
    required this.partida,
    required this.ancho,
    required this.recien,
    required this.t,
    required this.onSoltar,
  });

  final PartidaVida partida;
  final double ancho;
  final String? recien;
  final double t;
  final ValueChanged<String> onSoltar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final total = partida.respuesta.length;
    // En el móvil, Fácil en una fila de cuatro y el resto de tres en tres,
    // para que la línea y las tarjetas quepan a la vez. En pantallas anchas,
    // todas en una fila.
    // El relleno (12 + 12) y el borde, que crece a 3 al arrastrar encima.
    final interior = ancho - 30;
    final columnas = interior >= 600 || total == 4 ? total : 3;
    const hueco = 8.0;
    final lado = ((interior - hueco * (columnas - 1)) / columnas)
        .floorToDouble();
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !partida.lineaCompleta,
      onAcceptWithDetails: (d) => onSoltar(d.data),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return AnimatedContainer(
          key: const Key('linea-vida'),
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colores.superficie(
              encima ? const Color(0xFFFFFBEB) : const Color(0xFFFFFDF7),
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colores.borde(
                encima ? const Color(0xFFF59E0B) : const Color(0xFFE2DEC9),
              ),
              width: encima ? 3 : 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.timeline_rounded,
                    size: 20,
                    color: colores.contenido(const Color(0xFFB45309)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Texto(
                      'La línea de la vida',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: colores.contenido(const Color(0xFF92400E)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: hueco,
                runSpacing: hueco,
                children: [
                  for (var i = 0; i < total; i++)
                    SizedBox(
                      width: lado,
                      child: _Hueco(
                        numero: i + 1,
                        nivel: partida.nivel,
                        etapa: i < partida.colocados.length
                            ? partida.colocados[i]
                            : null,
                        toca: partida.hueco == i,
                        lado: lado,
                        t: partida.colocados.elementAtOrNull(i) == recien
                            ? t
                            : 1,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Hueco extends StatelessWidget {
  const _Hueco({
    required this.numero,
    required this.nivel,
    required this.etapa,
    required this.toca,
    required this.lado,
    required this.t,
  });

  final int numero;
  final String nivel;
  final String? etapa;
  final bool toca;
  final double lado;
  final double t;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final puesta = etapa;
    final dibujo = (lado - 12).clamp(36.0, 140.0);
    final borde = puesta != null
        ? EstilosJuego.acierto
        : toca
        ? const Color(0xFFF59E0B)
        : const Color(0xFFD6D3D1);
    return Container(
      key: Key('hueco-vida-${numero - 1}'),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
      decoration: BoxDecoration(
        color: colores.superficie(
          puesta != null
              ? const Color(0xFFF0FDF4)
              : toca
              ? const Color(0xFFFFFBEB)
              : const Color(0xFFF8FAFC),
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colores.borde(borde), width: toca ? 2.6 : 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: dibujo,
            child: Stack(
              children: [
                Positioned.fill(
                  child: puesta != null
                      ? CustomPaint(
                          painter: PintorEtapaVida(
                            etapa: dibujoEtapaVida(nivel, puesta),
                            t: t,
                          ),
                        )
                      : Center(
                          child: Icon(
                            toca
                                ? Icons.help_outline_rounded
                                : Icons.more_horiz_rounded,
                            size: dibujo * (toca ? .5 : .35),
                            color: colores.contenido(
                              toca
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: colores.superficie(borde),
                    child: Text(
                      '$numero',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 28,
            child: Center(
              child: Texto(
                puesta != null
                    ? tituloEtapaVida(nivel, puesta)
                    : toca
                    ? '¿Qué pasa ahora?'
                    : '',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: colores.contenido(
                    puesta != null
                        ? const Color(0xFF14532D)
                        : const Color(0xFF92400E),
                  ),
                ),
              ),
            ),
          ),
          // Cuándo pasa: solo cuando la etapa ya está en su sitio.
          SizedBox(
            height: 16,
            child: puesta == null
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: colores.superficie(const Color(0xFFDCFCE7)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Texto(
                        cuandoEtapaVida(nivel, puesta),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: colores.contenido(const Color(0xFF15803D)),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Las etapas que quedan, barajadas, como tarjetas con su dibujo.
class _Tarjetas extends StatelessWidget {
  const _Tarjetas({
    required this.nivel,
    required this.ids,
    required this.fallo,
    required this.ancho,
    required this.onElegir,
  });

  final String nivel;
  final List<String> ids;
  final String? fallo;
  final double ancho;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    final columnas = ancho >= 600 ? 4 : (ancho >= 300 ? 3 : 2);
    const hueco = 10.0;
    final lado = ((ancho - hueco * (columnas - 1)) / columnas).floorToDouble();
    return Wrap(
      spacing: hueco,
      runSpacing: hueco,
      alignment: WrapAlignment.center,
      children: [
        for (final id in ids)
          SizedBox(
            width: lado,
            child: _Tarjeta(
              nivel: nivel,
              id: id,
              lado: lado,
              fallo: fallo == id,
              onElegir: () => onElegir(id),
            ),
          ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.nivel,
    required this.id,
    required this.lado,
    required this.fallo,
    required this.onElegir,
  });

  final String nivel;
  final String id;
  final double lado;
  final bool fallo;
  final VoidCallback onElegir;

  Widget _cara(BuildContext context, {double opacidad = 1}) {
    final colores = context.coloresNaturales;
    final dibujo = math.min((lado - 18) * .85, 110.0);
    return Opacity(
      opacity: opacidad,
      child: Container(
        width: lado,
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        decoration: BoxDecoration(
          color: colores.superficie(
            fallo ? const Color(0xFFFFF7ED) : Colors.white,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colores.borde(
              fallo ? EstilosJuego.fallo : const Color(0xFFD6CFC0),
            ),
            width: fallo ? 2.6 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: colores.sombra(const Color(0xFFD6CFC0)),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DibujoEtapaVida(etapa: dibujoEtapaVida(nivel, id), tamano: dibujo),
            const SizedBox(height: 6),
            SizedBox(
              height: 30,
              child: Center(
                child: Texto(
                  tituloEtapaVida(nivel, id),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(const Color(0xFF1E293B)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.traducir(tituloEtapaVida(nivel, id)),
    child: Draggable<String>(
      data: id,
      onDragStarted: () => context.sonidoSeleccion(),
      feedback: Material(
        color: Colors.transparent,
        child: _cara(context, opacidad: .9),
      ),
      childWhenDragging: _cara(context, opacidad: .3),
      child: GestureDetector(
        key: Key('paso-$id'),
        behavior: HitTestBehavior.opaque,
        onTap: onElegir,
        child: _cara(context),
      ),
    ),
  );
}
