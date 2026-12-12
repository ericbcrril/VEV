// Reducir salud del jugador
obj_lv_logic.player_life -= 1;

// Evitar salud negativa
obj_lv_logic.player_life = max(0, obj_lv_logic.player_life);

// Destruir proyectil
instance_destroy();