extends RefCounted

const FightControlsScript = preload("res://2d/fight_controls.gd")
const CameraControllerScript = preload("res://2d/camera_controller.gd")
const BaseManagerScript = preload("res://2d/base_manager.gd")
const EnemyManagerScript = preload("res://2d/enemy_manager.gd")
const UnitManagerScript = preload("res://2d/unit_manager.gd")
const LootManagerScript = preload("res://2d/loot_manager.gd")
const UIManagerScript = preload("res://2d/ui_manager.gd")
const HeroVisualsScript = preload("res://2d/hero_visuals.gd")
const ShipwreckIntroScript = preload("res://2d/shipwreck_intro.gd")

static func init_all(hero: CharacterBody2D):
	var world = hero.world
	hero.global_position = Vector2(16, 0)
	
	hero.controls = Node.new()
	hero.controls.set_script(FightControlsScript)
	hero.add_child(hero.controls)
	hero.controls.setup(hero, hero.joystick)
	
	var cam = hero.find_child("Camera2D", true, false)
	if cam:
		hero.cam_ctrl = Node.new()
		hero.cam_ctrl.set_script(CameraControllerScript)
		hero.add_child(hero.cam_ctrl)
		hero.cam_ctrl.setup(cam)
	
	var visuals = Node2D.new()
	visuals.set_script(HeroVisualsScript)
	visuals.hero_ref = hero
	hero.add_child(visuals)
	
	hero.base_mgr = Node2D.new()
	hero.base_mgr.set_script(BaseManagerScript)
	hero.enemy_mgr = Node2D.new()
	hero.enemy_mgr.set_script(EnemyManagerScript)
	hero.unit_mgr = Node2D.new()
	hero.unit_mgr.set_script(UnitManagerScript)
	hero.loot_mgr = Node2D.new()
	hero.loot_mgr.set_script(LootManagerScript)
	
	hero.base_mgr.hero_ref = hero
	hero.base_mgr.enemy_mgr = hero.enemy_mgr
	hero.enemy_mgr.hero_ref = hero
	hero.enemy_mgr.world_ref = world
	hero.enemy_mgr.base_mgr = hero.base_mgr
	hero.unit_mgr.hero_ref = hero
	hero.unit_mgr.world_ref = world
	hero.unit_mgr.enemy_mgr = hero.enemy_mgr
	hero.loot_mgr.hero_ref = hero
	world.loot_mgr = hero.loot_mgr
	
	world.add_child.call_deferred(hero.loot_mgr)
	world.add_child.call_deferred(hero.base_mgr)
	world.add_child.call_deferred(hero.enemy_mgr)
	world.add_child.call_deferred(hero.unit_mgr)
	
	hero.ui_mgr = CanvasLayer.new()
	hero.ui_mgr.set_script(UIManagerScript)
	world.add_child.call_deferred(hero.ui_mgr)
	hero.ui_mgr.setup.call_deferred(hero)
	
	var intro = Node2D.new()
	intro.set_script(ShipwreckIntroScript)
	world.add_child.call_deferred(intro)
	intro.setup.call_deferred(hero)
