// ==============================================
// OBJ_ENEMY — Step (Overworld Chase + Touch > Battle)
// ==============================================
var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Resolve player (global pointer)
var pl = (!is_undefined(global.player) && instance_exists(global.player)) ? global.player : noone;
if (pl == noone) exit;

var dist = point_distance(x, y, pl.x, pl.y);
var dir  = point_direction(x, y, pl.x, pl.y);

// --- State machine
switch (state) {

    case 0: // IDLE
        if (dist <= sight_range) state = 1;
        break;

    case 1: // CHASE
        var step_spd = move_speed * dt;
        x += lengthdir_x(step_spd, dir);
        y += lengthdir_y(step_spd, dir);

        if (place_meeting(x, y, pl) || dist <= stop_range) {
            state = 2;
            SCRIPT_START_BATTLE_FROM_ENEMY(id);
            exit;
        }

        if (dist > sight_range + 40) state = 0;
        break;

    case 2: // FREEZE
        break;
}

// --- Animation
var face_lr = (pl != noone) ? ((pl.x < x) ? -1 : 1) : 1;
var ow_state = (state == 1) ? 1 : 0; // 1 = walk, 0 = idle

var ctx = {
    state: ow_state,
    face_lr: face_lr,

    spr_idle:   SPR_ENEMY_idle,
    spr_move:   SPR_ENEMY_WALK,
    spr_attack: SPR_ENEMY_idle,
    spr_hurt:   SPR_ENEMY_idle,
    spr_dead:   SPR_ENEMY_idle,

    sheet_mode: "LR_HALF",

    spd_idle: 0.15,
    spd_move: 0.9
};

SCRIPT_UNIT_ANIM_UPDATE(ctx);