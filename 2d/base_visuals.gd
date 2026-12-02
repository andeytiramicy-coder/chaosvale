extends Node2D

var base_mgr: Node2D

func _process(_delta):
	if base_mgr and not base_mgr.structures.is_empty():
		queue_redraw()

func _draw():
	if not base_mgr:
		return
	var font = ThemeDB.fallback_font
	for s in base_mgr.structures:
		var p = s["pos"]
		var prog = clampf(s.get("progress", 1.0), 0.0, 1.0)
		var b_type = s["type"]
		
		# 1. Каменный фундамент / стройплощадка (появляется с 0%)
		var fw = 48.0 if b_type == "castle" else (30.0 if b_type in ["barracks", "tavern", "forge"] else 20.0)
		draw_rect(Rect2(p.x - fw, p.y - 6, fw * 2.0, 10), Color(0.32, 0.28, 0.24))
		
		# 2. Поэтапное возведение снизу вверх ("кубик за кубиком" по мере роста prog!)
		match b_type:
			"fence": _draw_staged_fence(p, prog)
			"camp": _draw_staged_camp(p, prog)
			"tower": _draw_staged_tower(p, prog)
			"forge": _draw_staged_house(p, prog, 48.0, 32.0, Color(0.35, 0.30, 0.30), Color(0.65, 0.20, 0.12), true)
			"house": _draw_staged_house(p, prog, 42.0, 30.0, Color.BURLYWOOD, Color.ROYAL_BLUE, false)
			"tavern": _draw_staged_house(p, prog, 54.0, 34.0, Color(0.68, 0.45, 0.24), Color.DARK_ORANGE, true)
			"barracks": _draw_staged_house(p, prog, 60.0, 36.0, Color.SLATE_GRAY, Color.CRIMSON, false)
			"castle": _draw_staged_castle(p, prog)
			
		# 3. Деревянные строительные леса и шкала процентов, пока здание не готово
		if prog < 1.0:
			var h_scaff = 55.0 if b_type == "castle" else 36.0
			draw_line(p + Vector2(-fw + 2, 0), p + Vector2(-fw + 2, -h_scaff * prog), Color.PERU, 2.0)
			draw_line(p + Vector2(fw - 2, 0), p + Vector2(fw - 2, -h_scaff * prog), Color.PERU, 2.0)
			if prog > 0.35:
				draw_line(p + Vector2(-fw, -h_scaff * 0.4), p + Vector2(fw, -h_scaff * 0.4), Color.PERU, 2.0)
			
			var stage_txt = "%d%%" % int(prog * 100.0)
			if b_type == "castle":
				var st_num = 1 if prog < 0.34 else (2 if prog < 0.67 else 3)
				stage_txt = "Этап %d/3 (%d%%)" % [st_num, int(prog * 100.0)]
			draw_rect(Rect2(p.x - 24, p.y - h_scaff - 18, 48, 6), Color.BLACK)
			draw_rect(Rect2(p.x - 23, p.y - h_scaff - 17, 46.0 * prog, 4), Color.DEEP_SKY_BLUE)
			draw_string(font, p + Vector2(-45, -h_scaff - 22), stage_txt, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, Color.CYAN)

func _draw_staged_fence(p: Vector2, prog: float):
	var h = 22.0 * prog
	draw_rect(Rect2(p.x - 14, p.y - h, 5, h), Color(0.55, 0.34, 0.14))
	draw_rect(Rect2(p.x + 9, p.y - h, 5, h), Color(0.55, 0.34, 0.14))
	if prog >= 0.4:
		draw_rect(Rect2(p.x - 16, p.y - 10, 32, 5), Color(0.68, 0.44, 0.20))
	if prog >= 0.8:
		draw_rect(Rect2(p.x - 16, p.y - 18, 32, 5), Color(0.75, 0.50, 0.24))

func _draw_staged_camp(p: Vector2, prog: float):
	draw_circle(p, 16.0 * prog, Color(0.28, 0.22, 0.18))
	if prog >= 0.45:
		draw_line(p + Vector2(-11, 3), p + Vector2(11, -3), Color.SADDLE_BROWN, 3.5)
		draw_line(p + Vector2(-11, -3), p + Vector2(11, 3), Color.SADDLE_BROWN, 3.5)
	if prog >= 1.0:
		draw_circle(p + Vector2(0, -3), 9.0, Color.ORANGE_RED)
		draw_circle(p + Vector2(0, -3), 4.5, Color.YELLOW)

func _draw_staged_tower(p: Vector2, prog: float):
	var wall_prog = clampf(prog / 0.75, 0.0, 1.0)
	var h = 44.0 * wall_prog
	draw_rect(Rect2(p.x - 14, p.y - h, 28, h), Color.LIGHT_SLATE_GRAY)
	# Ряды каменной кладки ("кубик за кубиком")
	for row in range(8, int(h), 9):
		draw_line(p + Vector2(-14, -row), p + Vector2(14, -row), Color.DARK_SLATE_GRAY, 1.5)
	if prog >= 0.75:
		var top_t = (prog - 0.75) / 0.25
		draw_rect(Rect2(p.x - 18, p.y - 44 - 10 * top_t, 36, 10 * top_t), Color.SLATE_GRAY)

func _draw_staged_house(p: Vector2, prog: float, w: float, h: float, wall_col: Color, roof_col: Color, has_fire: bool):
	# Этап 1 (0..65%): стены растут снизу вверх по рядам
	var wall_t = clampf(prog / 0.65, 0.0, 1.0)
	var cur_h = h * wall_t
	draw_rect(Rect2(p.x - w * 0.5, p.y - cur_h, w, cur_h), wall_col)
	for row in range(7, int(cur_h), 8):
		draw_line(p + Vector2(-w * 0.5, -row), p + Vector2(w * 0.5, -row), wall_col.darkened(0.22), 1.5)
	if wall_t > 0.5:
		draw_rect(Rect2(p.x - 6, p.y - 15, 12, 15), Color(0.22, 0.12, 0.05))
		
	# Этап 2 (65..100%): возведение крыши
	if prog > 0.65:
		var roof_t = (prog - 0.65) / 0.35
		var rh = 18.0 * roof_t
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(-w * 0.56, -h),
			p + Vector2(0, -h - rh),
			p + Vector2(w * 0.56, -h)
		]), roof_col)
	if prog >= 1.0 and has_fire:
		draw_circle(p + Vector2(w * 0.25, -8), 5.0, Color.ORANGE)

func _draw_staged_castle(p: Vector2, prog: float):
	# ЭТАП 1 (0..33%): Мощный каменный фундамент и цоколь
	var s1 = clampf(prog / 0.33, 0.0, 1.0)
	draw_rect(Rect2(p.x - 44, p.y - 18 * s1, 88, 18 * s1), Color(0.35, 0.37, 0.42))
	
	# ЭТАП 2 (33..67%): Главная цитадель, ворота и стены
	if prog > 0.33:
		var s2 = clampf((prog - 0.33) / 0.34, 0.0, 1.0)
		var ch = 36.0 * s2
		draw_rect(Rect2(p.x - 36, p.y - 18 - ch, 72, ch), Color.LIGHT_SLATE_GRAY)
		for row in range(24, int(18 + ch), 9):
			draw_line(p + Vector2(-36, -row), p + Vector2(36, -row), Color.SLATE_GRAY, 1.5)
		draw_rect(Rect2(p.x - 11, p.y - 24, 22, 24), Color(0.24, 0.14, 0.06))
		
	# ЭТАП 3 (67..100%): Угловые башни, зубцы и королевское знамя
	if prog > 0.67:
		var s3 = clampf((prog - 0.67) / 0.33, 0.0, 1.0)
		var th = 68.0 * s3
		draw_rect(Rect2(p.x - 46, p.y - th, 18, th), Color.SLATE_GRAY)
		draw_rect(Rect2(p.x + 28, p.y - th, 18, th), Color.SLATE_GRAY)
		if prog >= 0.98:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-48, -68), p + Vector2(-37, -82), p + Vector2(-26, -68)]), Color.CRIMSON)
			draw_colored_polygon(PackedVector2Array([p + Vector2(26, -68), p + Vector2(37, -82), p + Vector2(48, -68)]), Color.CRIMSON)
			draw_line(p + Vector2(0, -54), p + Vector2(0, -78), Color.GOLD, 3.0)
			draw_colored_polygon(PackedVector2Array([p + Vector2(1, -78), p + Vector2(22, -72), p + Vector2(1, -66)]), Color.ROYAL_BLUE)
