extends Node
class_name StoryConsequenceManager

signal decisions_changed(summary: String)

const DECISIONS := {
	"archive_record": {
		"trigger": "bell_archive_photo_case",
		"title": "THE MISSING EDITION",
		"prompt": "Ida's photograph case contains a fragile piece of neighborhood history. How should the archive handle it?",
		"options": [
			{"id": "archive_preserve", "label": "Preserve it in the civic archive"},
			{"id": "archive_share", "label": "Share copies with the neighborhood"}
		],
		"callback_target": "market_noticeboard",
		"callbacks": {
			"archive_preserve": "The archive kept the original safe. The market notice now includes a public viewing note, so residents can consult a copy without risking the fragile original.",
			"archive_share": "Copies of the photograph have reached the market. Several residents have added their own recollections to the Chronicle."
		}
	},
	"market_charter": {
		"trigger": "market_noticeboard",
		"title": "THE MARKET CHRONICLE",
		"prompt": "The market records describe two priorities. Which account should the Chronicle emphasize?",
		"options": [
			{"id": "market_local", "label": "Recognize the work of local growers"},
			{"id": "market_access", "label": "Emphasize fair access for every shopper"}
		],
		"callback_target": "reading_room_catalogue",
		"callbacks": {
			"market_local": "The reading-room catalogue now includes a growers' history section, connecting the market's present stalls with the families who supplied them.",
			"market_access": "The reading-room catalogue now records how shared market access helped the whole neighborhood."
		}
	},
	"archive_credit": {
		"trigger": "reading_room_catalogue",
		"title": "A TOWN REMEMBERED",
		"prompt": "The catalogue credits the people who preserved the town's records. Whose contribution should receive special recognition?",
		"options": [
			{"id": "credit_volunteers", "label": "Recognize the public volunteers"},
			{"id": "credit_civic", "label": "Recognize the civic archivists"}
		],
		"callback_target": "westfield_post_counter",
		"callbacks": {
			"credit_volunteers": "Westfield's postal records now include a note recognizing the volunteers who kept local memories and correspondence together.",
			"credit_civic": "Westfield's postal records now include a note recognizing the civic archivists who maintained the town's official collection."
		}
	}
}

var decisions: Dictionary = {}
var delivered_callbacks: Array[String] = []

func get_decision_for_trigger(target_id: String) -> Dictionary:
	for decision_id in DECISIONS:
		var definition: Dictionary = DECISIONS[decision_id]
		if String(definition["trigger"]) == target_id and not decisions.has(decision_id):
			var result: Dictionary = definition.duplicate(true)
			result["id"] = decision_id
			return result
	return {}

func choose(decision_id: String, choice_id: String) -> bool:
	if not DECISIONS.has(decision_id) or decisions.has(decision_id):
		return false
	for option in DECISIONS[decision_id]["options"]:
		if String(option["id"]) == choice_id:
			decisions[decision_id] = choice_id
			decisions_changed.emit(get_journal_summary())
			return true
	return false

func consume_callback(target_id: String) -> String:
	for decision_id in DECISIONS:
		var definition: Dictionary = DECISIONS[decision_id]
		var callback_key := decision_id + ":" + target_id
		if String(definition["callback_target"]) != target_id or delivered_callbacks.has(callback_key):
			continue
		var choice_id := String(decisions.get(decision_id, ""))
		if choice_id.is_empty():
			continue
		delivered_callbacks.append(callback_key)
		decisions_changed.emit(get_journal_summary())
		return String(definition["callbacks"].get(choice_id, ""))
	return ""

func get_choice_label(decision_id: String) -> String:
	if not DECISIONS.has(decision_id):
		return "Unknown decision"
	var choice_id := String(decisions.get(decision_id, ""))
	for option in DECISIONS[decision_id]["options"]:
		if String(option["id"]) == choice_id:
			return String(option["label"])
	return "Not decided"

func get_journal_summary() -> String:
	var lines: Array[String] = ["DECISIONS & CONSEQUENCES"]
	for decision_id in DECISIONS:
		var definition: Dictionary = DECISIONS[decision_id]
		var choice_id := String(decisions.get(decision_id, ""))
		var status := "Awaiting decision"
		if not choice_id.is_empty():
			status = get_choice_label(decision_id)
			var callback_key := decision_id + ":" + String(definition["callback_target"])
			status += "  |  " + ("Callback delivered" if delivered_callbacks.has(callback_key) else "Later chapter callback pending")
		lines.append("%s\n  %s" % [String(definition["title"]), status])
	return "\n".join(lines)

func get_save_data() -> Dictionary:
	return {
		"schema_version": 1,
		"decisions": decisions.duplicate(true),
		"delivered_callbacks": delivered_callbacks.duplicate()
	}

func load_save_data(data: Dictionary) -> void:
	decisions.clear()
	delivered_callbacks.clear()
	var saved_decisions: Variant = data.get("decisions", {})
	if saved_decisions is Dictionary:
		for decision_id in DECISIONS:
			var saved_choice := String(saved_decisions.get(decision_id, ""))
			for option in DECISIONS[decision_id]["options"]:
				if String(option["id"]) == saved_choice:
					decisions[decision_id] = saved_choice
					break
	var saved_callbacks: Variant = data.get("delivered_callbacks", [])
	if saved_callbacks is Array:
		for callback_key in saved_callbacks:
			if callback_key is String:
				for decision_id in DECISIONS:
					var expected := decision_id + ":" + String(DECISIONS[decision_id]["callback_target"])
					if String(callback_key) == expected and decisions.has(decision_id) and not delivered_callbacks.has(expected):
						delivered_callbacks.append(expected)
						break
	decisions_changed.emit(get_journal_summary())
