/// SCRIPT_START_BATTLE_FROM_ENEMY(enemy_instance)
function SCRIPT_START_BATTLE_FROM_ENEMY(_enemy)
{
    if (!instance_exists(_enemy)) return;

    // Ensure global flag exists before reading it
    if (!variable_global_exists("in_battle_transition")) {
        global.in_battle_transition = false;
    }

    // Debounce: only allow one transition
    if (global.in_battle_transition) return;
    global.in_battle_transition = true;

    // --- read config from the overworld enemy ---
    var _region = variable_instance_exists(_enemy, "region") ? _enemy.region : "plains";
    var _enc_id = variable_instance_exists(_enemy, "encounter_id") ? _enemy.encounter_id : 1;

    // Option 1: NO forced defaults; only override if enemy actually has these vars
    var _min_group = variable_instance_exists(_enemy, "min_group") ? _enemy.min_group : -1;
    var _max_group = variable_instance_exists(_enemy, "max_group") ? _enemy.max_group : -1;

    // --- build enemy list from encounter rules ---
    var enc = SCRIPT_ENCOUNTER_POOL(_enc_id);
	
	show_debug_message("POOL for " + string(_enc_id) + " min=" + string(enc.min_count) + " max=" + string(enc.max_count));
	show_debug_message("OVERRIDE min_group=" + string(_min_group) + " max_group=" + string(_max_group));


    var desired = irandom_range(enc.min_count, enc.max_count);

    // Apply overworld overrides ONLY if they exist
    if (_min_group >= 0 && _max_group >= 0) {
        desired = clamp(desired, _min_group, _max_group);
    }

    // HARD CAP for stability (stress-test safely)
    var MAX_ENEMIES = 60; // bump gradually
    var _n = clamp(desired, 1, MAX_ENEMIES);

    var enemy_types = array_create(_n);
    for (var i = 0; i < _n; i++) {
        enemy_types[i] = SCRIPT_PICK_WEIGHTED(enc.pool);
    }
	
	show_debug_message(
    "ENCOUNTER " + string(_enc_id)
    + " rolled=" + string(desired)
    + " capped_to=" + string(_n)
);


    // --- capture player stats (struct copy) ---
    var _pl = (instance_exists(global.player)) ? global.player : noone;
    var pl_stats_copy = undefined;

    if (_pl != noone && variable_instance_exists(_pl, "stats")) {
        pl_stats_copy = json_parse(json_stringify(_pl.stats));
    }

    // --- pick battle room via region ---
    var battle_room = SCRIPT_BATTLE_REGION_ROOM(_region);
    if (is_undefined(battle_room) || battle_room == noone) {
        show_debug_message("ERROR: Invalid battle room for region " + string(_region));
        global.in_battle_transition = false; // reset on failure
        return;
    }

    // --- remember where to return after battle ---
    var return_info = {
        room: room,
        x: (_pl != noone) ? _pl.x : 0,
        y: (_pl != noone) ? _pl.y : 0
    };

    // --- stash battle payload globally ---
    global.battle = {
        region: _region,
        battle_room: battle_room,
        encounter_id: _enc_id,
        enemy_types: enemy_types,
        player_stats: pl_stats_copy,
        return_info: return_info,
        seed: irandom(1_000_000)
    };

    // --- cleanup overworld enemy BEFORE transition ---
    with (_enemy) instance_destroy();

// Save overworld position to Game manager
if (instance_exists(global.Game)) {
    global.Game.player.ow_x = (_pl != noone) ? _pl.x : 0;
    global.Game.player.ow_y = (_pl != noone) ? _pl.y : 0;
    global.Game.player.ow_room = room;
}

	global.battle_time_of_day = global.time_of_day;
    // --- enter battle ---
    room_goto(battle_room);
}
