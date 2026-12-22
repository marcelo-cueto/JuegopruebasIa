# Estado del Proyecto — Las Dos Lunas

> **Última actualización:** 2026-12-11  
> **Fase actual:** Vertical Slice — Escena 1 (*El Paso Prohibido*) + Concept Art Oficial (*Concept A*)

---

## Lo que ya está funcionando
- **Dirección de Arte y Concept Art Oficial (`_art/concepts/` + `.agents/skills/las-dos-lunas-characters/`):**
  - Estilo oficial aprobado **Concept A** (estilizado-heroico *hand-painted*), documentado en [las-dos-lunas-characters/SKILL.md](file:///C:/Programacion/Juego/.agents/skills/las-dos-lunas-characters/SKILL.md).
  - Hojas turnaround 3 vistas (frente, 3/4 acción y espalda) listas para pasar a 3D:
    - [itzael_concept_A_stylized.jpg](file:///C:/Programacion/Juego/_art/concepts/itzael_concept_A_stylized.jpg)
    - [veit_concept_A_stylized.jpg](file:///C:/Programacion/Juego/_art/concepts/veit_concept_A_stylized.jpg)
    - [guardia_kan_concept_A_stylized.jpg](file:///C:/Programacion/Juego/_art/concepts/guardia_kan_concept_A_stylized.jpg)
    - [guardia_vrir_concept_A_stylized.jpg](file:///C:/Programacion/Juego/_art/concepts/guardia_vrir_concept_A_stylized.jpg)
- **Arte 3D y Texturas PBR (`_art/`):**
  - Escenario base [map_paso_prohibido.glb](file:///C:/Programacion/Juego/_art/models/map_paso_prohibido.glb) con terreno dividido (Franja Prohibida, lado Kan policromado con templo/ceibas/palmeras/cenote, lado Vrir con santuario *Stavkirke*/cristales de hielo) y la Gran Muralla con el arco y los 3 grabados.
  - 4 personajes riggeados con `Armature` y 4 animaciones (`Idle`, `Walk`, `Run`, `Jump`):
    - [char_itzael.glb](file:///C:/Programacion/Juego/_art/models/char_itzael.glb) (**modelo final Concept A 3D** en 9 partes optimizadas a 15k tris + texturas PBR 1024 + `Armature` con `Idle`, `Walk`, `Run`, `Jump`).
    - [char_guardia_kan.glb](file:///C:/Programacion/Juego/_art/models/char_guardia_kan.glb) (**modelo final Concept A 3D** en 6 partes optimizadas a 15k tris + texturas PBR 1024 + `Armature` con `Idle`, `Walk`).
    - [char_guardia_vrir.glb](file:///C:/Programacion/Juego/_art/models/char_guardia_vrir.glb) (**modelo final Concept A 3D** en 20 partes optimizadas a 15.1k tris + texturas PBR 1024 + `Armature` con `Idle`, `Walk`).
    - [char_veit.glb](file:///C:/Programacion/Juego/_art/models/char_veit.glb) (**modelo final Concept A 3D** en 25 partes optimizadas a 15.2k tris + texturas PBR 1024 + `Armature` con `Idle`, `Walk`, `Run`, `Jump`).
  - Texturas PBR 512×512 (`Albedo + Normal + Roughness`) en `_art/textures/` y archivo fuente en [las_dos_lunas_base.blend](file:///C:/Programacion/Juego/_art/models/las_dos_lunas_base.blend).
- **Godot 4 (`_world/`, `_characters/`, `_combat/`, `_art/vfx/`, `_ui/`):**
  - [boot.gd](file:///C:/Programacion/Juego/_scenes/boot.gd) carga directo [paso_prohibido.tscn](file:///C:/Programacion/Juego/_world/zones/centro/paso_prohibido.tscn) con iluminación dual de las dos lunas, niebla volumétrica, SSAO, SSIL, ACES y colisiones trimesh automáticas.
  - **Escena 1 implementada:** Micro-intro de cámara (3.2 s), diálogo inicial con Veit, sistema [interactable.gd](file:///C:/Programacion/Juego/_world/shared/interactable.gd) + [dialogue_hud.tscn](file:///C:/Programacion/Juego/_ui/hud/dialogue_hud.tscn), mini-puzzle de los dos braseros (Kan + Vrir) que ilumina el Tercer Símbolo, y encuentro con opciones frente al Guardia de Kan.
  - [itzael_controller.gd](file:///C:/Programacion/Juego/_characters/itzael/itzael_controller.gd) y [veit_controller.gd](file:///C:/Programacion/Juego/_characters/veit/veit_controller.gd) con movimiento (`WASD` + `Shift` + `Espacio`), cámara trasera, animaciones esqueléticas, bloqueo durante diálogos y partículas de pasos/salto ([movement_vfx.gd](file:///C:/Programacion/Juego/_art/vfx/movement_vfx.gd)).
  - Fix aplicado en [combat_component.gd](file:///C:/Programacion/Juego/_combat/combat_component.gd) y [input_manager.gd](file:///C:/Programacion/Juego/_core/autoloads/input_manager.gd).

---

- **Escenario y Hero Props (`_art/models/` + `_art/concepts/props/`):**
  - [map_paso_prohibido.glb](file:///C:/Programacion/Juego/_art/models/map_paso_prohibido.glb) actualizado con **cinturón perimetral de selva densa (Kan)** y **pinos nevados / acantilados glaciares (Vrir)** + límites físicos `MapBounds` en Godot.
  - Concept Art 2D listos para Image-to-3D de Hero Props en `_art/concepts/props/`:
    - [altar_de_kan_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/altar_de_kan_concept_A.jpg)
    - [santuario_de_vrir_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/santuario_de_vrir_concept_A.jpg)
    - [ceiba_de_kan_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/ceiba_de_kan_concept_A.jpg)
    - [arco_muralla_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/arco_muralla_concept_A.jpg)
    - [pino_glaciar_vrir_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/pino_glaciar_vrir_concept_A.jpg)
    - [pilar_kan_concept_A.jpg](file:///C:/Programacion/Juego/_art/concepts/props/pilar_kan_concept_A.jpg)
- **Audio de Escena 1 (`_audio/`):**
  - Viento ambiente loopable (`wind_franja.wav`), SFX de pasos (`step_soft.wav`), encendido de braseros (`brazier_ignite.wav`) y pulso del Tercer Símbolo (`third_symbol_pulse.wav`) conectados en [paso_prohibido.gd](file:///C:/Programacion/Juego/_world/zones/centro/paso_prohibido.gd) y [movement_vfx.gd](file:///C:/Programacion/Juego/_art/vfx/movement_vfx.gd).

---

## Próximo paso al retomar
1. **Playtest completo de Escena 1 en Godot** (movimiento/animaciones de los 4 personajes, diálogos, mini-puzzle con audio, límites de selva/glaciar).
2. **Opcional:** Pasar los 3 Hero Props de `_art/concepts/props/` por Tripo Image-to-3D para reemplazar el altar, santuario y ceibas en el mapa.
3. **Combate real contra el Guardia de Kan** (si el jugador elige `[Desenvainar]`).
