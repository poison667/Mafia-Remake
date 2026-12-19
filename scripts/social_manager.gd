extends Node
class_name SocialManager

signal relationships_changed
signal social_message(message: String)

enum FavorState { NOT_OFFERED, OFFERED, TASK_DONE, COMPLETED }

const RESIDENTS := {
	"resident_arthur": "Arthur Miller",
	"resident_june": "June Parker",
	"resident_helen": "Helen Brooks",
	"residential_caretaker": "Walter Price"
}
const FAVOR_OBJECTIVES := {
	"resident_arthur": {"target": "social_arthur_mail", "task": "Check the note beside Miller House's mailbox.", "memory": "You checked the note by Miller House together."},
	"resident_june": {"target": "social_june_board", "task": "Read June's updated apartment notice.", "memory": "You helped June check the apartment noticeboard."},
	"resident_helen": {"target": "social_helen_seedlings", "task": "Inspect the new seedlings near Holloway Flats.", "memory": "You checked the new seedlings with Helen."},
	"residential_caretaker": {"target": "social_garden_notice", "task": "Read the garden care notice.", "memory": "You helped Walter prepare the community garden."}
}

var relationship_scores: Dictionary = {}
var met_residents: Array[String] = []
var memories: Dictionary = {}
var favor_states: Dictionary = {}

func _ready() -> void:
	add_to_group("social_manager")
	for character_id in RESIDENTS:
		relationship_scores[character_id] = 0
		memories[character_id] = []
		favor_states[character_id] = FavorState.NOT_OFFERED

func register_interaction(target_id: String) -> void:
	if RESIDENTS.has(target_id):
		if not met_residents.has(target_id):
			met_residents.append(target_id)
			relationship_scores[target_id] = 5
			_add_memory(target_id, "You met %s for the first time." % RESIDENTS[target_id])
			social_message.emit("%s remembers your first conversation. Relationship +5." % RESIDENTS[target_id])
			relationships_changed.emit()
		_update_resident_favor(target_id)
		return

	for character_id in FAVOR_OBJECTIVES:
		if target_id == FAVOR_OBJECTIVES[character_id]["target"]:
			if int(favor_states.get(character_id, FavorState.NOT_OFFERED)) == FavorState.OFFERED:
				favor_states[character_id] = FavorState.TASK_DONE
				social_message.emit("You completed the small task. Return to %s." % RESIDENTS[character_id])
				relationships_changed.emit()
			return

func _update_resident_favor(character_id: String) -> void:
	var state := int(favor_states.get(character_id, FavorState.NOT_OFFERED))
	if state == FavorState.NOT_OFFERED:
		favor_states[character_id] = FavorState.OFFERED
		social_message.emit("%s: %s" % [RESIDENTS[character_id], _favor_request(character_id)])
	elif state == FavorState.TASK_DONE:
		favor_states[character_id] = FavorState.COMPLETED
		relationship_scores[character_id] = mini(100, int(relationship_scores.get(character_id, 0)) + 15)
		_add_memory(character_id, FAVOR_OBJECTIVES[character_id]["memory"])
		social_message.emit("%s: I appreciate the help. I'll remember that. Relationship +15." % RESIDENTS[character_id])
		relationships_changed.emit()

func _favor_request(character_id: String) -> String:
	match character_id:
		"resident_arthur":
			return "Would you check the small note beside my mailbox? I want to make sure I did not miss anything."
		"resident_june":
			return "Could you read the latest notice outside the apartments? I have been meaning to check it."
		"resident_helen":
			return "Would you take a look at the new seedlings near the flats? I want to see how they are doing."
		_:
			return "Could you read the garden care notice and let me know what it asks?"

func get_character_response(character_id: String, default_greeting: String, conversations: int) -> String:
	if not RESIDENTS.has(character_id):
		return ""
	var state := int(favor_states.get(character_id, FavorState.NOT_OFFERED))
	if state == FavorState.TASK_DONE:
		return "%s: Thanks for checking that for me. I would be glad to hear what you found." % RESIDENTS[character_id]
	if state == FavorState.COMPLETED:
		return "%s: Good to see you again. I still appreciate the help you gave me." % RESIDENTS[character_id]
	var score := int(relationship_scores.get(character_id, 0))
	if score >= 20:
		return "%s: It is good to see a trusted neighbor. You have made a real difference around here." % RESIDENTS[character_id]
	if score >= 10:
		return "%s: Good to see you again. We are becoming familiar faces." % RESIDENTS[character_id]
	if conversations > 1:
		return "%s: Thanks for stopping by again." % RESIDENTS[character_id]
	return "%s: %s" % [RESIDENTS[character_id], default_greeting]

func _add_memory(character_id: String, memory: String) -> void:
	var entries: Array = memories.get(character_id, [])
	if not entries.has(memory):
		entries.append(memory)
		memories[character_id] = entries

func get_relationship_summary() -> String:
	var result := "NEIGHBORHOOD RELATIONSHIPS\n"
	result += "Your choices and small acts of help shape how neighbors remember you.\n\n"
	for character_id in RESIDENTS:
		var score := int(relationship_scores.get(character_id, 0))
		var status := "New face"
		if score >= 20:
			status = "Trusted"
		elif score >= 10:
			status = "Neighborly"
		elif score >= 3:
			status = "Friendly"
		result += "%s\n  %s  |  %d / 100\n" % [RESIDENTS[character_id], status, score]
		var entries: Array = memories.get(character_id, [])
		if entries.is_empty():
			result += "  No shared memories yet.\n"
		else:
			result += "  Remembered: %s\n" % str(entries[entries.size() - 1])
		var state := int(favor_states.get(character_id, FavorState.NOT_OFFERED))
		if state == FavorState.OFFERED:
			result += "  Favor: %s\n" % FAVOR_OBJECTIVES[character_id]["task"]
		elif state == FavorState.TASK_DONE:
			result += "  Favor: Report back to %s.\n" % RESIDENTS[character_id]
		elif state == FavorState.COMPLETED:
			result += "  Favor: Completed\n"
		result += "\n"
	return result

func get_save_data() -> Dictionary:
	return {
		"relationship_scores": relationship_scores.duplicate(true),
		"met_residents": met_residents.duplicate(),
		"memories": memories.duplicate(true),
		"favor_states": favor_states.duplicate(true)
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
	var saved_memories: Variant = data.get("memories", {})
	if saved_memories is Dictionary:
		for character_id in RESIDENTS:
			var entries: Variant = saved_memories.get(character_id, [])
			memories[character_id] = entries.duplicate() if entries is Array else []
	var saved_favors: Variant = data.get("favor_states", {})
	if saved_favors is Dictionary:
		for character_id in RESIDENTS:
			favor_states[character_id] = clampi(int(saved_favors.get(character_id, FavorState.NOT_OFFERED)), FavorState.NOT_OFFERED, FavorState.COMPLETED)
	else:
		var old_walter_state := int(data.get("favor_state", FavorState.NOT_OFFERED))
		favor_states["residential_caretaker"] = clampi(old_walter_state, FavorState.NOT_OFFERED, FavorState.COMPLETED)
	relationships_changed.emit()
