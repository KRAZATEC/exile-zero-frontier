extends Control
# The text readout above this diagram carries the same state for non-colour play.
const BED := Color("06111e")
const TRACK := Color("324861")
const TEXT := Color("e2edf0")
const SIGNAL := Color("73f3d1")
var zone:int
var stage:int
var state:int
var sequence:String
var strip:String
var water:Array
var tint:Color
func setup(v) -> void:
	zone = v.zone
	stage = v.stage
	state = v.state
	sequence = v.sequence
	water = v.water.duplicate()
	strip = v.TONES[stage]
	tint = v.ACCENT[zone]
	custom_minimum_size = Vector2(0,110)
	mouse_filter = MOUSE_FILTER_IGNORE
func caption(p:Vector2,s:String,col:Color=TEXT) -> void:
	draw_string(ThemeDB.fallback_font,p-Vector2(55,-6),s,HORIZONTAL_ALIGNMENT_CENTER,110,17,col)
func _draw() -> void:
	var w := size.x
	var center := size*.5
	draw_rect(Rect2(Vector2.ZERO,size),BED)
	for i in range(10,int(w),12):
		draw_line(Vector2(i,0),Vector2(i,7 if i%60==10 else 3),TRACK,1.)
	match zone:
		1:
			var mass := 0
			for i in 4:
				var enabled := state&(1<<i)!=0
				var kg:int = [2,3,5,9][i]
				if enabled: mass += kg
				var x := w*(.12+i*.138)
				draw_arc(Vector2(x,44),10,PI,2*PI,24,tint if enabled else TRACK,4,true)
				draw_rect(Rect2(x-29,44-kg,58,33+kg),tint if enabled else TRACK)
				caption(Vector2(x,59),str(kg),BED if enabled else TEXT)
			var target:int = [7,12,16][stage]
			var tilt := clampf((mass-target)*.06,-.42,.42)
			var p := Vector2(w*.79,56)
			draw_line(p,p+Vector2(0,32),TEXT,4.)
			draw_line(p+Vector2(-17,32),p+Vector2(17,32),TEXT,3.)
			var arm := Vector2(w*.135,0).rotated(-tilt)
			draw_line(p-arm,p+arm,SIGNAL,4.,true)
			draw_circle(p,6.,TEXT)
			caption(p-arm-Vector2(0,17),str(mass))
			caption(p+arm-Vector2(0,17),str(target),tint)
		2:
			for y in [31,63]:
				draw_line(Vector2(20,y),Vector2(w-20,y),TRACK,1.5,true)
			for i in strip.length():
				var x := w*(i+1.)/(strip.length()+1.)
				var y := 31. if strip[i]=="H" else 63.
				var col := SIGNAL if i<sequence.length() else tint
				draw_circle(Vector2(x,y),10,col,i<sequence.length(),2.,true)
				caption(Vector2(x,90),strip[i],col)
				if i==sequence.length(): draw_line(Vector2(x-17,103),Vector2(x+17,103),SIGNAL,3.)
		3:
			draw_line(Vector2(w*.14,47),Vector2(w*.86,47),TRACK,12.)
			for i in 4:
				var p := Vector2(w*(.14+i*.24),47)
				var active := state&(1<<i)!=0
				draw_circle(p,34,BED)
				draw_arc(p,31,0,TAU,64,SIGNAL if active else TRACK,3.,true)
				for k in 6:
					var n := Vector2.RIGHT.rotated(k*PI/3.+(.32 if active else 0.))
					draw_line(p+n*7,p+n*23+n.orthogonal()*5,SIGNAL if active else TRACK,8.,true)
				draw_circle(p,6,tint)
				caption(p+Vector2(0,47),str(i+1))
		4:
			for i in 3:
				var cap:int = [8,5,3][i]
				var h := cap*9.
				var x := w*(.2+.3*i)
				var width := w*.16
				draw_rect(Rect2(x-width*.5,86-h,width,h),TRACK)
				draw_rect(Rect2(x-width*.5,86-water[i]*9,width,water[i]*9),tint)
				for j in cap: draw_line(Vector2(x-width*.5,86-j*9),Vector2(x-width*.5+12,86-j*9),BED,2.)
				caption(Vector2(x,96),["A","B","C"][i])
		5:
			for i in 8:
				var p := center+Vector2(w*.31*sin(i*PI/4.),-39.*cos(i*PI/4.))
				if i==state:
					draw_line(center,p.lerp(center,.18),tint,3.,true)
					draw_rect(Rect2(p-Vector2(24,13),Vector2(48,26)),tint)
				caption(p,["N","NE","E","SE","S","SW","W","NW"][i],BED if i==state else TEXT)
			draw_circle(center,7,SIGNAL)

