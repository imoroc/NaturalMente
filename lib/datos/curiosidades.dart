import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';

/// Las curiosidades de los juegos que se leen en el álbum con el cromo
/// [fichaId].
///
/// Cada nivel da uno o varios cromos (`Progreso.fichasDeNivel`). La curiosidad
/// de un elemento va con el cromo del mismo nombre si el nivel lo da (el
/// camello, con el cromo del camello); si no, y la del nivel entero, van con el
/// primer cromo del nivel.
List<CuriosidadJuego> curiosidadesDeFicha(Catalogo catalogo, String fichaId) {
  final resultado = <CuriosidadJuego>[];
  for (final MapEntry(key: clave, value: lista)
      in catalogo.curiosidades.entries) {
    final [actividad, nivel] = clave.split('/');
    final fichas = Progreso.fichasDeNivel(actividad, nivel);
    if (!fichas.contains(fichaId)) continue;
    for (final curiosidad in lista) {
      final destino = fichas.contains(curiosidad.id)
          ? curiosidad.id
          : fichas.first;
      if (destino == fichaId) resultado.add(curiosidad);
    }
  }
  return resultado;
}
