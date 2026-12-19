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
	var file := ProjectSettings.globalize_path("res://../evidence/breakline/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://breakline_capture" if movie else "user://breakline_tests"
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
	var block = g.Seam.new()
	check(block.dig(Vector3i(1,1,3))==0,"support margin protected")
	for x in range(2,22,3):
		for z in [3,1]:
			for row in [1,3,5]:
				block.dig(Vector3i(x,row,z))
	var restored = g.Seam.new()
	check(block.revision>32 and restored.restore(block.pack()) and restored.voids==block.voids and restored.harvested()==63,"compacted seam and six deposit IDs")
	await snap("gallery")
	var balance:int = c.book.d.stock.get("Ore",0)
	var power:float = c.book.d.power
	c.interact()
	check(c.ui.modal.visible,"preview from lift")
	await snap("survey")
	c.resume()
	var first = g.preview(1)
	if first.is_empty():
		check(false,"first preview")
		quit(1)
		return
	check(first.gain==1 and first.field.dirty.size()==2,"boundary and ore preview")
	g.start(c,1,0,first.point)
	c.dispatch()
	await settle()
	check(g.seam.revision==0 and c.book.d.power==power,"pause cancels work")
	c.resume()
	var real_store = c.store
	c.store = NoSpace.new()
	g.start(c,1,0,first.point)
	await settle()
	check(c.save_error and g.seam.revision==0 and c.book.d.stock.get("Ore",0)==balance and g.preview(1).gain==1,"write failure restores geometry and inventory")
	c.store = real_store
	await cut(g,1)
	g.start(c,1,0,first.point)
	check(not c.busy,"ignore old preview")
	await cut(g,3)
	Input.action_press("forward")
	for i in 70:
		await physics_frame
		if g.local().z<5.67: break
	Input.action_release("forward")
	await ticks()
	await snap("halfway")
	await cut(g,1)
	await cut(g,3)
	check(g.passage>=0 and c.book.d.stock.Ore==balance+2,"committed cost and ore")
	var saved = c.store.newest()
	check(saved!=null and saved.d.seam.rev==4,"disk round trip")
	var bad = saved.d.duplicate(true)
	bad.seam.ore = 0
	check(not c.Book.new().read_data(bad),"harvest mismatch refused")
	bad = saved.d.duplicate(true)
	bad.seam.generator = 999
	check(not c.Book.new().read_data(bad),"unsupported generator refused")
	c.book = saved
	c.build_zone()
	c.resume()
	await ticks(24)
	g = c.vault
	check(g.stage==2 and g.preview(1).is_empty(),"reload preserves passage")
	await snap("through")
	Input.action_press("forward")
	for i in 240:
		await physics_frame
		if g.local().z< -2.2: break
	Input.action_release("forward")
	await ticks()
	check(g.local().z< -1.5,"walk through real collider")
	await snap("locker")
	var alloy:int = c.book.d.stock.Alloy
	c.interact()
	c.resume()
	c.interact()
	check(c.store.newest().d.stock.Alloy==alloy+2 and g.stage==3,"single cabinet award")
	c.abandon()
	c.Gallery.enter(c)
	await ticks()
	check(c.vault.stage==3,"revisit after lift")
	g = c.vault
	c.stand(g.global_position+Vector3(-3.75,.12,6.4))
	await ticks()
	var side = g.preview(3)
	if not side.is_empty():
		g.start(c,3,4,side.point)
		c.abandon()
		await ticks()
		check(c.book.d.seam.rev==4 and not c.busy,"eviction discards work")
	else: check(false,"side preview")
	c.title()
	await ticks()
	print("BREAKLINE DONE ",errors)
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

