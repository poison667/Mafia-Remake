extends SceneTree

const NPC_SCRIPT := preload("res://scripts/npc.gd")
const PEDESTRIAN_SCRIPT := preload("res://scripts/pedestrian.gd")
const LIFE_SCRIPT := preload("res://scripts/pedestrian_life_manager.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var pedestrian := CharacterBody3D.new()
	pedestrian.set_script(PEDESTRIAN_SCRIPT)
	pedestrian.set("character_id", "life_test_pedestrian")
	pedestrian.set("character_name", "Marta Klein")
	pedestrian.position = Vector3.ZERO
	root.add_child(pedestrian)
	var resident := StaticBody3D.new()
	resident.set_script(NPC_SCRIPT)
	resident.set("character_id", "life_test_resident")
	resident.set("character_name", "Walter Reed")
	resident.position = Vector3(2.0, 0.0, 0.0)
	root.add_child(resident)
	var manager = LIFE_SCRIPT.new()
	root.add_child(manager)
	manager.set_process(false)
	var reports: Array[String] = []
	manager.encounter_reported.connect(func(message: String, _a: String, _b: String) -> void: reports.append(message))
	manager._scan_encounters()
	_assert(manager.encounter_total == 1, "nearby pedestrian and resident create one encounter")
	_assert(pedestrian.get("social_encounter_remaining") > 0.0, "pedestrian pauses for the greeting")
	_assert(resident.get("social_encounter_remaining") > 0.0, "resident enters a temporary social pose")
	_assert(resident.get("routine_activity") == "socializing", "resident receives the socializing activity")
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
	quit(0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("PEDESTRIAN_LIFE_TESTS: " + message)
		quit(1)
