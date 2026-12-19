extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var session := Session.new()
var c
class NoSpace extends "res://campaign/storage.gd":
	func write(_book,_tag:="auto") -> bool: return false
var errors := 0
var movie := false
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label," ",c.player.position)
	if not ok: errors += 1
func ticks(n:=12) -> void:
	for i in n: await physics_frame
func snap(label:String) -> void:
	if not movie: return
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var file := ProjectSettings.globalize_path("res://../evidence/threshold/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://threshold_capture" if movie else "user://threshold_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.roam(1)
	check(not c.lift,"unregistered stop has no lift")
	c.abandon()
	for z in range(1,6): c.book.fact("stop"+str(z))
	var crossings := 0
	for z in [1,2,3,4,5]:
		c.roam(z)
		await ticks(15)
		var car = c.car
		var road = c.road
		var lift = c.lift
		lift.toggle(c)
		check(c.target()==lift.anchor(c),"surface guidance "+str(z))
		c.stand(lift.anchor(c)+Vector3(2.2,.12,0))
		await ticks(13)
		c.interact()
		check(not c.book.has("archive"+str(z)),"waypoint cannot grant an archive")
		c.stand(lift.anchor(c)+Vector3.UP*.12)
		await ticks(14)
		if z==1:
			if movie: await snap("platform")
			await failures(lift)
		var parked:Vector3 = car.position
		for index in (2 if movie else 5):
			var mine:bool = z==3 and index%2==1
			c.interact()
			if z==3:
				check(c.ui.modal.visible,"Deepcore destination choice")
				lift.begin(c,mine)
			if movie and z==1 and index==0:
				await ticks(15)
				await snap("shutter")
			await settle(lift)
			if not c.vault:
				print("FAIL entry ",z," ",lift.journal.slice(-6))
				quit(1)
				return
			var saved = c.store.newest()
			check(c.vault.visible and not c.yard.visible and c.car==car and c.road==road and lift.near(c) and saved.d.get("mine" if mine else "interior",false),"destination "+str(z))
			if movie and index==0: await snap("deck"+str(z))
			if movie and mine: await snap("mine")
			if z==1 and index==0:
				var real = c.store
				c.store = NoSpace.new()
				c.interact()
				await settle(lift)
				check(c.vault!=null and c.ui.modal.visible and c.book.d.has("interior"),"failed return retains interior")
				c.store = real
				c.resume()
			c.interact()
			await settle(lift)
			if c.vault:
				print("FAIL return ",z," ",lift.journal.slice(-6))
				quit(1)
				return
			saved = c.store.newest()
			check(c.car==car and car.position.distance_to(parked)<.18 and c.yard.visible and c.player.is_on_floor() and not saved.d.has("mine") and not saved.d.has("interior"),"return "+str(z))
			crossings += 2
		print("TRACE ",lift.journal.slice(-6))
		if z==4: check(c.quay!=null,"ferry resumed")
		if z==5: check(c.refuge!=null,"shelters resumed")
		c.abandon()
	print("TRANSFERS ",crossings)
	c.roam(3)
	await ticks(12)
	await process_frame
	c.car.recover(c.yard.position+Vector3(-3,0,1.5),.51)
	c.stand(c.lift.anchor(c)+Vector3.UP*.12)
	await ticks(36)
	var previous:Vector3 = c.car.position
	c.lift.begin(c,true)
	await settle(c.lift)
	check(c.vault!=null and c.book.d.has("lift_park"),"park pose stored")
	var invalid:Dictionary = c.book.d.duplicate(true)
	invalid.lift_park = ["bad",0,0,0]
	check(not c.Book.new().read_data(invalid),"invalid pose rejected")
	c.book = c.store.newest()
	c.build_zone()
	c.resume()
	await ticks(18)
	check(c.car.position.distance_to(previous)<.12,"offset rover survives reload")
	c.stand(c.lift.anchor(c)+Vector3.UP*.12)
	await ticks(16)
	c.interact()
	await settle(c.lift)
	check(not c.vault and c.yard.visible and c.refuge!=null,"return after interior reload")
	c.title()
	await ticks()
	print("THRESHOLD DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()

func settle(lift) -> void:
	for i in 100:
		if not lift.waiting: break
		await physics_frame
	await ticks(13)
func failures(lift) -> void:
	c.interact()
	for i in 30:
		if lift.state=="loaded": break
		await physics_frame
	check(lift.state=="loaded","interrupt before scene attachment")
	c.pause()
	check(not lift.waiting and not c.vault and c.yard.visible,"pause cancels transfer")
	c.resume()
	await ticks(3)
	c.interact()
	lift.started -= 9000
	await ticks(3)
	check(not lift.waiting and c.ui.modal.visible and not c.vault,"timeout offers retry")
	c.resume()
	var obstacle := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	obstacle.add_child(shape)
	c.yard.add_child(obstacle)
	obstacle.position = lift.DECK+Vector3.UP*45.
	c.interact()
	await settle(lift)
	check(not c.vault and c.ui.modal.visible and not c.book.d.has("interior"),"blocked arrival keeps source")
	if movie: await snap("blocked")
	obstacle.queue_free()
	c.resume()
	await ticks(3)
	var real = c.store
	c.store = NoSpace.new()
	c.interact()
	await settle(lift)
	check(c.save_error and not c.vault and c.yard.visible and not c.book.d.has("interior"),"failed checkpoint retains district")
	c.store = real
	c.resume()
	await ticks(3)

