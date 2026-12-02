extends Node2D

const ThemeHelper = preload("res://2d/hud_theme.gd")

var hero_ref: CharacterBody2D
var panel: Panel
var rep_lbl: Label
var status_lbl: Label
var btn_order: Button
var btn_hire: Button
var btn_blueprint: Button

var active_contract: Dictionary = {}

func setup(hero: CharacterBody2D, _mgr = null):
	hero_ref = hero
	visible = false
	z_index = 60
	
	panel = Panel.new()
	panel.position = Vector2(-150, -285)
	panel.size = Vector2(300, 225)
	panel.add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	add_child(panel)
	
	ThemeHelper.make_lbl(panel, Vector2(14, 10), 14, Color.GOLD).text = "Техник Аборигенов Тарок"
	rep_lbl = ThemeHelper.make_lbl(panel, Vector2(14, 30), 12, Color.CYAN)
	
	status_lbl = ThemeHelper.make_lbl(panel, Vector2(14, 50), 12, Color.WHITE)
	status_lbl.size = Vector2(272, 42)
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	btn_order = ThemeHelper.make_cmd_btn(panel, Vector2(14, 96), Vector2(272, 34), _on_order_pressed)
	btn_hire = ThemeHelper.make_cmd_btn(panel, Vector2(14, 136), Vector2(272, 34), _on_hire_native)
	btn_blueprint = ThemeHelper.make_cmd_btn(panel, Vector2(14, 176), Vector2(272, 34), _on_order_fortification)

func open_at(pos: Vector2):
	global_position = pos
	visible = true
	_refresh()

func open_for(struct_data: Dictionary):
	open_at(struct_data["pos"] + Vector2(0, -40))

func close_menu():
	visible = false

func on_enemy_killed():
	if not active_contract.is_empty():
		active_contract["progress"] += 1
		if visible: _refresh()

func _refresh():
	if not hero_ref: return
	rep_lbl.text = "Репутация у племени: %d ед." % hero_ref.reputation
	
	if active_contract.is_empty():
		status_lbl.text = "«Выполняй заказы племени, чтобы нанимать лучших строителей!»"
		btn_order.text = "Взять заказ: Зачистка (3 врага)"
	elif active_contract["progress"] >= active_contract["goal"]:
		status_lbl.text = "Заказ выполнен! Забери награду у техника."
		btn_order.text = "Сдать заказ (+%d Реп, +%d З)" % [active_contract["rep"], active_contract["gold"]]
	else:
		status_lbl.text = "Контракт: зачистить врагов (%d / %d)" % [active_contract["progress"], active_contract["goal"]]
		btn_order.text = "Заказ в процессе..."
		
	btn_hire.text = "Нанять строителя-аборигена (4 З)"
	btn_blueprint.text = "Заказать Башню+Забор (25 Реп, 4 З)"

func _on_order_pressed():
	if active_contract.is_empty():
		active_contract = {"goal": 3, "progress": 0, "rep": 15, "gold": 5}
		_refresh()
	elif active_contract["progress"] >= active_contract["goal"]:
		hero_ref.reputation += active_contract["rep"]
		hero_ref.collect_resource("gold", active_contract["gold"])
		active_contract.clear()
		_refresh()

func _on_hire_native():
	if hero_ref.resources["gold"] >= 4 and hero_ref.unit_mgr:
		hero_ref.collect_resource("gold", -4)
		hero_ref.unit_mgr.spawn_worker(hero_ref.global_position + Vector2(32, 32))
		status_lbl.text = "Строитель-абориген вступил в отряд! Теперь он сам возведет любые чертежи."
	else:
		status_lbl.text = "Нужно 4 Золота для найма строителя!"

func _on_order_fortification():
	if hero_ref.reputation < 25:
		status_lbl.text = "Нужно минимум 25 Репутации у аборигенов!"
		return
	if hero_ref.resources["gold"] < 4:
		status_lbl.text = "Нужно 4 Золота на материалы!"
		return
	hero_ref.collect_resource("gold", -4)
	if hero_ref.base_mgr:
		var p = hero_ref.global_position + Vector2(hero_ref.facing_dir * 65.0, 0)
		hero_ref.base_mgr.build_tower(p, false)
		hero_ref.base_mgr.build_fence(p + Vector2(0, -34), false)
		status_lbl.text = "Чертеж башни и забора размечен! Твои рабочие уже бегут строить."
