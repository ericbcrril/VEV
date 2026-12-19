
//Nivel completado
if (array_equals(collected_words, lv_word)){
	level_complete = true;
}

//Jugador sin salud
 if(player_life == 0){
			obj_player_1.mask_index = spr_player_dead;
			obj_player_1.is_dead = true;
			obj_player_1.sprite_index = spr_player_dead;
			move_x = 0;
			move_y = 0;
		}
