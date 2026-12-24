  // Dibuja la capa oscura y el texto del menu sobre la interfaz.
    var _gui_width = display_get_gui_width();
    var _gui_height = display_get_gui_height();
 var _center_x = _gui_width * 0.5;
    var _center_y = _gui_height * 0.5;
	
	is_paused = global.game_paused;
	
if (is_paused) {
   
   

    draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gui_width, _gui_height, false);

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_center_x, _center_y - 16, "PAUSA");
    draw_text(_center_x, _center_y + 16, "Pulsa ESC para continuar");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

if (!is_paused) {
	
	draw_text(_gui_width-30, 30 - 16, collected_coins);
	for( i = 0; i < array_length(lv_word) ; i++){
		//draw_circle(30 + (i*30), 30, 10, 12);
		draw_sprite_ext(spr_ui_word_slot, 0, i = 0 ? 52 : 52 + (i*72), 52 , 1.5, 1.5, 0, c_white, 1);
	}
	
	for (var j = 0; j < array_length(collected_words); j++) {
    var _key = string_lower(string(collected_words[j]));
    var _x = 52 + (j * 72);
    var _y = 52;

    if (variable_struct_exists(global.alphabet, _key)) {
        draw_sprite(global.alphabet[$ _key], 0, _x, _y);
    } else {
        // Respaldo por si hay un carácter que no está en global.alphabet
        draw_text(_x, _y, collected_words[j]);
    }
}
	
	//Medidor de salud
	///draw_text(30, 60, player_life);
	_life_sprite_sub_image = 0;
	switch(player_life){
		case 3:
			_life_sprite_sub_image = 0;
		break;
		case 2:
			_life_sprite_sub_image = 1;
		break;
		case 1:
			_life_sprite_sub_image = 2;
		break;
		case 0:
			_life_sprite_sub_image = 3;
		break;
		default:
			_life_sprite_sub_image = 0;
	}
		draw_sprite_ext(spr_ui_heart, _life_sprite_sub_image, 
		(array_length(lv_word)+1)*72, 52, 2, 2, 0, c_white, 1);
	
}

if (array_length(collected_words) == array_length(lv_word)){
	
	if (level_complete) {
	 draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gui_width, _gui_height, false);

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_center_x, _center_y + 16, "Nivel completado!");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);	
	}else {
	 draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gui_width, _gui_height, false);

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_center_x, _center_y + 16, "Mu malo!");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
	}
}