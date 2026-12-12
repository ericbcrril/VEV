// Valores de ajuste de movimiento del enemigo
motion_tuning =
{
    walk_speed: 0.5,
    gravity_fall: 0.65,
    terminal_velocity: 8
};

// Objeto padre usado para colisiones (cámbialo si en tu jugador tiene otro nombre)
collision_object = obj_collision;

// Estado inicial y variables persistentes
move_x = 0;
move_y = 0;
grounded = false;
facing = -1; // -1 = izquierda, 1 = derecha
is_dead = false;
pause_previous_image_speed = 1;
//Efectos de sonido
sfx_dead = sfx_crab_dead;
//Sprites
spr_dead = spr_crab_dead;

// Sprites según el tipo de cangrejo (is_blue ya viene de Definición de Variables)
spr_walk = is_blue ? spr_crab_blue_walk : spr_crab_walk;
spr_dead = is_blue ? spr_crab_blue_dead : spr_crab_dead;

sprite_index = spr_walk;

// Misma funcion de deteccion de colisiones que usa el jugador
find_collision_at = function(_check_x, _check_y, _require_blocking, _require_pushable, _require_climbable)
{
    var _collision_count = instance_number(collision_object);

    for (var _i = 0; _i < _collision_count; _i++)
    {
        var _candidate = instance_find(collision_object, _i);
        if (_require_blocking && !_candidate.blocks_movement) continue;
        if (_require_pushable && !_candidate.can_push) continue;
        if (_require_climbable && !_candidate.can_climb) continue;
        if (place_meeting(_check_x, _check_y, _candidate)) return _candidate;
    }

    return noone;
};