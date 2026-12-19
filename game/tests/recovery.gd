extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
var count := 0
func _initialize() -> void: go.call_deferred()
func check(ok:bool,line:String) -> void:
	print("PASS " if ok else "FAIL ",line)
	if not ok: count += 1
func ticks(n:int) -> void:
	for i in n: await physics_frame
func reload_profile() -> void:
	c.title()
	await ticks(3)
	c.open_menu()
	c.profile(1)
	var save = c.store.newest()
	c.load_slot(save)
	await ticks(6)
func go() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://recovery_check"
	c.open_menu()
	c.store.slot = 1
	c.start(0)
	session._play()
	c.beacon_done()
	c.wardrobe()
	c.cycle("suit",4)
	c.cycle("kit",3)
	c.cycle("patch",3)
	c.draft["call"] = "Orion"
	c.apply_look()
	await reload_profile()
	check(c.kit()==1 and c.book.d.outfit["call"]=="Orion","field kit retained")
	c.book.fact("done2")
	c.launch(3)
	await ticks(4)
	c.advance("fuse")
	await ticks(5)
	c.car.recover(c.yard.position)
	await ticks(90)
	c.input.use_pressed = true
	await ticks(6)
	c.flight()
	c.drone.battery = 0.
	await ticks(4)
	check(not c.drone.visible and c.action()=="scan" and not c.driving and c.rig.camera.current,"empty drone recalled with wrap")
	c.advance("scan")
	c.advance("drop")
	c.advance("door")
	await reload_profile()
	check(c.action()=="cut1" and c.book.has("3.drop") and c.drone.battery<12.,"drop and drone charge restored")
	c.stand(c.yard.position+Vector3(0,.11,-35.5))
	await ticks(9)
	c.input.use_pressed = true
	await ticks(8)
	c.pause()
	await ticks(7)
	check(c.action()=="cut1" and c.yard.cuts.size()==3 and not c.busy,"pause cancels unfinished cut")
	c.resume()
	# A late obstacle must keep the original collider, cost and yield.
	var obstacle := StaticBody3D.new()
	var solid := CollisionShape3D.new()
	solid.shape = BoxShape3D.new()
	solid.shape.size = Vector3(.2,.45,.2)
	obstacle.add_child(solid)
	obstacle.position = Vector3(-1.,1.,-38.3)
	var power:float = c.book.d.power
	c.input.use_pressed = true
	await ticks(16)
	c.yard.add_child(obstacle)
	await ticks(24)
	check(c.action()=="cut1" and c.yard.cuts.size()==3 and c.book.d.power>=power and c.book.d.stock.get("Rock",0)==0 and not c.busy,"late collider rollback")
	obstacle.queue_free()
	await ticks(3)
	for i in 3:
		c.input.use_pressed = true
		await ticks(45)
		check(c.yard.cuts.size()==2-i,"verified cut %d"%i)
	for i in 10:
		await reload_profile()
		check(c.yard.cuts.is_empty() and c.action()=="sample" and c.book.d.stock.get("Rock",0)==3,"restored passage %d"%i)
	c.advance("sample")
	c.advance("pump")
	c.advance("escort")
	await reload_profile()
	check(c.following and c.follower!=null and c.action()=="board","escort restored")
	c.advance("board")
	await reload_profile()
	check(c.car.passengers==1 and c.book.d.stage=="return" and not c.follower and c.driving,"boarded passenger restored once")
	c.finish_trip()
	c.finish_trip()
	await reload_profile()
	check(c.book.d.stock.Sample==1 and c.book.has("Sela.home") and c.book.done(3),"one reward after duplicate intake")
	c.book.d.id = 12
	c.book.d.stage = "field"
	c.build_zone()
	c.selector()
	c.confirm("Ridge")
	c.advance("walk")
	await ticks(7)
	check(c.book.d.ending=="Ridge" and c.book.done(12),"Ridge applied")
	c.title()
	c.open_menu()
	c.profile(1)
	c.load_slot(c.store.newest("selector"))
	check(c.action()=="selector" and c.book.d.ending=="" and not c.book.done(12),"pre-choice restored")
	c.selector()
	c.confirm("Quay")
	c.advance("walk")
	await ticks(7)
	await reload_profile()
	check(c.book.done(12) and c.book.d.ending=="Quay" and c.book.available(19),"Quay and freight retained")
	c.title()
	await ticks(6)
	print("RECOVERY DONE ",count)
	quit(count)
