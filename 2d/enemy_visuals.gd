extends Node2D

const Painter = preload("res://2d/model_painter.gd")

var enemy_mgr: Node2D

func _process(_delta):
	if enemy_mgr:
		queue_redraw()

func _draw():
	if not enemy_mgr:
		return
		
	for e in enemy_mgr.enemies:
		var p = e["pos"]
		var m_type = e.get("type", "goblin")
		var bob = abs(sin(e["anim"])) * 3.0
		var step = sin(e["anim"]) * 5.0
		var f = e["facing"]
		var out = Color(0.08, 0.06, 0.07)
		
		draw_set_transform(p + Vector2(5, 4), 0.0, Vector2(1.0, 0.48))
		draw_circle(Vector2.ZERO, 16.0 if m_type == "orc" else 13.0, Color(0, 0, 0, 0.34))
		draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2(f, 1.0))
		
		if m_type == "orc":
			_draw_orc(step, out)
		elif m_type == "goblin":
			_draw_goblin(step, out)
		elif m_type == "skeleton":
			_draw_skeleton(step, out)
		elif m_type == "murloc":
			_draw_murloc(step, out)
			
		if e.get("hurt_flash", 0.0) > 0.0:
			draw_circle(Vector2(0, -18), 16.0 if m_type == "orc" else 12.0, Color(1, 1, 1, 0.65))

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		
		var top_y = -46 if m_type == "orc" else -37
		if e.get("state", "") == "aggro":
			draw_rect(Rect2(p.x - 1.5, p.y + top_y - 13, 3, 7), Color.RED)
			draw_circle(p + Vector2(0, top_y - 3), 1.8, Color.RED)
			
		var bar_w = 34.0 if m_type == "orc" else 24.0
		draw_rect(Rect2(p.x - bar_w / 2.0, p.y + top_y, bar_w, 4), Color.DARK_RED)
		draw_rect(Rect2(p.x - bar_w / 2.0, p.y + top_y, bar_w * clampf(e["hp"] / e["max_hp"], 0.0, 1.0), 4), Color.CRIMSON)

func _draw_orc(step: float, out: Color):
	# Массивные сапоги и поножи орка
	Painter.draw_boot_leg(self, Vector2(-4, -9), Vector2(-5 - step, -1), Color(0.24, 0.15, 0.09))
	Painter.draw_boot_leg(self, Vector2(4, -9), Vector2(5 + step, -1), Color(0.30, 0.19, 0.11))
	# Широкий мускулистый торс с кожаными ремнями и стальной бляхой
	Painter.draw_armor_torso(self, 12.0, 9.0, -28.0, -9.0, Color(0.34, 0.44, 0.20), Color(0.45, 0.24, 0.12))
	draw_line(Vector2(-10, -27), Vector2(8, -11), Color(0.38, 0.18, 0.08), 3.0)
	draw_circle(Vector2(-1, -19), 3.5, Color.SILVER)
	# Шипастый железный наплечник
	draw_circle(Vector2(-4, -25), 6.5, Color.DARK_SLATE_GRAY)
	draw_arc(Vector2(-4, -25), 6.5, 0, TAU, 14, out, 1.5)
	draw_colored_polygon(PackedVector2Array([Vector2(-7, -30), Vector2(-11, -37), Vector2(-3, -31)]), Color.LIGHT_GRAY)
	# Голова орка с рогатым шлемом, красными глазами и белыми клыками
	draw_circle(Vector2(1, -34), 8.5, out)
	draw_circle(Vector2(1, -34), 7.2, Color(0.40, 0.52, 0.22))
	draw_arc(Vector2(1, -36), 7.6, PI, TAU, 14, Color.SLATE_GRAY, 4.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -40), Vector2(-8, -48), Vector2(-1, -41)]), Color.IVORY)
	draw_circle(Vector2(5, -35), 1.8, Color.ORANGE_RED)
	# Нижняя челюсть и два белых клыка вверх
	draw_colored_polygon(PackedVector2Array([Vector2(4, -30), Vector2(6, -34), Vector2(7, -30)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(7, -30), Vector2(9, -34), Vector2(10, -30)]), Color.WHITE)
	# Тяжёлая двуручная секира
	draw_line(Vector2(8, -14), Vector2(22, -32), Color(0.35, 0.18, 0.08), 3.5)
	draw_colored_polygon(PackedVector2Array([Vector2(17, -26), Vector2(26, -36), Vector2(28, -24), Vector2(19, -21)]), Color.LIGHT_SLATE_GRAY)
	draw_polyline(PackedVector2Array([Vector2(17, -26), Vector2(26, -36), Vector2(28, -24), Vector2(19, -21)]), out, 1.5, true)

func _draw_goblin(step: float, out: Color):
	Painter.draw_boot_leg(self, Vector2(-3, -7), Vector2(-4 - step, -1), Color(0.28, 0.20, 0.10))
	Painter.draw_boot_leg(self, Vector2(3, -7), Vector2(4 + step, -1), Color(0.34, 0.24, 0.12))
	Painter.draw_armor_torso(self, 7.5, 6.0, -20.0, -7.0, Color(0.45, 0.26, 0.12), Color(0.25, 0.35, 0.15))
	# Голова с длинными острыми ушами и крючковатым носом
	draw_colored_polygon(PackedVector2Array([Vector2(-5, -27), Vector2(-15, -31), Vector2(-5, -23)]), Color.YELLOW_GREEN)
	draw_circle(Vector2(0, -26), 6.8, out)
	draw_circle(Vector2(0, -26), 5.6, Color.YELLOW_GREEN)
	draw_colored_polygon(PackedVector2Array([Vector2(5, -26), Vector2(10, -24), Vector2(5, -23)]), Color.YELLOW_GREEN.darkened(0.1))
	draw_circle(Vector2(3, -27), 1.6, Color.RED)
	# Круглый деревянный щит с бляхой
	draw_circle(Vector2(-6, -14), 6.0, Color.SADDLE_BROWN)
	draw_arc(Vector2(-6, -14), 6.0, 0, TAU, 14, out, 1.5)
	draw_circle(Vector2(-6, -14), 2.0, Color.SILVER)
	# Зазубренный ятаган
	draw_colored_polygon(PackedVector2Array([Vector2(6, -14), Vector2(18, -22), Vector2(15, -17), Vector2(7, -12)]), Color.LIGHT_GRAY)

func _draw_skeleton(step: float, out: Color):
	Painter.draw_boot_leg(self, Vector2(-3, -8), Vector2(-4 - step, -1), Color.IVORY)
	Painter.draw_boot_leg(self, Vector2(3, -8), Vector2(4 + step, -1), Color.IVORY)
	# Рёбра и рваный тёмно-синий плащ
	Painter.draw_cape(self, step, 0.5, Color(0.18, 0.22, 0.38))
	draw_rect(Rect2(-6, -21, 12, 13), Color(0.15, 0.16, 0.22))
	for ry in [-19, -15, -11]:
		draw_line(Vector2(-5, ry), Vector2(5, ry), Color.IVORY, 2.0)
	draw_circle(Vector2(0, -27), 6.8, out)
	draw_circle(Vector2(0, -27), 5.6, Color.LIGHT_STEEL_BLUE)
	draw_circle(Vector2(3, -28), 1.7, Color.CRIMSON)
	draw_line(Vector2(6, -14), Vector2(20, -18), Color.WHITE, 2.2)

func _draw_murloc(step: float, out: Color):
	Painter.draw_boot_leg(self, Vector2(-3, -7), Vector2(-4 - step, -1), Color.DARK_TURQUOISE)
	Painter.draw_boot_leg(self, Vector2(3, -7), Vector2(4 + step, -1), Color.MEDIUM_TURQUOISE)
	# Спинной плавник-гребень
	draw_colored_polygon(PackedVector2Array([Vector2(-6, -21), Vector2(-14, -27), Vector2(-11, -18), Vector2(-14, -13), Vector2(-6, -11)]), Color.ORANGE)
	Painter.draw_armor_torso(self, 7.5, 6.5, -20.0, -7.0, Color.DARK_TURQUOISE, Color.AQUA)
	draw_circle(Vector2(1, -26), 6.8, out)
	draw_circle(Vector2(1, -26), 5.6, Color.MEDIUM_TURQUOISE)
	draw_circle(Vector2(4, -27), 2.0, Color.YELLOW)
	# Трезубец
	draw_line(Vector2(7, -6), Vector2(7, -30), Color.BURLYWOOD, 2.2)
	draw_line(Vector2(4, -30), Vector2(10, -30), Color.AQUA, 2.0)
	draw_line(Vector2(4, -30), Vector2(4, -35), Color.AQUA, 1.8)
	draw_line(Vector2(7, -30), Vector2(7, -36), Color.AQUA, 1.8)
	draw_line(Vector2(10, -30), Vector2(10, -35), Color.AQUA, 1.8)
