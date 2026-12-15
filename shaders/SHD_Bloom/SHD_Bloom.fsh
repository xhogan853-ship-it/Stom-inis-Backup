varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2  u_texel_size;
uniform float u_threshold;
uniform float u_intensity;

void main()
{
    vec4 col        = texture2D(gm_BaseTexture, v_vTexcoord);
    float brightness = dot(col.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec4 blur       = vec4(0.0);

    float weights[9];
    weights[0] = 0.0625; weights[1] = 0.125; weights[2] = 0.0625;
    weights[3] = 0.125;  weights[4] = 0.25;  weights[5] = 0.125;
    weights[6] = 0.0625; weights[7] = 0.125; weights[8] = 0.0625;

    int idx = 0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 offset = vec2(float(x), float(y)) * u_texel_size;
            blur += texture2D(gm_BaseTexture, v_vTexcoord + offset) * weights[idx];
            idx++;
        }
    }

    gl_FragColor = col + blur * u_intensity;
}