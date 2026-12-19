if (!global.is_instance_in_view(id, 64)) {
    visible = false;
    exit;
}
visible = true;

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

var _pushed_by_box = false;

// 0. Desincrustar suavemente si una caja empujada por el jugador invadio al enemigo
var _overlapping_box = noone;
var _box_check_count = instance_number(collision_object);

for (var _i = 0; _i < _box_check_count; _i++)
{
    var _candidate = instance_find(collision_object, _i);
	
    if (!_candidate.blocks_movement || _candidate.one_way) continue;
	
    if (bbox_bottom <= _candidate.bbox_top || bbox_top >= _candidate.bbox_bottom)
    {
        continue;
    }

    if (place_meeting(x, y, _candidate))
    {
        _overlapping_box = _candidate;
        break;
    }
}

if (_overlapping_box != noone)
{
    _pushed_by_box = true;
    var _dist_left = abs(bbox_right - _overlapping_box.bbox_left);
    var _dist_right = abs(_overlapping_box.bbox_right - bbox_left);
    var _push_dir = (_dist_left < _dist_right) ? -1 : 1;
    var _target_x = (_push_dir == -1)
        ? _overlapping_box.bbox_left - (bbox_right - x)
        : _overlapping_box.bbox_right - (bbox_left - x);

    facing = _push_dir;

    // 1. Revisamos si en la nueva posicion hay una pared solida
    var _blocked_by_wall = find_collision_at(_target_x, y, true, false, false);

    if (_blocked_by_wall != noone)
    {
        is_dead = true;
        sprite_index = spr_dead;
        image_index = 0;
        exit;
    }

    // 2. Si hay otro cangrejo en ese espacio, lo deslizamos suavemente sin teletransporte brusco
    var _other_crab = instance_place(_target_x, y, object_index);
    if (_other_crab != noone && !_other_crab.is_dead)
    {
        var _crab_width = (bbox_right - bbox_left);
        var _crab_target_x = (_push_dir == -1)
            ? _target_x - _crab_width
            : _target_x + _crab_width;

        if (find_collision_at(_crab_target_x, y, true, false, false) != noone)
        {
            is_dead = true;
            sprite_index = spr_dead;
            image_index = 0;
            exit;
        }
        else
        {
            _other_crab.x = _crab_target_x;
            _other_crab.facing = _push_dir;
        }
    }

    x = _target_x;
}

// 1. Gravedad cuando no esta apoyado en suelo
if (!grounded)
{
    move_y = min(move_y + motion_tuning.gravity_fall, motion_tuning.terminal_velocity);
}

// 2. Detectar bordes / precipicios (solo si es rojo, esta pisando suelo y no esta siendo empujado)
if (!is_blue && grounded && !_pushed_by_box)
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

// Si la caja lo esta empujando en este frame, no camina contra ella para evitar vibracion
move_x = _pushed_by_box ? 0 : (facing * motion_tuning.walk_speed);

// 3. Colision horizontal en pasos de 1 pixel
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

    // Colision suave entre cangrejos: solo dan la vuelta si vienen de frente, evitando que vibren pegados
    var _other_crab = instance_place(x + _horizontal_step, y, object_index);
    if (_other_crab != noone && !_other_crab.is_dead)
    {
        // Si van en direcciones opuestas (de frente), ambos dan la vuelta limpiamente
        if (sign(facing) != sign(_other_crab.facing))
        {
            _other_crab.facing *= -1;
            _hit_wall = true;
        }
        else
        {
            // Si van en la misma direccion, el de atras simplemente espera sin temblar
            move_x = 0;
        }
        break;
    }

    x += _horizontal_step;
    _horizontal_remaining -= abs(_horizontal_step);
}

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