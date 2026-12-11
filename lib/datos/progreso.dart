import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:naturalmente/datos/enciclopedia.dart';
import 'package:naturalmente/datos/registro_errores.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Lo que el niño ya ha superado. El resto de la app no sabe si está
// en memoria o en el teléfono.
class Progreso extends ChangeNotifier {
  Progreso(this._prefs, Set<String> hechos)
    : _hechos = hechos,
      _semillasActuales = _prefs.getInt(_claveSemillas) ?? 0,
      _comboActual = _prefs.getInt(_claveComboActual) ?? 0,
      _mejorCombo = _prefs.getInt(_claveMejorCombo) ?? 0,
      _sobresSinLegendario = _prefs.getInt(_claveSobresSinLegendario) ?? 0 {
    final pendiente = _leerCierreDiario();
    if (pendiente != null) {
      _cierresPreparados[pendiente.fecha] = pendiente;
      if (_semillasActuales < pendiente.semillasObjetivo) {
        _semillasActuales = pendiente.semillasObjetivo;
      }
      _comboActual = pendiente.comboGlobal;
      if (_mejorCombo < pendiente.mejorGlobal) {
        _mejorCombo = pendiente.mejorGlobal;
      }
    }
  }

  int _semillasActuales, _comboActual, _mejorCombo, _sobresSinLegendario;
  Future<void>? _colaEconomia;
  final Map<String, GuardadoExpedicion> _cierresPreparados = {};
  static const _claveCierrePendiente = 'expedicion/cierre-pendiente';

  GuardadoExpedicion? _leerCierreDiario() {
    try {
      final texto = _prefs.getString(_claveCierrePendiente);
      if (texto == null) return null;
      final cierre = GuardadoExpedicion.desdeJson(
        jsonDecode(texto) as Map<String, dynamic>,
      );
      return hecho('expedicion/${cierre.fecha}') ? null : cierre;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._leerCierreDiario');
      return null;
    }
  }

  GuardadoExpedicion? cierreExpedicionPendiente([DateTime? fecha]) =>
      hecho('expedicion/${formatearFecha(fecha ?? DateTime.now())}')
      ? null
      : _cierresPreparados[formatearFecha(fecha ?? DateTime.now())];

  Future<T> _serializarEconomia<T>(Future<T> Function() guardar) {
    final tarea = _colaEconomia?.then((_) => guardar()) ?? guardar();
    _colaEconomia = tarea.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return tarea;
  }

  Future<void> _exigirGuardado(Future<bool> escritura) async {
    if (!await escritura) {
      throw StateError('No se ha podido guardar el progreso.');
    }
  }

  Future<void> _escribirPrecision() async {
    final semillas = _semillasActuales,
        combo = _comboActual,
        mejor = _mejorCombo;
    for (final cierre in _cierresPreparados.values.toList()) {
      if (!hecho('expedicion/${cierre.fecha}')) {
        await _exigirGuardado(
          _prefs.setString(_claveCierrePendiente, jsonEncode(cierre.toJson())),
        );
      }
    }
    await _exigirGuardado(_prefs.setInt(_claveSemillas, semillas));
    await _exigirGuardado(_prefs.setInt(_claveComboActual, combo));
    await _exigirGuardado(_prefs.setInt(_claveMejorCombo, mejor));
  }

  Future<bool> guardarPrecision() => _serializarEconomia(() async {
    try {
      await _escribirPrecision();
      return true;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.guardarPrecision');
      return false;
    }
  });

  /// Todo lo conseguido, para enviarlo al sincronizar con la nube.
  Set<String> get hechos => Set.unmodifiable(_hechos);

  /// Aplica lo que devuelve la nube al sincronizar.
  ///
  /// Va por la misma cola que las semillas: si mientras tanto el niño ganó o
  /// gastó semillas, se conservan ([semillasEnviadas] es el saldo que se
  /// mandó). Se actualiza este mismo objeto, así que nadie se queda con un
  /// progreso viejo.
  Future<bool> aplicarSincronizacion({
    required Set<String> hechosNube,
    required int semillasNube,
    required int semillasEnviadas,
    required int mejorComboNube,
    int? rachaDias,
    String? rachaUltima,
    List<String>? equipados,
    String? pose,
    int? curso,
  }) => _serializarEconomia(() async {
    try {
      final nuevos = hechosNube.difference(_hechos);
      if (nuevos.isNotEmpty) {
        _hechos.addAll(nuevos);
        await _exigirGuardado(_prefs.setStringList(_clave, _hechos.toList()));
      }
      final saldo = semillasNube + (_semillasActuales - semillasEnviadas);
      _semillasActuales = saldo < 0 ? 0 : saldo;
      if (mejorComboNube > _mejorCombo) _mejorCombo = mejorComboNube;
      await _exigirGuardado(_prefs.setInt(_claveSemillas, _semillasActuales));
      await _exigirGuardado(_prefs.setInt(_claveMejorCombo, _mejorCombo));
      if (rachaDias != null && rachaUltima != null) {
        await _exigirGuardado(_prefs.setInt(_claveRachaDias, rachaDias));
        await _exigirGuardado(
          _prefs.setString(_claveUltimaFechaRacha, rachaUltima),
        );
      }
      if (equipados != null) {
        await _exigirGuardado(
          _prefs.setStringList(_claveTrajesEquipados, equipados),
        );
        await _exigirGuardado(
          _prefs.setString(
            _claveTrajeEquipado,
            equipados.isEmpty ? 'ninguno' : equipados.last,
          ),
        );
      }
      if (pose != null) {
        await _exigirGuardado(_prefs.setString(_clavePoseEquipada, pose));
      }
      if (curso != null && curso >= 1 && curso <= 6) {
        await _exigirGuardado(_prefs.setInt(_claveCurso, curso));
      }
      notifyListeners();
      return true;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.aplicarSincronizacion');
      return false;
    }
  });

  int aplicarAciertoPrecision({required bool aLaPrimera, int? comboActual}) {
    final combo = comboActual ?? (aLaPrimera ? _comboActual + 1 : 1);
    final ganadas = aLaPrimera ? (combo >= 3 ? 3 : (combo == 2 ? 2 : 1)) : 1;
    _comboActual = combo;
    if (combo > _mejorCombo) _mejorCombo = combo;
    _semillasActuales += ganadas;
    notifyListeners();
    return ganadas;
  }

  void aplicarFalloPrecision() {
    _comboActual = 0;
    notifyListeners();
  }

  static const _clave = 'hechos';

  final SharedPreferences _prefs;
  final Set<String> _hechos;

  static Future<Progreso> abrir() async =>
      leer(await SharedPreferences.getInstance());

  /// Progreso guardado en [prefs], que puede ser la vista de un perfil.
  static Progreso leer(SharedPreferences prefs) {
    final guardados = prefs.getStringList(_clave) ?? const <String>[];
    return Progreso(prefs, guardados.toSet());
  }

  bool hecho(String id) => _hechos.contains(id);

  bool retoHecho(Actividad actividad, Reto reto) =>
      hecho(_reto(actividad, reto));

  bool actividadHecha(Actividad actividad) {
    if (actividad.tipo == 'lugar') {
      if (actividad.nivelesLugar.any((n) => nivelLugarHecho(actividad, n.id))) {
        return true;
      }
      return actividad.retos.every((reto) => retoHecho(actividad, reto));
    }
    return hecho(actividad.id);
  }

  bool medallaConseguida(Iterable<Actividad> actividades) {
    final necesarias = actividades.where((actividad) => actividad.medalla);
    return necesarias.isNotEmpty && necesarias.every(actividadHecha);
  }

  Future<void> marcarReto(Actividad actividad, Reto reto) async {
    await _marcar(_reto(actividad, reto));
    if (!_nivelesConCromo.containsKey(actividad.id)) {
      await desbloquearFicha(reto.id);
    }
  }

  Future<void> marcarActividad(Actividad actividad) async {
    await _marcar(actividad.id);
    if (actividad.id == 'germinacion') {
      await desbloquearFicha('semilla');
    } else if (actividad.id == 'vida') {
      await desbloquearFicha('una-vida');
    }
  }

  bool fichaDesbloqueada(String fichaId) {
    if (hecho('ficha/$fichaId')) return true;
    if (hecho('hogar/$fichaId') || hecho('piezas/$fichaId')) return true;
    if (fichaId == 'pulpo' && hecho('hogar/dificil/completo')) {
      return true;
    }
    if ((fichaId == 'intestinos' ||
            fichaId == 'sistema-nervioso' ||
            fichaId == 'higado') &&
        hecho('piezas/dificil/completo')) {
      return true;
    }
    if (fichaId == 'partes-del-cuerpo' &&
        (hecho('piezas/medio/completo') || hecho('piezas/dificil/completo'))) {
      return true;
    }
    if (fichaId == 'semilla' &&
        (hecho('germinacion') ||
            hecho('germinacion/facil/completo') ||
            hecho('germinacion/medio/completo') ||
            hecho('germinacion/dificil/completo'))) {
      return true;
    }
    if (fichaId == 'huerto' &&
        (hecho('germinacion/medio/completo') ||
            hecho('germinacion/dificil/completo'))) {
      return true;
    }
    if (fichaId == 'fotosintesis' && hecho('germinacion/dificil/completo')) {
      return true;
    }
    if (fichaId == 'una-vida' &&
        (hecho('vida') ||
            hecho('vida/facil/completo') ||
            hecho('vida/medio/completo') ||
            hecho('vida/dificil/completo'))) {
      return true;
    }
    if (fichaId == 'etapas-vida' &&
        (hecho('vida/medio/completo') || hecho('vida/dificil/completo'))) {
      return true;
    }
    if (fichaId == 'celula' && hecho('vida/dificil/completo')) {
      return true;
    }
    // En los juegos con un cromo por nivel, superar un nivel más alto
    // también da los cromos de los anteriores.
    for (final MapEntry(key: juego, value: niveles)
        in _nivelesConCromo.entries) {
      for (var i = 0; i < niveles.length; i++) {
        if (fichasDeNivel(juego, niveles[i]).contains(fichaId) &&
            niveles.skip(i).any((n) => hecho('$juego/$n/completo'))) {
          return true;
        }
      }
    }
    return false;
  }

  static const _nivelesConCromo = {
    'nacimiento': ['facil', 'medio', 'dificil'],
    'herbario': ['facil', 'medio', 'dificil'],
    'digestion': ['facil', 'medio', 'dificil'],
    'plantas': ['facil', 'medio', 'dificil'],
    'porte-planta': ['facil', 'medio', 'dificil'],
    'sentidos': ['facil', 'medio', 'dificil'],
    'habitos': ['facil', 'medio', 'dificil'],
    'dieta': ['facil', 'medio', 'dificil'],
    'grupos': ['facil', 'medio', 'dificil'],
    'polinizacion': ['facil', 'medio', 'dificil'],
    'estaciones': ['facil', 'medio', 'dificil'],
    'huerta': ['facil', 'medio', 'dificil'],
    'vivo': ['facil', 'medio', 'dificil'],
    'plato': ['facil', 'medio', 'dificil'],
    'cuidados': ['facil', 'medio', 'dificil'],
    'respiracion': ['facil', 'medio', 'dificil'],
    'savia': ['facil', 'medio', 'dificil'],
    'organos': ['facil', 'medio', 'dificil'],
    'cuida-reserva': ['facil', 'medio', 'dificil'],
    'emociones': ['facil', 'medio', 'dificil'],
    'memoria-plantas': ['facil', 'medio', 'dificil'],
    'quien-soy': ['facil', 'medio', 'dificil'],
    'carrera': ['facil', 'medio', 'dificil'],
    'linterna': ['facil', 'medio', 'dificil'],
    'pelicula': ['facil', 'medio', 'dificil'],
    'oscuras': ['facil', 'medio', 'dificil'],
    'germinacion': ['facil', 'medio', 'dificil'],
    'ecosistemas': ['facil', 'medio', 'dificil'],
  };

  static List<String> fichasDeNivel(String actividadId, String nivelId) {
    return switch ((actividadId, nivelId)) {
      ('ecosistemas', 'facil') => const ['necesidades-seres-vivos'],
      ('ecosistemas', 'medio') => const ['claro-bosque'],
      ('ecosistemas', 'dificil') => const ['especie-invasora'],
      ('hogar', 'facil') => const ['camello', 'delfin', 'pinguino', 'oso'],
      ('hogar', 'medio') => const ['rana', 'tucan'],
      ('hogar', 'dificil') => const ['pulpo'],
      ('germinacion', 'facil') => const ['semilla'],
      ('germinacion', 'medio') => const ['huerto'],
      ('germinacion', 'dificil') => const ['fotosintesis'],
      ('herbario', 'facil') => const ['raiz', 'tallo', 'hoja'],
      ('herbario', 'medio') => const ['planta-adaptada'],
      ('herbario', 'dificil') => const ['plantas-con-truco'],
      ('piezas', 'facil') => const [
        'corazon',
        'cerebro',
        'estomago',
        'pulmones',
      ],
      ('piezas', 'medio') => const ['esqueleto', 'partes-del-cuerpo'],
      ('piezas', 'dificil') => const ['intestinos', 'higado'],
      ('vida', 'facil') => const ['una-vida'],
      ('vida', 'medio') => const ['etapas-vida'],
      ('vida', 'dificil') => const ['celula'],
      ('nacimiento', 'facil') => const ['huevo'],
      ('nacimiento', 'medio') => const ['renacuajo'],
      ('nacimiento', 'dificil') => const ['mariposa'],
      ('digestion', 'facil') => const ['dientes'],
      ('digestion', 'medio') => const ['aparato-digestivo'],
      ('digestion', 'dificil') => const ['nutrientes'],

      ('vivo', 'facil') => const ['ser-vivo'],
      ('vivo', 'medio') => const ['funciones-vitales'],
      ('vivo', 'dificil') => const ['reinos'],
      ('plato', 'facil') => const ['merienda'],
      ('plato', 'medio') => const ['plato-equilibrado'],
      ('plato', 'dificil') => const ['etiqueta'],
      ('habitos', 'facil') => const ['higiene'],
      ('habitos', 'medio') => const ['descanso'],
      ('habitos', 'dificil') => const ['cuidar-sentidos'],

      ('plantas' || 'porte-planta', 'facil') => const ['encina', 'trigo'],
      ('plantas' || 'porte-planta', 'medio') => const ['romero'],
      ('plantas' || 'porte-planta', 'dificil') => const ['platanera'],

      ('sentidos', 'facil') => const ['sentidos'],
      ('sentidos', 'medio') => const ['avisos'],
      ('sentidos', 'dificil') => const ['reflejo', 'sistema-nervioso'],
      ('dieta', 'facil') => const ['herbivoro'],
      ('dieta', 'medio') => const ['pico-garra'],
      ('dieta', 'dificil') => const ['branquias'],
      ('grupos', 'facil') => const ['vertebrado'],
      ('grupos', 'medio') => const ['anfibio'],
      ('grupos', 'dificil') => const ['artropodo'],
      ('polinizacion', 'facil') => const ['abeja-polen'],
      ('polinizacion', 'medio') => const ['semilla-viajera'],
      ('polinizacion', 'dificil') => const ['helecho-espora'],
      ('estaciones', 'facil') => const ['hoja-caduca'],
      ('estaciones', 'medio') => const ['formas-hoja'],
      ('estaciones', 'dificil') => const ['bosque-clima'],
      ('huerta', 'facil') => const ['huerta-organos'],
      ('huerta', 'medio') => const ['partes-comestibles'],
      ('huerta', 'dificil') => const ['recursos-plantas'],
      ('cuidados', 'facil') => const ['fruta-verdura'],
      ('cuidados', 'medio') => const ['herida-cura', 'respirar-hondo'],
      ('cuidados', 'dificil') => const ['moverse-cada-dia'],
      ('respiracion', 'facil') => const ['trucha-arroyo'],
      ('respiracion', 'medio') => const ['lombriz-galeria'],
      ('respiracion', 'dificil') => const ['rana-charca'],
      ('savia', 'facil') => const ['savia-planta'],
      ('savia', 'medio') => const ['transpiracion'],
      ('savia', 'dificil') => const ['savia-elaborada', 'fotosintesis-hoja'],
      ('organos', 'facil') => const ['aparato-circulatorio'],
      ('organos', 'medio') => const ['aparato-respiratorio'],
      ('organos', 'dificil') => const ['aparato-excretor'],
      ('cuida-reserva', 'facil') => const ['menos-plasticos'],
      ('cuida-reserva', 'medio') => const ['separar-residuos'],
      ('cuida-reserva', 'dificil') => const ['especies-amenazadas'],
      ('emociones', 'facil') => const ['emociones'],
      ('emociones', 'medio') => const ['nombrar-emociones'],
      ('emociones', 'dificil') => const ['empatia'],
      ('memoria-plantas', 'facil') => const ['cada-parte-su-trabajo'],
      ('memoria-plantas', 'medio') => const ['flor'],
      ('memoria-plantas', 'dificil') => const ['fruto'],
      ('quien-soy', 'facil') => const ['pelo-plumas-escamas'],
      ('quien-soy', 'medio') => const ['como-viven-animales'],
      ('quien-soy', 'dificil') => const ['vertebrados-invertebrados'],
      ('carrera', 'facil') => const ['vuela-nada-anda'],
      ('carrera', 'medio') => const ['formas-de-moverse'],
      ('carrera', 'dificil') => const ['cuerpo-movimiento'],
      ('linterna', 'facil') => const ['manos-y-pies'],
      ('linterna', 'medio') => const ['huesos-articulaciones'],
      ('linterna', 'dificil') => const ['partes-de-la-celula'],
      ('pelicula', 'facil') => const ['semilla-brote-planta'],
      ('pelicula', 'medio') => const ['ciclo-de-la-planta'],
      ('pelicula', 'dificil') => const ['de-semilla-a-semilla'],
      ('oscuras', 'facil') => const ['planta-y-luz'],
      ('oscuras', 'medio') => const ['crece-hacia-la-luz'],
      ('oscuras', 'dificil') => const ['hoja-fabrica'],
      _ => const <String>[],
    };
  }

  static String pistaDesbloqueoFicha(String fichaId) {
    return switch (fichaId) {
      'necesidades-seres-vivos' =>
        'Se consigue en «Monta el ecosistema» desde el nivel Fácil (1º-2º).',
      'claro-bosque' => 'Se consigue en «Monta el ecosistema» a partir del nivel Medio (3º-4º).',
      'especie-invasora' =>
        'Se consigue en «Monta el ecosistema» en el nivel Difícil (5º-6º).',
      'camello' || 'delfin' || 'pinguino' || 'oso' =>
        'Se consigue en «Cada uno a su hogar» desde el nivel Fácil (1º-2º).',
      'rana' || 'tucan' => 'Se consigue en «Cada uno a su hogar» a partir del nivel Medio (3º-4º).',
      'pulpo' =>
        'Se consigue en «Cada uno a su hogar» en el nivel Difícil (5º-6º).',
      'semilla' => 'Se consigue en «Laboratorio de germinación» desde el nivel Fácil (1º-2º).',
      'huerto' => 'Se consigue en «Laboratorio de germinación» a partir del nivel Medio (3º-4º).',
      'fotosintesis' => 'Se consigue en «Laboratorio de germinación» en el nivel Difícil (5º-6º).',
      'raiz' || 'tallo' || 'hoja' =>
        'Se consigue en «Herbario desmontable» desde el nivel Fácil (1º-2º).',
      'planta-adaptada' => 'Se consigue en «Herbario desmontable» a partir del nivel Medio (3º-4º).',
      'plantas-con-truco' =>
        'Se consigue en «Herbario desmontable» en el nivel Difícil (5º-6º).',
      'corazon' || 'cerebro' || 'estomago' || 'pulmones' =>
        'Se consigue en «Cada pieza en su sitio» desde el nivel Fácil (1º-2º).',
      'esqueleto' || 'partes-del-cuerpo' => 'Se consigue en «Cada pieza en su sitio» a partir del nivel Medio (3º-4º).',
      'intestinos' || 'higado' =>
        'Se consigue en «Cada pieza en su sitio» en el nivel Difícil (5º-6º).',
      'una-vida' =>
        'Se consigue en «Así empieza una vida» desde el nivel Fácil (1º-2º).',
      'etapas-vida' => 'Se consigue en «Así empieza una vida» a partir del nivel Medio (3º-4º).',
      'celula' =>
        'Se consigue en «Así empieza una vida» en el nivel Difícil (5º-6º).',
      'huevo' =>
        'Se consigue en «¿Huevo o barriga?» desde el nivel Fácil (1º-2º).',
      'renacuajo' =>
        'Se consigue en «¿Huevo o barriga?» a partir del nivel Medio (3º-4º).',
      'mariposa' =>
        'Se consigue en «¿Huevo o barriga?» en el nivel Difícil (5º-6º).',
      'dientes' =>
        'Se consigue en «El viaje de la comida» desde el nivel Fácil (1º-2º).',
      'aparato-digestivo' => 'Se consigue en «El viaje de la comida» a partir del nivel Medio (3º-4º).',
      'nutrientes' =>
        'Se consigue en «El viaje de la comida» en el nivel Difícil (5º-6º).',
      'ser-vivo' =>
        'Se consigue en «¿Vivo o no vivo?» desde el nivel Fácil (1º-2º).',
      'funciones-vitales' =>
        'Se consigue en «¿Vivo o no vivo?» a partir del nivel Medio (3º-4º).',
      'reinos' =>
        'Se consigue en «¿Vivo o no vivo?» en el nivel Difícil (5º-6º).',
      'merienda' =>
        'Se consigue en «Un plato que cuida» desde el nivel Fácil (1º-2º).',
      'plato-equilibrado' =>
        'Se consigue en «Un plato que cuida» a partir del nivel Medio (3º-4º).',
      'etiqueta' =>
        'Se consigue en «Un plato que cuida» en el nivel Difícil (5º-6º).',
      'higiene' =>
        'Se consigue en «Un día con Natu» desde el nivel Fácil (1º-2º).',
      'descanso' =>
        'Se consigue en «Un día con Natu» a partir del nivel Medio (3º-4º).',
      'cuidar-sentidos' =>
        'Se consigue en «Un día con Natu» en el nivel Difícil (5º-6º).',
      'encina' || 'trigo' => 'Se consigue en «Árbol, arbusto o hierba» desde el nivel Fácil (1º-2º).',
      'romero' => 'Se consigue en «Árbol, arbusto o hierba» a partir del nivel Medio (3º-4º).',
      'platanera' =>
        'Se consigue en «Árbol, arbusto o hierba» en el nivel Difícil (5º-6º).',
      'sentidos' =>
        'Se consigue en «Los cinco sentidos» desde el nivel Fácil (1º-2º).',
      'avisos' =>
        'Se consigue en «Los cinco sentidos» a partir del nivel Medio (3º-4º).',
      'reflejo' =>
        'Se consigue en «Los cinco sentidos» en el nivel Difícil (5º-6º).',
      'herbivoro' => 'Se consigue en «Picos, dientes y huellas» desde el nivel Fácil (1º-2º).',
      'pico-garra' => 'Se consigue en «Picos, dientes y huellas» a partir del nivel Medio (3º-4º).',
      'branquias' => 'Se consigue en «Picos, dientes y huellas» en el nivel Difícil (5º-6º).',
      'vertebrado' =>
        'Se consigue en «Grupos de animales» desde el nivel Fácil (1º-2º).',
      'anfibio' =>
        'Se consigue en «Grupos de animales» a partir del nivel Medio (3º-4º).',
      'artropodo' =>
        'Se consigue en «Grupos de animales» en el nivel Difícil (5º-6º).',
      'abeja-polen' => 'Se consigue en «Polen y semillas viajeras» desde el nivel Fácil (1º-2º).',
      'semilla-viajera' => 'Se consigue en «Polen y semillas viajeras» a partir del nivel Medio (3º-4º).',
      'helecho-espora' => 'Se consigue en «Polen y semillas viajeras» en el nivel Difícil (5º-6º).',
      'hoja-caduca' => 'Se consigue en «Los árboles y las estaciones» desde el nivel Fácil (1º-2º).',
      'formas-hoja' => 'Se consigue en «Los árboles y las estaciones» a partir del nivel Medio (3º-4º).',
      'bosque-clima' => 'Se consigue en «Los árboles y las estaciones» en el nivel Difícil (5º-6º).',
      'huerta-organos' =>
        'Se consigue en «Del huerto a la mesa» desde el nivel Fácil (1º-2º).',
      'partes-comestibles' => 'Se consigue en «Del huerto a la mesa» a partir del nivel Medio (3º-4º).',
      'recursos-plantas' =>
        'Se consigue en «Del huerto a la mesa» en el nivel Difícil (5º-6º).',
      'fruta-verdura' => 'Se consigue en «Las defensas del cuerpo» desde el nivel Fácil (1º-2º).',
      'herida-cura' || 'respirar-hondo' => 'Se consigue en «Las defensas del cuerpo» a partir del nivel Medio (3º-4º).',
      'moverse-cada-dia' =>
        'Se consigue en «Las defensas del cuerpo» en el nivel Difícil (5º-6º).',
      'trucha-arroyo' =>
        'Se consigue en «¿Cómo respira?» desde el nivel Fácil (1º-2º).',
      'lombriz-galeria' =>
        'Se consigue en «¿Cómo respira?» a partir del nivel Medio (3º-4º).',
      'rana-charca' =>
        'Se consigue en «¿Cómo respira?» en el nivel Difícil (5º-6º).',
      'savia-planta' =>
        'Se consigue en «El viaje de la savia» desde el nivel Fácil (1º-2º).',
      'transpiracion' => 'Se consigue en «El viaje de la savia» a partir del nivel Medio (3º-4º).',
      'fotosintesis-hoja' =>
        'Se consigue en «El viaje de la savia» en el nivel Difícil (5º-6º).',
      'savia-elaborada' =>
        'Se consigue en «El viaje de la savia» en el nivel Difícil (5º-6º).',
      'aparato-circulatorio' =>
        'Se consigue en «El viaje de la sangre» desde el nivel Fácil (1º-2º).',
      'aparato-respiratorio' => 'Se consigue en «El viaje de la sangre» a partir del nivel Medio (3º-4º).',
      'aparato-excretor' =>
        'Se consigue en «El viaje de la sangre» en el nivel Difícil (5º-6º).',
      'sistema-nervioso' =>
        'Se consigue en «Los cinco sentidos» en el nivel Difícil (5º-6º).',
      'menos-plasticos' =>
        'Se consigue en «Cuida la reserva» desde el nivel Fácil (1º-2º).',
      'separar-residuos' =>
        'Se consigue en «Cuida la reserva» a partir del nivel Medio (3º-4º).',
      'especies-amenazadas' =>
        'Se consigue en «Cuida la reserva» en el nivel Difícil (5º-6º).',
      'emociones' =>
        'Se consigue en «¿Cómo me siento?» desde el nivel Fácil (1º-2º).',
      'nombrar-emociones' =>
        'Se consigue en «¿Cómo me siento?» a partir del nivel Medio (3º-4º).',
      'empatia' =>
        'Se consigue en «¿Cómo me siento?» en el nivel Difícil (5º-6º).',
      'cada-parte-su-trabajo' =>
        'Se consigue en «Memoria de las plantas» desde el nivel Fácil (1º-2º).',
      'flor' => 'Se consigue en «Memoria de las plantas» a partir del nivel Medio (3º-4º).',
      'fruto' =>
        'Se consigue en «Memoria de las plantas» en el nivel Difícil (5º-6º).',
      'pelo-plumas-escamas' =>
        'Se consigue en «¿Quién soy?» desde el nivel Fácil (1º-2º).',
      'como-viven-animales' =>
        'Se consigue en «¿Quién soy?» a partir del nivel Medio (3º-4º).',
      'vertebrados-invertebrados' =>
        'Se consigue en «¿Quién soy?» en el nivel Difícil (5º-6º).',
      'vuela-nada-anda' =>
        'Se consigue en «Carrera de relevos» desde el nivel Fácil (1º-2º).',
      'formas-de-moverse' =>
        'Se consigue en «Carrera de relevos» a partir del nivel Medio (3º-4º).',
      'cuerpo-movimiento' =>
        'Se consigue en «Carrera de relevos» en el nivel Difícil (5º-6º).',
      'manos-y-pies' =>
        'Se consigue en «Explora el cuerpo» desde el nivel Fácil (1º-2º).',
      'huesos-articulaciones' =>
        'Se consigue en «Explora el cuerpo» a partir del nivel Medio (3º-4º).',
      'partes-de-la-celula' =>
        'Se consigue en «Explora el cuerpo» en el nivel Difícil (5º-6º).',
      'semilla-brote-planta' => 'Se consigue en «La película de la planta» desde el nivel Fácil (1º-2º).',
      'ciclo-de-la-planta' => 'Se consigue en «La película de la planta» a partir del nivel Medio (3º-4º).',
      'de-semilla-a-semilla' => 'Se consigue en «La película de la planta» en el nivel Difícil (5º-6º).',
      'planta-y-luz' => 'Se consigue en «El laboratorio de la luz» desde el nivel Fácil (1º-2º).',
      'crece-hacia-la-luz' => 'Se consigue en «El laboratorio de la luz» a partir del nivel Medio (3º-4º).',
      'hoja-fabrica' => 'Se consigue en «El laboratorio de la luz» en el nivel Difícil (5º-6º).',
      final id when idsEnciclopedia.contains(id) =>
        'Sale en los sobres de la Enciclopedia: ganas uno cada $retosPorSobreEnciclopedia retos diarios y puedes comprar otro cada semana en la tienda del armario.',
      _ => 'Sigue explorando las misiones con Natu para conseguir este cromo.',
    };
  }

  Future<void> desbloquearFicha(String fichaId) => _marcar('ficha/$fichaId');

  bool nivelLugarHecho(Actividad actividad, String nivel) {
    if (nivel == 'facil' &&
        actividad.retos.isNotEmpty &&
        actividad.retos.every((reto) => retoHecho(actividad, reto))) {
      return true;
    }
    return hecho('${actividad.id}/$nivel/completo');
  }

  Future<void> marcarNivelLugar(Actividad actividad, String nivel) async {
    await _marcar('${actividad.id}/$nivel/completo');
    if (!_nivelesConCromo.containsKey(actividad.id)) {
      final retosNivel =
          actividad.nivelesLugar
              .where((n) => n.id == nivel)
              .firstOrNull
              ?.retos ??
          const <Reto>[];
      for (final reto in retosNivel) {
        await desbloquearFicha(reto.id);
      }
    }
    if (nivel == 'facil') {
      for (final reto in actividad.retos) {
        await marcarReto(actividad, reto);
      }
    }
    if (actividad.id == 'hogar' && nivel == 'dificil') {
      await desbloquearFicha('insectos');
    }
    // Los juegos de «lugar» con un cromo propio por nivel (no por reto).
    for (final fichaId in fichasDeNivel(actividad.id, nivel)) {
      await desbloquearFicha(fichaId);
    }
    if (actividad.id == 'germinacion') {
      await desbloquearFicha('semilla');
      if (nivel == 'medio' || nivel == 'dificil') {
        await desbloquearFicha('huerto');
      }
      if (nivel == 'dificil') {
        await desbloquearFicha('fotosintesis');
      }
    }
    if (actividad.id == 'vida') {
      await desbloquearFicha('una-vida');
      if (nivel == 'medio' || nivel == 'dificil') {
        await desbloquearFicha('etapas-vida');
      }
      if (nivel == 'dificil') {
        await desbloquearFicha('celula');
      }
    }
  }

  bool nivelHerbarioHecho(Actividad actividad, String nivel) =>
      hecho('${actividad.id}/$nivel/completo');

  Future<void> marcarNivelHerbario(Actividad actividad, String nivel) async {
    final niveles = actividad.herbario?.niveles;
    final datosNivel = niveles?.where((n) => n.id == nivel).firstOrNull;
    if (datosNivel == null) {
      throw ArgumentError('Ese nivel no existe en ${actividad.id}.');
    }
    await _marcar('${actividad.id}/$nivel/completo');
    // Cada nivel da sus cromos y los de los niveles anteriores.
    for (final anterior in niveles!.take(niveles.indexOf(datosNivel) + 1)) {
      for (final fichaId in fichasDeNivel(actividad.id, anterior.id)) {
        await desbloquearFicha(fichaId);
      }
    }
    await marcarActividad(actividad);
  }

  String? get ultimoNivelEcosistema =>
      _prefs.getString('ecosistemas/ultimo-nivel');

  Future<bool> recordarNivelEcosistema(String nivel) async {
    if (!const ['facil', 'medio', 'dificil'].contains(nivel)) {
      return false;
    }
    try {
      return await _prefs.setString('ecosistemas/ultimo-nivel', nivel);
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.recordarNivelEcosistema');
      return false;
    }
  }

  bool nivelEcosistemaHecho(Actividad actividad, String nivel) =>
      hecho('${actividad.id}/$nivel/completo');

  Future<void> marcarNivelEcosistema(Actividad actividad, String nivel) async {
    if (actividad.ecosistema?.niveles.any((n) => n.id == nivel) != true) {
      throw ArgumentError('Ese nivel no existe en ${actividad.id}.');
    }
    await _marcar('${actividad.id}/$nivel/completo');
    // Cada nivel trae su cromo y los de los niveles anteriores.
    final niveles = _nivelesConCromo[actividad.id]!;
    for (final anterior in niveles.take(niveles.indexOf(nivel) + 1)) {
      for (final fichaId in fichasDeNivel(actividad.id, anterior)) {
        await desbloquearFicha(fichaId);
      }
    }
    await _marcar(actividad.id);
  }

  /// Niveles de los juegos con modelo propio y un cromo por nivel.
  List<String> _nivelesJuego(Actividad actividad) => switch (actividad.tipo) {
    'nacimiento' => [
      for (final n in actividad.nacimiento?.niveles ?? const []) n.id,
    ],
    'viaje' => [for (final n in actividad.viaje?.niveles ?? const []) n.id],
    'rescate' => [for (final n in actividad.rescate?.niveles ?? const []) n.id],
    'carrera' => [for (final n in actividad.carrera?.niveles ?? const []) n.id],
    'linterna' => [
      for (final n in actividad.linterna?.niveles ?? const []) n.id,
    ],
    'pelicula' => [
      for (final n in actividad.pelicula?.niveles ?? const []) n.id,
    ],
    'oscuras' => [for (final n in actividad.oscuras?.niveles ?? const []) n.id],
    'germinacion' => [
      for (final n in actividad.germinacion?.niveles ?? const []) n.id,
    ],
    'memoria' => [for (final n in actividad.memoria?.niveles ?? const []) n.id],
    'adivinanza' => [
      for (final n in actividad.adivinanza?.niveles ?? const []) n.id,
    ],
    'vivo' => [for (final n in actividad.vivo?.niveles ?? const []) n.id],
    'respiracion' => [
      for (final n in actividad.respiracion?.niveles ?? const []) n.id,
    ],
    'cuidados' => [
      for (final n in actividad.cuidados?.niveles ?? const []) n.id,
    ],
    'dia' => [for (final n in actividad.dia?.niveles ?? const []) n.id],
    'circulacion' => [
      for (final n in actividad.circulacion?.niveles ?? const []) n.id,
    ],
    'savia' => [for (final n in actividad.savia?.niveles ?? const []) n.id],
    'sentidos' => [
      for (final n in actividad.sentidos?.niveles ?? const []) n.id,
    ],
    'vida' => [for (final n in actividad.vida?.niveles ?? const []) n.id],
    'plato' => [for (final n in actividad.plato?.niveles ?? const []) n.id],
    _ => const [],
  };

  bool nivelJuegoHecho(Actividad actividad, String nivel) =>
      hecho('${actividad.id}/$nivel/completo');

  /// Juegos de Aula. Se marca cada versión: las semillas solo se dan la
  /// primera vez que se completa una versión.
  bool juegoAulaHecho(String juegoId, int version) =>
      hecho('aula/$juegoId/v$version');

  bool juegoAulaJugado(String juegoId) =>
      _hechos.any((h) => h.startsWith('aula/$juegoId/'));

  Future<void> marcarJuegoAula(String juegoId, int version) =>
      _marcar('aula/$juegoId/v$version');

  Future<void> marcarNivelJuego(Actividad actividad, String nivel) async {
    final niveles = _nivelesJuego(actividad);
    final indice = niveles.indexOf(nivel);
    if (indice < 0) {
      throw ArgumentError('Ese nivel no existe en ${actividad.id}.');
    }
    await _marcar('${actividad.id}/$nivel/completo');
    // Cada nivel trae su cromo y los de los niveles anteriores.
    for (final anterior in niveles.take(indice + 1)) {
      for (final fichaId in fichasDeNivel(actividad.id, anterior)) {
        await desbloquearFicha(fichaId);
      }
    }
    await marcarActividad(actividad);
  }

  /// Tipos de juego cuyos niveles se guardan con [nivelJuegoHecho].
  static const _tiposConNivelesDeJuego = {
    'nacimiento',
    'viaje',
    'rescate',
    'carrera',
    'linterna',
    'pelicula',
    'oscuras',
    'germinacion',
    'memoria',
    'adivinanza',
    'vivo',
    'respiracion',
    'cuidados',
    'dia',
    'circulacion',
    'savia',
    'sentidos',
    'vida',
    'plato',
  };

  /// Qué niveles de [actividad] están superados, en orden (Fácil, Medio,
  /// Difícil). Su longitud es [maxNivelesDe]. Sirve para pintar las estrellas
  /// de la portada de cada juego.
  List<bool> nivelesHechosDe(Actividad actividad) {
    if (actividad.ecosistema != null) {
      return [
        for (final n in actividad.ecosistema!.niveles)
          nivelEcosistemaHecho(actividad, n.id),
      ];
    }
    if (actividad.tipo == 'herbario') {
      final niveles = actividad.herbario?.niveles ?? const [];
      if (niveles.isEmpty) return [actividadHecha(actividad)];
      return [for (final n in niveles) nivelHerbarioHecho(actividad, n.id)];
    }
    if (_tiposConNivelesDeJuego.contains(actividad.tipo)) {
      final niveles = _nivelesJuego(actividad);
      if (niveles.isEmpty) return [actividadHecha(actividad)];
      return [for (final n in niveles) nivelJuegoHecho(actividad, n)];
    }
    if (actividad.nivelesLugar.isNotEmpty) {
      final hechos = [
        for (final n in actividad.nivelesLugar)
          nivelLugarHecho(actividad, n.id),
      ];
      // Una actividad antigua completada sin niveles guardados cuenta como
      // el primer nivel, igual que en [nivelesSuperadosDe].
      if (!hechos.contains(true) && actividadHecha(actividad)) {
        hechos[0] = true;
      }
      return hechos;
    }
    return [actividadHecha(actividad)];
  }

  int nivelesSuperadosDe(Actividad actividad) {
    if (actividad.ecosistema != null) {
      return actividad.ecosistema!.niveles
          .where((n) => nivelEcosistemaHecho(actividad, n.id))
          .length;
    }
    if (actividad.tipo == 'herbario') {
      final niveles = actividad.herbario?.niveles ?? const [];
      return niveles.where((n) => nivelHerbarioHecho(actividad, n.id)).length;
    }
    if (_tiposConNivelesDeJuego.contains(actividad.tipo)) {
      return _nivelesJuego(actividad)
          .where((n) => nivelJuegoHecho(actividad, n))
          .length;
    }
    if (actividad.nivelesLugar.isNotEmpty) {
      final superados = actividad.nivelesLugar
          .where((n) => nivelLugarHecho(actividad, n.id))
          .length;
      if (superados > 0) return superados;
      return actividadHecha(actividad) ? 1 : 0;
    }
    return actividadHecha(actividad) ? 1 : 0;
  }

  int maxNivelesDe(Actividad actividad) {
    if (actividad.ecosistema != null) {
      return actividad.ecosistema!.niveles.length;
    }
    if (actividad.tipo == 'herbario') {
      return actividad.herbario?.niveles.length ?? 1;
    }
    if (_tiposConNivelesDeJuego.contains(actividad.tipo)) {
      final niveles = _nivelesJuego(actividad);
      return niveles.isEmpty ? 1 : niveles.length;
    }
    if (actividad.nivelesLugar.isNotEmpty) {
      return actividad.nivelesLugar.length;
    }
    return 1;
  }

  int totalNivelesSuperados(Iterable<Actividad> actividades) =>
      actividades.fold(0, (suma, a) => suma + nivelesSuperadosDe(a));

  int totalMaxNiveles(Iterable<Actividad> actividades) =>
      actividades.fold(0, (suma, a) => suma + maxNivelesDe(a));

  // --- Economía educativa: Semillas de Sabiduría y Racha de Precisión ---

  static const _claveSemillas = 'economia/semillas';
  static const _claveComboActual = 'economia/combo-actual';
  static const _claveMejorCombo = 'economia/mejor-combo';
  static const _claveSobresSinLegendario = 'economia/sobres-sin-legendario';
  static const _claveTrajeEquipado = 'natu/traje-equipado';
  static const _claveTrajesEquipados = 'natu/trajes-equipados';
  static const _claveRachaDias = 'racha/dias';
  static const _claveUltimaFechaRacha = 'racha/ultima-fecha';

  static const trajesDisponibles = <String>[
    'ninguno',
    'explorador',
    'botanico',
    'doctor',
    'marino',
    'nocturno',
    'guardian',
    'apicultor',
    'polar',
    'aviador',
    'lupas',
    'brujula',
    'herbarioro',
    'maestro_reserva',
    'maestro_invernadero',
    'maestro_cuerpo',
    'racha_fuego',
    'leyenda_natu',
    'birrete_aula',
    'medalla_aula',
  ];

  static const trajesPorLogro = <String>{
    'maestro_reserva',
    'maestro_invernadero',
    'maestro_cuerpo',
    'racha_fuego',
    'leyenda_natu',
    'birrete_aula',
    'medalla_aula',
  };

  /// Juegos de Aula distintos que ha terminado (cualquier versión).
  int get juegosAulaCompletados => {
    for (final h in _hechos)
      if (h.startsWith('aula/')) h.split('/')[1],
  }.length;

  int get semillas => _semillasActuales;

  /// Sobres seguidos abiertos sin que haya tocado un legendario. Alimenta la
  /// garantía de [ConfigSobre.garantiaLegendario].
  int get sobresSinLegendario => _sobresSinLegendario;

  int get comboActual => _comboActual;

  int get mejorCombo => _mejorCombo;

  Future<int> sumarSemillas(int cantidad) => _serializarEconomia(() async {
    if (cantidad <= 0) return 0;
    _semillasActuales += cantidad;
    try {
      await _escribirPrecision();
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.sumarSemillas');
      _semillasActuales -= cantidad;
      return 0;
    }
    notifyListeners();
    return cantidad;
  });

  Future<int> registrarAciertoPrecision({
    required bool aLaPrimera,
    int? comboActual,
  }) async {
    final ganadas = aplicarAciertoPrecision(
      aLaPrimera: aLaPrimera,
      comboActual: comboActual,
    );
    return await guardarPrecision() ? ganadas : 0;
  }

  // --- Logros de Maestría por Zona y Juego Completo ---

  bool zonaDominada(Iterable<Actividad> actividadesZona) {
    final lista = actividadesZona.toList();
    if (lista.isEmpty) return false;
    return totalNivelesSuperados(lista) >= totalMaxNiveles(lista);
  }

  bool logroTrajeCumplido(
    String trajeId,
    Iterable<Actividad> todasActividades,
  ) {
    if (hecho('traje/$trajeId')) return true;
    final lista = todasActividades.toList();
    if (lista.isEmpty) return false;
    return switch (trajeId) {
      'maestro_reserva' => zonaDominada(
        lista.where((a) => a.zona == 'reserva'),
      ),
      'maestro_invernadero' => zonaDominada(
        lista.where((a) => a.zona == 'invernadero'),
      ),
      'maestro_cuerpo' => zonaDominada(lista.where((a) => a.zona == 'cuerpo')),
      'racha_fuego' => rachaDias >= 3 || mejorCombo >= 8,
      'leyenda_natu' => zonaDominada(lista),
      _ => false,
    };
  }

  /// Logros que no dependen del catálogo de juegos.
  bool _logroAula(String trajeId) => switch (trajeId) {
    'birrete_aula' => juegosAulaCompletados >= 3,
    'medalla_aula' => juegosAulaCompletados >= 10,
    _ => false,
  };

  bool _logroCumplido(String trajeId, Iterable<Actividad> todasActividades) {
    if (_logroAula(trajeId)) return true;
    return logroTrajeCumplido(trajeId, todasActividades);
  }

  Future<List<String>> sincronizarLogrosTrajes(
    Iterable<Actividad> todasActividades,
  ) async {
    final nuevos = <String>[];
    for (final id in trajesPorLogro) {
      if (!hecho('traje/$id') && _logroCumplido(id, todasActividades)) {
        await _marcar('traje/$id');
        nuevos.add(id);
      }
    }
    return nuevos;
  }

  // --- Armario Científico de Natu (Multi-ranura compatible) ---

  static String slotDeTraje(String trajeId) => switch (trajeId) {
    'explorador' ||
    'botanico' ||
    'nocturno' ||
    'apicultor' ||
    'polar' ||
    'maestro_reserva' ||
    'maestro_invernadero' ||
    'birrete_aula' => 'cabeza',
    'doctor' || 'marino' || 'aviador' || 'lupas' || 'maestro_cuerpo' => 'ojos',
    'guardian' ||
    'brujula' ||
    'herbarioro' ||
    'racha_fuego' ||
    'leyenda_natu' ||
    'medalla_aula' => 'insignia',
    final id when id.startsWith('disfraz_') => 'disfraz',
    _ => 'ninguno',
  };

  Set<String> get trajesEquipados {
    final lista = _prefs.getStringList(_claveTrajesEquipados);
    if (lista != null && lista.isNotEmpty) {
      final validos = lista
          .where((id) => id != 'ninguno' && trajeDesbloqueado(id))
          .toSet();
      if (validos.isNotEmpty) return validos;
    }
    final individual = _prefs.getString(_claveTrajeEquipado) ?? 'ninguno';
    if (individual != 'ninguno' && trajeDesbloqueado(individual)) {
      return {individual};
    }
    return const <String>{};
  }

  bool trajeEstaEquipado(String trajeId) {
    if (trajeId == 'ninguno') return trajesEquipados.isEmpty;
    return trajesEquipados.contains(trajeId);
  }

  String get trajeEquipado {
    final activos = trajesEquipados;
    if (activos.isEmpty) return 'ninguno';
    if (activos.length == 1) return activos.first;
    return activos.join(',');
  }

  bool trajeDesbloqueado(String trajeId) {
    if (trajeId == 'ninguno') return true;
    // Un disfraz se equipa como `disfraz_<id>` y se guarda como `disfraz/<id>`.
    if (trajeId.startsWith('disfraz_')) {
      return hecho('disfraz/${trajeId.substring('disfraz_'.length)}');
    }
    return hecho('traje/$trajeId');
  }

  Set<String> get trajesDesbloqueados => {
    'ninguno',
    for (final id in trajesDisponibles)
      if (hecho('traje/$id')) id,
  };

  Future<bool> desbloquearTraje(String trajeId, int coste) =>
      _serializarEconomia(() => _desbloquearTraje(trajeId, coste));

  Future<bool> _desbloquearTraje(String trajeId, int coste) async {
    // Antes de gastar un bono pendiente se hace duradero su cierre. Así un
    // reinicio no puede restaurar un saldo anterior a la compra.
    for (final cierre in _cierresPreparados.values.toList()) {
      if (!hecho('expedicion/${cierre.fecha}') &&
          !await _guardarExpedicionSinCola(cierre)) {
        return false;
      }
    }
    if (!trajesDisponibles.contains(trajeId)) return false;
    if (trajeDesbloqueado(trajeId)) {
      return equiparTraje(trajeId);
    }
    if (coste < 0 || semillas < coste) return false;
    _semillasActuales -= coste;
    try {
      await _escribirPrecision();
      await _marcar('traje/$trajeId');
      await _guardarTrajeEnSlot(trajeId, alternarSiYaEsta: false);
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._desbloquearTraje');
      _semillasActuales += coste;
      return false;
    }
    notifyListeners();
    return true;
  }

  /// Si el jugador tiene ese objeto: un accesorio (comprado, de un logro o de
  /// un sobre) o un disfraz.
  bool tieneObjetoNatu(ObjetoNatu objeto) => switch (objeto.tipo) {
    TipoObjetoNatu.accesorio => trajeDesbloqueado(objeto.id),
    TipoObjetoNatu.disfraz => hecho(objeto.clave),
  };

  /// Las [ObjetoNatu.clave] de todo lo que el jugador tiene de Natu.
  Set<String> get clavesObjetosNatu => {
    for (final objeto in objetosNatu)
      if (tieneObjetoNatu(objeto)) objeto.clave,
  };

  /// Abre un sobre: cobra el precio, sortea los objetos, guarda lo que ha
  /// tocado y devuelve las semillas de los repetidos.
  ///
  /// Todo se guarda aquí, en el teléfono, antes de devolver el resultado: la
  /// animación llega después, y aunque se vaya la conexión o se cierre la app
  /// el premio ya es del jugador. Devuelve `null` si no le llegan las semillas
  /// o si no se ha podido guardar, y en ese caso no cambia nada.
  Future<ResultadoSobre?> abrirSobre({
    ConfigSobre config = configSobreNatu,
    Random? azar,
  }) => _serializarEconomia(() => _abrirSobre(config, azar ?? Random.secure()));

  Future<ResultadoSobre?> _abrirSobre(ConfigSobre config, Random azar) async {
    // Igual que al comprar un accesorio: antes de gastar, se hace duradero el
    // cierre de una expedición pendiente para que un reinicio no devuelva un
    // saldo anterior al sobre.
    for (final cierre in _cierresPreparados.values.toList()) {
      if (!hecho('expedicion/${cierre.fecha}') &&
          !await _guardarExpedicionSinCola(cierre)) {
        return null;
      }
    }
    if (config.precio < 0 || _semillasActuales < config.precio) return null;
    final resultado = ResultadoSobre(
      premios: sortearSobre(
        config: config,
        yaTiene: clavesObjetosNatu,
        azar: azar,
        sobresSinLegendario: _sobresSinLegendario,
      ),
      precio: config.precio,
    );
    final claves = [for (final premio in resultado.nuevos) premio.objeto.clave];
    final semillasAntes = _semillasActuales;
    final sobresSinAntes = _sobresSinLegendario;
    // Sin legendarios en los sobres no hay nada que garantizar, y el contador
    // no sube para que no salte de golpe cuando aparezca el primero.
    final hayLegendarios = objetosNatu.any(
      (o) => o.enSobre && o.rareza == RarezaNatu.legendario,
    );
    _sobresSinLegendario = resultado.traeLegendario || !hayLegendarios
        ? 0
        : sobresSinAntes + 1;
    _semillasActuales =
        semillasAntes - config.precio + resultado.semillasDevueltas;
    try {
      // Primero el premio y después el cobro. Si la app se cerrase entre los
      // dos pasos, el jugador se queda con el premio sin pagar, nunca al revés.
      await _marcarVarios(claves);
      await _exigirGuardado(
        _prefs.setInt(_claveSobresSinLegendario, _sobresSinLegendario),
      );
      await _escribirPrecision();
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._abrirSobre');
      _semillasActuales = semillasAntes;
      _sobresSinLegendario = sobresSinAntes;
      _hechos.removeAll(claves);
      try {
        await _prefs.setStringList(_clave, _hechos.toList());
        await _prefs.setInt(_claveSobresSinLegendario, sobresSinAntes);
        await _escribirPrecision();
      } catch (error, pila) {
        registrarError(error, pila, 'Progreso._abrirSobre');
        // Sin más remedio: el siguiente guardado deja todo como está en memoria.
      }
      return null;
    }
    notifyListeners();
    return resultado;
  }

  // Enciclopedia de Natu: cromos extra que no se ganan en ningún juego.
  //
  // Todo se deduce de los hechos guardados, que también se sincronizan:
  // - cada reto diario completado deja `expedicion/<fecha>`;
  // - cada sobre comprado deja `enciclopedia/compra/<lunes de esa semana>`;
  // - cada sobre abierto deja el cromo `ficha/<id>` que ha salido.
  // Los sobres gratis que quedan son los ganados más los comprados menos los
  // cromos sacados, sin contadores aparte que puedan desfasarse.

  /// Retos diarios que hacen falta para ganar un sobre de la enciclopedia.
  static const retosPorSobreEnciclopedia = 3;

  /// Precio en semillas del sobre de la tienda, que se vende uno por semana.
  static const precioSobreEnciclopedia = 30;

  static final _fechaDeReto = RegExp(r'^expedicion/\d{4}-\d{2}-\d{2}$');

  int get retosDiariosCompletados =>
      _hechos.where(_fechaDeReto.hasMatch).length;

  /// Sobres gratis de la enciclopedia por abrir, si quedan cromos que sacar.
  int sobresEnciclopedia(Iterable<String> ids) {
    if (ids.every(fichaDesbloqueada)) return 0;
    final ganados = retosDiariosCompletados ~/ retosPorSobreEnciclopedia;
    final comprados = _hechos
        .where((h) => h.startsWith('enciclopedia/compra/'))
        .length;
    final sacados = ids.where(fichaDesbloqueada).length;
    return max(0, ganados + comprados - sacados);
  }

  /// Retos diarios que faltan para el siguiente sobre gratis.
  int get retosParaSiguienteSobre =>
      retosPorSobreEnciclopedia -
      retosDiariosCompletados % retosPorSobreEnciclopedia;

  static String _semanaDe(DateTime fecha) => formatearFecha(
    DateTime(fecha.year, fecha.month, fecha.day - (fecha.weekday - 1)),
  );

  bool sobreEnciclopediaCompradoEstaSemana([DateTime? fecha]) =>
      hecho('enciclopedia/compra/${_semanaDe(fecha ?? DateTime.now())}');

  /// Abre un sobre de la enciclopedia y devuelve el cromo que ha salido: uno
  /// que el jugador aún no tiene. Con [comprado] se paga en semillas (uno por
  /// semana); si no, gasta un sobre gratis. Devuelve `null` sin cambiar nada
  /// si no se puede abrir o no se ha podido guardar.
  Future<String?> abrirSobreEnciclopedia({
    required List<String> ids,
    bool comprado = false,
    DateTime? fecha,
    Random? azar,
  }) => _serializarEconomia(
    () => _abrirSobreEnciclopedia(
      ids,
      comprado,
      fecha ?? DateTime.now(),
      azar ?? Random.secure(),
    ),
  );

  Future<String?> _abrirSobreEnciclopedia(
    List<String> ids,
    bool comprado,
    DateTime fecha,
    Random azar,
  ) async {
    final faltan = [
      for (final id in ids)
        if (!fichaDesbloqueada(id)) id,
    ];
    if (faltan.isEmpty) return null;
    final compra = 'enciclopedia/compra/${_semanaDe(fecha)}';
    if (comprado) {
      if (hecho(compra)) return null;
      // Como al abrir el sobre de Natu: antes de gastar, el cierre pendiente
      // de un reto diario se hace duradero.
      for (final cierre in _cierresPreparados.values.toList()) {
        if (!hecho('expedicion/${cierre.fecha}') &&
            !await _guardarExpedicionSinCola(cierre)) {
          return null;
        }
      }
      if (_semillasActuales < precioSobreEnciclopedia) return null;
    } else if (sobresEnciclopedia(ids) == 0) {
      return null;
    }
    final elegido = faltan[azar.nextInt(faltan.length)];
    final claves = ['ficha/$elegido', if (comprado) compra];
    final semillasAntes = _semillasActuales;
    if (comprado) _semillasActuales -= precioSobreEnciclopedia;
    try {
      // Primero el cromo y después el cobro, como en el sobre de Natu.
      await _marcarVarios(claves);
      if (comprado) await _escribirPrecision();
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._abrirSobreEnciclopedia');
      _semillasActuales = semillasAntes;
      _hechos.removeAll(claves);
      try {
        await _prefs.setStringList(_clave, _hechos.toList());
        if (comprado) await _escribirPrecision();
      } catch (error, pila) {
        registrarError(error, pila, 'Progreso._abrirSobreEnciclopedia');
        // El siguiente guardado deja todo como está en memoria.
      }
      return null;
    }
    notifyListeners();
    return elegido;
  }

  Future<bool> equiparTraje(String trajeId) async {
    if (!trajeDesbloqueado(trajeId)) return false;
    try {
      final ok = await _guardarTrajeEnSlot(trajeId, alternarSiYaEsta: false);
      if (!ok) return false;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.equiparTraje');
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<bool> alternarTraje(String trajeId) async {
    if (!trajeDesbloqueado(trajeId)) return false;
    try {
      final ok = await _guardarTrajeEnSlot(trajeId, alternarSiYaEsta: true);
      if (!ok) return false;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.alternarTraje');
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<bool> _guardarTrajeEnSlot(
    String trajeId, {
    required bool alternarSiYaEsta,
  }) async {
    if (trajeId == 'ninguno') {
      await _prefs.setStringList(_claveTrajesEquipados, const <String>[]);
      return _prefs.setString(_claveTrajeEquipado, 'ninguno');
    }
    final actuales = trajesEquipados.toList();
    final slotNuevo = slotDeTraje(trajeId);
    if (alternarSiYaEsta && actuales.contains(trajeId)) {
      actuales.remove(trajeId);
    } else {
      // Un disfraz no se combina con nada, y un accesorio quita el disfraz.
      if (slotNuevo == 'disfraz') {
        actuales.clear();
      } else {
        actuales.removeWhere((id) => slotDeTraje(id) == 'disfraz');
      }
      actuales.removeWhere((id) => slotDeTraje(id) == slotNuevo);
      actuales.add(trajeId);
    }
    await _prefs.setStringList(_claveTrajesEquipados, actuales);
    final principal = actuales.isEmpty ? 'ninguno' : actuales.last;
    return _prefs.setString(_claveTrajeEquipado, principal);
  }

  static const _clavePoseEquipada = 'natu/pose-equipada';

  static const posesDisponibles = <String>[
    'hola',
    'feliz',
    'pensando',
    'estudio',
    'pista',
  ];

  bool get tienePosePersonalizada {
    final pose = _prefs.getString(_clavePoseEquipada);
    return pose != null && posesDisponibles.contains(pose);
  }

  String get poseEquipada {
    final pose = _prefs.getString(_clavePoseEquipada);
    if (pose != null && posesDisponibles.contains(pose)) {
      return pose;
    }
    return 'hola';
  }

  Future<bool> equiparPose(String pose) async {
    if (!posesDisponibles.contains(pose)) return false;
    try {
      final ok = await _prefs.setString(_clavePoseEquipada, pose);
      if (!ok) return false;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.equiparPose');
      return false;
    }
    notifyListeners();
    return true;
  }

  // --- Perfil: curso del niño y bienvenida ---

  static const _claveCurso = 'perfil/curso';
  static const _claveBienvenida = 'perfil/bienvenida-vista';

  /// Curso de primaria elegido (1 a 6) o `null` si todavía no lo ha elegido.
  int? get curso {
    final valor = _prefs.getInt(_claveCurso);
    return valor != null && valor >= 1 && valor <= 6 ? valor : null;
  }

  /// Nivel que se recomienda según el curso: 1º-2º fácil, 3º-4º medio y
  /// 5º-6º difícil. Solo es una recomendación: todos los niveles siguen
  /// abiertos.
  String? get nivelRecomendado => nivelParaCurso(curso);

  static String? nivelParaCurso(int? curso) => switch (curso) {
    1 || 2 => 'facil',
    3 || 4 => 'medio',
    5 || 6 => 'dificil',
    _ => null,
  };

  bool get bienvenidaVista => _prefs.getBool(_claveBienvenida) ?? false;

  Future<bool> guardarCurso(int curso) async {
    if (curso < 1 || curso > 6) return false;
    try {
      if (!await _prefs.setInt(_claveCurso, curso)) return false;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.guardarCurso');
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<bool> marcarBienvenidaVista() async {
    try {
      if (!await _prefs.setBool(_claveBienvenida, true)) return false;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso.marcarBienvenidaVista');
      return false;
    }
    notifyListeners();
    return true;
  }

  // --- Racha Diaria y Expedición del Día ---

  static String formatearFecha(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? get ultimaFechaRacha => _prefs.getString(_claveUltimaFechaRacha);

  int rachaActiva([DateTime? referencia]) {
    final guardada = _prefs.getInt(_claveRachaDias) ?? 0;
    if (guardada <= 0) return 0;
    final ultima = ultimaFechaRacha;
    if (ultima == null) return 0;
    final ref = referencia ?? DateTime.now();
    final hoy = formatearFecha(ref);
    final ayer = formatearFecha(DateTime(ref.year, ref.month, ref.day - 1));
    if (ultima == hoy || ultima == ayer) {
      return guardada;
    }
    return 0;
  }

  int get rachaDias => rachaActiva();

  bool expedicionHoyHecha([DateTime? referencia]) {
    final hoy = formatearFecha(referencia ?? DateTime.now());
    if (hecho('expedicion/$hoy')) return true;
    if (_cierresPreparados.containsKey(hoy)) return false;
    final ultima = ultimaFechaRacha;
    if (ultima == null) return false;
    return ultima == hoy;
  }

  String dificultadExpedicionHoy([DateTime? referencia]) {
    final hoy = formatearFecha(referencia ?? DateTime.now());
    return _prefs.getString('expedicion/dificultad/$hoy') ?? 'facil';
  }

  int aciertosExpedicionHoy([DateTime? referencia]) {
    final hoy = formatearFecha(referencia ?? DateTime.now());
    return _prefs.getInt('expedicion/aciertos/$hoy') ?? 3;
  }

  int mejorComboExpedicionHoy([DateTime? referencia]) {
    final hoy = formatearFecha(referencia ?? DateTime.now());
    return _prefs.getInt('expedicion/combo/$hoy') ?? mejorCombo;
  }

  int semillasExpedicionHoy([DateTime? referencia]) {
    final hoy = formatearFecha(referencia ?? DateTime.now());
    return _prefs.getInt('expedicion/semillas/$hoy') ?? 10;
  }

  GuardadoExpedicion prepararExpedicionDiaria({
    DateTime? fecha,
    int semillasRecompensa = 10,
    String? dificultad,
    int? aciertosALaPrimera,
    int? mejorComboSesion,
    int? semillasTotalesSesion,
  }) {
    final ref = fecha ?? DateTime.now();
    final hoy = formatearFecha(ref);
    final previo = _cierresPreparados[hoy];
    if (previo != null) return previo;
    final cierre = _cierresPreparados.putIfAbsent(hoy, () {
      final ayer = formatearFecha(DateTime(ref.year, ref.month, ref.day - 1));
      final ultima = ultimaFechaRacha;
      final previa = _prefs.getInt(_claveRachaDias) ?? 0;
      final yaHecha = expedicionHoyHecha(ref) || (ultima == hoy && previa > 0);
      final premio = yaHecha ? 0 : semillasRecompensa;
      final racha = yaHecha
          ? previa
          : (ultima == ayer && previa > 0 ? previa + 1 : 1);
      _semillasActuales += premio;
      return GuardadoExpedicion._(
        hoy,
        previa,
        racha,
        premio,
        dificultad,
        aciertosALaPrimera,
        mejorComboSesion,
        semillasTotalesSesion,
        _semillasActuales,
        _comboActual,
        _mejorCombo,
      );
    });
    notifyListeners();
    return cierre;
  }

  /// Solo escribe el cierre preparado: reintentar no calcula ni entrega bonos.
  Future<bool> guardarExpedicionDiaria(GuardadoExpedicion cierre) =>
      _serializarEconomia(() => _guardarExpedicionSinCola(cierre));

  Future<bool> _guardarExpedicionSinCola(GuardadoExpedicion cierre) async {
    try {
      // El diario conserva el destino del bono antes de escribir el saldo.
      // Se recupera únicamente el resultado, nunca las respuestas del juego.
      await _exigirGuardado(
        _prefs.setString(_claveCierrePendiente, jsonEncode(cierre.toJson())),
      );
      await _escribirPrecision();
      if (ultimaFechaRacha == null ||
          cierre.fecha.compareTo(ultimaFechaRacha!) >= 0) {
        await _exigirGuardado(_prefs.setInt(_claveRachaDias, cierre.racha));
        await _exigirGuardado(
          _prefs.setString(_claveUltimaFechaRacha, cierre.fecha),
        );
      }
      if (cierre.dificultad != null) {
        await _exigirGuardado(
          _prefs.setString(
            'expedicion/dificultad/${cierre.fecha}',
            cierre.dificultad!,
          ),
        );
      }
      if (cierre.aciertos != null) {
        await _exigirGuardado(
          _prefs.setInt(
            'expedicion/aciertos/${cierre.fecha}',
            cierre.aciertos!,
          ),
        );
      }
      if (cierre.combo != null) {
        await _exigirGuardado(
          _prefs.setInt('expedicion/combo/${cierre.fecha}', cierre.combo!),
        );
      }
      if (cierre.semillasSesion != null) {
        await _exigirGuardado(
          _prefs.setInt(
            'expedicion/semillas/${cierre.fecha}',
            cierre.semillasSesion! + cierre.bono,
          ),
        );
      }
      await _marcar('expedicion/${cierre.fecha}');
      notifyListeners();
      return true;
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._guardarExpedicionSinCola');
      return false;
    }
  }

  Future<int> completarExpedicionDiaria({
    DateTime? fecha,
    int semillasRecompensa = 10,
    String? dificultad,
    int? aciertosALaPrimera,
    int? mejorComboSesion,
    int? semillasTotalesSesion,
  }) async {
    final cierre = prepararExpedicionDiaria(
      fecha: fecha,
      semillasRecompensa: semillasRecompensa,
      dificultad: dificultad,
      aciertosALaPrimera: aciertosALaPrimera,
      mejorComboSesion: mejorComboSesion,
      semillasTotalesSesion: semillasTotalesSesion,
    );
    return await guardarExpedicionDiaria(cierre)
        ? cierre.racha
        : cierre.rachaAnterior;
  }

  static final _claveCromosDePartida = Object();

  /// Reúne las concesiones de esta partida, incluso si la ficha ya existía.
  Future<bool> observarCromosDePartida(
    List<String> ids,
    Set<String> concedidos,
    Set<String> nuevos,
    Future<bool> Function() guardar,
  ) => runZoned(
    guardar,
    zoneValues: {
      _claveCromosDePartida: (
        progreso: this,
        ids: ids,
        concedidos: concedidos,
        nuevos: nuevos,
      ),
    },
  );

  /// Marca varios hechos de una vez: se guardan todos o ninguno.
  Future<void> _marcarVarios(Iterable<String> ids) async {
    final nuevos = ids.where((id) => !_hechos.contains(id)).toList();
    if (nuevos.isEmpty) return;
    _hechos.addAll(nuevos);
    try {
      await _exigirGuardado(_prefs.setStringList(_clave, _hechos.toList()));
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._marcarVarios');
      _hechos.removeAll(nuevos);
      rethrow;
    }
  }

  Future<void> _marcar(String id) async {
    final registro = Zone.current[_claveCromosDePartida];
    final cromos =
        registro
                is ({
                  Progreso progreso,
                  List<String> ids,
                  Set<String> concedidos,
                  Set<String> nuevos,
                }) &&
            identical(registro.progreso, this)
        ? registro
        : null;
    if (cromos != null && id.startsWith('ficha/')) {
      cromos.concedidos.add(id.substring('ficha/'.length));
    }
    if (_hechos.contains(id)) return;
    final pendientes = cromos?.ids
        .where((id) => !fichaDesbloqueada(id))
        .toList();
    _hechos.add(id);
    final nuevos = pendientes?.where(fichaDesbloqueada).toList();
    try {
      final guardado = await _prefs.setStringList(_clave, _hechos.toList());
      if (!guardado) throw StateError('No se ha podido guardar el progreso.');
    } catch (error, pila) {
      registrarError(error, pila, 'Progreso._marcar');
      _hechos.remove(id);
      rethrow;
    }
    if (nuevos != null) cromos!.nuevos.addAll(nuevos);
    notifyListeners();
  }

  String _reto(Actividad actividad, Reto reto) => '${actividad.id}/${reto.id}';
}

/// Datos inmutables de un cierre aceptado, conservados durante sus reintentos.
class GuardadoExpedicion {
  const GuardadoExpedicion._(
    this.fecha,
    this.rachaAnterior,
    this.racha,
    this.bono,
    this.dificultad,
    this.aciertos,
    this.combo,
    this.semillasSesion,
    this.semillasObjetivo,
    this.comboGlobal,
    this.mejorGlobal,
  );
  final String fecha;
  final int rachaAnterior, racha, bono;
  final String? dificultad;
  final int? aciertos, combo, semillasSesion;
  final int semillasObjetivo, comboGlobal, mejorGlobal;

  Map<String, Object?> toJson() => {
    'fecha': fecha,
    'anterior': rachaAnterior,
    'racha': racha,
    'bono': bono,
    'dificultad': dificultad,
    'aciertos': aciertos,
    'combo': combo,
    'sesion': semillasSesion,
    'saldo': semillasObjetivo,
    'comboGlobal': comboGlobal,
    'mejor': mejorGlobal,
  };
  factory GuardadoExpedicion.desdeJson(Map<String, dynamic> json) =>
      GuardadoExpedicion._(
        json['fecha'] as String,
        json['anterior'] as int,
        json['racha'] as int,
        json['bono'] as int,
        json['dificultad'] as String?,
        json['aciertos'] as int?,
        json['combo'] as int?,
        json['sesion'] as int?,
        json['saldo'] as int,
        json['comboGlobal'] as int,
        json['mejor'] as int,
      );
}
