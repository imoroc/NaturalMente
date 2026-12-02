import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Vivo o no vivo?», sin widgets.
///
/// Mover el tiempo, marcar una fila de la ficha, enfocar el microscopio o
/// mirar cómo se alimenta no son respuestas: solo ayudan a pensar. Se
/// evalúa tocar un ser vivo en el parque, el veredicto de la ficha y el
/// reino elegido.
class PartidaVivo {
  PartidaVivo({required this.vivo, required this.nivel});

  final Vivo vivo;
  final NivelVivo nivel;

  final Map<String, int> _intentos = {};
  bool _avancePendiente = false;
  Resultado? resultado;

  /// Lo último que se eligió, para resaltarlo.
  String? ultimaEleccion;

  // --- Fácil: el parque ---

  final Set<String> _encontrados = {};

  bool encontrado(String id) => _encontrados.contains(id);
  int get vivosEnParque => nivel.elementos.where((e) => e.vivo).length;
  int get vivosEncontrados => _encontrados.length;

  void tocarElemento(String id) {
    if (!nivel.esParque || completa || _encontrados.contains(id)) return;
    final elemento = nivel.elementos.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('$id no está en el parque.'),
    );
    ultimaEleccion = id;
    if (elemento.vivo) {
      _encontrados.add(id);
      resultado = _bien(elemento.frase, ultimo: completa);
      return;
    }
    resultado = _mal(id, elemento.frase);
  }

  // --- Medio: la ficha de funciones vitales ---

  var _caso = 0;
  final Map<String, bool> _ficha = {};

  CasoVivo? get casoActual =>
      nivel.esFicha && _caso < nivel.casos.length ? nivel.casos[_caso] : null;

  /// Lo que ha marcado el niño en cada fila: sí, no o nada todavía.
  bool? marca(String funcion) => _ficha[funcion];

  /// Tras acertar el veredicto, la ficha enseña la explicación de cada fila.
  bool get fichaResuelta => _avancePendiente && nivel.esFicha;

  void marcar(String funcion, bool cumple) {
    if (casoActual == null || _avancePendiente) return;
    _ficha[funcion] = cumple;
  }

  /// Fila que falta por marcar, para pedirla antes del veredicto.
  String? get filaPendiente => nivel.funciones
      .map((f) => f.id)
      .where((f) => !_ficha.containsKey(f))
      .firstOrNull;

  /// La primera fila mal marcada: un ser vivo las cumple todas y lo que no
  /// está vivo, ninguna.
  String? get filaEquivocada {
    final caso = casoActual;
    if (caso == null) return null;
    return nivel.funciones
        .map((f) => f.id)
        .where((f) => _ficha[f] != null && _ficha[f] != caso.vivo)
        .firstOrNull;
  }

  void veredicto(bool estaVivo) {
    final caso = casoActual;
    if (caso == null || _avancePendiente || filaPendiente != null) return;
    ultimaEleccion = estaVivo ? 'vivo' : 'no-vivo';
    final equivocada = filaEquivocada;
    if (estaVivo != caso.vivo) {
      resultado = _mal(caso.id, caso.mal);
      return;
    }
    if (equivocada != null) {
      // El veredicto está bien, pero el razonamiento de una fila no.
      resultado = _mal('${caso.id}-$equivocada', caso.funciones[equivocada]!);
      return;
    }
    _avancePendiente = true;
    resultado = _bien(caso.bien, ultimo: _caso == nivel.casos.length - 1);
  }

  // --- Difícil: el microscopio ---

  var _muestra = 0;

  MuestraVivo? get muestraActual => nivel.esReinos && _muestra < nivel.muestras.length
      ? nivel.muestras[_muestra]
      : null;

  void clasificar(String reinoId) {
    final muestra = muestraActual;
    if (muestra == null || _avancePendiente) return;
    ultimaEleccion = reinoId;
    if (reinoId == muestra.reino) {
      _avancePendiente = true;
      resultado = _bien(muestra.bien, ultimo: _muestra == nivel.muestras.length - 1);
      return;
    }
    resultado = _mal(muestra.id, muestra.mal);
  }

  // --- Común ---

  int get indice => nivel.esFicha ? _caso : _muestra;
  int get total => nivel.esFicha ? nivel.casos.length : nivel.muestras.length;

  /// Tras un acierto, prepara el siguiente caso o muestra. En el parque no
  /// hay nada que preparar: la explicación se queda a la vista.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _avancePendiente = false;
    if (nivel.esFicha) {
      _caso++;
      _ficha.clear();
    } else {
      _muestra++;
    }
    ultimaEleccion = null;
    resultado = null;
  }

  /// En Medio y Difícil, el caso o muestra actual ya está acertado.
  bool get terminada => _avancePendiente;

  bool get completa {
    if (nivel.esParque) return vivosEncontrados == vivosEnParque;
    return indice >= total || (indice == total - 1 && _avancePendiente);
  }

  double get progreso {
    if (nivel.esParque) return vivosEncontrados / vivosEnParque;
    return (indice + (_avancePendiente ? 1 : 0)) / total;
  }

  Resultado _bien(String frase, {required bool ultimo}) => Resultado(
    acierto: true,
    frase: ultimo ? '$frase ${nivel.despedida}' : frase,
    estado: 'bien',
    gesto: 'feliz',
  );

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
