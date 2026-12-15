// Only run in battle
if (!variable_global_exists("in_battle") || !global.in_battle) exit;
if (follow_id == noone || !instance_exists(follow_id)) exit;

var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Target
var tx = follow_id.x;
var ty = follow_id.y;

// Look-ahead (uses vx/vy if present)
var vx = 0, vy = 0;
if (variable_instance_exists(follow_id, "vx")) vx = follow_id.vx;
if (variable_instance_exists(follow_id, "vy")) vy = follow_id.vy;

tx += clamp(vx, -300, 300) * (lookahead_px / 300);
ty += clamp(vy, -300, 300) * (lookahead_px / 300);

// Initialize
if (cam_x == 0 && cam_y == 0) { cam_x = tx; cam_y = ty; }

// Spring
var dx = tx - cam_x;
var dy = ty - cam_y;

cam_xv += dx * lag_strength * dt;
cam_yv += dy * lag_strength * dt;

cam_xv -= cam_xv * damping * dt;
cam_yv -= cam_yv * damping * dt;

cam_x += cam_xv;
cam_y += cam_yv;

// Subtle drift
hand_t += dt;
cam_x += handheld_px * sin(hand_t * 7.0);
cam_y += handheld_px * sin(hand_t * 8.3 + 1.7);

// Store for Draw Begin
xto = cam_x;
yto = cam_y;
zto = 0;

xfrom = cam_x;
yfrom = cam_y + 150;
zfrom = 75;

var cam = instance_find(OBJ_CAMERA_original, 0);
if (instance_exists(cam)) cam.cam_inited = false;



/*
// OBJ_CAMERA_original — Step (Battle handheld follow)

var cam = cam_id;
var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Safety
if (follow_id == noone || !instance_exists(follow_id)) exit;


// Cache view size
var vw = camera_get_view_width(cam);
var vh = camera_get_view_height(cam);

// Target = player center (no lead for now; lead can be added later)
var tx = follow_id.x;
var ty = follow_id.y;

var target_x = tx - vw * 0.5;
var target_y = ty - vh * 0.5;

// Init persistent camera pos once
if (!variable_instance_exists(id, "cam_x")) cam_x = target_x;
if (!variable_instance_exists(id, "cam_y")) cam_y = target_y;

// --- Handheld drift (subtle “operator” feel)
if (!variable_instance_exists(id, "hand_t")) hand_t = 0;
hand_t += dt;

var drift_amp = 10;    // pixels (try 2–6)
var drift_spd = 1.3;  // speed
var drift_x = drift_amp * sin(hand_t * (drift_spd * 6.0));
var drift_y = drift_amp * sin(hand_t * (drift_spd * 7.3) + 1.7);

// --- Smooth follow (lag)
var smooth = 4; // lower = looser/handheld, higher = tighter
var k = 1 - power(0.001, dt * smooth);

cam_x = lerp(cam_x, target_x + drift_x, k);
cam_y = lerp(cam_y, target_y + drift_y, k);

// Optional clamp so camera doesn’t show outside room
cam_x = clamp(cam_x, 0, room_width  - vw);
cam_y = clamp(cam_y, 0, room_height - vh);

// Optional shake support
if (!variable_instance_exists(id, "shake")) shake = 0;
shake = max(0, shake - dt * 25);

var sx = (random(2) - 1) * shake;
var sy = (random(2) - 1) * shake;

// Apply
camera_set_view_pos(cam, cam_x + sx, cam_y + sy);
