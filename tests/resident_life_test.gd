extends SceneTree

const SCHEDULE_SCRIPT = preload("res://scripts/resident_schedule.gd")
const SOCIAL_SCRIPT = preload("res://scripts/social_manager.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var schedule = SCHEDULE_SCRIPT.new()
	root.add_child(schedule)
	var actor := StaticBody3D.new()
	actor.set_script(preload("res://scripts/npc.gd"))
	actor.set("character_id", "test_neighbor")
	actor.set("character_name", "Test Neighbor")
	root.add_child(actor)
	var arrivals: Array[String] = []
	schedule.resident_arrived.connect(func(character_id: String, location: String):
		arrivals.append(character_id + "|" + location)
	)
	schedule.setup([{"actor":actor,"home":Vector3.ZERO,"garden":Vector3(4,0,0),"lane":Vector3(8,0,0),"public":Vector3(10,0,0),"public_name":"Bell Square"}])
	_assert(schedule.current_phase == 0, "schedule begins at home")
	schedule.elapsed = 80.0
	schedule._update_schedule(true)
	_assert(schedule.current_phase == 1, "garden is the second phase")
	schedule.elapsed = 160.0
	schedule._update_schedule(true)
	_assert(schedule.current_phase == 2, "lane is the third phase")
	schedule.elapsed = 240.0
	schedule._update_schedule(true)
	_assert(schedule.current_phase == 3, "public gathering is the fourth phase")
	schedule._move_residents(10.0)
	_assert(actor.position == Vector3(10,0,0), "resident reaches public gathering point")
	_assert(arrivals.size() == 1 and arrivals[0] == "test_neighbor|Bell Square", "arrival is announced once")
	schedule._move_residents(1.0)
	_assert(arrivals.size() == 1, "arrival notification is not repeated every frame")

	var social = SOCIAL_SCRIPT.new()
	root.add_child(social)
	social.register_interaction("resident_arthur")
	var contextual := social.get_character_response("resident_arthur", "A default greeting.", 2, Vector3(48,0,-22))
	_assert(contextual.contains("Bell Square"), "NPC dialogue reflects its physical location")
	var ordinary := social.get_character_response("resident_arthur", "A default greeting.", 2, Vector3(300,0,300))
	_assert(not ordinary.contains("Bell Square"), "distant dialogue does not use the wrong location")
	var no_position := social.get_character_response("resident_arthur", "A default greeting.", 2)
	_assert(not no_position.contains("Bell Square"), "legacy callers remain compatible")
	schedule.queue_free()
	actor.queue_free()
	social.queue_free()
	print("Resident-life tests passed.")
	quit()

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)


func _test_calendar_gathering_routing() -> void:
	var schedule = SCHEDULE_SCRIPT.new()
	var actor = StaticBody3D.new()
	actor.set("character_id", "calendar_guest")
	actor.global_position = Vector3(47, 0, -22)
	root.add_child(actor)
	root.add_child(schedule)
	schedule.setup([{"actor": actor, "home": Vector3(47, 0, -22), "garden": Vector3(47, 0, -22), "lane": Vector3(47, 0, -22), "public": Vector3(47, 0, -22), "public_name": "Bell Square"}])
	schedule.set_calendar_event({"id":"test_market","cycle":1,"location":"Bell Square","position":Vector3(48,0,-22),"radius":20.0})
	schedule.elapsed = 240.0
	schedule.current_phase = 3
	var arrivals: Array[String] = []
	schedule.resident_arrived.connect(func(character_id: String, location_name: String): arrivals.append(location_name))
	schedule._move_residents(0.5)
	_assert(arrivals.size() == 1 and arrivals[0] == "Bell Square", "resident is routed to active calendar gathering")
	schedule.clear_calendar_event("another_event")
	_assert(not schedule.calendar_event.is_empty(), "unrelated event end cannot clear active gathering")
	schedule.clear_calendar_event("test_market")
	_assert(schedule.calendar_event.is_empty(), "matching event end clears active gathering")
	schedule.queue_free()
	actor.queue_free()
