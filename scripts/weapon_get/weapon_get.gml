/// @function weapon_get(_id)
/// @param {string} _id  The weapon ID to look up
/// @returns {struct}    The weapon data struct, or the "none" fallback
function weapon_get(_id) {
    if (!is_struct(global.WEAPONS)) {
        return {
            id: "none", name: "Fists", atk: 0,
            spr_idle: noone, spr_attack: noone,
            off_x: [0,0], off_y: [0,0],
            depth_rule: "auto"
        };
    }

    if (variable_struct_exists(global.WEAPONS, _id)) {
        return global.WEAPONS[$ _id];
    }

    return global.WEAPONS.none;
}