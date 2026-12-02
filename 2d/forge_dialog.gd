extends Control

var hero_ref: Node2D
var info_label: Label
var sword_btn: Button
var armor_btn: Button

func setup(hero: Node2D):
	hero_ref = hero
	visible = false
	
	var bg = ColorRect.new()
	bg.color = Color(0.12, 0.08, 0.08, 0.9)
	bg.position = Vector2(20, 250)
	bg.size = Vector2(270, 210)
	add_child(bg)
	
	var box = VBoxContainer.new()
	box.position = Vector2(32, 260)
	box.size = Vector2(246, 190)
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	
	var title = Label.new()
	title.text = "КУЗНИЦА КОРОЛЕВСТВА:"
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color.ORANGE)
	box.add_child(title)
	
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	info_label.add_theme_font_size_override("font_size", 14)
	info_label.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(info_label)
	
	sword_btn = Button.new()
	sword_btn.custom_minimum_size = Vector2(240, 44)
	sword_btn.pressed.connect(_on_upgrade_sword)
	box.add_child(sword_btn)
	
	armor_btn = Button.new()
	armor_btn.custom_minimum_size = Vector2(240, 44)
	armor_btn.pressed.connect(_on_upgrade_armor)
	box.add_child(armor_btn)

func open_forge():
	visible = true
	refresh()

func close_forge():
	visible = false

func _on_upgrade_sword():
	if hero_ref.upgrade_gear("sword"):
		refresh()

func _on_upgrade_armor():
	if hero_ref.upgrade_gear("armor"):
		refresh()

func refresh():
	if not hero_ref:
		return
	var s_lvl = hero_ref.gear["sword_lvl"]
	var a_lvl = hero_ref.gear["armor_lvl"]
	var s_cost_stone = s_lvl * 3
	var s_cost_gold = s_lvl * 3
	var a_cost_stone = a_lvl * 3
	var a_cost_gold = a_lvl * 2
	
	info_label.text = "Урон меча: %d | Макс. HP: %d" % [int(hero_ref.attack_damage), int(hero_ref.max_hp)]
	sword_btn.text = "Заточить Меч ур.%d (%dКм, %dЗ)" % [s_lvl + 1, s_cost_stone, s_cost_gold]
	armor_btn.text = "Укрепить Броню ур.%d (%dКм, %dЗ)" % [a_lvl + 1, a_cost_stone, a_cost_gold]
