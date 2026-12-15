/// SCRIPT_LIGHTING_DRAW(_is_battle)
function SCRIPT_LIGHTING_DRAW(_is_battle)
{
    if (!variable_global_exists("lighting_initialized")) exit;

    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    // Get ambient light
    var ambient = get_ambient_light();

    // In battle use locked time
    if (_is_battle && variable_global_exists("battle_time_of_day")) {
        var saved = global.time_of_day;
        global.time_of_day = global.battle_time_of_day;
        ambient = get_ambient_light();
        global.time_of_day = saved;
    }

    // Recreate surface if lost
    if (!surface_exists(global.surf_lighting)) {
        global.surf_lighting = surface_create(gw, gh);
    }

    // -------------------------------------------------------
    // DARKNESS + LIGHT SOURCES
    // -------------------------------------------------------
    if (ambient.darkness > 0) {

        surface_set_target(global.surf_lighting);
        draw_clear(c_black);
        gpu_set_blendmode(bm_add);

        var n = ds_list_size(global.light_sources);
        for (var i = 0; i < n; i++) {
            var ls = global.light_sources[| i];
            if (!instance_exists(ls)) continue;

            var cam   = view_get_camera(0);
            var cam_x = camera_get_view_x(cam);
            var cam_y = camera_get_view_y(cam);
            var cam_w = camera_get_view_width(cam);
            var cam_h = camera_get_view_height(cam);

            var screen_x = ((ls.x - cam_x) / cam_w) * gw;
            var screen_y = ((ls.y - cam_y) / cam_h) * gh;

            shader_set(SHD_Lighting);
            shader_set_uniform_f(shader_get_uniform(SHD_Lighting, "u_resolution"),      gw, gh);
            shader_set_uniform_f(shader_get_uniform(SHD_Lighting, "u_light_pos"),       screen_x, screen_y);
            shader_set_uniform_f(shader_get_uniform(SHD_Lighting, "u_light_color"),     ls.light_r / 255, ls.light_g / 255, ls.light_b / 255, 1.0);
            shader_set_uniform_f(shader_get_uniform(SHD_Lighting, "u_light_radius"),    ls.light_radius);
            shader_set_uniform_f(shader_get_uniform(SHD_Lighting, "u_light_intensity"), ls.current_intensity);
            draw_rectangle(0, 0, gw, gh, false);
            shader_reset();
        }

        gpu_set_blendmode(bm_normal);
        surface_reset_target();

        // Multiply light map over scene
        gpu_set_blendmode_ext(bm_dest_color, bm_zero);
        draw_surface(global.surf_lighting, 0, 0);
        gpu_set_blendmode(bm_normal);

        // Dark overlay
        draw_set_alpha(ambient.darkness * 0.6);
        draw_set_color(ambient.color);
        draw_rectangle(0, 0, gw, gh, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
}