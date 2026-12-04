import 'package:naturalmente/modelo/circulacion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «El viaje de la sangre», sin widgets.
///
/// Cada paso se evalúa al elegir (dónde está el corazón, cómo late, adónde va
/// el glóbulo rojo, hacia dónde va el diafragma, a qué aparato pertenece un
/// órgano o una pregunta) o al soltar una sustancia en una parada.
class PartidaSangre {
  PartidaSangre({required this.nivel}) : _carga = {...nivel.cargaInicial};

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

  /// Lo que ya se ha dejado o recogido bien en la parada actual.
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

  /// Suelta una sustancia en una `parada`: en el órgano si se deja o en la
  /// sangre si se recoge.
  ///
  /// Devuelve null si no se puede mover (dejar lo que no lleva o repetir lo
  /// que ya está hecho). Recoger lo que ya lleva es un fallo: en los
  /// pulmones, la sangre no recoge el dióxido de carbono que trae.
  Resultado? mover(String sustancia) {
    final p = paso;
    if (_hecho || p.tipo != 'parada') return null;
    if (!nivel.sustancias.any((s) => s.id == sustancia)) return null;
    if (_movidas.contains(sustancia)) return null;
    if (p.accion == 'dejar' && !_carga.contains(sustancia)) return null;
    ultimaEleccion = sustancia;
    if (!p.respuestas.contains(sustancia)) {
      return _fallo(p.frases[sustancia] ?? p.mal);
    }
    _movidas.add(sustancia);
    if (p.accion == 'dejar') {
      _carga.remove(sustancia);
    } else {
      _carga.add(sustancia);
    }
    if (_movidas.length < p.respuestas.length) {
      return resultado = Resultado(
        acierto: false,
        frase: p.parcial,
        estado: 'parcial',
        gesto: 'feliz',
      );
    }
    _carga
      ..removeAll(p.suelta)
      ..addAll(p.devuelve);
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
  }
}
