extends SceneTree

const CALENDAR_SCRIPT = preload("res://scripts/community_calendar_manager.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var calendar = CALENDAR_SCRIPT.new()
	root.add_child(calendar)
	var announcements: Array[Dictionary] = []
	calendar.event_announced.connect(func(title: String, location: String, description: String):
		announcements.append({"title": title, "location": location, "description": description})
	)
	_assert(calendar.get_current_event().is_empty(), "calendar starts without a fabricated current event")
	_assert(calendar.get_next_event().get("id") == "bell_square_market_morning", "first event is deterministic")
	calendar.advance_time(149.0)
	_assert(announcements.is_empty(), "event does not announce before its interval")
	calendar.advance_time(1.0)
	_assert(announcements.size() == 1, "event announces at its interval")
	_assert(announcements[0]["location"] == "Bell Square", "event includes a real authored district location")
	_assert(calendar.get_current_event().get("id") == "bell_square_market_morning", "current event is queryable")
	calendar.advance_time(300.0)
	_assert(announcements.size() == 3, "large time steps catch up without dropping calendar events")
	_assert(calendar.events_completed == 3, "session event count is tracked")
	_assert(calendar.get_journal_summary().contains("Northline Market"), "journal exposes the next event location")
	calendar.advance_time(-10.0)
	_assert(calendar.events_completed == 3, "negative time cannot advance the calendar")
	calendar.queue_free()
	print("Community calendar tests passed.")
	quit()

func _assert(condition: bool, message: String) -> void:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)
