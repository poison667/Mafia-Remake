extends Node3D

signal signal_state_changed(message: String)

@export var signal_positions := PackedVector3Array()
@export var green_duration := 13.0
@export var amber_duration := 3.0
@export var red_duration := 13.0

enum Phase { GREEN, AMBER, RED }

var phase: Phase = Phase.GREEN
var phase_timer := 0.0
var signal_lamps: Array = []


func _ready() -> void:
	for at in signal_positions:
		signal_lamps.append(_build_signal(at))
	_update_lamps()
	signal_state_changed.emit("GREEN — vehicles may proceed; watch for pedestrians.")


func _process(delta: float) -> void:
	phase_timer += delta
	var duration := green_duration if phase == Phase.GREEN else amber_duration if phase == Phase.AMBER else red_duration
	if phase_timer < duration:
		return
	phase_timer = 0.0
	match phase:
		Phase.GREEN:
			phase = Phase.AMBER
		Phase.AMBER:
			phase = Phase.RED
		Phase.RED:
			phase = Phase.GREEN
	_update_lamps()
	var message := "GREEN — vehicles may proceed; watch for pedestrians."
	if phase == Phase.AMBER:
		message = "AMBER — traffic is preparing to stop."
	elif phase == Phase.RED:
		message = "RED — traffic is holding at the junctions."
	signal_state_changed.emit(message)


func can_vehicles_proceed() -> bool:
	return phase == Phase.GREEN


func pedestrians_may_cross() -> bool:
	return phase == Phase.RED


func get_phase_name() -> String:
	match phase:
		Phase.GREEN:
			return "GREEN"
		Phase.AMBER:
			return "AMBER"
		Phase.RED:
			return "RED"
	return "UNKNOWN"


func _build_signal(at: Vector3) -> Array:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.10, 0.11, 0.12)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 4.7
	pole.mesh = pole_mesh
	pole.position = at + Vector3(0, 2.35, 0)
	pole.material_override = pole_material
	add_child(pole)

	var housing := MeshInstance3D.new()
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.58, 1.55, 0.42)
	housing.mesh = housing_mesh
	housing.position = at + Vector3(0, 4.0, 0)
	housing.material_override = pole_material
	add_child(housing)

	var materials: Array[StandardMaterial3D] = []
	var lamp_colors := [Color(0.85, 0.12, 0.09), Color(0.95, 0.62, 0.12), Color(0.16, 0.72, 0.30)]
	for i in range(3):
		var lamp_material := StandardMaterial3D.new()
		lamp_material.albedo_color = lamp_colors[i].darkened(0.65)
		lamp_material.emission_enabled = true
		lamp_material.emission = lamp_colors[i] * 0.08
		var lamp := MeshInstance3D.new()
		var lamp_mesh := SphereMesh.new()
		lamp_mesh.radius = 0.16
		lamp_mesh.height = 0.32
		lamp.mesh = lamp_mesh
		lamp.position = at + Vector3(0, 4.55 - float(i) * 0.53, 0.24)
		lamp.material_override = lamp_material
		add_child(lamp)
		materials.append(lamp_material)
	return materials


func _update_lamps() -> void:
	for materials in signal_lamps:
		for i in range(materials.size()):
			var active := (phase == Phase.RED and i == 0) or (phase == Phase.AMBER and i == 1) or (phase == Phase.GREEN and i == 2)
			var colors := [Color(0.85, 0.12, 0.09), Color(0.95, 0.62, 0.12), Color(0.16, 0.72, 0.30)]
			materials[i].emission = colors[i] * (1.8 if active else 0.08)
			materials[i].albedo_color = colors[i] if active else colors[i].darkened(0.65)
