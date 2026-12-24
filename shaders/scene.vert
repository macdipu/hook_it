#version 460 core

in vec3 vertexPosition;
in vec2 vertexTexCoord;
in vec4 vertexColor;
in vec3 vertexNormal;

// The vertex layout of flame_3d has joints and weights, so they stay
// declared even though no model here is skinned.
#include <flame_3d/skinning.glsl>

out vec2 fragTexCoord;
out vec4 fragColor;
out vec3 fragPosition;
out vec3 fragNormal;

uniform VertexInfo {
  mat4 model;
  mat4 normalModel;
  mat4 viewProjection;
} vertex_info;

void main() {
  mat4 skin = computeSkinMatrix();
  vec4 world = vertex_info.model * (skin * vec4(vertexPosition, 1.0));
  gl_Position = vertex_info.viewProjection * world;
  fragTexCoord = vertexTexCoord;
  fragColor = vertexColor;
  fragPosition = world.xyz;
  fragNormal = mat3(vertex_info.normalModel) * vertexNormal;
}
