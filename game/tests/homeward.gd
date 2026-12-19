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
	var file := ProjectSettings.globalize_path("res://../evidence/homeward/"+label+".png")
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
	c.store.folder = "user://homeward_capture" if movie else "user://homeward_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	var b = c.book
	for id in [2,3,4]: b.fact("done"+str(id))
	c.Signals.tick(b,60.)
	check(c.Signals.order(b)==[5,7],"tie resolved by ID")
	b.d.elapsed_calls["7"] = 92.
	check(c.Signals.order(b)==[7,5],"longer exposure first")
	b.fact("7.drop")
	check(c.Signals.order(b)==[5,7],"supply reduces exposure")
	c.Signals.board(c)
	await snap("board")
	c.Signals.pin(c,5)
	var saved = c.store.newest()
	check(saved and saved.d.get("watch_call")==5,"saved pin")
	var invalid = b.d.duplicate(true)
	invalid.watch_call = 18
	check(not c.Book.new().read_data(invalid),"reject invalid pin")
	c.map_chart()
	await snap("pin")
	c.route_detail(3)
	var digest := JSON.stringify(b.d)
	c.atlas(4)
	check(c.guide.classify("who has priority?")==4 and JSON.stringify(b.d)==digest,"read only rescue answers")
	b.d.erase("watch_call")
	for id in range(5,11): b.fact("done"+str(id))
	for z in range(2,6): b.fact("stop"+str(z))
	for i in 4:
		var id:int = i+20
		var before:int = b.d.stock.Alloy
		c.brief(id)
		c.ui.first.pressed.emit()
		await ticks()
		check(b.d.stage=="drive" and b.d.id==id,"launch "+str(id))
		c.fast_travel()
		await ticks(22)
		await go(Vector3(5,0,-11))
		c.interact()
		if c.ui.modal.visible: c.ui.first.pressed.emit()
		await ticks(4)
		check(c.action()=="tune" and not c.save_error,"read clue "+str(id))
		await go(Vector3(5,0,-21))
		c.interact()
		await ticks(3)
		if not c.ui.modal.visible or c.ui.buttons.size()<6:
			check(false,"open controls "+str(id))
			quit(1)
			return
		check(c.ui.buttons[3].disabled,"confirmation blocked")
		c.ui.buttons[2].pressed.emit()
		c.ui.buttons[4].pressed.emit()
		for j in [[0,2,1],[0,0,1,1],[0,1,0],[1,1,0]][i]:
			c.ui.buttons[j].pressed.emit()
		check(not c.ui.buttons[3].disabled,"matched "+str(id))
		if i in [0,3]: await snap("panel"+str(i))
		c.ui.buttons[3].pressed.emit()
		await ticks(4)
		check(c.action()=="light" and c.store.newest().d.step==2,"saved puzzle")
		await go(Vector3(5,0,-26.7))
		if i==0: await snap("station")
		c.interact()
		if c.ui.modal.visible: c.ui.first.pressed.emit()
		await ticks(4)
		check(b.d.stage=="return" and b.d.stock.Alloy==before,"no early credit")
		c.finish_trip()
		await ticks(4)
		check(b.done(id) and not b.available(id) and b.d.stock.Alloy==before+2 and not b.intake(),"one intake "+str(id))
		c.roam(i+2)
		await ticks()
		c.stand(c.yard.position+Vector3(5,.11,-28))
		await ticks()
		check(c.Station.protected_at(c) and c.yard.get_node("StationLamp").visible,"persistent station")
		c.abandon()
	if not movie:
		var latest = c.store.newest()
		var history = c.History.list(c.store,latest)
		check(history.size()==2,"two verified previous checkpoints")
		if history.size()==2:
			var row = history[0]
			c.History.browse(c,c.store.slot)
			check(c.ui.buttons.size()==3,"history screen")
			c.ui.buttons[1].pressed.emit()
			check(c.ui.first.text=="Cancel","restore defaults to cancel")
			check(not c.History.apply(c.store,c.store.slot,latest.d.revision-1,row),"stale restore rejected")
			check(not c.History.apply(c.store,c.store.slot+1,latest.d.revision,row),"wrong profile rejected")
			check(c.History.apply(c.store,c.store.slot,latest.d.revision,row),"restore advances revision")
			var restored = c.store.newest()
			check(restored.d.revision>latest.d.revision and restored.d.stage==row.d.stage and restored.d.stock==row.d.stock,"restored contents")
			check(c.History.list(c.store,restored)[0].d.revision==latest.d.revision,"prior checkpoint remains readable")
	c.title()
	await ticks()
	print("HOMEWARD DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()

