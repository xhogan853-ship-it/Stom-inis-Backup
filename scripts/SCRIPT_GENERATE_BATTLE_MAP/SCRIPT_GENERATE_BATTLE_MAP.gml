/// SCRIPT_GENERATE_BATTLE_MAP(_region)
/// Procedurally generates battle map layout based on region template
function SCRIPT_GENERATE_BATTLE_MAP(_region)
{
    // -------------------------------------------------------
    // STEP 1 — Get region template
    // -------------------------------------------------------
    var template = SCRIPT_GET_REGION_TEMPLATE(_region);

    // -------------------------------------------------------
    // STEP 2 — Fill floor tiles
    // -------------------------------------------------------
    var tile_layer = layer_get_id("Tiles_1");
    if (tile_layer != -1) {
        var tilemap = layer_tilemap_get_id(tile_layer);
        if (tilemap != -1) {
            var tile_w = tilemap_get_tile_width(tilemap);
            var tile_h = tilemap_get_tile_height(tilemap);
            var cols   = ceil(room_width  / tile_w);
            var rows   = ceil(room_height / tile_h);

            for (var row = 0; row < rows; row++) {
                for (var col = 0; col < cols; col++) {
                    // Pick a random tile index from the template's tile list
                    var tile_idx = template.tiles[irandom(array_length(template.tiles) - 1)];
                    tilemap_set(tilemap, tile_idx, col, row);
                }
            }
        }
    }

    // -------------------------------------------------------
    // STEP 3 — Generate boundary walls with gaps
    // -------------------------------------------------------
    var barrier_size = 32; // matches your current OBJ_BARRIER sprite size
    var gap_size     = template.gap_size; // how wide gaps are in barrier units

    // --- Top wall ---
    _generate_wall(
        0, 0,
        room_width, 0,
        true, barrier_size, gap_size,
        template.gap_count
    );

    // --- Bottom wall ---
    _generate_wall(
        0, room_height - barrier_size,
        room_width, room_height - barrier_size,
        true, barrier_size, gap_size,
        template.gap_count
    );

    // --- Left wall ---
    _generate_wall(
        0, 0,
        0, room_height,
        false, barrier_size, gap_size,
        template.gap_count
    );

    // --- Right wall ---
    _generate_wall(
        room_width - barrier_size, 0,
        room_width - barrier_size, room_height,
        false, barrier_size, gap_size,
        template.gap_count
    );

    // -------------------------------------------------------
    // STEP 4 — Generate interior obstacle clusters
    // -------------------------------------------------------
    var cluster_count = irandom_range(template.min_clusters, template.max_clusters);
    var margin        = 96; // keep clusters away from edges
    var tries         = 20; // attempts to find a clear spot

    for (var c = 0; c < cluster_count; c++) {
        var placed = false;
        var attempt = 0;

        while (!placed && attempt < tries) {
            attempt++;

            var cx = irandom_range(margin, room_width  - margin);
            var cy = irandom_range(margin, room_height - margin);

            // Make sure cluster doesn't overlap player spawn area
            var player_x = room_width  * 0.25;
            var player_y = room_height * 0.65;

            if (point_distance(cx, cy, player_x, player_y) < 120) continue;

            // Place cluster
            _place_cluster(cx, cy, template.cluster_size, barrier_size);
            placed = true;
        }
    }
}


/// _generate_wall(x1, y1, x2, y2, horizontal, size, gap_size, gap_count)
/// Places barriers along a line with random gaps
function _generate_wall(_x1, _y1, _x2, _y2, _horizontal, _size, _gap_size, _gap_count)
{
    var length = _horizontal ? (_x2 - _x1) : (_y2 - _y1);
    var units  = floor(length / _size);

    // Build array of positions — true = place barrier, false = gap
    var slots = array_create(units, true);

    // Place gaps randomly, always leave first and last unit as wall
    for (var g = 0; g < _gap_count; g++) {
        var gap_start = irandom_range(1, units - _gap_size - 1);
        for (var gi = 0; gi < _gap_size; gi++) {
            if (gap_start + gi < units) {
                slots[gap_start + gi] = false;
            }
        }
    }

    // Spawn barriers
    for (var i = 0; i < units; i++) {
        if (!slots[i]) continue;

        var bx = _horizontal ? (_x1 + i * _size) : _x1;
        var by = _horizontal ? _y1 : (_y1 + i * _size);

        instance_create_layer(bx, by, "Barriers", OBJ_BARRIER);
    }
}


/// _place_cluster(cx, cy, cluster_size, barrier_size)
/// Places a small random cluster of barriers around a point
function _place_cluster(_cx, _cy, _cluster_size, _barrier_size)
{
    var patterns = [
        // L shape
        [[0,0],[1,0],[0,1]],
        // Line of 3
        [[0,0],[1,0],[2,0]],
        // Square 2x2
        [[0,0],[1,0],[0,1],[1,1]],
        // Single
        [[0,0]],
        // T shape
        [[0,0],[1,0],[2,0],[1,1]],
        // Diagonal
        [[0,0],[1,1],[2,2]]
    ];

    // Pick random pattern
    var pattern = patterns[irandom(array_length(patterns) - 1)];

    for (var p = 0; p < array_length(pattern); p++) {
        var bx = _cx + pattern[p][0] * _barrier_size;
        var by = _cy + pattern[p][1] * _barrier_size;
        instance_create_layer(bx, by, "Barriers", OBJ_BARRIER);
    }
}