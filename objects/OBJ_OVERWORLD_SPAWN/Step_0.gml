/// OBJ_OVERWORLD_SPAWN — Step
var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Don't spawn during battle transitions
if (variable_global_exists("in_battle_transition") && global.in_battle_transition) exit;
if (variable_global_exists("in_battle") && global.in_battle) exit;

// 1) Keep population topped up
var alive_now = instance_number(OBJ_ENEMY);
var deficit   = max(0, target_count - alive_now);

if (deficit > pending_to_spawn) {
    pending_to_spawn = deficit;
}

// 2) Stagger spawns over time
spawn_timer -= dt;

if (pending_to_spawn > 0 && spawn_timer <= 0) {
    var p  = _pick_spawn_point();
    var sx = p[0];
    var sy = p[1];

    var e = instance_create_layer(sx, sy, "Instances", OBJ_ENEMY);

    with (e) {
        region       = string(global.overworld_region);
        encounter_id = other._choose_encounter_id();

        if (!variable_instance_exists(id, "move_speed"))  move_speed  = 80;
        if (!variable_instance_exists(id, "sight_range")) sight_range = 220;
        if (!variable_instance_exists(id, "stop_range"))  stop_range  = 12;
    }

    spawn_timer      = random_range(stagger_min, stagger_max);
    pending_to_spawn -= 1;
}

// 3) Repopulate after returning from battle
if (variable_global_exists("return_after_battle") && 
    !is_undefined(global.return_after_battle)) {
    
    // Reset pending spawns to fill the map back up
    var alive = instance_number(OBJ_ENEMY);
    if (alive < target_count) {
        pending_to_spawn = target_count - alive;
        spawn_timer = 0; // start spawning immediately
    }
}