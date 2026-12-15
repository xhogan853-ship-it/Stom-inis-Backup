var w  = display_get_gui_width();
var h  = display_get_gui_height();
var gw = w;
var gh = h;

// -------------------------------------------------------
// DEPTH OF FIELD
// -------------------------------------------------------

// -------------------------------------------------------
// LIGHTING OVERLAY
// -------------------------------------------------------
var t    = global.time_of_day;
var dark = 0;
if (t > 0.75)      dark = 0.7;
else if (t > 0.65) dark = 0.3;
else if (t < 0.15) dark = 0.85;
else if (t < 0.28) dark = 0.5;
if (dark > 0) {
    draw_set_alpha(dark);
    draw_set_color(make_color_rgb(10, 15, 40));
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}


// -------------------------------------------------------
// COMPASS (centered above minimap)
// -------------------------------------------------------
var map_w = 200;
var map_h = 200;
var map_x = w - map_w - 16;
var map_y = h - map_h - 16;

var compass_w   = 80;
var compass_h   = 20;
var compass_x   = map_x + (map_w * 0.5) - (compass_w * 0.5);
var compass_y   = map_y - compass_h - 4;

draw_set_alpha(0.80);
draw_set_color(c_black);
draw_rectangle(compass_x, compass_y, compass_x + compass_w, compass_y + compass_h, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(compass_x, compass_y, compass_x + compass_w, compass_y + compass_h, true);

draw_set_font(fnt_battle_name_small);
draw_set_valign(fa_middle);
var compass_mid_y = compass_y + compass_h * 0.5;

draw_set_halign(fa_center);
draw_set_color(make_color_rgb(255, 215, 64));
draw_text(compass_x + compass_w * 0.20, compass_mid_y, "N");
draw_set_color(c_white);
draw_text(compass_x + compass_w * 0.38, compass_mid_y, "W");
draw_set_color(make_color_rgb(150, 150, 150));
draw_text(compass_x + compass_w * 0.50, compass_mid_y, "·");
draw_set_color(c_white);
draw_text(compass_x + compass_w * 0.62, compass_mid_y, "E");
draw_text(compass_x + compass_w * 0.80, compass_mid_y, "S");

// -------------------------------------------------------
// MINIMAP (bottom right)
// -------------------------------------------------------
var border = 2;

draw_set_alpha(0.80);
draw_set_color(c_black);
draw_rectangle(map_x, map_y, map_x + map_w, map_y + map_h, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(map_x, map_y, map_x + map_w, map_y + map_h, true);

draw_set_font(fnt_battle_name_small);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text(map_x + map_w * 0.5, map_y + 3, "MAP");

var scale_x = (map_w - border * 2) / room_width;
var scale_y = (map_h - border * 2) / room_height;

var pl = instance_exists(OBJ_CHAR_OVERWORLD)
       ? instance_find(OBJ_CHAR_OVERWORLD, 0)
       : noone;

if (pl != noone) {
    var px = map_x + border + floor(pl.x * scale_x);
    var py = map_y + border + floor(pl.y * scale_y);
    draw_set_color(c_black);
    draw_circle(px, py, 4, false);
    draw_set_color(c_white);
    draw_circle(px, py, 3, false);
}

with (OBJ_ENEMY) {
    var ex = map_x + border + floor(x * scale_x);
    var ey = map_y + border + floor(y * scale_y);
    ex = clamp(ex, map_x + border, map_x + map_w - border);
    ey = clamp(ey, map_y + border, map_y + map_h - border);
    draw_set_color(make_color_rgb(220, 50, 50));
    draw_circle(ex, ey, 2, false);
}

// -------------------------------------------------------
// RESET DRAW STATE
// -------------------------------------------------------
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);