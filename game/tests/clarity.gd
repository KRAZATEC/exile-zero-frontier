extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
var failures := 0
func _initialize() -> void:
	run.call_deferred()
func frames(n:=5) -> void:
	for i in n: await process_frame
func check(ok:bool,label:String) -> void:
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",label)
func press(btn:Button) -> void:
	var p := btn.get_global_rect().get_center()
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = p
		event.pressed = down
		event.button_index = MOUSE_BUTTON_LEFT
		root.push_input(event,true)
		await process_frame
	await frames()
func key(code:Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		root.push_input(e,true)
		await process_frame
	await frames()
func snap(label:String) -> void:
	await frames(5)
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../evidence/clarity/"+label+".png")
	check(root.get_texture().get_image().save_png(path)==OK,label)
func run() -> void:
	session.input.manage_pointer = false
	var path := "user://clarity_"+str(Time.get_ticks_usec())+".cfg"
	session.preferences.path = path
	root.add_child(session)
	var router = session.input
	c = session.campaign
	c.store.folder = "user://clarity_fixture"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.resume()
	await frames()
	var prefs = session.preferences
	var sc = c.shortcuts
	sc.show_controls(c,c.resume)
	await snap("options")
	for i in [2,3,4,5,6,7,8]:
		c.ui.buttons[i].pressed.emit()
		await frames(2)
	check(router.inversion==Vector2(-1,-1) and router.dead_zone==.25 and c.feedback.reduced,"axis inversion, dead zone and reduced motion")
	router.look = Vector2(1.,-.75)
	check(router.consume_look(.01)==Vector2(-1.,.75),"look input reversed on both axes")
	sc.keys()
	await frames()
	sc.ask(2)
	await key(KEY_W)
	check(sc.command(KEY_W,false)=="" and sc.command(KEY_Q,false)=="Q","movement conflict rejected")
	sc.ask(0)
	await key(KEY_J)
	check(sc.command(KEY_J,false)=="Map" and sc.command(KEY_M,false)=="","dispatch rebound")
	sc.ask(2)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_LEFT_SHOULDER
	pad.pressed = true
	root.push_input(pad,true)
	pad.pressed = false
	root.push_input(pad,true)
	await frames(4)
	check(c.ui.buttons[2].has_focus(),"controller focus restored after mapping")
	await snap("keys")
	var reload = session.Preferences.new()
	reload.path = path
	reload.read()
	sc.refresh(reload.shortcuts)
	check(reload.invert_x and reload.invert_y and reload.toggle_run and reload.hold_low and reload.sound_text and sc.command(KEY_J,false)=="Map" and sc.command(JOY_BUTTON_LEFT_SHOULDER,true)=="Q","persistent controls")
	c.resume()
	await key(KEY_J)
	check(c.ui.modal.visible,"new shortcut opens Dispatch")
	c.resume()
	await key(KEY_SHIFT)
	check(router.sprinting(),"sprint latch")
	await key(KEY_SHIFT)
	check(not router.sprinting(),"second press clears sprint")
	var event := InputEventKey.new()
	event.physical_keycode = KEY_C
	event.pressed = true
	root.push_input(event,true)
	check(router.low,"hold crouch")
	event.pressed = false
	root.push_input(event,true)
	check(not router.low,"release crouch")
	router.Bindings.assign(8,KEY_F,false,prefs.bindings)
	sc.refresh(prefs.shortcuts)
	check(sc.command(KEY_F,false)=="" and sc.label(3,false)!="F","custom Use takes priority over pulse")
	c.ui.clear_notes()
	c.ui.caption("[Drone pulse]")
	check(c.ui.sound_time>0. and c.ui.transcript.back()=="[Drone pulse]","caption and history")
	c.ui.text_scale = 2.
	c.ui.large = true
	router.touch = true
	router.mirror = true
	c.ui.note("SELA   The water has stopped rising. Take the north stair above the pump room. I left a lamp turned toward the wall so you can find the landing.",6.,true)
	await snap("mirror")
	c.ui.down_touch(true)
	check(router.low,"touch crouch starts on press")
	c.ui.down_touch(false)
	check(not router.low,"touch crouch ends on release")
	var correct := true
	for btn in c.ui.touch_items:
		if not btn.visible: continue
		if not Rect2(Vector2.ZERO,c.ui.size).encloses(btn.get_rect()): correct = false
		for other in c.ui.touch_items:
			if other.visible and other!=btn and other.get_rect().intersects(btn.get_rect()): correct = false
	check(correct and c.ui.touch_items[9].position.x<100,"mirrored touch layout")
	var first:String = c.ui.subtitle_page(690.,150.,48)
	check(c.ui.parts.size()>1 and first.begins_with("SELA"),"long caption split")
	c.ui.tick_notes(3.1)
	check(c.ui.subtitle_page(690.,150.,48)!=first,"caption continues")
	c.captions()
	await snap("history")
	check(c.ui.buttons[1].text.ends_with("landing."),"full caption retained")
	for i in 55: c.ui.remember(str(i))
	check(c.ui.transcript.size()==40,"bounded history")
	c.title()
	await frames()
	print("CLARITY DONE ",failures)
	if failures: quit(failures)
	else: session.exit_game()

