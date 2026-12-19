extends Node3D

signal route_status_changed(message: String)

@export var route_points: PackedVector3Array = PackedVector3Array()
@export var stop_names: Dictionary = {}
@export var travel_speed := 5.0
@export var stop_duration := 4.0

var waypoint_index := 0
var dwell_remaining := 0.0

func _ready() -> void:
	if route_points.size() < 2:
		set_process(false)
		return
	global_position = route_points[0]
	_build_van()
	_announce_current_stop()

func _process(delta: float) -> void:
	if route_points.size() < 2:
		return
	if dwell_remaining > 0.0:
		dwell_remaining = maxf(0.0, dwell_remaining - delta)
		return
	var destination := route_points[waypoint_index]
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length() <= 0.25:
		global_position = destination
		if stop_names.has(waypoint_index):
			dwell_remaining = stop_duration
			_announce_current_stop()
		waypoint_index = (waypoint_index + 1) % route_points.size()
		return
	var direction := offset.normalized()
	global_position += direction * minf(travel_speed * delta, offset.length())
	look_at(global_position + direction, Vector3.UP)

func _announce_current_stop() -> void:
	if stop_names.has(waypoint_index):
		route_status_changed.emit("Delivery van at %s." % str(stop_names[waypoint_index]))

func _build_van() -> void:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72, 0.68, 0.54)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.13, 0.16, 0.17)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 1.0, 3.6)
	body.mesh = body_mesh
	body.position.y = 0.85
	body.material_override = paint
	add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.72, 0.82, 1.65)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.72, -0.28)
	cabin.material_override = paint
	add_child(cabin)
	for side in [-1.0, 1.0]:
		for axle in [-1.1, 1.1]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.28
			wheel_mesh.bottom_radius = 0.28
			wheel_mesh.height = 0.16
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 0.96, 0.38, axle)
			wheel.material_override = dark
			add_child(wheel)
	var logo := Label3D.new()
	logo.text = "NORTHLINE  |  SUPPLY"
	logo.position = Vector3(0, 1.1, -1.83)
	logo.font_size = 16
	logo.modulate = Color(0.17, 0.20, 0.18)
	logo.rotation.y = PI
	add_child(logo)
