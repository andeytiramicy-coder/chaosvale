extends Sprite2D

var chunk_coord: Vector2i
var chunk_size: int = 10
var tile_size: int = 32
var world_ref: Node2D

func _ready():
	centered = false
	_generate_texture()

func _generate_texture():
	var px_size = chunk_size * tile_size
	var img = Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(chunk_coord)
	var half = tile_size / 2
	
	for x in range(chunk_size):
		for y in range(chunk_size):
			var wx = chunk_coord.x * chunk_size + x
			var wy = chunk_coord.y * chunk_size + y
			var h = world_ref.get_height(wx, wy)
			var m = world_ref.get_moisture(wx, wy)
			var c_mid = world_ref.get_biome_color(h, m)
			var biome = world_ref.terrain.get_biome_id(h, m)
			
			# Мягко смешиваем цвет с 4 соседями, чтобы полностью убрать квадратную сетку!
			var c_l = c_mid.lerp(world_ref.get_biome_color(world_ref.get_height(wx - 1, wy), world_ref.get_moisture(wx - 1, wy)), 0.35)
			var c_r = c_mid.lerp(world_ref.get_biome_color(world_ref.get_height(wx + 1, wy), world_ref.get_moisture(wx + 1, wy)), 0.35)
			var c_u = c_mid.lerp(world_ref.get_biome_color(world_ref.get_height(wx, wy - 1), world_ref.get_moisture(wx, wy - 1)), 0.35)
			var c_d = c_mid.lerp(world_ref.get_biome_color(world_ref.get_height(wx, wy + 1), world_ref.get_moisture(wx, wy + 1)), 0.35)
			
			var rx0 = x * tile_size
			var ry0 = y * tile_size
			var shade = rng.randf_range(-0.015, 0.015)
			
			img.fill_rect(Rect2i(rx0, ry0, half, half), _tint(c_l.lerp(c_u, 0.5), shade))
			img.fill_rect(Rect2i(rx0 + half, ry0, half, half), _tint(c_r.lerp(c_u, 0.5), shade))
			img.fill_rect(Rect2i(rx0, ry0 + half, half, half), _tint(c_l.lerp(c_d, 0.5), shade))
			img.fill_rect(Rect2i(rx0 + half, ry0 + half, half, half), _tint(c_r.lerp(c_d, 0.5), shade))
			
			# Природные детали биомов (травинки, пена на волнах, мелкие камни)
			if biome == "beach" and h < -0.14:
				img.fill_rect(Rect2i(rx0 + 4, ry0 + 10, 12, 2), Color(0.94, 0.97, 1.0, 0.72))
				img.fill_rect(Rect2i(rx0 + 15, ry0 + 22, 10, 2), Color(0.94, 0.97, 1.0, 0.55))
			elif biome in ["plains", "forest"]:
				var blade = c_mid.lightened(0.22)
				for _g in range(4):
					var gx = rx0 + rng.randi_range(3, tile_size - 4)
					var gy = ry0 + rng.randi_range(4, tile_size - 3)
					img.set_pixel(gx, gy, blade)
					img.set_pixel(gx, gy - 1, blade)
					img.set_pixel(gx + 1, gy - 2, blade)
			elif biome == "highlands":
				var rx = rx0 + rng.randi_range(4, tile_size - 7)
				var ry = ry0 + rng.randi_range(4, tile_size - 7)
				img.fill_rect(Rect2i(rx, ry, 4, 2), c_mid.darkened(0.26))
				img.fill_rect(Rect2i(rx, ry - 1, 3, 1), c_mid.lightened(0.18))
				
	texture = ImageTexture.create_from_image(img)

func _tint(c: Color, d: float) -> Color:
	return Color(clampf(c.r + d, 0.0, 1.0), clampf(c.g + d, 0.0, 1.0), clampf(c.b + d, 0.0, 1.0), 1.0)
