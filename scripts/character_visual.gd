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
var head_pivot: Node3D
var animation_blend := 0.0
var stride_strength := 0.0
var activity_pose := "socializing"
var left_coat_tail: Node3D
var right_coat_tail: Node3D

func _ready() -> void:
	torso = self
	_build()

func set_activity_pose(activity: String) -> void:
	activity_pose = activity

func _process(delta: float) -> void:
	var actor := get_parent() as CharacterBody3D
	var speed := Vector2(actor.velocity.x, actor.velocity.z).length() if actor != null else 0.0
	var moving := speed > 0.22
	var target_blend := clampf(speed / 5.0, 0.0, 1.0) if moving else 0.0
	animation_blend = move_toward(animation_blend, target_blend, delta * 5.0)
	stride_strength = animation_blend * (0.55 if crouched else 1.0)
	scale.y = move_toward(scale.y, 0.78 if crouched else 1.0, delta * 5.0)
	if moving:
		walk_clock += delta * lerpf(5.5, 12.0, clampf(speed / 8.0, 0.0, 1.0))
		var swing := sin(walk_clock) * (0.46 if not crouched else 0.20) * stride_strength
		var counter_swing := sin(walk_clock + 0.72) * 0.10 * stride_strength
		left_arm.rotation.x = lerpf(left_arm.rotation.x, swing + counter_swing, delta * 12.0)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -swing + counter_swing, delta * 12.0)
		left_leg.rotation.x = lerpf(left_leg.rotation.x, -swing * 0.92, delta * 12.0)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, swing * 0.92, delta * 12.0)
		if actor != null:
			torso.rotation.z = lerpf(torso.rotation.z, -clampf(actor.velocity.x * 0.018, -0.10, 0.10), delta * 7.0)
			torso.rotation.x = lerpf(torso.rotation.x, 0.06 if crouched else -0.025, delta * 5.0)
		position.y = absf(sin(walk_clock * 2.0)) * 0.035 * stride_strength
		if left_coat_tail != null:
			left_coat_tail.rotation.x = lerpf(left_coat_tail.rotation.x, sin(walk_clock + 0.35) * 0.10 * stride_strength, delta * 8.0)
			right_coat_tail.rotation.x = lerpf(right_coat_tail.rotation.x, sin(walk_clock + PI + 0.35) * 0.10 * stride_strength, delta * 8.0)
	else:
		idle_clock += delta
		var idle_sway := sin(idle_clock * 1.1) * 0.018
		var left_idle_target := idle_sway
		var right_idle_target := -idle_sway
		match activity_pose:
			"reading":
				left_idle_target = -0.30 + idle_sway
				right_idle_target = -0.30 - idle_sway
			"tending":
				left_idle_target = -0.22 + idle_sway
				right_idle_target = -0.42 - idle_sway
			"working":
				left_idle_target = -0.12 + idle_sway
				right_idle_target = -0.34 - idle_sway
			"observing":
				right_idle_target = -0.24 - idle_sway
			"resting":
				left_idle_target = 0.035 + idle_sway
				right_idle_target = -0.035 - idle_sway
		left_arm.rotation.x = lerpf(left_arm.rotation.x, left_idle_target, delta * 3.2)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, right_idle_target, delta * 3.2)
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 4.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 4.0)
		torso.rotation.z = move_toward(torso.rotation.z, 0.0, delta * 2.5)
		torso.rotation.x = move_toward(torso.rotation.x, 0.0, delta * 2.5)
		position.y = sin(idle_clock * 1.35) * 0.012
		if left_coat_tail != null:
			left_coat_tail.rotation.x = move_toward(left_coat_tail.rotation.x, 0.0, delta * 2.8)
			right_coat_tail.rotation.x = move_toward(right_coat_tail.rotation.x, 0.0, delta * 2.8)
	if head_pivot != null:
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, (0.025 if moving else sin(idle_clock * 0.8) * 0.018), delta * 3.0)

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
	_add_box("JacketPocket", Vector3(0.13, 0.10, 0.035), Vector3(0.17, 1.24, -0.19), jacket)
	_add_box("CoatHem", Vector3(0.50, 0.10, 0.31), Vector3(0, 0.78, 0), jacket)
	left_coat_tail = _tail_pivot("LeftCoatTailPivot", Vector3(-0.15, 0.63, 0.16), Vector3(0.20, 0.32, 0.08), jacket)
	right_coat_tail = _tail_pivot("RightCoatTailPivot", Vector3(0.15, 0.63, 0.16), Vector3(0.20, 0.32, 0.08), jacket)
	_add_box("Collar", Vector3(0.30, 0.10, 0.10), Vector3(0, 1.48, -0.12), shirt)
	_add_box("PocketFlap", Vector3(0.16, 0.045, 0.04), Vector3(0.17, 1.30, -0.215), brass)
	_add_sphere("UpperButton", Vector3(0.035, 0.035, 0.025), Vector3(0, 1.28, -0.211), brass)
	_add_sphere("LowerButton", Vector3(0.035, 0.035, 0.025), Vector3(0, 1.05, -0.211), brass)
	_add_cylinder("Neck", 0.105, 0.18, Vector3(0, 1.52, 0), skin)
	head_pivot = Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0, 1.76, 0)
	add_child(head_pivot)
	_add_sphere_to(head_pivot, "Head", Vector3(0.25, 0.32, 0.24), Vector3.ZERO, skin)
	_add_sphere_to(head_pivot, "LeftEye", Vector3(0.035, 0.035, 0.025), Vector3(-0.075, 0.04, -0.116), dark)
	_add_sphere_to(head_pivot, "RightEye", Vector3(0.035, 0.035, 0.025), Vector3(0.075, 0.04, -0.116), dark)
	_add_sphere_to(head_pivot, "Nose", Vector3(0.045, 0.065, 0.055), Vector3(0, -0.025, -0.145), skin)
	_add_box_to(head_pivot, "LeftBrow", Vector3(0.085, 0.022, 0.025), Vector3(-0.075, 0.095, -0.135), hair)
	_add_box_to(head_pivot, "RightBrow", Vector3(0.085, 0.022, 0.025), Vector3(0.075, 0.095, -0.135), hair)
	_add_sphere_to(head_pivot, "LeftEar", Vector3(0.055, 0.095, 0.07), Vector3(-0.245, 0, 0.0), skin)
	_add_sphere_to(head_pivot, "RightEar", Vector3(0.055, 0.095, 0.07), Vector3(0.245, 0, 0.0), skin)
	_add_sphere_to(head_pivot, "Hair", Vector3(0.255, 0.14, 0.245), Vector3(0, 0.18, 0.015), hair)
	_add_box_to(head_pivot, "Hairline", Vector3(0.43, 0.10, 0.12), Vector3(0, 0.08, -0.19), hair)
	_build_hat()
	left_arm = _limb("LeftArm", Vector3(-0.34, 1.36, 0), 0.13, 0.68, jacket)
	right_arm = _limb("RightArm", Vector3(0.34, 1.36, 0), 0.13, 0.68, jacket)
	_add_box_to(left_arm, "LeftCuff", Vector3(0.24, 0.10, 0.24), Vector3(0, -0.29, -0.005), brass)
	_add_box_to(right_arm, "RightCuff", Vector3(0.24, 0.10, 0.24), Vector3(0, -0.29, -0.005), brass)
	_add_sphere_to(left_arm, "LeftShoulderSeam", Vector3(0.16, 0.13, 0.15), Vector3(0, 0.27, 0), jacket)
	_add_sphere_to(right_arm, "RightShoulderSeam", Vector3(0.16, 0.13, 0.15), Vector3(0, 0.27, 0), jacket)
	_add_sphere_to(left_arm, "LeftHand", Vector3(0.12, 0.13, 0.12), Vector3(0, -0.385, -0.005), skin)
	_add_sphere_to(right_arm, "RightHand", Vector3(0.12, 0.13, 0.12), Vector3(0, -0.385, -0.005), skin)
	left_leg = _limb("LeftLeg", Vector3(-0.14, 0.47, 0), 0.145, 0.76, trousers)
	right_leg = _limb("RightLeg", Vector3(0.14, 0.47, 0), 0.145, 0.76, trousers)
	_add_box_to(left_leg, "LeftShoe", Vector3(0.19, 0.12, 0.34), Vector3(0, -0.385, -0.065), shoes)
	_add_box_to(right_leg, "RightShoe", Vector3(0.19, 0.12, 0.34), Vector3(0, -0.385, -0.065), shoes)
	_add_box_to(left_leg, "LeftSole", Vector3(0.20, 0.045, 0.35), Vector3(0, -0.43, -0.07), dark)
	_add_box_to(right_leg, "RightSole", Vector3(0.20, 0.045, 0.35), Vector3(0, -0.43, -0.07), dark)
	_add_box_to(left_leg, "LeftTrouserCrease", Vector3(0.025, 0.48, 0.025), Vector3(0, 0.01, -0.147), belt)
	_add_box_to(right_leg, "RightTrouserCrease", Vector3(0.025, 0.48, 0.025), Vector3(0, 0.01, -0.147), belt)

	# M071: finer tailoring layers break up the broad, box-like silhouette at street distance.
	_add_box("LeftShoulderTailoring", Vector3(0.19, 0.12, 0.31), Vector3(-0.20, 1.43, -0.005), jacket)
	_add_box("RightShoulderTailoring", Vector3(0.19, 0.12, 0.31), Vector3(0.20, 1.43, -0.005), jacket)
	_add_box("LeftFrontCoatEdge", Vector3(0.035, 0.56, 0.035), Vector3(-0.245, 1.12, -0.17), brass)
	_add_box("RightFrontCoatEdge", Vector3(0.035, 0.56, 0.035), Vector3(0.245, 1.12, -0.17), brass)
	_add_box("LeftChestSeam", Vector3(0.018, 0.31, 0.025), Vector3(-0.18, 1.28, -0.19), belt)
	_add_box("RightChestSeam", Vector3(0.018, 0.31, 0.025), Vector3(0.18, 1.28, -0.19), belt)
	_add_box("LeftCuffButton", Vector3(0.045, 0.045, 0.035), Vector3(-0.34, 1.06, -0.13), brass)
	_add_box("RightCuffButton", Vector3(0.045, 0.045, 0.035), Vector3(0.34, 1.06, -0.13), brass)
	_add_box("LeftShoeToeCap", Vector3(0.17, 0.045, 0.09), Vector3(-0.14, 0.105, -0.19), shoes)
	_add_box("RightShoeToeCap", Vector3(0.17, 0.045, 0.09), Vector3(0.14, 0.105, -0.19), shoes)
	_add_box("BackCoatSeam", Vector3(0.025, 0.54, 0.025), Vector3(0, 1.10, 0.158), belt)
	_add_box("LeftSideburn", Vector3(0.055, 0.13, 0.09), Vector3(-0.22, 1.78, 0.015), hair)
	_add_box("RightSideburn", Vector3(0.055, 0.13, 0.09), Vector3(0.22, 1.78, 0.015), hair)
	_add_box("TieKnot", Vector3(0.085, 0.085, 0.045), Vector3(0, 1.40, -0.205), brass)
	_add_box("LeftCollarPoint", Vector3(0.095, 0.15, 0.045), Vector3(-0.095, 1.43, -0.19), shirt)
	_add_box("RightCollarPoint", Vector3(0.095, 0.15, 0.045), Vector3(0.095, 1.43, -0.19), shirt)

func _tail_pivot(part_name: String, at: Vector3, dimensions: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = part_name
	pivot.position = at
	add_child(pivot)
	_add_box_to(pivot, part_name.replace("Pivot", "Mesh"), dimensions, Vector3.ZERO, material)
	return pivot

func _add_box_to(parent: Node3D, part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = at
	part.material_override = material
	parent.add_child(part)
	return part


func _add_sphere_to(parent: Node3D, part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	part.mesh = mesh
	part.scale = dimensions
	part.position = at
	part.material_override = material
	parent.add_child(part)
	return part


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

func _build_hat() -> void:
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
