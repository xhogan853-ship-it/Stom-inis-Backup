/// SCRIPT_HIT_ENEMY(_attacker, _dir_deg, _frame)
function SCRIPT_HIT_ENEMY(_attacker, _dir_deg, _frame)
{
    if (!instance_exists(_attacker)) return;

    // ---- CONFIG ----
    var hit_range = 26;     // distance from attacker center
    var hit_arc   = 70;     // degrees wide; smaller = more directional
    var dmg       = 1;
    var kb        = 90;

    // pull dmg from attacker stats if present
    if (variable_instance_exists(_attacker, "stats") && is_struct(_attacker.stats)) {
        if (variable_struct_exists(_attacker.stats, "atk")) dmg = _attacker.stats.atk;
    }

    // Optional: per-swing multi-hit limiter (prevents hitting same target every frame)
    // If you WANT per-frame hits, comment this out.
    if (!variable_instance_exists(_attacker, "hit_stamp")) _attacker.hit_stamp = 0;

    // Build a candidate list in a circle around attacker
    var list = ds_list_create();
    collision_circle_list(_attacker.x, _attacker.y, hit_range, OBJ_ENEMY_MINI_BATTLE, false, true, list, true);
    collision_circle_list(_attacker.x, _attacker.y, hit_range, OBJ_ENEMY_TINI,       false, true, list, true);

    for (var i = 0; i < ds_list_size(list); i++)
    {
        var en = list[| i];
        if (!instance_exists(en)) continue;

        // direction filter (arc)
        var ang = angle_difference(_dir_deg, point_direction(_attacker.x, _attacker.y, en.x, en.y));
        if (abs(ang) > hit_arc * 0.5) continue;

        // Apply hit via Combat Core
        var did = combat_apply_hit(
            _attacker,
            en,
            dmg,
            _dir_deg,
            kb,
            {
                ifr: 0.20,
                set_just_hit: true,
                set_hurt_state: true,
                hurt_state_value: 3,
                hurt_time: 0.20
            }
        );

        // If you want ONE hit per frame total, you can break on first success:
        // if (did) break;
    }

    ds_list_destroy(list);
}
