extends SceneTree

const STORY_SCRIPT := preload("res://scripts/story_consequence_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var branches := [
		{"decision": "archive_record", "choice": "archive_preserve", "target": "market_noticeboard", "phrase": "kept the original safe"},
		{"decision": "archive_record", "choice": "archive_share", "target": "market_noticeboard", "phrase": "Copies of the photograph"},
		{"decision": "market_charter", "choice": "market_local", "target": "reading_room_catalogue", "phrase": "growers' history section"},
		{"decision": "market_charter", "choice": "market_access", "target": "reading_room_catalogue", "phrase": "shared market access"},
		{"decision": "archive_credit", "choice": "credit_volunteers", "target": "westfield_post_counter", "phrase": "volunteers"},
		{"decision": "archive_credit", "choice": "credit_civic", "target": "westfield_post_counter", "phrase": "civic archivists"}
	]
	for branch in branches:
		var manager = STORY_SCRIPT.new()
		root.add_child(manager)
		_check(manager.get_public_record(String(branch["target"])).is_empty(), "Unselected choices must not alter public records.")
		_check(manager.choose(String(branch["decision"]), String(branch["choice"])), "Every authored branch should be selectable.")
		var record := manager.get_public_record(String(branch["target"]))
		_check(record.contains(String(branch["phrase"])), "Selected branch must publish its correct location-specific record.")
		_check(manager.get_public_updates().size() == 1, "Only the selected branch should publish an update.")
		_check(manager.get_journal_summary().contains(record), "The Field Journal must expose the published record.")
		_check(manager.get_public_record("unknown_location").is_empty(), "Unknown locations must not receive invented public records.")
		var saved: Dictionary = manager.get_save_data()
		var restored = STORY_SCRIPT.new()
		root.add_child(restored)
		restored.load_save_data(saved)
		_check(restored.get_public_record(String(branch["target"])) == record, "Public records must reconstruct identically after save/load.")
		_check(restored.get_public_updates().size() == 1, "Restored journal should contain one matching public update.")
		manager.queue_free()
		restored.queue_free()
	var empty_manager = STORY_SCRIPT.new()
	root.add_child(empty_manager)
	_check(empty_manager.get_public_updates().is_empty(), "An untouched legacy story must have no public updates.")
	print("PUBLIC_CHRONICLE_RECORD_TESTS: PASS — six branch publications, target matching, journal visibility and save reconstruction.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("PUBLIC_CHRONICLE_RECORD_TESTS: " + message)
		quit(1)
