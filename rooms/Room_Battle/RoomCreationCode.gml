// ---------------------------------------------------------
// Ensure the persistent game manager exists and is reachable
// ---------------------------------------------------------
if (!variable_global_exists("Game") || !instance_exists(global.Game)) {
    global.Game = instance_create_layer(0, 0, "Instances", OBJ_Game);
}
var G = global.Game;

// (Optional safety) make sure no overworld pawn survived into the battle room ✅
if (instance_exists(OBJ_CHAR_OVERWORLD)) with (OBJ_CHAR_OVERWORLD) instance_destroy();




