x += velocidad;

if (x > room_width || x < 0)
{
    instance_destroy();
}