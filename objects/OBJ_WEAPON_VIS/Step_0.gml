// OBJ_WEAPON_VIS - Step (L/R only, stable)

if (!instance_exists(owner)) { instance_destroy(); exit; }
if (!is_struct(global.WEAPONS)) { instance_destroy(); exit; }

var wid = "none";

// Tini: show carried weapon above head
if (owner.object_index == OBJ_ENEMY_TINI) {
    if (variable_instance_exists(owner, "carry_weapon_id"))
        wid = owner.carry_weapon_id;
} else {
    // everyone else: normal equipped weapon
    if (variable_instance_exists(owner, "weapon_id"))
        wid = owner.weapon_id;
}

if (wid == "none") { instance_destroy(); exit; }

var wpn = weapon_get(wid);
if (wpn.id == "none") { instance_destroy(); exit; }


// =====================================================
// 🔥 SPECIAL CASE: Tini hovering carry visual
// =====================================================
if (owner.object_index == OBJ_ENEMY_TINI) {

    // Initialize bob timer once
    if (!variable_instance_exists(id, "bob_t"))
        bob_t = irandom(1000);

    bob_t += delta_time * 0.000001;

    var bob = sin(bob_t * 6.0) * 2; // 2px hover bob

	// Center X
	x = owner.x;

	// Put weapon just above the top of Tini's current sprite bbox
	var top_off = (sprite_get_bbox_top(owner.sprite_index) - sprite_get_yoffset(owner.sprite_index));
	y = owner.y + top_off - 8 + bob;   // -8 = gap above head (tweak)

    // Always upright
    image_angle = 0;
    image_xscale = 1;
    image_yscale = 1;

    // Use idle sprite for hover
    sprite_index = wpn.spr_idle;
    image_index = 0;
    image_speed = 0;

    // Draw slightly above owner
    depth = owner.depth - 1;

    exit; // ⛔ stop here so normal hand offsets do not run
}
// =====================================================


// -------------------------------
// Stable left/right direction
// -------------------------------
var lr = 1; // 1 = right, -1 = left

// Prefer intent when not attacking
if (variable_instance_exists(owner, "attack_phase") && owner.attack_phase == 0) {
    if (variable_instance_exists(owner, "hold_dir")) {
        lr = (owner.hold_dir > 90 && owner.hold_dir < 270) ? -1 : 1;
    }
} else {
    // While attacking/sliding, fall back to velocity
    if (variable_instance_exists(owner, "vx")) {
        if (owner.vx < -0.01) lr = -1;
        else if (owner.vx > 0.01) lr = 1;
    }
}

// -------------------------------
// Follow owner with L/R offsets
// wpn.off_x / off_y should be [right, left]
// -------------------------------
var idx = (lr == -1) ? 1 : 0;

x = owner.x + wpn.off_x[idx];
y = owner.y + wpn.off_y[idx];

// Sprite selection
var attacking = (variable_instance_exists(owner, "state") && owner.state == 2);
sprite_index = attacking ? wpn.spr_attack : wpn.spr_idle;

// LR_HALF sheet handling — same as character animator
image_xscale = 1;
image_yscale = 1;

var frames = sprite_get_number(sprite_index);
var half   = max(1, frames div 2);
var local  = image_index - half * floor(image_index / half);
image_index = (lr < 0) ? (half + local) : local;

// Depth: weapon in front
depth = owner.depth - 1;
