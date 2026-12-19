extends SceneTree

const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var game := Session.new()
var capture := false
var failed := false
var bridge: Node3D
var maximum := 0.
var samples := 0
var soles := 0
var foot_max := 0.
var hand_ids := {}

func _initialize() -> void:
	capture = DisplayServer.get_name()!="headless"
	Engine.max_physics_steps_per_frame = 64
	if not capture:
		Engine.time_scale = 6.
		Engine.physics_ticks_per_second = 360
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS  " if ok else "FAIL  ",label," ",game.player.position)
	if not ok:
		failed = true
		quit(1)

func tick(count: int) -> void:
	for n in count:
		await physics_frame
		if game.traverse.active:
			sample()

func sample() -> void:
	var rig := game.player.suit
	var tag := game.traverse.tag
	for i in 2:
		if rig.gripping[i]:
			var goal := rig.grip_goals[i]
			var d := rig.hands[i].global_position.distance_to(goal)
			if d>maximum+.002:
				print("grip error ",d," at ",game.traverse.progress," rung ",rig.rung_ids[i])
			maximum = maxf(maximum,d)
			samples += 1
			hand_ids[rig.rung_ids[i]] = true
		if game.traverse.ladder and rig.rung_foot[i]>=1:
			var sole := tag.to_local(rig.boots[i].to_global(Vector3(0,-.1275,-.13)))
			var d := sole.distance_to(Vector3((i*2.-1)*.155,.30*rig.rung_foot[i]+.033,.18))
			foot_max = maxf(foot_max,d)
			soles += 1

func shot(label: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path("res://../evidence/ascent/"+label+".png")
		check(root.get_texture().get_image().save_png(path)==OK,"capture "+label)

func drive(target: Vector3,stop: float,fast := true) -> void:
	if capture and fast:
		Engine.time_scale = 3.
		Engine.physics_ticks_per_second = 180
	if fast:
		Input.action_press("sprint")
	for j in 1150:
		var to := target-game.player.position
		to.y = 0.
		if to.length()<4.:
			Input.action_release("sprint")
		if to.length()<stop or game.mode!=Session.Mode.PLAY:
			break
		var diff := angle_difference(game.rig.yaw,atan2(-to.x,-to.z))
		game.input.look.x = -clampf(diff,-.061,.061)
		if absf(diff)<.12:
			Input.action_press("forward")
		else:
			Input.action_release("forward")
		await tick(1)
	Input.action_release("sprint")
	Input.action_release("forward")
	if capture:
		Engine.time_scale = 1.
		Engine.physics_ticks_per_second = 60
	await tick(17)
	var distance := Route.flat(target).distance_to(Route.flat(game.player.position))
	check(distance<stop+.09 or game.mode==Session.Mode.ARRIVED,"arrival %.2f m"%distance)

func crossing(name: String,axis: String,frame: String) -> void:
	check(game.hud.action==name,"prompt "+name)
	await tick(12)
	game.input.use_pressed = true
	await tick(2)
	check(game.traverse.active,"start "+name)
	if not axis.is_empty():
		await tick(53)
		Input.action_press(axis)
	await tick(20 if axis.is_empty() else 97)
	if not axis.is_empty():
		check(game.rig.extension>1.4 and game.player.suit.visible,"climbing camera clears the wall")
	await shot(frame)
	await tick(51 if axis.is_empty() else 167)
	if not axis.is_empty():
		Input.action_release(axis)
	await tick(10)
	check(not game.traverse.active and not game.traverse.interrupted and game.player.is_on_floor(),"land "+name)
	print(name," grip samples ",samples," max error ",maximum," m   sole samples ",soles," max error ",foot_max," m   grips ",hand_ids.keys())
	check(samples>6 and maximum<.02 and (axis.is_empty() or (soles>35 and foot_max<.03 and hand_ids.size()>=12)),"measured contacts")
	maximum = 0.
	samples = 0
	soles = 0
	foot_max = 0.
	hand_ids.clear()

func run() -> void:
	game.preferences.path = ""
	game.input.manage_pointer = false
	root.add_child(game)
	game.preferences.intro = false
	game.begin()
	bridge = game.world.stations.gate.catwalk
	await tick(16)
	await drive(Route.point(Route.POINTS[1]),.9)
	await shot("fork")
	await drive(bridge.to_global(Vector3(0,0,8.05)),1.53)
	await shot("access")
	await crossing("Vault","","vault")
	await drive(bridge.to_global(Vector3(0,0,1.8)),1.42,false)
	await shot("base")
	await crossing("Climb ladder","forward","climb")
	await shot("skywalk")
	await drive(bridge.to_global(Vector3(0,4.8,-1.8)),1.22,false)
	await crossing("Descend","back","down")
	await drive(Route.point(Route.POINTS[3]),.8)
	await drive(Route.point(Route.POINTS[4]),1.78)
	game.input.use_pressed = true
	await tick(71)
	check(game.player.suit.payload.visible,"module secured")
	for i in [3,2,1,0]:
		await drive(Route.point(Route.HOMEWARD[i]),6. if i==0 else .87)
	await tick(193)
	check(game.mode==Session.Mode.RESULTS and game.walking<310.,"expedition via catwalk %.1f m in %.2f s"%[game.walking,game.elapsed])
	await shot("delivered")
	await tick(65)
	print("CROSSING DONE")
	game.exit_game()
