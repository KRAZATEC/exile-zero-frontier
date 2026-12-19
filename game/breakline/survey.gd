extends Control
# Project the exact before/after mask along depth and across the selected column.
var cells := []
func configure(before,after,point:Vector3i) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 146
	cells.clear()
	for side in 2:
		for col in (4 if side else 5):
			for y in 8:
				var cleared := false
				var ore := false
				var left := false
				for depth in (3 if side else 4):
					var p := Vector3i(point.x+depth-1,y,col) if side else Vector3i(point.x+col-2,y,depth)
					if after.solid(p): left = true
					elif before.solid(p):
						cleared = true
						if p in before.VEINS: ore = true
				cells.append([col,7-y,cleared,ore,left,side])
	queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("0c2133"))
	var font := ThemeDB.fallback_font
	var gap := minf(124.,size.x*.25)
	for cell in cells:
		var at := Vector2(17+cell[0]*13+gap*cell[5],34+cell[1]*13)
		var ink := Color("496478") if cell[4] else Color("142e41")
		draw_rect(Rect2(at,Vector2(11,11)),Color("66e1db") if cell[2] else ink)
		if cell[3]:
			draw_circle(at+Vector2(5.5,5.5),5.,Color("562614"))
			draw_circle(at+Vector2(5.5,5.5),3.4,Color("ffbd48"))
	draw_string(font,Vector2(16,23),"Front",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	draw_string(font,Vector2(gap+16,23),"Depth",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	for i in 3:
		draw_string(font,Vector2(2.*gap+9,49+i*31),["Cyan   /   Cut area","Dot   /   Ore","1 square   /   0.5 m"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,17,[Color("66e1db"),Color("ffbf66"),Color.WHITE][i])

