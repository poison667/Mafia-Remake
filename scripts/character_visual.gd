extends Node3D
## Lightweight reusable humanoid built from low-cost meshes.

@export var clothing_color := Color(0.22, 0.27, 0.32)
@export var skin_color := Color(0.66, 0.49, 0.37)
@export var hair_color := Color(0.12, 0.10, 0.09)
@export var accessory_color := Color(0.66, 0.49, 0.25)
@export_range(0, 3) var hat_style := 0
var crouched := false
var idle_clock := 0.0

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var walk_clock := 0.0
var torso: Node3D

func _ready() -> void:
	torso = self
	_build()

func _process(delta: float) -> void:
	var actor := get_parent() as CharacterBody3D
	var speed := Vector2(actor.velocity.x, actor.velocity.z).length() if actor != null else 0.0
	var moving := speed > 0.35 and not crouched
	scale.y = move_toward(scale.y, 0.78 if crouched else 1.0, delta * 5.0)
	if moving:
		walk_clock += delta * lerpf(6.0, 11.0, clampf(speed / 8.0, 0.0, 1.0))
		var strength := clampf(speed / 5.0, 0.0, 1.0)
		var swing := sin(walk_clock) * 0.48 * strength
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing
		right_leg.rotation.x = swing
		if actor != null:
			torso.rotation.z = -clampf(actor.velocity.x * 0.018, -0.1, 0.1)
		position.y = absf(sin(walk_clock * 2.0)) * 0.04 * strength
	else:
		idle_clock += delta
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 3.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 3.0)
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 3.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 3.0)
		torso.rotation.z = move_toward(torso.rotation.z, 0.0, delta * 2.0)
		position.y = sin(idle_clock * 1.35) * 0.012

func _build() -> void:
	var jacket := _material(clothing_color)
	var shirt := _material(Color(0.78, 0.72, 0.61))
	var brass := _material(accessory_color)
	var dark := _material(Color(0.08, 0.065, 0.05))
	var skin := _material(skin_color)
	var hair := _material(hair_color)
	var trousers := _material(clothing_color.darkened(0.38))
	var shoes := _material(Color(0.10, 0.09, 0.08))
	var belt := _material(Color(0.13, 0.11, 0.09))
	_add_box("Torso", Vector3(0.52, 0.66, 0.30), Vector3(0, 1.12, 0), jacket)
	_add_box("Shirt", Vector3(0.16, 0.58, 0.035), Vector3(0, 1.13, -0.168), shirt)
	_add_box("Belt", Vector3(0.49, 0.075, 0.31), Vector3(0, 0.79, 0), belt)
	_add_box("ShirtFront", Vector3(0.17, 0.54, 0.035), Vector3(0, 1.13, -0.17), shirt)
	_add_box("Tie", Vector3(0.065, 0.32, 0.035), Vector3(0, 1.13, -0.205), brass)
	_add_box("LeftLapel", Vector3(0.11, 0.34, 0.04), Vector3(-0.11, 1.34, -0.20), jacket)
	_add_box("RightLapel", Vector3(0.11, 0.34, 0.04), Vector3(0.11, 1.34, -0.20), jacket)
	_add_sphere("LeftEye", Vector3(0.035, 0.035, 0.025), Vector3(-0.075, 1.80, -0.116), dark)
	_add_sphere("RightEye", Vector3(0.035, 0.035, 0.025), Vector3(0.075, 1.80, -0.116), dark)
	_add_box("JacketPocket", Vector3(0.13, 0.10, 0.035), Vector3(0.17, 1.24, -0.19), jacket)
	_add_box("CoatHem", Vector3(0.50, 0.10, 0.31), Vector3(0, 0.78, 0), jacket)
	_add_sphere("UpperButton", Vector3(0.035, 0.035, 0.025), Vector3(0, 1.28, -0.211), brass)
	_add_sphere("LowerButton", Vector3(0.035, 0.035, 0.025), Vector3(0, 1.05, -0.211), brass)
	_add_cylinder("Neck", 0.105, 0.18, Vector3(0, 1.52, 0), skin)
	_add_sphere("Head", Vector3(0.25, 0.32, 0.24), Vector3(0, 1.76, 0), skin)
	_add_sphere("Hair", Vector3(0.255, 0.14, 0.245), Vector3(0, 1.94, 0.015), hair)
	_add_box("Hairline", Vector3(0.43, 0.10, 0.12), Vector3(0, 1.84, -0.19), hair)
	_build_hat(brass)
	left_arm = _limb("LeftArm", Vector3(-0.34, 1.36, 0), 0.13, 0.68, jacket)
	right_arm = _limb("RightArm", Vector3(0.34, 1.36, 0), 0.13, 0.68, jacket)
	_add_sphere("LeftHand", Vector3(0.12, 0.13, 0.12), Vector3(-0.36, 0.94, 0), skin)
	_add_sphere("RightHand", Vector3(0.12, 0.13, 0.12), Vector3(0.36, 0.94, 0), skin)
	left_leg = _limb("LeftLeg", Vector3(-0.14, 0.47, 0), 0.145, 0.76, trousers)
	right_leg = _limb("RightLeg", Vector3(0.14, 0.47, 0), 0.145, 0.76, trousers)
	_add_box("LeftShoe", Vector3(0.19, 0.12, 0.34), Vector3(-0.14, 0.08, -0.065), shoes)
	_add_box("RightShoe", Vector3(0.19, 0.12, 0.34), Vector3(0.14, 0.08, -0.065), shoes)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _add_box(part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = at
	part.material_override = material
	add_child(part)
	return part

func _add_sphere(part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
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

func _add_cylinder(part_name: String, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	part.mesh = mesh
	part.position = at
	part.material_override = material
	add_child(part)
	return part

func _limb(part_name: String, at: Vector3, radius: float, height: float, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = part_name
	pivot.position = at
	add_child(pivot)
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.position.y = 0.0
	mesh_instance.material_override = material
	pivot.add_child(mesh_instance)
	return pivot

func _build_hat(brass: Material) -> void:
	if hat_style == 0:
		return
	var brim := _material(accessory_color)
	var crown := _material(clothing_color.darkened(0.12))
	match hat_style:
		1:
			_add_cylinder("FedoraBrim", 0.22, 0.045, Vector3(0, 2.015, 0), brim)
			_add_cylinder("FedoraCrown", 0.145, 0.17, Vector3(0, 2.105, 0.015), crown)
			_add_box("FedoraBand", Vector3(0.292, 0.035, 0.292), Vector3(0, 2.055, 0.015), brim)
		2:
			_add_sphere("FlatCapCrown", Vector3(0.22, 0.095, 0.20), Vector3(0, 2.035, 0.035), crown)
			_add_box("FlatCapPeak", Vector3(0.25, 0.035, 0.15), Vector3(0, 2.005, -0.105), brim)
		3:
			_add_cylinder("BowlerBrim", 0.20, 0.04, Vector3(0, 2.015, 0), brim)
			_add_sphere("BowlerCrown", Vector3(0.15, 0.15, 0.15), Vector3(0, 2.09, 0.015), crown)
