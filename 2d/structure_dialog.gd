extends Node2D

var hero_ref: Node2D
var current_merchant_id: String = ""

var title_lbl: Label
var desc_lbl: Label
var btn1: Button
var btn2: Button
var btn3: Button

func setup():
	visible = false
	z_index = 60
	
	var bg = Panel.new()
	bg.position = Vector2(-135, -265)
	bg.size = Vector2(270, 215)
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.08, 0.12, 0.96)
	st.border_color = Color(0.85, 0.68, 0.25)
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	bg.add_theme_stylebox_override("panel", st)
	add_child(bg)
	
	var box = VBoxContainer.new()
	box.position = Vector2(-125, -257)
	box.size = Vector2(250, 200)
	box.add_theme_constant_override("separation", 6)
	add_child(box)
	
	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color.GOLD)
	box.add_child(title_lbl)
	
	desc_lbl = Label.new()
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(desc_lbl)
	
	btn1 = _make_btn(box, _on_btn1)
	btn2 = _make_btn(box, _on_btn2)
	btn3 = _make_btn(box, _on_btn3)

func _make_btn(parent: VBoxContainer, cb: Callable) -> Button:
	var b = Button.new()
	b.custom_minimum_size = Vector2(245, 34)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func open_for_merchant(m_data: Dictionary, merchant_world_pos: Vector2, hero: Node2D):
	var m_id = m_data["id"]
	if visible and current_merchant_id == m_id:
		return
	current_merchant_id = m_id
	hero_ref = hero
	global_position = merchant_world_pos
	visible = true
	
	title_lbl.text = m_data["name"]
	if m_id == "village_farmer":
		desc_lbl.text = "«Скупаю лес и камень для деревни. Могу продать племенную корову!»"
		btn1.text = "Продать 5 Дерева -> +4 Золота"
		btn2.text = "Купить 4 Камня (3 Золота)"
		btn3.text = "Купить Корову в стадо (5 Золота)"
	elif m_id == "village_smith":
		desc_lbl.text = "«Моя наковальня к твоим услугам, рыцарь! Укреплю латы или найму бойца.»"
		btn1.text = "Укрепить Броню (+40 HP) (4 З, 3 Км)"
		btn2.text = "Починить броню / Лечение (2 Золота)"
		btn3.text = "Нанять ополченца в отряд (4 Золота)"
	elif m_id == "archmage":
		desc_lbl.text = "«Древние руны Башни пробудят скрытую силу твоего клинка.»"
		btn1.text = "Полное исцеление светом (2 Золота)"
		btn2.text = "Руна Огня: +15 Урона (8 Золота)"
		btn3.text = "Купить 3 зачарованных Лассо (2 З)"

func close_dialog():
	visible = false
	current_merchant_id = ""

func _on_btn1():
	if not hero_ref: return
	if current_merchant_id == "village_farmer":
		if hero_ref.resources["wood"] >= 5:
			hero_ref.collect_resource("tree", -5)
			hero_ref.collect_resource("gold", 4)
			desc_lbl.text = "Отличный лес! Держи 4 золотых."
		else: desc_lbl.text = "Нужно минимум 5 брёвен!"
	elif current_merchant_id == "village_smith":
		if hero_ref.resources["gold"] >= 4 and hero_ref.resources["stone"] >= 3:
			hero_ref.collect_resource("gold", -4)
			hero_ref.collect_resource("stone", -3)
			hero_ref.gear["armor_lvl"] += 1
			hero_ref.max_hp += 40.0
			hero_ref.hp = hero_ref.max_hp
			desc_lbl.text = "Латы укреплены! Максимальное HP выросло."
		else: desc_lbl.text = "Нужно 4 Золота и 3 Камня!"
	elif current_merchant_id == "archmage":
		if hero_ref.resources["gold"] >= 2:
			hero_ref.collect_resource("gold", -2)
			hero_ref.hp = hero_ref.max_hp
			desc_lbl.text = "Здоровье полностью восстановлено!"
		else: desc_lbl.text = "Нужно 2 золота!"

func _on_btn2():
	if not hero_ref: return
	if current_merchant_id == "village_farmer":
		if hero_ref.resources["gold"] >= 3:
			hero_ref.collect_resource("gold", -3)
			hero_ref.collect_resource("stone", 4)
			desc_lbl.text = "Забирай 4 блока горного камня!"
		else: desc_lbl.text = "Нужно 3 золота!"
	elif current_merchant_id == "village_smith":
		if hero_ref.resources["gold"] >= 2:
			hero_ref.collect_resource("gold", -2)
			hero_ref.hp = hero_ref.max_hp
			desc_lbl.text = "Доспехи выправлены, силы восстановлены!"
		else: desc_lbl.text = "Нужно 2 золота!"
	elif current_merchant_id == "archmage":
		if hero_ref.resources["gold"] >= 8:
			hero_ref.collect_resource("gold", -8)
			hero_ref.attack_damage += 15.0
			desc_lbl.text = "Клинок вспыхнул рунами! Урон +15."
		else: desc_lbl.text = "Нужно 8 золота!"

func _on_btn3():
	if not hero_ref: return
	if current_merchant_id == "village_farmer":
		if hero_ref.resources["gold"] >= 5 and hero_ref.world and hero_ref.world.wildlife_mgr:
			hero_ref.collect_resource("gold", -5)
			hero_ref.world.wildlife_mgr.try_spawn_animal("cow", hero_ref.global_position + Vector2(35, 35))
			# Сразу приручаем купленную корову
			var list = hero_ref.world.wildlife_mgr.animals
			if not list.is_empty():
				list.back()["tamed"] = true
				list.back()["heart_timer"] = 2.5
				hero_ref.collect_resource("cow", 1)
			desc_lbl.text = "Корова твоя! Она уже пошла за тобой."
		else: desc_lbl.text = "Нужно 5 золота!"
	elif current_merchant_id == "village_smith":
		if hero_ref.resources["gold"] >= 4 and hero_ref.unit_mgr:
			hero_ref.collect_resource("gold", -4)
			hero_ref.unit_mgr.spawn_worker(hero_ref.global_position + Vector2(35, 35))
			desc_lbl.text = "Деревенский парень вступил в твой отряд!"
		else: desc_lbl.text = "Нужно 4 золота!"
	elif current_merchant_id == "archmage":
		if hero_ref.resources["gold"] >= 2:
			hero_ref.collect_resource("gold", -2)
			hero_ref.collect_resource("lasso", 3)
			desc_lbl.text = "Держи три зачарованных лассо!"
		else: desc_lbl.text = "Нужно 2 золота!"
