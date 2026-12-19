hitbox_width = 26;
hitbox_height = 32;
var _attack_frames_before_hit = 2;
var _attack_active_frames = 2;
var _steps_per_attack_frame = game_get_speed(gamespeed_fps)
    / sprite_get_speed(spr_player_attak);
appear_delay_frames = ceil(_attack_frames_before_hit * _steps_per_attack_frame);
active_duration_frames = ceil(_attack_active_frames * _steps_per_attack_frame);
owner_id = noone;
activation_timer = 0;
active_timer = 0;
is_active = false;
hit_targets = [];

visible = false;
