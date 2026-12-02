extends CharacterBody2D

const Actions = preload("res://2d/action_system.gd")
const SetupHelper = preload("res://2d/hero_setup.gd")
const Motor = preload("res://2d/hero_motor.gd")
const StatsHelper = preload("res://2d/hero_stats.gd")
const CombatDB = preload("res://2d/combat_2d_db.gd")
const MeleeSwingScript = preload("res://2d/melee_swing_2d.gd")

const DASH_SPEED: float = 850.0
const DASH_DURATION: float = 0.16
const DASH_COOLDOWN: float = 1.2

var level: int = 1
var xp: int = 0
var max_xp: int = 100
var reputation: int = 0
var stats: Dictionary = StatsHelper.create_default()

var hp: float = 115.0
var max_hp: float = 115.0
var mp: float = 100.0
var max_mp: float = 100.0
var armor: int = 1
var attack_damage: float = 21.0
var move_speed: float = 270.0
var attack_cooldown_max: float = 0.36
var xp_mult: float = 1.0
var gather_bonus: int = 0

var facing_dir: float = 1.0
var last_move_dir: Vector2 = Vector2.RIGHT
var walk_time: float = 0.0
var auto_attack_enabled: bool = true
var is_talking: bool = false

var attack_timer: float = 0.0
var attack_cd_timer: float = 0.0
var combo_step: int = 0
var combo_window_timer: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown: float = 0.0
var dash_vector: Vector2 = Vector2.ZERO
var invuln_timer: float = 0.0

var rts_order_type: String = ""
var rts_target_pos: Vector2 = Vector2.INF

var resources: Dictionary = {"wood": 1000, "stone": 1000, "gold": 1000, "cows": 0, "lasso": 50}
var tools: Dictionary = {"axe": false, "pickaxe": false}
var gear: Dictionary = {"sword_lvl": 1, "armor_lvl": 1}

@onready var joystick = get_tree().root.find_child("Joystick", true, false)
@onready var world = get_parent()

var controls: Node
var cam_ctrl: Node
var base_mgr: Node2D
var enemy_mgr: Node2D
var unit_mgr: Node2D
var loot_mgr: Node2D
var ui_mgr: CanvasLayer

func _ready():
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 16.0
	collision.shape = shape
	add_child(collision)
	_sync_derived_stats()
	SetupHelper.init_all(self)

func _sync_derived_stats():
	StatsHelper.recalculate(self)
	max_mp = 80.0 + stats["int"] * 20.0
	mp = min(mp, max_mp)
	armor = gear["armor_lvl"] + int(stats["agi"] / 3)

func gain_xp(amount: int):
	xp += int(round(amount * xp_mult))
	while xp >= max_xp:
		xp -= max_xp
		level += 1
		max_xp = int(max_xp * 1.45)
		stats["points"] += 2
		_sync_derived_stats()
		hp = max_hp
		mp = max_mp

func set_rts_order(order_type: String, target_pos: Vector2):
	if is_talking: return
	rts_order_type = order_type
	rts_target_pos = target_pos

func _physics_process(delta: float):
	Motor.step(self, delta)

func _on_attack_pressed():
	if is_talking or attack_cd_timer > 0.0: return
	combo_step = (combo_step % 3) + 1
	var cfg = CombatDB.STEPS[combo_step - 1]
	attack_timer = cfg["duration"]
	attack_cd_timer = cfg["duration"] * 0.85
	combo_window_timer = CombatDB.COMBO_WINDOW
	if combo_step == 3:
		combo_step = 0

	var aim = last_move_dir.normalized() if last_move_dir.length() > 0.01 else Vector2(facing_dir, 0)
	if abs(aim.x) > 0.05:
		facing_dir = 1.0 if aim.x > 0.0 else -1.0

	if world:
		var swing = Node2D.new()
		swing.set_script(MeleeSwingScript)
		swing.z_index = 12
		world.add_child(swing)
		swing.setup(self, world, aim, cfg)

func _on_harvest_pressed():
	pass

func _on_throw_lasso():
	if is_talking: return
	if resources["lasso"] > 0 and world and world.wildlife_mgr:
		collect_resource("lasso", -1)
		world.wildlife_mgr.throw_lasso(global_position + Vector2(0, -10), last_move_dir)

func _on_dash_pressed():
	if is_talking or dash_cooldown > 0.0 or dash_timer > 0.0: return
	if mp < 15.0: return
	mp -= 15.0
	rts_order_type = ""
	dash_timer = DASH_DURATION
	dash_cooldown = DASH_COOLDOWN
	invuln_timer = DASH_DURATION + 0.08
	dash_vector = last_move_dir
	if abs(dash_vector.x) > 0.1:
		facing_dir = 1.0 if dash_vector.x > 0.0 else -1.0
	if world and world.combat_fx:
		world.combat_fx.spawn_dash_ghost(global_position, facing_dir)

func _on_build_fence():
	Actions.try_build("fence", global_position + Vector2(facing_dir * 45.0, 0), self, base_mgr)

func _on_build_camp():
	Actions.try_build("camp", global_position + Vector2(facing_dir * 55.0, 0), self, base_mgr)

func _on_build_tower():
	Actions.try_build("tower", global_position + Vector2(facing_dir * 60.0, 0), self, base_mgr)

func _on_build_forge():
	Actions.try_build("forge", global_position + Vector2(facing_dir * 65.0, 0), self, base_mgr)

func _on_hire_worker():
	if resources["gold"] >= 4 and unit_mgr:
		collect_resource("gold", -4)
		unit_mgr.spawn_worker(global_position + Vector2(-facing_dir * 40.0, 20.0))

func buy_tool(_tool_name: String, _cost: int) -> bool:
	return false

func upgrade_gear(part: String) -> bool:
	if part == "sword":
		var cost = gear["sword_lvl"] * 3
		if resources["stone"] >= cost and resources["gold"] >= cost:
			collect_resource("stone", -cost)
			collect_resource("gold", -cost)
			gear["sword_lvl"] += 1
			_sync_derived_stats()
			return true
	elif part == "armor":
		var s_cost = gear["armor_lvl"] * 3
		var g_cost = gear["armor_lvl"] * 2
		if resources["stone"] >= s_cost and resources["gold"] >= g_cost:
			collect_resource("stone", -s_cost)
			collect_resource("gold", -g_cost)
			gear["armor_lvl"] += 1
			_sync_derived_stats()
			hp = max_hp
			return true
	return false

func collect_resource(type: String, count: int):
	if type == "tree": resources["wood"] += count
	elif type == "stone": resources["stone"] += count
	elif type == "gold": resources["gold"] += count
	elif type == "cow": resources["cows"] += count
	elif type == "lasso": resources["lasso"] += count
	_refresh_ui()

func _refresh_ui():
	if ui_mgr:
		ui_mgr.update_ui(resources, tools)
