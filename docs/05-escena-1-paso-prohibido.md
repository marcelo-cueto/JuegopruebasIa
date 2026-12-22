# 05 · Escena 1 — El Paso Prohibido (One-Page)

> **Estado:** Diseño v1.0  
> **Duración estimada:** 3–5 minutos  
> **Zona:** `_world/zones/centro/paso_prohibido.tscn`

---

## 1. Objetivo narrativo y emocional
- Presentar el mundo dividido (**Kan al sur / Vrir al norte**), las **dos lunas** acercándose y la existencia de **La Gran Muralla**.
- Establecer la **tensión inicial entre Itzáel y Veit** (reencuentro tras años de silencio) sin largos discursos.
- Mostrar en gameplay que **Itzáel pertenece a ambos lados y a ninguno**.

---

## 2. Flujo paso a paso (Gameplay Loop de la Escena)

### Paso A — Micro-intro de cámara (4 s, sin cortar ritmo)
- La cámara arranca mirando lo alto de **La Gran Muralla** y el **Tercer Símbolo**, y desciende suavemente detrás de la espalda de **Itzáel** en el sendero sur (lado Kan).
- **Audio:** Viento frío bajando del norte mezclado con insectos/selva lejana del sur.

### Paso B — Reencuentro con Veit (Diálogo corto in-game, 4 líneas)
- **Veit** está a unos metros, mirando el arco del Paso Prohibido. Al acercarte (o automáticamente al iniciar):
  - **Veit:** *"Llegaste. El cielo se cierra más rápido de lo que creía."*
  - **Itzáel:** *"Siete años sin una palabra, Veit. ¿Y ahora me buscás acá?"*
  - **Veit:** *"No vine a pedirte perdón. Los sacerdotes de Kan y los runemasters de Vrir están movilizando tropas. Tenemos que cruzar antes de que sellen el arco."*
  - **Itzáel:** *(Silencio breve, 1.5 s)* *"...Veamos qué pasa en la puerta."*

### Paso C — Exploración e Inspección (`F`) + Mini-Puzzle de los Dos Sellos
Mientras avanzás hacia el arco, podés interactuar con **`F`**:
1. **Altar / Glifo Kan (Sur-Oeste):** *"Piedra de sacrificio Kan. El rojo está fresco... alguien estuvo rezando por guerra."*
2. **Estela Rúnica Vrir (Norte / tras cruzar o cerca del arco):** *"Runas de advertencia víricas. Prohibido el paso a sangre mezclada."*
3. **Mini-Puzzle Ambiental — "El Eco de las Dos Lunas" (Opcional / Desbloqueo del Tercer Símbolo):**
   - El arco tiene un sello antiguo que reacciona a **ambas energías**:
     - Encender/activar el **Brasero Kan** (calor/sangre) + activar la **Runa Vrir** (hielo/voluntad) antes de que se enfríe.
     - Al activarse ambos a la vez, el **Tercer Símbolo** sobre el arco brilla brevemente y suelta un pulso sonoro profundo (pista temprana de *Lo Anterior*).

### Paso D — El Conflicto en el Arco (Guardias de Kan y Vrir)
- **Guardia de Kan** custodia el lado sur; **Guardia de Vrir** custodia el lado norte.
- Al acercarte al arco, el **Guardia de Kan** te frena:
  - **Guardia Kan:** *"Alto, mestizo. Ningún hijo sin linaje cruza el Paso hoy."*
  - **Opciones del jugador (Pilar 4):**
    1. **[Responder como Kan]:** *"La sangre que llevo también camina bajo la Luna Roja."* (Exige prueba o te deja pasar con desconfianza).
    2. **[Responder como Vrir / Veit interviene]:** Veit muestra su marca/runa; tensión máxima.
    3. **[Desenvainar — Combate rápido]:** Primer enfrentamiento corto (tutorial natural de ataque ligero, esquiva y bloqueo contra 1 guardia).

### Paso E — Salida / Cierre de Escena
- Al cruzar el arco hacia el lado norte (Tierra de Vrir) tras resolver el paso:
  - La temperatura visual y el audio cambian (nieve, viento más fuerte, música de cuerdas nórdicas).
  - **Veit:** *"Bienvenido al norte, hijo. No bajes la guardia."*
  - Transición / desbloqueo hacia la siguiente zona.

---

## 3. Lista de Implementación (Orden de trabajo)
1. **Sistema de Interacción (`Interactable` con `Area3D` + prompt "Presioná F")** y **Caja de Diálogo Corto** en `_ui/`.
2. **Micro-intro de cámara** (Tween de 4 s al iniciar `paso_prohibido.tscn`).
3. **Mini-Puzzle de los dos braseros/sellos** + brillo del Tercer Símbolo.
4. **Encuentro con Guardia Kan** (diálogo con 2–3 opciones o combate).
5. **Audio:** Ambiente dual (selva/viento), SFX de pasos, espada, diálogo y pulso del Tercer Símbolo.
