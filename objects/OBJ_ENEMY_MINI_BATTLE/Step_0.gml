// ======================================================
// ENEMY STEP — aligned states:
// 0 Idle, 1 Chase, 2 Attack, 3 Hurt, 4 Dead
// Telegraph → Lunge (single hit) with attack_cool as recovery
// ======================================================

if (stats.hp <= 0) {
    is_dead = true;
    image_blend = c_white;

    if (variable_instance_exists(id, "weapon_vis") && instance_exists(weapon_vis)) {
        instance_destroy(weapon_vis);
        weapon_vis = noone;
    }

    instance_destroy();
    exit; // exit here works because we are NOT inside a switch
}



var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Cooldown tick
attack_cool = max(0, attack_cool - dt);

// Resolve player
var pl = (is_undefined(global.player) || !instance_exists(global.player)) ? noone : global.player;

// Distance & direction
var dist_to_pl = 9999;
var dir_to_pl  = direction;
if (pl != noone) {
    dist_to_pl = point_distance(x, y, pl.x, pl.y);
    dir_to_pl  = point_direction(x, y, pl.x, pl.y);
}

// -------------------------------
// Enemy separation (anti-clump)
// -------------------------------
SCRIPT_APPLY_SEPARATION(id, hit_r, sep_strength * dt, OBJ_ENEMY_MINI_BATTLE, OBJ_ENEMY_TINI);

// Name fade (leave as-is)
name_alpha = min(1, name_alpha + 0.06);

// -------------------------------
// Hurt trigger → enter state 3
// -------------------------------
if (just_hit) {
    just_hit = false; // consume immediately

    // Only enter hurt if still alive
    if (stats.hp > 0) {
        telegraph_t = 0;
        attack_done = false;
        image_index = 0;
        image_speed = 0;
        state = 3;
        hurt_t = hurt_dur;
        attack_cool = max(attack_cool, 0.25);
    }
}

// -------------------------------
// State selection (player-style priority)
// -------------------------------
if (stats.hp <= 0) {
    state = 4;
}
else if (state == 3 && hurt_t > 0) {
    state = 3;
}
else if (state == 2) {
    // stay in attack until it finishes (we exit it inside case 2)
    state = 2;
}
else if (pl != noone && dist_to_pl <= detect_range && dist_to_pl > attack_range) {
    state = 1; // chase
}
else {
    state = 0; // idle (in-range or no player)
}

// ============================
// State machine
// ============================
switch (state) {

    // -------------------------
    // 0) IDLE (no movement)
    // -------------------------
    case 0:
    {
        // face player if exists
        if (pl != noone) direction = dir_to_pl;

        // try start attack if in range and not cooling
        if (pl != noone && dist_to_pl <= attack_range && attack_cool <= 0) {
            state        = 2;              // ATTACK
            telegraph_t  = telegraph_dur;
            image_index  = 0;
            image_speed  = 0;
            attack_done  = false;
            charge_dir   = dir_to_pl;      // lock direction
        }
    }
    break;

    // -------------------------
    // 1) CHASE (movement)
    // -------------------------
    case 1:
    {
        if (pl != noone) {
            direction = dir_to_pl;

            var step_spd = move_speed * dt;
            x += lengthdir_x(step_spd, dir_to_pl);
            y += lengthdir_y(step_spd, dir_to_pl);

            // if we enter range, attack (if ready)
            if (dist_to_pl <= attack_range && attack_cool <= 0) {
                state        = 2;
                telegraph_t  = telegraph_dur;
                image_index  = 0;
                image_speed  = 0;
                attack_done  = false;
                charge_dir   = dir_to_pl;
            }
        } else {
            state = 0;
        }
    }
    break;

// -------------------------
// 2) ATTACK (telegraph + lunge) — corrected for unified animator
// -------------------------
case 2:
{
    // Phase A: TELEGRAPH (visual only; animator freezes attack sprite)
    if (telegraph_t > 0) {
        telegraph_t = max(0, telegraph_t - dt);

        var pulse = (1 + sin(current_time * 0.006)) * 0.5;
        image_blend = merge_color(c_white, c_red, pulse * 0.8);

        // Keep facing locked
        direction = charge_dir;

        if (telegraph_t == 0) {
            image_blend = c_white;
            // DO NOT set image_speed here; unified animator resumes it automatically
        }
    }
    else {
        // Lunge phase: use attack sprite's LR-half sheet framing for timing
        var half        = sprite_get_number(spr_attack) div 2;
        var local_frame = floor(image_index) mod half;

        var spd_mult = 0;
        if (local_frame >= 3 && local_frame <= 6)            spd_mult = 1.9;
        else if (local_frame > 6 && local_frame <= 14)       spd_mult = 1.5;
        else if (local_frame >= 15)                          spd_mult = 0.4;

        if (spd_mult > 0) {
            var step_spd = (move_speed * spd_mult) * dt;
            x += lengthdir_x(step_spd, charge_dir);
            y += lengthdir_y(step_spd, charge_dir);
        }

        if (!attack_done && local_frame >= 3 && local_frame <= 16 && pl != noone) {
            if (point_distance(x, y, pl.x, pl.y) <= attack_range + 8) {
                SCRIPT_ENEMY_HIT_PLAYER(id, pl, charge_dir);
                attack_done = true;
            }
        }

        // Finish attack → cooldown handles recovery
        if (local_frame >= 17) {
            attack_cool  = attack_cd_max;
//            image_index  = 0;      // safe to reset frame
            image_blend  = c_white;

            state = 0; // next step will choose idle/chase
        }
    }
}
break;


    // -------------------------
    // 3) HURT
    // -------------------------
    case 3:
    {
        hurt_t = max(0, hurt_t - dt);
        image_blend = c_red;

        if (hurt_t <= 0) {
            image_blend = c_white;
            state = 0;
        }
    }
    break;

}

// --- ANIMATION (Unified) ---
// Lock left/right during ATTACK based on locked charge_dir
var face_lr = 1;

if (state == 2) {
    // charge_dir is locked when attack starts
    face_lr = (lengthdir_x(1, charge_dir) >= 0) ? 1 : -1;
}
else if (pl != noone) {
    face_lr = (pl.x < x) ? -1 : 1;
}

// Telegraph: freeze attack anim on frame 0
var force_reset = false;
var atk_spd = 0.35;

// If you want the telegraph to show the attack pose but NOT animate:
if (state == 2 && telegraph_t > 0) {
    atk_spd = 0;
    force_reset = true; // keep it on first frame
}

// Build ctx
var ctx = {
    state: state,
    face_lr: face_lr,
    force_reset: force_reset,

    spr_idle:   spr_idle,
    spr_move:   spr_walk,
    spr_attack: spr_attack,
    spr_hurt:   spr_idle, // swap to spr_hurt if you have it
    spr_dead:   spr_idle, // swap to spr_die if you add one

    sheet_mode: "LR_HALF",

    spd_idle: 0.6,
    spd_move: 0.6,
    spd_attack: atk_spd,
    spd_hurt: 0.20,
    spd_dead: 0.00
};

// Don't run animator if dead
if (stats.hp <= 0) exit;

SCRIPT_UNIT_ANIM_UPDATE(ctx);


// Reset flash outside telegraph/hurt
if (telegraph_t <= 0 && state != 3) image_blend = c_white;


if (instance_exists(global.player)) {
    show_debug_message("dist to player: " + string(point_distance(x, y, global.player.x, global.player.y)));
}


