extends Control
const Z := ["Haven","Iron","Echo","Deepcore","Flood","Frost"]
const LAND := [Vector2(108,163),Vector2(206,202),Vector2(335,142),Vector2(459,226),Vector2(548,111),Vector2(674,52)]
const EDGES := [[0,1],[1,2],[2,3],[2,4],[3,4],[3,5],[4,5]]
const INK := Color("0c2032")
const FAINT := Color("365266")
const MINT := Color("60eee2")
const GOLD := Color("ffb957")
var stops := []
var known := []
var here := 0
var chosen := 0
var watch := -1
var pan := Vector2.ZERO
var zoom := 1.
var start := Vector2.ZERO
var pins := {}
signal selected(zone:int)
func init(book,zone:int) -> void:
	custom_minimum_size.y = 288.
	here = zone
	if book.d.has("watch_call"): watch = book.ZONE[book.d.watch_call]
	chosen = zone
	for i in 6:
		stops.append(i==0 or book.has("stop"+str(i)))
		known.append(i==0 or book.done([1,1,2,4,4,8][i]))
	if not book.done(6): known[5] = false
	tooltip_text = "Drag the map or scroll to zoom"
func _point(p:Vector2) -> Vector2:
	return (p-Vector2(390,144))*zoom+size*.5+pan
func _draw() -> void:
	clip_contents = true
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	for j in 23:
		var from := Vector2((j*40+int(pan.x))%880,0)
		draw_line(from,from+Vector2(0,size.y),Color("1b3548"))
	for j in 9:
		var from := Vector2(0,(j*40+int(pan.y))%320)
		draw_line(from,from+Vector2(size.x,0),Color("1b3548"))
	for pair in EDGES:
		var a := _point(LAND[pair[0]])
		var b := _point(LAND[pair[1]])
		if stops[pair[0]] and stops[pair[1]]: draw_line(a,b,MINT,3.,true)
		else: draw_dashed_line(a,b,FAINT,2.,6.)
	for i in 6:
		var p := _point(LAND[i])
		var tint := GOLD if i==chosen else (MINT if stops[i] else Color("94aabd"))
		draw_circle(p,12.,INK)
		draw_circle(p,10.,tint,false,2.,true)
		if i==watch:
			draw_arc(p,17.,0,TAU,32,GOLD,2.,true)
			draw_string(ThemeDB.fallback_font,p+Vector2(-50,-22),"PINNED",HORIZONTAL_ALIGNMENT_CENTER,100,16,GOLD)
		if i==here: draw_circle(p,5.,GOLD)
		var label:String = Z[i] if known[i] else "?"
		draw_string(ThemeDB.fallback_font,p+Vector2(-60,32),label,HORIZONTAL_ALIGNMENT_CENTER,120,17,tint)
	draw_string(ThemeDB.fallback_font,Vector2(14,25),"N   ↑      NACRE     /     TRANSIT",HORIZONTAL_ALIGNMENT_LEFT,-1,15,MINT)
func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		zoom = clampf(zoom+(.1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -.1),.76,2.)
	elif event is InputEventMouseMotion and event.button_mask==MOUSE_BUTTON_MASK_LEFT:
		pan = (pan+event.relative).clamp(-size*.5,size*.5)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed: start = event.position
		elif start.distance_to(event.position)<10.:
			for i in 6:
				if event.position.distance_to(_point(LAND[i]))<32.:
					chosen = i
					selected.emit(i)
	elif event is InputEventScreenDrag:
		if pins.has(event.index) and pins.size()==2:
			var other:Vector2 = pins[pins.keys()[0] if pins.keys()[0]!=event.index else pins.keys()[1]]
			zoom = clampf(zoom*other.distance_to(event.position)/maxf(1.,other.distance_to(pins[event.index])),.76,2.)
		else: pan = (pan+event.relative).clamp(-size*.5,size*.5)
		pins[event.index] = event.position
	elif event is InputEventScreenTouch:
		if event.pressed: pins[event.index] = event.position
		else:
			pins.erase(event.index)
			if pins.is_empty():
				for i in 6:
					if event.position.distance_to(_point(LAND[i]))<32.:
						chosen = i
						selected.emit(i)
	queue_redraw()
	accept_event()
