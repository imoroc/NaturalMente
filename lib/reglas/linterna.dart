import 'package:naturalmente/modelo/linterna.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Qué pasó al tocar la escena.
enum ToqueLinterna {
  /// Ahí no hay nada que buscar: no se evalúa.
  nada,

  /// Ya estaba encontrado: no se evalúa.
  repetido,

  /// Era lo que se buscaba.
  acierto,

  /// Era otra cosa de la lista: cuenta como intento.
  otro,

  /// El brazo no está todavía como hay que ponerlo: no se evalúa.
  postura,
}

/// Estado de una partida de «Explora el cuerpo», sin widgets.
///
/// Al tocar la escena se mira qué parte hay debajo:
/// si es lo que se busca ahora, se queda encendido; si es otra cosa de la
/// lista, Natu dice qué es y, a la segunda, da una pista. Tocar donde no hay
/// nada no cuenta.
///
/// En la escena del brazo, algunas partes se buscan con el brazo doblado o
/// estirado: moverlo no se evalúa, pero hasta que no está así no se puede
/// señalar. Si la escena tiene pregunta, llega al encontrarlo todo.
class PartidaLinterna {
  PartidaLinterna({required this.nivel});

  final NivelLinterna nivel;

  var _escena = 0;
  bool _avancePendiente = false;
  bool _enPregunta = false;
  double _codo = 0;
  final Set<String> _encontrados = {};
  final Map<String, int> _intentos = {};
  int _hechos = 0;

  Resultado? resultado;

  /// Lo último que se tocó y no era lo que se buscaba.
  String? tocado;

  EscenaLinterna? get escenaActual =>
      _escena < nivel.escenas.length ? nivel.escenas[_escena] : null;

  int get escenasHechas => _escena + (_avancePendiente ? 1 : 0);

  int get totalObjetivos => nivel.escenas.fold(
    0,
    (total, e) => total + e.objetivos.length + (e.pregunta == null ? 0 : 1),
  );

  int get encontradosNivel => _hechos;

  double get progreso => _hechos / totalObjetivos;

  /// Al terminar una escena se enciende la luz entera.
  bool get iluminada => _avancePendiente;

  bool get completa => escenasHechas == nivel.escenas.length;

  bool encontrado(String objetivoId) => _encontrados.contains(objetivoId);

  /// Lo encontrado en la escena actual.
  Set<String> get encontrados => Set.unmodifiable(_encontrados);

  /// Ya se ha encontrado todo y falta contestar la pregunta de la escena.
  bool get enPregunta => _enPregunta;

  /// Cuánto está doblado el codo, de 0 (estirado) a 1 (doblado).
  double get codo => _codo;

  /// `doblado`, `estirado` o vacío si el brazo está a medias.
  String get postura => _codo >= .9
      ? 'doblado'
      : _codo <= .1
      ? 'estirado'
      : '';

  /// Mueve el brazo. No se evalúa.
  void moverCodo(double valor) => _codo = valor.clamp(0.0, 1.0);

  /// Si el brazo está como pide la parte que se busca.
  bool get posturaLista {
    final pide = buscado?.postura ?? '';
    return pide.isEmpty || pide == postura;
  }

  /// El primero de la lista que falta por encontrar.
  ObjetivoLinterna? get buscado {
    final escena = escenaActual;
    if (escena == null || _avancePendiente || _enPregunta) return null;
    for (final objetivo in escena.objetivos) {
      if (!_encontrados.contains(objetivo.id)) return objetivo;
    }
    return null;
  }

  /// El objetivo de la escena que está debajo del punto, o `null`.
  ObjetivoLinterna? queHay(double x, double y) {
    final escena = escenaActual;
    if (escena == null) return null;
    ObjetivoLinterna? mejor;
    var menor = 1.0;
    for (final objetivo in escena.objetivos) {
      for (final zona in objetivo.zonas) {
        final d = zona.distancia(x, y);
        if (d <= menor) {
          menor = d;
          mejor = objetivo;
        }
      }
    }
    return mejor;
  }

  /// Toca la escena en el punto (x, y), de 0 a 1, usando las zonas del
  /// catálogo. La pantalla usa la forma real de cada parte y llama a
  /// [tocarObjetivo].
  ToqueLinterna tocar(double x, double y) => tocarObjetivo(queHay(x, y));

  /// Toca la parte [debajo], o nada si es `null`.
  ToqueLinterna tocarObjetivo(ObjetivoLinterna? debajo) {
    final objetivo = buscado;
    if (objetivo == null) return ToqueLinterna.nada;
    if (debajo == null) {
      tocado = null;
      return ToqueLinterna.nada;
    }
    if (_encontrados.contains(debajo.id)) {
      tocado = null;
      return ToqueLinterna.repetido;
    }
    if (!posturaLista) {
      tocado = null;
      return ToqueLinterna.postura;
    }
    if (debajo.id != objetivo.id) {
      final intento = (_intentos[objetivo.id] ?? 0) + 1;
      _intentos[objetivo.id] = intento;
      tocado = debajo.id;
      resultado = Resultado(
        acierto: false,
        frase: intento >= 2
            ? '${debajo.aviso} ${objetivo.pista}'
            : debajo.aviso,
        estado: 'otro',
        gesto: intento >= 2 ? 'pista' : 'pensando',
      );
      return ToqueLinterna.otro;
    }
    tocado = null;
    _encontrados.add(objetivo.id);
    _hechos++;
    final escena = escenaActual!;
    final todo = escena.objetivos.every((o) => _encontrados.contains(o.id));
    if (todo && escena.pregunta != null) {
      _enPregunta = true;
      resultado = Resultado(
        acierto: true,
        frase: objetivo.como,
        estado: 'pregunta',
        gesto: 'feliz',
      );
      return ToqueLinterna.acierto;
    }
    final fin = todo;
    if (fin) _avancePendiente = true;
    resultado = Resultado(
      acierto: true,
      frase: !fin
          ? objetivo.como
          : completa
          ? '${objetivo.como} ${escena.bien} ${nivel.despedida}'
          : '${objetivo.como} ${escena.bien}',
      estado: fin ? 'luz' : 'encontrado',
      gesto: 'feliz',
    );
    return ToqueLinterna.acierto;
  }

  /// Si contestar [opcionId] terminaría el nivel.
  bool completaria(String opcionId) =>
      _enPregunta &&
      opcionId == escenaActual!.pregunta!.respuesta &&
      _escena == nivel.escenas.length - 1;

  /// Contesta la pregunta de la escena.
  ToqueLinterna responder(String opcionId) {
    final escena = escenaActual;
    final pregunta = escena?.pregunta;
    if (!_enPregunta || pregunta == null) return ToqueLinterna.nada;
    final frase = pregunta.frases[opcionId];
    if (frase == null) return ToqueLinterna.nada;
    if (opcionId != pregunta.respuesta) {
      tocado = opcionId;
      resultado = Resultado(
        acierto: false,
        frase: frase,
        estado: 'otro',
        gesto: 'pensando',
      );
      return ToqueLinterna.otro;
    }
    tocado = null;
    _enPregunta = false;
    _avancePendiente = true;
    _hechos++;
    resultado = Resultado(
      acierto: true,
      frase: completa
          ? '$frase ${escena!.bien} ${nivel.despedida}'
          : '$frase ${escena!.bien}',
      estado: 'luz',
      gesto: 'feliz',
    );
    return ToqueLinterna.acierto;
  }

  /// Pasa a la escena siguiente después de encender la luz.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _escena++;
    _avancePendiente = false;
    _enPregunta = false;
    _codo = 0;
    _encontrados.clear();
    tocado = null;
    resultado = null;
  }
}
