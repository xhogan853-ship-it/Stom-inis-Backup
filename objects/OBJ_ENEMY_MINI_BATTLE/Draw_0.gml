if (variable_instance_exists(id, "is_dead") && is_dead) exit;

// rest of your draw code below...

var c_bottom = make_color_rgb(0, 0, 0);
var c_top = make_color_rgb(sprite_height, 0, 0);
if (variable_instance_exists(id, "is_dead") && is_dead) exit;
if (sprite_index < 0 || !sprite_exists(sprite_index)) exit;

var fid = variable_instance_exists(id, "faction_id") ? faction_id : "foul_fledglings";


if (variable_instance_exists(id, "unit_name")) {

    draw_set_font(fnt_battle_name_small); // or remove if not using a custom font
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    var col = variable_instance_exists(id, "name_color") ? name_color : c_white;
    var a   = variable_instance_exists(id, "name_alpha") ? name_alpha : 1;

    // Position under character
    var y_off = 26;

    draw_set_alpha(a);
    draw_set_color(col);
    draw_text(x, y + y_off, unit_name);

    // Reset
    draw_set_alpha(1);
    draw_set_color(c_white);
}

/* HITBOX DEBUG CODE ----------------------------------------------------------------------
draw_set_color(c_lime);
draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
draw_set_color(c_white);

