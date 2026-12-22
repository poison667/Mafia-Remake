extends SceneTree

const LIFE_SCRIPT := preload("res://scripts/pedestrian_life_manager.gd")
var failures := 0

class TestActor:
	extends Node3D
	var character_id := ""
	var character_name := ""
	var social_encounter_remaining := 0.0
	var routine_activity := ""
	var focus_position := Vector3.ZERO

	func begin_social_encounter(focus: Vector3, duration: float) -> void:
		social_encounter_remaining = maxf(social_encounter_remaining, duration)
		focus_position = focus
		routine_activity = "socializing"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var pedestrian := TestActor.new()
	pedestrian.character_id = "life_test_pedestrian"
	pedestrian.character_name = "Marta Klein"
	pedestrian.add_to_group("pedestrian_actor")
	root.add_child(pedestrian)
	var resident := TestActor.new()
	resident.character_id = "life_test_resident"
	resident.character_name = "Walter Reed"
	resident.add_to_group("named_character")
	resident.position = Vector3(2.0, 0.0, 0.0)
	root.add_child(resident)
	var manager = LIFE_SCRIPT.new()
	root.add_child(manager)
	manager.set_process(false)
	var reports: Array[String] = []
	manager.encounter_reported.connect(func(message: String, _a: String, _b: String) -> void: reports.append(message))
	manager._scan_encounters()
	_assert(manager.encounter_total == 1, "nearby pedestrian and resident create one encounter")
	_assert(pedestrian.social_encounter_remaining > 0.0, "pedestrian pauses for the greeting")
	_assert(resident.social_encounter_remaining > 0.0, "resident enters a temporary social pose")
	_assert(resident.routine_activity == "socializing", "resident receives the socializing activity")
	_assert(reports.size() == 1 and reports[0].contains("Marta Klein"), "encounter produces a named neighborhood report")
	manager._scan_encounters()
	_assert(manager.encounter_total == 1, "pair cooldown prevents repeated greeting spam")
	resident.global_position = Vector3(0.0, 8.0, 0.0)
	manager._scan_encounters()
	_assert(manager.encounter_total == 1, "different interior floors do not trigger encounters")
	_assert(manager.get_journal_summary().contains("Friendly resident encounters observed: 1"), "Field Journal summary reports encounter count")
	manager.queue_free()
	pedestrian.queue_free()
	resident.queue_free()
	print("PEDESTRIAN_LIFE_TESTS: PASS — proximity greetings, timed pauses, social poses, pair cooldown, floor separation and journal summary.")
	quit(1 if failures > 0 else 0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("PEDESTRIAN_LIFE_TESTS: " + message)
