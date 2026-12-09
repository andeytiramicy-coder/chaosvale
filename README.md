# 🌍 Chaosvale — 2D Action-RPG & RTS песочница с симуляцией 100 000 NPC (Godot 4)

2D Action-RPG и стратегия в реальном времени на движке **Godot 4** (GDScript со строгой типизацией) с процедурным пиксель-артом, генерацией чанков мира, строительством базы, кузницей и масштабной **симуляцией судеб 100 000 персонажей** (`world_population.gd` + `fate_simulator.gd`).

---

## ✨ Основные возможности

- **Симуляция 100 000 NPC в реальном времени (`2d/fate_simulator.gd`, `2d/world_population.gd`)**:
  - Data-Oriented хранение параметров 100 000 жителей континента (`hunger`, `mood`, `gold`, `disease`, `rank`, `continent`, `species`, битовые флаги `FLAG_ALIVE`, `FLAG_OUTLAW`, `FLAG_LEGEND`, `FLAG_MUTANT` и шкалы доверия к людям, оркам, демонам и зверям).
  - Каждый игровой час симулируются тысячи активных судеб: голод, болезни, миграция между 4 континентами, грабежи и переход в изгои, редкие срывы («1%») и легендарные повороты судьбы с шансом **0.1% («1 из 1000»)** — находка древних кладов или перерождение в Демона Разлома.
  - Автоматическая генерация персональной хроники событий (`pop.add_event`) для каждого NPC.
- **Процедурная генерация мира и чанков (`2d/chunk.gd`)**:
  - Динамическая подгрузка биомов, ресурсов и локаций вокруг игрока с миникартой (`2d/minimap_ui.gd`).
- **Экшен-боёвка и прогрессия героя (`2d/hero.gd`, `2d/melee_swing_2d.gd`, `2d/combat_2d_db.gd`)**:
  - Сражения в реальном времени с ближним боем, боевыми эффектами (`2d/combat_fx_2d.gd`), прокачкой характеристик (`2d/hero_stats.gd`) и поддержкой виртуального джойстика (`2d/joystick.gd`).
- **Строительство базы, лагерей и интерьеров (`2d/base_manager.gd`, `2d/camp_manager.gd`, `2d/interior_room.gd`)**:
  - Возведение построек (`2d/build_placement.gd`, `2d/building_baker.gd`), внутренние помещения, торговля (`2d/merchant_npc.gd`), кузница (`2d/forge_dialog.gd`) и добыча ресурсов (`2d/harvest_effects.gd`, `2d/loot_manager.gd`).
- **Процедурный пиксель-арт (`2d/model_painter.gd`, `2d/object_visuals.gd`)**:
  - Программная отрисовка персонажей, врагов, зданий и предметов без внешних ассетов.

---

## 🏗 Структура проекта

```text
chaosvale/
├── project.godot                                   # Конфигурация проекта Godot 4
└── 2d/
    ├── fate_simulator.gd / world_population.gd     # Симуляция 100k NPC, болезни, миграция и события судеб
    ├── chunk.gd                                    # Процедурная генерация чанков мира
    ├── hero.gd / hero_motor.gd / hero_stats.gd     # Контроллер героя, движение и характеристики
    ├── melee_swing_2d.gd / combat_fx_2d.gd         # Ближний бой и визуальные эффекты атак
    ├── enemy_manager.gd / enemy_visuals.gd         # Спавн, ИИ и отрисовка противников
    ├── base_manager.gd / camp_manager.gd           # Управление базой, лагерями и поселенцами
    ├── build_placement.gd / building_baker.gd      # Строительство и запекание зданий
    ├── interior_room.gd / building_interior_ui.gd  # Интерьеры зданий
    ├── merchant_npc.gd / forge_dialog.gd           # Торговля, кузница и диалоги
    ├── loot_manager.gd / harvest_effects.gd        # Добыча ресурсов и выпадение предметов
    ├── minimap_ui.gd / hud_theme.gd                # Миникарта и интерфейс RPG/RTS
    └── model_painter.gd / object_visuals.gd        # Процедурный генератор спрайтов
```

---

## 🚀 Запуск проекта

1. Установите **Godot Engine 4.3+**.
2. Откройте Godot Project Manager, нажмите **Import** и выберите файл `project.godot` из корня репозитория.
3. Нажмите **F5** для запуска игры.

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
