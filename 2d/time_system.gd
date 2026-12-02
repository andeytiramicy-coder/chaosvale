extends Node

const SEASONS = ["Весна", "Лето", "Осень", "Зима"]
const DAYS_PER_SEASON: int = 30
const SEC_PER_GAME_HOUR: float = 12.0

var hour: int = 8
var minute: int = 0
var day: int = 1
var season_idx: int = 0
var year: int = 1142
var _accum: float = 0.0

var tint_node: CanvasModulate
var world_ref: Node2D

func setup(world: Node2D):
	world_ref = world
	tint_node = CanvasModulate.new()
	tint_node.color = Color.WHITE
	world_ref.add_child(tint_node)
	_update_lighting()

func _process(delta: float):
	if not world_ref:
		return
	_accum += delta
	var total_game_mins = (_accum / SEC_PER_GAME_HOUR) * 60.0
	if total_game_mins >= 1.0:
		var add_mins = int(total_game_mins)
		_accum -= (float(add_mins) / 60.0) * SEC_PER_GAME_HOUR
		advance_minutes(add_mins)

func advance_minutes(mins: int):
	minute += mins
	while minute >= 60:
		minute -= 60
		_on_hour_passed()
	_update_lighting()

func advance_hours(hrs: int):
	for _i in range(hrs):
		_on_hour_passed()
	_update_lighting()

func _on_hour_passed():
	hour += 1
	if world_ref and world_ref.has_method("on_game_hour_tick"):
		world_ref.on_game_hour_tick()
	if hour >= 24:
		hour = 0
		day += 1
		if day > DAYS_PER_SEASON:
			day = 1
			season_idx += 1
			if season_idx >= SEASONS.size():
				season_idx = 0
				year += 1

func get_day_period() -> String:
	if hour >= 5 and hour < 11:
		return "Утро"
	elif hour >= 11 and hour < 17:
		return "День"
	elif hour >= 17 and hour < 21:
		return "Вечер"
	return "Ночь"

func get_season_name() -> String:
	return SEASONS[season_idx]

func get_clock_text() -> String:
	return "%s • %02d:%02d" % [get_day_period(), hour, minute]

func get_date_text() -> String:
	return "День %d, %s • %d г. Эпохи Стальных Знамен" % [day, get_season_name(), year]

func _update_lighting():
	if not tint_node:
		return
	if world_ref and world_ref.structure_mgr and world_ref.structure_mgr.is_inside_building():
		tint_node.color = Color.WHITE
		return
		
	var t = float(hour) + float(minute) / 60.0
	var c_night = Color(0.36, 0.42, 0.64)
	var c_dawn = Color(1.0, 0.84, 0.76)
	var c_day = Color(1.0, 1.0, 0.98)
	var c_dusk = Color(1.0, 0.72, 0.56)
	
	# Лёгкий сезонный оттенок воздуха (зима холоднее, осень золотистее)
	var season_tint = Color.WHITE
	if season_idx == 2: season_tint = Color(1.02, 0.96, 0.88)
	elif season_idx == 3: season_tint = Color(0.90, 0.95, 1.05)
	
	var base_c = c_day
	if t < 5.0:
		base_c = c_night
	elif t < 7.0:
		base_c = c_night.lerp(c_dawn, (t - 5.0) / 2.0)
	elif t < 10.0:
		base_c = c_dawn.lerp(c_day, (t - 7.0) / 3.0)
	elif t < 17.0:
		base_c = c_day
	elif t < 19.5:
		base_c = c_day.lerp(c_dusk, (t - 17.0) / 2.5)
	elif t < 21.5:
		base_c = c_dusk.lerp(c_night, (t - 19.5) / 2.0)
	else:
		base_c = c_night
		
	tint_node.color = base_c * season_tint
