extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")

func _ready() -> void:
	_build_city()
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 1.2, 8)
	add_child(player)
	_build_hud()

func _build_city() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	ground.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.18, 0.19)
	ground.material_override = material
	var floor_body := StaticBody3D.new()
	floor_body.add_child(ground)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(100, 0.4, 100)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.2
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.1
	add_child(sun)

	for i in range(7):
		_add_building(Vector3(-18 + i * 6, 0, -16), Vector3(5, 9 + (i % 3) * 2, 8))
		_add_building(Vector3(-18 + i * 6, 0, 18), Vector3(5, 8 + (i % 2) * 3, 8))
	for i in range(5):
		_add_building(Vector3(-28, 0, -12 + i * 6), Vector3(8, 10, 5))
		_add_building(Vector3(28, 0, -12 + i * 6), Vector3(8, 11, 5))

func _add_building(at: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at + Vector3(0, dimensions.y * 0.5, 0)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.34, 0.29, 0.24)
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	var label := Label.new()
	label.text = "MREMAKE  |  LITTLE ITALY\nWASD Move   SHIFT Sprint   E Interact   ESC Mouse"
	label.position = Vector2(22, 18)
	label.add_theme_font_size_override("font_size", 16)
	layer.add_child(label)
	add_child(layer)
