extends Node2D

var hero_ref: CharacterBody2D
var triggered: bool = false
var choosing_spot: bool = false
var tech_pos: Vector2 = Vector2.ZERO

func try_trigger(struct_data: Dictionary, hero: CharacterBody2D) -> bool:
	if triggered or struct_data["hostile"] or not hero or not hero.ui_mgr:
		return false
	triggered = true
	hero_ref = hero
	tech_pos = hero_ref.global_position + Vector2(44, -10)
	z_index = 5
	queue_redraw()
	
	hero_ref.ui_mgr.start_dialogue([
		{"who": "Старший Техник Тарок (Абориген)", "portrait": "native", "col": Color.GOLD, "text": "«Стой, чужеземец! Что ты делаешь в наших священных землях в помятых латах?»"},
		{"who": "Рыцарь-Претендент (Вы)", "portrait": "hero", "col": Color.LIGHT_SKY_BLUE, "text": "«Я герой из дальних берегов. Мой корабль разбился у рифов, и я прибыл освоить эти территории!»"},
		{"who": "Старший Техник Тарок (Абориген)", "portrait": "native", "col": Color.GOLD, "btn": "Указать место лагеря!", "text": "«Смелости тебе не занимать! Укажи место кликом по земле — мы поставим первый лагерь и дадим Инженера!»"}
	], _start_spot_choice)
	return true

func _start_spot_choice():
	choosing_spot = true
	if hero_ref:
		hero_ref.is_talking = true

func _process(_delta: float):
	if choosing_spot:
		queue_redraw()

func _input(event: InputEvent):
	if choosing_spot and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish_camp_placement(hero_ref.get_global_mouse_position())
		get_viewport().set_input_as_handled()

func _finish_camp_placement(spot: Vector2):
	choosing_spot = false
	if hero_ref and hero_ref.base_mgr:
		hero_ref.base_mgr.build_camp(spot, true)
		hero_ref.base_mgr.build_fence(spot + Vector2(-42, 0), true)
		hero_ref.base_mgr.build_fence(spot + Vector2(42, 0), true)
		if hero_ref.unit_mgr:
			hero_ref.unit_mgr.spawn_worker(spot + Vector2(0, 28))
		hero_ref.reputation += 15
		hero_ref._refresh_ui()
		
	if hero_ref and hero_ref.ui_mgr:
		hero_ref.ui_mgr.start_dialogue([
			{"who": "Старший Техник Тарок (Абориген)", "portrait": "native", "col": Color.GOLD, "btn": "Принято! [Пробел]", "text": "«Лагерь готов, а наш Инженер поступил под твоё начало! Обращайся ко мне за заказами и строителями.»"}
		], func(): queue_free())

func _draw():
	if choosing_spot and hero_ref:
		var m_pos = hero_ref.get_global_mouse_position()
		draw_circle(m_pos, 34.0, Color(0.2, 1.0, 0.4, 0.25))
		draw_arc(m_pos, 34.0, 0, TAU, 24, Color.LIME_GREEN, 2.5)
	if not triggered:
		return
	var p = tech_pos
	draw_circle(p + Vector2(3, 3), 14.0, Color(0, 0, 0, 0.3))
	draw_rect(Rect2(p.x - 8, p.y - 24, 16, 19), Color.DARK_ORANGE)
	draw_circle(p + Vector2(0, -30), 7.0, Color.TAN)
	draw_rect(Rect2(p.x - 8, p.y - 35, 16, 3), Color.CRIMSON)
	draw_line(p + Vector2(-3, -35), p + Vector2(-6, -45), Color.GOLD, 2.5)
	draw_line(p + Vector2(3, -35), p + Vector2(6, -45), Color.CYAN, 2.5)
