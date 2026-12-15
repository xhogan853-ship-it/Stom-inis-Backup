/// OBJ_Game Room End
if (variable_global_exists("surf_lighting") && surface_exists(global.surf_lighting)) {
    surface_free(global.surf_lighting);
    global.surf_lighting = -1;
}

if (variable_global_exists("surf_bloom") && surface_exists(global.surf_bloom)) {
    surface_free(global.surf_bloom);
    global.surf_bloom = -1;
}

