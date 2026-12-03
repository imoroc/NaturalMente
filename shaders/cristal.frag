// Cuarzo violeta del marco de los cromos épicos.
//
// Cada píxel lee la orientación de su faceta en un mapa de normales y se
// ilumina con la luz de la carta: brillo difuso, reflejo especular nítido,
// un segundo reflejo "dentro" del cristal (la luz rebotada) y el tornasol
// del cuarzo aura en las caras que miran a la luz. Al inclinar la carta la
// luz se mueve de forma continua y los brillos recorren las facetas.
#include <flutter/runtime_effect.glsl>

uniform vec2 uTamano;   // tamaño de la carta en píxeles lógicos
uniform vec2 uLuz;      // dirección hacia la luz en el plano de la carta
uniform vec2 uFoco;     // punto de la carta donde da la luz (en píxeles)
uniform sampler2D uNormales;

out vec4 fragColor;

vec3 tornasol(float t) {
  // Dorado, azul hielo, rosa y lila, en bucle.
  vec3 a = vec3(1.00, 0.83, 0.42);
  vec3 b = vec3(0.50, 0.85, 1.00);
  vec3 c = vec3(1.00, 0.48, 0.88);
  vec3 d = vec3(0.71, 0.55, 1.00);
  t = fract(t) * 4.0;
  if (t < 1.0) return mix(a, b, t);
  if (t < 2.0) return mix(b, c, t - 1.0);
  if (t < 3.0) return mix(c, d, t - 2.0);
  return mix(d, a, t - 3.0);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec3 m = texture(uNormales, p / uTamano).rgb;
  vec2 nxy = m.rg * 2.0 - 1.0;
  vec3 n = normalize(vec3(nxy, sqrt(max(0.05, 1.0 - dot(nxy, nxy)))));
  float tono = m.b;

  vec3 l = normalize(vec3(uLuz, 0.75));
  vec3 v = vec3(0.0, 0.0, 1.0);
  vec3 h = normalize(l + v);

  // Cuánto alcanza la luz de la carta a este punto.
  float distancia = length(p - uFoco) / max(uTamano.x, uTamano.y);
  float alcance = exp(-distancia * distancia * 3.2);

  float difusa = max(dot(n, l), 0.0);
  float especular = pow(max(dot(n, h), 0.0), 70.0);
  // Luz rebotada dentro del cristal: sale por facetas orientadas al revés.
  vec3 hInterior = normalize(vec3(-uLuz * 0.8, 0.6) + v);
  float interior = pow(max(dot(n, hInterior), 0.0), 140.0);

  vec3 hondo = vec3(0.20, 0.03, 0.34);
  vec3 medio = vec3(0.62, 0.18, 0.80);
  vec3 claro = vec3(0.96, 0.70, 1.00);
  vec3 base = mix(hondo, medio, 0.35 + 0.55 * tono);
  vec3 color = base * (0.30 + 0.85 * difusa);
  color = mix(color, claro, smoothstep(0.55, 1.0, difusa) * 0.35);

  // Tornasol del cuarzo aura en las caras inclinadas que dan a la luz.
  float borde = pow(1.0 - n.z, 1.4);
  vec3 aura = tornasol(tono * 1.7 + dot(n.xy, uLuz) * 0.9);
  color += aura * borde * difusa * (0.35 + 0.65 * alcance) * 0.9;

  color += vec3(1.0, 0.93, 1.0) * especular * (0.35 + 1.4 * alcance);
  color += vec3(1.0, 0.80, 0.98) * interior * (0.25 + 0.9 * alcance);

  fragColor = vec4(min(color, vec3(1.0)), 1.0);
}
