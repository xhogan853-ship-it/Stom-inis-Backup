/// OBJ_CAMERA_original — Create

follow_id = noone;

// (Optional) cache camera id; Draw Begin can still use view_get_camera(0)
cam_id = view_get_camera(0);

shake = 0;
function CAMERA_SHAKE(_amt) {
    shake = max(shake, _amt);
}

// Window/surface (your current setup)
window_set_size(1600, 900);
surface_resize(application_surface, 1600, 900);
window_center();

layer_force_draw_depth(true, 0);

// Battle camera smoothing
cam_tx = 0;
cam_ty = 0;
cam_initialized = false;

cam_lag = 8; // 4 = floaty, 12 = tight

