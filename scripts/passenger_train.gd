extends Node3D

signal route_status_changed(message: String)

@export var route_points: PackedVector3Array = PackedVector3Array()
@export var station_stops: Dictionary = {}
@export var travel_speed := 8.5
@export var stop_duration := 9.0

var waypoint_index := 1
var pause_remaining := 0.0

func _ready() -> void:
	_build_train()
	if route_points.size() >= 4:
		global_position = route_points[0]
		waypoint_index = 1
		route_status_changed.emit("Northline Passenger Service is in operation.")


func _process(delta: float) -> void:
	if route_points.size() < 4:
		return
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		if pause_remaining <= 0.0:
			route_status_changed.emit("Passenger train departing " + str(station_stops.get(waypoint_index, "the station")) + ".")
			waypoint_index = (waypoint_index + 1) % route_points.size()
		return

	var destination := route_points[waypoint_index]
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length() <= 0.55:
		global_position = destination
		if station_stops.has(waypoint_index):
			pause_remaining = stop_duration
			route_status_changed.emit("Passenger train at " + str(station_stops[waypoint_index]) + " — boarding.")
		else:
			waypoint_index = (waypoint_index + 1) % route_points.size()
		return

	var direction := offset.normalized()
	global_position += direction * minf(travel_speed * delta, offset.length())
	look_at(global_position + direction, Vector3.UP)


func _build_train() -> void:
	# Lightweight visual-only passenger train: no physics body or collision.
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.48, 0.22, 0.16)
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.18, 0.20, 0.21)
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.12, 0.22, 0.27)
	var undercarriage_material := StandardMaterial3D.new()
	undercarriage_material.albedo_color = Color(0.07, 0.075, 0.08)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.65, 1.65, 8.4)
	body.mesh = body_mesh
	body.position.y = 1.45
	body.material_override = body_material
	add_child(body)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(2.7, 0.18, 8.5)
	roof.mesh = roof_mesh
	roof.position.y = 2.34
	roof.material_override = roof_material
	add_child(roof)

	var lower := MeshInstance3D.new()
	var lower_mesh := BoxMesh.new()
	lower_mesh.size = Vector3(2.35, 0.38, 7.7)
	lower.mesh = lower_mesh
	lower.position.y = 0.48
	lower.material_override = undercarriage_material
	add_child(lower)

	for side in [-1.0, 1.0]:
		for z_offset in [-2.7, -0.9, 0.9, 2.7]:
			var window := MeshInstance3D.new()
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(0.055, 0.62, 0.72)
			window.mesh = window_mesh
			window.position = Vector3(side * 1.34, 1.72, z_offset)
			window.material_override = window_material
			add_child(window)

		for axle in [-2.65, 2.65]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.39
			wheel_mesh.bottom_radius = 0.39
			wheel_mesh.height = 0.20
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 1.34, 0.48, axle)
			wheel.material_override = undercarriage_material
			add_child(wheel)

	var destination_sign := Label3D.new()
	destination_sign.text = "NORTHLINE PASSENGER"
	destination_sign.position = Vector3(0, 2.05, -4.25)
	destination_sign.font_size = 13
	destination_sign.modulate = Color(1.0, 0.88, 0.65)
	add_child(destination_sign)

	var front_light := MeshInstance3D.new()
	var light_mesh := SphereMesh.new()
	light_mesh.radius = 0.13
	light_mesh.height = 0.26
	front_light.mesh = light_mesh
	front_light.position = Vector3(0, 1.12, -4.28)
	var light_material := StandardMaterial3D.new()
	light_material.albedo_color = Color(1.0, 0.85, 0.62)
	light_material.emission_enabled = true
	light_material.emission = Color(1.0, 0.72, 0.42)
	light_material.emission_energy_multiplier = 1.0
	front_light.material_override = light_material
	add_child(front_light)
