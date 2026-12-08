import 'package:naturalmente/modelo/vida.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Las células que hay tras [divisiones] divisiones del cigoto.
int celulasTras(int divisiones) => 1 << divisiones;

/// Las tres respuestas que se ofrecen al predecir cuántas células habrá
/// tras dividirse [celulas]: el doble y dos que se le parecen, siempre de
/// menor a mayor.
List<int> prediccionesDivision(int celulas) => celulas == 1
    ? const [2, 3, 4]
    : [celulas + celulas ~/ 2, celulas * 2, celulas * 3];

/// Lo que toca hacer en un reto `dividir`.
enum FaseDivision { predecir, mirar, pregunta }

/// Estado de una partida de «Así empieza una vida», sin widgets.
///
/// El nivel es una ruta de retos que se hacen de uno en uno. Cada jugada se
/// evalúa al momento y deja en [resultado] lo que dice Natu: la explicación
/// al acertar y una pista, sin dar la respuesta, al fallar. Al terminar un
/// reto, [avanzar] pasa al siguiente.
///
/// Las respuestas nunca cambian de sitio mientras se juega un reto. Lo que se
/// ordena (las tarjetas de una línea, los elementos que se clasifican y las
/// preguntas de los meses) sale en un orden distinto en cada partida.
class PartidaVida {
  PartidaVida({required this.nivel, required this.meses}) {
    _prepararReto();
  }

  final NivelVida nivel;
  final List<MesVida> meses;

  int _reto = 0;
  Resultado? resultado;

  // Lo que se lleva hecho del reto actual.
  final List<String> colocados = [];
  final Set<String> encontradas = {};
  final Set<String> descartadas = {};
  final Map<String, String> clasificados = {};
  int buenas = 0;

  /// Lo último que se ha tocado sin acertar, para marcarlo.
  String? fallo;

  /// El mes que se está mirando en `meses`.
  int mesVisto = 1;

  /// La última respuesta elegida de una `pregunta`.
  String? eleccion;

  /// Los meses cuyo dato ya se ha descubierto en un reto `meses` con
  /// `descubrir`.
  final Set<int> descubiertos = {};

  /// Las divisiones que ha hecho el cigoto en `dividir`.
  int dia = 0;

  /// El orden de las tarjetas de una `linea`: nunca el de la historia.
  List<String> ordenTarjetas = const [];
  List<ElementoVida> _elementos = const [];
  List<PreguntaMes> _preguntas = const [];

  void _prepararReto() {
    final r = reto;
    final clave = 'vida-${nivel.id}-${r.id}';
    final ids = [for (final e in r.etapas) e.id];
    var orden = BarajadorOpciones.barajarIds(clave: clave, ids: ids);
    if (orden.length > 1 && orden.join(',') == ids.join(',')) {
      orden = [...orden.skip(1), orden.first];
    }
    ordenTarjetas = orden;
    _elementos = BarajadorOpciones.ordenPreguntas(
      clave: '$clave-elementos',
      preguntas: r.elementos,
    );
    _preguntas = BarajadorOpciones.ordenPreguntas(
      clave: '$clave-meses',
      preguntas: r.preguntas,
    );
  }

  int get indiceReto => _reto;
  RetoVida get reto => nivel.retos[_reto];
  bool get esUltimo => _reto == nivel.retos.length - 1;
  bool get retoCompleto => buenas >= reto.aciertos;
  bool get completa => esUltimo && retoCompleto;

  double get progreso {
    var total = 0;
    var hechas = 0;
    for (final (i, r) in nivel.retos.indexed) {
      total += r.aciertos;
      if (i < _reto) hechas += r.aciertos;
    }
    return (hechas + buenas) / total;
  }

  /// Pasa al reto siguiente, si el actual está terminado.
  void avanzar() {
    if (!retoCompleto || esUltimo) return;
    _reto++;
    colocados.clear();
    encontradas.clear();
    descartadas.clear();
    clasificados.clear();
    buenas = 0;
    fallo = null;
    mesVisto = 1;
    eleccion = null;
    descubiertos.clear();
    dia = 0;
    _prepararReto();
  }

  bool _evaluar(bool acierto, String frase) {
    if (acierto) {
      buenas++;
      fallo = null;
    }
    resultado = Resultado(
      acierto: acierto,
      estado: acierto ? 'bien' : 'mal',
      gesto: acierto ? 'feliz' : 'pista',
      frase: frase,
    );
    return acierto;
  }

  /// La frase de un acierto, con la del reto si es el último.
  String _explicar(String frase, {required bool ultimo}) =>
      ultimo && reto.bien.isNotEmpty ? '$frase ${reto.bien}' : frase;

  void _exigir(String tipo) {
    if (reto.tipo != tipo || retoCompleto) {
      throw StateError('Ahora no se puede jugar a $tipo.');
    }
  }

  bool get _ultimaJugada => buenas == reto.aciertos - 1;

  // ---- linea ----

  /// El hueco que toca rellenar en la línea.
  int get hueco => colocados.length;

  /// Las etapas que quedan por colocar.
  List<EtapaVida> get etapasPendientes => [
    for (final e in reto.etapas)
      if (!colocados.contains(e.id)) e,
  ];

  /// Pone [etapa] en el hueco que toca. Devuelve si era la buena.
  bool colocar(String etapa) {
    _exigir('linea');
    final buena = reto.etapas[hueco];
    if (etapa == buena.id) {
      final frase = _explicar(buena.bien, ultimo: _ultimaJugada);
      colocados.add(etapa);
      return _evaluar(true, frase);
    }
    fallo = etapa;
    return _evaluar(false, buena.pista);
  }

  // ---- meses ----

  PreguntaMes get preguntaMes =>
      _preguntas[buenas.clamp(0, _preguntas.length - 1)];

  /// Si se puede leer lo que pasa en [mes]: siempre, salvo en los retos que
  /// se descubren, donde solo tras acertarlo.
  bool datoVisible(int mes) => !reto.descubrir || descubiertos.contains(mes);

  void mirarMes(int mes) {
    if (mes < 1 || mes > 9) throw RangeError.range(mes, 1, 9);
    mesVisto = mes;
  }

  /// Responde que lo que se pregunta pasa en el mes que se está mirando.
  bool responderMes() {
    _exigir('meses');
    final pregunta = preguntaMes;
    if (mesVisto == pregunta.respuesta) {
      descubiertos.add(mesVisto);
      return _evaluar(true, _explicar(pregunta.bien, ultimo: _ultimaJugada));
    }
    fallo = '$mesVisto';
    return _evaluar(false, pregunta.pista);
  }

  // ---- elegir ----

  /// Toca una opción. Devuelve si era de las buenas.
  bool elegir(String id) {
    _exigir('elegir');
    final opcion = reto.opciones.firstWhere((o) => o.id == id);
    if (encontradas.contains(id) || descartadas.contains(id)) {
      throw StateError('La opción $id ya está tocada.');
    }
    if (opcion.correcta) {
      final faltan = reto.aciertos - buenas - 1;
      encontradas.add(id);
      return _evaluar(
        true,
        _explicar(opcion.frase, ultimo: faltan == 0) + _quedan(faltan),
      );
    }
    descartadas.add(id);
    fallo = id;
    return _evaluar(false, opcion.frase);
  }

  String _quedan(int faltan) => switch (faltan) {
    0 => '',
    1 => ' Te falta una.',
    _ => ' Te faltan $faltan.',
  };

  // ---- clasificar ----

  /// El elemento que hay que llevar ahora a su grupo.
  ElementoVida? get elemento => retoCompleto
      ? null
      : _elementos.firstWhere((e) => !clasificados.containsKey(e.id));

  /// Lleva el elemento actual a [grupo]. Devuelve si era el suyo.
  bool clasificar(String grupo) {
    _exigir('clasificar');
    final e = elemento!;
    if (e.grupo == grupo) {
      final frase = _explicar(e.bien, ultimo: _ultimaJugada);
      clasificados[e.id] = grupo;
      return _evaluar(true, frase);
    }
    fallo = grupo;
    return _evaluar(false, e.pista);
  }

  // ---- dividir ----

  /// Las células que hay ahora.
  int get celulas => celulasTras(dia);

  /// Se predice la primera división, se miran las de en medio día a día, se
  /// predice la última y se termina con la pregunta final, si la hay.
  FaseDivision get faseDivision {
    final ultima = reto.pasos.length;
    if (buenas == 0 || dia == ultima - 1) return FaseDivision.predecir;
    if (dia < ultima) return FaseDivision.mirar;
    return FaseDivision.pregunta;
  }

  /// Predice cuántas células habrá tras la siguiente división.
  bool predecir(int cuantas) {
    _exigir('dividir');
    if (faseDivision != FaseDivision.predecir) {
      throw StateError('Ahora no toca predecir.');
    }
    if (cuantas == celulas * 2) {
      dia++;
      return _evaluar(
        true,
        _explicar(reto.pasos[dia - 1], ultimo: _ultimaJugada),
      );
    }
    fallo = '$cuantas';
    return _evaluar(false, reto.pista);
  }

  /// Deja pasar un día: el cigoto se divide otra vez. No se evalúa.
  void pasarDia() {
    _exigir('dividir');
    if (faseDivision != FaseDivision.mirar) {
      throw StateError('Ahora no toca mirar.');
    }
    dia++;
    fallo = null;
    resultado = Resultado(
      acierto: false,
      estado: 'mirar',
      gesto: 'hola',
      frase: reto.pasos[dia - 1],
    );
  }

  /// Responde la pregunta que cierra `dividir`.
  bool responderDivision(String opcion) {
    _exigir('dividir');
    if (faseDivision != FaseDivision.pregunta) {
      throw StateError('Ahora no toca la pregunta.');
    }
    eleccion = opcion;
    final acierto = opcion == reto.respuesta;
    if (!acierto) fallo = opcion;
    return _evaluar(acierto, reto.frases[opcion] ?? '');
  }

  // ---- pregunta ----

  bool responder(String opcion) {
    _exigir('pregunta');
    eleccion = opcion;
    final acierto = opcion == reto.respuesta;
    if (!acierto) fallo = opcion;
    return _evaluar(acierto, reto.frases[opcion] ?? '');
  }
}
