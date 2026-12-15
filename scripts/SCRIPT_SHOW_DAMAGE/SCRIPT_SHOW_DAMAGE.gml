/// @desc Creates a floating damage number
/// @param value
/// @param x
/// @param y
/// @param color
function SCRIPT_SHOW_DAMAGE(_val, _x, _y, _color)
{
    var layer_name = "Effects";

    // If the Effects layer doesn't exist in this room, fall back to Instances
    if (!layer_exists(layer_name)) layer_name = "Instances";

    var dmg = instance_create_layer(_x, _y, layer_name, OBJ_DAMAGE_NUMBER);
    dmg.text  = string(_val);
    dmg.color = _color;
    // dmg.font = fnt_damage; // optional
    return dmg;
}
