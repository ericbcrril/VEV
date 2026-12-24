motion_tuning =
{
    vision_range: 180,      // Distancia para detectar al jugador
    throw_hspeed: 3.5,      // Velocidad horizontal del coco
    throw_vspeed: -6.2,     // Impulso vertical negativo para el arco parabólico
    idle_duration: 30,      // Frames esperando con el jugador cerca antes de atacar
    pick_duration: 20,      // Frame 1: tomando el coco
    lift_duration: 40,      // Frame 2: levantando el coco (acumulado)
    throw_duration: 58      // Frame 3: lanzando el coco antes de volver a esperar
};

// Posición exacta en el escenario
start_x = x;
start_y = y;

// Objetos del juego (ajusta obj_player si se llama distinto)
collision_object = obj_collision;
player_object = obj_player_1;

enum Duck_State {
    Doesnt_Attacks,
    Attacks
}

state = Duck_State.Doesnt_Attacks;

facing = -1; // -1 = izquierda, 1 = derecha
is_dead = false;
pause_previous_inage_speed = 1;
player_damage = 1;

idle_timer = 0;
attack_timer = 0;
coconut_spawned = false;

sfx_dead = noone;
sfx_throw = noone;

spr_idle = spr_duck_idle;
spr_duck_seq = spr_duck_attack; // Pon aquí el nombre exacto de tu sprite si tienes uno distinto
spr_dead = spr_duck_dead;
sprite_index = spr_idle;