# ⚔️ Chaosvale

[![Godot Engine](https://shields.io)](https://godotengine.org)
[![Language](https://shields.io)](https://godotengine.org)
[![Genre](https://shields.io)](https://github.com)
[![License](https://shields.io)](LICENSE)

[🇷🇺 Русская версия (README.ru.md)](README.ru.md)

**Chaosvale** is a 2D top-down Action-RPG blended with real-time base building and strategy (RTS) elements, built on **Godot 4** using strictly typed **GDScript**.

---

## 🎮 Core Mechanics & Features

### ⚔️ Action-RPG Combat & Progression
- **Dynamic Combat System:** Responsive melee swings (`melee_swing_2d.gd`), action cooldowns (`action_system.gd`), and visual combat feedback (`combat_fx_2d.gd`).
- **Hero Customization & Stats:** Modular character setup (`hero_setup.gd`), attribute progression (`hero_stats.gd`), and decoupled rendering (`hero_visuals.gd`).
- **Fate Simulator & Loot:** Risk/reward encounters (`fate_simulator.gd`), enemy camp raids (`camp_manager.gd`), and dynamic loot drops (`loot_manager.gd`).

### 🏰 Base Building & RTS Management
- **Grid & Freeform Placement:** Interactive building placement system (`build_placement.gd`) with dynamic icon generation (`build_icon.gd`).
- **Building Baking & Interiors:** Optimized structure rendering (`building_baker.gd`) with enterable interior rooms (`interior_room.gd`, `building_interior_ui.gd`).
- **Crafting, Forge & Economy:** Item crafting via the Forge dialog (`forge_dialog.gd`), resource harvesting with particle effects (`harvest_effects.gd`), and trading with NPC merchants (`merchant_npc.gd`).

### 🌍 Procedural World & Architecture
- **Chunk-Based World Streaming:** Seamless exploration powered by a procedural chunk system (`chunk.gd`).
- **Data-Driven Databases:** Centralized definitions for entities, combat parameters, and structures (`entity_db.gd`, `combat_2d_db.gd`, `base_db.gd`).
- **Strict Typing & Modularity:** Clean separation between logic (`*_manager.gd`, `hero_motor.gd`) and presentation (`*_visuals.gd`, `hud_theme.gd`).

---

## 🕹️ Controls

| Action | Input (PC / Mobile) |
| :--- | :--- |
| **Move Hero** | `W A S D` / `Arrow Keys` / Virtual Joystick (`joystick.gd`) |
| **Attack / Combat Actions** | `Left Click` / On-screen Fight Controls (`fight_controls.gd`) |
| **Interact / Talk / Enter** | `E` / Context Interaction (`dialogue_box.gd`) |
| **Build & Place Structures** | Build Menu (`build_placement.gd`) + `Left Click` / `Right Click` to cancel |
| **Camera Zoom & Pan** | `Mouse Wheel` / Smooth Camera Controller (`camera_controller.gd`) |

---

## 📂 Project Structure

```text
2d/
├── hero.gd, hero_motor.gd, hero_stats.gd   # Player controller, physics & RPG attributes
├── action_system.gd, melee_swing_2d.gd     # Combat mechanics & hit detection
├── base_manager.gd, build_placement.gd     # Base building & RTS structure management
├── chunk.gd                                # Procedural world chunk generation
├── enemy_manager.gd, camp_manager.gd       # AI enemies, patrols & camp encounters
├── forge_dialog.gd, merchant_npc.gd        # Crafting & trading interfaces
└── entity_db.gd, base_db.gd, combat_2d_db.gd # Static data & game balance databases
```

---

## 🚀 Getting Started

1. **Prerequisites:** Download and install **Godot Engine 4.x** (Standard version, GDScript).
2. **Clone the repository:**
   ```bash
   git clone https://github.com
   ```
3. **Open in Godot:**
   - Launch Godot Project Manager.
   - Click **Import** and select the `project.godot` file inside the `chaosvale` folder.
4. **Run:** Press `F5` (or click the **Play** button) to launch the game.

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for more information.

## 📂 Архитектура проекта

```text
chaosvale/
├── 2d/
│   ├── action_system.gd
│   ├── base_db.gd
│   ├── base_manager.gd
│   ├── base_visuals.gd
│   ├── build_icon.gd
│   ├── build_placement.gd
│   ├── building_baker.gd
│   ├── building_interior_ui.gd
│   ├── camera_controller.gd
│   ├── camp_manager.gd
│   ├── camp_visuals.gd
│   ├── chunk.gd
│   ├── combat_2d_db.gd
│   ├── combat_fx_2d.gd
│   ├── dialogue_bo.gd
│   ├── dialogue_box.gd
│   ├── enemy_manager.gd
│   ├── enemy_visuals.gd
│   ├── entity_db.gd
│   ├── fate_simulator.gd
│   ├── fight_controls.gd
│   ├── forge_dialog.gd
│   ├── harvest_effects.gd
│   ├── hero.gd
│   ├── hero_motor.gd
│   ├── hero_setup.gd
│   ├── hero_stats.gd
│   ├── hero_visuals.gd
│   ├── hud_theme.gd
│   ├── icon.svg
│   ├── icon.svg.import
│   ├── inspector_layout.gd
│   ├── interior_room.gd
│   ├── joystick.gd
│   ├── loot_manager.gd
│   ├── make_icon.py
│   ├── melee_swing_2d.gd
│   ├── merchant_npc.gd
│   ├── minimap_ui.gd
│   ├── model_painter.gd
│   ├── native_contractor_ui.gd
│   ├── object_visuals.gd
│   ├── portrait_renderer.gd
│   ├── selection_ring.gd
│   ├── shipwreck_intro.gd
│   ├── shop_dialog.gd
│   ├── sprite_baker.gd
│   ├── start_camp.gd
│   ├── stats_dialog.gd
│   ├── structure_db.gd
│   ├── structure_dialog.gd
│   ├── structure_manager.gd
│   ├── structure_spawner.gd
│   ├── structure_visuals.gd
│   ├── structures.gd
│   ├── terrain_generator.gd
│   ├── time_system.gd
│   ├── ui_manager.gd
│   ├── unit_info_helper.gd
│   ├── unit_inspector_ui.gd
│   ├── unit_manager.gd
│   ├── unit_picker.gd
│   ├── village_builder_intro.gd
│   ├── wildlife_manager.gd
│   ├── worker_brain.gd
│   ├── worker_build_ai.gd
│   ├── world.gd
│   ├── world.tscn
│   ├── world_harvest.gd
│   ├── world_population.gd
│   └── worldview_engine.gd
├── docs/
│   ├── index.apple-touch-icon.png
│   ├── index.apple-touch-icon.png.import
│   ├── index.audio.position.worklet.js
│   ├── index.audio.worklet.js
│   ├── index.html
│   ├── index.icon.png
│   ├── index.icon.png.import
│   ├── index.js
│   ├── index.pck
│   ├── index.png
│   ├── index.png.import
│   └── index.wasm
├── card_pc.html
├── export_presets.cfg
├── icon.png
├── icon.png.import
├── project.godot
├── README.md
├── README.ru.md
└── world_3d.tscn
```
