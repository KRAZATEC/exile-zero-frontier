extends SceneTree

const Scene = preload("res://boot/main.tscn")
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")

func _initialize() -> void:
	start.call_deferred()

func start() -> void:
	var session := Scene.instantiate() as Session
	session.preferences.path = ""
	session.input.manage_pointer = false
	root.add_child(session)
	current_scene = session
	await snapshot("title")
	session.front.rows[1].pressed.emit()
	session.front.rows[1].pressed.emit()
	await snapshot("locker")
	session.front.rows[4].pressed.emit()
	session.front.rows[2].pressed.emit()
	await snapshot("options")
	session.front.back()
	session.front.rows[0].pressed.emit()
	session.front.shot_time = 3.
	await snapshot("descent")
	session.front.rows[0].pressed.emit()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await snapshot("departure")
	for i in range(1,5):
		var goal := Route.POINTS[i]
		var initial := Route.POINTS[i-1]
		session.player.position = Route.point(goal.move_toward(initial,12.))+Vector3.UP*.012
		session.rig.yaw = Route.heading(goal-initial)
		session.player.suit.rotation.y = session.rig.yaw
		await snapshot("leg%d"%i)
	session.player.position = Route.point(Route.POINTS[4].move_toward(Route.POINTS[3],1.55))
	await snapshot("pickup")
	session.input.use_pressed = true
	for i in 60:
		await process_frame
	session.rig.yaw = Route.heading(Route.POINTS[1]-Route.POINTS[3])
	session.player.suit.rotation.y = session.rig.yaw
	session.player.position = Route.point(Route.GATE.move_toward(Route.POINTS[3],15.))
	await snapshot("gate")
	session.exit_game()

func snapshot(label: String) -> void:
	for i in 5:
		await physics_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	print(label," ",frame.save_png(ProjectSettings.globalize_path("res://../tmp/v2_"+label+".png")))
