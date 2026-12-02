extends Node2D

var selected: Dictionary = {}

func set_selected(sel: Dictionary):
	selected = sel
	queue_redraw()

func _process(_delta: float):
	if not selected.is_empty():
		queue_redraw()

func _draw():
	if selected.is_empty():
		return
		
	var cat = selected.get("category", "")
	var ref = selected.get("ref")
	if ref == null:
		return
		
	var pos = Vector2.ZERO
	var ring_col = Color.LIME_GREEN
	var rad = 18.0
	
	if cat == "hero":
		if not is_instance_valid(ref): return
		pos = ref.global_position
		ring_col = Color.LIME_GREEN
		rad = 21.0
	elif cat == "worker":
		pos = ref["pos"]
		ring_col = Color.LIME_GREEN
		rad = 17.0
	elif cat == "enemy":
		pos = ref["pos"]
		ring_col = Color.RED
		rad = 22.0 if ref.get("type") == "orc" else 17.0
	elif cat == "animal":
		pos = ref["pos"]
		ring_col = Color.LIME_GREEN if ref.get("tamed", false) else Color.YELLOW
		rad = 18.0 if ref.get("type") == "cow" else 14.0
	elif cat == "inhabitant":
		pos = ref["pos"]
		ring_col = Color.RED if selected["struct"]["hostile"] else Color.YELLOW
		rad = 15.0
		
	draw_set_transform(pos + Vector2(0, 3), 0.0, Vector2(1.0, 0.55))
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 28, Color(0, 0, 0, 0.7), 4.0)
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 28, ring_col, 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
