if (variable_global_exists("light_sources")) {
    var idx = ds_list_find_index(global.light_sources, id);
    if (idx != -1) ds_list_delete(global.light_sources, idx);
}