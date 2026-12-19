if (!global.is_instance_in_view(id, 64)) {
    visible = false;
    exit;
}
visible = true;

// Si está muerto, no ejecuta IA ni ataques
if (muerto)
{
    exit;
}

// Comprobar si existe el jugador
if (instance_exists(obj_player_1))
{
    var jugador = instance_nearest(x, y, obj_player_1);

    var distancia_x = jugador.x - x;
    var distancia_y = abs(jugador.y - y);

    // Comprobar campo de visión
    if (abs(distancia_x) <= rango_vision and distancia_y <= tolerancia_y)
    {
        // Determinar dirección real: -1 izquierda, 1 derecha
        if (distancia_x != 0)
        {
            direccion = sign(distancia_x);
        }

        // Invertir sprite del enemigo según hacia dónde mira
        // Cambia a -direccion si tu spr_palm_idl mira por defecto a la izquierda
        image_xscale = direccion;

        // Atacar
        if (puede_atacar and !atacando)
        {
            sprite_index = spr_palm_atk;
            image_index = 0;
            image_speed = 1;

            atacando = true;
            puede_atacar = false;

            var spawn_x = x + (direccion * 20);
            var spawn_y = y - 10;

            // Crear proyectil
            var proyectil = instance_create_layer(spawn_x, spawn_y, "enemies", obj_palm_projectile);

            // Ángulo directo hacia el jugador (trayectoria casi recta)
            var angulo = point_direction(spawn_x, spawn_y, jugador.x, jugador.y);

            // Velocidad inicial en línea recta hacia el jugador
            proyectil.hspeed = lengthdir_x(velocidad_proyectil, angulo);
            proyectil.vspeed = lengthdir_y(velocidad_proyectil, angulo);

            // Pasar datos para la pequeña desviación en el eje Y
            proyectil.objetivo_y = jugador.y;
            proyectil.curva_eje_y = curva_eje_y;
            proyectil.desviacion_y_max = desviacion_y_max;

            // Invertir sprite del proyectil según ambos lados
            // Cambia a -direccion si tu sprite de proyectil mira por defecto a la izquierda
            proyectil.image_xscale = direccion;

            // Tiempo de espera entre ataques
            alarm[0] = tiempo_ataque;
        }
    }
}