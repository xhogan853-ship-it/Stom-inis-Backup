SCRIPT_LIGHTING_DRAW(true);


var w = display_get_gui_width();
var h = display_get_gui_height();
var bar_h = round(h * 0.08);



// -------------------------------------------------------
// BLACK CINEMATIC BARS
// -------------------------------------------------------
draw_set_color(c_black);
draw_rectangle(0, 0, w, bar_h, false);
draw_rectangle(0, h - bar_h, w, h, false);
draw_set_color(c_white);

// -------------------------------------------------------
// PLAYER HP PANEL (bottom left)
// -------------------------------------------------------
var pl = instance_exists(OBJ_PL_MINI_BATTLE) 
       ? instance_find(OBJ_PL_MINI_BATTLE, 0) 
       : noone;

var hp     = 0;
var hp_max = 1;

if (pl != noone && variable_instance_exists(pl, "stats")) {
    hp     = pl.stats.hp;
    hp_max = pl.stats.hp_max;
}

// Panel dimensions
var panel_x = 12;
var panel_y = h - bar_h + 6;
var panel_w = 200;
var panel_h = bar_h - 12;

// Panel background
draw_set_alpha(0.75);
draw_set_color(c_black);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, false);
draw_set_alpha(1);

// Panel border
draw_set_color(c_white);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, true);

// HP label
draw_set_font(fnt_battle_name_small);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_text(panel_x + 8, panel_y + 10, "HP");

// HP value
draw_set_halign(fa_right);
draw_text(panel_x + panel_w - 8, panel_y + 10, string(max(0, hp)) + " / " + string(hp_max));

// HP bar background
var bar_x  = panel_x + 8;
var bar_y  = panel_y + panel_h - 14;
var bar_w  = panel_w - 16;
var bar_bh = 8;

draw_set_color(make_color_rgb(60, 60, 60));
draw_rectangle(bar_x, bar_y, bar_x + bar_w, bar_y + bar_bh, false);

// HP bar fill — green to yellow to red
var hp_ratio = clamp(hp / max(1, hp_max), 0, 1);
var bar_col;
if (hp_ratio > 0.5) {
    bar_col = make_color_rgb(50, 200, 80);
} else if (hp_ratio > 0.25) {
    bar_col = make_color_rgb(220, 180, 0);
} else {
    bar_col = make_color_rgb(200, 50, 50);
}

draw_set_color(bar_col);
draw_rectangle(bar_x, bar_y, bar_x + round(bar_w * hp_ratio), bar_y + bar_bh, false);

// HP bar border
draw_set_color(c_white);
draw_rectangle(bar_x, bar_y, bar_x + bar_w, bar_y + bar_bh, true);

// -------------------------------------------------------
// ENEMY COUNT PANEL (bottom right)
// -------------------------------------------------------
var mini_count = instance_number(OBJ_ENEMY_MINI_BATTLE);
var tini_count = instance_number(OBJ_ENEMY_TINI);
var total      = mini_count + tini_count;

var ep_w = 200;
var ep_x = w - ep_w - 12;
var ep_y = panel_y;
var ep_h = panel_h;

// Panel background
draw_set_alpha(0.75);
draw_set_color(c_black);
draw_rectangle(ep_x, ep_y, ep_x + ep_w, ep_y + ep_h, false);
draw_set_alpha(1);

// Panel border
draw_set_color(c_white);
draw_rectangle(ep_x, ep_y, ep_x + ep_w, ep_y + ep_h, true);

// Enemy label
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_set_font(fnt_battle_name_small);
draw_text(ep_x + 8, ep_y + 10, "ENEMIES");

// Total count
draw_set_halign(fa_right);
draw_text(ep_x + ep_w - 8, ep_y + 10, string(total));

// Mini / Tini breakdown
draw_set_halign(fa_left);
draw_set_color(make_color_rgb(180, 180, 180));
draw_text(ep_x + 8, ep_y + ep_h - 14, "Mini: " + string(mini_count));
draw_set_halign(fa_right);
draw_text(ep_x + ep_w - 8, ep_y + ep_h - 14, "Tini: " + string(tini_count));

// -------------------------------------------------------
// RESET DRAW STATE
// -------------------------------------------------------
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);