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
	var file := ProjectSettings.globalize_path("res://../evidence/outfitter/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://outfitter_capture" if movie else "user://outfitter_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	var b = c.book
	var kit = c.OutfitConsole
	for k in ["Wire*","Sample","Alloy","Wire","Axle","Cloth","Ore","Polymer"]: b.give(k,6)
	c.save_now()
	var old:Dictionary = b.d.duplicate(true)
	c.pack()
	await ticks()
	check("Wire*" not in kit.inventory(c,0) and "Wire*" in kit.inventory(c,1),"reserved filter")
	check(c.ui.buttons[4].size.x>185 and c.ui.buttons[4].size.y<100,"readable stock rows")
	await snap("pack")
	c.ui.buttons[1].pressed.emit()
	await ticks()
	check(c.ui.page.begins_with("Field pack") and old==b.d,"read only filters")
	await snap("reserved")
	c.ui.text_scale = 2.
	kit.section(c,0,"Wire")
	await ticks()
	check(c.ui.sheet.get_child(1).columns==1,"large print reflow")
	check(c.ui.buttons[4].size.x>400,"expanded large print rows")
	check(c.ui.sheet.get_child(1).get_child(1).get_child(-1) is VBoxContainer,"inline item description")
	await snap("large")
	c.ui.text_scale = 1.
	c.part_preview(0)
	await ticks()
	await snap("compare")
	check(kit.compare(c,0).contains("1320") and kit.compare(c,0).contains("320"),"brace preview")
	var store = c.store
	c.store = NoSpace.new()
	c.fit("Brace",2,b.d.revision)
	check(c.save_error and b.d==old and c.car.capacity()==240,"purchase rollback")
	c.fabricate("Survey head",b.d.revision)
	check(c.save_error and b.d==old and "Survey head" not in c.car.gear,"recipe rollback")
	c.car.wear = 43.
	c.field_patch(b.d.revision)
	check(c.save_error and b.d==old and c.car.wear==43.,"patch rollback")
	c.store = store
	c.part_preview(0)
	c.ui.first.pressed.emit()
	check(c.car.capacity()==320 and c.car.mass==1320 and not c.save_error,"installed matches preview")
	c.fabricate("Rack",b.d.revision)
	check(c.car.capacity()==380 and "Rack" in c.car.gear,"rack active immediately")
	c.fit("Cutter cradle",2,b.d.revision)
	c.part_preview(7)
	check(kit.compare(c,7).contains("Replaces Cutter cradle"),"socket displacement")
	await snap("utility")
	c.ui.first.pressed.emit()
	check("Cutter cradle" in kit.inventory(c,3) and "Repair kit" in kit.inventory(c,2),"stored equipment")
	var stock:Dictionary = b.d.stock.duplicate()
	c.fit("Cutter cradle",0,b.d.revision)
	check(b.d.stock==stock and "Repair kit" not in b.d.modules,"free refit")
	c.quote("Winter liner")
	check(c.ui.first.text=="Back","missing materials locked")
	c.quote("Survey head")
	var rev:int = b.d.revision
	c.ui.first.pressed.emit()
	c.fabricate("Survey head",rev)
	check(b.d.stock["Wire*"]==4 and c.store.newest().d.modules==b.d.modules,"single saved purchase")
	c.ui.clear_notes()
	for value in ["first","second","third","fourth"]: c.ui.note(value)
	check(c.ui.inbox.size()==2 and c.ui.message=="first","three notices maximum")
	c.ui.tick_notes(3.1)
	check(c.ui.message=="third","queue advances")
	c.ui.note("alert",3.,true)
	check(c.ui.inbox.is_empty() and c.ui.message=="alert","warning interrupts")
	c.credits()
	await ticks()
	var roll = c.ui.sheet.get_child(-1).get_child(0)
	check(roll is VBoxContainer,"credits visible")
	if roll is VBoxContainer:
		if roll.paused: roll.switch()
		roll._process(2.)
		roll.switch()
		var offset:float = roll.scroll
		roll._process(2.)
		check(offset>0. and offset==roll.scroll,"credits pause")
		await snap("credits")
	c.title()
	await ticks()
	print("OUTFITTER DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
class NoSpace extends "res://campaign/storage.gd":
	func write(_book,_tag:="auto") -> bool: return false

