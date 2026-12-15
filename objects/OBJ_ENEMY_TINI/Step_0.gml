// ======================================================
// OBJ_ENEMY_TINI — STEP (Battle-only Trickster)
// Hover → Approach → Dropkick → Retreat → Repeat
// Full-sheet animation + xscale flip; single-hit (frames 2–7)
// ======================================================

var dt = clamp(delta_time * 0.000001, 0, 0.05);

// If we are mid carry/pickup/give, run that logic and skip normal AI
if (carry_state != 0) {
    tini_update_carry(dt);
    exit;
}

// Decide to start a carry job
if (carry_weapon_id == "none") {
    pickup_obj = tini_find_weapon_drop(x, y);
    if (pickup_obj != noone) {
        carry_state = 1;
        exit;
    }
} else {
    carry_target = tini_find_mini_needing_weapon(x, y);
    if (carry_target != noone) {
        carry_state = 3;
        exit;
    }
}


// --- references
var pl = (variable_global_exists("player") && instance_exists(global.player)) ? global.player : noone;
if (pl == noone) exit;

// --- timers
ifr_time  = max(0, ifr_time - dt);
cooldown  = max(0, cooldown - dt);
engage_delay = max(0, engage_delay - dt);

// --- distance/facing
var dist = point_distance(x, y, pl.x, pl.y);
var dir  = point_direction(x, y, pl.x, pl.y);

// Face player using xscale (like your other characters)
//image_xscale = 1;
facing = dir; // keep for consistency if other systems read it

if (dist > attack_rearm_dist) can_attack = true;

name_alpha = min(1, name_alpha + 0.06);


// -------------------------------
// Enemy separation (anti-clump)
// -------------------------------
SCRIPT_APPLY_SEPARATION(id, hit_r, sep_strength * dt, OBJ_ENEMY_MINI_BATTLE, OBJ_ENEMY_TINI);


// ======================================================
// 0 = Idle, 1 = Chase, 2 = Attack, 3 = Flee
// ======================================================
switch (state)
{
    case 0:
        state = 1;
    break;

    // 1 — CHASE (run toward player)
    case 1:
    {
        var s = move_approach_spd * dt;
        x += lengthdir_x(s, dir);
        y += lengthdir_y(s, dir);

        // Attack if close and cooldown is done
        if (cooldown <= 0 && dist <= attack_range) {
            attack_dir = dir;
            attack_hit_done = false;
            image_index = 0;
            state = 2;
        }
    }
    break;

    // 2 — ATTACK (7 frames: 0..6)
    case 2:
    {
		var half  = sprite_get_number(anim_attack) div 2;
		var local = floor(image_index) mod half;


        // Optional: tiny drift during early attack frames only
        if (local <= 2) {
            var s2 = (move_approach_spd * 0.25) * dt;
            x += lengthdir_x(s2, attack_dir);
            y += lengthdir_y(s2, attack_dir);
        }

        // Hit window (adjust if you want)
        if (!attack_hit_done && local >= 2 && local <= 4) {
            attack_hit_done = true;

            if (point_distance(x, y, pl.x, pl.y) <= attack_range + 10) {
                if (!is_undefined(SCRIPT_ENEMY_HIT_PLAYER)) {
                    SCRIPT_ENEMY_HIT_PLAYER(id, pl, attack_dir);
                }
            }
        }

        // Attack finished -> FLEE
        if (local >= 6) {
            cooldown = attack_cooldown;

            // Run directly away from player
            flee_dir  = point_direction(pl.x, pl.y, x, y);
            flee_time = flee_time_max;

            state = 3;
        }
    }
    break;

    // 3 — FLEE (run away, then go back to chase after cooldown)
    case 3:
    {
        var s3 = move_retreat_spd * dt;
        x += lengthdir_x(s3, flee_dir);
        y += lengthdir_y(s3, flee_dir);

        flee_time -= dt;

        // Once it has fled a bit, it can chase again
        // (but it still cannot attack until cooldown reaches 0)
        if (flee_time <= 0) {
            state = 1;
        }
    }
    break;
}

// --- Death: drop held weapon once, then die ---
if (stats.hp <= 0) {

    if (!dropped_on_death) {
        dropped_on_death = true;

        // Safety: if carry_weapon_id is set but weapon_id isn't, sync it
        if (weapon_id == "none" && carry_weapon_id != "none") {
            weapon_id = carry_weapon_id;
        }

        // Drop weapon if holding anything
        if (weapon_id != "none") {
            char_drop_weapon(id);
        }
    }
	image_blend = c_white;
	just_hit = false;
    instance_destroy();
    exit;
}

// --- hurt flash
if (just_hit) image_blend = c_red; else image_blend = c_white;
just_hit = false;

// --- ANIMATION (Unified) ---
var face_lr = (pl.x < x) ? -1 : 1;
var anim_state = (state == 3) ? 1 : state; // flee -> move

var ctx = {
    state: anim_state,
    face_lr: face_lr,

    spr_idle:   anim_idle,
    spr_move:   anim_walk,
    spr_attack: anim_attack,
    spr_hurt:   anim_idle,
    spr_dead:   anim_idle,

    sheet_mode: "LR_HALF",

    spd_idle: 0.15,
    spd_move: 0.9,
    spd_attack: 0.9
};

SCRIPT_UNIT_ANIM_UPDATE(ctx);
