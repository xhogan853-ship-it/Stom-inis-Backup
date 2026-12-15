function char_equip_weapon(_char, _weapon_id)
{
    _char.weapon_id = _weapon_id;

    if (instance_exists(_char.weapon_vis))
        instance_destroy(_char.weapon_vis);

    if (_weapon_id != "none") {
        _char.weapon_vis = instance_create_layer(_char.x, _char.y, "Instances", OBJ_WEAPON_VIS);
        _char.weapon_vis.owner = _char.id;
    } else {
        _char.weapon_vis = noone;
    }
}

function char_drop_weapon(_owner) {

    if (!instance_exists(_owner)) return;
    if (!variable_instance_exists(_owner, "weapon_id")) return;
    if (_owner.weapon_id == "none") return;

    // Kill held weapon visual if you use it
    if (variable_instance_exists(_owner, "weapon_vis") && instance_exists(_owner.weapon_vis)) {
        instance_destroy(_owner.weapon_vis);
        _owner.weapon_vis = noone;
    }

    // Spawn on a dedicated visible layer if you have it, else fallback
    var layer_name = layer_exists("Drops") ? "Drops" : "Instances";

    var d = instance_create_layer(_owner.x, _owner.y, layer_name, OBJ_WEAPON_DROP);

    // MUST set before drop Create uses it (your Create now guards/fallbacks anyway)
    d.weapon_id = _owner.weapon_id;

    // slight toss so it doesn't sit exactly under feet
    d.x += irandom_range(-6, 6);
    d.y += irandom_range(-6, 6);

    d.pickup_delay = 0.25;
    d.owner = _owner;

    // clear owner weapon last
    _owner.weapon_id = "none";
}



function char_try_pickup_weapon(_char)
{
    var d = instance_place(_char.x, _char.y, OBJ_WEAPON_DROP);

    if (instance_exists(d) && d.pickup_delay <= 0) {

        if (_char.weapon_id != "none")
            char_drop_weapon(_char);

        char_equip_weapon(_char, d.weapon_id);
        instance_destroy(d);
    }
}

function weapon_sprite_from_id(_id) {
    switch (_id) {
        case "sword_1": return SPR_SWORD_1_IDLE_SHEATH;
        default:        return SPR_SWORD_1_IDLE_SHEATH; // fallback so it's never invisible
    }
}


