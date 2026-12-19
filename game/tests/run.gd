extends SceneTree

# Integration route. Drives the real player through input, with no position
# overrides except the separately marked below-floor recovery fault.
const Scene = preload("res://boot/main.tscn")
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
const Objective = preload("res://core/objective.gd")
var session: Session
var capture := false
var cycle := 0
var failure := false

func _initialize() -> void:
	capture = DisplayServer.get_name() != "headless"
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 1. if capture else 16.
	Engine.physics_ticks_per_second = int(60 * Engine.time_scale)
	start.call_deferred()

func check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL  ",label)
		failure = true
		quit(1)
	else:
		print("PASS  ",label)

func wait_steps(n: int) -> void:
	for i in n:
		await physics_frame

func frame(label: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path("res://../evidence/ascent/"+label+".png")
		check(root.get_texture().get_image().save_png(path)==OK,"capture "+label)

func check_corridor(points: Array[Vector2]) -> void:
	# Sweep a three-metre-wide footprint along the marked route. Clear the
	# sloping floor by 5 cm at the uphill edge of the test cylinder.
	var probe := CylinderShape3D.new()
	probe.radius = 1.5
	probe.height = 1.55
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	var space := session.get_world_3d().direct_space_state
	for leg in Route.LAST:
		var a: Vector2 = points[leg]
		var b: Vector2 = points[leg+1]
		var n := ceili(a.distance_to(b)*4.)
		for i in n+1:
			var p := a.lerp(b,float(i)/n)
			if p.distance_to(Route.POINTS[4])<2.2:
				break  # The destination plinth is intentionally solid.
			query.transform = Transform3D(Basis.IDENTITY,Route.point(p)+Vector3.UP*1.075)
			var hits := space.intersect_shape(query,1)
			if not hits.is_empty():
				check(false,"corridor obstructed at %s by %s"%[p,hits[0].collider.name])
				return
	check(true,"3 m corridor sampled at 25 cm intervals to module approach")

func drive(goal: Vector2, until: float, reverse := false) -> void:
	var start_time := session.elapsed
	var fast := cycle == 2
	if fast:
		Input.action_press("sprint")
	var timeout := int((Route.flat(session.player.position).distance_to(goal)/3.2+12)*60)
	for i in timeout:
		var delta := goal-Route.flat(session.player.position)
		if delta.length()<4.:
			Input.action_release("sprint")
		if delta.length() <= until or session.objective.phase==Objective.Phase.COMPLETE:
			break
		var desired := Route.heading(-delta if reverse else delta)
		var change := wrapf(desired-session.rig.yaw,-PI,PI)
		session.input.look.x = -clampf(change,-.046,.046)
		if absf(change)<.18:
			Input.action_press("back" if reverse else "forward")
		else:
			Input.action_release("forward")
			Input.action_release("back")
		await physics_frame
	Input.action_release("forward")
	Input.action_release("back")
	Input.action_release("sprint")
	var distance := Route.flat(session.player.position).distance_to(goal)
	check(distance<=until+.1,"walk to %s  %.2f m remaining  %.2f s"%[goal,distance,session.elapsed-start_time])
	if failure:
		printerr("at ",session.player.position," velocity ",session.player.velocity," paused ",session.suspended)
	await wait_steps(14)

func tap(action: StringName) -> void:
	var key: InputEventKey = InputMap.action_get_events(action)[0].duplicate()
	key.pressed = true
	root.push_input(key)
	key = key.duplicate()
	key.pressed = false
	root.push_input(key)

func hold_shot(frames: int) -> void:
	# Hold important UI and views long enough to read during accelerated travel in Movie Maker.
	# Render the same frame without advancing gameplay or mission time.
	if capture:
		paused = true
		for i in frames:
			await process_frame
		paused = false

func start() -> void:
	print("Q02  seed 73019   60 Hz  time scale ",Engine.time_scale)
	session = Scene.instantiate()
	session.preferences.path = ""
	session.input.manage_pointer = false
	root.add_child(session)
	current_scene = session
	await wait_steps(36)
	check(session.mode==Session.Mode.MENU and session.elapsed==0. and session.input.locked,"title owns input on startup")
	await frame("title")
	await hold_shot(38)
	session.front.rows[2].pressed.emit()
	session.front.rows[1].pressed.emit()
	await wait_steps(24)
	await frame("locker")
	await hold_shot(30)
	if capture:
		for i in 36:
			session.front.rotation_offset += .065
			await process_frame
	session.front.rows[4].pressed.emit()
	session.front.rows[0].pressed.emit()
	check(session.mode==Session.Mode.INTRO,"launch starts signal sequence")
	await wait_steps(198)
	await frame("opening")
	for n in 60*60:
		if session.mode==Session.Mode.PLAY:
			break
		await physics_frame
	check(session.mode==Session.Mode.PLAY and session.player.suit.materials[session.player.suit.SHELL].albedo_color==session.preferences.SHELLS[1],"unskipped handoff with selected suit")
	if capture:
		print("Intro at normal speed, travel at 3x")
		Engine.time_scale = 3.
		Engine.physics_ticks_per_second = 180
	for n in (1 if capture else 2):
		cycle = n+1
		print("ROUND ",cycle)
		await wait_steps(85)
		check_corridor(Route.POINTS)
		var gate := Route.point(Route.GATE)+Vector3.UP
		var side := Route.point(Route.POINTS[1]).direction_to(Route.point(Route.POINTS[3]))
		var ray := PhysicsRayQueryParameters3D.create(gate-side*2.,gate+side*2.,1)
		var space := session.get_world_3d().direct_space_state
		check(not space.intersect_ray(ray).is_empty(),"closed signal gate blocks crossing")
		await frame("01_haven")
		await hold_shot(12)
		await drive(Vector2(40.,42.2857),.4)
		await drive(Route.POINTS[0],1.,true)
		check(session.objective.phase==Objective.Phase.SEEK,"empty return rejected")
		tap("pause")
		await wait_steps(2)
		var frozen := session.elapsed
		Input.action_press("forward")
		tap("use")
		await wait_steps(90)
		Input.action_release("forward")
		check(session.suspended and session.elapsed==frozen and not session.input.use_pressed,"pause freezes simulation, clears commands")
		await frame("02_pause")
		await hold_shot(23)
		tap("pause")
		check(not session.suspended,"resume with Esc")
		for i in range(1,5):
			if i==4:
				await drive(Route.POINTS[4],20.45)
				await frame("04_relay")
				await hold_shot(18)
			await drive(Route.POINTS[i],1.8 if i==4 else .9)
			if i==2:
				await frame("03_ribs")
		check(session.near_module,"module in focus")
		await wait_steps(100)
		await frame("05_module")
		await hold_shot(39)
		tap("use")
		await wait_steps(3)
		tap("use")
		await wait_steps(60)
		check(space.intersect_ray(ray).is_empty(),"gate collision released on pickup")
		check_corridor(Route.HOMEWARD)
		check(session.objective.phase==Objective.Phase.RETURN and not session.near_module and not session.world.stations.module_mount.visible and session.player.suit.payload.visible and session.world.stations.home_light.visible,"single pickup, world changed after duplicate use")
		await frame("06_recovered")
		await hold_shot(21)
		if not capture:
			var anchor := session.player.anchor
			session.player.position.y = -20.
			await wait_steps(4)
			check(session.player.position.distance_to(anchor)<.05 and session.objective.phase==Objective.Phase.RETURN,"fault injection, restored safe anchor with payload")
		for i in [3,2,1,0]:
			if i==0:
				await drive(Route.HOMEWARD[0],19.)
				await frame("08_homecoming")
				await hold_shot(27)
			await drive(Route.HOMEWARD[i],6. if i==0 else .9)
			if i==3:
				await drive(Route.GATE,16.)
				await frame("07_masts")
				await hold_shot(23)
		await wait_steps(194)
		check(session.objective.phase==Objective.Phase.COMPLETE and session.hud.primary.has_focus(),"completed and restart focused")
		check(session.elapsed>=45. and session.elapsed<115. and session.walking<380.,"distance %.1f m duration %.2f s (simulated)"%[session.walking,session.elapsed])
		var t := session.elapsed
		tap("use")
		await wait_steps(30)
		check(session.elapsed==t and not session.objective.arrive(),"completion latched")
		await frame("09_complete")
		await hold_shot(29)
		var previous := session.world.get_instance_id()
		session.hud.primary.pressed.emit()
		await wait_steps(50)
		check(previous!=session.world.get_instance_id() and session.objective.phase==Objective.Phase.SEEK and session.world.stations.module_mount.visible and not session.player.suit.payload.visible and not session.hud.primary.has_focus() and not session.world.stations.home_light.visible and session.walking<.2,"fresh scene after restart")
		await frame("10_restart")
		await hold_shot(25)
	await wait_steps(65)
	print("Q02 DONE")
	if failure:
		quit(1)
	else:
		session.exit_game()
