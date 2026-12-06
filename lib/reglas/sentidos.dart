import 'dart:math' as math;

import 'package:naturalmente/modelo/sentidos.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «Los cinco sentidos», sin widgets.
///
/// Casi todos los pasos se evalúan al elegir una opción. En `camino` se
/// tocan varios sitios en orden: cada toque bueno queda hecho y el acierto
/// llega con el último. En `experimento`, antes hay que hacer la prueba.
class PartidaSentidos {
  /// [pasos] es el orden de esta partida; sin él, el del catálogo.
  PartidaSentidos({required this.nivel, List<PasoSentidos>? pasos})
    : pasos = pasos ?? nivel.pasos;

  final NivelSentidos nivel;
  final List<PasoSentidos> pasos;

  var _indice = 0;
  var _fallos = 0;
  bool _hecho = false;
  bool _probado = false;
  final List<String> _tocadas = [];
  Resultado? resultado;

  /// La última opción elegida, para resaltarla.
  String? ultimaEleccion;

  int get indice => _indice;
  int get total => pasos.length;
  PasoSentidos get paso => pasos[_indice];

  /// Si el paso actual ya está resuelto y espera para seguir.
  bool get hecho => _hecho;

  bool get completa => _hecho && _indice == total - 1;

  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Lo que ya se ha tocado bien en un `camino`.
  List<String> get tocadas => List.unmodifiable(_tocadas);

  /// Si ya se ha hecho la prueba del `experimento` actual.
  bool get probado => _probado;

  /// Marca la prueba como hecha. Hacerla no se evalúa: solo deja contestar.
  bool probar() {
    if (paso.tipo != 'experimento' || _probado) return false;
    _probado = true;
    return true;
  }

  /// Si [opcion] completaría el paso: lo usa la pantalla para enseñar lo que
  /// pasa antes de evaluar.
  bool completaria(String opcion) {
    final p = paso;
    if (_hecho || !p.idsOpciones.contains(opcion)) return false;
    if (p.tipo == 'experimento' && !_probado) return false;
    if (!p.porPartes) return opcion == p.respuesta;
    return _toqueBueno(opcion) && _tocadas.length == p.orden.length - 1;
  }

  bool _toqueBueno(String opcion) =>
      !_tocadas.contains(opcion) && paso.orden[_tocadas.length] == opcion;

  /// Elige o toca una opción del paso actual.
  ///
  /// Devuelve null si la opción no vale aquí, si ya estaba tocada, si el
  /// paso ya está hecho o si en un `experimento` todavía no se ha probado.
  Resultado? responder(String opcion) {
    final p = paso;
    if (_hecho || !p.idsOpciones.contains(opcion)) return null;
    if (p.tipo == 'experimento' && !_probado) return null;
    if (p.porPartes) {
      if (_tocadas.contains(opcion)) return null;
      ultimaEleccion = opcion;
      if (!_toqueBueno(opcion)) return _fallo(p.frases[opcion] ?? p.mal);
      _tocadas.add(opcion);
      if (_tocadas.length < p.orden.length) {
        return resultado = Resultado(
          acierto: false,
          frase: p.parcial,
          estado: 'parcial',
          gesto: 'feliz',
        );
      }
      return _acertar();
    }
    ultimaEleccion = opcion;
    if (opcion != p.respuesta) return _fallo(p.frases[opcion] ?? p.mal);
    return _acertar();
  }

  Resultado _fallo(String frase) {
    _fallos++;
    final pista = paso.pista;
    return resultado = Resultado(
      acierto: false,
      frase: _fallos >= 2 && pista.isNotEmpty ? '$frase $pista' : frase,
      estado: 'mal',
      gesto: _fallos >= 2 ? 'pista' : 'pensando',
    );
  }

  Resultado _acertar() {
    _hecho = true;
    final ultimo = _indice == total - 1;
    return resultado = Resultado(
      acierto: true,
      frase: ultimo ? '${paso.bien} ${nivel.despedida}' : paso.bien,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  /// Tras un acierto, pasa al paso siguiente.
  void siguiente() {
    if (!_hecho || completa) return;
    _hecho = false;
    _indice++;
    _fallos = 0;
    _probado = false;
    _tocadas.clear();
    ultimaEleccion = null;
    resultado = null;
  }
}

/// La prueba de la regla: lo que cae una regla en caída libre durante
/// [segundos], en centímetros.
double caidaRegla(double segundos) => 100 * 9.8 * segundos * segundos / 2;

/// El tiempo, en segundos, que tarda una regla en caer [centimetros].
double tiempoCaida(double centimetros) {
  if (centimetros <= 0) return 0;
  return math.sqrt(2 * centimetros / 100 / 9.8);
}

/// La prueba del compás: la distancia más pequeña, en milímetros, a la que
/// se notan dos puntas en cada zona de la piel (valores típicos de un niño).
const umbralDosPuntos = {'yema': 3, 'palma': 10, 'brazo': 35, 'espalda': 45};

/// Cuántas puntas se notan en [zona] con las puntas a [milimetros].
int puntasNotadas(String zona, num milimetros) =>
    milimetros >= umbralDosPuntos[zona]! ? 2 : 1;
