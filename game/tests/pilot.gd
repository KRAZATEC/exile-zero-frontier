extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
var fails := 0
func _initialize() -> void:
	run.call_deferred()
func wait_ticks(n:int) -> void:
	for i in n: await physics_frame
func expect(ok:bool,line:String) -> void:
	if not ok:
		fails += 1
		print("FAIL ",line," ",c.book.d.stage," ",c.action(),"  ",c.player.position if c.player else Vector3.ZERO)
	else: print("PASS ",line)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://pilot"
	await wait_ticks(3)
	session.front._pressed(5)
	expect(c.ui.visible and not session.front.visible,"campaign title")
	c.start(1)
	session._play()
	c.beacon_done()
	await wait_ticks(3)
	expect(c.road!=null and c.ui.modal.visible,"beacon handoff")
	for id in [2,3,4,7,8,5,6,9,10,11,12,13,14,15,16,17,18,19]:
		c.launch(id)
		await wait_ticks(5)
		expect(c.book.d.id==id,"launch %d"%id)
		if c.book.d.id!=id: break
		for step in c.Book.PLAN[id]:
			if c.book.d.stage=="drive":
				if id==2 or id==3:
					await approach()
				else:
					c.car.recover(c.yard.position)
					await wait_ticks(10)
				expect(c.book.d.stage=="field","canopy")
				await wait_ticks(16)
				c.input.use_pressed = true
				await wait_ticks(3)
				expect(not c.driving,"seat release")
			var key:String = step[0]
			expect(c.action()==key,"focus "+key)
			if c.action()!=key: break
			if key=="scan" and id==3:
				c.stand(c.yard.position+Vector3(0,.08,-12))
				await wait_ticks(12)
				c.flight()
				expect(c.drone.visible,"launch drone")
				c.drone.position = c.target()+Vector3.UP*1.3
				c.scan()
				await wait_ticks(56)
			elif key=="drop" and id==3:
				c.input.use_pressed = true
				await wait_ticks(140)
				expect(not c.drone.visible,"drone dock")
			else:
				var p:Vector3 = c.target()+Vector3(0,.1,1.35)
				if key in ["scan","drop"]: p = c.yard.position+Vector3(-3,.12,-7.5)
				if key in ["board","capacitor","fuse"]: p = c.car.position+Vector3(2,-.68,0)
				if key=="board": c.follower.position = Vector3(2,0,-3)
				c.stand(p)
				await wait_ticks(10)
				c.input.use_pressed = true
				await wait_ticks(3)
				if key.begins_with("cut"): await wait_ticks(36)
				if key=="climb": await wait_ticks(145)
				if key=="align": c.tune(11)
				if key=="selector":
					c.preview("Ridge")
					c.confirm("Ridge")
				await wait_ticks(4)
			if id==11 and key in ["iron","echo"]:
				expect(c.reused_roads>=c.book.d.step,"next road streamed "+key)
				expect(c.radio.LINES["11."+key] in c.ui.transcript,"clock caption retained "+key)
			expect(c.action()!=key,"committed "+key)
		if c.book.d.stage=="return":
			c.finish_trip()
			await wait_ticks(4)
		expect(c.book.done(id),"intake %d"%id)
		var name = {4:"Survey head",6:"Clock relay",8:"Winter liner"}.get(id)
		if name:
			c.fabricate(name,c.book.d.revision)
			expect(name in c.book.d.modules,name)
		if fails>0: break
	c.title()
	await wait_ticks(4)
	expect(session.front.visible,"title restored")
	print("PILOT DONE ",fails)
	quit(fails)
func approach() -> void:
	Input.action_press("forward")
	for i in 4900:
		await physics_frame
		if c.car.position.z<=c.yard.position.z+4.: break
	Input.action_release("forward")
	Input.action_press("jump")
	await wait_ticks(240)
	Input.action_release("jump")
	print("road ",c.yard.zone,"   ",c.car.position,"  /  ",c.yard.position)
