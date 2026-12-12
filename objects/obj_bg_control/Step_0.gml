timer_x += freq_x;
timer_y += freq_y;

var _pos_x = base_x + dsin(timer_x) * amp_x;
var _pos_y = base_y + dsin(timer_y) * amp_y;

if (bg_layer_id != -1 && layer_exists(bg_layer_id)) {
    layer_x(bg_layer_id, _pos_x);
    layer_y(bg_layer_id, _pos_y);
}