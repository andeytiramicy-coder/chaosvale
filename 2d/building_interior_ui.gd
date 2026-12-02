extends CanvasLayer

const DB = preload("res://2d/structure_db.gd")
const ThemeHelper = preload("res://2d/hud_theme.gd")

var hero_ref: CharacterBody2D
var current_building: Dictionary = {}
var current_struct: Dictionary = {}

var panel: Panel
var title_lbl: Label
var desc_lbl: Label
var status_lbl: Label
var action_btn: Button

func setup(hero: CharacterBody2D):
	hero_ref = hero
	visible = false
	
	await get_tree().process_frame
	var s = get_viewport().get_visible_rect().size
	var pw = 400.0
	var ph = 240.0
	
	panel = Panel.new()
	panel.size = Vector2(pw, ph)
	panel.position = Vector2((s.x - pw) * 0.5, (s.y - ph) * 0.5 - 40.0)
	panel.add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	add_child(panel)
	
	title_lbl = ThemeHelper.make_lbl(panel, Vector2(18, 14), 17, Color.GOLD)
	desc_lbl = ThemeHelper.make_lbl(panel, Vector2(18, 46), 13, Color.WHITE)
	desc_lbl.size = Vector2(pw - 36, 56)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	status_lbl = ThemeHelper.make_lbl(panel, Vector2(18, 108), 12, Color.LIME_GREEN)
	status_lbl.size = Vector2(pw - 36, 28)
	
	action_btn = ThemeHelper.make_cmd_btn(panel, Vector2(18, 142), Vector2(pw - 36, 40), _on_action)
	var exit_btn = ThemeHelper.make_cmd_btn(panel, Vector2(18, 188), Vector2(pw - 36, 36), exit_building)
	exit_btn.text = "Выйти на улицу [Esc]"

func enter_building(b_instance: Dictionary, struct_data: Dictionary):
	var cfg = DB.BUILDINGS[b_instance["type"]]
	current_building = b_instance
	current_struct = struct_data
	
	title_lbl.text = "%s — %s" % [cfg["name"], struct_data["name"]]
	desc_lbl.text = cfg["desc"]
	status_lbl.text = "Вы внутри здания. На улице враги вас не достанут."
	action_btn.text = cfg["action_text"]
	action_btn.disabled = b_instance.get("looted", false)
	if action_btn.disabled:
		action_btn.text = "Уже использовано / разграблено"
		
	visible = true

func exit_building():
	visible = false
	current_building = {}

func _input(event: InputEvent):
	if visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		exit_building()
		get_viewport().set_input_as_handled()

func _on_action():
	if not hero_ref or current_building.is_empty():
		return
	var act = DB.BUILDINGS[current_building["type"]]["action_id"]
	
	match act:
		"human_tax":
			hero_ref.collect_resource("gold", 5)
			current_building["looted"] = true
			status_lbl.text = "Староста выдал вам 5 золотых на нужды отряда!"
		"human_hire":
			if hero_ref.resources["gold"] >= 4 and hero_ref.unit_mgr:
				hero_ref.collect_resource("gold", -4)
				hero_ref.unit_mgr.spawn_worker(hero_ref.global_position + Vector2(0, 35))
				status_lbl.text = "Новобранец вышел из казармы и вступил в ваш отряд!"
			else: status_lbl.text = "Не хватает золота (нужно 4 З)!"
		"human_rest":
			if hero_ref.resources["gold"] >= 1:
				hero_ref.collect_resource("gold", -1)
				hero_ref.hp = hero_ref.max_hp
				status_lbl.text = "Вы отлично отдохнули у камина. Здоровье 100%!"
			else: status_lbl.text = "Нужно 1 золото для оплаты трактирщику!"
		"human_forge":
			if hero_ref.resources["gold"] >= 3 and hero_ref.resources["stone"] >= 3:
				hero_ref.collect_resource("gold", -3)
				hero_ref.collect_resource("stone", -3)
				hero_ref.gear["sword_lvl"] += 1
				hero_ref.StatsHelper.recalculate(hero_ref)
				status_lbl.text = "Клинок перекован! Урон вырос на +2."
			else: status_lbl.text = "Нужно 3 Камня и 3 Золота!"
		"goblin_loot_gold":
			hero_ref.collect_resource("gold", 8)
			current_building["looted"] = true
			status_lbl.text = "Вы вытащили из сундука Вождя 8 золотых!"
		"goblin_loot_res":
			hero_ref.collect_resource("tree", 5)
			hero_ref.collect_resource("stone", 4)
			current_building["looted"] = true
			status_lbl.text = "Вы забрали со склада 5 брёвен и 4 камня!"
		"goblin_eat":
			hero_ref.hp = min(hero_ref.max_hp, hero_ref.hp + 60.0)
			current_building["looted"] = true
			status_lbl.text = "Жаркое восстановило +60 HP!"
		"mage_xp":
			if hero_ref.resources["gold"] >= 4:
				hero_ref.collect_resource("gold", -4)
				hero_ref.gain_xp(60)
				status_lbl.text = "Архимаг поделился знаниями (+60 Опыта)!"
			else: status_lbl.text = "Нужно 4 золота!"
		"mage_heal":
			if hero_ref.resources["gold"] >= 2:
				hero_ref.collect_resource("gold", -2)
				hero_ref.hp = hero_ref.max_hp
				status_lbl.text = "Эликсир полностью исцелил ваши раны!"
			else: status_lbl.text = "Нужно 2 золота!"
		"mage_enchant":
			if hero_ref.resources["gold"] >= 5:
				hero_ref.collect_resource("gold", -5)
				hero_ref.attack_damage += 2.0
				status_lbl.text = "Руна вплавлена в клинок (+2 Урона навсегда)!"
			else: status_lbl.text = "Нужно 5 золота!"
			
	if current_building.get("looted", false):
		action_btn.disabled = true
		action_btn.text = "Уже использовано / разграблено"
