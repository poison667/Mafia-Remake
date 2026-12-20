extends CharacterBody3D

signal dialogue_started(text: String)
signal journal_toggle_requested

const CHARACTER_VISUAL_SCRIPT := preload("res://scripts/character_visual.gd")

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var jump_velocity := 6.0
@export var mouse_sensitivity := 0.0018
@export var ground_acceleration := 24.0
@export var ground_friction := 28.0
var spring_arm: SpringArm3D
var base_fov := 72.0
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D

func _ready() -> void:
	_build_body()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	visual = CHARACTER_VISUAL_SCRIPT.new()
	visual.name = "PlayerAppearance"
	visual.set("clothing_color", Color(0.16, 0.20, 0.25))
	visual.set("hair_color", Color(0.10, 0.085, 0.07))
	add_child(visual)
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.current = true
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 4.6
	spring_arm.margin = 0.18
	spring_arm.collision_mask = 1
	camera_pivot.add_child(spring_arm)
	camera.position = Vector3(0.58, 0.12, 0)
	camera.fov = base_fov
	spring_arm.add_child(camera)
	camera.look_at(global_position + Vector3(0, 1.45, -4.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.1, 0.8)
	if event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("journal"):
		journal_toggle_requested.emit()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if camera == null:
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	var target_fov := base_fov + (3.0 if speed > walk_speed + 0.3 else 0.0)
	camera.fov = lerpf(camera.fov, target_fov, delta * 3.0)

func _try_interact() -> void:
	var origin := camera.global_position
	var target := origin + (-camera.global_transform.basis.z * 3.5)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider := hit.get("collider") as Node
	if collider != null and collider.is_in_group("talkable") and collider.has_method("interact"):
		dialogue_started.emit(collider.call("interact"))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if direction:
		velocity.x = move_toward(velocity.x, direction.x * speed, ground_acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, ground_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, ground_friction * delta)
	move_and_slide()
