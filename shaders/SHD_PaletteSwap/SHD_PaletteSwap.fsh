//
// SHD_PaletteSwap Fragment Shader
// Handles 2 or 3 shade palette swap + diorama effect
//
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec3 u_src_body_main;
uniform vec3 u_src_body_dark;
uniform vec3 u_src_body_darkest;

uniform vec3 u_src_armor_main;
uniform vec3 u_src_armor_dark;
uniform vec3 u_src_armor_darkest;

uniform vec3 u_tgt_body_main;
uniform vec3 u_tgt_body_dark;
uniform vec3 u_tgt_body_darkest;

uniform vec3 u_tgt_armor_main;
uniform vec3 u_tgt_armor_dark;
uniform vec3 u_tgt_armor_darkest;

// Add this uniform at the top with the others
uniform vec3 u_src_body_outline;
uniform vec3 u_tgt_body_outline;

uniform float u_threshold;

void main()
{
    vec4 pixel = texture2D(gm_BaseTexture, v_vTexcoord);

    if (pixel.a < 0.5) discard;

    vec3 col = pixel.rgb;

    // Body shades
    if (distance(col, u_src_body_main) < u_threshold) {
        col = u_tgt_body_main;
    }
    else if (distance(col, u_src_body_dark) < u_threshold) {
        col = u_tgt_body_dark;
    }
    else if (distance(col, u_src_body_darkest) < u_threshold) {
        col = u_tgt_body_darkest;
    }
	
	else if (distance(col, u_src_body_outline) < u_threshold) {
    col = u_tgt_body_outline;
	}
    // Armor shades
    else if (distance(col, u_src_armor_main) < u_threshold) {
        col = u_tgt_armor_main;
    }
    else if (distance(col, u_src_armor_dark) < u_threshold) {
        col = u_tgt_armor_dark;
    }
    else if (distance(col, u_src_armor_darkest) < u_threshold) {
        col = u_tgt_armor_darkest;
    }

    gl_FragColor = vec4(col, pixel.a);
}