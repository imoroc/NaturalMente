import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/nacimiento.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> contenido() =>
      jsonDecode(File('content/catalog.json').readAsStringSync())
          as Map<String, dynamic>;

  late Actividad actividad;

  setUp(() {
    final catalogo = Catalogo.desdeTexto(jsonEncode(contenido()));
    actividad = catalogo.actividades.firstWhere((a) => a.id == 'nacimiento');
  });

  test('se carga en La reserva con tres niveles y sin medalla', () {
    final nacimiento = actividad.nacimiento!;
    expect(actividad.zona, 'reserva');
    expect(actividad.medalla, isFalse);
    expect(nacimiento.nidos.map((n) => n.id), ['huevo', 'barriga']);
    final facil = nacimiento.niveles[0];
    expect(facil.ordenaCiclos, isFalse);
    expect(facil.animales.length, 6);
    expect(
      facil.animales.map((id) => nacimiento.animal(id).respuesta).toSet(),
      {'huevo', 'barriga'},
    );
    final medio = nacimiento.niveles[1];
    expect(medio.parejas.length, 4);
    expect(medio.parejas.where((p) => p.cambia).map((p) => p.id), [
      'renacuajo',
      'oruga',
    ]);
    expect(medio.ciclos.map((c) => c.id), ['rana']);
    final dificil = nacimiento.niveles[2];
    expect(dificil.ciclos, isEmpty);
    expect(dificil.desarrollos.map((d) => d.tipo), [
      'completa',
      'incompleta',
      'directo',
    ]);
    expect(dificil.grupos.map((g) => g.id), [
      'huevo',
      'barriga',
      'ovoviviparo',
    ]);
    expect(
      dificil.seres.where((s) => s.respuesta == 'ovoviviparo').map((s) => s.id),
      ['tiburon', 'serpiente'],
    );
  });

  test('rechaza nidos, animales, niveles y ciclos mal formados', () {
    for (final defecto in [
      'nido',
      'respuesta',
      'frase',
      'referencia',
      'nivel',
      'pasos',
      'fraseCiclo',
      'pregunta',
      'pareja',
      'tipo',
      'grupo',
      'explicacion',
    ]) {
      final mapa = contenido();
      final datos = (mapa['actividades'] as List).firstWhere(
        (a) => a['id'] == 'nacimiento',
      )['nacimiento'];
      switch (defecto) {
        case 'nido':
          datos['nidos'][1]['id'] = 'nido';
        case 'respuesta':
          datos['animales'][0]['respuesta'] = 'semilla';
        case 'frase':
          datos['animales'][0]['frases'].remove('barriga');
        case 'referencia':
          datos['niveles'][0]['animales'][0] = 'unicornio';
        case 'nivel':
          datos['niveles'][2]['id'] = 'medio';
        case 'pasos':
          datos['niveles'][1]['ciclos'][0]['respuesta'].removeLast();
        case 'fraseCiclo':
          datos['niveles'][1]['ciclos'][0]['frases'].remove('mal2');
        case 'pregunta':
          datos['niveles'][1]['ciclos'][0]['pregunta']['respuesta'] = 'otra';
        case 'pareja':
          datos['niveles'][1]['parejas'][1]['adulto']['id'] = 'rana';
        case 'tipo':
          datos['niveles'][2]['desarrollos'][0]['tipo'] = 'magia';
        case 'grupo':
          datos['niveles'][2]['seres'][0]['frases'].remove('ovoviviparo');
        case 'explicacion':
          datos['niveles'][2]['explicaciones'].remove('barriga');
      }
      expect(
        () => Catalogo.desdeTexto(jsonEncode(mapa)),
        throwsArgumentError,
        reason: defecto,
      );
    }
  });

  test('Fácil explica, da pista a la segunda y no deja repetir animal', () {
    final nacimiento = actividad.nacimiento!;
    final partida = PartidaClasificar(
      nacimiento: nacimiento,
      nivel: nacimiento.niveles[0],
    );
    partida.seleccionar('delfin');
    partida.colocar('delfin', 'huevo');
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, contains('no es un pez'));
    expect(partida.resultado!.gesto, 'pensando');
    expect(partida.seleccionado, 'delfin');
    expect(partida.falloColocacion, isTrue);
    partida.colocar('delfin', 'huevo');
    expect(partida.resultado!.gesto, 'pista');
    expect(partida.resultado!.frase, contains('respira aire'));
    partida.colocar('delfin', 'barriga');
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.colocados, {'delfin': 'barriga'});
    expect(partida.seleccionado, isNull);
    partida.colocar('delfin', 'huevo');
    expect(partida.colocados, {'delfin': 'barriga'});
    for (final id in partida.nivel.animales) {
      partida.colocar(id, nacimiento.animal(id).respuesta);
    }
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
    expect(partida.enNido('huevo'), ['pinguino', 'rana', 'tucan']);
  });

  test('un ciclo pide todos los pasos y señala el primero que no encaja', () {
    final nivel = actividad.nacimiento!.niveles[1];
    final partida = PartidaCiclos(nivel: nivel);
    expect(partida.ciclo.id, 'rana');
    partida.anadir('renacuajo');
    partida.comprobar();
    expect(partida.resultado!.estado, 'incompleto');
    expect(partida.primerFallo, isNull);

    partida.anadir('huevos-rana');
    partida.anadir('ranita');
    partida.anadir('rana');
    partida.comprobar();
    expect(partida.resultado!.estado, 'mal0');
    expect(partida.primerFallo, 0);
    expect(partida.resultado!.frase, isNot(contains('cola')));

    partida.comprobar();
    expect(partida.resultado!.gesto, 'pista');
    expect(partida.resultado!.frase, contains('Fíjate en la cola'));

    // Mover un paso a un hueco ocupado los intercambia.
    partida.colocarEn('huevos-rana', 0);
    expect(partida.orden, ['huevos-rana', 'renacuajo', 'ranita', 'rana']);
    expect(partida.resultado, isNull);
    partida.comprobar();
    expect(partida.cicloOrdenado, isTrue);
    expect(partida.resultado!.frase, contains('metamorfosis'));

    // Ya no se puede deshacer el ciclo resuelto.
    partida.quitar(0);
    expect(partida.orden.first, 'huevos-rana');
    expect(partida.cicloTerminado, isFalse);
    expect(partida.progreso, .5);

    partida.responder('arbol');
    expect(partida.preguntaAcertada, isFalse);
    expect(partida.resultado!.gesto, 'pista');
    partida.responder('agua');
    expect(partida.cicloTerminado, isTrue);
    expect(partida.hayOtroCiclo, isFalse);
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
  });

  test('Medio: cada cría con su adulto, sin repetir ni cambiar de pareja', () {
    final partida = PartidaParejas(nivel: actividad.nacimiento!.niveles[1]);
    partida.seleccionar('pollito');
    partida.emparejar('pollito', 'perro');
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, contains('pico y plumas'));
    expect(partida.adultoFallido, 'perro');
    expect(partida.seleccionada, 'pollito');

    partida.emparejar('pollito', 'gallina');
    expect(partida.resultado!.acierto, isTrue);
    expect(partida.resultado!.estado, 'se-parece');
    expect(partida.seleccionada, isNull);
    expect(partida.adultoLibre('gallina'), isFalse);
    // Una pareja hecha no se deshace ni se reutiliza el adulto.
    partida.emparejar('pollito', 'perro');
    expect(partida.emparejadas, {'pollito': 'gallina'});
    partida.emparejar('cachorro', 'gallina');
    expect(partida.emparejadas.containsKey('cachorro'), isFalse);

    partida.emparejar('renacuajo', 'rana');
    expect(partida.resultado!.estado, 'cambia');
    partida.emparejar('oruga', 'mariposa');
    partida.emparejar('cachorro', 'perro');
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
  });

  test('Difícil: el tipo de desarrollo se explica y se pasa al siguiente', () {
    final nivel = actividad.nacimiento!.niveles[2];
    final partida = PartidaDesarrollos(nivel: nivel);
    expect(partida.actual.id, 'mariposa');
    partida.elegir('incompleta');
    expect(partida.acertado, isFalse);
    expect(partida.resultado!.frase, contains('pupa'));
    expect(partida.resultado!.gesto, 'pensando');
    partida.elegir('directo');
    expect(partida.resultado!.gesto, 'pista');
    expect(partida.fallidos, {'incompleta', 'directo'});
    // Sin acertar no se pasa al siguiente.
    partida.siguiente();
    expect(partida.actual.id, 'mariposa');
    partida.elegir('completa');
    expect(partida.acertado, isTrue);
    partida.siguiente();
    expect(partida.actual.id, 'saltamontes');
    expect(partida.fallidos, isEmpty);
    expect(partida.resultado, isNull);
    partida.elegir('incompleta');
    partida.siguiente();
    partida.elegir('directo');
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
  });

  test('Difícil separa en tres grupos con las frases de cada uno', () {
    final nacimiento = actividad.nacimiento!;
    final partida = PartidaClasificar(
      nacimiento: nacimiento,
      nivel: nacimiento.niveles[2],
    );
    expect(partida.nidos.map((n) => n.id), [
      'huevo',
      'barriga',
      'ovoviviparo',
    ]);
    partida.seleccionar('tiburon');
    partida.colocar('tiburon', 'barriga');
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.resultado!.frase, contains('dentro de un huevo'));
    partida.colocar('tiburon', 'ovoviviparo');
    expect(partida.resultado!.acierto, isTrue);
    // Los animales de Fácil no entran en esta partida.
    partida.colocar('oso', 'barriga');
    expect(partida.colocados.containsKey('oso'), isFalse);
    for (final id in partida.ids) {
      partida.colocar(id, partida.animal(id).respuesta);
    }
    expect(partida.completa, isTrue);
    expect(partida.enNido('ovoviviparo'), ['tiburon', 'serpiente']);
  });

  test('ningún texto del juego usa palabras prohibidas', () {
    final texto = jsonEncode(
      (contenido()['actividades'] as List).firstWhere(
        (a) => a['id'] == 'nacimiento',
      ),
    ).toLowerCase();
    for (final prohibida in [
      'error',
      'incorrecto',
      'has fallado',
      'mal hecho',
    ]) {
      expect(texto, isNot(contains(prohibida)));
    }
  });

  test('guardar un nivel conserva el resto del progreso', () async {
    SharedPreferences.setMockInitialValues({
      'hechos': ['hogar/camello', 'herbario/facil/completo'],
    });
    final progreso = await Progreso.abrir();
    expect(progreso.nivelesSuperadosDe(actividad), 0);
    expect(progreso.maxNivelesDe(actividad), 3);
    await progreso.marcarNivelJuego(actividad, 'medio');
    final reabierto = await Progreso.abrir();
    expect(reabierto.hecho('hogar/camello'), isTrue);
    expect(reabierto.hecho('herbario/facil/completo'), isTrue);
    expect(reabierto.nivelJuegoHecho(actividad, 'medio'), isTrue);
    expect(reabierto.nivelJuegoHecho(actividad, 'facil'), isFalse);
    expect(reabierto.actividadHecha(actividad), isTrue);
    expect(reabierto.nivelesSuperadosDe(actividad), 1);
    expect(reabierto.fichaDesbloqueada('huevo'), isTrue);
    expect(reabierto.fichaDesbloqueada('renacuajo'), isTrue);
    expect(reabierto.fichaDesbloqueada('mariposa'), isFalse);
    await expectLater(
      reabierto.marcarNivelJuego(actividad, 'inventado'),
      throwsArgumentError,
    );
  });
}
