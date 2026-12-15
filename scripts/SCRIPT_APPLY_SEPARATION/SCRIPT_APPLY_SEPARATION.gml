/// SCRIPT_APPLY_SEPARATION(_self, _hit_r, _sep_strength, _obj_a, _obj_b)
/// Pushes _self away from nearby enemies (anti-clump).
/// _obj_a and _obj_b are the enemy object types to separate from (ex: MINI and TINI).
function SCRIPT_APPLY_SEPARATION(_self, _hit_r, _sep_strength, _obj_a, _obj_b)
{
    if (!instance_exists(_self)) exit;

    var push_x = 0;
    var push_y = 0;

    var list = ds_list_create();

    // Gather nearby instances (both types)
    collision_circle_list(_self.x, _self.y, _hit_r * 2, _obj_a, false, true, list, true);
    if (_obj_b != _obj_a) {
        collision_circle_list(_self.x, _self.y, _hit_r * 2, _obj_b, false, true, list, true);
    }

    for (var i = 0; i < ds_list_size(list); i++) {
        var o = list[| i];
        if (o == _self) continue;

        // Need the other enemy's hit radius too
        var o_hit_r = variable_instance_exists(o, "hit_r") ? o.hit_r : _hit_r;

        var dx = _self.x - o.x;
        var dy = _self.y - o.y;
        var d  = sqrt(dx*dx + dy*dy);

        var min_d = _hit_r + o_hit_r;

        if (d > 0 && d < min_d) {
            var overlap = (min_d - d) / min_d;
            push_x += (dx / d) * overlap;
            push_y += (dy / d) * overlap;
        }
    }

    ds_list_destroy(list);

    // Apply push
    _self.x += push_x * _sep_strength;
    _self.y += push_y * _sep_strength;
}
