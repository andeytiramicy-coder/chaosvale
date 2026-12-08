# ⚔️ Chaosvale — 2D Action-RPG & RTS песочница (Godot 4)

2D Action-RPG и стратегия в реальном времени на движке **Godot 4** (GDScript со строгой типизацией) с процедурным пиксель-артом, генерацией чанков мира, строительством базы и лагерей, кузницей, торговлей и масштабной симуляцией живого мира.

---

## ✨ Основные возможности

- **Экшен-боёвка и прогрессия героя (`2d/hero.gd`, `2d/melee_swing_2d.gd`, `2d/combat_2d_db.gd`)**:
  - Динамические сражения в реальном времени с ближним боем, визуальными эффектами ударов (`2d/combat_fx_2d.gd`), прокачкой характеристик (`2d/hero_stats.gd`) и поддержкой виртуального джойстика (`2d/joystick.gd`).
- **Строительство базы, лагерей и интерьеров (`2d/base_manager.gd`, `2d/camp_manager.gd`, `2d/interior_room.gd`)**:
  - Размещение построек (`2d/build_placement.gd`), запекание зданий (`2d/building_baker.gd`), внутренние помещения и управление ресурсами/добычей (`2d/harvest_effects.gd`, `2d/loot_manager.gd`).
- **Живой мир и симуляция (`2d/chunk.gd`, `2d/fate_simulator.gd`, `2d/enemy_manager.gd`)**:
  - Процедурная генерация чанков мира, симуляция событий и судеб NPC, торговцы (`2d/merchant_npc.gd`), кузница (`2d/forge_dialog.gd`) и система диалогов (`2d/dialogue_box.gd`).
- **Процедурная графика и интерфейс (`2d/model_painter.gd`, `2d/minimap_ui.gd`, `2d/hud_theme.gd`)**:
  - Программная отрисовка спрайтов персонажей, врагов и объектов, миникарта и кастомный RPG/RTS HUD.

---

## 🏗 Структура проекта

```text
chaosvale/
└── 2d/
    ├── hero.gd / hero_motor.gd / hero_stats.gd   # Персонаж, движение и характеристики
    ├── melee_swing_2d.gd / combat_fx_2d.gd       # Ближний бой и боевые эффекты
    ├── enemy_manager.gd / enemy_visuals.gd       # Управление и визуализация противников
    ├── chunk.gd / fate_simulator.gd              # Процедурные чанки и симуляция мира
    ├── base_manager.gd / camp_manager.gd         # Управление базой и лагерями
    ├── build_placement.gd / building_baker.gd    # Строительство и генерация зданий
    ├── interior_room.gd / building_interior_ui.gd # Интерьеры помещений
    ├── merchant_npc.gd / forge_dialog.gd         # Торговля, кузница и диалоги
    ├── loot_manager.gd / harvest_effects.gd      # Лут и сбор ресурсов
    ├── minimap_ui.gd / hud_theme.gd              # Миникарта и интерфейс
    └── model_painter.gd / object_visuals.gd      # Процедурная генерация спрайтов
```

---

## 🚀 Запуск проекта

1. Установите **Godot Engine 4.3+**.
2. Откройте Godot Project Manager, нажмите **Import** и выберите файл `project.godot` из папки проекта.
3. Нажмите **F5** для запуска игры.
