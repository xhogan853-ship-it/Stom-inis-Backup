function SCRIPT_DRAW_WITH_FACTION(_faction_id, _desat)
{
    if (!variable_global_exists("factions")) {
        event_perform(ev_draw, 0);
        return;
    }

    if (!variable_struct_exists(global.factions, _faction_id)) {
        event_perform(ev_draw, 0);
        return;
    }

    var faction = variable_struct_get(global.factions, _faction_id);

    function _v(_c) {
        return [
            color_get_red(_c)   / 255,
            color_get_green(_c) / 255,
            color_get_blue(_c)  / 255
        ];
    }

    function _desat_color(_c, _amount) {
        var r = color_get_red(_c);
        var g = color_get_green(_c);
        var b = color_get_blue(_c);
        var grey = (r * 0.299 + g * 0.587 + b * 0.114);
        r = lerp(r, grey, _amount);
        g = lerp(g, grey, _amount);
        b = lerp(b, grey, _amount);
        return make_color_rgb(round(r), round(g), round(b));
    }

    _desat = clamp(_desat, 0.0, 1.0);

    // Apply desaturation to faction colors
    var body_main     = _desat_color(faction.body.main,    _desat);
    var body_dark     = _desat_color(faction.body.dark,    _desat);
    var body_darkest  = _desat_color(faction.body.darkest, _desat);
    var armor_main    = _desat_color(faction.armor.main,    _desat);
    var armor_dark    = _desat_color(faction.armor.dark,    _desat);
    var armor_darkest = _desat_color(faction.armor.darkest, _desat);

    // Outline target — desaturate toward darkest body shade
    var body_outline = _desat_color(faction.body.darkest, _desat);

    // Determine source colors based on object type
    var src_main, src_dark, src_darkest, src_outline;
    var src_armor_main, src_armor_dark, src_armor_darkest;

    switch (object_index) {
        case OBJ_ENEMY_MINI_BATTLE:
        case OBJ_ENEMY_TINI:
            src_main    = _v(global.src_enemy_body_main);
            src_dark    = _v(global.src_enemy_body_dark);
            src_darkest = _v(global.src_enemy_body_darkest);
            src_outline = _v(global.src_enemy_body_darkest);
            src_armor_main    = _v(global.src_armor_main);
            src_armor_dark    = _v(global.src_armor_dark);
            src_armor_darkest = _v(global.src_armor_darkest);
            break;

        case OBJ_ENEMY:
            src_main    = _v(global.src_ow_enemy_main);
            src_dark    = _v(global.src_ow_enemy_dark);
            src_darkest = _v(global.src_ow_enemy_dark);
            src_outline = _v(global.src_ow_enemy_dark);
            src_armor_main    = _v(global.src_ow_enemy_main);
            src_armor_dark    = _v(global.src_ow_enemy_dark);
            src_armor_darkest = _v(global.src_ow_enemy_dark);
            break;

        case OBJ_CHAR_OVERWORLD:
            src_main    = _v(global.src_ow_player_main);
            src_dark    = _v(global.src_ow_player_dark);
            src_darkest = _v(global.src_ow_player_dark);
            src_outline = _v(global.src_ow_player_dark);
            src_armor_main    = _v(global.src_ow_player_main);
            src_armor_dark    = _v(global.src_ow_player_dark);
            src_armor_darkest = _v(global.src_ow_player_dark);
            break;

        default:
            src_main    = _v(global.src_body_main);
            src_dark    = _v(global.src_body_dark);
            src_darkest = _v(global.src_body_darkest);
            src_outline = _v(global.src_body_outline);
            src_armor_main    = _v(global.src_armor_main);
            src_armor_dark    = _v(global.src_armor_dark);
            src_armor_darkest = _v(global.src_armor_darkest);
            break;
    }

    var tgt_main     = _v(body_main);
    var tgt_dark     = _v(body_dark);
    var tgt_darkest  = _v(body_darkest);
    var tgt_outline  = _v(body_outline);
    var tgt_armor_main    = _v(armor_main);
    var tgt_armor_dark    = _v(armor_dark);
    var tgt_armor_darkest = _v(armor_darkest);

    shader_set(SHD_PaletteSwap);

    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_body_main"),     src_main);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_body_dark"),     src_dark);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_body_darkest"),  src_darkest);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_body_outline"),  src_outline);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_armor_main"),    src_armor_main);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_armor_dark"),    src_armor_dark);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_src_armor_darkest"), src_armor_darkest);

    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_body_main"),     tgt_main);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_body_dark"),     tgt_dark);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_body_darkest"),  tgt_darkest);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_body_outline"),  tgt_outline);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_armor_main"),    tgt_armor_main);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_armor_dark"),    tgt_armor_dark);
    shader_set_uniform_f_array(shader_get_uniform(SHD_PaletteSwap, "u_tgt_armor_darkest"), tgt_armor_darkest);

    shader_set_uniform_f(shader_get_uniform(SHD_PaletteSwap, "u_threshold"), 0.10);

    var sub   = clamp(floor(image_index), 0, image_number - 1);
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

    shader_reset();
}