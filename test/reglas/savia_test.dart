import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/savia.dart';
import 'package:naturalmente/reglas/savia.dart';

void main() {
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  final actividad = catalogo.actividades.firstWhere((a) => a.id == 'savia');
  final niveles = actividad.savia!.niveles;
  NivelSavia nivel(String id) => niveles.firstWhere((n) => n.id == id);

  /// Resuelve el paso actual con la respuesta buena.
  void acertar(PartidaSavia p) {
    if (p.paso.tipo == 'corte') {
      p.esperar();
      p.cortar();
    }
    if (p.paso.porPartes) {
      for (final o in p.paso.orden) {
        p.responder(o);
      }
    } else {
      p.responder(p.paso.respuesta);
    }
  }

  void avanzarHasta(PartidaSavia p, String tipo) {
    while (p.paso.tipo != tipo) {
      acertar(p);
      p.siguiente();
    }
  }

  test('«El viaje de la savia» pasa de clasificar a experimentos y conserva '
      'su id', () {
    expect(actividad.tipo, 'savia');
    expect(actividad.zona, 'invernadero');
    expect(niveles.map((n) => n.curso), ['1º-2º', '3º-4º', '5º-6º']);
    Set<String> tipos(String id) => nivel(id).pasos.map((p) => p.tipo).toSet();
    expect(tipos('facil'), containsAll(['regar', 'camino', 'prediccion']));
    expect(tipos('medio'), containsAll(['corte', 'prediccion', 'bolsas']));
    expect(
      tipos('dificil'),
      containsAll(['tejido', 'vasos', 'prediccion', 'gases', 'pregunta']),
    );
  });

  test('las preguntas de texto se contestan mirando lo que se acaba de '
      'hacer', () {
    for (final n in niveles) {
      for (final p in n.pasos.where((p) => p.tipo == 'pregunta')) {
        expect(escenasPregunta, contains(p.escena), reason: p.id);
      }
    }
  });

  group('Fácil: la planta tiene sed', () {
    test('se riega la tierra, no las hojas', () {
      final p = PartidaSavia(nivel: nivel('facil'));
      expect(p.paso.tipo, 'regar');
      expect(p.responder('maceta'), isNull, reason: 'No es una zona');
      final hojas = p.responder('hojas')!;
      expect(hojas.acierto, isFalse);
      expect(hojas.frase, p.paso.frases['hojas']);
      expect(
        p.responder('tallo')!.frase,
        endsWith(p.paso.pista),
        reason: 'Al segundo fallo llega la pista',
      );
      expect(p.completaria('tierra'), isTrue);
      expect(p.responder('tierra')!.acierto, isTrue);
      expect(p.responder('tierra'), isNull, reason: 'Ya está hecho');
    });

    test('el agua se sigue de la raíz a las hojas, en orden', () {
      final p = PartidaSavia(nivel: nivel('facil'));
      avanzarHasta(p, 'camino');
      final hojas = p.responder('hojas')!;
      expect(hojas.estado, 'mal');
      expect(hojas.frase, p.paso.frases['hojas']);
      expect(p.tocadas, isEmpty, reason: 'Un toque fuera de orden no cuenta');
      expect(p.responder('raiz')!.estado, 'parcial');
      expect(p.responder('raiz'), isNull, reason: 'Ya está tocada');
      expect(p.completaria('hojas'), isFalse, reason: 'Antes va el tallo');
      expect(p.responder('tallo')!.estado, 'parcial');
      expect(p.completaria('hojas'), isTrue);
      expect(p.responder('hojas')!.acierto, isTrue);
      expect(p.tocadas, ['raiz', 'tallo', 'hojas']);
    });

    test('el clavel blanco se tiñe y el nivel se despide', () {
      final p = PartidaSavia(nivel: nivel('facil'));
      avanzarHasta(p, 'prediccion');
      expect(p.paso.escena, 'clavel');
      expect(p.responder('marchito')!.acierto, isFalse);
      expect(p.responder('tenido')!.acierto, isTrue);
      while (!p.completa) {
        p.siguiente();
        acertar(p);
      }
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  group('Medio: detectives del agua', () {
    test('primero se espera a que suba el color, luego se corta el apio y '
        'solo entonces se contesta; nada de eso se evalúa', () {
      final p = PartidaSavia(nivel: nivel('medio'));
      expect(p.paso.tipo, 'corte');
      expect(p.responder('tubos'), isNull, reason: 'Todavía no se ve el corte');
      expect(p.cortar(), isFalse, reason: 'Aún no ha subido el color');
      expect(p.esperar(), isTrue);
      expect(p.esperar(), isFalse, reason: 'Ya ha pasado la noche');
      expect(p.responder('tubos'), isNull, reason: 'Todavía no se ve el corte');
      expect(p.cortado, isFalse);
      expect(p.cortar(), isTrue);
      expect(p.cortar(), isFalse, reason: 'Ya está cortado');
      expect(p.resultado, isNull, reason: 'Cortar no es acertar ni fallar');
      expect(p.responder('sucio')!.acierto, isFalse);
      expect(p.responder('tubos')!.acierto, isTrue);
      p.siguiente();
      expect(p.cortado, isFalse, reason: 'Cada paso empieza de nuevo');
      expect(p.esperado, isFalse);
    });

    test('la bolsa al sol es la que más se empaña', () {
      final p = PartidaSavia(nivel: nivel('medio'));
      avanzarHasta(p, 'bolsas');
      expect(p.responder('sin-hojas')!.frase, p.paso.frases['sin-hojas']);
      expect(p.responder('sol')!.acierto, isTrue);
    });
  });

  group('Difícil: dos savias, dos caminos', () {
    test('en el corte de la rama, el agua va por la madera y el azúcar, por '
        'la corteza', () {
      final p = PartidaSavia(nivel: nivel('dificil'));
      expect(p.paso.tipo, 'tejido');
      expect(p.paso.carga, 'agua');
      final medula = p.responder('medula')!;
      expect(medula.acierto, isFalse);
      expect(medula.frase, p.paso.frases['medula']);
      expect(p.completaria('madera'), isTrue);
      expect(p.responder('madera')!.acierto, isTrue);
      p.siguiente();
      expect(p.paso.carga, 'azucar');
      expect(p.responder('madera')!.acierto, isFalse);
      expect(p.responder('corteza')!.acierto, isTrue);
    });

    test('el agua sube por los vasos leñosos y el azúcar, por los '
        'liberianos', () {
      final p = PartidaSavia(nivel: nivel('dificil'));
      avanzarHasta(p, 'vasos');
      for (final paso in nivel(
        'dificil',
      ).pasos.where((x) => x.tipo == 'vasos')) {
        expect(
          paso.respuesta,
          paso.carga == 'agua' ? 'xilema' : 'floema',
          reason: paso.id,
        );
      }
      expect(p.paso.carga, 'agua');
      expect(p.responder('floema')!.acierto, isFalse);
      expect(p.responder('xilema')!.acierto, isTrue);
    });

    test('de día la hoja toma CO₂ y suelta O₂; de noche, al revés', () {
      final p = PartidaSavia(nivel: nivel('dificil'));
      avanzarHasta(p, 'gases');
      expect(p.paso.momento, 'dia');
      expect(p.responder('o2-entra')!.estado, 'mal');
      expect(p.responder('o2-sale')!.estado, 'parcial');
      expect(p.completaria('co2-entra'), isTrue);
      expect(p.responder('co2-entra')!.acierto, isTrue);
      p.siguiente();
      expect(p.paso.momento, 'noche');
      expect(p.responder('co2-entra')!.frase, p.paso.frases['co2-entra']);
      expect(p.responder('co2-sale')!.estado, 'parcial');
      expect(p.responder('o2-entra')!.acierto, isTrue);
    });

    test('al terminar se despide', () {
      final p = PartidaSavia(nivel: nivel('dificil'));
      while (!p.completa) {
        acertar(p);
        p.siguiente();
      }
      expect(p.progreso, 1);
      expect(p.resultado!.frase, endsWith(p.nivel.despedida));
    });
  });

  test('una savia que va por vasos que no son los suyos no se carga', () {
    final dificil = nivel('dificil');
    final vasos = dificil.pasos.firstWhere((p) => p.tipo == 'vasos');
    expect(
      () => LaboratorioSavia(
        niveles: [
          nivel('facil'),
          nivel('medio'),
          NivelSavia(
            id: dificil.id,
            nombre: dificil.nombre,
            curso: dificil.curso,
            resumen: dificil.resumen,
            intro: dificil.intro,
            despedida: dificil.despedida,
            pasos: [
              PasoSavia(
                id: vasos.id,
                tipo: 'vasos',
                pregunta: vasos.pregunta,
                bien: vasos.bien,
                mal: vasos.mal,
                pista: vasos.pista,
                carga: 'agua',
                desde: 'raiz',
                hacia: 'hojas',
                respuesta: 'floema',
              ),
              ...dificil.pasos.where((p) => p.id != vasos.id),
            ],
          ),
        ],
      ),
      throwsArgumentError,
    );
  });
}
