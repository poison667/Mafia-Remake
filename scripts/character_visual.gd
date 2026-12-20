extends Node3D
## Lightweight reusable humanoid built from low-cost meshes.

@export var clothing_color := Color(0.22, 0.27, 0.32)
@export var skin_color := Color(0.66, 0.49, 0.37)
@export var hair_color := Color(0.12, 0.10, 0.09)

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
	var moving := actor != null and Vector2(actor.velocity.x, actor.velocity.z).length() > 0.35
	if moving:
		walk_clock += delta * 8.0
		var speed := Vector2(actor.velocity.x, actor.velocity.z).length()
		var strength := clampf(speed / 5.0, 0.0, 1.0)
		var swing := sin(walk_clock) * 0.48 * strength
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing
		right_leg.rotation.x = swing
		if torso != null:
			torso.rotation.z = -clampf(actor.velocity.x * 0.018, -0.1, 0.1)
		position.y = absf(sin(walk_clock * 2.0)) * 0.04 * strength
	else:
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 3.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 3.0)
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 3.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 3.0)
		position.y = move_toward(position.y, 0.0, delta * 0.16)

func _build() -> void:
	var jacket := _material(clothing_color)
	var shirt := _material(Color(0.78, 0.72, 0.61))
	var brass := _material(Color(0.66, 0.49, 0.25))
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
	_add_cylinder("Neck", 0.105, 0.18, Vector3(0, 1.52, 0), skin)
	_add_sphere("Head", Vector3(0.25, 0.32, 0.24), Vector3(0, 1.76, 0), skin)
	_add_sphere("Hair", Vector3(0.255, 0.14, 0.245), Vector3(0, 1.94, 0.015), hair)
	_add_box("Hairline", Vector3(0.43, 0.10, 0.12), Vector3(0, 1.84, -0.19), hair)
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
