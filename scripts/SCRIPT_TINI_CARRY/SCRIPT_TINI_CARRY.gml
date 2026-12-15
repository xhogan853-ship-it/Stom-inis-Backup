function tini_find_weapon_drop(_x, _y) {
    var d = instance_nearest(_x, _y, OBJ_WEAPON_DROP);
    if (instance_exists(d) && point_distance(_x, _y, d.x, d.y) < 220) return d;
    return noone;
}

function tini_find_mini_needing_weapon(_x, _y) {
    var best = noone;
    var best_d = 999999;

    with (OBJ_ENEMY_MINI_BATTLE) {
        if (weapon_id == "none") {
            var dd = point_distance(_x, _y, x, y);
            if (dd < best_d) { best_d = dd; best = id; }
        }
    }
    return best;
}

function tini_update_carry(_dt) {
    switch (carry_state) {

		case 1:
			{
			if (!instance_exists(pickup_obj)) { carry_state = 0; exit; }

			var dir = point_direction(x, y, pickup_obj.x, pickup_obj.y);
			var step_spd = (variable_instance_exists(id, "move_speed") ? move_speed : 120) * _dt;

				x += lengthdir_x(step_spd, dir);
				y += lengthdir_y(step_spd, dir);

			if (point_distance(x,y,pickup_obj.x,pickup_obj.y) <= pickup_range) {
					carry_state = 2;
					sprite_index = spr_pickup;
					image_index = 0;
					image_speed = 0.4;
					did_grab = false;
			}
		}
		break;


case 2: // pickup anim
{
    var grab_frame = 3;

	if (!did_grab && floor(image_index) >= grab_frame) {
		 did_grab = true;

	if (instance_exists(pickup_obj)) {
        carry_weapon_id = pickup_obj.weapon_id;
        instance_destroy(pickup_obj);
    }

    // ✅ Visual-only attach (no equipping)
    char_attach_carried_weapon_visual(id, carry_weapon_id);
}


    if (image_index >= image_number - 1) {
        carry_state = (carry_weapon_id != "none") ? 3 : 0;
        image_speed = 0;
    }
}
break;


		case 3:
	{
			if (carry_weapon_id == "none") { carry_state = 0; exit; }

			if (!instance_exists(carry_target)) {
				 carry_target = tini_find_mini_needing_weapon(x, y);
			if (carry_target == noone) { carry_state = 0; exit; }
		}

		 var dir = point_direction(x, y, carry_target.x, carry_target.y);
			var step_spd = (variable_instance_exists(id, "move_speed") ? move_speed : 120) * _dt;

				x += lengthdir_x(step_spd, dir);
				 y += lengthdir_y(step_spd, dir);

    if (point_distance(x,y,carry_target.x,carry_target.y) <= 22) {
        carry_state = 4;
        sprite_index = spr_give;
        image_index = 0;
        image_speed = 0.4;
        did_give = false;
    }
}
break;


case 4: // give anim
{
    var give_frame = 3;

    if (!did_give && floor(image_index) >= give_frame) {
        did_give = true;

        if (instance_exists(carry_target)) {
            with (carry_target) {
                weapon_id = other.carry_weapon_id;
                char_equip_weapon(id, weapon_id);
            }
        }

        // ✅ NEW: clear Tini visuals after handoff
        carry_weapon_id = "none";

        if (instance_exists(weapon_vis)) instance_destroy(weapon_vis);
        weapon_vis = noone;
    }

    if (image_index >= image_number - 1) {
        carry_state = 0;
        image_speed = 0;
    }
}
break;

    }
}
