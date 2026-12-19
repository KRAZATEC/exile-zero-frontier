extends Control

signal pause_requested
signal use_requested
signal restart_requested
signal menu_requested
signal jump_requested
signal crouch_requested

const Route = preload("res://world/route.gd")
const Objective = preload("res://core/objective.gd")
const Rig = preload("res://actors/player/rig.gd")
const Router = preload("res://core/input_router.gd")
const ICE := Color("77f5e5")
const GOLD := Color("ffaf54")
const PAPER := Color("fffaee")
const NIGHT := Color("0a1b28e9")
const FAINT := Color("adbec4")
var font := ThemeDB.fallback_font
var bold := FontVariation.new()
var input: Router
var mission: Objective
var camera: Rig
var p := Vector2.ZERO
var time := 0.
var path := 0.
var blocked := false
var finished := false
var large := false
var detour := -1
var bridge_goal := Vector2.ZERO
var prompt := false
const Ascent = preload("res://world/ascent.gd")
var course: Ascent
var action := ""
var progress := -1.
var primary := Button.new()
var secondary := Button.new()
var use_button := Button.new()
var pause_button := Button.new()
var menu_button := Button.new()
var jump_button := Button.new()
var crouch_button := Button.new()
var message := ""
var remaining := 0.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bold.base_font = font
	bold.variation_embolden = .65
	for button in [primary,secondary,use_button,pause_button,menu_button,jump_button,crouch_button]:
		add_child(button)
		button.hide()
		button.add_theme_font_override("font",bold)
		button.add_theme_font_size_override("font_size",18)
		for state in ["normal","hover","pressed","focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color = NIGHT
			style.set_corner_radius_all(5)
			if button == primary or button == use_button:
				style.bg_color = ICE if button == primary else GOLD
			if state == "focus" or state=="hover":
				style.border_color = PAPER
				style.set_border_width_all(2)
			button.add_theme_stylebox_override(state,style)
		for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
			button.add_theme_color_override(state,Color("0c202a") if button==primary or button==use_button else PAPER)
	primary.pressed.connect(_primary)
	secondary.pressed.connect(_secondary)
	use_button.button_down.connect(func() -> void: use_requested.emit())
	pause_button.pressed.connect(func() -> void: pause_requested.emit())
	menu_button.text = "Main menu"
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	jump_button.text = "Jump"
	jump_button.button_down.connect(func() -> void: jump_requested.emit())
	crouch_button.button_down.connect(func() -> void: crouch_requested.emit())
	jump_button.focus_mode = Control.FOCUS_NONE
	crouch_button.focus_mode = Control.FOCUS_NONE
	pause_button.text = "Ⅱ"
	pause_button.focus_mode = Control.FOCUS_NONE
	use_button.focus_mode = Control.FOCUS_NONE
	primary.focus_neighbor_bottom = primary.get_path_to(secondary)
	secondary.focus_neighbor_top = secondary.get_path_to(primary)
	secondary.focus_neighbor_bottom = secondary.get_path_to(menu_button)
	menu_button.focus_neighbor_top = menu_button.get_path_to(secondary)

func _primary() -> void:
	if finished:
		restart_requested.emit()
	else:
		pause_requested.emit()

func _secondary() -> void:
	if finished:
		menu_requested.emit()
	else:
		restart_requested.emit()

func modal(show_panel: bool, complete: bool, seconds: float, meters: float) -> void:
	blocked = show_panel
	finished = complete
	time = seconds
	path = meters
	primary.visible = blocked
	secondary.visible = blocked
	menu_button.visible = blocked and not complete
	primary.text = "Restart" if finished else "Resume"
	secondary.text = "Main menu" if finished else "Restart"
	if blocked:
		primary.grab_focus()
	queue_redraw()

func announce(text: String, duration: float) -> void:
	message = text
	remaining = duration

func refresh(router: Router, objective: Objective, rig: Rig, at: Vector2, nearby: bool, seconds: float) -> void:
	input = router
	mission = objective
	camera = rig
	p = at
	prompt = not action.is_empty() or nearby
	time = seconds
	queue_redraw()

func _text(s: String, at: Vector2, px: int, tint := PAPER, centered := false, heavy := false) -> void:
	var face: Font = bold if heavy else font
	if centered:
		at.x -= face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	draw_string(face,at.round()+Vector2(0,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("081923aa"))
	draw_string(face,at.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func _panel(rect: Rect2, color := NIGHT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	draw_style_box(style,rect)

func _fork(c: Vector2, color: Color, s: float) -> void:
	draw_polyline(PackedVector2Array([c+Vector2(-10,-13)*s,c+Vector2(-10,0)*s,c+Vector2(0,8)*s,c+Vector2(10,0)*s,c+Vector2(10,-13)*s]),color,3.*s,true)
	draw_line(c+Vector2(0,7)*s,c+Vector2(0,15)*s,color,3.*s,true)
	draw_circle(c-Vector2(0,6)*s,3.*s,PAPER,true,-1.,true)

func _draw() -> void:
	if not mission:
		return
	var w := size.x
	var h := size.y
	var accent := ICE if mission.phase != Objective.Phase.SEEK else GOLD
	var mult := 2 if large else 1
	var inset := 32.
	jump_button.visible = input.touch and not blocked and mission.phase != Objective.Phase.COMPLETE
	crouch_button.visible = jump_button.visible
	crouch_button.text = "Stand" if input.low else "Duck"
	jump_button.position = Vector2(32 if input.mirror else w-132,h-103)
	crouch_button.position = Vector2(148 if input.mirror else w-248,h-103)
	jump_button.size = Vector2(100,68)
	crouch_button.size = jump_button.size
	pause_button.visible = jump_button.visible
	pause_button.position = Vector2(w-104,32)
	pause_button.size = Vector2(70,65)
	use_button.visible = prompt and not blocked
	use_button.text = action if input.touch else ("%s    %s"%[input.label("use"),action])
	use_button.add_theme_font_size_override("font_size",18*mult)
	use_button.size = Vector2(268,60)*mult
	use_button.position = Vector2(54 if input.mirror else w-use_button.size.x-54,h-use_button.size.y-121) if input.touch else Vector2(w*.5-use_button.size.x*.5,h*.82)
	if blocked:
		_draw_modal(mult)
		return
	var panel_w := 396.*mult
	_panel(Rect2(inset,inset,panel_w,78*mult))
	draw_rect(Rect2(inset,inset+12,3,78*mult-24),accent)
	_fork(Vector2(inset,inset)+Vector2(33,38)*mult,accent,mult)
	_text("HAVEN ASCENT    /    %02d   OF   05"%mini(course.stage+1,5) if course else "THE LOST BEACON",Vector2(inset,inset)+Vector2(64,29)*mult,14*mult,accent,false,true)
	_text(course.instruction() if course else mission.instruction(),Vector2(inset,inset)+Vector2(64,56)*mult,17*mult,PAPER)
	if not large:
		_compass(Vector2(w*.5,56))
	if not input.touch and mission.phase != Objective.Phase.COMPLETE:
		_panel(Rect2(w-135,32,103,36),Color("0a1b28ba"))
		_text("☰   Pause" if input.pad else "Esc    Pause",Vector2(w-83,56),15,PAPER,true)
	if course and mission.phase!=Objective.Phase.COMPLETE:
		_trial_guide()
	elif not prompt and progress<0. and mission.phase!=Objective.Phase.COMPLETE:
		_marker(accent)
	if progress>=0.:
		var strip := Vector2(w*.5-115,h*.78)
		draw_rect(Rect2(strip-Vector2(2,2),Vector2(234,10)),NIGHT)
		draw_rect(Rect2(strip,Vector2(230*progress,6)),ICE)
		if not course and detour>=0 and action=="Let go":
			var guide := "Push up or down to climb" if input.touch or input.pad else "%s   Climb up      %s   Climb down"%[input.label("forward"),input.label("back")]
			_panel(Rect2(strip-Vector2(42,55),Vector2(314,40)))
			_text(guide,strip+Vector2(115,-29),18,PAPER,true,true)
		elif not course and detour<0:
			_text("Securing module",strip+Vector2(115,-13),18,PAPER,true,true)
	if remaining > 0. and not prompt:
		var px := 26 if large else 18
		var width := bold.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+52.
		_panel(Rect2(w*.5-width*.5,h-130,width,57))
		_text(message,Vector2(w*.5,h-94),px,ICE,true,true)
	if input.touch and mission.phase != Objective.Phase.COMPLETE:
		var base := input.origin if input.move_id>=0 else Vector2(w-148 if input.mirror else 148,h-140)
		draw_circle(base,84,Color("091b304d"))
		draw_circle(base,84,Color("ffffffaa"),false,2.,true)
		draw_circle(base+input.axis*65,31,Color("ffffff99"),true,-1.,true)
		if time<7. and remaining<=0.:
			_text("Drag to look",Vector2(179 if input.mirror else w-179,h-141),19,PAPER,true,true)
	elif not course and not prompt and remaining<=0. and time < 8.:
		var keys := "".join([input.label("forward"),input.label("west"),input.label("back"),input.label("east")])
		var tip := "%s  Move    /    Mouse  Look    /    %s  Sprint    /    %s  Jump    /    %s  Crouch"%[keys,input.label("sprint"),input.label("jump"),input.label("crouch")]
		if input.pad:
			tip = "Left stick   Move     /     Right stick   Look     /     %s   Jump     /     %s   Crouch"%[input.label("jump"),input.label("crouch")]
		_panel(Rect2(w*.5-351,h-78,702,44),Color("0a1b28cf"))
		_text(tip,Vector2(w*.5,h-50),16,PAPER,true)

func _clock() -> void:
	var ms := roundi(time*1000.)
	var pos := Vector2(32.,199. if large else 117.)
	var big := 26 if large else 21
	var wide := 350. if large else 299.
	_panel(Rect2(pos,Vector2(wide,67.)))
	var best := "BEST   "+course.stamp(course.best[4]) if course.best.size()==5 else "GOLD   00:14.00"
	var info := best if course.running else "MOVE TO START"
	var ink := FAINT
	if course.checkpoint_ms>0 and ms-course.checkpoint_ms<2200:
		if course.best.size()==5:
			info = "%+.2f s"%(course.delta_ms/1000.)
			ink = ICE if course.delta_ms<=0 else GOLD
		else:
			info = "SPLIT   "+course.stamp(course.checkpoint_ms)
			ink = ICE
	_text(course.stamp(ms),pos+Vector2(17,31),big,PAPER,false,true)
	_text(info,pos+Vector2(wide*.693,30),17 if large else 15,ink,true,true)
	for i in 5:
		var dx := (wide-30.)/5.
		draw_rect(Rect2(pos+Vector2(16+i*dx,46),Vector2(dx-4.,6)),ICE if i<course.stage else GOLD if i==course.stage else Color("395465"))

func _trial_guide() -> void:
	_clock()
	var w := size.x
	var h := size.y
	var marked := course.marker()
	var delta := Route.flat(marked)-p
	var angle := wrapf(camera.yaw-Route.heading(delta),-PI,PI)
	var x := w*.5+clampf(tan(clampf(angle,-1.22,1.22))*h*.74,116.-w*.5,w*.5-116.)
	if progress<0. and not prompt and delta.length()>1.85:
		var center := Vector2(x,236. if large else 161.)
		_panel(Rect2(center-Vector2(49,21),Vector2(98,39)))
		_text("%d m"%ceili(delta.length()-.001),center+Vector2(0,6),18,PAPER,true,true)
		var pointer := Vector2(signf(angle),0) if absf(angle)>.8 else Vector2.DOWN
		var side := pointer.orthogonal()
		var edge := center+pointer*(56. if pointer.x!=0. else 25.)
		draw_colored_polygon(PackedVector2Array([edge+side*10,edge-side*10,edge+pointer*12]),GOLD)
	if remaining>0. or (prompt and progress<0.):
		return
	var msg := ""
	if course.stage<2 and progress<0. and not input.low:
		msg = "Move forward to the orange rail"
		if not input.touch and not input.pad:
			msg = "Hold %s to move to the orange rail"%input.label("forward")
	elif course.stage==2:
		msg = "Stay low until you clear the shutter" if input.low else ("Tap Duck to go under" if input.touch else "%s    Crouch"%input.label("crouch"))
	elif course.stage!=2 and input.low:
		msg = "Stand" if input.touch else "%s    Stand"%input.label("crouch")
	if progress>=0. and action=="Let go":
		msg = "Push up or down to climb" if input.touch or input.pad else "%s    Climb up          %s    Climb down"%[input.label("forward"),input.label("back")]
	if msg.is_empty():
		return
	var y := h-56. if progress<0. else h*.78-39.
	var width := bold.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+46
	_panel(Rect2((w-width)*.5,y-24,width,45))
	_text(msg,Vector2(w*.5,y+5),18,PAPER,true,true)

func _compass(c: Vector2) -> void:
	var degrees := fposmod(-rad_to_deg(camera.yaw),360.)
	for k in range(-6,7):
		var tick := roundi(degrees/10.)+k
		var x := (tick*10.-degrees)*2.68
		if absf(x) > 146:
			continue
		var at := c+Vector2(x,0.)
		if tick%9==0:
			_text(["N","E","S","W"][posmod(tick/9,4)],at,16,PAPER,true,true)
		else:
			draw_line(at,at-Vector2(0,5 if tick%3 else 10),Color("09212e88"),4.)
			draw_line(at,at-Vector2(0,5 if tick%3 else 10),PAPER,1.4)
	draw_colored_polygon(PackedVector2Array([c+Vector2(-5,6),c+Vector2(5,6),c+Vector2(0,12)]),PAPER)

func _marker(color: Color) -> void:
	var returning := mission.phase != Objective.Phase.SEEK
	var id := Route.waypoint(p,returning)
	var goal: Vector2 = Route.HOMEWARD[id] if returning else Route.POINTS[id]
	if detour>=0:
		goal = bridge_goal
	var dist := goal.distance_to(p)
	var angle := wrapf(camera.yaw-Route.heading(goal-p),-PI,PI)
	var dx := tan(clampf(angle,-1.24,1.24))*size.y*.5/tan(deg_to_rad(34))
	var lim := size.x*.5-124.
	var x := size.x*.5+clampf(dx,-lim,lim)
	var y := clampf(size.y*(.22-.3*camera.pitch),128.,size.y*.54)
	if large:
		y = maxf(y,226.)
	if (id==Route.LAST or (returning and id==2)) and dist<26.:
		y = size.y*.146 if not large else 236.
	var c := Vector2(x,y)
	if absf(dx)>lim:
		y = size.y*.46
		c.y = y
		var v := Vector2(signf(dx),0)
		draw_colored_polygon(PackedVector2Array([c+v*35,c+v*21+Vector2(0,8),c+v*21-Vector2(0,8)]),color)
	var label := "%s    %d m"%[Route.DIRECT_NAMES[id] if returning else Route.NAMES[id],ceili(dist)]
	if detour>=0:
		label = "%s    %d m"%[["Vault shortcut","Service ladder","Cross the deck","Descend here","East pass"][detour],ceili(dist)]
		if detour==0 and dist<2.:
			label = "Stand and face the rail"
		if detour==1 and dist<2.:
			label = "Face the ladder"
		if detour==3 and dist<1.6:
			label = "Face the edge to descend"
	elif dist<=2. and id==Route.LAST:
		label = "Face the module"
	var px := 21 if large else 15
	var width := bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+24.
	c.x = clampf(c.x,width*.5+16.,size.x-width*.5-16.)
	_panel(Rect2(c.x-width*.5,c.y+20,width,px+14),Color("0d202de0"))
	_text(label,c+Vector2(0,px+24),px,PAPER,true,true)
	var points := PackedVector2Array([c-Vector2(0,12),c+Vector2(12,0),c+Vector2(0,12),c-Vector2(12,0),c-Vector2(0,12)])
	draw_colored_polygon(points, NIGHT)
	draw_polyline(points,color,2.6,true)
	draw_circle(c,3.6,color)

func _trial_result(c: Vector2,mult: int) -> void:
	var accent := [GOLD,Color("cadfea"),Color("ff9667")][["GOLD","SILVER","BRONZE"].find(course.rank_name())] as Color
	var size_x := 582. if mult==1 else 690.
	var x := c.x-size_x*.5
	var y := c.y-291.
	_panel(Rect2(x,y,size_x,582),Color("071a28f6"))
	draw_rect(Rect2(x,y,size_x,4),accent)
	_fork(Vector2(x+48,y+43),accent,1.05)
	_text("HAVEN ASCENT     /     "+course.rank_name(),Vector2(x+83,y+50),18*mult if mult==1 else 24,accent,false,true)
	_text(course.stamp(course.splits[4]),Vector2(c.x,y+120),55,PAPER,true,true)
	var line := "NEW PERSONAL BEST" if course.new_best else "BEST    "+course.stamp(course.best[4])
	_text(line,Vector2(c.x,y+153),19,ICE,true,true)
	var names := ["Low vault","High vault","Shutter","Ladder","Summit"]
	for i in 5:
		var cy := y+203.+39.*i
		var px := 18 if mult==1 else 22
		draw_rect(Rect2(x+39,cy-26,size_x-78,1),Color("35525d"))
		_text(names[i],Vector2(x+50,cy),px,PAPER,false,true)
		_text(course.stamp(course.splits[i]),Vector2(c.x+21,cy),px,PAPER,true)
		var change := course.splits[i]-course.best[i] if course.best.size()==5 else 0
		var split := "%+.2f s"%(change/1000.) if course.best.size()==5 else "—"
		_text(split,Vector2(x+size_x-107,cy),px,GOLD if change>0 else ICE,true)
	_text("Gold   ≤ 14 s        /        Silver   ≤ 20 s",Vector2(c.x,y+409),17,FAINT,true)
	for button in [primary,secondary]:
		button.size = Vector2(size_x-82.,55)
		button.add_theme_font_size_override("font_size",19 if mult==1 else 23)
		button.position = Vector2(x+41.,y+(435. if button==primary else 501.))

func _draw_modal(mult: int) -> void:
	var c := size*.5
	draw_rect(Rect2(Vector2.ZERO,size),Color("04121f68"))
	if course and finished and course.splits.size()==5:
		_trial_result(c,mult)
		return
	var wide := 556. if mult==1 else 902.
	_panel(Rect2(c.x-wide*.5,c.y-204,wide,408 if finished else 476),NIGHT)
	var accent := ICE if finished else GOLD
	_fork(c-Vector2(0,153),accent,1.28)
	_text(("HAVEN ASCENT     /     " if course else "THE LOST BEACON     /     ") + ("COMPLETE" if finished else "PAUSED"),c-Vector2(0,107),16*mult,accent,true,true)
	_text(("Summit reached" if course else "Haven is online") if finished else "Expedition paused",c-Vector2(0,40),29*mult,PAPER,true,true)
	var detail := "%d m walked     /     %02d:%02d elapsed"%[roundi(path),int(time)/60,int(time)%60] if finished else (course.instruction() if course else mission.instruction())
	_text(detail,c+Vector2(0,8),18*mult,PAPER,true)
	for button in [primary,secondary,menu_button]:
		button.add_theme_font_size_override("font_size",18*mult)
		button.size = Vector2(292*mult,60)
		button.position = c+Vector2(-146*mult,46 if button==primary else (116 if button==secondary else 186))
