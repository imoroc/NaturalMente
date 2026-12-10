import 'package:naturalmente/modelo/pelicula.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Qué pasó al poner una carta, plantar un trozo o contestar.
enum JugadaPelicula {
  /// La carta ya está en la tira o no se puede jugar ahora: no se evalúa.
  nada,

  /// Era la carta del fotograma que toca, el trozo que crece o la respuesta.
  acierto,

  /// Era otra: cuenta como intento.
  fallo,
}

/// Estado de una partida de «La película de la planta», sin widgets.
///
/// - En un rollo de tira, los fotogramas se llenan de uno en uno y en orden;
///   los que vienen ya puestos se saltan.
///   Poner la carta que toca la deja en la tira. Poner otra explica cuándo
///   pasa lo de esa carta y, a la segunda, da la pista del fotograma.
/// - En un rollo de vivero, se planta un trozo de la madre. Si no es el que
///   crece, Natu explica por qué se seca y, a la segunda, da la pista.
///
/// Al acabar un rollo se proyecta la película y después se pasa al
/// siguiente. Si el nivel tiene pregunta final, llega tras el último rollo.
class PartidaPelicula {
  PartidaPelicula({required this.nivel});

  final NivelPelicula nivel;

  var _rollo = 0;
  bool _proyectando = false;
  bool _respondida = false;
  final List<String> _puestas = [];
  final Map<String, int> _intentos = {};
  int _hechos = 0;

  Resultado? resultado;

  /// La última carta, trozo u opción que se eligió y no era.
  String? fallada;

  RolloPelicula? get rolloActual =>
      _rollo < nivel.rollos.length ? nivel.rollos[_rollo] : null;

  int get rollosHechos => _rollo + (_proyectando ? 1 : 0);

  int get totalPasos =>
      nivel.rollos.fold(0, (total, r) => total + r.pasos) +
      (nivel.preguntaFinal == null ? 0 : 1);

  double get progreso => _hechos / totalPasos;

  /// El rollo está terminado y se proyecta la película.
  bool get proyectando => _proyectando;

  /// Ya se han visto todos los rollos y falta la pregunta final.
  bool get enPregunta =>
      nivel.preguntaFinal != null &&
      _rollo == nivel.rollos.length &&
      !_respondida;

  bool get completa =>
      rollosHechos == nivel.rollos.length &&
      (nivel.preguntaFinal == null || _respondida);

  List<String> get puestas => List.unmodifiable(_puestas);

  bool puesta(String cartaId) => _puestas.contains(cartaId);

  /// Índice del fotograma que hay que llenar, o `null` si la tira está llena
  /// o el rollo es de vivero.
  int? get hueco {
    final rollo = rolloActual;
    if (rollo == null || rollo.vivero || _proyectando) return null;
    var porLlenar = _puestas.length;
    for (var i = 0; i < rollo.fotogramas.length; i++) {
      if (rollo.fotogramas[i].dado) continue;
      if (porLlenar == 0) return i;
      porLlenar--;
    }
    return null;
  }

  /// Si el fotograma [indice] ya se ve en la tira: viene dado o tiene carta.
  bool lleno(int indice) {
    final rollo = rolloActual;
    if (rollo == null || rollo.vivero) return false;
    if (rollo.fotogramas[indice].dado) return true;
    return rollo.fotogramas
        .take(indice + 1)
        .where((f) => !f.dado)
        .length <=
        _puestas.length;
  }

  /// El fotograma que se ve en la pantalla grande: el último lleno antes del
  /// que toca o, si no hay, el primero que viene dado (el final al que hay
  /// que llegar).
  int? get enPantalla {
    final rollo = rolloActual;
    if (rollo == null || rollo.vivero) return null;
    final limite = hueco ?? rollo.fotogramas.length;
    for (var i = limite - 1; i >= 0; i--) {
      if (lleno(i)) return i;
    }
    for (var i = limite; i < rollo.fotogramas.length; i++) {
      if (lleno(i)) return i;
    }
    return null;
  }

  FotogramaPelicula? get fotogramaActual {
    final indice = hueco;
    return indice == null ? null : rolloActual!.fotogramas[indice];
  }

  /// Si poner [id] terminaría el nivel (para lanzar el cierre a tiempo).
  bool completaria(String id) {
    final pregunta = nivel.preguntaFinal;
    if (enPregunta) return id == pregunta!.respuesta;
    final rollo = rolloActual;
    if (rollo == null || _proyectando || pregunta != null) return false;
    if (rollo != nivel.rollos.last) return false;
    if (rollo.vivero) return id == rollo.respuesta;
    return _puestas.length == rollo.pasos - 1 && id == fotogramaActual?.id;
  }

  /// Pone la carta en el fotograma que toca o planta el trozo en la maceta.
  JugadaPelicula poner(String id) {
    final rollo = rolloActual;
    if (rollo == null || _proyectando) return JugadaPelicula.nada;
    return rollo.vivero ? _plantar(rollo, id) : _ponerCarta(rollo, id);
  }

  JugadaPelicula _ponerCarta(RolloPelicula rollo, String cartaId) {
    final fotograma = fotogramaActual;
    if (fotograma == null) return JugadaPelicula.nada;
    final carta = rollo.carta(cartaId);
    if (carta == null || _puestas.contains(cartaId)) {
      return JugadaPelicula.nada;
    }
    if (cartaId != fotograma.id) {
      _fallo(fotograma.id, cartaId, carta.aviso, fotograma.pista);
      return JugadaPelicula.fallo;
    }
    fallada = null;
    _puestas.add(cartaId);
    _hechos++;
    final fin = _puestas.length == rollo.pasos;
    if (fin) _proyectando = true;
    resultado = Resultado(
      acierto: true,
      frase: fin ? _cierreRollo(rollo, fotograma.como) : fotograma.como,
      estado: fin ? 'proyectar' : 'puesta',
      gesto: 'feliz',
    );
    return JugadaPelicula.acierto;
  }

  JugadaPelicula _plantar(RolloPelicula rollo, String trozoId) {
    final trozo = rollo.trozo(trozoId);
    if (trozo == null) return JugadaPelicula.nada;
    if (trozoId != rollo.respuesta) {
      _fallo(rollo.id, trozoId, trozo.aviso, rollo.pista);
      return JugadaPelicula.fallo;
    }
    fallada = null;
    _puestas.add(trozoId);
    _hechos++;
    _proyectando = true;
    resultado = Resultado(
      acierto: true,
      frase: _cierreRollo(rollo, rollo.como),
      estado: 'proyectar',
      gesto: 'feliz',
    );
    return JugadaPelicula.acierto;
  }

  void _fallo(String paso, String elegido, String aviso, String pista) {
    final intento = (_intentos[paso] ?? 0) + 1;
    _intentos[paso] = intento;
    fallada = elegido;
    resultado = Resultado(
      acierto: false,
      frase: intento >= 2 ? '$aviso $pista' : aviso,
      estado: 'fallo',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  String _cierreRollo(RolloPelicula rollo, String como) => completa
      ? '$como ${rollo.bien} ${nivel.despedida}'
      : '$como ${rollo.bien}';

  /// Contesta la pregunta final.
  JugadaPelicula responder(String opcionId) {
    final pregunta = nivel.preguntaFinal;
    if (!enPregunta || pregunta == null) return JugadaPelicula.nada;
    if (!pregunta.opciones.any((o) => o.id == opcionId)) {
      return JugadaPelicula.nada;
    }
    final frase = pregunta.frases[opcionId]!;
    if (opcionId != pregunta.respuesta) {
      fallada = opcionId;
      resultado = Resultado(
        acierto: false,
        frase: frase,
        estado: 'fallo',
        gesto: 'pensando',
      );
      return JugadaPelicula.fallo;
    }
    fallada = null;
    _respondida = true;
    _hechos++;
    resultado = Resultado(
      acierto: true,
      frase: '$frase ${nivel.despedida}',
      estado: 'respondida',
      gesto: 'feliz',
    );
    return JugadaPelicula.acierto;
  }

  /// Pasa al rollo siguiente (o a la pregunta final) después de ver la
  /// película.
  void siguiente() {
    if (!_proyectando || completa) return;
    _rollo++;
    _proyectando = false;
    _puestas.clear();
    fallada = null;
    resultado = null;
  }
}
