if (global.game_paused || !gravity_enabled) {
    vertical_speed = 0;
    exit;
}

// Aplica gravedad al objeto y limita su velocidad de caida.
vertical_speed = min(vertical_speed + gravity_acceleration, terminal_velocity);

var _direction = sign(vertical_speed);
var _remaining = abs(vertical_speed);

// El movimiento en pasos de un pixel evita atravesar colisiones a alta velocidad.
while (_remaining > 0) {
    var _step = min(_remaining, 1) * _direction;
    var _platform = noone;
    var _collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _collision_count; _i++) {
        var _candidate = instance_find(collision_object, _i);
        if (_candidate == id || !_candidate.blocks_movement) continue;
        if (!place_meeting(x, y + _step, _candidate)) continue;

        var _can_pass_one_way = _candidate.one_way
            && (_direction < 0 || bbox_bottom > _candidate.bbox_top);
        if (_can_pass_one_way) continue;

        _platform = _candidate;
        break;
    }

    if (_platform != noone) {
        if (_direction > 0) {
            y = _platform.bbox_top - (bbox_bottom - y);
        } else {
            y = _platform.bbox_bottom - (bbox_top - y);
        }
        vertical_speed = 0;
        break;
    }

    y += _step;
    _remaining -= abs(_step);
}
