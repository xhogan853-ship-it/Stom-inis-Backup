box_size   = 16;
box_data = SCRIPT_BUILD_BOX_VB(box_size, box_size, box_size, SPR_BOX_TEXTURE);
col_radius = 8;
sort_y = y + box_size * 0.5;
sort_bias  = 0;

vx              = 0;
vy              = 0;
friction        = 0.95;
bounce          = 0.8;
hp              = 5;
is_destructible = true;
is_broken       = false;
kick_damage     = 8;
kick_kb         = 200;
kick_cooldown   = 0;

image_alpha = 1;