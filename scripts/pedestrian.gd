extends CharacterBody3D

signal interacted(target_id: String, response: String)

const CHARACTER_VISUAL_SCRIPT := preload("res://scripts/character_visual.gd")

@export var character_name := "Passing Resident"
@export var character_id := "pedestrian"
@export var walk_speed := 1.15
@export var pause_duration := 1.4
@export var route: PackedVector3Array = PackedVector3Array()
@export var crossing_signal_controller: Node
@export var crossing_waypoint_indices := PackedInt32Array()

var conversations := 0
var waypoint_index := 0
var pause_remaining := 0.0
var body_color := Color(0.32, 0.36, 0.39)
var social_encounter_remaining := 0.0
var social_focus_position := Vector3.ZERO
var crossing_active := false
var crossing_waiting := false

func _ready() -> void:
	add_to_group("talkable")
	add_to_group("pedestrian_actor")
	var appearance := CHARACTER_VISUAL_SCRIPT.new()
	appearance.name = "CharacterAppearance"
	appearance.set("clothing_color", body_color)
	var skin_tone: Color = [Color(0.73,0.56,0.43), Color(0.61,0.43,0.32), Color(0.82,0.68,0.54), Color(0.48,0.34,0.27)][posmod(character_id.hash() >> 3, 4)]
	var hair_tone: Color = [Color(0.10,0.075,0.055), Color(0.28,0.19,0.12), Color(0.48,0.39,0.25), Color(0.20,0.20,0.19)][posmod(character_id.hash() >> 5, 4)]
	appearance.set("skin_color", skin_tone)
	appearance.set("hair_color", hair_tone)
	appearance.set("hat_style", abs(character_id.hash()) % 4)
	appearance.set("accessory_color", Color(0.58, 0.43, 0.25))
	add_child(appearance)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	var name_tag := Label3D.new()
	name_tag.text = character_name
	name_tag.position.y = 2.42
	name_tag.font_size = 20
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(name_tag)
	if route.size() > 1:
		global_position = route[0]
		waypoint_index = 1

func _physics_process(delta: float) -> void:
	if social_encounter_remaining > 0.0:
		social_encounter_remaining = maxf(0.0, social_encounter_remaining - delta)
		var focus := social_focus_position
		focus.y = global_position.y
		var toward := focus - global_position
		if toward.length_squared() > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(toward.x, toward.z), minf(1.0, delta * 4.0))
		velocity = Vector3.ZERO
		return
	if route.size() < 2:
		velocity = Vector3.ZERO
		return
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		velocity = Vector3.ZERO
		return
	if crossing_waypoint_indices.has(waypoint_index):
		if not _pedestrians_may_cross():
			crossing_waiting = true
			velocity = Vector3.ZERO
			return
		crossing_waiting = false
		crossing_active = true
	var target := route[waypoint_index]
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var offset := flat_target - global_position
	if offset.length() <= 0.28:
		if crossing_active:
			crossing_active = false
		waypoint_index = (waypoint_index + 1) % route.size()
		pause_remaining = 0.35 if crossing_waypoint_indices.has((waypoint_index - 1 + route.size()) % route.size()) else pause_duration
		var next_target := route[waypoint_index]
		var next_direction := Vector3(next_target.x - global_position.x, 0, next_target.z - global_position.z)
		if next_direction.length_squared() > 0.01:
			look_at(global_position + next_direction, Vector3.UP)
		velocity = Vector3.ZERO
		return
	var direction := offset.normalized()
	velocity = direction * walk_speed
	move_and_slide()
	look_at(global_position + direction, Vector3.UP)

func _pedestrians_may_cross() -> bool:
	return crossing_signal_controller != null and crossing_signal_controller.has_method("pedestrians_may_cross") and crossing_signal_controller.call("pedestrians_may_cross")

func begin_social_encounter(focus_position: Vector3, duration: float) -> void:
	social_encounter_remaining = maxf(social_encounter_remaining, duration)
	social_focus_position = focus_position
	pause_remaining = maxf(pause_remaining, duration)

func interact() -> String:
	conversations += 1
	var response := "%s: " % character_name
	if conversations == 1:
		response += "Nice evening for a walk. The neighborhood feels a little livelier today."
	else:
		response += "Take care. I should get back to my walk."
	interacted.emit(character_id, response)
	return response
