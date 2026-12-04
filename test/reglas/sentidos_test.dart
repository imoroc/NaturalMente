import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/sentidos.dart';
import 'package:naturalmente/reglas/sentidos.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'sentidos');
  final niveles = actividad.sentidos!.niveles;
  NivelSentidos nivel(String id) => niveles.firstWhere((n) => n.id == id);

  /// Resuelve el paso actual con la respuesta buena.
  void acertar(PartidaSentidos p) {
    if (p.paso.tipo == 'experimento') p.probar();
    if (p.paso.porPartes) {
      for (final o in p.paso.orden) {
        p.responder(o);
      }
    } else {
      p.responder(p.paso.respuesta);
    }
  }

  void avanzarHasta(PartidaSentidos p, String id) {
    while (p.paso.id != id) {
      acertar(p);
      p.siguiente();
    }
  }

  test('«Los cinco sentidos» pasa a ser un laboratorio y conserva su id', () {
    expect(actividad.tipo, 'sentidos');
    expect(actividad.zona, 'cuerpo');
    expect(niveles.map((n) => n.curso), ['1º-2º', '3º-4º', '5º-6º']);
    Set<String> pruebas(String id) => {
      for (final p in nivel(id).pasos)
        if (p.tipo == 'experimento') p.prueba,
    };
    expect(pruebas('medio'), {'nariz-tapada', 'dos-puntos'});
    expect(pruebas('dificil'), {'regla', 'punto-ciego'});
  });

  group('Fácil: detective con antifaz', () {
    test('con el antifaz, los ojos no sirven y se dice por qué', () {
      final p = PartidaSentidos(nivel: nivel('facil'));
      expect(p.paso.antifaz, isTrue);
      expect(p.responder('codo'), isNull, reason: 'No es un sentido');
      final ojos = p.responder('vista')!;
      expect(ojos.acierto, isFalse);
      expect(ojos.frase, p.paso.frases['vista']);
      expect(p.responder('olfato')!.frase, endsWith(p.paso.pista));
      expect(p.completaria('oido'), isTrue);
      expect(p.responder('oido')!.acierto, isTrue);
    });

    test('sin antifaz, el arcoíris se ve y el nivel se despide', () {
      final p = PartidaSentidos(nivel: nivel('facil'));
      avanzarHasta(p, 'arcoiris');
      expect(p.paso.antifaz, isFalse);
      expect(p.responder('vista')!.acierto, isTrue);
      while (!p.completa) {
        p.siguiente();
        acertar(p);
      }
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  group('Medio: los sentidos nos avisan', () {
    test('no se contesta sin hacer la prueba, y hacerla no se evalúa', () {
      final p = PartidaSentidos(nivel: nivel('medio'));
      avanzarHasta(p, 'nariz-tapada');
      expect(p.responder('olfato'), isNull);
      expect(p.completaria('olfato'), isFalse);
      expect(p.probar(), isTrue);
      expect(p.probar(), isFalse, reason: 'Ya está probada');
      expect(p.resultado, isNull, reason: 'Probar no es acertar ni fallar');
      expect(p.responder('iguales')!.acierto, isFalse);
      expect(p.responder('olfato')!.acierto, isTrue);
      p.siguiente();
      expect(p.probado, isFalse, reason: 'Cada prueba empieza de nuevo');
    });

    test('la yema del dedo nota dos puntas muy juntas; la espalda, no', () {
      expect(puntasNotadas('yema', 5), 2);
      expect(puntasNotadas('palma', 5), 1);
      expect(puntasNotadas('espalda', 30), 1);
      expect(puntasNotadas('espalda', 50), 2);
      final umbrales = umbralDosPuntos.values.toList();
      expect(umbrales, orderedEquals([...umbrales]..sort()));
    });
  });

  group('Difícil: rápido como un reflejo', () {
    test('la regla cae como en la realidad', () {
      expect(caidaRegla(0), 0);
      // En 0,2 s cae unos 20 cm, lo normal al atraparla.
      expect(caidaRegla(.2), closeTo(19.6, .01));
      expect(tiempoCaida(caidaRegla(.17)), closeTo(.17, 1e-9));
      expect(tiempoCaida(0), 0);
    });

    test('el aviso de la regla pasa por el cerebro; el reflejo, no', () {
      final p = PartidaSentidos(nivel: nivel('dificil'));
      avanzarHasta(p, 'camino-regla');
      expect(p.responder('cerebro')!.estado, 'mal');
      expect(p.tocadas, isEmpty);
      expect(p.responder('ojo')!.estado, 'parcial');
      expect(p.responder('ojo'), isNull, reason: 'Ya está tocado');
      expect(p.responder('medula')!.estado, 'mal');
      expect(p.responder('cerebro')!.estado, 'parcial');
      expect(p.responder('medula')!.estado, 'parcial');
      expect(p.completaria('musculo'), isTrue);
      expect(p.responder('musculo')!.acierto, isTrue);

      p.siguiente();
      expect(p.paso.reflejo, isTrue);
      expect(p.responder('piel')!.estado, 'parcial');
      final cerebro = p.responder('cerebro')!;
      expect(cerebro.estado, 'mal');
      expect(cerebro.frase, p.paso.frases['cerebro']);
      p.responder('medula');
      expect(p.responder('musculo')!.acierto, isTrue);
    });

    test('al terminar se despide', () {
      final p = PartidaSentidos(nivel: nivel('dificil'));
      while (!p.completa) {
        acertar(p);
        p.siguiente();
      }
      expect(p.progreso, 1);
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  test('un reflejo que sube al cerebro no se carga', () {
    final dificil = nivel('dificil');
    final reflejo = dificil.pasos.firstWhere((p) => p.reflejo);
    PasoSentidos copia(PasoSentidos p) => p != reflejo
        ? p
        : PasoSentidos(
            id: p.id,
            tipo: p.tipo,
            pregunta: p.pregunta,
            bien: p.bien,
            mal: p.mal,
            pista: p.pista,
            parcial: p.parcial,
            reflejo: true,
            orden: const ['piel', 'medula', 'cerebro', 'musculo'],
          );
    expect(
      () => LaboratorioSentidos(
        niveles: [
          nivel('facil'),
          nivel('medio'),
          NivelSentidos(
            id: dificil.id,
            nombre: dificil.nombre,
            curso: dificil.curso,
            resumen: dificil.resumen,
            intro: dificil.intro,
            despedida: dificil.despedida,
            pasos: [for (final p in dificil.pasos) copia(p)],
          ),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('con el antifaz puesto no se puede ver nada', () {
    final facil = nivel('facil');
    final primero = facil.pasos.first;
    expect(
      () => LaboratorioSentidos(
        niveles: [
          NivelSentidos(
            id: facil.id,
            nombre: facil.nombre,
            curso: facil.curso,
            resumen: facil.resumen,
            intro: facil.intro,
            despedida: facil.despedida,
            pasos: [
              PasoSentidos(
                id: primero.id,
                tipo: 'organo',
                pregunta: primero.pregunta,
                bien: primero.bien,
                mal: primero.mal,
                pista: primero.pista,
                estimulo: 'arcoiris',
                antifaz: true,
                respuesta: 'vista',
              ),
              ...facil.pasos.skip(1),
            ],
          ),
          nivel('medio'),
          nivel('dificil'),
        ],
      ),
      throwsArgumentError,
    );
  });
}
