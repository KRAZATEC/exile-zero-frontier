extends SceneTree

const Session = preload("res://boot/session.gd")
var game := Session.new()
var errors := 0
var capture := false

func _initialize() -> void:
	capture = DisplayServer.get_name()!="headless"
	test.call_deferred()

func expect(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
	print("PASS  " if ok else "FAIL  ",label)

func tick(n: int) -> void:
	for i in n:
		await physics_frame

func command(mode: int, action: String) -> void:
	if mode==2:
		var button: Button = game.hud.use_button if action=="use" else game.hud.jump_button
		button.button_down.emit()
		return
	var event: InputEvent = InputMap.action_get_events(action)[mode].duplicate()
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)

func shot(label: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		var file := ProjectSettings.globalize_path("res://../evidence/ascent/"+label+".png")
		expect(root.get_texture().get_image().save_png(file)==OK,"capture "+label)

func near() -> void:
	var station := game.world.stations
	var grip := station.handles[0]
	var aim := grip.basis.get_euler().y
	var p := station.target+grip.basis.z*.96-grip.basis.x*.19-Vector3.UP*1.165
	game.player.reset_at(p,aim)
	game.rig.yaw = aim
	await tick(24)

func test() -> void:
	game.preferences.path = ""
	game.input.manage_pointer = false
	root.add_child(game)
	await tick(6)
	game.front.rows[3].pressed.emit()
	game.front.rows[5].pressed.emit()
	await tick(3)
	await shot("controls")
	game.front.back()
	game.front.back()
	game.preferences.intro = false
	game.begin()
	for device in 3:
		print(["KEYBOARD","PAD EVENTS","TOUCH ACTIONS"][device])
		game.input.touch = device==2
		await near()
		expect(game.near_module,"area focus clear")
		command(device,"use")
		await tick(10)
		expect(game.use.active and game.use.reach_time>0.,"uncommitted reach")
		if device==0:
			await shot("reach")
		command(device,"jump")
		await tick(9)
		expect(not game.use.active and game.use.canceled and game.use.return_time<=0. and game.world.stations.module_mount.visible and not game.player.suit.payload.visible,"jump interrupts before contact, hand released")
		await tick(45)
		if device==0:
			command(device,"use")
			await tick(7)
			game.toggle_pause()
			await tick(4)
			expect(not game.use.active and game.world.stations.module_mount.visible,"pause aborts")
			game.toggle_pause()
			await tick(4)
			command(device,"use")
			await tick(8)
			game.rig.yaw += PI
			await tick(4)
			expect(game.use.canceled and game.world.stations.module_mount.visible,"lost focus")
			game.rig.yaw -= PI
			await tick(4)
			command(device,"use")
			await tick(7)
			game.world.stations.module_mount.hide()
			await tick(5)
			expect(game.use.canceled and game.objective.phase==game.Objective.Phase.SEEK,"prop disappears")
			game.world.stations.module_mount.show()
			await tick(6)
		command(device,"use")
		await tick(42)
		expect(game.player.suit.payload.visible and game.use.contact_error<.02,"verified grip %.5f m"%game.use.contact_error)
		command(device,"use")
		await tick(2)
		expect(game.objective.phase==game.Objective.Phase.RETURN and not game.use.active,"duplicate use ignored")
		game.toggle_pause()
		game.restart()
		await tick(4)
	game.toggle_pause()
	game.return_to_menu()
	game.begin_trial()
	await tick(12)
	var course := game.course
	var player := game.player
	var face := -course.global_basis.z
	var travel := game.traverse
	var tag := course.targets[0]
	var wall := StaticBody3D.new()
	var ceiling := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(6,.14,1.3)
	ceiling.shape = shape
	wall.add_child(ceiling)
	course.add_child(wall)
	wall.position = Vector3(0,2.26,-6.)
	player.reset_at(course.to_global(Vector3(0,.02,-5.0)),course.YAW)
	await tick(10)
	expect(not travel.begin(player,tag,face),"blocked vault sweep")
	wall.queue_free()
	await process_frame
	player.reset_at(course.to_global(Vector3(0,.02,-5.478)),course.YAW)
	await tick(10)
	expect(travel.begin(player,tag,face),"vault while touching rail")
	await tick(62)
	expect(course.stage==1,"point blank vault landed")
	course.stage = 3
	player.reset_at(course.to_global(Vector3(0,.56,-22.3)),course.YAW)
	await tick(18)
	command(0,"use")
	await tick(39)
	Input.action_press("forward")
	await tick(35)
	Input.action_release("forward")
	command(0,"use")
	await tick(36)
	expect(not travel.active and travel.interrupted and player.is_on_floor() and course.stage==3,"ladder interrupted")
	player.reset_at(course.to_global(Vector3(0,3.86,-23.95)),course.YAW+PI)
	game.rig.yaw = course.YAW+PI
	course.stage = 4
	await tick(14)
	command(1,"use")
	await tick(40)
	Input.action_press("back")
	await tick(132)
	Input.action_release("back")
	await tick(58)
	expect(not travel.active and player.is_on_floor() and course.stage==3 and absf(player.position.y-.54)<.06,"descend from upper deck")
	print("INTERRUPTION DONE failures ",errors)
	game.sound.stop_all()
	await create_timer(.22).timeout
	quit(errors)
