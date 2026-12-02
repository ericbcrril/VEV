gpu_set_texfilter(false);

// Movimiento vertical propio de este objeto. Puede ser utilizado por
// plataformas u objetos que se comportan como colisionadores dinamicos.
terminal_velocity = 12;
vertical_speed = 0;

// Conserve la posicion visual al cambiar el sprite de una categoria a otra.
var _base_xorigin = sprite_get_xoffset(sprite_index);
var _base_yorigin = sprite_get_yoffset(sprite_index);

if (can_climb) {
    sprite_index = Sprite9;
} else if (can_push) {
    sprite_index = Sprite10;
}

x += (sprite_get_xoffset(sprite_index) - _base_xorigin) * image_xscale;
y += (sprite_get_yoffset(sprite_index) - _base_yorigin) * image_yscale;

if (!variable_global_exists("game_paused")) {
    global.game_paused = false;
}
