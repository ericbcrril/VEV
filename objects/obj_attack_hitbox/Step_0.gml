if (owner_id == noone || !instance_exists(owner_id)) {
    instance_destroy();
    exit;
}

if (!is_active) {
    if (activation_timer < appear_delay_frames) {
        activation_timer += 1;
        exit;
    }

    image_xscale = hitbox_width / sprite_get_width(sprite_index);
    image_yscale = hitbox_height / sprite_get_height(sprite_index);
    mask_index = sprite_index;
    is_active = true;
}

if (active_timer >= active_duration_frames) {
    instance_destroy();
    exit;
}

var _enemy_count = instance_number(obj_crab);
for (var _enemy_index = 0; _enemy_index < _enemy_count; _enemy_index++) {
    var _enemy = instance_find(obj_crab, _enemy_index);
    if (_enemy.is_dead) continue;
    if (!place_meeting(x, y, _enemy)) continue;

    owner_id.kill_enemy(_enemy);
}

active_timer += 1;
