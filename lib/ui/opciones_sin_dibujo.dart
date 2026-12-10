import 'package:naturalmente/ui/dibujos_vivo.dart';

/// Tarjetas de clasificar que no llevan dibujo.
///
/// Sus dibujos eran ejemplos del propio juego (el lobo en «Carnívoro», la
/// zanahoria en «Raíz», el árbol en «Está vivo»…), así que bastaba con buscar
/// la misma imagen que la pregunta. La tarjeta enseña solo el nombre.
bool opcionSinDibujo(String id) =>
    const [
      'dieta-',
      'adaptacion-',
      'huella-',
      'grupo-',
      'vert-',
      'inv-',
      'flor-',
      'viaje-',
      'planta-',
      'arbol-',
      'hoja-',
      'bosque-',
      'huerta-',
      'huerto-',
      'recurso-',
      'proceso-',
      'parte-',
      'tubo-',
      'poro-',
      'temp-',
    ].any(id.startsWith) ||
    idsSitiosVivo.contains(id);
