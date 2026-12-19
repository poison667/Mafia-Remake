extends StaticBody3D

signal interacted(message: String)

@export var keeper_name := "Shopkeeper"
@export_multiline var greeting := "Welcome. Have a look around."
var conversations := 0

func _ready() -> void:
	add_to_group("talkable")
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.65
	body.mesh = capsule
	body.position.y = 0.82
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.22, 0.27, 0.31)
	body.material_override = material
	add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	var label := Label3D.new()
	label.text = keeper_name
	label.position.y = 1.95
	label.font_size = 22
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func interact() -> String:
	conversations += 1
	var message := "%s: %s" % [keeper_name, greeting] if conversations == 1 else "%s: Let me know if you need anything else." % keeper_name
	interacted.emit(message)
	return message
