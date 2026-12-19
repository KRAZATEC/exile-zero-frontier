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
	var file := ProjectSettings.globalize_path("res://../evidence/strata/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://strata_capture" if movie else "user://strata_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.Gallery.enter(c)
	check(c.vault==null,"locked until registration")
	c.book.fact("stop3")
	c.Gallery.enter(c)
	await ticks(24)
	var g = c.vault
	check(g!=null and g.blocks.size()==6,"six editable block sections")
	g.desk(c)
	g.confirm_detail(c)
	await snap("switch")
	c.resume()
	var store = c.store
	c.store = NoSpace.new()
	g.switch_detail(c,true)
	check(c.save_error and not g.seam.compact_geometry,"failed switch retains geometry")
	c.store = store
	g.switch_detail(c,true)
	await ticks(15)
	g = c.vault
	check(g.seam.compact_geometry and g.blocks.size()==6,"portable blocks")
	await snap("portable")
	c.interact()
	await snap("survey")
	c.resume()
	var broken = c.Book.new()
	broken.d.difficulty = -1
	var before:Dictionary = broken.d.duplicate(true)
	check(not c.store.write(broken,"rejected") and broken.d==before,"failed validation does not advance metadata")
	var offer = g.preview(1)
	var power:float = c.book.d.power
	g.timeout_ms = -1
	g.start(c,1,0,offer.point)
	await settle()
	check(g.seam.revision==0 and c.book.d.power==power and not g.preview(1).is_empty(),"expired work keeps original surface")
	g.timeout_ms = 4000
	var obstacle := StaticBody3D.new()
	var proxy := CollisionShape3D.new()
	proxy.shape = BoxShape3D.new()
	obstacle.add_child(proxy)
	g.add_child(obstacle)
	obstacle.position = Vector3(8,1,4)
	await ticks(3)
	g.start(c,1,0,offer.point)
	await settle()
	check(g.seam.revision==0 and c.book.d.power==power and not g.preview(1).is_empty(),"blocked emergency exit rolls back collision")
	obstacle.queue_free()
	await ticks(3)
	var initial:int = c.book.d.stock.get("Ore",0)
	await cut(g,1)
	await cut(g,3)
	var saved = c.store.newest()
	var keep = saved.d.seam.duplicate(true)
	var bad = g.Seam.new()
	bad.voids = g.seam.voids.duplicate()
	bad.revision = 2
	bad.voids[0] |= 1
	check(not g.Seam.new().restore(bad.pack()),"immutable margin rejects forged void")
	var invalid = saved.d.duplicate(true)
	invalid.compact_rock = "yes"
	check(not c.Book.new().read_data(invalid),"reject invalid detail mode")
	for i in 10:
		g.switch_detail(c,not g.seam.compact_geometry)
		await ticks(5)
		g = c.vault
		var disk = c.store.newest()
		check(disk.d.compact_rock==(i%2==1) and disk.d.seam==keep and disk.d.stock.Ore==initial+1 and g.seam.revision==2,"detail reload "+str(i+1))
	g.switch_detail(c,false)
	await ticks()
	g = c.vault
	c.stand(g.global_position+Vector3(.25,.04,5.56))
	await ticks()
	await cut(g,1)
	await cut(g,3)
	check(g.passage>=0 and c.book.d.stock.Ore==initial+2,"mixed geometry passage")
	g.switch_detail(c,true)
	await ticks()
	g = c.vault
	await snap("passage")
	Input.action_press("forward")
	for i in 190:
		await physics_frame
		if g.local().z<1.: break
	Input.action_release("forward")
	check(g.local().z<1. and g.stage==2,"walk portable collision")
	for key in g.blocks:
		var body = g.blocks[key]
		for node in body.get_children():
			if node is CollisionShape3D and not node.shape is BoxShape3D: errors += 1
	var field = g.Seam.new()
	for point in [Vector3i(4,1,3),Vector3i(20,3,3),Vector3i(4,1,1),Vector3i(20,3,1)]: field.dig(point)
	field.compact_geometry = true
	field.generate(true)
	var counts := {}
	for key in field.surfaces:
		for bounds:AABB in field.surfaces[key][3]:
			var start := Vector3i((bounds.position-field.ORIGIN)*2.)
			var size := Vector3i(bounds.size*2.)
			for x in size.x:
				for y in size.y:
					for z in size.z:
						var p := start+Vector3i(x,y,z)
						counts[p] = counts.get(p,0)+1
	for i in 768:
		var p := Vector3i(i%24,(i/24)%8,i/192)
		if counts.get(p,0)!=int(field.solid(p)): errors += 1
	check(errors==0,"all 768 physics cells match boundary edits")
	c.abandon()
	c.book.d.id = 5
	c.book.d.stage = "field"
	c.book.d.step = 2
	c.build_zone()
	c.resume()
	c.stand(c.target()+Vector3(0,.1,1.35))
	await ticks(20)
	var stock:int = c.book.d.stock.get("Rock",0)
	var rev:int = c.book.d.revision
	c.store = NoSpace.new()
	c.interact()
	check(c.busy,"start numbered cut")
	await settle()
	check(c.save_error and c.action()=="cut1" and c.book.d.revision==rev and c.book.d.stock.get("Rock",0)==stock and c.exposed_cut("cut1",c.yard),"failed save restores solid seam and ledger")
	c.store = store
	c.interact()
	await settle()
	check(c.store.newest().d.stock.get("Rock",0)==stock+1 and c.action()=="cut2" and not c.yard.cuts.has("cut1"),"one durable rock on retry")
	c.title()
	await ticks()
	print("STRATA DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
func settle() -> void:
	var deadline := Time.get_ticks_msec()+6000
	while c.busy and Time.get_ticks_msec()<deadline:
		if not movie: OS.delay_msec(1)
		await physics_frame
	check(not c.busy,"worker finished before test deadline")
	await ticks(4)
func cut(g,row:int) -> void:
	var preview = g.preview(row)
	check(not preview.is_empty(),"reachable row "+str(row))
	if preview.is_empty(): return
	var rev:int = g.seam.revision
	var charge:float = c.book.d.power
	g.start(c,row,rev,preview.point)
	await settle()
	check(is_equal_approx(c.store.newest().d.power,charge-3.),"debit before ambient recharge")
	check(g.seam.revision==rev+1,"commit "+str(rev+1))
