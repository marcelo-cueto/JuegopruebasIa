---
name: las-dos-lunas-dev
description: >-
  Lineamientos oficiales de diseño, estética (Maya/Kan + Nórdica/Vrir), pipeline
  Blender -> Godot 4 y arquitectura para desarrollar "Las Dos Lunas". Activar al
  diseñar escenas, niveles, personajes, mecánicas, audio o assets del juego.
---

# Las Dos Lunas — Lineamientos de Desarrollo

## 1. Pilares No Negociables
1. **Las dos magias se complementan, no se mezclan:**
   - **Kan (Luna de la Sangre):** ritual, ciclos, sacrificio = poder.
   - **Vrir (Luna del Hielo):** runas, voluntad, grabado instantáneo = poder.
   - **Itzáel** usa ambas, pero invocar una desgasta la afinidad con la otra.
2. **Combate con peso, mobile-first (60 FPS en gama media):**
   - Sesiones de 15–30 min. Cada golpe importa (esquiva, parry, postura).
   - Input táctil sin joystick virtual (PC usa `WASD` + mouse para testing rápido).
3. **Historia en gameplay, cero cinemáticas largas:**
   - Nada de cutscenes pasivas de minutos. La narrativa ocurre **jugando**: exploración, diálogos cortos, grabados en ruinas, sueños breves (~30 s) y silencios.
4. **El mestizaje como tema real, no power-fantasy:**
   - Los dos bandos desconfían de Itzáel. Se refleja en diálogos, equipo y mecánicas.

---

## 2. Estética y Pipeline 3D (Blender → Godot 4)
- **Carpeta fuente:** `_art/models/las_dos_lunas_base.blend` y `_art/textures/` (mapas PBR 512/1024: Albedo + Normal tangente + Roughness).
- **Paletas auténticas:**
  - **Kan (Maya policromado):** estuco blanco, rojo cinabrio/hematita, Azul Maya turquesa, jade, oro/ocre, plumas de quetzal y obsidiana.
  - **Vrir (Nórdico/Vikingo):** madera alquitranada (*Stavkirke*), lana índigo, rojo granza, verde bosque, acero/bronce, *vafgrar* crema y runas azules emisivas.
  - **Itzáel (Fusión):** corte nórdico en capas + grecas y broches mayas (ej. broche anular de bronce con centro de jade, *Filo del Eclipse* de acero + obsidiana + runas).
- **Rigging y Orientación:**
  - Esqueleto estándar: `Hips`, `Spine`, `Chest`, `Neck`, `Head`, `UpperLeg/LowerLeg/Foot.L/R`, `UpperArm/LowerArm/Hand.L/R`.
  - Clips NLA obligatorios por personaje: `Idle`, `Walk`, `Run`, `Jump` (resueltos por sufijo en Godot vía `_resolve_anim_name()`).
  - En Godot (`itzael.tscn`, `veit.tscn`), el nodo `Model` se rota `180°` en Y para mirar hacia `-Z` (lejos de la cámara trasera).

---

## 3. Estructura de Carpetas Godot 4
- `_core/` (autoloads: `GameManager`, `InputManager`, `SignalBus`, `AudioManager`, etc.)
- `_data/` (`.tres` de stats, items, quests, diálogos)
- `_art/` (`models/*.glb`, `textures/`, `vfx/`)
- `_audio/` (`music/`, `sfx/`, `ambience/`, `voices/`)
- `_characters/` (`itzael/`, `veit/`, `npcs/`)
- `_world/zones/` (`kan/`, `vvir/`, `centro/`)

---

## 4. Principios y Flujo de Trabajo (Equipo Solo / Dúo)
1. **Vertical Slice antes que mundo gigante:** Terminar **1 escena completa de punta a punta** (intro corta → exploración → interacción/combate → audio → salida) antes de abrir nuevos mapas.
2. **Core Loop primero:** Afinar movimiento, cámara y combate antes de pulir detalles secundarios.
3. **Iterar en capas:** `Diseño en 1 hoja` → `Gameplay/Triggers` → `Arte/Iluminación (Blender → Godot)` → `Audio/HUD mínimo` → `Playtest`.
4. **Cero cinemáticas largas:** Usar micro-paneos de cámara (3–6 s), diálogos cortos in-game y objetos inspeccionables.
5. **Datos separados de lógica:** Stats, diálogos y habilidades en `.tres` o JSON, nunca hardcodeados.

---

## 5. Checklist para Diseñar Cada Escena / Nivel
Antes de implementar una escena nueva, definir siempre:
1. **Contexto narrativo breve:** ¿Dónde estamos y qué está en juego? (sin paredes de texto).
2. **Micro-introducción (opcional, ≤ 5-8 s):** Paneo corto de cámara o frase de Veit al entrar — **nunca** bloquear al jugador con cinemáticas largas.
3. **Qué puede hacer el jugador:** Exploración, puntos de interés (glifo/runa para leer), combate, diálogo o interacción (`F`).
4. **Audio y Atmósfera:** Sonido ambiente (viento helado vs selva/cenote), SFX de pasos/armas/magia y música adaptativa sutil.
5. **Salida / Progresión:** Qué desbloquea o hacia qué zona conecta.

---

## 6. Registro de Progreso entre Sesiones
- Mantener actualizado `docs/ESTADO-PROYECTO.md` al finalizar cada hito o al cerrar sesión.
- Registrar: **qué se completó**, **archivos clave tocados**, **estado actual jugable** y **próximo paso concreto** para retomar sin perder contexto.
