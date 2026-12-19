extends SceneTree

const Objective = preload("res://core/objective.gd")

func _initialize() -> void:
	var mission := Objective.new()
	for i in 2:
		if mission.arrive() or mission.recover(2.1, true) or mission.recover(1.0, false):
			fail("Accepted an invalid command")
			return
		if not mission.recover(1.9, true) or mission.recover(1.0, true):
			fail("Pickup latch")
			return
		if not mission.arrive() or mission.arrive() or mission.recover(1.0, true):
			fail("Completion should fire exactly once")
			return
		mission = Objective.new()
	print("PASS   empty home, range, focus, duplicate pickup, completion latch, clean restart")
	quit(0)

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)
