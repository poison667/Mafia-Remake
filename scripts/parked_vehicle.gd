extends Node3D

@export var paint_color := Color(0.32, 0.35, 0.37)
@export var marked_taxi := false


func _ready() -> void:
	_build_vehicle()


func _build_vehicle() -> void:
	# Decorative parked traffic only: no collision, physics, or runtime processing.
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint.metallic = 0.12
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 0.62, 3.9)
	body.mesh = body_mesh
	body.position.y = 0.68
	body.material_override = paint
	add_child(body)

	var hood := MeshInstance3D.new()
	var hood_mesh := BoxMesh.new()
	hood_mesh.size = Vector3(1.82, 0.18, 1.0)
	hood.mesh = hood_mesh
	hood.position = Vector3(0, 0.91, -1.35)
	hood.material_override = paint
	add_child(hood)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.52, 0.68, 2.05)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.28, -0.12)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.10, 0.16, 0.18)
	glass.metallic = 0.08
	cabin.material_override = glass
	add_child(cabin)

	var bumper_material := StandardMaterial3D.new()
	bumper_material.albedo_color = Color(0.11, 0.12, 0.12)
	for z in [-1.96, 1.96]:
		var bumper := MeshInstance3D.new()
		var bumper_mesh := BoxMesh.new()
		bumper_mesh.size = Vector3(1.82, 0.16, 0.12)
		bumper.mesh = bumper_mesh
		bumper.position = Vector3(0, 0.43, z)
		bumper.material_override = bumper_material
		add_child(bumper)

	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.035, 0.035, 0.04)
	for side in [-1.0, 1.0]:
		for axle in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.29
			wheel_mesh.bottom_radius = 0.29
			wheel_mesh.height = 0.17
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 0.96, 0.32, axle)
			wheel.material_override = wheel_material
			add_child(wheel)

	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(0.92, 0.82, 0.58)
	var tail_material := StandardMaterial3D.new()
	tail_material.albedo_color = Color(0.55, 0.12, 0.09)
	for side in [-1.0, 1.0]:
		var headlamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.34, 0.18, 0.06)
		headlamp.mesh = lamp_mesh
		headlamp.position = Vector3(side * 0.62, 0.69, -1.98)
		headlamp.material_override = lamp_material
		add_child(headlamp)
		var tail_lamp := MeshInstance3D.new()
		var tail_mesh := BoxMesh.new()
		tail_mesh.size = Vector3(0.30, 0.18, 0.06)
		tail_lamp.mesh = tail_mesh
		tail_lamp.position = Vector3(side * 0.65, 0.69, 1.98)
		tail_lamp.material_override = tail_material
		add_child(tail_lamp)

	if marked_taxi:
		var roof_sign := MeshInstance3D.new()
		var sign_mesh := BoxMesh.new()
		sign_mesh.size = Vector3(0.62, 0.22, 0.34)
		roof_sign.mesh = sign_mesh
		roof_sign.position = Vector3(0, 1.74, -0.12)
		var sign_material := StandardMaterial3D.new()
		sign_material.albedo_color = Color(0.88, 0.72, 0.28)
		roof_sign.material_override = sign_material
		add_child(roof_sign)
