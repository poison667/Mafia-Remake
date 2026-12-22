extends SceneTree
const CALENDAR_SCRIPT = preload("res://scripts/community_calendar_manager.gd")
func _initialize() -> void:
 call_deferred("_run")
func _run() -> void:
 var calendar = CALENDAR_SCRIPT.new()
 root.add_child(calendar)
 var announcements: Array[Dictionary] = []
 var started: Array[Dictionary] = []
 var ended: Array[String] = []
 calendar.event_announced.connect(func(title: String, location: String, description: String): announcements.append({"title":title,"location":location,"description":description}))
 calendar.event_started.connect(func(event_data: Dictionary): started.append(event_data))
 calendar.event_ended.connect(func(event_id: String): ended.append(event_id))
 _assert(calendar.get_current_event().is_empty(), "calendar starts without a fabricated current event")
 _assert(calendar.get_next_event().get("id") == "bell_square_market_morning", "first event is deterministic")
 calendar.advance_time(149.0)
 _assert(announcements.is_empty(), "event does not announce before its interval")
 calendar.advance_time(1.0)
 _assert(announcements.size() == 1, "event announces at its interval")
 _assert(announcements[0]["location"] == "Bell Square", "event includes a real authored district location")
 _assert(started[0].get("position") == Vector3(48,0,-22), "event publishes its authored world coordinate")
 _assert(calendar.register_attendee("resident_one","Bell Square"), "valid resident arrival is recorded")
 _assert(not calendar.register_attendee("resident_one","Bell Square"), "attendance is unique")
 _assert(not calendar.register_attendee("resident_two","wrong place"), "unrelated arrivals are ignored")
 _assert(calendar.get_journal_summary().contains("Residents attending: 1"), "journal reports attendance")
 calendar.advance_time(74.0)
 _assert(not calendar.get_current_event().is_empty(), "event remains active before its duration")
 calendar.advance_time(1.0)
 _assert(calendar.get_current_event().is_empty(), "event ends after its duration")
 _assert(ended.size() == 1, "event end signal fires once")
 calendar.advance_time(75.0)
 _assert(announcements.size() == 2, "next event starts on the fixed interval")
 _assert(calendar.events_completed == 2, "session event count is tracked")
 _assert(calendar.get_journal_summary().contains("Bell Street Reading Room"), "journal exposes next event location")
 calendar.advance_time(-10.0)
 _assert(calendar.events_completed == 2, "negative time cannot advance calendar")
 calendar.queue_free()
 print("Community calendar lifecycle tests passed.")
 quit()
func _assert(condition: bool, message: String) -> void:
 if not condition:
  push_error("FAIL: " + message)
  quit(1)
