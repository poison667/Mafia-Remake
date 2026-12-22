extends SceneTree

const PEDESTRIAN_SCRIPT := preload("res://scripts/pedestrian.gd")
const SIGNAL_SCRIPT := preload("res://scripts/traffic_signal.gd")
const TRAFFIC_SCRIPT := preload("res://scripts/traffic_manager.gd")

class CrossingActor:
	extends Node3D
	var crossing_active := false

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var signal_controller = SIGNAL_SCRIPT.new()
	root.add_child(signal_controller)
	signal_controller.set_process(false)
	signal_controller.phase = 0
	_assert(signal_controller.can_vehicles_proceed(), "green phase permits vehicles")
	_assert(not signal_controller.pedestrians_may_cross(), "green phase holds pedestrians")
	signal_controller.phase = 1
	_assert(not signal_controller.pedestrians_may_cross(), "amber phase keeps pedestrians waiting")
	signal_controller.phase = 2
	_assert(not signal_controller.can_vehicles_proceed(), "red phase holds vehicles")
	_assert(signal_controller.pedestrians_may_cross(), "red phase permits pedestrian crossing")

	var pedestrian := CharacterBody3D.new()
	pedestrian.set_script(PEDESTRIAN_SCRIPT)
	pedestrian.crossing_signal_controller = signal_controller
	pedestrian.crossing_waypoint_indices = PackedInt32Array([2])
	root.add_child(pedestrian)
	_assert(pedestrian.crossing_waypoint_indices.has(2), "crossing waypoint is explicitly configured")
	_assert(pedestrian._pedestrians_may_cross(), "pedestrian reads the live crossing phase")
	signal_controller.phase = 0
	_assert(not pedestrian._pedestrians_may_cross(), "pedestrian waits when traffic has green")

	var traffic := Node3D.new()
	traffic.set_script(TRAFFIC_SCRIPT)
	root.add_child(traffic)
	var crossing_actor := CrossingActor.new()
	crossing_actor.add_to_group("pedestrian_actor")
	crossing_actor.crossing_active = true
	crossing_actor.position = Vector3(2.0, 0.0, 0.0)
	root.add_child(crossing_actor)
	_assert(traffic._pedestrian_has_priority_near(Vector3.ZERO), "traffic yields to a pedestrian in the crossing")
	crossing_actor.crossing_active = false
	_assert(not traffic._pedestrian_has_priority_near(Vector3.ZERO), "traffic resumes after the crossing clears")

	var car_a := Node3D.new()
	var car_b := Node3D.new()
	traffic.route_points = PackedVector3Array([Vector3.ZERO, Vector3(12, 0, 0)])
	traffic.traffic_cars = [car_a, car_b]
	traffic.waypoint_indices = [1, 1]
	root.add_child(car_a)
	root.add_child(car_b)
	car_b.position = Vector3(3.0, 0.0, 0.0)
	_assert(traffic._vehicle_ahead(0), "traffic maintains a following gap behind another car")
	car_b.position = Vector3(0.0, 0.0, 4.0)
	_assert(not traffic._vehicle_ahead(0), "lateral traffic does not create a false following block")

	pedestrian.queue_free()
	traffic.queue_free()
	signal_controller.queue_free()
	crossing_actor.queue_free()
	print("PEDESTRIAN_CROSSING_TESTS: ", "PASS" if failures == 0 else "FAIL — %d assertion(s)" % failures)
	quit(1 if failures > 0 else 0)

func _assert(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("PEDESTRIAN_CROSSING_TESTS: " + message)
