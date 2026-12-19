extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const NPC_SCRIPT := preload("res://scripts/npc.gd")
var dialogue_label: Label

func _ready() -> void:
	_build_city()
	_build_dialogue_ui()
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 1.2, 8)
	player.dialogue_started.connect(_show_dialogue)
	add_child(player)
	_build_npcs()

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

func _build_npcs() -> void:
	_add_npc("Nico Bellini", "The bakery is doing well, but the whole street could use a little good news.", Vector3(0, 0, 4))
	_add_npc("Rosa Moretti", "I keep notes on everyone who comes through this neighborhood. Old habits.", Vector3(5, 0, 0))
	_add_npc("Eddie Walsh", "The diner stays busy when the weather turns. People like a warm place to talk.", Vector3(-5, 0, 0))

func _add_npc(person_name: String, greeting: String, at: Vector3) -> void:
	var npc := StaticBody3D.new()
	npc.set_script(NPC_SCRIPT)
	npc.set("character_name", person_name)
	npc.set("greeting", greeting)
	npc.position = at
	add_child(npc)

func _build_dialogue_ui() -> void:
	var layer := CanvasLayer.new()
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 560)
	panel.size = Vector2(900, 120)
	panel.visible = false
	panel.name = "DialoguePanel"
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)
	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 20)
	margin.add_child(dialogue_label)
	layer.add_child(panel)
	var controls := Label.new()
	controls.text = "MREMAKE  |  WASD Move   SHIFT Sprint   E Talk   ESC Mouse"
	controls.position = Vector2(22, 18)
	layer.add_child(controls)
	add_child(layer)
	set_meta("dialogue_panel", panel)

func _show_dialogue(text: String) -> void:
	dialogue_label.text = text + "\n\nPress E to talk again, or look away to continue exploring."
	var panel: PanelContainer = get_meta("dialogue_panel")
	panel.visible = true
