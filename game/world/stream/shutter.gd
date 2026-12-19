extends Control
var amount := 0.
var reduced := false
var route := ""
var phase := ""
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 50
func _draw() -> void:
	var w := size.x*.5
	var mid := size*.5
	var ink := Color("0c1925")
	var amber := Color("ffbe65")
	if reduced:
		draw_rect(Rect2(Vector2.ZERO,size),Color(ink,amount))
	else:
		for side in [-1.,1.]:
			var edge:float = w+side*w*(1.-amount)
			var left:float = edge-w if side<0. else edge
			draw_rect(Rect2(left,0,w,size.y),ink)
			for i in 7:
				var x:float = edge+side*(24.+i*67.)
				draw_rect(Rect2(x,0,2,size.y),Color("162b3a"))
			draw_rect(Rect2(edge,0,3,size.y),amber)
	if amount<.99: return
	draw_rect(Rect2(0,mid.y-81,size.x,162),ink)
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(0,mid.y-38),"N A C R E     /     L I F T",HORIZONTAL_ALIGNMENT_CENTER,size.x,19,amber)
	draw_string(font,Vector2(0,mid.y+9),route,HORIZONTAL_ALIGNMENT_CENTER,size.x,31,Color.WHITE)
	draw_string(font,Vector2(0,mid.y+56),phase,HORIZONTAL_ALIGNMENT_CENTER,size.x,19,Color("87e0d9"))

