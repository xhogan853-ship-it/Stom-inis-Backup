// OBJ_HAT_ATTACH — Draw
if (spr == noone) exit;

// Encode "height" into red channel (0..255)
var MAX_H = 256;
var raw_h = 8; // hat is 8px tall; you can tune if your shader wants more depth
var h_enc = clamp(round((raw_h / MAX_H) * 255), 0, 255);

var c_bottom = make_color_rgb(0, 0, 0);
var c_top    = make_color_rgb(h_enc, 0, 0);

// Draw hat with diorama gradient (supports left/right flip)
draw_sprite_general(
    spr, sub,
    0, 0, sprite_get_width(spr), sprite_get_height(spr),
    x, y,
    image_xscale, image_yscale, image_angle,
    c_top, c_top, c_bottom, c_bottom,
    1
);

