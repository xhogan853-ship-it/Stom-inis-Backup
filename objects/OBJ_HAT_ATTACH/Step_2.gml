// =======================================
// OBJ_HAT_ATTACH — End Step (FINAL CLEAN)
// =======================================

// Destroy if owner is gone
if (!instance_exists(owner)) {
    instance_destroy();
    exit;
}

// Get facing sign from owner
var fs = variable_instance_exists(owner, "face_sign") ? owner.face_sign : 1;

// Copy facing to hat
image_xscale = fs;
image_yscale = 1;
image_angle  = 0;

// Base head anchor from owner
var hx = owner.x + owner.head_xoff;
var hy = owner.y + owner.head_yoff;

// Left-facing correction (tune -1..-3 if needed)
if (fs < 0) {
    hx -= 2;
}

// Apply hat-specific offsets (mirrored with facing)
x = hx + xoff * fs;
y = hy + yoff;

// Ensure correct diorama sorting
sort_y    = owner.bbox_bottom;
sort_bias = 1;
