extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const NPC_SCRIPT := preload("res://scripts/npc.gd")
const NOTICEBOARD_SCRIPT := preload("res://scripts/noticeboard.gd")
const MISSION_MANAGER_SCRIPT := preload("res://scripts/mission_manager.gd")
const VEHICLE_SCRIPT := preload("res://scripts/vehicle.gd")
const INTERIOR_PORTAL_SCRIPT := preload("res://scripts/interior_portal.gd")
const SAVE_MANAGER_SCRIPT := preload("res://scripts/save_manager.gd")

var dialogue_label: Label
var dialogue_panel: PanelContainer
var objective_label: Label
var journal_panel: PanelContainer
var mission_manager: Node
var save_manager: Node
var player: CharacterBody3D

func _ready() -> void:
	_build_city()
	_build_hud()
	mission_manager = MISSION_MANAGER_SCRIPT.new()
	mission_manager.mission_changed.connect(_on_mission_changed)
	mission_manager.mission_finished.connect(_on_mission_finished)
	add_child(mission_manager)
	save_manager = SAVE_MANAGER_SCRIPT.new()
	save_manager.save_message.connect(_show_dialogue)
	add_child(save_manager)
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 1.2, 8)
	player.dialogue_started.connect(_show_dialogue)
	player.journal_toggle_requested.connect(_toggle_journal)
	add_child(player)
	_build_npcs()
	_build_noticeboard()
	_build_vehicle(player)
	_build_interior(player)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		save_manager.save_game(player, mission_manager)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("load_game"):
		save_manager.load_game(player, mission_manager)
		get_viewport().set_input_as_handled()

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
	_add_npc("Nico Bellini", "nico", "The neighborhood board has a notice about a community clean-up. Take a look and come tell me what it says.", Vector3(0, 0, 4))
	_add_npc("Rosa Moretti", "rosa", "I keep notes on everyone who comes through this neighborhood. Old habits.", Vector3(5, 0, 0))
	_add_npc("Eddie Walsh", "eddie", "The diner stays busy when the weather turns. People like a warm place to talk.", Vector3(-5, 0, 0))

func _add_npc(person_name: String, character_id: String, greeting: String, at: Vector3) -> void:
	var npc := StaticBody3D.new()
	npc.set_script(NPC_SCRIPT)
	npc.set("character_name", person_name)
	npc.set("character_id", character_id)
	npc.set("greeting", greeting)
	npc.position = at
	add_child(npc)
	npc.interacted.connect(_on_world_interaction)

func _build_noticeboard() -> void:
	var board := StaticBody3D.new()
	board.set_script(NOTICEBOARD_SCRIPT)
	board.position = Vector3(0, 0, -5)
	add_child(board)
	board.interacted.connect(_on_world_interaction)

func _build_vehicle(player_ref: CharacterBody3D) -> void:
	var car := CharacterBody3D.new()
	car.set_script(VEHICLE_SCRIPT)
	car.position = Vector3(8, 0, 8)
	add_child(car)
	car.setup(player_ref)
	car.vehicle_message.connect(_show_dialogue)

func _build_interior(player_ref: CharacterBody3D) -> void:
	_add_room_box(Vector3(45, -0.2, 0), Vector3(12, 0.4, 10), Color(0.22, 0.19, 0.16))
	_add_room_box(Vector3(45, 2.0, -5), Vector3(12, 4, 0.3), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(39, 2.0, 0), Vector3(0.3, 4, 10), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(51, 2.0, 0), Vector3(0.3, 4, 10), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(45, 2.0, 5), Vector3(12, 4, 0.3), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(42.5, 0.75, -1.5), Vector3(3.5, 1.5, 1.1), Color(0.27, 0.18, 0.12))
	_add_room_box(Vector3(47.5, 0.55, 1.0), Vector3(2.0, 1.1, 1.0), Color(0.29, 0.22, 0.16))
	_add_room_box(Vector3(44.0, 0.5, 2.3), Vector3(1.0, 1.0, 1.0), Color(0.29, 0.22, 0.16))
	_add_room_box(Vector3(48.0, 0.5, -2.6), Vector3(1.0, 1.0, 1.0), Color(0.29, 0.22, 0.16))
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the neighborhood diner"
	entrance.target_id = "diner_entrance"
	entrance.destination_position = Vector3(45, 1.2, 2.0)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(12, 0, -8)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the street"
	exit_portal.target_id = "diner_exit"
	exit_portal.destination_position = Vector3(12, 1.2, -5.5)
	exit_portal.destination_rotation_y = 0.0
	exit_portal.position = Vector3(45, 0, 3.6)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	var interior_sign := Label3D.new()
	interior_sign.text = "THE NEIGHBORHOOD DINER"
	interior_sign.position = Vector3(45, 3.1, -4.7)
	interior_sign.font_size = 30
	interior_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(interior_sign)

func _add_room_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	var controls := Label.new()
	controls.text = "MREMAKE  |  WASD Move   SPACE Jump/Brake   SHIFT Sprint   E Interact/Enter/Exit   J Journal   F5 Save   F9 Load   ESC Mouse"
	controls.position = Vector2(22, 18)
	layer.add_child(controls)
	dialogue_panel = PanelContainer.new()
	dialogue_panel.position = Vector2(24, 550)
	dialogue_panel.size = Vector2(900, 130)
	dialogue_panel.visible = false
	var dialogue_margin := MarginContainer.new()
	_set_margins(dialogue_margin, 16)
	dialogue_panel.add_child(dialogue_margin)
	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 19)
	dialogue_margin.add_child(dialogue_label)
	layer.add_child(dialogue_panel)
	journal_panel = PanelContainer.new()
	journal_panel.position = Vector2(900, 70)
	journal_panel.size = Vector2(340, 190)
	journal_panel.visible = false
	var journal_margin := MarginContainer.new()
	_set_margins(journal_margin, 14)
	journal_panel.add_child(journal_margin)
	objective_label = Label.new()
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.add_theme_font_size_override("font_size", 17)
	journal_margin.add_child(objective_label)
	layer.add_child(journal_panel)
	add_child(layer)

func _set_margins(container: MarginContainer, amount: int) -> void:
	for side in ["left", "right", "top", "bottom"]:
		container.add_theme_constant_override("margin_" + side, amount)

func _show_dialogue(text: String) -> void:
	dialogue_label.text = text
	dialogue_panel.visible = true

func _on_world_interaction(target_id: String, _response: String) -> void:
	mission_manager.register_interaction(target_id)

func _on_mission_changed(title: String, objective: String) -> void:
	objective_label.text = "MISSION JOURNAL\n" + title + "\n\n" + objective

func _on_mission_finished(message: String) -> void:
	_show_dialogue(message)

func _toggle_journal() -> void:
	journal_panel.visible = not journal_panel.visible
