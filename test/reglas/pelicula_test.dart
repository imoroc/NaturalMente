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
      final total = n.rollos.first.fotogramas.length;
      for (var i = 0; i < total; i++) {
        final sitios = {
          for (final rollo in n.rollos)
            rollo.bandeja.indexWhere((c) => c.id == rollo.fotogramas[i].id),
        };
        expect(sitios.length, greaterThan(1), reason: '${n.id}: fotograma $i');
      }
    }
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
      for (final fotograma in rollo.fotogramas) {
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
