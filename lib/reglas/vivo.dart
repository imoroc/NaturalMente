import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Vivo o no vivo?», sin widgets.
///
/// Mover el tiempo, destapar una pista, enfocar el microscopio o mirar cómo
/// se alimenta no son respuestas: solo ayudan a pensar. Se evalúa tocar un
/// ser vivo en el parque, el veredicto de cada caso y el reino elegido.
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

  // --- Medio: adivinar con pocas pistas ---

  var _caso = 0;
  var _pistasVistas = 1;
  var _estrellas = 0;

  CasoVivo? get casoActual =>
      nivel.esFicha && _caso < nivel.casos.length ? nivel.casos[_caso] : null;

  int get pistasVistas => _pistasVistas;

  /// Estrellas que da acertar ahora: tres con una pista, dos con dos y una
  /// con más.
  int get estrellasEnJuego => (4 - _pistasVistas).clamp(1, 3);
  int get estrellas => _estrellas;

  /// Tras acertar, el caso se destapa.
  bool get casoDestapado => _avancePendiente && nivel.esFicha;

  bool get quedanPistas =>
      casoActual != null && _pistasVistas < casoActual!.pistas.length;

  /// Destapar otra pista no es una respuesta.
  void verPista() {
    if (!quedanPistas || _avancePendiente) return;
    _pistasVistas++;
  }

  void veredicto(bool estaVivo) {
    final caso = casoActual;
    if (caso == null || _avancePendiente) return;
    ultimaEleccion = estaVivo ? 'vivo' : 'no-vivo';
    if (estaVivo != caso.vivo) {
      resultado = _mal(caso.id, caso.mal);
      // Tras un fallo se destapa otra pista para seguir pensando.
      if (quedanPistas) _pistasVistas++;
      return;
    }
    _estrellas += estrellasEnJuego;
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
      _pistasVistas = 1;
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
