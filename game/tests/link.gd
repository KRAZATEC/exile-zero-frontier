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
	var file := ProjectSettings.globalize_path("res://../evidence/link/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://link_capture" if movie else "user://link_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.roam(1)
	await ticks()
	var net = preload("res://link/network.gd")
	check(not net.available(c,2),"locked destination")
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.car.charge = 63.
	c.car.wear = 84.
	c.drone.battery = 54.
	c.dispatch()
	check(c.ui.buttons.any(func(b): return b.text=="District shuttle"),"dispatch access")
	net.menu(c)
	await snap("menu")
	net.preview(c,2)
	var owner:int = c.road.get_instance_id()
	var real = c.store
	c.store = NoSpace.new()
	net.depart(c,2,owner)
	check(c.save_error and c.book.d.roam==1 and c.road.get_instance_id()==owner,"failed save holds departure")
	c.store = real
	for z in [2,3,4,5,1]:
		check(net.available(c,z),"route open")
		net.preview(c,z)
		var before := Vector3(c.car.charge,c.car.wear,c.drone.battery)
		net.depart(c,z,c.road.get_instance_id())
		check(c.yard.zone==z and real.newest().d.roam==z,"checkpoint matches district")
		check(before.is_equal_approx(Vector3(c.car.charge,c.car.wear,c.drone.battery)),"resources persist")
		await ticks()
		check(net.LINES[z] in c.ui.transcript,"caption history")
		check(not net.available(c,z),"same district blocked")
		if z==2: await snap("arrival")
	net.preview(c,2)
	net.depart(c,2,owner)
	check(c.yard.zone==1,"stale departure ignored")
	c.resume()
	c.abandon()
	check(not net.available(c,1),"hub excluded")
	c.title()
	await ticks()
	print("LINK DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
