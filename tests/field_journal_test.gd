extends SceneTree

const MISSION_SCRIPT := preload("res://scripts/mission_manager.gd")
const ERRAND_SCRIPT := preload("res://scripts/errand_manager.gd")
const SOCIAL_SCRIPT := preload("res://scripts/social_manager.gd")
const FREIGHT_SCRIPT := preload("res://scripts/freight_manager.gd")
const RETAIL_SCRIPT := preload("res://scripts/retail_logistics_manager.gd")
const CHAPTER_SCRIPT := preload("res://scripts/chapter_manager.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var mission = MISSION_SCRIPT.new()
	root.add_child(mission)
	var errand = ERRAND_SCRIPT.new()
	errand.setup(mission)
	root.add_child(errand)
	var social = SOCIAL_SCRIPT.new()
	root.add_child(social)
	var freight = FREIGHT_SCRIPT.new()
	freight.setup(mission)
	root.add_child(freight)
	var retail = RETAIL_SCRIPT.new()
	retail.setup(mission)
	root.add_child(retail)
	var chapters = CHAPTER_SCRIPT.new()
	chapters.setup(mission)
	root.add_child(chapters)

	_check(mission.get_journal_summary().contains("NOT STARTED"), "Mission journal should show an unstarted mission.")
	mission.register_interaction("nico")
	_check(mission.get_journal_summary().contains("IN PROGRESS"), "Mission journal should update after the first interaction.")

	_check(errand.get_journal_summary().contains("Not offered"), "Errand journal should show an unoffered errand.")
	errand.register_interaction("rosa")
	_check(errand.get_journal_summary().contains("Accepted"), "Errand journal should show an accepted parcel errand.")

	social.register_interaction("resident_arthur")
	_check(social.get_journal_summary().contains("Arthur Miller"), "Relationship journal should list the resident.")
	_check(social.get_journal_summary().contains("Favor available"), "Relationship journal should show the offered favor.")

	freight.register_interaction("northline_freight_manifest")
	_check(freight.get_journal_summary().contains("Manifest checked"), "Freight journal should reflect manifest progress.")
	freight.register_interaction("northline_depot_manifest")
	_check(freight.get_journal_summary().contains("Manifest reviewed"), "Depot journal should reflect audit progress.")
	freight.register_interaction("northline_delivery_route_board")
	_check(freight.get_journal_summary().contains("Route started"), "Rural route journal should reflect dispatch progress.")

	retail.register_interaction("northline_retail_dispatch_manifest")
	_check(retail.get_journal_summary().contains("Manifest approved"), "Retail journal should reflect dispatch progress.")

	_check(chapters.get_journal_summary().contains("Chapter 1 / 8"), "Campaign journal should show the current chapter.")
	chapters.register_interaction("ida_mercer")
	_check(chapters.get_journal_summary().contains("Objective 1 / 32"), "Campaign journal should update the objective count.")

	print("FIELD_JOURNAL_TESTS: PASS — mission, campaign, errand, relationship, freight, depot, rural route and retail progress summaries.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("FIELD_JOURNAL_TESTS: " + message)
		quit(1)
