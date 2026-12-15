
var pl = instance_exists(OBJ_PL_MINI_BATTLE) ? instance_find(OBJ_PL_MINI_BATTLE, 0) : noone;

// ---------- Lose condition ----------
var player_dead = false;
if (pl == noone) {
    player_dead = true;
} else {
    var pl_hp = (variable_instance_exists(pl, "stats") && variable_struct_exists(pl.stats, "hp")) ? pl.stats.hp : 0;
    player_dead = (pl_hp <= 0);
}

if (player_dead) {
    SCRIPT_BATTLE_END(false);
    exit;
}

// ---------- Win condition ----------
// Fixed: check BOTH enemy types so battles end correctly
if (instance_number(OBJ_ENEMY_MINI_BATTLE) == 0 &&
    instance_number(OBJ_ENEMY_TINI) == 0) {

    SCRIPT_BATTLE_END(true);
}

// TEMP — press B to spawn a box at player position
if (keyboard_check_pressed(ord("B"))) {
    var pl = instance_exists(OBJ_PL_MINI_BATTLE)
           ? instance_find(OBJ_PL_MINI_BATTLE, 0)
           : noone;

    var sx = pl != noone ? pl.x + 60 : room_width * 0.5;
    var sy = pl != noone ? pl.y      : room_height * 0.5;

    instance_create_layer(sx, sy, "Instances", OBJ_3D_BOX);
}