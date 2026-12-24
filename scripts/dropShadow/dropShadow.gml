function dropShadow(_offset_x = 0, _offset_y = 0, _radius_x = 9, _radius_y = 2.2) {
    var _px = x;
    var _py = y;
    var _max_dist = 82;
    var _hit_y = noone;

    for (var _i = 0; _i < _max_dist; _i += 2) {
        if (collision_point(_px + _offset_x, _py + _i, obj_collision, true, true) != noone) {
            _hit_y = _py + _i + _offset_y;
            break;
        }
    }

    if (_hit_y != noone) {
        var _dist = (_hit_y - _offset_y) - _py;
        var _t = clamp(1 - (_dist / _max_dist), 0, 1);

        var _rx = lerp(2, _radius_x, _t);
        var _ry = lerp(0.8, _radius_y, _t);
        var _cx = _px + _offset_x;

        draw_set_alpha(0.35 * _t);
        draw_set_color(c_black);
        draw_ellipse(_cx - _rx, _hit_y - _ry, _cx + _rx, _hit_y + _ry, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
}