import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/zona.dart';

class Catalogo {
  const Catalogo({
    required this.zonas,
    required this.fichas,
    required this.actividades,
    this.curiosidades = const {},
    this.enciclopedia = const [],
  });

  final List<Zona> zonas;
  final List<Ficha> fichas;
  final List<Actividad> actividades;

  /// Las curiosidades de cada nivel de cada juego, con la clave
  /// `actividad/nivel`. No se enseñan en el juego, sino en el álbum, con el
  /// cromo que se gana en ese nivel.
  final Map<String, List<CuriosidadJuego>> curiosidades;

  /// Cromos de la Enciclopedia de Natu: temas del temario que no trata ningún
  /// juego. No se ganan jugando, sino en sobres (ver `docs/decisiones.md`), y
  /// no cuentan en los cromos de cada mundo ni en las medallas.
  final List<Ficha> enciclopedia;

  List<Ficha> fichasDe(String zona) {
    return fichas.where((ficha) => ficha.zona == zona).toList();
  }

  List<Actividad> actividadesDe(String zona) {
    return actividades.where((actividad) => actividad.zona == zona).toList();
  }

  static Future<Catalogo> cargar() async {
    final datos = await rootBundle.load('content/catalog.json');
    final texto = utf8.decode(
      datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes),
    );
    return desdeTexto(texto);
  }

  static Catalogo desdeTexto(String texto) {
    final mapa = jsonDecode(texto) as Map<String, dynamic>;
    return Catalogo(
      zonas: (mapa['zonas'] as List)
          .cast<Map<String, dynamic>>()
          .map(Zona.desdeMapa)
          .toList(),
      fichas: (mapa['fichas'] as List)
          .cast<Map<String, dynamic>>()
          .map(Ficha.desdeMapa)
          .toList(),
      actividades: (mapa['actividades'] as List)
          .cast<Map<String, dynamic>>()
          .map(Actividad.desdeMapa)
          .toList(),
      enciclopedia: ((mapa['enciclopedia'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Ficha.desdeMapa)
          .toList(),
      curiosidades: {
        for (final actividad
            in (mapa['actividades'] as List).cast<Map<String, dynamic>>())
          ..._curiosidadesDe(actividad),
      },
    );
  }

  /// Reúne las curiosidades de los niveles de un juego: la del nivel y las de
  /// cada elemento (animal, planta, muestra…) que se juega en él.
  static Map<String, List<CuriosidadJuego>> _curiosidadesDe(
    Map<String, dynamic> actividad,
  ) {
    final id = actividad['id'] as String;
    final tipo = actividad['tipo'] as String;
    final datos = tipo == 'lugar'
        ? actividad
        : actividad[tipo] as Map<String, dynamic>?;
    final niveles = (datos?['niveles'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    // En «¿Huevo o barriga?», los animales del Fácil están fuera del nivel.
    final sueltos = {
      for (final elemento
          in (datos?['animales'] as List? ?? const [])
              .whereType<Map<String, dynamic>>())
        elemento['id']: elemento,
    };
    final resultado = <String, List<CuriosidadJuego>>{};
    for (final nivel in niveles) {
      final lista = <CuriosidadJuego>[];
      void anadir(Map<String, dynamic> elemento, {bool delNivel = false}) {
        final texto = elemento['curiosidad'] as String? ?? '';
        if (texto.isEmpty) return;
        lista.add(
          CuriosidadJuego(
            id: delNivel ? '' : elemento['id'] as String? ?? '',
            titulo: delNivel
                ? ''
                : (elemento['nombre'] ?? elemento['titulo'] ?? '') as String,
            texto: texto,
          ),
        );
      }

      anadir(nivel, delNivel: true);
      for (final valor in nivel.values) {
        if (valor is! List) continue;
        for (final elemento in valor) {
          if (elemento is Map<String, dynamic>) {
            anadir(elemento);
          } else if (sueltos[elemento] case final Map<String, dynamic> suelto) {
            anadir(suelto);
          }
        }
      }
      if (lista.isNotEmpty) resultado['$id/${nivel['id']}'] = lista;
    }
    return resultado;
  }
}

/// Un dato curioso de un juego: del nivel entero (sin título) o de uno de sus
/// elementos.
class CuriosidadJuego {
  const CuriosidadJuego({
    required this.id,
    required this.titulo,
    required this.texto,
  });

  final String id;
  final String titulo;
  final String texto;
}
