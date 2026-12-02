import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Vivo o no vivo?», sin widgets.
///
/// Hacer una prueba u observar al microscopio no es una respuesta: solo
/// descubre algo. Lo que se evalúa es la decisión (está vivo o no), el
/// porqué en Medio y el reino en Difícil.
class PartidaVivo {
  PartidaVivo({required this.vivo, required this.nivel});

  final Vivo vivo;
  final NivelVivo nivel;

  var _indice = 0;
  final Set<String> _hechas = {};
  bool _decidido = false;
  bool _avancePendiente = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  /// Lo último que se eligió, para resaltarlo.
  String? ultimaEleccion;

  int get total => nivel.esReinos ? nivel.muestras.length : nivel.cosas.length;
  int get indice => _indice;

  CosaVivo? get cosaActual =>
      !nivel.esReinos && _indice < nivel.cosas.length ? nivel.cosas[_indice] : null;
  MuestraVivo? get muestraActual => nivel.esReinos && _indice < nivel.muestras.length
      ? nivel.muestras[_indice]
      : null;

  /// Las pruebas (u observaciones, en Difícil) que hay que hacer antes de
  /// decidir.
  List<String> get pruebas =>
      nivel.esReinos ? const ['microscopio', 'alimento'] : nivel.pruebas;

  bool hecha(String prueba) => _hechas.contains(prueba);

  bool get puedeDecidir =>
      !completa && !_avancePendiente && pruebas.every(_hechas.contains);

  /// Tras acertar si está vivo, en Medio falta explicar por qué.
  bool get preguntandoPorque =>
      _decidido && !_avancePendiente && cosaActual?.porque != null;

  void probar(String prueba) {
    if (completa || _avancePendiente || _decidido) return;
    if (!pruebas.contains(prueba)) {
      throw ArgumentError('La prueba $prueba no es de este nivel.');
    }
    _hechas.add(prueba);
  }

  void decidir(bool estaVivo) {
    final cosa = cosaActual;
    if (cosa == null || !puedeDecidir || _decidido) return;
    ultimaEleccion = estaVivo ? 'vivo' : 'no-vivo';
    if (estaVivo == cosa.vivo) {
      _decidido = true;
      if (cosa.porque == null) _avancePendiente = true;
      resultado = _bien(cosa.bien, ultimo: cosa.porque == null);
      return;
    }
    resultado = _mal(cosa.id, cosa.mal);
  }

  void responderPorque(String opcionId) {
    final cosa = cosaActual;
    final porque = cosa?.porque;
    if (cosa == null || porque == null || !preguntandoPorque) return;
    ultimaEleccion = opcionId;
    final respuesta = resolverPreguntaExtra(pregunta: porque, eleccion: opcionId);
    if (respuesta.acierto) {
      _avancePendiente = true;
      resultado = _bien(respuesta.frase, ultimo: true);
      return;
    }
    resultado = _mal('${cosa.id}-porque', respuesta.frase);
  }

  void clasificar(String reinoId) {
    final muestra = muestraActual;
    if (muestra == null || !puedeDecidir) return;
    ultimaEleccion = reinoId;
    if (reinoId == muestra.reino) {
      _avancePendiente = true;
      resultado = _bien(muestra.bien, ultimo: true);
      return;
    }
    resultado = _mal(muestra.id, muestra.mal);
  }

  /// Tras un acierto: si la cosa está terminada, pasa a la siguiente.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _avancePendiente = false;
    _indice++;
    _hechas.clear();
    _decidido = false;
    ultimaEleccion = null;
    resultado = null;
  }

  /// Se ha acertado lo último de la cosa o muestra actual.
  bool get terminada => _avancePendiente;

  bool get completa => _indice >= total || (_indice == total - 1 && _avancePendiente);

  double get progreso => (_indice + (_avancePendiente ? 1 : 0)) / total;

  Resultado _bien(String frase, {required bool ultimo}) {
    final fin = ultimo && _indice == total - 1;
    return Resultado(
      acierto: true,
      frase: fin ? '$frase ${nivel.despedida}' : frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  Resultado _mal(String clave, String frase) {
    final intento = (_intentos[clave] ?? 0) + 1;
    _intentos[clave] = intento;
    return Resultado(
      acierto: false,
      frase: frase,
      estado: 'mal',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }
}
