/// OBJ_BATTLE_CTRL_RT Draw
var gw = display_get_gui_width();
var gh = display_get_gui_height();

if (!variable_global_exists("surf_scene_snap") || !surface_exists(global.surf_scene_snap)) {
    global.surf_scene_snap = surface_create(gw, gh);
}

surface_set_target(global.surf_scene_snap);
draw_clear_alpha(c_black, 0);
draw_surface(application_surface, 0, 0);
surface_reset_target();