# Realizar ADR del proyecto

## Descripción

*Architecture Decision Records*

Son archivos cortos en Markdown que justifican por qué se eligió una
estructura, tecnología o alternativa, qué decisiones fueron descartadas
y qué consecuencias tiene cada decisión.

## Cómo plasmar la estructura de carpetas dentro de este documento

Dentro de un archivo `ARCHITECTURE.md` o en la sección `Estructura del
proyecto`, el formato estándar para representar el orden de carpetas es
un árbol de directorios comentado al lado de una tabla de responsabilidades.

```text
VEV/
├── Docs/
│   └── adr.md               # Registro de decisiones arquitectónicas
├── objects/
│   ├── obj_player_1/        # Movimiento y control del jugador
│   ├── obj_crab/            # Enemigo con patrulla y colisiones
│   ├── obj_coin/            # Recolección de monedas
│   └── obj_collision/       # Superficies, escaleras y cajas
├── rooms/
│   ├── rm_graybox/          # Sala de pruebas
│   └── rm_wld01_lv01/       # Primer nivel jugable
├── sprites/                 # Animaciones y recursos visuales
├── folders/                 # Organización visual en GameMaker
├── options/                 # Opciones de exportación por plataforma
├── VEV.resource_order       # Orden del navegador de recursos
└── VEV.yyp                  # Proyecto principal de GameMaker
```

## Propósito

Este documento registra las decisiones técnicas relevantes del proyecto
**VEV**, desarrollado con GameMaker 2026.1.1.34 como un juego de
plataformas 2D con exploración y puzles.

## Estado

- **Estado:** Aceptado
- **Fecha:** 2026-12-04
- **Tipo de proyecto:** Juego 2D
- **Motor:** GameMaker Studio

---

# ADR-001: Arquitectura de objetos y salas

## Contexto

VEV necesita implementar:

- Movimiento horizontal con caminar, correr y frenado.
- Salto normal, coyote time, buffer de salto y corte de salto.
- Escaleras y plataformas de un solo sentido.
- Empuje de cajas y cadenas de cajas según su peso.
- Enemigos que patrullen, detecten bordes y puedan ser empujados.
- Monedas, contador de progreso y menú de pausa.
- Animaciones asociadas al estado del jugador.

El proyecto es independiente y tiene un alcance reducido. Por ello, se
rechaza una arquitectura excesivamente distribuida o una dependencia
externa que no aporte beneficios concretos.

## Decisión

Se utilizará el modelo nativo de objetos y salas de GameMaker, con lógica
GML organizada por responsabilidad:

- `obj_player_1` administra entrada, movimiento, salto, empuje, colisiones,
  animación, muerte y pausa.
- `obj_crab` administra patrulla, detección de bordes, colisiones y
  empuje por cajas.
- `obj_coin` administra la recolección y el contador de monedas.
- `obj_collision` representa paredes, plataformas, escaleras y cajas
  mediante propiedades configurables.
- `rm_graybox` sirve como sala de pruebas.
- `rm_wld01_lv01` contiene el primer nivel jugable.

## Razones

- Permite crear y ajustar niveles visualmente.
- Mantiene una relación directa entre instancias y comportamiento.
- Reduce dependencias externas.
- Facilita la configuración de movimiento y superficies.
- Es adecuado para un equipo pequeño y un proyecto de alcance acotado.

## Alternativas consideradas

### Motor físico integrado de GameMaker

Se descartó porque el movimiento requiere respuestas precisas y control
personalizado. El sistema físico integraría masas y reglas adicionales
sin aportar una mejora necesaria al alcance actual.

### Arquitectura ECS o framework externo

Se descartó por el costo de abstracción y depuración. El número de
objetos y comportamientos no justifica aún sistemas externos.

### Herencia profunda de objetos

Se descartó porque crearía cadenas complejas de padres para comportamientos
que actualmente pueden representarse mediante propiedades de instancia.

## Consecuencias

### Positivas

- El movimiento se mantiene configurable desde un bloque central.
- Las superficies reutilizan el mismo objeto con propiedades distintas.
- Las colisiones se ejecutan en pasos de un píxel.
- Las animaciones se seleccionan según el estado del jugador.
- Las cajas, escaleras y plataformas pueden componerse sin nuevos objetos.

### Negativas

- `Step_0.gml` concentra una parte importante de la lógica del jugador.
- Las colisiones son responsabilidad del proyecto y no del motor físico.
- El orden de ejecución debe mantenerse estable entre objetos.
- Una variable global excesiva podría ocultar dependencias.

## Riesgos y mitigación

| Riesgo | Mitigación |
|---|---|
| Divergencia entre la colisión del jugador y del enemigo | Usar `obj_collision` como fuente compartida y pasos de un píxel |
| Crecimiento excesivo de eventos `Step` | Extraer funciones o scripts únicamente cuando una responsabilidad se estabilice |
| Uso descontrolado de variables globales | Limitar estados globales a pausa y progreso compartido |
| Configuración inconsistente de propiedades | Documentar cada propiedad y validar combinaciones inválidas |
| Cambio no controlado de colisiones | Probar jugador, cangrejo y cajas después de cualquier modificación |

---

# ADR-002: Motor de movimiento personalizado

## Contexto

El personaje necesita aceleración, desaceleración, frenado, gravedad,
salto variable, escalada y empuje. Estas reglas deben ajustarse desde
un único bloque de configuración.

## Decisión

El jugador mantendrá variables propias como `move_x`, `move_y`,
`grounded`, `facing` y `motion_state`. Los valores ajustables se
concentrarán en `motion_tuning`.

El movimiento horizontal y vertical se resolverá en incrementos máximos
de un píxel para evitar atravesar paredes y plataformas.

Las funciones principales serán:

- Aceleración y desaceleración según el estado en suelo o aire.
- Coyote time y buffer de salto.
- Corte del salto al soltar la tecla.
- Escalado mediante superficies marcadas con `can_climb`; requiere tocarla
  durante un salto mientras se mantiene W. Una vez sujeto, W/S lo mueven,
  soltar las teclas no lo suelta y saltar lo libera.
- Empuje mediante cadenas marcadas con `can_push` y limitadas por peso.

## Consecuencias

- Permite ajustar con precisión la respuesta del personaje.
- La implementación debe validar manualmente colisiones, precipicios y
  velocidades altas.
- La misma lógica no debe duplicarse en enemigos sin una razón clara.

---

# ADR-003: Sistema unificado de colisiones

## Contexto

Las superficies tienen necesidades diferentes: bloquear movimiento,
permitir escalada, comportarse como plataforma de un sentido, empujar
cajas o caer por gravedad.

## Decisión

Todas estas superficies utilizarán `obj_collision` y sus propiedades:

- `blocks_movement`
- `gravity_enabled`
- `gravity_acceleration`
- `weight`
- `can_climb`
- `can_push`
- `one_way`

Una instancia puede combinar varias propiedades. Por ejemplo, una caja
puede permitir empuje y gravedad al mismo tiempo.

## Consecuencias

- Se evita crear un objeto nuevo para cada combinación de comportamiento.
- Todas las consultas de colisión deben respetar las propiedades.
- Las propiedades nuevas deben registrarse y probarse en el editor.

---

# ADR-004: Estados visuales y comportamiento global

## Contexto

El jugador debe cambiar su sprite según la acción que realiza, mientras
la pausa y el progreso deben ser visibles desde varios objetos.

## Decisión

El jugador utilizará `motion_state` para representar su estado lógico.
Los estados principales serán `idle`, `walking`, `running`, `braking`,
`pushing`, `jump`, `double_jump`, `falling` y `respawn`.

Al cambiar de sprite se reiniciará la animación. La dirección horizontal
se controlará mediante `image_xscale`.

Los únicos estados globales serán:

- `global.game_paused`: pausa compartida.
- `global.total_coins`: contador de monedas recogidas.

## Consecuencias

- El cálculo físico y el recurso visual quedan separados.
- Cada estado nuevo debe relacionarse con un sprite.
- Las variables globales tendrán un ciclo de vida limitado.
- Si se agrega guardado o persistencia, deberán integrarse a un gestor
  de partida antes de ampliar el estado global.

---

# ADR-005: Organización de recursos

## Contexto

GameMaker organiza recursos mediante carpetas virtuales, objetos,
sprites, sonidos, salas y scripts.

## Decisión

Los recursos se organizarán por categoría:

- Objetos
- Habitaciones
- Scripts
- Sonidos
- Sprites
- Tilesets

Los objetos se agruparán además por responsabilidad:

- Core
- Player
- Enemies
- Collectibles
- Puzzle
- Collisions
- UI_HUD

## Consecuencias

- El proyecto será más sencillo de explorar.
- Los recursos relacionados quedarán localizados.
- Los nombres deberán mantener el prefijo de su tipo:
  `obj_`, `spr_`, `rm_` y `scr_` cuando corresponda.

---

# Reglas de evolución

1. Mantener las constantes ajustables del jugador en `motion_tuning`.
2. Conservar propiedades comunes en `obj_collision` antes de crear objetos
   especializados similares.
3. Definir nombre y sprite antes de agregar un estado visual.
4. Limitar las variables globales a información compartida entre objetos.
5. Probar cualquier cambio de colisión con jugador, cangrejo y cajas.
6. Mantener las carpetas de recursos según responsabilidad.

# Verificación

La estructura actual se verifica en:

- `VEV.yyp`: versión de IDE 2026.1.1.34.
- `rm_graybox`: sala de pruebas.
- `rm_wld01_lv01`: primer nivel.
- `obj_player_1`: movimiento y estado del jugador.
- `obj_crab`: enemigo y detección de colisiones.
- `obj_coin`: recolección de monedas.
- `obj_collision`: superficies y cajas.
