#version 330
#extension GL_ARB_separate_shader_objects : require

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#include <minecraft:fog.glsl>
#include <minecraft:sample_lightmap.glsl>
#endif

#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
layout(location = 3) in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
#endif

layout(location = 2) out vec4 vertexColor;
layout(location = 3) out vec2 texCoord0;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = Color * sample_lightmap(Sampler2, UV2);
#else
    // Hide vanilla XP bar level number (#80ff20) and its 4-pass black outline (#000000)
    // in the bottom-center HUD region so KhyxRPG white level digits render cleanly.
    vec2 ndc = gl_Position.xy / gl_Position.w;
    bool isXpGreen = all(lessThan(abs(Color.rgb - vec3(128.0 / 255.0, 1.0, 32.0 / 255.0)), vec3(0.015)));
    bool isXpOutline = all(lessThan(Color.rgb, vec3(0.01))) && abs(ndc.x) < 0.25 && ndc.y < -0.55;
    if (isXpGreen || isXpOutline) {
        vertexColor = vec4(0.0);
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    } else {
        vertexColor = Color;
    }
#endif
    texCoord0 = UV0;
}
