extends Node

var hero_ref: Node2D
var joystick_ref: Control
var marker_node: Node2D

var click_marker_pos: Vector2 = Vector2.ZERO
var click_marker_timer: float = 0.0
var click_marker_color: Color = Color.LIME_GREEN

func setup(hero: Node2D, joystick: Control):
	hero_ref = hero
	joystick_ref = joystick
	
	if hero_ref and hero_ref.world:
		marker_node = Node2D.new()
		marker_node.z_index = -1
		marker_node.draw.connect(_draw_click_marker)
		hero_ref.world.add_child.call_deferred(marker_node)

func _process(delta: float):
	if hero_ref and Input.is_key_pressed(KEY_SPACE):
		if not (hero_ref.ui_mgr and hero_ref.ui_mgr.is_map_open()):
			_face_mouse_on_pc()
			hero_ref._on_attack_pressed()
			
	if click_marker_timer > 0.0:
		click_marker_timer -= delta
		if marker_node:
			marker_node.queue_redraw()
	elif marker_node and click_marker_timer > -1.0:
		click_marker_timer = -1.0
		marker_node.queue_redraw()

func get_move_vector() -> Vector2:
	if joystick_ref and joystick_ref.visible and joystick_ref.output != Vector2.ZERO:
		return joystick_ref.output
		
	var kb_dir = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb_dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb_dir.y += 1.0
		
	if kb_dir != Vector2.ZERO:
		return kb_dir.normalized()
		
	return Vector2.ZERO

func _input(event: InputEvent):
	if not hero_ref:
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_face_mouse_on_pc()
			hero_ref._on_attack_pressed()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_M and hero_ref.ui_mgr:
			hero_ref.ui_mgr.toggle_map()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_C and hero_ref.ui_mgr and hero_ref.ui_mgr.inspector:
			hero_ref.ui_mgr.inspector.toggle_stats()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent):
	if not hero_ref:
		return
		
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SHIFT:
				_face_mouse_on_pc()
				hero_ref._on_dash_pressed()
			KEY_E:
				if hero_ref.world and hero_ref.world.structure_mgr and hero_ref.world.structure_mgr.try_enter_nearby_building():
					return
				_face_mouse_on_pc()
				hero_ref._on_harvest_pressed()
			KEY_F:
				_face_mouse_on_pc()
				hero_ref._on_throw_lasso()
				
	elif event is InputEventMouseButton and event.pressed:
		if hero_ref.ui_mgr and hero_ref.ui_mgr.is_map_open():
			return
			
		var world_click = hero_ref.get_global_mouse_position()
		
		if event.button_index == MOUSE_BUTTON_LEFT:
			if hero_ref.ui_mgr:
				if not hero_ref.ui_mgr.try_select_at_world_pos(world_click):
					hero_ref.ui_mgr.clear_selection()
					
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_issue_rts_command(world_click)

func _issue_rts_command(target_pos: Vector2):
	var world = hero_ref.world
	if not world:
		return
		
	var cmd_type = "move"
	var cmd_target_pos = target_pos
	var target_cell = Vector2i(int(floor(target_pos.x / world.tile_size)), int(floor(target_pos.y / world.tile_size)))
	
	if hero_ref.enemy_mgr:
		for e in hero_ref.enemy_mgr.enemies:
			if e["pos"].distance_to(target_pos) < 34.0:
				cmd_type = "attack"
				cmd_target_pos = e["pos"]
				break
				
	if cmd_type == "move" and world.camp_mgr:
		for cell in world.camp_mgr.camps.keys():
			var c_pos = Vector2(cell.x * world.tile_size + 16, cell.y * world.tile_size + 16)
			if c_pos.distance_to(target_pos) < 85.0:
				cmd_type = "attack"
				cmd_target_pos = c_pos
				break
				
	if cmd_type == "move" and world.structure_mgr:
		for s in world.structure_mgr.structures:
			if s["hostile"] and s["pos"].distance_to(target_pos) < 95.0:
				cmd_type = "attack"
				cmd_target_pos = s["pos"]
				break
				
	if cmd_type == "move":
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				var c = Vector2i(target_cell.x + dx, target_cell.y + dy)
				if world.world_objects.has(c):
					cmd_type = "harvest"
					cmd_target_pos = Vector2(c.x * world.tile_size + 16, c.y * world.tile_size + 16)
					break
			if cmd_type == "harvest":
				break
				
	click_marker_pos = cmd_target_pos
	click_marker_timer = 0.55
	if cmd_type == "attack":
		click_marker_color = Color.RED
	elif cmd_type == "harvest":
		click_marker_color = Color.GOLD
	else:
		click_marker_color = Color.LIME_GREEN
	if marker_node:
		marker_node.queue_redraw()
		
	var sel = hero_ref.ui_mgr.get_selected() if hero_ref.ui_mgr else {}
	if sel.get("category", "") == "worker" and hero_ref.unit_mgr:
		hero_ref.unit_mgr.give_manual_order(sel["ref"], cmd_type, cmd_target_pos)
	else:
		hero_ref.set_rts_order(cmd_type, cmd_target_pos)

func _face_mouse_on_pc():
	if not hero_ref:
		return
	var mouse_world = hero_ref.get_global_mouse_position()
	var dir = (mouse_world - hero_ref.global_position).normalized()
	if dir != Vector2.ZERO:
		hero_ref.last_move_dir = dir
		if abs(dir.x) > 0.05:
			hero_ref.facing_dir = 1.0 if dir.x > 0.0 else -1.0

func _draw_click_marker():
	if click_marker_timer <= 0.0:
		return
	var t = click_marker_timer / 0.55
	var rad = 6.0 + t * 16.0
	marker_node.draw_set_transform(click_marker_pos, 0.0, Vector2(1.0, 0.55))
	marker_node.draw_arc(Vector2.ZERO, rad, 0.0, TAU, 24, Color(click_marker_color.r, click_marker_color.g, click_marker_color.b, t), 2.5)
	marker_node.draw_circle(Vector2.ZERO, 3.0 * t, click_marker_color)
	marker_node.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
