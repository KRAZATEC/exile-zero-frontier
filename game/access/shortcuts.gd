extends RefCounted
const Bindings = preload("res://core/bindings.gd")
const COMMANDS := ["Map","Pack","Q","F","Reset"]
const TITLES := ["Dispatch","Pack","Drone","Pulse","Recover"]
const KEYS := [KEY_M,KEY_TAB,KEY_Q,KEY_F,KEY_R]
const PAD := [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_Y,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_DPAD_DOWN]
const SPARES := [KEY_G,KEY_H,KEY_J,KEY_K,KEY_L,KEY_N,KEY_B,KEY_V,KEY_U,KEY_I,KEY_O,KEY_P,KEY_Z,KEY_X,KEY_Y]
var codes := [[],[]]
var listening := -1
var owner
var back:Callable

func occupied(pad:bool) -> Dictionary:
	var used := {}
	for action in Bindings.ACTIONS:
		for ev in InputMap.action_get_events(action):
			if pad and ev is InputEventJoypadButton: used[ev.button_index] = action
			if not pad and ev is InputEventKey: used[ev.physical_keycode] = action
	return used
func refresh(saved:Dictionary) -> void:
	for pad in [false,true]:
		var used := occupied(pad)
		var out:Array = codes[int(pad)]
		out.clear()
		var defaults := PAD if pad else KEYS
		var extra := [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_BACK] if pad else SPARES
		for i in COMMANDS.size():
			var code = saved.get(("button_" if pad else "key_")+COMMANDS[i],defaults[i])
			if not code is int or reserved(code,pad) or used.has(code): code = defaults[i]
			if used.has(code):
				code = -1
				for spare in extra:
					if not used.has(spare):
						code = spare
						break
			out.append(code)
			used[code] = true
func reserved(code:int,pad:bool) -> bool:
	if pad: return code<0 or code>=JOY_BUTTON_MAX or code in [JOY_BUTTON_START,JOY_BUTTON_GUIDE,JOY_BUTTON_DPAD_RIGHT]
	return code<=0 or code>=KEY_UNKNOWN or code in [KEY_ESCAPE,KEY_T,KEY_ENTER,KEY_META,KEY_ALT]
func command(code:int,pad:bool) -> String:
	if code<0: return ""
	var i:int = codes[int(pad)].find(code)
	if i>=0: return COMMANDS[i]
	if pad and code in [JOY_BUTTON_BACK,JOY_BUTTON_DPAD_RIGHT] and not occupied(true).has(code):
		return "Map" if code==JOY_BUTTON_BACK else "ATLAS"
	return ""
func label(i:int,pad:bool) -> String:
	var code:int = codes[int(pad)][i]
	if code<0: return "—"
	if pad: return Bindings.BUTTONS[code] if code<Bindings.BUTTONS.size() else "Pad %d"%code
	if DisplayServer.get_name()!="headless": code = DisplayServer.keyboard_get_keycode_from_physical(code)
	return OS.get_keycode_string(code)
func legend(pad:bool,vault:bool) -> String:
	var items := PackedStringArray(["Start   Pause" if pad else "Esc   Pause"])
	for i in COMMANDS.size():
		if vault and i==2: continue
		items.append(label(i,pad)+"   "+("Hint" if vault and i==3 else TITLES[i]))
	items.insert(3,("D-right" if pad else "T")+"   ATLAS")
	return "      ".join(items)
func show_controls(c,return_to:Callable,focus:=0) -> void:
	owner = c
	back = return_to
	listening = -1
	var prefs = c.host.preferences
	var router = c.input
	c.panel("Controls and motion","Changes apply immediately. Movement and Use bindings are in title settings.",back)
	c.ui.choice("Back",back)
	var fields := ["sensitivity","invert_x","invert_y","dead_zone","toggle_run","hold_low","reduced","sound_text"]
	var names := ["Look sensitivity","Horizontal look","Vertical look","Stick dead zone","Sprint","Crouch","Reduced motion","Sound captions"]
	var values := [["65%","100%","150%"][prefs.sensitivity],"Inverted" if prefs.invert_x else "Normal","Inverted" if prefs.invert_y else "Normal","%d%%"%roundi(router.dead_zone*100.),"Toggle" if prefs.toggle_run else "Hold","Hold" if prefs.hold_low else "Toggle","On" if prefs.reduced else "Off","On" if prefs.sound_text else "Off"]
	for i in fields.size():
		c.ui.choice(names[i]+"    /    "+values[i],adjust.bind(fields[i],i+1))
	c.ui.choice("Campaign shortcuts",keys)
	c.restore_focus.call_deferred(c.ui.buttons[focus])
func adjust(field:String,focus:int) -> void:
	var prefs = owner.host.preferences
	if field in ["dead_zone","sensitivity"]: prefs.set(field,(int(prefs.get(field))+1)%3)
	else: prefs.set(field,not prefs.get(field))
	prefs.commit()
	owner.host._settings()
	owner.feedback.reduced = prefs.reduced
	show_controls(owner,back,focus)
func keys(focus:=0,info:="Select an action, then press a key or controller button. Escape or Start cancels.") -> void:
	listening = -1
	owner.panel("Campaign shortcuts",info,show_controls.bind(owner,back,9))
	for i in COMMANDS.size():
		owner.ui.choice("%s    /    %s    •    %s"%[TITLES[i],label(i,false),label(i,true)],ask.bind(i))
	owner.ui.choice("Restore campaign defaults",defaults)
	owner.ui.choice("Back",show_controls.bind(owner,back,9))
	owner.restore_focus.call_deferred(owner.ui.buttons[focus])
func defaults() -> void:
	owner.host.preferences.shortcuts.clear()
	owner.host.preferences.commit()
	refresh({})
	keys()
func ask(i:int) -> void:
	listening = i
	owner.panel(TITLES[i],"Press a key or controller button. Escape or Start cancels.",keys.bind(i))
	owner.ui.choice("Cancel",keys.bind(i))
func capture(code:int,pad:bool) -> void:
	var i := listening
	if i<0: return
	if code==(JOY_BUTTON_START if pad else KEY_ESCAPE):
		keys(i)
		return
	var other:int = codes[int(pad)].find(code)
	if reserved(code,pad) or occupied(pad).has(code) or (other>=0 and other!=i):
		keys(i,"That control is reserved or already in use. Choose another.")
		return
	var prefs = owner.host.preferences
	prefs.shortcuts[("button_" if pad else "key_")+COMMANDS[i]] = code
	refresh(prefs.shortcuts)
	prefs.commit()
	keys(i,"Saved   /   "+TITLES[i]+"   •   "+label(i,pad))

