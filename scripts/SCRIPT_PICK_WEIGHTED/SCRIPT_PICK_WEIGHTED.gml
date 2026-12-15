/// SCRIPT_PICK_WEIGHTED(_pool)
/// _pool = [ {obj:..., w:...}, ... ]
function SCRIPT_PICK_WEIGHTED(_pool)
{
    var total = 0;
    for (var i = 0; i < array_length(_pool); i++) total += _pool[i].w;

    var r = irandom(total - 1);
    var acc = 0;

    for (var i = 0; i < array_length(_pool); i++) {
        acc += _pool[i].w;
        if (r < acc) return _pool[i].obj;
    }

    return _pool[0].obj;
}
