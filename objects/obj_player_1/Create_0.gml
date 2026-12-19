// Valores globales de movimiento. Modificar estos valores permite ajustar
// velocidades, aceleraciones, gravedad y comportamiento de las habilidades.
motion_tuning = {
    walk_speed: 1,
    run_speed: 3,
    crouch_speed: 0.5,
    ground_acceleration: 0.12,
    ground_deceleration: 0.16,
    run_acceleration: 0.045,
    run_deceleration: 1.1,
    air_acceleration: 0.42,
    air_deceleration: 0.18,
    gravity_rise: 0.48,
    gravity_fall: 0.65,
    terminal_velocity: 8, // Velocidad máxima de caída
    jump_speed: -8, // Velocidad inicial del salto
    jump_cut: 0.50, // Factor de reducción de velocidad al soltar el salto
    coyote_frames: 6, // Frames de tiempo para permitir saltos en el aire
    jump_buffer_frames: 5,
    drop_through_frames: 8,
    max_air_jumps: 0,
    stair_climb_speed: 2,
    push_strength: 5,
    push_quantum: 0.2, // Cantidad de movimiento que se acumula antes de empujar un objeto
    special_attack_hitbox_offset: 0, // Separacion frente al jugador
	invulnerable: false,
	invulnerable_time: 0
};

// Estado inicial del jugador y variables persistentes entre pasos.
move_x = 0;
move_y = 0;
collision_previous_x = x;
collision_previous_y = y;
on_stairs = false;
climb_attached = false;
climb_detached = false;
grounded = false;
facing = 1; // 1 = derecha, -1 = izquierda
horizontal_priority = 0;
motion_state = "falling";
air_action = "";
jump_release_speed = motion_tuning.jump_speed * motion_tuning.jump_cut;
air_jumps_left = motion_tuning.max_air_jumps;
coyote_timer = 0;
jump_buffer_timer = 0;
drop_through_timer = 0;
spawn_x = x;
spawn_y = y;
is_paused = false;
global.game_paused = false;
pause_previous_image_speed = 1;
ability_equipped_pressed = false;
special_ability_pressed = false;
push_chain_clear = false;
push_accumulator = 0;
push_accumulator_direction = 0;
is_pushing = false;
is_attacking = false;

find_collision_at = function(_check_x, _check_y, _require_blocking, _require_pushable, _require_climbable) {
    var _collision_count = instance_number(obj_collision);

    for (var _i = 0; _i < _collision_count; _i++) {
        var _candidate = instance_find(obj_collision, _i);
        if (_require_blocking && !_candidate.blocks_movement) continue;
        if (_require_pushable && !_candidate.can_push) continue;
        if (_require_climbable && !_candidate.can_climb) continue;
        if (place_meeting(_check_x, _check_y, _candidate)) return _candidate;
    }

    return noone;
};

kill_enemy = function(_enemy) {
    if (_enemy == noone || _enemy.is_dead) return;

    _enemy.is_dead = true;
    _enemy.sprite_index = _enemy.spr_dead;
    _enemy.image_index = 0;
    audio_play_sound(_enemy.sfx_dead, 1, false);
};

attack_enemy = function(_enemy) {
    if (_enemy == noone) return;

    if (_enemy.object_index == obj_crab) {
        kill_enemy(_enemy);
    } else if (_enemy.object_index == obj_palm) {
        if (_enemy.muerto) return;

        _enemy.hp -= 1;
        if (_enemy.hp <= 0) {
            _enemy.muerto = true;
            _enemy.sprite_index = spr_palm_dead_0;
            _enemy.image_index = 0;
            _enemy.image_speed = 1;
        }
    } else if (_enemy.object_index == obj_palm_projectile) {
        _enemy.desvaneciendo = true;
        _enemy.speed = 0;
        _enemy.gravity = 0;
    }
};

is_dead = false;

global.is_instance_in_view = function(_instance, _padding) {
    if (_instance == noone || !instance_exists(_instance)) return false;

    var _camera = view_get_camera(0);
    var _view_left = camera_get_view_x(_camera) - _padding;
    var _view_top = camera_get_view_y(_camera) - _padding;
    var _view_right = _view_left + camera_get_view_width(_camera) + _padding * 2;
    var _view_bottom = _view_top + camera_get_view_height(_camera) + _padding * 2;

    return _instance.bbox_right >= _view_left
        && _instance.bbox_left <= _view_right
        && _instance.bbox_bottom >= _view_top
        && _instance.bbox_top <= _view_bottom;
};