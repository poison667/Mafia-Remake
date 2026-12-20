extends StaticBody3D

signal interacted(target_id: String, response: String)

@export var portal_name := "Interior Door"
@export var destination_position := Vector3.ZERO
@export var destination_rotation_y := 0.0
@export var target_id := "interior_portal"

var linked_player: CharacterBody3D

func setup(player: CharacterBody3D) -> void:
	linked_player = player

func _ready() -> void:
	add_to_group("talkable")
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(1.5, 2.5, 0.18)
	frame.mesh = frame_mesh
	frame.position.y = 1.25
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.24, 0.16, 0.11)
	frame.material_override = frame_material
	add_child(frame)
	var panel := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(1.15, 2.2, 0.12)
	panel.mesh = panel_mesh
	panel.position = Vector3(0, 1.2, -0.1)
	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color(0.34, 0.23, 0.15)
	panel.material_override = panel_material
	add_child(panel)
	# Recessed lower panel, upper inset and brass handle make the entrance readable.
	var inset := MeshInstance3D.new()
	var inset_mesh := BoxMesh.new()
	inset_mesh.size = Vector3(0.78, 0.72, 0.035)
	inset.mesh = inset_mesh
	inset.position = Vector3(0, 1.55, -0.18)
	var inset_material := StandardMaterial3D.new()
	inset_material.albedo_color = Color(0.25, 0.16, 0.10)
	inset.material_override = inset_material
	add_child(inset)
	var handle := MeshInstance3D.new()
	var handle_mesh := SphereMesh.new()
	handle_mesh.radius = 0.075
	handle_mesh.height = 0.15
	handle.mesh = handle_mesh
	handle.position = Vector3(0.38, 1.08, -0.22)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.72, 0.55, 0.27)
	brass.metallic = 0.58
	handle.material_override = brass
	add_child(handle)
	var kickplate := MeshInstance3D.new()
	var kickplate_mesh := BoxMesh.new()
	kickplate_mesh.size = Vector3(0.82, 0.18, 0.035)
	kickplate.mesh = kickplate_mesh
	kickplate.position = Vector3(0, 0.22, -0.18)
	kickplate.material_override = brass
	add_child(kickplate)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 2.5, 0.35)
	collision.shape = shape
	collision.position.y = 1.25
	add_child(collision)
	var sign := Label3D.new()
	sign.text = portal_name
	sign.position = Vector3(0, 2.8, 0)
	sign.font_size = 28
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)

func interact() -> String:
	if linked_player == null:
		return "This entrance is unavailable."
	transfer(linked_player)
	interacted.emit(target_id, "You entered %s." % portal_name)
	return "You entered %s. Press E at the exit to return outside." % portal_name

func transfer(player: CharacterBody3D) -> void:
	player.global_position = destination_position
	player.rotation.y = destination_rotation_y
	player.velocity = Vector3.ZERO
