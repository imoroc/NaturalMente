import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/adivinanza.dart';
import 'package:naturalmente/reglas/adivinanza.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/juego_propio.dart';
import 'package:naturalmente/ui/texto.dart';

class AdivinanzaPage extends StatefulWidget {
  const AdivinanzaPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<AdivinanzaPage> createState() => _AdivinanzaPageState();
}

class _AdivinanzaPageState extends State<AdivinanzaPage>
    with FeedbackAcierto<AdivinanzaPage>, JuegoPropio<AdivinanzaPage> {
  PartidaAdivinanza? _partida;
  final Map<String, List<String>> _opciones = {};

  Adivinanza get _adivinanza => widget.actividad.adivinanza!;

  @override
  Actividad get actividad => widget.actividad;

  @override
  List<NivelJuegoPropio> get nivelesJuego => [
    for (final nivel in _adivinanza.niveles)
      NivelJuegoPropio(
        id: nivel.id,
        nombre: nivel.nombre,
        curso: nivel.curso,
        resumen: nivel.resumen,
        curiosidad: nivel.curiosidad,
        muestras: [
          for (final ronda in nivel.rondas.take(2))
            DibujoNuevoJuego(
              id: _adivinanza.animal(ronda.respuesta).dibujo,
              tamano: 38,
            ),
        ],
      ),
  ];

  @override
  String? get nivelActual => _partida?.nivel.id;

  @override
  bool get partidaCompleta => _partida?.completa ?? false;

  @override
  String? get explicacionFinal => _partida?.resultado?.frase;

  @override
  void iniciarPartida(String nivelId) {
    final nivel = _adivinanza.niveles.firstWhere((n) => n.id == nivelId);
    _partida = PartidaAdivinanza(
      adivinanza: _adivinanza,
      nivel: nivel,
      rondas: BarajadorOpciones.ordenPreguntas(
        clave: 'adivina-${nivel.id}',
        preguntas: nivel.rondas,
      ),
    );
    _opciones
      ..clear()
      ..addAll({
        for (final ronda in nivel.rondas)
          if (!nivel.conClave)
            ronda.id: BarajadorOpciones.barajarConRespuesta<String>(
              clave: 'adivina-${ronda.id}',
              opciones: ronda.opciones,
              idDe: (id) => id,
              respuestaCorrecta: ronda.respuesta,
            ),
      });
  }

  @override
  void quitarPartida() => _partida = null;

  void _adivinar(String animalId) {
    final partida = _partida!;
    final estabaCompleta = partida.completa;
    if (estabaCompleta ||
        partida.descartado(animalId) ||
        !iniciarPasoEvaluado()) {
      return;
    }
    setState(() => partida.adivinar(animalId));
    registrarJugada(
      acierto: partida.resultado!.acierto,
      estabaCompleta: estabaCompleta,
      alContinuar: partida.siguiente,
      conservarTablero: false,
    );
  }

  /// Elige una frase de la pareja actual de la clave.
  void _elegirRama(String lado) {
    final partida = _partida!;
    final estabaCompleta = partida.completa;
    if (estabaCompleta ||
        partida.parejaActual == null ||
        !iniciarPasoEvaluado()) {
      return;
    }
    late JugadaClave jugada;
    setState(() => jugada = partida.elegir(lado));
    switch (jugada) {
      case JugadaClave.sigue:
        // Va por buen camino, pero aún no ha llegado al grupo.
        context.sonidoSeleccion();
        terminarIntentoConPista();
      case JugadaClave.grupo || JugadaClave.fallo:
        registrarJugada(
          acierto: jugada == JugadaClave.grupo,
          estabaCompleta: estabaCompleta,
          alContinuar: partida.siguiente,
          conservarTablero: false,
        );
      case JugadaClave.nada:
        terminarIntentoConPista();
    }
  }

  void _otraPista() {
    final partida = _partida!;
    if (pasoBloqueado || !partida.quedanPistas) return;
    context.sonidoToque();
    setState(partida.otraPista);
    usarAyuda();
  }

  @override
  Widget build(BuildContext context) => construirPagina(context);

  @override
  Widget construirJuego(BuildContext context, double ancho) {
    final partida = _partida!;
    final nivel = partida.nivel;
    final ronda = partida.ronda;
    if (nivel.conClave) return _juegoClave(partida);
    // Con seis animales, tres columnas para que todos quepan sin bajar.
    final columnas = ancho >= 560 || (ronda?.opciones.length ?? 0) > 4 ? 3 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          ronda == null
              ? 'Animales adivinados: ${nivel.rondas.length} de ${nivel.rondas.length}'
              : 'Animal ${partida.indiceRonda + 1} de ${nivel.rondas.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('adivinanza-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de ¿Quién soy?'),
          ),
        ),
        const SizedBox(height: 12),
        if (ronda != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFFF0FDF4),
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF4ADE80)),
                width: 2.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.help_rounded,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF15803D),
                      ),
                    ),
                    SizedBox(width: 6),
                    Texto(
                      '¿Quién soy?',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: context.coloresNaturales.contenido(
                          Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < partida.pistasVistas; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: context.coloresNaturales.superficie(
                            const Color(0xFF16A34A),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: context.coloresNaturales.contenido(
                                Colors.white,
                              ),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Texto(
                            ronda.pistas[i],
                            key: Key('pista-${ronda.id}-$i'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: context.coloresNaturales.contenido(
                                Color(0xFF14532D),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  key: const Key('otra-pista'),
                  onPressed: partida.quedanPistas ? _otraPista : null,
                  icon: const Icon(Icons.lightbulb_rounded),
                  label: Texto(
                    'Otra pista (${partida.pistasVistas} de ${ronda.pistas.length})',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: columnas,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: columnas == 3 ? .9 : 1,
            children: [
              for (final id in _opciones[ronda.id] ?? ronda.opciones)
                _OpcionAnimal(
                  animal: _adivinanza.animal(id),
                  acertado: partida.resuelta && id == ronda.respuesta,
                  descartado: partida.descartado(id),
                  fallo:
                      partida.resultado?.acierto == false &&
                      partida.ultimaEleccion == id,
                  onTap: () => _adivinar(id),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: actividad.quien,
            frase: partida.resultado?.frase ?? nivel.intro,
            gesto: partida.resultado?.gesto ?? 'hola',
          ),
        ),
      ],
    );
  }
}

extension on _AdivinanzaPageState {
  Widget _juegoClave(PartidaAdivinanza partida) {
    final nivel = partida.nivel;
    final ronda = partida.ronda;
    final colores = context.coloresNaturales;
    final verde = colores.contenido(const Color(0xFF15803D));
    final pareja = partida.parejaActual;
    String? frase = partida.resultado?.frase;
    if (frase == null && partida.elegidas.isNotEmpty && pareja != null) {
      frase = context
          .traducir('Bien. Sigue con la pareja {0}.')
          .replaceFirst('{0}', pareja.id);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          ronda == null
              ? 'Animales clasificados: ${nivel.rondas.length} de ${nivel.rondas.length}'
              : 'Animal ${partida.indiceRonda + 1} de ${nivel.rondas.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('adivinanza-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de ¿Quién soy?'),
          ),
        ),
        const SizedBox(height: 12),
        if (ronda != null) ...[
          _fichaAnimal(partida, _adivinanza.animal(ronda.respuesta)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.account_tree_rounded, color: verde, size: 20),
              const SizedBox(width: 6),
              Texto(
                'Clave dicotómica',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: verde,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final (hecha, lado) in partida.elegidas)
            _FraseElegida(pareja: hecha, lado: lado),
          if (pareja != null) _parejaActual(partida, pareja),
          if (partida.resuelta)
            _GrupoAlcanzado(nombre: nivel.nombreGrupo(ronda.grupo)),
        ],
        const SizedBox(height: 12),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: actividad.quien,
            frase: frase ?? nivel.intro,
            gesto: partida.resultado?.gesto ?? 'hola',
          ),
        ),
      ],
    );
  }

  Widget _fichaAnimal(PartidaAdivinanza partida, AnimalAdivinanza animal) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFF0FDF4)),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colores.borde(const Color(0xFF4ADE80)),
          width: 2.5,
        ),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: DibujoNuevoJuego(id: animal.dibujo, tamano: 96),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  '¿Qué soy?',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: colores.contenido(const Color(0xFF15803D)),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  animal.nombre,
                  key: const Key('animal-clave'),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: colores.contenido(const Color(0xFF14532D)),
                  ),
                ),
                const SizedBox(height: 2),
                Texto(
                  'Elige en cada pareja la frase que me describe.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _parejaActual(PartidaAdivinanza partida, ParejaClave pareja) {
    final nivel = partida.nivel;
    return Container(
      key: Key('pareja-${pareja.id}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFFFBEB)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFFACC15)),
          width: 2.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            context.traducir('Pareja {0}').replaceFirst('{0}', pareja.id),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          for (final lado in const ['a', 'b']) ...[
            _OpcionRama(
              id: '${pareja.id}$lado',
              claveAccion: Key('rama-$lado'),
              rama: pareja.rama(lado),
              destino: pareja.rama(lado).grupo.isNotEmpty
                  ? nivel.nombreGrupo(pareja.rama(lado).grupo)
                  : context
                        .traducir('Ir a {0}')
                        .replaceFirst('{0}', pareja.rama(lado).siguiente),
              esGrupo: pareja.rama(lado).grupo.isNotEmpty,
              fallo: partida.ladoFallado == lado,
              onTap: () => _elegirRama(lado),
            ),
            if (lado == 'a') const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Una frase de la pareja actual: lo que dice y adónde lleva.
class _OpcionRama extends StatelessWidget {
  const _OpcionRama({
    required this.id,
    required this.claveAccion,
    required this.rama,
    required this.destino,
    required this.esGrupo,
    required this.fallo,
    required this.onTap,
  });

  final String id;
  final Key claveAccion;
  final RamaClave rama;
  final String destino;
  final bool esGrupo;
  final bool fallo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Semantics(
      button: true,
      label: '$id. ${context.traducir(rama.texto)}',
      excludeSemantics: true,
      child: TarjetaJuego(
        claveAccion: claveAccion,
        onTap: onTap,
        borde: colores.borde(
          fallo ? EstilosJuego.fallo : const Color(0xFF86EFAC),
        ),
        fondo: colores.superficie(Colors.white),
        destacada: fallo,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: colores.superficie(const Color(0xFF16A34A)),
                child: Text(
                  id,
                  style: TextStyle(
                    color: colores.contenido(Colors.white),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      rama.texto,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: colores.contenido(const Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colores.superficie(
                              esGrupo
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFF1F5F9),
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Texto(
                            destino,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: colores.contenido(
                                esGrupo
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Una frase ya elegida de la clave, el camino que se lleva hecho.
class _FraseElegida extends StatelessWidget {
  const _FraseElegida({required this.pareja, required this.lado});

  final ParejaClave pareja;
  final String lado;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: colores.contenido(EstilosJuego.acierto),
          ),
          const SizedBox(width: 6),
          Text(
            '${pareja.id}$lado',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Texto(
              pareja.rama(lado).texto,
              style: TextStyle(
                color: colores.contenido(const Color(0xFF334155)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El grupo al que ha llevado la clave.
class _GrupoAlcanzado extends StatelessWidget {
  const _GrupoAlcanzado({required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      key: const Key('grupo-clave'),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFDCFCE7)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colores.borde(EstilosJuego.acierto),
          width: 2.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.verified_rounded,
            color: colores.contenido(const Color(0xFF15803D)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Texto(
              context
                  .traducir('Grupo: {0}')
                  .replaceFirst('{0}', context.traducir(nombre)),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: colores.contenido(const Color(0xFF14532D)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcionAnimal extends StatelessWidget {
  const _OpcionAnimal({
    required this.animal,
    required this.descartado,
    required this.fallo,
    required this.acertado,
    required this.onTap,
  });

  final AnimalAdivinanza animal;
  final bool descartado;
  final bool fallo;
  final bool acertado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: descartado && !fallo ? .4 : 1,
      child: Semantics(
        button: true,
        label: context.traducir(animal.nombre),
        child: TarjetaJuego(
          claveAccion: Key('adivina-${animal.id}'),
          onTap: descartado ? null : onTap,
          borde: context.coloresNaturales.borde(
            fallo ? EstilosJuego.fallo : const Color(0xFF86EFAC),
          ),
          fondo: context.coloresNaturales.superficie(
            descartado ? const Color(0xFFF1F5F9) : Colors.white,
          ),
          destacada: fallo || acertado,
          child: AsentamientoPaso(
            confirmado: acertado,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) => Center(
                        child: DibujoNuevoJuego(
                          id: animal.dibujo,
                          tamano: (c.maxHeight * .95).clamp(40, 120),
                        ),
                      ),
                    ),
                  ),
                  if (acertado) const Icon(Icons.check_circle_rounded),
                  Texto(
                    animal.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
