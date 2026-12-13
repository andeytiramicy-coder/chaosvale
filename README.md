# 🏰 Chaosvale — 2D Action-RPG и стратегия в реальном времени на Godot 4

![Godot 4](https://shields.io)
![GDScript](https://shields.io)
![RTS & RPG](https://shields.io)

2D Action-RPG и стратегия в реальном времени на движке **Godot 4** (GDScript со строгой типизацией) с процедурной генерацией пиксель-арта и чанков бесконечного мира, строительством поселения, кузницей, торговлей и динамическими сражениями.

---

### ✨ Ключевые возможности

* **🎨 Процедурный пиксель-арт и чанки мира (`chunk.gd` + `building_baker.gd` + `base_visuals.gd`):**
  * Генерация тайлов, зданий, окружения и анимаций персонажей кодом без внешних платных ассетов.
  * Бесшовная подгрузка чанков мира и симуляция событий (`fate_simulator.gd`).
* **🏗 Строительство базы, кузница и интерьеры (`base_manager.gd` + `forge_dialog.gd` + `interior_room.gd`):**
  * Размещение построек (`build_placement.gd`), вход внутрь зданий, крафт и улучшение снаряжения в кузнице.
* **⚔️ Боевая система и управление героем (`hero.gd` + `melee_swing_2d.gd` + `enemy_manager.gd`):**
  * Ближний и дальний бой, система лута (`loot_manager.gd`), диалоги с торговцами (`merchant_npc.gd` + `dialogue_box.gd`) и волновые атаки врагов.

---

### ⚡ Запуск проекта

1. **Клонируйте репозиторий:**
   git clone https://github.com

2. **Откройте в Godot 4:**
   Запустите **Godot 4.2+**, нажмите **Import**, выберите `project.godot` из папки `chaosvale` и нажмите **F5**.

---

### 👤 Автор

* **Разработчик:** Иван ([https://github.com](https://github.com))
* **Telegram для связи:** [@aoriastra](https://t.me)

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
└── world_3d.tscn
```
