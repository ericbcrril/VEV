// Si ya chocó, se detiene y se desvanece gradualmente
if (desvaneciendo)
{
    speed = 0;
    gravity = 0;
    image_alpha -= velocidad_desvanecer;

    if (image_alpha <= 0)
    {
        instance_destroy();
    }
    exit;
}

// Pequeña desviación en el eje Y hacia donde se encuentra el jugador
var dif_y = objetivo_y - y;
if (abs(dif_y) > 2)
{
    vspeed += sign(dif_y) * curva_eje_y;
    vspeed = clamp(vspeed, -desviacion_y_max, desviacion_y_max);
}

// Comprobar colisión con pared/suelo
if (place_meeting(x, y, obj_collision))
{
    desvaneciendo = true;
}

// Comprobar colisión con el jugador
if (place_meeting(x, y, obj_player_1))
{
    var hit_player = instance_place(x, y, obj_player_1);
    if (hit_player != noone)
    {
        // Aplica daño aquí si lo necesitas:
        // hit_player.hp -= 1;
    }
    desvaneciendo = true;
}