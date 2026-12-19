extends StaticBody3D

signal interacted(message: String)

@export var item_id := "item"
@export var item_name := "Shop Item"
@export var item_price := 5
@export_multiline var item_description := "A useful neighborhood purchase."

var shop_manager: Node

func _ready() -> void:
	add_to_group("talkable")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 2.8, 1.0)
	collision.shape = shape
	collision.position.y = 1.4
	add_child(collision)
	var tag := Label3D.new()
	tag.text = "%s  $%d\nE  PURCHASE" % [item_name, item_price]
	tag.position.y = 2.1
	tag.font_size = 22
	tag.modulate = Color(0.97, 0.86, 0.68)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(tag)

func interact() -> String:
	if shop_manager == null:
		return "The shop register is not responding."
	var message: String = shop_manager.purchase(item_id, item_name, item_price, item_description)
	interacted.emit(message)
	return message
