function make_unique_enemy_name() {

    var total = array_length(global.enemy_names);

    if (total == 0) return "Unknown";

    repeat (50) {
        var n = global.enemy_names[irandom(total - 1)];

        if (!ds_map_exists(global.enemy_name_used, n)) {
            ds_map_add(global.enemy_name_used, n, 1);
            return n;
        }
    }

    // fallback if exhausted
    global.enemy_name_serial += 1;
    return "Enemy " + string(global.enemy_name_serial);
}
