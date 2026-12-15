// ===============================
// OBJ_ENEMY_TINI — Create (Battle-only)
// Trickster AI: hover → dash → dropkick → random retreat → repeat
// + Weapon pickup/carry/handoff support
// ===============================

// ------------------------------------------------------
// Core stats
// ------------------------------------------------------
stats = {
    name: "Tini",
    hp: 10, hp_max: 10,
    atk: 2, def: 4, spd: 4
};

// ------------------------------------------------------
// Combat flags
// ------------------------------------------------------
iframes  = 0;
just_hit = false;

// ------------------------------------------------------
// AI state machine (Tini-specific; OK to differ from player)
// 0=Hover, 1=Approach, 2=Attack, 3=Retreat, 4=Hurt, 5=Dead
// ------------------------------------------------------
state    = 0;
_dir_deg = 0;

// ------------------------------------------------------
// Movement tuning (px/sec; scaled from spd)
// ------------------------------------------------------
move_hover_spd    = 60  + stats.spd * 8;
move_approach_spd = 95  + stats.spd * 15;
move_retreat_spd  = 120 + stats.spd * 18;

// IMPORTANT: carry system expects move_speed
// We'll use approach speed as "general purpose" move speed.
move_speed = move_approach_spd;

// ------------------------------------------------------
// Ranges (px)
// ------------------------------------------------------
hover_min          = 96;
hover_max          = 144;
attack_range       = 26;
attack_rearm_dist  = attack_range + 18;
stop_dist          = attack_range - 6; // prevent body overlap with player
can_attack         = true;

// ------------------------------------------------------
// Timers / cooldowns
// ------------------------------------------------------
cooldown      = 0;        // time until next engage (sec)
ifr_time      = 0;
ifr_max       = 0.25;     // i-frames when hurt
backoff_time  = 0;
backoff_dir   = 0;

flee_time_max   = 0.60;
attack_cooldown = 0.80;

flee_time = 0;
flee_dir  = 0;

// ------------------------------------------------------
// Attack bookkeeping
// ------------------------------------------------------
attack_hit_done = false;
attack_dir      = 0;
retreat_t       = 0;

// ------------------------------------------------------
// Weapon pickup/carry/handoff (Tini)
// ------------------------------------------------------
weapon_id   = "none";   // what Tini is currently holding (for visuals + drop)
weapon_vis  = noone;    // instance of OBJ_WEAPON_VIS (if you use it)
carry_weapon_id  = "none";
carry_weapon_vis = noone;
carry_target     = noone;

carry_state  = 0;     // 0 none, 1 move_to_weapon, 2 pickup_anim, 3 carry_to_mini, 4 give_anim
pickup_obj   = noone;
pickup_range = 18;

did_grab = false;
did_give = false;

// Action sprites
spr_pickup = SPR_TINI_ENEMY_PICKUP;
spr_give   = SPR_TINI_ENEMY_DROP;

// ------------------------------------------------------
// Animation sprites (Tini)
// ------------------------------------------------------
anim_idle   = SPR_TINI_ENEMY_IDLE;
anim_walk   = SPR_TINI_ENEMY_WALK;
anim_attack = SPR_TINI_ENEMY_DROPKICK;

anim_spd_idle   = 1;
anim_spd_walk   = 2;
anim_spd_attack = 1;

// Layout type for your L/R slicing script
// 0 split sheet, 1 single-direction, 2 separate L/R (future)
anim_layout = 0;

// Facing cache (degrees) for L/R split stability
facing = 0;

// ------------------------------------------------------
// Collision / separation
// ------------------------------------------------------
hit_r        = 10;
sep_strength = 220;

// ------------------------------------------------------
// Name fade
// ------------------------------------------------------
name_alpha = 0;

dropped_on_death = false;

faction_id = "foul_fledglings"; // overwritten by battle controller

// Small jitter so multiples don't sync perfectly
engage_delay = irandom_range(0, 12) * 0.01;

// Let step/anim scripts control speeds
image_speed = 0;



