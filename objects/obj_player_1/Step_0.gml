if (is_dead) 
{
    exit;
}

ability_equipped_pressed = keyboard_check_pressed(ord("Q"));
special_ability_pressed = keyboard_check_pressed(ord("E"));

// La pausa detiene el movimiento y conserva la velocidad de animacion
// para reanudar exactamente desde el estado anterior.
if (keyboard_check_pressed(vk_escape)) {
    is_paused = !is_paused;
    global.game_paused = is_paused;
    if (is_paused) {
        pause_previous_image_speed = image_speed;
        image_speed = 0;
    } else {
        image_speed = pause_previous_image_speed;
    }
}

if (is_paused) exit;

// Entrada horizontal. horizontal_priority recuerda la ultima direccion
// pulsada cuando A y D se mantienen presionadas al mismo tiempo.
var _left_held = keyboard_check(ord("A"));
var _right_held = keyboard_check(ord("D"));
var _left_pressed = keyboard_check_pressed(ord("A"));
var _right_pressed = keyboard_check_pressed(ord("D"));
if (_left_pressed) horizontal_priority = -1;
if (_right_pressed) horizontal_priority = 1;

var _horizontal = 0;
if (_left_held && _right_held) {
    _horizontal = horizontal_priority;
} else if (_left_held) {
    _horizontal = -1;
} else if (_right_held) {
    _horizontal = 1;
}

var _down = keyboard_check(ord("S"));
var _up = keyboard_check(ord("W"));
var _jump_pressed = keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_up);
var _jump_held = keyboard_check(vk_space) || keyboard_check(vk_up);
var _run_held = keyboard_check(vk_shift);
var _was_grounded = grounded;

// Detecta si el jugador esta sobre una plataforma que puede ser escalada.
var _on_stairs = find_collision_at(x, y, false, false, true) != noone;
on_stairs = _on_stairs;
if (!_on_stairs) {
    climb_attached = false;
    climb_detached = false;
}

// Temporizador que permite atravesar plataformas de un solo sentido.
if (drop_through_timer > 0) drop_through_timer -= 1;

// Buffer de salto: conserva la pulsacion unos pocos pasos por si ocurre
// ligeramente antes de que el jugador vuelva a estar apoyado.
if (_jump_pressed) {
    jump_buffer_timer = motion_tuning.jump_buffer_frames;
} else if (jump_buffer_timer > 0) {
    jump_buffer_timer -= 1;
}

// Coyote time permite saltar durante unos pasos despues de salir de una superficie.
if (_was_grounded) {
    coyote_timer = motion_tuning.coyote_frames;
    air_jumps_left = motion_tuning.max_air_jumps;
} else if (coyote_timer > 0) {
    coyote_timer -= 1;
}

var _platform_below = find_collision_at(x, y + 1, true, false, false);
var _on_one_way = _platform_below != noone
    && variable_instance_exists(_platform_below, "one_way")
    && _platform_below.one_way;
var _drop_requested = _down && _jump_pressed && _was_grounded && _on_one_way;
var _jump_started = false;

// Prioridad de acciones de salto:
// 1. bajar por plataforma de un solo sentido;
// 2. salto normal;
// 3. salto doble mientras esta en el aire.
if (_drop_requested) {
    drop_through_timer = motion_tuning.drop_through_frames;
    jump_buffer_timer = 0;
    grounded = false;
    y += 1;
} else if (jump_buffer_timer > 0
    && (_was_grounded || coyote_timer > 0 || climb_attached)) {
	move_y = motion_tuning.jump_speed-abs(move_x/4);
    air_action = "jump";
    jump_release_speed = move_y * motion_tuning.jump_cut;
    jump_buffer_timer = 0;
    coyote_timer = 0;
    grounded = false;
    _jump_started = true;
} else if (jump_buffer_timer > 0 && !_was_grounded && air_jumps_left > 0) {
    move_y = motion_tuning.jump_speed;
    air_action = "double_jump";
    jump_release_speed = move_y * motion_tuning.jump_cut;
    air_jumps_left -= 1;
    jump_buffer_timer = 0;
    grounded = false;
    _jump_started = true;
}
if (_jump_started && climb_attached) {
    climb_attached = false;
    climb_detached = true;
}
if (_on_stairs && _up && air_action != "" && !_jump_started && !climb_detached) {
    climb_attached = true;
}

// Para sujetarse hay que tocar la superficie durante un salto y mantener W.
// Una vez sujeto, W/S controlan el movimiento y soltar las teclas no lo suelta.
var _climbing_stairs = _on_stairs
    && climb_attached
    && !climb_detached
    && !_jump_started
    && !_drop_requested;
if (_climbing_stairs) {
    move_y = (_down - _up) * motion_tuning.stair_climb_speed;
    air_action = "";
}

// Calcula movimiento horizontal mediante aceleracion y desaceleracion
// dependiendo de si el jugador esta en suelo o en el aire.
var _grounded_now = (_was_grounded || _climbing_stairs)
    && !_jump_started
    && !_drop_requested;
var _crouching = _grounded_now && _down;
var _target_speed = _crouching
    ? motion_tuning.crouch_speed
    : (_run_held ? motion_tuning.run_speed : motion_tuning.walk_speed);
var _is_braking = _grounded_now
    && abs(move_x) > 0.1
    && (_horizontal == 0 || sign(move_x) != _horizontal);
var _horizontal_rate;

if (_horizontal != 0) {
    var _target_velocity = _horizontal * _target_speed;

    if (_grounded_now && move_x != 0 && sign(move_x) != _horizontal) {
		_horizontal_rate = abs(move_x) > motion_tuning.walk_speed
            ? motion_tuning.run_deceleration
            : motion_tuning.ground_deceleration;
        move_x = sign(move_x) * max(0, abs(move_x) - _horizontal_rate);
    } else {
        _horizontal_rate = _grounded_now
            ? (_run_held ? motion_tuning.run_acceleration : motion_tuning.ground_acceleration)
            : motion_tuning.air_acceleration;

        if (move_x < _target_velocity) {
            move_x = min(move_x + _horizontal_rate, _target_velocity);
        } else if (move_x > _target_velocity) {
            move_x = max(move_x - _horizontal_rate, _target_velocity);
        }
    }
} else { 
    if (_grounded_now) {
        // Si venias corriendo o superabas walk_speed, el frenado sigue siendo progresivo.
        var _using_run_decel = _run_held || abs(move_x) > motion_tuning.walk_speed;
        _horizontal_rate = _using_run_decel
            ? motion_tuning.run_deceleration
            : motion_tuning.ground_deceleration;
    } else {
        _horizontal_rate = motion_tuning.air_deceleration;
    }

    if (move_x > 0) move_x = max(0, move_x - _horizontal_rate);
    if (move_x < 0) move_x = min(0, move_x + _horizontal_rate);
}

if (_horizontal != 0) facing = _horizontal;

// Soltar temprano el salto aplica un corte de altura en lugar de mantener
// el impulso vertical completo.
if (move_y < 0 && !_jump_held && !_jump_started) {
    move_y = max(move_y, jump_release_speed);
}

// Aplica gravedad solo fuera de superficies caminables y escaleras.
if (!_grounded_now && !_climbing_stairs) {
    var _gravity = move_y < 0
        ? motion_tuning.gravity_rise
        : motion_tuning.gravity_fall;
    move_y = min(move_y + _gravity, motion_tuning.terminal_velocity);
}

// Empuje: busca cajas delante del jugador y calcula si toda la cadena
// puede mover ese peso segun la fuerza configurada.
is_pushing = false;
var _push_direction = _horizontal;
var _push_lookahead = max(abs(move_x), 1);
var _pushable_in_front = _push_direction == 0
    ? noone
    : find_collision_at(
        x + _push_direction * _push_lookahead,
        y,
        false,
        true,
        false
    );
var _push_requested = _pushable_in_front != noone
    && (_push_direction == sign(move_x)
        || (move_x == 0 && push_accumulator_direction == _push_direction));

if (_pushable_in_front != noone && _push_requested) {
    var _chain_ids = array_create(1, _pushable_in_front);
    var _chain_weight = max(_pushable_in_front.weight, 0.1);
    var _front_box = _pushable_in_front;
    var _pushable_count = instance_number(obj_collision);
    var _find_next_box = true;

    while (_find_next_box) {
        _find_next_box = false;
        var _next_box = noone;
        var _next_gap = 1000000000;

        for (var _i = 0; _i < _pushable_count; _i++) {
            var _candidate = instance_find(obj_collision, _i);
            if (_candidate == _front_box) continue;
            if (!_candidate.can_push) continue;

            var _vertical_overlap = _candidate.bbox_bottom > _front_box.bbox_top
                && _candidate.bbox_top < _front_box.bbox_bottom;
            if (!_vertical_overlap) continue;

            var _candidate_gap;
            var _extends_chain = false;
            if (_push_direction > 0) {
                _candidate_gap = _candidate.bbox_left - _front_box.bbox_right;
                _extends_chain = _candidate.bbox_right > _front_box.bbox_right;
            } else {
                _candidate_gap = _front_box.bbox_left - _candidate.bbox_right;
                _extends_chain = _candidate.bbox_left < _front_box.bbox_left;
            }

            if (_extends_chain && _candidate_gap <= 1.5 && _candidate_gap < _next_gap) {
                _next_box = _candidate;
                _next_gap = _candidate_gap;
            }
        }

        if (_next_box != noone) {
            array_push(_chain_ids, _next_box);
            _chain_weight += max(_next_box.weight, 0.1);
            _front_box = _next_box;
            _find_next_box = true;
        }
    }

    if (_chain_weight <= motion_tuning.push_strength) {
        if (push_accumulator_direction != _push_direction) {
            push_accumulator = 0;
            push_accumulator_direction = _push_direction;
        }

        var _push_speed = _run_held
            ? motion_tuning.run_speed
            : motion_tuning.walk_speed;
        push_accumulator += min(_push_speed, _push_speed / _chain_weight);
        var _push_steps = floor(
            (push_accumulator + 0.000001) / motion_tuning.push_quantum
        );
        is_pushing = true;

        if (_push_steps > 0) {
            var _push_distance = _push_direction
                * _push_steps
                * motion_tuning.push_quantum;
            push_chain_clear = true;
            with (_front_box) {
                // Comprueba la ruta completa hasta la distancia del empuje
                // antes de mover cualquiera de las cajas de la cadena.
                var _check_x = x;
                var _remaining = abs(_push_distance);
                while (_remaining > 0) {
                    var _check_step = min(_remaining, 1) * sign(_push_distance);
                    _check_x += _check_step;

                    var _collision_count = instance_number(obj_collision);
                    var _movement_blocked = false;
                    for (var _collision_index = 0; _collision_index < _collision_count; _collision_index++) {
                        var _candidate = instance_find(obj_collision, _collision_index);
                        if (!_candidate.blocks_movement) continue;

                        var _candidate_in_chain = false;
                        for (var _chain_index = 0; _chain_index < array_length(_chain_ids); _chain_index++) {
                            if (_candidate == _chain_ids[_chain_index]) {
                                _candidate_in_chain = true;
                                break;
                            }
                        }
                        if (_candidate_in_chain) continue;

                        if (place_meeting(_check_x, y, _candidate)) {
                            _movement_blocked = true;
                            break;
                        }
                    }

                    if (_movement_blocked) {
                        other.push_chain_clear = false;
                        break;
                    }
                    _remaining -= abs(_check_step);
                }
            }

            if (push_chain_clear) {
                // Si ninguna caja queda bloqueada, mueve toda la cadena.
                for (var _i = 0; _i < array_length(_chain_ids); _i++) {
                    with (_chain_ids[_i]) {
                        x += _push_distance;
                    }
                }
                move_x = _push_distance;
                push_accumulator -= abs(_push_distance);
            } else {
                push_accumulator = 0;
            }
        }
    } else {
        push_accumulator = 0;
        push_accumulator_direction = 0;
    }
} else {
    push_accumulator = 0;
    push_accumulator_direction = 0;
}

// Cambia la mascara antes de resolver colisiones y conserva el punto de apoyo.
var _crouch_requested = grounded && _down && !is_pushing;
var _target_mask = _crouch_requested ? spr_player_crouch : spr_player_idle;
if (mask_index != _target_mask) {
    var _previous_bottom = bbox_bottom;
    mask_index = _target_mask;
    y += _previous_bottom - bbox_bottom;
}

// Conserva la posicion anterior antes de resolver colisiones.
collision_previous_x = x;
collision_previous_y = y;
grounded = false;

// Colision horizontal en pasos de un pixel. El movimiento por partes evita
// atravesar paredes cuando el jugador se desplaza a alta velocidad.
var _horizontal_direction = sign(move_x);
var _horizontal_remaining = abs(move_x);
while (_horizontal_remaining > 0) {
    var _horizontal_step = min(_horizontal_remaining, 1) * _horizontal_direction;
    var _horizontal_collision = noone;
    var _horizontal_collision_count = instance_number(obj_collision);

    for (var _horizontal_collision_index = 0;
        _horizontal_collision_index < _horizontal_collision_count;
        _horizontal_collision_index++) {
        var _horizontal_candidate = instance_find(obj_collision, _horizontal_collision_index);
        if (!_horizontal_candidate.blocks_movement || _horizontal_candidate.one_way) continue;
        if (bbox_bottom <= _horizontal_candidate.bbox_top
            || bbox_top >= _horizontal_candidate.bbox_bottom) {
            continue;
        }

        if (place_meeting(x + _horizontal_step, y, _horizontal_candidate)) {
            _horizontal_collision = _horizontal_candidate;
            break;
        }
    }

    if (_horizontal_collision != noone) {
        var _player_center_x = (bbox_left + bbox_right) * 0.5;
        var _collision_center_x = (
            _horizontal_collision.bbox_left + _horizontal_collision.bbox_right
        ) * 0.5;
        if (_player_center_x <= _collision_center_x) {
            x = _horizontal_collision.bbox_left - (bbox_right - x);
        } else {
            x = _horizontal_collision.bbox_right - (bbox_left - x);
        }
        move_x = 0;
        break;
    }

    x += _horizontal_step;
    _horizontal_remaining -= abs(_horizontal_step);
}

// Colision vertical en pasos de un pixel.
var _previous_bottom = bbox_bottom;
var _previous_top = bbox_top;
var _vertical_direction = sign(move_y);
var _vertical_remaining = abs(move_y);
while (_vertical_remaining > 0) {
    var _vertical_step = min(_vertical_remaining, 1) * _vertical_direction;
    var _vertical_platform = noone;
    var _vertical_collision_count = instance_number(obj_collision);

    for (var _vertical_collision_index = 0;
        _vertical_collision_index < _vertical_collision_count;
        _vertical_collision_index++) {
        var _vertical_candidate = instance_find(obj_collision, _vertical_collision_index);
        if (!_vertical_candidate.blocks_movement) continue;

        if (_vertical_direction > 0
            && _previous_top >= _vertical_candidate.bbox_bottom) {
            continue;
        }
        if (_vertical_direction < 0
            && bbox_top < _vertical_candidate.bbox_bottom) {
            continue;
        }

        if (_vertical_candidate.one_way) {
            if (_vertical_direction < 0 || drop_through_timer > 0) continue;

            var _crosses_one_way_top = _previous_bottom
                <= _vertical_candidate.bbox_top
                && bbox_bottom + _vertical_step
                    >= _vertical_candidate.bbox_top
                && bbox_right > _vertical_candidate.bbox_left
                && bbox_left < _vertical_candidate.bbox_right;
            if (!_crosses_one_way_top) continue;
        } else if (!place_meeting(x, y + _vertical_step, _vertical_candidate)) {
            continue;
        }

        _vertical_platform = _vertical_candidate;
        break;
    }

    if (_vertical_platform != noone) {
        if (_vertical_direction > 0) {
            // Al chocar desde arriba se posiciona sobre la plataforma.
            y = _vertical_platform.bbox_top - (bbox_bottom - y);
            grounded = true;
        } else {
            // Al chocar desde abajo se posiciona debajo del techo.
            y = _vertical_platform.bbox_bottom - (bbox_top - y);
        }
        move_y = 0;
        break;
    }

    y += _vertical_step;
    _vertical_remaining -= abs(_vertical_step);
}

// Comprueba soporte una vez mas para mantener grounded estable entre frames.
if (!_jump_started && !_drop_requested && _was_grounded && move_y == 0) {
    var _support = find_collision_at(x, y + 1, true, false, false);
    var _support_is_one_way = _support != noone
        && variable_instance_exists(_support, "one_way")
        && _support.one_way;
    if (_support != noone
        && (!_support_is_one_way
            || (drop_through_timer <= 0 && bbox_bottom <= _support.bbox_top))) {
        grounded = true;
    }
}

// Convierte el estado fisico calculado en el estado animado del jugador.
if (_climbing_stairs && !grounded) {
    motion_state = (_up || _down) ? "climb" : "climb";
} else if (is_pushing) {
    motion_state = "pushing";
} else if (grounded) {
    move_y = 0;
    air_action = "";
    if (_down) {
        motion_state = "crouch";
    } else if (_is_braking && abs(move_x) > 0.1) {
        motion_state = "braking";
    } else if (abs(move_x) > 0.1) {
        motion_state = _run_held ? "running" : "walking";
    } else {
        motion_state = "idle";
    }
} else if (air_action != "" && move_y < 0) {
    motion_state = air_action;
} else {
    motion_state = "falling";
}

// Si cae fuera de la sala, devuelve al jugador al punto inicial.
if (y > room_height + 64) {
    x = spawn_x;
    y = spawn_y;
    collision_previous_x = x;
    collision_previous_y = y;
    move_x = 0;
    move_y = 0;
    grounded = false;
    coyote_timer = 0;
    jump_buffer_timer = 0;
    motion_state = "respawn";
}

if (!is_attacking) {
    // Selecciona el sprite que corresponde al estado actual.
    var _target_sprite = sprite_index;
    var _push_timer = 0;

    switch (motion_state) {
        case "idle":
            _target_sprite = spr_player_idle;
            break;
        case "walking":
            _target_sprite = spr_player_walk;
            break;
        case "running":
            if (move_x == abs(motion_tuning.run_speed)) {
                _target_sprite = spr_player_run;
            } else {
                _target_sprite = spr_player_walk;

            }
            break;
        case "crouch":
            _target_sprite = spr_player_crouch;
            break;
        case "braking":
            _target_sprite = spr_player_brake;
            break;
        case "pushing":
            _target_sprite = spr_player_push;
            _push_timer ++;
            if(_push_timer >= 2000){
            image_index = 1;
            image_speed = 0;
            }
            break;
        case "jump":
            _target_sprite = spr_player_jump;
            break;
        case "double_jump":
            _target_sprite = spr_player_double_jump;
            break;
        case "falling":
            _target_sprite = spr_player_fall;
            break;
        case "respawn":
            _target_sprite = spr_player_idle;
            break;
            case "climb":

                _target_sprite = move_y != 0 ?  spr_player_climb : spr_player_climb_1;

            break;
    }

    // Cambiar de estado reinicia el ciclo de animacion desde su primer frame.
    if (sprite_index != _target_sprite) {
        sprite_index = _target_sprite;
        image_index = 0;
        image_speed = 1;
    }

    // El sprite de caida permanece en su ultimo frame sin repetir la animacion.
    if (motion_state == "falling") {
        var _frames_this_step = image_speed * sprite_get_speed(sprite_index) / game_get_speed(gamespeed_fps);
        if (image_index + _frames_this_step >= image_number) {
            image_index = image_number - 1;
            image_speed = 0;
        }
    } else {
        image_speed = 1;
    }
}

// facing cambia la escala horizontal sin alterar el ancho visual absoluto.
if (facing != 0) {
    image_xscale = +facing * abs(image_xscale);
}

//===================================================================
//Colision Enemigos

if (special_ability_pressed) {
    is_attacking = true;
    sprite_index = spr_player_attak;
    image_index = 0;
    image_speed = 1;

    var _hitbox_offset = motion_tuning.special_attack_hitbox_offset;
    var _hitbox_x = facing > 0
        ? bbox_right + _hitbox_offset
        : bbox_left - _hitbox_offset;
    var _hitbox_y = (bbox_top + bbox_bottom) * 0.5;
    var _hitbox = instance_create_depth(
        _hitbox_x,
        _hitbox_y,
        depth - 1,
        obj_attack_hitbox
    );

    _hitbox.owner_id = id;
    _hitbox.x = facing > 0
        ? bbox_right + _hitbox_offset + _hitbox.hitbox_width * 0.5
        : bbox_left - _hitbox_offset - _hitbox.hitbox_width * 0.5;
}

var trampled_enemies = [obj_crab]; //Enemigos que se pueden eliminar con salto
var danger_instances = [obj_palm_projectile]; //Objetos que te hacen daño en cualquier direccion
var touched_enemy = instance_place(x, y, trampled_enemies);
var touched_danger_instances = instance_place(x, y, danger_instances);

if (touched_enemy != noone && !touched_enemy.is_dead ) {
    if (!motion_tuning.invulnerable) {
        if (move_y > 0 && bbox_bottom <= touched_enemy.bbox_top + 12) {
            kill_enemy(touched_enemy);
            if (_jump_pressed || _jump_held) {
                move_y = motion_tuning.jump_speed * 1.2;
            } else {
                move_y = motion_tuning.jump_speed * .7;
            }
            motion_state = "jumping";
            air_jumps_left = motion_tuning.max_air_jumps;
        } else if (move_y < 0 && bbox_bottom >= touched_enemy.bbox_top + 12) {
            motion_tuning.invulnerable = true;
            obj_lv_logic.player_life -= 1;
            move_y = (_jump_held || _jump_pressed) ? 0 : +5;
        } else {
            motion_tuning.invulnerable = true;
            obj_lv_logic.player_life -= 1;
            move_x = facing * -5;
            move_y = (_jump_held || _jump_pressed) ? 0 : -15;
        }
    }
}

if (touched_danger_instances != noone) {
    // Reducir salud del jugador
    motion_tuning.invulnerable = true;
    obj_lv_logic.player_life -= 1;

    // Calcular dirección contraria al impacto (-1 izquierda, 1 derecha)
    var _push_dir = sign(x - touched_danger_instances.x);
    
    // Si ambos tienen exactamente la misma X (0), empujar según hacia donde mira
    if (_push_dir == 0) {
        _push_dir = -facing;
    }

    move_x = _push_dir * 5;
    move_y = (_jump_held || _jump_pressed) ? 0 : -15;

    // Destruir proyectil (se debe hacer DESPUÉS de leer su .x)
    instance_destroy(touched_danger_instances);
}

// Control del tiempo y la transparencia SOLO cuando es invulnerable
if (motion_tuning.invulnerable) {
    motion_tuning.invulnerable_time += 1;
	if (motion_tuning.invulnerable_time <= 10) {
    sprite_index = spr_player_hit;
	}
    // Efecto de parpadeo cada 4 frames
    if (motion_tuning.invulnerable_time % 4 == 0) {
        image_alpha = (image_alpha == 1) ? 0.3 : 1;
    }

    // Al llegar a 60 frames (1 segundo), vuelve a la normalidad
    if (motion_tuning.invulnerable_time >= 60) {
        motion_tuning.invulnerable = false;
        motion_tuning.invulnerable_time = 0;
        image_alpha = 1;
    }
}
//===================================================================