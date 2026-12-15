// PAR_OBJ — Draw (BODY ONLY)


// (your existing diorama gradient draw code)
var sub = clamp(floor(image_index), 0, image_number - 1);

var MAX_H = 256;
var raw_h = variable_instance_exists(id, "diorama_h") ? diorama_h : sprite_height;
var h_enc = clamp(round((raw_h / MAX_H) * 255), 0, 255);

var c_bottom = make_color_rgb(0, 0, 0);
var c_top    = make_color_rgb(h_enc, 0, 0);

draw_sprite_general(
    sprite_index, sub,
    0, 0, sprite_width, sprite_height,
    x, y, image_xscale, image_yscale, image_angle,
    c_top, c_top, c_bottom, c_bottom,
    image_alpha
);



// old code -------------------------------------
//var c_bottom = make_color_rgb(0, 0, 0); 
//var c_top = make_color_rgb(sprite_height, 0, 0); 
//draw_sprite_general(sprite_index, 0, 0, 0, sprite_width, sprite_height, x, y, 1, 1, 0, c_top, c_top, c_bottom, c_bottom, 1);