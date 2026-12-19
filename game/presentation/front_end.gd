extends Control

const Preferences = preload("res://core/preferences.gd")
const GOLD := Color("ffac51")
const WHITE := Color("fff9ec")
const TEAL := Color("83eee0")
const INK := Color("0a1b27")
enum Page { TITLE, LOCKER, OPTIONS, OPENING, CONTROLS }

signal trial_requested
signal campaign_requested
signal launch
signal quit_requested
signal preview_changed(id: String)
signal options_changed
signal skip_requested

const Bindings = preload("res://core/bindings.gd")
var listening := -1
var notice := ""
var page := Page.TITLE
var preferences: Preferences
var candidate := 0
var rotation_offset := 0.
var bold := FontVariation.new()
var rows: Array[Button] = []
var focus_row := 0
var shot_time := 0.
var caption := ""
var dragging := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = .68
	Bindings.load_saved(preferences.bindings)
	for i in 11:
		var button := Button.new()
		button.flat = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
		button.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
		button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
		add_child(button)
		rows.append(button)
		button.pressed.connect(_pressed.bind(i))
		button.mouse_entered.connect(_focus.bind(i))
		button.focus_entered.connect(_highlight.bind(i))
	resized.connect(_layout)
	open_page(Page.TITLE)

func _highlight(index: int) -> void:
	focus_row = index
	queue_redraw()

func _focus(index: int) -> void:
	if rows[index].is_visible_in_tree():
		rows[index].grab_focus()

func _names() -> PackedStringArray:
	match page:
		Page.TITLE: return ["Beacon practice","Haven Ascent","Suit locker","Settings","Quit","Campaign"]
		Page.LOCKER: return PackedStringArray(Preferences.SUIT_NAMES+["Apply","Cancel"])
		Page.OPTIONS: return ["Look sensitivity","Sound","Large text","Reduced motion","Play intro","Controls","Back"]
		Page.CONTROLS: return PackedStringArray(Bindings.NAMES+["Restore defaults","Back"])
		_: return ["Skip"]

func open_page(next: Page, focus := 0) -> void:
	page = next
	listening = -1
	notice = ""
	dragging = false
	rotation_offset = 0.
	candidate = Preferences.SUITS.find(preferences.suit_id)
	preview_changed.emit(preferences.suit_id)
	var titles := _names()
	for i in rows.size():
		var button := rows[i]
		button.visible = i < titles.size()
		if button.visible:
			button.accessibility_name = titles[i]
			button.focus_neighbor_top = button.get_path_to(rows[posmod(i-1,titles.size())])
			button.focus_neighbor_bottom = button.get_path_to(rows[(i+1)%titles.size()])
	_layout()
	_focus(focus)
	queue_redraw()

func _layout() -> void:
	if rows.is_empty():
		return
	var x := size.x * .079
	var mid := size.y * .5
	for i in rows.size():
		if page == Page.OPENING:
			rows[i].position = size-Vector2(181,91)
			rows[i].size = Vector2(146,55)
		else:
			var y := mid-111. + i*65.
			if page==Page.CONTROLS:
				rows[i].position = Vector2(x,mid-218.+i*48.)
				rows[i].size = Vector2(506,43)
				continue
			if page==Page.OPTIONS:
				y = mid-150.+i*63.
			if page == Page.TITLE:
				y = mid-20.+(0 if i==5 else i+1)*59.
			elif page == Page.LOCKER and i>=4:
				y += 19.
			rows[i].position = Vector2(x,y)
			rows[i].size = Vector2(405 if page == Page.OPTIONS else 337,56)
	queue_redraw()

func back() -> void:
	match page:
		Page.LOCKER: open_page(Page.TITLE,2)
		Page.OPTIONS: open_page(Page.TITLE,3)
		Page.CONTROLS: open_page(Page.OPTIONS,5)
		Page.OPENING: skip_requested.emit()
		_: _focus(0)

func _pressed(index: int) -> void:
	match page:
		Page.TITLE:
			match index:
				0: launch.emit()
				1: trial_requested.emit()
				2: open_page(Page.LOCKER,Preferences.SUITS.find(preferences.suit_id))
				3: open_page(Page.OPTIONS)
				4: quit_requested.emit()
				5: campaign_requested.emit()
		Page.LOCKER:
			if index < Preferences.SUITS.size():
				_focus(index)
				candidate = index
				preview_changed.emit(Preferences.SUITS[index])
			else:
				if index == 4:
					preferences.suit_id = Preferences.SUITS[candidate]
					preferences.commit()
				open_page(Page.TITLE,2)
		Page.OPTIONS:
			if index==5:
				open_page(Page.CONTROLS)
				return
			if index==6:
				back()
				return
			match index:
				0: preferences.sensitivity = (preferences.sensitivity+1)%Preferences.GAINS.size()
				1: preferences.volume = (preferences.volume+1)%Preferences.VOLUMES.size()
				2: preferences.large = not preferences.large
				3: preferences.reduced = not preferences.reduced
				4: preferences.intro = not preferences.intro
			options_changed.emit()
			preferences.commit()
		Page.CONTROLS:
			notice = ""
			if index==10:
				back()
			elif index==9:
				listening = -1
				preferences.bindings.clear()
				Bindings.load_saved(preferences.bindings)
				preferences.commit()
				notice = "Defaults restored."
			else:
				listening = index if listening!=index else -1
		Page.OPENING:
			skip_requested.emit()
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if page != Page.LOCKER:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed and event.position.x>size.x*.4
	if event is InputEventMouseMotion and dragging:
		rotation_offset += event.relative.x*.012

func _input(event: InputEvent) -> void:
	if not visible or page!=Page.CONTROLS or listening<0:
		return
	var pad := event is InputEventJoypadButton
	if not (event is InputEventKey or pad) or not event.is_pressed() or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if not pad and event.keycode==KEY_ESCAPE:
		listening = -1
		notice = ""
	else:
		var code: int = event.button_index if pad else event.physical_keycode
		notice = Bindings.assign(listening,code,pad,preferences.bindings)
		if notice.is_empty():
			preferences.commit()
		listening = -1
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
	elif page == Page.LOCKER and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		rotation_offset += .45 if event.is_action_pressed("ui_right") else -.45
		get_viewport().set_input_as_handled()

func _text(value: String, origin: Vector2, px: int, tint: Color, heavy := false, tracking := 0.) -> void:
	var face: Font = bold if heavy else ThemeDB.fallback_font
	if tracking == 0.:
		draw_string(face,origin.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)
		return
	for letter in value:
		draw_string(face,origin.round(),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)
		origin.x += face.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+tracking

func _shade() -> void:
	var corners := PackedVector2Array([Vector2.ZERO,Vector2(size.x*.68,0),Vector2(size.x*.68,size.y),Vector2(0,size.y)])
	draw_polygon(corners,PackedColorArray([Color("041421fe"),Color("06172200"),Color("06172200"),Color("041421ff")]))
	corners[1].x = size.x*.52
	corners[2].x = size.x*.52
	draw_polygon(corners,PackedColorArray([Color("071828e8"),Color("08182800"),Color("08182800"),Color("071828e8")]))
	var edge := PackedVector2Array([Vector2(0,size.y*.71),Vector2(size.x,size.y*.71),size,Vector2(0,size.y)])
	draw_polygon(edge,PackedColorArray([Color("06172600"),Color("06172600"),Color("061726cb"),Color("061726cb")]))

func _logo(p: Vector2) -> void:
	# Five angular letterforms with the ascent stroke picked out in orange.
	for x in [0,306]:
		draw_colored_polygon(PackedVector2Array([p+Vector2(x,0),p+Vector2(x+73,0),p+Vector2(x+63,16),p+Vector2(x,16)]),WHITE)
		draw_rect(Rect2(p+Vector2(x,35),Vector2(58,15)),WHITE)
		draw_rect(Rect2(p+Vector2(x,69),Vector2(73,16)),WHITE)
		draw_rect(Rect2(p+Vector2(x,35),Vector2(18,50)),WHITE)
	draw_colored_polygon(PackedVector2Array([p+Vector2(83,0),p+Vector2(106,0),p+Vector2(171,85),p+Vector2(148,85)]),WHITE)
	draw_colored_polygon(PackedVector2Array([p+Vector2(78,89),p+Vector2(151,-6),p+Vector2(174,-6),p+Vector2(101,89)]),GOLD)
	draw_rect(Rect2(p+Vector2(190,0),Vector2(18,85)),WHITE)
	draw_rect(Rect2(p+Vector2(233,0),Vector2(18,85)),WHITE)
	draw_rect(Rect2(p+Vector2(233,69),Vector2(60,16)),WHITE)
	_text("ZERO FRONTIER",p+Vector2(1,128),21,WHITE,true,17.1)

func _draw() -> void:
	if page == Page.OPENING:
		_intro()
		return
	_shade()
	var x := rows[0].position.x
	var mid := size.y*.5
	if page == Page.CONTROLS:
		_controls(x,mid)
		return
	if page == Page.TITLE:
		_logo(Vector2(x,mid-258))
		_text("HAVEN    /    EXPEDITIONS",Vector2(x+2,mid-44),15,TEAL,true,3.)
	elif page == Page.LOCKER:
		_text("IRI SEN    /    EXPEDITION ENGINEER",Vector2(x,mid-221),14,TEAL,true,1.6)
		_text("Suit locker",Vector2(x-2,mid-150),49,WHITE,true)
		_text("Drag to rotate",Vector2(size.x*.706, size.y-43),18,WHITE)
	else:
		_text("Settings",Vector2(x,mid-187),49,WHITE,true)
	var names := _names()
	var values := [
		["Low","Normal","High"][preferences.sensitivity],
		["Off","Low","Medium","High"][preferences.volume],
		"On" if preferences.large else "Off",
		"On" if preferences.reduced else "Off",
		"On" if preferences.intro else "Off","›",""
	]
	for i in names.size():
		var rect := rows[i].get_rect()
		var at := rect.position
		var hot := focus_row == i
		var ink := INK if hot else WHITE
		var w := rect.size.x
		var body := PackedVector2Array([at,at+Vector2(w,0),at+Vector2(w,43),at+Vector2(w-13,56),at+Vector2(0,56)])
		draw_colored_polygon(body,GOLD if hot else Color("091d2bcc"))
		if not hot:
			draw_rect(Rect2(at,Vector2(3,56)),Color("83eee07f"))
		var offset := 22.
		if page == Page.LOCKER and i<4:
			var center := at+Vector2(36,28)
			draw_circle(center,15,ink,true,-1.,true)
			draw_circle(center,13,Preferences.SHELLS[i],true,-1.,true)
			draw_circle(center,7,Preferences.ACCENTS[i],true,-1.,true)
			offset = 67.
			if candidate == i:
				draw_polyline(PackedVector2Array([at+Vector2(w-43,28),at+Vector2(w-36,35),at+Vector2(w-23,21)]),ink,3.,true)
		elif page == Page.OPTIONS:
			_text(values[i],at+Vector2(w-107,35),19,INK if hot else TEAL,true)
		elif page==Page.TITLE and i==1:
			_text("TRIAL",at+Vector2(w-79,35),14,ink if hot else TEAL,true,1.3)
		elif hot:
			var tip := at+Vector2(w-27,28)
			draw_line(tip-Vector2(24,0),tip,ink,2.,true)
			draw_polyline(PackedVector2Array([tip-Vector2(8,8),tip,tip+Vector2(-8,8)]),ink,2.,true)
		_text(names[i],at+Vector2(offset,36),23 if preferences.large else 20,ink,true)

func _intro() -> void:
	var fade := 0. if preferences.reduced else 1. - smoothstep(.25,2.5,shot_time)
	if fade > 0.:
		draw_rect(Rect2(Vector2.ZERO,size),Color(.008,.036,.069,fade))
	var skip := rows[0].get_rect()
	draw_rect(skip,Color("061625de"))
	_text("Skip intro",skip.position+Vector2(26,35),19,WHITE,true)
	if caption.is_empty():
		return
	var px := 27 if preferences.large else 20
	var width := bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+60.
	var p := Vector2(size.x*.5-width*.5,size.y-132)
	draw_rect(Rect2(p,Vector2(width,64)),Color("051a29ec"))
	draw_rect(Rect2(p,Vector2(4,64)),TEAL)
	_text(caption,p+Vector2(30,41),px,WHITE,true)
	if caption.begins_with("[") and not preferences.reduced:
		for i in 33:
			var x := size.x*.5+(i-16)*8
			var amp := 2.+20.*absf(sin(i*9.5+shot_time*5.))*exp(-absf(i-16)*.19)
			draw_line(Vector2(x,p.y-34-amp),Vector2(x,p.y-34+amp),TEAL,3.)

func _controls(x: float, mid: float) -> void:
	_text("Controls",Vector2(x,mid-266),44,WHITE,true)
	var help := "Select an action, then press a key or button."
	if listening>=0:
		help = "Press a key or button. Esc cancels."
	elif not notice.is_empty():
		help = notice
	_text(help,Vector2(x,mid-234),18,TEAL,true)
	var names := _names()
	for i in names.size():
		var r := rows[i].get_rect()
		var hot := focus_row==i
		var ink := INK if hot or listening==i else WHITE
		draw_rect(r,TEAL if listening==i else GOLD if hot else Color("091d2be6"))
		var origin := r.position+Vector2(19,29)
		_text(names[i],origin,21 if preferences.large else 18,ink,true)
		if i>=Bindings.ACTIONS.size():
			continue
		var action: String = Bindings.ACTIONS[i]
		_text("…" if listening==i else Bindings.label(action),origin+Vector2(230,0),18,ink,true)
		var button := Bindings.label(action,true) if i>=4 else "Stick"
		_text(button,origin+Vector2(396,0),17,ink if hot or listening==i else TEAL,true)
