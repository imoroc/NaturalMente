import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/armario_natu/armario_pestanas.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

part 'expedicion_diaria_retos.dart';
part 'expedicion_diaria_armario.dart';
part 'expedicion_diaria_bancos.dart';
part 'expedicion_diaria_botones.dart';

/// Formatos de reto que se mezclan en el reto diario.
/// «adivinanza» y «completa» se contestan como un test, pero se presentan
/// distinto (pistas que describen sin nombrar, o una frase con un hueco).
enum FormatoRetoDiario {
  test,
  verdaderoFalso,
  intruso,
  ordenar,
  adivinanza,
  completa,
}

class PreguntaExpedicion {
  const PreguntaExpedicion({
    required this.id,
    required this.zonaNombre,
    required this.fichaIlustracion,
    required this.pregunta,
    required this.opciones,
    required this.explicacion,
    this.indiceCorrecto = 0,
    this.tipo = FormatoRetoDiario.test,
    this.secuencia = const [],
    this.sorpresa = false,
  });

  final String id;
  final String zonaNombre;
  final String fichaIlustracion;
  final String pregunta;

  /// En «ordenar», el banco las escribe ya en el orden correcto.
  final List<String> opciones;
  final int indiceCorrecto;
  final String explicacion;
  final FormatoRetoDiario tipo;

  /// Solo en «ordenar»: índices de [opciones] en el orden correcto.
  final List<int> secuencia;

  /// La última pregunta del día da semillas dobles si se acierta a la primera.
  final bool sorpresa;

  List<int> get ordenCorrecto => secuencia.isEmpty
      ? List<int>.generate(opciones.length, (i) => i)
      : secuencia;
}

/// Tema que rota cada día de la semana. El domingo se mezclan los tres mundos.
class TemaDelDia {
  const TemaDelDia({
    required this.zona,
    required this.titulo,
    required this.descripcion,
    required this.color,
    required this.fondo,
    required this.icono,
  });

  /// Zona del banco que protagoniza el día; `null` es mezcla.
  final String? zona;
  final String titulo;
  final String descripcion;
  final Color color;
  final Color fondo;
  final IconData icono;

  static const animales = TemaDelDia(
    zona: 'Reserva de Animales',
    titulo: 'Reserva de Animales',
    descripcion: 'Hoy la mayoría de retos son de animales.',
    color: Color(0xFFC2410C),
    fondo: Color(0xFFFFF7ED),
    icono: Icons.pets_rounded,
  );
  static const plantas = TemaDelDia(
    zona: 'Invernadero Botánico',
    titulo: 'Invernadero Botánico',
    descripcion: 'Hoy la mayoría de retos son de plantas.',
    color: Color(0xFF15803D),
    fondo: Color(0xFFF0FDF4),
    icono: Icons.local_florist_rounded,
  );
  static const cuerpo = TemaDelDia(
    zona: 'Nuestro Cuerpo',
    titulo: 'Nuestro Cuerpo',
    descripcion: 'Hoy la mayoría de retos son del cuerpo humano.',
    color: Color(0xFFBE123C),
    fondo: Color(0xFFFFF1F2),
    icono: Icons.favorite_rounded,
  );
  static const mezcla = TemaDelDia(
    zona: null,
    titulo: 'Mezcla de todo',
    descripcion: 'Hoy hay retos de todos los mundos.',
    color: Color(0xFF6D28D9),
    fondo: Color(0xFFF5F3FF),
    icono: Icons.auto_awesome_rounded,
  );

  static TemaDelDia deFecha(DateTime fecha) => switch (fecha.weekday) {
    DateTime.monday || DateTime.thursday => animales,
    DateTime.tuesday || DateTime.friday => plantas,
    DateTime.wednesday || DateTime.saturday => cuerpo,
    _ => mezcla,
  };

  static TemaDelDia deZona(String zona) => switch (zona) {
    'Reserva de Animales' => animales,
    'Invernadero Botánico' => plantas,
    'Nuestro Cuerpo' => cuerpo,
    _ => mezcla,
  };
}

class ExpedicionDiariaPage extends StatefulWidget {
  const ExpedicionDiariaPage({
    this.catalogo,
    this.progreso,
    this.fechaReferencia,
    super.key,
  });

  final Catalogo? catalogo;
  final Progreso? progreso;
  final DateTime? fechaReferencia;

  /// Pasos de cada reto diario. El último es la pregunta sorpresa.
  static const pasosPorDia = 5;

  static List<PreguntaExpedicion> bancoDe(String dificultad) =>
      switch (dificultad) {
        'medio' => const [..._bancoMedio, ..._retosMedio, ..._masMedio],
        'dificil' => const [..._bancoDificil, ..._retosDificil, ..._masDificil],
        _ => const [..._bancoFacil, ..._retosFacil, ..._masFacil],
      };

  /// Día desde el que se reparten las preguntas. Cambiarlo cambia las
  /// misiones de todos los días, así que no se toca.
  static final inicioReparto = DateTime.utc(2026, 1, 5);

  static int _numeroDia(DateTime fecha) => DateTime.utc(
    fecha.year,
    fecha.month,
    fecha.day,
  ).difference(inicioReparto).inDays;

  static int _semillaDificultad(String dificultad) => switch (dificultad) {
    'medio' => 1,
    'dificil' => 2,
    _ => 0,
  };

  /// Mundo de cada paso: el tema pone tres pasos de su mundo y uno de cada
  /// uno de los otros. El domingo hay de todos y el mundo que pone tres
  /// cambia cada semana.
  static List<String> _planDelDia(
    int dia,
    TemaDelDia tema,
    List<String> zonas,
    int semilla,
  ) {
    final azar = Random(dia * 31 + semilla * 7 + 3);
    if (tema.zona != null && zonas.contains(tema.zona)) {
      final otras = zonas.where((z) => z != tema.zona).toList()..shuffle(azar);
      return [tema.zona!, otras.first, tema.zona!, otras.last, tema.zona!];
    }
    final principal = zonas[(dia ~/ 7) % zonas.length];
    final otras = zonas.where((z) => z != principal).toList()..shuffle(azar);
    return [principal, otras.first, principal, otras.last, principal];
  }

  /// Misma misión para la misma fecha y nivel: se puede reabrir y comprobar.
  /// Cada mundo recorre todas sus preguntas, en un orden barajado, antes de
  /// repetir ninguna; al acabar la vuelta empieza otra con otro orden. Para
  /// saber por dónde va, se repasan los días desde [inicioReparto]. Cada día
  /// tiene al menos tres formatos y las opciones salen barajadas.
  static List<PreguntaExpedicion> generarMisionDelDia([
    DateTime? fecha,
    String dificultad = 'facil',
  ]) {
    final banco = bancoDe(dificultad);
    final ref = fecha ?? DateTime.now();
    final semilla = _semillaDificultad(dificultad);
    final zonas = <String>{for (final p in banco) p.zonaNombre}.toList();
    final porZona = {
      for (final zona in zonas)
        zona: [
          for (final p in banco)
            if (p.zonaNombre == zona) p,
        ],
    };
    final vueltas = {for (final zona in zonas) zona: 0};
    final pendientes = <String, List<PreguntaExpedicion>>{
      for (final zona in zonas) zona: [],
    };
    final salidas = <String, List<PreguntaExpedicion>>{
      for (final zona in zonas) zona: [],
    };

    // Ordena una vuelta nueva. Dentro de cada formato se mantiene el orden
    // en que salieron en la vuelta anterior, para que ninguna vuelva
    // enseguida. Después se intercalan los formatos de modo que tres
    // seguidas del mismo mundo sean siempre de formatos distintos.
    List<PreguntaExpedicion> nuevaVuelta(String zona) {
      final z = zonas.indexOf(zona);
      final vuelta = vueltas[zona]!;
      vueltas[zona] = vuelta + 1;
      final azar = Random(vuelta * 1009 + z * 101 + semilla * 13 + 1);
      final anterior = salidas[zona]!;
      salidas[zona] = [];
      final grupos = <FormatoRetoDiario, List<PreguntaExpedicion>>{};
      for (final tipo in FormatoRetoDiario.values) {
        final mismos = [
          for (final p in porZona[zona]!)
            if (p.tipo == tipo) p,
        ];
        if (mismos.isEmpty) continue;
        if (anterior.length == porZona[zona]!.length) {
          grupos[tipo] = mismos
            ..sort(
              (a, b) => anterior.indexOf(a).compareTo(anterior.indexOf(b)),
            );
        } else {
          grupos[tipo] = mismos..shuffle(azar);
        }
      }
      final orden = <PreguntaExpedicion>[];
      while (grupos.isNotEmpty) {
        final recientes = {
          for (final p in orden.skip(max(0, orden.length - 2))) p.tipo,
        };
        final tipos = grupos.keys.toList()..shuffle(azar);
        final posibles = tipos.where((t) => !recientes.contains(t)).toList();
        final candidatos = posibles.isEmpty ? tipos : posibles;
        final tipo = candidatos.reduce(
          (a, b) => grupos[b]!.length > grupos[a]!.length ? b : a,
        );
        orden.add(grupos[tipo]!.removeAt(0));
        if (grupos[tipo]!.isEmpty) grupos.remove(tipo);
      }
      return orden;
    }

    final hoy = _numeroDia(ref);
    final desde = min(hoy, 0);
    var mision = <PreguntaExpedicion>[];
    for (var dia = desde; dia <= hoy; dia++) {
      final fechaDia = inicioReparto.add(Duration(days: dia));
      final plan = _planDelDia(
        dia,
        TemaDelDia.deFecha(fechaDia),
        zonas,
        semilla,
      );
      final usadas = <String>{};
      final elegidas = <PreguntaExpedicion>[];
      for (final zona in plan) {
        var cola = pendientes[zona]!;
        if (cola.every((p) => usadas.contains(p.id))) {
          cola = pendientes[zona] = [...cola, ...nuevaVuelta(zona)];
        }
        final elegida = cola.firstWhere((p) => !usadas.contains(p.id));
        cola.remove(elegida);
        salidas[zona]!.add(elegida);
        usadas.add(elegida.id);
        elegidas.add(elegida);
      }
      // Casi nunca, al cambiar de vuelta, el día se queda con menos de tres
      // formatos: entonces una pregunta de un formato repetido se cambia por
      // una de las siguientes de su mundo que sea de un formato nuevo.
      for (var i = plan.length - 1; i >= 0; i--) {
        final tipos = [for (final p in elegidas) p.tipo];
        if (tipos.toSet().length >= 3) break;
        final quitada = elegidas[i];
        if (tipos.where((t) => t == quitada.tipo).length < 2) continue;
        final cola = pendientes[plan[i]]!;
        final cambio = cola
            .take(6)
            .where((p) => !usadas.contains(p.id) && !tipos.contains(p.tipo))
            .firstOrNull;
        if (cambio == null) continue;
        cola
          ..remove(cambio)
          ..insert(0, quitada);
        salidas[plan[i]]!
          ..remove(quitada)
          ..add(cambio);
        usadas.add(cambio.id);
        elegidas[i] = cambio;
      }
      if (dia == hoy) mision = elegidas;
    }
    final semillaDia = ref.year * 372 + ref.month * 31 + ref.day;
    final azar = Random(semillaDia * 7 + semilla);
    return [
      for (var paso = 0; paso < mision.length; paso++)
        _barajar(mision[paso], azar, sorpresa: paso == mision.length - 1),
    ];
  }

  static PreguntaExpedicion _barajar(
    PreguntaExpedicion p,
    Random azar, {
    required bool sorpresa,
  }) {
    final orden = List<int>.generate(p.opciones.length, (i) => i);
    // «Verdadero» va siempre primero; el resto se baraja cada día.
    if (p.tipo != FormatoRetoDiario.verdaderoFalso) {
      orden.shuffle(azar);
      if (p.tipo == FormatoRetoDiario.ordenar && orden.length > 1) {
        var intentos = 0;
        while (intentos++ < 10 &&
            [for (var i = 0; i < orden.length; i++) orden[i] == i]
                .every((enSuSitio) => enSuSitio)) {
          orden.shuffle(azar);
        }
      }
    }
    return PreguntaExpedicion(
      id: p.id,
      zonaNombre: p.zonaNombre,
      fichaIlustracion: p.fichaIlustracion,
      pregunta: p.pregunta,
      opciones: [for (final i in orden) p.opciones[i]],
      indiceCorrecto: orden.indexOf(p.indiceCorrecto),
      explicacion: p.explicacion,
      tipo: p.tipo,
      secuencia: p.tipo == FormatoRetoDiario.ordenar
          ? [
              for (var paso = 0; paso < orden.length; paso++)
                orden.indexOf(paso),
            ]
          : const [],
      sorpresa: sorpresa,
    );
  }

  @override
  State<ExpedicionDiariaPage> createState() => _ExpedicionDiariaPageState();
}

class _ExpedicionDiariaPageState extends State<ExpedicionDiariaPage>
    with FeedbackAcierto<ExpedicionDiariaPage> {
  String _dificultad = 'facil';
  late List<PreguntaExpedicion> _mision;
  bool _enSelectorDificultad = true;
  bool _inicializado = false;
  int _pasoActual = 0;
  int? _opcionElegida;
  bool _pasoResuelto = false;
  bool _falloEnPasoActual = false;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _aciertosALaPrimera = 0;
  int _semillasSesion = 0;
  bool _completada = false;
  bool _completadaAlAbrir = false;

  /// Explicación del paso anterior, que se sigue viendo al pasar solo al
  /// siguiente.
  String? _explicacionAnterior;

  /// Tarjetas ya colocadas en un paso de «ordenar», por índice de opción.
  final List<int> _ordenHecho = [];
  int _bonoSorpresa = 0;

  Progreso get _progreso => widget.progreso ?? Alcance.of(context).progreso;

  TemaDelDia get _tema =>
      TemaDelDia.deFecha(widget.fechaReferencia ?? DateTime.now());

  @override
  void initState() {
    super.initState();
    _mision = ExpedicionDiariaPage.generarMisionDelDia(
      widget.fechaReferencia,
      _dificultad,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inicializado) {
      _inicializado = true;
      _comboActual = _progreso.comboActual;
      _mejorComboSesion = _comboActual;
      final pendiente = _progreso.cierreExpedicionPendiente(
        widget.fechaReferencia,
      );
      if (pendiente != null) {
        _dificultad = pendiente.dificultad ?? 'facil';
        _mision = ExpedicionDiariaPage.generarMisionDelDia(
          widget.fechaReferencia,
          _dificultad,
        );
        _pasoActual = _mision.length - 1;
        _pasoResuelto = true;
        _completada = true;
        _enSelectorDificultad = false;
        _aciertosALaPrimera = pendiente.aciertos ?? 0;
        _mejorComboSesion = pendiente.combo ?? 0;
        _semillasSesion = (pendiente.semillasSesion ?? 0) + pendiente.bono;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          registrarGuardadoFinal(
            () => _progreso.guardarExpedicionDiaria(pendiente),
          );
          mostrarCierrePendiente();
        });
        return;
      }
      final hechaHoy = _progreso.expedicionHoyHecha(widget.fechaReferencia);
      if (hechaHoy) {
        _completadaAlAbrir = true;
        // Si ya completó el reto diario hoy, bloqueamos volver a jugarlo hasta mañana
        // y mostramos directamente el resumen de desafío diario completado.
        _dificultad = _progreso.dificultadExpedicionHoy(widget.fechaReferencia);
        _mision = ExpedicionDiariaPage.generarMisionDelDia(
          widget.fechaReferencia,
          _dificultad,
        );
        _aciertosALaPrimera = _progreso.aciertosExpedicionHoy(
          widget.fechaReferencia,
        );
        _mejorComboSesion = _progreso.mejorComboExpedicionHoy(
          widget.fechaReferencia,
        );
        _semillasSesion = _progreso.semillasExpedicionHoy(
          widget.fechaReferencia,
        );
        _enSelectorDificultad = false;
        _completada = true;
      } else {
        _enSelectorDificultad = true;
        _completada = false;
      }
    }
  }

  void _iniciarConDificultad(String dificultadElegida) {
    ocultarAcierto();
    if (_progreso.expedicionHoyHecha(widget.fechaReferencia)) return;
    setState(() {
      _dificultad = dificultadElegida;
      _mision = ExpedicionDiariaPage.generarMisionDelDia(
        widget.fechaReferencia,
        _dificultad,
      );
      _enSelectorDificultad = false;
      _pasoActual = 0;
      _opcionElegida = null;
      _pasoResuelto = false;
      _falloEnPasoActual = false;
      _comboActual = _progreso.comboActual;
      _mejorComboSesion = _comboActual;
      _aciertosALaPrimera = 0;
      _semillasSesion = 0;
      _bonoSorpresa = 0;
      _ordenHecho.clear();
      _explicacionAnterior = null;
      _completada = false;
    });
  }

  void _volverAlSelectorDificultad() {
    ocultarAcierto();
    // Solo se puede cambiar de dificultad si aún NO se ha completado hoy
    if (_completada || _progreso.expedicionHoyHecha(widget.fechaReferencia)) {
      return;
    }
    setState(() {
      _enSelectorDificultad = true;
      _pasoActual = 0;
      _opcionElegida = null;
      _pasoResuelto = false;
      _falloEnPasoActual = false;
      _ordenHecho.clear();
      _explicacionAnterior = null;
    });
  }

  int get _premioBaseDificultad => switch (_dificultad) {
    'dificil' => 12,
    'medio' => 10,
    _ => 8,
  };

  Future<void> _elegirOpcion(int indice) async {
    if (_pasoResuelto || _completada) return;
    final pregunta = _mision[_pasoActual];
    if (pregunta.tipo == FormatoRetoDiario.ordenar) {
      await _colocarEnOrden(indice);
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    if (indice != pregunta.indiceCorrecto) {
      _registrarFallo(indice);
      return;
    }
    setState(() => _opcionElegida = indice);
    await _registrarAcierto();
  }

  /// Colocar una tarjeta en su sitio no es aún un acierto evaluado: el paso
  /// solo se comprueba al completar el orden o al tocar una fuera de turno.
  Future<void> _colocarEnOrden(int indice) async {
    if (pasoBloqueado || _ordenHecho.contains(indice)) return;
    final orden = _mision[_pasoActual].ordenCorrecto;
    final esperado = orden[_ordenHecho.length];
    if (indice == esperado && _ordenHecho.length + 1 < orden.length) {
      setState(() {
        _ordenHecho.add(indice);
        _opcionElegida = null;
      });
      return;
    }
    if (!iniciarPasoEvaluado()) return;
    if (indice != esperado) {
      _registrarFallo(indice);
      return;
    }
    setState(() {
      _ordenHecho.add(indice);
      _opcionElegida = indice;
    });
    await _registrarAcierto();
  }

  void _registrarFallo(int indice) {
    guardarPrecisionPaso(acierto: false, progreso: _progreso);
    setState(() {
      _opcionElegida = indice;
      _falloEnPasoActual = true;
      _comboActual = 0;
    });
    terminarIntentoConPista();
    context.sonidoPista();
  }

  Future<void> _registrarAcierto() async {
    final pregunta = _mision[_pasoActual];
    final aLaPrimera = !_falloEnPasoActual;
    final nuevoCombo = aLaPrimera ? _progreso.comboActual + 1 : 1;
    final ganadas = guardarPrecisionPaso(
      acierto: true,
      aLaPrimera: aLaPrimera,
      comboActual: nuevoCombo,
      progreso: _progreso,
    );
    setState(() {
      _pasoResuelto = true;
      _comboActual = _progreso.comboActual;
      if (_comboActual > _mejorComboSesion) _mejorComboSesion = _comboActual;
      if (aLaPrimera) _aciertosALaPrimera++;
      _semillasSesion += ganadas;
      if (pregunta.sorpresa && aLaPrimera) {
        _bonoSorpresa = _premioBaseDificultad;
      }
    });
    if (_pasoActual + 1 < _mision.length) {
      // Al acertar se pasa sola a la siguiente; lo aprendido se queda a la
      // vista encima de la pregunta nueva hasta contestarla.
      confirmarPaso(alContinuar: _siguientePaso);
      return;
    }
    final cierre = _progreso.prepararExpedicionDiaria(
      fecha: widget.fechaReferencia,
      semillasRecompensa: _premioBaseDificultad + _bonoSorpresa,
      dificultad: _dificultad,
      aciertosALaPrimera: _aciertosALaPrimera,
      mejorComboSesion: _mejorComboSesion,
      semillasTotalesSesion: _semillasSesion,
    );
    setState(() {
      _semillasSesion += cierre.bono;
      _completada = true;
      _enSelectorDificultad = false;
    });
    mostrarAcierto(finalDeNivel: true);
    await registrarGuardadoFinal(
      () => _progreso.guardarExpedicionDiaria(cierre),
    );
  }

  void _siguientePaso() {
    _explicacionAnterior = _mision[_pasoActual].explicacion;
    _pasoActual++;
    _opcionElegida = null;
    _pasoResuelto = false;
    _falloEnPasoActual = false;
    _ordenHecho.clear();
  }

  @override
  DatosFinJuego? construirFinJuego() {
    if (!_completada && !(_pasoResuelto && _pasoActual + 1 == _mision.length)) {
      return null;
    }
    return DatosFinJuego(
      titulo: '¡Desafío diario completado!',
      actividad: 'Reto diario',
      nivel: '',
      resumen: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CelebracionRachaDiariaDuolingo(
            rachaDias: _progreso.rachaActiva(widget.fechaReferencia),
          ),
          const SizedBox(height: 12),
          ResumenPrecisionFinal(
            aciertosALaPrimera: _aciertosALaPrimera,
            totalPasos: _mision.length,
            mejorComboSesion: _mejorComboSesion,
            semillasGanadas: _semillasSesion,
          ),
          if (_bonoSorpresa > 0) ...[
            const SizedBox(height: 10),
            _AvisoSorpresa(
              key: const Key('sorpresa-acertada'),
              texto: '¡Sorpresa acertada! Semillas extra:',
              semillas: _bonoSorpresa,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            context.tr(_mision.last.explicacion),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      textoVolver: 'Volver al mapa',
      onVolver: () => Navigator.of(context).pop(),
      textoExtra: 'Armario de Natu',
      onExtra: () => mostrarArmarioNatu(context, _progreso),
    );
  }

  @override
  Widget construirPantalla(BuildContext context) {
    return Scaffold(
      backgroundColor: context.coloresNaturales.superficie(
        const Color(0xFFFDFBF5),
      ),
      appBar: AppBar(
        backgroundColor: context.coloresNaturales.superficie(
          const Color(0xFFFFF3D6),
        ),
        foregroundColor: context.coloresNaturales.contenido(
          const Color(0xFF7C2D12),
        ),
        elevation: 0,
        title: Row(
          children: [
            const IconoLlamaRacha(tamano: 22, intensa: true),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.tr('Reto diario'),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: [
          if (!_enSelectorDificultad && !_completada)
            TextButton.icon(
              key: const Key('cambiar-dificultad-reto'),
              onPressed: _volverAlSelectorDificultad,
              icon: Icon(
                Icons.tune_rounded,
                size: 16,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF9A3412),
                ),
              ),
              label: Text(
                context.tr('Nivel'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF9A3412),
                  ),
                ),
              ),
            ),
          InsigniaPrecisionAppBar(
            comboActual: presentarCombo(_comboActual),
            discreta: true,
            semillasSesion: _semillasSesion,
          ),
        ],
      ),
      body: construirContenidoPaso(
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: _completadaAlAbrir
                  ? _construirPantallaFinal(context)
                  : (_enSelectorDificultad
                        ? _construirPantallaSeleccionDificultad(context)
                        : _construirReto(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirPantallaSeleccionDificultad(BuildContext context) {
    final rachaDias = _progreso.rachaActiva(widget.fechaReferencia);
    const opciones = [
      (
        'facil',
        'Fácil · 1.º y 2.º Primaria',
        'Preguntas directas de observación sobre animales, plantas y sentidos.',
        8,
        Color(0xFF16A34A),
        Color(0xFFECFDF5),
      ),
      (
        'medio',
        'Medio · 3.º y 4.º Primaria',
        'Adaptaciones al hábitat, ciclos de las plantas y aparatos del cuerpo.',
        10,
        Color(0xFFD97706),
        Color(0xFFFFFBEB),
      ),
      (
        'dificil',
        'Difícil · 5.º y 6.º Primaria',
        'Cadenas tróficas, fotosíntesis, células y función de relación.',
        12,
        Color(0xFFDC2626),
        Color(0xFFFEF2F2),
      ),
    ];
    // El curso elegido al empezar marca el nivel; los demás siguen abiertos.
    final idRecomendado = _progreso.nivelRecomendado;
    final recomendado = idRecomendado == null
        ? null
        : (
            idRecomendado,
            switch (idRecomendado) {
              'dificil' => 'Difícil',
              'medio' => 'Medio',
              _ => 'Fácil',
            },
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CelebracionRachaDiariaDuolingo(
            rachaDias: rachaDias,
            completadoHoy: false,
          ),
          const SizedBox(height: 16),
          _TarjetaTemaDelDia(tema: _tema),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
                width: 2.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const DibujoMascota(tamano: 60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('Elige la dificultad del reto de hoy'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: context.coloresNaturales.contenido(
                                const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr(
                              'El reto diario se juega una vez al día. Si te equivocas de nivel antes de terminarlo, podrás volver atrás para cambiarlo.',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: context.coloresNaturales.contenido(
                                const Color(0xFF475569),
                              ),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (recomendado != null) ...[
                  FilledButton.icon(
                    key: const Key('empezar-reto-recomendado'),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.coloresNaturales.superficie(
                        const Color(0xFF7C3AED),
                      ),
                      foregroundColor: context.coloresNaturales.contenido(
                        Colors.white,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () => _iniciarConDificultad(recomendado.$1),
                    icon: const Icon(Icons.play_arrow_rounded, size: 26),
                    label: Text(
                      '${context.tr('Empezar con mi nivel')} · '
                      '${context.tr(recomendado.$2)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr('O elige otro nivel:'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final (id, titulo, desc, premio, color, fondo)
                    in opciones) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: context.coloresNaturales.superficie(fondo),
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        key: Key('dificultad-reto-$id'),
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _iniciarConDificultad(id),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: context.coloresNaturales.borde(color),
                              width: 2.4,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr(titulo),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: context.coloresNaturales
                                            .contenido(color),
                                      ),
                                    ),
                                    EtiquetaRecomendado(nivelId: id),
                                    const SizedBox(height: 3),
                                    Text(
                                      context.tr(desc),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: context.coloresNaturales
                                            .contenido(const Color(0xFF334155)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context.coloresNaturales.superficie(
                                    Colors.white,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: context.coloresNaturales.borde(
                                      color,
                                    ),
                                    width: 1.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const IconoSemilla(tamano: 15),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$premio',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: context.coloresNaturales
                                            .contenido(color),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirReto(BuildContext context) {
    final pregunta = _mision[_pasoActual];
    final progresoFraccion =
        (_pasoActual + (_pasoResuelto ? 1 : 0)) / _mision.length;
    final etiquetaDif = switch (_dificultad) {
      'dificil' => 'Difícil · 5.º-6.º',
      'medio' => 'Medio · 3.º-4.º',
      _ => 'Fácil · 1.º-2.º',
    };

    return SingleChildScrollView(
      key: _completada ? const Key('expedicion-completada') : null,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFFED7AA)),
                width: 2.2,
              ),
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      key: const Key('progreso-expedicion-diaria'),
                      '${context.tr('Reto')} ${_pasoActual + 1} / ${_mision.length}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: context.coloresNaturales.contenido(
                          const Color(0xFF9A3412),
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: _volverAlSelectorDificultad,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.coloresNaturales.superficie(
                            const Color(0xFFFFF7ED),
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: context.coloresNaturales.borde(
                              const Color(0xFFFB923C),
                            ),
                          ),
                        ),
                        child: Text(
                          '${context.tr(etiquetaDif)} ↺',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: context.coloresNaturales.contenido(
                              const Color(0xFF9A3412),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _ChipTema(tema: TemaDelDia.deZona(pregunta.zonaNombre)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progresoFraccion),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (context, valor, _) => ProgresoPaso(
                      child: LinearProgressIndicator(
                        value: valor,
                        minHeight: 12,
                        backgroundColor: context.coloresNaturales.superficie(
                          const Color(0xFFF1F5F9),
                        ),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF22C55E),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_explicacionAnterior != null && !_pasoResuelto) ...[
            const SizedBox(height: 10),
            Container(
              key: const Key('explicacion-anterior'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFF0FDF4),
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFBBF7D0),
                  ),
                  width: 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 18,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text:
                                '${context.tr('Lo último que has descubierto')}: ',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          TextSpan(text: context.tr(_explicacionAnterior!)),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: context.coloresNaturales.contenido(
                          const Color(0xFF166534),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(Colors.white),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.coloresNaturales.sombra(
                    const Color(0xFFD0C9B8),
                  ),
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _EtiquetaTipoReto(tipo: pregunta.tipo),
                    if (pregunta.sorpresa)
                      const _EtiquetaSorpresa(key: Key('pregunta-sorpresa')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    DibujoMascota(
                      gesto: _pasoResuelto
                          ? (_comboActual >= 2 ? 'racha' : 'feliz')
                          : (_falloEnPasoActual ? 'pista' : 'hola'),
                      tamano: 60,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr(pregunta.pregunta),
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF1E293B),
                          ),
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: context.coloresNaturales.superficie(
                      const Color(0xFFF8FAFC),
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: context.coloresNaturales.borde(
                        const Color(0xFFE2E8F0),
                      ),
                      width: 2,
                    ),
                  ),
                  child: IlustracionFicha(
                    id: pregunta.fichaIlustracion,
                    alto: 84,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _construirOpciones(context, pregunta),
          if (_falloEnPasoActual && !_pasoResuelto)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFFFFBEB),
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFF59E0B),
                  ),
                  width: 2,
                ),
              ),
              child: Text(
                context.tr(switch (pregunta.tipo) {
                  FormatoRetoDiario.ordenar =>
                    '¡Casi! Esa no va ahora. Piensa qué pasa antes.',
                  FormatoRetoDiario.adivinanza => '¡Casi! Vuelve a leer la adivinanza y prueba con otra opción.',
                  FormatoRetoDiario.completa => '¡Casi! Lee la frase entera con esa palabra y prueba con otra.',
                  _ => '¡Casi! Fíjate bien en la ilustración y prueba con otra opción.',
                }),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF92400E),
                  ),
                ),
              ),
            ),
          if (_pasoResuelto) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFECFDF5),
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFF10B981),
                  ),
                  width: 2.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr(pregunta.explicacion),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF065F46),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirOpciones(BuildContext context, PreguntaExpedicion pregunta) {
    Widget boton(int i, {IconData? icono, bool centrado = false}) {
      final colocada = _ordenHecho.indexOf(i);
      final esOrdenar = pregunta.tipo == FormatoRetoDiario.ordenar;
      return _BotonOpcionExpedicion(
        key: Key('opcion-expedicion-$i'),
        texto: context.tr(pregunta.opciones[i]),
        seleccionada: _opcionElegida == i,
        esCorrecta: esOrdenar ? colocada >= 0 : i == pregunta.indiceCorrecto,
        mostrarResultado: esOrdenar
            ? colocada >= 0 || (_opcionElegida == i && _falloEnPasoActual)
            : _pasoResuelto || (_opcionElegida == i && _falloEnPasoActual),
        numeroOrden: esOrdenar && colocada >= 0 ? colocada + 1 : null,
        iconoBase: icono,
        centrado: centrado,
        alPulsar: () => _elegirOpcion(i),
      );
    }

    switch (pregunta.tipo) {
      case FormatoRetoDiario.verdaderoFalso:
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              for (var i = 0; i < pregunta.opciones.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: boton(
                    i,
                    icono: i == 0
                        ? Icons.thumb_up_alt_rounded
                        : Icons.thumb_down_alt_rounded,
                    centrado: true,
                  ),
                ),
              ],
            ],
          ),
        );
      case FormatoRetoDiario.intruso:
        return Column(
          children: [
            for (var fila = 0; fila < pregunta.opciones.length; fila += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (
                        var i = fila;
                        i < fila + 2 && i < pregunta.opciones.length;
                        i++
                      ) ...[
                        if (i > fila) const SizedBox(width: 10),
                        Expanded(child: boton(i, icono: Icons.search_rounded)),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      case FormatoRetoDiario.ordenar:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                context.tr(
                  'Toca las tarjetas en orden, de la primera a la última.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF475569),
                  ),
                ),
              ),
            ),
            for (var i = 0; i < pregunta.opciones.length; i++) ...[
              boton(i, icono: Icons.touch_app_rounded),
              const SizedBox(height: 10),
            ],
          ],
        );
      case FormatoRetoDiario.test ||
          FormatoRetoDiario.adivinanza ||
          FormatoRetoDiario.completa:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < pregunta.opciones.length; i++) ...[
              boton(i),
              const SizedBox(height: 10),
            ],
          ],
        );
    }
  }

  Widget _construirPantallaFinal(BuildContext context) {
    final rachaDias = _progreso.rachaActiva(widget.fechaReferencia);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Container(
        key: const Key('expedicion-completada'),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(Colors.white),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFF59E0B)),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0x33F59E0B)),
              offset: const Offset(0, 6),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CelebracionRachaDiariaDuolingo(rachaDias: rachaDias),
            const SizedBox(height: 14),
            const DibujoMascota(gesto: 'racha', tamano: 84),
            const SizedBox(height: 10),
            Text(
              context.tr('¡Desafío diario completado!'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF1B4332),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(
                'Ya has superado la expedición de hoy. ¡Vuelve mañana para desbloquear un nuevo reto diario y seguir aumentando tu racha!',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF475569),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ResumenPrecisionFinal(
              aciertosALaPrimera: _aciertosALaPrimera,
              totalPasos: _mision.length,
              mejorComboSesion: _mejorComboSesion,
              semillasGanadas: _semillasSesion,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.coloresNaturales.contenido(
                        const Color(0xFF1B5E20),
                      ),
                      side: BorderSide(
                        color: context.coloresNaturales.borde(
                          const Color(0xFF1B5E20),
                        ),
                        width: 2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => mostrarArmarioNatu(context, _progreso),
                    icon: const Icon(Icons.checkroom_rounded),
                    label: Text(
                      context.tr('Armario de Natu'),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.coloresNaturales.superficie(
                        const Color(0xFF1B5E20),
                      ),
                      foregroundColor: context.coloresNaturales.contenido(
                        Colors.white,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.map_rounded),
                    label: Text(
                      context.tr('Volver al mapa'),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
