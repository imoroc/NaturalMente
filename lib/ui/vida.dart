import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/vida.dart';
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

/// «Así empieza una vida»: cada nivel es una ruta de retos distintos.
///
/// - Ordenar etapas en la línea de la vida (arrastrando o tocando).
/// - Recorrer los nueve meses del embarazo en el útero y buscar cuándo pasa
///   algo.
/// - Encontrar todo lo que necesita un bebé.
/// - Llevar cada cosa a su grupo (la placenta, el primer año, los gametos,
///   las células especializadas).
/// - Ver dividirse el cigoto y predecir cuántas células habrá.
/// - Preguntas tipo test con su dibujo.
///
/// Cada jugada se evalúa al momento y Natu explica por qué; al terminar un
/// reto se pasa solo al siguiente.
class VidaPage extends StatefulWidget {
  const VidaPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<VidaPage> createState() => _VidaPageState();
}

class _VidaPageState extends State<VidaPage>
    with FeedbackAcierto<VidaPage>, JuegoPropio<VidaPage> {
  PartidaVida? _partida;

  /// La última etapa colocada o el último elemento clasificado, que se anima.
  String? _recien;

  @override
  Actividad get actividad => widget.actividad;

  LaboratorioVida get _lab => actividad.vida!;

  @override
  List<NivelJuegoPropio> get nivelesJuego => [
    for (final nivel in _lab.niveles)
      NivelJuegoPropio(
        id: nivel.id,
        nombre: nivel.nombre,
        curso: nivel.curso,
        resumen: nivel.resumen,
        curiosidad: nivel.curiosidad,
        muestras: [
          for (final id in _muestras(nivel)) DibujoVida(id: id, tamano: 38),
        ],
      ),
  ];

  /// Dos dibujos del nivel: los de la primera línea, sin el primero.
  List<String> _muestras(NivelVida nivel) {
    final linea = nivel.retos.where((r) => r.tipo == 'linea').firstOrNull;
    final ids = [
      for (final e in linea?.etapas ?? const <EtapaVida>[]) e.dibujo,
    ];
    return ids.length > 2 ? ids.sublist(1, 3) : ids;
  }

  @override
  String? get nivelActual => _partida?.nivel.id;

  @override
  bool get partidaCompleta => _partida?.completa ?? false;

  @override
  String? get explicacionFinal => _partida?.nivel.despedida;

  @override
  void iniciarPartida(String nivelId) {
    _partida = PartidaVida(
      nivel: _lab.niveles.firstWhere((n) => n.id == nivelId),
      meses: _lab.meses,
    );
    _recien = null;
  }

  @override
  void quitarPartida() => _partida = null;

  bool get _sinMovimiento => MediaQuery.disableAnimationsOf(context);

  /// Evalúa una jugada con [jugar] y avisa al armazón.
  void _jugar(bool Function(PartidaVida p) jugar, {String? recien}) {
    final partida = _partida!;
    if (partida.retoCompleto) return;
    final estabaCompleta = partida.completa;
    if (!iniciarPasoEvaluado()) return;
    context.sonidoSeleccion();
    late bool acierto;
    setState(() {
      acierto = jugar(partida);
      if (acierto) _recien = recien;
    });
    registrarJugada(
      acierto: acierto,
      estabaCompleta: estabaCompleta,
      alContinuar: () {
        if (!mounted || _partida != partida) return;
        if (partida.retoCompleto && !partida.esUltimo) {
          setState(() {
            partida.avanzar();
            _recien = null;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) => construirPagina(context);

  @override
  Widget construirJuego(BuildContext context, double ancho) {
    final partida = _partida!;
    final reto = partida.reto;
    final colores = context.coloresNaturales;
    final total = partida.nivel.retos.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colores.superficie(const Color(0xFFFCE7F3)),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Texto(
                'Reto ${partida.indiceReto + 1} de $total',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF9D174D)),
                ),
              ),
            ),
            Texto(
              reto.titulo,
              key: const Key('vida-titulo-reto'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('vida-progreso'),
            value: partida.progreso,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            semanticsLabel: context.traducir('Progreso del nivel'),
          ),
        ),
        const SizedBox(height: 10),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: actividad.quien,
            frase: partida.resultado?.frase ?? partida.nivel.intro,
            gesto: partida.resultado?.gesto ?? 'hola',
            compacta: true,
          ),
        ),
        const SizedBox(height: 10),
        if (reto.tipo != 'pregunta' && reto.tipo != 'dividir') ...[
          Texto(
            reto.pregunta,
            key: Key('vida-pregunta-${reto.id}'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: colores.contenido(const Color(0xFF334155)),
            ),
          ),
          const SizedBox(height: 10),
        ],
        KeyedSubtree(
          key: ValueKey('reto-${partida.nivel.id}-${reto.id}'),
          child: switch (reto.tipo) {
            'linea' => _linea(context, partida, ancho),
            'meses' => _meses(context, partida, ancho),
            'elegir' => _elegir(context, partida, ancho),
            'clasificar' => _clasificar(context, partida, ancho),
            'dividir' => _dividir(context, partida, ancho),
            _ => _pregunta(context, partida, ancho),
          },
        ),
      ],
    );
  }

  // ---- linea ----

  Widget _linea(BuildContext context, PartidaVida partida, double ancho) {
    final reto = partida.reto;
    final total = reto.etapas.length;
    // Las tarjetas salen barajadas, pero no se mueven mientras se juega: la
    // que se coloca deja su hueco vacío.
    final tarjetas = [
      for (final id in partida.ordenTarjetas)
        reto.etapas.firstWhere((e) => e.id == id),
    ];
    final quedan = partida.colocados.length < total;
    const separacion = 6.0;
    final lado = ((ancho - 20 - separacion * (total - 1)) / total)
        .floorToDouble();
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DragTarget<String>(
          onWillAcceptWithDetails: (_) => !partida.retoCompleto,
          onAcceptWithDetails: (d) =>
              _jugar((p) => p.colocar(d.data), recien: d.data),
          builder: (context, candidatos, _) => AnimatedContainer(
            key: const Key('linea-vida'),
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colores.superficie(
                candidatos.isNotEmpty
                    ? const Color(0xFFFFFBEB)
                    : const Color(0xFFFFFDF7),
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colores.borde(
                  candidatos.isNotEmpty
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFE2DEC9),
                ),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                // La flecha del tiempo, por detrás de los huecos.
                Positioned(
                  left: lado / 2,
                  right: lado / 2,
                  top: math.min(lado, 76) / 2 - 2,
                  child: Container(
                    height: 4,
                    color: colores.borde(const Color(0xFFFBCFE8)),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < total; i++) ...[
                      if (i > 0) const SizedBox(width: separacion),
                      SizedBox(
                        width: lado,
                        child: _HuecoLinea(
                          numero: i + 1,
                          etapa: i < partida.colocados.length
                              ? reto.etapas[i]
                              : null,
                          toca: partida.hueco == i,
                          lado: lado,
                          recien:
                              _recien != null &&
                              partida.colocados.elementAtOrNull(i) == _recien,
                          sinMovimiento: _sinMovimiento,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (quedan) ...[
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final columnas = c.maxWidth >= 560 ? 5 : 3;
              const hueco = 8.0;
              final w = ((c.maxWidth - hueco * (columnas - 1)) / columnas)
                  .floorToDouble();
              return Wrap(
                spacing: hueco,
                runSpacing: hueco,
                alignment: WrapAlignment.center,
                children: [
                  for (final e in tarjetas)
                    SizedBox(
                      width: w,
                      child: _TarjetaEtapa(
                        etapa: e,
                        ancho: w,
                        puesta: partida.colocados.contains(e.id),
                        fallo: partida.fallo == e.id,
                        onElegir: () =>
                            _jugar((p) => p.colocar(e.id), recien: e.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  // ---- meses ----

  Widget _meses(BuildContext context, PartidaVida partida, double ancho) {
    final colores = context.coloresNaturales;
    final mes = partida.mesVisto;
    final datos = partida.meses[mes - 1];
    final pregunta = partida.preguntaMes;
    final escena = math.min(ancho * .5, 210.0);
    final duracion = _sinMovimiento
        ? Duration.zero
        : const Duration(milliseconds: 500);
    final ficha = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Texto(
          'Mes $mes',
          key: const Key('vida-mes-visto'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: colores.contenido(const Color(0xFF9D174D)),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            DibujoVida(id: datos.dibujo, tamano: 46),
            const SizedBox(width: 6),
            Expanded(
              child: Texto(
                '${datos.medida} · ${datos.nombre}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (partida.datoVisible(mes))
          Texto(
            datos.dato,
            key: Key('vida-dato-$mes'),
            style: const TextStyle(fontSize: 13, height: 1.25),
          )
        else
          Texto(
            'Lo que pasa este mes lo descubrirás cuando lo aciertes.',
            key: Key('vida-dato-oculto-$mes'),
            style: TextStyle(
              fontSize: 13,
              height: 1.25,
              fontStyle: FontStyle.italic,
              color: colores.contenido(const Color(0xFF64748B)),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFEEF2FF)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colores.borde(const Color(0xFFC7D2FE)),
              width: 2,
            ),
          ),
          child: Texto(
            pregunta.pregunta,
            key: Key('vida-mes-pregunta-${pregunta.id}'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: colores.contenido(const Color(0xFF3730A3)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: mes.toDouble()),
              duration: duracion,
              curve: Curves.easeOutCubic,
              builder: (context, m, _) => SizedBox.square(
                dimension: escena,
                child: CustomPaint(
                  key: const Key('vida-utero'),
                  painter: PintorUtero(m),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: ficha),
          ],
        ),
        const SizedBox(height: 10),
        // Los nueve meses, en fila: se toca uno para verlo.
        Row(
          children: [
            for (var m = 1; m <= 9; m++) ...[
              if (m > 1) const SizedBox(width: 4),
              Expanded(
                child: _ChipMes(
                  mes: m,
                  visto: m == mes,
                  fallo: partida.fallo == '$m',
                  onTap: () {
                    context.sonidoToque();
                    setState(() => partida.mirarMes(m));
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          key: const Key('mes-responder'),
          style: EstilosJuego.accion,
          onPressed: partida.retoCompleto
              ? null
              : () => _jugar((p) => p.responderMes()),
          icon: const Icon(Icons.check_circle_outline_rounded),
          label: Texto('Es en el mes $mes'),
        ),
      ],
    );
  }

  // ---- elegir ----

  Widget _elegir(BuildContext context, PartidaVida partida, double ancho) {
    final reto = partida.reto;
    final opciones = BarajadorOpciones.ordenRespuestas(
      opciones: reto.opciones,
      idDe: (o) => o.id,
    );
    final columnas = ancho >= 560 ? 4 : 3;
    const hueco = 8.0;
    final w = ((ancho - hueco * (columnas - 1)) / columnas).floorToDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          'Encontradas: ${partida.encontradas.length} de ${reto.aciertos}',
          key: const Key('vida-encontradas'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: hueco,
          runSpacing: hueco,
          alignment: WrapAlignment.center,
          children: [
            for (final o in opciones)
              SizedBox(
                width: w,
                child: _TarjetaOpcion(
                  opcion: o,
                  ancho: w,
                  estado: partida.encontradas.contains(o.id)
                      ? true
                      : partida.descartadas.contains(o.id)
                      ? false
                      : null,
                  onTap: () => _jugar((p) => p.elegir(o.id)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ---- clasificar ----

  Widget _clasificar(BuildContext context, PartidaVida partida, double ancho) {
    final reto = partida.reto;
    final elemento = partida.elemento;
    final grupos = reto.grupos;
    final columnas = grupos.length <= 3 || ancho >= 560 ? grupos.length : 2;
    const hueco = 8.0;
    final w = ((ancho - hueco * (columnas - 1)) / columnas).floorToDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: elemento == null
              ? const SizedBox(height: 8)
              : _ElementoArrastrable(
                  key: ValueKey('elemento-actual-${elemento.id}'),
                  elemento: elemento,
                  sinMovimiento: _sinMovimiento,
                ),
        ),
        const SizedBox(height: 4),
        Texto(
          '${partida.clasificados.length} de ${reto.elementos.length}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: context.coloresNaturales.contenido(const Color(0xFF64748B)),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: hueco,
          runSpacing: hueco,
          alignment: WrapAlignment.center,
          children: [
            for (final g in grupos)
              SizedBox(
                width: w,
                child: _GrupoDestino(
                  grupo: g,
                  ancho: w,
                  dentro: [
                    for (final e in reto.elementos)
                      if (partida.clasificados[e.id] == g.id) e,
                  ],
                  recien: _recien,
                  fallo: partida.fallo == g.id,
                  activo: elemento != null,
                  onSoltar: () {
                    final e = partida.elemento;
                    if (e == null) return;
                    _jugar((p) => p.clasificar(g.id), recien: e.id);
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ---- dividir ----

  Widget _dividir(BuildContext context, PartidaVida partida, double ancho) {
    final colores = context.coloresNaturales;
    final reto = partida.reto;
    final fase = partida.faseDivision;
    final escena = math.min(ancho * .62, 230.0);
    final ultimoDia = reto.pasos.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: TweenAnimationBuilder<double>(
            key: ValueKey('division-${partida.dia}'),
            tween: Tween(begin: _sinMovimiento ? 1 : 0, end: 1),
            duration: _sinMovimiento
                ? Duration.zero
                : const Duration(milliseconds: 1100),
            builder: (context, t, _) => SizedBox.square(
              dimension: escena,
              child: CustomPaint(
                key: const Key('vida-division'),
                painter: PintorDivision(divisiones: partida.dia, t: t),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          partida.dia == 0
              ? 'Día 0: hay 1 célula, el cigoto.'
              : 'Día ${partida.dia}: hay ${partida.celulas} células.',
          key: const Key('vida-celulas'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: colores.contenido(const Color(0xFF3730A3)),
          ),
        ),
        const SizedBox(height: 6),
        // Los días del reto, para ver por dónde va.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var d = 0; d <= ultimoDia; d++) ...[
              if (d > 0) const SizedBox(width: 6),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colores.contenido(
                    d <= partida.dia
                        ? const Color(0xFF6366F1)
                        : const Color(0xFFE0E7FF),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (!partida.retoCompleto) ...[
          const SizedBox(height: 8),
          switch (fase) {
            FaseDivision.predecir => _predecirDivision(context, partida),
            FaseDivision.mirar => FilledButton.icon(
              key: const Key('dividir-dia'),
              style: EstilosJuego.accion,
              onPressed: pasoBloqueado
                  ? null
                  : () {
                      context.sonidoToque();
                      setState(partida.pasarDia);
                    },
              icon: const Icon(Icons.wb_sunny_outlined),
              label: Texto('Pasa un día: día ${partida.dia + 1}'),
            ),
            FaseDivision.pregunta => PreguntaTest(
              key: ValueKey('pregunta-vida-${reto.id}'),
              etiqueta: partida.esUltimo ? 'Pregunta final' : 'Pregunta',
              enunciado: reto.preguntaFinal,
              opciones: [
                for (final o in BarajadorOpciones.ordenRespuestas(
                  opciones: reto.opciones,
                  idDe: (o) => o.id,
                ))
                  OpcionTest(id: o.id, texto: o.nombre),
              ],
              respuesta: reto.respuesta,
              elegida: partida.eleccion,
              claveOpcion: (id) => Key('pregunta-${reto.id}-$id'),
              onResponder: (id) => _jugar((p) => p.responderDivision(id)),
            ),
          },
        ],
      ],
    );
  }

  Widget _predecirDivision(BuildContext context, PartidaVida partida) {
    final colores = context.coloresNaturales;
    // Las respuestas, siempre de menor a mayor.
    final opciones = prediccionesDivision(partida.celulas);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          partida.dia == 0
              ? partida.reto.pregunta
              : 'Mañana, cada célula se volverá a dividir en dos. '
                    '¿Cuántas habrá el día ${partida.dia + 1}?',
          key: Key('vida-pregunta-${partida.reto.id}'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, n) in opciones.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: Key('dividir-$n'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    side: BorderSide(
                      color: colores.borde(
                        partida.fallo == '$n'
                            ? EstilosJuego.fallo
                            : const Color(0xFFA5B4FC),
                      ),
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _jugar((p) => p.predecir(n)),
                  child: Texto(
                    '$n',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ---- pregunta ----

  Widget _pregunta(BuildContext context, PartidaVida partida, double ancho) {
    final reto = partida.reto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DibujoVida(
            id: reto.dibujo,
            tamano: math.min(ancho * .4, 130.0),
          ),
        ),
        const SizedBox(height: 8),
        PreguntaTest(
          key: ValueKey('pregunta-vida-${reto.id}'),
          etiqueta: partida.esUltimo ? 'Pregunta final' : 'Pregunta',
          enunciado: reto.pregunta,
          opciones: [
            for (final o in BarajadorOpciones.ordenRespuestas(
              opciones: reto.opciones,
              idDe: (o) => o.id,
            ))
              OpcionTest(id: o.id, texto: o.nombre),
          ],
          respuesta: reto.respuesta,
          elegida: partida.eleccion,
          claveOpcion: (id) => Key('pregunta-${reto.id}-$id'),
          onResponder: (id) => _jugar((p) => p.responder(id)),
        ),
      ],
    );
  }
}

/// Un hueco de la línea de la vida.
class _HuecoLinea extends StatelessWidget {
  const _HuecoLinea({
    required this.numero,
    required this.etapa,
    required this.toca,
    required this.lado,
    required this.recien,
    required this.sinMovimiento,
  });

  final int numero;
  final EtapaVida? etapa;
  final bool toca;
  final double lado;
  final bool recien;
  final bool sinMovimiento;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final puesta = etapa;
    final dibujo = math.min(lado, 76.0);
    final borde = puesta != null
        ? EstilosJuego.acierto
        : toca
        ? const Color(0xFFF59E0B)
        : const Color(0xFFD6D3D1);
    Widget circulo = Container(
      width: dibujo,
      height: dibujo,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colores.superficie(
          toca ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
        ),
        border: Border.all(color: colores.borde(borde), width: toca ? 2.6 : 2),
      ),
      child: puesta != null
          ? DibujoVida(id: puesta.dibujo, tamano: dibujo)
          : Center(
              child: Text(
                toca ? '?' : '$numero',
                style: TextStyle(
                  fontSize: dibujo * .34,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(
                    toca ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ),
    );
    if (recien && !sinMovimiento) {
      circulo = TweenAnimationBuilder<double>(
        tween: Tween(begin: .4, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.elasticOut,
        builder: (context, s, child) => Transform.scale(scale: s, child: child),
        child: circulo,
      );
    }
    return Column(
      key: Key('hueco-vida-${numero - 1}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        circulo,
        const SizedBox(height: 3),
        if (puesta != null) ...[
          // Una sola palabra larga («Fecundación») se encoge en vez de
          // partirse por la mitad.
          if (puesta.nombre.contains(' '))
            Texto(
              puesta.nombre,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.05,
                fontWeight: FontWeight.w900,
                color: colores.contenido(const Color(0xFF14532D)),
              ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Texto(
                puesta.nombre,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF14532D)),
                ),
              ),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Texto(
              puesta.cuando,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: colores.contenido(const Color(0xFF15803D)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Una etapa por colocar: se arrastra a la línea o se toca.
class _TarjetaEtapa extends StatelessWidget {
  const _TarjetaEtapa({
    required this.etapa,
    required this.ancho,
    required this.puesta,
    required this.fallo,
    required this.onElegir,
  });

  final EtapaVida etapa;
  final double ancho;

  /// Ya está en la línea: solo queda su hueco, para que las demás no se
  /// muevan.
  final bool puesta;
  final bool fallo;
  final VoidCallback onElegir;

  Widget _cara(BuildContext context, {double opacidad = 1}) {
    final colores = context.coloresNaturales;
    return Opacity(
      opacity: opacidad,
      child: Container(
        width: ancho,
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
        decoration: BoxDecoration(
          color: colores.superficie(
            fallo ? const Color(0xFFFFF7ED) : Colors.white,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colores.borde(
              fallo ? EstilosJuego.fallo : EstilosJuego.borde,
            ),
            width: fallo ? 2.6 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: colores.sombra(EstilosJuego.borde),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DibujoVida(id: etapa.dibujo, tamano: math.min(ancho - 22, 80.0)),
            const SizedBox(height: 4),
            Texto(
              etapa.nombre,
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => puesta
      ? ExcludeSemantics(child: _cara(context, opacidad: 0))
      : Semantics(
          button: true,
          label: context.traducir(etapa.nombre),
          child: Draggable<String>(
            data: etapa.id,
            onDragStarted: () => context.sonidoSeleccion(),
            feedback: Material(
              color: Colors.transparent,
              child: _cara(context, opacidad: .9),
            ),
            childWhenDragging: _cara(context, opacidad: .3),
            child: GestureDetector(
              key: Key('paso-${etapa.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: onElegir,
              child: _cara(context),
            ),
          ),
        );
}

class _ChipMes extends StatelessWidget {
  const _ChipMes({
    required this.mes,
    required this.visto,
    required this.fallo,
    required this.onTap,
  });

  final int mes;
  final bool visto;
  final bool fallo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Semantics(
      button: true,
      selected: visto,
      label: context.traducir('Mes $mes'),
      child: Material(
        color: colores.superficie(
          visto
              ? const Color(0xFFDB2777)
              : fallo
              ? const Color(0xFFFFF7ED)
              : const Color(0xFFFDF2F8),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: colores.borde(
              fallo && !visto ? EstilosJuego.fallo : const Color(0xFFF9A8D4),
            ),
            width: 2,
          ),
        ),
        child: InkWell(
          key: Key('mes-$mes'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                '$mes',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: visto
                      ? Colors.white
                      : colores.contenido(const Color(0xFF9D174D)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una opción de `elegir`. [estado]: true si era buena, false si no, null
/// si aún no se ha tocado.
class _TarjetaOpcion extends StatelessWidget {
  const _TarjetaOpcion({
    required this.opcion,
    required this.ancho,
    required this.estado,
    required this.onTap,
  });

  final OpcionVida opcion;
  final double ancho;
  final bool? estado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final (fondo, borde) = switch (estado) {
      true => (const Color(0xFFF0FDF4), EstilosJuego.acierto),
      false => (const Color(0xFFFFF7ED), EstilosJuego.fallo),
      null => (Colors.white, EstilosJuego.borde),
    };
    return Semantics(
      button: true,
      label: context.traducir(opcion.nombre),
      child: Opacity(
        opacity: estado == false ? .55 : 1,
        child: Material(
          color: colores.superficie(fondo),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colores.borde(borde), width: 2.4),
          ),
          child: InkWell(
            key: Key('elegir-${opcion.id}'),
            borderRadius: BorderRadius.circular(16),
            onTap: estado == null ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DibujoVida(
                    id: opcion.dibujo,
                    tamano: math.min(ancho - 22, 76.0),
                  ),
                  const SizedBox(height: 4),
                  Texto(
                    opcion.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El elemento que hay que clasificar ahora: con dibujo o como frase.
class _ElementoArrastrable extends StatelessWidget {
  const _ElementoArrastrable({
    required this.elemento,
    required this.sinMovimiento,
    super.key,
  });

  final ElementoVida elemento;
  final bool sinMovimiento;

  Widget _cara(BuildContext context, {double opacidad = 1}) {
    final colores = context.coloresNaturales;
    final conDibujo = elemento.dibujo.isNotEmpty;
    return Opacity(
      opacity: opacidad,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colores.superficie(const Color(0xFFFFFBEB)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colores.borde(const Color(0xFFF59E0B)),
            width: 2.4,
          ),
          boxShadow: [
            BoxShadow(
              color: colores.sombra(const Color(0xFFFCD34D)),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (conDibujo) ...[
              DibujoVida(id: elemento.dibujo, tamano: 64),
              const SizedBox(width: 10),
            ] else ...[
              Icon(
                Icons.drag_indicator_rounded,
                color: colores.contenido(const Color(0xFFB45309)),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Texto(
                elemento.nombre,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cara = Draggable<String>(
      data: elemento.id,
      onDragStarted: () => context.sonidoSeleccion(),
      feedback: Material(
        color: Colors.transparent,
        child: _cara(context, opacidad: .9),
      ),
      childWhenDragging: _cara(context, opacidad: .3),
      child: KeyedSubtree(
        key: Key('elemento-${elemento.id}'),
        child: _cara(context),
      ),
    );
    if (sinMovimiento) return cara;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: child,
        ),
      ),
      child: cara,
    );
  }
}

/// Un grupo de `clasificar`: se suelta encima o se toca.
class _GrupoDestino extends StatelessWidget {
  const _GrupoDestino({
    required this.grupo,
    required this.ancho,
    required this.dentro,
    required this.recien,
    required this.fallo,
    required this.activo,
    required this.onSoltar,
  });

  final GrupoVida grupo;
  final double ancho;
  final List<ElementoVida> dentro;
  final String? recien;
  final bool fallo;
  final bool activo;
  final VoidCallback onSoltar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => activo,
      onAcceptWithDetails: (_) => onSoltar(),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return Semantics(
          button: true,
          label: context.traducir(grupo.nombre),
          child: Material(
            color: colores.superficie(
              encima
                  ? const Color(0xFFFFFBEB)
                  : fallo
                  ? const Color(0xFFFFF7ED)
                  : const Color(0xFFF8FAFC),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: colores.borde(
                  encima
                      ? const Color(0xFFF59E0B)
                      : fallo
                      ? EstilosJuego.fallo
                      : const Color(0xFFCBD5E1),
                ),
                width: encima || fallo ? 2.8 : 2,
              ),
            ),
            child: InkWell(
              key: Key('grupo-${grupo.id}'),
              borderRadius: BorderRadius.circular(18),
              onTap: activo ? onSoltar : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 96),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (grupo.dibujo.isNotEmpty)
                        DibujoVida(
                          id: grupo.dibujo,
                          tamano: math.min(ancho * .42, 52.0),
                        ),
                      Texto(
                        grupo.nombre,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (dentro.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final e in dentro)
                              _MiniElemento(
                                elemento: e,
                                recien: e.id == recien,
                              ),
                          ],
                        ),
                      ],
                    ],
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

class _MiniElemento extends StatelessWidget {
  const _MiniElemento({required this.elemento, required this.recien});

  final ElementoVida elemento;
  final bool recien;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: Key('clasificado-${elemento.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colores.superficie(
          recien ? const Color(0xFFDCFCE7) : const Color(0xFFF0FDF4),
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: colores.borde(
            recien ? EstilosJuego.acierto : const Color(0xFFBBF7D0),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (elemento.dibujo.isNotEmpty) ...[
            DibujoVida(id: elemento.dibujo, tamano: 22),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Texto(
              elemento.nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: colores.contenido(const Color(0xFF14532D)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
