/// OBJ_CHAR_OVERWORLD -> Room Start
// Position is handled by OBJ_OVERWORLD_SPAWN — just make sure Game manager exists
if (!variable_global_exists("Game") || !instance_exists(global.Game)) {
    global.Game = instance_create_layer(0, 0, "Instances", OBJ_Game);
}

// Point camera at this player
global.Game.follow_id = id;
global.player = id;