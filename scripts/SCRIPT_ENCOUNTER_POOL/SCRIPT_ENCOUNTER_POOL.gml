/// SCRIPT_ENCOUNTER_POOL(_encID)
/// returns a struct: { min_count, max_count, pool[] }
/// pool entries are: { obj, w }
function SCRIPT_ENCOUNTER_POOL(_encID)
{
    if (argument_count < 1 || is_undefined(_encID)) {
        show_debug_message("!! WARNING: SCRIPT_ENCOUNTER_POOL called without valid encounter_id");
        _encID = 1;
    }

    switch (_encID)
    {
        // Encounter 1: 2-4 enemies, mostly minis, some tinis
        case 1:
            return {
                min_count: 2,
                max_count: 4,
                pool: [
                    { obj: OBJ_ENEMY_MINI_BATTLE, w: 70 },
                    { obj: OBJ_ENEMY_TINI,        w: 30 }
                ]
            };

        // Encounter 2: 1-2 minis only
        case 2:
            return {
                min_count: 1,
                max_count: 2,
                pool: [
                    { obj: OBJ_ENEMY_MINI_BATTLE, w: 100 }
                ]
            };

        // Encounter 3: 2-3 minis only
        case 3:
            return {
                min_count: 2,
                max_count: 3,
                pool: [
                    { obj: OBJ_ENEMY_MINI_BATTLE, w: 100 }
                ]
            };

        // Encounter 4: 3-5 tinis only
        case 4:
            return {
                min_count: 3,
                max_count: 5,
                pool: [
                    { obj: OBJ_ENEMY_TINI, w: 100 }
                ]
            };

        default:
            return {
                min_count: 1,
                max_count: 2,
                pool: [
                    { obj: OBJ_ENEMY_MINI_BATTLE, w: 100 }
                ]
            };
    }
}