import 'package:naturalmente/modelo/vivo.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Vivo o no vivo?», sin widgets.
///
/// Mover el tiempo, enfocar el microscopio o mirar cómo se alimenta no son
/// respuestas: solo ayudan a pensar. Se evalúa tocar un ser vivo en el
/// parque, la decisión de cada cosa y el reino elegido.
class PartidaVivo {
  /// [ordenCasos] baraja los casos de Medio para que no salgan siempre en
  /// el mismo orden; sin él, van como en el catálogo.
  PartidaVivo({
    required this.vivo,
    required this.nivel,
    List<String>? ordenCasos,
  }) : casos = ordenCasos == null
           ? nivel.casos
           : [
               for (final id in ordenCasos)
                 nivel.casos.firstWhere((c) => c.id == id),
             ] {
    assert(casos.length == nivel.casos.length);
  }

  final Vivo vivo;
  final NivelVivo nivel;

  /// Los casos de Medio en el orden en que se juegan.
  final List<CasoVivo> casos;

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

  // --- Medio: cosas que despistan ---

  var _caso = 0;

  CasoVivo? get casoActual =>
      nivel.esFicha && _caso < casos.length ? casos[_caso] : null;

  /// Tras acertar, la cosa sigue a la vista con su explicación.
  bool get casoResuelto => _avancePendiente && nivel.esFicha;

  void veredicto(bool estaVivo) {
    final caso = casoActual;
    if (caso == null || _avancePendiente) return;
    ultimaEleccion = estaVivo ? 'vivo' : 'no-vivo';
    if (estaVivo != caso.vivo) {
      resultado = _mal(caso.id, caso.mal);
      return;
    }
    _avancePendiente = true;
    resultado = _bien(caso.bien, ultimo: _caso == casos.length - 1);
  }

  // --- Difícil: el microscopio ---

  var _muestra = 0;

  MuestraVivo? get muestraActual =>
      nivel.esReinos && _muestra < nivel.muestras.length
      ? nivel.muestras[_muestra]
      : null;

  void clasificar(String reinoId) {
    final muestra = muestraActual;
    if (muestra == null || _avancePendiente) return;
    ultimaEleccion = reinoId;
    if (reinoId == muestra.reino) {
      _avancePendiente = true;
      resultado = _bien(
        muestra.bien,
        ultimo: _muestra == nivel.muestras.length - 1,
      );
      return;
    }
    resultado = _mal(muestra.id, muestra.mal);
  }

  // --- Común ---

  int get indice => nivel.esFicha ? _caso : _muestra;
  int get total => nivel.esFicha ? casos.length : nivel.muestras.length;

  /// Tras un acierto, prepara el siguiente caso o muestra. En el parque no
  /// hay nada que preparar: la explicación se queda a la vista.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _avancePendiente = false;
    if (nivel.esFicha) {
      _caso++;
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
