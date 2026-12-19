extends SceneTree
const Session = preload("res://boot/session.gd")
const Relay = preload("res://dawn/relays.gd")
var session := Session.new()
var c
var failures := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,what:String) -> void:
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",what)
func ticks(n:=5) -> void:
	for frame in n: await physics_frame
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://field_checks"
	c.open_menu()
	c.start(0)
	session._play()
	c.beacon_done()
	for z in range(1,6):
		c.book.fact("stop"+str(z))
		c.survey(z)
		await ticks(10)
		var field = c.road.frontier
		var alloy := int(c.book.d.stock.Alloy)
		for n in 4:
			var anchor:Vector3 = field.point(n)
			var end:Vector3 = Relay.console(c,n)
			var clear := true
			var start:Vector3 = c.car.position
			for step in 91:
				var at:Vector3 = start.lerp(anchor,step/90.)
				at.y = 1.3
				var hit = c.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at,at-Vector3.UP*2.,1))
				if hit.is_empty() or hit.normal.y<.96 or absf(hit.position.y)>.18:
					clear = false
					print("Obstruction ",at," ",hit.get("position"))
					break
			check(clear,"route %d %d"%[z,n])
			if n==0 and z==2:
				Input.action_press("forward")
				for frame in 2800:
					await physics_frame
					if c.car.position.distance_to(anchor)<6.: break
				Input.action_release("forward")
				c.touch_brake = 4.
				await ticks(150)
				check(c.car.position.distance_to(anchor)<9. and absf(c.car.speed())<.6,"physical Echo crossing")
			c.stand(end+Vector3(-1.95 if n<2 else 1.95,.18,0))
			await ticks(10)
			check(c.player.is_on_floor(),"solid pad")
			if n==1:
				c.scan()
				check(c.book.has("sweep."+str(z)),"local pulse")
			var revision:int = c.book.d.revision
			c.interact()
			if n==3:
				Relay.mismatch(c)
				c.ui.first.pressed.emit()
				c.ui.buttons[[6,7,9,11,13].find(Relay.INTERVALS[z])].pressed.emit()
			elif n!=1: c.ui.first.pressed.emit()
			Relay.commit(c,z,n,revision)
			check(Relay.count(c.book,z)==n+1 and c.book.d.stock.Alloy==alloy+n+1,"atomic relay %d %d"%[z,n])
			if n<3: c.ui.first.pressed.emit()
			await ticks(5)
		var saved = c.store.newest()
		check(saved!=null and Relay.count(saved,z)==4 and Relay.live(saved),"save circuit")
		check(field.cells.size()<=25 and field.retired>0,"bounded scenery")
		c.abandon()
		await ticks()
	c.title()
	await ticks()
	print("FRONTIER DONE ",failures)
	quit(failures)
