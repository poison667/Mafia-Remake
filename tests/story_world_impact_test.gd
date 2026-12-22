extends SceneTree

const STORY_SCRIPT := preload("res://scripts/story_consequence_manager.gd")
const SOCIAL_SCRIPT := preload("res://scripts/social_manager.gd")
const ACTIVITY_SCRIPT := preload("res://scripts/world_activity_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var story = STORY_SCRIPT.new()
	root.add_child(story)
	var social = SOCIAL_SCRIPT.new()
	root.add_child(social)
	var activity = ACTIVITY_SCRIPT.new()
	root.add_child(activity)

	_check(story.choose("archive_record", "archive_preserve"), "Archive branch should be selectable.")
	_check(story.choose("market_charter", "market_access"), "Market branch should be selectable.")
	_check(story.choose("archive_credit", "credit_civic"), "Archive-credit branch should be selectable.")
	var effects: Array[Dictionary] = story.get_world_effects()
	_check(effects.size() == 3, "Every selected branch should create one world effect.")
	var expected_characters := ["ida_mercer", "market_produce_vendor", "civic_clerk"]
	for character_id in expected_characters:
		var found := false
		for effect in effects:
			if String(effect["character_id"]) == character_id:
				found = true
				_check(int(effect["points"]) == 12, "Story influence should use the authored relationship value.")
				_check(String(effect["memory"]).begins_with("Chronicle:"), "Story influence should create a journal memory.")
		_check(found, "The selected branch should affect its intended town character: " + character_id)

	var ida_effect: Dictionary = effects[0]
	_check(social.apply_story_influence(String(ida_effect["event_id"]), String(ida_effect["character_id"]), int(ida_effect["points"]), String(ida_effect["memory"])), "First story influence should apply.")
	_check(not social.apply_story_influence(String(ida_effect["event_id"]), String(ida_effect["character_id"]), int(ida_effect["points"]), String(ida_effect["memory"])), "The same story influence must never apply twice.")
	var greeting := social.get_character_response("ida_mercer", "Welcome.", 2)
	_check(greeting.contains("Chronicle") and greeting.contains("preserve the original"), "Returning characters should acknowledge the chosen branch.")
	social.register_interaction("ida_mercer")
	var later_greeting := social.get_character_response("ida_mercer", "Welcome back.", 3)
	_check(later_greeting.contains("preserve the original"), "First-meeting memories must not erase a prior branch-specific Chronicle memory.")
	_check(social.get_journal_summary().contains("preserve the original"), "The Field Journal should retain Chronicle memories after later conversations.")
	_check(social.get_journal_summary().contains("Ida Mercer"), "The journal should include the affected acquaintance.")

	var social_save: Dictionary = social.get_save_data()
	var restored_social = SOCIAL_SCRIPT.new()
	root.add_child(restored_social)
	restored_social.load_save_data(social_save)
	_check(not restored_social.apply_story_influence(String(ida_effect["event_id"]), String(ida_effect["character_id"]), int(ida_effect["points"]), String(ida_effect["memory"])), "The influence ledger must persist across save/load.")

	activity.set_story_events(effects)
	var events: Array[String] = []
	activity.activity_changed.connect(func(message: String): events.append(message))
	activity._emit_next_event()
	activity._emit_next_event()
	activity._emit_next_event()
	_check(events.size() == 3, "The activity manager should emit its scheduled events.")
	_check(events[2] in [String(effects[0]["ambient"]), String(effects[1]["ambient"]), String(effects[2]["ambient"])], "The town activity cycle should surface a branch-specific event.")

	var restored_story = STORY_SCRIPT.new()
	root.add_child(restored_story)
	restored_story.load_save_data(story.get_save_data())
	_check(restored_story.get_world_effects().size() == 3, "World effects should be reconstructable from persisted story decisions.")

	var all_branches := [
		["archive_record", "archive_preserve", "ida_mercer"],
		["archive_record", "archive_share", "town_news_vendor"],
		["market_charter", "market_local", "northline_farmer_graham"],
		["market_charter", "market_access", "market_produce_vendor"],
		["archive_credit", "credit_volunteers", "westfield_schoolteacher"],
		["archive_credit", "credit_civic", "civic_clerk"]
	]
	for branch in all_branches:
		var branch_story = STORY_SCRIPT.new()
		root.add_child(branch_story)
		_check(branch_story.choose(String(branch[0]), String(branch[1])), "Every authored narrative branch should remain selectable.")
		var branch_effects: Array[Dictionary] = branch_story.get_world_effects()
		_check(branch_effects.size() == 1 and String(branch_effects[0]["character_id"]) == String(branch[2]), "Every branch should map to its intended character.")

	print("STORY_WORLD_IMPACT_TESTS: PASS — six branch mappings, resident memories, idempotency, persistence, greetings and ambient events.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("STORY_WORLD_IMPACT_TESTS: " + message)
		quit(1)
