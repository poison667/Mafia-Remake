extends CharacterBody3D

signal interacted(target_id: String, response: String)

@export var character_name := "Passing Resident"
@export var character_id := "pedestrian"
@export var walk_speed := 1.15
@export var pause_duration := 1.4
@export var route: PackedVector3Array = PackedVector3Array()

var conversations := 0
var waypoint_index := 0
var pause_remaining := 0.0
var body_color := Color(0.32, 0.36, 0.39)

func _ready() -> void:
	add_to_group("talkable")
	_build_appearance()
	if route.size() > 1:
		global_position = route[0]
		waypoint_index = 1

func _physics_process(delta: float) -> void:
	if route.size() < 2:
		velocity = Vector3.ZERO
		return
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		velocity = Vector3.ZERO
		return

	var target := route[waypoint_index]
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var offset := flat_target - global_position
	if offset.length() <= 0.28:
		waypoint_index = (waypoint_index + 1) % route.size()
		pause_remaining = pause_duration
		velocity = Vector3.ZERO
		return

	var direction := offset.normalized()
	velocity = direction * walk_speed
	move_and_slide()
	look_at(global_position + direction, Vector3.UP)

func interact() -> String:
	conversations += 1
	var response := "%s: " % character_name
	if conversations == 1:
		response += "Nice evening for a walk. The neighborhood feels a little livelier today."
	else:
		response += "Take care. I should get back to my walk."
	interacted.emit(character_id, response)
	return response

func _build_appearance() -> void:
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.29
	torso_mesh.height = 1.45
	torso.mesh = torso_mesh
	torso.position.y = 0.78
	var clothing := StandardMaterial3D.new()
	clothing.albedo_color = body_color
	torso.material_override = clothing
	add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.2
	head_mesh.height = 0.4
	head.mesh = head_mesh
	head.position.y = 1.62
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.66, 0.49, 0.37)
	head.material_override = skin
	add_child(head)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	var name_tag := Label3D.new()
	name_tag.text = character_name
	name_tag.position.y = 2.05
	name_tag.font_size = 22
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(name_tag)
