extends SceneTree

const PROFILE_SCRIPT := preload("res://scripts/community_profile_manager.gd")
const SAVE_SCRIPT := preload("res://scripts/save_manager.gd")
const STORY_SCRIPT := preload("res://scripts/story_consequence_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var profile = PROFILE_SCRIPT.new()
	root.add_child(profile)
	var rank_events: Array[String] = []
	profile.rank_advanced.connect(func(title: String, _message: String) -> void: rank_events.append(title))

	_check(profile.award("mission_one", 15, "Opening mission"), "First activity award should be accepted.")
	_check(not profile.award("mission_one", 15, "Duplicate"), "Duplicate activity award must be rejected.")
	_check(profile.standing_points == 15, "Duplicate awards must not inflate standing.")
	_check(profile.award("errand_one", 10, "Errand"), "Second unique activity should be accepted.")
	_check(profile.get_rank_title() == "Familiar Face", "Twenty-five points should unlock Familiar Face.")
	_check(rank_events.size() == 1 and rank_events[0] == "Familiar Face", "Rank advancement should emit exactly once.")
	for index in range(5):
		profile.award("chapter_%d" % index, 12, "Chapter completion")
	_check(profile.get_rank_title() == "Trusted Neighbor", "Standing should reach Trusted Neighbor at 75 points.")
	var summary := profile.get_journal_summary()
	_check(summary.contains("Trusted Neighbor"), "Journal summary should show the current rank.")
	_check(summary.contains("Activities recorded: 7"), "Journal summary should count unique activities.")

	var save_manager = SAVE_SCRIPT.new()
	root.add_child(save_manager)
	var story = STORY_SCRIPT.new()
	root.add_child(story)
	_check(story.choose("archive_record", "archive_share"), "A story branch should be ready for persistence.")
	_check(not story.consume_callback("market_noticeboard").is_empty(), "A delivered callback should be ready for persistence.")
	var player := CharacterBody3D.new()
	root.add_child(player)
	var mission = load("res://tests/profile_save_stub.gd").new()
	root.add_child(mission)
	_check(save_manager.save_game(player, mission, null, null, null, null, null, null, null, true, profile, story), "Profile-aware save should succeed.")
	profile.standing_points = 0
	profile.awarded_events.clear()
	_check(save_manager.load_game(player, mission, null, null, null, null, null, null, null, profile, story), "Profile-aware load should succeed.")
	_check(profile.standing_points == 85, "Load should restore standing points.")
	_check(profile.awarded_events.size() == 7, "Load should restore the unique event ledger.")
	_check(profile.get_rank_title() == "Trusted Neighbor", "Load should restore the derived rank.")
	_check(story.get_choice_label("archive_record") == "Share copies with the neighborhood", "SaveManager should restore story decisions.")
	_check(story.consume_callback("market_noticeboard").is_empty(), "SaveManager should preserve delivered story callbacks.")
	var final_rank_profile = PROFILE_SCRIPT.new()
	root.add_child(final_rank_profile)
	_check(final_rank_profile.award("all_current_activities", 200, "Complete current activity set"), "Final-rank test award should be accepted.")
	_check(final_rank_profile.get_rank_title() == "Keeper of the Chronicle", "The highest rank must be reachable within the current activity reward budget.")
	_cleanup()
	print("COMMUNITY_PROFILE_TESTS: PASS — unique awards, rank thresholds, rank events, journal summary and save/load persistence.")
	quit(0)

func _create_mission_stub() -> Node:
	var stub := Node.new()
	stub.set_script(load("res://tests/profile_save_stub.gd"))
	return stub

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("COMMUNITY_PROFILE_TESTS: " + message)
		quit(1)

func _cleanup() -> void:
	for path in ["user://mremake_save.json", "user://mremake_save.backup.json", "user://mremake_save.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
