// Clean up vertex buffer safely
if (variable_instance_exists(id, "box_data") && !is_broken) {
    vertex_delete_buffer(box_data.vb);
    vertex_format_delete(box_data.fmt);
}

