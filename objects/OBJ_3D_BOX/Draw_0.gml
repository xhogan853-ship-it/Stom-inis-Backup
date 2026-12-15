if (is_broken) exit;

var mat_w = matrix_get(matrix_world);
var mat_t = matrix_build(x, y, 0, 0, 0, 0, 1, 1, 1);
matrix_set(matrix_world, matrix_multiply(mat_t, mat_w));

// Enable depth so box draws over everything at its position
gpu_set_zwriteenable(true);
gpu_set_ztestenable(true);

vertex_submit(box_data.vb, pr_trianglelist, box_data.tex);

// Reset depth settings
gpu_set_zwriteenable(false);
gpu_set_ztestenable(false);

matrix_set(matrix_world, mat_w);

