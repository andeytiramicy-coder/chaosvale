extends Node2D

const StructuresScript = preload("res://2d/structures.gd")
const MerchantScript = preload("res://2d/merchant_npc.gd")
const ShopDialogScript = preload("res://2d/shop_dialog.gd")

var hero_ref: Node2D
var ui_mgr: CanvasLayer

func _ready():
	var structures = Node2D.new()
	structures.set_script(StructuresScript)
	add_child(structures)
	
	var merchant = Node2D.new()
	merchant.set_script(MerchantScript)
	merchant.position = Vector2(28, -10)
	merchant.hero_ref = hero_ref
	add_child(merchant)
	
	var dialog = Node2D.new()
	dialog.set_script(ShopDialogScript)
	merchant.add_child(dialog)
	dialog.setup(hero_ref)
	merchant.dialog_ui = dialog
