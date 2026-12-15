// OBJ_HAT_ATTACH — Create
owner = noone;

spr = SPR_HAT_1;          // hat sprite
sub = 0;

xoff = 6;
yoff = 0;

// sorting helpers used by camera renderer
sort_y = 0;           // override sort key (we'll set to owner's bbox_bottom)
sort_bias = 1;        // draw AFTER owner if same sort_y
