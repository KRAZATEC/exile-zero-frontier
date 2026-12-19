extends SceneTree
const Session = preload("res://boot/session.gd")
const Book = preload("res://campaign/ledger.gd")
const Climate = preload("res://campaign/climate.gd")
const Watch = preload("res://production/watch.gd")
const Nav = preload("res://production/pathfinder.gd")
var failures := 0
func _initialize() -> void: run.call_deferred()
func expect(ok:bool,what:String) -> void:
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",what)
func run() -> void:
	var old := Book.new()
	old.d.front = 235.
	old.d.outfit = {"suit":"tide","kit":1,"visor":2}
	var book := Book.new()
	expect(book.read_data(JSON.parse_string(JSON.stringify(old.d))) and book.d.outfit.helmet==0,"0.5 checkpoint defaults to helmet on")
	Climate.enter(book.d,2)
	Climate.enter(book.d,5)
	book.d.front = 89.
	var copy := Book.new()
	expect(copy.read_data(JSON.parse_string(JSON.stringify(book.d))),"regional clock JSON round trip")
	Climate.enter(copy.d,2)
	expect(copy.d.front==235.,"rain phase retained")
	Climate.enter(copy.d,5)
	expect(copy.d.front==89.,"snow phase retained")
	copy.d.fronts[4] = "invalid"
	expect(not Book.new().read_data(copy.d),"reject corrupt climate record")
	old.d.version = 1
	old.d.cuts = [1,2]
	expect(Book.new().read_data(JSON.parse_string(JSON.stringify(old.d))),"legacy JSON migration")
	var w := Watch.new()
	for i in 7: w.sense(Vector3(3,1,-26),true,false,false)
	expect(w.stage==Watch.Stage.PURSUE,"alert after repeated sightings")
	for i in 11: w.sense(Vector3(-4,1,-20),false,false,false)
	expect(w.stage==Watch.Stage.SEARCH and w.target.x==3.,"search only at remembered location")
	for i in 13: w.sense(Vector3.ZERO,false,false,false)
	expect(w.stage==Watch.Stage.RETURN,"search expires")
	var nav := Nav.new()
	var site = Site.new()
	nav.build(site)
	expect(nav.map.is_point_solid(Vector2i(0,-76)),"seam closed")
	site.cuts.clear()
	nav.build(site)
	expect(not nav.map.is_point_solid(Vector2i(0,-76)) and nav.route(Vector3(0,0,-35),Vector3(0,0,-42)).size()>4,"route refreshed when seam opens")
	site.free()
	for key in ["basalt","ceramic","regolith","frost","alloy"]:
		for layer in ["base","n","orm"]:
			var tex:Texture2D = load("res://production/%s_%s.png"%[key,layer])
			expect(tex!=null and tex.get_size()==Vector2(1024,1024),key+" "+layer)
	var session := Session.new()
	session.input.manage_pointer = false
	root.add_child(session)
	var c = session.campaign
	for stem in c.radio.STEMS:
		var clip:AudioStreamWAV = load("res://production/"+stem+".wav")
		expect(clip.mix_rate==48000 and is_equal_approx(clip.get_length(),24.) and clip.loop_mode==AudioStreamWAV.LOOP_FORWARD,stem+" loop")
	c.store.folder = "user://quiet_tests"
	c.open_menu()
	c.start(1)
	session._play()
	c.beacon_done()
	c.wardrobe()
	var initial := int(c.draft.hair)
	c.cycle("hair",4)
	c.ui.buttons.back().pressed.emit()
	c.wardrobe()
	expect(c.draft.hair==initial,"cancel discards preview")
	c.cycle("hair",4)
	c.cycle("face",4)
	c.apply_look()
	var saved = c.store.newest()
	expect(saved and saved.d.outfit.hair!=initial and saved.d.outfit.helmet==1 and saved.d.outfit.face==1,"portrait survives reload")
	for zone in range(1,6):
		c.book.fact("stop"+str(zone))
		c.roam(zone)
		c.stand(c.target()+Vector3.UP*.12)
		c.interact()
		expect(c.book.has("archive"+str(zone)),"archive "+str(zone))
		c.stand(c.target()+Vector3(.7,.12,1.))
		c.interact()
		for frame in 42: await physics_frame
		expect(c.book.has("cache"+str(zone)) and not c.book.recover_cache(zone) and not c.yard.cache.visible,"single cache reward "+str(zone))
		c.abandon()
	c.book.give("Wire*",2)
	c.book.give("Sample",1)
	for i in c.PARTS.size():
		var before := int(c.book.d.stock.Alloy)
		var rev := int(c.book.d.revision)
		c.fit(c.PARTS[i],2,rev)
		c.fit(c.PARTS[i],2,rev)
		expect(c.PARTS[i] in c.book.d.modules and c.book.d.stock.Alloy==before-2,"one purchase "+c.PARTS[i])
	c.car.wear = 40.
	var original := int(c.book.d.revision)
	c.field_patch(original)
	c.field_patch(original)
	expect(c.car.wear==70. and c.book.d.stock["Wire*"]==2,"patch protected stock and duplicate request")
	expect(c.book.craft("Survey head",c.book.d.revision),"story recipe after optional spending")
	c.alignment()
	c.ui.buttons[2].grab_focus()
	await process_frame
	expect(c.ui.sheet.get_child(1).interval==14,"scope follows focus")
	c.title()
	for i in 8: await process_frame
	print("PRODUCTION DONE ",failures)
	quit(failures)
class Site extends Node3D:
	var zone := 2
	var cuts := {"cut2":true}

