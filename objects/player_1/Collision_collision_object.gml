if (!other.blocks_movement) exit;

// Guarda los bordes antes del movimiento de este paso para resolver
// correctamente cruces rapidos y colisiones laterales.
var _previous_left = bbox_left - (x - collision_previous_x);
var _previous_right = bbox_right - (x - collision_previous_x);
var _previous_top = bbox_top - (y - collision_previous_y);
var _previous_bottom = bbox_bottom - (y - collision_previous_y);
var _is_one_way = other.one_way;

// Las plataformas de un solo sentido solo se pueden pisar desde arriba.
if (_is_one_way) {
    if (drop_through_timer > 0
        || move_y <= 0
        || _previous_bottom > other.bbox_top
        || bbox_bottom < other.bbox_top) {
        exit;
    }

    y = other.bbox_top - (bbox_bottom - y);
    move_y = 0;
    grounded = true;
    exit;
}

// Detecta que lado del objeto solido fue cruzado durante este paso.
var _crossed_top = move_y > 0
    && _previous_bottom <= other.bbox_top
    && bbox_bottom >= other.bbox_top;
var _crossed_bottom = move_y < 0
    && _previous_top >= other.bbox_bottom
    && bbox_top <= other.bbox_bottom;
var _crossed_left = move_x > 0
    && _previous_right <= other.bbox_left
    && bbox_right >= other.bbox_left;
var _crossed_right = move_x < 0
    && _previous_left >= other.bbox_right
    && bbox_left <= other.bbox_right;

if (_crossed_left) {
    x = other.bbox_left - (bbox_right - x);
    move_x = 0;
} else if (_crossed_right) {
    x = other.bbox_right - (bbox_left - x);
    move_x = 0;
} else if (_crossed_top) {
    y = other.bbox_top - (bbox_bottom - y);
    move_y = 0;
    grounded = true;
} else if (_crossed_bottom) {
    y = other.bbox_bottom - (bbox_top - y);
    move_y = 0;
} else {
    if (bbox_bottom <= other.bbox_top || bbox_top >= other.bbox_bottom) exit;

    var _player_center_x = (_previous_left + _previous_right) * 0.5;
    var _other_center_x = (other.bbox_left + other.bbox_right) * 0.5;
    if (_player_center_x <= _other_center_x) {
        x = other.bbox_left - (bbox_right - x);
    } else {
        x = other.bbox_right - (bbox_left - x);
    }
    move_x = 0;
}
