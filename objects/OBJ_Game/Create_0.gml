/// OBJ_Game -> Create
// Make a global pointer to this persistent manager
global.Game = id;

SCRIPT_FACTION_INIT();
global.player_faction = "ironsides"; // change to test different factions

// Global battle flags
global.in_battle_transition = false;

randomize(); // once per game run

// ------------------------------------------------------
// Controls (init once)
// ------------------------------------------------------
if (!variable_global_exists("controls")) {
    global.controls = {
        move_up:    ord("W"),
        move_down:  ord("S"),
        move_left:  ord("A"),
        move_right: ord("D"),
        attack1:    ord("O"),
        pickup:     ord("K"),
        drop:       ord("P")
    };
}

// -------------------------------
// Battle Enemy Name System
// -------------------------------
global.enemy_names = [];
global.enemy_name_used = ds_map_create();
global.enemy_name_serial = 0;

// Load file
if (file_exists("enemy_names.txt")) {

    var f = file_text_open_read("enemy_names.txt");

    while (!file_text_eof(f)) {
        var line = string_trim(file_text_read_string(f));
        file_text_readln(f);

        if (string_length(line) > 0) {
            array_push(global.enemy_names, line);
        }
    }

    file_text_close(f);
}




// (Optional) who the camera should follow (overworld or battle pawn)
follow_id = noone;

// Shared player model (lives across rooms)
player = {
    name: "Hero",
    level: 1,

    // core stats
    hp: 30, hp_max: 30,
    mp: 10, mp_max: 10,
    atk: 6,  def: 3,  spd: 220,   // <- spd is pixels/sec for overworld & battle

    // where to return after battle
    ow_x: 0, ow_y: 0, ow_room: noone
};

global.WEAPONS = {
    none: {
        id: "none",
        name: "Fists",
        atk: 0,
        spr_idle: noone,
        spr_attack: noone,

        // offsets by facing: 0=R,1=L,2=U,3=D
        off_x: [0,0,0,0],
        off_y: [0,0,0,0],

        depth_rule: "auto"
    },

    sword_1: {
        id: "sword_1",
        name: "Basic Katana",
        atk: 3,
        spr_idle: SPR_SWORD_1_IDLE_SHEATH,
        spr_attack: SPR_SWORD_1_UPSLASH,

		off_x: [ 10, -10 ],
		off_y: [  2,   2 ],


        depth_rule: "auto"
    }
};


// Battle payload (what the next battle should spawn)
battle = {
    enemy_stats: undefined,  // struct with hp/hp_max/atk/def/spd (+ optional sprites)
    result: undefined        // "win" | "lose"
};

/// API: start a battle
/// Accepts EITHER (enemy_stats) OR (enemy_kind, enemy_stats) for backward-compat
function start_battle(_a, _b) {
    // 1) capture overworld position/room safely
    var p = instance_exists(OBJ_CHAR_OVERWORLD) ? instance_find(OBJ_CHAR_OVERWORLD, 0) : noone;
    if (p != noone) {
        player.ow_x = p.x;
        player.ow_y = p.y;
        player.ow_room = room;
    }

    // 2) resolve enemy stats argument
    var _enemy_stats = is_undefined(_b) ? _a : _b; // if you pass (kind, stats), we take the 2nd

    // 3) store for the battle room to use
    battle.enemy_stats = _enemy_stats;

    // 4) swap rooms
    room_goto(Room_Battle);
}

/// API: finish battle and return to saved overworld spot
function end_battle(_result) {
    battle.result = _result;
    if (player.ow_room != noone) {
        room_goto(player.ow_room);
    }
// -------------------------------------------------------
// GAME CLOCK
// -------------------------------------------------------
global.time_of_day = 0.85; // start at dawn
global.day_length  = 1200;  // 10 minutes per full day
global.day_count   = 1;

// -------------------------------------------------------
// LIGHTING
// -------------------------------------------------------
SCRIPT_LIGHTING_INIT();

}

