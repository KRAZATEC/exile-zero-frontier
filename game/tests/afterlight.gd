extends SceneTree
const Session = preload("res://boot/session.gd")
const Voices = preload("res://dawn/voices.gd")
var session := Session.new()
var c
var failures := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures += 1
func ticks(n:=5) -> void:
	for i in n: await physics_frame
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://afterlight_checks"
	c.open_menu()
	session.preferences.intro = false
	var start:Vector3 = session.player.position
	for t in [0.,11.1,19.,28.,38.,52.,55.1]:
		session.replay_opening()
		session._intro(t)
		if t<55.: session.front.skip_requested.emit()
		await ticks(3)
		check(c.ui.page=="Choose a campaign" and not session.replay and session.descent==null and session.player.position==start and not c.active,"replay exit at "+str(t))
	session.preferences.intro = true
	c.store.slot = 1
	c.start(1)
	session._intro(54.8)
	check(session.mode==Session.Mode.INTRO and session.descent.visible,"full descent")
	session._intro(.3)
	check(session.mode==Session.Mode.PLAY and not session.descent and session.rig.camera.current and c.book.d.id==1,"handoff")
	c.beacon_done()
	c.book.fact("done2")
	c.brief(3)
	c.ui.buttons[1].pressed.emit()
	c.advance("fuse")
	await ticks(10)
	c.car.recover(Vector3(-34.,5.,-435.))
	await ticks(14)
	check(c.book.has("echo.high") and not c.car.wet and c.car.surface==0,"ridge grip and fact")
	c.book.arrive()
	c.build_zone()
	c.stand(c.yard.position+Vector3(-3.,.1,-8.))
	c.interact()
	check(c.action()=="drop","wired scan")
	c.stand(c.yard.position+Vector3(-5.,.1,-19.))
	c.interact()
	check(c.book.has("light.first") and c.action()=="drop" and c.yard.circuit.visible,"light first")
	c.stand(c.yard.position+Vector3(-3.,.1,-8.))
	c.interact()
	check(c.action()=="door" and c.book.has("service"),"light then warmth")
	var saved = c.store.newest()
	check(saved!=null and saved.has("light.first") and not saved.has("warm.first"),"order persisted")
	c.title()
	await ticks()
	c.open_menu()
	c.store.slot = 2
	c.start(1)
	session.front.skip_requested.emit()
	check(session.mode==Session.Mode.PLAY and not session.descent and session.rig.camera.current and c.book.d.id==1,"skipped descent")
	c.beacon_done()
	c.book.fact("done2")
	c.brief(3)
	c.ui.first.pressed.emit()
	c.advance("fuse")
	await ticks()
	c.car.recover(Vector3(0,0,-436))
	await ticks(9)
	check(c.book.has("echo.wet") and c.book.has("early.beacon") and c.car.wet,"spillway and early beacon")
	c.book.arrive()
	c.build_zone()
	c.stand(c.yard.position+Vector3(-3.,.1,-8.))
	c.interact()
	c.interact()
	check(c.action()=="door" and c.book.has("warm.first") and not c.book.has("service"),"warmth first")
	c.book.d.id = 0
	c.book.d.stage = "hub"
	c.book.d.step = 0
	c.settings(c.resume)
	c.mix_option("mirror",c.resume,12)
	session.input.touch = true
	c.resume()
	await ticks(6)
	check(session.input.mirror and c.ui.touch_items[9].position.x<300.,"campaign touch layout mirrored")
	c.settings(c.resume)
	c.mix_option("mirror",c.resume,12)
	c.resume()
	session.input.touch = false
	for id in c.Book.RESCUE: c.book.fact("done"+str(id))
	c.build_zone()
	await ticks()
	for id in c.Book.RESCUE:
		var resource:String = Voices.GIFTS[id]
		var amount := int(c.book.d.stock.get(resource,0))
		Voices.talk(c,id,c.resume)
		c.ui.first.pressed.emit()
		Voices.answer(c,id,1,c.resume)
		Voices.answer(c,id,3,c.resume)
		check(c.book.d.stock.get(resource,0)==amount+1 and c.yard.gifts[id].visible,"conversation once "+str(id))
	c.book.fact("done12")
	for ending in ["Ridge","Quay"]:
		c.book.d.ending = ending
		Voices.epilogue(c)
		check(c.ui.page.ends_with(ending),"final channel "+ending)
	c.title()
	await ticks()
	print("AFTERLIGHT DONE ",failures)
	quit(failures)
