if (sprite_index == spr_palm_atk and !muerto)
{
    sprite_index = spr_palm_idl;
    image_index = 0;
    image_speed = 1;
    atacando = false;
}
else if (sprite_index == spr_palm_dead_0)
{
    // Detiene la animación en el último frame y destruye el enemigo
    image_speed = 0;
    image_index = image_number - 1;
    instance_destroy();
}