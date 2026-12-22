# 03 · Mecánicas

> **Estado:** Borrador v0.1  
> **Documentos previos:** `01-concepto.md`, `02-mundo.md`  
> **Próximo:** arquitectura técnica en Godot 4 (doc 04)

---

## 0. Cómo leer este documento

Acá se define **todo lo que el jugador puede hacer y cómo lo siente**. Si una mecánica no se nombra acá, no existe en el juego. Si existe, está explicada con su peso, su costo y su feedback.

**Tres principios rectores de toda mecánica** (derivados de los pilares del doc 01):
1. **Sutileza narrativa**: nada se explica de más. El jugador deduce.
2. **Decisión con costo**: cada acción tiene un trade-off real.
3. **Feedback mobile-first**: legible en una pantalla de 6 pulgadas con una mano.

---

## 1. Bucle de gameplay (gameplay loop)

```
┌─────────────────────────────────────────────────────┐
│  EXPLORAR    descubrir zonas, NPCs, lore, secretos  │
│      ↓                                             │
│  COMBATIR    resolver enemigos y obstáculos        │
│      ↓                                             │
│  PROGRESAR   loot, XP, decisiones, nuevas skills  │
│      ↓                                             │
│  DESCANSAR   en hub, guardar, dialogar, equipar    │
│      ↓                                             │
│  EXPLORAR    (ahora con nuevas herramientas)       │
└─────────────────────────────────────────────────────┘
```

**Duración objetivo de cada ciclo:** 15-30 minutos. Pensado para 1-2 sesiones diarias.

---

## 2. Movimiento y cámara

### 2.1 Cámara
- **3D tercera persona**, sobre el hombro derecho de Itzáel (estilo Genshin / Diablo Immortal).
- **En móvil:** el dedo izquierdo mueve (stick digital invisible que aparece donde se toca). El dedo derecho rota la cámara (arrastrando en el lado derecho de la pantalla).
- **En PC (post-lanzamiento):** WASD + mouse.

### 2.2 Movimiento
- **Caminar / correr:** botón de correr (stick analógico con umbral). No hay stamina, correr es gratis.
- **Esquiva:** swipe rápido en cualquier dirección (gesto) o botón dedicado. Tiene **i-frames** (0.3s) y **cooldown de 0.8s**. Cancelable en ataque.
- **Salto:** botón dedicado. Sirve para explorar y esquivar ataques bajos.

### 2.3 Interacción con el mundo
- **Toque en objeto resaltado** = interactuar.
- **Puntos de escalada** highlighted en azul. Toque + swipe = trepar.
- **No hay botón "atacar todo"**. Cada acción es deliberada.

---

## 3. Sistema de combate

### 3.1 Controles básicos
- **Ataque ligero (AL):** toque rápido en el botón espada. Combo de 3 golpes. Mobile-friendly.
- **Ataque fuerte (AF):** toque largo en el botón espada. Más lento, más daño, stun garantizado en enemigos normales.
- **Hechizo 1 (H1) y Hechizo 2 (H2):** dos botones asignables. Ver §3.4.
- **Esquiva:** swipe o botón. Es el botón más importante del juego.
- **Bloqueo:** mantener pulsado el botón escudo. Reduce daño 60%, pero deja inmóvil. No es un parry perfecto, solo mitigación.
- **Objeto rápido:** un slot de consumible (poción, etc).

### 2.4 Target lock
- **Tap largo en enemigo** = target lock. Cámara gira alrededor del enemigo.
- **Doble tap en zona vacía** = suelta el lock.
- En lock, los ataques van dirigidos. Sin lock, se orientan según el movimiento del stick.

### 3.2 Stats del personaje

| Stat | Qué hace | Cómo se sube |
|------|----------|--------------|
| **Vida (HP)** | Salud. Si llega a 0, muerto. | Nivel, equipo |
| **Sangre/Alma (SA)** | Recurso principal para magia de Kan. Regenera lento fuera de combate. | Nivel, equipo |
| **Voluntad (VOL)** | Recurso principal para magia de Vvir. Regenera en combate al bloquear. | Nivel, equipo |
| **Postura (POS)** | Barra que se llena al castear. Cuando llega al 100%, **trance**: 4s sin poder castear, vulnerable. | No se sube, es solo gestión |
| **Fuerza (F)** | Daño físico (AL, AF) | Nivel, equipo |
| **Destreza (D)** | Velocidad de ataque, crit, esquiva | Nivel, equipo |
| **Magia (M)** | Poder de hechizos | Nivel, equipo |

### 3.3 Daño y fórmulas
- **HP enemigo** escala por nivel y zona.
- **Daño de AL:** `F * 1.0 + arma_daño`
- **Daño de AF:** `F * 2.0 + arma_daño * 1.3`
- **Daño de hechizo:** `M * coeficiente_hechizo + bonificadores`
- **Crit:** `D * 0.5%` (probabilidad de crit)
- **Defensa enemiga:** reduce daño físico un %, capped al 75%.

### 3.4 El sistema de magias (las DOS caras de la moneda)

> **Esto es el corazón del juego.** Itzáel puede usar ambas magias. Cada una tiene sus recursos, sus reglas y sus trade-offs.

#### 🔴 Magia de Kan (Luna de la Sangre)
- **Recurso:** SA (Sangre/Alma)
- **Costo:** cada hechizo gasta SA
- **Regeneración:** 2 SA/seg fuera de combate, 0.5 SA/seg en combate
- **Filosofía:** ritual, preparación, **precio**. Es magia de "yo pago para que pase".
- **Tag gameplay:** medianos a largos tiempos de casteo, área de efecto, daño en el tiempo, control de masas.
- **Hechizos iniciales de Kan:**

| Nombre | Tipo | SA | CD | Efecto |
|--------|------|-----|-----|--------|
| **Flecha de K'áak'** | Daño | 15 | 4s | Disparo de fuego rápido, daño bajo |
| **Marca de B'alam** | DoT | 25 | 12s | Marca al enemigo, daño en 6s, reduce su defensa 20% |
| **Escudo de Yuum** | Buff | 20 | 20s | +50% defensa por 8s |
| **Muro de Kan** | Control | 35 | 25s | Línea de sangre que bloquea paso y hace daño al cruzar |
| **Llamarada de K'inich** | Ultimate | 80 | 90s | Daño masivo en área frontal |

#### 🔵 Magia de Vvir (Luna del Hielo)
- **Recurso:** VOL (Voluntad)
- **Costo:** cada runa consume VOL al **grabar**, no al lanzar
- **Regeneración:** 5 VOL/seg al bloquear, 1 VOL/seg pasivo
- **Filosofía:** voluntad, grabado, **disciplina**. Es magia de "yo decido que pase, ahora".
- **Tag gameplay:** casteo instantáneo, corto alcance, daño directo, movilidad, buffs/debuffs.
- **Hechizos iniciales de Vvir:**

| Nombre | Tipo | VOL | CD | Efecto |
|--------|------|------|-----|--------|
| **Runa de Escarcha** | Daño | 8 | 2s | Disparo de hielo rápido, daño medio |
| **Runa de Hielo** | Control | 15 | 15s | Cono que congela enemigos 2s |
| **Runa de Velocidad** | Buff | 12 | 20s | +30% velocidad de ataque y esquiva por 10s |
| **Runa de Muro** | Defensa | 18 | 18s | Barrera de hielo que absorbe daño (300 HP) |
| **Lluvia de Aldrungr** | Ultimate | 60 | 90s | Runa en el aire que cae, daño en área |

### 3.5 La rotación: cómo se usan las dos magias

**El sistema de las 3 capas combinadas:**

1. **Cool-downs (CD):** cada hechizo tiene su CD propio, independiente del recurso. Imposible spamear.
2. **Recursos (SA y VOL):** dos barras separadas. SA para Kan, VOL para Vvir. Si se acaban, no podés castear ese linaje.
3. **Postura (POS):** una sola barra compartida. **Cada hechizo casteado sube postura** (entre 5% y 25% según el poder del hechizo). Llega al 100% = trance de 4s.

**El "sweet spot" del combate:**
- Lanzar hechizo de Kan fuerte (sube mucha postura) → recargar postura con hechizos baratos de Vvir o ataques físicos.
- Los hechizos básicos (Flecha de K'áak' / Runa de Escarcha) suben 5% de postura y cuestan poco recurso.
- Los hechizos suben postura y bajan el recurso del linaje correspondiente.
- **Si SA llega a 0**, no podés castear Kan. **Si VOL llega a 0**, no podés castear Vvir.

**El dilema mecánico y narrativo del mestizaje:**
- Si usás mucho la magia de Kan, **la afinidad con Vvir baja**: las runas cuestan 20% más de VOL y los CDs suben 1s.
- Si usás mucho la magia de Vvir, **la afinidad con Kan baja**: la SA regenera más lento y los DoTs hacen menos daño.
- La afinidad **se equilibra sola** si mantenés un balance 50/50.
- Esto refleja en mecánica que **el mestizaje no es un power-up, es un equilibrio constante**.

### 3.6 Enemigos y patrones
- **Enemigos normales:** 1-2 patrones de ataque, poca vida. Spawnean en grupos de 3-6.
- **Enemigos élite:** 4-5 patrones, vida media, drop mejor loot. Spawnean solos o de a 2.
- **Mini-jefes:** los de la fauna legendaria del doc 02. Patrones complejos, mecánicas únicas, 5-10 min de pelea.
- **Jefes de historia:** únicos, narrativa integrada, multi-fase. 15-25 min.

### 3.7 Dificultad
- **3 niveles:** Normal, Difícil, Desafiador.
- En Difícil: enemigos hacen +30% daño, tienen +20% vida, pero drop +20% mejor loot.
- En Desafiador: one-shot por la mayoría de ataques, patrones muy agresivos, drop garantizado raro+.
- **No hay modo fácil.** Normal ya es accesible. Si querés más reto, está.

---

## 4. Progresión del personaje

### 4.1 Nivel y experiencia
- **Nivel 1 → 50** (cap para endgame).
- **XP por:** matar enemigos, completar quests, descubrir zonas, leer documentos importantes.
- **Stats base por nivel:** +5 HP, +1 a un stat a elegir (el jugador).

### 4.2 Árbol de habilidades

**3 ramas, una por identidad:**

#### Rama 1 — Sangre de Kan (roja, brutal, ritual)
- Mejora daño y efectos de los hechizos de Kan.
- Pasivas: "+20% daño de DoT", "SA regenera 0.5/s más en combate", "Muro de Kan dura 2s más".
- Costo: 1 punto por nodo, ~25 nodos.

#### Rama 2 — Voluntad de Vvir (azul, táctica, escarcha)
- Mejora daño y efectos de los hechizos de Vvir.
- Pasivas: "+15% crit con runas", "VOL regenera 1/s al moverse", "Runa de Hielo congela 1s más".
- Costo: 1 punto por nodo, ~25 nodos.

#### Rama 3 — El Mestizo (dorado, sutil, equilibrio)
- **Esta rama es la mecánica del mestizaje.** No potencia una magia sobre la otra, potencia el **equilibrio entre ambas**.
- Pasivas clave:
  - "Equilibrio": si SA y VOL están ambas >50%, +10% daño a todos los hechizos.
  - "Puente": castear Kan reduce 1s el CD del próximo hechizo de Vvir, y viceversa.
  - "Lo Anterior": al activar, los hechizos cuestan SA Y VOL en partes iguales, pero su efecto escala 50% más. Costo: 30 de ambos. CD 60s. Habilidad signature de Itzáel.
- Costo: 1 punto por nodo, ~20 nodos.

**Distribución de puntos:** ~3 puntos de nivel por nivel. La rama Mestizo requiere 5 puntos en cada una de las otras para empezar a desbloquearse. **No podés ser full Kan o full Vvir y dominar.** El juego te empuja al equilibrio.

### 4.3 Equipo
- **6 slots:** arma, armadura, casco, guantes, accesorio 1, accesorio 2.
- **Tier del loot:** común, poco común, raro, épico, legendario.
- **Loot random** con affixes: un item raro puede tener +15% daño de Kan y +10% crit. La búsqueda del build óptimo es parte del endgame.

### 4.4 Pociones y consumibles
- **Pociones de vida:** restauran 30%/50%/100% según tier. 1-3 slots en inventario.
- **Elixires de SA / VOL:** restauran el recurso correspondiente. 1-2 slots cada uno.
- **Comida:** buff pasivo de 30 min (ej: +10% XP, +5% drop). 1 slot.
- **Componentes de crafteo:** materiales para mejorar equipo. Apilables.

---

## 5. Inventario y loot

### 5.1 Inventario base
- **40 slots** para items. Se expande a 60 con una mejora de la historia.
- **Banco / baúl** en cada hub para guardar items.
- **Comparar equipo** con un toque largo.

### 5.2 Sistema de loot
- **Drop por enemigo:** común 60%, poco común 30%, raro 8%, épico 1.5%, legendario 0.5%.
- **Drop por jefe:** garantizado raro+, 30% épico, 5% legendario.
- **Loot table** por zona: en zonas de Kan dropea más equipo con stats de Kan, en Vvir al revés. En la Franja Prohibida, mixto (más interesante).
- **Endomgame:** "dungeons" con loot específico para build.

### 5.3 Crafteo y mejora
- **No hay crafteo libre.** Cada NPC herrero/mejorador tiene recetas fijas, y mejorables.
- **Mejorar equipo:** gastás materiales + monedas para subir el tier del item. +1, +2, +3 con stats incrementales.
- **Encantar:** una vez por item, le agregás un affix adicional. Materiales raros.

---

## 6. NPCs, quests y diálogos

### 6.1 Estructura de quests
- **Quest principal:** ~30 quests, línea narrativa. 20-25 horas.
- **Quests secundarios:** ~80 quests, con consecuencias. 15-20 horas adicionales.
- **Quests de facción:** específicas de Kan o Vvir, alineadas a una postura ideológica. 5-10 horas.
- **Quests diarios (endgame):** 3 quests diarias simples, dan recompensas menores.

### 6.2 Diálogos
- **Sistema de rueda de opciones** (4 opciones típicas: empático, directo, evasivo, propio del mestizaje).
- **Sin voz completa.** Solo exclamaciones y susurros. Diálogos en texto + caras animadas.
- **Reputación:** con cada facción. Ganas o pierdes según decisiones. Afecta qué quests tenés disponibles y el ending.
- **Relaciones personales:** con el acompañante NPC, 2-3 aliados clave, y 1 antagonista con quien tenés vínculo. **No hay romances forzados**, pero las relaciones se profundizan orgánicamente.

### 6.3 El acompañante NPC — **Veit**

> **Definido:** Veit, runemaster desertor de Vvir.

**Ficha:**
- **Cultura:** Vvir. Runemaster de alto rango, desertor.
- **Edad:** 45 años (aparenta más). Cabello blanco cortado, ojos grises, cicatrices rúnicas en los brazos.
- **Apariencia:** mezcla de ropa kan y vírica, runas grabadas en los nudillos, una daga curva al cinto.
- **Personalidad:** amargado, intenso, muy inteligente, humor negro, **roto por dentro** desde que vio ejecutar a la madre de Itzáel.

**Historia con Itzáel (padre adoptivo):**
- Veit se enamoró de una mujer kan (la madre de Itzáel), una sacerdotisa.
- Itzáel es el primer mestizo nacido de esa unión, un evento único.
- La madre fue exiliada de Kan, Veit fue ejecutado **en efigie** por Vvir (sobrevivió porque la ejecución fue simbólica, una marca a fuego de la runa "traidor" en la mejilla que lleva oculta con el pelo).
- La madre cruzó la muralla embarazada y dio a luz a Itzáel en la Franja Prohibida.
- Veit las encontró 3 años después. Crió a Itzáel en la Franja hasta que la madre murió (enfermedad, no violencia) cuando Itzáel tenía 12.
- Desde entonces, Veit y un Itzáel adolescente vivieron en la Franja, hasta que Veit le dijo "ya está, tenés que ir a Kan a buscar tu lugar" y desapareció. **Itzáel creció 6 años solo, odiando a Veit por abandonarlo.**

**Por qué se reúne con Itzáel al inicio del juego:**
- Veit descubrió parte del engaño a los dioses (las profecías falsas).
- Necesita a Itzáel porque **solo un mestizo puede usar las dos magias para verificar las profecías en ambas direcciones**.
- Pero también lo quiere. A su manera rota.
- **La relación Itzáel-Veit es el corazón emocional del Acto 1**: Itzáel desconfía, Veit no le dice todo, hay una promesa tácita entre los dos que no se nombra.

**Rol en gameplay:**
- **En combate:** IA independiente, DPS mágico con runas de Vvir. 3 comandos del jugador: "ataca", "defiende", "usá runa fuerte". Tiene su propio árbol de habilidades (simplificado, ~10 nodos) que se va desbloqueando con la historia.
- **En exploración:** sigue a Itzáel, comenta lo que ve, da pistas contextuales, lee runas antiguas (habilidad de runemaster, abre puzzles exclusivos de runas).
- **Muerte en combate:** si baja a 0 HP, revive al final del combate con -50% HP. Si muere en un mini-jefe, hay retry sin penalidad. **No puede morir en la historia** (scripted).
- **En diálogos:** habla, opina, discrepa. Tiene humor ácido. A veces dice cosas que hieren a Itzáel, otras veces dice lo correcto en el peor momento posible. **No es un yes-man.** Es un mentor roto que quiere al protagonista pero no sabe cómo demostrarlo.

**Voz del mestizaje (la de Veit):**
- Veit ve a Itzáel como **arma y como hijo al mismo tiempo**. A veces prioriza lo uno, a veces lo otro.
- Su frase típica cuando Itzáel duda: *"Vos sos la prueba de que mintieron. Usá eso."*
- Su debilidad narrativa: **no puede decirle "te quiero"**. Lo dice con acciones (lo protege, lo busca, le da runas que él mismo grabó).

**Habilidades de Veit en combate (3 definitivas, no escala):**
| Habilidad | Efecto | CD |
|-----------|--------|-----|
| **Runa de Hielo** | Disparo de escarcha, daño medio, congela 1s. | 3s |
| **Trampa Rúnica** | Coloca una runa en el suelo que estalla al pasar enemigo. | 12s |
| **Lluvia de Aldrungr (ultimate)** | Invoca 5 runas de hielo en el aire que caen en área, daño alto + slow. | 90s |

---

## 7. Exploración y mundo

### 7.1 Estructura de zonas
- **3 zonas principales:** Kan, Vvir, Centro.
- **Cada zona:** 1 capital (hugeness), 2-3 pueblos, 5-8 zonas de exploración (selva/glaciar/pantano), 2-3 dungeons.
- **Tiempo de exploración por zona:** 6-8 horas para completar todo.

### 7.2 Mapa y viaje
- **Mapa abierto desde el inicio.** No se descubre de a poco (es mobile-friendly).
- **Fast travel** entre puntos descubiertos. Costo: monedas.
- **Waypoints:** puntos de guardado + fast travel + vendedor.

### 7.3 Secretos
- **Cofres ocultos:** 100+ en el mundo, con loot bueno y lore.
- **NPCs con lore:** 30+ personajes con diálogos largos que dan contexto histórico.
- **Documentos:** libros, grabados en muros, cartas. Muchos.
- **Misiones secundarias descubribles:** 20+ que no aparecen en el mapa, hay que encontrarlas en el mundo.

---

## 8. Guardado y progresión

### 8.1 Sistema de guardado
- **Auto-guardado:** en cada checkpoint (entrar a pueblo, terminar quest, morir y reaparecer).
- **Guardado manual:** 3 slots, en menú pausa.
- **Guardado en la nube:** sí, vinculado a cuenta de Google Play / Game Center.
- **Sin save scamming:** no podés cargar un save viejo para cambiar una decisión. **Las decisiones son permanentes en tu run.** Esto es por diseño.

### 8.2 Progresión cruzada
- Entre dispositivos, sí (con la cuenta vinculada).
- Entre plataformas, no en v1.0. Post-lanzamiento.

---

## 9. Endgame

### 9.1 New Game+ con variantes
- Al terminar la historia, se desbloquea NG+.
- **Conservás:** nivel, build (stats y skills), cosméticos desbloqueados.
- **Reiniciás:** quests, historia, NPCs, equipo (todos los items se borran, pero mantenés los cosméticos para la galería).
- **Variantes por NG+:**
  - NG+1: enemigos +30% vida y daño, drop +20%.
  - NG+2: aparecen enemigos élite nuevos en zonas que no los tenían.
  - NG+3: nuevos hechizos desbloqueables.
  - **NG+5:** "El Huevo": nuevo ending alternativo donde Itzáel descubre todo el lore oculto.

### 9.2 Endless mode
- **Mazmorras infinitas** con 5-10 niveles cada una. Oleadas de enemigos con escalado de dificultad.
- **3 biomas rotativos:** Kan, Vvir, Centro.
- **Leaderboard opcional** por temporada (1 mes cada una).
- **Recompensas:** cosméticos, materiales de crafteo, y un **currency especial** para items cosméticos exclusivos.

---

## 10. Monetización (importante para un juego móvil)

> **Decisión de diseño:** no es pay-to-win. Jamás.

- **Gratis:** historia completa, todas las zonas, todos los hechizos.
- **Pago opcional:**
  - **Battle pass** mensual (5 USD): cosméticos, materiales, XP boost leve (+10%).
  - **Cosméticos directos:** skins de arma, armadura, gestos. No afectan stats.
  - **Pase de endgame** (5 USD): acceso a endless mode con leaderboard y recompensas.
- **Lo que NO se vende:** poder. Stats, niveles, items con stats, oro, materiales de crafteo. **Todo eso es in-game.**

---

## 11. Resumen de la experiencia de juego (en una frase)

> *"Un action RPG mobile-first donde usás dos sistemas de magia complementarios, explorás un mundo con dos civilizaciones en guerra inminente, y tomás decisiones permanentes que cambian el final — todo en sesiones de 15-30 minutos, con la profundidad de un RPG de PC."*

---

## 12. Próximos pasos

- [ ] Validar este documento y dar feedback.
- [ ] Definir el **acompañante NPC** (nombre, cultura, personalidad, rol narrativo).
- [ ] Definir los **primeros 5 hechizos definitivos** (esta lista es propuesta, podemos ajustar coeficientes).
- [ ] Crear `04-arquitectura-godot.md` con la estructura del proyecto: escenas, autoloads, recursos, sistemas separados.
- [ ] Empezar a programar el **prototipo de combate** en Godot 4.
