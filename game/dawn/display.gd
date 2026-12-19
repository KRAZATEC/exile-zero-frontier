extends RefCounted
const INK := Color("081522e8")
const GRID := Color("3a5566")
const TEXT := Color("f6f1de")
const MINT := Color("5af1dc")
const AMBER := Color("ffb452")
const RED := Color("ff795b")
const HALF := Vector2(.5,.5)
static func label(ui,point:Vector2,word:String,size:int,tone:Color,width:float) -> void:
	ui.line(point-Vector2.RIGHT*width*.5,word,size,tone,width,true)
static func bar(ui,p:Vector2,charge:float,limit:float,reserve:=0.) -> void:
	ui.draw_rect(Rect2(p,Vector2(146,6)),GRID)
	ui.draw_rect(Rect2(p,Vector2(146.*clampf(charge/limit,0.,1.),6)),RED if charge<=reserve+8. else MINT)
	if reserve>0.:
		ui.draw_rect(Rect2(p+Vector2(146.*minf(1.,reserve/limit),-3),Vector2(3,12)),AMBER)
static func draw(ui,c) -> void:
	if c==null or not c.playing() or (c.quay and c.quay.riding) or ui.text_scale>1.45: return
	var mid := Vector2(ui.size.x-118,183 if ui.input.touch else 116)
	if c.driving:
		var speed:float = absf(c.car.speed())*3.6
		ui.draw_circle(mid,88.,INK,true,-1.,true)
		ui.draw_arc(mid,79.,2.35,7.07,64,GRID,5.,true)
		ui.draw_arc(mid,79.,2.35,2.35+4.72*minf(1.,speed/65.),64,AMBER,5.,true)
		for n in 14:
			var normal := Vector2.from_angle(2.35+n*4.72/13.)
			ui.draw_line(mid+normal*65.,mid+normal*72.,TEXT,1.8,true)
		label(ui,mid+Vector2(0,3),"%02d"%roundi(speed),38,TEXT,100.)
		label(ui,mid+Vector2(0,24),"km/h",15,MINT,90.)
		label(ui,mid+Vector2(0,50),"HOLD" if c.car.parking else ("REV" if c.car.speed()<-.1 else "DRIVE"),15,AMBER,105.)
		var ground:String = ["FIRM","WET" if c.car.wet else "METAL","ROCK","SAND","SNOW","ICE"][c.car.surface]
		label(ui,mid+Vector2(0,72),ground,13,TEXT,112.)
		bearing(ui,c,mid+Vector2(0,135))
	elif c.drone.visible:
		var at:Vector2 = ui.size*HALF
		var scan := clampf(1.-float(c.drone.scan)/c.scan_time,0.,1.)
		var ring := AMBER if c.drone.scan>0. else MINT
		for s in 4:
			ui.draw_arc(at,34.,s*PI*.5+.33,(s+1)*PI*.5-.33,14,ring,2.,true)
		if c.drone.scan>0.: ui.draw_arc(at,42.,-PI*.5,TAU*scan-PI*.5,45,ring,4.,true)
		ui.draw_circle(at,2.,TEXT)
		var p := mid-Vector2(90,78)
		ui.draw_rect(Rect2(p,Vector2(180,119)),INK)
		label(ui,p+Vector2(90,26),"FLIGHT   /   %d%%"%c.drone.battery,17,TEXT,162.)
		bar(ui,p+Vector2(17,41),c.drone.battery,100.,c.drone.reserve)
		label(ui,p+Vector2(90,71),"Reserve   %d%%"%ceili(c.drone.reserve),16,AMBER,163.)
		var tether := 0.
		if c.drone.trail.size()>0: tether = c.drone.position.distance_to(c.drone.trail[0])
		label(ui,p+Vector2(90,100),"Link   %d / 110 m"%tether,16,RED if tether>90. else MINT,165.)
	else:
		var cam:Camera3D = c.rig.camera
		var facing := fposmod(-rad_to_deg(cam.global_rotation.y),360.)
		var p := mid-Vector2(100,72)
		ui.draw_rect(Rect2(p,Vector2(200,64)),INK)
		for i in range(-5,6):
			var deg := roundi(facing/10.)*10+i*10
			var pos := 100.+(deg-facing)*1.8
			if pos<10 or pos>190: continue
			ui.draw_line(p+Vector2(pos,7),p+Vector2(pos,18 if deg%30==0 else 12),GRID,2.)
			if deg%90==0: label(ui,p+Vector2(pos,34),["N","E","S","W"][posmod(deg,360)/90],15,MINT,26.)
		label(ui,p+Vector2(100,55),"%03d°"%posmod(roundi(facing),360),17,TEXT,76.)
		var d:Vector3 = cam.to_local(c.target())
		var x := clampf(100.+1.8*rad_to_deg(atan2(d.x,-d.z)),7.,193.)
		ui.draw_colored_polygon(PackedVector2Array([p+Vector2(x-6,1),p+Vector2(x+6,1),p+Vector2(x,14)]),AMBER)
		if c.action().begins_with("cut") and ui.distance<=3.:
			ui.draw_rect(Rect2(p+Vector2(0,68),Vector2(200,101)),INK)
			for j in 36:
				var offset := Vector2(12+(j%6)*13,80+floori(j/6.)*13)
				ui.draw_rect(Rect2(p+offset,Vector2(11,11)),MINT if c.busy and j<36*c.cut_progress else GRID)
			label(ui,p+Vector2(144,103),"36 cells",16,TEXT,100.)
			label(ui,p+Vector2(144,132),"Probe" if c.busy and c.cut_progress>=1. else "Fracture",15,AMBER,102.)
		elif c.book.d.id in c.Book.RESCUE:
			ui.block(p+Vector2(12,69),c.Passage.status(c),16,176,MINT,true,false,INK)
static func bearing(ui,c,mid:Vector2) -> void:
	var camera:Camera3D = c.host.shot
	var delta:Vector3 = camera.to_local(c.target())
	var theta := atan2(delta.x,-delta.z)
	var point := mid+Vector2.RIGHT*clampf(theta*45.,-68.,68.)
	ui.draw_rect(Rect2(mid-Vector2(86,29),Vector2(172,47)),INK)
	for i in range(-4,5):
		var p := mid+Vector2.RIGHT*17.*i
		ui.draw_line(p+Vector2.DOWN*5.,p+Vector2.DOWN*(13. if i%2==0 else 9.),GRID,1.)
	ui.draw_colored_polygon(PackedVector2Array([point+Vector2(-6,2),point+Vector2(6,2),point+Vector2(0,12)]),AMBER)
	var turn := absf(rad_to_deg(theta))
	var text := "Ahead" if turn<6. else ("Right" if theta>0. else "Left")+"   %d°"%turn
	label(ui,mid+Vector2(0,-5),text,16,TEXT,165.)
