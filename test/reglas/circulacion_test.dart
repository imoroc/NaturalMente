import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/circulacion.dart';
import 'package:naturalmente/reglas/circulacion.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'organos');
  final niveles = actividad.circulacion!.niveles;
  NivelSangre nivel(String id) => niveles.firstWhere((n) => n.id == id);

  /// Resuelve el paso actual con la respuesta buena.
  void acertar(PartidaSangre p) {
    if (p.paso.tipo == 'parada') {
      for (final s in [...p.paso.salen, ...p.paso.entran]) {
        p.mover(s);
      }
    } else {
      p.responder(p.paso.respuesta);
    }
  }

  /// Avanza hasta el primer paso que cumple [condicion].
  void avanzarHasta(PartidaSangre p, bool Function(PasoSangre) condicion) {
    while (!condicion(p.paso)) {
      acertar(p);
      p.siguiente();
    }
  }

  test('«El viaje de la sangre» sustituye a «Cada órgano, su trabajo» '
      'conservando su id', () {
    expect(actividad.tipo, 'circulacion');
    expect(actividad.zona, 'cuerpo');
    expect(niveles.map((n) => n.curso), ['1º-2º', '3º-4º', '5º-6º']);
    Set<String> tipos(String id) => nivel(id).pasos.map((p) => p.tipo).toSet();
    expect(tipos('facil'), {'buscar', 'ritmo', 'pregunta'});
    expect(tipos('medio'), {'ruta', 'parada', 'diafragma'});
    expect(tipos('dificil'), {'parada', 'aparato', 'pregunta'});
    expect(
      nivel('dificil').pasos
          .where((p) => p.tipo == 'parada')
          .map((p) => p.lugar),
      containsAll(['pulmones', 'intestino', 'rinon', 'musculo']),
      reason: 'La sangre pasa por los cuatro aparatos de la nutrición',
    );
  });

  group('Fácil: escucha tu corazón', () {
    test('el corazón se oye en el pecho y late según lo que se hace', () {
      final p = PartidaSangre(nivel: nivel('facil'));
      expect(p.paso.tipo, 'buscar');
      expect(p.responder('tobillo'), isNull, reason: 'No es una zona');
      final barriga = p.responder('barriga')!;
      expect(barriga.acierto, isFalse);
      expect(barriga.frase, p.paso.frases['barriga']);
      expect(
        p.responder('cabeza')!.frase,
        endsWith(p.paso.pista),
        reason: 'Al segundo fallo llega la pista',
      );
      expect(p.responder('pecho')!.acierto, isTrue);
      expect(p.responder('pecho'), isNull, reason: 'Ya está hecho');
      p.siguiente();
      while (p.paso.tipo == 'ritmo') {
        expect(
          p.paso.respuesta,
          actividadesCorazon[p.paso.actividad],
          reason: 'Dormido late despacio y corriendo, muy deprisa',
        );
        acertar(p);
        p.siguiente();
      }
    });
  });

  group('Medio: el circuito', () {
    test('en los pulmones el oxígeno y el CO₂ cruzan la pared y el glóbulo '
        'rojo cambia de color', () {
      final p = PartidaSangre(nivel: nivel('medio'));
      expect(p.conOxigeno, isFalse, reason: 'Sale oscuro del corazón');
      expect(p.lugar, 'corazon');
      expect(p.responder('musculo')!.acierto, isFalse);
      expect(p.lugar, 'corazon', reason: 'Un fallo no lo mueve');
      expect(p.responder('pulmones')!.acierto, isTrue);
      expect(p.lugar, 'pulmones');
      p.siguiente();

      expect(p.paso.tipo, 'parada');
      expect(p.carga, {'co2'}, reason: 'En la sangre');
      expect(p.enOrgano, {'o2'}, reason: 'En el aire de los pulmones');
      expect(p.mover('nutrientes'), isNull, reason: 'No está en ningún lado');
      expect(p.mover('o2')!.estado, 'parcial', reason: 'Falta el CO₂');
      expect(p.conOxigeno, isTrue);
      expect(p.hecho, isFalse);
      expect(p.mover('o2'), isNull, reason: 'Ya ha cruzado');
      expect(p.mover('co2')!.acierto, isTrue);
      expect(p.carga, {'o2'});
      expect(p.enOrgano, {'co2'}, reason: 'Sale al aire para echarlo');
      p.siguiente();

      avanzarHasta(p, (paso) => paso.tipo == 'diafragma');
      expect(p.conOxigeno, isFalse, reason: 'El músculo se queda el oxígeno');
      expect(p.carga, {'co2'});
    });

    test('el diafragma baja al coger aire y sube al echarlo', () {
      final p = PartidaSangre(nivel: nivel('medio'));
      avanzarHasta(p, (paso) => paso.tipo == 'diafragma');
      expect(p.paso.fase, 'inspirar');
      expect(p.responder('arriba')!.acierto, isFalse);
      expect(p.responder('abajo')!.acierto, isTrue);
      p.siguiente();
      expect(p.paso.fase, 'espirar');
      expect(p.responder('arriba')!.acierto, isTrue);
      expect(p.completa, isTrue);
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  group('Difícil: todos en equipo', () {
    test('en los pulmones los desechos no cruzan la pared', () {
      final p = PartidaSangre(nivel: nivel('dificil'));
      final desechos = p.mover('desechos')!;
      expect(desechos.estado, 'mal');
      expect(desechos.frase, p.paso.frases['desechos']);
      expect(p.carga, contains('desechos'));
    });

    test('el riñón se queda con los desechos y deja pasar lo demás', () {
      final p = PartidaSangre(nivel: nivel('dificil'));
      avanzarHasta(p, (paso) => paso.lugar == 'rinon');
      expect(p.paso.tipo, 'parada');
      expect(p.carga, {'o2', 'nutrientes', 'desechos'});
      expect(p.enOrgano, isEmpty);
      expect(p.mover('co2'), isNull, reason: 'No está en ningún lado');
      expect(p.mover('nutrientes')!.acierto, isFalse);
      expect(p.carga, contains('nutrientes'), reason: 'Un fallo no la mueve');
      expect(p.mover('desechos')!.acierto, isTrue);
      expect(p.carga, {'o2', 'nutrientes'});
      expect(p.enOrgano, {'desechos'});
      p.siguiente();
      expect(p.paso.tipo, 'aparato');
      expect(p.responder('digestivo')!.acierto, isFalse);
      expect(p.responder('excretor')!.acierto, isTrue);
    });

    test('en el músculo cruzan cuatro cosas: hasta la última no hay '
        'acierto', () {
      final p = PartidaSangre(nivel: nivel('dificil'));
      avanzarHasta(p, (paso) => paso.lugar == 'musculo');
      expect(p.enOrgano, {'co2', 'desechos'});
      final primera = p.mover('desechos')!;
      expect(primera.acierto, isFalse);
      expect(primera.estado, 'parcial');
      expect(p.aMedias, isTrue);
      expect(p.hecho, isFalse);
      expect(p.mover('desechos'), isNull, reason: 'Ya ha cruzado');
      expect(p.mover('o2')!.estado, 'parcial');
      expect(p.mover('nutrientes')!.estado, 'parcial');
      expect(p.mover('co2')!.acierto, isTrue);
      expect(p.carga, {'co2', 'desechos'});
      expect(p.enOrgano, {'o2', 'nutrientes'});
      expect(p.conOxigeno, isFalse);
    });

    test('al terminar se despide', () {
      final p = PartidaSangre(nivel: nivel('dificil'));
      while (!p.completa) {
        acertar(p);
        p.siguiente();
      }
      expect(p.progreso, 1);
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  test('un viaje en el que sale lo que la sangre no lleva no se carga', () {
    final dificil = nivel('dificil');
    expect(
      () => Circulacion(
        niveles: [
          nivel('facil'),
          nivel('medio'),
          NivelSangre(
            id: dificil.id,
            nombre: dificil.nombre,
            curso: dificil.curso,
            resumen: dificil.resumen,
            intro: dificil.intro,
            despedida: dificil.despedida,
            sustancias: dificil.sustancias,
            aparatos: dificil.aparatos,
            cargaInicial: const ['desechos'],
            pasos: dificil.pasos,
          ),
        ],
      ),
      throwsArgumentError,
    );
  });
}
