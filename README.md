# Chaosvale — 3D Sandbox Action-RPG & RTS

![Stack](https://shields.ioGodot-4.3+-478CBF?logo=godotengine&logoColor=white) ![Type](https://shields.ioModules-67_Scripts-D97706) ![Build](https://shields.iobuild-passing-brightgreen)

Hybrid 3D sandbox combining third-person hero combat with real-time strategy (RTS) squad command and base economy in Godot 4.

## Key Features

- **Dual-Mode Gameplay** — seamless transition between third-person action combat and top-down RTS command.
- **Autonomous AI Factions** — resource gathering, base building, and tactical squad coordination.
- **Modular Architecture** — 67 decoupled GDScript systems connected via event signals.

## System Architecture

| Module | Responsibility |
| :--- | :--- |
| `main.tscn` | 3D sandbox world and faction simulation root |
| `rts/` | Squad selection, tactical camera, and command queue |
| `combat/` | Hero melee/ranged combat and projectile physics |
| `economy/` | Resource nodes, structures, and AI economy |

## Quick Start

```bash
git clone https://github.comchaosvale.git
cd chaosvale
Open project.godot in Godot 4.3+ and press F5
```
