function char_attach_carried_weapon_visual(_owner, _weapon_id) {
    if (!instance_exists(_owner)) return;

    // Store visual id on owner
    _owner.carry_weapon_id = _weapon_id;

    // Ensure visual exists
    if (!variable_instance_exists(_owner, "weapon_vis") || !instance_exists(_owner.weapon_vis)) {
        _owner.weapon_vis = instance_create_layer(_owner.x, _owner.y, "Instances", OBJ_WEAPON_VIS);
        _owner.weapon_vis.owner = _owner;
    }
}
