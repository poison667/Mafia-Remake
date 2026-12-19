extends StaticBody3D

signal interacted(target_id: String, response: String)

@export var target_id := "world_object"
@export var display_name := "Neighborhood Place"
@export_multiline var first_text := "There is not much to see here."
@export_multiline var repeat_text := "You have already taken a look."
@export var prompt_text := "E  INSPECT"

var interaction_count := 0

func _ready() -> void:
	add_to_group("talkable")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.35, 1.9, 0.55)
	collision.shape = shape
	collision.position.y = 0.95
	add_child(collision)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.11
	marker_mesh.height = 0.22
	marker.mesh = marker_mesh
	marker.position.y = 2.05
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.95, 0.72, 0.38)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.8, 0.38, 0.12)
	marker_material.emission_energy_multiplier = 0.8
	marker.material_override = marker_material
	add_child(marker)
	var tag := Label3D.new()
	tag.text = prompt_text
	tag.position.y = 2.35
	tag.font_size = 22
	tag.modulate = Color(0.96, 0.86, 0.68)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(tag)

func interact() -> String:
	interaction_count += 1
	var response := "%s: %s" % [display_name, first_text if interaction_count == 1 else repeat_text]
	interacted.emit(target_id, response)
	return response
