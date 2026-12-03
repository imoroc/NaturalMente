import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «¿Qué parte cuido?», sin widgets.
///
/// Cambiar de vista (órganos o huesos) no se evalúa. Se evalúa la parte del
/// cuerpo en la que se suelta cada hábito.
class PartidaCuidados {
  PartidaCuidados({required this.nivel});

  final NivelCuidados nivel;

  final Map<String, int> _intentos = {};
  final Map<String, List<String>> _cuidadas = {};
  var _indice = 0;
  bool _avancePendiente = false;
  Resultado? resultado;

  /// La última parte elegida, para resaltarla.
  String? ultimaZona;

  int get indice => _indice;
  int get total => nivel.habitos.length;

  HabitoCuidado? get habitoActual =>
      _indice < total ? nivel.habitos[_indice] : null;

  /// Tras acertar, el hábito sigue a la vista con su explicación.
  bool get resuelto => _avancePendiente;

  /// Los hábitos que ya se han llevado a cada parte.
  List<String> cuidadas(String zonaId) => _cuidadas[zonaId] ?? const [];

  void elegirZona(String zonaId) {
    final habito = habitoActual;
    if (habito == null || _avancePendiente) return;
    if (!nivel.zonas.any((z) => z.id == zonaId)) {
      throw ArgumentError('$zonaId no es una parte del cuerpo de este nivel.');
    }
    ultimaZona = zonaId;
    if (!habito.zonas.contains(zonaId)) {
      final intento = (_intentos[habito.id] ?? 0) + 1;
      _intentos[habito.id] = intento;
      resultado = Resultado(
        acierto: false,
        frase: habito.mal,
        estado: 'mal',
        gesto: intento >= 2 ? 'pista' : 'pensando',
      );
      return;
    }
    _avancePendiente = true;
    (_cuidadas[zonaId] ??= []).add(habito.id);
    final ultimo = _indice == total - 1;
    resultado = Resultado(
      acierto: true,
      frase: ultimo ? '${habito.bien} ${nivel.despedida}' : habito.bien,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  /// Tras un acierto, sale el siguiente hábito.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _avancePendiente = false;
    _indice++;
    ultimaZona = null;
    resultado = null;
  }

  bool get completa => _indice == total - 1 && _avancePendiente;

  double get progreso => (_indice + (_avancePendiente ? 1 : 0)) / total;
}
