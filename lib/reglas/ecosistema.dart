import 'package:naturalmente/modelo/ecosistema.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado común de una partida del claro. La pantalla anima los resultados,
/// pero nunca decide si se avanza: eso lo dicen estas reglas.
abstract class PartidaClaro {
  PartidaClaro(this.ecosistema, this.nivel);

  final Ecosistema ecosistema;
  final NivelEcosistema nivel;

  Resultado? resultado;
  final Map<String, int> _intentos = {};
  bool _avancePendiente = false;

  bool get completa;
  double get progreso;

  /// Tras un acierto, prepara el siguiente paso.
  void siguiente() => _avancePendiente = false;

  Resultado _bien(String frase) {
    _avancePendiente = true;
    return resultado = Resultado(
      acierto: true,
      frase: completa ? '$frase ${nivel.despedida}' : frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  Resultado _mal(String clave, String frase) {
    final intento = (_intentos[clave] ?? 0) + 1;
    _intentos[clave] = intento;
    return resultado = Resultado(
      acierto: false,
      frase: frase,
      estado: 'mal',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }
}

// --- Fácil: lo que necesita cada ser vivo ---

class PartidaNecesidades extends PartidaClaro {
  PartidaNecesidades(super.ecosistema, super.nivel);

  var _visita = 0;
  final Set<String> _cubiertas = {};

  VisitaClaro? get visitaActual =>
      _visita < nivel.visitas.length ? nivel.visitas[_visita] : null;

  /// Los seres que ya viven bien en el claro, y el que acaba de llegar.
  List<String> get presentes => [
    for (var i = 0; i < nivel.visitas.length && i <= _visita; i++)
      nivel.visitas[i].ser,
  ];

  bool cubierta(String recurso) => _cubiertas.contains(recurso);

  /// Todo lo que se ha dado ya en el claro (sol, agua, refugio…).
  final Set<String> _enElClaro = {};
  Set<String> get enElClaro => Set.unmodifiable(_enElClaro);

  bool get visitaTerminada {
    final visita = visitaActual;
    return visita != null && _cubiertas.length == visita.necesidades.length;
  }

  void dar(String recursoId) {
    final visita = visitaActual;
    if (visita == null || _avancePendiente || _cubiertas.contains(recursoId)) {
      return;
    }
    final recurso = nivel.recursos.firstWhere(
      (r) => r.id == recursoId,
      orElse: () => throw ArgumentError('El recurso $recursoId no existe.'),
    );
    final necesidad = visita.necesidades
        .where((n) => n.recurso == recursoId)
        .firstOrNull;
    if (necesidad == null) {
      _mal(
        '${visita.ser}-$recursoId',
        recurso.mal.isNotEmpty ? recurso.mal : visita.pista,
      );
      return;
    }
    _cubiertas.add(recursoId);
    _enElClaro.add(recursoId);
    _bien(necesidad.bien);
  }

  @override
  void siguiente() {
    if (!_avancePendiente) return;
    super.siguiente();
    if (visitaTerminada && !completa) {
      _visita++;
      _cubiertas.clear();
      resultado = null;
    }
  }

  @override
  bool get completa =>
      _visita == nivel.visitas.length ||
      (_visita == nivel.visitas.length - 1 && visitaTerminada);

  @override
  double get progreso {
    final total = nivel.visitas.fold<int>(
      0,
      (s, v) => s + v.necesidades.length,
    );
    final hechas =
        nivel.visitas
            .take(_visita)
            .fold<int>(0, (s, v) => s + v.necesidades.length) +
        (_visita < nivel.visitas.length ? _cubiertas.length : 0);
    return hechas / total;
  }
}

// --- Medio: la red de quién se come a quién ---

class PartidaRed extends PartidaClaro {
  PartidaRed(super.ecosistema, super.nivel);

  final List<RelacionClaro> _dibujadas = [];
  List<RelacionClaro> get dibujadas => List.unmodifiable(_dibujadas);

  /// Flecha del alimento ([de]) a quien se lo come ([a]).
  void unir(String de, String a) {
    if (_avancePendiente || completa || de == a) return;
    final nodos = {for (final n in nivel.nodos) n.ser};
    if (!nodos.contains(de) || !nodos.contains(a)) {
      throw ArgumentError('$de o $a no están en el claro.');
    }
    if (_dibujadas.any((r) => r.de == de && r.a == a)) return;
    final relacion = nivel.relaciones
        .where((r) => r.de == de && r.a == a)
        .firstOrNull;
    if (relacion != null) {
      _dibujadas.add(relacion);
      _bien(relacion.bien);
      return;
    }
    final alReves = nivel.relaciones.any((r) => r.de == a && r.a == de);
    _mal(
      '$de-$a',
      alReves
          ? 'Las flechas van del alimento a quien se lo come. ¿Quién se come a quién?'
          : ecosistema.ser(a).come,
    );
  }

  // La explicación de la última flecha se queda a la vista hasta la siguiente.

  List<RelacionClaro> get necesarias =>
      nivel.relaciones.where((r) => r.necesaria).toList();

  int get necesariasDibujadas => _dibujadas.where((r) => r.necesaria).length;

  /// Flechas ciertas que no hacen falta para terminar.
  int get extras => _dibujadas.length - necesariasDibujadas;

  @override
  bool get completa => necesariasDibujadas == necesarias.length;

  @override
  double get progreso => necesariasDibujadas / necesarias.length;
}

// --- Difícil: el equilibrio del claro ---

/// Cuánta hierba (0-100), cuántos conejos y cuántos zorros hay en el claro,
/// y cuántos visones si ha llegado esa especie invasora.
class PoblacionClaro {
  const PoblacionClaro(
    this.hierba,
    this.conejos,
    this.zorros, [
    this.visones = 0,
  ]);

  final double hierba;
  final double conejos;
  final double zorros;
  final double visones;

  double de(String ser) => switch (ser) {
    'hierba' => hierba,
    'conejo' => conejos,
    'zorro' => zorros,
    'vison' => visones,
    _ => throw ArgumentError('No se cuenta $ser.'),
  };
}

/// Un modelo sencillo de presas y cazadores. Sin sucesos el claro se queda
/// en equilibrio; cada suceso lo saca de él y se ve cómo responde cada
/// especie durante dos años (ocho estaciones).
abstract final class SimulacionClaro {
  static const equilibrio = PoblacionClaro(60, 100 / 3, 4.6);
  static const estaciones = 8;

  static List<PoblacionClaro> simular(SucesoClaro suceso) {
    var h = equilibrio.hierba;
    var c = equilibrio.conejos * suceso.conejos;
    var z = equilibrio.zorros * suceso.zorros;
    var v = suceso.invasores;
    final serie = [PoblacionClaro(h, c, z, v)];
    for (var i = 0; i < estaciones; i++) {
      final lluvia = i < suceso.duracion ? suceso.lluvia : 1.0;
      final hierba = h + lluvia * h * (1 - h / 100) - 0.012 * c * h;
      // El visón caza conejos como el zorro, pero aquí nadie lo caza a él y
      // muere menos.
      final conejos =
          c + 0.0048 * c * h - 0.15 * c - 0.03 * c * z - 0.03 * c * v;
      final zorros = z + 0.0075 * c * z - 0.25 * z;
      final visones = v + 0.0075 * c * v - 0.12 * v;
      h = hierba.clamp(1, 100).toDouble();
      c = conejos < 0 ? 0 : conejos;
      z = zorros < 0 ? 0 : zorros;
      v = visones < 0 ? 0 : visones;
      serie.add(PoblacionClaro(h, c, z, v));
    }
    return serie;
  }

  /// Con qué se compara cada especie: el claro en equilibrio o, para el
  /// visón, los que llegaron.
  static double base(SucesoClaro suceso, String ser) =>
      ser == 'vison' ? suceso.invasores : equilibrio.de(ser);

  /// Cómo le va a cada especie durante los dos años respecto al claro en
  /// equilibrio: la media de las estaciones, que es lo que se ve en la
  /// gráfica aunque al final empiece a recuperarse.
  static String tendencia(SucesoClaro suceso, String ser) {
    final antes = base(suceso, ser);
    final serie = simular(suceso).skip(1);
    final despues =
        serie.fold<double>(0, (s, p) => s + p.de(ser)) / serie.length;
    if (despues > antes * 1.15) return 'sube';
    if (despues < antes * .85) return 'baja';
    return 'igual';
  }
}

class PartidaEquilibrio extends PartidaClaro {
  PartidaEquilibrio(super.ecosistema, super.nivel);

  var _suceso = 0;
  var _prediccion = 0;

  /// Tras acertar las predicciones de un suceso, se ve la simulación.
  bool _viendo = false;
  bool get viendo => _viendo;

  SucesoClaro? get sucesoActual =>
      _suceso < nivel.sucesos.length ? nivel.sucesos[_suceso] : null;

  PrediccionClaro? get prediccionActual {
    final suceso = sucesoActual;
    if (suceso == null || _viendo) return null;
    return _prediccion < suceso.predicciones.length
        ? suceso.predicciones[_prediccion]
        : null;
  }

  /// Las predicciones ya acertadas del suceso actual.
  List<PrediccionClaro> get acertadas {
    final suceso = sucesoActual;
    if (suceso == null) return const [];
    final hechas = _prediccion + (_avancePendiente && !_viendo ? 1 : 0);
    return suceso.predicciones.take(hechas).toList();
  }

  void predecir(String tendencia) {
    final prediccion = prediccionActual;
    if (prediccion == null || _avancePendiente) return;
    if (tendencia == prediccion.respuesta) {
      _bien(prediccion.bien);
      return;
    }
    _mal('${sucesoActual!.id}-${prediccion.ser}', prediccion.mal);
  }

  /// La última predicción de un suceso ya está acertada.
  bool get sucesoPredicho {
    final suceso = sucesoActual;
    return suceso != null &&
        !_viendo &&
        _avancePendiente &&
        _prediccion == suceso.predicciones.length - 1;
  }

  @override
  void siguiente() {
    if (!_avancePendiente) return;
    super.siguiente();
    final suceso = sucesoActual!;
    _prediccion++;
    if (_prediccion == suceso.predicciones.length) {
      // Se ve la simulación hasta que se pide el siguiente suceso.
      _viendo = true;
      resultado = Resultado(
        acierto: true,
        frase: completa
            ? '${suceso.conclusion} ${nivel.despedida}'
            : suceso.conclusion,
        estado: 'simulacion',
        gesto: 'feliz',
      );
    } else {
      resultado = null;
    }
  }

  /// Después de ver la simulación, pasa al siguiente suceso.
  void otroSuceso() {
    if (!_viendo || completa) return;
    _viendo = false;
    _suceso++;
    _prediccion = 0;
    resultado = null;
  }

  /// El nivel termina al ver la simulación del último suceso: así el cierre
  /// no la tapa.
  @override
  bool get completa =>
      _suceso >= nivel.sucesos.length ||
      (_suceso == nivel.sucesos.length - 1 && _viendo);

  @override
  double get progreso {
    final total = nivel.sucesos.fold<int>(
      0,
      (s, e) => s + e.predicciones.length,
    );
    final hechas =
        nivel.sucesos
            .take(_suceso)
            .fold<int>(0, (s, e) => s + e.predicciones.length) +
        (_viendo ? sucesoActual?.predicciones.length ?? 0 : acertadas.length);
    return hechas / total;
  }
}
