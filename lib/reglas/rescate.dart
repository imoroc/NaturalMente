import 'package:naturalmente/modelo/rescate.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida de «Cuida la reserva», sin widgets.
///
/// Cada acierto es una sección comprobada: una basura recogida, un residuo
/// en su contenedor, una amenaza encontrada en el mapa o una medida llevada a
/// su amenaza. Los fallos no se cuentan como aciertos y Natu explica qué pasa.
class PartidaRescate {
  PartidaRescate({
    required this.nivel,
    List<Residuo>? residuos,
    List<Especie>? especies,
  }) : residuos = residuos ?? nivel.residuos,
       especies = especies ?? nivel.especies;

  final NivelRescate nivel;

  /// Los residuos en el orden de esta partida (por defecto, el del catálogo).
  final List<Residuo> residuos;

  /// Las especies en el orden de esta partida (por defecto, el del catálogo).
  final List<Especie> especies;

  final Set<String> _recogidos = {};
  var _residuo = 0;
  var _especie = 0;
  final Set<String> _detectadas = {};
  final Set<String> _resueltas = {};
  var _actuando = false;
  bool _avancePendiente = false;

  void siguiente() {
    if (!_avancePendiente) return;
    _avancePendiente = false;
    if (nivel.esContenedores) {
      _residuo++;
    } else if (nivel.esEspecies) {
      final especie = especieActual!;
      if (!_actuando) {
        // La explicación se queda en pantalla mientras se sigue buscando;
        // al pasar a las medidas se limpia para no adelantar ninguna.
        if (_detectadas.length < especie.amenazas.length) return;
        _actuando = true;
      } else {
        if (_resueltas.length < especie.amenazas.length) return;
        _especie++;
        _actuando = false;
        _detectadas.clear();
        _resueltas.clear();
      }
    }
    if (!completa) {
      ultimaEleccion = null;
      resultado = null;
    }
  }

  final Map<String, int> _intentos = {};
  Resultado? resultado;

  /// Último objeto, contenedor u opción tocados, para resaltarlo.
  String? ultimaEleccion;

  // --- Fácil: recoger la basura de la escena ---

  bool recogido(String id) => _recogidos.contains(id);

  int get basuraTotal => nivel.objetos.where((o) => o.basura).length;
  int get basuraRecogida => _recogidos.length;

  void tocar(String objetoId) {
    if (!nivel.esEscena || completa || recogido(objetoId)) return;
    final objeto = nivel.objetos.firstWhere(
      (o) => o.id == objetoId,
      orElse: () => throw ArgumentError('El objeto $objetoId no existe.'),
    );
    ultimaEleccion = objetoId;
    if (objeto.basura) {
      _recogidos.add(objetoId);
      resultado = Resultado(
        acierto: true,
        frase: completa ? '${objeto.frase} ${nivel.despedida}' : objeto.frase,
        estado: 'recogido',
        gesto: 'feliz',
      );
    } else {
      resultado = Resultado(
        acierto: false,
        frase: objeto.frase,
        estado: 'natural',
        gesto: 'pensando',
      );
    }
  }

  // --- Medio: cada residuo a su contenedor ---

  Residuo? get residuoActual =>
      _residuo < residuos.length ? residuos[_residuo] : null;
  int get residuosColocados => _residuo + (_avancePendiente ? 1 : 0);

  void tirar(String contenedorId) {
    final residuo = residuoActual;
    if (!nivel.esContenedores || residuo == null || _avancePendiente) return;
    ultimaEleccion = contenedorId;
    if (residuo.contenedor == contenedorId) {
      _avancePendiente = true;
      resultado = Resultado(
        acierto: true,
        frase: completa ? '${residuo.bien} ${nivel.despedida}' : residuo.bien,
        estado: 'bien',
        gesto: 'feliz',
      );
      return;
    }
    final intento = (_intentos[residuo.id] ?? 0) + 1;
    _intentos[residuo.id] = intento;
    resultado = Resultado(
      acierto: false,
      frase: residuo.mal,
      estado: 'otroContenedor',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  // --- Difícil: guardas de la reserva ---

  Especie? get especieActual =>
      _especie < especies.length ? especies[_especie] : null;

  int get especiesAyudadas =>
      _especie + (especieTerminada && _especie < especies.length ? 1 : 0);

  /// True cuando ya se han encontrado todas las amenazas y toca resolverlas.
  bool get actuando => _actuando;

  bool detectada(String elementoId) => _detectadas.contains(elementoId);
  bool resuelta(String elementoId) => _resueltas.contains(elementoId);

  int get amenazasEncontradas => _detectadas.length;
  int get amenazasResueltas => _resueltas.length;

  /// La última amenaza de la especie ya tiene su medida.
  bool get especieTerminada {
    final especie = especieActual;
    return especie != null &&
        _actuando &&
        _resueltas.length == especie.amenazas.length;
  }

  /// Las medidas que quedan por usar, en el orden del catálogo.
  List<Medida> get medidasDisponibles {
    final especie = especieActual;
    if (especie == null) return const [];
    final usadas = {
      for (final a in especie.amenazas)
        if (_resueltas.contains(a.id)) a.medida,
    };
    return [
      for (final m in especie.medidas)
        if (!usadas.contains(m.id)) m,
    ];
  }

  ElementoMapa _elemento(Especie especie, String id) =>
      especie.elementos.firstWhere(
        (e) => e.id == id,
        orElse: () => throw ArgumentError('El elemento $id no existe.'),
      );

  /// Primera fase: tocar en el mapa lo que pone en peligro a la especie.
  void inspeccionar(String elementoId) {
    final especie = especieActual;
    if (!nivel.esEspecies || especie == null || _avancePendiente) return;
    if (_actuando) return;
    final elemento = _elemento(especie, elementoId);
    if (_detectadas.contains(elementoId)) return;
    ultimaEleccion = elementoId;
    if (elemento.amenaza) {
      _detectadas.add(elementoId);
      _avancePendiente = true;
      resultado = Resultado(
        acierto: true,
        frase: elemento.frase,
        estado: 'amenaza',
        gesto: 'feliz',
      );
      return;
    }
    resultado = Resultado(
      acierto: false,
      frase: elemento.frase,
      estado: 'sano',
      gesto: 'pensando',
    );
  }

  /// Segunda fase: llevar una medida a la amenaza que soluciona.
  void aplicar(String medidaId, String elementoId) {
    final especie = especieActual;
    if (!nivel.esEspecies || especie == null || _avancePendiente) return;
    if (!_actuando) {
      throw StateError('Antes hay que encontrar todas las amenazas.');
    }
    final elemento = _elemento(especie, elementoId);
    if (!elemento.amenaza || _resueltas.contains(elementoId)) return;
    final medida = especie.medidas.firstWhere(
      (m) => m.id == medidaId,
      orElse: () => throw ArgumentError('La medida $medidaId no existe.'),
    );
    if (!medidasDisponibles.contains(medida)) return;
    ultimaEleccion = elementoId;
    if (elemento.medida == medidaId) {
      _resueltas.add(elementoId);
      _avancePendiente = true;
      resultado = Resultado(
        acierto: true,
        frase: completa
            ? '${elemento.resuelto} ${nivel.despedida}'
            : elemento.resuelto,
        estado: 'resuelta',
        gesto: 'feliz',
      );
      return;
    }
    final clave = '${especie.id}-$elementoId';
    final intento = (_intentos[clave] ?? 0) + 1;
    _intentos[clave] = intento;
    resultado = Resultado(
      acierto: false,
      frase: medida.mal,
      estado: 'otraMedida',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  // --- Común ---

  bool get completa {
    if (nivel.esEscena) return basuraRecogida == basuraTotal;
    if (nivel.esContenedores) {
      return _residuo + (_avancePendiente ? 1 : 0) == residuos.length;
    }
    return _especie == especies.length ||
        (_especie == especies.length - 1 && especieTerminada);
  }

  double get progreso {
    if (nivel.esEscena) return basuraRecogida / basuraTotal;
    if (nivel.esContenedores) {
      return (_residuo + (_avancePendiente ? 1 : 0)) / residuos.length;
    }
    final total = especies.fold<int>(
      0,
      (suma, e) => suma + e.amenazas.length * 2,
    );
    final hechas =
        especies
            .take(_especie)
            .fold<int>(0, (suma, e) => suma + e.amenazas.length * 2) +
        _detectadas.length +
        _resueltas.length;
    return hechas / total;
  }
}
