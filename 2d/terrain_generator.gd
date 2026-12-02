extends RefCounted

var height_noise = FastNoiseLite.new()
var moisture_noise = FastNoiseLite.new()
var resource_noise = FastNoiseLite.new()

func _init():
	randomize()
	var base_seed = randi()
	
	height_noise.seed = base_seed
	height_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	height_noise.frequency = 0.012
	height_noise.fractal_octaves = 4
	
	moisture_noise.seed = base_seed + 4242
	moisture_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	moisture_noise.frequency = 0.015
	
	resource_noise.seed = base_seed + 9999
	resource_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	resource_noise.frequency = 0.09

func get_height(wx: int, wy: int) -> float:
	var raw = height_noise.get_noise_2d(wx, wy)
	# Жестко фиксируем береговую линию на старте:
	# wx <= -2: всегда океан; wx от -1 до 3: песчаный пляж; дальше: плавный переход в материк
	if wx <= -2:
		return clampf(-0.26 + float(wx + 2) * 0.05 + raw * 0.06, -1.0, -0.20)
	elif wx <= 3:
		var t = float(wx + 1) / 4.0
		return lerpf(-0.15, -0.06, t) + raw * 0.02
	else:
		var blend = clampf(float(wx - 3) / 14.0, 0.0, 1.0)
		var inland = clampf(raw + 0.14, -0.16, 1.0)
		return lerpf(-0.05, inland, blend)

func get_moisture(wx: int, wy: int) -> float:
	return moisture_noise.get_noise_2d(wx, wy)

func get_resource_noise(wx: int, wy: int) -> float:
	return resource_noise.get_noise_2d(wx, wy)

func get_biome_id(h: float, m: float) -> String:
	if h < -0.18:
		return "ocean"
	elif h < -0.05:
		return "beach"
	elif h < 0.34:
		if m < -0.24:
			return "desert"
		elif m > 0.26:
			return "swamp"
		elif m > 0.02:
			return "forest"
		else:
			return "plains"
	elif h < 0.56:
		return "highlands"
	else:
		return "snow_peaks"

func get_smooth_biome_color(h: float, m: float) -> Color:
	var deep_ocean = Color(0.06, 0.18, 0.42)
	var shallow_water = Color(0.14, 0.38, 0.68)
	var beach_sand = Color(0.84, 0.76, 0.52)
	var plains_grass = Color(0.32, 0.58, 0.24)
	var forest_grass = Color(0.18, 0.42, 0.16)
	var desert_sand = Color(0.90, 0.74, 0.36)
	var swamp_mud = Color(0.24, 0.31, 0.19)
	var highland_rock = Color(0.45, 0.44, 0.47)
	var snow_peak = Color(0.92, 0.95, 0.98)
	
	if h < -0.18:
		var t = clampf((h + 0.65) / 0.47, 0.0, 1.0)
		return deep_ocean.lerp(shallow_water, t)
	elif h < -0.05:
		var t = clampf((h + 0.18) / 0.13, 0.0, 1.0)
		return shallow_water.lerp(beach_sand, t)
	elif h < 0.34:
		var base_col = plains_grass
		if m < 0.0:
			var t_dry = clampf(-m / 0.35, 0.0, 1.0)
			base_col = plains_grass.lerp(desert_sand, t_dry)
		else:
			var t_wet = clampf(m / 0.35, 0.0, 1.0)
			base_col = plains_grass.lerp(forest_grass, clampf(t_wet * 1.4, 0.0, 1.0))
			if m > 0.18:
				var t_swamp = clampf((m - 0.18) / 0.22, 0.0, 1.0)
				base_col = base_col.lerp(swamp_mud, t_swamp)
		if h < 0.02:
			var t_beach = clampf((h + 0.05) / 0.07, 0.0, 1.0)
			return beach_sand.lerp(base_col, t_beach)
		elif h > 0.24:
			var t_rock = clampf((h - 0.24) / 0.10, 0.0, 1.0)
			return base_col.lerp(highland_rock, t_rock)
		return base_col
	elif h < 0.56:
		var t = clampf((h - 0.34) / 0.22, 0.0, 1.0)
		return highland_rock.lerp(snow_peak, t * 0.45)
	else:
		var t = clampf((h - 0.56) / 0.16, 0.0, 1.0)
		return highland_rock.lerp(snow_peak, 0.45 + t * 0.55)

func get_terrain_mult_by_biome(h: float, m: float) -> float:
	var biome = get_biome_id(h, m)
	match biome:
		"ocean": return 0.45
		"beach": return 0.92
		"plains", "forest": return 1.0
		"desert": return 0.85
		"swamp": return 0.65
		"highlands": return 0.78
		"snow_peaks": return 0.0
	return 1.0
