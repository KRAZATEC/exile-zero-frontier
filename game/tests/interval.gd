extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
const Dinner = preload("res://interval/supper.gd")
var session := Session.new()
var c
var errors := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label," ",c.player.position)
	if not ok: errors += 1
func ticks(n:=12) -> void:
	for i in n: await physics_frame
func snap(label:String) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	var file := ProjectSettings.globalize_path("res://../evidence/interval/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func walk(x:float,z:float) -> void:
	var dest := Route.flat(c.yard.position+Vector3(x,0,z))
	Input.action_press("forward")
	for i in 320:
		var delta := dest-Route.flat(c.player.position)
		if delta.length()<.55: break
		c.rig.yaw = Route.heading(delta)
		await physics_frame
	Input.action_release("forward")
	await ticks(18)
	check(dest.distance_to(Route.flat(c.player.position))<1.,"walk "+str(dest))
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://interval_tests"
	c.open_menu()
	c.store.slot = 1
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.book.fact("done2")
	c.book.d.id = 3
	c.book.d.stage = "field"
	c.book.d.step = 3
	c.build_zone()
	c.stand(c.yard.position+Vector3(-5,.15,-19))
	c.resume()
	await ticks()
	c.interact()
	await ticks()
	check(c.yard.arcade.rail.visible and c.yard.water.position.y==0.,"service light does not drain flood")
	c.stand(c.yard.position+Vector3(-9,.12,-14))
	await ticks()
	await snap("arcade")
	await walk(-9,-25)
	check(c.player.position.y>2.15,"high route")
	await snap("platform")
	var before:int = c.book.d.stock.get("Wire",0)
	c.interact()
	c.interact()
	check(c.store.newest().has("tram.reply") and c.book.d.stock.Wire==before+1,"one wire")
	await walk(-9,-32.8)
	await walk(0,-31)
	c.interact()
	check(c.action()=="cut1","plant door from balcony")
	c.book.d.step = 8
	c.stand(c.yard.position+Vector3(4,.16,-45))
	await ticks()
	c.interact()
	for i in 3:
		await ticks(53)
		check(c.yard.arcade.step==i+1,"pump "+str(i+1))
	c.build_zone()
	check(c.yard.arcade.step==3,"drained after rebuild")
	c.book.d.id = 0
	c.book.d.step = 0
	c.book.d.stage = "hub"
	for i in 4:
		c.book.fact("done"+str(Dinner.IDS[i]))
		c.build_zone()
		c.stand(Vector3(-9,.15,3))
		c.resume()
		await ticks()
		c.interact()
		check(c.ui.page=="Haven   /   Supper","physical table")
		c.ui.buttons[i].pressed.emit()
		await ticks()
		check(c.ui.sheet.get_child(0).crew.size()==i+1,"guest count")
		await snap("meal"+str(i))
		for j in 3:
			c.ui.first.pressed.emit()
			await ticks(3)
			if i==3 and j==0: await snap("close")
		c.ui.buttons[i%2].pressed.emit()
		await ticks()
		check(c.store.newest().has("supper."+str(i)),"saved conversation")
		var entries:int = c.book.d.log.size()
		Dinner.open(c,i,3)
		c.ui.first.pressed.emit()
		check(c.book.d.log.size()==entries,"replay unchanged")
	c.title()
	await ticks()
	print("INTERVAL DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()

