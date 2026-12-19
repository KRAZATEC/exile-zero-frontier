extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var session := Session.new()
var c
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
	var file := ProjectSettings.globalize_path("res://../evidence/tideway/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func go(p:Vector3) -> void:
	Input.action_press("forward")
	for t in 350:
		var delta := Route.flat(c.yard.position+p-c.player.position)
		if delta.length()<.58: break
		c.rig.yaw = Route.heading(delta)
		await physics_frame
	Input.action_release("forward")
	await ticks(15)
	check(c.player.position.distance_to(c.yard.position+p)<1.2,"walk "+str(p))
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://tideway_capture" if movie else "user://tideway_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.book.d.id = 7
	c.book.d.stage = "field"
	c.book.d.step = 2
	c.build_zone()
	c.resume()
	await ticks()
	var q = c.quay
	check(q.level==0 and not q.ready_line(c),"ferry unavailable")
	c.advance("drain")
	await ticks(53)
	check(q.level==1,"intermediate water")
	await ticks(55)
	check(q.level==2 and q.wet(Vector3(-12,0,-15)) and not q.wet(Vector3(-10,0,-15)),"low water and matching hazard")
	c.finish_trip()
	c.book.d.id = 8
	c.book.d.stage = "field"
	c.book.d.step = 1
	c.build_zone()
	c.resume()
	c.advance("ferry")
	q = c.quay
	c.stand(c.yard.position+Vector3(1,.12,-42))
	await ticks()
	c.interact()
	check(c.following and c.action()=="board","Jun follows")
	await go(Vector3(-4,0,-43))
	await go(q.pier(2))
	await ticks(304)
	check(q.last==2 and c.follower.global_position.distance_to(c.player.position)<5.,"Jun reaches dry stair")
	await snap("wharf")
	c.interact()
	check(c.ui.page.begins_with("Water bus") and c.ui.buttons.size()==2,"only causeway until bag delivery")
	if not c.ui.modal.visible:
		quit(1)
		return
	c.ui.first.pressed.emit()
	await ticks(100)
	check(q.riding and c.player.collision_layer==0 and c.follower.global_position.distance_to(c.player.position)<2.,"Jun riding")
	await snap("crossing")
	c.pause()
	var saved:float = q.clock
	await ticks(24)
	check(saved==q.clock,"pause holds crossing")
	c.resume()
	c.command("Q")
	await ticks(60)
	check(q.riding and not c.drone.visible,"controls interlocked")
	await snap("canal")
	await ticks(450)
	check(not q.riding and q.last==0 and c.player.collision_layer==2 and c.book.has("sailing.0"),"arrival checkpoint")
	await go(Vector3(-2.5,0,-3))
	await go(Vector3(-2.3,0,0))
	await ticks(40)
	c.interact()
	check(c.book.has("8.board") and c.car.passengers==1,"Jun boards after ferry")
	c.finish_trip()
	c.book.fact("done17")
	c.roam(4)
	q = c.quay
	c.stand(c.yard.position+q.pier(0)+Vector3.UP*.2)
	await ticks()
	c.interact()
	check(c.ui.buttons.size()==3,"kitchen unlock")
	c.ui.first.pressed.emit()
	await ticks()
	c.input.use_pressed = true
	await ticks()
	check(q.last==1 and not q.riding and c.store.newest().has("sailing.1"),"skip to Kitchen row")
	c.book = c.store.newest()
	c.build_zone()
	q = c.quay
	await ticks()
	check(q.last==1 and c.player.position.distance_to(c.yard.position+q.pier(1))<1.,"restored at kitchen landing")
	c.stand(c.yard.position+Vector3(-13,.09,-26))
	await ticks()
	check(c.player.position.distance_to(c.yard.position+q.pier(1))<1.,"dry stair recovery")
	c.interact()
	c.ui.first.pressed.emit()
	await ticks()
	c.recover()
	check(not q.riding and c.player.collision_layer==2 and c.rig.camera.current,"recovery restores control")
	var polymers:int = c.book.d.stock.get("Polymer",0)
	c.dispatch()
	q.toggle(c)
	c.stand(c.yard.position+Vector3(-5,.14,-8))
	await ticks(24)
	c.flight()
	check(c.drone.visible,"roof mail launch")
	c.scan()
	check(q.next_kite(c)==0,"reject out of range")
	for k in 5:
		c.drone.position = q.mark(c)+Vector3(0,1.2,1.2)
		c.drone.velocity = Vector3.ZERO
		if k==0: await snap("roof")
		c.scan()
		check(q.next_kite(c)==k+1,"read kite "+str(k))
	check(c.drone.returning and c.store.newest().d.stock.Polymer==polymers+2 and not q.tracking,"reward and recall")
	c.abandon()
	for z in [3,5]:
		c.roam(z)
		var r = c.refuge
		var stock:String = "Ore" if z==3 else "Aerogel"
		var before:int = c.book.d.stock.get(stock,0)
		for i in r.spots.size():
			c.stand(r.spots[i]+Vector3.UP*.15)
			c.book.d.o2 = 37.
			c.book.d.heat = 62.
			await ticks(32)
			check(c.player.is_on_floor() and r.active==i and (c.book.d.o2>=46. if z==3 else c.book.d.heat<55.),"shelter "+str(z)+"."+str(i))
			if i==0:
				c.rig.yaw = PI*.5
				await snap("shelter"+str(z))
			c.interact()
			check(c.ui.modal.visible,"station interaction")
			c.resume()
		r.read(c)
		check(r.count(c)==r.spots.size() and c.store.newest().d.stock.get(stock,0)==before+2,"single supply grant")
		c.abandon()
	c.title()
	await ticks()
	print("TIDEWAY DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()

