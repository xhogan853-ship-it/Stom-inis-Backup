/// OBJ_WEAPON_DROP — Create

// Expect weapon_id to be set by whoever creates the drop.
// Fallback only if not provided.
if (!variable_instance_exists(id, "weapon_id") || weapon_id == "") {
    weapon_id = "sword_1";
}

// Prevent instant pickup
if (!variable_instance_exists(id, "pickup_delay")) pickup_delay = 0.25;

// Who dropped it (optional)
if (!variable_instance_exists(id, "owner")) owner = noone;

// Lifetime (optional)
if (!variable_instance_exists(id, "ttl")) ttl = -1;

// Pick sprite for this weapon
sprite_index = weapon_sprite_from_id(weapon_id);

// Fallback sprite so it's NEVER invisible
if (sprite_index == -1) sprite_index = SPR_SWORD_DROP; // set this to a real sprite you have

image_index = 0;
image_speed = 0;
image_alpha = 1;
