/// OBJ_CAMERA_original — Draw Begin
/// Sets diorama camera matrices only (no clearing)

// Pick a valid follow target (battle follow_id first, otherwise overworld player)
var targ = noone;
if (variable_instance_exists(id, "follow_id") && instance_exists(follow_id)) {
    targ = follow_id;
} else if (instance_exists(OBJ_CHAR_OVERWORLD)) {
    targ = instance_find(OBJ_CHAR_OVERWORLD, 0);
} else if (instance_exists(OBJ_PL_MINI_BATTLE)) {
    targ = instance_find(OBJ_PL_MINI_BATTLE, 0);
}

if (targ == noone) exit;

// Delta time
var dt = clamp(delta_time * 0.000001, 0, 0.05);

// Smooth ONLY in battle (so overworld feels snappy unless you want it smoothed too)
var xto, yto;

if (variable_global_exists("in_battle") && global.in_battle) {

    // Init once per battle
    if (!cam_initialized) {
        cam_tx = targ.x;
        cam_ty = targ.y;
        cam_initialized = true;
    }

    // Smooth toward target
    cam_tx += (targ.x - cam_tx) * cam_lag * dt;
    cam_ty += (targ.y - cam_ty) * cam_lag * dt;

    xto = cam_tx;
    yto = cam_ty;

} else {

    // Overworld: no smoothing
    cam_initialized = false;
    xto = targ.x;
    yto = targ.y;
}

var zto = 0;

// ---------------------------
// HERE is where zoom fits
// ---------------------------
var xfrom = xto;
var yfrom, zfrom;

if (variable_global_exists("in_battle") && global.in_battle) {
    // Battle framing (unchanged)
    yfrom = yto + 150;
    zfrom = 75;
} else {
    // Overworld framing (zoomed out)
    yfrom = yto + 220;  // <- adjust
    zfrom = 115;        // <- adjust
}

// IMPORTANT: use the camera assigned to viewport 0
var cam = view_get_camera(0);
if (cam == noone) exit;

// Apply view + projection (keep your feel)
camera_set_view_mat(cam, matrix_build_lookat(xfrom, yfrom, zfrom, xto, yto, zto, 0, 0, 1));
camera_set_proj_mat(cam, matrix_build_projection_perspective_fov(
    -60,
    -window_get_width() / window_get_height(),
    1,
    1000
));
camera_apply(cam);


// Clear depth buffer so 3D objects don't interfere with sprite sorting
gpu_set_zwriteenable(false);
gpu_set_ztestenable(false);