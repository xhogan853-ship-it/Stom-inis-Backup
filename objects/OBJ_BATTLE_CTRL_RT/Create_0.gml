// DEBUG INIT (toggle in Step, not here)
global.debug_hitboxes = false;
global.in_battle_transition = false;

// ------------------------------------------------------
// Ensure global.Game exists (so global systems are ready)
// ------------------------------------------------------
if (!variable_global_exists("Game") || !instance_exists(global.Game)) {
    global.Game = instance_create_layer(0, 0, "Instances", OBJ_Game);
}

// ------------------------------------------------------
// Viewport / camera setup
// ------------------------------------------------------
view_enabled = true;
view_visible[0] = true;

var ww = window_get_width();
var wh = window_get_height();
view_set_wport(0, ww);
view_set_hport(0, wh);
view_set_xport(0, 0);
view_set_yport(0, 0);

var cam0 = view_get_camera(0);
if (cam0 == noone) {
    var vw = 1920;
    var vh = 1080;
    cam0 = camera_create_view(0, 0, vw, vh, 0, noone, -1, -1, -1, -1);
    view_set_camera(0, cam0);
}

// OPTIONAL: sync camera object to viewport camera
var camobj = instance_find(OBJ_CAMERA_original, 0);
if (instance_exists(camobj)) {
    camobj.cam_id = cam0;
}

// ------------------------------------------------------
// Ensure only one battle controller
// ------------------------------------------------------
if (instance_number(object_index) > 1) {
    if (id != instance_find(object_index, 0)) { instance_destroy(); exit; }
}

// ------------------------------------------------------
// Cleanup leftovers
// ------------------------------------------------------
with (OBJ_PL_MINI_BATTLE) instance_destroy();
with (OBJ_CHAR_OVERWORLD) instance_destroy();
with (OBJ_ENEMY_TINI) instance_destroy();
with (OBJ_ENEMY_MINI_BATTLE) instance_destroy();

// ------------------------------------------------------
// Validate payload
// ------------------------------------------------------
if (is_undefined(global.battle)) {
    room_goto_previous();
    exit;
}

var payload     = global.battle;
var enemy_types = payload.enemy_types;
var pl_stats    = payload.player_stats;

// ------------------------------------------------------
// Enemy payload fallback (prevents "empty battle")
// ------------------------------------------------------
if (is_undefined(enemy_types) || !is_array(enemy_types) || array_length(enemy_types) == 0) {

    // TEMP fallback: spawn Tinies if encounter didn't provide a list
    enemy_types = [OBJ_ENEMY_TINI];

    // Optional: write it back so downstream code sees it
    payload.enemy_types = enemy_types;

    show_debug_message("WARNING: enemy_types missing/empty -> defaulting to OBJ_ENEMY_TINI");
}


// Optional deterministic RNG
if (!is_undefined(payload.seed)) random_set_seed(payload.seed);

// Generate the map layout
SCRIPT_GENERATE_BATTLE_MAP(payload.region);

// ------------------------------------------------------
// Player spawn
// ------------------------------------------------------
var plx = room_width  * 0.25;
var ply = room_height * 0.65;

var pl_b = instance_create_layer(plx, ply, "Instances", OBJ_PL_MINI_BATTLE);
global.player = pl_b;
global.in_battle = true;

// Restore stats
if (!is_undefined(pl_stats) && is_struct(pl_stats)) {
    if (variable_instance_exists(pl_b, "stats")) pl_b.stats = pl_stats;
}

// Camera follow
if (instance_exists(camobj)) {
    camobj.follow_id  = pl_b;
    camobj.cam_inited = false;
}

// Smaller view = camera can move
camera_set_view_size(cam0, 1024, 576);

// ------------------------------------------------------
// Enemy spawn (grid)
// ------------------------------------------------------
show_debug_message("Encounter_id=" + string(payload.encounter_id));
show_debug_message("enemy_types length=" + string(array_length(enemy_types)));

var N = array_length(enemy_types);

// Grid settings
var grid_cols = 10;
var sx = 56;
var sy = 56;

var rows = ceil(N / grid_cols);

// total block size
var block_w = (min(grid_cols, N) - 1) * sx;
var block_h = (rows - 1) * sy;

// anchor near player, clamped to room
var anchor_x = clamp(plx + 260, 32, room_width  - 32 - block_w);
var anchor_y = clamp(ply - 180, 32, room_height - 32 - block_h);

// Spawn + collect instances
var enemies = [];

for (var i = 0; i < N; i++) {
    var c = i mod grid_cols;
    var r = i div grid_cols;

    var ex = anchor_x + c * sx;
    var ey = anchor_y + r * sy;

    var en = instance_create_layer(ex, ey, "Instances", enemy_types[i]);
    array_push(enemies, en);
}

// ------------------------------------------------------
// Assign battle character names + leader (AFTER spawn)
// ------------------------------------------------------
if (array_length(enemies) > 0) {

    var leader_inst = enemies[irandom(array_length(enemies) - 1)];

    for (var i = 0; i < array_length(enemies); i++) {
        var en = enemies[i];

        with (en) {
            // only assign if missing (prevents double work with PAR_OBJ Create)
            if (!variable_instance_exists(id, "unit_name") || unit_name == "") {
                unit_name = make_unique_enemy_name();
            }

            is_leader  = (id == leader_inst);
            name_color = is_leader ? make_color_rgb(255, 215, 64) : c_white;
        }
    }

// Assign faction colors to enemies based on encounter
var enc_faction = "foul_fledglings"; // default

switch (payload.encounter_id) {
    case 1: enc_faction = "foul_fledglings"; break;
    case 2: enc_faction = "sluggers";        break;
    case 3: enc_faction = "oak_woods";       break;
    case 4: enc_faction = "ironsides";       break;
}

for (var i = 0; i < array_length(enemies); i++) {
    var en = enemies[i];
    with (en) {
        faction_id = enc_faction;
    }
}



}

// ------------------------------------------------------
show_debug_message("room=" + string(room_width) + "x" + string(room_height));
show_debug_message("view=" + string(camera_get_view_width(cam0)) + "x" + string(camera_get_view_height(cam0)));
