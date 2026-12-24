#version 460 core

// Stylised lighting for the level scene (ADR-0022): one warm key light, a
// sky/ground ambient, a rim light and one moving point light.

in vec2 fragTexCoord;
in vec4 fragColor;
in vec3 fragPosition;
in vec3 fragNormal;

out vec4 outColor;

uniform sampler2D albedoTexture;

uniform Material {
  vec4 tint;      // rgb multiplier (sRGB), a opacity
  vec4 params;    // x mode (0 lit, 1 unlit), y tiled atlas, z extra emission, w gloss scale
  vec4 flash;     // rgb colour, a amount
} material;

uniform Scene {
  vec4 eye;
  vec4 keyDir;     // towards the light
  vec4 keyColor;
  vec4 skyColor;
  vec4 groundColor;
  vec4 pointPos;   // w = range
  vec4 pointColor;
  vec4 fogColor;   // a = strength per metre behind the play plane
} scene;

vec3 toLinear(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
vec3 toSrgb(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }

void main() {
  // Atlas: colour in the left half, masks in the right half. Model UVs are
  // already in the left half; tiles repeat every 1.0.
  vec2 uv = fragTexCoord;
  if (material.params.y > 0.5) {
    vec2 f = clamp(fract(uv), 0.004, 0.996);
    uv = vec2(f.x * 0.5, f.y);
  }
  vec4 texel = texture(albedoTexture, uv);
  float opacity = material.tint.a * fragColor.a;
  vec3 base = toLinear(texel.rgb * material.tint.rgb * fragColor.rgb);

  if (material.params.x > 0.5) {
    vec3 flat_ = mix(texel.rgb * material.tint.rgb * fragColor.rgb,
                     material.flash.rgb, material.flash.a);
    float a = opacity * texel.a;
    outColor = vec4(flat_ * a, a);
    return;
  }

  vec3 masks = texture(albedoTexture, uv + vec2(0.5, 0.0)).rgb;
  float metal = masks.r;
  float rough = clamp(masks.g, 0.12, 1.0);
  float glow = masks.b + material.params.z;

  vec3 n = normalize(fragNormal);
  vec3 v = normalize(scene.eye.xyz - fragPosition);
  if (dot(n, v) < 0.0) n = -n;

  vec3 l = normalize(scene.keyDir.xyz);
  float wrap = clamp((dot(n, l) + 0.25) / 1.25, 0.0, 1.0);
  vec3 ambient = mix(scene.groundColor.rgb, scene.skyColor.rgb, n.y * 0.5 + 0.5);

  vec3 toPoint = scene.pointPos.xyz - fragPosition;
  float d = length(toPoint);
  float fall = clamp(1.0 - d / max(scene.pointPos.w, 0.001), 0.0, 1.0);
  vec3 point = scene.pointColor.rgb * fall * fall *
      clamp(dot(n, toPoint / max(d, 0.001)) * 0.7 + 0.3, 0.0, 1.0);

  vec3 diffuse = base * (1.0 - 0.75 * metal);
  vec3 color = diffuse * (ambient + scene.keyColor.rgb * wrap + point);

  // Specular, plus a fake studio reflection that makes metal read as metal.
  float power = mix(140.0, 6.0, rough);
  float strength = mix(0.9, 0.05, rough) * material.params.w;
  float spec = pow(max(dot(n, normalize(l + v)), 0.0), power) * strength;
  vec3 f0 = mix(vec3(1.0), base * 1.6 + 0.1, metal);
  color += scene.keyColor.rgb * spec * f0;
  vec3 r = reflect(-v, n);
  float band = smoothstep(-0.2, 0.9, r.y) * 0.85 + 0.15;
  color += f0 * metal * band * mix(0.55, 0.22, rough) * scene.skyColor.rgb * 1.6;

  float rim = pow(1.0 - max(dot(n, v), 0.0), 3.0);
  color += scene.skyColor.rgb * rim * 0.35 * (0.4 + 0.6 * max(n.y, 0.0));

  color = mix(color, base * 1.35, clamp(glow, 0.0, 1.0));

  float fog = clamp(-fragPosition.z * scene.fogColor.a, 0.0, 0.85);
  color = mix(color, toLinear(scene.fogColor.rgb), fog);

  vec3 srgb = toSrgb(color / (1.0 + max(color - 0.75, 0.0) * 0.6));
  srgb = mix(srgb, material.flash.rgb, material.flash.a);
  outColor = vec4(clamp(srgb, 0.0, 1.0) * opacity, opacity);
}
