extends Control
const GOLD := Color("ffbc64")
const MINT := Color("72efdc")
const SNOW := Color("edf5f4")
const NIGHT := Color("091827ef")
const DEEP := Color("05101ad2")
var modal := Control.new()
var sheet: VBoxContainer
var first:Button
var page := ""
var host
var director_ref
var heading := ""
var task := ""
var prompt := ""
var stats := ""
var message := ""
var remaining := 0.
var inbox:Array[Array] = []
var entrance := 0.
var urgent := false
var arrow := Vector2.ZERO
var distance := 0.
var touch_items := []
var panel_back:Callable
var icon := ""
var buttons:Array[Button] = []
var large := false
var text_scale := 1.
var input
var transcript:Array[String] = []
var page_key := []
var parts := PackedStringArray()
var part_index := 0
var page_time := 0.
var sound_line := ""
var sound_time := 0.
var sound_cooldown := 0.
var sound_age := 0.
func remember(value:String) -> void:
	if transcript.is_empty() or transcript.back()!=value: transcript.append(value)
	if transcript.size()>40: transcript.pop_front()
func caption(value:String) -> void:
	if not host.preferences.sound_text or (value==sound_line and sound_cooldown>0.): return
	sound_line = value
	sound_age = 0.
	sound_time = 2.4
	sound_cooldown = 4.
	remember(value)
func down_touch(pressed:bool) -> void:
	if input.hold_low and director_ref.mode=="foot": input.low = pressed
	else:
		if not pressed: director_ref.command("Down")
func setup(owner_session,director) -> void:
	director_ref = director
	host = owner_session
	input = host.input
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for token in ["Pause","Map","Pack","ATLAS","Reset","Q","F","Down","Jump","Use"]:
		var btn := Button.new()
		btn.text = token
		btn.add_theme_font_size_override("font_size",18)
		var touch_box := style(NIGHT)
		touch_box.content_margin_left = 4.
		touch_box.content_margin_right = 4.
		btn.add_theme_stylebox_override("normal",touch_box)
		btn.add_theme_color_override("font_color",MINT)
		btn.focus_mode = FOCUS_NONE
		if token=="Down":
			btn.button_down.connect(down_touch.bind(true))
			btn.button_up.connect(down_touch.bind(false))
		else: btn.pressed.connect(director.command.bind(token))
		touch_items.append(btn)
		add_child(btn)
	add_child(modal)
	modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	modal.hide()
	resized.connect(reflow)
	reflow()
	hide()
func reflow() -> void:
	if not OS.has_feature("mobile") or not is_inside_tree(): return
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if safe.size.x<=0 or safe.size.y<=0 or screen.x<=0 or screen.y<=0: return
	var scale_factor := get_viewport_rect().size/Vector2(screen)
	var margins := Vector2(safe.position).max(Vector2(screen-safe.end))*scale_factor
	if offset_left==margins.x and offset_top==margins.y: return
	set_deferred("offset_left",margins.x)
	set_deferred("offset_right",-margins.x)
	set_deferred("offset_top",margins.y)
	set_deferred("offset_bottom",-margins.y)
func style(color:Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(4)
	box.content_margin_left = 22.
	box.content_margin_right = 22.
	return box
func fit_menu(panel:PanelContainer,stack:VBoxContainer,brand:Label,nameplate:Label) -> void:
	var compact := size.y<600. or size.x<760.
	var gap := 6. if compact else 16.
	var half := Vector2(clampf(size.x*.5-gap,1.,428.),clampf(size.y*.5-gap,1.,315.))
	panel.offset_left = -half.x
	panel.offset_right = half.x
	panel.offset_top = -half.y
	panel.offset_bottom = half.y
	stack.add_theme_constant_override("separation",5 if compact else 12)
	brand.visible = size.y>=450.
	brand.custom_minimum_size.y = 26 if compact else 50
	brand.text = "  E X I L E     /     ZERO FRONTIER" if compact else "   E X I L E     /     ZERO FRONTIER                                       NACRE     •     08.61"
	nameplate.add_theme_font_size_override("font_size",(26 if large else 22) if compact else (36 if large else 31))
func display(title:String,subtitle:String,back:Callable) -> void:
	show()
	page = title
	panel_back = back
	large = host.preferences.large
	input.reset(true)
	for node in modal.get_children():
		modal.remove_child(node)
		node.queue_free()
	for node in touch_items: node.hide()
	buttons.clear()
	first = null
	modal.show()
	var shade := ColorRect.new()
	shade.color = Color("04111cca")
	modal.add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style(NIGHT))
	modal.add_child(panel)
	panel.set_anchors_and_offsets_preset(PRESET_CENTER)

	var stack := VBoxContainer.new()
	panel.add_child(stack)
	stack.add_theme_constant_override("separation",12)
	var brand := Label.new()
	brand.text = "   E X I L E     /     ZERO FRONTIER                                       NACRE     •     08.61"
	brand.clip_text = true
	brand.add_theme_color_override("font_color",MINT)
	brand.add_theme_font_size_override("font_size",16)
	brand.custom_minimum_size.y = 50
	stack.add_child(brand)
	var nameplate := Label.new()
	nameplate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nameplate.text = " "+title
	nameplate.add_theme_font_size_override("font_size",36 if large else 31)
	nameplate.add_theme_color_override("font_color",GOLD)
	stack.add_child(nameplate)
	var adapt := fit_menu.bind(panel,stack,brand,nameplate)
	adapt.call()
	resized.connect(adapt)
	panel.tree_exiting.connect(func():
		if resized.is_connected(adapt): resized.disconnect(adapt)
	,CONNECT_ONE_SHOT)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	stack.add_child(scroll)
	sheet = VBoxContainer.new()
	sheet.add_theme_constant_override("separation",8)
	sheet.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(sheet)
	if subtitle!="": copy(subtitle)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 8
	stack.add_child(spacer)
	queue_redraw()
func copy(line:String,color:=SNOW) -> void:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = line
	label.add_theme_color_override("font_color",color)
	label.add_theme_font_size_override("font_size",maxi(int(20*text_scale),24 if large else 20))
	label.custom_minimum_size.y = 42.
	sheet.add_child(label)
func choice(text:String,callback:Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.accessibility_name = text
	btn.focus_mode = FOCUS_ALL
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.custom_minimum_size.y = 58
	btn.add_theme_font_size_override("font_size",maxi(int(20*text_scale),23 if large else 20))
	btn.add_theme_color_override("font_color",SNOW)
	btn.add_theme_color_override("font_hover_color",NIGHT)
	btn.add_theme_color_override("font_focus_color",NIGHT)
	btn.add_theme_color_override("font_pressed_color",NIGHT)
	btn.add_theme_stylebox_override("normal",style(Color("193549")))
	for key in ["hover","pressed","focus"]: btn.add_theme_stylebox_override(key,style(GOLD))
	btn.pressed.connect(callback)
	btn.mouse_entered.connect(hover.bind(btn))
	btn.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	sheet.add_child(btn)
	buttons.append(btn)
	if not first:
		first = btn
		btn.grab_focus()
	return btn
func hover(btn:Button) -> void:
	if not input.pad and not input.touch and btn.is_visible_in_tree(): btn.grab_focus()
func play() -> void:
	page = ""
	show()
	modal.hide()
	input.reset(false)
	input.low = false
	large = host.preferences.large
	queue_redraw()
func clear_notes() -> void:
	sound_time = 0.
	sound_cooldown = 0.
	remaining = 0.
	inbox.clear()
	urgent = false
	message = ""
func note(line:String,time:=3.,priority:=false) -> void:
	if line.is_empty(): return
	var caption_text:String = director_ref.radio.localized(line) if director_ref else line
	if remaining>0. and caption_text==message: return
	if time>=2. or priority: remember(line)
	if priority:
		inbox.clear()
	elif remaining>0. and time>=2.:
		for entry in inbox:
			if entry[0]==line: return
		if inbox.size()==2: inbox.pop_front()
		inbox.append([line,time])
		return
	elif urgent and remaining>0.: return
	urgent = priority
	message = caption_text
	page_key.clear()
	entrance = .18
	remaining = time
func subtitle_page(span:float,available:float,px:int) -> String:
	var key := [span,available,px,message]
	if key!=page_key:
		page_key = key
		part_index = 0
		page_time = 0.
		parts.clear()
		var font := ThemeDB.fallback_font
		var piece := ""
		for word in message.replace("\n"," ").split(" ",false):
			var proposal := word if piece=="" else piece+" "+word
			if piece!="" and font.get_multiline_string_size(proposal,HORIZONTAL_ALIGNMENT_CENTER,span,px).y>available-10.:
				parts.append(piece)
				piece = word
			else: piece = proposal
		if piece!="": parts.append(piece)
		if parts.size()>1: remaining = maxf(remaining,parts.size()*3.)
	if parts.is_empty() or available<ThemeDB.fallback_font.get_height(px)+10.: return ""
	return parts[part_index]
func tick_notes(dt:float) -> void:
	if remaining>0. and parts.size()>1 and not page_key.is_empty():
		page_time += dt
		if page_time>=3. and part_index<parts.size()-1:
			page_time = 0.
			part_index += 1
	if remaining<=0.: sound_time -= dt
	sound_cooldown -= dt
	sound_age += dt
	if sound_age>6.: sound_time = 0.
	remaining -= dt
	entrance = maxf(0.,entrance-dt)
	if remaining<=0. and not inbox.is_empty():
		var item:Array = inbox.pop_front()
		note(item[0],item[1])
func refresh(dt:float,mode:String,target:Vector3,at:Vector3) -> void:
	tick_notes(dt)
	var cam := get_viewport().get_camera_3d()
	if not cam: return
	distance = at.distance_to(target)
	var aim := cam.to_local(target+Vector3.UP*1.6)
	arrow = cam.unproject_position(target+Vector3.UP*1.6)-global_position if aim.z<-.1 else Vector2(size.x if aim.x>0. else 0.,size.y*.55)
	for i in touch_items.size():
		var btn:Button = touch_items[i]
		btn.visible = input.touch and not modal.visible
		if not btn.visible: continue
		btn.size = Vector2(94,58)
		if i<5: btn.position = Vector2(size.x-110-(4-i)*102,16)
		else:
			var x := 16+(9-i)%3*102
			btn.position = Vector2(x if input.mirror else size.x-94-x,size.y-82-floori((9-i)/3.)*66)
	touch_items[5].text = "Recall" if mode=="air" else "Drone"
	if director_ref.quay and director_ref.quay.riding:
		for j in [2,3,5,6,7,8]: touch_items[j].hide()
	if director_ref.vault: touch_items[5].hide()
	touch_items[6].text = "Hint" if director_ref.vault else "Scan"
	touch_items[7].text = ("Stand" if input.low else "Crouch") if mode=="foot" else "Down"
	touch_items[8].text = "Brake" if mode=="drive" else ("Up" if mode=="air" else "Jump")
	queue_redraw()
func line(at:Vector2,value:String,px:int,tone:=SNOW,width:=-1.,center:=false) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,width,px,tone)
func block(pos:Vector2,value:String,px:int,width:float,tone:Color,center:=false,above:=false,bg:=Color.TRANSPARENT) -> float:
	var font := ThemeDB.fallback_font
	var align := HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	var height := ceilf(font.get_multiline_string_size(value,align,width,px).y)+10.
	if above: pos.y -= height
	if bg.a>0.: draw_rect(Rect2(pos-Vector2(12,0),Vector2(width+24,height)),bg)
	draw_multiline_string(font,pos+Vector2(0,5.+font.get_ascent(px)),value,align,width,px,-1,tone)
	return height
func _draw() -> void:
	if modal.visible: return
	var px := maxi(int(19*text_scale),23 if large else 19)
	var width := minf(size.x-minf(574.,size.x*.46) if input.touch else size.x-84.,650.*text_scale)
	var y := 20.
	y += block(Vector2(36,y),heading,px-2,width,MINT,false,false,NIGHT)
	y += block(Vector2(36,y),task,px+2,width,SNOW,false,false,NIGHT)
	draw_rect(Rect2(24,20,4,y-20.),GOLD)
	if stats!="": y += block(Vector2(36,y+4.),stats,px-1,width,GOLD,false,false,DEEP)+4.
	preload("res://dawn/display.gd").draw(self,director_ref)
	if not (director_ref.lift and director_ref.lift.tracked and distance<1.6):
		var mark := arrow.clamp(Vector2(44,y+18.),size-Vector2(44,140))
		draw_circle(mark,14.,NIGHT)
		draw_polyline(PackedVector2Array([mark+Vector2(0,-9),mark+Vector2(8,0),mark+Vector2(0,9),mark+Vector2(-8,0),mark+Vector2(0,-9)]),GOLD,3.,true)
		if mark.x<46 or mark.x>size.x-46:
			var side := 1 if mark.x>size.x*.5 else -1
			draw_line(mark+Vector2(13*side,0),mark+Vector2(23*side,0),GOLD,3.)
		draw_rect(Rect2(mark+Vector2(-35,16),Vector2(70,26)),DEEP)
		line(mark+Vector2(-35,36),"%d m"%ceili(distance),17,SNOW,70.,true)
	var bottom := size.y-(164 if input.touch else 45)
	var span := minf(size.x-84.,776.*text_scale)
	if prompt!="":
		bottom -= block(Vector2((size.x-span)*.5,bottom),prompt,px,span,MINT,true,true,NIGHT)+6.
	if not input.touch:
		var help:String = director_ref.shortcuts.legend(input.pad,director_ref.vault!=null)
		if director_ref.quay and director_ref.quay.riding: help = "Pause   /   Dispatch   /   Use to skip"

		draw_rect(Rect2(0,size.y-39,size.x,39),DEEP)
		line(Vector2(0,size.y-14),help,17,SNOW,size.x,true)
	if sound_time>0. and host.preferences.sound_text and remaining<=0.:
		block(Vector2((size.x-span)*.5,bottom),sound_line,px,span,GOLD,true,true,NIGHT)
	if remaining>0.:
		var rise := 0. if director_ref.feedback.reduced else 12.*pow(entrance/.18,2.)
		var subtitle_px := maxi(24,roundi(24.*text_scale))
		var available := bottom-y-14.
		var body := subtitle_page(span,available,subtitle_px)
		if not body.is_empty(): block(Vector2((size.x-span)*.5,bottom+rise),body,subtitle_px,span,GOLD if urgent else SNOW,true,true,NIGHT)
	if input.touch and input.move_id<0:
		var stick := Vector2(size.x-138. if input.mirror else 138.,size.y-108.)
		draw_circle(stick,74.,Color("14334c67"))
		draw_circle(stick,74.,Color("b1ded9bb"),false,2.,true)
		draw_circle(stick,21.,Color("a0e6dfab"))
	if input.move_id>=0:
		draw_circle(input.origin,84.,Color("183b5677"))
		draw_circle(input.origin+input.axis*76.,23.,MINT)
