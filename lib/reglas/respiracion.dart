import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/respiracion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Cómo respira?», sin widgets.
///
/// Mirar con la lupa no se evalúa: solo ayuda a pensar. Se evalúa la caja en
/// la que se suelta cada animal.
class PartidaRespira {
  /// [orden] baraja los animales para que las respuestas no sigan siempre
  /// el mismo patrón; sin él, salen como en el catálogo.
  PartidaRespira({required this.nivel, List<String>? orden})
    : animales = orden == null
          ? nivel.animales
          : [
              for (final id in orden)
                nivel.animales.firstWhere((a) => a.id == id),
            ] {
    assert(animales.length == nivel.animales.length);
  }

  final NivelRespira nivel;

  /// Los animales en el orden en que salen.
  final List<AnimalRespira> animales;

  final Map<String, int> _intentos = {};
  final Map<String, List<String>> _colocados = {};
  var _indice = 0;
  bool _avancePendiente = false;
  Resultado? resultado;

  /// La última caja elegida, para resaltarla.
  String? ultimaEleccion;

  int get indice => _indice;
  int get total => animales.length;

  AnimalRespira? get animalActual => _indice < total ? animales[_indice] : null;

  /// Tras acertar, el animal sigue a la vista con su explicación.
  bool get resuelto => _avancePendiente;

  /// Los animales ya colocados en cada caja.
  List<String> colocados(String formaId) => _colocados[formaId] ?? const [];

  void responder(String formaId) {
    final animal = animalActual;
    if (animal == null || _avancePendiente) return;
    if (!nivel.formas.any((f) => f.id == formaId)) {
      throw ArgumentError(
        '$formaId no es una forma de respirar de este nivel.',
      );
    }
    ultimaEleccion = formaId;
    if (formaId != animal.forma) {
      final intento = (_intentos[animal.id] ?? 0) + 1;
      _intentos[animal.id] = intento;
      resultado = Resultado(
        acierto: false,
        frase: animal.mal,
        estado: 'mal',
        gesto: intento >= 2 ? 'pista' : 'pensando',
      );
      return;
    }
    _avancePendiente = true;
    (_colocados[formaId] ??= []).add(animal.id);
    final ultimo = _indice == total - 1;
    resultado = Resultado(
      acierto: true,
      frase: ultimo ? '${animal.bien} ${nivel.despedida}' : animal.bien,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  /// Tras un acierto, sale el siguiente animal.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _avancePendiente = false;
    _indice++;
    ultimaEleccion = null;
    resultado = null;
  }

  bool get completa => _indice == total - 1 && _avancePendiente;

  double get progreso => (_indice + (_avancePendiente ? 1 : 0)) / total;

  /// La forma de respirar con ese id, para los textos.
  Opcion forma(String id) => nivel.formas.firstWhere((f) => f.id == id);
}
