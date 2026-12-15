/// OBJ_Game Step

// Safety — initialize clock if missing (persistent instance edge case)
if (!variable_global_exists("time_of_day"))  global.time_of_day  = 0.25;
if (!variable_global_exists("day_length"))   global.day_length   = 1200;
if (!variable_global_exists("day_count"))    global.day_count    = 1;

var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Advance time of day
global.time_of_day += dt / global.day_length;
if (global.time_of_day >= 1) {
    global.time_of_day -= 1;
    global.day_count++;
}
