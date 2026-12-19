extends SceneTree

const Session = preload("res://boot/session.gd")
var errors := 0

func _initialize() -> void:
	test.call_deferred()

func verify(ok: bool, label: String) -> void:
	print("PASS  " if ok else "FAIL  ",label)
	if not ok:
		errors += 1

func finger(id: int, p: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = p
	event.pressed = down
	root.push_input(event,true)

func drag(id: int, p: Vector2, rel: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = p
	event.relative = rel
	root.push_input(event,true)

func test() -> void:
	var session := Session.new()
	session.preferences.path = ""
	root.add_child(session)
	session.front.rows[0].pressed.emit()
	session.front.rows[0].pressed.emit()
	verify(not session.input.locked and session.mode==Session.Mode.PLAY,"skip transfers control")
	await physics_frame
	await physics_frame
	var yaw := session.rig.yaw
	var before := session.player.position
	finger(4,Vector2(175,510),true)
	finger(8,Vector2(870,450),true)
	drag(4,Vector2(175,390),Vector2(0,-120))
	drag(8,Vector2(960,450),Vector2(90,0))
	for i in 30:
		await physics_frame
	verify(session.input.touch and session.player.position.distance_to(before)>1.,"left touch moves")
	verify(absf(yaw-session.rig.yaw)>.4,"concurrent right touch looks")
	finger(8,Vector2(960,450),false)
	verify(session.input.look_id==-1 and session.input.move_id==4,"pointer lifetimes independent")
	finger(4,Vector2(175,390),false)
	verify(session.input.movement()==Vector2.ZERO,"touch release stops movement")
	session.input.mirror = true
	before = session.player.position
	yaw = session.rig.yaw
	finger(4,Vector2(1110,510),true)
	finger(8,Vector2(407,425),true)
	drag(4,Vector2(1110,390),Vector2(0,-120))
	drag(8,Vector2(307,425),Vector2(-100,0))
	for i in 30: await physics_frame
	verify(session.input.move_id==4 and session.player.position.distance_to(before)>1.,"mirrored right thumb moves")
	verify(session.input.look_id==8 and absf(yaw-session.rig.yaw)>.4,"mirrored left thumb looks")
	finger(8,Vector2(307,425),false)
	finger(4,Vector2(1110,390),false)
	session.input.mirror = false
	session.toggle_pause()
	finger(9,Vector2(180,310),true)
	verify(session.input.move_id==-1,"modal blocks new movement")
	finger(9,Vector2(180,310),false)
	session.toggle_pause()
	var near := Vector3(165.6,4.02,-52.55)
	session.player.position = near
	session.rig.yaw = session.Route.heading(session.Route.POINTS[4]-session.Route.POINTS[3])
	for i in 20:
		await physics_frame
	verify(session.near_module,"fixture is focused")
	session.hud.use_button.button_down.emit()
	for i in 60:
		await physics_frame
	verify(session.player.suit.payload.visible and not session.near_module,"context button issues validated pickup")
	session.sound.stop_all()
	await create_timer(.2,true,false,true).timeout
	await process_frame
	quit(errors)
