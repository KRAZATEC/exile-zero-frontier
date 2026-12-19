extends SceneTree

# Separate, staged camera study. This is not a continuous playthrough.
const Session = preload("res://boot/session.gd")
const Batch = preload("res://world/batch.gd")
var game := Session.new()
var cam := Camera3D.new()
var tracking := false
var offset := Vector3.ZERO
var look := Vector3.ZERO
var failed := false

func _initialize() -> void:
	start.call_deferred()

func follow() -> void:
	if tracking:
		var at := game.player.global_position
		cam.global_position = at+offset
		cam.look_at(at+look)

func align(from: Vector3, aim := Vector3(0,.94,0)) -> void:
	tracking = true
	offset = from
	look = aim
	cam.current = true
	game.hud.hide()
	follow()

func tick(n: int) -> void:
	for i in n:
		await physics_frame

func shot(label: String) -> void:
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path("res://../evidence/ascent/"+label+".png")
		if root.get_texture().get_image().save_png(path)!=OK:
			failed = true

func verify(ok: bool, label: String) -> void:
	print("PASS  " if ok else "FAIL  ",label)
	if not ok:
		failed = true

func start() -> void:
	game.preferences.path = ""
	game.input.manage_pointer = false
	root.add_child(game)
	root.add_child(cam)
	cam.fov = 47.
	process_frame.connect(follow)
	await tick(5)
	game.front.rows[3].pressed.emit()
	game.front.rows[5].pressed.emit()
	await tick(24)
	await shot("controls")
	game.front.back()
	game.front.back()
	game.preferences.intro = false
	game.begin()
	var actor := game.player
	var lane := Basis(Vector3.UP,game.rig.yaw)
	align(lane.x*3.36+Vector3.UP*1.19)
	await tick(16)
	Input.action_press("forward")
	await tick(41)
	await shot("profile")
	await tick(19)
	Input.action_release("forward")
	Input.action_press("back")
	await tick(39)
	Input.action_release("back")
	await tick(27)
	align(-lane.z*3.3+Vector3.UP*1.17)
	Input.action_press("forward")
	await tick(57)
	await shot("front")
	Input.action_release("forward")
	await tick(22)
	# A rising 20-degree solid and a lateral deck exercise the same motor.
	var ramp := Batch.new(game.world,"ReviewRamp")
	ramp.box(Vector3(41,3,-51),Vector3(4,.3,13),Color("485865"),Basis(Vector3.RIGHT,deg_to_rad(20)),true)
	ramp.finish()
	actor.reset_at(Vector3(41,2.14,-48),0.)
	game.rig.yaw = 0.
	align(Vector3(3.65,1.39,.26))
	await tick(26)
	Input.action_press("forward")
	await tick(55)
	await shot("slope")
	Input.action_release("forward")
	await tick(27)
	verify(actor.position.y>3. and actor.is_on_floor(),"20 degree ramp")
	var deck := AnimatableBody3D.new()
	game.world.add_child(deck)
	deck.position = Vector3(41,3,-65)
	var slab := Batch.new(deck,"MovingDeck")
	slab.box(Vector3(0,-.14,0),Vector3(3.6,.28,4.),Color("263345"))
	slab.box(Vector3(0,-.086,0),Vector3(3.61,.085,4.01),Color("f16921"))
	slab.ring(Vector3.UP*.012,.74,.78,Color("ffbf64"))
	slab.finish()
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(3.6,.28,4.)
	box.position.y = -.14
	deck.add_child(box)
	actor.reset_at(deck.position+Vector3.UP*.05,PI)
	game.rig.yaw = PI
	align(Vector3(1.12,1.46,4.63))
	await tick(24)
	var p := actor.position
	for i in 100:
		deck.position.x = 41.+1.68*smoothstep(0.,1.,i*.01)
		await tick(1)
	verify(actor.position.distance_to(p)>1.5,"moving support")
	await shot("deck")
	await tick(16)
	var station := game.world.stations
	var grip := station.handles[0]
	var aim := grip.basis.get_euler().y
	actor.reset_at(station.target+grip.basis.z*.96-grip.basis.x*.19-Vector3.UP*1.165,aim)
	game.rig.yaw = aim
	align(grip.basis.x*2.92+Vector3.UP*1.44,Vector3.UP*1.03-grip.basis.z*.33)
	await tick(32)
	game.input.use_pressed = true
	await tick(14)
	await shot("reach")
	game.rig.yaw += PI
	await tick(23)
	verify(game.use.canceled and station.module_mount.visible,"interrupted pickup")
	await shot("cancel")
	game.rig.yaw = aim
	await tick(20)
	game.input.use_pressed = true
	await tick(23)
	await shot("grip")
	await tick(29)
	verify(actor.suit.payload.visible and game.use.contact_error<.02,"pickup contact %.5f m"%game.use.contact_error)
	print("POSE DONE")
	tracking = false
	if failed:
		quit(1)
	else:
		game.exit_game()
