extends Node3D

signal traffic_status_changed(message: String)

@export var route_points: PackedVector3Array = PackedVector3Array()
@export var vehicle_start_indices := PackedInt32Array([0, 3, 6, 8])
@export var vehicle_colors: Array[Color] = [
	Color(0.42, 0.18, 0.14),
	Color(0.18, 0.27, 0.34),
	Color(0.48, 0.42, 0.28),
	Color(0.22, 0.31, 0.25)
]
@export var cruise_speed := 6.0
@export var controlled_waypoint_indices := PackedInt32Array([3, 4, 6])
var signal_controller: Node

var traffic_cars: Array[Node3D] = []
var waypoint_indices: Array[int] = []
var status_clock := 0.0


func _ready() -> void:
	if route_points.size() < 3:
		return
	for i in range(vehicle_start_indices.size()):
		var car := Node3D.new()
		car.name = "TownCar_%02d" % (i + 1)
		add_child(car)
		_build_car(car, vehicle_colors[i % vehicle_colors.size()])
		var start_index := vehicle_start_indices[i] % route_points.size()
		car.global_position = route_points[start_index]
		traffic_cars.append(car)
		waypoint_indices.append((start_index + 1) % route_points.size())
	traffic_status_changed.emit("Four local cars are circulating through town.")


func _process(delta: float) -> void:
	if route_points.size() < 3:
		return
	for i in range(traffic_cars.size()):
		var car := traffic_cars[i]
		if _pedestrian_has_priority_near(car.global_position) or _vehicle_ahead(i):
			continue
		if controlled_waypoint_indices.has(waypoint_indices[i]) and signal_controller != null and not signal_controller.can_vehicles_proceed():
			continue
		var destination := route_points[waypoint_indices[i]]
		var offset := destination - car.global_position
		offset.y = 0.0
		if offset.length() <= 0.3:
			car.global_position = destination
			waypoint_indices[i] = (waypoint_indices[i] + 1) % route_points.size()
			continue
		var direction := offset.normalized()
		car.global_position += direction * minf(cruise_speed * delta, offset.length())
		car.look_at(car.global_position + direction, Vector3.UP)

	status_clock += delta
	if status_clock >= 18.0:
		status_clock = 0.0
		traffic_status_changed.emit("Four civilian vehicles are circulating on the town loop.")


func _pedestrian_has_priority_near(position: Vector3) -> bool:
	for pedestrian in get_tree().get_nodes_in_group("pedestrian_actor"):
		if not is_instance_valid(pedestrian) or not bool(pedestrian.get("crossing_active")):
			continue
		if absf(pedestrian.global_position.y - position.y) > 1.4:
			continue
		if pedestrian.global_position.distance_to(position) <= 7.0:
			return true
	return false


func _vehicle_ahead(vehicle_index: int) -> bool:
	var car := traffic_cars[vehicle_index]
	var next_index := waypoint_indices[vehicle_index]
	var target := route_points[next_index]
	var forward := target - car.global_position
	forward.y = 0.0
	if forward.length_squared() < 0.01:
		return false
	forward = forward.normalized()
	for other_index in range(traffic_cars.size()):
		if other_index == vehicle_index:
			continue
		var offset := traffic_cars[other_index].global_position - car.global_position
		offset.y = 0.0
		var ahead := offset.dot(forward)
		var lateral := (offset - forward * ahead).length()
		if ahead > 0.0 and ahead < 4.8 and lateral < 1.75:
			return true
	return false


func _build_car(root: Node3D, paint_color: Color) -> void:
	# Cars are decorative Node3D models only: no collision shapes, rigid bodies, or physics queries.
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.8, 0.62, 3.7)
	body.mesh = body_mesh
	body.position.y = 0.7
	body.material_override = paint
	root.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.48, 0.66, 1.9)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.32, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.19, 0.21)
	cabin.material_override = glass
	root.add_child(cabin)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.42, 0.12, 1.45)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 1.68, -0.15)
	roof.material_override = paint
	root.add_child(roof)

	var bumper_material := StandardMaterial3D.new()
	bumper_material.albedo_color = Color(0.12, 0.12, 0.12)
	for z in [-1.88, 1.88]:
		var bumper := MeshInstance3D.new()
		var bumper_mesh := BoxMesh.new()
		bumper_mesh.size = Vector3(1.72, 0.16, 0.12)
		bumper.mesh = bumper_mesh
		bumper.position = Vector3(0, 0.48, z)
		bumper.material_override = bumper_material
		root.add_child(bumper)
	for side in [-1.0, 1.0]:
		var side_trim := MeshInstance3D.new()
		var trim_mesh := BoxMesh.new()
		trim_mesh.size = Vector3(0.035, 0.045, 2.35)
		side_trim.mesh = trim_mesh
		side_trim.position = Vector3(side * 0.75, 1.04, 0.0)
		var trim_material := StandardMaterial3D.new()
		trim_material.albedo_color = Color(0.62, 0.60, 0.53)
		trim_material.metallic = 0.65
		side_trim.material_override = trim_material
		root.add_child(side_trim)

	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.035, 0.035, 0.04)
	for side in [-1.0, 1.0]:
		for axle in [-1.2, 1.2]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.29
			wheel_mesh.bottom_radius = 0.29
			wheel_mesh.height = 0.16
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 0.91, 0.34, axle)
			wheel.material_override = wheel_material
			root.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.14
			hub_mesh.bottom_radius = 0.14
			hub_mesh.height = 0.03
			hub.mesh = hub_mesh
			hub.rotation_degrees.z = 90
			hub.position = Vector3(side * 1.01, 0.34, axle)
			var chrome := StandardMaterial3D.new()
			chrome.albedo_color = Color(0.58, 0.56, 0.49)
			chrome.metallic = 0.65
			hub.material_override = chrome
			root.add_child(hub)

