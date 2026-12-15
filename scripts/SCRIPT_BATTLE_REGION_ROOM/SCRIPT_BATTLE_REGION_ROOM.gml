/// SCRIPT_BATTLE_REGION_ROOM(region_name) -> room asset
function SCRIPT_BATTLE_REGION_ROOM(_region) {
    switch (string_lower(_region)) {
        case "forest":  return Room_Battle_Medium;
        case "plains":  return Room_Battle_Large;
        case "castle":  return Room_Battle_Small;
        default:        return Room_Battle_Medium;
    }
}