global.player = id;
global.in_battle = true;

faction_id = global.player_faction;

// Tunables
move_speed   = 220;  accel_rate = 2600; decel_rate = 3000;
atk_damage   = 999;    atk_cooldown = 0.25; atk_life = 0.10;
atk_range    = 18;   atk_kb = 240;        atk_kbdur = 0.10;

// Attack timing windows (seconds)
atk_wind    = 0.08;   // wind-up before hit
atk_active  = 0.12;   // hit frames (hitbox lifetime if you like)
atk_recover = 0.12;   // post-swing

// State
vx = 0; vy = 0; facing = 1; next_attack_time = 0;
ifr_max = 0.40; ifr_time = 0;



// Stats (fallback if not injected)
if (!variable_instance_exists(id, "stats")) {
    stats = { hp:10000, hp_max:30, atk:atk_damage, def:2, spd:move_speed };
}
move_speed = (is_undefined(stats.spd) ? move_speed : stats.spd);
atk_damage = (is_undefined(stats.atk) ? atk_damage : stats.atk);

anim_force_reset = false; // you already added this earlier
attack_hits = 0;          // used by SCRIPT_HIT_ENEMY to scale knockback

hold_dir = 0; // direction player is currently holding (movement input)


// Knockback defaults
kb_t = 0; kb_spd = 0; kb_dir = 0;

// Sprites (replace with your resources)
spr_idle   = SPR_Mini_Battle_idle;
spr_run    = SPR_Mini_Battle_Walk;    // <-- use spr_run (not spr_walk) for the anim system
spr_attack = SPR_Mini_Battle_Charge;
spr_hurt   = SPR_Mini_Battle_Hurt;
spr_die    = SPR_Mini_Battle_Die;

// Simple FSM
enum BState { IDLE, RUN, ATTACK, HURT, DIE }
state = BState.IDLE;
state_t = 0;
attack_phase = 0;          // 0=None 1=Wind 2=Active 3=Recover
atk_hitbox_spawned = false;
just_hit = false;

weapon_id = "sword_1";
weapon_vis = noone;

// your facing convention:
facing = 3; // 0 R, 1 L, 2 U, 3 D
facing_lr = 1; // 1 = right, -1 = left


char_equip_weapon(id, weapon_id);


// Attach hat object to player
//hat_inst = instance_create_layer(x, y, "Instances", OBJ_HAT_ATTACH);
//hat_inst.owner = id;
//hat_inst.spr   = SPR_HAT_1;  // your 8x8 hat sprite

// offsets relative to head anchor (tune these)
//hat_inst.xoff = 0; // centers 8px hat if hat origin is top-left
//hat_inst.yoff = 0;  // moves hat down onto head a bit

// Manual head anchor for attachments
//head_xoff = 6;
//head_yoff = -22; // tune this (-14 to -26 usually)


// ======================================================
// Direction Ring – REQUIRED CREATE INITIALIZATION
// ======================================================
show_ring     = true;   // Draw gate
ring_y_offset = -12;     // distance above feet (tweak)
ring_radius   = 11;     // size of ring
ring_segments = 36;     // smoothness
move_dir      = 0;      // direction arrow points

// Magic light attached to player
var light = instance_create_layer(x, y, "Instances", OBJ_LIGHT_SOURCE);
light.light_radius    = 200;
light.light_intensity = 1.2;
light.light_r         = 100;
light.light_g         = 150;
light.light_b         = 255;
light.flicker_speed   = 2.0;
light.flicker_amount  = 0.1;
player_light          = light;


image_speed = 0; // slower, smoother animation control