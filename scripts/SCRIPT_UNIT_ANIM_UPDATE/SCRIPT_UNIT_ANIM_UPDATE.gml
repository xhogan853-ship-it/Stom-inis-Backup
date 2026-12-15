/// SCRIPT_UNIT_ANIM_UPDATE(_ctx)
/// Unified animator for LR-half sheets.
/// Uses ONLY variable_struct_exists/get (no dot reads of missing fields, no ds_map [ ? ]).
function SCRIPT_UNIT_ANIM_UPDATE(_ctx)
{
    
    // rest of your existing code...
    if (is_undefined(_ctx) || !is_struct(_ctx)) exit;
	
	    // --- dead guard ---
    if (variable_instance_exists(id, "is_dead") && is_dead) exit;

    // --- safe struct get helper (inline pattern) ---
    // (No nested functions to avoid capture weirdness.)
    var st = 0;
    if (variable_struct_exists(_ctx, "state")) st = variable_struct_get(_ctx, "state");

    // spr_idle is required
    if (!variable_struct_exists(_ctx, "spr_idle")) exit;

    var spr_idle = variable_struct_get(_ctx, "spr_idle");

    var spr_move   = variable_struct_exists(_ctx, "spr_move")   ? variable_struct_get(_ctx, "spr_move")   : spr_idle;
    var spr_attack = variable_struct_exists(_ctx, "spr_attack") ? variable_struct_get(_ctx, "spr_attack") : spr_idle;
    var spr_hurt   = variable_struct_exists(_ctx, "spr_hurt")   ? variable_struct_get(_ctx, "spr_hurt")   : spr_idle;
    var spr_dead   = variable_struct_exists(_ctx, "spr_dead")   ? variable_struct_get(_ctx, "spr_dead")   : spr_idle;

    // pick sprite by state
    var spr = spr_idle;
    if (st == 1) spr = spr_move;
    else if (st == 2) spr = spr_attack;
    else if (st == 3) spr = spr_hurt;
    else if (st == 4) spr = spr_dead;

    // force reset?
    var force_reset = false;
    if (variable_struct_exists(_ctx, "force_reset")) force_reset = variable_struct_get(_ctx, "force_reset");

    // apply sprite change/reset
    if (sprite_index != spr) {
        sprite_index = spr;
        image_index  = 0;
    } else if (force_reset) {
        image_index = 0;
    }

    // speeds
    var spd_idle   = variable_struct_exists(_ctx, "spd_idle")   ? variable_struct_get(_ctx, "spd_idle")   : 0.15;
    var spd_move   = variable_struct_exists(_ctx, "spd_move")   ? variable_struct_get(_ctx, "spd_move")   : 0.25;
    var spd_attack = variable_struct_exists(_ctx, "spd_attack") ? variable_struct_get(_ctx, "spd_attack") : 0.35;
    var spd_hurt   = variable_struct_exists(_ctx, "spd_hurt")   ? variable_struct_get(_ctx, "spd_hurt")   : 0.20;
    var spd_dead   = variable_struct_exists(_ctx, "spd_dead")   ? variable_struct_get(_ctx, "spd_dead")   : 0.00;

    if (st == 1) image_speed = spd_move;
    else if (st == 2) image_speed = spd_attack;
    else if (st == 3) image_speed = spd_hurt;
    else if (st == 4) image_speed = spd_dead;
    else image_speed = spd_idle;

    // face_lr + sheet_mode
    var face_lr = variable_struct_exists(_ctx, "face_lr") ? variable_struct_get(_ctx, "face_lr") : 1;
    if (face_lr == 0) face_lr = 1;

    var sheet_mode = variable_struct_exists(_ctx, "sheet_mode") ? variable_struct_get(_ctx, "sheet_mode") : "LR_HALF";

    if (sheet_mode == "LR_HALF") {
        image_xscale = 1;

        var frames = sprite_get_number(sprite_index);
        var half   = max(1, frames div 2);

        // preserve fractional progress within half
        var local = image_index - half * floor(image_index / half);

        image_index = (face_lr < 0) ? (half + local) : local;
    } else {
        image_xscale = (face_lr < 0) ? -1 : 1;
    }
}
