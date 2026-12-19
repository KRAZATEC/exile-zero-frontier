extends SceneTree
const Session = preload("res://boot/session.gd")
const Vault = preload("res://resonance/vault.gd")
const Route = preload("res://world/route.gd")
const SOLUTIONS := [[],
	[[0,2],[1,3],[0,2,3]],
	[[0,1,0],[1,0,0,1],[1,0,1,1,0]],
	[[0,3],[0,2],[0,1,2]],
	[[0],[0,3,4],[0,3,4,3,0,3,4]],
	[[0,0,0,2],[1,2],[1,1,2]]]
var session := Session.new()
var c
var bad := false
func _initialize() -> void: run.call_deferred()
func expect(ok:bool,what:String) -> void:
	if bad: return
	print("PASS " if ok else "FAIL ",what," ",session.player.position)
	if not ok:
		bad = true
		quit(1)
func ticks(n:int) -> void:
	for i in n: await physics_frame
func walk(x:float,z:float) -> void:
	var point := Route.flat(c.vault.global_position+Vector3(x*c.vault.mirror,0,z))
	Input.action_press("forward")
	for i in 480:
		var delta := point-Route.flat(session.player.position)
		if delta.length()<.68: break
		session.rig.yaw = Route.heading(delta)
		await physics_frame
	Input.action_release("forward")
	await ticks(18)
	expect(point.distance_to(Route.flat(session.player.position))<1.1,"walk to "+str(Vector2(x,z)))
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://resonance_checks"
	c.open_menu()
	c.store.slot = 1
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	Vault.enter(c,2)
	expect(c.vault==null,"unregistered station stays locked")
	var suit = c.player.suit
	var skins := 0
	for part in suit.parts:
		if part.mesh is ArrayMesh:
			for k in part.mesh.get_surface_count():
				if part.get_surface_override_material(k)==suit.materials[suit.SHELL]: skins += 1
	expect(skins>=8,"shared ceramic paint on imported armour")
	c.resume()
	c.drive()
	await ticks(60)
	c.car.linear_velocity = Vector3.FORWARD*3.
	c.flight()
	expect(not c.drone.visible and c.driving,"moving launch blocked")
	c.car.linear_velocity = Vector3.ZERO
	await ticks(12)
	c.flight()
	expect(c.drone.visible and c.rover_link and not c.driving and c.car.parking,"parked launch")
	c.flight()
	await ticks(20)
	expect(not c.drone.visible and c.driving and c.mode=="drive" and not c.rover_link,"recall returns seat")
	c.flight()
	c.recover()
	expect(not c.drone.visible and c.driving and not c.rover_link,"recover clears aerial ownership")
	c.dispatch()
	for z in range(1,6):
		c.book.fact("stop"+str(z))
		var part:String = c.Book.DROP[z]
		var initial:int = c.book.d.stock.get(part,0)
		Vault.list(c)
		c.ui.buttons[z-1].pressed.emit()
		await ticks(20)
		expect(c.vault!=null and c.vault.stage==0 and c.player.is_on_floor(),"registered "+str(z))
		c.flight()
		expect(not c.drone.visible,"drone interlock")
		for i in 3:
			if z<=2:
				match i:
					0: await walk(-3.8,13.45)
					1:
						await walk(-8,13.6)
						await walk(-8,-11.)
						await walk(-.3,-10.65)
					2:
						await walk(8,-10.6)
						await walk(8,10.8)
						await walk(3,10.65)
			else:
				c.stand(c.target()+Vector3(0,.15,1.5))
				await ticks(16)
			session.input.use_pressed = true
			await ticks(3)
			expect(c.ui.modal.visible,"opened "+str(z)+" deck "+str(i))
			if bad: return
			if z==2 and i==0:
				c.ui.buttons[1].pressed.emit()
				expect(c.vault.sequence=="" and c.vault.stage==0,"reject broken rhythm")
			for b in SOLUTIONS[z][i]:
				c.ui.buttons[b].pressed.emit()
			var recovered = c.store.newest()
			expect(c.vault.stage==i+1 and recovered and Vault.count(recovered,z)==i+1 and not c.save_error,"checkpoint after puzzle")
			if bad: return
			if z==3 and i==1:
				c.title()
				await ticks(5)
				c.open_menu()
				c.store.slot = 1
				c.load_slot(recovered)
				await ticks(18)
				expect(c.vault.stage==2 and c.player.is_on_floor() and c.player.position.y>51.,"reload upper deck")
			else: c.resume()
		c.recover()
		await ticks(16)
		c.dispatch()
		c.ui.buttons[1].pressed.emit()
		expect(c.vault==null and c.book.d.stage=="hub" and c.book.d.stock.get(part,0)==initial+1,"home and salvage")
		Vault.enter(c,z)
		await ticks(12)
		c.interact()
		expect(c.vault.stage==3 and c.book.d.stock.get(part,0)==initial+1,"completed gallery cannot duplicate salvage")
		c.abandon()
	expect(Vault.complete(c.book)==5 and c.book.d.log.count(Vault.FINAL)==1,"five stations and dedication")
	c.title()
	await ticks(9)
	print("RESONANCE DONE 0")
	quit()

