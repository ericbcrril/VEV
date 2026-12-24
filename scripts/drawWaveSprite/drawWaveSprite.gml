function drawWaveSprite(){
	bob_phase = random(pi * 2);
var _bob_amp   = 2;
var _bob_speed = 0.006;
var _wave      = 0.12; // Qué tanto se separan entre vecinos en X
var _offset_y  = sin(current_time * _bob_speed + x * _wave) * _bob_amp;

draw_sprite_ext(
    sprite_index, image_index, x, y + _offset_y,
    image_xscale, image_yscale, image_angle, image_blend, image_alpha
);
}