extends Control

var hero_ref: Node2D
var world_ref: Node2D
var base_mgr: Node2D

var is_expanded: bool = false
var toggle_btn: Button
var close_btn: Button
var _redraw_timer: float = 0.0

const MINI_SIZE = Vector2(108, 108)
const MINI_POS = Vector2(16, 52)

func setup(hero: Node2D, world: Node2D, b_mgr: Node2D):
	hero_ref = hero
	world_ref = world
	base_mgr = b_mgr
	mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_layout()
	_make_buttons()

func _make_buttons():
	toggle_btn = Button.new()
	toggle_btn.text = "КАРТА [M]"
	toggle_btn.focus_mode = Control.FOCUS_NONE
	toggle_btn.add_theme_font_size_override("font_size", 11)
	toggle_btn.pressed.connect(toggle_map)
	add_child(toggle_btn)
	
	close_btn = Button.new()
	close_btn.text = "ЗАКРЫТЬ [X]"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(toggle_map)
	add_child(close_btn)
	_update_buttons()

func toggle_map():
	is_expanded = !is_expanded
	_apply_layout()
	_update_buttons()
	queue_redraw()

func _apply_layout():
	if not is_expanded:
		position = MINI_POS
		size = MINI_SIZE
	else:
		var vp = get_viewport().get_visible_rect().size
		var side = min(vp.x * 0.82, vp.y * 0.82)
		size = Vector2(side, side)
		position = (vp - size) * 0.5

func _update_buttons():
	if not toggle_btn or not close_btn:
		return
	toggle_btn.visible = !is_expanded
	toggle_btn.position = Vector2(4, size.y - 24)
	toggle_btn.size = Vector2(size.x - 8, 20)
	
	close_btn.visible = is_expanded
	close_btn.size = Vector2(140, 40)
	close_btn.position = Vector2(size.x - 150, 10)

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_expanded:
			toggle_map()
		accept_event()

func _process(delta: float):
	if not hero_ref or not world_ref:
		return
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 0.25 # Обновляем карту 4 раза в секунду — огромный прирост FPS!
		queue_redraw()

func _draw():
	if not hero_ref or not world_ref:
		return
		
	draw_rect(Rect2(Vector2(-3, -3), size + Vector2(6, 6)), Color(0.06, 0.06, 0.08, 0.92))
	draw_rect(Rect2(Vector2(-3, -3), size + Vector2(6, 6)), Color.GOLD, false, 2.5 if is_expanded else 2.0)
	
	var grid_radius = 44 if is_expanded else 16
	var cell_px = size.x / float(grid_radius * 2 + 1)
	var h_wx = int(floor(hero_ref.global_position.x / world_ref.tile_size))
	var h_wy = int(floor(hero_ref.global_position.y / world_ref.tile_size))
	
	for dx in range(-grid_radius, grid_radius + 1):
		for dy in range(-grid_radius, grid_radius + 1):
			var wx = h_wx + dx
			var wy = h_wy + dy
			var h = world_ref.get_height(wx, wy)
			var m = world_ref.get_moisture(wx, wy)
			var col = world_ref.get_biome_color(h, m)
			var px = (dx + grid_radius) * cell_px
			var py = (dy + grid_radius) * cell_px
			
			draw_rect(Rect2(px, py, ceil(cell_px), ceil(cell_px)), col)
			
			var cell = Vector2i(wx, wy)
			if world_ref.world_objects.has(cell):
				var obj = world_ref.world_objects[cell]
				var obj_col = Color(0.05, 0.25, 0.05)
				if obj == "gold": obj_col = Color.GOLD
				elif obj == "stone": obj_col = Color.LIGHT_GRAY
				elif obj == "cactus": obj_col = Color.OLIVE_DRAB
				draw_rect(Rect2(px, py, ceil(cell_px), ceil(cell_px)), obj_col)
			elif world_ref.camp_mgr and world_ref.camp_mgr.has_camp(cell):
				draw_rect(Rect2(px - 1, py - 1, ceil(cell_px) + 2, ceil(cell_px) + 2), Color.ORANGE_RED)
				
	var center = size * 0.5
	
	if world_ref.structure_mgr:
		for s in world_ref.structure_mgr.structures:
			var dx = (s["pos"].x / float(world_ref.tile_size)) - h_wx
			var dy = (s["pos"].y / float(world_ref.tile_size)) - h_wy
			var rel = center + Vector2(dx, dy) * cell_px
			if Rect2(Vector2.ZERO, size).has_point(rel):
				var r = 6.0 if is_expanded else 4.0
				var icon_col = Color.GOLD
				if s["type"] == "mage_enclave": icon_col = Color.CYAN
				elif s["type"] == "goblin_stronghold": icon_col = Color.CRIMSON
				draw_rect(Rect2(rel - Vector2(r + 1, r + 1), Vector2((r + 1) * 2, (r + 1) * 2)), Color.BLACK)
				draw_rect(Rect2(rel - Vector2(r, r), Vector2(r * 2, r * 2)), icon_col)
				
	if base_mgr:
		for st in base_mgr.structures:
			var dx = (st["pos"].x / float(world_ref.tile_size)) - h_wx
			var dy = (st["pos"].y / float(world_ref.tile_size)) - h_wy
			var rel = center + Vector2(dx, dy) * cell_px
			if Rect2(Vector2.ZERO, size).has_point(rel):
				var b_col = Color.CYAN if st["type"] == "tower" else (Color.ORANGE if st["type"] == "forge" else Color.WHITE)
				draw_rect(Rect2(rel - Vector2(3, 3), Vector2(6, 6)), b_col)
				
	if hero_ref.enemy_mgr:
		for e in hero_ref.enemy_mgr.enemies:
			var dx = (e["pos"].x / float(world_ref.tile_size)) - h_wx
			var dy = (e["pos"].y / float(world_ref.tile_size)) - h_wy
			var rel = center + Vector2(dx, dy) * cell_px
			if Rect2(Vector2.ZERO, size).has_point(rel):
				draw_circle(rel, 3.0 if is_expanded else 2.0, Color.RED)
				
	if hero_ref.unit_mgr:
		for u in hero_ref.unit_mgr.units:
			var dx = (u["pos"].x / float(world_ref.tile_size)) - h_wx
			var dy = (u["pos"].y / float(world_ref.tile_size)) - h_wy
			var rel = center + Vector2(dx, dy) * cell_px
			if Rect2(Vector2.ZERO, size).has_point(rel):
				draw_circle(rel, 3.5 if is_expanded else 2.5, Color.LIME_GREEN)
				
	draw_circle(center, 4.5 if is_expanded else 3.0, Color.WHITE)
