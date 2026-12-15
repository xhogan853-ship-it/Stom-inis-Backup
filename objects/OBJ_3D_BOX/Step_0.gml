var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Update sort position
sort_y = y + box_size * 0.5;

// -------------------------------------------------------
// PHYSICS
// -------------------------------------------------------
x += vx * dt;
y += vy * dt;

// Bounce off room edges
if (x < box_size * 0.5) {
    x  = box_size * 0.5;
    vx = abs(vx) * bounce;
}
if (x > room_width - box_size * 0.5) {
    x  = room_width - box_size * 0.5;
    vx = -abs(vx) * bounce;
}
if (y < box_size * 0.5) {
    y  = box_size * 0.5;
    vy = abs(vy) * bounce;
}
if (y > room_height - box_size * 0.5) {
    y  = room_height - box_size * 0.5;
    vy = -abs(vy) * bounce;
}

// Apply friction
vx *= friction;
vy *= friction;

if (abs(vx) < 1) vx = 0;
if (abs(vy) < 1) vy = 0;

var spd = point_distance(0, 0, vx, vy);

// -------------------------------------------------------
// KICK COOLDOWN
// -------------------------------------------------------
if (kick_cooldown > 0) kick_cooldown -= dt;

// -------------------------------------------------------
// OVERWORLD — kick when player walks into box
// -------------------------------------------------------
if (instance_exists(OBJ_CHAR_OVERWORLD)) {
    var ow   = instance_find(OBJ_CHAR_OVERWORLD, 0);
    var dist = point_distance(x, y, ow.x, ow.y);
    if (dist < col_radius + 8 && dist > 0) {
        var push_dir = point_direction(x, y, ow.x, ow.y);
        var overlap  = (col_radius + 8) - dist;
        ow.x += lengthdir_x(overlap, push_dir);
        ow.y += lengthdir_y(overlap, push_dir);

        if (kick_cooldown <= 0) {
            var kick_dir = point_direction(ow.x, ow.y, x, y);
            var kick_spd = point_distance(ow.x, ow.y, x, y) * 8;
            vx += lengthdir_x(kick_spd, kick_dir);
            vy += lengthdir_y(kick_spd, kick_dir);
            kick_cooldown = 0.15;
        }
    }
}

// -------------------------------------------------------
// BATTLE — kick when player attacks near box
// -------------------------------------------------------
if (instance_exists(OBJ_PL_MINI_BATTLE)) {
    var pl   = instance_find(OBJ_PL_MINI_BATTLE, 0);
    var dist = point_distance(x, y, pl.x, pl.y);

    if (dist < col_radius + 8 && dist > 0) {
        var push_dir = point_direction(x, y, pl.x, pl.y);
        var overlap  = (col_radius + 8) - dist;
        pl.x += lengthdir_x(overlap, push_dir);
        pl.y += lengthdir_y(overlap, push_dir);

        if (kick_cooldown <= 0) {
            var kick_dir = point_direction(pl.x, pl.y, x, y);
            vx += lengthdir_x(500, kick_dir);
            vy += lengthdir_y(500, kick_dir);
            kick_cooldown = 0.15;
        }
    }

    if (variable_instance_exists(pl, "state") && pl.state == 2) {
        var atk_dist = point_distance(x, y, pl.x, pl.y);
        if (atk_dist < col_radius + 32 && kick_cooldown <= 0) {
            var kick_dir = point_direction(pl.x, pl.y, x, y);
            vx += lengthdir_x(1200, kick_dir);
            vy += lengthdir_y(1200, kick_dir);
            kick_cooldown = 0.3;
            hp--;
        }
    }
}

// -------------------------------------------------------
// BATTLE — box hits enemies while moving
// -------------------------------------------------------
var box_kick_damage = kick_damage;
var box_kick_kb     = kick_kb;
var box_bounce      = bounce;

with (OBJ_ENEMY_MINI_BATTLE) {
    var dist = point_distance(x, y, other.x, other.y);
    if (dist < other.col_radius + 16 && dist > 0) {
        combat_apply_hit(
            other, id,
            box_kick_damage,
            point_direction(other.x, other.y, x, y),
            box_kick_kb,
            { ifr: 0.3, show_damage: false }
        );
        var bounce_dir = point_direction(x, y, other.x, other.y) + 180;
        vx = lengthdir_x(spd * box_bounce, bounce_dir);
        vy = lengthdir_y(spd * box_bounce, bounce_dir);
        vx *= 0.5;
        vy *= 0.5;
    }
}

with (OBJ_ENEMY_TINI) {
    var dist = point_distance(x, y, other.x, other.y);
    if (dist < other.col_radius + 16 && dist > 0) {
        combat_apply_hit(
            other, id,
            box_kick_damage,
            point_direction(other.x, other.y, x, y),
            box_kick_kb,
            { ifr: 0.3, show_damage: false }
        );
        var bounce_dir = point_direction(x, y, other.x, other.y) + 180;
        vx = lengthdir_x(spd * box_bounce, bounce_dir);
        vy = lengthdir_y(spd * box_bounce, bounce_dir);
        vx *= 0.5;
        vy *= 0.5;
    }
}

// -------------------------------------------------------
// BOX TO BOX COLLISION
// -------------------------------------------------------
with (OBJ_3D_BOX) {
    if (id == other.id) continue;
    var dist     = point_distance(x, y, other.x, other.y);
    var min_dist = col_radius + other.col_radius;
    if (dist < min_dist && dist > 0) {
        var push_dir = point_direction(other.x, other.y, x, y);
        var overlap  = min_dist - dist;
        x       += lengthdir_x(overlap * 0.5, push_dir);
        y       += lengthdir_y(overlap * 0.5, push_dir);
        other.x -= lengthdir_x(overlap * 0.5, push_dir);
        other.y -= lengthdir_y(overlap * 0.5, push_dir);

        var spd_other = point_distance(0, 0, other.vx, other.vy);
        var spd_self  = point_distance(0, 0, vx, vy);

        if (spd_other > spd_self) {
            var transfer_dir = point_direction(other.x, other.y, x, y);
            vx += lengthdir_x(spd_other * 0.8, transfer_dir);
            vy += lengthdir_y(spd_other * 0.8, transfer_dir);
            other.vx *= 0.3;
            other.vy *= 0.3;
        }
    }
}

// -------------------------------------------------------
// BARRIER COLLISION
// -------------------------------------------------------
with (OBJ_BARRIER) {
    var closest_x = clamp(other.x, bbox_left,  bbox_right);
    var closest_y = clamp(other.y, bbox_top,   bbox_bottom);
    var dist      = point_distance(other.x, other.y, closest_x, closest_y);

    if (dist < other.col_radius && dist > 0) {
        var push_dir = point_direction(closest_x, closest_y, other.x, other.y);
        var overlap  = other.col_radius - dist;
        other.x += lengthdir_x(overlap, push_dir);
        other.y += lengthdir_y(overlap, push_dir);

        var spd  = point_distance(0, 0, other.vx, other.vy);
        var bx   = bbox_left + (bbox_right  - bbox_left) * 0.5;
        var by   = bbox_top  + (bbox_bottom - bbox_top)  * 0.5;
        var bw   = (bbox_right  - bbox_left) * 0.5;
        var bh   = (bbox_bottom - bbox_top)  * 0.5;

        if (spd > 0) {
            var dx = abs(other.x - bx) / max(1, bw);
            var dy = abs(other.y - by) / max(1, bh);

            if (dx > dy) {
                other.vx = -other.vx * other.bounce;
            } else {
                other.vy = -other.vy * other.bounce;
            }
        }
    }
}

// -------------------------------------------------------
// ENEMY COLLISION WITH BOX — push enemies away
// -------------------------------------------------------
with (OBJ_ENEMY_MINI_BATTLE) {
    var dist = point_distance(x, y, other.x, other.y);
    if (dist < other.col_radius + 16 && dist > 0) {
        var push_dir = point_direction(x, y, other.x, other.y);
        var overlap  = (other.col_radius + 16) - dist;
        x += lengthdir_x(overlap, push_dir);
        y += lengthdir_y(overlap, push_dir);
    }
}

with (OBJ_ENEMY_TINI) {
    var dist = point_distance(x, y, other.x, other.y);
    if (dist < other.col_radius + 8 && dist > 0) {
        var push_dir = point_direction(x, y, other.x, other.y);
        var overlap  = (other.col_radius + 8) - dist;
        x += lengthdir_x(overlap, push_dir);
        y += lengthdir_y(overlap, push_dir);
    }
}

// -------------------------------------------------------
// DESTRUCTION
// -------------------------------------------------------
if (is_destructible && hp <= 0 && !is_broken) {
    is_broken = true;
    vertex_delete_buffer(box_data.vb);
    vertex_format_delete(box_data.fmt);
    instance_destroy();
}