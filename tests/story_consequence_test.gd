extends SceneTree

const STORY_SCRIPT := preload("res://scripts/story_consequence_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var story = STORY_SCRIPT.new()
	root.add_child(story)
	var first := story.get_decision_for_trigger("bell_archive_photo_case")
	_check(not first.is_empty(), "Archive interaction should offer its decision.")
	_check(first["options"].size() == 2, "Each decision should expose two explicit options.")
	_check(not story.choose("archive_record", "invalid_choice"), "Unknown choices must be rejected.")
	_check(story.choose("archive_record", "archive_share"), "A valid archive decision should be recorded.")
	_check(story.get_decision_for_trigger("bell_archive_photo_case").is_empty(), "A recorded decision must not be offered twice.")
	_check(story.consume_callback("market_noticeboard").contains("Copies of the photograph"), "Archive choice should affect the later market callback.")
	_check(story.consume_callback("market_noticeboard").is_empty(), "A callback must only be delivered once.")
	_check(story.choose("market_charter", "market_local"), "Market decision should be recorded.")
	_check(story.consume_callback("reading_room_catalogue").contains("growers' history"), "Market choice should affect the reading-room callback.")
	_check(story.choose("archive_credit", "credit_volunteers"), "Archive-credit decision should be recorded.")
	_check(story.get_journal_summary().contains("Later chapter callback pending"), "Pending callbacks should appear in the journal.")

	var saved := story.get_save_data()
	var restored = STORY_SCRIPT.new()
	root.add_child(restored)
	restored.load_save_data(saved)
	_check(restored.get_choice_label("archive_record") == "Share copies with the neighborhood", "Save data should restore the selected branch.")
	_check(restored.consume_callback("market_noticeboard").is_empty(), "Save data should prevent callback replay.")
	_check(restored.consume_callback("westfield_post_counter").contains("volunteers"), "Pending late-game callback should survive loading.")

	var second = STORY_SCRIPT.new()
	root.add_child(second)
	second.load_save_data(saved)
	_check(second.get_choice_label("market_charter") == "Recognize the work of local growers", "Saved branch outcomes should restore.")
	_check(second.consume_callback("reading_room_catalogue").is_empty(), "Restored callback history should not replay.")
	print("STORY_CONSEQUENCE_TESTS: PASS — decisions, callbacks, journal and save-data persistence.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("STORY_CONSEQUENCE_TESTS: " + message)
		quit(1)

