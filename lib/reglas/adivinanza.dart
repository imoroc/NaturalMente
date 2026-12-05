import 'package:naturalmente/modelo/adivinanza.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Qué pasó al elegir una frase de la clave.
enum JugadaClave {
  /// No se puede elegir ahora: no se evalúa.
  nada,

  /// Es la frase que describe al animal y lleva a otra pareja.
  sigue,

  /// Es la frase que describe al animal y lleva a su grupo.
  grupo,

  /// No describe al animal: cuenta como intento.
  fallo,
}

/// Estado de una partida de «¿Quién soy?», sin widgets.
///
/// Empieza con una pista. Se puede pedir otra o arriesgarse: si no es ese
/// animal, sale sola la siguiente pista. Al acertar se pasa a la ronda
/// siguiente.
///
/// En un nivel con clave dicotómica, se elige en cada pareja la frase que
/// describe al animal. Una frase que no lo describe se explica y no avanza;
/// al llegar a su grupo, la ronda está resuelta.
class PartidaAdivinanza {
  PartidaAdivinanza({
    required this.adivinanza,
    required this.nivel,
    List<RondaAdivinanza>? rondas,
  }) : rondas = rondas ?? nivel.rondas;

  final Adivinanza adivinanza;
  final NivelAdivinanza nivel;

  /// Los animales en el orden de esta partida (por defecto, el del catálogo).
  final List<RondaAdivinanza> rondas;

  var _ronda = 0;
  var _pistasVistas = 1;
  bool resuelta = false;
  final Set<String> _descartados = {};
  Resultado? resultado;

  /// Animal elegido en el último intento, para resaltarlo.
  String? ultimaEleccion;

  /// Pistas que hicieron falta en la última ronda acertada.
  int pistasUltimoAcierto = 0;

  /// Las frases elegidas en la clave, en orden: la pareja y su lado.
  final List<(ParejaClave, String)> _elegidas = [];

  /// La frase que se eligió y no era, en la pareja actual.
  String? ladoFallado;

  List<(ParejaClave, String)> get elegidas => List.unmodifiable(_elegidas);

  /// La pareja de la clave que toca leer, o `null` si no hay clave o la
  /// ronda está resuelta.
  ParejaClave? get parejaActual {
    final actual = ronda;
    if (!nivel.conClave || actual == null || resuelta) return null;
    if (_elegidas.isEmpty) return nivel.clave.first;
    final (pareja, lado) = _elegidas.last;
    return nivel.pareja(pareja.rama(lado).siguiente);
  }

  /// Si elegir [lado] en la pareja actual terminaría el nivel.
  bool completaria(String lado) {
    final actual = ronda;
    final pareja = parejaActual;
    if (actual == null || pareja == null) return false;
    return pareja.rama(lado).grupo == actual.grupo &&
        _ronda == rondas.length - 1;
  }

  /// Elige la frase [lado] («a» o «b») de la pareja actual.
  JugadaClave elegir(String lado) {
    final actual = ronda;
    final pareja = parejaActual;
    if (actual == null || pareja == null || !const {'a', 'b'}.contains(lado)) {
      return JugadaClave.nada;
    }
    final camino = nivel.camino(actual.grupo)!;
    final (_, bueno) = camino[_elegidas.length];
    if (lado != bueno) {
      ladoFallado = lado;
      resultado = Resultado(
        acierto: false,
        frase: actual.avisos[pareja.id]!,
        estado: 'fallo',
        gesto: 'pensando',
      );
      return JugadaClave.fallo;
    }
    ladoFallado = null;
    _elegidas.add((pareja, lado));
    if (pareja.rama(lado).grupo.isEmpty) {
      resultado = null;
      return JugadaClave.sigue;
    }
    resuelta = true;
    resultado = Resultado(
      acierto: true,
      frase: completa ? '${actual.frase} ${nivel.despedida}' : actual.frase,
      estado: 'acierto',
      gesto: 'feliz',
    );
    return JugadaClave.grupo;
  }

  RondaAdivinanza? get ronda => _ronda < rondas.length ? rondas[_ronda] : null;
  int get indiceRonda => _ronda;
  int get pistasVistas => _pistasVistas;
  bool descartado(String animalId) => _descartados.contains(animalId);

  bool get quedanPistas {
    final actual = ronda;
    return !resuelta && actual != null && _pistasVistas < actual.pistas.length;
  }

  bool get completa => resuelta && _ronda == rondas.length - 1;

  double get progreso => (_ronda + (resuelta ? 1 : 0)) / rondas.length;

  void siguiente() {
    if (!resuelta || completa) return;
    _ronda++;
    _pistasVistas = 1;
    _descartados.clear();
    _elegidas.clear();
    ladoFallado = null;
    ultimaEleccion = null;
    resultado = null;
    resuelta = false;
  }

  void otraPista() {
    if (!quedanPistas) return;
    _pistasVistas += 1;
    ultimaEleccion = null;
    resultado = null;
  }

  void adivinar(String animalId) {
    final actual = ronda;
    if (resuelta || actual == null || descartado(animalId)) return;
    if (!actual.opciones.contains(animalId)) {
      throw ArgumentError('$animalId no es una opción de ${actual.id}.');
    }
    ultimaEleccion = animalId;
    if (animalId == actual.respuesta) {
      pistasUltimoAcierto = _pistasVistas;
      resuelta = true;
      resultado = Resultado(
        acierto: true,
        frase: completa ? '${actual.frase} ${nivel.despedida}' : actual.frase,
        estado: 'acierto',
        gesto: 'feliz',
      );
      return;
    }
    _descartados.add(animalId);
    final nombre = adivinanza.animal(animalId).conArticulo;
    final hayNueva = quedanPistas;
    if (hayNueva) _pistasVistas += 1;
    resultado = Resultado(
      acierto: false,
      frase: hayNueva
          ? 'No soy $nombre. Lee la nueva pista.'
          : 'No soy $nombre. Vuelve a leer las pistas.',
      estado: 'fallo',
      gesto: 'pensando',
    );
  }
}
