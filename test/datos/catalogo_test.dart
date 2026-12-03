import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalogo catalogo;

  setUpAll(() {
    catalogo = Catalogo.desdeTexto(File('content/catalog.json').readAsStringSync());
  });

  test('todos los cromos tienen su propio arte incluido en la app', () async {
    final camello = catalogo.fichas.firstWhere(
      (ficha) => ficha.id == 'camello',
    );
    expect(camello.acabado, AcabadoCromo.comun);
    final legendarias = catalogo.fichas.where(
      (ficha) => ficha.acabado == AcabadoCromo.legendaria,
    );
    expect(
      legendarias.map((ficha) => ficha.id),
      containsAll(['pulpo', 'fotosintesis', 'intestinos']),
    );
    expect({
      for (final acabado in AcabadoCromo.values)
        acabado: catalogo.fichas.where((ficha) => ficha.acabado == acabado).length,
    }, {
      AcabadoCromo.comun: 49,
      AcabadoCromo.especial: 27,
      AcabadoCromo.epica: 15,
      AcabadoCromo.legendaria: 6,
    });
    final recursos = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets()
        .toSet();
    for (final ficha in catalogo.fichas) {
      expect(ficha.arteCromo, isTrue, reason: ficha.id);
      expect(hayCromoWebp(ficha.id), isTrue, reason: ficha.id);
      final ruta = 'assets/cromos/${ficha.id}.webp';
      expect(recursos.contains(ruta), isTrue, reason: ruta);
      expect(ficha.resumenCromo, hasLength(inInclusiveRange(1, 2)));
    }
    final pulpo = catalogo.fichas.firstWhere((ficha) => ficha.id == 'pulpo');
    expect(pulpo.resumenCromo.map((dato) => (dato.etiqueta, dato.valor)), [
      (EtiquetaDatoCromo.grupo, 'Molusco'),
      (EtiquetaDatoCromo.habitat, 'Mar'),
    ]);
  });

  test('cada actividad tiene tipo, curso y frases', () {
    expect(catalogo.actividades, isNotEmpty);
    for (final actividad in catalogo.actividades) {
      expect(actividad.tipo, isNotEmpty);
      expect(actividad.curso, isNotEmpty);
      expect(actividad.tieneFrases, isTrue);
    }
  });

  test('un animal nuevo del catálogo se resuelve sin una pantalla nueva', () {
    const reto = Reto(
      id: 'lince',
      nombre: 'El lince',
      pregunta: '¿Dónde vive?',
      respuesta: 'bosque',
      pista: 'Entre árboles.',
      frases: {
        'bosque': 'Sí, el bosque.',
        'desierto': 'Aquí no hay sombra.',
      },
    );
    final mal = resolverLugar(reto: reto, eleccion: 'desierto', intento: 2);
    expect(mal.acierto, isFalse);
    expect(mal.frase, contains('Entre árboles'));
    expect(mal.frase.toLowerCase(), isNot(contains('error')));
  });

  test('el camello en el polo habla de frío y a la segunda da la pista', () {
    final hogar = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    final camello = hogar.retos.first;
    final primera = resolverLugar(reto: camello, eleccion: 'polo', intento: 1);
    final segunda = resolverLugar(reto: camello, eleccion: 'polo', intento: 2);
    expect(primera.frase, contains('frío'));
    expect(primera.frase, isNot(contains('poca agua')));
    expect(primera.gesto, 'pensando');
    expect(segunda.frase, contains('poca agua'));
    expect(segunda.gesto, 'pista');
    expect(primera.acierto, isFalse);
  });

  test('la judía progresa día a día por varios caminos (tierra, algodón, arena y oscuridad)', () {
    final juego = catalogo.actividades.firstWhere((a) => a.id == 'germinacion');
    expect(
      resolverControles(actividad: juego, valores: {'agua': 'mucha', 'luz': 'justa', 'suelo': 'huerto'}).estado,
      'ahogada',
    );
    expect(
      resolverControles(actividad: juego, valores: {'agua': 'justa', 'luz': 'poca', 'suelo': 'huerto'}).estado,
      'palida',
    );
    final brote = resolverControles(
      actividad: juego,
      valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'huerto'},
    );
    expect(brote.acierto, isTrue);
    expect(brote.estado, 'brote');

    final broteAlgodon = resolverControles(
      actividad: juego,
      valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'algodon'},
    );
    expect(broteAlgodon.acierto, isTrue);
    expect(broteAlgodon.estado, 'broteAlgodon');

    final facil = juego.nivelesLugar[0];
    final medio = juego.nivelesLugar[1];
    final dificil = juego.nivelesLugar[2];
    expect(facil.controles.length, 3);
    expect(medio.controles.length, 3);
    expect(dificil.controles.length, 4);
    expect(dificil.controles.last.id, 'temperatura');

    // En arena: en Día 1 saca la raíz (pasa a etapa 2), pero en Día 3 se queda en etapa 2 (sedienta)
    final arenaDia1 = resolverPasoGerminacion(
      actividad: juego,
      nivel: medio,
      etapaActual: 1,
      valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'arena'},
    );
    expect(arenaDia1.avanzaEtapa, isTrue);
    expect(arenaDia1.etapaAlcanzada, 2);

    final arenaDia3 = resolverPasoGerminacion(
      actividad: juego,
      nivel: medio,
      etapaActual: 2,
      valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'arena'},
    );
    expect(arenaDia3.avanzaEtapa, isFalse);
    expect(arenaDia3.etapaAlcanzada, 2);
    expect(arenaDia3.estado, 'sedienta');

    // En algodón húmedo con sol: avanza Día 1 -> Día 3 -> Día 5 -> Día 7 (broteAlgodon)
    final algodonDia7 = resolverPasoGerminacion(
      actividad: juego,
      nivel: facil,
      etapaActual: 3,
      valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'algodon'},
    );
    expect(algodonDia7.etapaAlcanzada, 4);
    expect(algodonDia7.experimentoCompletado, isTrue);
    expect(algodonDia7.estado, 'broteAlgodon');

    expect(
      resolverControles(
        actividad: juego,
        nivel: dificil,
        valores: {'agua': 'justa', 'luz': 'justa', 'suelo': 'huerto'},
      ).estado,
      'falta',
    );
    expect(
      resolverControles(
        actividad: juego,
        nivel: dificil,
        valores: {
          'agua': 'justa',
          'luz': 'justa',
          'suelo': 'huerto',
          'temperatura': 'fria',
        },
      ).estado,
      'helada',
    );
    expect(
      resolverControles(
        actividad: juego,
        nivel: dificil,
        valores: {
          'agua': 'justa',
          'luz': 'excesiva',
          'suelo': 'huerto',
          'temperatura': 'templada',
        },
      ).estado,
      'achicharrada',
    );
    expect(
      resolverControles(
        actividad: juego,
        nivel: dificil,
        valores: {
          'agua': 'justa',
          'luz': 'justa',
          'suelo': 'huerto',
          'temperatura': 'templada',
        },
      ).acierto,
      isTrue,
    );
  });

  test('la vida no suelta el orden si faltan pasos', () {
    final vida = catalogo.actividades.firstWhere((a) => a.id == 'vida');
    final aMedias = resolverOrden(actividad: vida, orden: const ['nace']);
    expect(aMedias.acierto, isFalse);
    expect(aMedias.frase, contains('cuatro pasos'));
    expect(aMedias.frase, isNot(contains('crece')));
    final bien = resolverOrden(
      actividad: vida,
      orden: const ['celulas', 'utero', 'nace', 'cuidados'],
    );
    expect(bien.acierto, isTrue);
  });

  test('Natu guía todas las actividades y todas tienen tres niveles', () {
    for (final actividad in catalogo.actividades) {
      expect(actividad.quien, 'Natu dice');
      if (actividad.tipo == 'herbario') {
        expect(
          actividad.herbario!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.ecosistema != null) {
        expect(actividad.ecosistema!.niveles.map((n) => n.id), ['facil', 'medio', 'dificil']);
      } else if (actividad.tipo == 'nacimiento') {
        expect(
          actividad.nacimiento!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'memoria') {
        expect(
          actividad.memoria!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'adivinanza') {
        expect(
          actividad.adivinanza!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'rescate') {
        expect(
          actividad.rescate!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'linterna') {
        expect(
          actividad.linterna!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'pelicula') {
        expect(
          actividad.pelicula!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'oscuras') {
        expect(
          actividad.oscuras!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'carrera') {
        expect(
          actividad.carrera!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'viaje') {
        expect(
          actividad.viaje!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'vivo') {
        expect(
          actividad.vivo!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'cuidados') {
        expect(
          actividad.cuidados!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else if (actividad.tipo == 'respiracion') {
        expect(
          actividad.respiracion!.niveles.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      } else {
        expect(
          actividad.nivelesLugar.map((n) => n.id).toList(),
          ['facil', 'medio', 'dificil'],
        );
      }
    }
    final hogar = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    final facil = hogar.nivelesLugar[0];
    final medio = hogar.nivelesLugar[1];
    final dificil = hogar.nivelesLugar[2];
    expect(facil.opciones.length, 4);
    expect(facil.retos.length, 6);
    expect(facil.preguntaAdaptacion, isFalse);
    expect(medio.opciones.length, 6);
    expect(medio.retos.length, 6);
    expect(medio.preguntaAdaptacion, isTrue);
    expect(dificil.opciones.length, 6);
    expect(dificil.retos.length, 7);
    expect(dificil.preguntaAdaptacion, isTrue);

    final camelloMedio = medio.retos.first;
    final malAdaptacion = resolverAdaptacion(reto: camelloMedio, eleccion: 'branquias');
    expect(malAdaptacion.acierto, isFalse);
    expect(malAdaptacion.gesto, 'pista');
    final bienAdaptacion = resolverAdaptacion(reto: camelloMedio, eleccion: 'joroba');
    expect(bienAdaptacion.acierto, isTrue);
    expect(bienAdaptacion.gesto, 'feliz');
  });

  test('BarajadorOpciones aleatoriza sin repetir la posición correcta consecutiva', () {
    BarajadorOpciones.reiniciarMemoria();
    final hogar = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    final opciones = hogar.nivelesLugar[1].retos.first.adaptacion!.opciones;
    int? anterior;
    for (var i = 0; i < 15; i++) {
      final barajadas = BarajadorOpciones.barajarConRespuesta(
        clave: 'test-adaptacion',
        opciones: opciones,
        idDe: (o) => o.id,
        respuestaCorrecta: 'joroba',
      );
      final pos = barajadas.indexWhere((o) => o.id == 'joroba');
      if (anterior != null) {
        expect(pos, isNot(equals(anterior)));
      }
      anterior = pos;
    }

    final vida = catalogo.actividades.firstWhere((a) => a.id == 'vida');
    for (var i = 0; i < 10; i++) {
      final pasos = BarajadorOpciones.barajarPasos(
        clave: 'test-vida',
        pasos: vida.pasos,
        ordenCorrecto: vida.respuesta,
      );
      expect(
        pasos.map((p) => p.id).toList(),
        isNot(equals(vida.respuesta)),
      );
    }
  });

  test('el álbum tiene 97 cromos y cada dificultad de cada juego desbloquea los suyos', () async {
    expect(catalogo.fichas.length, 97);
    expect(catalogo.fichasDe('reserva').length, 32);
    expect(catalogo.fichasDe('invernadero').length, 32);
    expect(catalogo.fichasDe('cuerpo').length, 33);

    SharedPreferences.setMockInitialValues({});
    final progreso = await Progreso.abrir();
    final hogar = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    final herbario = catalogo.actividades.firstWhere((a) => a.id == 'herbario');
    final germinacion = catalogo.actividades.firstWhere((a) => a.id == 'germinacion');
    final vida = catalogo.actividades.firstWhere((a) => a.id == 'vida');

    expect(progreso.fichaDesbloqueada('camello'), isFalse);
    await progreso.marcarNivelLugar(hogar, 'facil');
    expect(progreso.fichaDesbloqueada('camello'), isTrue);
    expect(progreso.fichaDesbloqueada('rana'), isFalse);
    expect(progreso.fichaDesbloqueada('pulpo'), isFalse);

    await progreso.marcarNivelLugar(hogar, 'medio');
    expect(progreso.fichaDesbloqueada('rana'), isTrue);
    expect(progreso.fichaDesbloqueada('tucan'), isTrue);
    expect(progreso.fichaDesbloqueada('pulpo'), isFalse);

    await progreso.marcarNivelLugar(hogar, 'dificil');
    expect(progreso.fichaDesbloqueada('pulpo'), isTrue);

    await progreso.marcarNivelHerbario(herbario, 'facil');
    expect(progreso.fichaDesbloqueada('raiz'), isTrue);
    expect(progreso.fichaDesbloqueada('flor'), isFalse);
    expect(progreso.fichaDesbloqueada('fruto'), isFalse);

    await progreso.marcarNivelHerbario(herbario, 'medio');
    expect(progreso.fichaDesbloqueada('flor'), isTrue);
    expect(progreso.fichaDesbloqueada('fruto'), isFalse);

    await progreso.marcarNivelHerbario(herbario, 'dificil');
    expect(progreso.fichaDesbloqueada('fruto'), isTrue);

    final piezas = catalogo.actividades.firstWhere((a) => a.id == 'piezas');

    await progreso.marcarNivelLugar(germinacion, 'facil');
    expect(progreso.fichaDesbloqueada('semilla'), isTrue);
    expect(progreso.fichaDesbloqueada('huerto'), isFalse);
    expect(progreso.fichaDesbloqueada('fotosintesis'), isFalse);

    await progreso.marcarNivelLugar(germinacion, 'medio');
    expect(progreso.fichaDesbloqueada('huerto'), isTrue);
    expect(progreso.fichaDesbloqueada('fotosintesis'), isFalse);

    await progreso.marcarNivelLugar(germinacion, 'dificil');
    expect(progreso.fichaDesbloqueada('fotosintesis'), isTrue);

    await progreso.marcarNivelLugar(piezas, 'facil');
    expect(progreso.fichaDesbloqueada('corazon'), isTrue);
    expect(progreso.fichaDesbloqueada('cerebro'), isTrue);
    expect(progreso.fichaDesbloqueada('pulmones'), isTrue);
    expect(progreso.fichaDesbloqueada('esqueleto'), isFalse);
    expect(progreso.fichaDesbloqueada('intestinos'), isFalse);

    await progreso.marcarNivelLugar(piezas, 'medio');
    expect(progreso.fichaDesbloqueada('esqueleto'), isTrue);
    expect(progreso.fichaDesbloqueada('intestinos'), isFalse);

    await progreso.marcarNivelLugar(piezas, 'dificil');
    expect(progreso.fichaDesbloqueada('intestinos'), isTrue);

    await progreso.marcarNivelLugar(vida, 'facil');
    expect(progreso.fichaDesbloqueada('una-vida'), isTrue);
    expect(progreso.fichaDesbloqueada('etapas-vida'), isFalse);
    expect(progreso.fichaDesbloqueada('celula'), isFalse);

    await progreso.marcarNivelLugar(vida, 'medio');
    expect(progreso.fichaDesbloqueada('etapas-vida'), isTrue);
    expect(progreso.fichaDesbloqueada('celula'), isFalse);

    await progreso.marcarNivelLugar(vida, 'dificil');
    expect(progreso.fichaDesbloqueada('celula'), isTrue);

    final nacimiento = catalogo.actividades.firstWhere((a) => a.id == 'nacimiento');
    await progreso.marcarNivelJuego(nacimiento, 'facil');
    expect(progreso.fichaDesbloqueada('huevo'), isTrue);
    expect(progreso.fichaDesbloqueada('renacuajo'), isFalse);
    expect(progreso.fichaDesbloqueada('mariposa'), isFalse);

    await progreso.marcarNivelJuego(nacimiento, 'medio');
    expect(progreso.fichaDesbloqueada('renacuajo'), isTrue);
    expect(progreso.fichaDesbloqueada('mariposa'), isFalse);

    await progreso.marcarNivelJuego(nacimiento, 'dificil');
    expect(progreso.fichaDesbloqueada('mariposa'), isTrue);

    final digestion = catalogo.actividades.firstWhere((a) => a.id == 'digestion');
    await progreso.marcarNivelJuego(digestion, 'facil');
    expect(progreso.fichaDesbloqueada('dientes'), isTrue);
    expect(progreso.fichaDesbloqueada('aparato-digestivo'), isFalse);
    expect(progreso.fichaDesbloqueada('nutrientes'), isFalse);

    await progreso.marcarNivelJuego(digestion, 'medio');
    expect(progreso.fichaDesbloqueada('aparato-digestivo'), isTrue);
    expect(progreso.fichaDesbloqueada('nutrientes'), isFalse);

    await progreso.marcarNivelJuego(digestion, 'dificil');
    expect(progreso.fichaDesbloqueada('nutrientes'), isTrue);

    final habitos = catalogo.actividades.firstWhere((a) => a.id == 'habitos');
    await progreso.marcarNivelLugar(habitos, 'facil');
    expect(progreso.fichaDesbloqueada('higiene'), isTrue);
    expect(progreso.fichaDesbloqueada('descanso'), isFalse);
    expect(progreso.fichaDesbloqueada('cuidar-sentidos'), isFalse);

    await progreso.marcarNivelLugar(habitos, 'medio');
    expect(progreso.fichaDesbloqueada('descanso'), isTrue);
    expect(progreso.fichaDesbloqueada('cuidar-sentidos'), isFalse);

    await progreso.marcarNivelLugar(habitos, 'dificil');
    expect(progreso.fichaDesbloqueada('cuidar-sentidos'), isTrue);

    for (final (juegoId, cromos) in const [
      ('memoria-plantas', ['cada-parte-su-trabajo', 'asi-vive-una-planta', 'la-flor-por-dentro']),
      ('quien-soy', ['pelo-plumas-escamas', 'como-viven-animales', 'vertebrados-invertebrados']),
      ('carrera', ['vuela-nada-anda', 'formas-de-moverse', 'cuerpo-movimiento']),
      ('linterna', ['partes-del-cuerpo', 'huesos-articulaciones', 'partes-de-la-celula']),
      ('pelicula', ['semilla-brote-planta', 'ciclo-de-la-planta', 'de-semilla-a-semilla']),
      ('oscuras', ['planta-y-luz', 'crece-hacia-la-luz', 'hoja-fabrica']),
    ]) {
      final juego = catalogo.actividades.firstWhere((a) => a.id == juegoId);
      await progreso.marcarNivelJuego(juego, 'facil');
      expect(progreso.fichaDesbloqueada(cromos[0]), isTrue);
      expect(progreso.fichaDesbloqueada(cromos[1]), isFalse);
      await progreso.marcarNivelJuego(juego, 'dificil');
      expect(cromos.every(progreso.fichaDesbloqueada), isTrue);
    }

    final emociones = catalogo.actividades.firstWhere((a) => a.id == 'emociones');
    await progreso.marcarNivelLugar(emociones, 'facil');
    expect(progreso.fichaDesbloqueada('emociones'), isTrue);
    expect(progreso.fichaDesbloqueada('nombrar-emociones'), isFalse);
    await progreso.marcarNivelLugar(emociones, 'medio');
    expect(progreso.fichaDesbloqueada('nombrar-emociones'), isTrue);
    expect(progreso.fichaDesbloqueada('empatia'), isFalse);
    await progreso.marcarNivelLugar(emociones, 'dificil');
    expect(progreso.fichaDesbloqueada('empatia'), isTrue);

    final reserva = catalogo.actividades.firstWhere((a) => a.id == 'cuida-reserva');
    await progreso.marcarNivelJuego(reserva, 'facil');
    expect(progreso.fichaDesbloqueada('menos-plasticos'), isTrue);
    expect(progreso.fichaDesbloqueada('separar-residuos'), isFalse);
    await progreso.marcarNivelJuego(reserva, 'dificil');
    expect(progreso.fichaDesbloqueada('separar-residuos'), isTrue);
    expect(progreso.fichaDesbloqueada('especies-amenazadas'), isTrue);

    final ecosistemas = catalogo.actividades.firstWhere((a) => a.id == 'ecosistemas');
    await progreso.marcarNivelEcosistema(ecosistemas, 'facil');
    expect(progreso.fichaDesbloqueada('claro-bosque'), isTrue);

    final plantas = catalogo.actividades.firstWhere(
      (a) => a.id == 'porte-planta' || a.id == 'plantas',
    );
    await progreso.marcarNivelLugar(plantas, 'facil');
    expect(progreso.fichaDesbloqueada('encina'), isTrue);
    expect(progreso.fichaDesbloqueada('romero'), isFalse);
    await progreso.marcarNivelLugar(plantas, 'medio');
    expect(progreso.fichaDesbloqueada('romero'), isTrue);
    expect(progreso.fichaDesbloqueada('trigo'), isFalse);
    await progreso.marcarNivelLugar(plantas, 'dificil');
    expect(progreso.fichaDesbloqueada('trigo'), isTrue);
    final sentidos = catalogo.actividades.firstWhere((a) => a.id == 'sentidos');
    await progreso.marcarNivelLugar(sentidos, 'facil');
    expect(progreso.fichaDesbloqueada('sentidos'), isTrue);
    expect(progreso.fichaDesbloqueada('avisos'), isFalse);
    await progreso.marcarNivelLugar(sentidos, 'dificil');
    expect(progreso.fichaDesbloqueada('avisos'), isTrue);
    expect(progreso.fichaDesbloqueada('reflejo'), isTrue);

    for (final nuevoId in ['dieta', 'grupos', 'polinizacion', 'estaciones', 'huerta', 'vivo', 'plato', 'cuidados', 'respiracion', 'savia', 'organos']) {
      final act = catalogo.actividades.firstWhere((a) => a.id == nuevoId);
      await progreso.marcarNivelLugar(act, 'dificil');
    }
    expect(
      catalogo.fichas.every((f) => progreso.fichaDesbloqueada(f.id)),
      isTrue,
    );
  });

  test('los cuatro juegos nuevos dan un cromo por nivel', () async {
    SharedPreferences.setMockInitialValues({});
    final progreso = await Progreso.abrir();
    const cromos = <String, List<String>>{
      'cuidados': ['fruta-verdura', 'respirar-hondo', 'moverse-cada-dia'],
      'respiracion': ['trucha-arroyo', 'lombriz-galeria', 'rana-charca'],
      'savia': ['savia-planta', 'fotosintesis-hoja', 'savia-elaborada'],
      'organos': ['aparato-circulatorio', 'aparato-respiratorio', 'sistema-nervioso'],
    };
    for (final entrada in cromos.entries) {
      final juego = catalogo.actividades.firstWhere((a) => a.id == entrada.key);
      final ids = entrada.value;
      for (final id in ids) {
        expect(progreso.fichaDesbloqueada(id), isFalse);
      }
      await progreso.marcarNivelLugar(juego, 'facil');
      expect(progreso.fichaDesbloqueada(ids[0]), isTrue);
      expect(progreso.fichaDesbloqueada(ids[1]), isFalse);
      await progreso.marcarNivelLugar(juego, 'medio');
      expect(progreso.fichaDesbloqueada(ids[1]), isTrue);
      expect(progreso.fichaDesbloqueada(ids[2]), isFalse);
      await progreso.marcarNivelLugar(juego, 'dificil');
      expect(progreso.fichaDesbloqueada(ids[2]), isTrue);
    }
  });

  test('ningún texto del catálogo usa palabras prohibidas ni temas fuera de alcance', () {
    final textoCrudo = File('content/catalog.json').readAsStringSync().toLowerCase();
    for (final prohibida in ['error', 'incorrecto', 'has fallado', 'mal hecho']) {
      expect(textoCrudo, isNot(contains(prohibida)));
    }
    for (final fueraDeAlcance in ['universo', 'terremoto', 'volcán', 'volcanes']) {
      expect(textoCrudo, isNot(contains(fueraDeAlcance)));
    }
  });

  test('«¿Me cuida o no?» separa costumbres en los tres niveles y en Difícil pregunta qué se cuida', () {
    final habitos = catalogo.actividades.firstWhere((a) => a.id == 'habitos');
    expect(habitos.zona, 'cuerpo');
    expect(habitos.tipo, 'lugar');
    expect(habitos.medalla, isFalse);

    final niveles = {for (final n in habitos.nivelesLugar) n.id: n};
    expect(niveles['facil']!.curso, '1º-2º');
    expect(niveles['medio']!.curso, '3º-4º');
    expect(niveles['dificil']!.curso, '5º-6º');
    for (final nivel in niveles.values) {
      expect(nivel.opciones.map((o) => o.id), ['no-me-cuida', 'me-cuida']);
      final respuestas = nivel.retos.map((r) => r.respuesta).toSet();
      expect(respuestas, {'me-cuida', 'no-me-cuida'},
          reason: 'En ${nivel.id} hay costumbres de los dos lados');
    }
    expect(niveles['facil']!.preguntaAdaptacion, isFalse);
    expect(niveles['medio']!.preguntaAdaptacion, isFalse);
    expect(niveles['dificil']!.preguntaAdaptacion, isTrue);

    final chuches = niveles['facil']!.retos.firstWhere((r) => r.id == 'solo-chuches');
    final mal = resolverLugar(reto: chuches, eleccion: 'me-cuida', intento: 1);
    expect(mal.acierto, isFalse);
    expect(mal.frase, contains('azúcar'));
    final conPista = resolverLugar(reto: chuches, eleccion: 'me-cuida', intento: 2);
    expect(conPista.frase, contains(chuches.pista));

    final primeras = niveles['dificil']!.retos
        .map((r) => r.adaptacion!.opciones.first.id == r.adaptacion!.respuesta);
    expect(primeras, everyElement(isFalse),
        reason: 'La respuesta correcta no se escribe la primera');

    final musica = niveles['dificil']!.retos.firstWhere((r) => r.id == 'musica-alta');
    expect(resolverLugar(reto: musica, eleccion: 'no-me-cuida', intento: 1).acierto, isTrue);
    expect(resolverAdaptacion(reto: musica, eleccion: 'oido').acierto, isTrue);
    expect(resolverAdaptacion(reto: musica, eleccion: 'vista').acierto, isFalse);
  });

  test('«¿Vivo o no vivo?» es un detective: pruebas, microscopio y seis reinos', () async {
    final actividad = catalogo.actividades.firstWhere((a) => a.id == 'vivo');
    expect(actividad.zona, 'reserva');
    expect(actividad.tipo, 'vivo');
    expect(actividad.medalla, isFalse);
    final vivo = actividad.vivo!;
    final niveles = {for (final n in vivo.niveles) n.id: n};
    expect(niveles['facil']!.curso, '1º-2º');
    expect(niveles['medio']!.curso, '3º-4º');
    expect(niveles['dificil']!.curso, '5º-6º');
    // Fácil: en el parque, lo vivo cambia como un ser vivo con el tiempo;
    // lo demás sigue igual o cambia por otra causa.
    final parque = niveles['facil']!.elementos;
    expect(parque.where((e) => e.vivo), hasLength(5));
    expect(parque.map((e) => e.cambio), containsAll(['evapora', 'viento']));
    // Medio: cosas que despistan, la mitad vivas y la mitad no.
    final casos = niveles['medio']!.casos;
    expect(casos.length, greaterThanOrEqualTo(8));
    expect(casos.where((c) => c.vivo).length, casos.length ~/ 2);
    final dificil = niveles['dificil']!;
    expect(dificil.reinos.map((r) => r.id), [
      'animales',
      'plantas',
      'hongos',
      'protoctistas',
      'bacterias',
      'no-vivo',
    ]);
    // Clave de los reinos: lo que se ve al microscopio y cómo se alimenta.
    for (final m in dificil.muestras) {
      final esperado = m.celulas == 'ninguna'
          ? 'no-vivo'
          : !m.nucleo
          ? 'bacterias'
          : m.alimento == 'absorbe'
          ? 'hongos'
          : m.celulas == 'una'
          ? 'protoctistas'
          : m.cloroplastos
          ? 'plantas'
          : 'animales';
      expect(m.reino, esperado, reason: m.id);
    }
    // La levadura es una sola célula, pero es un hongo.
    expect(dificil.muestras.firstWhere((m) => m.id == 'vivo-levadura').reino, 'hongos');

    SharedPreferences.setMockInitialValues({});
    final progreso = await Progreso.abrir();
    await progreso.marcarNivelJuego(actividad, 'facil');
    expect(progreso.fichaDesbloqueada('ser-vivo'), isTrue);
    expect(progreso.fichaDesbloqueada('funciones-vitales'), isFalse);
    await progreso.marcarNivelJuego(actividad, 'dificil');
    expect(progreso.fichaDesbloqueada('funciones-vitales'), isTrue);
    expect(progreso.fichaDesbloqueada('reinos'), isTrue);
  });

  test('«Un plato que cuida» separa la merienda, llena el plato y lee etiquetas', () async {
    final plato = catalogo.actividades.firstWhere((a) => a.id == 'plato');
    expect(plato.zona, 'cuerpo');
    expect(plato.tipo, 'lugar');
    expect(plato.medalla, isFalse);

    final niveles = {for (final n in plato.nivelesLugar) n.id: n};
    expect(niveles['facil']!.curso, '1º-2º');
    expect(niveles['medio']!.curso, '3º-4º');
    expect(niveles['dificil']!.curso, '5º-6º');
    expect(niveles['facil']!.opciones.map((o) => o.id),
        ['de-vez-en-cuando', 'cada-dia']);
    expect(niveles['medio']!.opciones.map((o) => o.id),
        ['mitad-verdura', 'cuarto-proteina', 'cuarto-cereal']);
    expect(niveles['dificil']!.opciones.map((o) => o.id), [
      'etiqueta-azucar',
      'etiqueta-sal',
      'etiqueta-grasa',
      'etiqueta-equilibrada',
    ]);
    for (final nivel in niveles.values) {
      expect(nivel.retos.map((r) => r.respuesta).toSet(),
          nivel.opciones.map((o) => o.id).toSet(),
          reason: 'En ${nivel.id} cada sitio recibe algún alimento');
    }
    expect(niveles['facil']!.preguntaAdaptacion, isFalse);
    expect(niveles['medio']!.preguntaAdaptacion, isFalse);
    expect(niveles['dificil']!.preguntaAdaptacion, isTrue);

    for (final reto in niveles['dificil']!.retos) {
      final adaptacion = reto.adaptacion!;
      expect(adaptacion.opciones.first.id, isNot(adaptacion.respuesta),
          reason: 'La respuesta correcta no se escribe la primera');
    }

    final bollo = niveles['facil']!.retos.firstWhere((r) => r.id == 'plato-bollo');
    final primera = resolverLugar(reto: bollo, eleccion: 'cada-dia', intento: 1);
    expect(primera.acierto, isFalse);
    expect(primera.frase, contains('azúcar'));
    final segunda = resolverLugar(reto: bollo, eleccion: 'cada-dia', intento: 2);
    expect(segunda.frase, contains(bollo.pista));

    final cereales =
        niveles['dificil']!.retos.firstWhere((r) => r.id == 'plato-cereales');
    expect(resolverLugar(reto: cereales, eleccion: 'etiqueta-azucar', intento: 1).acierto,
        isTrue);
    expect(resolverAdaptacion(reto: cereales, eleccion: 'avena').acierto, isTrue);
    expect(resolverAdaptacion(reto: cereales, eleccion: 'dibujos').acierto, isFalse);

    SharedPreferences.setMockInitialValues({});
    final progreso = await Progreso.abrir();
    await progreso.marcarNivelLugar(plato, 'facil');
    expect(progreso.fichaDesbloqueada('merienda'), isTrue);
    expect(progreso.fichaDesbloqueada('plato-equilibrado'), isFalse);
    await progreso.marcarNivelLugar(plato, 'dificil');
    expect(progreso.fichaDesbloqueada('plato-equilibrado'), isTrue);
    expect(progreso.fichaDesbloqueada('etiqueta'), isTrue);
  });

  test('«¿Cómo me siento?» sube de cuatro a seis emociones y en Difícil pregunta qué ayuda', () {
    final emociones = catalogo.actividades.firstWhere((a) => a.id == 'emociones');
    final niveles = {for (final n in emociones.nivelesLugar) n.id: n};
    expect(niveles['facil']!.opciones.map((o) => o.id), ['alegria', 'tristeza', 'enfado', 'miedo']);
    expect(niveles['medio']!.opciones, hasLength(6));
    expect(niveles['dificil']!.preguntaAdaptacion, isTrue);
    for (final nivel in niveles.values) {
      for (final reto in nivel.retos) {
        final mal = resolverLugar(
          reto: reto,
          eleccion: nivel.opciones.firstWhere((o) => o.id != reto.respuesta).id,
          intento: 2,
        );
        expect(mal.acierto, isFalse);
        expect(mal.frase, contains(reto.pista));
      }
    }
  });

  test('el catálogo describe con precisión la germinación, la fotosíntesis y la reproducción vegetal', () {
    final semilla = catalogo.fichas.firstWhere((f) => f.id == 'semilla');
    expect(semilla.frase, contains('oxígeno'));
    expect(semilla.frase, contains('no necesita tierra al principio'));

    final fotosintesis = catalogo.fichas.firstWhere(
      (f) => f.id == 'fotosintesis',
    );
    expect(fotosintesis.frase, contains('dióxido de carbono'));

    final flor = catalogo.fichas.firstWhere((f) => f.id == 'abeja-polen');
    expect(flor.frase, contains('el ovario forma el fruto'));
  });

  test('el catálogo distingue los brazos del pulpo y la columna vertebral', () {
    final pulpo = catalogo.fichas.firstWhere((f) => f.id == 'pulpo');
    expect(pulpo.frase, contains('ocho brazos'));
    expect(pulpo.frase, isNot(contains('tentáculos')));

    final vertebrados = catalogo.fichas.firstWhere(
      (f) => f.id == 'vertebrado',
    );
    expect(vertebrados.frase, contains('columna vertebral'));
  });

  test('las funciones vitales no excluyen a individuos que no pueden reproducirse', () {
    final funciones = catalogo.fichas.firstWhere(
      (f) => f.id == 'funciones-vitales',
    );
    expect(funciones.frase, contains('no todos los individuos puedan reproducirse'));
  });

  test('la ficha de intestinos distingue absorción de nutrientes y agua', () {
    final intestinos = catalogo.fichas.firstWhere((f) => f.id == 'intestinos');
    expect(intestinos.frase, contains('intestino delgado'));
    expect(intestinos.frase, contains('intestino grueso'));
    expect(intestinos.frase, contains('recupera parte del agua'));
  });

  test('el acto reflejo se describe como respuesta automática del sistema nervioso', () {
    final reflejo = catalogo.fichas.firstWhere((f) => f.id == 'reflejo');
    expect(reflejo.frase, contains('respuesta automática'));
    expect(reflejo.frase, contains('sistema nervioso'));
  });

  test('la ficha de reinos identifica la clasificación como modelo escolar simplificado', () {
    final reinos = catalogo.fichas.firstWhere((f) => f.id == 'reinos');
    expect(reinos.frase, contains('clasificación escolar sencilla'));
  });

  test('las características generales de los seres vivos no exigen que cada individuo se reproduzca', () {
    final serVivo = catalogo.fichas.firstWhere((f) => f.id == 'ser-vivo');
    expect(serVivo.frase, contains('La reproducción permite que su especie continúe'));
    expect(serVivo.frase, isNot(contains('se reproducen')));
  });

  test('el aire puede entrar por la nariz o la boca', () {
    final respiratorio = catalogo.fichas.firstWhere(
      (f) => f.id == 'aparato-respiratorio',
    );
    expect(respiratorio.frase, contains('nariz o la boca'));
  });
}
