import 'package:naturalmente/modelo/circulacion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «El viaje de la sangre», sin widgets.
///
/// Cada paso se evalúa al elegir (dónde está el corazón, cómo late, adónde va
/// el glóbulo rojo, hacia dónde va el diafragma, a qué aparato pertenece un
/// órgano o una pregunta) o al soltar una sustancia en una parada.
class PartidaSangre {
  PartidaSangre({required this.nivel}) : _carga = {...nivel.cargaInicial} {
    _prepararParada();
  }

  final NivelSangre nivel;

  var _indice = 0;
  var _fallos = 0;
  bool _hecho = false;
  final Set<String> _carga;
  final Set<String> _movidas = {};
  Resultado? resultado;

  /// La última opción elegida, para resaltarla.
  String? ultimaEleccion;

  int get indice => _indice;
  int get total => nivel.pasos.length;
  PasoSangre get paso => nivel.pasos[_indice];

  /// Si el paso actual ya está resuelto y espera para seguir.
  bool get hecho => _hecho;

  bool get completa => _hecho && _indice == total - 1;

  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Lo que lleva ahora la sangre.
  Set<String> get carga => Set.unmodifiable(_carga);

  /// Si la sangre va cargada de oxígeno (rojo vivo) o no (rojo oscuro).
  bool get conOxigeno => _carga.contains('o2');

  /// Lo que ya ha cruzado bien la pared en la parada actual.
  Set<String> get movidas => Set.unmodifiable(_movidas);

  /// Dónde está el glóbulo rojo: al acertar una ruta, ya ha llegado.
  String get lugar {
    final p = paso;
    if (p.tipo == 'ruta') return _hecho ? p.respuesta : p.desde;
    return p.lugar.isEmpty ? 'corazon' : p.lugar;
  }

  /// Elige una opción en cualquier paso que no sea una `parada`.
  ///
  /// Devuelve null si la opción no vale aquí o si el paso ya está hecho.
  Resultado? responder(String opcion) {
    final p = paso;
    if (_hecho || p.tipo == 'parada') return null;
    if (!p.idsOpciones(nivel).contains(opcion)) return null;
    ultimaEleccion = opcion;
    if (opcion != p.respuesta) return _fallo(p.frases[opcion] ?? p.mal);
    return _acertar();
  }

  /// Lo que hay ahora en el órgano de una `parada`.
  Set<String> get enOrgano => Set.unmodifiable(_enOrgano);
  final Set<String> _enOrgano = {};

  /// Si una sustancia de la parada tiene que cruzar la pared.
  bool cruza(String sustancia) =>
      paso.entran.contains(sustancia) || paso.salen.contains(sustancia);

  /// Pasa una sustancia al otro lado de la pared en una `parada`: del órgano
  /// a la sangre o de la sangre al órgano.
  ///
  /// Devuelve null si no está en ninguno de los dos lados o si ya ha cruzado.
  Resultado? mover(String sustancia) {
    final p = paso;
    if (_hecho || p.tipo != 'parada') return null;
    if (_movidas.contains(sustancia)) return null;
    final enSangre = _carga.contains(sustancia);
    if (!enSangre && !_enOrgano.contains(sustancia)) return null;
    ultimaEleccion = sustancia;
    final bien = enSangre
        ? p.salen.contains(sustancia)
        : p.entran.contains(sustancia);
    if (!bien) return _fallo(p.frases[sustancia] ?? p.mal);
    _movidas.add(sustancia);
    if (enSangre) {
      _carga.remove(sustancia);
      _enOrgano.add(sustancia);
    } else {
      _enOrgano.remove(sustancia);
      _carga.add(sustancia);
    }
    if (_movidas.length < p.cruces) {
      return resultado = Resultado(
        acierto: false,
        frase: p.parcial,
        estado: 'parcial',
        gesto: 'feliz',
      );
    }
    return _acertar();
  }

  /// Si el último resultado fue un acierto a medias en una parada.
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
    _movidas.clear();
    ultimaEleccion = null;
    resultado = null;
    _prepararParada();
  }

  /// Al llegar a una parada, el órgano tiene lo suyo.
  void _prepararParada() {
    _enOrgano
      ..clear()
      ..addAll(paso.tipo == 'parada' ? paso.organo : const <String>[]);
  }
}
