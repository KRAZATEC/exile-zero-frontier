extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
var errors := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label," ",c.drone.position-c.yard.position," speed ",c.drone.velocity.length())
	if not ok: errors += 1
func ticks(n:int) -> void:
	for i in n: await physics_frame
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://roof_rehearsal"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.book.fact("stop4")
	c.book.fact("done7")
	c.book.fact("done8")
	c.book.fact("done17")
	c.roam(4)
	c.stand(c.yard.position+Vector3(-5,.14,-8))
	await ticks(30)
	c.dispatch()
	var route := -1
	for i in c.ui.buttons.size():
		if c.ui.buttons[i].text.begins_with("Roof mail   /"): route = i
	if route<0:
		print("FAIL roof mail missing from dispatch")
		quit(1)
		return
	c.ui.buttons[route].pressed.emit()
	check(c.quay.tracking,"started from Dispatch")
	await ticks(24)
	c.command("Q")
	await ticks(20)
	check(c.drone.visible,"launch")
	Input.action_press("jump")
	await ticks(132)
	Input.action_release("jump")
	await ticks(27)
	var stock:int = c.book.d.stock.get("Polymer",0)
	for k in 5:
		Input.action_press("forward")
		for t in 170:
			var distance:float = c.drone.position.z-c.target().z
			if distance<1.5+c.drone.velocity.length_squared()/24.: break
			await physics_frame
		Input.action_release("forward")
		await ticks(54)
		if k==0 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../evidence/tideway/roof.png"))
		c.command("F")
		check(c.quay.next_kite(c)==k+1,"read "+str(k+1))
		await ticks(51)
		if errors: break
	for i in 900:
		if not c.drone.visible: break
		await physics_frame
	check(not c.drone.visible and c.mode=="foot","automatic return")
	check(c.store.newest().d.stock.get("Polymer",0)==stock+2,"delivery saved")
	c.title()
	await ticks(12)
	print("ROOF DONE ",errors)
	if errors: quit(1)
	else: session.exit_game()

