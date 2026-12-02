extends CanvasLayer

const MinimapScript = preload("res://2d/minimap_ui.gd")
const ForgeDialogScript = preload("res://2d/forge_dialog.gd")
const InspectorScript = preload("res://2d/unit_inspector_ui.gd")
const ThemeHelper = preload("res://2d/hud_theme.gd")
const JoystickScript = preload("res://2d/joystick.gd")

var hero_ref: Node2D
var res_label: Label
var fps_label: Label
var time_label: Label
var date_label: Label
var forge_dialog: Control
var minimap: Control
var inspector: Control

var _fps_timer: float = 0.0

func setup(hero: Node2D):
	hero_ref = hero
	var is_mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or DisplayServer.is_touchscreen_available() or OS.has_feature("web")

	if is_mobile:
		if hero_ref.joystick == null:
			var joy = Control.new()
			joy.set_script(JoystickScript)
			add_child(joy)
			hero_ref.joystick = joy
			if hero_ref.controls:
				hero_ref.controls.joystick_ref = joy
		hero_ref.joystick.visible = true
		hero_ref.joystick.z_index = 30
	elif hero_ref.joystick:
		hero_ref.joystick.visible = false
	
	res_label = create_shadow_label(Vector2(132, 60), 17, Color.WHITE)
	fps_label = create_shadow_label(Vector2(132, 86), 14, Color.LIME_GREEN)
	fps_label.text = "FPS: 60"
	
	await get_tree().process_frame
	var s = get_viewport().get_visible_rect().size
	
	# Плашка с часами, временем года и рыцарской датой в правом верхнем углу
	var cal_box = Panel.new()
	cal_box.size = Vector2(330, 56)
	cal_box.position = Vector2(s.x - 344, 12)
	cal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cal_box.add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	add_child(cal_box)
	
	time_label = create_shadow_label(Vector2(s.x - 334, 17), 16, Color.GOLD)
	time_label.size = Vector2(310, 22)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	date_label = create_shadow_label(Vector2(s.x - 334, 40), 12, Color(0.86, 0.90, 0.98))
	date_label.size = Vector2(310, 20)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	minimap = Control.new()
	minimap.set_script(MinimapScript)
	add_child(minimap)
	minimap.setup(hero_ref, hero_ref.world, hero_ref.base_mgr)
	
	inspector = Control.new()
	inspector.set_script(InspectorScript)
	add_child(inspector)
	inspector.setup(hero_ref, hero_ref.world)
	
	create_btn("+", Vector2(16, 168), Vector2(48, 36), 18, func(): if hero_ref.cam_ctrl: hero_ref.cam_ctrl.zoom_in())
	create_btn("-", Vector2(72, 168), Vector2(48, 36), 18, func(): if hero_ref.cam_ctrl: hero_ref.cam_ctrl.zoom_out())
	
	forge_dialog = Control.new()
	forge_dialog.set_script(ForgeDialogScript)
	add_child(forge_dialog)
	forge_dialog.setup(hero_ref)
	
	if is_mobile:
		create_btn("ЛАССО", Vector2(s.x - 275, s.y - 245), Vector2(110, 80), 18, hero_ref._on_throw_lasso)
		create_btn("РЫВОК", Vector2(s.x - 275, s.y - 150), Vector2(110, 100), 20, hero_ref._on_dash_pressed)
		create_btn("УДАР", Vector2(s.x - 150, s.y - 175), Vector2(130, 125), 24, hero_ref._on_attack_pressed)
	
	update_ui(hero_ref.resources, hero_ref.tools)

func start_dialogue(dialogue_lines: Array, finish_cb: Callable = Callable()):
	if inspector and inspector.dialogue_box:
		inspector.dialogue_box.start_dialogue(dialogue_lines, finish_cb)

func _process(delta: float):
	if hero_ref and hero_ref.world and hero_ref.world.time_sys and time_label:
		var ts = hero_ref.world.time_sys
		time_label.text = ts.get_clock_text()
		date_label.text = ts.get_date_text()
		
	if not fps_label:
		return
	_fps_timer -= delta
	if _fps_timer <= 0.0:
		_fps_timer = 0.3
		var fps = int(Engine.get_frames_per_second())
		fps_label.text = "FPS: %d" % fps
		if fps >= 50:
			fps_label.add_theme_color_override("font_color", Color.LIME_GREEN)
		elif fps >= 30:
			fps_label.add_theme_color_override("font_color", Color.YELLOW)
		else:
			fps_label.add_theme_color_override("font_color", Color.ORANGE_RED)

func get_selected() -> Dictionary:
	if inspector: return inspector.selected
	return {}

func clear_selection():
	if inspector: inspector.clear_selection()

func try_select_at_world_pos(world_pos: Vector2) -> bool:
	if inspector: return inspector.try_select_at_world_pos(world_pos)
	return false

func is_map_open() -> bool:
	return minimap != null and minimap.is_expanded

func toggle_map():
	if minimap: minimap.toggle_map()

func create_shadow_label(pos: Vector2, f_size: int, col: Color) -> Label:
	var lbl = Label.new()
	lbl.position = pos
	lbl.add_theme_font_size_override("font_size", f_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	add_child(lbl)
	return lbl

func create_btn(txt: String, pos: Vector2, sz: Vector2, f_size: int, cb: Callable) -> Button:
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.size = sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", f_size)
	btn.pressed.connect(cb)
	add_child(btn)
	return btn

func set_forge_visible(vis: bool):
	if forge_dialog:
		if vis: forge_dialog.open_forge()
		else: forge_dialog.close_forge()

func update_ui(res: Dictionary, _tools: Dictionary):
	if res_label:
		res_label.text = "Д:%d | Км:%d | З:%d | Стадо:%d | Лассо:%d" % [res["wood"], res["stone"], res["gold"], res["cows"], res["lasso"]]
