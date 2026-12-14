// The sky over a desert ant as an equidistant fisheye: single-scattering Rayleigh radiance and e-vector bars.
// lib/Pages/HomePage/polarization.dart holds the same model in Dart for the fallback painter and the tests.
#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec2 uSun;
uniform vec4 uZenith;
uniform vec4 uHorizon;
uniform vec4 uSunColor;
uniform vec4 uStroke;

out vec4 fragColor;

const float HALF_PI = 1.5707963;
const float CELL = 0.085;

vec3 skyDir(vec2 p) {
  float theta = length(p) * HALF_PI;
  float phi = atan(p.y, p.x);
  return vec3(sin(theta) * cos(phi), sin(theta) * sin(phi), cos(theta));
}

float degreeOfPolarization(float cosGamma) {
  float c2 = cosGamma * cosGamma;
  return (1.0 - c2) / (1.0 + c2);
}

// The e-vector at disc point g, projected back into the disc through the fisheye's Jacobian.
vec2 eVector2d(vec2 g, vec3 sun) {
  vec3 v = skyDir(g);
  vec3 e = cross(v, sun);
  float len = length(e);
  if (len < 1e-4) {
    return vec2(0.0);
  }
  e /= len;
  float h = 1e-3;
  vec3 jx = (skyDir(g + vec2(h, 0.0)) - v) / h;
  vec3 jy = (skyDir(g + vec2(0.0, h)) - v) / h;
  float a = dot(jx, jx);
  float b = dot(jx, jy);
  float d = dot(jy, jy);
  vec2 r = vec2(dot(jx, e), dot(jy, e));
  float det = a * d - b * b;
  if (abs(det) < 1e-8) {
    return vec2(0.0);
  }
  vec2 t = vec2(d * r.x - b * r.y, a * r.y - b * r.x) / det;
  return normalize(t);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  float radius = min(uSize.x, uSize.y) * 0.5;
  vec2 p = (frag - uSize * 0.5) / radius;
  float r = length(p);
  float aa = 1.5 / radius;
  float disc = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, r);
  if (disc <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  vec3 sun = skyDir(uSun);
  float cosGamma = clamp(dot(skyDir(p), sun), -1.0, 1.0);
  float dop = degreeOfPolarization(cosGamma);

  // Brighter towards the horizon and the sun; the band of strongest polarization reads a shade deeper.
  vec3 color = mix(uZenith.rgb, uHorizon.rgb, pow(r, 2.2) * 0.75);
  color = mix(color, uZenith.rgb * 0.82, dop * 0.28);
  float gamma = acos(cosGamma);
  color = mix(color, uSunColor.rgb, exp(-gamma * 5.0) * 0.55);

  vec2 g = (floor(p / CELL) + 0.5) * CELL;
  if (length(g) < 0.95) {
    float dopCell = degreeOfPolarization(clamp(dot(skyDir(g), sun), -1.0, 1.0));
    vec2 t = eVector2d(g, sun);
    vec2 q = p - g;
    float halfLen = CELL * 0.42 * dopCell;
    float dist = length(q - t * clamp(dot(q, t), -halfLen, halfLen));
    float width = CELL * 0.075;
    float bar = 1.0 - smoothstep(width - aa, width + aa, dist);
    color = mix(color, uStroke.rgb, bar * (0.25 + 0.75 * dopCell));
  }

  float sunDist = length(p - uSun);
  color = mix(color, uSunColor.rgb, 1.0 - smoothstep(0.045 - aa, 0.045 + aa, sunDist));

  float rim = smoothstep(1.0 - 4.0 * aa, 1.0 - aa, r);
  color = mix(color, uHorizon.rgb, rim * 0.6);

  fragColor = vec4(color * disc, disc);
}
