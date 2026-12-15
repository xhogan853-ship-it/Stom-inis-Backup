function SCRIPT_FACTION_INIT()
{
    if (!variable_global_exists("player_faction")) {
        global.player_faction = "sluggers";
    }

    // -------------------------------------------------------
    // SOURCE COLORS — player blue shades
    // -------------------------------------------------------
    global.src_body_main    = make_color_rgb(109, 207, 247);
    global.src_body_dark    = make_color_rgb(0,   84,  166);
    global.src_body_darkest = make_color_rgb(0,   38,   75);
    global.src_body_outline = make_color_rgb(0,   25,   51);

    global.src_armor_main    = make_color_rgb(109, 207, 247);
    global.src_armor_dark    = make_color_rgb(0,   84,  166);
    global.src_armor_darkest = make_color_rgb(0,   38,   75);

    // Overworld player source colors
    global.src_ow_player_main = make_color_rgb(109, 208, 247);
    global.src_ow_player_dark = make_color_rgb(0,   84,  166);

    // -------------------------------------------------------
    // HELPER
    // -------------------------------------------------------
    function _derive_shades(_main_col) {
        var r = color_get_red(_main_col);
        var g = color_get_green(_main_col);
        var b = color_get_blue(_main_col);

        var dark = make_color_rgb(
            max(0, round(r * 0.35)),
            max(0, round(g * 0.35)),
            max(0, round(b * 0.35))
        );

        var darkest = make_color_rgb(
            max(0, round(r * 0.14)),
            max(0, round(g * 0.14)),
            max(0, round(b * 0.14))
        );

        return { main: _main_col, dark: dark, darkest: darkest };
    }

    // -------------------------------------------------------
    // FACTIONS — Dragon Force 2 drab palette
    // -------------------------------------------------------
    global.factions = {

        // Worn brick red, aged linen armor
        sluggers: {
            name:  "Sluggers",
            body:  _derive_shades(make_color_rgb(122, 48,  48)),
            armor: _derive_shades(make_color_rgb(184, 169, 138))
        },

        // Murky swamp purple, bile green armor
        foul_fledglings: {
            name:  "Foul Fledglings",
            body:  _derive_shades(make_color_rgb(74,  48,  88)),
            armor: _derive_shades(make_color_rgb(58,  84,  48))
        },

        // Deep moss green, dark bark brown armor
        oak_woods: {
            name:  "Oak Woods",
            body:  _derive_shades(make_color_rgb(58,  82,  40)),
            armor: _derive_shades(make_color_rgb(90,  62,  34))
        },

        // Cold iron grey, tarnished steel armor
        ironsides: {
            name:  "Ironsides",
            body:  _derive_shades(make_color_rgb(78,  85,  96)),
            armor: _derive_shades(make_color_rgb(60,  64,  72))
        }
    };

    // Default player faction
    global.player_faction = "sluggers";

    // -------------------------------------------------------
    // ENEMY SOURCE COLORS — red shades
    // -------------------------------------------------------
    global.src_enemy_body_main    = make_color_rgb(238, 28,  36);
    global.src_enemy_body_dark    = make_color_rgb(127, 14,  19);
    global.src_enemy_body_darkest = make_color_rgb(51,  5,    7);

    // Overworld enemy source colors
    global.src_ow_enemy_main = make_color_rgb(238, 28,  36);
    global.src_ow_enemy_dark = make_color_rgb(76,  8,   11);
}