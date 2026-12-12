if (instance_exists(obj_jugador))
{
	estado = "attack"
}
else
{
	estado = "idle"
}

if (estado == "idle")
{
	if (sprite_index != palmera_idle)
	{
		sprite_index = palmera_idle
		image_index = 0
	}	
}

else if (estado == "attack")
{
	if (sprite_index != palmera_atk)
	{
		sprite_index = palmera_atk
		image_index = 0
	}
}

if (estado == "attack")
{
    contador++;

    if (contador >= tiempo_disparo)
    {
        instance_create_layer(x + 24, y, "Instances", obj_proyectil);
        contador = 0;
    }
}
else
{
    contador = 0;
}

if (instance_exists(obj_jugador))
{
    estado = "attack";
    show_debug_message("JUGADOR DETECTADO");
}
else
{
    estado = "idle";
    show_debug_message("JUGADOR NO DETECTADO");
}