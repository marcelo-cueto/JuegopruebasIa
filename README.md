# Las Dos Lunas

Action RPG mobile-first desarrollado en Godot 4.

## Requisitos

- Godot 4.3+

## Estructura

```
_project/          Config del proyecto
_core/             Autoloads, enums, constantes, utils
_data/             Recursos .tres (stats, skills, enemigos, quests)
_art/              Assets visuales (modelos, texturas, animaciones)
_audio/            Musica, SFX, ambiente, voces
_ui/               HUD, themes, widgets, pantallas
_world/            Zonas, dungeons, hubs, prefabs compartidos
_characters/       Itzael, Veit, NPCs, enemigos
_combat/           Sistema de combate (FSM, habilidades, hitbox)
_scenes/           Escenas raiz (boot, menu, loading, test)
```

## Controles (prototipo PC)

| Accion | Tecla |
|--------|-------|
| Mover | WASD |
| Correr | Shift (mantener) |
| Saltar | Space |
| Esquivar (dash) | Shift izquierdo |
| Ataque ligero | Click izquierdo |
| Ataque pesado | Q (mantener para cargar) |
| Hechizo 1 (Kan) | E |
| Hechizo 2 (Vvir) | R |
| Bloquear | Click derecho (mantener) |

## Arranque rapido

1. Abrir el proyecto en Godot 4
2. Ejecutar `_scenes/boot.tscn` (escena principal)
3. La zona de prueba carga automaticamente
