/// draw_text_outline_black(x, y, text, text_col, text_alpha)
function draw_text_outline_black(_x, _y, _str, _col, _a) {

    // Save what we can
    var a_prev = draw_get_alpha();
    var c_prev = draw_get_color();

    // --- Outline: ALWAYS solid black ---
    draw_set_alpha(1);
    draw_set_color(c_black);
    draw_text(_x - 1, _y, _str);
    draw_text(_x + 1, _y, _str);
    draw_text(_x, _y - 1, _str);
    draw_text(_x, _y + 1, _str);

    // --- Main text: fades ---
    draw_set_alpha(_a);
    draw_set_color(_col);
    draw_text(_x, _y, _str);

    // Restore
    draw_set_alpha(a_prev);
    draw_set_color(c_prev);
}

