#version 330

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:sample_lightmap.glsl>
#endif

#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>

in vec3 Position;
in vec4 Color;
in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
out float sphericalVertexDistance;
out float cylindricalVertexDistance;
#endif

out vec4 vertexColor;
out vec2 texCoord0;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = Color * sample_lightmap(Sampler2, UV2);
#else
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
