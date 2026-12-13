#include <flutter/runtime_effect.glsl>

uniform vec2 size;
uniform float bottom;
uniform float pixels;
uniform sampler2D content;
out vec4 fragColor;

// Spiral taps sample the underlying scroll surface, with a continuous radius
// that reaches zero before the clip ends. Keep a sharp, untouched centre.
void main() {
  vec2 uv = FlutterFragCoord().xy / size;
  float distance = mix(uv.y, 1.0 - uv.y, bottom);
  float strength = 1.0 - smoothstep(0.05, 0.96, distance);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  vec4 sum = texture(content, uv);
  vec2 delta = vec2(1.0, 0.0);
  vec2 radius = strength * pixels / size;
  for (int i = 1; i <= 24; i++) {
    delta = mat2(-0.73737, 0.67549, -0.67549, -0.73737) * delta;
    sum += texture(content, clamp(uv + delta * radius * sqrt(float(i)/24.0), 0.0, 1.0));
  }
  fragColor = sum / 25.0;
}
