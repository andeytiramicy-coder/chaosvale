extends Node2D

var hero_ref: Node2D
var speech_label: Label
var axe_btn: Button
var pick_btn: Button
var lasso_btn: Button

func setup(hero: Node2D):
	hero_ref = hero
	visible = false
	z_index = 50
	
	var bg = ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12, 0.92)
	bg.position = Vector2(-120, -295)
	bg.size = Vector2(240, 235)
	add_child(bg)
	
	var pointer = Polygon2D.new()
	pointer.color = Color(0.08, 0.08, 0.12, 0.92)
	pointer.polygon = PackedVector2Array([Vector2(-10, -60), Vector2(10, -60), Vector2(0, -48)])
	add_child(pointer)
	
	var box = VBoxContainer.new()
	box.position = Vector2(-110, -288)
	box.size = Vector2(220, 220)
	box.add_theme_constant_override("separation", 6)
	add_child(box)
	
	var title = Label.new()
	title.text = "Торговец Бартоломью:"
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color.GOLD)
	box.add_child(title)
	
	speech_label = Label.new()
	speech_label.text = "Бери инструмент или лассо, чтобы ловить скот!"
	speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	speech_label.add_theme_font_size_override("font_size", 12)
	speech_label.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(speech_label)
	
	axe_btn = Button.new()
	axe_btn.text = "Топор (5 Золота)"
	axe_btn.custom_minimum_size = Vector2(215, 38)
	axe_btn.add_theme_font_size_override("font_size", 13)
	axe_btn.pressed.connect(_on_buy_axe)
	box.add_child(axe_btn)
	
	pick_btn = Button.new()
	pick_btn.text = "Кирка (5 Золота)"
	pick_btn.custom_minimum_size = Vector2(215, 38)
	pick_btn.add_theme_font_size_override("font_size", 13)
	pick_btn.pressed.connect(_on_buy_pickaxe)
	box.add_child(pick_btn)
	
	lasso_btn = Button.new()
	lasso_btn.text = "Лассо x3 (2 Золота)"
	lasso_btn.custom_minimum_size = Vector2(215, 38)
	lasso_btn.add_theme_font_size_override("font_size", 13)
	lasso_btn.pressed.connect(_on_buy_lasso)
	box.add_child(lasso_btn)

func open_dialog():
	visible = true
	refresh_buttons()

func close_dialog():
	visible = false

func _on_buy_axe():
	if hero_ref.buy_tool("axe", 5):
		speech_label.text = "Отличный топор! Руби лес."
		refresh_buttons()
	else:
		speech_label.text = "Нужно 5 золота!"

func _on_buy_pickaxe():
	if hero_ref.buy_tool("pickaxe", 5):
		speech_label.text = "Крепкая кирка! Иди в горы."
		refresh_buttons()
	else:
		speech_label.text = "Нужно 5 золота!"

func _on_buy_lasso():
	if hero_ref.resources["gold"] >= 2:
		hero_ref.collect_resource("gold", -2)
		hero_ref.collect_resource("lasso", 3)
		speech_label.text = "Крепкое лассо! Накидывай на коров."
	else:
		speech_label.text = "Нужно 2 золота!"

func refresh_buttons():
	if not hero_ref:
		return
	if hero_ref.tools["axe"]:
		axe_btn.text = "Топор (Куплено)"
		axe_btn.disabled = true
	if hero_ref.tools["pickaxe"]:
		pick_btn.text = "Кирка (Куплено)"
		pick_btn.disabled = true
