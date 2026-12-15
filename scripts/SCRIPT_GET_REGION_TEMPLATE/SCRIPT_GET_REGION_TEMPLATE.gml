/// SCRIPT_GET_REGION_TEMPLATE(_region)
/// Returns a template struct for the given region
function SCRIPT_GET_REGION_TEMPLATE(_region)
{
    switch (string_lower(_region)) {

        case "forest":
            return {
                // Tiles (use tile indices from TS_BRICK for now)
                tiles: [1, 2, 3],

                // Boundary gaps
                gap_size:  3,   // gap width in barrier units
                gap_count: 2,   // gaps per wall

                // Interior clusters
                min_clusters: 3,
                max_clusters: 6,
                cluster_size: 32
            };

        case "plains":
            return {
                tiles: [1, 2, 3],

                // Plains: wider gaps, more open feel
                gap_size:  4,
                gap_count: 3,

                // Fewer interior obstacles
                min_clusters: 1,
                max_clusters: 3,
                cluster_size: 32
            };

        case "castle":
            return {
                tiles: [1, 2, 3],

                // Castle: tight, fewer gaps
                gap_size:  2,
                gap_count: 1,

                // More interior obstacles
                min_clusters: 4,
                max_clusters: 8,
                cluster_size: 32
            };

        default:
            return {
                tiles: [1, 2, 3],
                gap_size:  3,
                gap_count: 2,
                min_clusters: 2,
                max_clusters: 5,
                cluster_size: 32
            };
    }
}