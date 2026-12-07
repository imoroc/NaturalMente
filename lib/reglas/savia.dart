import 'package:naturalmente/modelo/savia.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «El viaje de la savia», sin widgets.
///
/// Casi todos los pasos se evalúan al elegir una opción. En `camino` y
/// `gases` se tocan varias cosas: cada toque bueno queda hecho y el acierto
/// llega con el último. En `corte`, antes hay que esperar a que suba el
/// colorante y cortar el tallo.
class PartidaSavia {
  PartidaSavia({required this.nivel});

  final NivelSavia nivel;

  var _indice = 0;
  var _fallos = 0;
  bool _hecho = false;
  bool _esperado = false;
  bool _cortado = false;
  final List<String> _tocadas = [];
  Resultado? resultado;

  /// La última opción elegida, para resaltarla.
  String? ultimaEleccion;

  int get indice => _indice;
  int get total => nivel.pasos.length;
  PasoSavia get paso => nivel.pasos[_indice];

  /// Si el paso actual ya está resuelto y espera para seguir.
  bool get hecho => _hecho;

  bool get completa => _hecho && _indice == total - 1;

  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Lo que ya se ha tocado bien en un paso de varios toques.
  List<String> get tocadas => List.unmodifiable(_tocadas);

  /// Si el tallo del paso `corte` ya está cortado y se ve por dentro.
  bool get cortado => _cortado;

  /// Si en el paso `corte` ya ha pasado la noche y el colorante ha subido.
  bool get esperado => _esperado;

  /// Deja pasar la noche en un paso `corte`. No se evalúa: solo deja ver.
  bool esperar() {
    if (paso.tipo != 'corte' || _esperado) return false;
    _esperado = true;
    return true;
  }

  /// Corta el tallo en un paso `corte`, después de esperar. Cortar no se
  /// evalúa: solo deja ver.
  bool cortar() {
    if (paso.tipo != 'corte' || !_esperado || _cortado) return false;
    _cortado = true;
    return true;
  }

  /// Si [opcion] completaría el paso: lo usa la pantalla para enseñar lo que
  /// pasa antes de evaluar.
  bool completaria(String opcion) {
    final p = paso;
    if (_hecho || !p.idsOpciones.contains(opcion)) return false;
    if (!p.porPartes) return opcion == p.respuesta;
    return _toqueBueno(opcion) && _tocadas.length == p.orden.length - 1;
  }

  bool _toqueBueno(String opcion) {
    final p = paso;
    if (_tocadas.contains(opcion)) return false;
    if (p.tipo == 'camino') return p.orden[_tocadas.length] == opcion;
    return p.orden.contains(opcion);
  }

  /// Elige o toca una opción del paso actual.
  ///
  /// Devuelve null si la opción no vale aquí, si ya estaba tocada, si el
  /// paso ya está hecho o si en un `corte` todavía no se ha cortado.
  Resultado? responder(String opcion) {
    final p = paso;
    if (_hecho || !p.idsOpciones.contains(opcion)) return null;
    if (p.tipo == 'corte' && !_cortado) return null;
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

  /// Si el último resultado fue un acierto a medias.
  bool get aMedias => resultado?.estado == 'parcial';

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
    _esperado = false;
    _cortado = false;
    _tocadas.clear();
    ultimaEleccion = null;
    resultado = null;
  }
}
