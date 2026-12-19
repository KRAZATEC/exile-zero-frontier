extends SceneTree

const Session = preload("res://boot/session.gd")
const Front = preload("res://presentation/front_end.gd")
const Preferences = preload("res://core/preferences.gd")
var session := Session.new()
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func expect(condition: bool, description: String) -> void:
	print("PASS  " if condition else "FAIL  ",description)
	if not condition:
		failures += 1

func click(row: int) -> void:
	var pos := session.front.rows[row].get_global_rect().get_center()
	var mouse := InputEventMouseMotion.new()
	mouse.position = pos
	root.push_input(mouse,true)
	for down: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = pos
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event,true)
	await process_frame

func key(code: Key) -> void:
	for down: bool in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event,true)
	await physics_frame
	await physics_frame

func run() -> void:
	var path := "user://test_preferences_%d.cfg"%Time.get_ticks_usec()
	session.preferences.path = path
	root.add_child(session)
	await process_frame
	await click(2)
	expect(session.front.page == Front.Page.LOCKER,"mouse opens suit locker")
	await click(3)
	expect(session.preferences.suit_id=="haven" and session.front.candidate==3,"preview is separate")
	await click(5)
	expect(session.preferences.suit_id=="haven" and session.front.page==Front.Page.TITLE and session.preview.materials[session.preview.SHELL].albedo_color==Preferences.SHELLS[0],"Cancel restores porcelain")
	await click(2)
	await click(2)
	await click(4)
	var saved := Preferences.new()
	saved.path = path
	saved.read()
	expect(saved.suit_id=="ember","Apply persists selection to a fresh preferences instance")
	await click(3)
	await click(0)
	await click(2)
	await click(3)
	await click(4)
	await click(5)
	await click(8)
	await key(KEY_F)
	saved.read()
	expect(saved.bindings.get("key_use")==KEY_F and session.input.label("use")=="F","remap and save Use")
	await click(6)
	await key(KEY_F)
	expect(session.input.label("jump")=="Space","refuse duplicate binding")
	await click(9)
	expect(session.input.label("use")=="E" and session.preferences.bindings.is_empty(),"restore controls")
	await click(10)
	await click(6)
	saved.read()
	expect(saved.reduced and saved.large and not saved.intro and saved.sensitivity==2,"settings saved")
	await click(0)
	expect(session.mode==Session.Mode.PLAY and session.elapsed<.5,"Play intro off transfers control immediately")
	var start_y := session.player.position.y
	await key(KEY_SPACE)
	for i in 12:
		await physics_frame
	expect(session.player.position.y > start_y+.4,"Space jumps")
	for i in 40:
		await physics_frame
	await key(KEY_C)
	expect(session.player.crouched and session.player.capsule.height<1.3,"C lowers capsule")
	var roof := StaticBody3D.new()
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(1,.2,1)
	roof.add_child(box)
	session.add_child(roof)
	roof.position = session.player.position+Vector3.UP*1.54
	await physics_frame
	await key(KEY_C)
	expect(session.player.crouched,"blocked overhead prevents standing")
	roof.queue_free()
	await process_frame
	await physics_frame
	await physics_frame
	expect(not session.player.crouched,"stands when overhead clears")
	expect(InputMap.action_get_events("sprint")[0].physical_keycode==KEY_SHIFT,"Shift binding")
	await key(KEY_ESCAPE)
	expect(session.suspended,"Escape opens pause")
	session.hud.secondary.pressed.emit()
	await process_frame
	expect(session.player.suit.materials[session.player.suit.SHELL].albedo_color==Preferences.SHELLS[2],"Restart preserves applied suit")
	await key(KEY_ESCAPE)
	session.hud.menu_button.pressed.emit()
	await process_frame
	expect(session.mode==Session.Mode.MENU and session.input.locked,"return to title releases movement")
	var config := ConfigFile.new()
	config.set_value("appearance","suit","unknown")
	config.save(path)
	saved.read()
	expect(saved.suit_id=="haven","unknown suit falls back to default")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	session.sound.stop_all()
	await create_timer(.2).timeout
	quit(failures)
