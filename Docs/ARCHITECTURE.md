# Arquitectura de VEV

## Descripcion general

VEV es un juego de plataformas 2D desarrollado con GameMaker Studio
2026.1.1.34. El proyecto utiliza el modelo nativo de objetos y salas,
eventos de GameMaker y scripts GML.

El mundo fisico integrado no se utiliza para resolver las colisiones.
El movimiento y las colisiones se procesan desde los objetos mediante
logica personalizada.

## Vista general

```text
VEV
├── Jugador
├── Enemigos
├── Coleccionables
├── Superficies y puzles
├── Salas
└── Interfaz
```

## Estructura del proyecto

```text
VEV/
├── Docs/
│   ├── adr.md
│   └── ARCHITECTURE.md
├── objects/
│   ├── obj_player_1/
│   ├── obj_crab/
│   ├── obj_coin/
│   └── obj_collision/
├── rooms/
│   ├── rm_graybox/
│   └── rm_wld01_lv01/
├── sprites/
│   ├── Player/
│   ├── Enemies/
│   ├── Collectibles/
│   └── Environment_Props/
├── folders/
├── options/
│   ├── main/
│   ├── windows/
│   ├── operagx/
│   └── reddit/
├── datafiles/
├── cache/
├── VEV.resource_order
└── VEV.yyp
```

## Responsabilidades

| Componente | Ubicacion | Responsabilidad |
|---|---|---|
| Proyecto | `VEV.yyp` | Registra objetos, sprites, salas, carpetas y configuracion |
| Jugador | `objects/obj_player_1/` | Entrada, movimiento, salto, empuje, colisiones y animacion |
| Enemigo | `objects/obj_crab/` | Patrulla, deteccion de bordes, colisiones y empuje |
| Moneda | `objects/obj_coin/` | Recoleccion y aumento del contador |
| Superficies | `objects/obj_collision/` | Paredes, plataformas, escaleras, cajas y gravedad |
| Sala de pruebas | `rooms/rm_graybox/` | Pruebas de movimiento y mecanicas |
| Primer nivel | `rooms/rm_wld01_lv01/` | Construccion del nivel jugable |

## Arquitectura del jugador

`obj_player_1` concentra el comportamiento principal del personaje.
Su estado se representa mediante variables locales de instancia:

- `move_x`: movimiento horizontal.
- `move_y`: movimiento vertical.
- `grounded`: indica si el jugador esta apoyado.
- `facing`: indica la direccion visual.
- `motion_state`: determina la animacion actual.
- `on_stairs`: indica si el jugador esta en una escalera.
- `is_paused`: activa o desactiva la pausa.
- `is_dead`: impide continuar el movimiento despues de morir.

`motion_tuning` contiene las constantes ajustables del movimiento:

- Velocidad caminando y corriendo.
- Aceleracion y desaceleracion.
- Gravedad al subir y caer.
- Velocidad maxima de caida.
- Fuerza de salto y corte de salto.
- Coyote time y buffer de salto.
- Velocidad de escaleras; para agarrarse debe tocar una superficie escalable
  durante un salto mientras mantiene W. Una vez sujeto, W/S lo mueven y
  soltar las teclas no lo suelta; saltar sí.
- Fuerza y precision de empuje.

## Flujo de movimiento

1. Se procesa la entrada del teclado.
2. Se actualiza la direccion horizontal prioritaria.
3. Se procesa salto, salto doble, coyote time y plataformas de un sentido.
4. Se aplica escalada o gravedad.
5. Se calcula aceleracion, frenado y velocidad objetivo.
6. Se comprueba si existe una caja empujable.
7. Se valida el peso y la ruta completa de la cadena de cajas.
8. Se resuelve el movimiento horizontal en pasos de un pixel.
9. Se resuelve el movimiento vertical en pasos de un pixel.
10. Se determina el estado visual.
11. Se selecciona y actualiza el sprite correspondiente.

## Sistema de colisiones

`obj_collision` funciona como un objeto configurable para todas las
superficies del escenario. Sus propiedades son:

- `blocks_movement`: impide el paso.
- `gravity_enabled`: habilita gravedad propia.
- `gravity_acceleration`: controla la aceleracion vertical.
- `weight`: determina el peso de una caja.
- `can_climb`: permite escalar la superficie.
- `can_push`: permite que el jugador empuje el objeto.
- `one_way`: permite atravesar la plataforma desde ciertas direcciones.

El movimiento se divide en pasos pequenos para evitar atravesar
superficies a velocidades altas. Las comprobaciones buscan instancias
de `obj_collision` y leen sus propiedades antes de decidir el movimiento.

## Sistema de empuje

El empuje se resuelve en varios pasos:

1. Se detecta una caja delante del jugador.
2. Se construye la cadena de cajas adyacentes.
3. Se suma el peso de todas las cajas.
4. Si el peso supera `push_strength`, la cadena no se mueve.
5. Si el peso es valido, se recorre la ruta hasta comprobar cada paso.
6. Solo si no existen bloqueos se mueve toda la cadena.
7. El movimiento se acumula mediante `push_quantum` para evitar temblores.

## Sistema de enemigos

`obj_crab` mantiene una arquitectura independiente del jugador.

Sus responsabilidades son:

- Caminar en una direccion.
- Detectar el borde de una plataforma.
- Cambiar de direccion al alcanzar un borde o pared.
- Aplicar gravedad.
- Resolver colisiones horizontales y verticales.
- Responder al empuje de cajas.
- Cambiar el sprite al morir.

El jugador puede eliminar al cangrejo pisandolo desde arriba. Si el
contacto es lateral, el jugador entra en el estado `is_dead`.

## Sistema de moneda

`obj_coin` se destruye al entrar en contacto con `obj_player_1`.
La colision aumenta `global.total_coins` y el HUD muestra el contador
durante el juego.

## Estado compartido

Las variables globales se limitan a estados necesarios por varios objetos:

- `global.game_paused`: pausa compartida por jugador y enemigos.
- `global.total_coins`: progreso generado por las monedas recogidas.

La pausa conserva la velocidad de animacion anterior para continuar
desde el mismo estado al desactivar el menu.

## Sistemas visuales

El estado logico del jugador determina el sprite animado:

- `idle`
- `walking`
- `running`
- `braking`
- `pushing`
- `jump`
- `double_jump`
- `falling`
- `respawn`

Cuando cambia el estado se reinicia `image_index`. El personaje conserva
su direccion mediante una inversion controlada de `image_xscale`.

## Salas

### `rm_graybox`

Sala de pruebas utilizada para validar plataformas, escaleras, cajas,
enemigos y recorrido horizontal.

### `rm_wld01_lv01`

Primer nivel jugable. Contiene plataformas, escaleras, cajas,
cangrejos, monedas y un punto inicial del jugador.

La sala activa una vista que sigue al jugador dentro de una ventana
horizontal y vertical limitada.

## Controles

| Accion | Entrada |
|---|---|
| Mover izquierda | A |
| Mover derecha | D |
| Subir | W o Flecha arriba |
| Bajar | S |
| Saltar | Espacio o Flecha arriba |
| Correr | Shift |
| Pausar | Escape |

## Persistencia

El proyecto no incluye actualmente persistencia de partida ni guardado.
Las monedas y el estado de enemigos existen mientras se ejecuta la
sala. Cambiar de sala reinicia las instancias y sus variables locales.

## Convenciones

- Objetos: prefijo `obj_`.
- Sprites: prefijo `spr_`.
- Salas: prefijo `rm_`.
- Scripts: prefijo `scr_` cuando se agreguen.
- Las propiedades ajustables deben agruparse en estructuras o variables
  de configuracion.
- Las colisiones nuevas deben probarse con el jugador, los enemigos y
  las cajas empujables.

## Documentacion asociada

- Decisiones arquitectonicas: [adr.md](./adr.md)
- Proyecto principal: [../VEV.yyp](../VEV.yyp)
