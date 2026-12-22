extends SceneTree

const CHAPTER_SCRIPT := preload("res://scripts/chapter_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var cases := [
		{"decision": "archive_credit", "choice": "credit_volunteers", "chapter": 3, "first": "westfield_post_boxes", "second": "civic_mail_shelves"},
		{"decision": "archive_credit", "choice": "credit_civic", "chapter": 3, "first": "civic_mail_shelves", "second": "westfield_post_boxes"},
		{"decision": "market_charter", "choice": "market_local", "chapter": 4, "first": "willow_lake_nature_board", "second": "northline_visitor_wall_map"},
		{"decision": "market_charter", "choice": "market_access", "chapter": 4, "first": "northline_visitor_wall_map", "second": "willow_lake_nature_board"},
		{"decision": "archive_record", "choice": "archive_share", "chapter": 5, "first": "northline_delivery_route_board", "second": "northline_depot_inventory"},
		{"decision": "archive_record", "choice": "archive_preserve", "chapter": 5, "first": "northline_depot_inventory", "second": "northline_delivery_route_board"}
	]
	for case in cases:
		var manager = CHAPTER_SCRIPT.new()
		root.add_child(manager)
		manager.chapter_index = int(case["chapter"])
		manager.set_story_decisions({String(case["decision"]): String(case["choice"])})
		var steps: Array = manager._get_active_steps(CHAPTER_SCRIPT.CHAPTERS[int(case["chapter"])])
		_check(String(steps[1]["target"]) == String(case["first"]), "Branch should choose the intended first research stop.")
		_check(String(steps[2]["target"]) == String(case["second"]), "Branch should choose the intended second research stop.")
		_check(manager.get_active_route_summary().contains("route") or manager.get_active_route_summary().contains("Route"), "Field Journal should describe the active branch route.")
		manager.step_index = 1
		_check(manager.get_current_objective() == String(steps[1]["objective"]), "HUD objective must use the branch-specific route.")
		var saved: Dictionary = manager.get_save_data()
		var restored = CHAPTER_SCRIPT.new()
		root.add_child(restored)
		restored.load_save_data(saved)
		restored.set_story_decisions({String(case["decision"]): String(case["choice"])})
		_check(restored.get_current_objective() == manager.get_current_objective(), "Branch objective should reconstruct after loading the campaign and story decision.")
		manager.queue_free()
		restored.queue_free()

	var fallback = CHAPTER_SCRIPT.new()
	root.add_child(fallback)
	fallback.chapter_index = 3
	var fallback_steps: Array = fallback._get_active_steps(CHAPTER_SCRIPT.CHAPTERS[3])
	_check(String(fallback_steps[1]["target"]) == "civic_mail_shelves", "No-decision legacy saves must retain a valid default route.")
	_check(fallback.get_campaign_progress()["total_steps"] == 32, "Branch routes must not inflate or reduce campaign completion totals.")
	print("CHAPTER_BRANCH_ROUTE_TESTS: PASS — six decision routes, objective updates, journal summaries, save reconstruction and legacy fallback.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("CHAPTER_BRANCH_ROUTE_TESTS: " + message)
		quit(1)
