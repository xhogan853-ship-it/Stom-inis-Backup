/// SCRIPT_LIGHTING_INIT()
function SCRIPT_LIGHTING_INIT()
{
    if (!variable_global_exists("time_of_day"))  global.time_of_day  = 0.25;
    if (!variable_global_exists("day_length"))   global.day_length   = 600;
    if (!variable_global_exists("day_count"))    global.day_count    = 1;

    global.surf_lighting = -1;
    global.surf_bloom    = -1;
    global.light_sources = ds_list_create();
    global.lighting_initialized = true;
}

/// get_ambient_light()
/// Returns lighting settings based on current time of day
function get_ambient_light()
{
    if (!variable_global_exists("time_of_day")) {
        return {
            color:      c_white,
            darkness:   0.0,
            tint:       [1.0, 1.0, 1.0],
            brightness: 1.0,
            contrast:   1.0
        };
    }

    var t = global.time_of_day;

    if (t < 0.15) return {
        color:      make_color_rgb(10, 15, 40),
        darkness:   0.85,
        tint:       [0.4, 0.5, 0.8],
        brightness: 0.6,
        contrast:   1.1
    };
    else if (t < 0.28) {
        var blend = (t - 0.15) / 0.13;
        return {
            color:      merge_color(make_color_rgb(10, 15, 40), make_color_rgb(80, 40, 60), blend),
            darkness:   lerp(0.85, 0.50, blend),
            tint:       [lerp(0.4, 0.8, blend), lerp(0.5, 0.5, blend), lerp(0.8, 0.6, blend)],
            brightness: lerp(0.6, 0.85, blend),
            contrast:   lerp(1.1, 1.05, blend)
        };
    }
    else if (t < 0.35) {
        var blend = (t - 0.28) / 0.07;
        return {
            color:      merge_color(make_color_rgb(80, 40, 60), make_color_rgb(200, 120, 60), blend),
            darkness:   lerp(0.50, 0.15, blend),
            tint:       [lerp(0.8, 1.0, blend), lerp(0.5, 0.85, blend), lerp(0.6, 0.6, blend)],
            brightness: lerp(0.85, 1.0, blend),
            contrast:   lerp(1.05, 1.0, blend)
        };
    }
    else if (t < 0.65) return {
        color:      make_color_rgb(255, 255, 255),
        darkness:   0.0,
        tint:       [1.0, 1.0, 1.0],
        brightness: 1.0,
        contrast:   1.0
    };
    else if (t < 0.75) {
        var blend = (t - 0.65) / 0.10;
        return {
            color:      merge_color(make_color_rgb(255, 255, 255), make_color_rgb(180, 80, 40), blend),
            darkness:   lerp(0.0, 0.30, blend),
            tint:       [lerp(1.0, 1.0, blend), lerp(1.0, 0.6, blend), lerp(1.0, 0.4, blend)],
            brightness: lerp(1.0, 0.85, blend),
            contrast:   lerp(1.0, 1.05, blend)
        };
    }
    else {
        var blend = (t - 0.75) / 0.25;
        return {
            color:      merge_color(make_color_rgb(180, 80, 40), make_color_rgb(10, 15, 40), blend),
            darkness:   lerp(0.30, 0.85, blend),
            tint:       [lerp(1.0, 0.4, blend), lerp(0.6, 0.5, blend), lerp(0.4, 0.8, blend)],
            brightness: lerp(0.85, 0.6, blend),
            contrast:   lerp(1.05, 1.1, blend)
        };
    }
}