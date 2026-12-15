/// SCRIPT_BUILD_BOX_VB(_w, _h, _d, _spr)
function SCRIPT_BUILD_BOX_VB(_w, _h, _d, _spr)
{
    var vf = vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    var fmt = vertex_format_end();

    var vb = vertex_create_buffer();
    vertex_begin(vb, fmt);

    var hw = _w * 0.5;
    var hh = _h * 0.5;
    var hd = _d * 0.5;

    // Get correct UV coordinates from texture atlas
    var _tex = sprite_get_texture(_spr, 0);
    var uvs  = sprite_get_uvs(_spr, 0);
    var tx1  = uvs[0];
    var ty1  = uvs[1];
    var tx2  = uvs[2];
    var ty2  = uvs[3];

    var c = c_white;
	
	gpu_set_blendmode(bm_normal);
	gpu_set_alphatestenable(false);
    // ... rest of your face code stays exactly the same

    // Top face
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, tx1, ty2);

    // Front face — slightly darkened
    var c_front = make_color_rgb(200, 200, 200);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, tx1, ty2);

    // Right face — slightly darker
    var c_right = make_color_rgb(170, 170, 170);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, tx1, ty2);

    // Left face — darker
    var c_left = make_color_rgb(140, 140, 140);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, tx1, ty2);

    // Back face — darkest
    var c_back = make_color_rgb(110, 110, 110);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, tx1, ty2);

    // Bottom face — transparent
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx2, ty1);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx1, ty1);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx2, ty2);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, tx1, ty2);

    vertex_end(vb);
    vertex_freeze(vb);

    return { vb: vb, fmt: fmt, tex: _tex };
}