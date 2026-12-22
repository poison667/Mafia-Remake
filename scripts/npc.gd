extends StaticBody3D

signal interacted(target_id: String, response: String)

const CHARACTER_VISUAL_SCRIPT := preload("res://scripts/character_visual.gd")

@export var character_name := "Local Resident"
@export var character_id := "resident"
@export_multiline var greeting := "Good evening. The neighborhood has been changing lately."
var conversations := 0
var _look_scan_remaining := 0.0

func _ready() -> void:
	add_to_group("talkable")
	add_to_group("named_character")
	var appearance := CHARACTER_VISUAL_SCRIPT.new()
	appearance.name = "CharacterAppearance"
	var hue := float(abs(character_id.hash()) % 100) / 100.0
	appearance.set("clothing_color", Color.from_hsv(hue, 0.30, 0.43 + float(abs(character_id.hash()) % 3) * 0.055))
	var skin_tone: Color = [Color(0.73,0.56,0.43), Color(0.61,0.43,0.32), Color(0.82,0.68,0.54), Color(0.48,0.34,0.27)][posmod(character_id.hash() >> 3, 4)]
	var hair_tone: Color = [Color(0.10,0.075,0.055), Color(0.28,0.19,0.12), Color(0.48,0.39,0.25), Color(0.20,0.20,0.19)][posmod(character_id.hash() >> 5, 4)]
	appearance.set("skin_color", skin_tone)
	appearance.set("hair_color", hair_tone)
	appearance.set("hat_style", abs(character_id.hash()) % 4)
	appearance.set("accessory_color", Color(0.60, 0.43, 0.22))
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
	tag.position.y = 2.42
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 24
	add_child(tag)

func _process(delta: float) -> void:
	_look_scan_remaining -= delta
	if _look_scan_remaining > 0.0:
		return
	_look_scan_remaining = 0.22
	var players := get_tree().get_nodes_in_group("player_character")
	if players.is_empty():
		return
	var player_actor := players[0] as Node3D
	if player_actor == null:
		return
	var target := player_actor.global_position
	target.y = global_position.y
	if global_position.distance_squared_to(target) < 49.0 and global_position.distance_squared_to(target) > 0.04:
		var direction := target - global_position
		var target_yaw := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, delta * 5.5)

func interact() -> String:
	conversations += 1
	var response := ""
	var social_managers := get_tree().get_nodes_in_group("social_manager")
	if not social_managers.is_empty() and social_managers[0].has_method("get_character_response"):
		response = social_managers[0].get_character_response(character_id, greeting, conversations, global_position)
	if response.is_empty():
		if conversations == 1:
			response = "%s: %s" % [character_name, greeting]
		else:
			response = "%s: Good to see you again. Keep your eyes open around here." % character_name
	interacted.emit(character_id, response)
	return response
