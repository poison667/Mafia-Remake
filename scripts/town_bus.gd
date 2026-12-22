extends Node3D

signal route_status_changed(message: String)

@export var route_points: PackedVector3Array = PackedVector3Array()
@export var stop_names: Dictionary = {}
@export var travel_speed := 5.2
@export var stop_duration := 4.5
@export var route_display_name := "BELL STREET LOOP"

var waypoint_index := 1
var pause_remaining := 0.0
var bus_body: MeshInstance3D

func _ready() -> void:
	_build_bus()
	if route_points.size() > 2:
		global_position = route_points[0]
		waypoint_index = 1
		route_status_changed.emit(route_display_name + " is running.")


func _process(delta: float) -> void:
	if route_points.size() < 3:
		return
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		if pause_remaining <= 0.0:
			route_status_changed.emit("Departing " + str(stop_names.get(waypoint_index, "the stop")) + ".")
			waypoint_index = (waypoint_index + 1) % route_points.size()
		return

	if _pedestrian_crossing_occupied():
		return
	var destination := route_points[waypoint_index]
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length() <= 0.45:
		global_position = destination
		if stop_names.has(waypoint_index):
			pause_remaining = stop_duration
			route_status_changed.emit("At " + str(stop_names[waypoint_index]) + " — doors open.")
		else:
			waypoint_index = (waypoint_index + 1) % route_points.size()
		return

	var direction := offset.normalized()
	global_position += direction * minf(travel_speed * delta, offset.length())
	look_at(global_position + direction, Vector3.UP)


func _pedestrian_crossing_occupied() -> bool:
	for pedestrian in get_tree().get_nodes_in_group("pedestrian_actor"):
		if not is_instance_valid(pedestrian) or not bool(pedestrian.get("crossing_active")):
			continue
		if absf(pedestrian.global_position.y - global_position.y) > 1.4:
			continue
		if pedestrian.global_position.distance_to(global_position) <= 8.0:
			return true
	return false


func _build_bus() -> void:
	# A low-poly town bus with no physics body: it follows its own route and cannot block the player.
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.30, 0.39, 0.42)
	var lower := MeshInstance3D.new()
	var lower_mesh := BoxMesh.new()
	lower_mesh.size = Vector3(2.45, 1.0, 6.2)
	lower.mesh = lower_mesh
	lower.position.y = 1.0
	lower.material_override = body_material
	add_child(lower)
	bus_body = lower

	var upper := MeshInstance3D.new()
	var upper_mesh := BoxMesh.new()
	upper_mesh.size = Vector3(2.3, 1.35, 4.5)
	upper.mesh = upper_mesh
	upper.position = Vector3(0, 2.12, -0.15)
	var upper_material := StandardMaterial3D.new()
	upper_material.albedo_color = Color(0.12, 0.19, 0.22)
	upper.material_override = upper_material
	add_child(upper)

	var front_glass := MeshInstance3D.new()
	var front_mesh := BoxMesh.new()
	front_mesh.size = Vector3(2.05, 0.85, 0.08)
	front_glass.mesh = front_mesh
	front_glass.position = Vector3(0, 2.18, -2.42)
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.17, 0.26, 0.29)
	front_glass.material_override = glass_material
	add_child(front_glass)

	var destination_sign := Label3D.new()
	destination_sign.text = route_display_name
	destination_sign.position = Vector3(0, 2.9, -2.48)
	destination_sign.font_size = 16
	destination_sign.modulate = Color(0.98, 0.85, 0.62)
	add_child(destination_sign)

	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.035, 0.035, 0.04)
	for side in [-1.0, 1.0]:
		for axle in [-2.0, 2.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.43
			wheel_mesh.bottom_radius = 0.43
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 1.24, 0.55, axle)
			wheel.material_override = wheel_material
			add_child(wheel)

