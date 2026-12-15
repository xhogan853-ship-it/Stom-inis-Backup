var c_bottom = make_color_rgb(0, 0, 0);
var c_top    = make_color_rgb(sprite_height, 0, 0);
var fid      = variable_global_exists("player_faction") ? global.player_faction : "foul_fledglings";

var spr = sprite_index;
var sw  = sprite_get_width(spr);
var sh  = sprite_get_height(spr);
var ox  = sprite_get_xoffset(spr);
var oy  = sprite_get_yoffset(spr);

var feet_x = x + ((sw * 0.5) - ox) * image_xscale;
var feet_y = y + (sh - oy) * image_yscale;
feet_y += 2 * abs(image_yscale);

// -------------------------------------------------------
// DIRECTION ARROW — custom sprite
// -------------------------------------------------------
var ind_dist = 10;

draw_set_alpha(0.85);
draw_sprite_ext(
    SPR_PLAYER_ARROW,
    0,
    x,
    y + ind_dist,
    .7, .7,
    hold_dir - 90,
    c_white,
    0.85
);
draw_set_alpha(1);

// -------------------------------------------------------
// CIRCLE RING
// -------------------------------------------------------
if (!show_ring) exit;

var cx = x + 8;
var cy = y - ring_y_offset;

var step = 360 / ring_segments;
var px   = cx + lengthdir_x(ring_radius, 0);
var py   = cy + lengthdir_y(ring_radius, 0);

for (var a = step; a <= 360; a += step) {
    var nx = cx + lengthdir_x(ring_radius, a);
    var ny = cy + lengthdir_y(ring_radius, a);
    draw_line(px, py, nx, ny);
    px = nx;
    py = ny;
}

var tip_r  = ring_radius + 1;
var back_r = ring_radius - 6;
var ang    = move_dir;

var tx = cx + lengthdir_x(tip_r,  ang);
var ty = cy + lengthdir_y(tip_r,  ang);
var bx = cx + lengthdir_x(back_r, ang);
var by = cy + lengthdir_y(back_r, ang);

var spread = 25;
var lx = cx + lengthdir_x(back_r, ang + 180 - spread);
var ly = cy + lengthdir_y(back_r, ang + 180 - spread);
var rx = cx + lengthdir_x(back_r, ang + 180 + spread);
var ry = cy + lengthdir_y(back_r, ang + 180 + spread);

//draw_triangle(tx, ty, lx, ly, rx, ry, false);
draw_line(bx, by, tx, ty);