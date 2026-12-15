// ======================================================
// SCRIPT_COMBAT_CORE.gml
// ======================================================

/// combat_get_hp(_u)
function combat_get_hp(_u)
{
    if (!instance_exists(_u)) return 0;
    if (variable_instance_exists(_u, "stats") && is_struct(_u.stats)) {
        if (variable_struct_exists(_u.stats, "hp")) return _u.stats.hp;
    }
    return variable_instance_exists(_u, "hp") ? _u.hp : 0;
}

/// combat_set_hp(_u, _hp)
function combat_set_hp(_u, _hp)
{
    if (!instance_exists(_u)) exit;
    if (variable_instance_exists(_u, "stats") && is_struct(_u.stats)) {
        if (variable_struct_exists(_u.stats, "hp")) {
            _u.stats.hp = max(0, _hp);
            return;
        }
    }
    if (variable_instance_exists(_u, "hp")) _u.hp = max(0, _hp);
}

/// combat_can_be_hit(_victim, _source)
function combat_can_be_hit(_victim, _source)
{
    if (!instance_exists(_victim)) return false;
    if (combat_get_hp(_victim) <= 0) return false;
    if (variable_instance_exists(_victim, "ifr_time")) {
        if (_victim.ifr_time > 0) return false;
    }
    return true;
}

/// combat_apply_knockback(_victim, _dir_deg, _kb)
function combat_apply_knockback(_victim, _dir_deg, _kb)
{
    if (!instance_exists(_victim)) exit;
    if (_kb <= 0) exit;

    var kx = lengthdir_x(_kb, _dir_deg);
    var ky = lengthdir_y(_kb, _dir_deg);

    if (variable_instance_exists(_victim, "vx") && variable_instance_exists(_victim, "vy")) {
        _victim.vx += kx;
        _victim.vy += ky;
    } else {
        _victim.x += kx;
        _victim.y += ky;
    }
}

/// combat_apply_hit(_source, _victim, _dmg, _dir_deg, _kb, _opts)
function combat_apply_hit(_source, _victim, _dmg, _dir_deg, _kb, _opts)
{
    if (!combat_can_be_hit(_victim, _source)) return false;

    var dmg = max(0, _dmg);

    // defaults
    var ifr              = 0.25;
    var set_just_hit     = true;
    var set_hurt_state   = false;
    var hurt_state_value = 3;
    var hurt_time        = 0;
    var show_damage      = true;

    if (!is_undefined(_opts) && is_struct(_opts)) {
        if (variable_struct_exists(_opts, "ifr"))              ifr              = variable_struct_get(_opts, "ifr");
        if (variable_struct_exists(_opts, "set_just_hit"))     set_just_hit     = variable_struct_get(_opts, "set_just_hit");
        if (variable_struct_exists(_opts, "set_hurt_state"))   set_hurt_state   = variable_struct_get(_opts, "set_hurt_state");
        if (variable_struct_exists(_opts, "hurt_state_value")) hurt_state_value = variable_struct_get(_opts, "hurt_state_value");
        if (variable_struct_exists(_opts, "hurt_time"))        hurt_time        = variable_struct_get(_opts, "hurt_time");
        if (variable_struct_exists(_opts, "show_damage"))      show_damage      = variable_struct_get(_opts, "show_damage");
    }
show_debug_message("show_damage = " + string(show_damage));
    // -------------------------------------------------------
    // ARMOR CALCULATION
    // -------------------------------------------------------
    var has_armor = (variable_instance_exists(_victim, "stats") &&
                     is_struct(_victim.stats) &&
                     variable_struct_exists(_victim.stats, "armor"));

    var hp_dmg    = dmg;
    var armor_dmg = 0;

    if (has_armor) {
        var cur_armor = _victim.stats.armor;
        var max_armor = variable_struct_exists(_victim.stats, "armor_max")
                      ? _victim.stats.armor_max
                      : cur_armor;

        var armor_ratio = clamp(cur_armor / max(1, max_armor), 0, 1);
        hp_dmg    = dmg * (0.15 + (1 - armor_ratio) * 0.85);
        armor_dmg = dmg * armor_ratio * 0.60;
        hp_dmg    = max(1, round(hp_dmg));
        armor_dmg = max(0, round(armor_dmg));
        _victim.stats.armor = max(0, cur_armor - armor_dmg);
    }

    // -------------------------------------------------------
    // APPLY HP DAMAGE
    // -------------------------------------------------------
    var hp0 = combat_get_hp(_victim);
    combat_set_hp(_victim, hp0 - hp_dmg);

    // -------------------------------------------------------
    // DAMAGE NUMBERS
    // -------------------------------------------------------
    if (show_damage) {
        if (hp_dmg > 0 && _victim.object_index != OBJ_PL_MINI_BATTLE
            && _victim.object_index != OBJ_3D_BOX) {
            if (!is_undefined(SCRIPT_SHOW_DAMAGE)) {
                SCRIPT_SHOW_DAMAGE(hp_dmg, _victim.x, _victim.y - 18, c_red);
            }
        }

        if (armor_dmg > 0 && _victim.object_index != OBJ_PL_MINI_BATTLE
            && _victim.object_index != OBJ_3D_BOX) {
            if (!is_undefined(SCRIPT_SHOW_DAMAGE)) {
                SCRIPT_SHOW_DAMAGE(armor_dmg, _victim.x, _victim.y - 32, make_color_rgb(100, 180, 255));
            }
        }
    }

    // -------------------------------------------------------
    // HIT FLAGS AND I-FRAMES
    // -------------------------------------------------------
    if (set_just_hit) {
        if (variable_instance_exists(_victim, "just_hit")) _victim.just_hit = true;
    }
    if (variable_instance_exists(_victim, "ifr_time")) _victim.ifr_time = max(_victim.ifr_time, ifr);

    if (set_hurt_state) {
        if (variable_instance_exists(_victim, "state")) _victim.state = hurt_state_value;
        if (hurt_time > 0 && variable_instance_exists(_victim, "hurt_t")) _victim.hurt_t = max(_victim.hurt_t, hurt_time);
    }

    // -------------------------------------------------------
    // KNOCKBACK
    // -------------------------------------------------------
    combat_apply_knockback(_victim, _dir_deg, _kb);

    return true;
}

/// combat_spawn_damage_number(_x, _y, _amt, _is_crit)
function combat_spawn_damage_number(_x, _y, _amt, _is_crit)
{
    if (asset_get_index("OBJ_DAMAGE_NUMBER") != -1) {
        var d = instance_create_layer(_x, _y, "Instances", OBJ_DAMAGE_NUMBER);
        d.value   = _amt;
        d.is_crit = _is_crit;
    }
}