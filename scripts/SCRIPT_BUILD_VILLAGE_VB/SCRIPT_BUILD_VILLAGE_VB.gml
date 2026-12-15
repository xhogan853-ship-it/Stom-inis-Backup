/// SCRIPT_BUILD_VILLAGE_VB(_w, _h, _d)
function SCRIPT_BUILD_VILLAGE_VB(_w, _h, _d)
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

    var c = c_white;

    // Helper to get UVs for a sprite
    function _uvs(_spr) {
        var u = sprite_get_uvs(_spr, 0);
        return { x1: u[0], y1: u[1], x2: u[2], y2: u[3],
                 tex: sprite_get_texture(_spr, 0) };
    }

    var uv_top   = _uvs(SPR_VILLAGE_ROOF);
    var uv_front = _uvs(SPR_VILLAGE_FACE);
    var uv_back  = _uvs(SPR_VILLAGE_BACK);
    var uv_right = _uvs(SPR_VILLAGE_RIGHT);
    var uv_left  = _uvs(SPR_VILLAGE_LEFT);

	// TOP FACE — fix UV orientation
	var c = c_white;
	vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x1, uv_top.y2);
	vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x2, uv_top.y2);
	vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x2, uv_top.y1);
	vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x1, uv_top.y2);
	vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x2, uv_top.y1);
	vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c, 1); vertex_texcoord(vb, uv_top.x1, uv_top.y1);

	// FRONT FACE — flip UVs vertically to fix upside down
	var c_front = make_color_rgb(200, 200, 200);
	vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x1, uv_front.y2);
	vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x2, uv_front.y2);
	vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x2, uv_front.y1);
	vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x1, uv_front.y2);
	vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x2, uv_front.y1);
	vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_front, 1); vertex_texcoord(vb, uv_front.x1, uv_front.y1);
    // -------------------------------------------------------
    // BACK FACE
    // -------------------------------------------------------
    var c_back = make_color_rgb(160, 160, 160);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x1, uv_back.y1);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x2, uv_back.y1);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x2, uv_back.y2);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x1, uv_back.y1);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x2, uv_back.y2);
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c_back, 1); vertex_texcoord(vb, uv_back.x1, uv_back.y2);

    // -------------------------------------------------------
    // RIGHT FACE
    // -------------------------------------------------------
    var c_right = make_color_rgb(180, 180, 180);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x1, uv_right.y1);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x2, uv_right.y1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x2, uv_right.y2);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x1, uv_right.y1);
    vertex_position_3d(vb,  hw,  hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x2, uv_right.y2);
    vertex_position_3d(vb,  hw, -hd,  hh); vertex_colour(vb, c_right, 1); vertex_texcoord(vb, uv_right.x1, uv_right.y2);

    // -------------------------------------------------------
    // LEFT FACE
    // -------------------------------------------------------
    var c_left = make_color_rgb(140, 140, 140);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x1, uv_left.y1);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x2, uv_left.y1);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x2, uv_left.y2);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x1, uv_left.y1);
    vertex_position_3d(vb, -hw,  hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x2, uv_left.y2);
    vertex_position_3d(vb, -hw, -hd,  hh); vertex_colour(vb, c_left, 1); vertex_texcoord(vb, uv_left.x1, uv_left.y2);

    // -------------------------------------------------------
    // BOTTOM FACE — transparent, never visible
    // -------------------------------------------------------
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 0, 0);
    vertex_position_3d(vb,  hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 1, 0);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 1, 1);
    vertex_position_3d(vb, -hw, -hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 0, 0);
    vertex_position_3d(vb,  hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 1, 1);
    vertex_position_3d(vb, -hw,  hd, -hh); vertex_colour(vb, c_white, 0); vertex_texcoord(vb, 0, 0);

    vertex_end(vb);
    vertex_freeze(vb);

    return { vb: vb, fmt: fmt, tex: uv_front.tex };
}