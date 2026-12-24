if (variable_global_exists("game_paused") && global.game_paused)
{
    if (image_speed != 0)
    {
        pause_previous_inage_speed = image_speed;
        image_speed = 0;
    }

    exit;
}
else if (image_speed == 0)
{
    image_speed = pause_previous_inage_speed;
}

if (spawn_grace > 0)
{
    spawn_grace--;
}

// 1. Trayectoria que sigue suavemente al jugador + gravedad
if (instance_exists(player_object))
{
    var _target = instance_nearest(x, y, player_object);
    if (_target != noone)
    {
        var _dir_x = _target.x - x;
        var _dir_y = (_target.y - 8) - y; // Apunta ligeramente hacia el torso/centro del jugador
        var _dist = point_distance(0, 0, _dir_x, _dir_y);

        if (_dist > 0)
        {
            move_x += (_dir_x / _dist) * homing_accel;
            move_y += (_dir_y / _dist) * homing_accel;
        }
    }
}

// Aplica gravedad suave y limita velocidades
move_y = min(move_y + gravity_fall, terminal_velocity);

var _current_speed = point_distance(0, 0, move_x, move_y);
if (_current_speed > max_homing_speed)
{
    var _scale = max_homing_speed / _current_speed;
    move_x *= _scale;
    move_y *= _scale;
}

x += move_x;
y += move_y;

// 2. Rotación visual mientras vuela
if (move_x != 0)
{
    image_angle -= rot_speed * sign(move_x);
}

// 3. Colisión con el jugador: aplica daño y destruye el coco
if (instance_exists(player_object))
{
    var _player = instance_place(x, y, player_object);

    if (_player != noone)
    {
        var _is_invulnerable = (variable_instance_exists(_player, "invuln_timer") && _player.invuln_timer > 0)
            || (variable_instance_exists(_player, "is_hurt") && _player.is_hurt);

        if (!_is_invulnerable)
        {
            if (variable_instance_exists(_player, "hp"))
            {
                _player.hp = max(0, _player.hp - damage_amount);
            }

            if (sfx_hit_player != noone)
            {
                audio_play_sound(sfx_hit_player, 1, false);
            }
        }

        instance_destroy();
        exit;
    }
}

// 4. Colisión con el escenario tras los frames iniciales de gracia
if (spawn_grace <= 0 && instance_exists(collision_object))
{
    var _hit_scene = false;
    var _collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _collision_count; _i++)
    {
        var _candidate = instance_find(collision_object, _i);

        if (variable_instance_exists(_candidate, "blocks_movement") && !_candidate.blocks_movement)
        {
            continue;
        }

        if (place_meeting(x, y, _candidate))
        {
            _hit_scene = true;
            break;
        }
    }

    if (_hit_scene)
    {
        if (sfx_hit_wall != noone)
        {
            audio_play_sound(sfx_hit_wall, 1, false);
        }

        instance_destroy();
        exit;
    }
}

// 5. Fuera de la room
if (x < -32 || x > room_width + 32 || y > room_height + 32)
{
    instance_destroy();
}