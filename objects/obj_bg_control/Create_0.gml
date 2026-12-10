//bg_layer_name = "bg_ocean_back"; // O el nombre exacto de tu capa en el Room Editor
bg_layer_id   = layer_get_id(bg_layer_name);

// Valores base de offset (ajusta base_y según tu diseño, p.ej. 285)
//base_x = 0;
//base_y = 360;

// Amplitud del movimiento (cuántos píxeles se desplaza ida y vuelta)
//amp_x = 10; // Vaivén horizontal lento
//amp_y = 2; // Vaivén vertical sutil (baja y sube)

// Frecuencia (grados por step; valores pequeños = movimiento lento)
//freq_x = 0.35;
//freq_y = 0.6;

// Desfase para que X e Y no vayan exactamente sincronizadas
timer_x = 0;
timer_y = 45;