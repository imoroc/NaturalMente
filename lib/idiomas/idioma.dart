import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data' show Endian;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales de idioma, efectos sonoros, música y vibración.
class Idioma extends ChangeNotifier {
  Idioma(this._preferencias, this.traducciones)
    : _codigo = _preferencias.getString('idioma') == 'en' ? 'en' : 'es',
      _sonido = _preferencias.getBool('sonido') ?? true,
      _musica = _preferencias.getBool('musica') ?? false,
      _vibracion = _preferencias.getBool('vibracion') ?? true,
      _volumenEfectos = (_preferencias.getDouble('volumen/efectos') ?? 1.0)
          .clamp(0.0, 1.0),
      _volumenMusica = (_preferencias.getDouble('volumen/musica') ?? 1.0).clamp(
        0.0,
        1.0,
      ),
      _leerEnVoz = _preferencias.getBool('voz/leer') ?? false {
    _SintetizadorMelodico.volumenEfectos = _volumenEfectos;
    _SintetizadorMelodico.volumenMusica = _volumenMusica;
    if (_musica) {
      _SintetizadorMelodico.sincronizarMusica(true);
    }
  }

  final SharedPreferences _preferencias;
  final Map<String, String> traducciones;
  String _codigo;
  bool _sonido;
  bool _musica;
  bool _vibracion;
  double _volumenEfectos;
  double _volumenMusica;

  String get codigo => _codigo;
  Locale get locale => Locale(_codigo);
  bool get sonido => _sonido;
  bool get musica => _musica;
  bool get vibracion => _vibracion;

  /// Volumen de los efectos y de la música, de 0 (mudo) a 1 (el de siempre).
  double get volumenEfectos => _volumenEfectos;
  double get volumenMusica => _volumenMusica;

  /// Leer en voz alta las preguntas de Aula. Desactivado al principio.
  bool get leerEnVoz => _leerEnVoz;
  bool _leerEnVoz;

  Future<bool> cambiarLeerEnVoz(bool activa) async {
    if (activa == _leerEnVoz) return true;
    if (!await _preferencias.setBool('voz/leer', activa)) return false;
    _leerEnVoz = activa;
    notifyListeners();
    return true;
  }

  static Future<Idioma> abrir() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = await rootBundle.load('content/en.json');
    final textos = jsonDecode(
      utf8.decode(
        datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes),
      ),
    ) as Map<String, dynamic>;
    return Idioma(preferencias, textos.cast<String, String>());
  }

  Future<bool> elegir(String codigo) async {
    if (!const ['es', 'en'].contains(codigo)) return false;
    if (codigo == _codigo) return true;
    if (!await _preferencias.setString('idioma', codigo)) return false;
    _codigo = codigo;
    reproducirToque();
    notifyListeners();
    return true;
  }

  Future<bool> cambiarSonido(bool activo) async {
    if (activo == _sonido) return true;
    if (!await _preferencias.setBool('sonido', activo)) return false;
    _sonido = activo;
    if (_sonido) {
      reproducirAcierto();
    }
    notifyListeners();
    return true;
  }

  Future<bool> cambiarMusica(bool activa) async {
    if (activa == _musica) return true;
    if (!await _preferencias.setBool('musica', activa)) return false;
    _musica = activa;
    _SintetizadorMelodico.sincronizarMusica(_musica);
    if (_sonido) {
      reproducirToque();
    }
    notifyListeners();
    return true;
  }

  Future<bool> cambiarVolumenEfectos(double volumen) async {
    final nuevo = volumen.clamp(0.0, 1.0);
    if (nuevo == _volumenEfectos) return true;
    if (!await _preferencias.setDouble('volumen/efectos', nuevo)) return false;
    _volumenEfectos = nuevo;
    _SintetizadorMelodico.volumenEfectos = nuevo;
    if (_sonido) reproducirToque();
    notifyListeners();
    return true;
  }

  /// Mientras se arrastra el deslizador: la música cambia al momento sin
  /// guardar todavía.
  void previsualizarVolumenMusica(double volumen) =>
      _SintetizadorMelodico.ajustarVolumenMusica(volumen.clamp(0.0, 1.0));

  Future<bool> cambiarVolumenMusica(double volumen) async {
    final nuevo = volumen.clamp(0.0, 1.0);
    if (!await _preferencias.setDouble('volumen/musica', nuevo)) return false;
    _volumenMusica = nuevo;
    _SintetizadorMelodico.ajustarVolumenMusica(nuevo);
    notifyListeners();
    return true;
  }

  Future<bool> cambiarVibracion(bool activa) async {
    if (activa == _vibracion) return true;
    if (!await _preferencias.setBool('vibracion', activa)) return false;
    _vibracion = activa;
    if (_vibracion) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if (_sonido) {
      reproducirToque();
    }
    notifyListeners();
    return true;
  }

  int _secuenciaSonido = 0;
  bool _toqueEnCola = false;

  void reproducirToque() {
    if (_toqueEnCola) return;
    _toqueEnCola = true;
    final turno = _secuenciaSonido;
    Future.microtask(() {
      _toqueEnCola = false;
      if (_secuenciaSonido != turno) return;
      if (_sonido) {
        _SintetizadorMelodico.reproducir(_EfectoSonoro.toque);
      }
      if (_vibracion) {
        HapticFeedback.selectionClick();
      }
    });
  }

  void reproducirSeleccion() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.seleccion);
    }
    if (_vibracion) {
      HapticFeedback.selectionClick();
    }
  }

  void reproducirPaso([int paso = 1]) {
    _secuenciaSonido++;
    final indice = paso.clamp(1, 6);
    final efecto = switch (indice) {
      1 => _EfectoSonoro.paso1,
      2 => _EfectoSonoro.paso2,
      3 => _EfectoSonoro.paso3,
      4 => _EfectoSonoro.paso4,
      5 => _EfectoSonoro.paso5,
      _ => _EfectoSonoro.paso6,
    };
    if (_sonido) {
      _SintetizadorMelodico.reproducir(efecto);
    }
    if (_vibracion) {
      HapticFeedback.lightImpact();
    }
  }

  void reproducirQuitar() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.quitar);
    }
    if (_vibracion) {
      HapticFeedback.selectionClick();
    }
  }

  void reproducirDescubrimiento() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.descubrimiento);
    }
    if (_vibracion) {
      HapticFeedback.mediumImpact();
    }
  }

  void reproducirRasgado() {
    _secuenciaSonido++;
    if (_sonido) _SintetizadorMelodico.reproducir(_EfectoSonoro.rasgado);
    if (_vibracion) HapticFeedback.selectionClick();
  }

  void reproducirCromo(AcabadoCromo acabado) {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(switch (acabado) {
        AcabadoCromo.comun => _EfectoSonoro.comun,
        AcabadoCromo.especial => _EfectoSonoro.especial,
        AcabadoCromo.epica => _EfectoSonoro.epica,
        AcabadoCromo.legendaria => _EfectoSonoro.legendaria,
      });
    }
    if (_vibracion) HapticFeedback.mediumImpact();
  }

  void reproducirAcierto() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.acierto);
    }
    if (_vibracion) {
      _VibracionAcierto.reproducir();
    }
  }

  /// Carga todos los efectos sin reproducirlos, para que el primero no se
  /// retrase respecto a lo que ve el niño.
  Future<void> prepararEfectos() => _SintetizadorMelodico.prepararEfectos();

  /// Descarta el clic que el toque actual dejó pendiente. Lo llama
  /// `FeedbackAcierto` al empezar un acierto: el «ding» llega un fotograma
  /// después y el clic, si sonara, se pisaría con él.
  void cancelarToquePendiente() => _secuenciaSonido++;

  void reproducirPista() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.pista);
    }
    if (_vibracion) {
      HapticFeedback.lightImpact();
    }
  }

  void reproducirCelebracion() {
    _secuenciaSonido++;
    if (_sonido) {
      _SintetizadorMelodico.reproducir(_EfectoSonoro.celebracion);
    }
    if (_vibracion) {
      _VibracionAcierto.reproducir(finalDeNivel: true);
    }
  }

  String traducir(String texto) {
    if (_codigo == 'es' || texto.isEmpty) return texto;
    return _traducir(texto);
  }

  String _traducir(String texto) {
    final exacta = traducciones[texto];
    if (exacta != null) return exacta;
    final sinMayusculas = _minusculas[texto.toLowerCase()];
    if (sinMayusculas != null) {
      return texto == texto.toUpperCase()
          ? sinMayusculas.toUpperCase()
          : texto == texto.toLowerCase()
          ? sinMayusculas.toLowerCase()
          : sinMayusculas;
    }
    for (final plantilla in _plantillas) {
      final coincidencia = plantilla.$1.firstMatch(texto);
      if (coincidencia != null) {
        return plantilla.$2.replaceAllMapped(RegExp(r'\{(\d+)\}'), (m) {
          return _traducir(coincidencia.group(int.parse(m[1]!) + 1)!);
        });
      }
    }
    // Una respuesta y su pista siguen siendo dos textos del catálogo.
    for (final entrada in traducciones.entries) {
      if (texto.startsWith('${entrada.key} ') && entrada.key.endsWith('.')) {
        return '${entrada.value} ${_traducir(texto.substring(entrada.key.length + 1))}';
      }
    }
    final numerada = RegExp(r'^(\d+)\. (.+)$').firstMatch(texto);
    if (numerada != null) {
      return '${numerada[1]}. ${_traducir(numerada[2]!)}';
    }
    // Conserva la puntuación cuando la frase base tiene traducción.
    final puntuacion = RegExp(r'[.!?;:]+$').firstMatch(texto);
    if (puntuacion != null && puntuacion.start > 0) {
      final base = texto.substring(0, puntuacion.start);
      final traducida = _traducir(base);
      if (traducida != base) {
        return '$traducida${puntuacion.group(0)}';
      }
    }
    // Composiciones de etiquetas y listas.
    for (final separador in [' · ', ' • ', '\n', ', ']) {
      if (texto.contains(separador)) {
        final partes = texto.split(separador);
        final traducidas = partes.map(_traducir).toList();
        if (List.generate(
          partes.length,
          (i) => partes[i] != traducidas[i],
        ).any((cambio) => cambio)) {
          return traducidas.join(separador);
        }
      }
    }
    return texto;
  }

  late final Map<String, String> _minusculas = {
    for (final entrada in traducciones.entries)
      entrada.key.toLowerCase(): entrada.value,
  };

  // Las frases más concretas se prueban antes que sus prefijos con parámetros.
  late final List<MapEntry<String, String>> _entradasPlantilla =
      traducciones.entries
          .where((e) => e.key.contains(RegExp(r'\{\d+\}')))
          .toList()
        ..sort(
          (a, b) => b.key
              .replaceAll(RegExp(r'\{\d+\}'), '')
              .length
              .compareTo(a.key.replaceAll(RegExp(r'\{\d+\}'), '').length),
        );

  late final List<(RegExp, String)> _plantillas = [
    for (final entrada in _entradasPlantilla)
      if (entrada.key.contains(RegExp(r'\{\d+\}')))
        (
          RegExp(
            '^${entrada.key.split(RegExp(r'\{\d+\}')).map(RegExp.escape).join('(.*?)')}\$',
          ),
          entrada.value,
        ),
  ];
}

class IdiomaScope extends InheritedNotifier<Idioma> {
  const IdiomaScope({required Idioma idioma, required super.child, super.key})
    : super(notifier: idioma);

  static Idioma? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IdiomaScope>()?.notifier;
}

extension TraduccionContext on BuildContext {
  String traducir(String texto) =>
      IdiomaScope.of(this)?.traducir(texto) ?? texto;
  String tr(String texto) => traducir(texto);

  void sonidoToque() => IdiomaScope.of(this)?.reproducirToque();
  void sonidoSeleccion() => IdiomaScope.of(this)?.reproducirSeleccion();
  void sonidoPaso([int paso = 1]) => IdiomaScope.of(this)?.reproducirPaso(paso);
  void sonidoQuitar() => IdiomaScope.of(this)?.reproducirQuitar();
  void sonidoDescubrimiento() =>
      IdiomaScope.of(this)?.reproducirDescubrimiento();
  void sonidoRasgado() => IdiomaScope.of(this)?.reproducirRasgado();
  void sonidoCromo(AcabadoCromo acabado) =>
      IdiomaScope.of(this)?.reproducirCromo(acabado);
  void sonidoAcierto() => IdiomaScope.of(this)?.reproducirAcierto();
  void sonidoPista() => IdiomaScope.of(this)?.reproducirPista();
  void sonidoCelebracion() => IdiomaScope.of(this)?.reproducirCelebracion();
}

/// Pulso propio en Android; confirmación del sistema en las demás plataformas.
abstract final class _VibracionAcierto {
  static const _canal = MethodChannel('naturalmente/haptica');

  static Future<void> reproducir({bool finalDeNivel = false}) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final reproducida = await _canal.invokeMethod<bool>('acierto', {
          'finalDeNivel': finalDeNivel,
        });
        if (reproducida == true) return;
      } on MissingPluginException {
        // Permite ejecutar la app con un motor que aún no incluya el canal.
      } on PlatformException {
        // Conserva el feedback estándar si el dispositivo rechaza el patrón.
      }
    }
    if (finalDeNivel) {
      await HapticFeedback.successNotification();
    } else {
      await HapticFeedback.mediumImpact();
    }
  }
}

enum _EfectoSonoro {
  toque,
  seleccion,
  paso1,
  paso2,
  paso3,
  paso4,
  paso5,
  paso6,
  quitar,
  descubrimiento,
  acierto,
  pista,
  celebracion,
  rasgado,
  comun,
  especial,
  epica,
  legendaria,
}

class _NotaMelodica {
  const _NotaMelodica({
    required this.frecuencia,
    required this.inicioSeg,
    required this.duracionSeg,
    required this.volumen,
    required this.decaimiento,
  });

  final double frecuencia;
  final double inicioSeg;
  final double duracionSeg;
  final double volumen;
  final double decaimiento;
}

/// Reproduce los archivos de tool/sonidos.py con respaldo local en PCM.
class _SintetizadorMelodico {
  static const MethodChannel _canal = MethodChannel('naturalmente/audio');
  static double volumenEfectos = 1.0;
  static double volumenMusica = 1.0;

  static void ajustarVolumenMusica(double volumen) {
    volumenMusica = volumen;
    _canal
        .invokeMethod<void>('volumenMusica', <String, Object>{
          'volumen': volumen,
        })
        .catchError((_) {});
  }

  static const int _frecuenciaMuestreo = 44100;
  static final Map<_EfectoSonoro, Uint8List> _cache = {};
  static final Map<String, (Uint8List, String)?> _cacheArchivos = {};
  static Uint8List? _cacheMusica;
  static Future<void>? _preparacion;

  static Future<void> prepararEfectos() => _preparacion ??= () async {
    for (final efecto in _EfectoSonoro.values) {
      final archivo = await _cargarArchivoPersonalizado(
        _candidatosEfecto(efecto),
      );
      if (archivo == null) {
        _cache.putIfAbsent(efecto, () => _generarEfecto(efecto));
        continue;
      }
      await _canal
          .invokeMethod<void>('precargarArchivo', <String, Object>{
            'id': efecto.name,
            'bytes': archivo.$1,
            'ext': archivo.$2,
          })
          .catchError((_) {});
    }
  }();

  /// Cuánto pesa cada efecto. Al empezar, un efecto corta los de menos peso
  /// que sigan sonando y a sí mismo: el acierto corta el clic, la fanfarria
  /// corta el acierto, y dos clics seguidos no se apilan.
  static int _peso(_EfectoSonoro efecto) => switch (efecto) {
    _EfectoSonoro.toque => 0,
    _EfectoSonoro.seleccion ||
    _EfectoSonoro.quitar ||
    _EfectoSonoro.paso1 ||
    _EfectoSonoro.paso2 ||
    _EfectoSonoro.paso3 ||
    _EfectoSonoro.paso4 ||
    _EfectoSonoro.paso5 ||
    _EfectoSonoro.paso6 => 1,
    _EfectoSonoro.pista || _EfectoSonoro.descubrimiento => 2,
    _EfectoSonoro.acierto => 3,
    _EfectoSonoro.celebracion => 4,
    _EfectoSonoro.rasgado ||
    _EfectoSonoro.comun ||
    _EfectoSonoro.especial ||
    _EfectoSonoro.epica ||
    _EfectoSonoro.legendaria => 5,
  };

  static List<String> _efectosQueCorta(_EfectoSonoro efecto) {
    // Solo puede sonar un premio a la vez, también al pasar muy deprisa.
    final deSobre = _peso(efecto) == _peso(_EfectoSonoro.rasgado);
    return [
      for (final otro in _EfectoSonoro.values)
        if (deSobre || otro == efecto || _peso(otro) < _peso(efecto)) otro.name,
    ];
  }

  static List<String> _candidatosEfecto(_EfectoSonoro efecto) =>
      switch (efecto) {
        _EfectoSonoro.paso1 ||
        _EfectoSonoro.paso2 ||
        _EfectoSonoro.paso3 ||
        _EfectoSonoro.paso4 ||
        _EfectoSonoro.paso5 ||
        _EfectoSonoro.paso6 => [efecto.name, 'paso'],
        _ => [efecto.name],
      };

  static Future<(Uint8List, String)?> _cargarArchivoPersonalizado(
    List<String> nombres,
  ) async {
    final clave = nombres.first;
    if (_cacheArchivos.containsKey(clave)) {
      return _cacheArchivos[clave];
    }
    for (final nombre in nombres) {
      for (final ext in const ['mp3', 'wav', 'ogg']) {
        try {
          final data = await rootBundle.load('assets/sonidos/$nombre.$ext');
          if (data.lengthInBytes > 0) {
            final bytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
            final resultado = (bytes, ext);
            _cacheArchivos[clave] = resultado;
            return resultado;
          }
        } catch (_) {}
      }
    }
    _cacheArchivos[clave] = null;
    return null;
  }

  static void reproducir(_EfectoSonoro efecto) {
    _reproducirAsync(efecto);
  }

  static Future<void> _reproducirAsync(_EfectoSonoro efecto) async {
    final personalizado = await _cargarArchivoPersonalizado(
      _candidatosEfecto(efecto),
    );
    if (personalizado != null) {
      _canal.invokeMethod<void>('reproducirArchivo', <String, Object>{
        'id': efecto.name,
        'bytes': personalizado.$1,
        'ext': personalizado.$2,
        'volumen': volumenEfectos,
        'cortar': _efectosQueCorta(efecto),
      }).ignore();
      return;
    }
    final pcm = _cache.putIfAbsent(efecto, () => _generarEfecto(efecto));
    _canal.invokeMethod<void>('reproducirPcm', <String, Object>{
      'id': efecto.name,
      'pcm': pcm,
      'sampleRate': _frecuenciaMuestreo,
      'volumen': volumenEfectos,
      'cortar': _efectosQueCorta(efecto),
    }).ignore();
  }

  static void sincronizarMusica(bool activa) {
    if (!activa) {
      _canal.invokeMethod<void>('detenerMusicaPcm').catchError((_) {});
      return;
    }
    _iniciarMusicaAsync();
  }

  static Future<void> _iniciarMusicaAsync() async {
    final personalizado = await _cargarArchivoPersonalizado(const ['musica']);
    if (personalizado != null) {
      _canal.invokeMethod<void>('iniciarMusicaArchivo', <String, Object>{
        'bytes': personalizado.$1,
        'ext': personalizado.$2,
        'volumen': volumenMusica,
      }).ignore();
      return;
    }
    final pcm = _cacheMusica ??= _generarBucleAmbiental();
    _canal.invokeMethod<void>('iniciarMusicaPcm', <String, Object>{
      'pcm': pcm,
      'sampleRate': _frecuenciaMuestreo,
      'volumen': volumenMusica,
    }).ignore();
  }

  // Versión ligera de los motivos originales si falta un archivo del paquete.
  static Uint8List _generarEfecto(_EfectoSonoro efecto) {
    final notas = switch (efecto) {
      _EfectoSonoro.toque => const [62],
      _EfectoSonoro.seleccion => const [69, 76],
      _EfectoSonoro.quitar => const [54],
      _EfectoSonoro.paso1 => const [57],
      _EfectoSonoro.paso2 => const [62],
      _EfectoSonoro.paso3 => const [66],
      _EfectoSonoro.paso4 => const [69],
      _EfectoSonoro.paso5 => const [71],
      _EfectoSonoro.paso6 => const [76],
      _EfectoSonoro.pista => const [71, 66],
      _EfectoSonoro.descubrimiento => const [64, 69, 78],
      _EfectoSonoro.acierto => const [74, 78, 81],
      _EfectoSonoro.celebracion => const [57, 69, 64, 66, 71, 69, 74, 62],
      _EfectoSonoro.rasgado => const [67, 55],
      _EfectoSonoro.comun => const [69, 76],
      _EfectoSonoro.especial => const [69, 76, 78],
      _EfectoSonoro.epica => const [69, 76, 78, 83, 81],
      _EfectoSonoro.legendaria => const [69, 76, 78, 83, 81, 86, 74],
    };
    final corto = _peso(efecto) <= 1;
    return _sintetizarNotas([
      for (var i = 0; i < notas.length; i++)
        _NotaMelodica(
          frecuencia: 440 * math.pow(2, (notas[i] - 69) / 12).toDouble(),
          inicioSeg: i * (corto ? .025 : .095),
          duracionSeg: corto ? .16 : .48,
          volumen: corto ? .20 : .28,
          decaimiento: corto ? 28 : 10,
        ),
    ]);
  }

  /// Genera un bucle pentatónico tranquilo de 8 segundos estilo cuaderno de naturaleza.
  static Uint8List _generarBucleAmbiental() {
    const paso = 0.5;
    const secuencia = <double>[
      261.63, // Do4
      329.63, // Mi4
      392.00, // Sol4
      440.00, // La4
      523.25, // Do5
      392.00, // Sol4
      329.63, // Mi4
      392.00, // Sol4
      293.66, // Re4
      392.00, // Sol4
      440.00, // La4
      587.33, // Re5
      523.25, // Do5
      440.00, // La4
      392.00, // Sol4
      329.63, // Mi4
    ];
    final notas = <_NotaMelodica>[
      for (var i = 0; i < secuencia.length; i++)
        _NotaMelodica(
          frecuencia: secuencia[i],
          inicioSeg: i * paso,
          duracionSeg: 0.48,
          volumen: 0.11,
          decaimiento: 5.5,
        ),
      const _NotaMelodica(
        frecuencia: 130.81, // Do3
        inicioSeg: 0.0,
        duracionSeg: 1.9,
        volumen: 0.07,
        decaimiento: 1.8,
      ),
      const _NotaMelodica(
        frecuencia: 196.00, // Sol3
        inicioSeg: 2.0,
        duracionSeg: 1.9,
        volumen: 0.07,
        decaimiento: 1.8,
      ),
      const _NotaMelodica(
        frecuencia: 146.83, // Re3
        inicioSeg: 4.0,
        duracionSeg: 1.9,
        volumen: 0.07,
        decaimiento: 1.8,
      ),
      const _NotaMelodica(
        frecuencia: 164.81, // Mi3
        inicioSeg: 6.0,
        duracionSeg: 1.9,
        volumen: 0.07,
        decaimiento: 1.8,
      ),
    ];
    return _sintetizarNotas(notas);
  }

  static Uint8List _sintetizarNotas(List<_NotaMelodica> notas) {
    var duracionTotal = 0.0;
    for (final nota in notas) {
      final fin = nota.inicioSeg + nota.duracionSeg;
      if (fin > duracionTotal) duracionTotal = fin;
    }
    final totalMuestras = (duracionTotal * _frecuenciaMuestreo).ceil();
    final bytes = ByteData(totalMuestras * 2);

    for (var i = 0; i < totalMuestras; i++) {
      final t = i / _frecuenciaMuestreo;
      var muestra = 0.0;
      for (final nota in notas) {
        final dt = t - nota.inicioSeg;
        if (dt < 0 || dt > nota.duracionSeg) continue;
        final ataque = (dt / .0035).clamp(0.0, 1.0);
        final caida = math.exp(-dt * nota.decaimiento);
        final cierre = ((nota.duracionSeg - dt) / 0.010).clamp(0.0, 1.0);
        final envolvente = ataque * caida * cierre;

        final fase = 2 * math.pi * nota.frecuencia * dt;
        final madera = .42 * math.sin(3.92 * fase) * math.exp(-23 * dt);
        muestra += nota.volumen * envolvente * (math.sin(fase) + madera);
      }
      final saturada = muestra / (1.0 + 0.22 * muestra.abs());
      final valorPcm = (saturada.clamp(-1.0, 1.0) * 32767).round();
      bytes.setInt16(i * 2, valorPcm, Endian.little);
    }
    return bytes.buffer.asUint8List();
  }
}
