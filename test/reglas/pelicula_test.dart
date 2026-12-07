import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/pelicula.dart';
import 'package:naturalmente/reglas/pelicula.dart';

void main() {
  late Pelicula pelicula;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    pelicula = catalogo.actividades
        .firstWhere((a) => a.id == 'pelicula')
        .pelicula!;
  });

  NivelPelicula nivel(String id) =>
      pelicula.niveles.firstWhere((n) => n.id == id);

  test('Fácil y Medio ordenan la vida desde la semilla; Difícil, sin '
      'semillas', () {
    expect(pelicula.niveles.map((n) => n.rollos.length), [3, 3, 4]);
    expect(nivel('facil').rollos.first.fotogramas.map((f) => f.id), [
      'semilla',
      'brote',
      'planta',
    ]);
    expect(nivel('medio').rollos.first.fotogramas, hasLength(5));
    final dificil = nivel('dificil');
    expect(dificil.rollos.every((r) => r.vivero), isTrue);
    // Un tubérculo, un estolón, un bulbo y un esqueje.
    expect(dificil.rollos.map((r) => r.respuesta), [
      'trozo-ojo',
      'estolon',
      'bulbo',
      'esqueje',
    ]);
    expect(dificil.preguntaFinal, isNotNull);
    // El trozo bueno no está siempre en el mismo sitio.
    expect({
      for (final r in dificil.rollos)
        r.trozos.indexWhere((t) => t.id == r.respuesta),
    }, hasLength(greaterThan(1)));
  });

  test('la carta buena no cae siempre en el mismo sitio de la bandeja', () {
    for (final n in pelicula.niveles.where((n) => n.id != 'dificil')) {
      // Para cada momento que se repite en varios rollos, dónde está su
      // carta en cada uno.
      final sitios = <String, Set<int>>{};
      for (final rollo in n.rollos) {
        for (final fotograma in rollo.porLlenar) {
          sitios
              .putIfAbsent(fotograma.id, () => {})
              .add(rollo.bandeja.indexWhere((c) => c.id == fotograma.id));
        }
      }
      for (final MapEntry(:key, :value) in sitios.entries) {
        final veces = n.rollos
            .where((r) => r.porLlenar.any((f) => f.id == key))
            .length;
        if (veces < 2) continue;
        expect(value.length, greaterThan(1), reason: '${n.id}: $key');
      }
    }
  });

  test('los rollos no son todos iguales: empiezan o acaban en otro momento '
      'y traen cartas de otras plantas', () {
    for (final n in pelicula.niveles.where((n) => n.id != 'dificil')) {
      expect(
        n.rollos.where((r) => r.fotogramas.any((f) => f.dado)),
        isNotEmpty,
        reason: n.id,
      );
    }
    expect(
      nivel('facil').rollos.expand((r) => r.bandeja).map((c) => c.planta),
      containsAll(['tomatera', 'judia', 'girasol']),
    );
    expect(
      nivel('medio').rollos.expand((r) => r.bandeja).map((c) => c.fase),
      contains('poliniza'),
    );
  });

  test('un fotograma ya puesto se salta y se ve en la pantalla', () {
    final partida = PartidaPelicula(nivel: nivel('facil'));
    final girasol = partida.nivel.rollos[1];
    expect(girasol.fotogramas.first.dado, isTrue);
    for (final f in partida.nivel.rollos.first.porLlenar) {
      partida.poner(f.id);
    }
    partida.siguiente();
    expect(partida.rolloActual, same(girasol));
    // El primer fotograma ya está: toca el segundo y la pantalla enseña
    // la pipa.
    expect(partida.hueco, 1);
    expect(partida.lleno(0), isTrue);
    expect(partida.enPantalla, 0);
    expect(girasol.dibujo(0), (planta: 'girasol', fase: 'semilla'));
    // Una carta de otra planta es un fallo que se explica.
    expect(partida.poner('brote'), JugadaPelicula.acierto);
    expect(partida.poner('tomatera'), JugadaPelicula.fallo);
    expect(
      partida.resultado!.frase,
      girasol.carta('tomatera')!.aviso,
    );
    expect(partida.poner('planta'), JugadaPelicula.acierto);
    expect(partida.proyectando, isTrue);

    // En la encina el final viene dado: se ve antes de empezar.
    partida.siguiente();
    final encina = partida.rolloActual!;
    expect(encina.fotogramas.last.dado, isTrue);
    expect(partida.hueco, 0);
    expect(partida.enPantalla, encina.fotogramas.length - 1);
    expect(partida.completaria('semilla'), isFalse);
    expect(partida.poner('pipa'), JugadaPelicula.fallo);
    expect(partida.poner('semilla'), JugadaPelicula.acierto);
    expect(partida.enPantalla, 0);
    expect(partida.completaria('brote'), isTrue);
    expect(partida.poner('brote'), JugadaPelicula.acierto);
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
  });

  test('rechaza un fotograma ya puesto que no se sabe dibujar', () {
    final rollo = {
      'id': 'r',
      'planta': 'judia',
      'titulo': 'T',
      'bien': 'B.',
      'fotogramas': [
        {'id': 'x', 'dado': true, 'fase': 'nada'},
        {'id': 'semilla', 'como': 'C.', 'pista': 'P.'},
        {'id': 'brote', 'como': 'C.', 'pista': 'P.'},
      ],
      'bandeja': [
        {'id': 'semilla', 'nombre': 'S', 'fase': 'semilla', 'aviso': 'A.'},
        {'id': 'brote', 'nombre': 'B', 'fase': 'brote', 'aviso': 'A.'},
      ],
    };
    expect(
      () => Pelicula.desdeMapa({
        'niveles': [
          for (final id in ['facil', 'medio', 'dificil'])
            {
              'id': id,
              'nombre': 'N',
              'curso': '1º-2º',
              'intro': 'I.',
              'curiosidad': 'C.',
              'despedida': 'D.',
              'rollos': [rollo],
            },
        ],
      }),
      throwsArgumentError,
    );
  });

  test('en el vivero, un trozo que no crece se explica y a la segunda da la '
      'pista; el bueno proyecta la película', () {
    final partida = PartidaPelicula(nivel: nivel('dificil'));
    final rollo = partida.rolloActual!;
    expect(
      partida.hueco,
      isNull,
      reason: 'En el vivero no hay tira que llenar',
    );
    final liso = rollo.trozo('trozo-liso')!;
    expect(partida.poner('trozo-liso'), JugadaPelicula.fallo);
    expect(partida.resultado!.frase, liso.aviso);
    expect(partida.fallada, 'trozo-liso');
    expect(partida.poner('trozo-liso'), JugadaPelicula.fallo);
    expect(partida.resultado!.frase, '${liso.aviso} ${rollo.pista}');
    expect(partida.proyectando, isFalse);
    expect(partida.poner('no-existe'), JugadaPelicula.nada);

    expect(partida.poner('trozo-ojo'), JugadaPelicula.acierto);
    expect(partida.proyectando, isTrue);
    expect(partida.fallada, isNull);
    expect(partida.resultado!.frase, '${rollo.como} ${rollo.bien}');
    expect(partida.poner('hoja'), JugadaPelicula.nada);
    partida.siguiente();
    expect(partida.rolloActual!.planta, 'fresa');
  });

  test('tras el último rollo llega la pregunta final, que cierra el nivel', () {
    final partida = PartidaPelicula(nivel: nivel('dificil'));
    final pregunta = partida.nivel.preguntaFinal!;
    for (final rollo in partida.nivel.rollos) {
      expect(partida.completaria(rollo.respuesta), isFalse);
      expect(partida.poner(rollo.respuesta), JugadaPelicula.acierto);
      expect(partida.completa, isFalse);
      partida.siguiente();
    }
    expect(partida.enPregunta, isTrue);
    expect(partida.rolloActual, isNull);
    expect(partida.poner('bulbo'), JugadaPelicula.nada);
    expect(partida.responder('abeja'), JugadaPelicula.fallo);
    expect(partida.resultado!.frase, pregunta.frases['abeja']);
    expect(partida.completaria(pregunta.respuesta), isTrue);
    expect(partida.responder(pregunta.respuesta), JugadaPelicula.acierto);
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
    expect(partida.resultado!.frase, endsWith(partida.nivel.despedida));
    expect(partida.responder(pregunta.respuesta), JugadaPelicula.nada);
  });

  test('rechaza un trozo que no se sabe dibujar', () {
    final mapa = jsonDecode(File('content/catalog.json').readAsStringSync());
    final datos = (mapa['actividades'] as List).firstWhere(
      (a) => a['id'] == 'pelicula',
    )['pelicula'];
    final rollo = datos['niveles'][2]['rollos'][0] as Map<String, dynamic>;
    expect(() => Pelicula.desdeMapa(datos), returnsNormally);
    (rollo['trozos'] as List).first['id'] = 'raiz';
    expect(() => Pelicula.desdeMapa(datos), throwsArgumentError);
  });

  test('poner otra carta explica cuándo va y a la segunda da la pista', () {
    final partida = PartidaPelicula(nivel: nivel('medio'));
    final rollo = partida.rolloActual!;
    final flor = rollo.carta('flor')!;
    expect(partida.poner('flor'), JugadaPelicula.fallo);
    expect(partida.resultado!.frase, flor.aviso);
    expect(partida.fallada, 'flor');
    expect(partida.poner('flor'), JugadaPelicula.fallo);
    expect(
      partida.resultado!.frase,
      '${flor.aviso} ${rollo.fotogramas.first.pista}',
    );
    expect(partida.puestas, isEmpty);

    expect(partida.poner('semilla'), JugadaPelicula.acierto);
    expect(partida.resultado!.frase, rollo.fotogramas.first.como);
    expect(partida.hueco, 1);
    expect(partida.poner('semilla'), JugadaPelicula.nada);
    expect(partida.poner('no-existe'), JugadaPelicula.nada);
  });

  test('al llenar la tira se proyecta y se pasa de rollo', () {
    final partida = PartidaPelicula(nivel: nivel('medio'));
    for (final rollo in partida.nivel.rollos) {
      expect(partida.rolloActual, same(rollo));
      for (final fotograma in rollo.porLlenar) {
        expect(partida.proyectando, isFalse);
        expect(partida.poner(fotograma.id), JugadaPelicula.acierto);
      }
      expect(partida.proyectando, isTrue);
      expect(partida.hueco, isNull);
      expect(partida.resultado!.frase, contains(rollo.bien));
      // Mientras se proyecta no se pueden poner cartas.
      expect(partida.poner(rollo.bandeja.first.id), JugadaPelicula.nada);
      partida.siguiente();
    }
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
    expect(partida.resultado!.frase, endsWith(partida.nivel.despedida));
  });

  test('rechaza un rollo con un fotograma sin carta', () {
    final mapa = {
      'niveles': [
        for (final id in ['facil', 'medio', 'dificil'])
          {
            'id': id,
            'nombre': 'N',
            'curso': '1º-2º',
            'intro': 'I.',
            'curiosidad': 'C.',
            'despedida': 'D.',
            'rollos': [
              {
                'id': 'r',
                'planta': 'judia',
                'titulo': 'T',
                'bien': 'B.',
                'fotogramas': [
                  {'id': 'semilla', 'como': 'C.', 'pista': 'P.'},
                  {'id': 'brote', 'como': 'C.', 'pista': 'P.'},
                  {'id': 'planta', 'como': 'C.', 'pista': 'P.'},
                ],
                'bandeja': [
                  {
                    'id': 'semilla',
                    'nombre': 'S',
                    'fase': 'semilla',
                    'aviso': 'A.',
                  },
                  {
                    'id': 'brote',
                    'nombre': 'B',
                    'fase': 'brote',
                    'aviso': 'A.',
                  },
                ],
              },
            ],
          },
      ],
    };
    expect(() => Pelicula.desdeMapa(mapa), throwsArgumentError);
  });
}
