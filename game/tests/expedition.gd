extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var game := Session.new()
var c
var stop := false
func _initialize() -> void: run.call_deferred()
func wait_ticks(n:int) -> void:
	for i in n: await physics_frame
func verify(ok:bool,label:String) -> void:
	if stop: return
	if not ok:
		print("FAIL ",label," at ",game.player.position," ",c.book.d.stage," ",c.action())
		stop = true
		quit(1)
	else: print("PASS ",label)
func go(point:Vector2,until:=.72) -> void:
	var origin := Vector2.ZERO
	if c.road: origin = Route.flat(c.yard.position)
	point += origin
	Input.action_press("forward")
	if not c.road: Input.action_press("sprint")
	var limit := int((point.distance_to(Route.flat(game.player.position))/4.+4.)*60.)
	for i in limit:
		var delta := point-Route.flat(game.player.position)
		if delta.length()<3.: Input.action_release("sprint")
		if delta.length()<=until: break
		game.rig.yaw = Route.heading(delta)
		await physics_frame
	Input.action_release("sprint")
	Input.action_release("forward")
	await wait_ticks(16)
	verify(point.distance_to(Route.flat(game.player.position))<until+.65,"walk "+str(point-origin))
func use(label:String) -> void:
	var key:String = c.action()
	game.input.use_pressed = true
	await wait_ticks(42)
	verify(key!=c.action() or c.book.d.stage in ["hub","drive","return"] or label=="light",label)
func run() -> void:
	game.input.manage_pointer = false
	root.add_child(game)
	c = game.campaign
	c.store.folder = "user://no_fixture"
	game.preferences.intro = false
	await wait_ticks(8)
	game.front._pressed(5)
	c.start(1)
	for i in range(1,5): await go(Route.POINTS[i],1.74 if i==4 else .9)
	await wait_ticks(42)
	game.input.use_pressed = true
	await wait_ticks(60)
	verify(c.book.has("beacon.picked"),"acquired module on foot")
	game.input.use_pressed = true
	await wait_ticks(205)
	verify(c.book.done(1),"shuttle restored power")
	for id in [2,3]:
		c.launch(id)
		await wait_ticks(30)
		await use("cargo secured")
		await drive(false)
		game.input.use_pressed = true
		await wait_ticks(20)
		verify(not c.driving,"safe exit")
		if id==2:
			await go(Vector2(0,15))
			await use("capacitor")
			await go(Vector2(6,16))
			await go(Vector2(7,26))
			await use("east tower")
			await go(Vector2(5,12))
			await go(Vector2(2.2,10))
		else:
			await go(Vector2(-2.1,5))
			await go(Vector2(-3,8))
			await use("wire scan")
			await use("wire drop")
			await go(Vector2(-6,8),.4)
			await go(Vector2(-7.55,11),.4)
			await go(Vector2(-7.55,18.5),.45)
			await go(Vector2(-5,19))
			await use("light")
			await go(Vector2(-1.8,29))
			await go(Vector2(0,31))
			await use("door")
			await go(Vector2(0,36))
			for j in 3: await use("seam "+str(j))
			await go(Vector2(0,41))
			await use("sample")
			await go(Vector2(4.5,42))
			await go(Vector2(5,45))
			await use("pump")
			await go(Vector2(2,46))
			await go(Vector2(2.5,50))
			await use("escort")
			for point in [Vector2(2.5,43),Vector2(0,40),Vector2(0,35),Vector2(2.5,29),Vector2(2.65,18),Vector2(2.65,10)]:
				await go(point)
		await go(Vector2(2.25,2.5))
		await go(Vector2(2.25,c.yard.position.z-c.car.position.z),.4)
		await wait_ticks(90)
		if id==3:
			print("Passenger ",c.follower.position,"   stuck ",c.stuck)
			await use("board")
			verify(c.book.has("3.board"),"passenger seat")
		await use("rover seat")
		verify(c.driving,"driver seated")
		c.command("Reset")
		await wait_ticks(30)
		await drive(true)
		verify(c.book.done(id),"physical intake "+str(id))
	c.title()
	await wait_ticks(6)
	print("EXPEDITION DONE 0")
	quit()
func drive(returning:bool) -> void:
	Input.action_press("forward")
	for i in 5200:
		await physics_frame
		if c.book.d.stage==("hub" if returning else "field"): break
	Input.action_release("forward")
	await wait_ticks(40)
	print("Vehicle ",c.car.position)
	verify(c.book.d.stage==("hub" if returning else "field"),"road complete")
