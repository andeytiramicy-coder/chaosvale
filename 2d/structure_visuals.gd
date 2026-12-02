extends Node2D

const DB = preload("res://2d/structure_db.gd")
const Baker = preload("res://2d/building_baker.gd")
const Painter = preload("res://2d/model_painter.gd")

var structure_mgr: Node2D

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_delta):
	if structure_mgr and not structure_mgr.structures.is_empty():
		queue_redraw()

func _draw():
	if not structure_mgr:
		return
	var font = ThemeDB.fallback_font
	var hero = structure_mgr.world_ref.hero if structure_mgr.world_ref else null
	
	for s in structure_mgr.structures:
		var c = s["pos"]
		if hero and hero.global_position.distance_to(c) > 1350.0:
			continue
		var b_col = s["banner_color"]
		
		var ground_col = Color(0.26, 0.22, 0.24, 0.55) if s["hostile"] else Color(0.54, 0.44, 0.30, 0.65)
		draw_set_transform(c + Vector2(0, 18), 0.0, Vector2(1.45, 0.85))
		draw_circle(Vector2.ZERO, 130.0, ground_col)
		draw_circle(Vector2.ZERO, 86.0, ground_col.lightened(0.08))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		
		if not s["hostile"]:
			draw_circle(c + Vector2(0, 18), 16.0, Color(0.36, 0.36, 0.40))
			draw_circle(c + Vector2(0, 18), 10.0, Color(0.14, 0.36, 0.62))
		else:
			draw_circle(c + Vector2(0, 18), 18.0, Color(0.22, 0.14, 0.10))
			draw_circle(c + Vector2(0, 16), 9.0, Color.ORANGE_RED)
			
		for b in s["buildings"]:
			var cfg = DB.BUILDINGS[b["type"]]
			var p = b["pos"]
			var w = cfg["w"]
			var h = cfg["h"]
			var wall_col: Color = cfg.get("wall_col", Color(0.62, 0.44, 0.25))
			var roof_col: Color = cfg.get("roof_col", Color(0.65, 0.20, 0.14))
			var tex = Baker.get_building_tex(b["type"], w, h, wall_col, roof_col, s["hostile"], b_col)
			if tex:
				draw_texture(tex, p - Vector2(tex.get_width() * 0.5, tex.get_height() - 12))
				
		for u in s["inhabitants"]:
			_draw_inhabitant(u, b_col)
			
		var tag_col = Color.ORANGE_RED if s["hostile"] else Color.GOLD
		draw_string(font, c + Vector2(-95, -135), "%s [Ур.%d]" % [s["name"], s["level"]], HORIZONTAL_ALIGNMENT_CENTER, 190, 14, tag_col)
		if s["hp"] < s["max_hp"]:
			draw_rect(Rect2(c.x - 45, c.y - 128, 90, 6), Color.DARK_RED)
			draw_rect(Rect2(c.x - 45, c.y - 128, 90.0 * clampf(s["hp"] / s["max_hp"], 0.0, 1.0), 6), Color.ORANGE_RED)
			
	if not structure_mgr.nearby_building.is_empty():
		var door = structure_mgr.nearby_building["pos"] + Vector2(0, 16)
		draw_rect(Rect2(door.x - 62, door.y + 8, 124, 20), Color(0.05, 0.07, 0.12, 0.85))
		draw_string(font, door + Vector2(-60, 22), "[E] Войти в дом", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color.GOLD)

func _draw_inhabitant(u: Dictionary, faction_col: Color):
	var p = u["pos"]
	var bob = abs(sin(u["anim"])) * 2.5
	var step = sin(u["anim"]) * 4.5
	var f = u["facing"]
	var role = u["role"]
	var out = Color(0.08, 0.07, 0.09)
	
	draw_set_transform(p + Vector2(4, 3), 0.0, Vector2(1.0, 0.48))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.30))
	draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2(f, 1.0))
	
	Painter.draw_boot_leg(self, Vector2(-3, -8), Vector2(-3 - step, -2), Color(0.28, 0.18, 0.10))
	Painter.draw_boot_leg(self, Vector2(3, -8), Vector2(3 + step, -2), Color(0.34, 0.22, 0.12))
	
	var tunic = faction_col if role in ["guard", "arcane_guard", "brute_guard"] else faction_col.darkened(0.22)
	Painter.draw_armor_torso(self, 7.5, 6.0, -21.0, -8.0, tunic, Color.GOLD if role in ["guard", "arcane_guard"] else Color.BURLYWOOD)
	
	draw_circle(Vector2(0, -27), 6.8, out)
	draw_circle(Vector2(0, -27), 5.6, Color.YELLOW_GREEN if role in ["brute_guard", "raider"] else Color.PEACH_PUFF)
	
	if role in ["guard", "arcane_guard"]:
		draw_arc(Vector2(0, -28), 6.2, PI, TAU, 12, Color.LIGHT_STEEL_BLUE, 3.0)
		draw_line(Vector2(6, -15), Vector2(18, -23), Color.WHITE, 2.2)
	elif role == "mage":
		draw_colored_polygon(PackedVector2Array([Vector2(-7, -30), Vector2(0, -43), Vector2(7, -30)]), Color.INDIGO)
		
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if u["hp"] < u["max_hp"]:
		draw_rect(Rect2(p.x - 13, p.y - 40, 26, 4), Color.DARK_RED)
		draw_rect(Rect2(p.x - 13, p.y - 40, 26.0 * clampf(u["hp"] / u["max_hp"], 0.0, 1.0), 4), Color.LIME_GREEN)
