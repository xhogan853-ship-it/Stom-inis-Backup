// ======================================================
// OBJ_PL_MINI_BATTLE — Step (Reorganized / Cleaner)
// ======================================================

// ======================================================
// 1) DELTA TIME
// ======================================================
var dt = clamp(delta_time * 0.000001, 0, 0.05);

// ======================================================
// 2) INPUT (Disabled ONLY during attack)
// ======================================================
var ix = 0;
var iy = 0;

if (attack_phase == 0) {
    ix = keyboard_check(global.controls.move_right)
       - keyboard_check(global.controls.move_left);

    iy = keyboard_check(global.controls.move_down)
       - keyboard_check(global.controls.move_up);
}


// --- Normalize Movement Input ---
var len = sqrt(ix * ix + iy * iy);
var moving = (len > 0);

if (moving) {
    ix /= len;
    iy /= len;
}

// --- Update held direction (keep your original behavior) ---
if (moving && attack_phase == 0) {
    hold_dir = point_direction(0, 0, ix, iy);
}

if (instance_exists(player_light)) {
    player_light.x = x;
    player_light.y = y;
}

// ======================================================
// 3) WEAPON INTERACTIONS
// ======================================================
// Press E to pick up (or make automatic by removing key check)
if (keyboard_check_pressed(global.controls.pickup)) {
    char_try_pickup_weapon(id);
}

if (keyboard_check_pressed(global.controls.drop)) {
    char_drop_weapon(id);
}


// ======================================================
// 4) FACING (Sticky LEFT/RIGHT only)
// ======================================================
// Make sure facing_lr exists from Create: facing_lr = 1;

if (attack_phase == 0) {
    // prefer input intent
    if (ix > 0.01) facing_lr = 1;
    else if (ix < -0.01) facing_lr = -1;
} else {
    // while attacking/sliding, use velocity
    if (vx > 0.01) facing_lr = 1;
    else if (vx < -0.01) facing_lr = -1;
}

// ======================================================
// 5) TARGET VELOCITY (Accel/Decel)
// ======================================================
// Phase rules:
// 0 = normal movement
// 1 = buffer/start-up: NO movement
// 2 = charge: movement is controlled by charge code
// 3 = taper: movement is controlled by taper code

var tx, ty;

if (attack_phase == 0) {
    tx = moving ? ix * move_speed : 0;
    ty = moving ? iy * move_speed : 0;
}
else if (attack_phase == 1) {
    // buffer: hard lock
    tx = 0;
    ty = 0;
}
else {
    // phases 2 and 3 keep whatever vx/vy your attack code sets
    tx = vx;
    ty = vy;
}

var ax = (abs(tx) > abs(vx)) ? accel_rate : decel_rate;
var ay = (abs(ty) > abs(vy)) ? accel_rate : decel_rate;

var dx = tx - vx;
var step_x = ax * dt;
vx = (abs(dx) <= step_x) ? tx : vx + sign(dx) * step_x;

var dy = ty - vy;
var step_y = ay * dt;
vy = (abs(dy) <= step_y) ? ty : vy + sign(dy) * step_y;

// ======================================================
// 6) MOVEMENT & COLLISION
// ======================================================
x += vx * dt;
if (!place_free(x, y)) {
    var sx = sign(vx * dt);
    if (sx != 0) {
        while (!place_free(x - sx, y)) x -= sx;
    }
    vx = 0;
}

y += vy * dt;
if (!place_free(x, y)) {
    var sy = sign(vy * dt);
    if (sy != 0) {
        while (!place_free(x, y - sy)) y -= sy;
    }
    vy = 0;
}

// --- Update Facing (Only if NOT attacking) ---
if (moving && attack_phase == 0) {
    facing = point_direction(0, 0, vx, vy);
}

// ======================================================
// 7) ATTACK SYSTEM — 36f (18R+18L) Burst Charge + Multi-Hit
// ======================================================

// --- Attack Input ---
if (keyboard_check_pressed(global.controls.attack1) 
    && attack_phase == 0 
    && stats.hp > 0) 
{
    state = 2;
    attack_phase = 1;        // start-up
	vx = 0;
    vy = 0;

    image_index = 0;
//    image_speed = 0.1;
    charge_dir = facing;     // lock direction
    attack_hits = 0;         // for weakened knockback scaling
}

// --- Attack Phase Control ---
switch (attack_phase) {

    case 1: // 🟦 START-UP (local frames 0–3)
        {
            var frame = floor(image_index) mod 18;  // local frame within R/L half
            if (frame >= 3) attack_phase = 2;       // begin CHARGE at local frame 4
        }
        break;

    case 2: // 🟥 CHARGE (local frames 4–14) — includes Burst early + Multi-Hit window
        {
            var frame = floor(image_index) mod 18;

            // --- Burst Acceleration (frames 4–6) ---
            var spd_mult = (frame <= 6) ? 1.9 : 1.5; // extra push early for impact
            vx = lengthdir_x(move_speed * spd_mult, charge_dir);
            vy = lengthdir_y(move_speed * spd_mult, charge_dir);

            // --- Multi-Hit Precise Window (your condition is 3–16) ---
            if (frame >= 3 && frame <= 16) {
                SCRIPT_HIT_ENEMY(id, charge_dir, frame); // per-frame hit
            }

            // --- Move to taper at local frame 15 ---
            if (frame >= 15) attack_phase = 3;
        }
        break;

    case 3: // 🟨 TAPER (local frames 15–17)
        {
            vx *= 0.4;
            vy *= 0.4;

            // Exit at end of local frame 17 (i.e., frame 18 of this half)
            var frame = floor(image_index) mod 18;
            if (frame >= 17) {
                attack_phase = 0;
                state = 0;
                anim_force_reset = true; // ensure animator releases

                // === Resume movement cleanly (no forced sliding)
                var ixx = keyboard_check(global.controls.move_right) - keyboard_check(global.controls.move_left);	
				var iyy = keyboard_check(global.controls.move_down)  - keyboard_check(global.controls.move_up);
                var input_len = sqrt(ixx * ixx + iyy * iyy);

                if (input_len > 0) {
                    vx = (ixx / input_len) * move_speed;
                    vy = (iyy / input_len) * move_speed;
                } else {
                    vx *= 0.85;
                    vy *= 0.85;
                }
            }
        }
        break;
}

// ======================================================
// 8) PLAYER STATE MACHINE
// ======================================================
if (stats.hp <= 0) {
    state = 4;
}
else if (just_hit) {
    state = 3;
}
else if (attack_phase > 0) {
    state = 2;  // Attack
}
else if (moving) {
    state = 1;  // Run
}
else {
    state = 0;  // Idle
}

var ctx = {
    state: state,
    face_lr: facing_lr,
    force_reset: anim_force_reset,

    spr_idle:   spr_idle,
    spr_move:   spr_run,
    spr_attack: spr_attack,
    spr_hurt:   spr_hurt,
    spr_dead:   spr_die,

    sheet_mode: "MIRROR",

    spd_idle: 0.6,
    spd_move: 0.6,
    spd_attack: 0.8,   // <-- lock attack speed here
    spd_hurt: 0.20,
    spd_dead: 0.00
};

SCRIPT_UNIT_ANIM_UPDATE(ctx);



// ======================================================
// 10) HURT FLASH + FLIP
// ======================================================
if (just_hit) image_blend = c_red;
else image_blend = c_white;
just_hit = false;

// Flip based on intended direction (only when player is giving input)
//if (moving && attack_phase == 0) {
//    image_xscale = (hold_dir > 90 && hold_dir < 270) ? -1 : 1;
//} else {
    // fallback to velocity while attacking/sliding
//    if (vx > 0.01) image_xscale = 1;
//    else if (vx < -0.01) image_xscale = -1;
//}

// ======================================================
// 11) DEBUG
// ======================================================
if (keyboard_check_pressed(ord("T"))) {
    var d = instance_create_layer(x + 16, y, "Instances", OBJ_WEAPON_DROP);
    d.weapon_id = "sword_1";
    d.pickup_delay = 0;

    show_debug_message("T pressed in battle pawn step!");
}

//DEBUG CODE ------------------------------------------------------
if (keyboard_check(ord("A")) && keyboard_check(ord("W")) && keyboard_check(ord("O"))) {
    show_debug_message("LEFT+UP+O detected");
}
if (keyboard_check(ord("D")) && keyboard_check(ord("W")) && keyboard_check(ord("O"))) {
    show_debug_message("RIGHT+UP+O detected");
}



// Facing sign for attachments (hat, etc.)
// face_sign = facing_lr

// Reset animation force flag after use
anim_force_reset = false;

// Update move_dir if moving
if (vx != 0 || vy != 0) {
    move_dir = point_direction(0, 0, vx, vy);
}


// -------------------------------------------------------
// DEPTH VS 3D OBJECTS
// -------------------------------------------------------
image_alpha = 1;

with (OBJ_3D_BOX) {
    if (!instance_exists(id)) continue;
    var dist = point_distance(other.x, other.y, x, y);
    if (dist < col_radius + 8) {
        if (other.y < y) {
            // Sprite is behind box — hide it
            other.image_alpha = 0;
        }
        // If other.y >= y sprite is in front — image_alpha stays 1
    }
}

with (OBJ_LOCATION_TOWN) {
    if (!instance_exists(id)) continue;
    var dist = point_distance(other.x, other.y, x, y);
    if (dist < 60) {
        if (other.y < y + 60) {
            other.image_alpha = 0;
        }
    }
}