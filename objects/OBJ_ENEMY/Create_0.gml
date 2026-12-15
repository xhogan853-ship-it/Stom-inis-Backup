// ===============================
// OBJ_ENEMY — Create (Overworld)
// ===============================

// Will be overwritten by territory system later
// Default faction — overwritten by territory system later
if (variable_global_exists("factions")) {
    faction_id = "foul_fledglings";
} else {
    faction_id = "foul_fledglings"; // safe default
}
// --- Encounter tuning (set per-instance in Room Editor or leave these defaults)
if (!variable_instance_exists(id,"region"))       region       = "plains";
if (!variable_instance_exists(id,"encounter_id")) encounter_id = 1;
//if (!variable_instance_exists(id,"min_group"))    min_group    = 1; --- evil code
//if (!variable_instance_exists(id,"max_group"))    max_group    = 3; --- evil code 



// --- Chase / detection tuning (px / px-sec)
move_speed  = 90;     // chase speed (pixels per second)
sight_range = 320;    // begin chasing if player is within this range
stop_range  = 16;     // treat as "touch" at or inside this distance

// --- Facing mode
face_mode_rotate = true;   // true = rotate sprite (image_angle)
face_mode_flip   = false;  // set true if you prefer left/right flip instead

// --- Internal state
state = 0;  // 0=idle, 1=chase, 2=freeze



