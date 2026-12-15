varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec3  u_tint_color;
uniform float u_tint_strength;
uniform float u_brightness;
uniform float u_contrast;

void main()
{
    vec4 col    = texture2D(gm_BaseTexture, v_vTexcoord);
    vec3 result = col.rgb * u_brightness;
    result      = (result - 0.5) * u_contrast + 0.5;
    result      = mix(result, result * u_tint_color, u_tint_strength);
    gl_FragColor = vec4(clamp(result, 0.0, 1.0), col.a);
}