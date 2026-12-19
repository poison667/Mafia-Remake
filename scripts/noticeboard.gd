extends StaticBody3D

signal interacted(target_id: String, response: String)

func _ready() -> void:
	add_to_group("talkable")
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.8, 1.3, 0.12)
	board.mesh = board_mesh
	board.position.y = 1.35
	var board_material := StandardMaterial3D.new()
	board_material.albedo_color = Color(0.32, 0.22, 0.13)
	board.material_override = board_material
	add_child(board)

	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.12, 1.5, 0.12)
	var post := MeshInstance3D.new()
	post.mesh = post_mesh
	post.position = Vector3(0, 0.75, 0)
	post.material_override = board_material
	add_child(post)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 1.6, 0.3)
	collision.shape = shape
	collision.position.y = 1.0
	add_child(collision)

	var label := Label3D.new()
	label.text = "COMMUNITY NOTICES"
	label.position = Vector3(0, 1.45, -0.08)
	label.font_size = 24
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func interact() -> String:
	interacted.emit("noticeboard", "The noticeboard lists a weekend street clean-up and a request for volunteers at the community hall.")
	return "Community noticeboard: A weekend street clean-up is planned. The community hall needs volunteers."
