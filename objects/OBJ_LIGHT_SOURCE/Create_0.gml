if (!variable_instance_exists(id, "light_radius"))    light_radius    = 150;
if (!variable_instance_exists(id, "light_intensity")) light_intensity = 1.0;
if (!variable_instance_exists(id, "light_r"))         light_r         = 255;
if (!variable_instance_exists(id, "light_g"))         light_g         = 180;
if (!variable_instance_exists(id, "light_b"))         light_b         = 80;
if (!variable_instance_exists(id, "flicker_speed"))   flicker_speed   = 3.0;
if (!variable_instance_exists(id, "flicker_amount"))  flicker_amount  = 0.15;

flicker_t         = random(100);
current_intensity = light_intensity;

if (variable_global_exists("light_sources")) {
    ds_list_add(global.light_sources, id);
}