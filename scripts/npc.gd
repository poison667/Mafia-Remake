extends StaticBody3D

@export var character_name := "Local Resident"
@export_multiline var greeting := "Good evening. The neighborhood has been changing lately."
var conversations := 0

func _ready() -> void:
	add_to_group("talkable")
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.7
	body_mesh.mesh = capsule
	body_mesh.position.y = 0.85
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.34, 0.24, 0.18)
	body_mesh.material_override = mat
	add_child(body_mesh)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	var tag := Label3D.new()
	tag.text = character_name
	tag.position.y = 2.0
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 28
	add_child(tag)

func interact() -> String:
	conversations += 1
	if conversations == 1:
		return "%s: %s" % [character_name, greeting]
	return "%s: Good to see you again. Keep your eyes open around here." % character_name
