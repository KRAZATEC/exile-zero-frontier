extends RefCounted

const ACTIONS := ["forward","back","west","east","walk","sprint","jump","crouch","use"]
const NAMES := ["Forward","Back","Left","Right","Walk","Sprint","Jump","Crouch","Use / vault"]
const BUTTONS := ["A","B","X","Y","Back","Guide","Start","L3","R3","LB","RB","D-up","D-down","D-left","D-right"]

static func label(action: StringName, pad := false) -> String:
	for event in InputMap.action_get_events(action):
		if pad and event is InputEventJoypadButton:
			return BUTTONS[event.button_index] if event.button_index<BUTTONS.size() else "Pad %d"%event.button_index
		if not pad and event is InputEventKey:
			var code: Key = event.physical_keycode
			if DisplayServer.get_name()!="headless":
				code = DisplayServer.keyboard_get_keycode_from_physical(code)
			return OS.get_keycode_string(code)
	return "–"

static func replace(action: StringName, code: int, pad: bool) -> void:
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			InputMap.action_erase_event(action,event)
	if pad:
		var button := InputEventJoypadButton.new()
		button.button_index = code as JoyButton
		InputMap.action_add_event(action,button)
	else:
		var key := InputEventKey.new()
		key.physical_keycode = code as Key
		InputMap.action_add_event(action,key)

static func assign(index: int, code: int, pad: bool, saved: Dictionary) -> String:
	if pad and (index<4 or code in [JOY_BUTTON_GUIDE,JOY_BUTTON_START] or code<0 or code>=JOY_BUTTON_MAX):
		return "Choose a keyboard key or another button."
	if not pad and (code in [KEY_ESCAPE,KEY_T,KEY_ENTER,KEY_TAB,KEY_META,KEY_ALT] or code<1 or code>=KEY_UNKNOWN):
		return "That key is reserved."
	var action: String = ACTIONS[index]
	for other in ACTIONS:
		for event in InputMap.action_get_events(other):
			if other==action:
				continue
			if (pad and event is InputEventJoypadButton and event.button_index==code) or (not pad and event is InputEventKey and event.physical_keycode==code):
				return "Already used for "+NAMES[ACTIONS.find(other)]+"."
	replace(action,code,pad)
	saved[("pad_" if pad else "key_")+action] = code
	return ""

static func load_saved(saved: Dictionary) -> void:
	for action in ACTIONS:
		InputMap.action_erase_events(action)
		for event in ProjectSettings.get_setting("input/"+action).events:
			InputMap.action_add_event(action,event)
	# Apply a complete set together. A swap performed using a spare key remains valid.
	for pad in [false,true]:
		var used := {}
		var overrides := {}
		var valid := true
		for action in ACTIONS:
			var key: String = ("pad_" if pad else "key_")+action
			if saved.has(key):
				var value: Variant = saved[key]
				if not value is int or (pad and (ACTIONS.find(action)<4 or value in [JOY_BUTTON_GUIDE,JOY_BUTTON_START] or value<0 or value>=JOY_BUTTON_MAX)) or (not pad and (value<1 or value>=KEY_UNKNOWN or value in [KEY_ESCAPE,KEY_T,KEY_ENTER,KEY_TAB,KEY_META,KEY_ALT])):
					valid = false
					break
				if used.has(value):
					valid = false
				used[value] = true
				overrides[action] = value
			else:
				for event in InputMap.action_get_events(action):
					if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
						var code: int = event.button_index if pad else event.physical_keycode
						if used.has(code):
							valid = false
						used[code] = true
		if valid:
			for action in overrides:
				replace(action,overrides[action],pad)
