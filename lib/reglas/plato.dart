import 'package:naturalmente/modelo/plato.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// El semáforo de la etiqueta por cada 100 g: hasta [poco] es poco (verde),
/// más de [mucho] es mucho (rojo) y lo del medio, algo (ámbar). Son los
/// límites del semáforo nutricional británico, el más usado en Europa.
const limitesSemaforo = {
  'grasas': (poco: 3.0, mucho: 17.5),
  'saturadas': (poco: 1.5, mucho: 5.0),
  'azucares': (poco: 5.0, mucho: 22.5),
  'sal': (poco: 0.3, mucho: 1.5),
};

enum NivelSemaforo { poco, algo, mucho }

/// Cuánto es [valor] g de [fila] en 100 g, según [limitesSemaforo].
NivelSemaforo nivelSemaforo(String fila, double valor) {
  final limite = limitesSemaforo[fila]!;
  if (valor <= limite.poco) return NivelSemaforo.poco;
  if (valor > limite.mucho) return NivelSemaforo.mucho;
  return NivelSemaforo.algo;
}

/// Las filas de la etiqueta de [producto] que están en rojo, en orden.
List<String> filasEnRojo(ProductoPlato producto) => [
  for (final fila in filasSemaforo)
    if (nivelSemaforo(fila, producto.valores[fila]!) == NivelSemaforo.mucho)
      fila,
];

/// Los gramos de azúcar de un paso `terrones`.
double gramosAzucar(PasoPlato paso) => paso.envase * paso.porCien / 100;

/// Los terrones de un paso `terrones`, redondeados al más cercano.
int terronesDe(PasoPlato paso) => (gramosAzucar(paso) / gramosTerron).round();

/// Estado de una partida de «Un plato que cuida», sin widgets.
///
/// Casi todos los pasos se evalúan al elegir. En `semaforo` con varias filas
/// en rojo y en `ingredientes` con varios que tocar, cada toque bueno queda
/// hecho y el acierto llega con el último. En `terrones` se cuenta primero y
/// se comprueba después.
class PartidaPlato {
  /// [pasos] es el orden de esta partida; sin él, el del catálogo.
  PartidaPlato({
    required this.juego,
    required this.nivel,
    List<PasoPlato>? pasos,
  }) : pasos = pasos ?? nivel.pasos;

  final JuegoPlato juego;
  final NivelPlato nivel;
  final List<PasoPlato> pasos;

  var _indice = 0;
  var _fallos = 0;
  bool _hecho = false;
  final List<String> _tocadas = [];
  final List<String> _fallidas = [];
  int _terrones = 0;

  /// Dónde ha ido cada alimento ya colocado, por id de paso.
  final Map<String, String> _colocados = {};
  Resultado? resultado;

  /// La última opción elegida, para resaltarla.
  String? ultimaEleccion;

  int get indice => _indice;
  int get total => pasos.length;
  PasoPlato get paso => pasos[_indice];

  bool get hecho => _hecho;
  bool get completa => _hecho && _indice == total - 1;
  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Lo que ya se ha tocado bien en el paso actual.
  List<String> get tocadas => List.unmodifiable(_tocadas);

  /// Lo que se ha elegido mal en el paso actual.
  List<String> get fallidas => List.unmodifiable(_fallidas);

  int get terrones => _terrones;

  /// Los alimentos colocados hasta ahora, en orden: (paso, destino).
  List<(PasoPlato, String)> get colocados => [
    for (final p in pasos)
      if (_colocados[p.id] case final destino?) (p, destino),
  ];

  /// Lo que hay que elegir o tocar para acertar el paso actual.
  List<String> get objetivo {
    final p = paso;
    return switch (p.tipo) {
      'semaforo' => () {
        final rojas = filasEnRojo(juego.producto(p.producto));
        return rojas.isEmpty ? const [ningunaEnRojo] : rojas;
      }(),
      'ingredientes' =>
        p.orden.isNotEmpty
            ? p.orden
            : [juego.producto(p.producto).ingredientes.first.id],
      'terrones' => ['${terronesDe(p)}'],
      _ => [p.respuesta],
    };
  }

  /// Las opciones válidas del paso actual.
  List<String> get validas {
    final p = paso;
    return switch (p.tipo) {
      'merienda' => destinosMerienda,
      'plato' => sectoresPlato,
      'pregunta' => [for (final o in p.opciones) o.id],
      'semaforo' => [...filasSemaforo, ningunaEnRojo],
      'comparar' => p.productos,
      'ingredientes' => [
        for (final i in juego.producto(p.producto).ingredientes) i.id,
      ],
      _ => const [],
    };
  }

  /// Si [opcion] completaría el paso.
  bool completaria(String opcion) {
    if (_hecho || !validas.contains(opcion)) return false;
    final faltan = [
      for (final o in objetivo)
        if (!_tocadas.contains(o)) o,
    ];
    return faltan.length == 1 && faltan.single == opcion;
  }

  /// Elige o toca [opcion] en el paso actual. Si es un error, Natu dice
  /// [porQue] (lo calcula la pantalla, con los números de la etiqueta) o, si
  /// no hay, la frase del catálogo.
  ///
  /// Devuelve null si no vale aquí, si ya estaba tocada o elegida, o si el
  /// paso ya está hecho.
  Resultado? responder(String opcion, {String? porQue}) {
    final p = paso;
    if (_hecho || p.tipo == 'terrones' || !validas.contains(opcion)) {
      return null;
    }
    if (_tocadas.contains(opcion) || _fallidas.contains(opcion)) return null;
    ultimaEleccion = opcion;
    final buenas = objetivo;
    if (!buenas.contains(opcion)) {
      _fallidas.add(opcion);
      return _fallo(porQue ?? p.frases[opcion] ?? p.mal);
    }
    _tocadas.add(opcion);
    if (_tocadas.length < buenas.length) {
      return resultado = Resultado(
        acierto: false,
        frase: p.parcial,
        estado: 'parcial',
        gesto: 'feliz',
      );
    }
    if (p.tipo == 'merienda' || p.tipo == 'plato') _colocados[p.id] = opcion;
    return _acertar();
  }

  /// Cambia los terrones contados en [cambio], entre 0 y 20.
  bool contar(int cambio) {
    if (_hecho || paso.tipo != 'terrones') return false;
    final nuevo = (_terrones + cambio).clamp(0, 20);
    if (nuevo == _terrones) return false;
    _terrones = nuevo;
    return true;
  }

  /// Comprueba los terrones contados.
  Resultado? comprobarTerrones() {
    final p = paso;
    if (_hecho || p.tipo != 'terrones') return null;
    ultimaEleccion = '$_terrones';
    if (_terrones == terronesDe(p)) return _acertar();
    final frase = _terrones < terronesDe(p)
        ? p.frases['pocos'] ?? p.mal
        : p.frases['muchos'] ?? p.mal;
    return _fallo(frase);
  }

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
    _terrones = 0;
    _tocadas.clear();
    _fallidas.clear();
    ultimaEleccion = null;
    resultado = null;
  }
}
