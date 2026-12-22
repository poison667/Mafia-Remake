extends Node
class_name ChapterManager

signal chapter_changed(title: String, objective: String)
signal chapter_message(message: String)
signal progression_event(event_id: String, points: int, reason: String)

const CHAPTERS := [
	{
		"title": "Chapter I — The Lost Edition",
		"reward": 18,
		"steps": [
			{"target":"ida_mercer","objective":"Meet Ida Mercer beside Bell Street Civic Square."},
			{"target":"bell_archive_press","objective":"Inspect the old printing press display."},
			{"target":"bell_archive_photo_case","objective":"Examine the missing edition's photograph case."},
			{"target":"ida_mercer","objective":"Return to Ida with the archive findings."}
		]
	},
	{
		"title": "Chapter II — The Market Chronicle",
		"reward": 22,
		"steps": [
			{"target":"market_produce_vendor","objective":"Ask George Bell about the market's early history."},
			{"target":"market_noticeboard","objective":"Read the Bell Street Market records and notices."},
			{"target":"bell_archive_editor_board","objective":"Check the editor's notes at Civic Square."},
			{"target":"ida_mercer","objective":"Bring the market account back to Ida."}
		]
	},
	{
		"title": "Chapter III — A Town Remembered",
		"reward": 30,
		"steps": [
			{"target":"civic_clerk","objective":"Speak with Evelyn Ward about the town records."},
			{"target":"civic_service_board","objective":"Review the public service archive notice."},
			{"target":"reading_room_catalogue","objective":"Cross-check the public reading room catalogue."},
			{"target":"ida_mercer","objective":"Deliver the completed town history to Ida."}
		]

	},
	{
		"title": "Chapter IV — Letters Across Town",
		"reward": 34,
		"steps": [
			{"target":"westfield_post_counter","objective":"Ask the post counter about the old neighbourhood delivery routes."},
			{"target":"civic_mail_shelves","objective":"Review the civic office's archived mail shelves."},
			{"target":"westfield_post_boxes","objective":"Check the public post boxes for the dated route notices."},
			{"target":"ida_mercer","objective":"Return to Ida with the verified postal history."}
		]
	},
	{
		"title": "Chapter V — The Country Almanac",
		"reward": 38,
		"steps": [
			{"target":"northline_visitor_reception","objective":"Visit the Northline visitor centre and ask about regional records."},
			{"target":"northline_visitor_wall_map","objective":"Compare the marked countryside routes on the regional map."},
			{"target":"willow_lake_nature_board","objective":"Read the Willow Lake nature guide and seasonal notes."},
			{"target":"ida_mercer","objective":"Bring the countryside notes back to Ida."}
		]
	},
	{
		"title": "Chapter VI — The Goods Ledger",
		"reward": 42,
		"steps": [
			{"target":"northline_depot_manifest","objective":"Inspect the Northline goods depot manifest."},
			{"target":"northline_depot_inventory","objective":"Check the depot's recorded inventory categories."},
			{"target":"northline_delivery_route_board","objective":"Review the regional delivery route board."},
			{"target":"ida_mercer","objective":"Deliver the reconciled goods ledger to Ida."}
		]
	},
	{
		"title": "Chapter VII — The Last Timetable",
		"reward": 46,
		"steps": [
			{"target":"bell_street_east_station","objective":"Visit Bell Street East station and inspect its public history."},
			{"target":"station_service_board","objective":"Read the station service board and route information."},
			{"target":"northline_fields_station","objective":"Check the Northline Fields rural platform records."},
			{"target":"ida_mercer","objective":"Return the completed railway timeline to Ida."}
		]
	},
	{
		"title": "Chapter VIII — A Living Landscape",
		"reward": 52,
		"steps": [
			{"target":"ridgeview_reserve_survey","objective":"Read the Ridgeview community wildlife survey."},
			{"target":"ridgeview_reserve_observation_deck","objective":"Visit the reserve observation deck and compare the habitat notes."},
			{"target":"willow_lake_bird_hide","objective":"Inspect the Willow Lake birdwatching shelter and its visitor guidance."},
			{"target":"ida_mercer","objective":"Present the completed landscape record to Ida."}
		]
	}
]

var chapter_index := 0
var step_index := 0
var completed_chapters := 0
var completed := false
var mission_manager: Node
var story_decisions: Dictionary = {}

func setup(manager: Node) -> void:
	mission_manager = manager
	_emit_status()

func set_story_decisions(value: Dictionary) -> void:
	story_decisions = value.duplicate(true)
	_emit_status()

func _get_active_steps(chapter: Dictionary) -> Array:
	var steps: Array = chapter["steps"].duplicate(true)
	match chapter_index:
		3:
			if String(story_decisions.get("archive_credit", "")) == "credit_volunteers":
				steps[1] = {"target": "westfield_post_boxes", "objective": "Trace the volunteer-kept correspondence through Westfield public post boxes."}
				steps[2] = {"target": "civic_mail_shelves", "objective": "Cross-check the civic mail shelves against the volunteer route notices."}
			elif String(story_decisions.get("archive_credit", "")) == "credit_civic":
				steps[1]["objective"] = "Begin with the civic archivists’ indexed mail shelves."
				steps[2]["objective"] = "Verify the official postal record against Westfield public post boxes."
		4:
			if String(story_decisions.get("market_charter", "")) == "market_local":
				steps[1] = {"target": "willow_lake_nature_board", "objective": "Start the almanac with the local stewards’ seasonal landscape notes."}
				steps[2] = {"target": "northline_visitor_wall_map", "objective": "Compare the growers’ countryside routes on the visitor-centre map."}
			elif String(story_decisions.get("market_charter", "")) == "market_access":
				steps[1]["objective"] = "Start with the public regional route map and its accessible paths."
				steps[2]["objective"] = "Cross-check the route map against Willow Lake’s public nature guide."
		5:
			if String(story_decisions.get("archive_record", "")) == "archive_share":
				steps[1] = {"target": "northline_delivery_route_board", "objective": "Follow the shared community record through the regional delivery routes."}
				steps[2] = {"target": "northline_depot_inventory", "objective": "Verify the shared route account against the depot inventory."}
			elif String(story_decisions.get("archive_record", "")) == "archive_preserve":
				steps[1]["objective"] = "Begin with the depot’s preserved inventory records."
				steps[2]["objective"] = "Verify the protected archive account against the regional delivery routes."
	return steps

func get_active_route_summary() -> String:
	if chapter_index == 3:
		match String(story_decisions.get("archive_credit", "")):
			"credit_volunteers": return "Postal route: Westfield public boxes → civic mail archive."
			"credit_civic": return "Postal route: civic mail archive → Westfield public boxes."
	if chapter_index == 4:
		match String(story_decisions.get("market_charter", "")):
			"market_local": return "Almanac route: Willow Lake nature guide → Northline regional map."
			"market_access": return "Almanac route: Northline regional map → Willow Lake nature guide."
	if chapter_index == 5:
		match String(story_decisions.get("archive_record", "")):
			"archive_share": return "Goods route: community delivery board → depot inventory."
			"archive_preserve": return "Goods route: depot inventory → community delivery board."
	return "Route: standard research order; no earlier decision changes this chapter."

func register_interaction(target_id: String) -> void:
	if completed:
		return
	var chapter: Dictionary = CHAPTERS[chapter_index]
	var steps: Array = _get_active_steps(chapter)
	var step: Dictionary = steps[step_index]
	if String(step["target"]) != target_id:
		return
	step_index += 1
	if step_index >= steps.size():
		_complete_chapter(chapter)
		return
	_emit_status()
	chapter_message.emit("Story progress updated: " + String(steps[step_index]["objective"]))

func _complete_chapter(chapter: Dictionary) -> void:
	var reward := int(chapter["reward"])
	var completed_index := chapter_index
	completed_chapters += 1
	progression_event.emit("town_chronicle_chapter_%d" % (completed_index + 1), 12, "Completed %s." % String(chapter["title"]))
	if mission_manager != null:
		mission_manager.set("cash_balance", int(mission_manager.get("cash_balance")) + reward)
		mission_manager.cash_changed.emit(int(mission_manager.get("cash_balance")))
	chapter_message.emit("%s completed. Ida paid you $%d for the research." % [String(chapter["title"]), reward])
	chapter_index += 1
	step_index = 0
	if chapter_index >= CHAPTERS.size():
		completed = true
		chapter_message.emit("The Town Chronicle is complete. Bell Street and the surrounding countryside have been documented.")
	_emit_status()

func get_current_objective() -> String:
	if completed:
		return "Complete: The Town Chronicle. All eight chapters finished."
	var chapter: Dictionary = CHAPTERS[chapter_index]
	var steps: Array = _get_active_steps(chapter)
	return String(steps[step_index]["objective"])

func get_campaign_progress() -> Dictionary:
	var total_steps := 0
	var completed_steps := 0
	for index in range(CHAPTERS.size()):
		var steps: Array = CHAPTERS[index]["steps"]
		total_steps += steps.size()
		if index < chapter_index or completed:
			completed_steps += steps.size()
		elif index == chapter_index:
			completed_steps += step_index
	return {
		"chapter_index": chapter_index,
		"chapter_count": CHAPTERS.size(),
		"completed_chapters": completed_chapters,
		"completed_steps": completed_steps,
		"total_steps": total_steps,
		"fraction": float(completed_steps) / float(maxi(1, total_steps))
	}

func get_save_data() -> Dictionary:
	return {
		"schema_version": 2,
		"chapter_index": chapter_index,
		"step_index": step_index,
		"completed_chapters": completed_chapters,
		"completed": completed
	}

func load_save_data(data: Dictionary) -> void:
	var save_version := int(data.get("schema_version", 1))
	var saved_index := int(data.get("chapter_index", 0))
	var saved_completed := bool(data.get("completed", false))
	var saved_completed_chapters := maxi(0, int(data.get("completed_chapters", saved_index)))
	# Version-one saves ended after the original three chapters. Preserve that progress
	# while allowing the expanded campaign to continue at Chapter IV.
	if save_version < 2 and saved_completed and saved_index >= 3:
		chapter_index = 3
		step_index = 0
		completed_chapters = 3
		completed = false
	elif saved_completed:
		chapter_index = CHAPTERS.size()
		step_index = 0
		completed_chapters = CHAPTERS.size()
		completed = true
	else:
		chapter_index = clampi(saved_index, 0, CHAPTERS.size() - 1)
		var chapter: Dictionary = CHAPTERS[chapter_index]
		var steps: Array = chapter["steps"]
		step_index = clampi(int(data.get("step_index", 0)), 0, steps.size() - 1)
		completed_chapters = clampi(saved_completed_chapters, 0, chapter_index)
		completed = false
	_emit_status()

func _emit_status() -> void:
	var progress := get_campaign_progress()
	var progress_line := "Campaign: %d / %d chapters  |  %d / %d objectives" % [
		int(progress["completed_chapters"]),
		int(progress["chapter_count"]),
		int(progress["completed_steps"]),
		int(progress["total_steps"])
	]
	if completed:
		chapter_changed.emit("THE TOWN CHRONICLE", get_current_objective() + "\n" + progress_line)
		return
	var chapter: Dictionary = CHAPTERS[chapter_index]
	chapter_changed.emit(String(chapter["title"]), get_current_objective() + "\n" + progress_line)

func get_journal_summary() -> String:
	var progress := get_campaign_progress()
	var title := "THE TOWN CHRONICLE"
	var objective := get_current_objective()
	if not completed:
		title = String(CHAPTERS[chapter_index]["title"])
	return "%s\nChapter %d / %d   |   Objective %d / %d\n%s\n%s" % [
		title,
		int(progress["completed_chapters"]) + (0 if completed else 1),
		int(progress["chapter_count"]),
		int(progress["completed_steps"]),
		int(progress["total_steps"]),
		objective,
		get_active_route_summary()
	]
