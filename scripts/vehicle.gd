extends CharacterBody3D

signal vehicle_message(text: String)
signal vehicle_status_changed(text: String)

@export var acceleration := 11.0
@export var reverse_speed := 7.0
@export var forward_speed := 18.0
@export var steering_rate := 1.35
@export var coast_drag := 5.0

var driver: CharacterBody3D
var driving := false
var current_speed := 0.0
var vehicle_camera: Camera3D
var camera_pivot: Node3D
var camera_spring_arm: SpringArm3D
var camera_yaw_offset := 0.0
var wheel_nodes: Array[MeshInstance3D] = []
var brake_lamp_material: StandardMaterial3D
var reverse_lamp_material: StandardMaterial3D
var headlight_left: SpotLight3D
var headlight_right: SpotLight3D
var headlights_on := false
var horn_player: AudioStreamPlayer3D
var status_refresh := 0.0
var steering_input_current := 0.0
var camera_roll_current := 0.0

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
	var chrome := _vehicle_material(Color(0.58, 0.57, 0.51), 0.72)

	# Open-frame cabin: roof, pillars and separate dark glazing preserve the sedan silhouette.
	var glass := _vehicle_material(Color(0.10, 0.16, 0.18), 0.08)
	for side in [-1.0, 1.0]:
		_add_vehicle_box("FrontPillar", Vector3(0.12, 0.78, 0.14), Vector3(side * 0.72, 1.43, -0.92), paint)
		_add_vehicle_box("RearPillar", Vector3(0.12, 0.78, 0.14), Vector3(side * 0.72, 1.43, 0.72), paint)
		_add_vehicle_box("SideWindow", Vector3(0.045, 0.48, 1.35), Vector3(side * 0.765, 1.45, -0.12), glass)
	_add_vehicle_box("FrontWindshield", Vector3(1.36, 0.55, 0.045), Vector3(0, 1.48, -0.96), glass)
	_add_vehicle_box("RearWindow", Vector3(1.34, 0.50, 0.045), Vector3(0, 1.47, 0.77), glass)
	_add_vehicle_box("Roof", Vector3(1.58, 0.14, 1.78), Vector3(0, 1.86, -0.10), paint)
	# Interior is deliberately simple, but visible through the separate glazing.
	var upholstery := _vehicle_material(Color(0.20, 0.12, 0.085))
	_add_vehicle_box("Dashboard", Vector3(1.42, 0.22, 0.34), Vector3(0, 1.20, -0.72), upholstery)
	_add_vehicle_box("FrontBenchSeat", Vector3(1.35, 0.22, 0.56), Vector3(0, 0.94, 0.30), upholstery)
	_add_vehicle_box("RearBenchSeat", Vector3(1.30, 0.22, 0.42), Vector3(0, 1.00, 0.68), upholstery)
	_add_vehicle_box("FrontSeatBack", Vector3(1.28, 0.52, 0.16), Vector3(0, 1.24, 0.52), upholstery)
	_add_vehicle_box("RearSeatBack", Vector3(1.28, 0.42, 0.15), Vector3(0, 1.25, 0.91), upholstery)
	for side in [-1.0, 1.0]:
		_add_vehicle_box("DoorCard", Vector3(0.08, 0.48, 1.32), Vector3(side * 0.70, 1.04, -0.08), upholstery)
		_add_vehicle_box("DoorArmrest", Vector3(0.12, 0.07, 0.65), Vector3(side * 0.72, 1.22, 0.05), chrome)
	_add_vehicle_box("DashboardFacia", Vector3(1.32, 0.12, 0.10), Vector3(0, 1.34, -0.86), chrome)
	for gauge_x in [-0.30, -0.08, 0.14, 0.36]:
		_add_vehicle_sphere("DashboardGauge", Vector3(0.13, 0.13, 0.035), Vector3(gauge_x, 1.34, -0.925), chrome)
	_add_vehicle_box("SteeringColumn", Vector3(0.10, 0.42, 0.10), Vector3(-0.43, 1.20, -0.52), chrome)
	var steering_wheel := _add_vehicle_sphere("SteeringWheel", Vector3(0.48, 0.08, 0.48), Vector3(-0.43, 1.42, -0.57), chrome)
	steering_wheel.rotation_degrees.x = 90

	# Distinct period-sedan silhouette: long hood, separate trunk, chrome bumpers and lamps.
	var headlamp := _vehicle_material(Color(0.92, 0.82, 0.57), 0.15, Color(0.75, 0.58, 0.27))
	_add_vehicle_box("LongHood", Vector3(1.82, 0.28, 1.18), Vector3(0, 0.93, -1.32), paint)
	_add_vehicle_box("Trunk", Vector3(1.82, 0.25, 0.82), Vector3(0, 0.94, 1.48), paint)
	_add_vehicle_box("FrontBumper", Vector3(2.08, 0.16, 0.16), Vector3(0, 0.47, -2.06), chrome)
	_add_vehicle_box("RearBumper", Vector3(2.08, 0.16, 0.16), Vector3(0, 0.47, 2.06), chrome)
	_add_vehicle_box("FrontGrille", Vector3(0.78, 0.34, 0.06), Vector3(0, 0.76, -2.045), chrome)
	for grille_x in [-0.27, -0.09, 0.09, 0.27]:
		_add_vehicle_box("GrilleSlat", Vector3(0.035, 0.29, 0.035), Vector3(grille_x, 0.76, -2.085), paint)
	_add_vehicle_box("GrilleDivider", Vector3(0.055, 0.34, 0.035), Vector3(0, 0.76, -2.09), chrome)
	_add_vehicle_box("FrontFenderLip", Vector3(0.12, 0.12, 1.05), Vector3(0, 0.91, -1.25), chrome)
	_add_vehicle_box("RearFenderLip", Vector3(0.12, 0.12, 1.05), Vector3(0, 0.91, 1.25), chrome)
	for side in [-1.0, 1.0]:
		_add_vehicle_sphere("Headlamp", Vector3(0.28, 0.22, 0.12), Vector3(side * 0.72, 0.86, -2.045), headlamp)
		_add_vehicle_box("RunningBoard", Vector3(0.12, 0.18, 1.65), Vector3(side * 1.02, 0.48, 0), chrome)
		_add_vehicle_box("DoorHandle", Vector3(0.22, 0.06, 0.05), Vector3(side * 0.79, 1.12, 0.18), chrome)
		_add_vehicle_box("SideMirror", Vector3(0.20, 0.12, 0.16), Vector3(side * 0.91, 1.48, -0.88), chrome)
		_add_vehicle_box("BeltlineTrim", Vector3(0.035, 0.055, 2.45), Vector3(side * 0.79, 1.18, 0.02), chrome)
		_add_vehicle_box("RearQuarterTrim", Vector3(0.035, 0.06, 0.58), Vector3(side * 0.79, 1.17, 1.27), chrome)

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
			wheel_nodes.append(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.035
			hub.mesh = hub_mesh
			hub.rotation_degrees.z = 90
			hub.position = Vector3(side * 1.145, 0.38, axle)
			hub.material_override = chrome
			add_child(hub)
			for lug_index in range(5):
				var lug_angle := TAU * float(lug_index) / 5.0
				var lug := _add_vehicle_sphere("WheelLug", Vector3(0.045, 0.045, 0.045), Vector3(side * 1.17, 0.38 + cos(lug_angle) * 0.115, axle + sin(lug_angle) * 0.115), chrome)

	headlight_left = SpotLight3D.new()
	headlight_right = SpotLight3D.new()
	for lamp in [headlight_left, headlight_right]:
		lamp.light_color = Color(1.0, 0.88, 0.66)
		lamp.light_energy = 1.5
		lamp.spot_range = 24.0
		lamp.spot_angle = 32.0
		lamp.position = Vector3(0.0, 0.9, -2.0)
		lamp.visible = false
		add_child(lamp)
	headlight_left.position.x = -0.65
	headlight_right.position.x = 0.65
	horn_player = AudioStreamPlayer3D.new()
	horn_player.name = "HornAudio"
	var horn_stream := AudioStreamWAV.new()
	horn_stream.format = AudioStreamWAV.FORMAT_16_BITS
	horn_stream.mix_rate = 22050
	horn_stream.stereo = false
	var horn_samples := PackedByteArray()
	for sample_index in range(4410):
		var sample_value := int(sin(TAU * 440.0 * float(sample_index) / 22050.0) * 9000.0)
		horn_samples.append(sample_value & 0xff)
		horn_samples.append((sample_value >> 8) & 0xff)
	horn_stream.data = horn_samples
	horn_player.stream = horn_stream
	add_child(horn_player)
	brake_lamp_material = _vehicle_material(Color(0.32, 0.035, 0.02), 0.05)
	reverse_lamp_material = _vehicle_material(Color(0.72, 0.70, 0.58), 0.05)
	for side in [-1.0, 1.0]:
		_add_vehicle_box("BrakeLamp", Vector3(0.30, 0.18, 0.07), Vector3(side * 0.70, 0.83, 2.045), brake_lamp_material)
		_add_vehicle_box("ReverseLamp", Vector3(0.20, 0.12, 0.07), Vector3(side * 0.42, 0.78, 2.05), reverse_lamp_material)
		_add_vehicle_box("TailLampBezel", Vector3(0.36, 0.23, 0.045), Vector3(side * 0.70, 0.83, 2.075), chrome)
		_add_vehicle_box("FrontLampBezel", Vector3(0.34, 0.27, 0.045), Vector3(side * 0.72, 0.86, -2.075), chrome)
	camera_pivot = Node3D.new()
	camera_pivot.name = "VehicleCameraPivot"
	camera_pivot.position = Vector3(0, 2.35, 0)
	add_child(camera_pivot)
	camera_spring_arm = SpringArm3D.new()
	camera_spring_arm.name = "VehicleCameraSpringArm"
	camera_spring_arm.spring_length = 7.2
	camera_spring_arm.margin = 0.22
	camera_spring_arm.collision_mask = 1
	camera_spring_arm.rotation_degrees.x = 12.0
	camera_pivot.add_child(camera_spring_arm)
	vehicle_camera = Camera3D.new()
	vehicle_camera.name = "VehicleCamera"
	vehicle_camera.position = Vector3(0.35, 0.08, 0)
	vehicle_camera.fov = 70
	camera_spring_arm.add_child(vehicle_camera)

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
	var player_camera := driver.find_child("Camera3D", true, false) as Camera3D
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
	var player_camera := driver.find_child("Camera3D", true, false) as Camera3D
	if player_camera:
		player_camera.current = true

func _unhandled_input(event: InputEvent) -> void:
	if not driving:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		if horn_player != null and not horn_player.playing:
			horn_player.play()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L:
		headlights_on = not headlights_on
		headlight_left.visible = headlights_on
		headlight_right.visible = headlights_on
		vehicle_message.emit("Headlights " + ("on." if headlights_on else "off."))
	elif event.is_action_pressed("interact"):
		_exit_vehicle()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		camera_spring_arm.spring_length = clampf(camera_spring_arm.spring_length - 0.45, 4.0, 9.0)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		camera_spring_arm.spring_length = clampf(camera_spring_arm.spring_length + 0.45, 4.0, 9.0)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_yaw_offset = clampf(camera_yaw_offset - event.relative.x * 0.0015, -1.25, 1.25)
		camera_pivot.rotation.y = camera_yaw_offset
		camera_pivot.rotation_degrees.x = clampf(camera_pivot.rotation_degrees.x - event.relative.y * 0.08, -2.0, 28.0)

func _physics_process(delta: float) -> void:
	if not driving:
		return
	status_refresh -= delta
	var braking := Input.is_action_pressed("jump")
	if brake_lamp_material != null:
		brake_lamp_material.emission_enabled = braking
		brake_lamp_material.emission = Color(1.0, 0.035, 0.01) if braking else Color.BLACK
		brake_lamp_material.emission_energy_multiplier = 1.8
	if reverse_lamp_material != null:
		reverse_lamp_material.emission_enabled = current_speed < -0.5
		reverse_lamp_material.emission = Color(0.65, 0.62, 0.48) if current_speed < -0.5 else Color.BLACK
		reverse_lamp_material.emission_energy_multiplier = 0.8
	for wheel in wheel_nodes:
		wheel.rotate_object_local(Vector3.UP, current_speed * delta / 0.38)
	if camera_pivot != null:
		var steering_look := Input.get_axis("move_left", "move_right") * 0.07
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, camera_yaw_offset + steering_look, delta * 3.0)
		vehicle_camera.fov = lerpf(vehicle_camera.fov, 70.0 + clampf(absf(current_speed) / forward_speed, 0.0, 1.0) * 4.0, delta * 2.5)
	if status_refresh <= 0.0:
		status_refresh = 0.2
		vehicle_status_changed.emit("VEHICLE  |  %d km/h  |  %s  |  MOUSE LOOK / WHEEL ZOOM" % [roundi(absf(current_speed) * 3.6), "LIGHTS ON" if headlights_on else "LIGHTS OFF"])
	var throttle := Input.get_axis("move_backward", "move_forward")
	var steering_target := Input.get_axis("move_left", "move_right")
	steering_input_current = move_toward(steering_input_current, steering_target, delta * 4.5)
	var steering := steering_input_current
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
		var speed_ratio := clampf(absf(current_speed) / forward_speed, 0.0, 1.0)
		var steering_scale := lerpf(1.0, 0.62, speed_ratio)
		rotate_y(-steering * steering_rate * steering_scale * delta * direction_sign)
	camera_roll_current = lerpf(camera_roll_current, -steering * clampf(absf(current_speed) / forward_speed, 0.0, 1.0) * 0.035, delta * 3.0)
	if camera_pivot != null:
		camera_pivot.rotation.z = camera_roll_current
	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func _vehicle_material(color: Color, metallic := 0.0, emission_color := Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.42
	if emission_color != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = 0.7
	return material

func _add_vehicle_box(part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = at
	part.material_override = material
	add_child(part)
	return part

func _add_vehicle_sphere(part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	part.mesh = mesh
	part.scale = dimensions
	part.position = at
	part.material_override = material
	add_child(part)
	return part
