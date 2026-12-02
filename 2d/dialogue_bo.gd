extends Panel

const ThemeHelper = preload("res://2d/hud_theme.gd")

var hero_ref: CharacterBody2D
var lines: Array = []
var step_idx: int = 0
var char_progress: float = 0.0
var on_finished: Callable

var speaker_lbl: Label
var text_lbl: Label
var next_btn: Button
var choice_btns: Array[Button] = []
var portrait_type: String = "hero"
var portrait_node: Control

func setup(hero: CharacterBody2D):
	hero_ref = hero
	visible = false
	z_index = 25
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	
	# Рамка портрета слева (ровно на месте портрета юнита)
	var pic_bg = ColorRect.new()
	pic_bg.color = Color(0.05, 0.07, 0.11)
	pic_bg.position = Vector2(14, 14)
	pic_bg.size = Vector2(96, 124)
	add_child(pic_bg)
	
	portrait_node = Control.new()
	portrait_node.position = Vector2(14, 14)
	portrait_node.size = Vector2(96, 124)
	portrait_node.draw.connect(_draw_portrait)
	add_child(portrait_node)
	
	# Внутреннее поле текста поверх блока характеристик и кнопок
	var text_bg = Panel.new()
	text_bg.position = Vector2(120, 12)
	text_bg.size = Vector2(562, 128)
	text_bg.add_theme_stylebox_override("panel", ThemeHelper.inner_box_style())
	add_child(text_bg)
	
	speaker_lbl = ThemeHelper.make_lbl(self, Vector2(132, 16), 16, Color.GOLD)
	text_lbl = ThemeHelper.make_lbl(self, Vector2(132, 42), 14, Color.WHITE)
	text_lbl.size = Vector2(538, 56)
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	next_btn = ThemeHelper.make_cmd_btn(self, Vector2(506, 102), Vector2(168, 32), _on_next)
	
	# Кнопки вариантов ответа (если в шаге диалога задан массив "choices")
	for i in range(3):
		var c_idx = i
		var cb = ThemeHelper.make_cmd_btn(self, Vector2(132 + i * 182, 102), Vector2(176, 32), func(): _on_choice(c_idx))
		cb.visible = false
		choice_btns.append(cb)

func start_dialogue(dialogue_lines: Array, finish_cb: Callable = Callable()):
	if dialogue_lines.is_empty():
		return
	lines = dialogue_lines
	on_finished = finish_cb
	visible = true
	if hero_ref:
		hero_ref.is_talking = true
		hero_ref.rts_order_type = ""
	_load_step(0)

func close_dialogue():
	visible = false
	lines.clear()
	if hero_ref:
		hero_ref.is_talking = false
	if on_finished.is_valid():
		var cb = on_finished
		on_finished = Callable()
		cb.call()

func _load_step(idx: int):
	step_idx = idx
	char_progress = 0.0
	var item = lines[idx]
	speaker_lbl.text = item.get("who", "")
	speaker_lbl.add_theme_color_override("font_color", item.get("col", Color.GOLD))
	portrait_type = item.get("portrait", "hero")
	portrait_node.queue_redraw()
	text_lbl.text = ""
	
	for cb in choice_btns:
		cb.visible = false
	next_btn.visible = true
	next_btn.text = "Пропустить"

func _process(delta: float):
	if not visible or lines.is_empty():
		return
	var item = lines[step_idx]
	var full_txt: String = item.get("text", "")
	if text_lbl.text.length() < full_txt.length():
		char_progress += delta * 52.0
		text_lbl.text = full_txt.substr(0, int(char_progress))
		if text_lbl.text.length() >= full_txt.length():
			_reveal_controls()

func _reveal_controls():
	var item = lines[step_idx]
	var choices: Array = item.get("choices", [])
	if not choices.is_empty():
		next_btn.visible = false
		for i in range(min(choices.size(), choice_btns.size())):
			choice_btns[i].visible = true
			choice_btns[i].text = choices[i]["label"]
	else:
		next_btn.visible = true
		next_btn.text = item.get("btn", "Завершить [Пробел]" if step_idx == lines.size() - 1 else "Далее [Пробел]")

func _input(event: InputEvent):
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_E] and next_btn.visible:
			_on_next()
		get_viewport().set_input_as_handled()

func _on_next():
	if lines.is_empty():
		return
	var full_txt: String = lines[step_idx].get("text", "")
	if text_lbl.text.length() < full_txt.length():
		text_lbl.text = full_txt
		_reveal_controls()
		return
	if step_idx + 1 < lines.size():
		_load_step(step_idx + 1)
	else:
		close_dialogue()

func _on_choice(idx: int):
	var choices: Array = lines[step_idx].get("choices", [])
	if idx < choices.size() and choices[idx].has("cb") and choices[idx]["cb"].is_valid():
		choices[idx]["cb"].call()
	if step_idx + 1 < lines.size():
		_load_step(step_idx + 1)
	else:
		close_dialogue()

func _draw_portrait():
	var cx = portrait_node.size.x * 0.5
	var cy = portrait_node.size.y * 0.62
	var out = Color(0.07, 0.06, 0.09)
	portrait_node.draw_rect(Rect2(Vector2.ZERO, portrait_node.size), Color(0.75, 0.58, 0.22), false, 2.0)
	
	if portrait_type == "native":
		portrait_node.draw_rect(Rect2(cx - 22, cy, 44, 38), Color.DARK_ORANGE)
		portrait_node.draw_circle(Vector2(cx, cy - 18), 16.0, out)
		portrait_node.draw_circle(Vector2(cx, cy - 18), 14.0, Color.TAN)
		portrait_node.draw_rect(Rect2(cx - 16, cy - 26, 32, 5), Color.CRIMSON)
		portrait_node.draw_line(Vector2(cx - 6, cy - 26), Vector2(cx - 10, cy - 42), Color.GOLD, 3.0)
		portrait_node.draw_line(Vector2(cx + 4, cy - 26), Vector2(cx + 8, cy - 42), Color.CYAN, 3.0)
	else:
		portrait_node.draw_rect(Rect2(cx - 22, cy, 44, 38), Color(0.22, 0.36, 0.68))
		portrait_node.draw_circle(Vector2(cx, cy - 18), 17.0, out)
		portrait_node.draw_circle(Vector2(cx, cy - 18), 15.0, Color(0.62, 0.66, 0.74))
		portrait_node.draw_rect(Rect2(cx - 11, cy - 21, 22, 5), Color(0.12, 0.12, 0.16))
		portrait_node.draw_colored_polygon(PackedVector2Array([Vector2(cx - 4, cy - 34), Vector2(cx - 18, cy - 42), Vector2(cx + 6, cy - 38)]), Color.CRIMSON)
