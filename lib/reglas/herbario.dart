import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Ordena una lista de ids (para barajar muestras y piezas). Por defecto, no
/// las mueve.
typedef BarajarHerbario = List<String> Function(String clave, List<String> ids);

List<String> _sinBarajar(String _, List<String> ids) => ids;

// Frases comunes de Natu. Son fijas para que se puedan traducir.
const fraseOtraPlanta =
    'Esta pieza es de otra planta: compárala con la sombra de los huecos.';
const fraseOtroHueco =
    'Esa pieza no va en ese hueco: fíjate en la forma de su sombra.';
const pistaMontar =
    'Las raíces van bajo la tierra, el tallo sale del suelo y las hojas salen del tallo.';
const fraseOtroGrupo = 'Mírala otra vez: no es de ese grupo.';
const pistaRecoger =
    'Recoge solo plantas de las que haya muchas y que no estén protegidas.';
const pistaPrensar =
    'Piensa qué necesita la ramita para quedar plana y seca sin estropearse.';
const fraseOtroCampo = 'Ese dato va en otro hueco de la etiqueta.';

/// Estado de una partida; no depende de widgets ni del almacenamiento.
///
/// Tras cada acierto la interfaz enseña el resultado y después llama a
/// [avanzar], que pasa a la siguiente planta, muestra, fase o pregunta.
class PartidaHerbario {
  PartidaHerbario({required this.nivel, this.barajar = _sinBarajar}) {
    _prepararFase();
  }

  final NivelHerbario nivel;
  final BarajarHerbario barajar;

  int _fase = 0;
  int _hechos = 0;
  int _fallos = 0;
  bool _pendiente = false;
  bool _completa = false;
  Resultado? resultado;

  // Montar.
  int _planta = 0;
  final Set<String> _colocadas = {};
  List<String> _bandeja = const [];
  String? seleccionada;
  String? ultimoHueco;

  // Comparar.
  int _ronda = 0;
  int _muestra = 0;
  List<String> _ordenMuestras = const [];
  final Map<String, Map<String, String>> _tabla = {};
  String? ultimoGrupo;

  // Recoger.
  final Set<String> _recogidas = {};
  final Set<String> _descartadas = {};

  // Prensar.
  int _prensados = 0;

  // Etiquetar.
  int _campo = 0;
  final Map<String, String> _etiqueta = {};

  // Pregunta final.
  String? elegida;

  // ── Consultas ──────────────────────────────────────────────────────────

  FaseHerbario? get fase =>
      _fase < nivel.fases.length ? nivel.fases[_fase] : null;
  bool get enPregunta => fase == null && !_completa;
  bool get completa => _completa;
  double get progreso => _hechos / nivel.pasos;

  /// Hay un acierto a la vista y aún no se ha pasado al siguiente paso.
  bool get pendiente => _pendiente;

  // Montar.
  PlantaMontar? get planta => switch (fase) {
    FaseMontar(:final plantas) => plantas[_planta],
    _ => null,
  };
  int get indicePlanta => _planta;
  Set<String> get colocadas => Set.unmodifiable(_colocadas);
  bool get plantaTerminada =>
      planta != null && planta!.piezas.every((p) => _colocadas.contains(p.id));

  /// Las piezas de la planta y dos de otras, ya barajadas.
  List<PiezaHerbario> get bandeja {
    final todas = {
      for (final p in (fase as FaseMontar?)?.plantas ?? const <PlantaMontar>[])
        for (final pieza in p.piezas) pieza.id: pieza,
    };
    return [for (final id in _bandeja) todas[id]!];
  }

  // Comparar.
  RondaComparar? get ronda => switch (fase) {
    FaseComparar(:final rondas) => rondas[_ronda],
    _ => null,
  };
  int get indiceRonda => _ronda;
  MuestraComparar? get muestra {
    final r = ronda;
    if (r == null || _muestra >= _ordenMuestras.length) return null;
    return r.muestras.firstWhere((m) => m.id == _ordenMuestras[_muestra]);
  }

  /// Lo que se ha clasificado: ronda → planta → grupo.
  Map<String, Map<String, String>> get tabla => {
    for (final MapEntry(:key, :value) in _tabla.entries)
      key: Map.unmodifiable(value),
  };

  // Recoger.
  Set<String> get recogidas => Set.unmodifiable(_recogidas);
  Set<String> get descartadas => Set.unmodifiable(_descartadas);

  // Prensar.
  int get prensados => _prensados;

  // Etiquetar.
  CampoEtiqueta? get campo => switch (fase) {
    FaseEtiquetar(:final campos) when _campo < campos.length => campos[_campo],
    _ => null,
  };
  Map<String, String> get etiqueta => Map.unmodifiable(_etiqueta);

  // ── Acciones ───────────────────────────────────────────────────────────

  void seleccionar(String pieza) {
    if (_pendiente || !_bandeja.contains(pieza) || _colocadas.contains(pieza)) {
      return;
    }
    seleccionada = pieza;
  }

  /// Pone [pieza] en el hueco [lugar] de la planta que se está montando.
  void colocar(String pieza, String lugar) {
    final p = planta;
    if (p == null ||
        _pendiente ||
        !_bandeja.contains(pieza) ||
        _colocadas.contains(pieza)) {
      return;
    }
    ultimoHueco = lugar;
    final propia = p.piezas.where((x) => x.id == pieza).firstOrNull;
    if (propia != null && propia.lugar == lugar) {
      _colocadas.add(pieza);
      seleccionada = null;
      _acertar(
        plantaTerminada ? '${propia.frase} ${p.dato}' : propia.frase,
        pendiente: plantaTerminada,
      );
    } else {
      seleccionada = pieza;
      _fallar(propia == null ? fraseOtraPlanta : fraseOtroHueco, pistaMontar);
    }
  }

  void clasificar(String grupo) {
    final r = ronda;
    final m = muestra;
    if (r == null || m == null || _pendiente) return;
    if (!r.grupos.any((g) => g.id == grupo)) return;
    ultimoGrupo = grupo;
    if (m.grupo == grupo) {
      _tabla.putIfAbsent(r.id, () => {})[m.id] = grupo;
      _acertar(m.frase, pendiente: true);
    } else {
      _fallar(fraseOtroGrupo, r.pista);
    }
  }

  void recoger(String id) {
    final f = fase;
    if (f is! FaseRecoger || _pendiente || _recogidas.contains(id)) return;
    final planta = f.plantas.where((p) => p.id == id).firstOrNull;
    if (planta == null) return;
    if (planta.recoger) {
      _recogidas.add(id);
      _acertar(planta.frase, pendiente: _recogidas.length == f.pasos);
    } else {
      _descartadas.add(id);
      _fallar(planta.frase, pistaRecoger);
    }
  }

  void prensar(String id) {
    final f = fase;
    if (f is! FasePrensar || _pendiente) return;
    final indice = f.pasosPrensa.indexWhere((p) => p.id == id);
    if (indice < 0 || indice < _prensados) return;
    final paso = f.pasosPrensa[indice];
    if (indice == _prensados) {
      _prensados++;
      _acertar(paso.frase, pendiente: _prensados == f.pasos);
    } else {
      _fallar(paso.mal, pistaPrensar);
    }
  }

  void etiquetar(String id) {
    final f = fase;
    final c = campo;
    if (f is! FaseEtiquetar || c == null || _pendiente) return;
    if (_etiqueta.containsValue(id)) return;
    final dato = f.datos.where((d) => d.id == id).firstOrNull;
    if (dato == null) return;
    if (dato.lugar == c.id) {
      _etiqueta[c.id] = id;
      _campo++;
      _acertar(dato.frase, pendiente: _campo == f.campos.length);
    } else {
      _fallar(dato.lugar.isEmpty ? dato.frase : fraseOtroCampo, c.pista);
    }
  }

  void responder(String opcion) {
    if (!enPregunta || _pendiente) return;
    elegida = opcion;
    resultado = resolverPreguntaExtra(
      pregunta: nivel.pregunta,
      eleccion: opcion,
    );
    if (resultado!.acierto) {
      _hechos++;
      _completa = true;
    }
  }

  /// Pasa al siguiente paso después de enseñar un acierto.
  void avanzar() {
    if (!_pendiente) return;
    _pendiente = false;
    switch (fase) {
      case FaseMontar(:final plantas) when _planta + 1 < plantas.length:
        _planta++;
        _prepararPlanta();
      case FaseComparar(:final rondas):
        ultimoGrupo = null;
        if (_muestra + 1 < _ordenMuestras.length) {
          _muestra++;
        } else if (_ronda + 1 < rondas.length) {
          _ronda++;
          _prepararRonda();
        } else {
          _siguienteFase();
        }
      default:
        _siguienteFase();
    }
  }

  // ── Internas ───────────────────────────────────────────────────────────

  void _acertar(String frase, {required bool pendiente}) {
    _hechos++;
    _fallos = 0;
    _pendiente = pendiente;
    resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  void _fallar(String frase, String pista) {
    _fallos++;
    resultado = Resultado(
      acierto: false,
      frase: _fallos >= 2 ? '$frase $pista' : frase,
      estado: 'mal',
      gesto: _fallos >= 2 ? 'pista' : 'pensando',
    );
  }

  void _siguienteFase() {
    _fase++;
    _prepararFase();
  }

  void _prepararFase() {
    _fallos = 0;
    switch (fase) {
      case FaseMontar():
        _planta = 0;
        _prepararPlanta();
      case FaseComparar():
        _ronda = 0;
        _prepararRonda();
      default:
        break;
    }
  }

  void _prepararPlanta() {
    final plantas = (fase as FaseMontar).plantas;
    final p = plantas[_planta];
    _colocadas.clear();
    seleccionada = null;
    ultimoHueco = null;
    // Dos piezas de otras plantas, de sitios distintos, para comparar.
    final otras = [
      plantas[(_planta + 1) % plantas.length].pieza(
        Herbario.lugares[_planta % 3],
      ),
      plantas[(_planta + 2) % plantas.length].pieza(
        Herbario.lugares[(_planta + 1) % 3],
      ),
    ].where((x) => !p.piezas.contains(x));
    _bandeja = barajar('herbario-bandeja-${nivel.id}-${p.id}', [
      for (final pieza in p.piezas) pieza.id,
      for (final pieza in otras) pieza.id,
    ]);
  }

  void _prepararRonda() {
    final r = ronda!;
    _muestra = 0;
    ultimoGrupo = null;
    _ordenMuestras = barajar('herbario-muestras-${nivel.id}-${r.id}', [
      for (final m in r.muestras) m.id,
    ]);
  }
}
