if (is_dead)
{
    exit;
}

// Respeta la pausa global del juego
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

// 1. Mantener al pato fijo donde se colocó en la room
x = start_x;
y = start_y;

// 2. Estados: Doesnt_Attacks vs Attacks
if (state == Duck_State.Doesnt_Attacks)
{
    sprite_index = spr_idle;
    image_speed = 0;
    image_index = 0;

    var _player_in_range = false;

    if (instance_exists(player_object))
    {
        var _dist_to_player = point_distance(x, y, player_object.x, player_object.y);
        if (_dist_to_player <= motion_tuning.vision_range)
        {
            _player_in_range = true;

            if (player_object.x != x)
            {
                facing = sign(player_object.x - x);
            }
        }
    }

    if (_player_in_range)
    {
        idle_timer++;
        if (idle_timer >= motion_tuning.idle_duration)
        {
            idle_timer = 0;
            attack_timer = 0;
            coconut_spawned = false;
            state = Duck_State.Attacks;
        }
    }
    else
    {
        idle_timer = 0;
    }
}
else if (state == Duck_State.Attacks)
{
    sprite_index = spr_duck_seq;
    image_speed = 0;
    attack_timer++;

    // Clamp evita que image_index se salga si el sprite tiene menos de 4 cuadros
    var _max_frame = max(0, sprite_get_number(sprite_index) - 1);

    if (attack_timer < motion_tuning.pick_duration)
    {
        image_index = min(1, _max_frame); // Toma el coco
    }
    else if (attack_timer < motion_tuning.lift_duration)
    {
        image_index = min(2, _max_frame); // Levanta el coco
    }
    else
    {
        image_index = min(3, _max_frame); // Lanza el coco

        if (!coconut_spawned)
        {
            coconut_spawned = true;

            if (sfx_throw != noone)
            {
                audio_play_sound(sfx_throw, 1, false);
            }

            // Nace frente al pico y un poco arriba para no quedar metido en el suelo/muelle
            var _spawn_x = x + (facing * 12);
            var _spawn_y = bbox_top + ((bbox_bottom - bbox_top) * 0.45);

            var _coco = instance_create_layer(_spawn_x, _spawn_y, layer, obj_coconut);
            _coco.visible = true;
            _coco.image_alpha = 1;
            _coco.image_xscale = 1;
            _coco.image_yscale = 1;
            _coco.move_x = motion_tuning.throw_hspeed * facing;
            _coco.move_y = motion_tuning.throw_vspeed;
        }

        if (attack_timer >= motion_tuning.throw_duration)
        {
            state = Duck_State.Doesnt_Attacks;
        }
    }
}

// 3. Voltear sprite horizontalmente (los sprites base miran a la izquierda)[cite: 1]
if (facing != 0)
{
    image_xscale = -facing * abs(image_xscale);
}

// 4. Colisión con el jugador
if (instance_exists(player_object))
{
    var _player = instance_place(x, y, player_object);

    if (_player != noone)
    {
        var _stomping = (_player.bbox_bottom <= bbox_top + 8)
            && (variable_instance_exists(_player, "move_y") && _player.move_y > 0);

        if (_stomping)
        {
            is_dead = true;
            sprite_index = spr_dead;
            image_index = 0;

            if (variable_instance_exists(_player, "move_y"))
            {
                _player.move_y = -6;
            }

            if (sfx_dead != noone)
            {
                audio_play_sound(sfx_dead, 1, false);
            }
        }
        else
        {
            var _push_dir = (_player.x < x) ? -1 : 1;
            if (_push_dir < 0)
            {
                _player.x = bbox_left - (_player.bbox_right - _player.x);
            }
            else
            {
                _player.x = bbox_right - (_player.bbox_left - _player.x);
            }

            var _is_invulnerable = (variable_instance_exists(_player, "invuln_timer") && _player.invuln_timer > 0)
                || (variable_instance_exists(_player, "is_hurt") && _player.is_hurt);

            if (!_is_invulnerable && variable_instance_exists(_player, "hp"))
            {
                _player.hp = max(0, _player.hp - player_damage);
            }
        }
    }
}