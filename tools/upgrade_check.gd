extends SceneTree
# Run with the editor only, against an isolated copy of the 0.21 recovery fixture.
const Session = preload("res://boot/session.gd")
const Store = preload("res://campaign/storage.gd")
var failures := 0
func _initialize() -> void: run.call_deferred()
func expect(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures += 1
func run() -> void:
	var previous := Store.new()
	previous.folder = "user://recovery_check"
	var old = previous.newest()
	var fork = previous.newest("selector")
	if not old or not fork or old.d.content!="campaign.21":
		push_error("Requires recovery_check written by EXILE 0.21")
		quit(1)
		return
	expect(old.done(12) and old.d.ending=="Quay" and old.available(19),"0.21 Quay settlement and freight")
	expect(old.d.stock.Sample==1 and old.has("Sela.home"),"resident and unique reward")
	expect(old.d.outfit.helmet==0 and old.d.outfit.hair==0 and old.d.outfit["call"]=="Orion","0.21 suit migration")
	var session := Session.new()
	session.input.manage_pointer = false
	root.add_child(session)
	var c = session.campaign
	c.store.folder = "user://upgrade22"
	c.open_menu()
	c.load_slot(old)
	for tick in 10: await physics_frame
	expect(c.yard.zone==0 and c.book.d.ending=="Quay","load into rebuilt Haven")
	c.wardrobe()
	c.cycle("hair",4)
	c.apply_look()
	var after = c.store.newest()
	expect(after and after.d.content=="campaign.22" and after.d.outfit.hair==1 and after.d.outfit["call"]=="Orion","0.22 checkpoint written separately")
	c.title()
	for tick in 4: await physics_frame
	c.open_menu()
	c.load_slot(fork)
	for tick in 6: await physics_frame
	expect(c.action()=="selector" and not c.book.done(12),"pre-choice checkpoint restored")
	c.selector()
	c.confirm("Ridge")
	c.advance("walk")
	for tick in 10: await physics_frame
	expect(c.book.done(12) and c.book.d.ending=="Ridge","alternate decision committed")
	c.title()
	for tick in 6: await physics_frame
	var rollback = previous.newest()
	expect(rollback and rollback.d.content=="campaign.21" and rollback.d.ending=="Quay" and rollback.d.outfit.hair==0,"previous save unchanged")
	print("UPGRADE DONE ",failures)
	quit(failures)
