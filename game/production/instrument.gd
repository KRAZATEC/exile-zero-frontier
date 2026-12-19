extends Control
# Static traces and labelled topology remain legible with reduced motion and without colour.
const INK := Color("06131f")
const GRID := Color("23425a")
const TEAL := Color("72efdc")
const GOLD := Color("ffbc64")
const WHITE := Color("edf5f4")
var interval := 0
var route := ""
func _init(choice:="",trial:=0) -> void:
	route = choice
	interval = trial
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 176. if route.is_empty() else 215.
func select(seconds:int) -> void:
	interval = seconds
	queue_redraw()
func label(p:Vector2,value:String,color:Color,span:=116.) -> void:
	draw_string(ThemeDB.fallback_font,p-Vector2(span*.5,0),value,HORIZONTAL_ALIGNMENT_CENTER,span,19,color)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if route!="":
		network()
		return
	var step := (size.x-76.)/30.
	for i in 31:
		var x := 38.+i*step
		draw_line(Vector2(x,17),Vector2(x,137),GRID,2. if i%5==0 else 1.)
		if i%5==0: label(Vector2(x,161),str(i)+" s",WHITE)
	for y in [49,84,119]: draw_line(Vector2(24,y),Vector2(size.x-24,y),GRID)
	var trace := PackedVector2Array()
	for j in 601:
		var t := j/20.
		var value := 0.
		for peak in [3.,14.,25.]:
			var d:float = t-peak
			value += exp(-5.*d*d)*cos(5.*d)
		trace.append(Vector2(38.+t*step,84.-45.*value))
	draw_polyline(trace,TEAL,3.,true)
	for i in 3:
		var t := 3+11*i
		label(Vector2(38.+t*step,29),["A","B","C"][i]+"   "+str(t)+" s",TEAL)
	if interval>0:
		for t in range(3,31,interval):
			var x := 38.+t*step
			draw_dashed_line(Vector2(x,38),Vector2(x,126),GOLD,2.,6.)
			draw_rect(Rect2(x-4,123,8,8),GOLD)
func network() -> void:
	var high := route=="Ridge"
	var names := ["Frost","High workshop","Haven","Ferry","Clinic"] if high else ["Haven","Tram","Quay homes","Clinic","Dry basin"]
	var points := [Vector2(.15,.22),Vector2(.5,.22),Vector2(.85,.22),Vector2(.5,.69),Vector2(.85,.69)]
	var links := [[0,1],[1,2],[1,3],[3,4]] if high else [[0,1],[1,2],[1,3],[3,4],[2,4]]
	for link in links:
		var a:Vector2 = points[link[0]]*size
		var b:Vector2 = points[link[1]]*size
		if high and link[0]==3: draw_dashed_line(a,b,TEAL,4.,10.)
		else: draw_line(a,b,TEAL,4.)
	for i in points.size():
		var p:Vector2 = points[i]*size
		var pump:bool = names[i] in ["High workshop","Dry basin"]
		draw_circle(p,13.,INK)
		if pump: draw_rect(Rect2(p-Vector2.ONE*9.,Vector2.ONE*18.),GOLD)
		else: draw_circle(p,8.,TEAL)
		draw_rect(Rect2(p+Vector2(-85,16),Vector2(170,31)),INK)
		label(p+Vector2(0,38),names[i],GOLD if pump else WHITE,177.)

