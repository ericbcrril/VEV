if (is_dead)
{
    exit;
}

// Respeta la pausa global del jugador
if (variable_global_exists("game_paused") && global.game_paused)
{
    if (image_speed != 0)
    {
        pause_previous_image_speed = image_speed;
        image_speed = 0;
    }
    exit;
}

else if (image_speed == 0)
{
    image_speed = pause_previous_image_speed;
}

// 1. Gravedad cuando no esta apoyado en suelo
if (!grounded)
{
    move_y = min(move_y + motion_tuning.gravity_fall, motion_tuning.terminal_velocity);
}

// 2. Detectar bordes / precipicios (solo cuando esta pisando suelo)
if (grounded)
{
    var _edge_check_x = facing > 0
        ? bbox_right + motion_tuning.walk_speed
        : bbox_left - motion_tuning.walk_speed;
    var _ground_ahead = noone;
    var _collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _collision_count; _i++)
    {
        var _candidate = instance_find(collision_object, _i);
        if (!_candidate.blocks_movement) continue;

        if (collision_point(_edge_check_x, bbox_bottom + 1, _candidate, false, true) != noone)
        {
            _ground_ahead = _candidate;
            break;
        }
    }

    if (_ground_ahead == noone)
    {
        facing *= -1;
    }
}

move_x = facing * motion_tuning.walk_speed;

// 3. Colision horizontal en pasos de 1 pixel (ignora plataformas one_way)
var _horizontal_direction = sign(move_x);
var _horizontal_remaining = abs(move_x);
var _hit_wall = false;

while (_horizontal_remaining > 0)
{
    var _horizontal_step = min(_horizontal_remaining, 1) * _horizontal_direction;
    var _horizontal_collision = noone;
    var _horizontal_collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _horizontal_collision_count; _i++)
    {
        var _candidate = instance_find(collision_object, _i);
        if (!_candidate.blocks_movement || _candidate.one_way) continue;
        if (bbox_bottom <= _candidate.bbox_top || bbox_top >= _candidate.bbox_bottom)
        {
            continue;
        }

        if (place_meeting(x + _horizontal_step, y, _candidate))
        {
            _horizontal_collision = _candidate;
            break;
        }
    }

    if (_horizontal_collision != noone)
    {
        if (_horizontal_direction > 0)
        {
            x = _horizontal_collision.bbox_left - (bbox_right - x);
        }
		
        else
        {
            x = _horizontal_collision.bbox_right - (bbox_left - x);
        }
		
        _hit_wall = true;
        break;
    }

    x += _horizontal_step;
    _horizontal_remaining -= abs(_horizontal_step);
}

// Si choco con una pared o caja solida, da la vuelta inmediatamente
if (_hit_wall)
{
    facing *= -1;
    move_x = 0;
}

// 4. Colision vertical en pasos de 1 pixel (con soporte para plataformas one_way)
grounded = false;
var _previous_bottom = bbox_bottom;
var _vertical_direction = sign(move_y);
var _vertical_remaining = abs(move_y);

while (_vertical_remaining > 0)
{
    var _vertical_step = min(_vertical_remaining, 1) * _vertical_direction;
    var _vertical_platform = noone;
    var _vertical_collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _vertical_collision_count; _i++)
    {
        var _candidate = instance_find(collision_object, _i);
		
        if (!_candidate.blocks_movement) continue;

        if (_vertical_direction > 0 && _previous_bottom > _candidate.bbox_top)
        {
            continue;
        }
		
        if (_vertical_direction < 0 && bbox_top < _candidate.bbox_bottom)
        {
            continue;
        }

        var _passes_one_way = _candidate.one_way
            && (_vertical_direction < 0 || _previous_bottom > _candidate.bbox_top);
			
        if (_passes_one_way) continue;

        if (place_meeting(x, y + _vertical_step, _candidate))
        {
            _vertical_platform = _candidate;
            break;
        }
    }

    if (_vertical_platform != noone)
    {
        if (_vertical_direction > 0)
        {
            y = _vertical_platform.bbox_top - (bbox_bottom - y);
            grounded = true;
        }
		
        else
        {
            y = _vertical_platform.bbox_bottom - (bbox_top - y);
        }
		
        move_y = 0;
        break;
    }

    y += _vertical_step;
    _vertical_remaining -= abs(_vertical_step);
}

// Comprueba soporte una vez mas para mantener grounded estable entre frames
if (move_y == 0)
{
    var _support = find_collision_at(x, y + 1, true, false, false);
    var _support_is_one_way = _support != noone
        && variable_instance_exists(_support, "one_way")
        && _support.one_way;
    if (_support != noone && (!_support_is_one_way || bbox_bottom <= _support.bbox_top))
    {
        grounded = true;
    }
}

// 5. Voltear sprite horizontalmente
if (facing != 0)
{
    image_xscale = -facing * abs(image_xscale);
}