extends RefCounted

static var cache: Dictionary = {}

static func get_tex(kind: String) -> ImageTexture:
	if cache.is_empty():
		_bake_all()
	return cache.get(kind)

static func _bake_all():
	cache["tree"] = _bake_tree()
	cache["pine"] = _bake_pine()
	cache["cactus"] = _bake_cactus()
	cache["stone"] = _bake_rock(false)
	cache["gold"] = _bake_rock(true)
	cache["mountain"] = _bake_mountain()

static func _make_img(w: int = 64, h: int = 64) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img

static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color):
	var x0 = max(0, int(cx - rx))
	var x1 = min(img.get_width() - 1, int(cx + rx))
	var y0 = max(0, int(cy - ry))
	var y1 = min(img.get_height() - 1, int(cy + ry))
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			var nx = (x - cx) / rx
			var ny = (y - cy) / ry
			if nx * nx + ny * ny <= 1.0:
				img.set_pixel(x, y, col)

static func _add_outline(img: Image, outline_col: Color):
	var w = img.get_width()
	var h = img.get_height()
	var copy = img.duplicate()
	for x in range(1, w - 1):
		for y in range(1, h - 1):
			if copy.get_pixel(x, y).a < 0.5:
				if copy.get_pixel(x - 1, y).a > 0.8 or copy.get_pixel(x + 1, y).a > 0.8 or copy.get_pixel(x, y - 1).a > 0.8 or copy.get_pixel(x, y + 1).a > 0.8:
					img.set_pixel(x, y, outline_col)

static func _bake_tree() -> ImageTexture:
	var img = _make_img()
	# Ствол с корой
	img.fill_rect(Rect2i(28, 36, 8, 18), Color(0.32, 0.18, 0.08))
	img.fill_rect(Rect2i(29, 36, 3, 18), Color(0.45, 0.27, 0.13))
	# Многослойная крона с тенью и солнечным бликом
	_ellipse(img, 32, 26, 20, 17, Color(0.11, 0.30, 0.10))
	_ellipse(img, 24, 29, 13, 11, Color(0.13, 0.34, 0.11))
	_ellipse(img, 40, 29, 13, 11, Color(0.10, 0.27, 0.09))
	_ellipse(img, 31, 22, 16, 13, Color(0.18, 0.46, 0.15))
	_ellipse(img, 28, 17, 11, 8, Color(0.28, 0.60, 0.21))
	_add_outline(img, Color(0.06, 0.12, 0.05))
	# Мягкая тень на земле (добавляем после контура, чтобы контур не обводил тень)
	_ellipse(img, 35, 54, 17, 6, Color(0, 0, 0, 0.28))
	return ImageTexture.create_from_image(img)

static func _bake_pine() -> ImageTexture:
	var img = _make_img()
	img.fill_rect(Rect2i(29, 42, 6, 13), Color(0.26, 0.14, 0.06))
	for tier in range(3):
		var top_y = 6 + tier * 10
		var h = 18
		var half_w = 10 + tier * 5
		for dy in range(h):
			var span = int(float(dy) / h * half_w)
			for dx in range(-span, span + 1):
				var col = Color(0.08, 0.25, 0.13) if dx > 1 else Color(0.14, 0.38, 0.19)
				img.set_pixel(32 + dx, top_y + dy, col)
	_add_outline(img, Color(0.04, 0.11, 0.06))
	_ellipse(img, 35, 55, 16, 5, Color(0, 0, 0, 0.28))
	return ImageTexture.create_from_image(img)

static func _bake_cactus() -> ImageTexture:
	var img = _make_img()
	img.fill_rect(Rect2i(27, 16, 10, 38), Color(0.18, 0.48, 0.16))
	img.fill_rect(Rect2i(29, 16, 4, 38), Color(0.28, 0.64, 0.22))
	img.fill_rect(Rect2i(19, 24, 8, 6), Color(0.18, 0.48, 0.16))
	img.fill_rect(Rect2i(19, 18, 5, 8), Color(0.24, 0.56, 0.19))
	img.fill_rect(Rect2i(37, 29, 8, 6), Color(0.18, 0.48, 0.16))
	img.fill_rect(Rect2i(40, 22, 5, 9), Color(0.24, 0.56, 0.19))
	_add_outline(img, Color(0.06, 0.16, 0.05))
	_ellipse(img, 34, 54, 13, 5, Color(0, 0, 0, 0.25))
	return ImageTexture.create_from_image(img)

static func _bake_rock(is_gold: bool) -> ImageTexture:
	var img = _make_img()
	_ellipse(img, 32, 40, 18, 13, Color(0.32, 0.34, 0.38))
	_ellipse(img, 29, 36, 14, 10, Color(0.48, 0.51, 0.56))
	_ellipse(img, 26, 33, 8, 5, Color(0.62, 0.65, 0.70))
	if is_gold:
		_ellipse(img, 25, 38, 4, 3, Color(0.96, 0.76, 0.12))
		_ellipse(img, 37, 41, 4, 3, Color(1.0, 0.86, 0.25))
		_ellipse(img, 31, 32, 3, 2, Color(1.0, 0.96, 0.65))
	_add_outline(img, Color(0.12, 0.13, 0.16))
	_ellipse(img, 34, 52, 17, 5, Color(0, 0, 0, 0.26))
	return ImageTexture.create_from_image(img)

static func _bake_mountain() -> ImageTexture:
	var img = _make_img()
	for dy in range(48):
		var span = int(float(dy) / 48.0 * 28.0)
		for dx in range(-span, span + 1):
			var col = Color(0.24, 0.26, 0.32) if dx > 2 else Color(0.36, 0.39, 0.46)
			if dy < 16:
				col = Color(0.94, 0.97, 1.0) if dx <= 1 else Color(0.76, 0.82, 0.90)
			img.set_pixel(32 + dx, 8 + dy, col)
	_add_outline(img, Color(0.10, 0.11, 0.15))
	return ImageTexture.create_from_image(img)
