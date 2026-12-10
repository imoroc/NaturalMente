import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `content/en.json` usa el texto español completo como clave. Si alguien
/// cambia una frase en español y no su traducción, la clave vieja se queda
/// huérfana y la frase nueva sale sin traducir. Esta prueba detecta lo primero
/// (las pruebas de `traducciones_test.dart` detectan lo segundo).
///
/// Una clave se da por usada si aparece en el catálogo o en un literal de
/// `lib/` o `test/`, directamente o por las mismas composiciones que acepta
/// `Idioma.traducir`: mayúsculas, plantillas `{n}`, «Respuesta. Pista»,
/// listas numeradas, puntuación final y separadores (` · `, ` • `, saltos de
/// línea y comas). Las cadenas con interpolación (`$x`) cuentan como patrón.
void main() {
  test('en.json no tiene traducciones huérfanas', () {
    final traducciones = jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final claves = traducciones.keys.toSet();
    final porMinusculas = {for (final k in claves) k.toLowerCase(): k};

    final textos = <String>{};
    void recorrer(Object? nodo) {
      if (nodo is Map) {
        nodo.values.forEach(recorrer);
      } else if (nodo is List) {
        nodo.forEach(recorrer);
      } else if (nodo is String) {
        textos.add(nodo);
      }
    }

    recorrer(jsonDecode(File('content/catalog.json').readAsStringSync()));

    final patrones = <RegExp>[];
    final literal = RegExp(
      r"'((?:[^'\\\n]|\\.)*)'"
      r'|"((?:[^"\\\n]|\\.)*)"',
    );
    final interpolacion = RegExp(r'\$\{[^}]*\}|\$\w+');
    final fuentes = [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('test').listSync(recursive: true),
    ].whereType<File>().where((f) => f.path.endsWith('.dart'));
    for (final archivo in fuentes) {
      // Une los literales partidos en varias líneas ('a' 'b').
      final codigo = archivo.readAsStringSync().replaceAll(
        RegExp(r"'\s*\n\s*'"),
        '',
      );
      for (final m in literal.allMatches(codigo)) {
        final texto = (m.group(1) ?? m.group(2)!)
            .replaceAll(r"\'", "'")
            .replaceAll(r'\"', '"')
            .replaceAll(r'\n', '\n');
        if (texto.contains(r'$')) {
          final partes = texto.split(interpolacion);
          if (partes.fold<int>(0, (n, p) => n + p.length) >= 3) {
            patrones.add(
              RegExp(
                '^${partes.map(RegExp.escape).join('.+')}\$',
                dotAll: true,
              ),
            );
          }
          for (final p in partes) {
            if (p.trim().isNotEmpty) textos.add(p.trim());
          }
        }
        textos.add(texto);
      }
    }

    final usadas = <String>{};
    final puntoYSigue = RegExp(r'\. ');
    final numerada = RegExp(r'^(\d+)\. (.+)$', dotAll: true);
    final puntuacionFinal = RegExp(r'[.!?;:]+$');
    void marcar(String texto, [int profundidad = 0]) {
      if (profundidad > 4 || texto.isEmpty) return;
      if (claves.contains(texto)) {
        usadas.add(texto);
        return;
      }
      final minusculas = porMinusculas[texto.toLowerCase()];
      if (minusculas != null) {
        usadas.add(minusculas);
        return;
      }
      for (final m in puntoYSigue.allMatches(texto)) {
        final cabeza = texto.substring(0, m.start + 1);
        if (claves.contains(cabeza)) {
          usadas.add(cabeza);
          marcar(texto.substring(m.start + 2), profundidad + 1);
        }
      }
      final numero = numerada.firstMatch(texto);
      if (numero != null) marcar(numero.group(2)!, profundidad + 1);
      final final_ = puntuacionFinal.firstMatch(texto);
      if (final_ != null && final_.start > 0) {
        marcar(texto.substring(0, final_.start), profundidad + 1);
      }
      for (final separador in const [' · ', ' • ', '\n', ', ']) {
        if (texto.contains(separador)) {
          for (final parte in texto.split(separador)) {
            marcar(parte, profundidad + 1);
          }
        }
      }
    }

    textos.forEach(marcar);
    // Las plantillas con huecos {n} se rellenan en tiempo de ejecución.
    usadas.addAll(claves.where((k) => k.contains('{')));
    final huerfanas = [
      for (final k in claves)
        if (!usadas.contains(k) && !patrones.any((p) => p.hasMatch(k))) k,
    ];

    expect(
      huerfanas,
      isEmpty,
      reason:
          'Estas claves de content/en.json ya no se usan. Si has cambiado el '
          'texto español, cambia también la clave; si no, bórralas.',
    );
  });
}
