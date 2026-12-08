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
	
	draw_text(_gui_width-30, 30 - 16, obj_lv_logic.collected_coins);
	for( i = 0; i < array_length(lv_word) ; i++){
		draw_circle(30 + (i*30), 30, 10, 12);
	}
	
	draw_text(30, 60, player_life);
	
}