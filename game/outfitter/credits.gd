extends VBoxContainer
const LINES = [
	["ZERO FRONTIER","A journey across Nacre"],
	["The expedition","Iri Sen   /   Field engineer\nATLAS   /   Navigation and rescue"],
	["Haven","Sela   /   Signal analysis\nOlan   /   Clock isolation\nJun   /   Flood clinic\nNima   /   Radio network"],
	["On the road","Iron Wasteland   •   Echo City\nDeepcore Mines   •   Flooded District\nFrost Peaks"],
	["Production","Procedural environments and equipment\nSynthesized sound and local system narration"],
	["Technology","Godot Engine 4.7.2   /   MIT license\nSee Godot.txt for the engine notices."],
	["For the people of Nacre","Thank you for bringing them home."]
]
var roll:ScrollContainer
var paused := true
var toggle:Button
var scroll := 0.
var delay := 1.4
func show_roll(c) -> void:
	c.panel("EXILE   /   Credits","",c.dispatch)
	paused = c.feedback.reduced
	toggle = c.ui.choice("Play credits" if paused else "Pause credits",switch)
	c.ui.choice("Return to Haven",c.dispatch)
	roll = ScrollContainer.new()
	roll.custom_minimum_size.y = 315.
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c.ui.sheet.add_child(roll)
	roll.add_child(self)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",23)
	for section in LINES:
		for k in 2:
			var label := Label.new()
			label.text = section[k]
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_color_override("font_color",c.ui.GOLD if k==0 else c.ui.SNOW)
			label.add_theme_font_size_override("font_size",int((27 if k==0 else 21)*c.ui.text_scale))
			add_child(label)
	roll.gui_input.connect(manual)
func manual(event:InputEvent) -> void:
	if not paused and (event is InputEventScreenDrag or event is InputEventMouseButton):
		switch()
func switch() -> void:
	paused = not paused
	if not paused:
		scroll = roll.scroll_vertical
		if scroll>=size.y-roll.size.y-1.: scroll = 0.
	toggle.text = "Play credits" if paused else "Pause credits"
func _process(dt:float) -> void:
	if paused or not is_visible_in_tree(): return
	delay -= dt
	if delay>0.: return
	scroll += dt*29.
	roll.scroll_vertical = roundi(scroll)
	if scroll>=size.y-roll.size.y:
		switch()
		toggle.text = "Replay credits"

