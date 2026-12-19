extends "res://tests/clarity.gd"

func pad_press(button:JoyButton) -> void:
	for value in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = value
		root.push_input(event,true)
		await process_frame
	await frames(2)

func walk(page:String) -> void:
	await frames(6)
	var visited := {}
	for i in c.ui.buttons.size():
		var focused = root.gui_get_focus_owner()
		if focused and focused is Button and focused.is_visible_in_tree():
			var viewport:Rect2 = c.ui.sheet.get_parent().get_global_rect()
			var item:Rect2 = focused.get_global_rect()
			if viewport.grow(2.).has_point(item.get_center()): visited[focused] = true
		if i+1<c.ui.buttons.size(): await pad_press(JOY_BUTTON_DPAD_DOWN)
	check(visited.size()==c.ui.buttons.size(),page+"   "+str(visited.size())+"/"+str(c.ui.buttons.size()))

func run() -> void:
	session.input.manage_pointer = false
	session.preferences.path = ""
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://clarity_focus"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.resume()
	await frames()
	c.input.pad = true
	for size in [1.,1.5,2.]:
		c.ui.text_scale = size
		c.ui.large = size>1.
		c.pause()
		await walk("Pause "+str(size))
		c.shortcuts.show_controls(c,c.resume)
		await walk("Controls "+str(size))
		c.shortcuts.keys()
		await walk("Shortcuts "+str(size))
		c.settings(c.resume)
		await walk("Audio "+str(size))
		c.resume()
	c.title()
	await frames()
	print("FOCUS DONE ",failures)
	quit(failures)

