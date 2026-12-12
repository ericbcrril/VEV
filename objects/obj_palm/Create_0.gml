// Sprites
sprite_index = spr_palm_idl;
image_speed = 1;
image_xscale = 1;
image_alpha = 1;

// Vida y estado
hp = 3;
muerto = false;

// Detección del jugador
rango_vision = 250;
tolerancia_y = 48;

// Ataque
puede_atacar = true;
atacando = false;
velocidad_proyectil = 6;
desviacion_y_max = 1.6; // Límite suave de inclinación vertical (línea recta con leve desvío)
curva_eje_y = 0.04;     // Pequeña desviación progresiva en Y hacia donde está el jugador
tiempo_ataque = 45;

// Dirección (-1 = izquierda, 1 = derecha)
direccion = -1;