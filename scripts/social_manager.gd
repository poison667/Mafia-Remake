extends Node
class_name SocialManager

signal relationships_changed
signal social_message(message: String)

enum FavorState { NOT_OFFERED, OFFERED, NOTICE_READ, COMPLETED }

const RESIDENTS := {
	"resident_arthur": "Arthur Miller",
	"resident_june": "June Parker",
	"resident_helen": "Helen Brooks",
	"residential_caretaker": "Walter Price"
}

var relationship_scores: Dictionary = {}
var met_residents: Array[String] = []
var favor_state := FavorState.NOT_OFFERED

func _ready() -> void:
	for character_id in RESIDENTS:
		relationship_scores[character_id] = 0

func register_interaction(target_id: String) -> void:
	if RESIDENTS.has(target_id) and not met_residents.has(target_id):
		met_residents.append(target_id)
		relationship_scores[target_id] = 5
		social_message.emit("%s appreciates you taking the time to talk. Relationship +5." % RESIDENTS[target_id])
		relationships_changed.emit()

	if target_id == "residential_caretaker":
		if favor_state == FavorState.NOT_OFFERED:
			favor_state = FavorState.OFFERED
			social_message.emit("Walter: Could you read the garden care notice and let me know what it asks?")
		elif favor_state == FavorState.NOTICE_READ:
			favor_state = FavorState.COMPLETED
			relationship_scores[target_id] = mini(100, int(relationship_scores.get(target_id, 0)) + 15)
			social_message.emit("Walter: Thanks for checking the notice. The garden will be ready for the weekend. Relationship +15.")
			relationships_changed.emit()
	elif target_id == "social_garden_notice" and favor_state == FavorState.OFFERED:
		favor_state = FavorState.NOTICE_READ
		social_message.emit("You read Walter's garden care notice. Return to Walter and report back.")

func get_relationship_summary() -> String:
	var result := "NEIGHBORHOOD RELATIONSHIPS\n"
	result += "First conversations and completed favors build trust.\n\n"
	for character_id in RESIDENTS:
		var score := int(relationship_scores.get(character_id, 0))
		var status := "New face"
		if score >= 20:
			status = "Trusted"
		elif score >= 10:
			status = "Neighborly"
		elif score >= 3:
			status = "Friendly"
		result += "%s\n  %s  |  %d / 100\n\n" % [RESIDENTS[character_id], status, score]
	var favor_text := "Not yet offered"
	if favor_state == FavorState.OFFERED:
		favor_text = "Read the garden care notice"
	elif favor_state == FavorState.NOTICE_READ:
		favor_text = "Report back to Walter"
	elif favor_state == FavorState.COMPLETED:
		favor_text = "Completed"
	result += "WALTER'S SMALL FAVOR\n" + favor_text
	return result

func get_save_data() -> Dictionary:
	return {
		"relationship_scores": relationship_scores.duplicate(true),
		"met_residents": met_residents.duplicate(),
		"favor_state": int(favor_state)
	}

func load_save_data(data: Dictionary) -> void:
	var scores: Variant = data.get("relationship_scores", {})
	if scores is Dictionary:
		for character_id in RESIDENTS:
			relationship_scores[character_id] = clampi(int(scores.get(character_id, 0)), 0, 100)
	var met: Variant = data.get("met_residents", [])
	if met is Array:
		met_residents.clear()
		for character_id in met:
			if character_id is String and RESIDENTS.has(character_id) and not met_residents.has(character_id):
				met_residents.append(character_id)
	favor_state = clampi(int(data.get("favor_state", FavorState.NOT_OFFERED)), FavorState.NOT_OFFERED, FavorState.COMPLETED)
	relationships_changed.emit()
