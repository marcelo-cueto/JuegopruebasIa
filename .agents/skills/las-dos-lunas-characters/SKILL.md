---
name: las-dos-lunas-characters
description: >-
  Guía oficial de diseño visual y generación de personajes de "Las Dos Lunas"
  basada en el estilo aprobado Concept A (estilizado-heroico hand-painted).
  Activar al diseñar nuevos personajes, enemigos, NPCs o preparar assets 2D -> 3D.
---

# Las Dos Lunas — Diseño de Personajes (Estilo Oficial: Concept A)

## 1. Dirección Visual Oficial ("Concept A")
- **Estilo:** Estilizado-heroico pintado a mano (*hand-painted game art*, referencia: *Ruined King*, *Overwatch*, *Darksiders*, *mo.co*).
- **Proporciones:** Heroicas y *chunky* (antebrazos, manos, hombreras, botas y armas ligeramente exagerados) para lectura instantánea desde cámara 3ra persona en pantalla móvil.
- **Tono:** Serio, curtido y con peso narrativo (ropa con desgaste sutil, cuero trabajado, metales martillados, nunca caricaturesco ni plástico).
- **Iluminación de referencia:** Fondo gris oscuro neutro de estudio (`dark-grey studio background`), iluminación limpia con rim light sutil y emisivos controlados en runas/magia.

---

## 2. Reglas Culturales de Diseño
- **Kan (Sur — Maya Policromado):**
  - **Colores:** Rojo cinabrio, Azul Maya (turquesa vibrante), verde jade, oro envejecido, obsidiana negra, plumas de quetzal.
  - **Motivos:** Grecas escalonadas (*xicalcoliuhqui*), placas doradas con incrustación de jade, yelmos/máscaras de jaguar o serpiente emplumada, orejeras circulares de jade (*earspools*), *macuahuitl* y escudos solares policromados.
- **Vrir (Norte — Nórdico / Vikingo):**
  - **Colores:** Lana índigo, verde bosque, rojo granza/óxido, crema crudo (*vafgrar*), madera oscura alquitranada, hierro/acero, bronce y runas azul hielo emisivas.
  - **Motivos:** Pieles gruesas en hombros, capas sujetas con broches anulares de bronce, vendas de pierna (*vafgrar*), yelmos *Gjermundbu* / nasales con cota de malla, nudos entrelazados estilo *Urnes*, hachas barbudas y escudos de tablones con umbo de hierro.
- **Mestizo / Itzáel (Fusión Simbiótica):**
  - Combina cortes y funcionalidad nórdica (abrigo índigo, manto de lobo, vendas *vafgrar*, runas) con ornamentación y materiales mayas (grecas en rojo cinabrio/turquesa, broche vikingo con centro de jade, trenza lateral con cuenta de jade, espada de acero + obsidiana + runas).

---

## 3. Estándar de Hojas de Concepto (Turnaround Sheets)
Todo personaje nuevo debe diseñarse **primero en 2D** antes de pasar a 3D:
1. **Formato obligatorio:** 3 vistas en una misma imagen horizontal sobre fondo gris oscuro neutro:
   - **Izquierda:** Vista frontal neutra (pose A limpia para modelado/3D).
   - **Centro:** Vista 3/4 de acción sosteniendo su arma característica.
   - **Derecha:** Vista de espalda limpia (mostrando capa, correas y detalles traseros).
2. **Carpeta del proyecto:** Guardar siempre la versión aprobada en `C:\Programacion\Juego\_art\concepts\<nombre>_concept_A_stylized.jpg`.
3. **Referencia maestra:** [itzael_concept_A_stylized.jpg](file:///C:/Programacion/Juego/_art/concepts/itzael_concept_A_stylized.jpg).

---

## 4. Pipeline Concept Art 2D → Modelo 3D en Godot 4
1. Aprobar la hoja de concepto 2D (`_art/concepts/`).
2. Generar o modelar la malla 3D fiel al turnaround (Image-to-3D o escultura/modelado en Blender usando la hoja como plano de referencia).
3. Optimizar para móvil (8k–15k tris personaje principal, 4k–8k NPCs/enemigos, texturas PBR 512/1024).
4. Aplicar el `Armature` estándar (`Hips`, `Spine`, `Chest`, `Neck`, `Head`, `UpperLeg/LowerLeg/Foot.L/R`, `UpperArm/LowerArm/Hand.L/R`) con pesos suaves en rodillas/codos y clips NLA (`Idle`, `Walk`, `Run`, `Jump`, combate).
5. Exportar `.glb` a `_art/models/` y verificar en Godot 4.
