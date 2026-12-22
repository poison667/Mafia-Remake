extends SceneTree
const CALENDAR_SCRIPT = preload("res://scripts/community_calendar_manager.gd")
const SCHEDULE_SCRIPT = preload("res://scripts/resident_schedule.gd")
const NPC_SCRIPT = preload("res://scripts/npc.gd")
var failures := 0
func _initialize() -> void:
 call_deferred("_run")
func _run() -> void:
 var calendar = CALENDAR_SCRIPT.new()
 root.add_child(calendar)
 var schedule = SCHEDULE_SCRIPT.new()
 var actor = StaticBody3D.new()
 actor.set_script(NPC_SCRIPT)
 actor.set("character_id","calendar_guest")
 actor.set("character_name","Calendar Guest")
 actor.position = Vector3(47,0,-22)
 root.add_child(actor)
 root.add_child(schedule)
 schedule.setup([{"actor":actor,"home":Vector3(47,0,-22),"garden":Vector3(47,0,-22),"lane":Vector3(47,0,-22),"public":Vector3(47,0,-22),"public_name":"Bell Square"}])
 var arrivals: Array[String] = []
 schedule.resident_arrived.connect(func(character_id: String, location_name: String): arrivals.append(location_name))
 calendar.advance_time(150.0)
 var event_data: Dictionary = calendar.get_current_event()
 schedule.set_calendar_event(event_data)
 schedule.elapsed = 240.0
 schedule.current_phase = 3
 schedule._move_residents(2.0)
 _assert(arrivals.size() == 1 and arrivals[0] == "Bell Square", "nearby resident attends active gathering")
 _assert(actor.global_position.distance_to(event_data["position"]) <= 2.2, "resident stands within gathering footprint")
 schedule.clear_calendar_event("wrong_event")
 _assert(not schedule.calendar_event.is_empty(), "unrelated event cannot clear active gathering")
 calendar.advance_time(75.0)
 schedule.clear_calendar_event(String(event_data["id"]))
 _assert(schedule.calendar_event.is_empty(), "event completion clears resident schedule override")
 _assert(calendar.get_current_event().is_empty(), "calendar closes completed event")
 schedule.queue_free()
 actor.queue_free()
 calendar.queue_free()
 if failures == 0:
  print("Community gathering tests passed.")
 quit(1 if failures > 0 else 0)
func _assert(condition: bool, message: String) -> void:
 if not condition:
  failures += 1
  push_error("FAIL: " + message)
