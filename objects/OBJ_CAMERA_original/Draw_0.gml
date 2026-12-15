/// OBJ_CAMERA_original — Draw (sorted diorama pass)

var n = instance_number(PAR_OBJ);
draw_ids = array_create(n);

var k = 0;
with (PAR_OBJ) {
    other.draw_ids[k++] = id;
}

array_sort(draw_ids, function(a, b) {
    var ay = variable_instance_exists(a, "sort_y") ? a.sort_y : a.bbox_bottom;
    var by = variable_instance_exists(b, "sort_y") ? b.sort_y : b.bbox_bottom;
    if (ay != by) return ay - by;
    var ab = variable_instance_exists(a, "sort_bias") ? a.sort_bias : 0;
    var bb = variable_instance_exists(b, "sort_bias") ? b.sort_bias : 0;
    return ab - bb;
});

for (var i = 0; i < n; i++) {
    var inst = draw_ids[i];
    if (!instance_exists(inst)) continue;
    if (variable_instance_exists(inst, "is_dead") && inst.is_dead) continue;
    if (!sprite_exists(inst.sprite_index)) continue;
    if (inst.sprite_index < 0) continue;

    var use_faction = variable_instance_exists(inst, "faction_id") &&
                      (inst.object_index == OBJ_PL_MINI_BATTLE ||
                       inst.object_index == OBJ_ENEMY_MINI_BATTLE ||
                       inst.object_index == OBJ_ENEMY_TINI);

    if (use_faction) {
        var desat = 0.0;

        var pl = instance_exists(OBJ_PL_MINI_BATTLE)
               ? instance_find(OBJ_PL_MINI_BATTLE, 0)
               : noone;

        if (pl != noone && inst.id != pl.id) {
            var dist        = point_distance(inst.x, inst.y, pl.x, pl.y);
            var desat_start = 300;
            var desat_full  = 500;
            desat = clamp((dist - desat_start) / (desat_full - desat_start), 0.0, 1.0);
        }

        with (inst) {
            SCRIPT_DRAW_WITH_FACTION(faction_id, desat);
        }
    } else {
        shader_set(SHD_Diorama);
        with (inst) {
            event_perform(ev_draw, 0);
        }
        shader_reset();
    }
}