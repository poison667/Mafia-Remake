extends Node
class_name SocialManager

signal relationships_changed
signal social_message(message: String)
signal progression_event(event_id: String, points: int, reason: String)

enum FavorState { NOT_OFFERED, OFFERED, TASK_DONE, COMPLETED }

const RESIDENTS := {
	"resident_arthur": "Arthur Miller",
	"resident_june": "June Parker",
	"resident_helen": "Helen Brooks",
	"residential_caretaker": "Walter Price"
}
const CHARACTER_DIRECTORY := {"nico":"Nico Bellini","rosa":"Rosa Moretti","eddie":"Eddie Walsh","cafe_clara":"Clara Bennett","cafe_samuel":"Samuel Price","cafe_miriam":"Miriam Cole","civic_courier":"Thomas Gray","town_news_vendor":"Ada Finch","civic_clerk":"Evelyn Ward","market_produce_vendor":"George Bell","market_flower_vendor":"Lydia Hart","market_goods_vendor":"Frank Doyle","service_mechanic":"Leon Mercer","northline_resident_mabel":"Mabel Carter","northline_resident_elias":"Elias Ford","northline_farmer_graham":"Graham Pike","northline_orchard_iris":"Iris Bell","willow_lake_caleb":"Caleb Turner","willow_lake_nora":"Nora Whitaker","willow_lake_recreation_olivia":"Olivia Marsh","willow_lake_walker_george":"George Ellis","northline_ranger_martin":"Martin Hale","northline_woodland_sylvia":"Sylvia Reed","ridgeview_host_eleanor":"Eleanor Finch","ridgeview_walker_daniel":"Daniel Cross","ridgeview_reserve_volunteer":"Elise Porter","ridgeview_reserve_naturalist":"Ben Carter","pine_hollow_caretaker":"Mara Ellis","pine_hollow_camper":"Simon Reed","northline_town_clerk":"Agnes Whitaker","northline_bakery_owner":"Miriam Bell","northline_cafe_owner":"Samuel Reed","northline_hardware_clerk":"Jonah Price","northline_square_resident":"Evelyn Shaw","northline_supermarket_manager":"Helen Morris","northline_pharmacy_clerk":"David Mercer","northline_home_store_owner":"Grace Nolan","northline_warehouse_manager":"Victor Hayes","northline_yard_coordinator":"Patrick Cole","bell_street_station_harold":"Harold Bennett","bell_street_commuter_lily":"Lily Morgan","northline_station_ruth":"Ruth Calder","northline_yard_owen":"Owen Price","northline_depot_clerk":"Martha Cole","northline_depot_henry":"Henry Vale","northline_produce_beatrice":"Beatrice Lane","northline_hamlet_arthur":"Arthur Webb","northline_visitor_coordinator":"Grace Holloway","northline_visitor_traveller":"Peter Lang","westfield_schoolteacher":"Edith Palmer","westfield_hallkeeper":"Robert Hayes","westfield_post_clerk":"Nell Carter","ida_mercer":"Ida Mercer"}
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
var acquaintance_scores: Dictionary = {}
var acquaintance_counts: Dictionary = {}
var acquaintance_memories: Dictionary = {}
var story_influence_events: Array[String] = []

func _ready() -> void:
	add_to_group("social_manager")
	for character_id in RESIDENTS:
		relationship_scores[character_id] = 0
		memories[character_id] = []
		favor_states[character_id] = FavorState.NOT_OFFERED
	for character_id in CHARACTER_DIRECTORY:
		if not RESIDENTS.has(character_id):
			acquaintance_scores[character_id] = 0
			acquaintance_counts[character_id] = 0
			acquaintance_memories[character_id] = []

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

	if CHARACTER_DIRECTORY.has(target_id) and not RESIDENTS.has(target_id):
		var count := int(acquaintance_counts.get(target_id, 0)) + 1
		acquaintance_counts[target_id] = count
		acquaintance_scores[target_id] = mini(30, int(acquaintance_scores.get(target_id, 0)) + (3 if count == 1 else 1))
		if count == 1:
			var first_meeting_notes: Array = acquaintance_memories.get(target_id, [])
			first_meeting_notes.append("You met %s around the neighborhood." % CHARACTER_DIRECTORY[target_id])
			acquaintance_memories[target_id] = first_meeting_notes
			social_message.emit("You have met %s. They will recognize you next time." % CHARACTER_DIRECTORY[target_id])
		elif count == 3:
			var notes: Array = acquaintance_memories.get(target_id, [])
			notes.append("You have stopped to talk several times.")
			acquaintance_memories[target_id] = notes
		relationships_changed.emit()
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
		progression_event.emit("resident_favor_" + character_id, 12, "Completed a favor for %s." % RESIDENTS[character_id])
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

func apply_story_influence(event_id: String, character_id: String, points: int, memory: String) -> bool:
	if event_id.is_empty() or story_influence_events.has(event_id):
		return false
	if not CHARACTER_DIRECTORY.has(character_id) or points <= 0 or memory.is_empty():
		return false
	story_influence_events.append(event_id)
	if RESIDENTS.has(character_id):
		relationship_scores[character_id] = mini(100, int(relationship_scores.get(character_id, 0)) + points)
		_add_memory(character_id, memory)
	else:
		acquaintance_counts[character_id] = maxi(1, int(acquaintance_counts.get(character_id, 0)))
		acquaintance_scores[character_id] = mini(30, int(acquaintance_scores.get(character_id, 0)) + points)
		var notes: Array = acquaintance_memories.get(character_id, [])
		if not notes.has(memory):
			notes.append(memory)
		acquaintance_memories[character_id] = notes
	relationships_changed.emit()
	return true

func get_character_response(character_id: String, default_greeting: String, conversations: int, world_position: Vector3 = Vector3.ZERO) -> String:
	if not RESIDENTS.has(character_id):
		if not CHARACTER_DIRECTORY.has(character_id):
			return ""
		var count := int(acquaintance_counts.get(character_id, 0))
		var score := int(acquaintance_scores.get(character_id, 0))
		var remembered: Array = acquaintance_memories.get(character_id, [])
		for memory_index in range(remembered.size() - 1, -1, -1):
			var remembered_text := String(remembered[memory_index])
			if remembered_text.begins_with("Chronicle:"):
				return "%s: I heard about the town-history work. %s" % [CHARACTER_DIRECTORY[character_id], remembered_text.trim_prefix("Chronicle: ")]
		var acquaintance_location := _get_location_context(world_position)
		if not acquaintance_location.is_empty() and count > 0:
			return "%s: This is a good place to catch up. %s has become one of the town's familiar meeting points." % [CHARACTER_DIRECTORY[character_id], acquaintance_location]
		if score >= 12:
			return "%s: Good to see you. You're becoming a familiar face around here." % CHARACTER_DIRECTORY[character_id]
		if count > 1:
			return "%s: Hello again. I remember our earlier conversation." % CHARACTER_DIRECTORY[character_id]
		return "%s: %s" % [CHARACTER_DIRECTORY[character_id], default_greeting]
	var resident_location := _get_location_context(world_position)
	if not resident_location.is_empty() and conversations > 1:
		return "%s: Good to see you here at %s. There is always someone to exchange a bit of news with." % [RESIDENTS[character_id], resident_location]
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

func _get_location_context(world_position: Vector3) -> String:
	if world_position == Vector3.ZERO:
		return ""
	var locations := [
		{"name":"Bell Square","position":Vector3(48, 0, -22),"radius":19.0},
		{"name":"The Corner Cup","position":Vector3(82, 0, -22),"radius":16.0},
		{"name":"Westfield Green","position":Vector3(38, 0, -39),"radius":20.0},
		{"name":"Willow Lake","position":Vector3(-111, 0, 113),"radius":23.0},
		{"name":"Northline Fields","position":Vector3(60, 0, 97),"radius":25.0},
		{"name":"Pine Hollow","position":Vector3(-58, 0, -116),"radius":22.0},
		{"name":"Ridgeview","position":Vector3(-128, 0, -76),"radius":22.0},
		{"name":"the Woodland Trail","position":Vector3(-128, 0, 59),"radius":21.0}
	]
	var nearest_name := ""
	var nearest_distance := INF
	for location in locations:
		var center: Vector3 = location["position"]
		var distance := Vector2(world_position.x, world_position.z).distance_to(Vector2(center.x, center.z))
		if distance <= float(location["radius"]) and distance < nearest_distance:
			nearest_distance = distance
			nearest_name = String(location["name"])
	return nearest_name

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
	var known_ids: Array = []
	for character_id in CHARACTER_DIRECTORY:
		if int(acquaintance_counts.get(character_id, 0)) > 0:
			known_ids.append(character_id)
	if not known_ids.is_empty():
		result += "OTHER NEIGHBORS\n"
		for character_id in known_ids:
			result += "%s  |  Familiarity %d / 30\n" % [CHARACTER_DIRECTORY[character_id], int(acquaintance_scores.get(character_id, 0))]
			var notes: Array = acquaintance_memories.get(character_id, [])
			if not notes.is_empty():
				result += "  Remembered: %s\n" % str(notes[notes.size() - 1])
	return result

func get_save_data() -> Dictionary:
	return {
		"relationship_scores": relationship_scores.duplicate(true),
		"met_residents": met_residents.duplicate(),
		"memories": memories.duplicate(true),
		"favor_states": favor_states.duplicate(true),
		"acquaintance_scores": acquaintance_scores.duplicate(true),
		"acquaintance_counts": acquaintance_counts.duplicate(true),
		"acquaintance_memories": acquaintance_memories.duplicate(true),
		"story_influence_events": story_influence_events.duplicate()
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
	story_influence_events.clear()
	var saved_story_events: Variant = data.get("story_influence_events", [])
	if saved_story_events is Array:
		for event_id in saved_story_events:
			if event_id is String and not story_influence_events.has(event_id):
				story_influence_events.append(event_id)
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
	for character_id in CHARACTER_DIRECTORY:
		acquaintance_scores[character_id] = 0
		acquaintance_counts[character_id] = 0
		acquaintance_memories[character_id] = []
	for key in ["acquaintance_scores", "acquaintance_counts", "acquaintance_memories"]:
		var saved: Variant = data.get(key, {})
		if saved is Dictionary:
			for character_id in CHARACTER_DIRECTORY:
				if saved.has(character_id):
					if key == "acquaintance_scores":
						acquaintance_scores[character_id] = clampi(int(saved[character_id]), 0, 30)
					elif key == "acquaintance_counts":
						acquaintance_counts[character_id] = maxi(0, int(saved[character_id]))
					elif key == "acquaintance_memories":
						acquaintance_memories[character_id] = saved[character_id].duplicate() if saved[character_id] is Array else []
	relationships_changed.emit()

func get_journal_summary() -> String:
	var result := "NEIGHBORHOOD RELATIONSHIPS\n"
	for character_id in RESIDENTS:
		var score := int(relationship_scores.get(character_id, 0))
		var favor_state := int(favor_states.get(character_id, FavorState.NOT_OFFERED))
		var favor_text := "No favor offered"
		match favor_state:
			FavorState.OFFERED:
				favor_text = "Favor available — " + String(FAVOR_OBJECTIVES[character_id]["task"])
			FavorState.TASK_DONE:
				favor_text = "Task done — return to " + String(RESIDENTS[character_id])
			FavorState.COMPLETED:
				favor_text = "Favor completed"
		result += "%s  |  %d / 100\n  %s\n" % [String(RESIDENTS[character_id]), score, favor_text]
	var known_count := 0
	for character_id in CHARACTER_DIRECTORY:
		if int(acquaintance_counts.get(character_id, 0)) > 0:
			known_count += 1
			var notes: Array = acquaintance_memories.get(character_id, [])
			for memory_index in range(notes.size() - 1, -1, -1):
				var note_text := String(notes[memory_index])
				if note_text.begins_with("Chronicle:"):
					result += "\n%s  |  %d / 30\n  %s\n" % [String(CHARACTER_DIRECTORY[character_id]), int(acquaintance_scores.get(character_id, 0)), note_text]
					break
	result += "Other acquaintances met: %d / %d" % [known_count, CHARACTER_DIRECTORY.size() - RESIDENTS.size()]
	return result
