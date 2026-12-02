extends Control

const RingScript = preload("res://2d/selection_ring.gd")
const Picker = preload("res://2d/unit_picker.gd")
const StatsDialogScript = preload("res://2d/stats_dialog.gd")
const BuildPlacerScript = preload("res://2d/build_placement.gd")
const BaseDB = preload("res://2d/base_db.gd")
const DialogueBoxScript = preload("res://2d/dialogue_box.gd")
const Layout = preload("res://2d/inspector_layout.gd")

var hero_ref: Node2D
var world_ref: Node2D
var ring_node: Node2D
var stats_dialog: Control
var build_placer: Node2D
var dialogue_box: Panel
var ui: Dictionary = {}

var selected: Dictionary = {}
var _is_ready: bool = false
var worker_build_page: int = 0

func setup(hero: Node2D, world: Node2D):
	hero_ref = hero
	world_ref = world
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	ring_node = Node2D.new()
	ring_node.set_script(RingScript)
	ring_node.z_index = -2
	world_ref.add_child.call_deferred(ring_node)
	
	build_placer = Node2D.new()
	build_placer.set_script(BuildPlacerScript)
	world_ref.add_child.call_deferred(build_placer)
	
	stats_dialog = Control.new()
	stats_dialog.set_script(StatsDialogScript)
	add_child(stats_dialog)
	stats_dialog.setup(hero_ref)
	
	await get_tree().process_frame
	ui = Layout.build_hud(self, hero_ref, _on_grid_btn)
	
	dialogue_box = Panel.new()
	dialogue_box.set_script(DialogueBoxScript)
	ui["hud"].add_child(dialogue_box)
	dialogue_box.setup(hero_ref)
	
	_is_ready = true
	select_hero()

func toggle_stats():
	if stats_dialog: stats_dialog.toggle()

func select_hero():
	if hero_ref and _is_ready:
		_apply_selection({"category": "hero", "ref": hero_ref})

func clear_selection():
	select_hero()

func _apply_selection(sel: Dictionary):
	if not _is_ready: return
	var old_ref = selected.get("ref")
	var new_ref = sel.get("ref")
	var same_unit = (typeof(old_ref) == typeof(new_ref) and old_ref == new_ref)
	selected = sel
	if not same_unit:
		worker_build_page = 0
	if ui.has("portrait"): ui["portrait"].set_target(sel["category"], sel["ref"], sel.get("struct"))
	if ring_node: ring_node.set_selected(sel)
	Layout.rebuild_buttons(ui, selected, hero_ref, worker_build_page)
	Layout.update_live_stats(ui, selected, hero_ref)

func try_select_at_world_pos(click_pos: Vector2) -> bool:
	if not _is_ready: return false
	if dialogue_box and dialogue_box.visible: return true
	if build_placer and build_placer.is_placing(): return true
	var pick = Picker.find_at_pos(click_pos, hero_ref, world_ref)
	if not pick.is_empty():
		_apply_selection(pick)
		return true
	return false

func _unhandled_input(event: InputEvent):
	if not _is_ready or selected.is_empty(): return
	if dialogue_box and dialogue_box.visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B and selected["category"] == "worker":
			worker_build_page = 1 if worker_build_page == 0 else 0
			Layout.rebuild_buttons(ui, selected, hero_ref, worker_build_page)
			get_viewport().set_input_as_handled()

func _process(_delta: float):
	if not _is_ready: return
	if selected.is_empty() or not Picker.is_valid(selected, hero_ref, world_ref):
		select_hero()
		return
	Layout.update_live_stats(ui, selected, hero_ref)

func _on_grid_btn(slot: int):
	if selected.is_empty(): return
	var cat = selected["category"]
	if cat == "hero":
		match slot:
			1: hero_ref.auto_attack_enabled = !hero_ref.auto_attack_enabled
			2: hero_ref.set_rts_order("", Vector2.INF)
			3: hero_ref._on_dash_pressed()
			4: hero_ref._on_throw_lasso()
			6: toggle_stats()
	elif cat == "worker":
		var w = selected["ref"]
		if worker_build_page == 0:
			match slot:
				1: hero_ref.auto_attack_enabled = !hero_ref.auto_attack_enabled
				2: w["manual_order"] = false
				3: worker_build_page = 1
				6:
					if hero_ref.unit_mgr: hero_ref.unit_mgr.upgrade_worker(w)
		else:
			if slot >= 1 and slot <= 4:
				var list = BaseDB.PAGE_1 if worker_build_page == 1 else BaseDB.PAGE_2
				build_placer.start_placing(list[slot - 1], w, hero_ref)
				worker_build_page = 0
			elif slot == 5:
				worker_build_page = 2 if worker_build_page == 1 else 1
			elif slot == 6:
				worker_build_page = 0
	Layout.rebuild_buttons(ui, selected, hero_ref, worker_build_page)
