varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2  u_resolution;
uniform vec2  u_light_pos;
uniform vec4  u_light_color;
uniform float u_light_radius;
uniform float u_light_intensity;

void main()
{
    vec2 screen_pos = v_vTexcoord * u_resolution;
    float dist      = distance(screen_pos, u_light_pos);
    float falloff   = 1.0 - smoothstep(0.0, u_light_radius, dist);
    falloff         = pow(falloff, 2.0);
    vec4 light      = u_light_color * falloff * u_light_intensity;
    gl_FragColor    = clamp(light, 0.0, 1.0);
}