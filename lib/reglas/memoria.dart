import 'package:naturalmente/modelo/memoria.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «Memoria de las plantas», sin widgets.
///
/// Se destapan dos cartas: si son pareja se quedan boca arriba y Natu explica
/// qué tienen que ver. Si no, se quedan a la vista hasta que se toca otra
/// carta, para que dé tiempo a fijarse en ellas.
///
/// Dos cartas que no van juntas solo son un fallo si ya se habían visto las
/// dos antes: entonces se sabía qué eran. Si alguna sale por primera vez, se
/// está explorando el tablero: no se evalúa y no rompe la racha.
class PartidaMemoria {
  PartidaMemoria({required this.nivel});

  final NivelMemoria nivel;

  final Set<String> _encontradas = {};
  final List<String> _abiertas = [];

  /// Cartas que ya se han visto alguna vez.
  final Set<String> _vistas = {};

  /// Si la primera carta destapada ya se había visto antes de destaparla.
  bool _primeraConocida = false;
  Resultado? resultado;

  bool encontrada(String parejaId) => _encontradas.contains(parejaId);

  /// Cartas boca arriba que todavía no forman pareja.
  List<String> get abiertas => List.unmodifiable(_abiertas);

  bool visible(String cartaId) =>
      _abiertas.contains(cartaId) || encontrada(nivel.pareja(cartaId).id);

  int get parejasEncontradas => _encontradas.length;

  /// Si [cartaId] ya se ha visto alguna vez.
  bool vista(String cartaId) => _vistas.contains(cartaId);


  bool get completa => _encontradas.length == nivel.parejas.length;

  double get progreso => _encontradas.length / nivel.parejas.length;

  /// Da la vuelta a una carta. Devuelve si la jugada se ha evaluado: al
  /// destapar la segunda carta, si son pareja o si las dos ya se habían
  /// visto. La primera carta solo se muestra, y dos cartas que no van juntas
  /// cuando alguna era nueva son explorar.
  bool tocar(String cartaId) {
    if (completa) return false;
    // Tras un fallo, la siguiente carta tapa las dos que no eran pareja.
    if (_abiertas.length == 2) {
      _abiertas.clear();
      resultado = null;
    }
    if (visible(cartaId)) return false;
    // Si ya se sabía qué era esta carta antes de destaparla.
    final conocida = _vistas.contains(cartaId);
    _vistas.add(cartaId);
    _abiertas.add(cartaId);
    if (_abiertas.length < 2) {
      _primeraConocida = conocida;
      return false;
    }
    final primera = nivel.pareja(_abiertas[0]);
    final segunda = nivel.pareja(_abiertas[1]);
    if (primera.id == segunda.id) {
      _encontradas.add(primera.id);
      _abiertas.clear();
      resultado = Resultado(
        acierto: true,
        frase: completa ? '${primera.frase} ${nivel.despedida}' : primera.frase,
        estado: 'pareja',
        gesto: 'feliz',
      );
      return true;
    }
    if (!_primeraConocida || !conocida) {
      resultado = const Resultado(
        acierto: false,
        frase: 'No van juntas, pero ahora ya sabes dónde están. ¡Acuérdate de ellas y sigue buscando!',
        estado: 'explorando',
        gesto: 'pensando',
      );
      return false;
    }
    resultado = const Resultado(
      acierto: false,
      frase: 'Esas dos cartas no van juntas, y ya las habías visto las dos. Fíjate bien en ellas y busca otra pareja.',
      estado: 'noPareja',
      gesto: 'pensando',
    );
    return true;
  }
}
