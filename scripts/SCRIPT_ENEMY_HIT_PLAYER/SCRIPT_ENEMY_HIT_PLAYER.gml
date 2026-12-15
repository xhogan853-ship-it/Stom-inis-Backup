function SCRIPT_ENEMY_HIT_PLAYER(_enemy, _pl, _dir)
{
    if (!instance_exists(_enemy) || !instance_exists(_pl)) return;

    var dmg = 1;
    if (variable_instance_exists(_enemy, "stats") && is_struct(_enemy.stats) && variable_struct_exists(_enemy.stats, "atk")) {
        dmg = _enemy.stats.atk;
    }

    combat_apply_hit(
        _enemy,
        _pl,
        dmg,
        _dir,
        120, // knockback strength (tune)
        {
            ifr: 0.35,
            set_just_hit: true,
            set_hurt_state: true,     // player supports state=3 hurt
            hurt_state_value: 3,
            hurt_time: 0              // player uses just_hit flag rather than hurt_t
        }
    );
}
