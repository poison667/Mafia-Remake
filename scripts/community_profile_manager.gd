extends Node
class_name CommunityProfileManager

signal profile_changed(summary: String)
signal rank_advanced(title: String, message: String)

const RANKS := [
	{"points": 0, "title": "New Arrival", "description": "You are still finding your place in Empire Bay."},
	{"points": 25, "title": "Familiar Face", "description": "People around town are beginning to recognize you."},
	{"points": 75, "title": "Trusted Neighbor", "description": "Your reliability is becoming part of your reputation."},
	{"points": 150, "title": "Community Pillar", "description": "Your contributions are known across the districts."},
	{"points": 250, "title": "Keeper of the Chronicle", "description": "Your work has become part of Empire Bay's shared history."}
]

var standing_points := 0
var awarded_events: Array[String] = []
var current_rank_index := 0

func award(event_id: String, points: int, reason: String) -> bool:
	if event_id.is_empty() or points <= 0 or awarded_events.has(event_id):
		return false
	awarded_events.append(event_id)
	standing_points += points
	var previous_rank := current_rank_index
	current_rank_index = _rank_for_points(standing_points)
	profile_changed.emit(get_journal_summary())
	if current_rank_index > previous_rank:
		var rank: Dictionary = RANKS[current_rank_index]
		rank_advanced.emit(String(rank["title"]), "Community standing increased: %s. %s" % [String(rank["title"]), String(rank["description"])])
	return true

func _rank_for_points(points: int) -> int:
	var result := 0
	for index in range(RANKS.size()):
		if points >= int(RANKS[index]["points"]):
			result = index
	return result

func get_rank_title() -> String:
	return String(RANKS[current_rank_index]["title"])

func get_journal_summary() -> String:
	var rank: Dictionary = RANKS[current_rank_index]
	var next_rank := "Highest standing reached."
	var remaining := 0
	if current_rank_index < RANKS.size() - 1:
		var next: Dictionary = RANKS[current_rank_index + 1]
		remaining = maxi(0, int(next["points"]) - standing_points)
		next_rank = "%d points to %s" % [remaining, String(next["title"])]
	return "COMMUNITY STANDING  |  %s\nReputation: %d points\n%s\nActivities recorded: %d" % [
		String(rank["title"]), standing_points, next_rank, awarded_events.size()
	]

func get_save_data() -> Dictionary:
	return {
		"schema_version": 1,
		"standing_points": standing_points,
		"awarded_events": awarded_events.duplicate(),
		"current_rank_index": current_rank_index
	}

func load_save_data(data: Dictionary) -> void:
	standing_points = maxi(0, int(data.get("standing_points", 0)))
	awarded_events.clear()
	var saved_events: Variant = data.get("awarded_events", [])
	if saved_events is Array:
		for event_id in saved_events:
			if event_id is String and not String(event_id).is_empty() and not awarded_events.has(String(event_id)):
				awarded_events.append(String(event_id))
	current_rank_index = _rank_for_points(standing_points)
	profile_changed.emit(get_journal_summary())
