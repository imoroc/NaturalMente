import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'todos los textos visibles del catálogo tienen traducción al inglés',
    () {
      final catalogo = jsonDecode(
        File('content/catalog.json').readAsStringSync(),
      );
      final traducciones = jsonDecode(
        File('content/en.json').readAsStringSync(),
      ) as Map<String, dynamic>;

      // Estos campos almacenan identificadores, no texto que se muestre.
      const camposTecnicos = {
        'id',
        'numero',
        'postura',
        'zona',
        'tipo',
        'respuesta',
        'medalla',
        'preguntaAdaptacion',
        'correcta',
        'orden',
        'nivel',
        'dibujo',
        'icono',
        'clase',
        'color',
        'widget',
        'mecanica',
        'mecanicaId',
        'animales',
        'despistes',
        'partes',
        'contenedor',
        'habitat',
        'medida',
        'ser',
        'de',
        'a',
        'recurso',
        'papel',
        'pruebas',
        'valor',
        'celulas',
        'alimento',
        'reino',
        'cambio',
        'candidatos',
        'tramo',
        'herramienta',
        'planta',
        'fase',
        'montaje',
        'meta',
        'acabado',
        'problema',
        'escena',
        'hora',
        'momento',
        'medidor',
        'despertar',
        'desde',
        'hasta',
        'lado',
        'respuestasColor',
        'actividad',
        'lugar',
        'cargaInicial',
        'entran',
        'salen',
        'organo',
        'carga',
        'hacia',
        'estimulo',
        'prueba',
        'siguiente',
        'grupo',
      };

      final sinTraduccion = <String>{};

      void revisar(dynamic valor, [String campo = '']) {
        if (valor is String) {
          if (valor.isEmpty || camposTecnicos.contains(campo)) return;
          final existeExacta = traducciones.containsKey(valor);
          final existeSinMayusculas = traducciones.keys.any(
            (clave) => clave.toLowerCase() == valor.toLowerCase(),
          );
          if (!existeExacta && !existeSinMayusculas) {
            sinTraduccion.add(valor);
          }
          return;
        }
        if (valor is List) {
          for (final elemento in valor) {
            revisar(elemento, campo);
          }
          return;
        }
        if (valor is Map) {
          for (final entrada in valor.entries) {
            if (!camposTecnicos.contains(entrada.key)) {
              revisar(entrada.value, entrada.key.toString());
            }
          }
        }
      }

      revisar(catalogo);
      expect(
        sinTraduccion,
        isEmpty,
        reason: 'Faltan traducciones para: ${sinTraduccion.join(' | ')}',
      );
    },
  );

  test('las plantillas de mensajes dinámicos del juego están traducidas', () {
    final traducciones = jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    const plantillas = [
      '¡Ñam! Mordisco {0} de {1}. Sigue masticando.',
      '{0} Semillas',
      'Racha: 1 día',
      'Racha: {0} días',
      '1 Semilla',
      'Bote: {0}',
      '• Tallo: {0}',
      '• Al viento: {0}',
      'Corazón ({0} latidos/min)',
      'Pulmones y árbol bronquial ({0} resp/min)',
      'Espécimen por descubrir · {0}',
      'Cómo conseguirlo: {0}',
      'O₂ {0} %',
      'O₂: {0} %',
      '⚡ Glucosa {0} mg/dL',
      '💧 Riñón {0} mL/h',
      '♥ {0} LPM',
      '≈ {0} RPM',
      'Falta preparar {0}.',
      'Zona {0}',
      'Consultar {0}',
      'Cuerpo con el aparato digestivo. La manzana está en: {0}',
      'El reto diario se juega una vez al día. Si te equivocas de nivel antes de terminarlo, podrás volver atrás para cambiarlo.',
    ];

    for (final plantilla in plantillas) {
      expect(
        traducciones[plantilla],
        isA<String>(),
        reason: 'Falta la traducción de la plantilla: $plantilla',
      );
    }
  });

  test('las fichas tienen traducción para todos los campos enciclopédicos visibles', () {
    final traducciones = jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final catalogo = jsonDecode(
      File('content/catalog.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final fichas = catalogo['fichas'] as List<dynamic>;

    for (final entrada in fichas) {
      final id = entrada['id'] as String;
      final ficha = DatosEnciclopedicosFicha.de(id);
      for (final texto in [
        ficha.clasificacion,
        ficha.habitatOSistema,
        ficha.locomocionOFuncion,
        ficha.alimentacionOProceso,
        ficha.datoCientifico,
      ]) {
        expect(
          traducciones[texto],
          isA<String>(),
          reason: 'Falta traducir el campo visible "$texto" de la ficha $id.',
        );
      }
    }
  });

  test('los textos visibles añadidos fuera del catálogo están traducidos', () {
    final traducciones = jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    const textos = [
      'Arrastra para inclinar',
      'Latón',
      'Nácar especial',
      'El reto diario se juega una vez al día. Si te equivocas de nivel antes de terminarlo, podrás volver atrás para cambiarlo.',
      'Semilla',
      'Semillas',
      '{0} Semilla',
      'Tres partes con dibujo',
      'Cinco partes con dibujo',
      'Mi curso',
      '1º',
      '2º',
      '3º',
      '4º',
      '5º',
      '6º',
      '1º de primaria',
      '2º de primaria',
      '3º de primaria',
      '4º de primaria',
      '5º de primaria',
      '6º de primaria',
      'de primaria',
      'No se ha podido guardar el curso. Inténtalo de nuevo.',
      'Te recomendaremos el nivel Fácil. Puedes jugar todos.',
      'Te recomendaremos el nivel Medio. Puedes jugar todos.',
      'Te recomendaremos el nivel Difícil. Puedes jugar todos.',
      'Elige tu curso y te recomendaremos un nivel.',
      'Recomendado para ti',
      'Atrás',
      'Saltar',
      '¡A jugar!',
      '¡Hola! Soy Natu',
      'Vamos a explorar la naturaleza, el cuerpo humano y los animales jugando.',
      'Toca un mundo del mapa para ver sus juegos.',
      'Gana cromos y semillas',
      'Cada nivel que superas te da cromos para tu álbum.',
      'Con las semillas puedes vestir a Natu en su armario.',
      '¿En qué curso estás?',
      'Así te recomiendo el nivel de cada juego.',
      'Puedes jugar todos los niveles.',
      'Podrás cambiarlo en Ajustes de Natu.',
    ];
    for (final texto in textos) {
      expect(
        traducciones[texto],
        isA<String>(),
        reason: 'Falta la traducción del texto visible "$texto".',
      );
    }
  });

  test(
    'las frases compuestas conservan el punto y traducen sus dos partes',
    () async {
      SharedPreferences.setMockInitialValues({'idioma': 'en'});
      final preferencias = await SharedPreferences.getInstance();
      final idioma = Idioma(preferencias, {
        'La flor': 'The flower',
        'El fruto': 'The fruit',
      });
      expect(idioma.traducir('La flor • El fruto.'), 'The flower • The fruit.');
    },
  );
}
