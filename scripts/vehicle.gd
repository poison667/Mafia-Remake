extends CharacterBody3D

signal vehicle_message(text: String)

@export var acceleration := 11.0
@export var reverse_speed := 7.0
@export var forward_speed := 18.0
@export var steering_rate := 1.35
@export var coast_drag := 5.0

var driver: CharacterBody3D
var driving := false
var current_speed := 0.0
var vehicle_camera: Camera3D

func _ready() -> void:
	_build_vehicle()
	add_to_group("talkable")

func setup(player: CharacterBody3D) -> void:
	driver = player

func _build_vehicle() -> void:
	var body_mesh := MeshInstance3D.new()
	var body_box := BoxMesh.new()
	body_box.size = Vector3(2.0, 0.7, 4.0)
	body_mesh.mesh = body_box
	body_mesh.position.y = 0.72
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.16, 0.22, 0.28)
	body_mesh.material_override = paint
	add_child(body_mesh)

	var cabin := MeshInstance3D.new()
	var cabin_box := BoxMesh.new()
	cabin_box.size = Vector3(1.55, 0.72, 1.9)
	cabin.mesh = cabin_box
	cabin.position = Vector3(0, 1.38, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.18, 0.2)
	cabin.material_override = glass
	add_child(cabin)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.5, 4.0)
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	for side in [-1.0, 1.0]:
		for axle in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 1.02, 0.38, axle)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.035, 0.035, 0.04)
			wheel.material_override = rubber
			add_child(wheel)

	vehicle_camera = Camera3D.new()
	vehicle_camera.position = Vector3(0, 3.4, 7.5)
	vehicle_camera.rotation_degrees.x = -15
	add_child(vehicle_camera)

func interact() -> String:
	if driver == null:
		return "This car is not available right now."
	if driving:
		_exit_vehicle()
		return "You stepped out of the car."
	_enter_vehicle()
	return "You got into the car. WASD drives, Space brakes, and E exits."

func _enter_vehicle() -> void:
	driving = true
	current_speed = 0.0
	driver.set_physics_process(false)
	driver.set_process_unhandled_input(false)
	driver.visible = false
	driver.get_node("CollisionShape3D").set_deferred("disabled", true)
	var player_camera := driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if player_camera:
		player_camera.current = false
	vehicle_camera.current = true

func _exit_vehicle() -> void:
	driving = false
	current_speed = 0.0
	driver.global_position = global_position + global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	driver.velocity = Vector3.ZERO
	driver.visible = true
	driver.get_node("CollisionShape3D").set_deferred("disabled", false)
	driver.set_physics_process(true)
	driver.set_process_unhandled_input(true)
	vehicle_camera.current = false
	var player_camera := driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if player_camera:
		player_camera.current = true

func _unhandled_input(event: InputEvent) -> void:
	if not driving:
		return
	if event.is_action_pressed("interact"):
		_exit_vehicle()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * 0.0015)

func _physics_process(delta: float) -> void:
	if not driving:
		return
	var throttle := Input.get_axis("move_backward", "move_forward")
	var steering := Input.get_axis("move_left", "move_right")
	if throttle > 0.0:
		current_speed = move_toward(current_speed, forward_speed, acceleration * delta)
	elif throttle < 0.0:
		current_speed = move_toward(current_speed, -reverse_speed, acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, coast_drag * delta)
	if Input.is_action_pressed("jump"):
		current_speed = move_toward(current_speed, 0.0, 18.0 * delta)
	if absf(current_speed) > 0.25:
		var direction_sign := 1.0 if current_speed >= 0.0 else -1.0
		rotate_y(-steering * steering_rate * delta * direction_sign)
	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
