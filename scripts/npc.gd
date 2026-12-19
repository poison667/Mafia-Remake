extends StaticBody3D

signal interacted(target_id: String, response: String)

const CHARACTER_VISUAL_SCRIPT := preload("res://scripts/character_visual.gd")

@export var character_name := "Local Resident"
@export var character_id := "resident"
@export_multiline var greeting := "Good evening. The neighborhood has been changing lately."
var conversations := 0

func _ready() -> void:
	add_to_group("talkable")
	var appearance := CHARACTER_VISUAL_SCRIPT.new()
	appearance.name = "CharacterAppearance"
	var hue := float(abs(character_id.hash()) % 100) / 100.0
	appearance.set("clothing_color", Color.from_hsv(hue, 0.28, 0.48))
	add_child(appearance)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	var tag := Label3D.new()
	tag.text = character_name
	tag.position.y = 2.12
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 24
	add_child(tag)

func interact() -> String:
	conversations += 1
	var response := ""
	var social_managers := get_tree().get_nodes_in_group("social_manager")
	if not social_managers.is_empty() and social_managers[0].has_method("get_character_response"):
		response = social_managers[0].get_character_response(character_id, greeting, conversations)
	if response.is_empty():
		if conversations == 1:
			response = "%s: %s" % [character_name, greeting]
		else:
			response = "%s: Good to see you again. Keep your eyes open around here." % character_name
	interacted.emit(character_id, response)
	return response
