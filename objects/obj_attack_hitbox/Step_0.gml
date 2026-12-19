if (owner_id == noone || !instance_exists(owner_id)) {
    instance_destroy();
    exit;
}

var _hitbox_offset = owner_id.motion_tuning.special_attack_hitbox_offset;
if (owner_id.facing > 0) {
    x = owner_id.bbox_right + _hitbox_offset + hitbox_width * 0.5;
} else {
    x = owner_id.bbox_left - _hitbox_offset - hitbox_width * 0.5;
}
y = (owner_id.bbox_top + owner_id.bbox_bottom) * 0.5;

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

var instance_killed = [obj_crab, obj_palm, obj_palm_projectile];
for (var _object_index = 0; _object_index < array_length(instance_killed); _object_index++) {
    var _enemy_object = instance_killed[_object_index];
    var _enemy_count = instance_number(_enemy_object);

    for (var _enemy_index = 0; _enemy_index < _enemy_count; _enemy_index++) {
        var _enemy = instance_find(_enemy_object, _enemy_index);
        if (!place_meeting(x, y, _enemy)) continue;

        var _already_hit = false;
        for (var _hit_index = 0; _hit_index < array_length(hit_targets); _hit_index++) {
            if (hit_targets[_hit_index] == _enemy) {
                _already_hit = true;
                break;
            }
        }
        if (_already_hit) continue;

        owner_id.attack_enemy(_enemy);
        array_push(hit_targets, _enemy);
    }
}

active_timer += 1;
