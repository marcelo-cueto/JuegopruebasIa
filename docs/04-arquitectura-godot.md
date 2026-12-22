# 04 · Arquitectura del proyecto en Godot 4

> **Estado:** Borrador v0.1  
> **Documentos previos:** `01-concepto.md`, `02-mundo.md`, `03-mecanicas.md`  
> **Próximo:** Prototipo de combate (post-validación de este doc)

---

## 0. Filosofía de la arquitectura

**Decisiones macro para un programador solo que tiene que terminar un juego completo:**

1. **Modular pero no sobrediseñado.** Sistemas desacoplados, no sobre-ingeniería.
2. **Datos separados de lógica.** Recursos `.tres` para datos, código `.gd` para comportamiento.
3. **Señales (signals) para comunicación entre sistemas.** Evita acoplamiento fuerte.
4. **Autoloads solo para lo que es realmente global.** El resto, dependency injection.
5. **Optimización temprana en lugares críticos** (combate, render, generación procedural). El resto, iterar.
6. **Código legible sobre código clever.** Si lo mirás en 3 meses y no lo entendés en 30s, hay que reescribirlo.

---

## 1. Estructura de carpetas

```
res://
├── _project/                     # Configuración (no se toca a mano)
│   ├── project.godot
│   └── icon.svg
│
├── _core/                        # Sistemas globales y singletons
│   ├── autoloads/                # Autoloads (GameManager, AudioManager, etc.)
│   ├── globals/                  # Constantes y tipos globales
│   │   ├── enums.gd
│   │   └── constants.gd
│   └── utils/                    # Utilidades reutilizables
│       ├── math_utils.gd
│       ├── tween_utils.gd
│       └── signal_bus.gd
│
├── _data/                        # Recursos de datos (assets lógicos, no visuales)
│   ├── items/                    # .tres de items, armas, armaduras
│   ├── enemies/                  # .tres de enemigos (stats, drops, IA)
│   ├── skills/                   # .tres de hechizos
│   ├── dialogues/                # Archivos de diálogo
│   ├── quests/                   # .tres de quests
│   ├── characters/               # .tres de personajes (stats, arcos)
│   └── zones/                    # .tres de configuración de zonas
│
├── _art/                         # Assets visuales
│   ├── models/                   # .glb, .gltf
│   ├── textures/                 # .png, .webp, .exr (HDR)
│   ├── materials/                # .tres de materiales
│   ├── animations/               # Animaciones (separadas o embebidas)
│   ├── vfx/                      # Partículas y efectos
│   └── fonts/
│
├── _audio/                       # Assets de audio
│   ├── music/                    # Música (loopable, adaptativa)
│   ├── sfx/                      # Efectos
│   ├── ambience/                 # Ambiente (viento, selva, etc.)
│   └── voices/                   # Diálogos voice-over
│
├── _ui/                          # UI reutilizable
│   ├── themes/                   # Themes globales
│   ├── widgets/                  # Componentes custom
│   ├── screens/                  # Pantallas (main menu, pause, etc.)
│   └── hud/                      # HUD in-game
│
├── _world/                       # Escenas del mundo
│   ├── zones/                    # Zonas grandes (Kan, Vvir, Centro)
│   │   ├── kan/
│   │   ├── vvir/
│   │   └── centro/
│   ├── dungeons/                 # Mazmorras
│   ├── hubs/                     # Pueblos y ciudades
│   └── shared/                   # Prefabs reutilizables
│       ├── portals/
│       ├── checkpoints/
│       ├── npcs/
│       └── pickups/
│
├── _characters/                  # Personajes jugables y NPCs
│   ├── itzael/                   # Protagonista
│   ├── veit/                     # Acompañante
│   └── npcs/                     # NPCs de historia
│
├── _combat/                      # Sistema de combate
│   ├── states/                   # Estados de combate (FSM)
│   ├── abilities/                # Lógica de hechizos
│   └── arena/                    # Lógica de zona de combate
│
├── _scenes/                      # Escenas raíz
│   ├── main.tscn                 # Escena raíz de carga
│   ├── boot.tscn                 # Pantalla de inicio
│   ├── main_menu.tscn
│   └── loading_screen.tscn
│
└── README.md
```

**Convención de prefijos:**  
- `_project`, `_core`, `_data`, `_art`, `_audio`, `_ui`, `_world`, `_characters`, `_combat`, `_scenes`  
- El prefijo `_` hace que aparezcan **arriba** en el explorador de Godot, separadas de los archivos sueltos.

---

## 2. Autoloads (singletons)

Los autoloads son accesibles desde cualquier nodo. **Solo se usan para lo que es verdaderamente global.**

| Autoload | Propósito | Acceso |
|----------|-----------|--------|
| `GameManager` | Estado global del juego (slot guardado, dificultad, tiempo jugado, configuración). | `GameManager.current_save`, etc. |
| `SceneManager` | Carga de escenas con transición, manejo de loading screens. | `SceneManager.change_scene(path)` |
| `SignalBus` | Bus de señales globales. Comunicación desacoplada entre sistemas. | `SignalBus.player_died.emit()` |
| `AudioManager` | Música adaptativa, SFX pooling, voces. | `AudioManager.play_sfx(id)` |
| `InputManager` | Mapeo touch/teclado unificado, rebinding. | `InputManager.is_action_just_pressed("attack")` |
| `SaveSystem` | Serialización a JSON/binary, slots, cloud. | `SaveSystem.save_game(slot)` |
| `UIManager` | Mostrar/ocultar HUD, popups, notificaciones. | `UIManager.show_notification(text)` |
| `QuestSystem` | Estado de quests, tracking, recompensas. | `QuestSystem.start_quest(id)` |
| `LocalizationManager` | Strings en múltiples idiomas. | `LocalizationManager.t("key")` |

**Reglas:**
- Los autoloads **no contienen lógica de gameplay**, solo estado y servicios.
- Para lógica, los sistemas (combate, inventario) son **nodos regulares** instanciados cuando se necesitan.
- Si un autoload tiene más de 500 líneas, **probablemente debería ser un sistema regular**.

---

## 3. Sistemas principales (nodos, no autoloads)

Cada sistema vive en su propia carpeta, es un nodo o escena instanciable, y se comunica con el resto por **señales**.

### 3.1 Sistema de combate (`_combat/`)
```
_combat/
├── combat_manager.tscn           # Coordina un encuentro de combate
├── states/                       # FSM del jugador en combate
│   ├── combat_state_idle.gd
│   ├── combat_state_attack.gd
│   ├── combat_state_dodge.gd
│   ├── combat_state_cast.gd
│   ├── combat_state_hit.gd
│   └── combat_state_dead.gd
├── abilities/
│   ├── ability_base.gd           # Clase base
│   ├── ability_kan_kanarrow.gd
│   ├── ability_kan_balam_mark.gd
│   ├── ability_kan_yuum_shield.gd
│   ├── ability_kan_wall.gd
│   ├── ability_kan_kinich_blaze.gd
│   ├── ability_vvir_frost_bolt.gd
│   ├── ability_vvir_freeze.gd
│   ├── ability_vvir_speed.gd
│   ├── ability_vvir_barrier.gd
│   └── ability_vvir_aldrungr_rain.gd
└── arena/
    ├── damage_number.gd          # Popup de daño
    └── hitbox.gd                 # Hitbox/Hurtbox genérico
```

**Diseño:**
- `CombatManager` se instancia al entrar a un "encuentro" (en mundo abierto, es transparente; en dungeons, hay un trigger).
- Estados FSM del jugador viven en `_combat/states/`. Cada estado es un `Node` con su script, exportable.
- Las habilidades son **recursos** (`AbilityResource`) que tienen: nombre, costo SA/VOL, CD, efecto, animación, sonido, VFX. **Los .gd son la lógica**, los .tres son los datos.

### 3.2 Sistema de personajes (`_characters/`)
```
_characters/
├── itzael/
│   ├── itzael.tscn               # Escena del personaje
│   ├── itzael_controller.gd      # Controlador (input, estados)
│   ├── itzael_stats.tres         # Recurso de stats
│   ├── itzael_skill_tree.tres    # Recurso de árbol de habilidades
│   └── animations/               # Animaciones
├── veit/
│   ├── veit.tscn
│   ├── veit_controller.gd
│   ├── veit_stats.tres
│   ├── veit_skill_tree.tres
│   └── animations/
└── npcs/
    ├── npc_base.tscn             # Plantilla
    └── npc_base.gd
```

**Diseño:**
- Itzáel y Veit tienen **el mismo controlador base** (`character_controller.gd`), con su IA específica.
- Itzáel es controlado por input. Veit es controlado por IA con 3 comandos del jugador.
- Stats y skill trees son **recursos .tres** (datos) + script .gd (lógica).
- Animaciones se importan como `AnimationLibrary` por personaje.

### 3.3 Sistema de mundo (`_world/`)
```
_world/
├── zones/
│   ├── kan/
│   │   ├── zona_kan.tscn
│   │   ├── chunks/                # Sub-escenas cargadas por chunks
│   │   └── zone_config.tres
│   ├── vvir/                      # Misma estructura
│   └── centro/                    # Misma estructura
├── dungeons/                      # Escenas de dungeons
├── hubs/
│   ├── naakaan.tscn               # Capital kan
│   ├── vringard.tscn              # Capital vírica
│   └── pueblos/
└── shared/
    ├── portal.tscn
    ├── checkpoint.tscn
    ├── npc_anchor.tscn
    └── pickup.tscn
```

**Diseño:**
- Cada zona es una escena raíz con chunks (sub-escenas) instanciados.
- Los `portals` conectan zonas. Al cruzar, `SceneManager` carga la siguiente zona con loading screen.
- Cada `npc_anchor` tiene: nombre del NPC, posición, quests disponibles. El NPC real se carga desde la base de datos.
- Los `pickups` (cofres, loot) tienen un ID y referencia al item. Se guardan en estado de mundo.

### 3.4 Sistema de quests (`_data/quests/`)
- **Recurso `QuestResource`** con: ID, título, descripción, etapas, recompensas, NPCs involucrados.
- **`QuestSystem`** (autoload) trackea el estado de las quests.
- **Señales:** `quest_started`, `quest_advanced`, `quest_completed`, `quest_failed`.
- **Quests de historia** tienen stages lineales. **Quests secundarias** tienen condiciones dinámicas.

### 3.5 Sistema de inventario (`_data/items/`)
- **Recurso `ItemResource`** con: ID, nombre, tipo, tier, stats, ícono, modelo 3D (si aplica).
- **Inventario en memoria** (singleton o miembro del GameManager).
- **Slots fijos** (40 → 60 con upgrade), organizados por categoría.

### 3.6 Sistema de audio (`_audio/`)
- `AudioManager` con **pooling de AudioStreamPlayer** (crítico para mobile).
- **Música adaptativa:** capas que entran/salen según estado (combate, exploración, boss).
- **Sistema de 3D positional audio** para SFX.
- **Triggers de ambiente** (zonas con viento, selva, etc.) que se cruzan al caminar.

---

## 4. Señales (SignalBus)

**El bus de señales globales** vive en `_core/utils/signal_bus.gd`. Es la columna vertebral de la comunicación desacoplada.

```gdscript
# signal_bus.gd (extracto)
extends Node

# Combate
signal combat_started(enemies: Array)
signal combat_ended(result: int)  # 0=victoria, 1=derrota, 2=fuga
signal player_died
signal enemy_died(enemy_id: String, position: Vector3)

# Stats y progresión
signal player_leveled_up(new_level: int)
signal skill_unlocked(skill_id: String)
signal item_equipped(slot: int, item_id: String)

# Mundo
signal zone_entered(zone_id: String)
signal checkpoint_activated(checkpoint_id: String)
signal dialog_started(npc_id: String)
signal dialog_ended(npc_id: String)

# Quests
signal quest_started(quest_id: String)
signal quest_advanced(quest_id: String, stage: int)
signal quest_completed(quest_id: String)
```

**Reglas:**
- Si dos sistemas necesitan comunicarse, va por `SignalBus`.
- Si es interno a un sistema, usan señales locales (cada nodo tiene sus propias).
- **No abusar**: si emitís una señal 100 veces por segundo, hay que repensar el diseño.

---

## 5. Convenciones de código

### 5.1 Naming (Godot 4)
- **Archivos:** `snake_case.gd` / `snake_case.tscn`
- **Clases internas:** `PascalCase`
- **Variables:** `snake_case`
- **Constantes:** `SCREAMING_SNAKE_CASE`
- **Señales:** `past_tense_verb` (`player_died`, `quest_completed`)
- **Enums:** `PascalCase` para el tipo, `SCREAMING_SNAKE_CASE` para valores (`enum DamageType { PHYSICAL, MAGICAL, FIRE }`)

### 5.2 Tipado fuerte
- **Siempre tipar** variables, parámetros, retornos. `var hp: float = 100.0`.
- **No usar** `Variant` salvo que sea estrictamente necesario.
- **Usar** `@export` para exponer en el editor.
- **Usar** `@onready` para dependencias que se inicializan tarde.

### 5.3 Documentación
- **Cada script público** con docstring GDScript:
  ```gdscript
  ## Maneja el input del jugador y los estados del personaje.
  ## Es instanciado por la escena del personaje.
  class_name CharacterController
  extends Node
  ```
- **No documentar lo obvio**. Solo el "por qué", no el "qué".

### 5.4 Tests
- **Tests unitarios** con `GdUnit4` o `Gut` para sistemas críticos:
  - Sistema de daño (fórmulas).
  - Sistema de magias (costes, CDs, postura).
  - Sistema de guardado (round-trip).
  - Sistema de quests (transiciones de estado).
- **No testear todo**, solo lo que tiene reglas de negocio.

---

## 6. Recursos compartidos (`_data/`)

Todo lo configurable vive como **recurso .tres** editable en el editor.

### 6.1 Items
- `ItemResource` con campos exportados.
- Subclases por tipo: `WeaponResource`, `ArmorResource`, `AccessoryResource`, `ConsumableResource`.
- **Loot tables** (`.tres`) referencian pools de items con pesos.

### 6.2 Habilidades
- `AbilityResource` con: nombre, descripción, costo SA, costo VOL, CD, multiplicador, animación, VFX, SFX.
- Las 10 habilidades iniciales están como .tres listos para usar.

### 6.3 Enemigos
- `EnemyResource` con: nombre, nivel, stats base, drops, IA pattern, animaciones.
- Los enemigos reales se instancian desde estos .tres en las escenas de zonas.

### 6.4 Diálogos
- **Formato JSON o .tres** con nodos de diálogo y opciones.
- Cada nodo tiene: texto, opciones, condiciones (quest, reputación), efectos (cambiar reputación, dar item).

### 6.5 Quests
- `QuestResource` con stages lineales, cada stage con: descripción, objetivo, condiciones de completion, recompensas.

---

## 7. Pipeline de assets

### 7.1 Modelos 3D
- **Formato:** `.glb` (glTF 2.0).
- **Origen:** Mixamo (animaciones base), Blender (modelos custom), o asset store.
- **Convención:** origen en los pies, forward = +Z, up = +Y, scale 1 unit = 1 metro.

### 7.2 Texturas
- **Diffuse:** `.webp` (calidad/tamaño óptimo).
- **Normal:** `.png` (sin pérdida).
- **ORM (Occlusion/Roughness/Metallic):** `.webp` o `.png`.
- **HDR:** `.exr` para environment lighting.

### 7.3 Animaciones
- **Formato:** Godot `AnimationLibrary` por personaje.
- **Separación:** `idle`, `walk`, `run`, `attack_1`, `attack_2`, `attack_3`, `dodge`, `hit`, `die`, `cast_1`, `cast_2`.
- **Blending:** AnimationTree con state machine por personaje.

### 7.4 Audio
- **Música:** `.ogg` o `.mp3`, loopable, 44.1kHz, mono o estéreo.
- **SFX:** `.ogg` corto, mono.
- **Ambiente:** `.ogg` loopable, estéreo o 3D.

---

## 8. Build y deploy

### 8.1 Plataformas
- **Android:** APK debug → Android Studio → internal testing → Play Store.
- **iOS:** Export desde Godot → Xcode → TestFlight → App Store.
- **PC (post-lanzamiento):** Windows `.exe` / Linux `.x86_64` / Mac `.app` / `.dmg`.

### 8.2 Versionado
- **Semver:** `MAJOR.MINOR.PATCH` (ej: `0.1.0` para MVP, `1.0.0` para lanzamiento).
- **Branches en Git:** `main`, `develop`, `feature/*`, `hotfix/*`.
- **No commitear** la carpeta `.godot/` ni archivos generados.

### 8.3 Testing en dispositivo
- **Godot Remote**: testing rápido desde PC al celular por WiFi.
- **APK debug:** instalar con `adb install`.
- **Profilear en dispositivo:** Godot Debugger + Performance Monitor.

---

## 9. Performance (crítico en mobile)

### 9.1 Rendering
- **Forward+** renderer (default en Godot 4, optimizado para desktop).
- **Mobile** renderer si se necesita mejor performance en gama baja.
- **MSAA off**, **FXAA on** (o SMAA).
- **Baked lighting** en la mayoría de las escenas.
- **LOD** en enemigos y NPCs.
- **Occlusion culling** en dungeons cerradas.

### 9.2 Memoria
- **Pool de enemigos** (no destruir al matar, solo desactivar y resetear).
- **Pool de proyectiles** (crítico para hechizos).
- **Pool de VFX** (evita instanciar partículas cada vez).
- **Texturas comprimidas** (VRAM compressed).
- **Streaming de audio** (cargar SFX on-demand, no todo en RAM).

### 9.3 Código
- **Evitar `get_node()` en loops** (cachear referencias).
- **Evitar `await` con timers cortos** (usar `Timer` node o `process`).
- **Profilear regularmente** con Godot Profiler.

---

## 10. Roadmap de implementación (post-validación)

Una vez validada esta arquitectura, los pasos son:

1. **Setup del proyecto Godot 4** con la estructura de carpetas.
2. **Prototipo de movimiento y cámara** (Itzáel camina, corre, salta, esquiva).
3. **Prototipo de combate básico** (1 ataque, 1 hechizo de cada magia, 1 enemigo dummy).
4. **Integrar las 3 capas** (CD + recursos + postura).
5. **Sistema de afinidades** del mestizaje.
6. **HUD básico** (HP, SA, VOL, postura, CD de skills).
7. **Sistema de guardado**.
8. **Primer enemigo real** con IA y drops.
9. **Primer mini-jefe** (bestia legendaria del doc 02).
10. **Loop de exploración → combate → loot → guardado** completo en una zona de prueba.

Después de eso, escalamos a contenido (más zonas, quests, NPCs).

---

## 11. Próximos pasos

- [ ] Validar este documento y dar feedback.
- [ ] Configurar el proyecto Godot 4 con la estructura de carpetas.
- [ ] Empezar con el prototipo de movimiento y cámara.
- [ ] Iterar.

Si tenés dudas sobre algún sistema en particular (combate, guardado, IA de enemigos), lo charlamos antes de empezar a codear.
