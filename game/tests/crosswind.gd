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
	var file := ProjectSettings.globalize_path("res://../evidence/crosswind/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://crosswind_capture" if movie else "user://crosswind_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	var terrain = c.Terrain
	var transit = c.transit
	for z in 6:
		var resource = ResourceLoader.load(terrain.path(z))
		check(terrain.valid(resource,z,8061) and not terrain.valid(resource,z,8062),"verified bake "+str(z))
		if not movie:
			var road = c.Road.new()
			road.configure_terrain(z,8061)
			check(terrain.digest(road.frontier.bake()[0])==resource.get_meta("digest"),"matches generated geometry "+str(z))
			road.free()
	for id in range(2,11): c.book.fact("done"+str(id))
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.book.d.modules.append("Battery")
	c.brief(20)
	await ticks(6)
	c.ui.first.pressed.emit()
	await ticks(14)
	var field = c.road.frontier
	var car = c.car
	var saved_id:int = car.get_instance_id()
	var road_id:int = c.road.get_instance_id()
	var before:Dictionary = c.book.d.stock.duplicate()
	var capacity:float = car.payload
	check(field.source=="baked","prebaked Echo")
	c.fast_travel()
	c.ui.first.pressed.emit()
	await ticks(6)
	check(c.book.d.stage=="drive" and not c.ui.modal.visible,"cancel preserves origin")
	var barrier := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2,2,2)
	barrier.add_child(shape)
	c.yard.add_child(barrier)
	barrier.position = Vector3.UP
	await ticks(4)
	var rev:int = c.book.d.revision
	c.fast_travel()
	await ticks(16)
	check(c.ui.page=="Transit held" and c.book.d.stage=="drive" and c.book.d.revision==rev and c.car.position.distance_to(Vector3.ZERO)<3.,"blocked pad")
	await snap("held")
	barrier.queue_free()
	c.resume()
	await ticks(4)
	var pad:Vector3 = c.road.pads.points[0]
	c.road.pads.navigate(c,0)
	check(c.target()==pad and c.goal().contains("01"),"charging waypoint")
	car.recover(pad)
	car.charge = 6.
	c.touch_brake = 5.
	await ticks(95)
	check(c.road.pads.docked==0 and car.charge>139. and c.book.has("pullout.2.0"),"physical dock and extended pack")
	check(c.road.pads.selected==-1,"waypoint clears on connection")
	check(c.store.newest().d.charge>139.,"save charged pack")
	var logs:int = c.book.d.log.size()
	await snap("charge")
	c.road.pads.guide(c)
	await snap("network")
	c.resume()
	car.recover(pad+Vector3(0,0,6))
	await ticks(10)
	c.recover()
	check(c.safe==pad and c.car.payload==capacity,"nearest verified recovery")
	await ticks(100)
	check(c.book.d.log.size()==logs,"recording once")
	if not movie:
		for point in c.road.pads.points: check(transit.clear_pad(c,point),"Echo clearance "+str(point))
		stream_checks(field)
	c.fast_travel()
	await ticks(18)
	check(c.car.get_instance_id()==saved_id and c.road.get_instance_id()==road_id,"same district and rover")
	check(c.book.d.stage=="field" and not c.driving and c.player.is_on_floor() and c.book.d.stock==before,"transfer complete")
	check(c.store.newest().d.stage=="field","arrival saved")
	c.abandon()
	if not movie:
		check(c.shuttle_available(21) and not c.shuttle_available(19),"shuttle availability")
		c.shuttle(21)
		await ticks(22)
		check(c.book.d.id==21 and c.book.d.stage=="field" and c.player.is_on_floor(),"one selection shuttle")
		c.abandon()
		for z in [1,3,4,5]:
			c.roam(z)
			await ticks(7)
			for p in c.road.pads.points:
				check(transit.clear_pad(c,p),"bay clearance "+str(z)+" "+str(p))
			c.abandon()
			await ticks(2)
	c.title()
	await ticks()
	print("CROSSWIND DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
func stream_checks(f) -> void:
	var here := Vector3(1,1,-285)
	var anchor := Vector3(210,1,-310)
	var speed := Vector3(0,0,-29)
	for i in 62: f.update(here,.016,speed,[anchor],.6)
	check(f.cells.size()==25 and f.pending.is_empty(),"desktop ring")
	check(f.corridor.size()>=3 and f.reserve.has(f.corridor.back()),"braking corridor")
	var origin = f.cells[f.cell(here)]
	var token:int = origin.get_instance_id()
	for n in 3: f.update(here+Vector3(201,0,0),.1,Vector3.ZERO,[anchor])
	check(f.reserve.has(f.cell(here)),"warm retention")
	f.update(here,.1)
	check(f.cells[f.cell(here)].get_instance_id()==token and f.reused>0,"reuse on reversal")
	for n in 54: f.update(Vector3(-240,0,-310),.1,Vector3.ZERO,[anchor])
	check(not f.reserve.has(f.cell(here)) and f.reserve.has(f.cell(anchor)),"release with pin")
	check(f.released>0 and f.events.size()<=128,"bounded event log")
	var cover := 0
	for node in f.cells.values():
		if node.has_node("GroundCover"): cover += 1
	check(cover>0,"terrain aligned instances")
	f.radius = 1
	for n in 30: f.update(here,.2)
	check(f.cells.size()<=9,"mobile ring")
	f.radius = 2

