import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/plato.dart';
import 'package:naturalmente/reglas/plato.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/dibujos_plato.dart';
import 'package:naturalmente/ui/escenas_plato.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/juego_propio.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Un plato que cuida».
///
/// - Fácil: la merienda. Cada alimento se arrastra (o se toca el sitio) a la
///   fiambrera de cada día o al tarro de los caprichos, que se van llenando.
/// - Medio: el plato que cuida, visto desde arriba. Cada alimento va a su
///   parte y se queda allí, hasta llenar el plato.
/// - Difícil: etiquetas de verdad. Se tocan las filas en rojo según el
///   semáforo, se comparan dos productos, se buscan ingredientes y se cuentan
///   los terrones de una lata.
///
/// Tras cada acierto el juego sigue solo; lo que se ha aprendido se queda
/// escrito encima de la pregunta siguiente.
class PlatoPage extends StatefulWidget {
  const PlatoPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<PlatoPage> createState() => _PlatoPageState();
}

class _PlatoPageState extends State<PlatoPage>
    with FeedbackAcierto<PlatoPage>, JuegoPropio<PlatoPage> {
  PartidaPlato? _partida;

  /// Lo que se explicó al acertar el paso anterior.
  String? _aprendido;

  /// La parte del plato o el sitio de la merienda sobre el que se arrastra.
  String? _sobre;

  JuegoPlato get _juego => widget.actividad.plato!;

  @override
  Actividad get actividad => widget.actividad;

  @override
  List<NivelJuegoPropio> get nivelesJuego => [
    for (final nivel in _juego.niveles)
      NivelJuegoPropio(
        id: nivel.id,
        nombre: nivel.nombre,
        curso: nivel.curso,
        resumen: nivel.resumen,
        curiosidad: nivel.curiosidad,
        muestras: [
          for (final id in switch (nivel.id) {
            'facil' => const ['plato-manzana', 'plato-bollo'],
            'medio' => const ['plato-brocoli', 'plato-lentejas'],
            _ => const ['plato-cereales', 'plato-yogur'],
          })
            DibujoPlato(id: id, tamano: 38),
        ],
      ),
  ];

  @override
  String? get nivelActual => _partida?.nivel.id;

  @override
  bool get partidaCompleta => _partida?.completa ?? false;

  @override
  String? get explicacionFinal => _partida?.nivel.despedida;

  @override
  void iniciarPartida(String nivelId) {
    final nivel = _juego.niveles.firstWhere((n) => n.id == nivelId);
    _partida = PartidaPlato(
      juego: _juego,
      nivel: nivel,
      pasos: BarajadorOpciones.ordenPreguntas(
        clave: 'plato-${nivel.id}',
        preguntas: nivel.pasos,
        desde: nivel.barajarDesde,
        hasta: nivel.barajarHasta,
      ),
    );
    _aprendido = null;
    _sobre = null;
  }

  @override
  void quitarPartida() => _partida = null;

  void _siguiente() {
    final partida = _partida!;
    _aprendido = partida.paso.bien;
    partida.siguiente();
    _sobre = null;
  }

  /// Formatea [valor] con la coma o el punto decimal del idioma.
  String _numero(double valor) {
    final ingles = IdiomaScope.of(context)?.codigo == 'en';
    var texto = valor == valor.roundToDouble()
        ? valor.toStringAsFixed(0)
        : valor.toStringAsFixed(valor < .1 ? 2 : 1);
    if (texto.contains('.')) {
      texto = texto
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
    return ingles ? texto : texto.replaceAll('.', ',');
  }

  void _elegir(String opcion) {
    final partida = _partida!;
    if (partida.hecho || partida.completa) return;
    final estabaCompleta = partida.completa;
    if (!iniciarPasoEvaluado()) return;
    final paso = partida.paso;
    String? porQue;
    if (paso.tipo == 'semaforo' &&
        filasSemaforo.contains(opcion) &&
        !partida.objetivo.contains(opcion)) {
      final valor = _juego.producto(paso.producto).valores[opcion]!;
      porQue =
          '${_numero(valor)} g de ${_nombreCorto[opcion]} en 100 g no pasa de '
          '${_numero(limitesSemaforo[opcion]!.mucho)} g: no está en rojo.';
    }
    Resultado? resultado;
    setState(() {
      _sobre = null;
      resultado = partida.responder(opcion, porQue: porQue);
    });
    final r = resultado;
    if (r == null) {
      terminarIntentoConPista();
      return;
    }
    if (r.estado == 'parcial') {
      context.sonidoSeleccion();
      terminarIntentoConPista();
      return;
    }
    registrarJugada(
      acierto: r.acierto,
      estabaCompleta: estabaCompleta,
      alContinuar: _siguiente,
      conservarTablero:
          partida.paso.tipo == 'merienda' || partida.paso.tipo == 'plato',
    );
  }

  void _contar(int cambio) {
    final partida = _partida!;
    if (pasoBloqueado) return;
    setState(() {
      if (partida.contar(cambio)) context.sonidoToque();
    });
  }

  void _comprobarTerrones() {
    final partida = _partida!;
    if (partida.hecho) return;
    final estabaCompleta = partida.completa;
    if (!iniciarPasoEvaluado()) return;
    Resultado? resultado;
    setState(() => resultado = partida.comprobarTerrones());
    if (resultado == null) {
      terminarIntentoConPista();
      return;
    }
    registrarJugada(
      acierto: resultado!.acierto,
      estabaCompleta: estabaCompleta,
      alContinuar: _siguiente,
    );
  }

  @override
  Widget build(BuildContext context) => construirPagina(context);

  @override
  Widget construirJuego(BuildContext context, double ancho) {
    final partida = _partida!;
    final paso = partida.paso;
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          'Paso ${partida.indice + 1} de ${partida.total}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('plato-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de Un plato que cuida'),
          ),
        ),
        const SizedBox(height: 10),
        if (_aprendido != null && partida.resultado == null) ...[
          Container(
            key: const Key('plato-aprendido'),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFFF0FDF4)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colores.borde(const Color(0xFF86EFAC))),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: colores.contenido(EstilosJuego.acierto),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Texto(
                    _sinCortes(_aprendido!),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: actividad.quien,
            frase: _sinCortes(
              partida.resultado?.frase ??
                  switch ((partida.indice == 0, _preguntaEscrita(paso))) {
                    (true, true) => partida.nivel.intro,
                    (true, false) => '${partida.nivel.intro} ${paso.pregunta}',
                    // La pregunta ya está escrita en su tarjeta.
                    (false, true) => 'Lee la pregunta y elige la respuesta.',
                    (false, false) => paso.pregunta,
                  },
            ),
            gesto: partida.resultado?.gesto ?? 'hola',
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey('plato-paso-${paso.id}'),
          child: switch (paso.tipo) {
            'merienda' => _merienda(partida, ancho),
            'plato' => _plato(partida, ancho),
            'semaforo' => _semaforo(partida, ancho),
            'comparar' => _comparar(partida, ancho),
            'ingredientes' => _ingredientes(partida),
            'terrones' => _terrones(partida, ancho),
            _ => _pregunta(partida, ancho),
          },
        ),
      ],
    );
  }

  /// [texto] traducido, sin que un número se separe de su unidad al
  /// partirse la línea.
  String _sinCortes(String texto) => context
      .traducir(texto)
      .replaceAllMapped(
        RegExp(r'(\d) (g|ml|kcal)\b'),
        (m) => '${m[1]}\u00A0${m[2]}',
      );

  /// Si [paso] es una pregunta de test, con el enunciado en su tarjeta.
  bool _preguntaEscrita(PasoPlato paso) =>
      paso.tipo == 'pregunta' && paso.opciones.any((o) => o.dibujo.isEmpty);

  // --- Lo que se arrastra ---

  /// El alimento del paso, grande, para arrastrarlo a su sitio.
  Widget _alimento(PasoPlato paso, {required bool visible}) {
    final dibujo = DibujoPlato(id: paso.alimento, tamano: 96);
    final tarjeta = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        dibujo,
        const SizedBox(height: 4),
        Texto(
          paso.nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
      ],
    );
    return SizedBox(
      height: 128,
      child: Center(
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
          ),
          child: Draggable<String>(
            key: ValueKey('alimento-${paso.id}'),
            data: paso.id,
            maxSimultaneousDrags: visible && !pasoBloqueado ? 1 : 0,
            feedback: Material(
              color: Colors.transparent,
              child: DibujoPlato(id: paso.alimento, tamano: 84),
            ),
            childWhenDragging: Opacity(opacity: .3, child: tarjeta),
            child: Semantics(
              label: context.traducir(paso.nombre),
              child: tarjeta,
            ),
          ),
        ),
      ),
    );
  }

  /// Un sitio que recibe el alimento al soltarlo encima o al tocarlo.
  Widget _destino({
    required String id,
    required String etiqueta,
    required Widget Function(bool encima) dibujo,
  }) {
    final partida = _partida!;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        if (partida.hecho || pasoBloqueado) return false;
        if (_sobre != id) setState(() => _sobre = id);
        return true;
      },
      onLeave: (_) {
        if (_sobre == id) setState(() => _sobre = null);
      },
      onAcceptWithDetails: (_) => _elegir(id),
      builder: (context, _, _) => Semantics(
        button: true,
        label: context.traducir(etiqueta),
        child: GestureDetector(
          key: Key('destino-$id'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _elegir(id),
          child: dibujo(_sobre == id),
        ),
      ),
    );
  }

  // --- Fácil: la merienda ---

  Widget _merienda(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    final guardados = [
      for (final (p, destino) in partida.colocados)
        if (p.tipo == 'merienda') (p, destino),
    ];
    final enFiambrera = [
      for (final (p, d) in guardados)
        if (d == 'cada-dia') p,
    ];
    final enTarro = [
      for (final (p, d) in guardados)
        if (d == 'de-vez-en-cuando') p,
    ];
    final lado = math.min((ancho - 12) / 2, 220.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _alimento(paso, visible: !partida.hecho),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _destino(
                id: 'cada-dia',
                etiqueta: 'Para cada día',
                dibujo: (encima) => _sitioMerienda(
                  etiqueta: 'Para cada día',
                  color: const Color(0xFF16A34A),
                  encima: encima,
                  escena: SizedBox(
                    width: lado,
                    height: lado * PintorFiambrera.alto / 100,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PintorFiambrera(resaltada: encima),
                          ),
                        ),
                        for (var i = 0; i < enFiambrera.length; i++)
                          _encima(
                            enFiambrera[i],
                            huecoFiambrera[i % huecoFiambrera.length],
                            lado,
                            lado * .24,
                          ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PintorFiambrera(
                              resaltada: encima,
                              delante: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _destino(
                id: 'de-vez-en-cuando',
                etiqueta: 'De vez en cuando',
                dibujo: (encima) => _sitioMerienda(
                  etiqueta: 'De vez en cuando',
                  color: const Color(0xFFEA580C),
                  encima: encima,
                  escena: SizedBox(
                    width: lado * .8,
                    height: lado * .8,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PintorTarro(resaltado: encima),
                          ),
                        ),
                        for (var i = 0; i < enTarro.length; i++)
                          _encima(
                            enTarro[i],
                            huecoTarro[i % huecoTarro.length],
                            lado * .8,
                            lado * .2,
                          ),
                        const Positioned.fill(
                          child: CustomPaint(
                            painter: PintorTarro(delante: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Un alimento ya guardado, centrado en [centro] (rejilla de 100).
  Widget _encima(PasoPlato paso, Offset centro, double lado, double tamano) =>
      Positioned(
        key: ValueKey('guardado-${paso.id}'),
        left: centro.dx * lado / 100 - tamano / 2,
        top: centro.dy * lado / 100 - tamano / 2,
        width: tamano,
        height: tamano,
        child: DibujoPlato(id: paso.alimento, tamano: tamano),
      );

  Widget _sitioMerienda({
    required String etiqueta,
    required Color color,
    required bool encima,
    required Widget escena,
  }) {
    final colores = context.coloresNaturales;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
      decoration: BoxDecoration(
        color: colores.superficie(
          encima ? color.withValues(alpha: .12) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(color.withValues(alpha: encima ? 1 : .55)),
          width: encima ? 3 : 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          escena,
          const SizedBox(height: 6),
          Texto(
            etiqueta,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: colores.contenido(color),
            ),
          ),
        ],
      ),
    );
  }

  // --- Medio: el plato que cuida ---

  Widget _plato(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    final lado = math.min(ancho, 360.0);
    final porSector = <String, List<PasoPlato>>{
      for (final s in sectoresPlato) s: [],
    };
    for (final (p, destino) in partida.colocados) {
      if (p.tipo == 'plato') porSector[destino]!.add(p);
    }
    final acertado = partida.hecho ? partida.objetivo.single : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _alimento(paso, visible: !partida.hecho),
        const SizedBox(height: 8),
        Center(
          child: PlatoConComida(
            lado: lado,
            contenido: {
              for (final e in porSector.entries)
                e.key: [for (final p in e.value) p.alimento],
            },
            resaltado: _sobre,
            acertado: acertado,
            sector: (id, rect, hijo) => Positioned.fromRect(
              rect: rect,
              child: _destino(
                id: id,
                etiqueta: _nombreSector[id]!,
                dibujo: (_) => hijo,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- Las preguntas ---

  Widget _pregunta(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    final opciones = BarajadorOpciones.ordenRespuestas(
      opciones: paso.opciones,
      idDe: (o) => o.id,
    );
    final conDibujos = opciones.every((o) => o.dibujo.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (paso.escena == 'plato-sin-verdura') ...[
          Center(
            child: PlatoConComida(
              key: const Key('escena-plato-sin-verdura'),
              lado: math.min(ancho * .7, 240.0),
              conPartes: false,
              contenido: const {
                'proteinas': ['plato-pescado'],
                'cereales': ['plato-arroz'],
              },
              grande: true,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (conDibujos)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in opciones)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _opcionConDibujo(partida, o),
                    ),
                  ),
              ],
            ),
          )
        else
          PreguntaTest(
            key: ValueKey('pregunta-${paso.id}'),
            etiqueta: 'Pregunta',
            enunciado: paso.pregunta,
            opciones: [
              for (final o in opciones) OpcionTest(id: o.id, texto: o.nombre),
            ],
            respuesta: paso.respuesta,
            elegida: partida.ultimaEleccion,
            claveOpcion: (id) => Key('opcion-$id'),
            onResponder: _elegir,
          ),
      ],
    );
  }

  Widget _opcionConDibujo(PartidaPlato partida, OpcionPlato opcion) {
    final colores = context.coloresNaturales;
    final fallo = partida.fallidas.contains(opcion.id);
    final bien = partida.tocadas.contains(opcion.id);
    final borde = bien
        ? EstilosJuego.acierto
        : fallo
        ? const Color(0xFFF97316)
        : const Color(0xFFD6CFC0);
    return Semantics(
      button: true,
      label: context.traducir(opcion.nombre),
      child: InkWell(
        key: Key('opcion-${opcion.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _elegir(opcion.id),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
          decoration: BoxDecoration(
            color: colores.superficie(
              bien
                  ? const Color(0xFFF0FDF4)
                  : fallo
                  ? const Color(0xFFFFF7ED)
                  : Colors.white,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colores.borde(borde), width: 2.5),
          ),
          child: Column(
            children: [
              Opacity(
                opacity: fallo ? .55 : 1,
                child: DibujoPlato(id: opcion.dibujo, tamano: 76),
              ),
              const SizedBox(height: 6),
              Texto(
                opcion.nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Difícil: las etiquetas ---

  Widget _producto(ProductoPlato producto, {double tamano = 64}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DibujoProducto(producto: producto, tamano: tamano),
      const SizedBox(width: 10),
      Flexible(
        child: Texto(
          producto.nombre,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
    ],
  );

  Widget _semaforo(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    final producto = _juego.producto(paso.producto);
    final etiqueta = EtiquetaNutricional(
      producto: producto,
      numero: _numero,
      tocables: partida.hecho ? const {} : filasSemaforo.toSet(),
      enRojo: partida.tocadas.toSet(),
      fallidas: partida.fallidas.toSet(),
      conSemaforo: partida.hecho,
      onTocar: _elegir,
    );
    final referencia = TablaSemaforo(numero: _numero);
    final ancha = ancho >= 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _producto(producto)),
        const SizedBox(height: 10),
        Texto(
          'Toca las filas que pasan del límite rojo.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: context.coloresNaturales.contenido(const Color(0xFF475569)),
          ),
        ),
        const SizedBox(height: 8),
        if (ancha)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: etiqueta),
              const SizedBox(width: 12),
              Expanded(child: referencia),
            ],
          )
        else ...[
          etiqueta,
          const SizedBox(height: 10),
          referencia,
        ],
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton.icon(
            key: const Key('semaforo-ninguna'),
            style: EstilosJuego.accion,
            onPressed: partida.hecho ? null : () => _elegir(ningunaEnRojo),
            icon: const Icon(Icons.do_not_disturb_on_outlined, size: 18),
            label: const Texto('Ninguna en rojo'),
          ),
        ),
      ],
    );
  }

  Widget _comparar(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final id in paso.productos) ...[
            if (id != paso.productos.first) const SizedBox(width: 8),
            Expanded(child: _tarjetaProducto(partida, _juego.producto(id))),
          ],
        ],
      ),
    );
  }

  Widget _tarjetaProducto(PartidaPlato partida, ProductoPlato producto) {
    final colores = context.coloresNaturales;
    final fallo = partida.fallidas.contains(producto.id);
    final bien = partida.tocadas.contains(producto.id);
    return Semantics(
      button: true,
      label: context.traducir(producto.nombre),
      child: InkWell(
        key: Key('producto-${producto.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _elegir(producto.id),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colores.superficie(
              bien
                  ? const Color(0xFFF0FDF4)
                  : fallo
                  ? const Color(0xFFFFF7ED)
                  : Colors.white,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colores.borde(
                bien
                    ? EstilosJuego.acierto
                    : fallo
                    ? const Color(0xFFF97316)
                    : const Color(0xFFD6CFC0),
              ),
              width: 2.5,
            ),
          ),
          child: Column(
            children: [
              DibujoProducto(producto: producto, tamano: 70),
              const SizedBox(height: 4),
              Texto(
                producto.nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 6),
              EtiquetaNutricional(
                producto: producto,
                numero: _numero,
                compacta: true,
                conSemaforo: partida.hecho,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ingredientes(PartidaPlato partida) {
    final paso = partida.paso;
    final producto = _juego.producto(paso.producto);
    final colores = context.coloresNaturales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _producto(producto)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colores.superficie(Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colores.borde(const Color(0xFF1E293B))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Texto(
                'Ingredientes',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final i in producto.ingredientes)
                    _ingrediente(partida, i),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ingrediente(PartidaPlato partida, OpcionPlato ingrediente) {
    final colores = context.coloresNaturales;
    final bien = partida.tocadas.contains(ingrediente.id);
    final fallo = partida.fallidas.contains(ingrediente.id);
    return Semantics(
      button: true,
      child: InkWell(
        key: Key('ingrediente-${ingrediente.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => _elegir(ingrediente.id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: colores.superficie(
              bien
                  ? const Color(0xFFDCFCE7)
                  : fallo
                  ? const Color(0xFFFFEDD5)
                  : const Color(0xFFF8FAFC),
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: colores.borde(
                bien
                    ? EstilosJuego.acierto
                    : fallo
                    ? const Color(0xFFF97316)
                    : const Color(0xFFCBD5E1),
              ),
              width: 1.6,
            ),
          ),
          child: Texto(
            ingrediente.nombre,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Widget _terrones(PartidaPlato partida, double ancho) {
    final paso = partida.paso;
    final colores = context.coloresNaturales;
    final lado = math.min(ancho, 340.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: DibujoPlato(id: paso.alimento, tamano: 84)),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: lado,
            height: lado * .6,
            child: CustomPaint(
              key: const Key('terrones-dibujo'),
              painter: PintorTerrones(partida.terrones),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              key: const Key('terrones-menos'),
              tooltip: context.traducir('Quitar un terrón'),
              onPressed: partida.hecho || partida.terrones == 0
                  ? null
                  : () => _contar(-1),
              icon: const Icon(Icons.remove_rounded),
            ),
            const SizedBox(width: 14),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Texto(
                  partida.terrones == 1
                      ? '1 terrón'
                      : '${partida.terrones} terrones',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: colores.contenido(const Color(0xFF1E293B)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            IconButton.filledTonal(
              key: const Key('terrones-mas'),
              tooltip: context.traducir('Añadir un terrón'),
              onPressed: partida.hecho ? null : () => _contar(1),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: FilledButton.icon(
            key: const Key('terrones-comprobar'),
            onPressed: partida.hecho || partida.terrones == 0
                ? null
                : _comprobarTerrones,
            icon: const Icon(Icons.check_rounded),
            label: const Texto('Comprobar'),
          ),
        ),
      ],
    );
  }
}

const _nombreSector = {
  'verduras': 'Verduras y frutas',
  'proteinas': 'Proteínas',
  'cereales': 'Cereales',
};

/// Cómo se llama cada fila de la etiqueta dentro de una frase.
const _nombreCorto = {
  'grasas': 'grasas',
  'saturadas': 'grasas saturadas',
  'azucares': 'azúcares',
  'sal': 'sal',
};

/// Cómo se llama cada fila en la tabla del semáforo.
const _nombreTabla = {
  'grasas': 'Grasas',
  'saturadas': 'Grasas saturadas',
  'azucares': 'Azúcares',
  'sal': 'Sal',
};

/// Cómo se llama cada fila en la etiqueta.
const _nombreFila = {
  'energia': 'Valor energético',
  'grasas': 'Grasas',
  'saturadas': 'de las cuales saturadas',
  'hidratos': 'Hidratos de carbono',
  'azucares': 'de los cuales azúcares',
  'fibra': 'Fibra',
  'proteinas': 'Proteínas',
  'sal': 'Sal',
};

const _colorNivel = {
  NivelSemaforo.poco: Color(0xFF22C55E),
  NivelSemaforo.algo: Color(0xFFF59E0B),
  NivelSemaforo.mucho: Color(0xFFDC2626),
};

/// El plato que cuida con lo que se ha puesto en cada parte. [sector]
/// construye la zona de cada parte (para soltar o tocar) sobre el plato.
class PlatoConComida extends StatelessWidget {
  const PlatoConComida({
    required this.lado,
    required this.contenido,
    this.resaltado,
    this.acertado,
    this.conPartes = true,
    this.grande = false,
    this.sector,
    super.key,
  });

  final double lado;
  final Map<String, List<String>> contenido;
  final String? resaltado;
  final String? acertado;
  final bool conPartes;

  /// Con los alimentos más grandes, para un plato sin partes.
  final bool grande;
  final Widget Function(String id, Rect zona, Widget hijo)? sector;

  static const _zonas = {
    'verduras': Rect.fromLTRB(3, 3, 50, 97),
    'proteinas': Rect.fromLTRB(50, 3, 97, 50),
    'cereales': Rect.fromLTRB(50, 50, 97, 97),
  };

  /// Dónde va la etiqueta de cada parte (rejilla de 100).
  static const _etiquetas = {
    'verduras': Offset(31, 50),
    'proteinas': Offset(70, 46.2),
    'cereales': Offset(70, 53.8),
  };

  @override
  Widget build(BuildContext context) {
    final u = lado / 100;
    final tamano = lado * (grande ? .3 : .16);
    return SizedBox(
      width: lado,
      height: lado,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: PintorPlatoQueCuida(
                resaltado: resaltado,
                acertado: acertado,
                conPartes: conPartes,
              ),
            ),
          ),
          if (conPartes)
            for (final MapEntry(key: id, value: c) in _etiquetas.entries)
              Positioned(
                left: c.dx * u - 60,
                top: c.dy * u - 10,
                width: 120,
                height: 20,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .75),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Texto(
                      _nombreSector[id]!,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: lado < 300 ? 10.5 : 12,
                        fontWeight: FontWeight.w900,
                        color: Color.lerp(
                          coloresSectorPlato[id],
                          Colors.black,
                          .35,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          for (final MapEntry(key: id, value: comida) in contenido.entries)
            for (var i = 0; i < comida.length; i++)
              Positioned(
                key: ValueKey('en-plato-${comida[i]}'),
                left:
                    (grande ? _centroGrande[id]! : huecosPlato[id]![i]).dx * u -
                    tamano / 2,
                top:
                    (grande ? _centroGrande[id]! : huecosPlato[id]![i]).dy * u -
                    tamano / 2,
                width: tamano,
                height: tamano,
                child: DibujoPlato(id: comida[i], tamano: tamano),
              ),
          if (sector != null)
            for (final MapEntry(key: id, value: z) in _zonas.entries)
              sector!(
                id,
                Rect.fromLTRB(z.left * u, z.top * u, z.right * u, z.bottom * u),
                const SizedBox.expand(),
              ),
        ],
      ),
    );
  }

  static const _centroGrande = {
    'verduras': Offset(30, 50),
    'proteinas': Offset(67, 32),
    'cereales': Offset(67, 68),
  };
}

/// El dibujo de un producto, con su marca si la tiene (la fresa del yogur
/// o el chorizo de las lentejas).
class DibujoProducto extends StatelessWidget {
  const DibujoProducto({required this.producto, this.tamano = 64, super.key});

  final ProductoPlato producto;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: tamano,
    height: tamano,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DibujoPlato(id: producto.dibujo, tamano: tamano),
        ),
        if (producto.marca.isNotEmpty)
          Positioned(
            right: -tamano * .08,
            bottom: -tamano * .04,
            width: tamano * .46,
            height: tamano * .46,
            child: CustomPaint(painter: PintorMarcaProducto(producto.marca)),
          ),
      ],
    ),
  );
}

/// La etiqueta de información nutricional de [producto], como la de un
/// envase de verdad: por cada 100 g, con las filas que se pueden tocar.
class EtiquetaNutricional extends StatelessWidget {
  const EtiquetaNutricional({
    required this.producto,
    required this.numero,
    this.tocables = const {},
    this.enRojo = const {},
    this.fallidas = const {},
    this.conSemaforo = false,
    this.compacta = false,
    this.onTocar,
    super.key,
  });

  final ProductoPlato producto;
  final String Function(double) numero;
  final Set<String> tocables;
  final Set<String> enRojo;
  final Set<String> fallidas;

  /// Si se pinta el color del semáforo de cada fila.
  final bool conSemaforo;
  final bool compacta;
  final ValueChanged<String>? onTocar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tinta = colores.contenido(const Color(0xFF111827));
    final letra = compacta ? 11.0 : 14.0;
    return Container(
      key: ValueKey('etiqueta-${producto.id}'),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        border: Border.all(color: tinta, width: compacta ? 1.2 : 2),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: EdgeInsets.all(compacta ? 5 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            compacta ? 'Por 100 g' : 'Información nutricional · por 100 g',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: letra + (compacta ? 0 : 1),
              color: tinta,
            ),
          ),
          Divider(height: compacta ? 6 : 10, thickness: 3, color: tinta),
          for (final fila in filasEtiqueta)
            if (!compacta || fila != 'hidratos' && fila != 'proteinas')
              _fila(context, fila, letra, tinta),
        ],
      ),
    );
  }

  Widget _fila(BuildContext context, String fila, double letra, Color tinta) {
    final colores = context.coloresNaturales;
    final valor = producto.valores[fila]!;
    final sub = fila == 'saturadas' || fila == 'azucares';
    final semaforo = filasSemaforo.contains(fila);
    final nivel = semaforo ? nivelSemaforo(fila, valor) : null;
    final roja = enRojo.contains(fila);
    final fallida = fallidas.contains(fila);
    final tocable = tocables.contains(fila) && !roja && !fallida;
    final texto = fila == 'energia'
        ? '${numero(valor)} kcal'
        : '${numero(valor)} g';
    final contenido = Container(
      padding: EdgeInsets.symmetric(
        vertical: compacta ? 2 : (semaforo ? 7 : 4),
        horizontal: 4,
      ),
      decoration: BoxDecoration(
        color: roja
            ? colores.superficie(const Color(0xFFFEE2E2))
            : fallida
            ? colores.superficie(const Color(0xFFF1F5F9))
            : null,
        border: Border(
          bottom: BorderSide(color: tinta.withValues(alpha: .35), width: .8),
        ),
      ),
      child: Row(
        children: [
          if (sub) SizedBox(width: compacta ? 6 : 14),
          Expanded(
            child: Texto(
              _nombreFila[fila]!,
              maxLines: 2,
              style: TextStyle(
                fontSize: letra,
                fontWeight: sub ? FontWeight.w600 : FontWeight.w800,
                color: tinta,
              ),
            ),
          ),
          Texto(
            texto,
            style: TextStyle(
              fontSize: letra,
              fontWeight: FontWeight.w900,
              color: tinta,
            ),
          ),
          if (semaforo && (conSemaforo || roja)) ...[
            const SizedBox(width: 6),
            Container(
              width: compacta ? 9 : 13,
              height: compacta ? 9 : 13,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _colorNivel[roja ? NivelSemaforo.mucho : nivel]!,
              ),
            ),
          ] else if (tocable && !compacta) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.touch_app_rounded,
              size: 15,
              color: colores.contenido(const Color(0xFF94A3B8)),
            ),
          ],
        ],
      ),
    );
    if (!semaforo || onTocar == null || compacta) return contenido;
    return Semantics(
      button: tocable,
      child: InkWell(
        key: Key('fila-$fila'),
        onTap: tocable ? () => onTocar!(fila) : null,
        child: contenido,
      ),
    );
  }
}

/// Los límites del semáforo por cada 100 g, para tenerlos a la vista.
class TablaSemaforo extends StatelessWidget {
  const TablaSemaforo({required this.numero, super.key});

  final String Function(double) numero;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tinta = colores.contenido(const Color(0xFF334155));
    Widget punto(NivelSemaforo n) => Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _colorNivel[n]),
    );
    TextStyle estilo([FontWeight peso = FontWeight.w700]) =>
        TextStyle(fontSize: 13, fontWeight: peso, color: tinta);
    return Container(
      key: const Key('tabla-semaforo'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.borde(const Color(0xFFCBD5E1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto('El semáforo, por cada 100 g', style: estilo(FontWeight.w900)),
          const SizedBox(height: 6),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  const SizedBox(),
                  Row(
                    children: [
                      punto(NivelSemaforo.poco),
                      const SizedBox(width: 4),
                      Flexible(child: Texto('Poco', style: estilo())),
                    ],
                  ),
                  Row(
                    children: [
                      punto(NivelSemaforo.mucho),
                      const SizedBox(width: 4),
                      Flexible(child: Texto('Mucho', style: estilo())),
                    ],
                  ),
                ],
              ),
              for (final fila in filasSemaforo)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Texto(
                        _nombreTabla[fila]!,
                        style: estilo(FontWeight.w800),
                      ),
                    ),
                    Texto(
                      'hasta ${numero(limitesSemaforo[fila]!.poco)} g',
                      style: estilo(),
                    ),
                    Texto(
                      'más de ${numero(limitesSemaforo[fila]!.mucho)} g',
                      style: estilo(),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              punto(NivelSemaforo.algo),
              const SizedBox(width: 4),
              Expanded(
                child: Texto(
                  'Entre los dos: algo.',
                  style: estilo(FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
