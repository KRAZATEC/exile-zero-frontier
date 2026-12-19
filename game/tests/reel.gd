extends SceneTree
# Staged render for the development preview. Campaign progression tests are separate.
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
func _initialize() -> void: record.call_deferred()
func frames(n:int) -> void:
	for i in n: await process_frame
func record() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://film"
	await frames(68)
	c.open_menu()
	session.preferences.intro = true
	session.preferences.reduced = false
	c.start(1)
	session.front.shot_time = 10.4
	await frames(195)
	session.front.shot_time = 25.1
	await frames(72)
	session.front.shot_time = 48.9
	await frames(122)
	session._play()
	c.beacon_done()
	c.book.fact("done2")
	c.book.d.id = 3
	c.book.d.step = 1
	c.book.d.stage = "drive"
	c.build_zone()
	c.resume()
	c.car.recover(Vector3(0,0,-746))
	await frames(6)
	Input.action_press("forward")
	for i in 340:
		await process_frame
		if c.book.d.stage=="field": break
	Input.action_release("forward")
	await frames(18)
	session.input.use_pressed = true
	await frames(32)
	c.stand(c.yard.position+Vector3(0,.11,-11.8))
	await frames(14)
	c.flight()
	await frames(18)
	Input.action_press("jump")
	await frames(9)
	Input.action_release("jump")
	Input.action_press("forward")
	await frames(17)
	Input.action_release("forward")
	await frames(21)
	c.scan()
	await frames(44)
	session.input.use_pressed = true
	await frames(63)
	print("Drone stage ",c.action())
	c.drone.dock()
	c.book.d.step = 4
	c.stand(c.yard.position+Vector3(0,.1,-31))
	Input.action_press("forward")
	await frames(32)
	Input.action_release("forward")
	await frames(20)
	for i in 3:
		session.input.use_pressed = true
		await frames(33)
	print("Excavation stage ",c.action())
	c.book.d.id = 9
	c.book.d.step = 0
	c.book.d.stage = "drive"
	c.build_zone()
	c.car.recover(Vector3(0,0,-142))
	c.book.d.front = 261.
	Input.action_press("forward")
	await frames(127)
	Input.action_release("forward")
	for id in range(1,11): c.book.fact("done"+str(id))
	c.book.d.id = 0
	c.book.d.stage = "hub"
	c.book.d.front = 1.
	c.build_zone()
	c.stand(Vector3(2,.1,-6))
	Input.action_press("forward")
	await frames(66)
	Input.action_release("forward")
	await frames(25)
	c.book.fact("stop1")
	c.survey(1)
	c.car.recover(c.road.frontier.point(0)+Vector3.LEFT*36.,-PI*.5)
	c.facing = -PI*.5
	Input.action_press("forward")
	await frames(142)
	Input.action_release("forward")
	c.abandon()
	c.wardrobe()
	c.cycle("face",4)
	c.cycle("hair",4)
	await frames(64)
	c.alignment()
	await frames(25)
	c.ui.buttons[1].grab_focus()
	await frames(46)
	c.map_chart()
	await frames(56)
	c.Voices.talk(c,3,c.dispatch)
	await frames(77)
	c.title()
	await frames(42)
	session.exit_game()
