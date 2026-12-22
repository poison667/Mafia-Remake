extends SceneTree

const SCHEDULE_SCRIPT = preload("res://scripts/resident_schedule.gd")
const NPC_SCRIPT = preload("res://scripts/npc.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var schedule = SCHEDULE_SCRIPT.new()
	var actor := StaticBody3D.new()
	actor.set_script(NPC_SCRIPT)
	actor.set("character_id", "activity_test_neighbor")
	actor.set("character_name", "Activity Test Neighbor")
	actor.position = Vector3.ZERO
	root.add_child(actor)
	root.add_child(schedule)
	schedule.setup([{
		"actor": actor,
		"home": Vector3.ZERO,
		"garden": Vector3(4, 0, 0),
		"lane": Vector3(8, 0, 0),
		"public": Vector3(12, 0, 0),
		"public_name": "Bell Square",
		"focus_garden": Vector3(4, 0, 5),
		"activity_home": "reading",
		"activity_garden": "tending",
		"activity_lane": "working",
		"activity_public": "observing"
	}])
	schedule.elapsed = 80.0
	schedule._update_schedule(true)
	schedule._move_residents(0.5)
	print("RESIDENT_ACTIVITY_TRACE garden activity=", actor.get("routine_activity"), " pose=", actor.get_node("CharacterAppearance").get("activity_pose"), " position=", actor.global_position, " rotation=", actor.rotation.y)
	_assert(actor.get("routine_activity") == "tending", "garden phase applies the authored activity")
	var appearance = actor.get_node("CharacterAppearance")
	_assert(appearance.get("activity_pose") == "tending", "character visual receives the correct garden pose")
	_assert(actor.global_position.x > 0.0, "resident moves toward the garden destination")
	_assert(actor.rotation.y > 0.0, "resident turns toward the destination while moving")
	var dialogue: String = actor.interact()
	_assert(dialogue.contains("looking after the garden beds"), "resident dialogue reflects the current routine activity")
	schedule.elapsed = 160.0
	schedule._update_schedule(true)
	schedule._move_residents(0.5)
	print("RESIDENT_ACTIVITY_TRACE lane activity=", actor.get("routine_activity"), " position=", actor.global_position)
	_assert(actor.get("routine_activity") == "working", "lane phase changes to the authored lane activity")
	schedule.elapsed = 240.0
	schedule._update_schedule(true)
	schedule._move_residents(0.5)
	print("RESIDENT_ACTIVITY_TRACE public activity=", actor.get("routine_activity"), " position=", actor.global_position)
	_assert(actor.get("routine_activity") == "observing", "public phase uses its authored activity")
	schedule.set_calendar_event({"id":"test_event","cycle":1,"title":"Test Gathering","location":"Bell Square","position":Vector3(12,0,0),"radius":20.0})
	schedule._move_residents(0.5)
	print("RESIDENT_ACTIVITY_TRACE event activity=", actor.get("routine_activity"), " journal=", schedule.get_journal_summary())
	_assert(actor.get("routine_activity") == "socializing", "active calendar gathering overrides the normal public activity")
	_assert(schedule.get_journal_summary().contains("Test Gathering"), "routine journal reports the gathering focus")
	schedule.clear_calendar_event("test_event")
	schedule._move_residents(0.5)
	_assert(actor.get("routine_activity") == "observing", "ending the gathering restores the normal public activity")
	schedule.queue_free()
	actor.queue_free()
	print("Resident activity tests passed.")
	quit()

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)
