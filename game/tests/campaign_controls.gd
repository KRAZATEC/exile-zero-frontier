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
func run() -> void:
	session.input.manage_pointer = false
	session.preferences.path = ""
	root.add_child(session)
	session.preferences.large = true
	c = session.campaign
	c.store.folder = "user://interface_test_"+str(Time.get_ticks_usec())
	await frames()
	check(session.front.visible and session.front.rows[5].has_focus(),"title opens on Campaign")
	await press(session.front.rows[5])
	check(c.ui.page=="Choose a campaign","mouse opens profiles")
	await press(c.ui.buttons[0])
	check(c.ui.page=="New expedition","New campaign screen")
	await press(c.ui.buttons[1])
	check(session.mode==session.Mode.INTRO and c.active,"opening sequence starts")
	await press(session.front.rows[0])
	check(session.mode==session.Mode.PLAY and not session.input.locked,"skip opening")
	session._arrive("Restored")
	session.input.use_pressed = true
	await frames(16)
	await press(c.ui.first)
	check(c.ui.page=="Haven   /   Dispatch","beacon reward to dispatch")
	await press(c.ui.first)
	await press(c.ui.first)
	check(c.book.d.id==2 and c.action()=="capacitor" and not c.ui.modal.visible,"first route briefing and accept")
	await key(KEY_M)
	check(c.ui.modal.visible and session.input.locked,"map blocks gameplay")
	await key(KEY_ESCAPE)
	check(not c.ui.modal.visible and not session.input.locked,"Esc returns to field")
	await key(KEY_T)
	check(c.ui.page.contains("ATLAS"),"T opens ATLAS")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	check(c.ui.page=="Expedition paused","Esc pauses")
	await press(c.ui.first)
	check(not c.ui.modal.visible,"Resume")
	session.input.touch = true
	await frames()
	await press(c.ui.touch_items[9])
	check(c.driving and c.book.d.stage=="drive","virtual Use loads rover")
	await press(c.ui.touch_items[0])
	check(c.ui.page=="Expedition paused","virtual Pause")
	await press(c.ui.first)
	await press(c.ui.touch_items[2])
	check(c.ui.page.contains("Field pack"),"virtual Pack")
	c.title()
	await frames()
	await press(session.front.rows[5])
	await press(c.ui.buttons[0])
	await press(c.ui.first)
	check(c.driving and c.book.d.id==2 and not c.ui.modal.visible,"Continue restores driving")
	c.title()
	await frames()
	print("CAMPAIGN_CONTROLS DONE ",failures)
	quit(failures)
