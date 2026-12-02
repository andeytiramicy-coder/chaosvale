extends RefCounted

static var cache: Dictionary = {}

static func get_building_tex(b_type: String, w: float, h: float, wall_col: Color, roof_col: Color, hostile: bool, banner_col: Color) -> ImageTexture:
	var key = "%s_%d_%d_%s_%s" % [b_type, int(w), int(h), str(hostile), banner_col.to_html(false)]
	if not cache.has(key):
		cache[key] = _bake_house(b_type, int(w), int(h), wall_col, roof_col, hostile, banner_col)
	return cache[key]

static func _px(img: Image, x: int, y: int, w: int, h: int, col: Color):
	img.fill_rect(Rect2i(x * 2, y * 2, w * 2, h * 2), col)

static func _bake_house(b_type: String, w_in: int, h_in: int, wall_col: Color, roof_col: Color, hostile: bool, banner_col: Color) -> ImageTexture:
	var w = max(24, w_in / 2)
	var h = max(22, h_in / 2)
	var pad = 16
	var iw = w + pad * 2
	var ih = int(h * 1.45) + pad
	
	var img = Image.create(iw * 2, ih * 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(b_type + str(w))
	var out = Color(0.07, 0.05, 0.04)
	var base_y = ih - 6
	var wall_h = int(h * 0.60)
	var roof_h = int(h * 0.58)
	var x0 = pad
	var y_top = base_y - wall_h
	
	for sy in range(base_y - wall_h / 2, base_y + 3):
		var shift = int((base_y - sy) * 0.45)
		_px(img, x0 + 3 + shift, sy, w + 4, 1, Color(0, 0, 0, 0.28))
		
	_px(img, x0 - 1, base_y - 3, w + 2, 3, Color(0.28, 0.30, 0.34))
	
	for py in range(y_top, base_y - 3):
		var is_seam = ((py - y_top) % 4 == 0)
		for px in range(x0, x0 + w):
			var n = rng.randf_range(-0.04, 0.04)
			var c = wall_col.darkened(0.28) if is_seam else wall_col
			if px > x0 + w / 2:
				c = c.darkened(0.12)
			_px(img, px, py, 1, 1, _t(c, n))
		if (py - y_top) % 4 == 2:
			_px(img, x0 - 2, py - 1, 2, 2, wall_col.lightened(0.22))
			_px(img, x0 + w, py - 1, 2, 2, wall_col.darkened(0.10))
			
	if not hostile:
		var ch_x = x0 + int(w * 0.72)
		var ch_y = y_top - roof_h + 2
		_px(img, ch_x, ch_y, 5, 10, Color(0.50, 0.22, 0.18))
		_px(img, ch_x - 1, ch_y, 7, 2, Color(0.32, 0.14, 0.12))
		_px(img, ch_x + 1, ch_y - 3, 3, 2, Color(0.90, 0.92, 0.96, 0.65))
		_px(img, ch_x + 3, ch_y - 6, 4, 2, Color(0.90, 0.92, 0.96, 0.40))
		
	var over = 4
	var rw = w + over * 2
	var rx0 = x0 - over
	for dy in range(roof_h):
		var t = float(dy) / float(max(1, roof_h))
		var inset = int((1.0 - t) * (rw * 0.40))
		var row_y = y_top - roof_h + dy
		var is_tile = (dy % 3 == 0)
		for px in range(rx0 + inset, rx0 + rw - inset):
			var n = rng.randf_range(-0.045, 0.045)
			var rc = roof_col.darkened(0.26) if is_tile else roof_col
			if px > rx0 + rw / 2:
				rc = rc.darkened(0.14)
			if dy < 2:
				rc = roof_col.lightened(0.25)
			_px(img, px, row_y, 1, 1, _t(rc, n))
			
	var dx = x0 + w / 2 - 4
	var dy_door = base_y - 11
	_px(img, dx - 2, base_y - 2, 12, 2, Color(0.36, 0.22, 0.10))
	_px(img, dx, dy_door, 8, 10, Color(0.24, 0.13, 0.06))
	_px(img, dx + 1, dy_door + 1, 6, 8, Color(0.36, 0.20, 0.09))
	_px(img, dx + 5, dy_door + 4, 1, 1, Color.GOLD)
	
	var win_col = Color(1.0, 0.24, 0.14) if hostile else Color(1.0, 0.88, 0.42)
	if w >= 28:
		for wx_off in [int(w * 0.20), int(w * 0.80)]:
			var wx = x0 + wx_off - 3
			var wy = y_top + int(wall_h * 0.28)
			_px(img, wx - 2, wy, 2, 6, roof_col.darkened(0.15))
			_px(img, wx + 6, wy, 2, 6, roof_col.darkened(0.15))
			_px(img, wx, wy, 6, 6, win_col)
			_px(img, wx + 2, wy, 1, 6, out)
			_px(img, wx, wy + 2, 6, 1, out)
			
	_px(img, x0 + 2, base_y - 6, 4, 5, Color(0.48, 0.28, 0.12))
	_px(img, x0 + 2, base_y - 5, 4, 1, Color.DARK_SLATE_GRAY)
	
	if b_type in ["townhall", "mage_tower", "war_tent", "barracks", "castle"]:
		var fx = x0 + w / 2
		var fy = y_top - roof_h - 9
		_px(img, fx, fy, 1, 10, Color.GOLD)
		_px(img, fx + 1, fy + 1, 7, 5, banner_col)
		
	_add_outline(img, out)
	return ImageTexture.create_from_image(img)

static func _t(c: Color, d: float) -> Color:
	return Color(clampf(c.r + d, 0.0, 1.0), clampf(c.g + d, 0.0, 1.0), clampf(c.b + d, 0.0, 1.0), c.a)

static func _add_outline(img: Image, out: Color):
	var w = img.get_width()
	var h = img.get_height()
	var copy = img.duplicate()
	for x in range(2, w - 2):
		for y in range(2, h - 2):
			if copy.get_pixel(x, y).a < 0.4:
				if copy.get_pixel(x - 2, y).a > 0.85 or copy.get_pixel(x + 2, y).a > 0.85 or copy.get_pixel(x, y - 2).a > 0.85 or copy.get_pixel(x, y + 2).a > 0.85:
					img.set_pixel(x, y, out)
